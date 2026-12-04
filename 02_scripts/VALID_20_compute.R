# VALID_20_compute.R -- perfect-model discharge series for V2
# ---------------------------------------------------------------------------
# Pseudo-observation = the discharge simulated from a truth model's corrected
# forcing with the frozen parameters (addendum 2 section 1).
#
# For every truth T and candidate C the candidate's raw historical forcing is
# EQM-mapped onto T's corrected series with the pipeline's own seasonal
# quantile mapping (QED_20), then driven through the frozen GR4J / GR6J
# parameters. Daily discharge on the 2001-2014 evaluation window is cached so
# that metric variants (control, observation-noise supplement, sham) reuse the
# same simulations.
#
# Modes
#   selftest  seasonal EQM must reproduce qm_corrected for one model
#   series    3 truths x 22 candidates x 78 catchments x 2 structures
#
# Usage:  Rscript VALID_20_compute.R <mode> [n_workers]
# ---------------------------------------------------------------------------

args      <- commandArgs(trailingOnly = TRUE)
mode      <- if (length(args) >= 1L) args[1] else "series"
n_workers <- if (length(args) >= 2L) as.integer(args[2]) else 4L

# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("VALID_00_setup.R", file.path("02_scripts", "VALID_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
suppressMessages(library(data.table))
suppressMessages(library(airGR))

raw_dir   <- file.path(valid_dir, "v2", ".v2_raw")
ser_dir   <- file.path(valid_dir, "v2", ".v2_series")
dir.create(ser_dir, recursive = TRUE, showWarnings = FALSE)

v2_truths <- c("NorESM2-MM", "INM-CM4-8", "MIROC-ES2L")
vars      <- c("pr", "tasmax", "tasmin")

## ---- constants (verbatim from the executed modules) ------------------------
qed_n_quantiles         <- 100
qed_min_quantile_sample <- 300
qed_seasons <- list(DJF = c(12, 1, 2), MAM = c(3, 4, 5),
                    JJA = c(6, 7, 8), SON = c(9, 10, 11))
qed_period_start <- as.Date("1981-01-01")
qed_period_end   <- as.Date("2014-12-31")
hyd_warmup_days  <- 365L
low_eval_start   <- as.Date("2001-01-01")
low_eval_end     <- as.Date("2014-12-31")

qed_month_to_season <- function(month, seasons = qed_seasons) {
   out <- character(length(month))
   for (s in names(seasons)) out[month %in% seasons[[s]]] <- s
   out
}
qed_date_to_season <- function(dates, seasons = qed_seasons) {
   qed_month_to_season(as.integer(format(dates, "%m")), seasons)
}

## ---- roster, dates, latitude ----------------------------------------------
wide <- data.table::fread(file.path(valid_root, "01_data/processed", "lowflow",
                                    "lowflow_metrics_wide.csv"),
                          colClasses = list(character = "catchment"))
kept <- c("logNSE", "lf_volume_bias", "dry_spell_bias", "mam7_bias")
wide[, n_ok := rowSums(!is.na(.SD)), .SDcols = kept]
roster <- sort(unique(wide[n_ok == length(kept)]$catchment))
models <- sort(unique(wide$model))

probe <- readRDS(file.path(raw_dir, "raw_NorESM2-MM_pr.rds"))
dates <- probe$dates
stopifnot(identical(probe$roster, roster))

topo <- data.table::fread(file.path(valid_root, "01_data/raw", "camels_ind_forcings",
                                    "attributes_csv", "camels_ind_topo.csv"),
                          colClasses = list(character = "gauge_id"))
topo[, id := ifelse(grepl("^[0-9]+$", trimws(as.character(gauge_id))),
                    sprintf("%05d", as.numeric(trimws(as.character(gauge_id)))),
                    trimws(as.character(gauge_id)))]
lat_of <- setNames(topo$cwc_lat[match(roster, topo$id)], roster)

i_warm <- seq_len(hyd_warmup_days)
i_run  <- seq_len(length(dates))[-i_warm]
i_eval <- which(dates >= low_eval_start & dates <= low_eval_end)

## ---- EQM (verbatim from QED_00_setup) -------------------------------------
qed_fit_eqm <- function(src, ref, n_q = qed_n_quantiles) {
   src <- src[!is.na(src)]
   ref <- ref[!is.na(ref)]
   if (length(src) < 30 || length(ref) < 30) return(NULL)
   p  <- seq(0, 1, length.out = n_q)
   q_src <- stats::quantile(src, probs = p, names = FALSE, type = 7, na.rm = TRUE)
   q_ref <- stats::quantile(ref, probs = p, names = FALSE, type = 7, na.rm = TRUE)
   keep <- !duplicated(q_src)
   if (sum(keep) < 3) return(NULL)
   list(p = p[keep], q_src = q_src[keep], q_ref = q_ref[keep],
        n_src = length(src), n_ref = length(ref))
}

