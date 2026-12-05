# STRUCT_60_audit.R -- pre-submission audit that needs no new simulation.
#
#   Rscript STRUCT_60_audit.R
#
# Covers, in the order of the audit list:
#   T1  interaction share by tercile and indicator; closure of the partition
#   T5  catchment-selection bias: 472 -> 242 -> 192 on aridity and terrain
#   T6  leave-one-GCM-out sensitivity of the GCM share (genealogy proxy)
#   T7  EQM tail-extrapolation frequency by tercile, SSP and window
#   T9  overlap among the five low-flow indicators
#   T11 design rule by SSP as well as window
#   T4  spatial autocorrelation and spatially blocked cross-validation
#
# Outputs: 03_results/struct/audit_*.csv

suppressPackageStartupMessages({ library(data.table); library(sf); library(spdep) })
# setup: resolvable from the project root or from 02_scripts/ (toolkit R3)
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix
res <- struct_res_dir

say <- function(...) cat("\n##", ..., "\n")

## =====================================================================
## T1. interaction share, closure of the partition
## =====================================================================
sh <- fread(file.path(struct_out_dir, paste0("variance_shares_", 6, "struct", sfx, ".csv")))
say("T1 partition closure")
closure <- sh[, max(abs(1 - (share_gcm + share_structure + share_interaction)))]
cat("max |1 - (gcm + structure + interaction)| =", format(closure, scientific = TRUE), "\n")
cat("cells:", nrow(sh), " all saturated:", all(sh$saturated), "\n")
fwrite(data.table(max_closure = closure, n_cells = nrow(sh),
                  all_saturated = all(sh$saturated)),
       file.path(res, paste0("audit_closure", sfx, ".csv")))

int_tab <- sh[metric %in% c("log10_q95", "log10_mam7", "lf_ratio_q95",
                            "dry_spell_days", "log10_meanq"),
              .(interaction = median(share_interaction),
                structure = median(share_structure),
                gcm = median(share_gcm),
                assoc = median(share_structure + share_interaction)),
              by = .(metric, arid_tercile)]
setorder(int_tab, metric, arid_tercile)
fwrite(int_tab, file.path(res, paste0("audit_interaction", sfx, ".csv")))
say("T1 interaction share by tercile")
print(dcast(int_tab, metric ~ arid_tercile, value.var = "interaction"), digits = 3)

