# VALID_30_compute.R -- heavy compute for V3 (differential split-sample + epochs)
# ---------------------------------------------------------------------------
# Standalone, resumable producer. The notebook VALID_30_differential_split.Rmd
# reads the outputs of this script; it does not recalibrate.
#
# Why a script and not a chunk: 192 catchments x 2 structures x 4 arms = 1536
# calibrations, which exceeds a single render window. Results are cached per
# catchment under 01_data/processed/valid/.v3_arm_cache/ and the run resumes from
# the cache, so an interrupted job never loses work and never double-counts.
#
# Usage:  Rscript VALID_30_compute.R [n_workers]
# ---------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
n_workers <- if (length(args) >= 1L) as.integer(args[1]) else 4L

# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("VALID_00_setup.R", file.path("02_scripts", "VALID_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
suppressMessages(library(airGR))
suppressMessages(library(data.table))

cache_dir <- file.path(valid_dir, "v3", ".v3_arm_cache")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)

## ---- constants (identical to VALID_30_differential_split.Rmd) --------------
hyd_inputs_dir    <- file.path(valid_root, "01_data/processed", "hyd", "model_inputs")
series_dir        <- file.path(valid_root, "01_data/processed", "gr6j", "series")

low_metrics_vec   <- c("logNSE", "q95_bias", "lf_volume_bias",
                       "dry_spell_bias", "mam7_bias")
low_log_eps       <- 0.01
low_q90_prob      <- 0.10
low_q95_prob      <- 0.05
low_spell_w       <- 7
low_min_eval_days <- 3068

per_start <- as.Date("1981-01-01")
per_end   <- as.Date("2014-12-31")
warmup    <- 365L

full_dates <- seq(per_start, per_end, by = "day")
i_warm     <- seq(1L, warmup)
i_full     <- seq.int(warmup + 1L, length(full_dates))
i_base_cal <- which(full_dates >= as.Date("1982-01-01") &
                       full_dates <= as.Date("2000-12-31"))

arm_defs <- list(
   DSP_dry_cal = list(cal_dry = TRUE,  val_dry = FALSE),
   DSP_wet_cal = list(cal_dry = FALSE, val_dry = TRUE),
   W_short     = list(cal = c("1989-01-01", "2000-12-31"),
                      val = c("2001-01-01", "2014-12-31")),
   W_early     = list(cal = c("1982-01-01", "1995-12-31"),
                      val = c("1996-01-01", "2014-12-31")))

