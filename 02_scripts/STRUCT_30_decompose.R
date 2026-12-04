# STRUCT_30_decompose.R -- the single-objective decomposition:
#   how much of projected low-flow variance is structural rather than GCM-driven,
#   and is that share organised by aridity?
#
#   Rscript STRUCT_30_decompose.R
#   STRUCT_OBJECTIVE=log (default) or kge selects the calibration ensemble.
#
# Design
#   y = value ~ gcm * structure, per (catchment, indicator, ssp, window) cell.
#   structure has four levels (GR4J, GR5J, GR6J, HBV), so a 14-GCM cell has
#   1 + 13 + 3 + 39 = 56 observations and 56 parameters: saturated, exact.
#
#   The three structure degrees of freedom are partitioned into two orthogonal
#   blocks: within-family (GR4J/GR5J/GR6J, 2 df) and cross-family (HBV against
#   the family mean, 1 df). The same partition is applied to the interaction.
#
# Outputs (suffixed by objective: _log or _kge)
#   variance_shares_4struct<suffix>.csv
#   shares_summary<suffix>.csv, shares_tercile<suffix>.csv
#   gradient_boot<suffix>.csv, controls<suffix>.csv, loo<suffix>.csv
#   struct_verdict<suffix>.md

suppressPackageStartupMessages({ library(data.table) })
data.table::setDTthreads(1)   # avoid an OpenMP fault on the 622k-row merge
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])

set.seed(struct_seed)
out  <- struct_out_dir
res  <- struct_res_dir
sfx  <- struct_log_suffix
logf <- paste0("STRUCT_30_decompose_log", sfx, ".txt")

## ---- 1. combine the metric layer ------------------------------------------
# Every structure comes from one producer (STRUCT_20) under one calibration
# rule, so no row is inherited from the earlier two-structure decomposition.
new_fp <- list.files(out,
                     pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                     full.names = TRUE)
if (!length(new_fp)) {
   new_fp <- file.path(out, paste0("input_metrics_struct", sfx, ".csv"))
}
stopifnot(length(new_fp) > 0)
new <- rbindlist(lapply(new_fp, fread,
                        colClasses = list(character = c("catchment", "gcm", "ssp",
                                                        "window", "metric",
                                                        "structure", "tail_policy"))),
                 use.names = TRUE, fill = TRUE)
new <- new[, .(catchment, arid_tercile, ssp, window, metric, gcm, structure,
               tail_policy, value)]

dt <- unique(new, by = c("catchment", "ssp", "window", "metric", "gcm", "structure"))
dt[, catchment := struct_id(catchment)]

struct_log(sprintf("objective %s | metric rows: %d | structures: %s | GCMs per SSP: %s",
                   struct_objective, nrow(dt),
                   paste(sort(unique(dt$structure)), collapse = ","),
                   paste(sprintf("%s=%d", sort(unique(dt$ssp)),
                                 sapply(sort(unique(dt$ssp)),
                                        function(s) uniqueN(dt[ssp == s]$gcm))),
                         collapse = " ")), file = logf)

## ---- 2. balance check ------------------------------------------------------
dt[, has_na := anyNA(value), by = .(catchment, metric, ssp, window)]
dt[, n_row := .N, by = .(catchment, metric, ssp, window)]
dt[, n_gcm := uniqueN(gcm), by = .(catchment, metric, ssp, window)]
dt[, n_str := uniqueN(structure), by = .(catchment, metric, ssp, window)]
# a cell needs every structure and the SSP's full GCM coverage; a truncated cell
# (one GCM) is unbalanced even though n_row equals n_gcm * n_str
dt[, balanced := n_row == n_gcm * n_str & n_str == length(struct_structures) &
      n_gcm >= 13L]

bad <- dt[!(balanced) | has_na]
if (nrow(bad)) {
   fwrite(unique(bad[, .(module = "STRUCT_30", catchment,
                         reason_code = fifelse(!balanced, "unbalanced_cell",
                                               "missing_metric_value"),
                         detail = paste(metric, ssp, window, sep = "|"))]),
          file.path(struct_log_dir, paste0("STRUCT_30_exclusions", sfx, ".csv")))
}
cells <- dt[balanced == TRUE & has_na == FALSE]
struct_log(sprintf("cells: %d complete, %d excluded (unbalanced or missing)",
                   uniqueN(cells[, .(catchment, metric, ssp, window)]),
                   uniqueN(bad[, .(catchment, metric, ssp, window)])), file = logf)