## is the interaction larger in the dry tercile? A catchment sits in one tercile
## only, so the comparison is between independent groups, not paired cells.
it <- sh[metric %in% c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days")]
wt <- stats::wilcox.test(it[arid_tercile == "dry"]$share_interaction,
                         it[arid_tercile == "wet"]$share_interaction)
cat(sprintf("\ninteraction, dry vs wet: median %.3f vs %.3f, Wilcoxon p = %.3g\n",
            median(it[arid_tercile == "dry"]$share_interaction),
            median(it[arid_tercile == "wet"]$share_interaction), wt$p.value))

## =====================================================================
## T5. catchment-selection bias
## =====================================================================
say("T5 selection bias across 472 / 242 / 192")
inv <- fread(file.path(struct_root, "01_data/processed/qed/inventory.csv"),
             colClasses = list(character = "id"))
inv[, id := struct_id(id)]
cal <- fread(file.path(struct_out_dir, paste0("struct_calib_summary", sfx, ".csv")),
             colClasses = list(character = "id"))
cal_ids <- struct_id(cal[status == "calibrated", .(n = uniqueN(structure)), by = id][n == 6]$id)

attr <- struct_attributes(sprintf("%05d", 1:99999)[0])   # empty frame with the right schema
base <- file.path(struct_root, "01_data/raw", "camels_ind_forcings", "attributes_csv")
clim <- fread(file.path(base, "camels_ind_clim.csv"))
topo <- fread(file.path(base, "camels_ind_topo.csv"))
for (d in list(clim, topo)) { setnames(d, "gauge_id", "catchment"); d[, catchment := struct_id(catchment)] }
a <- merge(clim[, .(catchment, p_mean_anum, pet_mean_anum, aridity_p_pet, sm_lvl2_mean)],
           topo[, .(catchment, area = cwc_area, slope_mean)], by = "catchment")

a[, group := fifelse(catchment %in% cal_ids, "retained: 192",
              fifelse(catchment %in% inv[final_action %in% c("tier1", "tier2")]$id,
                      "excluded: calibration", "excluded: flow"))]
a[, group := factor(group, levels = c("excluded: flow", "excluded: calibration",
                                      "retained: 192"))]

sel <- a[, .(n = .N,
             aridity = median(aridity_p_pet),
             P = median(p_mean_anum),
             PET = median(pet_mean_anum),
             area = median(area),
             slope = median(slope_mean),
             share_lt1000 = mean(area < 1000, na.rm = TRUE)),
         by = group][order(group)]
## the combined excluded group, for the retained-versus-excluded size contrast
ex_all <- a[group != "retained: 192", .(group = "excluded: all", n = .N,
             aridity = median(aridity_p_pet), P = median(p_mean_anum),
             PET = median(pet_mean_anum), area = median(area),
             slope = median(slope_mean),
             share_lt1000 = mean(area < 1000, na.rm = TRUE))]
sel[, group := as.character(group)]
sel <- rbind(sel, ex_all, use.names = TRUE, fill = TRUE)
fwrite(sel, file.path(res, paste0("audit_selection", sfx, ".csv")))
print(sel, digits = 3)

## exclusion rate by aridity quartile of the full 472
a[, arid_q := cut(aridity_p_pet, quantile(aridity_p_pet, 0:4/4), include.lowest = TRUE)]
exc <- a[, .(n = .N, kept = sum(group == "retained: 192"),
             rate_kept = round(mean(group == "retained: 192"), 3)), by = arid_q][order(arid_q)]
print(exc, digits = 3)
fwrite(exc, file.path(res, paste0("audit_selection_aridity", sfx, ".csv")))

## =====================================================================
## T6. leave-one-GCM-out sensitivity of the GCM share
## =====================================================================
say("T6 leave-one-GCM-out")
fp <- list.files(struct_out_dir,
                 pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
d <- rbindlist(lapply(fp, fread,
                      colClasses = list(character = c("catchment", "gcm", "ssp",
                                                      "window", "metric",
                                                      "structure"))),
               use.names = TRUE, fill = TRUE)
d <- d[metric == "log10_q95" & arid_tercile == "dry" & is.finite(value)]
d[, catchment := struct_id(catchment)]

cell_share <- function(dd) {
   dd[, .(n = .N), by = .(catchment, ssp, window)]
   dd[, {
      y <- value; g <- factor(gcm); s <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * s)); ss <- a$`Sum Sq`[1:3]
      .(share_gcm = ss[1] / sum(ss), share_structure = ss[2] / sum(ss))
   }, by = .(catchment, ssp, window)]
}
full <- cell_share(d)
loo <- rbindlist(lapply(sort(unique(d$gcm)), function(g) {
   x <- cell_share(d[gcm != g])
   data.table(dropped = g, share_gcm = median(x$share_gcm),
              share_structure = median(x$share_structure))
}))
fwrite(loo, file.path(res, paste0("audit_loo_gcm", sfx, ".csv")))
cat("full ensemble: GCM", round(median(full$share_gcm), 3),
    "structure", round(median(full$share_structure), 3), "\n")
cat("leave-one-GCM-out: GCM share", round(min(loo$share_gcm), 3), "-",
    round(max(loo$share_gcm), 3), "| structure share",
    round(min(loo$share_structure), 3), "-", round(max(loo$share_structure), 3), "\n")
print(loo[order(share_gcm)][1:3], digits = 3)

## =====================================================================
## T7. EQM tail extrapolation
## =====================================================================
say("T7 tail extrapolation")
ex <- d[, .(extrapolation = mean(extrapolation_share)), by = .(arid_tercile, ssp, window)]
print(dcast(ex, arid_tercile + ssp ~ window, value.var = "extrapolation"), digits = 3)
ex_t <- d[, .(extrapolation = mean(extrapolation_share),
              worst_cell = max(extrapolation_share, na.rm = TRUE)),
          by = arid_tercile]
print(ex_t, digits = 4)
fwrite(ex_t, file.path(res, paste0("audit_extrapolation", sfx, ".csv")))

## cell-level association between extrapolation and structure share
cs <- merge(sh[metric == "log10_q95"][, catchment := as.character(catchment)],
            unique(d[, .(catchment = as.character(catchment), ssp, window,
                         extrapolation_share)]),
            by = c("catchment", "ssp", "window"))
cat("Spearman(extrapolation share, structure share) =",
    round(cor(cs$extrapolation_share, cs$share_structure, method = "spearman",
              use = "complete.obs"), 3), "\n")

## =====================================================================
## T9. overlap among indicators
## =====================================================================
say("T9 indicator correlation")
dm <- rbindlist(lapply(fp, fread,
                     colClasses = list(character = c("catchment", "gcm", "ssp",
                                                     "window", "metric", "structure"))),
                use.names = TRUE, fill = TRUE)
