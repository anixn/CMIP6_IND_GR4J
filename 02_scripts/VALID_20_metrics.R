# VALID_20_metrics.R -- V2 metric evaluation from cached discharge series
# ---------------------------------------------------------------------------
# Three arms, all from the same 66 cached simulations (addendum 2):
#   control   Q* = discharge from the truth forcing (positive control)
#   sham      control metrics permuted within catchment across candidates
#   noise     Q* = control * (1 + AR(1)) at 0.05 / 0.10 / 0.20 sd, 10 seeds;
#             one AR(1) series per catchment along the evaluation window
#
# Usage:  Rscript VALID_20_metrics.R [n_workers]
# ---------------------------------------------------------------------------

args      <- commandArgs(trailingOnly = TRUE)
n_workers <- if (length(args) >= 1L) as.integer(args[1]) else 4L

# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("VALID_00_setup.R", file.path("02_scripts", "VALID_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
suppressMessages(library(data.table))

ser_dir <- file.path(valid_dir, "v2", ".v2_series")

v2_truths <- c("NorESM2-MM", "INM-CM4-8", "MIROC-ES2L")
kept <- c("logNSE", "lf_volume_bias", "dry_spell_bias", "mam7_bias")
better_high <- c(logNSE = TRUE, lf_volume_bias = FALSE, dry_spell_bias = FALSE,
                 mam7_bias = FALSE)
low_log_eps <- 0.01; low_q95_prob <- 0.05; low_q90_prob <- 0.10; low_spell_w <- 7L

low_pairs <- function(dates_, o, s) {
   keep <- !is.na(o) & !is.na(s)
   data.table::data.table(date = dates_, o = o, s = s)[keep]
}
low_logNSE <- function(o, s) {
   ol <- log10(o + low_log_eps); sl <- log10(s + low_log_eps)
   if (length(ol) < 365 || stats::sd(ol) == 0) return(NA_real_)
   1 - sum((sl - ol)^2) / sum((ol - mean(ol))^2)
}
low_q95_bias <- function(o, s) {
   q95_o <- stats::quantile(o, probs = low_q95_prob, names = FALSE, type = 7)
   if (!is.finite(q95_o) || q95_o <= 0) return(NA_real_)
   q95_s <- stats::quantile(s, probs = low_q95_prob, names = FALSE, type = 7)
   100 * (q95_s - q95_o) / q95_o
}
low_volume_bias <- function(pairs, q90_o) {
   i_low <- pairs$o <= q90_o
   vol_o <- sum(pairs$o[i_low]); vol_s <- sum(pairs$s[i_low])
   if (vol_o <= 0) return(NA_real_)
   100 * (vol_s - vol_o) / vol_o
}
low_dry_spell_bias <- function(pairs, q90_o) {
   below_o <- pairs$o < q90_o; below_s <- pairs$s < q90_o
   yr <- as.integer(format(pairs$date, "%Y"))
   spell_year_max <- function(below, years) {
      tapply(below, years, function(b) {
         r <- rle(as.logical(b))
         if (!any(r$values)) 0L else max(r$lengths[r$values])
      })
   }
   so <- spell_year_max(below_o, yr); ss <- spell_year_max(below_s, yr)
   mo <- mean(so); ms <- mean(ss)
   if (!is.finite(mo) || mo <= 0) return(NA_real_)
   100 * (ms - mo) / mo
}
low_mam7_bias <- function(pairs) {
   yr <- as.integer(format(pairs$date, "%Y"))
   roll_o <- data.table::frollmean(pairs$o, n = low_spell_w)
   roll_s <- data.table::frollmean(pairs$s, n = low_spell_w)
   mam7 <- function(roll, years) {
      ym <- tapply(roll, years, min, na.rm = TRUE)
      ym <- ym[is.finite(ym)]
      if (!length(ym)) NA_real_ else mean(ym)
   }
   mo <- mam7(roll_o, yr); ms <- mam7(roll_s, yr)
   if (!is.finite(mo) || mo <= 0) return(NA_real_)
   100 * (ms - mo) / mo
}

suite <- function(dates_, o, s) {
   pairs <- low_pairs(dates_, o, s)
   if (nrow(pairs) < 3068L) return(rep(NA_real_, 5L))
   q90_o <- stats::quantile(pairs$o, probs = low_q90_prob, names = FALSE, type = 7)
   c(logNSE = low_logNSE(pairs$o, pairs$s),
     q95_bias = low_q95_bias(pairs$o, pairs$s),
     lf_volume_bias = low_volume_bias(pairs, q90_o),
     dry_spell_bias = low_dry_spell_bias(pairs, q90_o),
     mam7_bias = low_mam7_bias(pairs))
}

