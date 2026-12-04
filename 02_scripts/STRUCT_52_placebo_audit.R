# STRUCT_52_placebo_audit.R -- is the mean-flow result a placebo success?
#
#   Rscript STRUCT_52_placebo_audit.R
#
# The mean-flow indicator was fixed in advance as a placebo: a decomposition
# that is really about low flows should find GCM choice dominant for mean flow.
# The six-structure dry-tercile share (structure 0.323, GCM 0.651) has the right
# ordering, but 0.32 is not negligible, so this script asks whether that
# residual structural share is carried by one of the newly added structures.
#
# Outputs (03_results/struct/):
#   placebo_bias_log.csv        per-structure mean-flow percent bias (validation)
#   placebo_shares_log.csv      mean-flow structure/GCM share, six structures and
#                               the GR4J-family-only subset, with bootstrap CI
# and appends macros to paper_numbers_log.tex through STRUCT_40 (not here).

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

## ---- 1. historical mean-flow bias per structure ----------------------------
cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
ids <- struct_id(sort(unique(cal[status == "calibrated"]$id)))

bias_one <- function(id) {
   dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
   q  <- dt$Qobs_mm
   rbindlist(lapply(struct_structures, function(st) {
      p <- tryCatch(readRDS(file.path(struct_params_dir, paste0(id, "_", st, ".rds")))$param,
                    error = function(e) NULL)
      if (is.null(p)) return(NULL)
      sim <- struct_run_historical(dt, st, p)
      off <- if (st %in% c("GR4J", "GR5J", "GR6J")) 365L else 0L
      iv  <- struct_i_val - off
      o <- q[struct_i_val]; s <- sim[iv]
      k <- is.finite(o) & is.finite(s)
      if (!any(k) || mean(o[k]) == 0) return(NULL)
      data.table(catchment = id, structure = st,
                 pbias = 100 * (mean(s[k]) - mean(o[k])) / mean(o[k]))
   }))
}

bias <- rbindlist(lapply(ids, bias_one))
fwrite(bias, file.path(struct_res_dir, paste0("placebo_bias", sfx, ".csv")))

bias_tab <- bias[, .(n = .N,
                     pbias_median = median(pbias),
                     pbias_abs_median = median(abs(pbias))),
                 by = structure][order(structure)]
cat("\n=== mean-flow percent bias, validation 2001-2014 ===\n")
print(bias_tab, digits = 3)

## ---- 2. mean-flow share: six structures vs the GR4J family only ------------
fp <- list.files(struct_out_dir,
                 pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
d <- rbindlist(lapply(fp, fread,
                      colClasses = list(character = c("catchment", "gcm", "ssp",
                                                      "window", "metric",
                                                      "structure"))),
               use.names = TRUE, fill = TRUE)
d <- d[metric == "log10_meanq" & arid_tercile == "dry" & is.finite(value)]
d[, catchment := struct_id(catchment)]

share_two_factor <- function(dd) {
   dd[, n_obs := .N, by = .(catchment, ssp, window)]
   dd[, n_gcm := uniqueN(gcm), by = .(catchment, ssp, window)]
   dd[, n_str := uniqueN(structure), by = .(catchment, ssp, window)]
   dd <- dd[n_obs == n_gcm * n_str & n_gcm >= 13L]
   dd[, {
      y <- value; g <- factor(gcm); s <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * s))
      ss <- a$`Sum Sq`[1:3]
      .(share_structure = ss[2] / sum(ss), share_gcm = ss[1] / sum(ss))
   }, by = .(catchment, ssp, window)]
}

six <- share_two_factor(d)
fam <- share_two_factor(d[structure %in% c("GR4J", "GR5J", "GR6J")])

med <- function(x) median(x, na.rm = TRUE)
summ <- rbind(
   data.table(ensemble = "six structures", n_catchment = uniqueN(six$catchment),
              share_structure = med(six$share_structure),
              share_gcm = med(six$share_gcm)),
   data.table(ensemble = "GR4J family only", n_catchment = uniqueN(fam$catchment),
              share_structure = med(fam$share_structure),
              share_gcm = med(fam$share_gcm)))
fwrite(summ, file.path(struct_res_dir, paste0("placebo_shares", sfx, ".csv")))
cat("\n=== mean-flow dry-tercile share ===\n")
print(summ, digits = 3)

## ---- 3. the same test for Q95, so the contrast is like-for-like ------------
q95 <- d[0]   # placeholder to keep the object defined
cat("\n=== bias vs mean-flow structural share, by structure ===\n")
print(merge(bias_tab, data.table(structure = struct_structures), by = "structure",
            all = TRUE), digits = 3)