qed_apply_eqm <- function(x, fit, extrap = "constant") {
   if (is.null(fit)) return(rep(NA_real_, length(x)))
   na_i <- is.na(x)
   lo   <- fit$q_src[1]
   hi   <- fit$q_src[length(fit$q_src)]
   p_x <- stats::approx(fit$q_src, fit$p, xout = x, method = "linear",
                        yleft = 0, yright = 1, rule = 2, ties = "ordered")$y
   y   <- stats::approx(fit$p, fit$q_ref, xout = p_x, method = "linear",
                        rule = 2, ties = "ordered")$y
   low_i  <- !na_i & x < lo
   high_i <- !na_i & x > hi
   if (extrap == "linear") {
      dsx <- fit$q_src[2] - fit$q_src[1]
      dry <- fit$q_ref[2] - fit$q_ref[1]
      slope <- if (is.finite(dsx) && dsx > 0) dry / dsx else 1
      y[low_i]  <- fit$q_ref[1] + (x[low_i] - lo) * slope
      y[high_i] <- fit$q_ref[length(fit$q_ref)] + (x[high_i] - hi) * slope
   } else {
      y[low_i]  <- fit$q_ref[1]
      y[high_i] <- fit$q_ref[length(fit$q_ref)]
   }
   y[na_i] <- NA_real_
   if (identical(extrap, "constant")) y <- pmax(y, 0)
   y
}

# QED_20 step for step: seasonal bins, annual fallback, overlap-window reference
seasonal_eqm <- function(src, src_date, ref, ref_date, var) {
   in_win <- src_date >= qed_period_start & src_date <= qed_period_end
   ref_w  <- ref[ref_date %in% src_date[in_win]]
   s_lbl  <- qed_date_to_season(src_date[in_win])
   src_w  <- src[in_win]
   fits <- list(); bins <- character(0)
   for (s in names(qed_seasons)) {
      if (sum(s_lbl == s, na.rm = TRUE) >= qed_min_quantile_sample) {
         f <- qed_fit_eqm(src_w[s_lbl == s], ref_w)
         if (!is.null(f)) { fits[[s]] <- f; bins <- c(bins, s) }
      }
   }
   if (length(bins) < length(qed_seasons)) fits[["annual"]] <- qed_fit_eqm(src_w, ref_w)
   s_full <- qed_date_to_season(src_date)
   out <- rep(NA_real_, length(src))
   extrap <- if (identical(var, "pr")) "constant" else "linear"
   for (s in names(qed_seasons)) {
      w <- which(s_full == s)
      if (!length(w)) next
      f <- fits[[s]]
      if (is.null(f)) f <- fits[["annual"]]
      if (is.null(f)) return(rep(NA_real_, length(src)))
      out[w] <- qed_apply_eqm(src[w], f, extrap)
   }
   out
}

## ---- simulation ------------------------------------------------------------
zoo_gapfill <- function(x) {
   i_na <- which(is.na(x))
   if (length(i_na) == 0) return(x)
   x[i_na] <- stats::approx(seq_along(x), x, xout = i_na, rule = 2)$y
   x
}

run_structure <- function(i, pr, tx, tn, structure) {
   id <- roster[i]
   tmean <- (tx + tn) / 2
   if (anyNA(tmean)) {
      tmean <- zoo_gapfill(tmean); tx <- zoo_gapfill(tx); tn <- zoo_gapfill(tn)
      pr[is.na(pr)] <- 0
      if (anyNA(tmean)) stop("unfillable input gaps")
   }
   pet <- airGR::PE_Oudin(JD = as.integer(format(dates, "%j")), Temp = tmean,
                          Lat = lat_of[[id]], LatUnit = "deg")
   prm <- if (structure == "GR4J")
      readRDS(file.path(valid_root, "01_data/processed", "hyd", "params",
                        paste0(id, ".rds")))$param
   else
      readRDS(file.path(valid_root, "01_data/processed", "gr6j", "params",
                        paste0(id, ".rds")))$param
   FUN <- if (structure == "GR4J") airGR::RunModel_GR4J else airGR::RunModel_GR6J
   inp <- airGR::CreateInputsModel(FUN_MOD = FUN, DatesR = as.POSIXct(dates),
                                   Precip = pr, PotEvap = pet)
   ro  <- airGR::CreateRunOptions(FUN_MOD = FUN, InputsModel = inp,
                                  IndPeriod_WarmUp = i_warm, IndPeriod_Run = i_run)
   out <- airGR::RunModel(inp, ro, Param = prm, FUN_MOD = FUN)
   as.numeric(out$Qsim[i_eval - hyd_warmup_days])
}

load_raw <- function(m) setNames(lapply(vars, function(v)
   readRDS(file.path(raw_dir, sprintf("raw_%s_%s.rds", m, v)))$mat), vars)
