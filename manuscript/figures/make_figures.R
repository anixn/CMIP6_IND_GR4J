# make_figures.R -- the single producer of every figure in the manuscript.
#
# Source: manuscript/figures/make_figures.R
# Style:  manuscript/figures/theme_academic.R  (00_project-info/standards/FIGURES.md)
# Output: manuscript/figures/figNN_*.pdf  +  figNN_*.png  (identical geometry)
# Register: FIGURES.md (project root) -- IDs, messages, inputs, sizes, status.
#
# Run from the project root:
#   Rscript manuscript/figures/make_figures.R            # all figures
#   Rscript manuscript/figures/make_figures.R fig03     # one figure
#
# Every data figure reads a saved result table from data_processed/ and no
# number in an annotation is typed by hand: correlations, medians, counts and
# shares are computed here from those tables (or parsed from the verdict file
# that owns them). Conceptual flowcharts (fig00, fig01, fig02) are rendered by
# Pele from the Mermaid sources in manuscript/figures/flowcharts/; run
# flowcharts/render_pele.R to rebuild them.

root <- normalizePath(".")
fig  <- file.path(root, "manuscript", "figures")
dp   <- file.path(root, "data_processed")
setwd(root)
source(file.path(fig, "theme_academic.R"))
suppressPackageStartupMessages({
  library(data.table); library(patchwork)
})

want <- commandArgs(trailingOnly = TRUE)
want_fig <- function(id) length(want) == 0L || id %in% want

# ===========================================================================
# Data figures
# ===========================================================================

# --- fig03 -- H1: forcing-skill rank vs low-flow-skill rank -----------------
if (want_fig("fig03")) {
  h1 <- fread(file.path(dp, "lowflow", "h1_rank_pairs.csv"))
  stopifnot(nrow(h1) == 22, !anyNA(h1[, .(forcing_rank, lowflow_rank)]))

  rho <- cor(h1$forcing_rank, h1$lowflow_rank, method = "spearman")
  # CI is owned by the verdict file; read it rather than retype it.
  viv <- readLines(file.path(dp, "lowflow", "h1_verdict.md"), warn = FALSE)
  ci  <- regmatches(viv, regexpr("\\[-?[0-9.]+,\\s*-?[0-9.]+\\]", viv))
  ci  <- if (length(ci)) ci[1] else "[not reported]"

  grid <- data.table(forcing_rank = seq(1, 22, length.out = 100))
  fit  <- lm(lowflow_rank ~ forcing_rank, data = h1)
  pr   <- predict(fit, newdata = grid, interval = "confidence")
  grid <- cbind(grid, as.data.table(pr))

  p3 <- ggplot(h1, aes(forcing_rank, lowflow_rank)) +
    geom_ribbon(data = grid, aes(y = fit, ymin = lwr, ymax = upr),
                fill = pal_grey[["g1"]], colour = NA) +
    geom_abline(slope = 1, intercept = 0, linetype = "dashed",
                colour = pal_grey[["g4"]], linewidth = 0.4) +
    geom_line(data = grid, aes(y = fit), colour = pal_grey[["g7"]],
              linewidth = 0.5) +
    geom_point(shape = 21, size = 1.9, fill = pal_grey[["g7"]],
               colour = "white", stroke = 0.35) +
    # statistics are drawn as separate single-line labels: one fixed 4 mm
    # leading instead of device-specific multi-line spacing
    annotate("text", x = 0.8, y = 27.3, hjust = 0, vjust = 1, size = pt(9),
             colour = ink,
             label = paste0("Spearman \u03c1 = ", sprintf("%.3f", rho))) +
    annotate("text", x = 0.8, y = 26.1, hjust = 0, vjust = 1, size = pt(9),
             colour = ink, label = paste0("95% CI ", ci)) +
    annotate("text", x = 0.8, y = 24.9, hjust = 0, vjust = 1, size = pt(9),
             colour = ink,
             label = "pre-registered failure: \u03c1 > 0.6") +
    scale_x_continuous(breaks = seq(1, 22, 3)) +
    scale_y_continuous(breaks = seq(1, 22, 3)) +
    # rank axes hug the data; the headroom above rank 22 holds the statistics
    coord_cartesian(xlim = c(0.4, 22.6), ylim = c(0.4, 27.5), expand = FALSE) +
    labs(x = "Forcing-skill rank (22 CMIP6 models, out-of-sample 2001\u20132014)",
         y = "Low-flow-skill rank\n(composite, 78 catchments)") +
    theme_paper()
  save_fig(p3, fig, "fig03_h1_rank_divergence", height_mm = 100)
}

