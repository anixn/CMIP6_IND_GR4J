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
sfx <- struct_log_suffix
rd  <- function(f) {
   stem <- paste0(sub("\\.csv$", "", f), struct_log_suffix, ".csv")
   fread(file.path(if (file.exists(file.path(res, stem))) res else out, stem))
}

sh   <- rd(paste0("variance_shares_", length(struct_structures), "struct.csv"))
terc <- rd("shares_tercile.csv")
grad <- rd("gradient_boot.csv")
ctl  <- rd("controls.csv")
loo  <- rd("loo.csv")
opt  <- rd("optimiser_check.csv")
jk   <- rd("jackknife_dry.csv")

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

## ---- tail-policy sensitivity on the identical two-structure ensemble --------
# Written by STRUCT_51_tail.R from the linear and constant runs of the same
# GR4J/GR6J pair, so the only factor that changes is the tail design.
cat("\n================ tail-policy sensitivity (GR4J/GR6J) ================\n")
tp_fp <- file.path(struct_res_dir, paste0("tail_policy", sfx, ".csv"))
if (file.exists(tp_fp)) {
   tp <- fread(tp_fp)
   print(tp, digits = 3)
   cat("max |change| in dry structure share:", fmt(max(abs(tp$diff_pp), na.rm = TRUE), 2),
       "percentage points\n")
   tail_pp <- fmt(max(abs(tp$diff_pp), na.rm = TRUE), 2)
} else {
   cat("tail_policy", sfx, ".csv not found: run STRUCT_51_tail.R first\n")
   tail_pp <- "NA"
}

## ---- calibration-window sensitivity (existing V3 experiment) ---------------
cat("\n================ calibration-window sensitivity (V3) ================\n")
v3 <- file.path(struct_root, "01_data/processed", "valid", "v3",
                "v3_divergence_by_arm.csv")
if (file.exists(v3)) {
   d3 <- fread(v3)
   print(head(d3, 10))
}

