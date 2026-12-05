# make_figures_paper.R -- the six figures that carry the argument.
#
#   Rscript 04_figures/make_figures_paper.R            # all six
#   Rscript 04_figures/make_figures_paper.R figA figC  # a subset
#
# Every number drawn is read from 03_results/struct/*_log.csv; nothing is typed
# into plotting code, so the figures cannot drift from the tables or the text.
#
#   figA  dry-tercile structure vs GCM share, all five indicators, with CIs
#   figB  per-catchment share against continuous aridity, four indicators
#   figC  skill equivalence of the six structures and their rank agreement
#   figD  within-family vs cross-family blocks, dry tercile
#   figE  projected range: structure ensemble vs GCM ensemble, dry and wet
#   figF  where the share lives: map of the 192 catchments and their aridity

suppressPackageStartupMessages({
   library(data.table); library(ggplot2); library(sf); library(cowplot)
})

struct_id <- function(x) sprintf("%05d", as.integer(sub("_[0-9]+$", "", as.character(x))))
root <- normalizePath(".")
setwd(root)
source(file.path(root, "04_figures", "theme_academic.R"))
fig <- file.path(root, "04_figures")
res <- file.path(root, "03_results", "struct")

rsc <- function(stem) {
   f <- file.path(res, paste0(stem, "_log.csv"))
   if (!file.exists(f)) {
      f <- file.path(root, "01_data/processed/struct", paste0(stem, "_log.csv"))
   }
   data.table::fread(f)
}

want <- commandArgs(trailingOnly = TRUE)
want_fig <- function(id) length(want) == 0L || id %in% want

metric_lab <- c(log10_q95 = "Q95", log10_mam7 = "7-day minimum",
                lf_ratio_q95 = "Low-flow ratio", dry_spell_days = "Dry-spell",
                log10_meanq = "Mean flow")
low <- c("log10_q95", "log10_mam7", "lf_ratio_q95", "dry_spell_days")
terc_order <- c("dry", "intermediate", "wet")
inc <- c(Structure = pal_terms[["Structure"]], GCM = pal_terms[["GCM"]])

## ===========================================================================
## figA -- the headline: dry-tercile shares, every indicator, with CI
## ===========================================================================
if (want_fig("figA")) {
   d <- rsc("shares_tercile")[arid_tercile == "dry" & metric %in% names(metric_lab)]
   # the placebo is separated from the four low-flow indicators
   d[, y := fifelse(metric == "log10_meanq", 1,
                    match(metric, low) + 1.6)]
   d[, lab := metric_lab[metric]]

   lng <- rbind(
      d[, .(y, lab, factor = "Structure", share = share_structure,
            lo = structure_lo, hi = structure_hi)],
      d[, .(y, lab, factor = "GCM", share = share_gcm,
            lo = gcm_lo, hi = gcm_hi)])
   lng[, factor := factor(factor, levels = c("Structure", "GCM"))]

   gr <- rsc("gradient_boot")[metric == "log10_q95"]

   p <- ggplot(lng, aes(share, y, colour = factor, fill = factor)) +
      geom_vline(xintercept = 0.05, linetype = "22", linewidth = 0.4,
                 colour = pal_grey[["g4"]]) +
      geom_hline(yintercept = 1.8, linetype = "22", linewidth = 0.3,
                 colour = pal_grey[["g3"]]) +
      geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.18,
                     linewidth = 0.45, show.legend = FALSE) +
      geom_point(shape = 21, size = 2.2, stroke = 0.5, colour = "white") +
      annotate("text", x = 0.055, y = 7.05, label = "5 % threshold",
               hjust = 0, size = 2.6, colour = pal_grey[["g5"]]) +
      annotate("text", x = 0.99, y = 6.9,
               label = sprintf("equal at PET/P = %.2f [%.2f, %.2f]",
                               gr$aridity_cross, gr$aridity_cross_lo,
                               gr$aridity_cross_hi),
               hjust = 1, size = 2.7, colour = pal_grey[["g5"]]) +
      scale_y_continuous(breaks = c(5.6, 4.6, 3.6, 2.6, 1),
                         labels = c("Q95", "7-day minimum", "Low-flow ratio",
                                    "Dry-spell", "Mean flow"),
                         limits = c(0.3, 7.3)) +
      scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25),
                         expand = expansion(mult = c(0.01, 0.01))) +
      scale_colour_manual(values = inc, name = NULL) +
      scale_fill_manual(values = c(Structure = pal_terms[["Structure"]],
                                   GCM = pal_terms[["GCM"]]), name = NULL) +
      labs(x = expression(paste("share of projected variance, ", eta^2)),
           y = NULL) +
      theme_paper() + theme(legend.position = "top",
                            panel.grid.major.y = element_blank())
   save_fig(p, fig, "Figure_03_dry_tercile_shares", height_mm = 62)
}

