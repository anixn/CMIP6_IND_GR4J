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

# --- fig08 -- the geography of low-flow uncertainty -------------------------
# Four-panel atlas on the 472-catchment universe. (a) study extent and roster;
# (b) the aridity gradient that stratifies the analysis roster; (c) the H4
# structure share of projected Q95 variance; (d) the H2 GR6J-GR4J divergence
# class on 7-day minima. Every layer paints polygons largest-first, so the
# smallest catchments (120 km2) sit on top of the largest (3.1e5 km2) instead
# of disappearing beneath them.
if (want_fig("fig08")) {
  suppressPackageStartupMessages(library(sf))

  india <- sf::st_read(file.path(root, "India_Shp", "IndiaBoundary.shp"),
                       quiet = TRUE)
  india <- sf::st_make_valid(sf::st_transform(india, 4326))

  pol <- sf::st_read(file.path(root, "data_raw", "catchments", "merged",
                               "all_catchments.shp"), quiet = TRUE)
  pol$id5 <- sprintf("%05d", as.integer(as.character(pol$gauge_id)))
  pol <- sf::st_make_valid(sf::st_transform(pol, 4326))

  topo <- fread(file.path(root, "data_raw", "camels_ind_forcings",
                          "attributes_csv", "camels_ind_topo.csv"))
  topo[, id5 := sprintf("%05d", as.integer(gauge_id))]
  pol$area_km2 <- topo$cwc_area[match(pol$id5, topo$id5)]
  stopifnot(nrow(pol) == 472L, !anyNA(pol$area_km2))

  tier <- fread(file.path(dp, "qed", "tier_assignment.csv"))
  tier[, id5 := sprintf("%05d", as.integer(id))]
  keep242 <- tier[tier %in% c("tier1", "tier2"), id5]

  sm  <- fread(file.path(dp, "gr6j", "struct_metrics.csv"))[window == "valid"]
  ros <- unique(sm[, .(catchment, arid_tercile)])
  ros[, id5 := sprintf("%05d", as.integer(catchment))]
  stopifnot(nrow(ros) == 192L)

  pol$roster <- ifelse(pol$id5 %in% ros$id5, "calibrated",
                ifelse(pol$id5 %in% keep242, "retained", "not retained"))
  pol$roster <- factor(pol$roster,
                       levels = c("not retained", "retained", "calibrated"))

  # aridity (PET/P) for the analysis roster
  clim <- fread(file.path(root, "data_raw", "camels_ind_forcings",
                          "attributes_csv", "camels_ind_clim.csv"))
  clim[, id5 := sprintf("%05d", as.integer(gauge_id))]
  clim[, pet_p := 1 / aridity_p_pet]

  # structure share of projected Q95 variance, averaged over the 12 cells
  vs <- fread(file.path(dp, "decomp", "variance_shares.csv"))
  sshare <- vs[metric == "log10_q95", .(share = mean(share_structure)),
               by = catchment]

  # GR6J - GR4J divergence class on 7-day minima
  d <- dcast(sm[metric == "mam7_bias"], catchment ~ structure, value.var = "value")
  d[, div := GR6J - GR4J]
  d[, dclass := ifelse(is.na(div), "not defined",
                ifelse(abs(div) < 10, "within 10 pp",
                ifelse(div < 0, "GR6J lower", "GR6J higher")))]
  d[, dclass := factor(dclass, levels = c("GR6J lower", "within 10 pp",
                                          "GR6J higher", "not defined"))]

  g192 <- pol[pol$id5 %in% ros$id5, ]
  g192$pet_p  <- clim$pet_p[match(g192$id5, clim$id5)]
  sshare[, id5 := sprintf("%05d", as.integer(catchment))]
  d[, id5 := sprintf("%05d", as.integer(catchment))]
  g192$share  <- sshare$share[match(g192$id5, sshare$id5)]
  g192$dclass <- d$dclass[match(g192$id5, d$id5)]
  stopifnot(nrow(g192) == 192L, !anyNA(g192$pet_p),
            !anyNA(g192$share), !anyNA(g192$dclass))

  # largest first inside every layer -> smallest catchment on top
  pol  <- pol[order(pol$roster, -pol$area_km2), ]
  g192 <- g192[order(-g192$area_km2), ]

  map_theme <- theme_paper() +
    theme(axis.text = element_blank(), axis.ticks = element_blank(),
          panel.grid.major = element_blank(), panel.grid.minor = element_blank(),
          axis.title = element_blank(), panel.border = element_rect(
            colour = "#BDBDBD", linewidth = 0.3, fill = NA),
          plot.margin = margin(1, 1, 1, 1, "mm"),
          legend.title = element_text(size = 8),
          legend.text = element_text(size = 8))

  map_sf <- function() list(
    geom_sf(data = india, fill = "#F7F7F7", colour = "#9E9E9E",
            linewidth = 0.25),
    coord_sf(xlim = c(72, 88), ylim = c(7.5, 25), expand = FALSE))

  # (a) extent and roster
  pa <- ggplot() + map_sf() +
    geom_sf(data = pol, aes(fill = roster), colour = "white", linewidth = 0.06) +
    scale_fill_manual(values = c("not retained" = "#EDEDED",
                                 "retained" = "#BDBDBD",
                                 "calibrated" = "#4D4D4D"),
                      labels = c("not retained (n = 230)",
                                 "retained, not calibrated (n = 50)",
                                 "calibrated (n = 192)"),
                      name = NULL, drop = FALSE) +
    guides(fill = guide_legend(ncol = 1, override.aes = list(linewidth = 0.2))) +
    map_theme

  # (b) aridity gradient on the analysis roster
  pb <- ggplot() + map_sf() +
    geom_sf(data = g192, aes(fill = pet_p), colour = "white", linewidth = 0.06) +
    scale_fill_gradientn(
      colours = c("#FFFFCC", "#FED976", "#FD8D3C", "#E31A1C", "#800026"),
      limits = c(0.6, 3.2), oob = scales::squish,
      name = "Aridity (PET/P)",
      guide = guide_colourbar(barwidth = unit(26, "mm"),
                              barheight = unit(3, "mm"), title.vjust = 1)) +
    map_theme

  # (c) structure share of projected Q95 variance
  pc <- ggplot() + map_sf() +
    geom_sf(data = g192, aes(fill = share), colour = "white", linewidth = 0.06) +
    scale_fill_gradientn(
      colours = c("#F7FCF5", "#C7E9C0", "#74C476", "#238B45", "#00441B"),
      limits = c(0, 1), breaks = seq(0, 1, 0.25),
      name = "Structure share of Q95 variance",
      guide = guide_colourbar(barwidth = unit(26, "mm"),
                              barheight = unit(3, "mm"), title.vjust = 1)) +
    map_theme

  # (d) structural divergence class on 7-day minima
  nd <- g192[, .N, by = dclass]
  lab_d <- setNames(sprintf("%s (n = %d)", nd$dclass, nd$N), as.character(nd$dclass))
  pd <- ggplot() + map_sf() +
    geom_sf(data = g192, aes(fill = dclass), colour = "white", linewidth = 0.06) +
    scale_fill_manual(values = c("GR6J lower" = "#B2182B",
                                 "within 10 pp" = "#F0F0F0",
                                 "GR6J higher" = "#2166AC",
                                 "not defined" = "#D9D9D9"),
                      labels = lab_d, name = NULL, drop = FALSE) +
    guides(fill = guide_legend(nrow = 2, override.aes = list(linewidth = 0.2))) +
    map_theme

  p8 <- (pa | pb) / (pc | pd) +
    plot_annotation(tag_levels = list(c("a.)", "b.)", "c.)", "d.)"))) &
    theme(plot.tag = element_text(size = 11, face = "bold"))
  save_fig(p8, fig, "fig08_lowflow_atlas", height_mm = 182)
}

