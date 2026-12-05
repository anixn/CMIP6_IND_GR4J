# make_figures_method.R \u2013 method schematics for the single-objective paper.
#
#   Rscript 04_figures/make_figures_method.R [fig_id ...]
#
# These are conceptual figures: a study workflow, the four structures as a
# component matrix, the saturated partition design, and the analysis windows.
# Nothing here is a map and nothing is a result; the result figures stay in
# make_figures_struct.R. Same house style (theme_academic.R), same 160 mm width,
# drawn at final size and never scaled.
#
#   figM1  study design and workflow
#   figM2  what the four structures are made of
#   figM3  the saturated partition: cells, degrees of freedom, what is reported
#   figM4  calibration, validation and projection windows
#
# Text is placed line by line: the PDF device runs showtext, which ignores
# ggplot2's lineheight, so a single multi-line label would space unevenly.

root <- normalizePath(".")
fig  <- file.path(root, "04_figures")
setwd(root)
source(file.path(fig, "theme_academic.R"))
suppressPackageStartupMessages(library(ggplot2))

want <- commandArgs(trailingOnly = TRUE)
want_fig <- function(id) length(want) == 0L || id %in% want

## \u2014- drawing primitives \u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014\u2014-
# A canvas in millimetres: one data unit is one millimetre at final size.
canvas <- function(w, h) {
   ggplot() +
      scale_x_continuous(limits = c(0, w), expand = c(0, 0)) +
      scale_y_continuous(limits = c(0, h), expand = c(0, 0)) +
      theme_void(base_size = 9, base_family = fig_font) +
      theme(plot.margin = margin(0, 0, 0, 0),
            panel.background = element_rect(fill = "white", colour = NA))
}

# Box outline.
box <- function(x, y, w, h, fill = "white", bcol = pal_grey[["g4"]], lwd = 0.4) {
   annotate("rect", xmin = x - w / 2, xmax = x + w / 2,
            ymin = y - h / 2, ymax = y + h / 2,
            fill = fill, colour = bcol, linewidth = lwd)
}

# Text at a point.
txt <- function(x, y, label, size = 8.4, face = "plain", colour = ink,
                hjust = 0.5, vjust = 0.5) {
   annotate("text", x = x, y = y, label = label, size = size / .pt,
            family = fig_font, fontface = face, colour = colour,
            hjust = hjust, vjust = vjust)
}

# Evenly spaced lines centred on y; step is in millimetres.
blk <- function(x, y, lines, size = 8.4, step = 1.16 * 8.4 * 0.3528,
                face = "plain", colour = ink, hjust = 0.5) {
   n <- length(lines)
   ys <- y + ((n + 1) / 2 - seq_len(n)) * step
   lapply(seq_len(n), function(i) {
      if (!nzchar(lines[i])) return(NULL)
      txt(x, ys[i], lines[i], size = size, face = face, colour = colour,
          hjust = hjust)
   })
}

# Straight connector with a closed arrow head.
arr <- function(x, y, xend, yend, bcol = pal_grey[["g5"]], lwd = 0.35) {
   annotate("segment", x = x, y = y, xend = xend, yend = yend, colour = bcol,
            linewidth = lwd,
            arrow = grid::arrow(type = "closed", length = grid::unit(1.5, "mm")))
}

# Straight line without an arrow head.
seg <- function(x, y, xend, yend, bcol = pal_grey[["g4"]], lwd = 0.35,
                lty = "solid") {
   annotate("segment", x = x, y = y, xend = xend, yend = yend, colour = bcol,
            linewidth = lwd, linetype = lty)
}

