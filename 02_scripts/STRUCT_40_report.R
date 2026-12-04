# STRUCT_40_report.R -- the numbers the manuscript quotes, printed and saved.
#
#   Rscript STRUCT_40_report.R
#
# Reads the decomposition outputs and prints (a) the table the paper reports,
# (b) the robustness numbers, (c) a ready-to-paste block of LaTeX macros for
# 05_documents/manuscript/paper.tex. Nothing here recomputes a share; it reports what
# STRUCT_30 wrote, so text and tables cannot drift.

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

# bulk per-cell table stays with the module data; the aggregates are results
out <- struct_out_dir
res <- struct_res_dir
rd  <- function(f) {
   stem <- paste0(sub("\\.csv$", "", f), struct_log_suffix, ".csv")
   fread(file.path(if (file.exists(file.path(res, stem))) res else out, stem))
}

sh   <- rd("variance_shares_4struct.csv")
terc <- rd("shares_tercile.csv")
grad <- rd("gradient_boot.csv")
ctl  <- rd("controls.csv")
loo  <- rd("loo.csv")
opt  <- rd("optimiser_check.csv")

metric_lab <- c(log10_q95 = "Q95", log10_mam7 = "7-day minimum",
                lf_ratio_q95 = "Low-flow ratio", dry_spell_days = "Dry-spell length",
                log10_meanq = "Mean flow")
lowflow <- setdiff(names(metric_lab), "log10_meanq")
terc[, metric_label := metric_lab[metric]]
setorder(terc, metric, arid_tercile)

fmt <- function(x, d = 3) formatC(x, format = "f", digits = d)

cat("\n================ TABLE: shares by indicator and tercile ================\n")
tab <- dcast(terc, metric_label ~ arid_tercile,
             value.var = c("share_structure", "share_gcm"))
print(tab, digits = 3)

cat("\nstructure share range (low-flow indicators, all terciles):",
    fmt(min(terc[metric %in% lowflow]$share_structure)), "-",
    fmt(max(terc[metric %in% lowflow]$share_structure)), "\n")
cat("structure share range (dry tercile):",
    fmt(min(terc[metric %in% lowflow & arid_tercile == "dry"]$share_structure)), "-",
    fmt(max(terc[metric %in% lowflow & arid_tercile == "dry"]$share_structure)), "\n")

dry <- terc[arid_tercile == "dry" & metric %in% lowflow]
cat("dry cells where structure > GCM:", nrow(dry[share_structure > share_gcm]),
    "of", nrow(dry), "\n")

q95 <- terc[metric == "log10_q95"]
mam7 <- terc[metric == "log10_mam7"]
lf   <- terc[metric == "lf_ratio_q95"]
ds   <- terc[metric == "dry_spell_days"]
mq   <- terc[metric == "log10_meanq"]

cat("\n--- dry tercile detail ---\n")
print(terc[arid_tercile == "dry"][order(match(metric, names(metric_lab)))],
      digits = 3)

cat("\n================ TABLE: aridity gradient ================\n")
print(grad[order(match(metric, names(metric_lab)))], digits = 3)

cat("\n================ TABLE: catchment controls ================\n")
print(ctl[q < 0.05][order(metric, p)], digits = 3)
cat("\nsignificant controls per metric:\n")
print(ctl[, .(n_sig = sum(q < 0.05), r2 = round(unique(r2), 3)), by = metric])

cat("\n================ TABLE: leave-one-structure-out (dry) ================\n")
print(dcast(loo[arid_tercile == "dry"], metric ~ dropped,
            value.var = "share_structure"), digits = 3)
cat("range of dry structure share across leave-one-out variants:",
    fmt(min(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE)), "-",
    fmt(max(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE)), "\n")

cat("\n================ optimiser check ================\n")
print(opt[, .(n = .N,
              KGE_michel = round(median(kge_michel, na.rm = TRUE), 3),
              KGE_generic = round(median(kge_generic, na.rm = TRUE), 3),
              rho = round(cor(kge_michel, kge_generic, method = "spearman",
                              use = "complete.obs"), 2)), by = arid_tercile])

## ---- tail-policy sensitivity on the two-structure ensemble -----------------
cat("\n================ tail-policy sensitivity (GR4J/GR6J) ================\n")
old <- fread(file.path(struct_decomp_dir, "input_metrics.csv"),
             colClasses = list(character = c("catchment", "gcm", "ssp",
                                             "window", "metric", "structure",
                                             "tail_policy")))
