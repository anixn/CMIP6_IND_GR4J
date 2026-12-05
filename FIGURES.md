# Figure Register

**Project:** Low-flow-aware CMIP6 model selection for Peninsular India (CMIP6_IND_GR4J)
**Font / fallback:** Roboto / Arial
**Type scheme:** panel label 11 pt bold / axis title 10 pt / tick, legend and annotation 9 pt
**Target width:** 160 mm (A4 text width at 2.5 cm margins; the compiled PDF uses 2.3 cm)
**Standard:** Toolkit 3.6 (`00_project-info/standards/FIGURES.md`)
**File naming:** `Figure_XX_slug` for main text, `Figure_AX_slug` for appendix, `SXX_slug` for supplementary (user directive, 5 Dec 2026). Every format of a figure shares the stem.

> **Current set (5 Dec 2026) â€” read this first.** The manuscript carries ten
> figures: eight in the main text (`figM2`, `figM4`, `figA`, `figC`, `figD`,
> `figB`, `figF`, `figE`) and two in the appendix (`figM1`, `figM3`). Their
> register is the [Current figure set](#current-figure-set-4-dec-2026-second-revision-six-structure-results)
> section at the end of this file. Everything from here to that section
> documents the withdrawn four-objective manuscript: its figures
> (`fig00`â€“`fig10`), its producer `make_figures.R` and its Mermaid flowcharts
> moved to `07_archive/2026-12-04_withdrawn-four-objective-manuscript/` on
> 4 Dec 2026 and are kept for audit only. Nothing in `05_documents/manuscript/` reads them.

In the withdrawn set, one producer wrote every data figure:
`07_archive/2026-12-04_withdrawn-four-objective-manuscript/sources/make_figures.R`
(archived) using `04_figures/theme_academic.R` (still current, shared by all
three producers). Its three conceptual flowcharts (fig00, fig01, fig02) were the
exception: Mermaid sources rendered by Pele (pele.run) through
`flowcharts/render_pele.R`, with rounded nodes and `curve: step` connectors
(3 Dec 2026). No figure is edited by hand and no number in an annotation is
typed into plotting code â€” data figures read saved result tables, and statistics
are parsed from the result files that own them.

```r
Rscript 04_figures/make_figures_method.R        # figM1-figM4
Rscript 04_figures/make_figures_struct.R        # figS1-figS5
Rscript 04_figures/make_figures_method.R figM3  # one figure
```

Each run writes a vector PDF (cairo, fonts outlined by showtext) and a 300-dpi
PNG of identical geometry into `04_figures/`. The manuscript embeds the
PDF at 160 mm; panels carry no in-figure titles or captions, because the message
lives in the manuscript caption and in this register (F2, F3).

## Register

Status: `draft` â†’ `review` â†’ `final`. Versions use `v001`, `v002`, â€¦ .

| Fig | File stem | Type | Message | Source script / path | Input data | Size (mm) | Status / version | Updated |
|---|---|---|---|---|---|---|---|---|
| 1 | `fig01_framework` | conceptual | Low-flow skill, not forcing skill, decides the shortlist: two stages feed five parallel hypothesis gates that converge on the projection substrate. | `flowcharts/fig01_framework.mmd` via `flowcharts/render_pele.R` | Counts stated in the Results of `05_documents/manuscript/paper.tex` | 160 Ã— 104 | final v002 | 2026-12-03 |
| 2 | `fig02_dataflow` | conceptual | The projection substrate and the observation roster are separate tracks, and every roster number is exact (472 â†’ 242 â†’ 192 â†’ 172/78/167). | `flowcharts/fig02_left_substrate.mmd` + `fig02_right_roster.mmd` via `flowcharts/render_pele.R` | Acquisition, simulation and roster counts (Â§4.3) | 160 Ã— 183 | final v002 | 2026-12-03 |
| 4 | `fig03_h1_rank_divergence` | data | Forcing-skill rank and low-flow-skill rank are orthogonal (Ï = âˆ’0.027), so one-stage forcing selection cannot stand in for low-flow selection. | `04_figures/make_figures.R` (fig03) | `01_data/processed/lowflow/h1_rank_pairs.csv`, `lowflow/h1_verdict.md` | 160 Ã— 100 | final v001 | 2026-12-02 |
| 6 | `fig04_h2_structural_divergence` | data | GR4J and GR6J diverge on low-flow bias, most in dry catchments, while whole-flow logNSE stays inside the materiality band. | `04_figures/make_figures.R` (fig04) | `01_data/processed/gr6j/struct_metrics.csv` | 160 Ã— 185 | final v001 | 2026-12-02 |
| 7 | `fig05_h3_propagation` | data | Every model reproduces the observed 0â€“1-month propagation lag, yet forcing rank does not predict that reproduction (Ï = âˆ’0.350). | `04_figures/make_figures.R` (fig05) | `01_data/processed/prop/observed_lags.csv`, `prop/prop_model_scores.csv`, `prop/h3_verdict.md` | 160 Ã— 185 | final v001 | 2026-12-02 |
| 9 | `fig06_h5_lstm_win_rates` | data | The benchmark LSTM wins low-flow magnitudes but loses drought-duration fidelity (0.39). | `04_figures/make_figures.R` (fig06) | `01_data/processed/bench/h5_lstm_win_rates_pooled.csv` | 160 Ã— 105 | final v001 | 2026-12-02 |
| 8 | `fig07_h4_variance_decomposition` | data | Structure owns up to 62 % of projected low-flow variance and exceeds GCM choice in dry catchments, while the bias-correction tail policy is negligible. | `04_figures/make_figures.R` (fig07) | `01_data/processed/decomp/variance_shares.csv` | 160 Ã— 180 | final v001 | 2026-12-02 |
| 3 | `fig08_lowflow_atlas` | data (spatial) | Four-panel atlas: study extent and roster, the aridity gradient, the structure share of projected Q95 variance, and the GR6Jâ€“GR4J divergence class; polygons are painted largest-first so small catchments stay visible. | `04_figures/make_figures.R` (fig08) | `01_data/raw/catchments/merged/all_catchments.shp`, CAMELS-IND attributes, `01_data/processed/gr6j/struct_metrics.csv`, `decomp/variance_shares.csv` | 160 Ã— 182 | final v001 | 2026-12-03 |
| 5 | `fig09_lowflow_regime` | data | Flow-duration curves and the dry-season cycle: the observed dry-tercile stream reaches zero where every simulated curve keeps water, and GR6J sits below GR4J in the dry tail. | `04_figures/make_figures.R` (fig09) | `01_data/processed/lowflow/series/`, `01_data/processed/gr6j/series/` | 160 Ã— 96 | final v001 | 2026-12-03 |
| 10 | `fig10_verification` | data | Four verification outcomes: dry-tercile skill spans zero, the truth model is recovered at rank 1 while the sham scatters, the divergence sign flips with the calibration arm, and the lag estimator loses power at 1 month. | `04_figures/make_figures.R` (fig10) | `01_data/processed/valid/v1`â€“`v4` | 160 Ã— 150 | final v001 | 2026-12-03 |
| â€” | `fig00_graphical_abstract` | conceptual | The one-sentence story: the ranks diverge, structure owns the variance, the tail policy does not. | `flowcharts/fig00_graphical_abstract.mmd` via `flowcharts/render_pele.R` | Verdicts of Â§5.1, Â§5.5 | 160 Ã— 34 | final v002 | 2026-12-03 |

Figure numbers follow citation order in the manuscript: the atlas opens the
Results (Figure 3), the regime figure sits in the rank-divergence subsection
(Figure 5), the decomposition follows the structural divergence (Figure 8), the
benchmark follows it (Figure 9), and the verification figure closes the results
(Figure 10). The graphical abstract is unnumbered and is not referenced in the
text.

Superseded on 2 Dec 2026: `04_figures/FIGURES.md` (old pele/Mermaid
pipeline) and `04_figures/TYPOGRAPHY_SPEC.md` (10 pt scheme, bold axis
titles). Their content is replaced by this register and by
`theme_academic.R`; both files are deleted rather than kept as a second,
contradicting specification.

On 3 Dec 2026 the three conceptual flowcharts returned to Mermaid, rendered by
Pele (`flowcharts/render_pele.R`), to get rounded nodes and `curve: step`
connectors. The data figures remain ggplot-only; there are now two producers,
each owning a different figure class.

## Detail block â€” Fig. 1 (framework)

- **Panels:** single diagram. Data nodes â†’ Stage 1 (forcing screen) â†’ Stage 2
  (hydrological evaluation) â†’ a manifold into five hypothesis gates (H1â€“H5) â†’ a
  converging manifold into the selection/output node.
- **Encodings:** node fill = node class (Academic Slate: data, decision,
  analysis, validation, output); connectors are plain lines with closed
  arrowheads; no colour carries meaning beyond class.
- **Statistics / uncertainty:** none; the counts printed in the nodes (472
  catchments, 22 models, 14 GCMs Ã— 4 SSPs) are the roster numbers of Â§4.3.
- **Palette:** Academic Slate fills `#D8E8E5`, `#DCE5F0`, `#E5E0EF`, `#F2E7CE`,
  `#EBDDD9`, `#D9E8DE`; borders `#34495E`; connectors `#718096`.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 1).
