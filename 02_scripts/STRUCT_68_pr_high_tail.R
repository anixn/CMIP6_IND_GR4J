# STRUCT_68_pr_high_tail.R -- upper-tail precipitation extrapolation frequency.
#
#   Rscript STRUCT_68_pr_high_tail.R [shard] [n_shards]
#
# The paper's `extrapolation_share` is an all-variable, both-tail average. This
# script counts only `extrapolated_high` on precipitation, by catchment, GCM,
# SSP and window, so the upper-tail exposure can be reported separately.
#
# Output: 03_results/struct/audit_pr_high_tail_shard<k><suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

args <- commandArgs(trailingOnly = TRUE)
shard <- suppressWarnings(as.integer(args[1]))
n_shard <- suppressWarnings(as.integer(args[2]))
if (is.na(n_shard) || n_shard < 1L) n_shard <- 1L
tag <- if (is.na(shard)) "all" else as.character(shard)

cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
ids <- sort(unique(struct_id(cal[status == "calibrated"]$id)))
base <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
              colClasses = list(character = "catchment"))
terc_map <- setNames(base$arid_tercile, struct_id(base$catchment))
inv <- fread(file.path(struct_root, "01_data/processed/qed/inventory.csv"),
             colClasses = list(character = "id"))
inv[, id := struct_id(id)]
tier_map <- setNames(inv$final_action, inv$id)

pdir <- file.path(struct_ssp_dir, "qm_corrected_linear")
models <- list.dirs(pdir, recursive = FALSE, full.names = FALSE)
if (!is.na(shard)) models <- models[((seq_along(models) - 1L) %% n_shard) + 1L == shard]
stopifnot(length(models) > 0)

rows <- list(); r <- 0L; t0 <- Sys.time()
for (gcm in models) {
   ssps <- list.dirs(file.path(pdir, gcm), recursive = FALSE, full.names = FALSE)
   for (ssp in ssps) {
      for (id in ids) {
         tier <- unname(tier_map[id])
         if (is.na(tier) || !tier %in% c("tier1", "tier2")) next
         fp <- file.path(pdir, gcm, ssp, tier, paste0(id, "_pr.csv"))
         if (!file.exists(fp)) next
         d <- fread(fp, select = c("date", "method_flag"))
         d[, date := as.Date(date)]
         for (w in seq_len(nrow(struct_windows))) {
            sub <- d[date >= struct_windows$start[w] & date <= struct_windows$end[w]]
            if (!nrow(sub)) next
            r <- r + 1L
            rows[[r]] <- data.table(
               catchment = id, gcm = gcm, ssp = ssp,
               window = struct_windows$window[w],
               arid_tercile = unname(terc_map[id]),
               n_days = nrow(sub),
               frac_high = mean(sub$method_flag %in% "extrapolated_high", na.rm = TRUE))
         }
      }
   }
   cat(sprintf("%s done (%.1f min)\n", gcm,
               as.numeric(difftime(Sys.time(), t0, units = "mins"))))
}
d <- rbindlist(rows)
fwrite(d, file.path(struct_res_dir, paste0("audit_pr_high_tail_shard", tag, sfx, ".csv")))
cat("rows:", nrow(d), "\n")
