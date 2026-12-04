# STRUCT_20_project.R -- projection indicators for every structure on the
# corrected-forcing grid used by DECOMP_10.
#
#   Rscript STRUCT_20_project.R <shard> <n_shards>
#
# Design (single-objective revision, six structures): the decomposition factor
# set is
#   GCM (14/13) x structure (6: GR4J, GR5J, GR6J, HBV, IHACRES, SIMHYD)
# with the EQM `linear` tail policy, three future windows and five indicators.
# Every structure is simulated here from its own parameter set: the earlier
# version reused GR4J/GR6J rows from 01_data/processed/decomp/input_metrics.csv,
# but those two had been calibrated on whole-flow KGE, so the ensemble was not
# on one rule. All six are now calibrated on log-KGE (STRUCT_10_one.R) and
# projected here.
#
# Per-cell arithmetic (14-GCM SSPs): 1 + 13 + 5 + 65 = 84 parameters for 84
# observations, so the design stays saturated and the partition stays exact.
# (13-GCM SSPs: 1 + 12 + 5 + 60 = 78 = 13 x 6.)
#
# Outputs
#   01_data/processed/struct/input_metrics_struct.csv
#   01_data/processed/struct/cache/<id>_proj.rds        (resumable)
#   01_data/processed/logs/STRUCT_20_exclusions.csv
#   01_data/processed/logs/STRUCT_20_log_shard<k>.txt

suppressPackageStartupMessages({
   library(airGR); library(TUWmodel); library(data.table)
})
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

args    <- commandArgs(trailingOnly = TRUE)
shard   <- suppressWarnings(as.integer(args[1]))
n_shard <- suppressWarnings(as.integer(args[2]))
if (is.na(n_shard) || n_shard < 1L) n_shard <- 1L
tag <- if (is.na(shard)) "all" else as.character(shard)
log_fp <- sprintf(paste0("STRUCT_20_log_shard%s", struct_log_suffix, ".txt"), tag)
struct_tail <- Sys.getenv("STRUCT_TAIL", "linear")
tail_tag <- if (identical(struct_tail, "linear")) "" else paste0("_", struct_tail)
proj_cache_dir <- file.path(struct_out_dir, paste0("cache_", struct_objective, tail_tag))
dir.create(proj_cache_dir, recursive = TRUE, showWarnings = FALSE)
struct_structs <- strsplit(
   Sys.getenv("STRUCT_STRUCTURES", "GR4J,GR5J,GR6J,HBV,IHACRES,SIMHYD"),
   ",", fixed = TRUE)[[1]]

## ---- roster: the 192 catchments with all four calibrated structures --------
cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", struct_log_suffix, ".csv")),
             colClasses = list(character = "id"))
# the roster is defined by the parameter files the run will actually use
have_all <- function(id) all(file.exists(file.path(struct_params_dir,
                                                   paste0(id, "_", struct_structs, ".rds"))))
cand <- unique(sub("\\.rds$", "", list.files(struct_params_dir, pattern = "\\.rds$")))
cand <- unique(sub(paste0("_(", paste(struct_structs, collapse = "|"), ")$"), "", cand))
ok_ids <- sort(cand[vapply(cand, have_all, logical(1))])
struct_log(sprintf("parameter sets complete for %d catchments", length(ok_ids)),
           file = sprintf("STRUCT_20_log%s.txt", struct_log_suffix))

base <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
              colClasses = list(character = "catchment"))
arid <- unique(base[, .(id = struct_id(catchment), arid_tercile)])

inv <- fread(file.path(struct_root, "01_data/processed", "qed", "inventory.csv"),
             colClasses = list(character = "id"))
inv[, id := struct_id(id)]
roster <- merge(data.table(id = struct_id(sort(ok_ids))), arid, by = "id", all.x = TRUE)
roster <- merge(roster, inv[, .(id, tier = final_action)], by = "id", all.x = TRUE)
roster <- roster[tier %in% c("tier1", "tier2")]

topo <- fread(file.path(struct_root, "01_data/raw", "camels_ind_forcings",
                        "attributes_csv", "camels_ind_topo.csv"),
              colClasses = list(character = "gauge_id"))
topo[, id := struct_id(gauge_id)]
roster <- merge(roster, unique(topo[, .(id, cwc_lat)]), by = "id", all.x = TRUE)

stopifnot(nrow(roster) > 0, !anyNA(roster$cwc_lat), !anyNA(roster$arid_tercile))

## ---- corrected-forcing inventory: linear policy only -----------------------
pdir <- file.path(struct_ssp_dir, "qm_corrected_linear")
models <- list.dirs(pdir, recursive = FALSE, full.names = FALSE)
grid <- rbindlist(lapply(models, function(m) {
   ssps <- list.dirs(file.path(pdir, m), recursive = FALSE, full.names = FALSE)
   if (!length(ssps)) return(NULL)
   data.table(gcm = m, ssp = ssps)
}))
keep_ssp <- Sys.getenv("STRUCT_SSPS", "")
if (nzchar(keep_ssp)) {
   keep_ssp <- strsplit(keep_ssp, ",", fixed = TRUE)[[1]]
   grid <- grid[ssp %in% keep_ssp]
}
setorder(grid, gcm, ssp)
struct_log(sprintf("forcing grid: %d gcm x ssp combinations, linear policy",
                   nrow(grid)), file = log_fp)

## ---- shard ----------------------------------------------------------------
if (!is.na(shard)) {
   keep <- ((seq_len(nrow(roster)) - 1L) %% n_shard) + 1L == shard
   roster <- roster[keep]
}
# smoke-test switch: one catchment, two model-scenario combinations
if (identical(Sys.getenv("STRUCT_TEST", "0"), "1")) {
   roster <- utils::head(roster, 1L)
   grid <- utils::head(grid, 2L)
}
struct_log(sprintf("shard %s: %d catchments", tag, nrow(roster)), file = log_fp)