- **Final check:** 2 Dec 2026; RUN_SUMMARY entry "manuscript reorganisation".

## Detail block â€” Fig. 2 (data flow and roster)

- **Panels:** single diagram, two parallel columns. Left = projection substrate
  (archive â†’ aggregation â†’ EQM â†’ simulation â†’ metric layer â†’ exact partition).
  Right = observation roster (472 â†’ 242 â†’ 192 â†’ 172/78/167).
- **Encodings:** fill = node class as above; arrows descend within each column;
  the columns are read top to bottom in step.
- **Statistics / uncertainty:** 10,692 files, 162/168 complete combos, 124,416
  runs, 622,080 metric rows, 11,514/11,520 decomposed cells â€” all stated in
  Â§4.3 and Â§5.5.
- **Palette:** as Fig. 1.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 2).
- **Final check:** 2 Dec 2026.

## Detail block - Fig. 7 (H3 propagation)

- **Panels:** a.) histogram of observed SPI-12 â†’ SRI-12 lags (n = 167);
  b.) dot-and-stem plot of per-model propagation share against the
  pre-registered 0.80 threshold (n = 22 models).
- **Encodings:** bar height = catchment count; dot position = share of
  catchments reproduced within Â±1 month; dashed vertical line = falsification
  band; models sorted by share.