## ===========================================================================
## figB -- the aridity gradient
## ===========================================================================
if (want_fig("figB")) {
   sh <- rsc("variance_shares_6struct")[metric %in% low]
   ind <- sh[, .(share_structure = mean(share_structure), aridity = aridity[1],
                 arid_tercile = arid_tercile[1]),
             by = .(catchment, metric)]
   ind[, lab := factor(metric_lab[metric], levels = metric_lab[low])]
   gr <- rsc("gradient_boot")[metric %in% low]
   gr[, lab := factor(metric_lab[metric], levels = metric_lab[low])]
   gr[, txt := sprintf("\u03b2 = %.2f [%.2f, %.2f],  R\u00b2CV = %.2f",
                       slope, slope_lo, slope_hi, r2_cv)]
   br <- unique(sh[, .(aridity, arid_tercile)])[order(aridity)]
   cut1 <- br[arid_tercile == "dry"][.N]$aridity
   cut2 <- br[arid_tercile == "intermediate"][.N]$aridity

   p <- ggplot(ind, aes(aridity, share_structure)) +
      geom_vline(xintercept = c(cut1, cut2), linetype = "22", linewidth = 0.35,
                 colour = pal_grey[["g4"]]) +
      geom_point(shape = 21, size = 1.1, stroke = 0.25, colour = "white",
                 aes(fill = arid_tercile), alpha = 0.85) +
      geom_smooth(method = "lm", formula = y ~ x, colour = pal_terms[["Structure"]],
                  fill = pal_terms[["Structure"]], linewidth = 0.7, alpha = 0.15) +
      geom_text(data = gr, aes(x = -Inf, y = Inf, label = txt),
                hjust = -0.05, vjust = 1.4, size = 2.5, colour = pal_grey[["g6"]],
                inherit.aes = FALSE) +
      facet_wrap(~ lab, nrow = 2, scales = "free_x") +
      scale_fill_manual(values = c(dry = pal_grey[["g7"]],
                                   intermediate = pal_grey[["g4"]],
                                   wet = pal_grey[["g2"]]), name = NULL) +
      scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
      labs(x = "aridity, PET / P", y = expression(paste("per-catchment share, ", eta^2))) +
      theme_paper() + theme(legend.position = "top")
   save_fig(p, fig, "Figure_06_aridity_gradient", height_mm = 112)
}

