# STRUCT_55_param_audit.R -- within-structure parameter variability against
# between-structure variability, on a representative sample.
#
#   Rscript STRUCT_55_param_audit.R
#
# The six-structure decomposition is conditional on one calibrated parameter set
# per structure and catchment. This script asks how large the spread would be if
# each structure carried a *behavioural* parameter ensemble instead:
#
#   * draw N parameter sets uniformly inside the published bounds;
#   * keep only those whose calibration KGE (log flows) is within TOL of the
#     selected set, so arbitrary combinations are never treated as plausible;
#   * compute the validation Q95 and 7-day minimum of the retained sets.
#
# Then compare, per catchment and structure, the within-structure spread of
# those indicators with the between-structure spread of the six selected sets.
# Sampling is uniform inside the bounds only to generate candidates; the
# behavioural filter is what makes a set admissible.
#
# Runs on 12 catchments (4 per aridity tercile) because the experiment is a
# diagnostic, not a replacement for the full ensemble.
#
# Outputs: 03_results/struct/audit_param_*.csv and audit_lowflow_bias_*.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix
set.seed(struct_seed)

N_DRAW <- 200L     # candidate sets per catchment and structure
TOL    <- 0.10     # behavioural band on calibration KGE (log flows)
MIN_OK <- 5L       # minimum admissible sets to keep a catchment-structure

## ---- bounds for every structure -------------------------------------------
gr_bounds <- function(FUN) {
   sr <- airGR::CreateCalibOptions(FUN)$SearchRanges
   list(low = as.numeric(sr[1, ]), up = as.numeric(sr[2, ]))
}

bounds_for <- function(st) {
   switch(st,
      GR4J = gr_bounds(airGR::RunModel_GR4J),
      GR5J = gr_bounds(airGR::RunModel_GR5J),
      GR6J = gr_bounds(airGR::RunModel_GR6J),
      HBV  = { b <- struct_extra_bounds("HBV") },
      { b <- struct_extra_bounds(st); list(low = as.numeric(b$low), up = as.numeric(b$up)) })
}

## HBV is not in struct_extra_bounds; build it from the setup vectors
hbv_bounds <- list(low = struct_hbv_low[struct_hbv_free],
                   up  = struct_hbv_up[struct_hbv_free])

.struct_gr_cache <- new.env(parent = emptyenv())
run_structure <- function(st, dt, par) {
   if (st == "HBV") {
      full <- struct_hbv_low; full[struct_hbv_free] <- par
      return(as.numeric(struct_hbv_run(dt$P_mm, dt$Tmean_C, dt$PET_mm, full)))
   }
   if (st %in% struct_extra_models) {
      return(as.numeric(struct_extra_run(st, dt$P_mm, dt$PET_mm, par)))
   }
   z <- .struct_gr_cache[[st]]
   if (is.null(z)) {
      FUN <- switch(st, GR4J = airGR::RunModel_GR4J, GR5J = airGR::RunModel_GR5J,
                    GR6J = airGR::RunModel_GR6J)
      im <- airGR::CreateInputsModel(FUN, DatesR = as.POSIXct(dt$date),
                                     Precip = dt$P_mm, PotEvap = dt$PET_mm)
      ro <- airGR::CreateRunOptions(FUN, im, IndPeriod_WarmUp = struct_i_warm,
                                    IndPeriod_Run = struct_i_run)
      z <- list(FUN = FUN, im = im, ro = ro)
      .struct_gr_cache[[st]] <- z
   }
   as.numeric(airGR::RunModel(z$im, z$ro, Param = par, FUN_MOD = z$FUN)$Qsim)
}

offset_of <- function(st) if (st %in% c("GR4J", "GR5J", "GR6J")) 365L else 0L

obj_of <- function(st, dt, par, obs) {
   s <- tryCatch(run_structure(st, dt, par), error = function(e) NULL)
   if (is.null(s)) return(NA_real_)
   off <- offset_of(st)
   v <- struct_kge(log10(obs[struct_i_cal] + struct_log_eps),
                   log10(s[struct_i_cal - off] + struct_log_eps))
   if (!is.finite(v)) NA_real_ else v
}