## ---- 3. per-cell exact partition with the structure contrast partition -----
# Five structure degrees of freedom, split into two orthogonal blocks:
#   within family (2 df)  GR4J / GR5J / GR6J are nested members of one family
#   cross family  (3 df)  HBV, IHACRES and SIMHYD are independent of that family
#                         and of each other
# Any full-rank basis of each block gives the same block SS (the sequential
# partition is invariant to the choice of basis inside a block).
struct_levels <- c("GR4J", "GR5J", "GR6J", "HBV", "IHACRES", "SIMHYD")
Cmat <- rbind(
   within1 = c(   1,   -1,    0,    0, 0, 0),
   within2 = c( 0.5,  0.5,   -1,    0, 0, 0),
   cross1  = c( 1/3,  1/3,  1/3,   -1, 0, 0),
   cross2  = c( 1/3,  1/3,  1/3,    0, -1, 0),
   cross3  = c( 1/3,  1/3,  1/3,    0, 0, -1))
colnames(Cmat) <- struct_levels
i_with <- grep("^within", rownames(Cmat))
i_cross <- grep("^cross", rownames(Cmat))

ss_extra <- function(y, Xb, Xa) {
   r0 <- qr.resid(qr(Xb), y); r1 <- qr.resid(qr(cbind(Xb, Xa)), y)
   sum(r0^2) - sum(r1^2)
}

decomp_one <- function(d) {
   y <- d$value
   g <- factor(d$gcm); s <- factor(d$structure, levels = struct_levels)
   Xfull <- model.matrix(~ g * s)
   X0 <- model.matrix(~ g)
   W  <- t(Cmat[i_with, , drop = FALSE])[as.integer(s), , drop = FALSE]
   Xc <- t(Cmat[i_cross, , drop = FALSE])[as.integer(s), , drop = FALSE]

   ss_tot <- sum((y - mean(y))^2)
   ss_gcm <- ss_extra(y, matrix(1, length(y), 1), X0[, -1, drop = FALSE])
   ss_w   <- ss_extra(y, cbind(1, X0[, -1, drop = FALSE]), W)
   ss_c   <- ss_extra(y, cbind(1, X0[, -1, drop = FALSE], W), Xc)

   base_i <- cbind(1, X0[, -1, drop = FALSE], W, Xc)
   Gw <- model.matrix(~ g - 1)
   IW <- do.call(cbind, lapply(seq_len(ncol(Gw)), function(j) Gw[, j] * W))
   IC <- do.call(cbind, lapply(seq_len(ncol(Gw)), function(j) Gw[, j] * Xc))
   ss_iw  <- ss_extra(y, base_i, IW)
   ss_ic  <- ss_extra(y, cbind(base_i, IW), IC)

   data.table(ss_total = ss_tot, ss_gcm = ss_gcm, ss_structure = ss_w + ss_c,
              ss_within = ss_w, ss_cross = ss_c,
              ss_interaction = ss_iw + ss_ic,
              ss_int_within = ss_iw, ss_int_cross = ss_ic,
              n_obs = nrow(d), n_par = ncol(Xfull))
}

shares <- cells[, decomp_one(.SD), by = .(catchment, metric, ssp, window)]
shares[, `:=`(share_gcm         = ss_gcm / ss_total,
              share_structure   = ss_structure / ss_total,
              share_within      = ss_within / ss_total,
              share_cross       = ss_cross / ss_total,
              share_interaction = ss_interaction / ss_total,
              share_int_within  = ss_int_within / ss_total,
              share_int_cross   = ss_int_cross / ss_total)]
shares[, saturated := n_obs == n_par]
stopifnot(all(shares$saturated))

n_nan <- nrow(shares[!is.finite(share_structure) | !is.finite(share_gcm)])
if (n_nan) struct_log(sprintf("dropping %d zero-variance cells", n_nan), file = logf)
shares <- shares[is.finite(share_structure) & is.finite(share_gcm)]