## ===========================================================================
## figC -- skill equivalence and rank agreement
## ===========================================================================
if (want_fig("figC")) {
   cal <- rsc("struct_calib_summary")
   cal <- cal[status == "calibrated"]
   base <- fread(file.path(root, "01_data/processed/gr6j", "struct_metrics.csv"),
                 colClasses = list(character = "catchment"))
   ter <- unique(base[, .(catchment = struct_id(catchment), arid_tercile)])
   cal[, catchment := struct_id(id)]
   cal <- merge(cal, ter, by = "catchment", all.x = TRUE)
   cal[, group := fifelse(arid_tercile == "dry", "dry tercile", "all catchments")]
   struct_names <- c("GR4J", "GR5J", "GR6J", "HBV", "IHACRES", "SIMHYD")
   cal[, structure := factor(structure, levels = struct_names)]

   pa <- ggplot(cal, aes(structure, lognse_valid, fill = group)) +
      geom_hline(yintercept = 0, linewidth = 0.3, colour = pal_grey[["g4"]]) +
      geom_violin(position = position_dodge(0.8), width = 0.7, linewidth = 0.3,
                  colour = pal_grey[["g5"]], scale = "width") +
      geom_boxplot(position = position_dodge(0.8), width = 0.14, outlier.size = 0.4,
                   linewidth = 0.3, colour = pal_grey[["g7"]], fill = "white") +
      scale_fill_manual(values = c(`all catchments` = pal_grey[["g2"]],
                                   `dry tercile` = pal_grey[["g5"]]), name = NULL) +
      coord_cartesian(ylim = c(-1.2, 1)) +
      labs(x = NULL, y = "validation logNSE (2001-2014)") +
      theme_paper() + theme(legend.position = "top",
                            axis.text.x = element_text(angle = 20, hjust = 1))

   w <- dcast(cal, catchment ~ structure, value.var = "lognse_valid")
   w <- w[complete.cases(w)]
   rho <- outer(names(w)[-1], names(w)[-1], Vectorize(function(a, b)
      cor(w[[a]], w[[b]], method = "spearman", use = "complete.obs")))
   dimnames(rho) <- list(names(w)[-1], names(w)[-1])
   rd <- as.data.frame(as.table(rho))
   names(rd) <- c("a", "b", "rho")
   rd$a <- factor(rd$a, levels = rev(struct_names))
   rd$b <- factor(rd$b, levels = struct_names)

   pb <- ggplot(rd, aes(b, a, fill = rho)) +
      geom_tile(colour = "white", linewidth = 0.5) +
      geom_text(aes(label = sprintf("%.2f", rho)), size = 2.7,
                colour = ifelse(rd$rho > 0.9, "white", ink)) +
      scale_fill_gradient(low = pal_grey[["g2"]], high = pal_terms[["Structure"]],
                          limits = c(0.8, 1), name = "Spearman",
                          breaks = c(0.85, 0.95, 1.00)) +
      guides(fill = guide_colourbar(barwidth = unit(26, "mm"),
                                    barheight = unit(3, "mm"))) +
      labs(x = NULL, y = NULL) +
      theme_paper() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 7.5),
            axis.text.y = element_text(size = 7.5),
            panel.grid = element_blank(),
            legend.text = element_text(size = 7),
            legend.position = "bottom")

   p <- cowplot::plot_grid(pa, pb, nrow = 1, rel_widths = c(1.55, 1),
                           labels = c("(a)", "(b)"), label_size = 9)
   save_fig(p, fig, "Figure_04_structure_skill", height_mm = 78)
}