# --- fig04 -- H2: GR4J vs GR6J divergence by aridity tercile ----------------
if (want_fig("fig04")) {
  sm <- fread(file.path(dp, "gr6j", "struct_metrics.csv"))[window == "valid"]
  div <- dcast(sm, catchment + arid_tercile + metric ~ structure,
               value.var = "value")
  div[, divergence := GR6J - GR4J]
  div[, arid_tercile := factor(arid_tercile,
                               levels = c("dry", "intermediate", "wet"))]

  terc_fill <- c(dry = pal_grey[["g4"]], intermediate = pal_grey[["g2"]],
                 wet = pal_grey[["g1"]])

  bias_lab <- c(mam7_bias = "7-day minimum bias",
                q95_bias = "Q95 bias",
                lf_volume_bias = "Low-flow volume bias",
                dry_spell_bias = "Dry-spell bias")
  db <- div[metric %in% names(bias_lab)]
  db[, metric := factor(metric, levels = names(bias_lab), labels = bias_lab)]

  # pseudo-log keeps the near-zero medians and the magnitude outliers on one
  # axis (values span 1e-1 to 1e5 percentage points).
  brk <- c(-1e5, -1e4, -1e3, -1e2, -10, 0, 10, 1e2, 1e3, 1e4, 1e5)
  lab <- expression(-10^5, -10^4, -10^3, -10^2, -10, 0, 10,
                    10^2, 10^3, 10^4, 10^5)

  pa <- ggplot(db, aes(arid_tercile, divergence)) +
    geom_hline(yintercept = 0, colour = pal_grey[["g6"]], linewidth = 0.35) +
    geom_boxplot(aes(fill = arid_tercile), width = 0.6, outlier.shape = NA,
                 colour = pal_grey[["g7"]], linewidth = 0.35) +
    facet_wrap(~metric, ncol = 2, scales = "fixed") +
    scale_fill_manual(values = terc_fill, guide = "none") +
    scale_y_continuous(trans = scales::pseudo_log_trans(sigma = 1),
                       breaks = brk, labels = lab) +
    labs(x = NULL, y = "GR6J \u2212 GR4J divergence (percentage points)") +
    theme_paper()

  ln <- div[metric == "logNSE"]
  pb <- ggplot(ln, aes(arid_tercile, divergence)) +
    geom_hline(yintercept = 0, colour = pal_grey[["g6"]], linewidth = 0.35) +
    geom_hline(yintercept = c(-0.1, 0.1), linetype = "dashed",
               colour = pal_grey[["g4"]], linewidth = 0.35) +
    geom_boxplot(aes(fill = arid_tercile), width = 0.55, outlier.shape = NA,
                 colour = pal_grey[["g7"]], linewidth = 0.35) +
    scale_fill_manual(values = terc_fill, guide = "none") +
    scale_y_continuous(limits = c(-0.75, 0.75), breaks = seq(-0.6, 0.6, 0.3)) +
    labs(x = "Aridity tercile",
         y = "logNSE divergence (GR6J \u2212 GR4J)") +
    annotate("text", x = 0.6, y = 0.72, hjust = 0, vjust = 1, size = pt(9),
             colour = ink,
             label = "dashed: 0.10 materiality threshold") +
    theme_paper()

  p4 <- (pa / pb) + plot_layout(heights = c(2.4, 1)) +
    plot_annotation(tag_levels = list(c("a.)", "b.)"))) &
    theme(plot.tag = element_text(size = 11, face = "bold"))
  save_fig(p4, fig, "fig04_h2_structural_divergence", height_mm = 185)
}