# ===========================================================================
# figM1 – study design and workflow
# The two result numbers in the last box are read from the result tables, not
# typed: the figure is rebuilt whenever STRUCT_30/STRUCT_40 rerun.
# ===========================================================================
if (want_fig("figM1")) {
   W <- 160; H <- 160; bw <- 140; cx <- 80
   sc <- 8.5; st <- 1.16 * sc * 0.3528           # text size, line step (mm)

   sh <- data.table::fread(file.path("03_results/struct", "shares_tercile_log.csv"))
   gr <- data.table::fread(file.path("03_results/struct", "gradient_boot_log.csv"))
   dq <- sh[metric == "log10_q95" & arid_tercile == "dry"]
   f3 <- function(x) formatC(x, format = "f", digits = 3)
   f2 <- function(x) formatC(x, format = "f", digits = 2)

   s1 <- c("Observations — CAMELS-IND, 472 catchments, 1981–2014",
           "daily precipitation, maximum and minimum temperature and streamflow,",
           "plus 211 static attributes (terrain, soil, geology)")
   s2 <- c("Roster — 242 catchments with valid streamflow on at least 30 % of days;",
           "192 calibrate under all six structures in 64 / 64 / 64 aridity terciles")
   s3 <- c("CMIP6 — 22 all-variable historical models for the forcing evaluation;",
           "14-model shortlist under ssp126, ssp245, ssp370, ssp585 (2061–2080 gap counted)")
   s4 <- c("Forcing correction — empirical quantile mapping per catchment, variable and",
           "season; fitted 1981–2000 and scored 2001–2014; every value carries a range flag")
   s5b <- c("identical inputs and windows: warm-up 1981, calibration 1982–2000, validation 2001–2014",
            "identical objective: KGE on log-transformed daily discharge")
   s6 <- c("Projection ensemble — 192 catchments × 6 structures × 14/13 GCMs × 4 SSPs",
           "× 3 windows × 5 indicators = 11,520 decomposable cells")
   s7 <- c("Exact two-factor partition — GCM × structure, balanced within every cell;",
           "84 or 78 observations equal the number of parameters, so residual df is zero;",
           "shares are variance fractions (no F, no p), with structure df split 2 + 3")
   s8 <- c("Gradient and robustness — per-catchment share against continuous PET/P;",
           "catchment bootstrap (1,000 resamples, seed 20261118), five-fold cross-validation,",
           "attribute regressions and leave-one-structure-out")
   s9 <- c(sprintf("Dry-tercile Q95: structure %s against GCM %s;",
                   f3(dq$share_structure), f3(dq$share_gcm)),
           sprintf("the two are equal at PET/P = %s",
                   f2(gr[metric == "log10_q95"]$aridity_cross)))

   # six structures across the 140 mm band
   xs <- 10 + (140 / 6) * (seq_len(6) - 0.5)

   p <- canvas(W, H) +
      box(cx, 148.5, bw, 11) + blk(cx, 148.5, s1, sc, st) +
      arr(cx, 143, cx, 137) +
      box(cx, 132.75, bw, 8.5) + blk(cx, 132.75, s2, sc, st) +
      arr(cx, 128.5, cx, 122.5) +
      box(cx, 118.25, bw, 8.5) + blk(cx, 118.25, s3, sc, st) +
      arr(cx, 114, cx, 108) +
      box(cx, 103.75, bw, 8.5) + blk(cx, 103.75, s4, sc, st) +
      # fan out to the six structures
      arr(cx, 99.5, cx, 96.5) +
      seg(xs[1], 96.5, xs[6], 96.5) +
      lapply(xs, function(x) arr(x, 96.5, x, 93.3, lwd = 0.3)) +
      lapply(xs, function(x) box(x, 87.5, 21, 11)) +
      txt(xs[1], 90.2, "GR4J", face = "bold", size = 7.2) + txt(xs[1], 85.4, "4 parameters", size = 7.2) +
      txt(xs[2], 90.2, "GR5J", face = "bold", size = 7.2) + txt(xs[2], 85.4, "5 parameters", size = 7.2) +
      txt(xs[3], 90.2, "GR6J", face = "bold", size = 7.2) + txt(xs[3], 85.4, "6 parameters", size = 7.2) +
      txt(xs[4], 90.2, "HBV", face = "bold", size = 7.2) + txt(xs[4], 85.4, "10 free of 15", size = 7.2) +
      txt(xs[5], 90.2, "IHACRES", face = "bold", size = 7.2) + txt(xs[5], 85.4, "5 parameters", size = 7.2) +
      txt(xs[6], 90.2, "SIMHYD", face = "bold", size = 7.2) + txt(xs[6], 85.4, "7 parameters", size = 7.2) +
      box(cx, 75.75, 142, 8.5, fill = pal_grey[["g1"]], bcol = pal_grey[["g4"]]) +
      blk(cx, 75.75, s5b, 7.6, 1.16 * 7.6 * 0.3528) +
      arr(cx, 71.5, cx, 65.5) +
      box(cx, 61.25, bw, 8.5) + blk(cx, 61.25, s6, sc, st) +
      arr(cx, 57, cx, 51) +
      box(cx, 45.5, bw, 11) + blk(cx, 45.5, s7, sc, st) +
      arr(cx, 40, cx, 34) +
      box(cx, 28.5, bw, 11) + blk(cx, 28.5, s8, sc, st) +
      arr(cx, 23, cx, 17) +
      box(cx, 12.75, bw, 8.5, fill = pal_grey[["g7"]], bcol = pal_grey[["g7"]]) +
      blk(cx, 12.75, s9, sc, st, colour = "white")
   save_fig(p, fig, "figM1_workflow", height_mm = H)
}

