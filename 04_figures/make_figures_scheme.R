# make_figures_scheme.R -- conceptual structure of the six models.
#
#   Rscript 04_figures/make_figures_scheme.R
#
# One panel per model, drawn as the water path: forcing enters, passes through
# the stores the model carries, and leaves as discharge. Rounded boxes and
# orthogonal connectors; no text between the rows (the explanation belongs in
# the caption).
#
#   figM5_concepts  160 x 104 mm

suppressPackageStartupMessages({
   library(data.table); library(ggplot2); library(ggforce)
})
root <- normalizePath(".")
setwd(root)
source(file.path(root, "04_figures", "theme_academic.R"))
fig <- file.path(root, "04_figures")

## canvas and text helpers (same conventions as make_figures_method.R)
canvas <- function(w, h) {
   ggplot() +
      scale_x_continuous(limits = c(0, w), expand = c(0, 0)) +
      scale_y_continuous(limits = c(0, h), expand = c(0, 0)) +
      theme_void(base_size = 9, base_family = fig_font) +
      theme(plot.margin = margin(0, 0, 0, 0),
            panel.background = element_rect(fill = "white", colour = NA))
}
txt <- function(x, y, label, size = 8.4, face = "plain", colour = ink,
                hjust = 0.5, vjust = 0.5) {
   annotate("text", x = x, y = y, label = label, size = size / .pt,
            family = fig_font, fontface = face, colour = colour,
            hjust = hjust, vjust = vjust)
}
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
## rounded box + label
rbox <- function(x, y, label, w = 34, h = 8.6, fill = pal_grey[["g1"]],
                 size = 5.9) {
   r <- 2
   poly <- data.frame(
      x = c(x - w/2 + r, x + w/2 - r, x + w/2, x + w/2,
            x + w/2 - r, x - w/2 + r, x - w/2, x - w/2),
      y = c(y - h/2, y - h/2, y - h/2 + r, y + h/2 - r,
            y + h/2, y + h/2, y + h/2 - r, y - h/2 + r))
   list(ggforce::geom_shape(data = poly, aes(x, y), radius = unit(r, "mm"),
                            expand = unit(0, "mm"), fill = fill,
                            colour = pal_grey[["g5"]], linewidth = 0.35),
        blk(x, y, strsplit(label, "\n", fixed = TRUE)[[1]], size,
            1.25 * size * 0.3528))
}

## vertical connector with an arrowhead
down <- function(x, y1, y2) {
   annotate("segment", x = x, xend = x, y = y1, yend = y2,
            colour = pal_grey[["g6"]], linewidth = 0.4,
            arrow = grid::arrow(length = unit(1.3, "mm"), type = "closed"))
}

p <- canvas(160, 104)
xs <- c(32, 80, 128)

## ---- top row: GR4J, GR5J, GR6J --------------------------------------------
ytop <- c(88, 74, 60)                 # store, routing, Q
for (k in 1:3) {
   x <- xs[k]
   p <- p +
      txt(x, 101, c("GR4J", "GR5J", "GR6J")[k], size = 3.6, face = "bold") +
      txt(x, 96, "P, PET", size = 2.7, colour = pal_grey[["g5"]]) +
      down(x, 94.2, 92.2) +
      rbox(x, ytop[1], "production store\nX1") +
      down(x, 83.7, 81.7) +
      rbox(x, ytop[2], c("routing store + UH\nX3, X4",
                         "routing store + UH\nX3, X4",
                         "two stores + UH\nX3, X4")[k]) +
      down(x, 69.7, 67.7) +
      rbox(x, ytop[3], "Q", fill = pal_grey[["g2"]]) +
      rbox(x + 24, 81, c("X2", "X2,\nX5", "X2,\nX5,\nX6")[k], w = 13, h = 7.4,
           fill = pal_grey[["g3"]], size = 5.0) +
      annotate("segment", x = x + 17.2, xend = x + 17.6, y = 81, yend = 81,
               colour = pal_grey[["g6"]], linewidth = 0.4)
}

## ---- bottom row ------------------------------------------------------------
ybot <- c(41, 31, 21, 11)
p <- p + txt(xs[1], 52, "HBV", size = 3.6, face = "bold") +
   txt(xs[1], 48.4, "P, PET", size = 2.7, colour = pal_grey[["g5"]]) +
   down(xs[1], 46.6, 45.2) +
   rbox(xs[1], ybot[1], "snow routine (inert)", fill = pal_grey[["g2"]]) +
   down(xs[1], 37.0, 35.0) +
   rbox(xs[1], ybot[2], "soil\nBETA, FC, LPrat") +
   down(xs[1], 27.0, 25.0) +
   rbox(xs[1], ybot[3], "reservoirs\nk0, k1, k2") +
   down(xs[1], 17.0, 15.0) +
   rbox(xs[1], ybot[4], "Q", fill = pal_grey[["g2"]])

p <- p + txt(xs[2], 52, "IHACRES", size = 3.6, face = "bold") +
   txt(xs[2], 48.4, "P, PET", size = 2.7, colour = pal_grey[["g5"]]) +
   down(xs[2], 46.6, 45.2) +
   rbox(xs[2], ybot[1], "moisture deficit\nCMD (d, f)") +
   down(xs[2], 37.0, 35.0) +
   rbox(xs[2], ybot[2], "effective rain\nU") +
   down(xs[2], 27.0, 25.0) +
   rbox(xs[2], ybot[3], "two stores q + s\ntau_q, tau_s, v_s") +
   down(xs[2], 17.0, 15.0) +
   rbox(xs[2], ybot[4], "Q", fill = pal_grey[["g2"]])

p <- p + txt(xs[3], 52, "SIMHYD", size = 3.6, face = "bold") +
   txt(xs[3], 48.4, "P, PET", size = 2.7, colour = pal_grey[["g5"]]) +
   down(xs[3], 46.6, 45.2) +
   rbox(xs[3], ybot[1], "interception +\ninfiltration loss") +
   down(xs[3], 37.0, 35.0) +
   rbox(xs[3], ybot[2], "soil store\nSMSC, SUB") +
   down(xs[3], 27.0, 25.0) +
   rbox(xs[3], ybot[3], "groundwater\nCRAK, K") +
   down(xs[3], 17.0, 15.0) +
   rbox(xs[3], ybot[4], "Q", fill = pal_grey[["g2"]])

save_fig(p, fig, "figM5_concepts", height_mm = 104)
