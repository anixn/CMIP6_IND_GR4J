# STRUCT_05_models.R -- two independent structures, implemented from the
# published equations and driven by the same precipitation/PET pair as every
# other member.
#
# Why these two. GR4J, GR5J and GR6J are nested members of one family, and HBV
# is a single outside member: with HBV alone, a reader can still argue that the
# "independent" share is one model disagreeing with a nested family. IHACRES and
# SIMHYD are independent of each other and of both families:
#
#   IHACRES  catchment moisture deficit (Croke & Jakeman 2004) plus a
#            two-store parallel exponential unit hydrograph (Jakeman et al.
#            1990). Production is a continuous soil-moisture accounting with a
#            CMD threshold; routing is linear.
#   SIMHYD   saturation-excess infiltration (Chiew et al. 2009): interception
#            store, infiltration-capacity loss, saturation-excess and interflow,
#            recharge to a groundwater store, linear baseflow. Production and
#            routing are coupled, unlike IHACRES.
#
# Both are ported line by line from the reference implementations in the
# hydromad package (cmd.R, expuh.sim.R, simhyd.R), which encode the papers
# above; hydromad itself cannot be installed on R 4.5, so the equations are
# reproduced here rather than called. Deviations from hydromad, all forced by
# the identical-treatment rule:
#
#   * PET is supplied directly (Oudin, identical for every structure), so the
#     IHACRES temperature-to-PET factor is fixed at e = 1 and SIMHYD's etmult
#     is fixed at 1. This removes one parameter from each model rather than
#     giving these two a temperature input the GR models do not receive.
#   * IHACRES shape is fixed at 0 (the linear dU/dP form), the hydromad default.
#   * The unit hydrograph is two stores in parallel (series = 0), the standard
#     IHACRES configuration; v_q = 1 - v_s.
#   * Initial states are the hydromad defaults (CMD = d/2, SMS = 0.5 * SMSC,
#     GW = 0); the 365-day warm-up is discarded before any metric is computed,
#     so the initial state has no effect on a scored window.
#
# Sourced by STRUCT_00_setup.R after the shared helpers.

## ---- IHACRES: CMD production + two-store parallel routing -------------------
# Parameters (5 free): d, f, tau_q, tau_s, v_s
struct_ihacres_low  <- c(d = 50,  f = 0.01, tau_q = 0.5,  tau_s = 10,  v_s = 0.00)
struct_ihacres_up   <- c(d = 550, f = 3.00, tau_q = 10.0, tau_s = 200, v_s = 1.00)

struct_ihacres_run <- function(precip, pet, param) {
   d     <- param[["d"]]
   g     <- param[["f"]] * d          # ET stress threshold, Croke & Jakeman (2004)
   tau_q <- param[["tau_q"]]
   tau_s <- param[["tau_s"]]
   v_s   <- param[["v_s"]]

   n <- length(precip)
   U <- numeric(n)                    # effective rainfall (mm/day)
   M <- numeric(n)                    # catchment moisture deficit

   M_prev <- d / 2                    # hydromad default initial state
   for (t in seq_len(n)) {
      p <- precip[t]
      if (!is.finite(p)) p <- 0
      e <- pet[t]
      if (!is.finite(e)) e <- 0

      ## rainfall either satisfies the deficit or becomes drainage; the linear
      ## dU/dP = 1 - min(1, M/d) form integrates to these three branches
      Mf <- M_prev
      if (p > 0) {
         if (M_prev < d) {
            Mf <- M_prev * exp(-p / d)
         } else if (M_prev < d + p) {
            Mf <- d * exp((-p + M_prev - d) / d)
         } else {
            Mf <- M_prev - p
         }
      }
      U[t] <- max(0, p - M_prev + Mf)

      ## evapotranspiration, evaluated on the post-rainfall deficit
      ET <- e * min(1, exp(2 * (1 - Mf / g)))
      if (!is.finite(ET) || ET < 0) ET <- 0

      M_prev <- max(0, M_prev - p + U[t] + ET)
      M[t] <- M_prev
   }

   ## routing: two exponential stores in parallel (expuh, series = 0)
   a_q <- exp(-1 / tau_q)
   a_s <- exp(-1 / tau_s)
   b_q <- (1 - v_s) * (1 - a_q)
   b_s <- v_s * (1 - a_s)

   xq <- numeric(n)
   xs <- numeric(n)
   q_prev <- 0; s_prev <- 0
   for (t in seq_len(n)) {
      q_prev <- a_q * q_prev + b_q * U[t]
      s_prev <- a_s * s_prev + b_s * U[t]
      xq[t] <- q_prev
      xs[t] <- s_prev
   }
   pmax(xq + xs, 0)
}

## ---- SIMHYD ----------------------------------------------------------------
# Parameters (7 free): INSC, COEFF, SQ, SMSC, SUB, CRAK, K
struct_simhyd_low  <- c(INSC = 0, COEFF = 0,   SQ = 0, SMSC = 1,   SUB = 0, CRAK = 0, K = 0)
struct_simhyd_up   <- c(INSC = 50, COEFF = 400, SQ = 10, SMSC = 1000, SUB = 1, CRAK = 1, K = 1)

