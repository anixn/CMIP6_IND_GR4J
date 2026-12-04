# STRUCT_45_latex_tables.R -- write the manuscript's LaTeX tables from the
# decomposition outputs, so no number is transcribed by hand.
#
#   Rscript STRUCT_45_latex_tables.R
#
# Outputs (03_results/tables/):
#   tab_shares.tex    structure / GCM / within / cross by indicator x tercile
#   tab_gradient.tex  aridity slope, CI, R2, cross-validated R2, crossing point
#   tab_loo.tex       leave-one-structure-out dry-tercile shares

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

tbl_dir <- file.path(struct_root, "03_results", "tables")
dir.create(tbl_dir, showWarnings = FALSE)

terc <- fread(file.path(struct_res_dir, paste0("shares_tercile", struct_log_suffix, ".csv")))
grad <- fread(file.path(struct_res_dir, paste0("gradient_boot", struct_log_suffix, ".csv")))
loo  <- fread(file.path(struct_res_dir, paste0("loo", struct_log_suffix, ".csv")))

lab <- c(log10_q95 = "$\\log_{10}$ Q95",
         log10_mam7 = "$\\log_{10}$ 7-day minimum",
         lf_ratio_q95 = "Low-flow ratio (Q95/mean)",
         dry_spell_days = "Dry-spell length",
         log10_meanq = "$\\log_{10}$ mean flow")
order_m <- names(lab)
f3 <- function(x) formatC(x, format = "f", digits = 3)

terc[, arid_tercile := factor(arid_tercile, levels = c("dry", "intermediate", "wet"))]
terc[, m_order := match(metric, order_m)]
setorder(terc, m_order, arid_tercile)

lines <- c(
  "\\tophline",
  "Indicator & Tercile & Structure & GCM & Within family & Cross family & Interaction \\\\",
  "\\middlehline")
for (m in order_m) {
   d <- terc[metric == m]
   for (i in seq_len(nrow(d))) {
      lines <- c(lines, sprintf(
         "%s & %s & %s & %s & %s & %s & %s \\\\",
         if (i == 1) lab[[m]] else "",
         d$arid_tercile[i],
         f3(d$share_structure[i]), f3(d$share_gcm[i]),
         f3(d$share_within[i]), f3(d$share_cross[i]),
         f3(d$share_interaction[i])))
   }
   if (m != tail(order_m, 1)) {
      lines <- c(lines, "\\addlinespace[1pt]")
   }
}
lines <- c(lines, "\\bottomhline")
lines <- c("\\begin{tabular}{llccccc}", lines, "\\end{tabular}")
writeLines(lines, file.path(tbl_dir, "tab_shares.tex"))

gl <- c("\\tophline",
        "Indicator & Slope (PET/P) & 95\\,\\% CI & $R^{2}$ & CV $R^{2}$ & Crossing PET/P \\\\",
        "\\middlehline")
for (m in order_m) {
   d <- grad[metric == m]
   if (!nrow(d)) next
   gl <- c(gl, sprintf("%s & %s & [%s, %s] & %s & %s & %s \\\\",
                       lab[[m]], f3(d$slope), f3(d$slope_lo), f3(d$slope_hi),
                       f3(d$r2), f3(d$r2_cv),
                       ifelse(is.na(d$aridity_cross) | d$aridity_cross < 0.5 | d$aridity_cross > 5, "--", formatC(d$aridity_cross, format = "f", digits = 2))))
}
gl <- c(gl, "\\bottomhline")
gl <- c("\\begin{tabular}{lccccc}", gl, "\\end{tabular}")
writeLines(gl, file.path(tbl_dir, "tab_gradient.tex"))

ll <- c("\\tophline",
        "Dropped structure & Q95 & 7-day minimum & Low-flow ratio & Dry-spell & Mean flow \\\\",
        "\\middlehline")
low <- c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days", "log10_meanq")
for (dr in unique(loo$dropped)) {
   d <- loo[arid_tercile == "dry" & dropped == dr]
   vals <- sapply(low, function(m) {
      v <- d[metric == m]$share_structure
      if (!length(v)) NA_real_ else v
   })
   ll <- c(ll, sprintf("%s & %s \\\\", dr,
                       paste(ifelse(is.na(vals), "--", f3(vals)), collapse = " & ")))
}
ll <- c(ll, "\\bottomhline")
ll <- c("\\begin{tabular}{lccccc}", ll, "\\end{tabular}")
writeLines(ll, file.path(tbl_dir, "tab_loo.tex"))

## ---- dry tercile: the claim, indicator by indicator, with bootstrap CI -----
# Every pre-specified low-flow indicator is listed, whether or not structure
# leads on it, so the claim cannot be read as a selected subset.
dk <- terc[arid_tercile == "dry"]
dk[, m_order := match(metric, order_m)]
setorder(dk, m_order)
dl <- c("\\tophline",
        "Indicator & Structure share [95\\,\\% CI] & GCM share [95\\,\\% CI] & Structure $>$ GCM \\\\",
        "\\middlehline")
for (i in seq_len(nrow(dk))) {
   dl <- c(dl, sprintf(
      "%s & %s [%s, %s] & %s [%s, %s] & %s \\\\",
      lab[[dk$metric[i]]],
      f3(dk$share_structure[i]), f3(dk$structure_lo[i]), f3(dk$structure_hi[i]),
      f3(dk$share_gcm[i]), f3(dk$gcm_lo[i]), f3(dk$gcm_hi[i]),
      ifelse(dk$share_structure[i] > dk$share_gcm[i], "yes", "no")))
}
dl <- c(dl, "\\bottomhline")
dl <- c("\\begin{tabular}{lcccc}", dl, "\\end{tabular}")
writeLines(dl, file.path(tbl_dir, "tab_dry.tex"))

## ---- skill table -----------------------------------------------------------
CMD <- "\\"
BS <- "\\\\"
sk  <- fread(file.path(struct_out_dir, paste0("skill_table", struct_log_suffix, ".csv")))
skt <- fread(file.path(struct_out_dir, paste0("skill_by_structure_tercile", struct_log_suffix, ".csv")))
sk <- merge(sk, skt, by = "structure", all.x = TRUE)
setorder(sk, structure)
sl <- c(paste0(CMD, "tophline"),
        paste0("Structure & KGE median [IQR] & logNSE median & Dry-tercile logNSE & Wet-tercile logNSE ", BS),
        paste0(CMD, "middlehline"))
for (k in seq_len(nrow(sk))) {
   sl <- c(sl, sprintf(paste0("%s & %s [%s, %s] & %s & %s & %s ", BS),
                       sk$structure[k], f3(sk$KGE_median[k]), f3(sk$KGE_q25[k]),
                       f3(sk$KGE_q75[k]), f3(sk$logNSE_median[k]),
                       f3(sk$dry[k]), f3(sk$wet[k])))
}
sl <- c(sl, paste0(CMD, "bottomhline"))
sl <- c(paste0(CMD, "begin{tabular}{lccccc}"), sl, paste0(CMD, "end{tabular}"))
writeLines(sl, file.path(tbl_dir, "tab_skill.tex"))

cat("wrote", length(list.files(tbl_dir)), "table fragments to", tbl_dir, "\n")
NA
cat("wrote", length(list.files(tbl_dir)), "table fragments to", tbl_dir, "\n")
