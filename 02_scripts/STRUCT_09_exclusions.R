# STRUCT_09_exclusions.R -- the upstream half of the roster log.
#
#   Rscript STRUCT_09_exclusions.R
#
# STRUCT_10 calibrates only catchments that are calibrated in both the GR4J
# (HYD) and GR6J chains. The catchments removed before STRUCT_10 starts were
# never written by the STRUCT driver, so its exclusion log contained only
# calibration failures. This script derives the upstream exclusions from the
# two summary files that own the statuses and writes one log with a reason code.
#
# Output: 01_data/processed/logs/STRUCT_10_exclusions.csv
#   module, catchment, reason_code, detail

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

g4 <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
            colClasses = list(character = "id"))
g6 <- fread(file.path(struct_gr6j_dir, "gr6j_calib_summary.csv"),
            colClasses = list(character = "id"))
stopifnot(uniqueN(g4$id) == 242L, uniqueN(g6$id) == 242L)

ids242 <- sort(unique(g4$id))
ids192 <- intersect(g4[status == "calibrated"]$id, g6[status == "calibrated"]$id)
stopifnot(length(ids192) == 192L)
skip <- setdiff(ids242, ids192)

reason_of <- function(x) {
   s4 <- unname(g4s[x])
   s6 <- unname(g6s[x])
   if (!identical(s4, "calibrated")) return(s4)
   if (!identical(s6, "calibrated")) return(paste0("gr6j_", s6))
   "not_in_both_rosters"
}
detail_of <- function(x, reason) {
   if (grepl("3650", reason)) {
      "calibration window 1982-2000; fewer than 3650 valid discharge days"
   } else {
      NA_character_
   }
}
g4s <- setNames(g4$status, g4$id)
g6s <- setNames(g6$status, g6$id)

exc <- data.table(catchment = skip)
exc[, reason_code := vapply(catchment, reason_of, character(1))]
exc[, detail := vapply(seq_len(.N), function(i) detail_of(catchment[i], reason_code[i]),
                       character(1))]
exc[, module := "STRUCT_10"]
setcolorder(exc, c("module", "catchment", "reason_code", "detail"))

stopifnot(nrow(exc) == 50L, all(nzchar(exc$reason_code)))

out <- file.path(struct_log_dir, "STRUCT_10_exclusions.csv")
fwrite(exc, out)
cat("written", out, "| rows", nrow(exc), "\n")
print(exc[, .N, by = reason_code])
