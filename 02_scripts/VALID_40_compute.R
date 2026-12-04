# VALID_40_compute.R -- model leg of V4 under alternative index definitions
# ---------------------------------------------------------------------------
# Recomputes SPI/SRI (SPI-6/12/24 x gamma/empirical) for every model x catchment
# with a cached full-period simulation, and the resulting propagation lag.
# Resumable: one cached RDS per catchment.
#
# Usage:  Rscript VALID_40_compute.R [n_workers]
# ---------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
n_workers <- if (length(args) >= 1L) as.integer(args[1]) else 4L

# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("VALID_00_setup.R", file.path("02_scripts", "VALID_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
suppressMessages(library(data.table))
suppressMessages(library(MASS))

cache_dir <- file.path(valid_dir, "v4", ".v4_model_cache")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)

qm_corr_dir <- file.path(valid_root, "01_data/processed", "qed", "qm_corrected")
qsim_dir    <- file.path(valid_root, "01_data/processed", "prop", "qsim_full")
inv_fp      <- file.path(valid_root, "01_data/processed", "qed", "inventory.csv")
topo_fp     <- file.path(valid_root, "01_data/raw", "camels_ind_forcings",
                         "attributes_csv", "camels_ind_topo.csv")
lags_fp     <- file.path(valid_root, "01_data/processed", "prop", "observed_lags.csv")

prop_min_month_days <- 0.8
prop_min_months     <- 144
max_lag             <- 12L
min_overlap         <- 60L
accs                <- c(6L, 12L, 24L)
transforms          <- c("gamma", "emp")

## ---- index functions (PROP_00 convention) ---------------------------------
prop_monthly <- function(dt, col) {
   dt[, ym := format(as.Date(date), "%Y-%m")]
   dt[, n_cal := .N, by = ym]
   dt[, n_ok := sum(!is.na(get(col))), by = ym]
   agg <- dt[, .(tot = if (n_ok[1] >= prop_min_month_days * n_cal[1])
                    sum(get(col), na.rm = TRUE) else NA_real_,
                 n_cal = n_cal[1], n_ok = n_ok[1]), by = ym]
   agg[, date := as.Date(paste0(ym, "-01"))]
   agg[order(date)][, .(date, tot)]
}

acc_n <- function(x, n) data.table::frollsum(x, n = n, na.rm = FALSE)

std_gamma <- function(x) {
   x <- x[is.finite(x)]
   if (length(x) < prop_min_months) return(list(ok = FALSE, reason = "insufficient_months"))
   if (any(x <= 0))                 return(list(ok = FALSE, reason = "zero_accumulation"))
   m <- mean(x); v <- stats::var(x)
   if (!is.finite(v) || v <= 0)     return(list(ok = FALSE, reason = "degenerate_variance"))
   fit <- tryCatch(MASS::fitdistr(x, densfun = "gamma",
                                  start = list(shape = max(m^2 / v, 0.01),
                                               scale = max(v / m, 1e-8))),
                   error = function(e) e)
   if (inherits(fit, "error")) return(list(ok = FALSE, reason = "gamma_fit_failed"))
   list(ok = TRUE, shape = fit$estimate[["shape"]], scale = fit$estimate[["scale"]])
}

standardize <- function(x, acc, transform) {
   if (transform == "gamma") {
      st <- std_gamma(x)
      if (!isTRUE(st$ok)) return(list(ok = FALSE, reason = st$reason))
      return(list(ok = TRUE, z = stats::qnorm(stats::pgamma(x, shape = st$shape,
                                                            scale = st$scale))))
   }
   fin <- is.finite(x)
   if (sum(fin) < prop_min_months) return(list(ok = FALSE, reason = "insufficient_months"))
   z <- rep(NA_real_, length(x))
   r <- rank(x[fin], ties.method = "average")
   z[fin] <- stats::qnorm((r - 0.5) / sum(fin))
   list(ok = TRUE, z = z)
}

lag_est <- function(spi, sri) {
   n <- length(spi)
   cors <- rep(NA_real_, max_lag + 1L)
   for (L in 0:max_lag) {
      if (n - L < min_overlap) next
      i1 <- seq_len(n - L); i2 <- seq.int(L + 1L, n)
      ok <- is.finite(spi[i1]) & is.finite(sri[i2])
      if (sum(ok) < min_overlap) next
      cors[L + 1L] <- stats::cor(spi[i1][ok], sri[i2][ok])
   }
   if (all(is.na(cors))) return(list(L = NA_integer_, r = NA_real_, n = 0L))
   L <- which.max(cors) - 1L
   ok <- is.finite(spi[seq_len(n - L)]) & is.finite(sri[seq.int(L + 1L, n)])
   list(L = as.integer(L), r = cors[L + 1L], n = sum(ok))
}

## ---- roster ----------------------------------------------------------------
observed_lags <- data.table::fread(lags_fp, colClasses = list(character = "catchment"))
inv  <- data.table::fread(inv_fp, colClasses = list(character = "id"))
topo <- data.table::fread(topo_fp, colClasses = list(character = "gauge_id"))
topo[, id := ifelse(grepl("^[0-9]+$", trimws(as.character(gauge_id))),
                    sprintf("%05d", as.numeric(trimws(as.character(gauge_id)))),
                    trimws(as.character(gauge_id)))]

