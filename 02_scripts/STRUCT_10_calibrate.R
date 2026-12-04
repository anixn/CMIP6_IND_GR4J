# STRUCT_10_calibrate.R -- driver for the four-structure calibration.
#
#   Rscript STRUCT_10_calibrate.R [shard] [n_shards]
#
# Runs STRUCT_10_one.R for every catchment of the 192-roster, one process at a
# time per shard. A catchment whose process dies (TUWmodel's kernel faults on a
# small subset of parameter sets) is retried with a new random seed, up to three
# attempts; every retry, skip and failure is written with a reason code.
#
# Outputs
#   01_data/processed/struct/params/<id>_<STRUCT>.rds
#   01_data/processed/struct/struct_calib_summary_shard<k>.csv
#   01_data/processed/logs/STRUCT_10_calibrate_log_shard<k>.txt
#   01_data/processed/logs/STRUCT_10_exclusions_shard<k>.csv

suppressPackageStartupMessages({ library(data.table) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

args    <- commandArgs(trailingOnly = TRUE)
shard   <- suppressWarnings(as.integer(args[1]))
n_shard <- suppressWarnings(as.integer(args[2]))
if (is.na(n_shard) || n_shard < 1L) n_shard <- 1L
tag <- if (is.na(shard)) "all" else as.character(shard)
log_fp <- sprintf(paste0("STRUCT_10_calibrate_log_shard%s", struct_log_suffix, ".txt"), tag)

one_dir <- struct_one_dir
dir.create(one_dir, showWarnings = FALSE)
dir.create(file.path(struct_log_dir, "one"), showWarnings = FALSE)

g4 <- fread(file.path(struct_hyd_dir, "hyd_calib_summary.csv"),
            colClasses = list(character = "id"))
g6 <- fread(file.path(struct_gr6j_dir, "gr6j_calib_summary.csv"),
            colClasses = list(character = "id"))
roster <- sort(intersect(g4[status == "calibrated"]$id,
                         g6[status == "calibrated"]$id))
if (!is.na(shard)) {
   roster <- roster[((seq_along(roster) - 1L) %% n_shard) + 1L == shard]
}
struct_log(sprintf("shard %s: %d catchments", tag, length(roster)), file = log_fp)

fails <- list()
t0 <- Sys.time()

one_script <- c("STRUCT_10_one.R", file.path("02_scripts", "STRUCT_10_one.R"))
one_script <- one_script[file.exists(one_script)][1]
if (is.na(one_script)) stop("STRUCT_10_one.R not found from ", getwd())

for (id in roster) {
   fp <- file.path(one_dir, paste0(id, ".csv"))
   if (file.exists(fp)) next

   ok <- FALSE
   for (k in 1:3) {
      seed <- struct_seed + 1000L * (k - 1L)
      out <- file.path(struct_log_dir, "one",
                       sprintf("%s%s_a%d.out", id, struct_log_suffix, k))
      err <- file.path(struct_log_dir, "one",
                       sprintf("%s%s_a%d.err", id, struct_log_suffix, k))
      status <- suppressWarnings(system2("Rscript", c(one_script, id, seed),
                                         stdout = out, stderr = err, wait = TRUE))
      # the marker is renamed into place by the child; on a busy disk that can
      # land a moment after the process exits, so wait briefly before failing
      for (wait_s in 1:20) {
         if (file.exists(fp)) break
         Sys.sleep(0.1)
      }
      if (identical(as.integer(status), 0L) && file.exists(fp)) {
         ok <- TRUE
         if (k > 1L) {
            struct_log(sprintf("  %s recovered on attempt %d", id, k), file = log_fp)
         }
         break
      }
      struct_log(sprintf("  %s attempt %d failed (status %s)", id, k,
                         as.character(status)), file = log_fp)
   }
   if (!ok) {
      fails[[length(fails) + 1L]] <- data.table(
         module = "STRUCT_10", catchment = id,
         reason_code = "native_fault_after_3_attempts", detail = NA_character_)
   }
   struct_log(sprintf("  %s | %d/%d | elapsed %.1f min", id,
                      match(id, roster), length(roster),
                      as.numeric(difftime(Sys.time(), t0, units = "mins"))),
              file = log_fp)
}

done <- list.files(one_dir, pattern = "\\.csv$", full.names = TRUE)
done <- done[sub("\\.csv$", "", basename(done)) %in% roster]
res <- rbindlist(lapply(done, fread), fill = TRUE)
fwrite(res, file.path(struct_out_dir,
                      sprintf(paste0("struct_calib_summary_shard%s", struct_log_suffix, ".csv"), tag)))

exc <- rbindlist(fails, fill = TRUE)
if (nrow(exc)) {
   fwrite(exc, file.path(struct_log_dir,
                         sprintf(paste0("STRUCT_10_exclusions_shard%s", struct_log_suffix, ".csv"), tag)))
}

struct_log(sprintf("STRUCT_10 shard %s complete: %d rows in %.1f min", tag, nrow(res),
                   as.numeric(difftime(Sys.time(), t0, units = "mins"))),
           file = log_fp)
cat("\nrows:", nrow(res), " failures:", nrow(exc), "\n")
print(res[, .N, by = .(structure, status)])