terc <- unique(dt[, .(catchment, arid_tercile)])
shares <- merge(shares, terc, by = "catchment")
shares <- merge(shares, struct_aridity(unique(shares$catchment)), by = "catchment")
fwrite(shares, file.path(out, paste0("variance_shares_", length(struct_levels), "struct", sfx, ".csv")))
struct_log(sprintf("cells decomposed: %d | saturated: %s",
                   nrow(shares), all(shares$saturated)), file = logf)

## ---- 4. tercile-median shares ---------------------------------------------
summ <- shares[, .(share_gcm = median(share_gcm),
                   share_structure = median(share_structure),
                   share_within = median(share_within),
                   share_cross = median(share_cross),
                   share_interaction = median(share_interaction),
                   n_cell = .N),
               by = .(arid_tercile, metric, ssp, window)]
fwrite(summ, file.path(res, paste0("shares_summary", sfx, ".csv")))

tercile_tab <- shares[, .(share_gcm = median(share_gcm),
                          share_structure = median(share_structure),
                          share_within = median(share_within),
                          share_cross = median(share_cross),
                          share_interaction = median(share_interaction),
                          n = .N),
                      by = .(metric, arid_tercile)]
setorder(tercile_tab, metric, arid_tercile)

## ---- 5. catchment bootstrap ------------------------------------------------
ids <- unique(shares$catchment)
B <- 1000L
wmed <- function(x, w) {
   o <- order(x); x <- x[o]; w <- w[o]
   x[which(cumsum(w) >= sum(w) / 2)[1]]
}
boot_one <- function(b) {
   s <- sample(ids, replace = TRUE)
   w <- table(s)
   d <- shares[catchment %in% names(w)]
   d[, w := as.numeric(w[as.character(catchment)])]
   d[, .(share_structure = wmed(share_structure, w),
         share_gcm = wmed(share_gcm, w),
         share_within = wmed(share_within, w),
         share_cross = wmed(share_cross, w),
         share_interaction = wmed(share_interaction, w)),
     by = .(arid_tercile, metric)]
}
boot <- rbindlist(lapply(seq_len(B), boot_one))
q <- function(x, p) stats::quantile(x, p, na.rm = TRUE, names = FALSE)
ci <- boot[, .(structure_lo = q(share_structure, 0.025),
               structure_hi = q(share_structure, 0.975),
               gcm_lo = q(share_gcm, 0.025),
               gcm_hi = q(share_gcm, 0.975),
               within_lo = q(share_within, 0.025),
               within_hi = q(share_within, 0.975),
               cross_lo = q(share_cross, 0.025),
               cross_hi = q(share_cross, 0.975),
               interaction_lo = q(share_interaction, 0.025),
               interaction_hi = q(share_interaction, 0.975)),
           by = .(arid_tercile, metric)]
tab <- merge(tercile_tab, ci, by = c("arid_tercile", "metric"))
setorder(tab, metric, arid_tercile)
fwrite(tab, file.path(res, paste0("shares_tercile", sfx, ".csv")))

## ---- 5b. is the dry-tercile median carried by a few catchments? ------------
# Leave-one-CATCHMENT-out influence, plus the median after removing the five
# catchments with the largest shares. If the dry-tercile answer survived only
# because of a handful of catchments, these columns would say so. Drop a
# catchment, not a row: the unit of resampling is the catchment (all of its
# scenarios and windows leave together), matching the bootstrap.
dry_sh <- shares[arid_tercile == "dry"]
jk <- dry_sh[, {
   ids_c <- unique(catchment)
   full <- median(share_structure)
   loo <- vapply(ids_c, function(cid)
      median(share_structure[catchment != cid]), numeric(1))
   top <- ids_c[order(-tapply(share_structure, catchment, median))]
   keep <- setdiff(ids_c, utils::head(top, 5L))
   data.table(n_catchment = length(ids_c),
              share_full = full,
              loo_min = min(loo), loo_max = max(loo),
              drop5_share = median(share_structure[catchment %in% keep]))
}, by = metric]
fwrite(jk, file.path(res, paste0("jackknife_dry", sfx, ".csv")))
struct_log(sprintf("dry tercile: %d catchments per metric; leave-one-out range %s",
                   unique(jk$n_catchment)[1],
                   paste(sprintf("%s %.3f-%.3f", jk$metric, jk$loo_min, jk$loo_max),
                         collapse = "; ")), file = logf)