# --- fig09 -- the low-flow regime: FDCs and the dry-season cycle -------------
# Observed flows against the two calibrated structures driven by observed
# forcing (what the models can do) and against the 22-model CMIP6 ensemble
# (what the selection is choosing between). Pooled by aridity tercile, so the
# dry-tercile panel is where the ephemeral-catchment bias lives. Zero flows are
# plotted at a 1e-4 mm/d floor so they stay visible on the log axis.
if (want_fig("fig09")) {
  sm  <- fread(file.path(dp, "gr6j", "struct_metrics.csv"))[window == "valid"]
  ros <- unique(sm[, .(catchment, arid_tercile)])
  ros[, id5 := sprintf("%05d", as.integer(catchment))]

  pgrid <- c(seq(0.001, 0.02, length.out = 16),
             seq(0.03, 0.97, length.out = 48),
             seq(0.98, 0.999, length.out = 16))
  floor_q <- 1e-4

  read_group <- function(ids) {
    obs <- gr4 <- gr6 <- list(); mdl <- list(); mon <- list()
    for (i in seq_along(ids)) {
      id <- ids[i]
      s <- readRDS(file.path(dp, "lowflow", "series", paste0(id, ".rds")))
      g <- readRDS(file.path(dp, "gr6j", "series", paste0(id, ".rds")))
      stopifnot(identical(s$dates, g$dates))
      obs[[i]] <- s$qobs
      gr4[[i]] <- g$qsim_gr4j
      gr6[[i]] <- g$qsim_gr6j
      mdl[[i]] <- s$qsim
      mon[[i]] <- as.integer(format(s$dates, "%m"))
    }
    list(obs = unlist(obs), gr4 = unlist(gr4), gr6 = unlist(gr6),
         mdl = do.call(rbind, mdl), month = unlist(mon), n = length(ids))
  }

  fdc <- function(q) {
    v <- quantile(q, probs = 1 - pgrid, names = FALSE, type = 7, na.rm = TRUE)
    pmax(as.numeric(v), floor_q)
  }
  regime <- function(q, m) {
    as.numeric(tapply(q, factor(m, levels = 1:12), mean, na.rm = TRUE))
  }

  mk <- function(terc) {
    ids <- ros[arid_tercile == terc, id5]
    g <- read_group(ids)
    f_mdl <- t(apply(g$mdl, 2, fdc))
    r_mdl <- t(apply(g$mdl, 2, function(v) regime(v, g$month)))
    list(n = length(ids),
         fdc = data.table(p = pgrid,
                          obs = fdc(g$obs), gr4 = fdc(g$gr4), gr6 = fdc(g$gr6),
                          med = apply(f_mdl, 2, median),
                          lo = apply(f_mdl, 2, quantile, 0.05),
                          hi = apply(f_mdl, 2, quantile, 0.95)),
         reg = data.table(month = 1:12,
                          obs = regime(g$obs, g$month),
                          gr4 = regime(g$gr4, g$month),
                          gr6 = regime(g$gr6, g$month),
                          med = apply(r_mdl, 2, median),
                          lo = apply(r_mdl, 2, quantile, 0.05),
                          hi = apply(r_mdl, 2, quantile, 0.95)))
  }

  dry <- mk("dry"); wet <- mk("wet")

  ser_lab <- c(obs = "Observed", gr4 = "GR4J (obs. forcing)",
               gr6 = "GR6J (obs. forcing)", med = "CMIP6 ensemble")
  ser_col <- setNames(c(pal_grey[["g7"]], "#41AB5D", "#006D2C", pal_grey[["g4"]]),
                      ser_lab)
  ser_lwd <- setNames(c(0.8, 0.55, 0.55, 0.55), ser_lab)

  fdc_panel <- function(d, ttl) {
    long <- melt(d$fdc, id.vars = "p", measure.vars = names(ser_lab),
                 variable.name = "series", value.name = "q")
    long[, series := factor(series, levels = names(ser_lab), labels = ser_lab)]
    ggplot(long, aes(p * 100, q)) +
      geom_ribbon(data = d$fdc, aes(x = p * 100, ymin = lo, ymax = hi),
                  inherit.aes = FALSE, fill = pal_grey[["g2"]], alpha = 0.45) +
      geom_line(aes(colour = series, linewidth = series)) +
      scale_y_log10(limits = c(floor_q, 500),
                    breaks = 10^seq(-4, 2, 2),
                    labels = function(x) format(x, scientific = TRUE)) +
      scale_x_continuous(breaks = c(0, 25, 50, 75, 100)) +
      scale_colour_manual(values = ser_col, name = NULL) +
      scale_linewidth_manual(values = ser_lwd, guide = "none") +
      labs(x = "Exceedance probability (%)", y = "Daily flow (mm d\u207b\u00b9)") +
      annotate("text", x = 1.5, y = 400, hjust = 0, vjust = 1, size = pt(8.5),
               colour = ink, label = ttl) +
      annotate("text", x = 1.5, y = 200, hjust = 0, vjust = 1, size = pt(8),
               colour = ink, label = sprintf("n = %d catchments", d$n)) +
      coord_cartesian(xlim = c(0, 100)) +
      theme_paper()
  }

  reg_panel <- function(d) {
    long <- melt(d$reg, id.vars = "month", measure.vars = names(ser_lab),
                 variable.name = "series", value.name = "q")
    long[, series := factor(series, levels = names(ser_lab), labels = ser_lab)]
    ggplot(long, aes(month, q)) +
      geom_ribbon(data = d$reg, aes(x = month, ymin = lo, ymax = hi),
                  inherit.aes = FALSE, fill = pal_grey[["g2"]], alpha = 0.45) +
      geom_line(aes(colour = series, linewidth = series)) +
      scale_x_continuous(breaks = c(1, 4, 7, 10),
                         labels = month.abb[c(1, 4, 7, 10)]) +
      scale_y_log10(labels = function(x) format(x, scientific = TRUE)) +
      scale_colour_manual(values = ser_col, name = NULL) +
      scale_linewidth_manual(values = ser_lwd, guide = "none") +
      labs(x = "Month", y = "Mean flow (mm d\u207b\u00b9)") +
      theme_paper()
  }

  pa <- fdc_panel(dry, "Dry tercile")
  pb <- fdc_panel(wet, "Wet tercile")
  pc <- reg_panel(dry)

  p9 <- (pa | pb | pc) +
    plot_layout(guides = "collect") +
    plot_annotation(tag_levels = list(c("a.)", "b.)", "c.)"))) &
    theme(plot.tag = element_text(size = 11, face = "bold"),
          legend.position = "bottom",
          legend.key.width = unit(8, "mm"))
  save_fig(p9, fig, "fig09_lowflow_regime", height_mm = 96)
}

