# STRUCT_63_negative_audit.R -- count the HBV negative-flow guard.
#
#   Rscript STRUCT_63_negative_audit.R
#
# The structural chain clips HBV discharge at zero before any indicator is
# computed (STRUCT_00_setup.R, struct_hbv_run). The paper says the guard is
# counted; this script supplies the count from the stored parameter sets,
# without re-running the projections.
#
# The Q95 question: if negative days are less than 5 % of a window, the 5th
# percentile is still positive and the clip cannot set Q95 to zero. If any
# catchment exceeds 5 %, the clip affects the indicator and needs a sensitivity.
#
# Output: 03_results/struct/audit_negative_hbv<suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
ids <- sort(unique(cal[status == "calibrated" & structure == "HBV"]$id))
ids <- struct_id(ids)
stopifnot(length(ids) == 192L)

rows <- vector("list", length(ids))
for (i in seq_along(ids)) {
   id <- ids[i]
   dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
   p  <- readRDS(file.path(struct_params_dir, paste0(id, "_HBV.rds")))$param
   q  <- tryCatch(as.numeric(TUWmodel::TUWmodel(dt$P_mm, dt$Tmean_C, dt$PET_mm,
                                                param = p)$q),
                  error = function(e) rep(NA_real_, nrow(dt)))
   qc <- q[struct_i_cal]; qv <- q[struct_i_val]
   rows[[i]] <- data.table(
      catchment = id,
      n_cal = sum(!is.na(qc)), n_neg_cal = sum(qc < 0, na.rm = TRUE),
      frac_neg_cal = mean(qc < 0, na.rm = TRUE),
      n_val = sum(!is.na(qv)), n_neg_val = sum(qv < 0, na.rm = TRUE),
      frac_neg_val = mean(qv < 0, na.rm = TRUE),
      neg_mass_cal = -sum(qc[qc < 0], na.rm = TRUE),
      pos_mass_cal = sum(qc[qc > 0], na.rm = TRUE),
      q95_cal = stats::quantile(qc, 0.05, na.rm = TRUE, names = FALSE))
}
d <- rbindlist(rows)
d[, neg_mass_share_cal := neg_mass_cal / pos_mass_cal]
d[, q95_at_or_below_zero := q95_cal <= 0]
setorder(d, -frac_neg_cal)

out <- file.path(struct_res_dir, paste0("audit_negative_hbv", sfx, ".csv"))
fwrite(d, out)

cat("HBV catchments:", nrow(d), "\n")
cat("negative days, calibration window: total", sum(d$n_neg_cal),
    "of", sum(d$n_cal), "days (", round(100 * sum(d$n_neg_cal) / sum(d$n_cal), 3), "% )\n")
cat("negative days, validation window: total", sum(d$n_neg_val),
    "of", sum(d$n_val), "days (", round(100 * sum(d$n_neg_val) / sum(d$n_val), 3), "% )\n")
cat("max catchment fraction (cal):", round(max(d$frac_neg_cal, na.rm = TRUE), 4),
    "| catchments > 5%:", sum(d$frac_neg_cal > 0.05, na.rm = TRUE), "\n")
cat("max catchment fraction (val):", round(max(d$frac_neg_val, na.rm = TRUE), 4),
    "| catchments > 5%:", sum(d$frac_neg_val > 0.05, na.rm = TRUE), "\n")
cat("Q95 at or below zero:", sum(d$q95_at_or_below_zero, na.rm = TRUE), "catchments\n")
cat("written:", out, "\n")