## ---- metric functions (identical to GR6J_30 / V1) -------------------------
low_pairs <- function(dates, o, s) {
   keep <- !is.na(o) & !is.na(s)
   data.table::data.table(date = dates, o = o, s = s)[keep]
}
low_logNSE <- function(o, s) {
   ol <- log10(o + low_log_eps); sl <- log10(s + low_log_eps)
   if (length(ol) < 365 || stats::sd(ol) == 0) return(NA_real_)
   1 - sum((sl - ol)^2) / sum((ol - mean(ol))^2)
}
low_q95_bias <- function(o, s) {
   q95_o <- stats::quantile(o, probs = low_q95_prob, names = FALSE, type = 7)
   if (!is.finite(q95_o) || q95_o <= 0) return(NA_real_)
   q95_s <- stats::quantile(s, probs = low_q95_prob, names = FALSE, type = 7)
   100 * (q95_s - q95_o) / q95_o
}
low_volume_bias <- function(pairs, q90_o) {
   i_low <- pairs$o <= q90_o
   vol_o <- sum(pairs$o[i_low]); vol_s <- sum(pairs$s[i_low])
   if (vol_o <= 0) return(NA_real_)
   100 * (vol_s - vol_o) / vol_o
}
low_dry_spell_bias <- function(pairs, q90_o) {
   below_o <- pairs$o < q90_o; below_s <- pairs$s < q90_o
   yr <- as.integer(format(pairs$date, "%Y"))
   spell_year_max <- function(below, years) {
      tapply(below, years, function(b) {
         r <- rle(as.logical(b))
         if (!any(r$values)) 0L else max(r$lengths[r$values])
      })
   }
   mo <- mean(spell_year_max(below_o, yr)); ms <- mean(spell_year_max(below_s, yr))
   if (!is.finite(mo) || mo <= 0) return(NA_real_)
   100 * (ms - mo) / mo
}
low_mam7_bias <- function(pairs) {
   yr <- as.integer(format(pairs$date, "%Y"))
   roll_o <- data.table::frollmean(pairs$o, n = low_spell_w)
   roll_s <- data.table::frollmean(pairs$s, n = low_spell_w)
   mam7 <- function(roll, years) {
      ym <- tapply(roll, years, min, na.rm = TRUE)
      ym <- ym[is.finite(ym)]
      if (!length(ym)) NA_real_ else mean(ym)
   }
   mo <- mam7(roll_o, yr); ms <- mam7(roll_s, yr)
   if (!is.finite(mo) || mo <= 0) return(NA_real_)
   100 * (ms - mo) / mo
}
low_metrics_of <- function(dates, o, s) {
   pairs <- low_pairs(dates, o, s)
   if (nrow(pairs) < low_min_eval_days) return(setNames(rep(NA_real_, 5),
                                                        low_metrics_vec))
   q90_o <- stats::quantile(pairs$o, probs = low_q90_prob, names = FALSE, type = 7)
   setNames(c(
      low_logNSE(pairs$o, pairs$s),
      low_q95_bias(pairs$o, pairs$s),
      low_volume_bias(pairs, q90_o),
      low_dry_spell_bias(pairs, q90_o),
      low_mam7_bias(pairs)), low_metrics_vec)
}
low_metrics_sel <- function(dates, o, s, keep, min_days = low_min_eval_days) {
   okv <- !is.na(o) & !is.na(s)
   keep <- keep & okv
   if (sum(keep) < min_days) return(setNames(rep(NA_real_, 5), low_metrics_vec))
   oo <- o[keep]; ss <- s[keep]
   q90_o <- stats::quantile(oo, probs = low_q90_prob, names = FALSE, type = 7)
   yr_all <- as.integer(format(dates, "%Y"))
   keep_years <- unique(yr_all[keep])

   roll_o <- data.table::frollmean(ifelse(keep, o, NA_real_), n = low_spell_w)
   roll_s <- data.table::frollmean(ifelse(keep, s, NA_real_), n = low_spell_w)
   below_o <- keep & o < q90_o
   below_s <- keep & s < q90_o

   spell_max <- function(below, y) {
      r <- rle(as.logical(below[yr_all == y]))
      if (!any(r$values)) 0L else max(r$lengths[r$values])
   }
   min_roll <- function(roll, y) {
      v <- roll[yr_all == y]; v <- v[is.finite(v)]
      if (!length(v)) NA_real_ else min(v)
   }
   mo_sp <- mean(vapply(keep_years, function(y) spell_max(below_o, y), numeric(1)))
   ms_sp <- mean(vapply(keep_years, function(y) spell_max(below_s, y), numeric(1)))
   mo_7 <- mean(vapply(keep_years, function(y) min_roll(roll_o, y), numeric(1)),
                na.rm = TRUE)
   ms_7 <- mean(vapply(keep_years, function(y) min_roll(roll_s, y), numeric(1)),
                na.rm = TRUE)

   pairs <- data.table::data.table(o = oo, s = ss)
   setNames(c(
      low_logNSE(oo, ss),
      low_q95_bias(oo, ss),
      low_volume_bias(pairs, q90_o),
      if (!is.finite(mo_sp) || mo_sp <= 0) NA_real_
      else 100 * (ms_sp - mo_sp) / mo_sp,
      if (!is.finite(mo_7) || mo_7 <= 0) NA_real_
      else 100 * (ms_7 - mo_7) / mo_7), low_metrics_vec)
}
kge_of <- function(o, s) {
   keep <- !is.na(o) & !is.na(s); o <- o[keep]; s <- s[keep]
   if (length(o) < 365 || stats::sd(o) == 0) return(NA_real_)
   r <- stats::cor(o, s); a <- stats::sd(s) / stats::sd(o); b <- mean(s) / mean(o)
   1 - sqrt((r - 1)^2 + (a - 1)^2 + (b - 1)^2)
}
classify_years <- function(dt) {
   d <- dt[i_base_cal]
   yr <- as.integer(format(d$date, "%Y"))
   ann <- data.table::data.table(year = yr, q = d$Qobs_mm)[
      , .(n_ok = sum(!is.na(q)), q_mean = mean(q, na.rm = TRUE)), by = year]
   ann[, valid := n_ok >= 300L]
   med <- stats::median(ann[valid == TRUE]$q_mean)
   list(ann = ann, median = med,
        dry = ann[valid == TRUE & q_mean <  med]$year,
        wet = ann[valid == TRUE & q_mean >= med]$year)
}

