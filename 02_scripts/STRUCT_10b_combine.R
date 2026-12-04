# STRUCT_10b_combine.R -- merge the sharded calibration outputs and report the
# four-structure skill table.
#
#   Rscript STRUCT_10b_combine.R
#
# Reads every per-catchment result under 01_data/processed/struct/one/, writes
# 01_data/processed/struct/struct_calib_summary.csv, and prints the validation
# skill of the four structures side by side (the table the paper reports to
# show that the ensemble members are comparably competent before their
# divergence is interpreted).

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

one_dir <- struct_one_dir
fps <- list.files(one_dir, pattern = "\\.csv$", full.names = TRUE)
res <- rbindlist(lapply(fps, fread), fill = TRUE)
res <- res[!is.na(structure)]
setorder(res, structure, id)
fwrite(res, file.path(struct_out_dir, paste0("struct_calib_summary", struct_log_suffix, ".csv")))

struct_log(sprintf("combined %d catchment-structure rows from %d files",
                   nrow(res), length(fps)), file = "STRUCT_10_calibrate_log.txt")

cat("\n=== calibration outcome ===\n")
print(res[, .N, by = .(structure, status)][order(structure, status)])

cat("\n=== validation skill (2001-2014) ===\n")
print(res[status == "calibrated",
          .(n = .N,
            KGE_median = round(median(kge_valid, na.rm = TRUE), 3),
            KGE_q25 = round(quantile(kge_valid, 0.25, na.rm = TRUE), 3),
            KGE_q75 = round(quantile(kge_valid, 0.75, na.rm = TRUE), 3),
            logNSE_median = round(median(lognse_valid, na.rm = TRUE), 3),
            share_KGE_gt_0.3 = round(mean(kge_valid > 0.3, na.rm = TRUE), 3)),
          by = structure][order(structure)])

cat("\n=== catchments with every structure calibrated ===\n")
ok <- res[status == "calibrated", .(n = uniqueN(structure)), by = id][n == length(struct_structures)]$id
cat(length(ok), "catchments\n")
