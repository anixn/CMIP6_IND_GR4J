# STRUCT_05_skill_table.R -- historical skill of the four structures on the
# 192-catchment roster (validation window 2001-2014), the table the paper uses
# to show that the ensemble members are comparably competent before their
# projection divergence is interpreted.
#
#   Rscript STRUCT_05_skill_table.R
#
# Reads whatever the current STRUCT_OBJECTIVE wrote: for the log objective the
# GR4J/GR6J rows come from STRUCT_10_airgr_log.R and the GR5J/HBV rows from
# STRUCT_10_one.R; for the whole-flow objective GR4J/GR6J come from the
# historical DECOMP/GR6J outputs.
#
# Output: 01_data/processed/struct/skill_by_structure<suffix>.csv
#         01_data/processed/struct/skill_by_structure_tercile<suffix>.csv

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

sm <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
            colClasses = list(character = "catchment"))
terc <- unique(sm[, .(catchment = struct_id(catchment), arid_tercile)])

collect <- function(...) {
   d <- rbindlist(list(...), fill = TRUE)
   d[status == "calibrated",
     .(catchment = struct_id(id), structure, kge = as.numeric(kge_valid),
       lognse = as.numeric(lognse_valid))]
}

one_files <- list.files(struct_one_dir, pattern = "\\.csv$", full.names = TRUE)
sk <- rbindlist(lapply(one_files, fread), fill = TRUE)

if (struct_objective == "log") {
   air <- list.files(struct_out_dir,
                     pattern = "^struct_calib_summary_airgrlog_shard.*\\.csv$",
                     full.names = TRUE)
   air <- rbindlist(lapply(air, fread), fill = TRUE)
   sk <- rbind(sk, air, fill = TRUE)
} else {
   g4 <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
               colClasses = list(character = "id"))
   g4[, structure := "GR4J"]
   g6 <- fread(file.path(struct_gr6j_dir, "gr6j_calib_summary.csv"),
               colClasses = list(character = "id"))
   g6[, structure := "GR6J"]
   sk <- rbind(sk, g4, g6, fill = TRUE)
   ln <- sm[window == "valid" & metric == "logNSE",
            .(id = catchment, structure, lognse = as.numeric(value), status = "calibrated")]
   sk <- rbind(sk, ln, fill = TRUE)
}

sk <- collect(sk)
sk <- unique(sk, by = c("catchment", "structure"))
sk <- merge(sk, terc, by = "catchment")
sk[, arid_tercile := factor(arid_tercile, levels = c("dry", "intermediate", "wet"))]
setorder(sk, structure, catchment)

sfx <- struct_log_suffix
fwrite(sk, file.path(struct_out_dir, paste0("skill_by_structure", sfx, ".csv")))

tab <- sk[, .(n = sum(!is.na(kge)),
              KGE_median = median(kge, na.rm = TRUE),
              KGE_q25 = quantile(kge, 0.25, na.rm = TRUE),
              KGE_q75 = quantile(kge, 0.75, na.rm = TRUE),
              share_KGE_gt_0.3 = mean(kge > 0.3, na.rm = TRUE),
              logNSE_median = median(lognse, na.rm = TRUE),
              share_logNSE_pos = mean(lognse > 0, na.rm = TRUE)),
          by = structure][order(structure)]
fwrite(tab, file.path(struct_out_dir, paste0("skill_table", sfx, ".csv")))

by_terc <- dcast(sk, structure ~ arid_tercile,
                 value.var = "kge", fun.aggregate = function(x) median(x, na.rm = TRUE))
fwrite(by_terc, file.path(struct_out_dir,
                          paste0("skill_by_structure_tercile", sfx, ".csv")))

cat("=== validation skill (2001-2014) ===\n")
print(tab[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)])
cat("\n=== median KGE by tercile ===\n")
print(by_terc[, lapply(.SD, function(x) if (is.numeric(x)) round(x, 3) else x)])
cat("\n=== median logNSE by tercile ===\n")
print(dcast(sk, structure ~ arid_tercile, value.var = "lognse",
            fun.aggregate = function(x) round(median(x, na.rm = TRUE), 3)))
cat("\n=== Spearman rank agreement of logNSE between structures ===\n")
w <- dcast(sk, catchment ~ structure, value.var = "lognse")
print(round(cor(w[, -1], use = "pairwise.complete.obs", method = "spearman"), 2))
