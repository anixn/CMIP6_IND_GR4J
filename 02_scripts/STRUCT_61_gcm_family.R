# STRUCT_61_gcm_family.R -- GCM genealogy and a family-aware sensitivity.
#
#   Rscript STRUCT_61_gcm_family.R
#
# The 14-model shortlist is not 14 independent models. Two pairs share a
# modelling centre and a parent model: MIROC6 / MIROC-ES2L (ES2L embeds the
# MIROC6 atmosphere) and EC-Earth3 / EC-Earth3-Veg-LR (same model, different
# vegetation treatment and resolution). This script
#
#   1. writes the centre of each model (CMIP6 institution_id),
#   2. recomputes the dry-tercile Q95 partition with one member of each related
#      pair removed, keeping the higher-ranked member.
#
# Outputs: 03_results/struct/audit_gcm_family_log.csv,
#          03_results/struct/audit_gcm_centre_log.csv

suppressPackageStartupMessages({ library(data.table) })
.setup_path <- c("STRUCT_00_setup.R", file.path("02_scripts", "STRUCT_00_setup.R"))
source(.setup_path[file.exists(.setup_path)][1])
sfx <- struct_log_suffix

## centre = CMIP6 institution_id; the related pairs are marked explicitly
centre <- data.table(
   gcm = c("EC-Earth3-Veg-LR", "EC-Earth3", "NorESM2-MM", "MIROC-ES2L", "MIROC6",
           "FGOALS-g3", "HadGEM3-GC31-MM", "INM-CM4-8", "BCC-CSM2-MR",
           "ACCESS-ESM1-5", "CanESM5", "CNRM-CM6-1", "MPI-ESM1-2-HR", "GFDL-ESM4"),
   centre = c("EC-Earth-Consortium", "EC-Earth-Consortium", "NCC", "MIROC", "MIROC",
              "CAS", "MOHC", "INM", "BCC", "CSIRO-BOM", "CCCma", "CNRM-CERFACS",
              "MPI-M", "NOAA-GFDL"),
   family = c("EC-Earth3", "EC-Earth3", "NorESM2", "MIROC", "MIROC", "FGOALS",
              "HadGEM3", "INM", "BCC", "ACCESS", "CanESM5", "CNRM", "MPI", "GFDL"))
fwrite(centre, file.path(struct_res_dir, paste0("audit_gcm_centre", sfx, ".csv")))

## related pairs: keep the higher-ranked member
drop_family <- c("MIROC-ES2L", "EC-Earth3")   # ranks 5.0 and 9.0 vs 5.5 and 2.0

fp <- list.files(struct_out_dir,
                 pattern = paste0("^input_metrics_struct_shard.*", sfx, "\\.csv$"),
                 full.names = TRUE)
d <- rbindlist(lapply(fp, fread,
                      colClasses = list(character = c("catchment", "gcm", "ssp",
                                                      "window", "metric",
                                                      "structure"))),
               use.names = TRUE, fill = TRUE)
d <- d[metric == "log10_q95" & arid_tercile == "dry" & is.finite(value)]
d[, catchment := as.character(struct_id(catchment))]

part <- function(dd) {
   dd[, n_obs := .N, by = .(catchment, ssp, window)]
   dd[, n_gcm := uniqueN(gcm), by = .(catchment, ssp, window)]
   dd[, n_str := uniqueN(structure), by = .(catchment, ssp, window)]
   dd <- dd[n_obs == n_gcm * n_str & n_gcm >= 3L]
   dd[, {
      y <- value; g <- factor(gcm); s <- factor(structure)
      a <- stats::anova(stats::lm(y ~ g * s)); ss <- a$`Sum Sq`[1:3]
      .(share_gcm = ss[1] / sum(ss), share_structure = ss[2] / sum(ss),
        n_gcm = uniqueN(gcm), n_par = length(coef(stats::lm(y ~ g * s))))
   }, by = .(catchment, ssp, window)]
}

full <- part(d)
fam  <- part(d[!gcm %in% drop_family])

out <- data.table(
   ensemble = c("14-GCM shortlist", "12-GCM family-reduced"),
   n_gcm = c(unique(full$n_gcm)[1], unique(fam$n_gcm)[1]),
   gcm = c(median(full$share_gcm), median(fam$share_gcm)),
   structure = c(median(full$share_structure), median(fam$share_structure)),
   saturated = c(all(full$n_obs == full$n_par), all(fam$n_obs == fam$n_par)))
fwrite(out, file.path(struct_res_dir, paste0("audit_gcm_family", sfx, ".csv")))

cat("\n=== GCM family structure ===\n")
print(centre[, .N, by = centre][order(-N)])
cat("\n=== dry-tercile Q95 partition, full vs family-reduced ===\n")
print(out, digits = 3)
cat("\nrelated pairs kept (higher-ranked member retained): MIROC6 over MIROC-ES2L,",
    "EC-Earth3-Veg-LR over EC-Earth3\n")