load_truth <- function(t) setNames(lapply(vars, function(v)
   readRDS(file.path(raw_dir, sprintf("truth_%s_%s.rds", t, v)))$mat), vars)

## ---- selftest: seasonal EQM must reproduce qm_corrected -------------------
if (mode == "selftest") {
   m <- "NorESM2-MM"
   ref_dir <- file.path(valid_root, "01_data/raw", "camels_ind_forcings",
                        "catchment_mean_forcings")
   cols <- c(pr = "prcp(mm/day)", tasmax = "tmax(C)", tasmin = "tmin(C)")
   inv <- data.table::fread(file.path(valid_root, "01_data/processed", "qed",
                                      "inventory.csv"),
                            colClasses = list(character = "id"))
   tier_of <- setNames(inv$final_action, inv$id)
   raw <- load_raw(m)
   worst <- 0; ncell <- 0L
   for (i in seq_along(roster[1:6])) {
      id <- roster[i]
      obs <- data.table::fread(file.path(ref_dir, paste0(id, ".csv")))
      for (v in vars) {
         got <- seasonal_eqm(raw[[v]][i, ], dates, obs[[cols[[v]]]],
                             as.Date(obs$date), v)
         fp <- file.path(valid_root, "01_data/processed", "qed", "qm_corrected",
                         m, tier_of[[id]], paste0(id, "_", v, ".csv"))
         ex <- data.table::fread(fp, select = c("date", "corrected_value"))
         ex <- ex$corrected_value[match(dates, as.Date(ex$date))]
         ok <- is.finite(got) & is.finite(ex)
         d <- max(abs(got[ok] - ex[ok]))
         worst <- max(worst, d); ncell <- ncell + length(ok)
      }
   }
   cat("selftest cells:", ncell, "| max abs diff:", format(worst, scientific = TRUE), "\n")
   if (!is.finite(worst) || worst > 1e-6) stop("seasonal EQM does not reproduce qm_corrected")
   cat("SELFTEST OK\n")
   quit(save = "no")
}

## ---- series mode -----------------------------------------------------------
task_series <- function(job) {
   t <- job$truth; cand <- job$cand
   fp <- file.path(ser_dir, sprintf("%s__%s.rds", t, cand))
   if (file.exists(fp)) return(invisible(TRUE))
   raw <- load_raw(cand)
   ref <- load_truth(t)
   out <- list(GR4J = matrix(NA_real_, length(roster), length(i_eval)),
               GR6J = matrix(NA_real_, length(roster), length(i_eval)))
   for (v in vars) {
      if (!identical(cand, t)) {
         m <- matrix(NA_real_, nrow = length(roster), ncol = length(dates))
         for (i in seq_along(roster))
            m[i, ] <- seasonal_eqm(raw[[v]][i, ], dates, ref[[v]][i, ], dates, v)
         raw[[v]] <- m
      } else {
         raw[[v]] <- ref[[v]]
      }
   }
   for (i in seq_along(roster)) for (st in c("GR4J", "GR6J"))
      out[[st]][i, ] <- run_structure(i, raw$pr[i, ], raw$tasmax[i, ],
                                      raw$tasmin[i, ], st)
   saveRDS(list(truth = t, candidate = cand, roster = roster,
                eval_dates = dates[i_eval], q = out), fp)
   invisible(TRUE)
}

if (mode == "series") {
   jobs <- list()
   for (t in v2_truths) for (m in models)
      jobs[[length(jobs) + 1L]] <- list(truth = t, cand = m)
   todo <- Filter(function(j)
      !file.exists(file.path(ser_dir, sprintf("%s__%s.rds", j$truth, j$cand))), jobs)
   cat("series jobs:", length(jobs), "| to compute:", length(todo), "\n")
   if (length(todo)) {
      cl <- parallel::makeCluster(min(n_workers, length(todo)), type = "PSOCK")
      on.exit(parallel::stopCluster(cl), add = TRUE)
      parallel::clusterEvalQ(cl, {
         suppressMessages(library(data.table)); suppressMessages(library(airGR))
      })
      parallel::clusterExport(
         cl, c("task_series", "ser_dir", "roster", "dates", "i_warm", "i_run",
               "i_eval", "lat_of", "vars", "valid_root", "raw_dir",
               "qed_n_quantiles", "qed_min_quantile_sample", "qed_seasons",
               "qed_period_start", "qed_period_end", "hyd_warmup_days",
               "qed_month_to_season", "qed_date_to_season", "qed_fit_eqm",
               "qed_apply_eqm", "seasonal_eqm", "zoo_gapfill", "run_structure",
               "load_raw", "load_truth"),
         envir = environment())
      t0 <- Sys.time()
      parallel::parLapply(cl, todo, task_series)
      cat("computed", length(todo), "in",
          round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")
   }
   cat("series files:", length(list.files(ser_dir, pattern = "\\.rds$")), "\n")
   cat("V2 series complete:", format(Sys.time()), "\n")
}