# --- fig05 -- H3: observed propagation lags and per-model reproduction ------
if (want_fig("fig05")) {
  lag <- fread(file.path(dp, "prop", "observed_lags.csv"))
  ps  <- fread(file.path(dp, "prop", "prop_model_scores.csv"))
  h1  <- fread(file.path(dp, "lowflow", "h1_rank_pairs.csv"))

  stopifnot(nrow(lag) == 167, nrow(ps) == 22)
  vtxt <- readLines(file.path(dp, "prop", "h3_verdict.md"), warn = FALSE)
  vline <- grep("rho\\(force,prop\\)", vtxt, value = TRUE)
  rho <- as.numeric(regmatches(vline, regexpr("-?[0-9]+\\.[0-9]+", vline)))[1]
  if (!is.finite(rho)) {
    rho <- cor(h1$forcing_rank[match(ps$model, h1$model)], ps$prop_share,
               method = "spearman")
  }

  nlag <- lag[, .N, by = L_obs][order(L_obs)]
  nlag[, L_obs := factor(L_obs, levels = sort(unique(L_obs)))]

  pa <- ggplot(nlag, aes(L_obs, N)) +
    geom_col(fill = pal_grey[["g5"]], width = 0.62,
             colour = pal_grey[["g7"]], linewidth = 0.3) +
    geom_text(aes(label = N), vjust = -0.5, size = pt(9), colour = ink) +
    scale_y_continuous(expand = expansion(mult = c(0, 0.12))) +
    labs(x = "Observed SPI-12 \u2192 SRI-12 lag (months)",
         y = sprintf("Catchments\n(n = %d)", nrow(lag))) +
    theme_paper()

  ps[, model := reorder(model, prop_share)]
  pb <- ggplot(ps, aes(prop_share, model)) +
    geom_vline(xintercept = 0.80, linetype = "dashed",
               colour = pal_grey[["g5"]], linewidth = 0.4) +
    geom_segment(aes(x = 0.80, xend = prop_share, y = model, yend = model),
                 colour = pal_grey[["g3"]], linewidth = 0.35) +
    geom_point(size = 1.9, colour = pal_grey[["g7"]]) +
    scale_x_continuous(labels = pct_axis(), limits = c(0.79, 1.0),
                       breaks = seq(0.80, 1.0, 0.05), expand = expansion(0)) +
    labs(x = "Propagation share reproduced (|L model \u2212 L observed| \u2264 1 month)",
         y = NULL) +
    annotate("text", x = 0.805, y = 22.5, hjust = 0, vjust = 1, size = pt(9),
             colour = ink, label = "dashed: 0.80 falsification band") +
    annotate("text", x = 0.805, y = 21.5, hjust = 0, vjust = 1, size = pt(9),
             colour = ink,
             label = paste0("Spearman \u03c1(forcing rank, share) = ",
                            sprintf("%.3f", rho))) +
    coord_cartesian(ylim = c(0.4, 22.9), expand = FALSE) +
    theme_paper()

  p5 <- (pa / pb) + plot_layout(heights = c(1, 3.1)) +
    plot_annotation(tag_levels = list(c("a.)", "b.)"))) &
    theme(plot.tag = element_text(size = 11, face = "bold"))
  save_fig(p5, fig, "fig05_h3_propagation", height_mm = 185)
}