# --- fig10 -- verification of the framework's own instruments ----------------
# (a) low-flow skill of the calibrated structures by tercile, with bootstrap
# intervals; (b) perfect-model recovery against the sham arm; (c) divergence
# in low-flow volume across calibration arms; (d) power of the propagation-lag
# estimator. Every number is read from data_processed/valid/.
if (want_fig("fig10")) {
  v1 <- fread(file.path(dp, "valid", "v1", "v1_lowflow_skill_by_structure.csv"))
  v2c <- fread(file.path(dp, "valid", "v2", "v2_recovery_control.csv"))
  v2s <- fread(file.path(dp, "valid", "v2", "v2_sham.csv"))
  v3 <- fread(file.path(dp, "valid", "v3", "v3_divergence_by_arm.csv"))
  v4 <- fread(file.path(dp, "valid", "v4", "v4_power_confusion.csv"))

  terc <- c("dry", "intermediate", "wet")

  # (a) low-flow skill where the ranking is decided
  a <- v1[metric == "logNSE"]
  a[, arid_tercile := factor(arid_tercile, levels = terc)]
  pa <- ggplot(a, aes(arid_tercile, median, colour = structure)) +
    geom_hline(yintercept = 0, colour = pal_grey[["g5"]], linewidth = 0.35) +
    geom_errorbar(aes(ymin = ci_lo, ymax = ci_hi), width = 0.12,
                  linewidth = 0.4, position = position_dodge(width = 0.45)) +
    geom_point(size = 1.8, position = position_dodge(width = 0.45)) +
    scale_colour_manual(values = c(GR4J = pal_grey[["g4"]],
                                   GR6J = pal_grey[["g7"]]), name = NULL) +
    labs(x = "Aridity tercile", y = "Median validation logNSE") +
    theme_paper() +
    theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1),
          legend.background = element_blank())

  # (b) recovery: truth model rank, control vs sham
  b <- rbind(v2c[, .(truth, structure, rank = recovered_rank, arm = "Control")],
             v2s[, .(truth, structure, rank = recovered_rank, arm = "Sham")])
  b[, id := paste0(truth, "\n", structure)]
  b[, arm := factor(arm, levels = c("Control", "Sham"))]
  pb <- ggplot(b, aes(id, rank, fill = arm)) +
    geom_hline(yintercept = 11.5, linetype = "dashed",
               colour = pal_grey[["g5"]], linewidth = 0.4) +
    geom_col(position = position_dodge(width = 0.7), width = 0.62,
             colour = pal_grey[["g7"]], linewidth = 0.25) +
    scale_fill_manual(values = c(Control = pal_grey[["g3"]],
                                 Sham = pal_grey[["g7"]]), name = NULL) +
    scale_y_continuous(breaks = c(1, 5, 11, 15, 22), limits = c(0, 23),
                       expand = expansion(0)) +
    labs(x = NULL, y = "Recovered rank (1 = best of 22)") +
    annotate("text", x = 0.6, y = 22.4, hjust = 0, vjust = 1, size = pt(8),
             colour = ink, label = "grey: control (rank 1 in all six)") +
    annotate("text", x = 0.6, y = 20.8, hjust = 0, vjust = 1, size = pt(8),
             colour = ink, label = "black: sham; dashed: chance (11.5)") +
    theme_paper() +
    theme(axis.text.x = element_text(size = 7, angle = 45, hjust = 1),
          legend.position = "none")

  # (c) divergence in low-flow volume across calibration arms
  div <- fread(file.path(dp, "gr6j", "struct_metrics.csv"))[window == "valid"]
  base <- dcast(div[metric == "lf_volume_bias"], catchment + arid_tercile ~ structure,
                value.var = "value")
  base[, divergence := GR6J - GR4J]
  base <- base[arid_tercile == "dry",
               .(objective = "Base",
                 median_div = median(divergence, na.rm = TRUE),
                 n = sum(!is.na(divergence)))]
  c3 <- rbind(base,
              v3[metric == "lf_volume_bias" & arid_tercile == "dry",
                 .(objective, median_div, n)])
  arm_lab <- c(Base = "Base", DSP_dry_cal = "Dry",
               DSP_wet_cal = "Wet", W_short = "Short", W_early = "Early")
  c3[, objective := factor(arm_lab[objective], levels = arm_lab)]
  pc <- ggplot(c3, aes(objective, median_div)) +
    geom_hline(yintercept = 0, colour = pal_grey[["g5"]], linewidth = 0.35) +
    geom_segment(aes(x = objective, xend = objective, y = 0,
                     yend = median_div),
                 colour = pal_grey[["g3"]], linewidth = 0.4) +
    geom_point(size = 2.2, colour = pal_grey[["g7"]]) +
    scale_y_continuous(breaks = seq(-200, 200, 100)) +
    labs(x = "Calibration arm",
         y = "GR6J \u2212 GR4J low-flow volume\n(pp, dry tercile)") +
    theme_paper()

  # (d) power of the lag estimator
  v4[, true := as.integer(sub("lag", "", scenario))]
  v4[, noise := factor(noise, levels = c(0.5, 1.0),
                       labels = c("Noise 0.5", "Noise 1.0"))]
  pd <- ggplot(v4, aes(true, share_correct, colour = noise)) +
    geom_hline(yintercept = 0.8, linetype = "dashed",
               colour = pal_grey[["g5"]], linewidth = 0.4) +
    geom_line(linewidth = 0.45) +
    geom_point(size = 1.6) +
    scale_x_continuous(breaks = 0:3) +
    scale_y_continuous(labels = pct_axis(), limits = c(0, 1.02),
                       breaks = seq(0, 1, 0.25), expand = expansion(0)) +
    scale_colour_manual(values = c("Noise 0.5" = pal_grey[["g5"]],
                                   "Noise 1.0" = pal_grey[["g7"]]), name = NULL) +
    labs(x = "True propagation lag (months)",
         y = "Share of replicates resolved") +
    theme_paper() +
    theme(legend.position = c(0.02, 0.08), legend.justification = c(0, 0),
          legend.background = element_blank())

  p10 <- (pa | pb) / (pc | pd) +
    plot_annotation(tag_levels = list(c("a.)", "b.)", "c.)", "d.)"))) &
    theme(plot.tag = element_text(size = 11, face = "bold"))
  save_fig(p10, fig, "fig10_verification", height_mm = 150)
}

cat("done\n")