## ---- load series -----------------------------------------------------------
files <- list.files(ser_dir, pattern = "\\.rds$", full.names = TRUE)
cat("series files:", length(files), "\n")
probe <- readRDS(files[1])
roster <- probe$roster
eval_dates <- probe$eval_dates
models <- sort(unique(sub(".*__", "", sub("\\.rds$", "", basename(files)))))
valid_claim_n(length(roster), "h1_composite", "V2 roster")

# read one truth's 22 candidate series from disk (kept out of the cluster export)
load_truth_series <- function(t, st) {
   setNames(lapply(models, function(m)
      readRDS(file.path(ser_dir, sprintf("%s__%s.rds", t, m)))$q[[st]]), models)
}

## ---- composite -------------------------------------------------------------
build_composite <- function(long, struct) {
   d <- long[structure == struct]
   w <- data.table::dcast(d, catchment + candidate ~ metric, value.var = "value")
   for (m in kept) {
      dirv <- if (better_high[[m]]) -1 else 1
      w[, paste0("rk_", m) := data.table::frank(dirv * get(m),
                                                 ties.method = "average",
                                                 na.last = "keep"), by = catchment]
   }
   w <- w[stats::complete.cases(w[, ..kept])]
   rk_cols <- paste0("rk_", kept)
   w[, rank_mean := rowMeans(.SD), .SDcols = rk_cols]
   agg <- w[, .(n_catch = data.table::uniqueN(catchment),
                composite = mean(rank_mean)), by = candidate][order(composite)]
   agg[, rank := seq_len(.N)]
   agg[]
}

metrics_for <- function(qobs, qsim, truth, structure) {
   rows <- vector("list", length(models))
   for (k in seq_along(models)) {
      cand <- models[k]
      m <- qsim[[cand]]
      r <- t(vapply(seq_along(roster), function(i) suite(eval_dates, qobs[i, ], m[i, ]),
                    numeric(5)))
      rows[[k]] <- data.table::data.table(
         catchment = roster, candidate = cand, truth = truth, structure = structure,
         metric = rep(colnames(r), each = length(roster)),
         value = as.numeric(r))
   }
   data.table::rbindlist(rows)
}

## ---- control ---------------------------------------------------------------
task_control <- function(job) {
   t <- job$truth; st <- job$structure
   qsim <- load_truth_series(t, st)
   qobs <- qsim[[t]]
   metrics_for(qobs, qsim, t, st)
}

control_jobs <- list()
for (t in v2_truths) for (st in c("GR4J", "GR6J"))
   control_jobs[[length(control_jobs) + 1L]] <- list(truth = t, structure = st)

## ---- noise supplement ------------------------------------------------------
# One AR(1) series per catchment along the evaluation window. A single series
# recycled over the matrix is NOT AR(1) within a catchment: column-major
# recycling samples it every n_catch steps, which is effectively independent.
ar1_noise <- function(n_catch, n_time, sd, phi = 0.7, seed) {
   out <- matrix(NA_real_, nrow = n_catch, ncol = n_time)
   for (i in seq_len(n_catch)) {
      set.seed(seed + i)
      out[i, ] <- as.numeric(stats::arima.sim(list(ar = phi), n = n_time, sd = sd))
   }
   out
}

# one job per (truth, structure): 3 levels x 10 seeds inside, so the 22 series
# are read once rather than 30 times
task_noise <- function(job) {
   t <- job$truth; st <- job$structure
   qsim <- load_truth_series(t, st)
   base <- qsim[[t]]
   out <- list()
   for (lev in c(0.05, 0.10, 0.20)) for (s in 1:10) {
      seed <- valid_seed + 1000L * round(lev * 100) + s
      qobs <- base * (1 + ar1_noise(nrow(base), ncol(base), lev, seed = seed))
      n_clip <- sum(qobs < 0)
      qobs[qobs < 0] <- 0
      o <- metrics_for(qobs, qsim, t, st)
      o[, `:=`(level = lev, seed = s, n_clipped = n_clip)]
      out[[length(out) + 1L]] <- o
   }
   data.table::rbindlist(out)
}

noise_jobs <- list()
for (t in v2_truths) for (st in c("GR4J", "GR6J"))
   noise_jobs[[length(noise_jobs) + 1L]] <- list(truth = t, structure = st)