# --- fig06 -- H5: LSTM win shares against GR4J and GR6J --------------------
if (want_fig("fig06")) {
  h5 <- fread(file.path(dp, "bench", "h5_lstm_win_rates_pooled.csv"))
  stopifnot(nrow(h5) == 10)

  met_lab <- c(logNSE = "logNSE",
               lf_volume_bias = "Low-flow\nvolume",
               mam7_bias = "7-day\nminimum",
               q95_bias = "Q95",
               dry_spell_bias = "Dry-spell\nduration")
  h5[, metric := factor(metric, levels = names(met_lab), labels = met_lab)]
  # n is a property of the catchment set, identical for both structures.
  ns <- unique(h5[, .(metric, n)])
  stopifnot(nrow(ns) == 5)
  xlab <- setNames(paste0(ns$metric, "\n(n = ", ns$n, ")"), as.character(ns$metric))

  p6 <- ggplot(h5, aes(metric, lstm_win_share, fill = compared_with)) +
    geom_hline(yintercept = 0.5, linetype = "dashed",
               colour = pal_grey[["g5"]], linewidth = 0.4) +
    geom_col(position = position_dodge(width = 0.7), width = 0.64,
             colour = pal_grey[["g7"]], linewidth = 0.3) +
    geom_text(aes(label = pct_axis()(lstm_win_share)),
              position = position_dodge(width = 0.7), vjust = -0.55,
              size = pt(9), colour = ink) +
    scale_fill_manual(values = c(GR4J = pal_grey[["g2"]], GR6J = pal_grey[["g6"]]),
                      name = "Compared with") +
    scale_y_continuous(labels = pct_axis(), limits = c(0, 1.1),
                       breaks = seq(0, 1, 0.2), expand = expansion(0)) +
    scale_x_discrete(labels = xlab) +
    labs(x = NULL, y = "Share of catchments where the LSTM wins") +
    theme_paper()
  save_fig(p6, fig, "fig06_h5_lstm_win_rates", height_mm = 105)
}

# --- fig07 -- H4: seven-term exact variance partition ----------------------
if (want_fig("fig07")) {
  vs <- fread(file.path(dp, "decomp", "variance_shares.csv"))
  term_lv <- c("GCM", "Structure", "GCM \u00d7 structure", "Tail policy",
               "GCM \u00d7 tail", "Structure \u00d7 tail", "3-way")
  long <- melt(vs,
    id.vars = c("catchment", "arid_tercile", "metric", "ssp", "window"),
    measure.vars = c("share_gcm", "share_structure", "share_gcm_struct",
                     "share_tail", "share_gcm_tail", "share_struct_tail",
                     "share_three_way"),
    variable.name = "term", value.name = "share")
  # each row of variance_shares.csv is a true partition, so means are additive
  stopifnot(all(abs(long[, sum(share), by = .(catchment, metric, ssp, window)]$V1 - 1) < 1e-6))
  long[, term := factor(term, levels = rev(c("share_gcm", "share_structure",
                                             "share_tail", "share_gcm_struct",
                                             "share_gcm_tail", "share_struct_tail",
                                             "share_three_way")),
                        labels = rev(c("GCM", "Structure", "Tail policy",
                                       "GCM \u00d7 structure", "GCM \u00d7 tail",
                                       "Structure \u00d7 tail", "3-way")))]

  met_lab <- c(log10_q95 = "Q95",
               log10_mam7 = "7-day minimum",
               lf_ratio_q95 = "Low-tail ratio",
               dry_spell_days = "Dry-spell days",
               log10_meanq = "Mean flow")
  agg <- long[, .(share = mean(share)), by = .(metric, arid_tercile, term)]
  agg[, metric := factor(metric, levels = names(met_lab), labels = met_lab)]
  agg[, arid_tercile := factor(arid_tercile,
                               levels = c("dry", "intermediate", "wet"))]

  # direct labels sit at the centre of the structure segment, which starts
  # after GCM in the stacking order (GCM, Structure, Tail, interactions)
  struct_lab <- agg[, .(share  = share[term == "Structure"],
                        xpos   = share[term == "GCM"] +
                                 share[term == "Structure"] / 2),
                    by = .(metric, arid_tercile)]
  struct_lab[, lab := ifelse(share >= 0.12, pct_axis(accuracy = 1)(share), "")]

  p7 <- ggplot(agg, aes(share, arid_tercile, fill = term)) +
    geom_col(width = 0.64, colour = "white", linewidth = 0.25) +
    geom_text(data = struct_lab, aes(x = xpos, y = arid_tercile, label = lab),
              inherit.aes = FALSE, size = pt(8), colour = "white",
              fontface = "bold") +
    facet_wrap(~metric, ncol = 1, strip.position = "right") +
    scale_fill_manual(values = pal_terms, breaks = term_lv, name = NULL) +
    scale_x_continuous(labels = pct_axis(), breaks = seq(0, 1, 0.25),
                       expand = expansion(mult = c(0, 0.01))) +
    guides(fill = guide_legend(nrow = 2, byrow = TRUE)) +
    labs(x = "Mean variance share (seven-term exact partition)", y = NULL) +
    coord_cartesian(xlim = c(0, 1)) +
    theme_paper() +
    theme(panel.grid.major.y = element_blank(),
          strip.text.y.right = element_text(angle = 0, hjust = 0))
  save_fig(p7, fig, "fig07_h4_variance_decomposition", height_mm = 180)
}