# ===========================================================================
# figM2 – what the six structures are made of
# Two stacked panels share one label column: the nested family on top, the
# three independent structures below. Six columns in one row would force the
# labels and the structure names off a 160 mm canvas.
# ===========================================================================
if (want_fig("figM2")) {
   W <- 160; H <- 140
   cx <- c(95, 118, 141)

   fam <- data.frame(
      label = c("Production store (soil moisture)",
                "Percolation and store split",
                "Unit hydrograph (time base X4)",
                "Routing store (capacity X3)",
                "Exchange, one term (X2)",
                "Exchange, two terms (X2, X5)",
                "Exponential exchange (X6)",
                "Second routing store"),
      gr4j = c(1,1,1,1,1,0,0,0),
      gr5j = c(1,1,1,1,0,1,0,0),
      gr6j = c(1,1,1,1,0,1,1,1),
      stringsAsFactors = FALSE)

   ind <- data.frame(
      label = c("Snow routine (degree day)",
                "Soil routine (BETA, FC)",
                "Three reservoirs (k0, k1, k2)",
                "CMD store (d, f)",
                "Two-store parallel routing",
                "Interception (INSC)",
                "Infiltration loss (COEFF, SQ)",
                "Soil store (SMSC)",
                "Saturation excess (SUB)",
                "Recharge and baseflow (CRAK, K)"),
      hbv = c(1,1,1, 0,0, 0,0,0,0,0),
      iha = c(0,0,0, 1,1, 0,0,0,0,0),
      sim = c(0,0,0, 0,0, 1,1,1,1,1),
      stringsAsFactors = FALSE)

   cell_at <- function(d, y0, step, p = c("gr4j", "gr5j", "gr6j")) {
      y <- y0 - (seq_len(nrow(d)) - 1) * step
      do.call(rbind, lapply(seq_len(nrow(d)), function(i)
         data.frame(y = y[i], x = cx[seq_along(p)], present = unlist(d[i, p]))))
   }
   ca <- cell_at(fam, 124, 4.4, c("gr4j", "gr5j", "gr6j"))
   cb <- cell_at(ind, 70, 4.4, c("hbv", "iha", "sim"))
   y_fam <- 124 - (seq_len(nrow(fam)) - 1) * 4.4
   y_ind <- 70 - (seq_len(nrow(ind)) - 1) * 4.4

   p <- canvas(W, H) +
      # --- nested family panel ---
      seg(90, 133, 146, 133) +
      seg(90, 133, 90, 131.5) + seg(146, 133, 146, 131.5) +
      txt(118, 135.5, "nested family", size = 7.6) +
      txt(cx[1], 128.5, "GR4J", face = "bold", size = 7.6) +
      txt(cx[2], 128.5, "GR5J", face = "bold", size = 7.6) +
      txt(cx[3], 128.5, "GR6J", face = "bold", size = 7.6) +
      txt(89, y_fam, fam$label, hjust = 1, size = 6.9) +
      annotate("point", x = ca$x[ca$present == 1], y = ca$y[ca$present == 1],
               shape = 21, size = 1.9, fill = pal_grey[["g6"]],
               colour = "white", stroke = 0.3) +
      annotate("text", x = ca$x[ca$present == 0], y = ca$y[ca$present == 0],
               label = "\u2013", size = 6.9 / .pt, family = fig_font,
               colour = pal_grey[["g3"]]) +
      txt(89, 87, "free parameters", hjust = 1, size = 6.9, face = "bold") +
      txt(cx[1], 87, "4", face = "bold", size = 6.9) +
      txt(cx[2], 87, "5", face = "bold", size = 6.9) +
      txt(cx[3], 87, "6", face = "bold", size = 6.9) +
      # --- separator ---
      seg(6, 82.5, 156, 82.5) +
      # --- independent panel ---
      seg(90, 79, 146, 79) +
      seg(90, 79, 90, 77.5) + seg(146, 79, 146, 77.5) +
      txt(118, 81.5, "independent structures", size = 7.6) +
      txt(cx[1], 75.5, "HBV", face = "bold", size = 7.6) +
      txt(cx[2], 75.5, "IHACRES", face = "bold", size = 7.6) +
      txt(cx[3], 75.5, "SIMHYD", face = "bold", size = 7.6) +
      txt(89, y_ind, ind$label, hjust = 1, size = 6.9) +
      annotate("point", x = cb$x[cb$present == 1], y = cb$y[cb$present == 1],
               shape = 21, size = 1.9, fill = pal_grey[["g6"]],
               colour = "white", stroke = 0.3) +
      annotate("text", x = cb$x[cb$present == 0], y = cb$y[cb$present == 0],
               label = "\u2013", size = 6.9 / .pt, family = fig_font,
               colour = pal_grey[["g3"]]) +
      txt(89, 24, "free parameters", hjust = 1, size = 6.9, face = "bold") +
      txt(cx[1], 24, "10", face = "bold", size = 6.9) +
      txt(cx[2], 24, "5", face = "bold", size = 6.9) +
      txt(cx[3], 24, "7", face = "bold", size = 6.9) +
      blk(80, 12, c("The five HBV snow parameters are fixed because the snow routine is inert over Peninsular India",
                    "(minimum daily mean temperature 9.6 \u00b0C). IHACRES fixes the temperature-to-PET factor and SIMHYD",
                    "the PET multiplier, because every structure receives the same Oudin PET series."),
          6.8, 1.35 * 6.8 * 0.3528, colour = pal_grey[["g6"]])
   save_fig(p, fig, "figM2_structures", height_mm = H)
}