## ===========================================================================
## figD -- within-family vs cross-family blocks, dry tercile
## ===========================================================================
if (want_fig("figD")) {
   d <- rsc("shares_tercile")[arid_tercile == "dry" & metric %in% names(metric_lab)]
   d[, lab := factor(metric_lab[metric],
                     levels = rev(c(metric_lab[low], "Mean flow")))]
   lng <- rbind(
      d[, .(lab, block = "Within family (2 df)", share = share_within,
            lo = within_lo, hi = within_hi)],
      d[, .(lab, block = "Cross family (3 df)", share = share_cross,
            lo = cross_lo, hi = cross_hi)])

   p <- ggplot(lng, aes(share, lab, fill = block, colour = block)) +
      geom_col(position = position_dodge(0.7), width = 0.62,
               colour = NA, alpha = 0.9) +
      geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.16, linewidth = 0.4,
                     position = position_dodge(0.7)) +
      geom_point(position = position_dodge(0.7), size = 0.9, colour = "white",
                 show.legend = FALSE) +
      scale_fill_manual(values = c(`Within family (2 df)` = pal_grey[["g5"]],
                                   `Cross family (3 df)` = pal_terms[["Structure"]]),
                        name = NULL) +
      scale_colour_manual(values = c(`Within family (2 df)` = pal_grey[["g5"]],
                                     `Cross family (3 df)` = pal_terms[["Structure"]]),
                          name = NULL) +
      scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
      labs(x = expression(paste("share of projected variance, ", eta^2)),
           y = NULL) +
      theme_paper() + theme(legend.position = "top",
                            panel.grid.major.y = element_blank())
   save_fig(p, fig, "Figure_05_variance_blocks", height_mm = 62)
}

## ===========================================================================
## figE -- projected range: structure ensemble vs GCM ensemble
## ===========================================================================
if (want_fig("figE")) {
   tw <- rsc("design_rule_tercile")[metric == "log10_q95"]
   tw <- tw[arid_tercile %in% c("dry", "wet")]
   tw[, terc := factor(arid_tercile, levels = c("dry", "wet"),
                       labels = c("dry tercile", "wet tercile"))]
   lng <- rbind(
      tw[, .(terc, window, factor = "Structure ensemble",
             range = structure_range)],
      tw[, .(terc, window, factor = "GCM ensemble", range = gcm_range)],
      tw[, .(terc, window, factor = "Full ensemble", range = full_range)])
   lng[, factor := factor(factor, levels = c("Structure ensemble", "GCM ensemble",
                                             "Full ensemble"))]

   p <- ggplot(lng, aes(window, range, fill = factor)) +
      geom_col(position = position_dodge(0.78), width = 0.68, colour = NA) +
      facet_wrap(~ terc, nrow = 1) +
      scale_fill_manual(values = c(`Structure ensemble` = pal_terms[["Structure"]],
                                   `GCM ensemble` = pal_terms[["GCM"]],
                                   `Full ensemble` = pal_grey[["g3"]]), name = NULL) +
      scale_y_continuous(expand = expansion(mult = c(0, 0.06))) +
      labs(x = NULL, y = expression(paste("median range in log"[10], " Q95"))) +
      theme_paper() + theme(legend.position = "top",
                            axis.text.x = element_text(angle = 20, hjust = 1))
   save_fig(p, fig, "Figure_08_projected_range", height_mm = 66)
}

