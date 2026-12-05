# STRUCT_70_mean_shares.R -- the additive, mean-based partition.
#
#   Rscript STRUCT_70_mean_shares.R
#
# The main text reports median catchment-level shares, because a typical
# catchment is the unit of inference. Medians are not additive, so this table
# gives the mean shares, which sum to one exactly, as the supplement to the
# median tables. Outputs:
#   03_results/struct/audit_mean_shares<suffix>.csv
#   03_results/tables/tab_shares_mean.tex

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

d <- fread(file.path(struct_out_dir, paste0("variance_shares_", 6, "struct", sfx, ".csv")))
stopifnot(nrow(d) == 11520L)

m <- d[, .(structure = mean(share_structure),
           gcm = mean(share_gcm),
           interaction = mean(share_interaction),
           within = mean(share_within),
           cross = mean(share_cross),
           n = .N),
       by = .(metric, arid_tercile)]
fwrite(m, file.path(struct_res_dir, paste0("audit_mean_shares", sfx, ".csv")))

lab <- c(log10_q95 = "$\\log_{10}$ Q95",
         log10_mam7 = "$\\log_{10}$ 7-day minimum",
         lf_ratio_q95 = "Low-flow ratio (Q95/mean)",
         dry_spell_days = "Dry-spell length",
         log10_meanq = "$\\log_{10}$ mean flow")
order_m <- names(lab)
m[, m_order := match(metric, order_m)]
m[, t_order := match(arid_tercile, c("dry", "intermediate", "wet"))]
setorder(m, m_order, t_order)
f3 <- function(x) formatC(x, format = "f", digits = 3)

tl <- c("\\tophline",
        "Indicator & Tercile & Structure & GCM & Interaction & Within & Cross \\\\",
        "\\middlehline")
for (i in seq_len(nrow(m))) {
   tl <- c(tl, sprintf("%s & %s & %s & %s & %s & %s & %s \\\\",
                       if (i %% 3L == 1L) lab[[m$metric[i]]] else "",
                       m$arid_tercile[i],
                       f3(m$structure[i]), f3(m$gcm[i]), f3(m$interaction[i]),
                       f3(m$within[i]), f3(m$cross[i])))
   if (i %% 3L == 0L && i < nrow(m)) tl <- c(tl, "\\addlinespace[1pt]")
}
tl <- c(tl, "\\bottomhline")
tl <- c("\\begin{tabular}{llccccc}", tl, "\\end{tabular}")
writeLines(tl, file.path(struct_root, "03_results/tables/tab_shares_mean.tex"))

cat("mean shares written; Q95 dry structure", round(m[metric == "log10_q95" & arid_tercile == "dry"]$structure, 3),
    "gcm", round(m[metric == "log10_q95" & arid_tercile == "dry"]$gcm, 3), "\n")