dm <- dm[is.finite(value)]
dm[, catchment := as.character(struct_id(catchment))]
ind <- dm[, .(value = mean(value)), by = .(catchment, metric)]
wide <- dcast(ind, catchment ~ metric, value.var = "value")
cm <- cor(wide[, -1], method = "spearman", use = "pairwise.complete.obs")
print(round(cm, 2))
fwrite(as.data.table(cm, keep.rownames = "metric"),
       file.path(res, paste0("audit_indicator_cor", sfx, ".csv")))

## =====================================================================
## T11. design rule by SSP as well as window
## =====================================================================
say("T11 design rule by SSP (Q95, dry)")
sty <- d[, .(rng = diff(range(value))), by = .(catchment, ssp, window, gcm)]
rgc <- d[, .(rng = diff(range(value))), by = .(catchment, ssp, window, structure)]
by_ssp <- merge(sty[, .(structure_range = median(rng)), by = .(ssp, window)],
                rgc[, .(gcm_range = median(rng)), by = .(ssp, window)],
                by = c("ssp", "window"))
by_ssp[, ratio := structure_range / gcm_range]
print(by_ssp, digits = 3)
fwrite(by_ssp, file.path(res, paste0("audit_design_by_ssp", sfx, ".csv")))

## =====================================================================
## T4. spatial autocorrelation and blocked cross-validation
## =====================================================================
say("T4 spatial structure of the aridity gradient")
pol <- st_read(file.path(struct_root, "01_data/raw/catchments/merged/all_catchments.shp"),
               quiet = TRUE)
pol <- st_make_valid(st_transform(pol, 4326))
pol$catchment <- struct_id(pol$gauge_id)
cent <- st_coordinates(st_centroid(st_geometry(pol)))
pol$lon <- cent[, 1]; pol$lat <- cent[, 2]

ind2 <- sh[metric == "log10_q95", .(share = mean(share_structure), aridity = aridity[1]),
           by = catchment]
ind2[, catchment := struct_id(catchment)]
g <- merge(as.data.table(st_drop_geometry(pol))[, .(catchment, lon, lat)],
           ind2[, .(catchment, share, aridity)], by = "catchment")
g <- g[complete.cases(g)]
stopifnot(nrow(g) == uniqueN(ind2$catchment))

nb <- knn2nb(knearneigh(cbind(g$lon, g$lat), k = 6))
lw <- nb2listw(nb, style = "W")
resid <- residuals(lm(share ~ aridity, data = g))
mi_tab <- rbindlist(lapply(c("share", "aridity", "residual"), function(q) {
   x <- switch(q, share = g$share, aridity = g$aridity, residual = resid)
   m <- suppressWarnings(moran.test(x, lw))
   data.table(quantity = q, moran_i = unname(m$estimate[1]), p_value = m$p.value)
}))
print(mi_tab, digits = 3)
fwrite(mi_tab, file.path(res, paste0("audit_spatial_moran", sfx, ".csv")))
cat(sprintf("Moran's I (k=6, n=%d): share %.3f | aridity %.3f | residuals %.3f\n",
            nrow(g), mi_tab[quantity == "share"]$moran_i,
            mi_tab[quantity == "aridity"]$moran_i,
            mi_tab[quantity == "residual"]$moran_i))

## random 5-fold (what the manuscript reports) vs spatially blocked
set.seed(struct_seed)
k <- 10L
km <- kmeans(cbind(scale(g$lon), scale(g$lat)), centers = k, nstart = 25)
g$block <- km$cluster
r2 <- function(obs, pred) 1 - sum((obs - pred)^2) / sum((obs - mean(obs))^2)
rmse <- function(obs, pred) sqrt(mean((obs - pred)^2))

rand <- numeric(nrow(g)); blk <- numeric(nrow(g))
set.seed(struct_seed); folds <- sample(rep(1:5, length.out = nrow(g)))
for (f in 1:5) {
   tr <- folds != f
   rand[!tr] <- predict(lm(share ~ aridity, data = g[tr]), newdata = g[!tr])
}
for (b in sort(unique(g$block))) {
   tr <- g$block != b
   blk[!tr] <- predict(lm(share ~ aridity, data = g[tr]), newdata = g[!tr])
}
cv <- data.table(scheme = c("random 5-fold", "spatial 10-block"),
                 r2 = c(r2(g$share, rand), r2(g$share, blk)),
                 rmse = c(rmse(g$share, rand), rmse(g$share, blk)),
                 slope = c(coef(lm(share ~ aridity, data = g))[2], NA_real_))
fwrite(cv, file.path(res, paste0("audit_spatial_cv", sfx, ".csv")))
print(cv, digits = 3)

cat("\naudit complete; tables in", res, "\n")
