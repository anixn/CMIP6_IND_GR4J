# STRUCT_10_airgr_log.R -- recalibrate GR4J and GR6J on the low-flow objective
# used for the primary four-structure ensemble (KGE on log-transformed flows),
# so that all four structures are fitted to the same quantity.
#
#   Rscript STRUCT_10_airgr_log.R [shard] [n_shards]
#
# Writes 01_data/processed/struct/params_log/<id>_GR4J.rds and _GR6J.rds plus one
# summary row per catchment per structure in one_log/.

suppressPackageStartupMessages({ library(airGR); library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
stopifnot(struct_objective == "log")

args    <- commandArgs(trailingOnly = TRUE)
shard   <- suppressWarnings(as.integer(args[1]))
n_shard <- suppressWarnings(as.integer(args[2]))
if (is.na(n_shard) || n_shard < 1L) n_shard <- 1L
tag <- if (is.na(shard)) "all" else as.character(shard)
log_fp <- sprintf("STRUCT_10_airgr_log_shard%s.txt", tag)

g4 <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
            colClasses = list(character = "id"))
g6 <- fread(file.path(struct_gr6j_dir, "gr6j_calib_summary.csv"),
            colClasses = list(character = "id"))
roster <- sort(intersect(g4[status == "calibrated"]$id,
                         g6[status == "calibrated"]$id))
if (!is.na(shard)) roster <- roster[((seq_along(roster) - 1L) %% n_shard) + 1L == shard]

struct_log(sprintf("GR4J/GR6J log calibration, shard %s: %d catchments",
                   tag, length(roster)), file = log_fp)

one_dir <- struct_one_dir
dir.create(one_dir, showWarnings = FALSE)

rows <- list(); k <- 0L
t0 <- Sys.time()

for (id in roster) {
   dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
   q  <- dt$Qobs_mm
   if (sum(!is.na(q[struct_i_cal])) < 3650) next

   for (st in c("GR4J", "GR6J")) {
      FUN <- if (st == "GR4J") RunModel_GR4J else RunModel_GR6J
      im <- CreateInputsModel(FUN, DatesR = as.POSIXct(dt$date),
                              Precip = dt$P_mm, PotEvap = dt$PET_mm)
      ro <- CreateRunOptions(FUN, im, IndPeriod_WarmUp = struct_i_warm,
                             IndPeriod_Run = struct_i_cal)
      ic <- CreateInputsCrit(ErrorCrit_KGE, im, ro, VarObs = "Q",
                             Obs = q[struct_i_cal], transfo = "log",
                             epsilon = struct_log_eps)
      ca <- Calibration_Michel(im, ro, ic, CreateCalibOptions(FUN),
                               FUN_MOD = FUN, FUN_CRIT = ErrorCrit_KGE)
      sim <- struct_run_historical(dt, st, ca$ParamFinalR)
      saveRDS(list(id = id, param = ca$ParamFinalR),
              file.path(struct_params_dir, paste0(id, "_", st, ".rds")))
      rows[[length(rows) + 1L]] <- data.table(
         id = id, structure = st, status = "calibrated",
         kge_calib = round(struct_kge(q[struct_i_cal], sim[struct_i_cal - 365L]), 3),
         kge_valid = round(struct_kge(q[struct_i_val], sim[struct_i_val - 365L]), 3),
         lognse_valid = round(struct_lognse(q[struct_i_val], sim[struct_i_val - 365L]), 3))
   }

   k <- k + 1L
   if (k %% 10L == 0L) {
      struct_log(sprintf("  %d/%d catchments | %.1f min", k, length(roster),
                         as.numeric(difftime(Sys.time(), t0, units = "mins"))),
                 file = log_fp)
   }
}

res <- rbindlist(rows, fill = TRUE)
fwrite(res, file.path(struct_out_dir,
                      sprintf("struct_calib_summary_airgrlog_shard%s.csv", tag)))
struct_log(sprintf("shard %s done: %d rows", tag, nrow(res)), file = log_fp)
cat("rows:", nrow(res), "\n")
print(res[, .(n = .N, KGE = round(median(kge_valid, na.rm = TRUE), 3),
              logNSE = round(median(lognse_valid, na.rm = TRUE), 3)),
          by = structure])