## ---- 6. aridity gradient ---------------------------------------------------
grad_one <- function(d) {
   if (uniqueN(d$aridity) < 10) return(NULL)
   m <- stats::lm(share_structure ~ aridity, data = d)
   cm <- summary(m)$coefficients
   data.table(slope = cm[2, 1], slope_se = cm[2, 2],
              r2 = summary(m)$r.squared, n = nrow(d))
}
grad <- shares[, grad_one(.SD), by = .(metric, ssp, window)]
fwrite(grad, file.path(res, paste0("gradient", sfx, ".csv")))

ind <- shares[, .(share_structure = mean(share_structure),
                  share_gcm = mean(share_gcm),
                  aridity = aridity[1]),
              by = .(catchment, metric)]
slope_of <- function(d) unname(stats::coef(stats::lm(share_structure ~ aridity, data = d))[2])
obs_slope <- ind[, {
   m <- stats::lm(share_structure ~ aridity, data = .SD)
   .(slope = unname(stats::coef(m)[2]), r2 = summary(m)$r.squared, n = .N)
}, by = metric]
boot_slope <- rbindlist(lapply(seq_len(B), function(b) {
   s <- sample(ids, replace = TRUE)
   d <- ind[catchment %in% s]
   d[, .(slope = slope_of(.SD)), by = metric]
}))
boot_ci <- boot_slope[, .(slope_lo = q(slope, 0.025), slope_hi = q(slope, 0.975)),
                      by = metric]
grad_tab <- merge(obs_slope, boot_ci, by = "metric")
cross_one <- function(d) {
   m <- stats::lm(share_structure - share_gcm ~ aridity, data = d)
   a <- unname(stats::coef(m))
   if (abs(a[2]) < 1e-9) return(NA_real_)
   -a[1] / a[2]
}
grad_tab[, aridity_cross := sapply(metric, function(m) cross_one(ind[metric == m]))]

## the crossing point is a ratio of two fitted coefficients, so its interval has
## to come from the same catchment bootstrap, not from a delta-method shortcut
boot_cross <- rbindlist(lapply(seq_len(B), function(b) {
   s <- sample(unique(ind$catchment), replace = TRUE)
   d <- ind[catchment %in% s]
   d[, .(aridity_cross_b = cross_one(.SD)), by = metric]
}))
cross_ci <- boot_cross[is.finite(aridity_cross_b),
                       .(aridity_cross_lo = q(aridity_cross_b, 0.025),
                         aridity_cross_hi = q(aridity_cross_b, 0.975)),
                       by = metric]
grad_tab <- merge(grad_tab, cross_ci, by = "metric", all.x = TRUE)

grad_extra <- ind[, {
   set.seed(struct_seed)
   folds <- sample(rep(1:5, length.out = .N))
   pred <- numeric(.N)
   for (f in 1:5) {
      tr <- folds != f
      m <- stats::lm(share_structure ~ aridity, data = .SD[tr])
      pred[!tr] <- stats::predict(m, newdata = .SD[!tr])
   }
   data.table(spearman = stats::cor(.SD$share_structure, .SD$aridity,
                                    method = "spearman"),
              r2_cv = 1 - sum((.SD$share_structure - pred)^2) /
                 sum((.SD$share_structure - mean(.SD$share_structure))^2))
}, by = metric]
grad_tab <- merge(grad_tab, grad_extra, by = "metric")
fwrite(grad_tab, file.path(res, paste0("gradient_boot", sfx, ".csv")))

## ---- 7. catchment-attribute controls ---------------------------------------
attr <- struct_attributes(ids)
ctl_dt <- merge(ind, attr, by = "catchment")
ctl_dt[, `:=`(aridity_z   = as.numeric(scale(aridity)),
              porosity_z  = as.numeric(scale(geol_porosity)),
              carb_z      = as.numeric(scale(carb_rocks_frac)),
              slope_z     = as.numeric(scale(slope_mean)),
              sm_z        = as.numeric(scale(sm_lvl2_mean)))]

