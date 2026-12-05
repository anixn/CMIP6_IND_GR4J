# make_figures_struct.R -- figures for the single-objective structural-
# uncertainty paper. Same house style as make_figures.R (theme_academic.R).
#
#   Rscript 04_figures/make_figures_struct.R [fig_id ...]
#
# Every number drawn is read from 01_data/processed/struct/*.csv; nothing is typed
# by hand. Figure IDs
#   figS1  structure vs GCM share by indicator and aridity tercile
#   figS2  the aridity gradient of the structure share
#   figS3  within-family vs cross-family partition
#   figS4  catchment controls of the structure share
#   figS5  leave-one-structure-out robustness

root <- normalizePath(".")
fig  <- file.path(root, "04_figures")
dp   <- file.path(root, "01_data/processed", "struct")   # bulk per-cell table
rs   <- file.path(root, "03_results", "struct")          # aggregate result tables
sfx  <- Sys.getenv("STRUCT_SUFFIX", "_log")
rdp  <- function(x) {
   stem <- paste0(sub("\\.csv$", "", x), sfx, ".csv")
   fread(file.path(if (file.exists(file.path(rs, stem))) rs else dp, stem))
}
setwd(root)
source(file.path(fig, "theme_academic.R"))
suppressPackageStartupMessages({ library(data.table); library(patchwork) })

want <- commandArgs(trailingOnly = TRUE)
want_fig <- function(id) length(want) == 0L || id %in% want

metric_lab <- c(log10_q95 = "Q95", log10_mam7 = "7-day min",
                lf_ratio_q95 = "Low-flow ratio", dry_spell_days = "Dry-spell",
                log10_meanq = "Mean flow")
metric_order <- names(metric_lab)
terc_order <- c("dry", "intermediate", "wet")

prep <- function(d) {
   d[, metric := factor(metric, levels = metric_order, labels = metric_lab)]
   d[, arid_tercile := factor(arid_tercile, levels = terc_order)]
   d
}

# ===========================================================================
# figS1 -- structure vs GCM share by indicator and tercile
# ===========================================================================
if (want_fig("figS1")) {
   d <- prep(rdp("shares_tercile.csv"))

   long <- melt(d[, .(metric, arid_tercile, structure = share_structure,
                      gcm = share_gcm,
                      structure_lo, structure_hi, gcm_lo, gcm_hi)],
                id.vars = c("metric", "arid_tercile"),
                measure.vars = list(share = c("structure", "gcm"),
                                    lo = c("structure_lo", "gcm_lo"),
                                    hi = c("structure_hi", "gcm_hi")),
                variable.name = "source")
   long[, source := factor(source, levels = 1:2, labels = c("Structure", "GCM"))]

   p <- ggplot(long, aes(y = arid_tercile, x = share,
                         colour = source, shape = source)) +
      geom_vline(xintercept = 0.5, linetype = "dotted",
                 colour = pal_grey[["g3"]], linewidth = 0.35) +
      geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.22, linewidth = 0.35) +
      geom_point(size = 2.1, fill = "white", stroke = 0.5) +
      facet_wrap(~metric, nrow = 1) +
      scale_colour_manual(values = c(Structure = pal_terms[["Structure"]],
                                     GCM = pal_terms[["GCM"]])) +
      scale_shape_manual(values = c(Structure = 21, GCM = 24)) +
      scale_x_continuous(limits = c(0, 1), breaks = c(0, 0.5, 1),
                         labels = c("0", "0.5", "1")) +
      labs(x = "Median share of projected low-flow variance (95 % bootstrap CI)",
           y = NULL, colour = NULL, shape = NULL) +
      theme_paper() +
      theme(legend.position = "top")
   save_fig(p, fig, "S01_structure_vs_gcm", height_mm = 62)
}

# ===========================================================================
# figS2 -- aridity gradient
# ===========================================================================
if (want_fig("figS2")) {
   s <- rdp("variance_shares_6struct.csv")
   g <- rdp("gradient_boot.csv")
   s <- prep(s)
   ind <- s[, .(share_structure = mean(share_structure),
                share_gcm = mean(share_gcm),
                aridity = aridity[1]),
            by = .(catchment, arid_tercile, metric)]

   p <- ggplot(ind, aes(aridity, share_structure)) +
      geom_hline(yintercept = 0.5, linetype = "dotted",
                 colour = pal_grey[["g3"]], linewidth = 0.35) +
      geom_point(aes(fill = arid_tercile), shape = 21, size = 1.4,
                 colour = "white", stroke = 0.25, alpha = 0.85) +
      geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
                  colour = pal_grey[["g7"]], fill = pal_grey[["g2"]],
                  linewidth = 0.5) +
      facet_wrap(~metric, nrow = 1) +
      scale_fill_manual(values = c(dry = pal_grey[["g5"]],
                                   intermediate = pal_grey[["g3"]],
                                   wet = pal_grey[["g1"]]), name = "Aridity tercile") +
      scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
      labs(x = "Aridity (PET / P)", y = "Structure share of variance") +
      theme_paper() +
      theme(legend.position = "top")
   save_fig(p, fig, "S02_aridity_gradient", height_mm = 62)
}

