# STRUCT_67_gcm_drop_added.R -- is the result carried by the two GCMs that were
# added to the shortlist on discharge grounds?
#
#   Rscript STRUCT_67_gcm_drop_added.R
#
# The 14-GCM shortlist contains ten models in the top 14 on both ranks plus four
# judgement calls; MPI-ESM1-2-HR and GFDL-ESM4 were added for strong GR4J-driven
# discharge skill. This script removes those two and recomputes the exact
# partition on the remaining 12 GCMs (11 where HadGEM3 has no scenario), so the
# GCM share can be read without the discharge-selected members.
#
# Output: 03_results/struct/audit_gcm_drop_added<suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

drop <- c("MPI-ESM1-2-HR", "GFDL-ESM4")
fp <- list.files(struct_out_dir,
                 pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
if (!length(fp)) stop("no input_metrics shards found")
d <- rbindlist(lapply(fp, fread,
                      colClasses = list(character = c("catchment", "gcm", "ssp",
                                                      "window", "metric",
                                                      "structure"))),
               use.names = TRUE, fill = TRUE)
d <- d[is.finite(value)]
d[, catchment := struct_id(catchment)]

part <- function(dd) {
   dd[, n_obs := .N, by = .(catchment, metric, ssp, window)]
   dd[, n_gcm := uniqueN(gcm), by = .(catchment, metric, ssp, window)]
   dd[, n_str := uniqueN(structure), by = .(catchment, metric, ssp, window)]
   dd <- dd[n_obs == n_gcm * n_str & n_gcm >= 3L]
   dd[, {
      y <- value; g <- factor(gcm); s <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * s)); ss <- a$`Sum Sq`[1:3]
      .(share_gcm = ss[1] / sum(ss), share_structure = ss[2] / sum(ss),
        share_interaction = ss[3] / sum(ss), n_gcm = uniqueN(gcm),
        n_obs = .N, n_par = length(stats::coef(stats::lm(y ~ g * s))))
   }, by = .(catchment, metric, ssp, window, arid_tercile)]
}

full <- part(d)
sub  <- part(d[!gcm %in% drop])

low <- c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days", "log10_meanq")
out <- rbindlist(lapply(low, function(m) {
   a <- full[metric == m & arid_tercile == "dry"]
   b <- sub[metric == m & arid_tercile == "dry"]
   data.table(metric = m,
              gcm_full = median(a$share_gcm), structure_full = median(a$share_structure),
              gcm_drop = median(b$share_gcm), structure_drop = median(b$share_structure),
              interaction_drop = median(b$share_interaction),
              n_gcm_min = min(b$n_gcm), n_gcm_max = max(b$n_gcm),
              saturated = all(b$n_obs == b$n_par))
}))
fwrite(out, file.path(struct_res_dir, paste0("audit_gcm_drop_added", sfx, ".csv")))
print(out, digits = 3)
cat("\n12-GCM (11 where HadGEM3 absent) dry-tercile Q95: GCM",
    round(out[metric == "log10_q95"]$gcm_drop, 3), "structure",
    round(out[metric == "log10_q95"]$structure_drop, 3), "\n")
