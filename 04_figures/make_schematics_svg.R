# make_schematics_svg.R -- editable SVG of the six-structure schematic.
#
#   Rscript 04_figures/make_schematics_svg.R
#
# Writes 04_figures/figM5_concepts.svg and, when rsvg is available, a PDF of the
# same drawing for the manuscript.
#
# Coordinates below are written with y increasing upwards (the hydrologist's
# habit); the SVG user space has y increasing downwards, so every y is passed
# through fy() on the way out. The file is otherwise plain SVG: one <g id="...">
# per model, a rounded <rect> per store, <text> for labels, <line> + a shared
# marker for the connectors, and CSS classes at the top for restyling.

suppressPackageStartupMessages(library(data.table))

root <- normalizePath(".")
setwd(root)
out_svg <- file.path(root, "04_figures", "figM5_concepts.svg")
out_pdf <- file.path(root, "04_figures", "figM5_concepts.pdf")

W <- 160; H <- 104
BW <- 34; BH <- 7.6; RX <- 2; PITCH <- 11.6
fy <- function(y) H - y

esc <- function(x) gsub("&", "&amp;", gsub("<", "&lt;", x))

store <- function(x, y, l1, l2 = NULL, cls = "store") {
   c(sprintf('<rect class="%s" x="%.2f" y="%.2f" width="%.1f" height="%.1f" rx="%.1f"/>',
             cls, x - BW/2, fy(y) - BH/2, BW, BH, RX),
     if (is.null(l2)) {
        sprintf('<text class="lbl" x="%.2f" y="%.2f">%s</text>', x, fy(y) + 0.9, esc(l1))
     } else {
        c(sprintf('<text class="lbl" x="%.2f" y="%.2f">%s</text>', x, fy(y) - 0.5, esc(l1)),
          sprintf('<text class="lbl" x="%.2f" y="%.2f">%s</text>', x, fy(y) + 2.6, esc(l2)))
     })
}

arrow <- function(x, y1, y2)
   sprintf('<line class="flow" x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" marker-end="url(#arrow)"/>',
           x, fy(y1), x, fy(y2))

panel <- function(id, x, ytop, name, boxes) {
   n <- length(boxes)
   ys <- ytop - (seq_len(n) - 1) * PITCH
   g <- c(sprintf('<g id="%s">', id),
          sprintf('<text class="name" x="%.2f" y="%.2f">%s</text>',
                  x, fy(ytop + BH/2 + 5.6), name),
          sprintf('<text class="in" x="%.2f" y="%.2f">P, PET</text>',
                  x, fy(ytop + BH/2 + 2.6)),
          arrow(x, ytop + BH/2 + 2.6, ytop + BH/2 + 0.4))
   for (k in seq_len(n)) {
      b <- boxes[[k]]
      g <- c(g, store(x, ys[k], b[1], if (length(b) > 1) b[2] else NULL))
      if (k < n) g <- c(g, arrow(x, ys[k] - BH/2, ys[k + 1] + BH/2 + 0.4))
   }
   c(g, "</g>")
}

svg <- c(
  sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%dmm" height="%dmm" viewBox="0 0 %d %d">', W, H, W, H),
  '<!-- Six-structure schematic. Edit text, boxes and arrows directly. -->',
  '<defs>',
  '  <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse">',
  '    <path d="M 0 0 L 10 5 L 0 10 z" fill="#666666"/>',
  '  </marker>',
  '  <style>',
  '    text { font-family: Helvetica, Arial, sans-serif; fill: #333333; }',
  '    .name { font-size: 3.6px; font-weight: bold; text-anchor: middle; }',
  '    .in   { font-size: 2.5px; fill: #777777; text-anchor: middle; }',
  '    .lbl  { font-size: 2.6px; text-anchor: middle; }',
  '    .store  { fill: #F1F1F1; stroke: #636363; stroke-width: 0.35; }',
  '    .store2 { fill: #C9C9C9; stroke: #636363; stroke-width: 0.35; }',
  '    .side   { fill: #A6A6A6; stroke: #636363; stroke-width: 0.35; }',
  '    .flow { stroke: #666666; stroke-width: 0.4; }',
  '  </style>',
  '</defs>',
  '<rect width="100%" height="100%" fill="#ffffff"/>')

xs <- c(29, 77, 125)
ytop <- 90

gr_spec <- list(
  GR4J = list(name = "GR4J",
     boxes = list(c("production store", "X1"), c("routing store + UH", "X3, X4"), c("Q")),
     side = "X2"),
  GR5J = list(name = "GR5J",
     boxes = list(c("production store", "X1"), c("routing store + UH", "X3, X4"), c("Q")),
     side = "X2, X5"),
  GR6J = list(name = "GR6J",
     boxes = list(c("production store", "X1"), c("two stores + UH", "X3, X4"), c("Q")),
     side = "X2, X5, X6"))

for (k in seq_along(gr_spec)) {
   s <- gr_spec[[k]]; x <- xs[k]
   svg <- c(svg, panel(s$name, x, ytop, s$name, s$boxes))
   ymid <- ytop - PITCH               # beside the routing store
   sw <- if (nchar(s$side) > 8) 16 else 13
   svg <- c(svg,
      sprintf('<rect class="side" x="%.2f" y="%.2f" width="%.1f" height="7.4" rx="1.4"/>',
              x + 24 - sw/2, fy(ymid) - 3.7, sw),
      sprintf('<text class="lbl" x="%.2f" y="%.2f">%s</text>', x + 24, fy(ymid) + 0.9, s$side),
      sprintf('<line class="flow" x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f"/>',
              x + BW/2, fy(ymid), x + 24 - sw/2 - 0.4, fy(ymid)))
}

ybot <- 50
svg <- c(svg, panel("HBV", xs[1], ybot, "HBV",
   list(c("snow routine (inert)"), c("soil", "BETA, FC, LPrat"),
        c("reservoirs", "k0, k1, k2"), c("Q"))))
svg <- c(svg, panel("IHACRES", xs[2], ybot, "IHACRES",
   list(c("moisture deficit", "CMD (d, f)"), c("effective rain", "U"),
        c("two stores q + s", "tau_q, tau_s, v_s"), c("Q"))))
svg <- c(svg, panel("SIMHYD", xs[3], ybot, "SIMHYD",
   list(c("interception +", "infiltration loss"), c("soil store", "SMSC, SUB"),
        c("groundwater", "CRAK, K"), c("Q"))))

svg <- c(svg, "</svg>")
writeLines(svg, out_svg, useBytes = TRUE)
cat("wrote", out_svg, "-", length(svg), "elements\n")

if (requireNamespace("rsvg", quietly = TRUE)) {
   rsvg::rsvg_pdf(out_svg, out_pdf)
   cat("wrote", out_pdf, "\n")
}
