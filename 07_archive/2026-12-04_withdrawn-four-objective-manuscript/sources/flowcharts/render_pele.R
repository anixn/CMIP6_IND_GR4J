# render_pele.R -- render the conceptual flowcharts with Pele (pele.run).
#
# Pele is the Obsidian Mermaid renderer (MIT, https://pele.run). It runs in a
# browser, so this script drives the local Edge/Chrome through chromote:
# it loads the vendored pele.global.js, renders each .mmd source, captures the
# SVG, and prints a 160 mm PDF with the same engine. librsvg is not used: it
# does not resolve Pele's CSS-variable strokes and would drop every connector.
#
# Run from the project root:
#   Rscript manuscript/figures/flowcharts/render_pele.R
#
# Rounded corners: every node uses Mermaid's rounded-rectangle syntax "(...)"
# and the container sets --pele-radius: 8px. Connectors use curve: step, set
# both in each .mmd init directive and in the render options.
#
# fig02 is two Pele diagrams (substrate, roster) composed side by side, because
# Mermaid packs disconnected columns vertically; composing keeps the original
# two-column layout.

root <- normalizePath(".")
fc   <- file.path(root, "manuscript", "figures", "flowcharts")
font <- file.path(root, "manuscript", "figures", "fonts", "Roboto-Regular.ttf")
stopifnot(dir.exists(fc), file.exists(font),
          file.exists(file.path(fc, "pele.global.js")))

edge <- Sys.getenv("CHROMOTE_CHROME",
                   unset = "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")
if (!file.exists(edge))
   stop("no Chromium-based browser found; set CHROMOTE_CHROME to msedge.exe or chrome.exe")
Sys.setenv(CHROMOTE_CHROME = edge)

suppressPackageStartupMessages({
   library(chromote); library(pdftools); library(png)
})

file_url <- function(p) paste0("file:///", gsub("\\\\", "/", normalizePath(p, winslash = "/")))
fig_url  <- file_url(font)

page_html <- function(body) paste0(
'<!doctype html><html><head><meta charset="utf-8">
<style>
@font-face { font-family: Roboto; src: url("', fig_url, '") format("truetype"); }
html, body { margin: 0; padding: 0; background: #ffffff; }
#wrap { --pele-bg:#ffffff; --pele-fg:#1F2D3A; --pele-line:#718096;
        --pele-surface:#D8E8E5; --pele-border:#34495E; --pele-radius:8px;
        font-family: Roboto, sans-serif; }
</style>
<script src="pele.global.js"></script>
</head><body><div id="wrap"></div>
', body, '
</body></html>')

b <- ChromoteSession$new()
on.exit(b$close(), add = TRUE)

# Render one .mmd with Pele and return its SVG string plus natural size.
render_source <- function(stem) {
   src  <- paste(readLines(file.path(fc, paste0(stem, ".mmd")), warn = FALSE), collapse = "\n")
   body <- paste0(
'<script type="text/plain" id="src">
', src, '
</script>
<script>
const source = document.getElementById("src").textContent.trim();
document.fonts.load("16px Roboto").then(function () {
  try {
    const out = pele.render(source, { fontFamily: "Roboto",
      config: { flowchart: { curve: "step" } } });
    const wrap = document.getElementById("wrap");
    wrap.innerHTML = out.svg;
    const svg = wrap.querySelector("svg");
    svg.setAttribute("style", (svg.getAttribute("style") || "") + ";--pele-radius:8px");
    window.__svg = svg.outerHTML; window.__w = out.width; window.__h = out.height;
  } catch (e) { window.__err = String(e); }
});
</script>')
   html <- file.path(fc, paste0(".", stem, ".html"))
   writeLines(page_html(body), html, useBytes = TRUE)
   b$Page$navigate(file_url(html))
   svg <- ""; err <- ""
   for (i in seq_len(100L)) {
      svg <- b$Runtime$evaluate("window.__svg || ''", returnByValue = TRUE)$result$value
      err <- b$Runtime$evaluate("window.__err || ''", returnByValue = TRUE)$result$value
      if (is.character(svg) && nzchar(svg)) break
      if (is.character(err) && nzchar(err)) stop(stem, ": Pele error: ", err)
      Sys.sleep(0.1)
   }
   if (!nzchar(svg)) stop(stem, ": timed out waiting for Pele")
   w <- b$Runtime$evaluate("window.__w", returnByValue = TRUE)$result$value
   h <- b$Runtime$evaluate("window.__h", returnByValue = TRUE)$result$value
   stopifnot(is.numeric(w), is.numeric(h), w > 0, h > 0)
   unlink(html)
   list(svg = svg, w = w, h = h)
}

# Place two Pele SVGs side by side in one outer SVG.
compose_side <- function(left, right, gap = 28) {
   W <- left$w + gap + right$w; H <- max(left$h, right$h)
   l <- sub("^<svg ", '<svg x="0" y="0" ', left$svg)
   r <- sub("^<svg ", sprintf('<svg x="%.0f" y="0" ', left$w + gap), right$svg)
   list(svg = sprintf(paste0('<svg xmlns="http://www.w3.org/2000/svg" class="pele" ',
                             'width="%.0f" height="%.0f" viewBox="0 0 %.0f %.0f">%s%s</svg>'),
                      W, H, W, H, l, r),
        w = W, h = H)
}

# Print a captured SVG at 160 mm width, then rasterise the PDF at 300 dpi.
print_svg <- function(obj, stem) {
   body <- paste0('<div style="line-height:0">', obj$svg, '</div>')
   html <- file.path(fc, paste0(".", stem, ".print.html"))
   writeLines(page_html(body), html, useBytes = TRUE)
   b$Page$navigate(file_url(html))
   Sys.sleep(0.3)
   b$Runtime$evaluate(paste0(
      "document.documentElement.style.margin='0';document.body.style.margin='0';",
      "const s=document.querySelector('svg');",
      "s.style.width='160mm';s.style.height='auto';s.style.maxWidth='none';'ok'"),
      returnByValue = TRUE)

   aspect  <- obj$h / obj$w
   pdf_fp  <- file.path(root, "manuscript", "figures", paste0(stem, ".pdf"))
   res <- b$Page$printToPDF(
      landscape = FALSE, displayHeaderFooter = FALSE, printBackground = TRUE,
      scale = 1, paperWidth = 160 / 25.4, paperHeight = 160 / 25.4 * aspect + 0.02,
      marginTop = 0, marginBottom = 0, marginLeft = 0, marginRight = 0,
      preferCSSPageSize = FALSE)
   b64 <- if (!is.null(res$data)) res$data else res
   writeBin(jsonlite::base64_dec(b64), pdf_fp)

   img <- pdftools::pdf_render_page(pdf_fp, page = 1, dpi = 300)
   png::writePNG(img, file.path(root, "manuscript", "figures", paste0(stem, ".png")))
   writeLines(obj$svg, file.path(fc, paste0(stem, ".svg")), useBytes = TRUE)
   unlink(html)
   cat(sprintf("%-28s %d x %d px  ->  %.0f x %.0f mm\n",
               stem, round(obj$w), round(obj$h), 160, 160 * aspect))
}

for (stem in c("fig00_graphical_abstract", "fig01_framework"))
   print_svg(render_source(stem), stem)

left  <- render_source("fig02_left_substrate")
right <- render_source("fig02_right_roster")
print_svg(compose_side(left, right), "fig02_dataflow")
cat("done\n")
