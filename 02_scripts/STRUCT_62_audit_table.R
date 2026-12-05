# STRUCT_62_audit_table.R -- one table summarising the pre-submission audit.
#
#   Rscript STRUCT_62_audit_table.R
#
# Every value is read from an audit table in 03_results/struct/; nothing is
# typed. The script stops if an input is missing rather than writing a table
# with a stale or hard-coded number.
# Output: 03_results/tables/tab_audit.tex

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

au <- function(f) {
   fp <- file.path(struct_res_dir, paste0(f, sfx, ".csv"))
   if (!file.exists(fp)) stop("missing audit input: ", fp)
   fread(fp)
}
ai   <- au("audit_interaction")
acv  <- au("audit_spatial_cv")
amo  <- au("audit_spatial_moran")
ag   <- au("audit_loo_gcm")
aex  <- au("audit_extrapolation")
af   <- au("audit_gcm_family")
acl  <- au("audit_closure")
apr  <- au("audit_param_ratio")
ads  <- au("audit_design_by_ssp")
aic  <- au("audit_indicator_cor")
asel <- au("audit_selection")

f3 <- function(x) formatC(x, format = "f", digits = 3)
fmt_sci <- function(x) {
   e <- floor(log10(x)); m <- x / 10^e
   sprintf("%.1f$\\times$10$^{%d}$", m, e)
}
BS <- "\\\\"   # LaTeX row terminator in the R source

row <- function(check, result, reading) paste0(check, " & ", result, " & ", reading, " ", BS)

mor <- function(q) amo[quantity == q]$moran_i
dry_param <- apr[arid_tercile == "dry"]
wet_param <- apr[arid_tercile == "wet"]
ret <- asel[group == "retained: 192"]
exf <- asel[group == "excluded: flow"]
ratio_rng <- range(ads$ratio, na.rm = TRUE)

lines <- c(
  paste0("\\begin{tabular}{p{5.4cm}p{5.6cm}p{4.0cm}}"),
  paste0("\\tophline"),
  paste0("Audit check & Result & Reading ", BS),
  paste0("\\middlehline"),
  row("Exact partition closure",
      paste0("$\\max|1-\\sum\\eta^2|$ = ", fmt_sci(acl$max_closure[1])),
      paste0(formatC(acl$n_cells[1], big.mark = "{,}", format = "d"),
             " partitions, all saturated")),
  row("GCM $\\times$ structure interaction, dry",
      paste0(f3(median(ai[arid_tercile == "dry"]$interaction)), " (wet ",
             f3(median(ai[arid_tercile == "wet"]$interaction)), ")"),
      "main-effect shares are conservative"),
  row("Structurally associated share, Q95 dry",
      f3(ai[metric == "log10_q95" & arid_tercile == "dry"]$assoc),
      "median of per-cell structure plus interaction"),
  row("Parameter spread, Q95",
      paste0("within/between ", f3(dry_param$ratio_of_medians),
             " dry, ", f3(wet_param$ratio_of_medians), " wet"),
      "share is conditional on the parameter set"),
  row("Aridity gradient, random and blocked CV",
      paste0("$R^2$ = ", f3(acv[scheme == "random 5-fold"]$r2), " and ",
             f3(acv[scheme == "spatial 10-block"]$r2)),
      "blocked value is the defensible one"),
  row("Residual spatial autocorrelation",
      paste0("Moran's $I$ = ", f3(mor("residual")),
             " (aridity ", f3(mor("aridity")), ")"),
      "much weaker than aridity, but not zero"),
  row("Leave one GCM out",
      paste0("GCM share ", f3(min(ag$share_gcm)), "--", f3(max(ag$share_gcm))),
      "no single model carries the GCM factor"),
  row("Family-reduced GCM ensemble (12 models)",
      paste0("GCM ", f3(af[ensemble == "12-GCM family-reduced"]$gcm),
             ", structure ", f3(af[ensemble == "12-GCM family-reduced"]$structure)),
      "related models do not drive the result"),
  row("Tail extrapolation, dry tercile",
      paste0("mean ", f3(aex[arid_tercile == "dry"]$extrapolation),
             ", worst cell ", f3(aex[arid_tercile == "dry"]$worst_cell)),
      "does not inflate the structural share"),
  row("Design rule across SSP $\\times$ window",
      paste0("structure/GCM range ratio ", f3(ratio_rng[1]), "--", f3(ratio_rng[2])),
      "holds in all twelve combinations"),
  row("Indicator overlap",
      paste0("Spearman $\\rho$ = ",
             formatC(aic[metric == "log10_q95"]$log10_mam7, format = "f", digits = 2),
             " (Q95, 7-day minimum)"),
      "two families of evidence, not four"),
  row("Retention bias",
      paste0("median area ", formatC(round(ret$area[1]), big.mark = "{,}", format = "d"),
             " vs ", formatC(round(exf$area[1]), big.mark = "{,}", format = "d"),
             " km$^2$ (flow-excluded)"),
      "large catchments over-represented"),
  paste0("\\bottomhline"),
  paste0("\\end{tabular}"))
writeLines(lines, file.path(struct_root, "03_results/tables/tab_audit.tex"))
cat("written 03_results/tables/tab_audit.tex\n")