struct_simhyd_run <- function(precip, pet, param) {
   INSC  <- param[["INSC"]]
   COEFF <- param[["COEFF"]]
   SQ    <- param[["SQ"]]
   SMSC  <- max(param[["SMSC"]], 1e-3)
   SUB   <- param[["SUB"]]
   CRAK  <- param[["CRAK"]]
   K     <- param[["K"]]

   n <- length(precip)
   U <- numeric(n)

   SMS_prev <- 0.5 * SMSC             # hydromad default initial state
   GW_prev  <- 0
   for (t in seq_len(n)) {
      p <- precip[t]; if (!is.finite(p)) p <- 0
      e <- pet[t];    if (!is.finite(e)) e <- 0

      ## interception store
      IMAX <- min(INSC, e)
      INT  <- min(IMAX, p)
      INR  <- p - INT

      ## infiltration capacity and the three runoff paths
      RMO  <- min(COEFF * exp(-SQ * SMS_prev / SMSC), INR)
      IRUN <- INR - RMO
      SRUN <- SUB * SMS_prev / SMSC * RMO
      REC  <- CRAK * SMS_prev / SMSC * (RMO - SRUN)

      SMF  <- RMO - SRUN - REC
      POT  <- e - INT
      ET   <- min(10 * SMS_prev / SMSC, POT)
      if (!is.finite(ET) || ET < 0) ET <- 0

      SMS <- SMS_prev + SMF - ET
      if (SMS > SMSC) {
         REC <- REC + SMS - SMSC       # soil-store overflow recharges groundwater
         SMS <- SMSC
      }
      SMS_prev <- SMS

      BAS <- K * GW_prev
      GW_prev <- GW_prev + REC - BAS

      U[t] <- IRUN + SRUN + BAS
   }
   pmax(U, 0)
}

## ---- registration -----------------------------------------------------------
struct_extra_models <- c("IHACRES", "SIMHYD")

struct_extra_run <- function(struct, precip, pet, param) {
   switch(struct,
          IHACRES = struct_ihacres_run(precip, pet, param),
          SIMHYD  = struct_simhyd_run(precip, pet, param),
          stop("unknown extra structure: ", struct))
}

struct_extra_bounds <- function(struct) {
   switch(struct,
          IHACRES = list(low = struct_ihacres_low, up = struct_ihacres_up),
          SIMHYD  = list(low = struct_simhyd_low,  up = struct_simhyd_up),
          stop("unknown extra structure: ", struct))
}

## ---- bounded multi-start calibration ---------------------------------------
# Every structure is calibrated with the same objective (KGE on log flows).
# The GR family uses airGR's Michel search in STRUCT_10_one.R; HBV, IHACRES and
# SIMHYD use the bounded three-start Nelder-Mead below, because they have no
# native optimiser. HBV, IHACRES and
# SIMHYD are bounded here by optimising in a logit-scaled space, so a search
# never leaves the published range and no run depends on where the simplex
# happened to land. Without this, SIMHYD's SUB and CRAK (both fractions in
# [0, 1]) drifted to 5.7 and 13.4, which is not a SIMHYD parameter set at all.
struct_fit_nm <- function(run, obs, idx, lo, up, starts = 3L, maxit = 600L,
                          seed = NULL, eps = struct_log_eps) {
   if (!is.null(seed)) set.seed(seed)

   decode <- function(z) lo + (up - lo) * stats::plogis(z)
   o <- obs[idx]

   obj <- function(z) {
      s <- tryCatch(run(decode(z)), error = function(e) NULL)
      if (is.null(s) || length(s) != length(obs)) return(1e6)
      v <- if (identical(struct_objective, "log")) {
         struct_kge(log10(o + eps), log10(s[idx] + eps))
      } else {
         struct_kge(o, s[idx])
      }
      if (!is.finite(v)) 1e6 else 1 - v
   }

   best <- NULL
   conv <- integer(starts); evals <- integer(starts); vals <- numeric(starts)
   for (r in seq_len(starts)) {
      z0 <- stats::rnorm(length(lo), 0, 1.5)
      oo <- stats::optim(z0, obj, method = "Nelder-Mead",
                         control = list(maxit = maxit, reltol = 1e-5))
      conv[r]  <- oo$convergence
      evals[r] <- oo$counts[["function"]]
      vals[r]  <- oo$value
      if (is.null(best) || oo$value < best$value) best <- oo
   }
   list(param = decode(best$par), value = 1 - best$value,
        convergence = best$convergence,
        n_eval = best$counts[["function"]],
        n_start_converged = sum(conv == 0L, na.rm = TRUE),
        best_start = which.min(vals),
        first_start_value = 1 - vals[1],
        n_starts = starts)
}
