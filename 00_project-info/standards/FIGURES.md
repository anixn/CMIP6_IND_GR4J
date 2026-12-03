# Scientific Figure Standard

**Version:** 3.1 — 2026-11-30  
**Applies to:** data figures, maps, diagrams, and other manuscript visuals.

This document owns figure specification, design, export, modification, and
quality control. Project and run rules live only in
[WORKFLOW.md](WORKFLOW.md). `MUST`, `SHOULD`, and `MAY` have the meanings defined
there.

Journal or publisher instructions take precedence over this standard. Record
the exception in `FIGURES.md` and apply it consistently across the manuscript.

## Figure rules

### F1 — Every figure has a reproducible source

- A figure MUST be generated from a named source file and documented inputs.
  Diagrams MAY use Mermaid or SVG source; photographs MUST record their source
  and permission.
- Data figures MUST read saved, documented inputs. They SHOULD read result
  tables rather than repeat data preparation or analysis.
- Data MUST NOT be retyped into plotting code. Exported PDF, PNG, SVG, TIFF, or
  images pasted into Word MUST NOT be edited by hand.
- Each output file MUST have one producing script or source path. Two scripts
  MUST NOT write the same figure.
- Plotting style MUST come from one shared theme or configuration. Variable,
  model, and category mappings MUST remain consistent across figures.

### F2 — Specify the figure before drawing it

Every figure MUST have one row in `FIGURES.md` containing its ID, file stem,
type, one-sentence message, source script, input data, size, and status.

A complex or multi-panel figure MUST also have a short detail block recording
panels, encodings, statistics, uncertainty, and caption. Simple figures do not
need a duplicate card when the register row is sufficient.

The message states what the reader should conclude; the caption explains what
is shown. Neither may claim more than the data support.

### F3 — Use one readable type scheme

Default scheme: Roboto, designed at final print size. Arial MAY be used as a
fallback; record it. Use no more than three main text sizes per figure:
**11 pt panel labels / 10 pt titles / 9 pt secondary text**. Small insets may
use 8 pt.

| Element | Default | Rule |
|---|---:|---|
| Panel label | 11 pt bold | Lowercase `a.)`, `b.)`; upper-left, clear of data |
| Axis title / optional in-figure title | 10 pt | Left-aligned title; units on axes |
| Tick labels | 9 pt | Minimal decimals and breaks |
| Legend title and text | 9 pt | One shared legend where possible |
| Annotations and map labels | 9 pt | Remove labels before shrinking them |
| Colorbar title and ticks | 9 pt | Include units |
| Inset text / significance marks | 8 pt | Only where density requires it |

- No text may be below **7 pt**. Enlarge or simplify instead.
- Caption type is set by the manuscript and is not part of the image.
- Panel labels MUST use one format throughout a manuscript unless a journal
  requires another.
- Proper symbols such as `°C`, `−`, `×`, and `≥` MUST survive export.
- In ggplot2, annotation `size` is in millimetres; use `size = 9 / .pt` for
  9 pt text. `element_text(size = 9)` already uses points.

### F4 — Design for the final page

- Default full-width size is **160 mm** for A4 with 2.5 cm margins. Use the
  journal width when specified; single-column figures are often 85–90 mm.
