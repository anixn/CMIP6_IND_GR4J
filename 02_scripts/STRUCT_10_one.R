# STRUCT_10_one.R -- calibrate ONE catchment, in its own process.
#
#   Rscript STRUCT_10_one.R <id> <seed>
#
# TUWmodel's compiled kernel faults (0xC0000409) for a small subset of parameter
# sets, which would kill a batch process. Running one catchment per process
# isolates the fault: a non-zero exit is retried by STRUCT_10_calibrate.R with
# another seed, and the retry is logged. GR5J is calibrated with airGR's Michel
# search; HBV with a deterministic multi-start Nelder-Mead over the ten free
# parameters (snow routine inert; see STRUCT_00_setup.R).
#
# Writes (all under 01_data/processed/struct/):
#   params/<id>_GR5J.rds, params/<id>_HBV.rds
#   one/<id>.csv              one-row calibration summary (success marker)
#   logs/one/<id>.log         per-catchment console log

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
                     lognse_valid = NA_real_),
          file.path(one_dir, paste0(id, ".csv")))
   quit(save = "no", status = 0)
}

rows <- list()

## ---- GR5J (airGR Michel, identical objective and transforms as GR4J/GR6J) --
im <- CreateInputsModel(RunModel_GR5J, DatesR = as.POSIXct(dt$date),
                        Precip = dt$P_mm, PotEvap = dt$PET_mm)
ro <- CreateRunOptions(RunModel_GR5J, im,
                       IndPeriod_WarmUp = struct_i_warm,
                       IndPeriod_Run    = struct_i_cal)
ic <- if (struct_objective == "log") {
   CreateInputsCrit(ErrorCrit_KGE, im, ro, VarObs = "Q",
                    Obs = q[struct_i_cal], transfo = "log",
                    epsilon = struct_log_eps)
} else {
   CreateInputsCrit(ErrorCrit_KGE, im, ro, VarObs = "Q", Obs = q[struct_i_cal])
}
ca <- Calibration_Michel(im, ro, ic, CreateCalibOptions(RunModel_GR5J),
                         FUN_MOD = RunModel_GR5J, FUN_CRIT = ErrorCrit_KGE)
sim5 <- struct_run_historical(dt, "GR5J", ca$ParamFinalR)
saveRDS(list(id = id, param = ca$ParamFinalR), file.path(struct_params_dir,
                                                         paste0(id, "_GR5J.rds")))
rows[[1]] <- data.table(
   id = id, structure = "GR5J", status = "calibrated",
   kge_calib = round(struct_kge(q[struct_i_cal], sim5[struct_i_cal - 365L]), 3),
   kge_valid = round(struct_kge(q[struct_i_val], sim5[struct_i_val - 365L]), 3),
   lognse_valid = round(struct_lognse(q[struct_i_val], sim5[struct_i_val - 365L]), 3))

## ---- HBV (TUWmodel, ten free parameters) ----------------------------------
obj <- function(par) {
   p <- struct_hbv_low; p[struct_hbv_free] <- par
   s <- tryCatch(as.numeric(struct_hbv_run(dt$P_mm, dt$Tmean_C, dt$PET_mm, p)),
                 error = function(e) NULL)
   if (is.null(s) || length(s) != nrow(dt)) return(1e6)
   v <- if (struct_objective == "log") {
      struct_kge(log10(q[struct_i_cal] + struct_log_eps),
                 log10(s[struct_i_cal] + struct_log_eps))
   } else {
      struct_kge(q[struct_i_cal], s[struct_i_cal])
   }
   if (!is.finite(v)) 1e6 else 1 - v
}

set.seed(seed)
best <- NULL
for (rep in seq_len(3)) {
   st <- struct_hbv_low[struct_hbv_free] +
      runif(length(struct_hbv_free)) *
      (struct_hbv_up[struct_hbv_free] - struct_hbv_low[struct_hbv_free])
   o <- optim(st, obj, method = "Nelder-Mead",
              control = list(maxit = 600, reltol = 1e-4))
   if (is.null(best) || o$value < best$value) best <- o
}
p <- struct_hbv_low; p[struct_hbv_free] <- best$par
simh <- as.numeric(struct_hbv_run(dt$P_mm, dt$Tmean_C, dt$PET_mm, p))
saveRDS(list(id = id, param = p), file.path(struct_params_dir, paste0(id, "_HBV.rds")))
rows[[2]] <- data.table(
   id = id, structure = "HBV", status = "calibrated",
   kge_calib = round(struct_kge(q[struct_i_cal], simh[struct_i_cal]), 3),
   kge_valid = round(struct_kge(q[struct_i_val], simh[struct_i_val]), 3),
   lognse_valid = round(struct_lognse(q[struct_i_val], simh[struct_i_val]), 3))

res <- rbindlist(rows)
tmp <- file.path(one_dir, paste0(id, ".csv.tmp"))
fwrite(res, tmp)
file.rename(tmp, file.path(one_dir, paste0(id, ".csv")))
cat("OK", id, "\n")
