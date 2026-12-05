# STRUCT_64_convergence_audit.R -- convergence and search diagnostics for the
# three-start Nelder-Mead calibration.
#
#   Rscript STRUCT_64_convergence_audit.R
#
# STRUCT_05_models.R stores the best start's convergence code, its function
# evaluations, how many of the three starts converged, and which start supplied
# the best point. This script turns those columns into the rates the manuscript
# reports; it does not change any calibration.
#
# Output: 03_results/struct/audit_convergence<suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

run_dir <- file.path("07_archive", "struct_convergence_run_20261205", "one_log")
fps <- list.files(run_dir, pattern = "\\.csv$", full.names = TRUE)
if (!length(fps)) stop("convergence re-run missing: ", run_dir)
d <- rbindlist(lapply(fps, fread), fill = TRUE)
nm <- d[status == "calibrated" & structure %in% c("HBV", "IHACRES", "SIMHYD")]
if (!"convergence" %in% names(nm)) {
   stop("convergence column absent: rerun STRUCT_10_calibrate.R with the ",
        "instrumented STRUCT_05_models.R and STRUCT_10_one.R")
}
n_catch <- uniqueN(d[status == "calibrated"]$id)
n_expected <- 3L * n_catch
if (nrow(nm) != n_expected) {
   stop("incomplete convergence run: ", nrow(nm), " rows, expected ", n_expected,
        " (", n_catch, " catchments)")
}

summ <- nm[, .(n = .N,
               n_converged = sum(convergence == 0L, na.rm = TRUE),
               frac_converged = mean(convergence == 0L, na.rm = TRUE),
               n_maxit = sum(convergence == 1L, na.rm = TRUE),
               n_other = sum(!is.na(convergence) & !convergence %in% c(0L, 1L)),
               n_na = sum(is.na(convergence)),
               median_eval = median(n_eval, na.rm = TRUE),
               p90_eval = quantile(n_eval, 0.90, na.rm = TRUE, names = FALSE),
               frac_best_start1 = mean(best_start == 1L, na.rm = TRUE),
               median_best_start = median(best_start, na.rm = TRUE),
               frac_all3_converged = mean(n_start_converged == 3L, na.rm = TRUE)),
           by = structure]
overall <- nm[, .(structure = "all three",
                  n = .N,
                  n_converged = sum(convergence == 0L, na.rm = TRUE),
                  frac_converged = mean(convergence == 0L, na.rm = TRUE),
                  n_maxit = sum(convergence == 1L, na.rm = TRUE),
                  n_other = sum(!is.na(convergence) & !convergence %in% c(0L, 1L)),
                  n_na = sum(is.na(convergence)),
                  median_eval = median(n_eval, na.rm = TRUE),
                  p90_eval = quantile(n_eval, 0.90, na.rm = TRUE, names = FALSE),
                  frac_best_start1 = mean(best_start == 1L, na.rm = TRUE),
                  median_best_start = median(best_start, na.rm = TRUE),
                  frac_all3_converged = mean(n_start_converged == 3L, na.rm = TRUE))]
out <- rbind(summ, overall)
setorder(out, structure)
fwrite(out, file.path(struct_res_dir, paste0("audit_convergence", sfx, ".csv")))
print(out, digits = 3)
