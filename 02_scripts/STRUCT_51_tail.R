# STRUCT_51_tail.R -- EQM tail-policy sensitivity on the identical ensemble.
#
#   Rscript STRUCT_51_tail.R
#
# The decomposition is run with the `linear` tail policy. The EQM also has a
# `constant` tail policy (out-of-range values clamped to the boundary instead of
# extended), and the correction's tail design is a documented sensitivity of
# quantile mapping (Cannon et al. 2015; ThemeBl et al. 2012). This script asks
# whether that choice changes the structure share, holding everything else
# fixed: same catchments, same two GR-family structures (GR4J, GR6J), same log
# calibration, same windows, same indicators.
#
# Two structures, not six, on purpose. The GR4J/GR6J pair isolates the tail
# design: with six structures the two policies would also change how the
# independent members behave, and the comparison would no longer be one factor.
#
# Inputs
#   01_data/processed/struct/input_metrics_struct_shard*_log.csv           (linear)
#   01_data/processed/struct/input_metrics_struct_shard*_log_constant.csv  (clamped)
# Output
#   03_results/struct/tail_policy_log.csv

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

sfx <- struct_log_suffix
read_shards <- function(tag) {
   fp <- list.files(struct_out_dir,
                    pattern = paste0("^input_metrics_struct_shard.*", sfx, tag, "\\.csv$"),
                    full.names = TRUE)
   if (!length(fp)) return(NULL)
   rbindlist(lapply(fp, fread,
                    colClasses = list(character = c("catchment", "gcm", "ssp",
                                                    "window", "metric",
                                                    "structure", "tail_policy"))),
             use.names = TRUE, fill = TRUE)
}

lin <- read_shards("")
con <- read_shards("_constant")
cap <- read_shards("_cap500")
if (is.null(lin)) stop("linear input metrics missing")
if (is.null(con)) {
   message("constant tail arm missing: skipping the clamp comparison; ",
           "run the constant side-run (README, manuscript-specific side-runs) ",
           "to reproduce \\tailPP")
   quit(save = "no", status = 0L)
}

pair <- c("GR4J", "GR6J")
share_two <- function(d) {
   d <- d[structure %in% pair & is.finite(value)]
   d[, n_str := uniqueN(structure), by = .(catchment, metric, ssp, window)]
   d <- d[n_str == length(pair)]
   d[, {
      y <- value; g <- factor(gcm); s <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * s))
      ss <- a$`Sum Sq`[1:3]
      .(share_structure = ss[2] / sum(ss))
   }, by = .(catchment, arid_tercile, metric, ssp, window, tail_policy)]
}

res <- rbind(share_two(lin), share_two(con))
if (!is.null(cap)) res <- rbind(res, share_two(cap))
low <- c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days")
tp <- res[metric %in% low & arid_tercile == "dry",
          .(share = median(share_structure, na.rm = TRUE)),
          by = .(tail_policy, metric)]
tp <- dcast(tp, metric ~ tail_policy, value.var = "share")
tp[, diff_pp := (linear - constant) * 100]
setorder(tp, metric)
fwrite(tp, file.path(struct_res_dir, paste0("tail_policy", sfx, ".csv")))
if (!is.null(cap)) {
   tp[, diff_cap_pp := (cap500 - linear) * 100]
   fwrite(tp[, .(metric, linear, cap500, diff_cap_pp)],
          file.path(struct_res_dir, paste0("tail_policy_cap", sfx, ".csv")))
   cat("\n=== dry-tercile structure share, GR4J/GR6J, 500 vs 1000 mm/d cap ===\n")
   print(tp[, .(metric, linear, cap500, diff_cap_pp)], digits = 3)
}

cat("\n=== dry-tercile structure share, GR4J/GR6J, by EQM tail policy ===\n")
print(tp, digits = 3)
cat("\nmax |change|:", formatC(max(abs(tp$diff_pp), na.rm = TRUE), format = "f", digits = 2),
    "percentage points\n")