## ---- one catchment, all arms, both structures ------------------------------
compute_one <- function(id) {
   dt <- data.table::fread(file.path(hyd_inputs_dir, paste0(id, "_obs.csv")))
   cls <- classify_years(dt)
   yr <- as.integer(format(dt$date, "%Y"))
   cls_row <- data.table::data.table(
      catchment = id, median_ann_q = cls$median,
      n_dry = length(cls$dry), n_wet = length(cls$wet),
      n_invalid_years = sum(cls$ann$valid == FALSE))

   inputs <- airGR::CreateInputsModel(FUN_MOD = airGR::RunModel_GR4J,
                                      DatesR = as.POSIXct(dt$date),
                                      Precip = dt$P_mm, PotEvap = dt$PET_mm)
   out_rows <- list(); fails <- list()

   for (arm in names(arm_defs)) {
      a <- arm_defs[[arm]]
      if (!is.null(a$cal_dry)) {
         cal_years <- if (a$cal_dry) cls$dry else cls$wet
         val_years <- if (a$val_dry) cls$dry else cls$wet
         i_cal   <- i_base_cal
         obs_cal <- ifelse(yr[i_cal] %in% cal_years, dt$Qobs_mm[i_cal], NA_real_)
         i_val   <- i_base_cal[yr[i_base_cal] %in% val_years]
         min_days <- 1825L
      } else {
         i_cal   <- which(dt$date >= as.Date(a$cal[1]) & dt$date <= as.Date(a$cal[2]))
         obs_cal <- dt$Qobs_mm[i_cal]
         i_val   <- which(dt$date >= as.Date(a$val[1]) & dt$date <= as.Date(a$val[2]))
         min_days <- 3650L
      }
      if (sum(!is.na(obs_cal)) < min_days) {
         fails[[length(fails) + 1L]] <- data.table::data.table(
            arm = arm, reason = "insufficient_calib_days",
            detail = sprintf("%d valid days < %d", sum(!is.na(obs_cal)), min_days))
         next
      }

      for (st in c("GR4J", "GR6J")) {
         fun_mod <- if (st == "GR4J") airGR::RunModel_GR4J else airGR::RunModel_GR6J
         res <- tryCatch({
            ro_cal <- airGR::CreateRunOptions(FUN_MOD = fun_mod, InputsModel = inputs,
                                              IndPeriod_WarmUp = i_warm,
                                              IndPeriod_Run = i_cal)
            ic <- airGR::CreateInputsCrit(FUN_CRIT = airGR::ErrorCrit_KGE,
                                          InputsModel = inputs, RunOptions = ro_cal,
                                          VarObs = "Q", Obs = obs_cal)
            co <- airGR::CreateCalibOptions(FUN_MOD = fun_mod)
            invisible(utils::capture.output(
               cal <- suppressWarnings(airGR::Calibration_Michel(
                  inputs, ro_cal, ic, co, FUN_MOD = fun_mod))))
            ro_full <- airGR::CreateRunOptions(FUN_MOD = fun_mod, InputsModel = inputs,
                                               IndPeriod_WarmUp = i_warm,
                                               IndPeriod_Run = i_full)
            out <- airGR::RunModel(inputs, ro_full, Param = cal$ParamFinalR,
                                   FUN_MOD = fun_mod)
            qsim <- out$Qsim
            qsim_full <- rep(NA_real_, length(full_dates))
            qsim_full[i_full] <- qsim
            mm <- if (!is.null(a$cal_dry)) {
               keep_val <- rep(FALSE, length(full_dates))
               keep_val[i_val] <- TRUE
               low_metrics_sel(full_dates, dt$Qobs_mm, qsim_full, keep_val)
            } else {
               low_metrics_of(full_dates[i_val], dt$Qobs_mm[i_val],
                              qsim[i_val - warmup])
            }
            list(param = cal$ParamFinalR,
                 kge_valid = kge_of(dt$Qobs_mm[i_val], qsim[i_val - warmup]),
                 metrics = mm)
         }, error = function(e) list(err = conditionMessage(e)))

         if (!is.null(res$err)) {
            fails[[length(fails) + 1L]] <- data.table::data.table(
               arm = arm, reason = paste0("error_", st), detail = res$err)
            next
         }
         out_rows[[length(out_rows) + 1L]] <- data.table::data.table(
            arm = arm, catchment = id, structure = st,
            kge_valid = res$kge_valid,
            metric = low_metrics_vec, value = as.numeric(res$metrics))
      }
   }
   list(rows = data.table::rbindlist(out_rows), cls = cls_row,
        fails = data.table::rbindlist(fails))
}