ctl <- ctl_dt[, {
   m <- stats::lm(share_structure ~ aridity_z + porosity_z + carb_z +
                     slope_z + sm_z)
   cm <- summary(m)$coefficients
   data.table(term = rownames(cm)[-1],
              estimate = cm[-1, 1], se = cm[-1, 2], p = cm[-1, 4],
              r2 = summary(m)$r.squared, n = nrow(.SD))
}, by = metric]
ctl[, q := stats::p.adjust(p, method = "BH"), by = metric]
fwrite(ctl, file.path(res, paste0("controls", sfx, ".csv")))

## ---- 8. leave-one-structure-out --------------------------------------------
loo <- rbindlist(lapply(struct_levels, function(drop) {
   d <- cells[structure != drop]
   s <- d[, {
      y <- value; g <- factor(gcm); st <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * st))
      ss <- a$`Sum Sq`[1:3]
      data.table(share_gcm = ss[1] / sum(ss),
                 share_structure = ss[2] / sum(ss),
                 share_interaction = ss[3] / sum(ss))
   }, by = .(catchment, metric, ssp, window)]
   s <- merge(s, terc, by = "catchment")
   s[, dropped := drop]
   s[, .(share_structure = median(share_structure),
         share_gcm = median(share_gcm)), by = .(dropped, arid_tercile, metric)]
}))
fwrite(loo, file.path(res, paste0("loo", sfx, ".csv")))

## ---- 9. verdict ------------------------------------------------------------
lowflow_metrics <- c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days")
dry <- tab[arid_tercile == "dry" & metric %in% lowflow_metrics]
n_dry_win <- dry[share_structure > share_gcm, .N]
meanq <- tab[arid_tercile == "dry" & metric == "log10_meanq"]
rng <- tab[metric %in% lowflow_metrics,
           .(min = min(share_structure), max = max(share_structure))]
dry_rng <- tab[metric %in% lowflow_metrics & arid_tercile == "dry",
               .(min = min(share_structure), max = max(share_structure))]

verdict <- c(
   "# STRUCT verdict -- four-structure decomposition",
   "",
   sprintf("Run: %s | objective: %s | seed %d | %d bootstrap resamples",
           Sys.time(), struct_objective, struct_seed, B),
   "",
   "## Design",
   sprintf("- structures: %s", paste(struct_levels, collapse = ", ")),
   sprintf("- cells decomposed: %d, all saturated: %s",
           nrow(shares), all(shares$saturated)),
   sprintf("- GCMs per SSP: %s",
           paste(sprintf("%s=%d", sort(unique(shares$ssp)),
                         sapply(sort(unique(shares$ssp)),
                                function(s) uniqueN(shares[ssp == s]$gcm))),
                 collapse = ", ")),
   "",
   "## Decision",
   sprintf("- structure share > GCM share in %d of %d dry-tercile low-flow summary cells",
           n_dry_win, nrow(dry)),
   sprintf("- structure share across low-flow indicators: %.3f to %.3f (all terciles); %.3f to %.3f (dry)",
           rng$min, rng$max, dry_rng$min, dry_rng$max),
   sprintf("- mean flow (dry): structure %.3f, GCM %.3f",
           meanq$share_structure, meanq$share_gcm),
   "",
   "## Aridity gradient",
   paste(sprintf("- %s: slope %.4f per PET/P unit [%.4f, %.4f], R2 %.3f, CV R2 %.3f",
                 grad_tab$metric, grad_tab$slope, grad_tab$slope_lo,
                 grad_tab$slope_hi, grad_tab$r2, grad_tab$r2_cv), collapse = "\n"),
   "",
   "## Robustness",
   paste(sprintf("- leave-one-out: %s dropped -> dry structure share %.3f",
                 loo[arid_tercile == "dry" & metric == "log10_q95"]$dropped,
                 loo[arid_tercile == "dry" & metric == "log10_q95"]$share_structure),
         collapse = "\n"))
writeLines(verdict, file.path(res, paste0("struct_verdict", sfx, ".md")))
struct_log("STRUCT_30 complete", file = logf)
cat(paste(verdict, collapse = "\n"), "\n")