## ---- LaTeX macro block -----------------------------------------------------
# One source for every number the manuscript quotes: paper.tex inputs this
# file, so text and tables cannot drift from the result tables.
sel <- function(m, tl, col) {
   v <- terc[metric == m & arid_tercile == tl][[col]]
   if (!length(v)) NA_real_ else v
}
dryc <- function(metric, col) sel(metric, "dry", col)
jkq <- jk[metric == "log10_q95"]
mac <- c(
   sprintf("\\newcommand{\\sQdry}{%s}", fmt(dryc("log10_q95", "share_structure"))),
   sprintf("\\newcommand{\\sQdryLo}{%s}", fmt(dryc("log10_q95", "structure_lo"))),
   sprintf("\\newcommand{\\sQdryHi}{%s}", fmt(dryc("log10_q95", "structure_hi"))),
   sprintf("\\newcommand{\\gQdry}{%s}", fmt(dryc("log10_q95", "share_gcm"))),
   sprintf("\\newcommand{\\gQdryLo}{%s}", fmt(dryc("log10_q95", "gcm_lo"))),
   sprintf("\\newcommand{\\gQdryHi}{%s}", fmt(dryc("log10_q95", "gcm_hi"))),
   sprintf("\\newcommand{\\sQint}{%s}", fmt(sel("log10_q95", "intermediate", "share_structure"))),
   sprintf("\\newcommand{\\sQwet}{%s}", fmt(sel("log10_q95", "wet", "share_structure"))),
   sprintf("\\newcommand{\\sMdry}{%s}", fmt(dryc("log10_mam7", "share_structure"))),
   sprintf("\\newcommand{\\sMdryLo}{%s}", fmt(dryc("log10_mam7", "structure_lo"))),
   sprintf("\\newcommand{\\sMdryHi}{%s}", fmt(dryc("log10_mam7", "structure_hi"))),
   sprintf("\\newcommand{\\gMdry}{%s}", fmt(dryc("log10_mam7", "share_gcm"))),
   sprintf("\\newcommand{\\sRdry}{%s}", fmt(dryc("lf_ratio_q95", "share_structure"))),
   sprintf("\\newcommand{\\sRdryLo}{%s}", fmt(dryc("lf_ratio_q95", "structure_lo"))),
   sprintf("\\newcommand{\\sRdryHi}{%s}", fmt(dryc("lf_ratio_q95", "structure_hi"))),
   sprintf("\\newcommand{\\gRdry}{%s}", fmt(dryc("lf_ratio_q95", "share_gcm"))),
   sprintf("\\newcommand{\\sDdry}{%s}", fmt(dryc("dry_spell_days", "share_structure"))),
   sprintf("\\newcommand{\\sDdryLo}{%s}", fmt(dryc("dry_spell_days", "structure_lo"))),
   sprintf("\\newcommand{\\sDdryHi}{%s}", fmt(dryc("dry_spell_days", "structure_hi"))),
   sprintf("\\newcommand{\\gDdry}{%s}", fmt(dryc("dry_spell_days", "share_gcm"))),
   sprintf("\\newcommand{\\srange}{%s--%s}",
           fmt(min(terc[metric %in% lowflow & arid_tercile == "dry"]$share_structure)),
           fmt(max(terc[metric %in% lowflow & arid_tercile == "dry"]$share_structure))),
   sprintf("\\newcommand{\\smeanq}{%s}", fmt(dryc("log10_meanq", "share_structure"))),
   sprintf("\\newcommand{\\gmeanq}{%s}", fmt(dryc("log10_meanq", "share_gcm"))),
   sprintf("\\newcommand{\\wDry}{%s}", fmt(dryc("log10_q95", "share_within"))),
   sprintf("\\newcommand{\\wDryLo}{%s}", fmt(dryc("log10_q95", "within_lo"))),
   sprintf("\\newcommand{\\wDryHi}{%s}", fmt(dryc("log10_q95", "within_hi"))),
   sprintf("\\newcommand{\\cDry}{%s}", fmt(dryc("log10_q95", "share_cross"))),
   sprintf("\\newcommand{\\cDryLo}{%s}", fmt(dryc("log10_q95", "cross_lo"))),
   sprintf("\\newcommand{\\cDryHi}{%s}", fmt(dryc("log10_q95", "cross_hi"))),
   sprintf("\\newcommand{\\nDry}{%d}", as.integer(jkq$n_catchment)),
   sprintf("\\newcommand{\\jkLo}{%s}", fmt(jkq$loo_min)),
   sprintf("\\newcommand{\\jkHi}{%s}", fmt(jkq$loo_max)),
   sprintf("\\newcommand{\\jkDrop}{%s}", fmt(jkq$drop5_share)),
   sprintf("\\newcommand{\\gradSlope}{%s}", fmt(grad[metric == "log10_q95"]$slope)),
   sprintf("\\newcommand{\\gradLo}{%s}", fmt(grad[metric == "log10_q95"]$slope_lo)),
   sprintf("\\newcommand{\\gradHi}{%s}", fmt(grad[metric == "log10_q95"]$slope_hi)),
   sprintf("\\newcommand{\\gradRtwo}{%s}", fmt(grad[metric == "log10_q95"]$r2)),
   sprintf("\\newcommand{\\gradCV}{%s}", fmt(grad[metric == "log10_q95"]$r2_cv)),
   sprintf("\\newcommand{\\crossArid}{%s}", fmt(grad[metric == "log10_q95"]$aridity_cross, 2)),
   sprintf("\\newcommand{\\crossAridLo}{%s}", fmt(grad[metric == "log10_q95"]$aridity_cross_lo, 2)),
   sprintf("\\newcommand{\\crossAridHi}{%s}", fmt(grad[metric == "log10_q95"]$aridity_cross_hi, 2)),
   sprintf("\\newcommand{\\crossLF}{%s}", fmt(grad[metric == "lf_ratio_q95"]$aridity_cross, 2)),
   sprintf("\\newcommand{\\crossLFLo}{%s}", fmt(grad[metric == "lf_ratio_q95"]$aridity_cross_lo, 2)),
   sprintf("\\newcommand{\\crossLFHi}{%s}", fmt(grad[metric == "lf_ratio_q95"]$aridity_cross_hi, 2)),
   sprintf("\\newcommand{\\looMin}{%s}",
           fmt(min(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE))),
   sprintf("\\newcommand{\\looMax}{%s}",
           fmt(max(loo[arid_tercile == "dry" & metric %in% lowflow]$share_structure, na.rm = TRUE))),
   sprintf("\\newcommand{\\tailPP}{%s}", tail_pp))