# ===========================================================================
# figS3 -- within-family vs cross-family
# ===========================================================================
if (want_fig("figS3")) {
   d <- prep(rdp("shares_tercile.csv"))
   long <- melt(d[, .(metric, arid_tercile,
                      `Within airGR family` = share_within,
                      `Cross-family (HBV)` = share_cross)],
                id.vars = c("metric", "arid_tercile"))
   long[, variable := factor(variable,
                             levels = c("Within airGR family", "Cross-family (HBV)"))]

   p <- ggplot(long, aes(metric, value, fill = variable)) +
      geom_col(position = position_dodge(width = 0.72), width = 0.66,
               colour = pal_grey[["g7"]], linewidth = 0.25) +
      facet_wrap(~arid_tercile, nrow = 1) +
      scale_fill_manual(values = c(`Within airGR family` = pal_terms[["Structure"]],
                                   `Cross-family (HBV)` = pal_grey[["g4"]])) +
      scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
      labs(x = NULL, y = "Share of variance", fill = NULL) +
      theme_paper() +
      theme(axis.text.x = element_text(angle = 30, hjust = 1),
            legend.position = "top")
   save_fig(p, fig, "S03_family_partition", height_mm = 62)
}

# ===========================================================================
# figS4 -- catchment controls
# ===========================================================================
if (want_fig("figS4")) {
   ctl <- rdp("controls.csv")
   ctl[, metric := factor(metric, levels = metric_order, labels = metric_lab)]
   term_lab <- c(aridity_z = "Aridity (PET/P)",
                 porosity_z = "Geological porosity",
                 carb_z = "Carbonate-rock fraction",
                 slope_z = "Mean slope",
                 sm_z = "Soil moisture (level 2)")
   ctl[, term := factor(term, levels = names(term_lab), labels = term_lab)]
   ctl[, sig := fifelse(q < 0.05, "q < 0.05", "n.s.")]

   p <- ggplot(ctl, aes(estimate, term, colour = sig, shape = sig)) +
      geom_vline(xintercept = 0, colour = pal_grey[["g4"]], linewidth = 0.35) +
      geom_errorbarh(aes(xmin = estimate - 1.96 * se, xmax = estimate + 1.96 * se),
                     height = 0.2, linewidth = 0.3) +
      geom_point(size = 1.8, fill = "white", stroke = 0.45) +
      facet_wrap(~metric, nrow = 1) +
      scale_colour_manual(values = c(`q < 0.05` = pal_terms[["Structure"]],
                                     `n.s.` = pal_grey[["g3"]])) +
      scale_shape_manual(values = c(`q < 0.05` = 21, `n.s.` = 1)) +
      labs(x = "Standardised regression coefficient (95 % CI)", y = NULL, colour = NULL, shape = NULL) +
      theme_paper() +
      theme(legend.position = "top")
   save_fig(p, fig, "S04_catchment_controls", height_mm = 62)
}

# ===========================================================================
# figS5 -- leave-one-structure-out
# ===========================================================================
if (want_fig("figS5")) {
   l <- prep(rdp("loo.csv"))[arid_tercile == "dry"]
   l[, dropped := factor(dropped, levels = c("GR4J", "GR5J", "GR6J", "HBV"))]

   p <- ggplot(l, aes(metric, share_structure, fill = dropped)) +
      geom_col(position = position_dodge(width = 0.78), width = 0.7,
               colour = pal_grey[["g7"]], linewidth = 0.25) +
      scale_fill_manual(values = c(GR4J = pal_grey[["g1"]], GR5J = pal_grey[["g3"]],
                                   GR6J = pal_grey[["g5"]], HBV = pal_grey[["g7"]])) +
      scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
      labs(x = NULL, y = "Dry-tercile structure share",
           fill = "Structure dropped") +
      theme_paper() +
      theme(axis.text.x = element_text(angle = 30, hjust = 1),
            legend.position = "top")
   save_fig(p, fig, "S05_leave_one_out", height_mm = 62)
}