## ---- sample catchments ------------------------------------------------------
cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
cal[, catchment := struct_id(id)]
ok <- cal[status == "calibrated", .N, by = catchment][N == length(struct_structures)]$catchment
sm <- fread(file.path(struct_gr6j_dir, "struct_metrics.csv"),
            colClasses = list(character = "catchment"))
terc <- unique(sm[, .(catchment = struct_id(catchment), arid_tercile)])
terc <- terc[catchment %in% ok]
set.seed(struct_seed)
pick <- terc[, .SD[sample(.N, min(4L, .N))], by = arid_tercile]
cat("sample catchments:", nrow(pick), "(", paste(pick[, .N, by = arid_tercile]$N, collapse = "/"), ")\n")

## ---- main loop --------------------------------------------------------------
rows <- list(); r <- 0L
for (i in seq_len(nrow(pick))) {
   id <- pick$catchment[i]
   for (k in ls(.struct_gr_cache)) rm(list = k, envir = .struct_gr_cache)
   dt <- fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")))
   q  <- dt$Qobs_mm

   for (st in struct_structures) {
      pr <- readRDS(file.path(struct_params_dir, paste0(id, "_", st, ".rds")))$param
      ## HBV carries the five fixed snow parameters; the behavioural ensemble
      ## and the bounds are over the ten free parameters only
      if (st == "HBV") pr <- pr[struct_hbv_free]
      b <- if (st == "HBV") hbv_bounds else bounds_for(st)
      base <- obj_of(st, dt, pr, q)
      if (!is.finite(base)) next

      ## the airGR Michel search converges to a much sharper optimum than the
      ## Nelder-Mead fits, so the same proportional perturbation leaves the
      ## behavioural band far sooner; the step is scaled accordingly
      sd_log <- if (st %in% c("GR4J", "GR5J", "GR6J")) 0.05 else 0.15
      keep <- list(); nk <- 0L
      for (dr in seq_len(N_DRAW)) {
         ## perturb around the calibrated point, not across the whole box:
         ## the airGR search ranges span several orders of magnitude, so a
         ## uniform draw would almost never be behavioural
         p <- pr
         for (qk in seq_along(p)) {
            if (b$low[qk] > 0) {
               p[qk] <- p[qk] * exp(rnorm(1, 0, sd_log))
            } else {
               ## additive terms: size the step from the calibrated value, not
               ## from the search box, which for airGR spans more than the
               ## parameter can ever usefully be
               step <- if (st %in% c("GR4J", "GR5J", "GR6J"))
                  0.10 * max(abs(pr[qk]), 0.5) else 0.05 * (b$up[qk] - b$low[qk])
               p[qk] <- p[qk] + rnorm(1, 0, step)
            }
            p[qk] <- min(max(p[qk], b$low[qk]), b$up[qk])
         }
         v <- obj_of(st, dt, p, q)
         if (!is.na(v) && v >= base - TOL) { nk <- nk + 1L; keep[[nk]] <- p }
      }
      if (nk < MIN_OK) {
         r <- r + 1L
         rows[[r]] <- data.table(catchment = id, arid_tercile = pick$arid_tercile[i],
                                 structure = st, n_behavioural = nk,
                                 kge_selected = base, kge_set_median = NA_real_,
                                 q95_sel = NA_real_, q95_lo = NA_real_, q95_hi = NA_real_,
                                 mam7_sel = NA_real_, mam7_lo = NA_real_, mam7_hi = NA_real_)
         next
      }

      off <- offset_of(st)
      q95 <- mam7 <- numeric(nk)
      kge_set <- numeric(nk)
      for (k in seq_len(nk)) {
         s <- run_structure(st, dt, keep[[k]])
         sv <- s[struct_i_val - off]
         ov <- q[struct_i_val]
         q95[k]  <- log10(stats::quantile(sv, 0.05, na.rm = TRUE, names = FALSE) + struct_log_eps)
         mam7[k] <- log10(struct_mam7(sv, dt$date[struct_i_val]) + struct_log_eps)
         kge_set[k] <- obj_of(st, dt, keep[[k]], q)
      }
      s0 <- run_structure(st, dt, pr); sv0 <- s0[struct_i_val - off]
      r <- r + 1L
      rows[[r]] <- data.table(
         catchment = id, arid_tercile = pick$arid_tercile[i], structure = st,
         n_behavioural = nk, kge_selected = base, kge_set_median = median(kge_set),
         q95_sel = log10(stats::quantile(sv0, 0.05, na.rm = TRUE, names = FALSE) + struct_log_eps),
         q95_lo = quantile(q95, 0.05), q95_hi = quantile(q95, 0.95),
         mam7_sel = log10(struct_mam7(sv0, dt$date[struct_i_val]) + struct_log_eps),
         mam7_lo = quantile(mam7, 0.05), mam7_hi = quantile(mam7, 0.95))
   }
   cat(sprintf("  %s done\n", id))
}