- **Statistics / uncertainty:** lag distribution 0:82, 1:68, 2:12, 3:1, 4:3, 5:1
  (median 1); share range 0.909â€“0.962; Ï(forcing rank, share) = âˆ’0.350, parsed
  from `01_data/processed/prop/h3_verdict.md`, not typed.
- **Palette:** greyscale only (bars `#636363`, ink `#282828`).
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 7).
- **Final check:** 2 Dec 2026.

## Detail block - Fig. 8 (H4 variance decomposition)

- **Panels:** five facets (Q95, 7-day minimum, low-tail ratio, dry-spell days,
  mean flow), each with three aridity-tercile bars. No panel letters: the
  facets are not panels.
- **Encodings:** horizontal stacked bars, seven terms; facet strip on the right;
  direct white labels give the structure share where it is â‰¥ 12 %.
- **Statistics / uncertainty:** seven-term exact partition, means over 11,514
  saturated cells (192 catchments Ã— 4 SSPs Ã— 3 windows); shares sum to 1 by
  construction (asserted in the script); bars are means because only means are
  additive â€” the per-cell medians are the verdict table of Â§5.5, not the bars.
- **Palette:** the one justified-colour figure (FIGURES.md colour system).
  Main effects are saturated Okabeâ€“Ito hues (GCM `#0072B2`, structure `#009E73`,
  tail policy `#E69F00`); interactions are pale tints of the same families, so
  lightness double-encodes main effect vs interaction. Stack order
  (GCM, structure, tail, interactions) is stable, and the legend follows it.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 8).
- **Final check:** 2 Dec 2026.

## Detail block - Fig. 3 (low-flow atlas)

- **Panels:** four maps of Peninsular India: (a) study extent and roster,
  (b) aridity (PET/P) on the analysis roster, (c) mean structure share of
  projected Q95 variance, (d) class of the GR6J-GR4J divergence on 7-day
  minima.
- **Encodings:** catchment polygons; (a) three roster classes
  (`#EDEDED` / `#BDBDBD` / `#4D4D4D`), (b) YlOrRd ramp on PET/P, (c) Greens
  ramp on the structure share, (d) red/blue divergence classes with grey for
  the undefined metric. National boundary in grey.
- **Z-order:** polygons are sorted largest-area first inside every layer, so
  the smallest catchments (120 km2) are painted last and sit on top of the
  largest (3.1e5 km2). Area comes from `cwc_area` in the CAMELS-IND
  topography table, not from the geometry.
- **Statistics:** 472 / 242 / 192 roster; 192 calibrated catchments
  (64/64/64); variance shares averaged over 4 scenarios x 3 windows;
  divergence classes from the validation-window metrics with a 10 pp band.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 3).
- **Final check:** 3 Dec 2026; polygon validity repaired with `st_make_valid`
  (198 of 472 input polygons are invalid), counts asserted in
  `make_figures.R`.

## Detail block - Fig. 5 (low-flow regime)

- **Panels:** (a) flow-duration curves, dry tercile; (b) flow-duration
  curves, wet tercile; (c) mean monthly flow, dry tercile.