## ---- driver ----------------------------------------------------------------
ids <- sort(sub("[.]rds$", "", list.files(series_dir, pattern = "[.]rds$")))
smoke_ids <- Sys.getenv("VALID_30_IDS", "")
if (nzchar(smoke_ids)) {
   ids <- strsplit(smoke_ids, ",")[[1]]
   cat("SMOKE: limiting to", length(ids), "catchments\n")
} else {
   valid_claim_n(length(ids), "calibrated", "paired GR4J/GR6J roster")
}

todo <- ids[!file.exists(file.path(cache_dir, paste0(ids, ".rds")))]
cat("V3 compute: cached", length(ids) - length(todo), "of", length(ids),
    "| to compute", length(todo), "| workers", n_workers, "\n")
t0 <- Sys.time()

if (length(todo)) {
   cl <- parallel::makeCluster(min(n_workers, length(todo)), type = "PSOCK")
   on.exit(parallel::stopCluster(cl), add = TRUE)
   parallel::clusterEvalQ(cl, {
      suppressMessages(library(airGR)); suppressMessages(library(data.table))
   })
   parallel::clusterExport(
      cl,
      varlist = c("compute_one", "arm_defs", "full_dates", "i_warm", "i_full",
                  "i_base_cal", "hyd_inputs_dir", "cache_dir", "warmup",
                  "low_metrics_vec", "low_log_eps", "low_q90_prob", "low_q95_prob",
                  "low_spell_w", "low_min_eval_days",
                  "low_pairs", "low_logNSE", "low_q95_bias", "low_volume_bias",
                  "low_dry_spell_bias", "low_mam7_bias", "low_metrics_of",
                  "low_metrics_sel", "kge_of", "classify_years"),
      envir = environment())
   parallel::parLapply(cl, todo, function(id) {
      r <- tryCatch(compute_one(id), error = function(e) list(
         rows = data.table::data.table(),
         cls = data.table::data.table(catchment = id),
         fails = data.table::data.table(arm = "ALL", reason = "compute_error",
                                        detail = conditionMessage(e))))
      saveRDS(r, file.path(cache_dir, paste0(id, ".rds")))
      invisible(TRUE)
   })
   cat("computed", length(todo), "catchments in",
       round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")
}

## ---- assemble --------------------------------------------------------------
all_res <- lapply(ids, function(id) readRDS(file.path(cache_dir, paste0(id, ".rds"))))
arm_metrics <- data.table::rbindlist(lapply(all_res, `[[`, "rows"))
year_classes <- data.table::rbindlist(lapply(all_res, `[[`, "cls"), fill = TRUE)
fails <- data.table::rbindlist(lapply(all_res, `[[`, "fails"), fill = TRUE)

cat("assembled:", nrow(arm_metrics), "metric rows |",
    data.table::uniqueN(arm_metrics$catchment), "catchments |",
    nrow(fails), "failures\n")

if (nrow(arm_metrics) == 0)
   stop("no arm metrics were computed; check the failure table")

print(arm_metrics[, .(n_catch = data.table::uniqueN(catchment),
                      n_rows = .N), by = arm][order(arm)])

valid_write_csv(arm_metrics, file.path(valid_dir, "v3", "v3_arm_metrics_long.csv"))
valid_write_csv(year_classes, file.path(valid_dir, "v3", "v3_year_classes.csv"))

excl_path <- file.path(valid_log_dir, "VALID_30_exclusions.csv")
if (nrow(fails) && "arm" %in% names(fails)) {
   fails[, catchment := ids[rep(seq_along(all_res),
                                vapply(all_res, function(x) nrow(x$fails), integer(1)))]]
   valid_write_csv(fails, excl_path)
   print(fails[, .N, by = .(arm, reason)][order(arm, reason)])
}

cat("V3 compute complete:", format(Sys.time()), "\n")
