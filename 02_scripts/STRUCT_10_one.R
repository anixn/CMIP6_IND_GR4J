# STRUCT_10_one.R -- calibrate ONE catchment, in its own process.
#
#   Rscript STRUCT_10_one.R <id> <seed>
#
# One rule for all six structures (identical-treatment):
#   * objective   KGE on log10(Q + 0.01), calibration window 1982-2000
#   * PET         Oudin, identical series for every structure
#   * warm-up     1981, discarded before any score is computed
#   * seed        20261118
#
# Two optimisers, because the parameter spaces are bounded differently:
#   * GR4J, GR5J, GR6J   airGR Michel search (airGR's own bounded transform),
#                        exactly as HYD_20 / GR6J_20 but with transfo = "log".
#   * HBV, IHACRES, SIMHYD  bounded multi-start Nelder-Mead in a logit-scaled
#                        space (STRUCT_05_models.R: struct_fit_nm), so a search
#                        cannot leave the published range. The previous HBV run
#                        optimised unconstrained and produced 851 of 1,920
#                        parameter values outside the TUWmodel ranges
#                        (k2 = -120, lsuz = -660), which is not a HBV parameter
#                        set; this run replaces those.
#
# TUWmodel's compiled kernel faults (0xC0000409) for a small subset of parameter
# sets, which would kill a batch process. Running one catchment per process
# isolates the fault: a non-zero exit is retried by STRUCT_10_calibrate.R with
# another seed, and the retry is logged.
#
# Writes (all under 01_data/processed/struct/):
#   params_log/<id>_<STRUCT>.rds     one parameter set per structure
#   one_log/<id>.csv                 one row per structure (success marker)
#   logs/one/<id>_a<k>.out|.err      per-catchment console log

suppressPackageStartupMessages({
   library(airGR); library(TUWmodel); library(data.table)
})
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

args <- commandArgs(trailingOnly = TRUE)
id   <- args[1]
seed <- as.integer(args[2])
if (is.na(seed)) seed <- struct_seed

one_dir <- struct_one_dir
dir.create(one_dir, showWarnings = FALSE)
dir.create(file.path(struct_log_dir, "one"), showWarnings = FALSE)

dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
q  <- dt$Qobs_mm

if (sum(!is.na(q[struct_i_cal])) < 3650) {
   fwrite(data.table(id = id, structure = NA_character_,
                     status = "skipped_less_than_3650_valid_Q_in_calib",
                     kge_calib = NA_real_, kge_valid = NA_real_,
                     lognse_calib = NA_real_, lognse_valid = NA_real_,
                     convergence = NA_integer_, n_eval = NA_integer_,
                     n_start_converged = NA_integer_, best_start = NA_integer_),
          file.path(one_dir, paste0(id, ".csv")))
   quit(save = "no", status = 0)
}

rows <- list()

## ---- skill reporting -------------------------------------------------------
# airGR models return the run period only (struct_i_run), the hand-coded models
# return the whole record, so the index differs by the 365-day warm-up.
skill_row <- function(structure, param,
                      convergence = NA_integer_, n_eval = NA_integer_,
                      n_start_converged = NA_integer_, best_start = NA_integer_) {
   sim <- struct_run_historical(dt, structure, param)
   off <- if (structure %in% c("GR4J", "GR5J", "GR6J")) 365L else 0L
   ic  <- struct_i_cal - off
   iv  <- struct_i_val - off
   data.table(id = id, structure = structure, status = "calibrated",
              kge_calib    = round(struct_kge(q[struct_i_cal], sim[ic]), 3),
              kge_valid    = round(struct_kge(q[struct_i_val], sim[iv]), 3),
              lognse_calib = round(struct_lognse(q[struct_i_cal], sim[ic]), 3),
              lognse_valid = round(struct_lognse(q[struct_i_val], sim[iv]), 3),
              convergence = convergence, n_eval = n_eval,
              n_start_converged = n_start_converged, best_start = best_start)
}

## ---- GR4J, GR5J, GR6J: airGR Michel on log flows ---------------------------
for (st in c("GR4J", "GR5J", "GR6J")) {
   FUN <- switch(st,
                 GR4J = airGR::RunModel_GR4J,
                 GR5J = airGR::RunModel_GR5J,
                 GR6J = airGR::RunModel_GR6J)
   im <- airGR::CreateInputsModel(FUN, DatesR = as.POSIXct(dt$date),
                                  Precip = dt$P_mm, PotEvap = dt$PET_mm)
   ro <- airGR::CreateRunOptions(FUN, im,
                                 IndPeriod_WarmUp = struct_i_warm,
                                 IndPeriod_Run    = struct_i_cal)
   ic <- if (identical(struct_objective, "log")) {
      airGR::CreateInputsCrit(airGR::ErrorCrit_KGE, im, ro, VarObs = "Q",
                              Obs = q[struct_i_cal], transfo = "log",
                              epsilon = struct_log_eps)
   } else {
      airGR::CreateInputsCrit(airGR::ErrorCrit_KGE, im, ro, VarObs = "Q",
                              Obs = q[struct_i_cal])
   }
   ca <- airGR::Calibration_Michel(im, ro, ic, airGR::CreateCalibOptions(FUN),
                                   FUN_MOD = FUN)
   saveRDS(list(id = id, param = ca$ParamFinalR),
           file.path(struct_params_dir, paste0(id, "_", st, ".rds")))
   rows[[length(rows) + 1L]] <- skill_row(st, ca$ParamFinalR)
}

## ---- HBV, IHACRES, SIMHYD: bounded multi-start Nelder-Mead ----------------
for (st in c("HBV", "IHACRES", "SIMHYD")) {
   if (identical(st, "HBV")) {
      lo <- struct_hbv_low[struct_hbv_free]; up <- struct_hbv_up[struct_hbv_free]
      run <- function(p) {
         full <- struct_hbv_low; full[struct_hbv_free] <- p
         struct_hbv_run(dt$P_mm, dt$Tmean_C, dt$PET_mm, full)
      }
      param_out <- function(p) { full <- struct_hbv_low; full[struct_hbv_free] <- p; full }
   } else {
      b <- struct_extra_bounds(st); lo <- b$low; up <- b$up
      run <- function(p) struct_extra_run(st, dt$P_mm, dt$PET_mm, p)
      param_out <- function(p) p
   }
   fit <- struct_fit_nm(run, q, struct_i_cal, lo, up,
                        starts = 3L, maxit = 600L, seed = seed)
   p <- param_out(fit$param)
   saveRDS(list(id = id, param = p),
           file.path(struct_params_dir, paste0(id, "_", st, ".rds")))
   rows[[length(rows) + 1L]] <- skill_row(st, p,
      convergence = fit$convergence, n_eval = fit$n_eval,
      n_start_converged = fit$n_start_converged, best_start = fit$best_start)
}

res <- rbindlist(rows)
tmp <- file.path(one_dir, paste0(id, ".csv.tmp"))
fwrite(res, tmp)
file.rename(tmp, file.path(one_dir, paste0(id, ".csv")))
cat("OK", id, "\n")
