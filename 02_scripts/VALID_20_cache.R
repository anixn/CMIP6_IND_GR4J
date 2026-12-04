# VALID_20_cache.R -- compact forcing cache for the V2 perfect-model test
# ---------------------------------------------------------------------------
# The raw historical aggregates are 472 x 12,418 wide CSVs (66 files). This
# script reduces them to the 78-catchment V2 roster and caches one RDS per
# model, plus one per truth model holding its EQM-corrected series.
#
# Usage:  Rscript VALID_20_cache.R [n_workers]
# ---------------------------------------------------------------------------

args <- commandArgs(trailingOnly = TRUE)
n_workers <- if (length(args) >= 1L) as.integer(args[1]) else 4L

# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("VALID_00_setup.R", file.path("02_scripts", "VALID_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
suppressMessages(library(data.table))

raw_dir   <- file.path(valid_root, "01_data/processed")
cache_dir <- file.path(valid_dir, "v2", ".v2_raw")
dir.create(cache_dir, recursive = TRUE, showWarnings = FALSE)

qm_corr_dir <- file.path(valid_root, "01_data/processed", "qed", "qm_corrected")
inv_fp      <- file.path(valid_root, "01_data/processed", "qed", "inventory.csv")
wide_fp     <- file.path(valid_root, "01_data/processed", "lowflow",
                         "lowflow_metrics_wide.csv")

v2_truths <- c("NorESM2-MM", "INM-CM4-8", "MIROC-ES2L")
vars      <- c("pr", "tasmax", "tasmin")

## ---- roster: the 78-catchment H1 composite roster --------------------------
wide <- data.table::fread(wide_fp, colClasses = list(character = "catchment"))
kept <- c("logNSE", "lf_volume_bias", "dry_spell_bias", "mam7_bias")
wide[, n_ok := rowSums(!is.na(.SD)), .SDcols = kept]
roster <- sort(unique(wide[n_ok == length(kept)]$catchment))
valid_claim_n(length(roster), "h1_composite", "V2 roster (H1 composite)")

inv <- data.table::fread(inv_fp, colClasses = list(character = "id"))
tier_of <- setNames(inv$final_action, inv$id)

models <- sort(unique(wide$model))
cat("roster:", length(roster), "| models:", length(models), "\n")

## ---- date grid -------------------------------------------------------------
dates <- seq(as.Date("1981-01-01"), as.Date("2014-12-31"), by = "day")
cat("date grid:", length(dates), "days\n")

## ---- one raw aggregate file -> roster matrix -------------------------------
read_agg <- function(model, v) {
   fp <- file.path(raw_dir, sprintf("agg_%s_%s.csv", v, model))
   if (!file.exists(fp)) stop("missing aggregate: ", fp)
   dt <- data.table::fread(fp)
   ids <- sprintf("%05d", as.integer(dt[[1]]))
   dt[, (1L) := NULL]
   keep <- match(roster, ids)
   if (anyNA(keep)) stop("roster ids absent from ", basename(fp))
   m <- as.matrix(dt[keep])
   # column names are yyyymmdd; verify they line up with the date grid
   dn <- as.Date(names(dt), format = "%Y%m%d")
   if (anyNA(dn)) stop("unparseable date columns in ", basename(fp))
   idx <- match(dates, dn)
   if (anyNA(idx)) stop("date grid does not cover ", basename(fp))
   m[, idx, drop = FALSE]
}

## ---- truth corrected series (tier-aware) ----------------------------------
read_truth <- function(truth, v) {
   m <- matrix(NA_real_, nrow = length(roster), ncol = length(dates))
   for (i in seq_along(roster)) {
      id <- roster[i]
      fp <- file.path(qm_corr_dir, truth, tier_of[[id]], paste0(id, "_", v, ".csv"))
      if (!file.exists(fp)) stop("missing corrected series: ", fp)
      dt <- data.table::fread(fp, select = c("date", "corrected_value"))
      idx <- match(dates, as.Date(dt$date))
      m[i, ] <- dt$corrected_value[idx]
   }
   m
}

## ---- driver ----------------------------------------------------------------
jobs <- list()
for (m in models) for (v in vars) jobs[[length(jobs) + 1L]] <-
   list(kind = "raw", model = m, var = v)
for (t in v2_truths) for (v in vars) jobs[[length(jobs) + 1L]] <-
   list(kind = "truth", model = t, var = v)

todo <- Filter(function(j) {
   !file.exists(file.path(cache_dir, sprintf("%s_%s_%s.rds",
      j$kind, j$model, j$var)))
}, jobs)
cat("cache jobs:", length(jobs), "| to build:", length(todo),
    "| workers:", n_workers, "\n")

if (length(todo)) {
   cl <- parallel::makeCluster(min(n_workers, length(todo)), type = "PSOCK")
   on.exit(parallel::stopCluster(cl), add = TRUE)
   parallel::clusterEvalQ(cl, suppressMessages(library(data.table)))
   parallel::clusterExport(cl, c("read_agg", "read_truth", "roster", "dates",
                                 "raw_dir", "qm_corr_dir", "tier_of", "cache_dir"),
                           envir = environment())
   t0 <- Sys.time()
   parallel::parLapply(cl, todo, function(j) {
      m <- if (j$kind == "raw") read_agg(j$model, j$var) else read_truth(j$model, j$var)
      saveRDS(list(roster = roster, dates = dates, mat = m),
              file.path(cache_dir, sprintf("%s_%s_%s.rds", j$kind, j$model, j$var)))
      invisible(TRUE)
   })
   cat("built", length(todo), "caches in",
       round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")
}

## ---- integrity report ------------------------------------------------------
for (f in list.files(cache_dir, pattern = "\\.rds$")) {
   x <- readRDS(file.path(cache_dir, f))
   if (!identical(x$roster, roster) || !identical(x$dates, dates))
      stop("cache misaligned: ", f)
}
cat("caches verified:", length(list.files(cache_dir, pattern = "\\.rds$")), "\n")

# observed discharge for the roster, cached once
obs_fp <- file.path(cache_dir, "obs_q.rds")
if (!file.exists(obs_fp)) {
   obs <- matrix(NA_real_, nrow = length(roster), ncol = length(dates))
   for (i in seq_along(roster)) {
      dt <- data.table::fread(file.path(valid_root, "01_data/processed", "hyd",
                                        "model_inputs",
                                        paste0(roster[i], "_obs.csv")),
                              select = c("date", "Qobs_mm"))
      obs[i, ] <- dt$Qobs_mm[match(dates, as.Date(dt$date))]
   }
   saveRDS(obs, obs_fp)
   cat("observed Q cached\n")
}
cat("V2 cache complete:", format(Sys.time()), "\n")
