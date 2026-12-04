# theme_academic.R -- the one house style for every figure in the paper.
#
# Implements 00_project-info/standards/FIGURES.md (F3, F4, colour system):
#   * Roboto (static Regular + Bold shipped in fonts/), Arial fallback.
#   * Type scheme at final print size: panel label 11 pt bold, axis title and
#     facet strip 10 pt, tick / legend / annotation text 9 pt, nothing < 7 pt.
#   * 160 mm full text width; figures are drawn at final size, never scaled.
#   * Greyscale first. Colour is used only where FIGURES.md justifies it
#     (the seven-term stacked partition), and every colour is double encoded
#     by lightness and a fixed stacking order.
#   * No in-figure titles or captions: the message lives in the manuscript
#     caption and in FIGURES.md; the image carries axes, legends and labels.
#
# Source this file from make_figures.R and use theme_paper(), pal_academic,
# pal_terms and save_fig() only. Never restyle an individual plot.

suppressPackageStartupMessages({
  library(ggplot2); library(scales)
})

MM <- 1 / 25.4                      # millimetres -> inches
FIG_WIDTH_MM  <- 160                # A4 text width per FIGURES.md F4
MIN_TEXT_PT   <- 9                  # smallest type used anywhere in a figure

# --- font -------------------------------------------------------------------
fig_font <- "Arial"
local({
  fdir <- file.path("manuscript", "figures", "fonts")
  reg  <- file.path(fdir, "Roboto-Regular.ttf")
  regb <- file.path(fdir, "Roboto-Bold.ttf")
  if (file.exists(reg) && requireNamespace("sysfonts", quietly = TRUE)) {
    sysfonts::font_add("Roboto", regular = reg,
                       bold = if (file.exists(regb)) regb else reg)
    if (requireNamespace("showtext", quietly = TRUE)) showtext::showtext_auto()
    assign("fig_font", "Roboto", inherits = TRUE)
    message("theme_academic: Roboto registered from ", fdir)
  } else {
    message("theme_academic: Roboto TTF not found, using Arial")
  }
})

# --- ink and palettes -------------------------------------------------------
ink   <- "#333333"                  # all figure text
rule  <- "#333333"                  # panel border, ticks
gridc <- "#E6E6E6"                  # subtle major grid

# Greyscale ramp (FIGURES.md), ordered by series importance.
pal_grey <- c(g1 = "#EEEEEE", g2 = "#C9C9C9", g3 = "#A6A6A6", g4 = "#848484",
              g5 = "#636363", g6 = "#444444", g7 = "#282828")

# Justified colour (H4 seven-term partition only). Main effects are the
# saturated hues; interactions are lighter tints of the same family, so
# lightness double-encodes main effect vs interaction.
pal_terms <- c(
  "GCM"                  = "#0072B2",
  "Structure"            = "#009E73",
  "GCM \u00d7 structure" = "#9ECAE1",
  "Tail policy"          = "#E69F00",
  "GCM \u00d7 tail"      = "#F5E1B0",
  "Structure \u00d7 tail" = "#BFE3D6",
  "3-way"                = "#D9D9D9"
)

# --- theme ------------------------------------------------------------------
theme_paper <- function(base_size = 9, base_family = fig_font) {
  theme_bw(base_size = base_size, base_family = base_family) +
    theme(
      text               = element_text(colour = ink),
      panel.border       = element_rect(colour = rule, linewidth = 0.4, fill = NA),
      panel.grid.major   = element_line(colour = gridc, linewidth = 0.25),
      panel.grid.minor   = element_blank(),
      panel.background   = element_rect(fill = "white", colour = NA),
      axis.line          = element_blank(),
      axis.ticks         = element_line(colour = rule, linewidth = 0.4),
      axis.ticks.length  = unit(1.2, "mm"),
      axis.text          = element_text(colour = ink, size = 9),
      axis.title         = element_text(colour = ink, size = 10),
      axis.title.x       = element_text(margin = margin(t = 3)),
      axis.title.y       = element_text(margin = margin(r = 3)),
      strip.background   = element_rect(fill = "white", colour = rule, linewidth = 0.3),
      strip.text         = element_text(size = 9, colour = ink, hjust = 0),
      plot.title         = element_blank(),
      plot.subtitle      = element_blank(),
      plot.caption       = element_blank(),
      legend.position    = "bottom",
      legend.title       = element_text(size = 9),
      legend.text        = element_text(size = 9),
      legend.key.size    = unit(4, "mm"),
      legend.margin      = margin(t = 1),
      legend.box.spacing = unit(2, "mm"),
      plot.margin        = margin(3, 3, 3, 3, "mm"),
      plot.tag           = element_text(size = 11, face = "bold", colour = ink)
    )
}

# --- output -----------------------------------------------------------------
# Vector PDF (cairo, showtext-outlined so it cannot substitute a font) plus a
# 300-dpi PNG of identical geometry (FIGURES.md F6).
#
# showtext converts points to device units with the dpi it was last told about,
# not with the dpi of the device that is about to open: at the default 72 the
# 300-dpi PNG drew every label a quarter of its print size. Set it per device
# so the PNG is a faithful preview of the PDF.
save_fig <- function(plot, dir, stem, height_mm) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  w <- FIG_WIDTH_MM * MM; h <- height_mm * MM
  has_showtext <- requireNamespace("showtext", quietly = TRUE)
  if (has_showtext) showtext::showtext_opts(dpi = 72)
  ggsave(file.path(dir, paste0(stem, ".pdf")), plot,
         width = w, height = h, units = "in", device = cairo_pdf, bg = "white")
  if (has_showtext) showtext::showtext_opts(dpi = 300)
  ggsave(file.path(dir, paste0(stem, ".png")), plot,
         width = w, height = h, units = "in", dpi = 300,
         device = ragg::agg_png, bg = "white")
  if (has_showtext) showtext::showtext_opts(dpi = 96)
  cat(sprintf("wrote %s.pdf / .png  (%.0f x %.0f mm)\n", stem, FIG_WIDTH_MM, height_mm))
  invisible(plot)
}

# --- small helpers ----------------------------------------------------------
pct_axis <- function(accuracy = 1) label_percent(accuracy = accuracy)

# Text sizes in mm for annotate()/geom_text(), which use mm not pt.
pt <- function(x) x / .pt

# Panel label for single-panel figures ("a.)" style, FIGURES.md F3).
panel_tag <- function(label) {
  paste0(label, ".)")
}
