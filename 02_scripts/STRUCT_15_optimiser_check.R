# STRUCT_15_optimiser_check.R -- does the optimiser, rather than the structure,
# explain the divergence?
#
#   Rscript STRUCT_15_optimiser_check.R
#
# GR4J is recalibrated on 60 catchments spanning the three aridity terciles
# (20/20/20, ascending gauge id within tercile, a fixed rule) with the same
# generic three-start Nelder-Mead search used for HBV, and compared with the
# Michel calibration of the current objective. If the two produce the same
# skill, the structural contrast cannot be an optimiser artefact.
#
# Output: 01_data/processed/struct/optimiser_check<suffix>.csv

suppressPackageStartupMessages({ library(airGR); library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

sm <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
            colClasses = list(character = "catchment"))
terc <- unique(sm[, .(catchment = struct_id(catchment), arid_tercile)])
setorder(terc, arid_tercile, catchment)
pick <- terc[, head(.SD, 20), by = arid_tercile]

skill <- function(o, s) {
   if (struct_objective == "log") {
      struct_kge(log10(o + struct_log_eps), log10(s + struct_log_eps))
   } else struct_kge(o, s)
}

gen_calibrate <- function(id) {
   dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
   q  <- dt$Qobs_mm
   im <- CreateInputsModel(RunModel_GR4J, DatesR = as.POSIXct(dt$date),
                           Precip = dt$P_mm, PotEvap = dt$PET_mm)
   ro <- CreateRunOptions(RunModel_GR4J, im, IndPeriod_WarmUp = struct_i_warm,
                          IndPeriod_Run = struct_i_cal)
   obj <- function(par) {
      out <- tryCatch(RunModel(im, ro, Param = par, FUN_MOD = RunModel_GR4J)$Qsim,
                      error = function(e) NULL)
      if (is.null(out)) return(1e6)
      v <- skill(q[struct_i_cal], out)
      if (!is.finite(v)) 1e6 else 1 - v
   }
   low <- c(10, -5, 10, 0.5); up <- c(1200, 5, 800, 5)
   set.seed(struct_seed)
   best <- NULL
   for (k in 1:3) {
      st <- low + runif(4) * (up - low)
      o <- optim(st, obj, method = "Nelder-Mead",
                 control = list(maxit = 600, reltol = 1e-4))
      if (is.null(best) || o$value < best$value) best <- o
   }
   ro2 <- CreateRunOptions(RunModel_GR4J, im, IndPeriod_WarmUp = struct_i_warm,
                           IndPeriod_Run = struct_i_run)
   sim <- as.numeric(RunModel(im, ro2, Param = best$par, FUN_MOD = RunModel_GR4J)$Qsim)
   data.table(catchment = id,
              kge_generic = struct_kge(q[struct_i_val], sim[struct_i_val - 365L]),
              lognse_generic = struct_lognse(q[struct_i_val], sim[struct_i_val - 365L]))
}

res <- rbindlist(lapply(pick$catchment, function(id) {
   tryCatch(gen_calibrate(id), error = function(e)
      data.table(catchment = id, kge_generic = NA_real_, lognse_generic = NA_real_))
}))

if (struct_objective == "log") {
   mic <- rbindlist(lapply(list.files(struct_out_dir,
      pattern = "^struct_calib_summary_airgrlog_shard.*\\.csv$", full.names = TRUE),
      fread), fill = TRUE)
   mic <- mic[status == "calibrated" & structure == "GR4J",
              .(catchment = struct_id(id), kge_michel = as.numeric(kge_valid))]
} else {
   mic <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
                colClasses = list(character = "id"))
   mic <- mic[status == "calibrated",
              .(catchment = struct_id(id), kge_michel = as.numeric(kge_valid))]
}
res <- merge(res, mic, by = "catchment", all.x = TRUE)
res <- merge(res, terc, by = "catchment")
fwrite(res, file.path(struct_out_dir,
                      paste0("optimiser_check", struct_log_suffix, ".csv")))

cat("\n=== GR4J: Michel vs generic optimiser (60 catchments, 20/20/20) ===\n")
print(res[, .(n = .N,
              KGE_michel = round(median(kge_michel, na.rm = TRUE), 3),
              KGE_generic = round(median(kge_generic, na.rm = TRUE), 3),
              diff_median = round(median(kge_generic - kge_michel, na.rm = TRUE), 3),
              rho = round(cor(kge_michel, kge_generic, method = "spearman",
                              use = "complete.obs"), 2)),
          by = arid_tercile])