- **Encodings:** observed (black), GR4J and GR6J driven by observed forcing
  (two greens), 22-model CMIP6 ensemble median with a 5-95 % band (grey).
- **Statistics:** all catchment-days of the 64 catchments in each tercile,
  validation window 2001-2014; zero flows plotted at a 1e-4 mm/d floor.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 5).
- **Final check:** 3 Dec 2026; reads the cached daily series in
  `01_data/processed/lowflow/series` and `01_data/processed/gr6j/series`.

## Detail block - Fig. 10 (verification)

- **Panels:** (a) median validation logNSE with 95 % bootstrap intervals by
  structure and tercile; (b) recovered rank in the perfect-model test,
  control versus sham; (c) dry-tercile low-flow volume divergence across
  calibration arms; (d) power of the lag estimator by true lag and noise.
- **Statistics:** read directly from `01_data/processed/valid/v1`-`v4`; no
  number is typed by hand.
- **Caption draft:** authoritative caption in `05_documents/manuscript/paper.tex` (Figure 10).
- **Final check:** 3 Dec 2026.

## Conceptual flowcharts â€” Pele (pele.run)

- **Sources:** `flowcharts/fig00_graphical_abstract.mmd`, `fig01_framework.mmd`;
  fig02 is two sources composed side by side (`fig02_left_substrate.mmd`,
  `fig02_right_roster.mmd`).
- **Renderer:** `flowcharts/render_pele.R` drives the local Edge/Chrome through
  `chromote`, loads the vendored `flowcharts/pele.global.js`, renders with
  `config: {flowchart: {curve: "step"}}`, and prints a 160 mm PDF with Chrome.
  Chrome is used for the print because librsvg does not resolve Pele's
  CSS-variable strokes and drops every connector.
- **Rounded corners:** every node uses Mermaid's rounded-rectangle syntax
  `("...")`, and the container sets `--pele-radius: 8px`.
- **fig02 composition:** two Pele diagrams are placed side by side in one outer
  SVG, because Mermaid packs disconnected columns vertically.
- **Manual step:** a Chromium browser is required; set `CHROMOTE_CHROME` if
  Edge/Chrome is not at the default path. Pele is vendored from jsDelivr
  (`pele@1`, MIT) so rendering needs no network.

## Reproduction notes

- `make_figures.R` sets the working directory to the project root and sources
  `theme_academic.R`; run it from the repository root.
- Roboto Regular/Bold TTFs ship in `04_figures/fonts/`; if they are
  missing the theme falls back to Arial and says so.
- The conceptual figures are drawn with ggplot2 (not Mermaid/pele) so that one
  script, one font and one geometry rule reproduce the whole set.
- PDF and PNG are written from the same plot object at the same physical size;
  the PNG is a 300-dpi raster of the PDF geometry (F6).

## Current figure set (4 Dec 2026): single-objective manuscript

The rows above describe the withdrawn four-objective manuscript and are kept as
history. A separate four-structure register stood here until 5 Dec 2026; it
duplicated the current register with stale descriptions (a 2 + 1 df split) and
was removed rather than updated. Its five result figures survive as `S01`-`S05`
and are listed with the withdrawn set below; they are not cited. The current
register is the six-structure set below. Two producers, one style:
`make_figures_method.R` draws the schematics on a millimetre canvas (no maps, no
Mermaid), `make_figures_paper.R` draws the result figures from
`03_results/struct/*_log.csv`, and both use `theme_academic.R`.

## Current figure set (4 Dec 2026, second revision): six-structure results

The single-objective manuscript was rebuilt again when the structure ensemble
grew from four to six members. Main-text figures, in citation order:

| Fig | File stem | Type | Message | Producer | Input | Size (mm) | Status / version | Updated |
|---|---|---|---|---|---|---|---|---|
| 1 | `Figure_01_structure_matrix` | schematic | Component matrix of the six structures (nested GR4J family vs HBV, IHACRES, SIMHYD), the reason the five structure df split 2 + 3 | `make_figures_method.R` | configuration | 160 x 140 | final v001 | 2026-12-04 |
| 2 | `Figure_02_analysis_windows` | schematic | Warm-up, calibration, validation and the three projection windows, with the 2061-2080 archive gap | `make_figures_method.R` | `STRUCT_00_setup.R` | 160 x 62 | final v001 | 2026-12-04 |
| 3 | `Figure_03_dry_tercile_shares` | result | Dry-tercile structure vs GCM share for all five indicators with bootstrap 95 % CI; the mean-flow placebo reverses | `make_figures_paper.R` | `shares_tercile_log.csv` | 160 x 62 | final v001 | 2026-12-04 |
| 4 | `Figure_04_structure_skill` | result | Validation logNSE by structure (all vs dry) and the 6x6 Spearman rank agreement | `make_figures_paper.R` | `struct_calib_summary_log.csv` | 160 x 78 | final v001 | 2026-12-04 |
| 5 | `Figure_05_variance_blocks` | result | Within-family (2 df) vs cross-family (3 df) blocks in the dry tercile, with CI | `make_figures_paper.R` | `shares_tercile_log.csv` | 160 x 62 | final v001 | 2026-12-04 |
| 6 | `Figure_06_aridity_gradient` | result | Per-catchment share against continuous PET/P, four indicators, fit and 95 % band, tercile boundaries | `make_figures_paper.R` | `variance_shares_6struct_log.csv`, `gradient_boot_log.csv` | 160 x 112 | final v001 | 2026-12-04 |
| 7 | `Figure_07_catchment_share_map` | result | 192 catchments: unfilled outlines, gauge symbol coloured by structure share (Q95) and by aridity; inset histograms, north arrow and 500 km zebra bar; EPSG:7755 | `make_figures_paper.R` | `variance_shares_6struct_log.csv`, `all_catchments.shp`, `camels_ind_topo.csv` | 160 x 66 | final v003 | 2026-12-05 |
| 8 | `Figure_08_projected_range` | result | Projected log10 Q95 range by window for three ensembles (structure with GCM fixed, GCM with structure fixed, full ensemble), dry and wet terciles | `make_figures_paper.R` | `design_rule_tercile_log.csv` | 160 x 66 | final v001 | 2026-12-04 |

Appendix figures: `Figure_A1_analysis_workflow` (160 x 160, final v002, 2026-12-05) and
`Figure_A2_saturated_partition` (160 x 96, final v001, 2026-12-04).

Withdrawn with the four-structure set: `S01_structure_vs_gcm`, `S02_aridity_gradient`,
`S03_family_partition`, `S04_catchment_controls`, `S05_leave_one_out`. Their content is
carried by Figures 3-8 and by the tables; the files remain on disk for the record
and are no longer cited.

Withdrawn 5 Dec 2026: `figM5_concepts` (then Figure 2, water-path schematic). Its
label was never referenced in the text and the component matrix (Figure 1) carries
the same bookkeeping. The figure, its PNG and its two producers
(`make_figures_scheme.R`, `make_schematics_svg.R`) moved to
`07_archive/2026-12-05_figM5_concepts/`; the paper was rebuilt at 27 pages.

Rule unchanged: every plotted number is read from `03_results/struct/*_log.csv`
(or the per-cell table under `01_data/processed/struct/`), never typed into
plotting code.

### Fig. 7 -- Where the share lives (`Figure_07_catchment_share_map`)

- **Panels:** (a) per-catchment structure share for Q95, averaged over scenarios and windows; (b) aridity (PET/P). Inset histogram in each panel; tercile cuts dashed in (b).
- **Encodings:** position = gauge coordinates; fill = share (green ramp, 0-1) or PET/P (grey to amber); catchment outlines = thin grey; national boundary = grey.
- **Diagram / map conventions:** Toolkit north arrow `00_project-info/standards/assets/north-arrow-2.svg`, placed undistorted at ~10 mm high in the lower-left of panel (a) only, above the scale bar; zebra scale bar 0-250-500 km in projected metres in panel (a). Both panels share orientation and scale, so the furniture is drawn once and the caption states the sharing. CRS is WGS 84 / India NSF LCC (EPSG:7755); the arrow shows grid north (true north on the 80 E central meridian).
- **Statistics / uncertainty:** Per-catchment means over 4 SSPs x 3 windows; n = 192 catchments. No uncertainty band on the map (per-catchment bootstrap intervals are in Figures 3 and 5).
- **Palette / classifications:** Sequential green for the share, grey-amber for aridity; both double-encoded by the inset distributions.
- **Caption draft:** As in `paper.tex` (Figure 7): states CRS, bar length, grid north, and the gauge-coordinate source.
- **Publisher exception:** None. The toolkit SVG is imported as vector geometry (`rsvg::rsvg_svg` normalisation, then `grImport2::readPicture` and `pictureGrob`), so the exported PDF contains no raster image; the artwork is unmodified and unstretched.
- **Final check:** 2026-12-05; `RUN_SUMMARY.md` entry of the same date. F8: source reproduces the figure; caption and content agree; no clipping; 160 x 66 mm; PDF and PNG inspected at 100 %; arrow and bar present.