run_par <- function(jobs, fn) {
   cl <- parallel::makeCluster(min(n_workers, length(jobs)), type = "PSOCK")
   on.exit(parallel::stopCluster(cl), add = TRUE)
   parallel::clusterEvalQ(cl, suppressMessages(library(data.table)))
   parallel::clusterExport(cl, c("fn", "models", "roster", "eval_dates",
                                 "kept", "better_high", "suite", "low_pairs",
                                 "low_logNSE", "low_q95_bias", "low_volume_bias",
                                 "low_dry_spell_bias", "low_mam7_bias",
                                 "low_log_eps", "low_q95_prob", "low_q90_prob",
                                 "low_spell_w", "metrics_for", "ar1_noise",
                                 "ser_dir", "valid_seed", "load_truth_series"),
                           envir = environment())
   t0 <- Sys.time()
   res <- parallel::parLapply(cl, jobs, fn)
   cat("done", length(jobs), "jobs in",
       round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "min\n")
   data.table::rbindlist(res)
}

cat("control jobs:", length(control_jobs), "\n")
control <- run_par(control_jobs, task_control)

cat("noise jobs:", length(noise_jobs), "\n")
noise <- run_par(noise_jobs, task_noise)

## ---- sham (on the control metrics) ----------------------------------------
set.seed(valid_seed)
sham <- data.table::copy(control)
sham[, value := sample(value), by = .(truth, structure, catchment, metric)]

## ---- summaries -------------------------------------------------------------
rec_of <- function(dt, extra = NULL) {
   data.table::rbindlist(lapply(v2_truths, function(t) {
      data.table::rbindlist(lapply(c("GR4J", "GR6J"), function(st) {
         d <- dt[truth == t & structure == st]
         bc <- build_composite(d, st)
         out <- data.table::data.table(
            truth = t, structure = st, n_candidates = nrow(bc),
            recovered_rank = bc[candidate == t]$rank,
            composite = bc[candidate == t]$composite,
            pair_stat = (nrow(bc) - bc[candidate == t]$rank) / (nrow(bc) - 1))
         if (!is.null(extra)) out[, (names(extra)) := extra]
         out
      }))
   }))
}

rec_control <- rec_of(control)
rec_sham    <- rec_of(sham)

rec_noise <- data.table::rbindlist(lapply(v2_truths, function(t) {
   data.table::rbindlist(lapply(c("GR4J", "GR6J"), function(st) {
      data.table::rbindlist(lapply(c(0.05, 0.10, 0.20), function(lev) {
         data.table::rbindlist(lapply(1:10, function(s) {
            d <- noise[truth == t & structure == st & level == lev & seed == s]
            bc <- build_composite(d, st)
            data.table::data.table(
               truth = t, structure = st, level = lev, seed = s,
               recovered_rank = bc[candidate == t]$rank,
               pair_stat = (nrow(bc) - bc[candidate == t]$rank) / (nrow(bc) - 1),
               n_clipped = unique(d$n_clipped))
         }))
      }))
   }))
}))

## ---- aridity terciles on the control --------------------------------------
sm <- data.table::fread(file.path(valid_root, "01_data/processed", "gr6j",
                                  "struct_metrics.csv"),
                        colClasses = list(character = "catchment"))
terc <- unique(sm[, .(catchment, arid_tercile)])
ct <- merge(control, terc, by = "catchment")
rec_terc <- data.table::rbindlist(lapply(v2_truths, function(t) {
   data.table::rbindlist(lapply(c("GR4J", "GR6J"), function(st) {
      data.table::rbindlist(lapply(sort(unique(ct$arid_tercile)), function(a) {
         d <- ct[truth == t & structure == st & arid_tercile == a]
         bc <- build_composite(d, st)
         data.table::data.table(truth = t, structure = st, tercile = a,
                                n_catch = data.table::uniqueN(d$catchment),
                                recovered_rank = bc[candidate == t]$rank)
      }))
   }))
}))

## ---- write -----------------------------------------------------------------
valid_write_csv(control, file.path(valid_dir, "v2", "v2_control_metrics.csv"))
valid_write_csv(rec_control, file.path(valid_dir, "v2", "v2_recovery_control.csv"))
valid_write_csv(rec_sham, file.path(valid_dir, "v2", "v2_sham.csv"))
valid_write_csv(rec_noise, file.path(valid_dir, "v2", "v2_noise_ranks.csv"))
valid_write_csv(rec_terc, file.path(valid_dir, "v2", "v2_recovery_terciles.csv"))

cat("\n--- control ---\n"); print(rec_control[order(structure, recovered_rank)])
cat("\n--- sham ---\n"); print(rec_sham[order(structure, recovered_rank)])
cat("\n--- noise ---\n")
print(rec_noise[, .(n = .N, median_rank = as.numeric(median(recovered_rank)),
                    share_rank1 = mean(recovered_rank == 1),
                    share_top5 = mean(recovered_rank <= 5)),
                 by = .(truth, structure, level)][order(structure, truth, level)])
cat("\nV2 metrics complete:", format(Sys.time()), "\n")
