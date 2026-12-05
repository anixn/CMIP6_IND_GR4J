# STRUCT_00_setup.R -- shared configuration for the four-structure
# structural-uncertainty analysis (single-objective revision).
#
# The revision replaces the four-objective design with ONE objective:
#   how much of projected low-flow uncertainty is attributable to hydrological
#   model STRUCTURE rather than to GCM choice, and does that share follow an
#   aridity gradient?
#
# Structures: GR4J, GR5J, GR6J (airGR) + HBV (TUWmodel::TUWmodel).
# Everything else (windows, metrics, PET, forcing pipeline) is inherited
# unchanged from HYD_00 / DECOMP_10 so the new analysis is additive: no
# executed result file is modified.
#
# Conventions used here
#   - calibration 1982-2000 (warm-up 1981), validation 2001-2014
#   - Oudin PET, identical for every structure
#   - projection windows 2021-2040, 2041-2060, 2082-2100 (2061-2080 absent)
#   - five projection indicators, identical definitions to DECOMP_10 (v1_proj)
#   - seed 20261118 for every bootstrap (project-wide default)

options(width = 120)

## ---- locations -------------------------------------------------------------
## Root is resolved from the git marker, never typed (toolkit R3).
source(c("project_root.R", file.path("02_scripts", "project_root.R"))[
   file.exists(c("project_root.R", file.path("02_scripts", "project_root.R")))][1])

struct_root       <- project_root()
# Shared periods and seed: one authoritative source (toolkit R3).
source(project_file("project_config.R"))
struct_hyd_dir    <- file.path(struct_root, "01_data/processed", "hyd")
struct_gr6j_dir   <- file.path(struct_root, "01_data/processed", "gr6j")
# bulk: per-catchment caches, parameter sets, per-cell tables (git-ignored)
struct_out_dir    <- file.path(struct_root, "01_data/processed", "struct")
# results: the aggregate tables the paper cites, and its numbers file
struct_res_dir    <- file.path(struct_root, "03_results", "struct")
# calibration objective: "kge" (whole-flow, the historical GR4J/GR6J choice) or
# "log" (KGE on log-transformed flows, the low-flow-aware choice). The paper's
# primary ensemble uses "log": a low-flow decomposition whose ensemble members
# were calibrated on whole-flow KGE compares structures on a quantity none of
# them was fitted to, and a model that dries out completely then dominates the
# partition by failing rather than by differing.
struct_objective  <- Sys.getenv("STRUCT_OBJECTIVE", "log")
stopifnot(struct_objective %in% c("kge", "log"))
struct_params_dir <- file.path(struct_out_dir, paste0("params_", struct_objective))
struct_cache_dir  <- file.path(struct_out_dir, paste0("cache_", struct_objective))
struct_one_dir    <- file.path(struct_out_dir, paste0("one_", struct_objective))
struct_log_suffix <- if (struct_objective == "kge") "" else "_log"
struct_log_dir    <- file.path(struct_root, "01_data/processed", "logs")
struct_ssp_dir    <- file.path(struct_root, "01_data/processed", "ssp")
struct_inputs_dir <- file.path(struct_hyd_dir, "model_inputs")
struct_decomp_dir <- file.path(struct_root, "01_data/processed", "decomp")

for (d in c(struct_out_dir, struct_res_dir, struct_params_dir, struct_cache_dir,
            struct_one_dir, struct_log_dir)) {
   dir.create(d, recursive = TRUE, showWarnings = FALSE)
}

struct_seed <- proj_seed
struct_structures <- c("GR4J", "GR5J", "GR6J", "HBV", "IHACRES", "SIMHYD")

## The two independent structures live in their own file (equations and
## published bounds); everything here drives them like any other member.
.extra_path <- c("STRUCT_05_models.R", file.path("02_scripts", "STRUCT_05_models.R"))
source(.extra_path[file.exists(.extra_path)][1])

## ---- time axes (one source: project_config.R) ------------------------------
struct_period_start <- proj_period_start
struct_period_end   <- proj_period_end
struct_calib_end    <- proj_calib_end
struct_valid_start  <- proj_valid_start
struct_valid_end    <- proj_valid_end
struct_warmup_days  <- 365L