# ===========================================================================
# Conceptual flowcharts -- Pele (pele.run) from flowcharts/*.mmd
# ===========================================================================
# fig00, fig01 and fig02 are rendered by manuscript/figures/flowcharts/
# render_pele.R: Mermaid sources -> SVG by Pele, printed through Edge/Chrome.
# Nodes are rounded rectangles and every connector uses curve: step. This
# script does not redraw them; it checks the printed artefacts exist.
for (stem in c("fig00_graphical_abstract", "fig01_framework", "fig02_dataflow")) {
   for (ext in c("pdf", "png")) {
      fp <- file.path(fig, paste0(stem, ".", ext))
      if (!file.exists(fp))
         warning(stem, ".", ext, " missing; run flowcharts/render_pele.R",
                 call. = FALSE)
   }
}

# --- fig08 -- the calibrated roster on the ground -------------------------
# Spatial distribution of the 192 catchments calibrated under both structures,
# coloured by the aridity tercile that stratifies every low-flow claim. The
# 242 Tier-1/2 roster and the 192 calibrated subset are stated in the caption;
# the map itself shows only the 192, because that is the analysis roster.
if (want_fig("fig08")) {
  suppressPackageStartupMessages(library(sf))
  sm  <- fread(file.path(dp, "gr6j", "struct_metrics.csv"))
  ros <- unique(sm[, .(catchment, arid_tercile)])
  ros[, id5 := sprintf("%05d", as.integer(catchment))]
  stopifnot(nrow(ros) == 192L, uniqueN(ros$id5) == 192L)

  pol <- sf::st_read(file.path(root, "data_raw", "catchments", "merged",
                               "all_catchments.shp"), quiet = TRUE)
  pol$id5 <- sprintf("%05d", as.integer(as.character(pol$gauge_id)))
  pol$arid_tercile <- ros$arid_tercile[match(pol$id5, ros$id5)]
  pol <- pol[!is.na(pol$arid_tercile), ]
  stopifnot(nrow(pol) == 192L)

  india <- sf::st_read(file.path(root, "India_Shp", "IndiaBoundary.shp"),
                       quiet = TRUE)
  india <- sf::st_transform(india, 4326)

  lv <- c("dry", "intermediate", "wet")
  pol$arid_tercile <- factor(pol$arid_tercile, levels = lv)
  cols <- c(dry = "#A63603", intermediate = "#BDBDBD", wet = "#1F78B4")
  lab <- c(sprintf("Dry (%d)", sum(pol$arid_tercile == "dry")),
           sprintf("Intermediate (%d)", sum(pol$arid_tercile == "intermediate")),
           sprintf("Wet (%d)", sum(pol$arid_tercile == "wet")))

  p8 <- ggplot() +
    geom_sf(data = india, fill = "#F5F5F5", colour = "#9E9E9E", linewidth = 0.3) +
    geom_sf(data = pol, aes(fill = arid_tercile), colour = "#FFFFFF",
            linewidth = 0.15) +
    scale_fill_manual(values = cols, labels = lab, name = "Aridity tercile",
                      drop = FALSE) +
    coord_sf(xlim = c(72, 88), ylim = c(7.5, 25), expand = FALSE) +
    theme_paper() +
    theme(axis.text = element_blank(), axis.ticks = element_blank(),
          panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
          axis.title = element_blank())
  save_fig(p8, fig, "fig08_roster_map", height_mm = 150)
}

cat("done\n")