roster <- merge(observed_lags[, .(catchment)], inv[, .(id, tier = final_action)],
                by.x = "catchment", by.y = "id")
roster <- merge(roster, topo[, .(id, cwc_lat)], by.x = "catchment", by.y = "id")
roster <- roster[file.exists(file.path(qsim_dir, paste0(catchment, ".rds")))]

## ---- one catchment ---------------------------------------------------------
compute_one <- function(id) {
   tier <- roster[catchment == id]$tier
   cached <- readRDS(file.path(qsim_dir, paste0(id, ".rds")))
   models <- names(cached)[!vapply(cached, is.null, logical(1))]
   rows <- list(); fails <- list()

   for (m in models) {
      res <- tryCatch({
         pc <- data.table::fread(
            file.path(qm_corr_dir, m, tier, paste0(id, "_pr.csv")),
            select = c("date", "corrected_value"))
         data.table::setnames(pc, "corrected_value", "pr")
         mp <- prop_monthly(data.table::copy(pc), "pr")
         mq <- data.table::data.table(date = cached[[m]]$dates, q = cached[[m]]$qsim)
         mq <- prop_monthly(data.table::copy(mq), "q")
         mm <- merge(mp, mq, by = "date", suffixes = c("_p", "_q"))
         if (nrow(mm) < prop_min_months) stop("insufficient_months")

         for (acc in accs) {
            ap <- acc_n(mm$tot_p, acc); aq <- acc_n(mm$tot_q, acc)
            for (tr in transforms) {
               sp <- standardize(ap, acc, tr); sq <- standardize(aq, acc, tr)
               if (!isTRUE(sp$ok) || !isTRUE(sq$ok)) {
                  fails[[length(fails) + 1L]] <- data.table::data.table(
                     model = m, reason = paste0("std_",
                       if (!isTRUE(sp$ok)) sp$reason else sq$reason),
                     acc = acc, transform = tr)
                  next
               }
               lg <- lag_est(sp$z, sq$z)
               rows[[length(rows) + 1L]] <- data.table::data.table(
                  model = m, catchment = id, acc = acc, transform = tr,
                  L_model = lg$L, r = lg$r, n_months = lg$n)
            }
         }
         "ok"
      }, error = function(e) {
         fails[[length(fails) + 1L]] <<- data.table::data.table(
            model = m, reason = "error", acc = NA_integer_, transform = NA_character_,
            detail = conditionMessage(e))
         "error"
      })
   }
   list(rows = data.table::rbindlist(rows), fails = data.table::rbindlist(fails))
}

## ---- driver ----------------------------------------------------------------
ids <- sort(roster$catchment)
cat("V4 model leg: catchments", length(ids), "| acc", paste(accs, collapse = ","),
    "| transforms", paste(transforms, collapse = ","), "\n")

todo <- ids[!file.exists(file.path(cache_dir, paste0(ids, ".rds")))]
cat("cached", length(ids) - length(todo), "| to compute", length(todo),
    "| workers", n_workers, "\n")

if (length(todo)) {
   cl <- parallel::makeCluster(min(n_workers, length(todo)), type = "PSOCK")
   on.exit(parallel::stopCluster(cl), add = TRUE)
   parallel::clusterEvalQ(cl, {
      suppressMessages(library(data.table)); suppressMessages(library(MASS))
   })
   parallel::clusterExport(
      cl,
      varlist = c("compute_one", "roster", "cache_dir", "qm_corr_dir", "qsim_dir",
                  "prop_min_month_days", "prop_min_months", "max_lag", "min_overlap",
                  "accs", "transforms", "prop_monthly", "acc_n", "std_gamma",
                  "standardize", "lag_est"),
      envir = environment())
   t0 <- Sys.time()
   parallel::parLapply(cl, todo, function(id) {
      r <- tryCatch(compute_one(id), error = function(e) list(
         rows = data.table::data.table(),
         fails = data.table::data.table(reason = "compute_error",
                                        detail = conditionMessage(e))))
      saveRDS(r, file.path(cache_dir, paste0(id, ".rds")))
      invisible(TRUE)
   })
   cat("computed", length(todo), "catchments in",
       round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")
}

all_res <- lapply(ids, function(id) readRDS(file.path(cache_dir, paste0(id, ".rds"))))
model_lags <- data.table::rbindlist(lapply(all_res, `[[`, "rows"), fill = TRUE)
fails <- data.table::rbindlist(lapply(all_res, `[[`, "fails"), fill = TRUE)

cat("assembled:", nrow(model_lags), "lag rows | models",
    data.table::uniqueN(model_lags$model), "| catchments",
    data.table::uniqueN(model_lags$catchment), "\n")
print(model_lags[, .(n = .N, n_na = sum(is.na(L_model))),
                 by = .(acc, transform)][order(acc, transform)])

valid_write_csv(model_lags, file.path(valid_dir, "v4", "v4_model_lags_alt.csv"))
if (nrow(fails)) {
   fails[, catchment := ids[rep(seq_along(all_res),
                                vapply(all_res, function(x) nrow(x$fails), integer(1)))]]
   valid_write_csv(fails, file.path(valid_log_dir, "VALID_40_model_exclusions.csv"))
}
cat("V4 model leg complete:", format(Sys.time()), "\n")