struct_full_dates <- seq(struct_period_start, struct_period_end, by = "day")
struct_i_warm     <- seq_len(struct_warmup_days)
struct_i_cal      <- seq_len(which(struct_full_dates == struct_calib_end))[-struct_i_warm]
struct_i_run      <- seq_len(length(struct_full_dates))[-struct_i_warm]
struct_i_val      <- which(struct_full_dates == struct_valid_start):
                     which(struct_full_dates == struct_valid_end)

struct_windows <- data.table::as.data.table(proj_windows)

## ---- indicators (identical to DECOMP_10, metric_version v1_proj) ----------
struct_metrics_vec <- c("log10_q95", "log10_mam7", "log10_meanq",
                        "lf_ratio_q95", "dry_spell_days")
struct_metric_version <- "v1_proj"
struct_log_eps  <- 0.01
struct_q90_prob <- 0.10
struct_q95_prob <- 0.05
struct_spell_w  <- 7L

## ---- logging ---------------------------------------------------------------
struct_log <- function(msg, file = "STRUCT_10_calibrate_log.txt") {
   line <- paste0(format(Sys.time(), "%Y-%m-%d %H:%M:%S"), " | ", msg)
   cat(line, "\n")
   cat(line, "\n", file = file.path(struct_log_dir, file), append = TRUE)
   invisible(line)
}

## ---- skill functions -------------------------------------------------------
struct_kge <- function(o, s) {
   k <- !is.na(o) & !is.na(s); o <- o[k]; s <- s[k]
   if (length(o) < 365 || stats::sd(o) == 0) return(NA_real_)
   r <- stats::cor(o, s)
   1 - sqrt((r - 1)^2 + (stats::sd(s) / stats::sd(o) - 1)^2 +
               (mean(s) / mean(o) - 1)^2)
}

struct_lognse <- function(o, s) {
   k <- !is.na(o) & !is.na(s)
   o <- o[k]; s <- s[k]
   if (length(o) < 365) return(NA_real_)
   l  <- log10(o + struct_log_eps)
   ls <- log10(s + struct_log_eps)
   if (stats::var(l) == 0) return(NA_real_)
   1 - sum((ls - l)^2) / sum((l - mean(l))^2)
}

## ---- indicator functions (identical to DECOMP_10 section 4) ----------------
struct_mam7 <- function(q, dates) {
   roll <- data.table::frollmean(q, n = struct_spell_w)
   yr   <- as.integer(format(dates, "%Y"))
   ym   <- tapply(roll, yr, min, na.rm = TRUE)
   ym   <- ym[is.finite(ym)]
   if (!length(ym)) return(NA_real_)
   mean(ym)
}

struct_dry_spell <- function(q, dates, thr) {
   yr <- as.integer(format(dates, "%Y"))
   below <- !is.na(q) & q < thr
   per_year <- tapply(below, yr, function(b) {
      r <- rle(as.logical(b))
      if (!any(r$values)) 0L else max(r$lengths[r$values])
   })
   if (!length(per_year)) return(NA_real_)
   mean(per_year)
}

struct_metric_values <- function(q, dates) {
   qv <- q[!is.na(q)]
   if (length(qv) < 365) {
      return(stats::setNames(rep(NA_real_, length(struct_metrics_vec)),
                             struct_metrics_vec))
   }
   q95   <- stats::quantile(qv, struct_q95_prob, names = FALSE, type = 7)
   q90_w <- stats::quantile(qv, struct_q90_prob, names = FALSE, type = 7)
   qmean <- mean(qv)
   mam7  <- struct_mam7(q, dates)
   c(log10_q95      = log10(q95 + struct_log_eps),
     log10_mam7     = if (!is.finite(mam7)) NA_real_ else log10(mam7 + struct_log_eps),
     log10_meanq    = log10(qmean + struct_log_eps),
     lf_ratio_q95   = q95 / max(qmean, struct_log_eps),
     dry_spell_days = struct_dry_spell(q, dates, q90_w))
}

## ---- forcing reader (identical to DECOMP_10 section 5) ---------------------
struct_gapfill <- function(x) {
   i_na <- which(is.na(x))
   if (!length(i_na) || all(is.na(x))) return(x)
   x[i_na] <- stats::approx(seq_along(x), x, xout = i_na, rule = 2)$y
   x
}

struct_read_corrected <- function(policy, gcm, ssp, tier, id, var) {
   fp <- file.path(struct_ssp_dir, paste0("qm_corrected_", policy), gcm, ssp,
                   tier, paste0(id, "_", var, ".csv"))
   if (!file.exists(fp)) return(NULL)
   dt <- data.table::fread(fp, select = c("date", "corrected_value", "method_flag"))
   data.table::setnames(dt, c("corrected_value", "method_flag"),
                        c(var, paste0("flag_", var)))
   dt[]
}

