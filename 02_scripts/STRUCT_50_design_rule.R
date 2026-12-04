# STRUCT_50_design_rule.R -- the practical consequence, quantified.
#
#   Rscript STRUCT_50_design_rule.R
#
# The variance partition says how much of the variance each factor explains.
# A planner asks a blunter question: if I hold one factor fixed and vary the
# other, how much does the projected low-flow indicator move? This script
# answers it for the dry tercile, where the answer matters:
#
#   structure-induced range  hold the GCM fixed, vary the six structures
#   GCM-induced range        hold the structure fixed, vary the 13-14 GCMs
#
# Both ranges are computed inside each (catchment, metric, SSP, window) cell,
# then summarised as the median across the held-fixed factor and across cells.
# The comparison is like-for-like: same cells, same forcing, same indicators.
#
# Outputs (03_results/struct/):
#   design_rule.csv
# and 03_results/tables/tab_design_rule.tex

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

sfx <- struct_log_suffix
fp <- list.files(struct_out_dir,
                 pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
if (!length(fp)) fp <- file.path(struct_out_dir, paste0("input_metrics_struct", sfx, ".csv"))
stopifnot(length(fp) > 0)

d <- rbindlist(lapply(fp, fread,
                      colClasses = list(character = c("catchment", "gcm", "ssp",
                                                      "window", "metric",
                                                      "structure"))),
               use.names = TRUE, fill = TRUE)
d <- d[arid_tercile == "dry" & is.finite(value)]
d[, catchment := struct_id(catchment)]

## keep only complete cells (all structures x all GCMs present)
d[, n_obs := .N, by = .(catchment, metric, ssp, window)]
d[, n_gcm := uniqueN(gcm), by = .(catchment, metric, ssp, window)]
d[, n_str := uniqueN(structure), by = .(catchment, metric, ssp, window)]
d <- d[n_obs == n_gcm * n_str & n_str == length(struct_structures)]

## structure-induced range: GCM held fixed, structures varied
r_st <- d[, .(rng = diff(range(value))),
          by = .(catchment, metric, ssp, window, gcm)]
## GCM-induced range: structure held fixed, GCMs varied
r_gc <- d[, .(rng = diff(range(value))),
          by = .(catchment, metric, ssp, window, structure)]

st <- r_st[, .(structure_range = median(rng), n_cell = uniqueN(paste(catchment, ssp, window))),
           by = metric]
gc <- r_gc[, .(gcm_range = median(rng)), by = metric]
res <- merge(st, gc, by = "metric")
res[, ratio := structure_range / gcm_range]
## for log10 indicators a range is easier to read as a multiplicative factor
res[, `:=`(structure_factor = ifelse(grepl("^log10_", metric), 10^structure_range, NA_real_),
           gcm_factor       = ifelse(grepl("^log10_", metric), 10^gcm_range, NA_real_))]
setorder(res, metric)
fwrite(res, file.path(struct_res_dir, paste0("design_rule", sfx, ".csv")))

## the same ranges per future window, so the consequence can be shown window by
## window rather than only as a pooled median
st_w <- r_st[, .(structure_range = median(rng)), by = .(metric, window)]
gc_w <- r_gc[, .(gcm_range = median(rng)), by = .(metric, window)]
win <- merge(st_w, gc_w, by = c("metric", "window"))
win[, ratio := structure_range / gcm_range]
setorder(win, metric, window)
fwrite(win, file.path(struct_res_dir, paste0("design_rule_window", sfx, ".csv")))

## and per aridity tercile, for the dry/wet contrast the figure needs
d_all <- rbindlist(lapply(fp, fread,
                          colClasses = list(character = c("catchment", "gcm", "ssp",
                                                          "window", "metric",
                                                          "structure"))),
                   use.names = TRUE, fill = TRUE)
d_all <- d_all[is.finite(value)]
d_all[, catchment := struct_id(catchment)]
d_all[, n_obs := .N, by = .(catchment, metric, ssp, window)]
d_all[, n_gcm := uniqueN(gcm), by = .(catchment, metric, ssp, window)]
d_all[, n_str := uniqueN(structure), by = .(catchment, metric, ssp, window)]
d_all <- d_all[n_obs == n_gcm * n_str & n_str == length(struct_structures)]
rst <- d_all[, .(rng = diff(range(value))),
             by = .(catchment, arid_tercile, metric, ssp, window, gcm)]
rgc <- d_all[, .(rng = diff(range(value))),
             by = .(catchment, arid_tercile, metric, ssp, window, structure)]
## full-ensemble range: every structure against every GCM in the cell
rall <- d_all[, .(full_range = diff(range(value))),
              by = .(catchment, arid_tercile, metric, ssp, window)]
ra <- rall[, .(full_range = median(full_range)), by = .(arid_tercile, metric, window)]
tw <- merge(rst[, .(structure_range = median(rng)), by = .(arid_tercile, metric, window)],
            rgc[, .(gcm_range = median(rng)), by = .(arid_tercile, metric, window)],
            by = c("arid_tercile", "metric", "window"))
tw <- merge(tw, ra, by = c("arid_tercile", "metric", "window"))
tw[, ratio := structure_range / gcm_range]
setorder(tw, metric, arid_tercile, window)
fwrite(tw, file.path(struct_res_dir, paste0("design_rule_tercile", sfx, ".csv")))

## ---- table -----------------------------------------------------------------
lab <- c(log10_q95 = "$\\log_{10}$ Q95", log10_mam7 = "$\\log_{10}$ 7-day minimum",
         lf_ratio_q95 = "Low-flow ratio", dry_spell_days = "Dry-spell length",
         log10_meanq = "$\\log_{10}$ mean flow")
res[, m_order := match(metric, names(lab))]
setorder(res, m_order)
f3 <- function(x) formatC(x, format = "f", digits = 3)
tl <- c("\\tophline",
        "Indicator & Structure range & GCM range & Ratio & Structure factor & GCM factor \\\\",
        "\\middlehline")
for (i in seq_len(nrow(res))) {
   tl <- c(tl, sprintf("%s & %s & %s & %s & %s & %s \\\\",
                       lab[[res$metric[i]]],
                       f3(res$structure_range[i]), f3(res$gcm_range[i]),
                       formatC(res$ratio[i], format = "f", digits = 2),
                       ifelse(is.na(res$structure_factor[i]), "--",
                              paste0("$\\times$", formatC(res$structure_factor[i], format = "f", digits = 1))),
                       ifelse(is.na(res$gcm_factor[i]), "--",
                              paste0("$\\times$", formatC(res$gcm_factor[i], format = "f", digits = 1)))))
}
tl <- c(tl, "\\bottomhline")
tl <- c("\\begin{tabular}{lccccc}", tl, "\\end{tabular}")
writeLines(tl, file.path(struct_root, "03_results/tables/tab_design_rule.tex"))

cat("\n=== design rule, dry tercile ===\n")
print(res[, .(metric, structure_range, gcm_range, ratio)], digits = 3)
cat("\nwritten: 03_results/struct/design_rule.csv and 03_results/tables/tab_design_rule.tex\n")