# ===========================================================================
# figM3 \u2013 the saturated partition
# ===========================================================================
if (want_fig("figM3")) {
   W <- 160; H <- 96

   gx <- 20 + (seq_len(14) - 1) * 5.9
   gy <- 76 - (seq_len(6) - 1) * 6.0
   grid <- expand.grid(x = gx, y = gy)

   p <- canvas(W, H) +
      txt(4, 91, "(a) the cell", hjust = 0, size = 8, face = "bold") +
      annotate("tile", x = grid$x, y = grid$y, width = 5.4, height = 5.2,
               fill = pal_grey[["g2"]], colour = "white", linewidth = 0.4) +
      annotate("point", x = grid$x, y = grid$y, shape = 19, size = 0.55,
               colour = pal_grey[["g6"]]) +
      txt(16, gy, c("GR4J", "GR5J", "GR6J", "HBV", "IHACRES", "SIMHYD"), hjust = 1, size = 7.6) +
      blk(4, 34, c("14 GCM columns, 6 structure rows: 84 cells = 84 parameters",
                   "13 GCMs where HadGEM3-GC31-MM has no ssp245 or ssp370: 78 cells",
                   "",
                   "one partition per catchment \u00d7 indicator \u00d7 SSP \u00d7 window:",
                   "192 \u00d7 5 \u00d7 4 \u00d7 3 = 11,520 cells"),
          7.8, 1.55 * 7.8 * 0.3528, hjust = 0) +
      # right: the degrees-of-freedom table
      txt(102, 91, "(b) the partition", hjust = 0, size = 8, face = "bold") +
      txt(102, 85, "term", hjust = 0, size = 7.4, colour = pal_grey[["g5"]]) +
      txt(156, 85, "df", hjust = 1, size = 7.4, colour = pal_grey[["g5"]]) +
      seg(102, 83, 156, 83, bcol = pal_grey[["g7"]], lwd = 0.5) +
      txt(102, c(78, 72, 54, 36), size = 8, hjust = 0,
          c("GCM", "Structure", "GCM \u00d7 structure", "Residual (saturated)")) +
      txt(106, c(66.5, 61, 48.5, 43), size = 8, hjust = 0,
          c("within family", "cross family", "within family", "cross family")) +
      txt(156, c(78, 72, 66.5, 61, 54, 48.5, 43, 36), size = 8, hjust = 1,
          c("13", "5", "2", "3", "65", "26", "39", "0")) +
      seg(102, 31.5, 156, 31.5, bcol = pal_grey[["g7"]], lwd = 0.5) +
      blk(4, 12, c("Shares are SS(term) / SS(total), classical eta-squared in this balanced design. Saturation leaves",
                   "no residual df, so no F, no p and no per-cell interval is computed or reported; partial eta-squared",
                   "is identically one and omega-squared is undefined. The five structure df are split into two",
                   "orthogonal blocks (within family 2 df, cross family 3 df) before any share is interpreted."),
          7.2, 1.45 * 7.2 * 0.3528, colour = pal_grey[["g6"]], hjust = 0)
   save_fig(p, fig, "figM3_partition", height_mm = H)
}