struct_forcing <- function(policy, gcm, ssp, tier, id, lat, keep_dates) {
   ## cap500 / cap2000 are cap levels on the linear pr tail, not separate
   ## corrected trees: read the linear tree and apply the cap after reading
   read_policy <- policy
   pr_cap <- Inf
   if (policy %in% c("cap500", "cap2000")) {
      read_policy <- "linear"
      pr_cap <- as.numeric(sub("cap", "", policy))
   }
   pc <- struct_read_corrected(read_policy, gcm, ssp, tier, id, "pr")
   tx <- struct_read_corrected(read_policy, gcm, ssp, tier, id, "tasmax")
   tn <- struct_read_corrected(read_policy, gcm, ssp, tier, id, "tasmin")
   if (is.null(pc) || is.null(tx) || is.null(tn)) return(NULL)
   if (is.finite(pr_cap)) pc[["pr"]] <- pmin(pc[["pr"]], pr_cap)

   dt <- Reduce(function(x, y) merge(x, y, by = "date", all = TRUE),
                list(pc, tx, tn))
   dt[, date := as.Date(date)]
   dt <- dt[date %in% keep_dates]
   data.table::setorder(dt, date)

   dt[, Tmean_C := (tasmax + tasmin) / 2]
   dt[, gap_day := is.na(pr) | is.na(tasmax) | is.na(tasmin) | is.na(Tmean_C)]
   n_gap_total <- sum(dt$gap_day)
   if (n_gap_total) {
      dt[, `:=`(pr      = { v <- struct_gapfill(pr); v[is.na(v)] <- 0; v },
                tasmax  = struct_gapfill(tasmax),
                tasmin  = struct_gapfill(tasmin),
                Tmean_C = struct_gapfill(Tmean_C))]
      if (anyNA(dt$Tmean_C)) stop("unfillable input gaps (n=", n_gap_total, ")")
   }
   dt[, PET_mm := airGR::PE_Oudin(JD = as.integer(format(date, "%j")),
                                  Temp = Tmean_C, Lat = lat, LatUnit = "deg")]
   dt[]
}

## ---- HBV (TUWmodel) parameterisation --------------------------------------
# The snow routine is inert over Peninsular India (minimum daily Tmean is
# 9.6 C), so its five parameters are fixed and the ten runoff/soil/routing
# parameters are calibrated: LPrat, FC, BETA, k0, k1, k2, lsuz, cperc, bmax,
# croute. Bounds are the package documentation ranges, trimmed at the extreme
# corners where TUWmodel's native code is unstable (a stack-overrun crash was
# reproduced for cperc ~ 7, bmax ~ 29, FC ~ 570); the trim is logged in
# 05_documents/docs/AGENT_LOG.md and never binds for a catchment that calibrates well.
struct_hbv_low  <- c(1, 0, 2, -2, 0,  0.2,  50,  1, 0.10,  3,  60,  1, 0.0,  2,  0)
struct_hbv_up   <- c(1, 0, 2, -2, 0,  0.9, 500, 10, 1.50, 20, 200, 40, 3.0, 15, 20)
struct_hbv_free <- 6:15

struct_hbv_run <- function(prec, airt, ep, param) {
   q <- as.numeric(TUWmodel::TUWmodel(prec, airt, ep, param = param)$q)
   # HBV's soil routine can return small negative fluxes in extreme parameter
   # regions; negative discharge is non-physical and is clipped at zero, the
   # standard treatment, before any indicator is computed.
   pmax(q, 0)
}

## ---- identifiers and catchment covariates ---------------------------------
struct_id <- function(x) {
   x <- as.character(x)
   x <- sub("_[0-9]+$", "", x)          # tolerate gauge_id variants
   sprintf("%05d", as.integer(x))
}

# aridity exactly as the existing terciles define it: mean annual PET (Oudin,
# from the calibration inputs) divided by mean annual precipitation.
struct_aridity <- function(ids) {
   rbindlist(lapply(ids, function(id) {
      d <- data.table::fread(file.path(struct_inputs_dir, paste0(id, "_obs.csv")),
                             select = c("P_mm", "PET_mm"))
      data.table::data.table(
         catchment = id,
         aridity = mean(d$PET_mm, na.rm = TRUE) / mean(d$P_mm, na.rm = TRUE))
   }))
}