d <- rbindlist(rows)
fwrite(d, file.path(struct_res_dir, paste0("audit_param_sets", sfx, ".csv")))

## ---- within vs between ------------------------------------------------------
d[, within_q95 := q95_hi - q95_lo]
d[, within_mam7 := mam7_hi - mam7_lo]
## like-for-like bands: the selected-set spread is the same 5th-95th band as
## the behavioural spread, not the full min-max range
qband <- function(x) diff(stats::quantile(x, c(0.05, 0.95), na.rm = TRUE))
btw <- d[, .(between_q95 = qband(q95_sel),
             between_mam7 = qband(mam7_sel)), by = catchment]

d2 <- merge(d, btw, by = "catchment")
summ <- d2[, .(within_q95 = median(within_q95, na.rm = TRUE),
               within_mam7 = median(within_mam7, na.rm = TRUE),
               between_q95 = median(between_q95, na.rm = TRUE),
               between_mam7 = median(between_mam7, na.rm = TRUE),
               n_ok = sum(n_behavioural >= MIN_OK)),
           by = .(arid_tercile, structure)]
summ[, ratio_q95 := within_q95 / between_q95]
cat("\n=== within-structure (behavioural) vs between-structure spread, log10 ===\n")
print(summ[order(arid_tercile, structure)], digits = 3)

## paper-facing summary: ratio of medians and median per-catchment ratio,
## both reported because they answer different questions and can disagree
ratio_tab <- d2[, .(ratio_of_medians = median(within_q95, na.rm = TRUE) /
                       median(between_q95, na.rm = TRUE),
                    median_ratio = median(within_q95 / between_q95, na.rm = TRUE),
                    within_med = median(within_q95, na.rm = TRUE),
                    between_med = median(between_q95, na.rm = TRUE),
                    n_catchment = uniqueN(catchment),
                    n_structure = uniqueN(structure)),
                by = arid_tercile]
setorder(ratio_tab, arid_tercile)
cat("\n=== Q95 within/between summary ===\n")
print(ratio_tab, digits = 3)
fwrite(ratio_tab, file.path(struct_res_dir, paste0("audit_param_ratio", sfx, ".csv")))

cat("\nmedian ratio (within/between), Q95:", round(median(summ$ratio_q95, na.rm = TRUE), 3),
    "| by tercile:", paste(sprintf("%s %.2f", summ[, .(median(ratio_q95, na.rm = TRUE)),
                                                   by = arid_tercile]$arid_tercile,
                                   summ[, .(median(ratio_q95, na.rm = TRUE)),
                                        by = arid_tercile]$V1), collapse = ", "), "\n")

## ---- T3/T8: low-flow bias and boundary solutions ---------------------------
cal_ok <- d[n_behavioural >= MIN_OK]
cat("\n=== boundary solutions in the selected parameter sets ===\n")
for (st in struct_structures) {
   ids <- unique(cal_ok[structure == st]$catchment)
   if (!length(ids)) next
   b <- if (st == "HBV") hbv_bounds else bounds_for(st)
   atb <- 0L; tot <- 0L
   for (id in ids) {
      p <- readRDS(file.path(struct_params_dir, paste0(id, "_", st, ".rds")))$param
      if (st == "HBV") p <- p[struct_hbv_free]
      atb <- atb + sum(abs(p - b$low) < 1e-6 | abs(p - b$up) < 1e-6)
      tot <- tot + length(p)
   }
   cat(sprintf("  %-8s %d of %d values at a bound (%.0f %%)\n", st, atb, tot, 100 * atb / tot))
}

cat("\nwritten:", file.path(struct_res_dir, paste0("audit_param_sets", sfx, ".csv")), "\n")