- Design at final width and height. Do not draw large and shrink later.
- Colour and palette choices follow the [Colour system](#colour-system) below.
- Keep backgrounds clean, contrast sufficient, gridlines subtle, and spacing
  consistent. Avoid 3D effects, shadows, gradients, and decoration that do not
  carry information.

### F5 — Preserve scientific meaning

- Axis titles MUST include units; mark dimensionless quantities with `(–)`.
- Axis limits and scales MUST be scientifically justified. Do not truncate axes
  to exaggerate differences; use log scales only when justified and labelled.
- Comparable panels MUST use consistent scales, spatial extent, projection,
  and encodings unless a difference is explained.
- Statistical figures MUST identify observed/simulated/reference values,
  sample size, metrics, calibration/validation periods, and meaningful
  uncertainty.
- Maps MUST use an appropriate projected CRS, legible units/classes, explicit
  NoData treatment, and a scale bar or north arrow when needed.
- Official colours MUST be used for established classifications.
- Data, classifications, boundaries, axis limits, or uncertainty MUST NOT be
  changed merely to improve appearance.

### F6 — Export publication files

- Export vector PDF for line art and diagrams; export PNG at **300 dpi** for
  review and office documents. Use 600 dpi for line-art-heavy raster output
  when required.
- PDF and PNG versions MUST have the same stem, dimensions, and content.
- SVG or TIFF MAY be added when the publisher requires them. Avoid JPEG for
  fine lines, text, or sharp boundaries.
- Fonts SHOULD be embedded in vector output. The exported file MUST be opened
  and inspected at 100% or actual print size.

### F7 — Change figures through the source

For every change request:

1. Name the figure, panel, element, and desired result.
2. Classify the change:
   - **Cosmetic:** font, colour, spacing, legend position. Regenerate and check;
     update the date.
   - **Layout:** panel order/count, size, shared axes. Inspect every panel,
     increment `vNNN`, and update the caption if needed.
   - **Data or method:** data, metric, classification, limits, or uncertainty.
     Follow `WORKFLOW.md` R9 before regenerating the figure.
   - **Interpretation:** a change to what the figure claims. Treat it as a
     research decision before drawing.
3. Change the source once; use the shared theme for manuscript-wide changes.
4. Regenerate only the figure when its inputs are unchanged.
5. Compare with the previous version at 100%.
6. Run the F8 checklist and update `FIGURES.md` plus the run record.

### F8 — Final quality gate

A figure may be marked `final` only when all applicable checks pass:

- [ ] Source script/path and input files are recorded and reproduce the figure.
- [ ] Message, panels, encodings, statistics, and caption agree.
- [ ] Typography passes F3.
- [ ] Accessibility and final-page design pass F4.
- [ ] Colour use passes the Colour system (greyscale-first, double encoding,
  approved palettes, no `jet`/`turbo`).
- [ ] Scientific content passes F5.
- [ ] Nothing is clipped, overlapping, or changed outside the requested edit.
- [ ] Dimensions and export pass F6; files were inspected at 100%.
- [ ] `FIGURES.md` and `RUN_SUMMARY.md` are current.

`final` means the figure passed this gate; it does not mean the associated
science is validated or the manuscript is complete.

---

## Colour system

**Greyscale by default. Colour by exception, never as the only carrier of
meaning.** Design every figure in black-and-white first; add colour only when
a row below matches.

### When colour is justified

| Situation | Colour? | Standard |
|---|---|---|
| One or two series | No | Black + ordered greys, line types, open markers |
| Few series against one reference | No | Reference black; alternatives in greys + line types |
| Emphasis of one item among many | One accent | `#B2182B` on the item; everything else grey |
| ≥ 3 heavily overlapping series, or categories position cannot separate | Yes | Okabe–Ito (or Tol Muted) + line types/markers |
| Continuous field (map or image) | Yes | Viridis family or Crameri sequential ramp |
| Signed anomaly with a meaningful zero | Yes | Blue–white–red diverging, centred on the reference |
| Discrete map classes | Yes | Tested qualitative palette, or grey ramp + hatching |
| Workflow and conceptual diagrams | Pale fills only | Academic Slate |

Two tests must both pass before colour is added: the **redundancy test**
(remove the colour — is anything harder to read?) and the **necessity test**
(does greyscale genuinely fail to show the message?).

### Standard palettes

Greyscale ramp (default; seven classes in even steps of perceived lightness):

| Class | Hex | Typical use |
|---|---|---|
| 1 | `#EEEEEE` | Envelope fills, background bands |
| 2 | `#C9C9C9` | Fills; third comparison series |
| 3 | `#A6A6A6` | — |
| 4 | `#848484` | Second series, reference lines |
| 5 | `#636363` | — |
| 6 | `#444444` | — |
| 7 | `#282828` | Primary data ink (or pure black) |

- Order greys by series importance and keep that order across the manuscript.
- Light greys (1–2) are for fills and large areas only, never thin lines.
- Beyond ~4 concurrent greys, use line types, markers, facets — or justified
  colour.
- Line types in assignment order: solid, dashed, dotted, dash–dot. Prefer open
  markers (white face, dark edge); pair each series with two differing
  attributes.

Qualitative (justified colour only):

- **Okabe–Ito (primary):** `#0072B2`, `#D55E00`, `#009E73`, `#CC79A7`,
  `#56B4E9`, `#E69F00`, `#F0E442`, `#000000`
- **Paul Tol Muted (alternative):** `#332288`, `#CC6677`, `#117733`,
  `#88CCEE`, `#44AA99`, `#999933`, `#882255`, `#AA4499`

Sequential (continuous non-negative fields): viridis family (`viridis`,
`magma`, `plasma`, `inferno`, `cividis`) or Crameri Scientific Colour Maps.
**Never `jet` or `turbo`.**

Diverging (signed, meaningful midpoint): `#2166AC` – `#F7F7F7` – `#B2182B`,
centred exactly on the reference value; symmetric limits only when justified.

Spot accent: `#B2182B`, at most once per figure, on the item of interest.

Diagram fills (Academic Slate): data `#D8E8E5`, processing `#DCE5F0`,
analysis `#E5E0EF`, decision `#F2E7CE`, validation `#EBDDD9`, output
`#D9E8DE`; text and borders `#34495E`, connectors `#718096`. Keep labels dark;
use at most 5–6 node classes per diagram.

### Colour rules

- **Double encoding is mandatory.** Every coloured series must also differ in
  line type, marker, hatching, or lightness; every coloured map class must
  differ in lightness or hatching. Approved palettes collapse in greyscale
  (Okabe–Ito sky vs orange ΔE ≈ 0.8), so colour alone never carries meaning.
- Assign colours by stable category identity (model, scenario, station), never
  by order of appearance; keep the same mapping across all figures.
- Keep the observed/reference series black or dark grey; colour belongs to the
  quantities compared against it.
- Avoid red–green as the sole distinction between categories; avoid pale
  colours (`#F0E442`, `#88CCEE`, `#DDDDDD`) for thin lines on white.
- Figure text is neutral `#333333`; never place critical labels lighter than
  `#666666` on white.
- Comparing maps: identical limits, breaks, and projection; no automatic
  rescaling between panels.
- Check every figure in greyscale and, where possible, with a colour-vision
  simulator such as [Color Oracle](https://colororacle.org/). A simulator is a
  diagnostic aid, not proof of accessibility.

---

## Template

Copy this block to the project root as `FIGURES.md` when the first figure is
planned. Keep one register for the whole project. Add a detail block only for
complex figures.

```markdown
# Figure Register

**Project:** Project title
**Font / fallback:** Roboto / Not used
**Type scheme:** panel 11 pt / title-axis 10 pt / secondary 9 pt
**Target width:** 160 mm or journal width
**Standard:** Toolkit 3.1 or a tagged release/commit

## Register

Status: `draft` → `review` → `final`. Versions use `v001`, `v002`, … .
Record publisher exceptions in the relevant row or detail block.

| Fig | File stem | Type | Message | Source script / path | Input data | Size (mm) | Status / version | Updated |
|---|---|---|---|---|---|---|---|---|
| 1 | `fig_01_short_name` | data / map / conceptual / photo / mixed | | `02_scripts/06_generate_figures.R` | `03_results/input.csv` | 160 × 100 | draft v001 | YYYY-MM-DD |

## Detail block — copy only for a complex figure

### Fig. NN — Short title

- **Panels:** a) … b) … c) …
- **Encodings:** x, y, colour, shape, line, facet.
- **Statistics / uncertainty:** Metrics, n, periods, units, intervals.
- **Palette / classifications:** Fixed mappings and any official scheme.
- **Caption draft:** What is shown, without overstating the result.
- **Publisher exception:** None, or the instruction and affected figures.
- **Final check:** Date and the relevant `RUN_SUMMARY.md` entry.
```

---

## Project addendum ??? conceptual flowcharts (2026-12-03)

This project has two figure classes:

1. **Data figures** are drawn by `manuscript/figures/make_figures.R` with
   `theme_academic.R`.
2. **Conceptual flowcharts** (`fig00`, `fig01`, `fig02`) are Mermaid sources in
   `manuscript/figures/flowcharts/`, rendered by Pele (pele.run) through
   `flowcharts/render_pele.R`.

Flowchart rules (binding for this manuscript):

- Every node MUST be a rounded rectangle: Mermaid syntax `id("label")`.
- Every connector MUST use `curve: step`, set in the `.mmd` init directive and
  in the render options.
- Corner radius: `--pele-radius: 8px` on the diagram container.
- Target width 160 mm. Print the PDF with Chrome, not librsvg: librsvg does not
  resolve Pele's CSS-variable strokes and drops every connector.
- Palette and type follow this standard; node fills use the Academic Slate
  classes.
- Mermaid sources and the vendored Pele bundle are committed; regenerate with
  `Rscript manuscript/figures/flowcharts/render_pele.R`.