# ===========================================================================
# figM4 -- calibration, validation and projection windows
# ===========================================================================
if (want_fig("figM4")) {
   W <- 160; H <- 62

   # two x scales on one canvas: the historical record and the scenario period
   # have different spans, and a single linear year axis would hide the first
   xa <- function(y) 6  + (y - 1981) * (70 / 34)      # 1981-2015 -> 6-76 mm
   xb <- function(y) 82 + (y - 2015) * (72 / 85)      # 2015-2100 -> 82-154 mm

   bar <- function(xmin, xmax, y, fill = "white", bcol = pal_grey[["g4"]],
                   h = 4.4, lwd = 0.35) {
      annotate("rect", xmin = xmin, xmax = xmax, ymin = y - h / 2,
               ymax = y + h / 2, fill = fill, colour = bcol, linewidth = lwd)
   }

   axis_one <- function(f, years, x0, x1) {
      c(list(seg(x0, 12, x1, 12, bcol = pal_grey[["g7"]], lwd = 0.5)),
        lapply(years, function(y) {
           list(seg(f(y), 12, f(y), 10.6, bcol = pal_grey[["g7"]], lwd = 0.5),
                txt(f(y), 8.8, as.character(y), size = 7.2))
        }))
   }

   p <- canvas(W, H) +
      txt(6, 58, "(a) historical evaluation", hjust = 0, size = 8, face = "bold") +
      txt(82, 58, "(b) projection windows", hjust = 0, size = 8, face = "bold") +
      # (a) lane 3: calibration and validation
      bar(xa(1981), xa(1982), 46, pal_grey[["g2"]], pal_grey[["g5"]], 6.6) +
      bar(xa(1982), xa(2001), 46, pal_grey[["g6"]], h = 6.6) +
      bar(xa(2001), xa(2015), 46, pal_grey[["g2"]], h = 6.6) +
      blk(xa(1991.5), 46, c("calibration", "1982\u20132000"), 6.9,
          1.35 * 6.9 * 0.3528, colour = "white") +
      blk(xa(2008), 46, c("validation", "2001\u20132014"), 6.9,
          1.35 * 6.9 * 0.3528) +
      txt(xa(1981.5) + 2.5, 52, "warm-up", 6.6, colour = pal_grey[["g5"]], hjust = 0) +
      # (a) lane 2: forcing correction for scoring
      bar(xa(1981), xa(2001), 35.5, pal_grey[["g2"]], h = 6.6) +
      bar(xa(2001), xa(2015), 35.5, pal_grey[["g6"]], h = 6.6) +
      blk(xa(1991), 35.5, c("EQM fit", "1981\u20132000"), 6.6,
          1.35 * 6.6 * 0.3528) +
      blk(xa(2008), 35.5, c("scored", "out of sample"), 6.4,
          1.35 * 6.4 * 0.3528, colour = "white") +
      # (a) lane 1: forcing correction for the projections
      bar(xa(1981), xa(2015), 24.5, "white", pal_grey[["g5"]], 7, 0.5) +
      blk(xa(1998), 24.5, c("EQM fit on 1981\u20132014,",
                            "applied to the projections"), 6.6,
          1.35 * 6.6 * 0.3528) +
      # (b) the scenario windows
      bar(xb(2015), xb(2021), 24.5, "white", h = 6.4) +
      bar(xb(2021), xb(2041), 24.5, pal_grey[["g6"]], h = 6.4) +
      bar(xb(2041), xb(2061), 24.5, pal_grey[["g6"]], h = 6.4) +
      bar(xb(2061), xb(2081), 24.5, pal_grey[["g1"]], h = 6.4) +
      bar(xb(2081), xb(2100), 24.5, pal_grey[["g6"]], h = 6.4) +
      txt(xb(2031), 24.5, "2021\u20132040", 6.7, colour = "white") +
      txt(xb(2051), 24.5, "2041\u20132060", 6.7, colour = "white") +
      txt(xb(2071), 24.5, "2061\u20132080", 6.7) +
      txt(xb(2090.5), 24.5, "2082\u20132100", 6.7, colour = "white") +
      txt(xb(2071), 30, "archive gap", 6.4, colour = pal_grey[["g5"]]) +
      txt(xb(2015), 30, "2015\u20132020 not analysed", 6.4,
          colour = pal_grey[["g5"]], hjust = 0) +
      axis_one(xa, c(1981, 1990, 2000, 2010, 2015), 6, 76) +
      axis_one(xb, c(2020, 2040, 2060, 2080, 2100), 82, 154)
   save_fig(p, fig, "figM4_windows", height_mm = H)
}