struct_attributes <- function(ids) {
   base <- file.path(struct_root, "01_data/raw", "camels_ind_forcings", "attributes_csv")
   clim <- data.table::fread(file.path(base, "camels_ind_clim.csv"))
   geol <- data.table::fread(file.path(base, "camels_ind_geol.csv"))
   topo <- data.table::fread(file.path(base, "camels_ind_topo.csv"))
   for (d in list(clim, geol, topo)) {
      data.table::setnames(d, "gauge_id", "catchment")
      d[, catchment := struct_id(catchment)]
   }
   a <- merge(clim[, .(catchment, p_mean_anum, pet_mean_anum, aridity_p_pet,
                       sm_lvl2_mean)],
              geol[, .(catchment, geol_porosity, geol_permeability,
                       carb_rocks_frac)],
              by = "catchment")
   a <- merge(a, topo[, .(catchment, slope_mean, elev_mean, cwc_lat)],
              by = "catchment")
   a[catchment %in% ids]
}

## ---- one structure over one projection window ------------------------------
# Returns qsim over the window only (warm-up discarded), plus counters.
struct_run_window <- function(dt, w, struct, params) {
   dates_w <- seq(w$warm_start, w$end, by = "day")
   if (!identical(dt$date, dates_w)) stop("forcing dates do not match window span")

   n_warm <- sum(dates_w < w$start)
   i_warm <- seq_len(n_warm)
   i_run  <- seq.int(n_warm + 1L, length(dates_w))

   if (identical(struct, "HBV")) {
      q <- struct_hbv_run(dt$pr, dt$Tmean_C, dt$PET_mm, params)
      q <- q[i_run]                      # TUWmodel returns warm-up + window
   } else if (struct %in% struct_extra_models) {
      q <- struct_extra_run(struct, dt$pr, dt$PET_mm, params)
      q <- q[i_run]
   } else {
      FUN <- switch(struct,
                    GR4J = airGR::RunModel_GR4J,
                    GR5J = airGR::RunModel_GR5J,
                    GR6J = airGR::RunModel_GR6J,
                    stop("unknown structure: ", struct))
      inputs <- airGR::CreateInputsModel(FUN_MOD = FUN,
                                         DatesR  = as.POSIXct(dates_w),
                                         Precip  = dt$pr,
                                         PotEvap = dt$PET_mm)
      run_opt <- airGR::CreateRunOptions(FUN_MOD = FUN, InputsModel = inputs,
                                         IndPeriod_WarmUp = i_warm,
                                         IndPeriod_Run    = i_run)
      q <- as.numeric(airGR::RunModel(inputs, run_opt, Param = params,
                                      FUN_MOD = FUN)$Qsim)
   }

   w_dt <- dt[i_run]
   flags <- c(w_dt$flag_pr, w_dt$flag_tasmax, w_dt$flag_tasmin)
   list(qsim  = q,
        dates = w_dt$date,
        n_gap = as.integer(sum(w_dt$gap_day)),
        n_extrap = sum(flags != "within_range", na.rm = TRUE))
}

## ---- one structure over the historical record (calibrated params) ----------
struct_run_historical <- function(dt, struct, params) {
   if (identical(struct, "HBV")) {
      return(struct_hbv_run(dt$P_mm, dt$Tmean_C, dt$PET_mm, params))
   }
   if (struct %in% struct_extra_models) {
      return(struct_extra_run(struct, dt$P_mm, dt$PET_mm, params))
   }
   FUN <- switch(struct,
                 GR4J = airGR::RunModel_GR4J,
                 GR5J = airGR::RunModel_GR5J,
                 GR6J = airGR::RunModel_GR6J,
                 stop("unknown structure: ", struct))
   inputs <- airGR::CreateInputsModel(FUN_MOD = FUN,
                                      DatesR  = as.POSIXct(dt$date),
                                      Precip  = dt$P_mm,
                                      PotEvap = dt$PET_mm)
   run_opt <- airGR::CreateRunOptions(FUN_MOD = FUN, InputsModel = inputs,
                                      IndPeriod_WarmUp = struct_i_warm,
                                      IndPeriod_Run    = struct_i_run)
   as.numeric(airGR::RunModel(inputs, run_opt, Param = params,
                              FUN_MOD = FUN)$Qsim)
}
