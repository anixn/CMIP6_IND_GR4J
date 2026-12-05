# STRUCT_66_param_reproduction.R -- did the seeded re-run reproduce the
# selected parameter sets?
#
#   Rscript STRUCT_66_param_reproduction.R
#
# The convergence instrumentation was added after the paper's calibration, so
# the selected sets were re-derived from the same seeds. This script compares
# the re-run with the archived sets and records where the Nelder-Mead search
# reached a different local optimum. It does not change either set.
#
# Inputs
#   07_archive/struct_calibration_20261205/params_log/   (paper sets)
#   01_data/processed/struct/params<suffix>/             (re-run sets)
#   07_archive/struct_calibration_20261205/struct_calib_summary_log.csv
#   01_data/processed/struct/one<suffix>/                (re-run skill)
# Output
#   03_results/struct/audit_param_reproduction<suffix>.csv

suppressPackageStartupMessages(library(data.table))
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

arch_dir <- file.path("07_archive", "struct_calibration_20261205")
run_dir  <- file.path("07_archive", "struct_convergence_run_20261205")
arch_par <- file.path(arch_dir, "params_log")
arch_sum <- file.path(arch_dir, paste0("struct_calib_summary", sfx, ".csv"))
if (!dir.exists(arch_par)) stop("archived parameter directory missing: ", arch_par)
if (!file.exists(arch_sum)) stop("archived calibration summary missing: ", arch_sum)
if (!dir.exists(file.path(run_dir, "one_log"))) stop("convergence run missing: ", run_dir)

arch <- fread(arch_sum, colClasses = list(character = "id"))
new <- rbindlist(lapply(list.files(file.path(run_dir, "one_log"), pattern = "\\.csv$",
                                  full.names = TRUE), fread), fill = TRUE)
new <- new[status == "calibrated"]
arch[, id := struct_id(id)]
new[, id := struct_id(id)]
stopifnot(nrow(arch) == 1152L, nrow(new) == 1152L)

ids <- sort(unique(arch$id))
rows <- list(); r <- 0L
for (cid in ids) {
   for (st in struct_structures) {
      pa <- readRDS(file.path(arch_par, paste0(cid, "_", st, ".rds")))$param
      pb <- readRDS(file.path(run_dir, "params_log", paste0(cid, "_", st, ".rds")))$param
      a  <- arch[arch$id == cid & arch$structure == st, ]
      b  <- new[new$id == cid & new$structure == st, ]
      r  <- r + 1L
      rows[[r]] <- data.table(
         catchment = cid, structure = st,
         identical = isTRUE(all.equal(pa, pb, tolerance = 1e-12)),
         kge_calib_arch = a$kge_calib[1], kge_calib_new = b$kge_calib[1],
         lognse_valid_arch = a$lognse_valid[1], lognse_valid_new = b$lognse_valid[1])
   }
}
d <- rbindlist(rows)
d[, dkge_calib := kge_calib_new - kge_calib_arch]
d[, dlognse_valid := lognse_valid_new - lognse_valid_arch]

summ <- data.table(
   n_param_set = nrow(d),
   n_identical = sum(d$identical),
   n_differ = sum(!d$identical),
   n_catchment_total = uniqueN(d$catchment),
   n_catchment_differ = uniqueN(d[identical == FALSE]$catchment),
   max_abs_dkge_calib = max(abs(d$dkge_calib), na.rm = TRUE),
   max_abs_dlognse_valid = max(abs(d$dlognse_valid), na.rm = TRUE))
fwrite(d, file.path(struct_res_dir, paste0("audit_param_reproduction", sfx, ".csv")))
fwrite(summ, file.path(struct_res_dir, paste0("audit_param_reproduction_summary", sfx, ".csv")))
print(summ, digits = 3)
cat("\ndiffering parameter sets:\n")
print(d[identical == FALSE][order(-abs(dkge_calib)), .(catchment, structure,
      kge_calib_arch, kge_calib_new, dkge_calib)])