# ===========================================================================
# figM5 -- conceptual structure of the six models
# One panel per model: the stores it carries and the direction water takes
# through them. Deliberately schematic; the component matrix (figM2) carries the
# bookkeeping and the equations are in the papers cited.
# ===========================================================================
# ===========================================================================
# figM5 -- conceptual structure of the six models
# One panel per model: the stores it carries and the direction water takes
# through them. Deliberately schematic; the component matrix (figM2) carries the
# bookkeeping and the equations are in the papers cited.
# ===========================================================================
if (want_fig("figM5")) {
   W <- 160; H <- 132

   mbx <- function(x, y, label, w = 27, h = 8.4, fill = pal_grey[["g1"]]) {
      list(box(x, y, w, h, fill = fill),
           blk(x, y, strsplit(label, "\n", fixed = TRUE)[[1]], 6.2,
               1.35 * 6.2 * 0.3528))
   }

   p <- canvas(W, H)

   ## --- GR4J / GR5J / GR6J ----------------------------------------------------
   xs <- c(38, 80, 122)
   for (k in 1:3) {
      x <- xs[k]
      p <- p + txt(x, 128, c("GR4J", "GR5J", "GR6J")[k], size = 3.6, face = "bold") +
         mbx(x, 120, c("exchange X2", "exchange X2, X5",
                       "exchange X2, X5, X6")[k],
             w = 26, h = 6.2, fill = pal_grey[["g3"]]) +
         arr(x, 116.8, x, 112.4) +
         mbx(x, 108, "production\nstore X1") +
         arr(x, 103.8, x, 101.2) +
         mbx(x, 97, c("routing store\n+ UH (X3, X4)",
                      "routing store\n+ UH (X3, X4)",
                      "two stores\n+ UH (X3, X4)")[k]) +
         arr(x, 92.8, x, 90.2) +
         mbx(x, 86, "Q", fill = pal_grey[["g2"]])
   }

   ## footnote band between the rows
   p <- p + blk(80, 74, c("Schematic only: stores and the direction of water, not the equations. Parameter names follow the text;",
                          "every model also receives the same Oudin PET series and is fitted to the same objective."),
                6.6, 1.35 * 6.6 * 0.3528, colour = pal_grey[["g6"]])

   ## --- bottom row ------------------------------------------------------------
   yl <- 52
   x <- 38
   p <- p + txt(x, yl, "HBV", size = 3.6, face = "bold") +
      mbx(x, 45, "snow routine\n(5 par., inert)", h = 7.6) +
      arr(x, 41.2, x, 39.4) +
      mbx(x, 35, "soil\nBETA, FC, LPrat", h = 7.6) +
      arr(x, 31.2, x, 29.4) +
      mbx(x, 25, "3 reservoirs\nk0, k1, k2", h = 7.6, fill = pal_grey[["g2"]])

   x <- 80
   p <- p + txt(x, yl, "IHACRES", size = 3.6, face = "bold") +
      mbx(x, 45, "moisture deficit\nCMD (d, f)", h = 7.6) +
      arr(x, 41.2, x, 39.4) +
      mbx(x, 35, "effective rain\nU", h = 7.6) +
      arr(x, 31.2, x, 29.4) +
      mbx(x, 25, "two stores\nq + s (tau, v)", h = 7.6, fill = pal_grey[["g2"]])

   x <- 122
   p <- p + txt(x, yl, "SIMHYD", size = 3.6, face = "bold") +
      mbx(x, 47, "interception\nINSC", h = 7.4) +
      arr(x, 43.3, x, 41.5) +
      mbx(x, 37, "infiltration loss\nCOEFF, SQ", h = 7.4) +
      arr(x, 33.3, x, 31.5) +
      mbx(x, 27, "soil store\nSMSC, SUB", h = 7.4) +
      arr(x, 23.3, x, 21.5) +
      mbx(x, 17, "groundwater\nCRAK, K", h = 7.4, fill = pal_grey[["g2"]])

   save_fig(p, fig, "figM5_concepts", height_mm = H)
}
NA
}