## ===========================================================================
## figF -- where the share lives
## ===========================================================================
if (want_fig("figF")) {
   sh <- rsc("variance_shares_6struct")[metric == "log10_q95",
      .(share = mean(share_structure), aridity = aridity[1],
      arid_tercile = arid_tercile[1]), by = catchment]
   sh[, catchment := struct_id(catchment)]
   ## A projected CRS is mandatory for a map (FIGURES.md F9): WGS 84 /
   ## India NSF LCC, in metres, so the zebra scale bar is true at any point.
   crs_map <- 7755
   prj <- function(lon, lat) {
      sf::st_coordinates(sf::st_transform(
         sf::st_as_sf(data.frame(lon = lon, lat = lat),
                      coords = c("lon", "lat"), crs = 4326), crs_map))
   }
   pol <- sf::st_read(file.path(root, "01_data/raw/catchments/merged",
                                "all_catchments.shp"), quiet = TRUE)
   pol <- sf::st_make_valid(sf::st_transform(pol, crs_map))
   pol$catchment <- struct_id(pol$gauge_id)
   pol <- merge(pol, sh, by = "catchment")

   ## gauge coordinates from the CAMELS-IND attributes, not a polygon centroid
   topo <- data.table::fread(file.path(root, "01_data/raw/camels_ind_forcings",
                                        "attributes_csv", "camels_ind_topo.csv"))
   topo[, catchment := struct_id(gauge_id)]
   pt_dt <- merge(topo[, .(catchment, lon = cwc_lon, lat = cwc_lat)],
                  sh, by = "catchment")
   xy <- prj(pt_dt$lon, pt_dt$lat)
   pt_dt[, `:=`(X = xy[, 1], Y = xy[, 2])]

   ind <- sf::st_read(file.path(root, "01_data/external/india_shp",
                                "IndiaBoundary.shp"), quiet = TRUE)
   ind <- sf::st_make_valid(sf::st_transform(ind, crs_map))
   ind <- sf::st_union(ind)
   ind <- sf::st_set_crs(ind, crs_map)

   ## Map furniture required by FIGURES.md F9. The north arrow is the toolkit
   ## SVG used as supplied (never redrawn) and imported as vector geometry;
   ## the bar is a true zebra strip in projected metres, so 500 km is 500 km
   ## after any resize.
   arrow_pic <- {
      tmp_svg <- tempfile(fileext = ".svg")
      ## cairo normalisation only; the artwork is unchanged and unstretched
      rsvg::rsvg_svg(file.path(root, "00_project-info/standards/assets",
                               "north-arrow-2.svg"), tmp_svg)
      grImport2::readPicture(tmp_svg)
   }
   scale_bar <- function(x0, y0, km = 500, seg = 2, h_m = 30000) {
      w <- km * 1000 / seg
      rects <- lapply(seq_len(seg), function(i)
         annotate("rect", xmin = x0 + (i - 1) * w, xmax = x0 + i * w,
                  ymin = y0, ymax = y0 + h_m,
                  fill = if (i %% 2 == 1) pal_grey[["g7"]] else "white",
                  colour = pal_grey[["g7"]], linewidth = 0.3))
      labs <- lapply(0:seg, function(i)
         annotate("text", x = x0 + i * w, y = y0 - 18000,
                  label = if (i == seg) paste0(km, " km") else as.character(km * i / seg),
                  size = 1.9, family = fig_font, colour = pal_grey[["g6"]],
                  vjust = 1))
      c(rects, labs)
   }
   bb <- sf::st_bbox(sf::st_transform(
      sf::st_as_sfc(sf::st_bbox(c(xmin = 68, ymin = 7, xmax = 93.4,
                                  ymax = 24.6), crs = 4326)), crs_map))
   b0 <- prj(71.0, 8.7)

   base_map <- list(
      geom_sf(data = ind, fill = "white", colour = pal_grey[["g5"]],
              linewidth = 0.25, inherit.aes = FALSE),
      geom_sf(data = pol, fill = NA, colour = pal_grey[["g4"]],
              linewidth = 0.10, inherit.aes = FALSE),
      coord_sf(xlim = c(bb[["xmin"]], bb[["xmax"]]),
               ylim = c(bb[["ymin"]], bb[["ymax"]]),
               crs = sf::st_crs(crs_map), expand = FALSE),
      theme_paper(),
      theme(axis.text = element_blank(), axis.ticks = element_blank(),
            axis.title = element_blank(), panel.grid = element_blank(),
            legend.position = "none",
            plot.margin = margin(1, 1, 1, 1, "mm")),
      labs(x = NULL, y = NULL))

   ## inset distribution drawn inside the map frame (bottom-left), in projected
   ## coordinates, so no nested grob is needed
   inset <- function(x, fill, cuts = NULL, lab = NULL, lab2 = NULL) {
      q00 <- prj(83.4, 9.2); q11 <- prj(91.6, 15.4)
      x0 <- q00[1, 1]; y0 <- q00[1, 2]; x1 <- q11[1, 1]; y1 <- q11[1, 2]
      h <- graphics::hist(x, breaks = 20, plot = FALSE)
      xr <- range(x, na.rm = TRUE)
      to_x <- function(v) x0 + (v - xr[1]) / diff(xr) * (x1 - x0)
      w <- (x1 - x0) / length(h$counts)
      top <- y0 + 0.78 * (y1 - y0)
      g <- list(
         annotate("rect", xmin = x0, xmax = x1, ymin = y0, ymax = y1,
                  fill = "white", colour = pal_grey[["g4"]], linewidth = 0.25),
         lapply(seq_along(h$counts), function(k) {
            hh <- h$counts[k] / max(h$counts) * (top - y0 - 30000)
            annotate("rect", xmin = x0 + (k - 1) * w, xmax = x0 + k * w,
                     ymin = y0 + 30000, ymax = y0 + 30000 + hh,
                     fill = fill, colour = NA)
         }),
         annotate("text", x = x0 + 0.15 * (x1 - x0) / 8.2, y = y1 - 30000,
                  label = lab,
                  hjust = 0, vjust = 1, size = 2.1, colour = pal_grey[["g6"]]),
         if (!is.null(lab2))
            annotate("text", x = x0 + 0.15 * (x1 - x0) / 8.2,
                     y = y1 - 30000 - 52000,
                     label = lab2,
                     hjust = 0, vjust = 1, size = 1.8, colour = pal_grey[["g6"]]))
      if (!is.null(cuts)) {
         g <- c(g, lapply(cuts, function(cv)
            annotate("segment", x = to_x(cv), xend = to_x(cv), y = y0 + 30000,
                     yend = top, linetype = "22", linewidth = 0.3,
                     colour = pal_grey[["g6"]])))
      }
      g
   }
   cuts <- as.numeric(stats::quantile(pt_dt$aridity, c(1/3, 2/3)))

   map_a <- ggplot() + base_map +
      geom_point(data = pt_dt, aes(X, Y, fill = share), shape = 21,
                 size = 1.7, stroke = 0.25, colour = "white", family = fig_font) +
      scale_fill_gradientn(colours = c("#F7F7F7", "#A8D5C2", "#2E8B6F", "#0B5D45"),
                           limits = c(0, 1), name = "share, \u03b7\u00b2") +
      scale_bar(b0[1, 1], b0[1, 2]) +
      inset(pt_dt$share, pal_terms[["Structure"]],
            lab = "catchments") +
      annotate("text", x = prj(93.0, 24.3)[1, 1], y = prj(93.0, 24.3)[1, 2],
               label = "(a)", hjust = 1, vjust = 1,
               size = 3.2, fontface = "bold", colour = ink)
   map_b <- ggplot() + base_map +
      geom_point(data = pt_dt, aes(X, Y, fill = aridity), shape = 21,
                 size = 1.6, stroke = 0.25, colour = "white") +
      scale_fill_gradientn(colours = c(pal_grey[["g2"]], pal_grey[["g5"]],
                                       "#E69F00"), name = "PET/P") +
      inset(pt_dt$aridity, "#E69F00", cuts = cuts,
            lab = "catchments", lab2 = "dashed: terciles") +
      annotate("text", x = prj(93.0, 24.3)[1, 1], y = prj(93.0, 24.3)[1, 2],
               label = "(b)", hjust = 1, vjust = 1,
               size = 3.2, fontface = "bold", colour = ink)

   p <- cowplot::plot_grid(map_a, map_b, nrow = 1, rel_widths = c(1, 1))
   ## The toolit north arrow is vector geometry (grImport2), placed once per
   ## panel on the canvas so it is not clipped by the panel viewport.
   p <- cowplot::ggdraw(p) +
      cowplot::draw_grob(grImport2::pictureGrob(
         arrow_pic, width = grid::unit(1, "npc"),
         height = grid::unit(1, "npc")),
         x = 0.022, y = 0.18, width = 0.048, height = 0.155)
   save_fig(p, fig, "Figure_07_catchment_share_map", height_mm = 66)
}

cat("done\n")