## pre-submission audit numbers (STRUCT_55, STRUCT_60)
au <- function(f) {
   fp <- file.path(res, paste0(f, sfx, ".csv"))
   if (file.exists(fp)) fread(fp) else NULL
}
ai  <- au("audit_interaction"); acv <- au("audit_spatial_cv")
asl <- au("audit_selection");   ag  <- au("audit_loo_gcm")
aex <- au("audit_extrapolation"); ap <- au("audit_param_sets")
if (!is.null(ai)) {
   g <- function(m, tl) ai[metric == m & arid_tercile == tl]$interaction
   mac <- c(mac,
      sprintf("\\newcommand{\\intDry}{%s}", fmt(median(ai[arid_tercile == "dry"]$interaction))),
      sprintf("\\newcommand{\\intWet}{%s}", fmt(median(ai[arid_tercile == "wet"]$interaction))),
      sprintf("\\newcommand{\\assocQ}{%s}", fmt(median(ai[metric == "log10_q95" & arid_tercile == "dry"]$structure) +
                                               median(ai[metric == "log10_q95" & arid_tercile == "dry"]$interaction))))
}
if (!is.null(acv)) {
   mac <- c(mac,
      sprintf("\\newcommand{\\cvRandom}{%s}", fmt(acv[scheme == "random 5-fold"]$r2)),
      sprintf("\\newcommand{\\cvSpatial}{%s}", fmt(acv[scheme == "spatial 10-block"]$r2)))
}
if (!is.null(asl)) {
   mac <- c(mac,
      sprintf("\\newcommand{\\selAreaKept}{%s}", formatC(asl[group == "retained: 192"]$area, big.mark = "{,}", format = "d")),
      sprintf("\\newcommand{\\selAreaExc}{%s}", formatC(asl[group == "excluded: flow"]$area, big.mark = "{,}", format = "d")),
      sprintf("\\newcommand{\\selAridKept}{%s}", fmt(asl[group == "retained: 192"]$aridity)),
      sprintf("\\newcommand{\\selAridExc}{%s}", fmt(asl[group == "excluded: flow"]$aridity)))
}
if (!is.null(ag)) {
   mac <- c(mac,
      sprintf("\\newcommand{\\gcmLooMin}{%s}", fmt(min(ag$share_gcm))),
      sprintf("\\newcommand{\\gcmLooMax}{%s}", fmt(max(ag$share_gcm))))
}
if (!is.null(aex)) {
   mac <- c(mac,
      sprintf("\\newcommand{\\tailDry}{%s}", fmt(aex[arid_tercile == "dry"]$extrapolation, 3)))
}
if (!is.null(ap)) {
   bt <- ap[, .(between = diff(range(q95_sel, na.rm = TRUE))), by = catchment]
   ap2 <- merge(ap, bt, by = "catchment")
   ap2[, within := q95_hi - q95_lo]
   pr <- ap2[, .(ratio = median(within, na.rm = TRUE) / median(between, na.rm = TRUE)),
             by = arid_tercile]
   mac <- c(mac,
      sprintf("\\newcommand{\\parDry}{%s}", fmt(pr[arid_tercile == "dry"]$ratio)),
      sprintf("\\newcommand{\\parWet}{%s}", fmt(pr[arid_tercile == "wet"]$ratio)))
}

## mean-flow placebo audit (STRUCT_52): six structures vs the nested family
mfp <- file.path(res, paste0("placebo_shares", sfx, ".csv"))
pbp <- file.path(res, paste0("placebo_bias", sfx, ".csv"))
if (file.exists(mfp)) {
   md <- fread(mfp)
   mv <- function(e, col) {
      v <- md[ensemble == e][[col]]
      if (!length(v)) NA_real_ else v
   }
   mac <- c(mac,
      sprintf("\\newcommand{\\mfSix}{%s}", fmt(mv("six structures", "share_structure"))),
      sprintf("\\newcommand{\\mfSixGcm}{%s}", fmt(mv("six structures", "share_gcm"))),
      sprintf("\\newcommand{\\mfFam}{%s}", fmt(mv("GR4J family only", "share_structure"))),
      sprintf("\\newcommand{\\mfFamGcm}{%s}", fmt(mv("GR4J family only", "share_gcm"))))
}
if (file.exists(pbp)) {
   pb <- fread(pbp)[, .(pb = median(pbias)), by = structure]
   pv <- function(st) {
      v <- pb[structure == st]$pb
      if (!length(v)) NA_real_ else v
   }
   mac <- c(mac,
      sprintf("\\newcommand{\\pbGR}{%s}", fmt(pv("GR4J"), 1)),
      sprintf("\\newcommand{\\pbHBV}{%s}", fmt(pv("HBV"), 1)),
      sprintf("\\newcommand{\\pbIHA}{%s}", fmt(pv("IHACRES"), 1)),
      sprintf("\\newcommand{\\pbSIM}{%s}", fmt(pv("SIMHYD"), 1)))
}

## the whole-flow arm writes shares_tercile.csv (no suffix); quote it in the
## calibration-objective paragraph so the sensitivity is a number, not a claim
kge_fp <- file.path(res, "shares_tercile.csv")
if (file.exists(kge_fp)) {
   kd <- fread(kge_fp)[arid_tercile == "dry"]
   kv <- function(m, col) {
      v <- kd[metric == m][[col]]
      if (!length(v)) NA_real_ else v
   }
   mac <- c(mac,
      sprintf("\\newcommand{\\kgeQdry}{%s}", fmt(kv("log10_q95", "share_structure"))),
      sprintf("\\newcommand{\\kgeQdryLo}{%s}", fmt(kv("log10_q95", "structure_lo"))),
      sprintf("\\newcommand{\\kgeQdryHi}{%s}", fmt(kv("log10_q95", "structure_hi"))),
      sprintf("\\newcommand{\\kgeGQdry}{%s}", fmt(kv("log10_q95", "share_gcm"))),
      sprintf("\\newcommand{\\kgeMeanq}{%s}", fmt(kv("log10_meanq", "share_structure"))),
      sprintf("\\newcommand{\\kgeGMeanq}{%s}", fmt(kv("log10_meanq", "share_gcm"))))
}

cat("\n================ LaTeX macros ================\n")
cat(mac, sep = "\n")
writeLines(mac, file.path(res, paste0("paper_numbers", sfx, ".tex")))
cat("\nwritten:", file.path(res, paste0("paper_numbers", sfx, ".tex")), "\n")