keep_dates <- sort(unique(as.Date(unlist(lapply(seq_len(nrow(struct_windows)),
   function(k) seq(struct_windows$warm_start[k], struct_windows$end[k], by = "day"))))))

## ---- main loop -------------------------------------------------------------
excl <- list(); n_excl <- 0L
t_start <- Sys.time()

for (i in seq_len(nrow(roster))) {
   id   <- roster$id[i]
   tier <- roster$tier[i]
   lat  <- roster$cwc_lat[i]
   terc <- roster$arid_tercile[i]

   cache_fp <- file.path(proj_cache_dir, paste0(id, "_proj.rds"))
   if (file.exists(cache_fp)) {
      struct_log(sprintf("catchment %s (%d/%d) cached", id, i, nrow(roster)), file = log_fp)
      next
   }

   par_list <- lapply(struct_structs, function(st)
      tryCatch(readRDS(file.path(struct_params_dir, paste0(id, "_", st, ".rds")))$param,
               error = function(e) NULL))
   names(par_list) <- struct_structs
   if (any(vapply(par_list, is.null, logical(1)))) {
      n_excl <- n_excl + 1L
      excl[[n_excl]] <- data.table(module = "STRUCT_20", catchment = id,
                                   reason_code = "missing_parameters", detail = NA_character_)
      next
   }

   rows <- list(); n_row <- 0L

   for (k in seq_len(nrow(grid))) {
      gcm <- grid$gcm[k]; ssp <- grid$ssp[k]
      key <- paste(id, gcm, ssp)

      f <- tryCatch(struct_forcing(struct_tail, gcm, ssp, tier, id, lat, keep_dates),
                    error = function(e) {
                       n_excl <<- n_excl + 1L
                       excl[[n_excl]] <<- data.table(
                          module = "STRUCT_20", catchment = id,
                          reason_code = "forcing_read_error",
                          detail = paste(key, conditionMessage(e)))
                       NULL
                    })
      if (is.null(f)) next

      for (wd in seq_len(nrow(struct_windows))) {
         w   <- struct_windows[wd]
         sub <- f[date >= w$warm_start & date <= w$end]
         if (nrow(sub) != length(seq(w$warm_start, w$end, by = "day"))) {
            n_excl <- n_excl + 1L
            excl[[n_excl]] <- data.table(module = "STRUCT_20", catchment = id,
                                         reason_code = "forcing_dates_incomplete",
                                         detail = paste(key, w$window))
            next
         }
         if (!identical(sub$date, seq(w$warm_start, w$end, by = "day"))) {
            n_excl <- n_excl + 1L
            excl[[n_excl]] <- data.table(module = "STRUCT_20", catchment = id,
                                         reason_code = "forcing_dates_misaligned",
                                         detail = paste(key, w$window))
            next
         }

         for (st in struct_structs) {
            sim <- tryCatch(struct_run_window(data.table::copy(sub), w, st, par_list[[st]]),
                            error = function(e) {
                               n_excl <<- n_excl + 1L
                               excl[[n_excl]] <<- data.table(
                                  module = "STRUCT_20", catchment = id,
                                  reason_code = "simulation_error",
                                  detail = paste(key, st, w$window, conditionMessage(e)))
                               NULL
                            })
            if (is.null(sim)) next

            vals <- struct_metric_values(sim$qsim, sim$dates)[struct_metrics_vec]
            note <- rep(NA_character_, length(vals))
            na_i <- is.na(vals)
            if (any(na_i)) note[na_i] <- "metric_guard"
            n_row <- n_row + 1L
            rows[[n_row]] <- data.table(
               catchment    = id,
               arid_tercile = terc,
               ssp          = ssp,
               window       = w$window,
               metric       = struct_metrics_vec,
               gcm          = gcm,
               structure    = st,
               tail_policy  = struct_tail,
               value        = round(as.numeric(vals), 6),
               metric_note  = note,
               n_gap_filled = sim$n_gap,
               extrapolation_share = round(sim$n_extrap / (3 * length(sim$qsim)), 6),
               pr_max_mm    = round(max(sub$pr, na.rm = TRUE), 4),
               metric_version = struct_metric_version)
         }
      }
   }

   if (n_row) saveRDS(rbindlist(rows, use.names = TRUE), cache_fp)
   struct_log(sprintf("catchment %s (%d/%d) | rows=%d | elapsed %.1f min",
                      id, i, nrow(roster), n_row,
                      as.numeric(difftime(Sys.time(), t_start, units = "mins"))),
              file = log_fp)
}

## ---- assemble --------------------------------------------------------------
caches <- list.files(proj_cache_dir, pattern = "_proj\\.rds$", full.names = TRUE)
caches <- caches[sub("_proj\\.rds$", "", basename(caches)) %in% roster$id]
dt <- rbindlist(lapply(caches, readRDS), use.names = TRUE)

out_fp <- file.path(struct_out_dir, paste0("input_metrics_struct_shard", tag, struct_log_suffix, tail_tag, ".csv"))
fwrite(dt, out_fp)

if (length(excl)) {
   fwrite(rbindlist(excl, use.names = TRUE, fill = TRUE),
          file.path(struct_log_dir, sprintf(paste0("STRUCT_20_exclusions_shard%s", struct_log_suffix, ".csv"), tag)))
}

cat("\nrows written:", nrow(dt), " -> ", out_fp, "\n")
print(dt[, .N, by = .(structure, ssp)])
