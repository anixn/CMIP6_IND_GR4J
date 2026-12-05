# STRUCT_69_pr_high_tail_summary.R -- combine the upper-tail shards and report
# the dry-tercile precipitation exposure.
#
#   Rscript STRUCT_69_pr_high_tail_summary.R
#
# Outputs
#   03_results/struct/audit_pr_high_tail_summary<suffix>.csv
#   03_results/struct/audit_pr_high_tail_headline<suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

fp <- list.files(struct_res_dir, pattern = paste0("^audit_pr_high_tail_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
if (!length(fp)) stop("no upper-tail shard files found")
d <- rbindlist(lapply(fp, fread), use.names = TRUE, fill = TRUE)
d <- unique(d, by = c("catchment", "gcm", "ssp", "window"))
cat("files:", length(fp), " rows:", nrow(d), " catchments:", uniqueN(d$catchment), "\n")
stopifnot(uniqueN(d$catchment) == 192L)

summ <- d[, .(mean_frac_high = mean(frac_high, na.rm = TRUE),
              max_frac_high = max(frac_high, na.rm = TRUE),
              n_cell = .N),
          by = .(arid_tercile, ssp, window)]
setorder(summ, arid_tercile, ssp, window)
fwrite(summ, file.path(struct_res_dir, paste0("audit_pr_high_tail_summary", sfx, ".csv")))

dry <- d[arid_tercile == "dry"]
head <- data.table(
   dry_mean = mean(dry$frac_high, na.rm = TRUE),
   dry_worst = max(dry$frac_high, na.rm = TRUE),
   dry_ssp585_2082 = mean(dry[ssp == "ssp585" & window == "2082-2100"]$frac_high, na.rm = TRUE),
   all_mean = mean(d$frac_high, na.rm = TRUE))
fwrite(head, file.path(struct_res_dir, paste0("audit_pr_high_tail_headline", sfx, ".csv")))
print(head, digits = 4)
cat("\ndry tercile by SSP x window:\n")
print(dcast(dry[, .(m = mean(frac_high, na.rm = TRUE)), by = .(ssp, window)],
            ssp ~ window, value.var = "m"), digits = 3)