old <- old[structure %in% c("GR4J", "GR6J") & !is.na(value)]
tail_one <- old[, {
   g <- factor(gcm); s <- factor(structure)
   a <- stats::anova(stats::lm(value ~ g * s))
   ss <- a$`Sum Sq`[1:3]
   data.table(share_structure = ss[2] / sum(ss))
}, by = .(catchment, arid_tercile, metric, ssp, window, tail_policy)]
tp <- tail_one[metric %in% lowflow & arid_tercile == "dry",
               .(share = median(share_structure)),
               by = .(tail_policy, metric)]
tp <- dcast(tp, metric ~ tail_policy, value.var = "share")
tp[, diff_pp := (linear - constant) * 100]
print(tp, digits = 3)
cat("max |change| in dry structure share:", fmt(max(abs(tp$diff_pp), na.rm = TRUE), 2),
    "percentage points\n")

## ---- calibration-window sensitivity (existing V3 experiment) ---------------
cat("\n================ calibration-window sensitivity (V3) ================\n")
v3 <- file.path(struct_root, "01_data/processed", "valid", "v3",
                "v3_divergence_by_arm.csv")
if (file.exists(v3)) {
   d3 <- fread(v3)
   print(head(d3, 10))
}

## ---- LaTeX macro block -----------------------------------------------------
mq_dry <- mq[arid_tercile == "dry"]
mac <- c(
   sprintf("\\newcommand{\\sQdry}{%s}", fmt(q95[arid_tercile == "dry"]$share_structure)),
   sprintf("\\newcommand{\\sQint}{%s}", fmt(q95[arid_tercile == "intermediate"]$share_structure)),
   sprintf("\\newcommand{\\sQwet}{%s}", fmt(q95[arid_tercile == "wet"]$share_structure)),
   sprintf("\\newcommand{\\gQdry}{%s}", fmt(q95[arid_tercile == "dry"]$share_gcm)),
   sprintf("\\newcommand{\\sMdry}{%s}", fmt(mam7[arid_tercile == "dry"]$share_structure)),
   sprintf("\\newcommand{\\gMdry}{%s}", fmt(mam7[arid_tercile == "dry"]$share_gcm)),
   sprintf("\\newcommand{\\sRdry}{%s}", fmt(lf[arid_tercile == "dry"]$share_structure)),
   sprintf("\\newcommand{\\sDdry}{%s}", fmt(ds[arid_tercile == "dry"]$share_structure)),
   sprintf("\\newcommand{\\srange}{%s--%s}",
           fmt(min(terc[metric %in% lowflow]$share_structure)),
           fmt(max(terc[metric %in% lowflow]$share_structure))),
   sprintf("\\newcommand{\\smeanq}{%s}", fmt(mq_dry$share_structure)),
   sprintf("\\newcommand{\\gmeanq}{%s}", fmt(mq_dry$share_gcm)),
   sprintf("\\newcommand{\\wDry}{%s}", fmt(q95[arid_tercile == "dry"]$share_within)),
   sprintf("\\newcommand{\\cDry}{%s}", fmt(q95[arid_tercile == "dry"]$share_cross)),
   sprintf("\\newcommand{\\gradSlope}{%s}", fmt(grad[metric == "log10_q95"]$slope)),
   sprintf("\\newcommand{\\gradLo}{%s}", fmt(grad[metric == "log10_q95"]$slope_lo)),
   sprintf("\\newcommand{\\gradHi}{%s}", fmt(grad[metric == "log10_q95"]$slope_hi)),
   sprintf("\\newcommand{\\gradRtwo}{%s}", fmt(grad[metric == "log10_q95"]$r2)),
   sprintf("\\newcommand{\\gradCV}{%s}", fmt(grad[metric == "log10_q95"]$r2_cv)),
   sprintf("\\newcommand{\\crossArid}{%s}", fmt(grad[metric == "log10_q95"]$aridity_cross, 2)),
   sprintf("\\newcommand{\\looMin}{%s}",
           fmt(min(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE))),
   sprintf("\\newcommand{\\looMax}{%s}",
           fmt(max(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE))),
   sprintf("\\newcommand{\\tailPP}{%s}", fmt(max(abs(tp$diff_pp), na.rm = TRUE), 2)))

cat("\n================ LaTeX macros ================\n")
cat(mac, sep = "\n")
writeLines(mac, file.path(res, "paper_numbers.tex"))
cat("\nwritten:", file.path(res, "paper_numbers.tex"), "\n")
