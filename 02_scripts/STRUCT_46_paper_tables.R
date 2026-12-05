# STRUCT_46_paper_tables.R -- the two tables that describe the analysis rather
# than its results: the roster funnel and the GCM shortlist with scenario
# coverage.
#
#   Rscript STRUCT_46_paper_tables.R
#
# Outputs (03_results/tables/):
#   tab_roster.tex   472 -> 242 -> 192 -> 64/64/64 -> cells, every count read
#                    from the file that owns it, never typed
#   tab_gcm.tex      the selected GCMs, their hybrid rank and which SSPs they
#                    actually cover on disk
#
# The roster numbers are locked by AGENTS.md (472 setting, 242 sufficient
# streamflow, 192 calibrated, 64/64/64 terciles, 11,520 cells). This script
# fails rather than write a table that disagrees with them.

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

tbl_dir <- file.path(struct_root, "03_results", "tables")
dir.create(tbl_dir, showWarnings = FALSE)

## ---- roster -----------------------------------------------------------------
inv <- fread(file.path(struct_root, "01_data/processed/qed/inventory.csv"),
             colClasses = list(character = "id"))
n_dataset  <- uniqueN(inv$id)                       # 472
n_flow     <- uniqueN(inv[final_action %in% c("tier1", "tier2")]$id)   # 242

params <- fread(file.path(struct_out_dir, paste0("struct_calib_summary",
                                                 struct_log_suffix, ".csv")),
                colClasses = list(character = "id"))
cal_ids <- params[status == "calibrated", .(n = uniqueN(structure)), by = id]
cal_ids <- struct_id(cal_ids[n == length(struct_structures)]$id)
n_calib <- length(cal_ids)                          # 192

base <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
              colClasses = list(character = "catchment"))
terc <- unique(base[, .(catchment = struct_id(catchment), arid_tercile)])
terc <- terc[catchment %in% cal_ids]
n_terc <- terc[, .N, by = arid_tercile]
stopifnot(all(n_terc$N == 64L))

n_metric  <- length(struct_metrics_vec)             # 5
qdir      <- file.path(struct_ssp_dir, "qm_corrected_linear")
gcm1      <- list.dirs(qdir, recursive = FALSE, full.names = TRUE)[1]
n_ssp     <- length(list.dirs(gcm1, recursive = FALSE))   # 4
n_window  <- nrow(struct_windows)                   # 3
n_cells   <- n_calib * n_metric * n_ssp * n_window  # 11,520

stopifnot(n_dataset == 472L, n_flow == 242L, n_calib == 192L,
          n_ssp == 4L, n_cells == 11520L)

## the 242 -> 192 step is the 3,650-valid-day calibration rule, not a
## parameter-set failure; read it from the file that owns the status
hydcal <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
                colClasses = list(character = "id"))
n_skip <- hydcal[status == "skipped_less_than_3650_valid_Q_in_calib", uniqueN(id)]
stopifnot(n_skip == n_flow - n_calib)

rl <- c(
  "\\tophline",
  "Stage & Catchments & What removes the rest \\\\",
  "\\middlehline",
  sprintf("CAMELS-IND dataset & %d & -- \\\\", n_dataset),
  sprintf("Sufficient observed streamflow & %d & fewer than 30\\,\\%% of days with observed Q \\\\", n_flow),
  sprintf("Calibrated under all %d structures & %d & fewer than 3{,}650 valid calibration days (1982--2000) \\\\",
          length(struct_structures), n_calib),
  sprintf("Aridity terciles & %s & three equal groups of the %d calibrated catchments \\\\",
          paste(n_terc$N, collapse = " / "), n_calib),
  sprintf("Decomposable partitions & %s & %d catchments $\\times$ %d metrics $\\times$ %d SSPs $\\times$ %d windows \\\\",
          formatC(n_cells, big.mark = "{,}", format = "d"), n_calib, n_metric, n_ssp, n_window),
  "\\bottomhline")
rl <- c("\\begin{tabular}{lrl}", rl, "\\end{tabular}")
writeLines(rl, file.path(tbl_dir, "tab_roster.tex"))

## ---- GCM shortlist and scenario coverage ------------------------------------
sl <- fread(file.path(struct_hyd_dir, "model_shortlist_final.csv"))
sl <- sl[selected == 1]
setorder(sl, hybrid_rank_mean)

pdir <- file.path(struct_ssp_dir, "qm_corrected_linear")
have <- rbindlist(lapply(sl$model, function(m) {
   ssps <- list.dirs(file.path(pdir, m), recursive = FALSE, full.names = FALSE)
   data.table(model = m, ssp = ssps)
}))
cov <- dcast(have, model ~ ssp, value.var = "ssp",
             fun.aggregate = function(x) "$\\bullet$", fill = "--")

## modelling centre (CMIP6 institution_id) and the related-model pairs
cen <- fread(file.path(struct_res_dir, paste0("audit_gcm_centre", struct_log_suffix, ".csv")))
cov <- merge(sl[, .(model, qed_forcing_rank, gr4j_discharge_rank, hybrid_rank_mean)],
             cov, by = "model", all.x = TRUE)
cov <- merge(cov, cen[, .(model = gcm, centre)], by = "model", all.x = TRUE)
cov[is.na(centre), centre := "--"]
setorder(cov, hybrid_rank_mean)
ssp_cols <- grep("^ssp", names(cov), value = TRUE)

gl <- c("\\tophline",
        paste0(paste(c("GCM", "Centre", "Forcing rank", "Discharge rank",
                       "Hybrid rank", ssp_cols), collapse = " & "), " \\\\"),
        "\\middlehline")
for (i in seq_len(nrow(cov))) {
   gl <- c(gl, paste(c(cov$model[i], cov$centre[i], cov$qed_forcing_rank[i],
                       cov$gr4j_discharge_rank[i],
                       formatC(cov$hybrid_rank_mean[i], format = "f", digits = 1),
                       unlist(cov[i, ..ssp_cols])), collapse = " & ") |> paste0(" \\\\"))
}
gl <- c(gl, "\\bottomhline")
gl <- c(sprintf("\\begin{tabular}{llrrr%s}", paste(rep("c", length(ssp_cols)), collapse = "")),
        gl, "\\end{tabular}")
writeLines(gl, file.path(tbl_dir, "tab_gcm.tex"))

cov_tab <- have[, .N, by = ssp][order(ssp)]
cat("roster:", n_dataset, n_flow, n_calib, "cells", n_cells, "| GCMs:", nrow(cov),
    "| coverage:", paste(sprintf("%s=%d", cov_tab$ssp, cov_tab$N), collapse = " "), "\n")
