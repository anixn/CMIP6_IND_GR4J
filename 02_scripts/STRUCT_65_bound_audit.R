# STRUCT_65_bound_audit.R -- how many selected parameter values sit at a bound.
#
#   Rscript STRUCT_65_bound_audit.R
#
# Reads the stored parameter sets and checks each free value against the
# published range used in calibration. No model is run. This supplies the
# "at a bound" sentence in the parameter-uncertainty paragraph.
#
# Output: 03_results/struct/audit_param_bounds<suffix>.csv

suppressPackageStartupMessages({ library(data.table); library(airGR) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

gr_bounds <- function(FUN) {
   sr <- airGR::CreateCalibOptions(FUN)$SearchRanges
   list(low = as.numeric(sr[1, ]), up = as.numeric(sr[2, ]))
}
bounds_for <- function(st) {
   switch(st,
      GR4J = gr_bounds(airGR::RunModel_GR4J),
      GR5J = gr_bounds(airGR::RunModel_GR5J),
      GR6J = gr_bounds(airGR::RunModel_GR6J),
      HBV  = list(low = struct_hbv_low[struct_hbv_free],
                  up  = struct_hbv_up[struct_hbv_free]),
      { b <- struct_extra_bounds(st); list(low = as.numeric(b$low), up = as.numeric(b$up)) })
}

cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
ids <- sort(unique(struct_id(cal[status == "calibrated"]$id)))
stopifnot(length(ids) == 192L)

rows <- list(); r <- 0L
for (st in struct_structures) {
   b <- bounds_for(st)
   atb <- 0L; tot <- 0L; n_catch <- 0L
   for (id in ids) {
      p <- readRDS(file.path(struct_params_dir, paste0(id, "_", st, ".rds")))$param
      if (st == "HBV") p <- p[struct_hbv_free]
      if (length(p) != length(b$low)) {
         stop("parameter length mismatch for ", st, " / ", id)
      }
      atb <- atb + sum(abs(p - b$low) < 1e-6 | abs(p - b$up) < 1e-6)
      tot <- tot + length(p)
      n_catch <- n_catch + 1L
   }
   r <- r + 1L
   rows[[r]] <- data.table(structure = st, n_catchment = n_catch,
                           n_value = tot, n_at_bound = atb,
                           pct_at_bound = 100 * atb / tot)
}
d <- rbindlist(rows)
setorder(d, -pct_at_bound)
fwrite(d, file.path(struct_res_dir, paste0("audit_param_bounds", sfx, ".csv")))
print(d, digits = 1)
cat("range:", round(min(d$pct_at_bound), 1), "--", round(max(d$pct_at_bound), 1), "%\n")
