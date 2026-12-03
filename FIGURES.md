# Figure Register

**Project:** Low-flow-aware CMIP6 model selection for Peninsular India (CMIP6_IND_GR4J)
**Font / fallback:** Roboto / Arial
**Type scheme:** panel label 11 pt bold / axis title 10 pt / tick, legend and annotation 9 pt
**Target width:** 160 mm (A4 text width at 2.5 cm margins; the compiled PDF uses 2.3 cm)
**Standard:** Toolkit 3.1 (`00_project-info/standards/FIGURES.md`)

One producer, one style: `manuscript/figures/make_figures.R` writes every data
figure using `manuscript/figures/theme_academic.R`. The three conceptual
flowcharts (fig00, fig01, fig02) are the exception: they are Mermaid sources in
`manuscript/figures/flowcharts/`, rendered by Pele (pele.run) through
`flowcharts/render_pele.R`, with rounded nodes and `curve: step` connectors
(3 Dec 2026). No figure is edited by hand and no number in an annotation is
typed into plotting code — data figures read saved result tables in
`data_processed/`, the H1/H3 statistics are parsed from the verdict files that
own them, and the flowchart counts are stated in §4.3/§5.5.

```r
Rscript manuscript/figures/make_figures.R              # all eight figures
Rscript manuscript/figures/make_figures.R fig05        # one figure
```

Each run writes a vector PDF (cairo, fonts outlined by showtext) and a 300-dpi
PNG of identical geometry into `manuscript/figures/`. The manuscript embeds the
PDF at 160 mm; panels carry no in-figure titles or captions, because the message
lives in the manuscript caption and in this register (F2, F3).

## Register

Status: `draft` → `review` → `final`. Versions use `v001`, `v002`, … .

| Fig | File stem | Type | Message | Source script / path | Input data | Size (mm) | Status / version | Updated |
|---|---|---|---|---|---|---|---|---|
| 1 | `fig01_framework` | conceptual | Low-flow skill, not forcing skill, decides the shortlist: two stages feed five parallel hypothesis gates that converge on the projection substrate. | `flowcharts/fig01_framework.mmd` via `flowcharts/render_pele.R` | Counts stated in §4.3/§5.5 of `manuscript/paper.md` | 160 × 104 | final v002 | 2026-12-03 |
| 2 | `fig02_dataflow` | conceptual | The projection substrate and the observation roster are separate tracks, and every roster number is exact (472 → 242 → 192 → 172/78/167). | `flowcharts/fig02_left_substrate.mmd` + `fig02_right_roster.mmd` via `flowcharts/render_pele.R` | Acquisition, simulation and roster counts (§4.3) | 160 × 183 | final v002 | 2026-12-03 |
| 3 | `fig03_h1_rank_divergence` | data | Forcing-skill rank and low-flow-skill rank are orthogonal (ρ = −0.027), so one-stage forcing selection cannot stand in for low-flow selection. | `manuscript/figures/make_figures.R` (fig03) | `data_processed/lowflow/h1_rank_pairs.csv`, `lowflow/h1_verdict.md` | 160 × 100 | final v001 | 2026-12-02 |
| 4 | `fig04_h2_structural_divergence` | data | GR4J and GR6J diverge on low-flow bias, most in dry catchments, while whole-flow logNSE stays inside the materiality band. | `manuscript/figures/make_figures.R` (fig04) | `data_processed/gr6j/struct_metrics.csv` | 160 × 185 | final v001 | 2026-12-02 |
| 5 | `fig05_h3_propagation` | data | Every model reproduces the observed 0–1-month propagation lag, yet forcing rank does not predict that reproduction (ρ = −0.350). | `manuscript/figures/make_figures.R` (fig05) | `data_processed/prop/observed_lags.csv`, `prop/prop_model_scores.csv`, `prop/h3_verdict.md` | 160 × 185 | final v001 | 2026-12-02 |
| 6 | `fig06_h5_lstm_win_rates` | data | The benchmark LSTM wins low-flow magnitudes but loses drought-duration fidelity (0.39). | `manuscript/figures/make_figures.R` (fig06) | `data_processed/bench/h5_lstm_win_rates_pooled.csv` | 160 × 105 | final v001 | 2026-12-02 |
| 7 | `fig07_h4_variance_decomposition` | data | Structure owns up to 62 % of projected low-flow variance and exceeds GCM choice in dry catchments, while the bias-correction tail policy is negligible. | `manuscript/figures/make_figures.R` (fig07) | `data_processed/decomp/variance_shares.csv` | 160 × 180 | final v001 | 2026-12-02 |
| 8 | `fig08_roster_map` | data (spatial) | The 192-catchment analysis roster is spatially structured: dry catchments cluster in the Deccan interior and northwest, wet catchments in the Western Ghats, the northeast and the coastal deltas. | `manuscript/figures/make_figures.R` (fig08) | `data_raw/catchments/merged/all_catchments.shp`, `data_processed/gr6j/struct_metrics.csv` | 160 × 150 | final v001 | 2026-12-03 |
| — | `fig00_graphical_abstract` | conceptual | The one-sentence story: the ranks diverge, structure owns the variance, the tail policy does not. | `flowcharts/fig00_graphical_abstract.mmd` via `flowcharts/render_pele.R` | Verdicts of §5.1, §5.5 | 160 × 34 | final v002 | 2026-12-03 |

Figure numbers follow citation order in the manuscript: §5.4 (H5) precedes
§5.5 (H4), so H5 is Figure 6 and H4 is Figure 7. The roster map is cited in the
validation section §5.6, so it is Figure 8. The graphical abstract is
unnumbered and is not referenced in the text.

Superseded on 2 Dec 2026: `manuscript/figures/FIGURES.md` (old pele/Mermaid
pipeline) and `manuscript/figures/TYPOGRAPHY_SPEC.md` (10 pt scheme, bold axis
titles). Their content is replaced by this register and by
`theme_academic.R`; both files are deleted rather than kept as a second,
contradicting specification.

On 3 Dec 2026 the three conceptual flowcharts returned to Mermaid, rendered by
Pele (`flowcharts/render_pele.R`), to get rounded nodes and `curve: step`
connectors. The data figures remain ggplot-only; there are now two producers,
each owning a different figure class.

## Detail block — Fig. 1 (framework)

- **Panels:** single diagram. Data nodes → Stage 1 (forcing screen) → Stage 2
  (hydrological evaluation) → a manifold into five hypothesis gates (H1–H5) → a
  converging manifold into the selection/output node.
- **Encodings:** node fill = node class (Academic Slate: data, decision,
  analysis, validation, output); connectors are plain lines with closed
  arrowheads; no colour carries meaning beyond class.
- **Statistics / uncertainty:** none; the counts printed in the nodes (472
  catchments, 22 models, 14 GCMs × 4 SSPs) are the roster numbers of §4.3.
- **Palette:** Academic Slate fills `#D8E8E5`, `#DCE5F0`, `#E5E0EF`, `#F2E7CE`,
  `#EBDDD9`, `#D9E8DE`; borders `#34495E`; connectors `#718096`.
- **Caption draft:** see Figure 1 in `manuscript/paper.md`.
- **Final check:** 2 Dec 2026; RUN_SUMMARY entry "manuscript reorganisation".

## Detail block — Fig. 2 (data flow and roster)

- **Panels:** single diagram, two parallel columns. Left = projection substrate
  (archive → aggregation → EQM → simulation → metric layer → exact partition).
  Right = observation roster (472 → 242 → 192 → 172/78/167).
- **Encodings:** fill = node class as above; arrows descend within each column;
  the columns are read top to bottom in step.
- **Statistics / uncertainty:** 10,692 files, 162/168 complete combos, 124,416
  runs, 622,080 metric rows, 11,514/11,520 decomposed cells — all stated in
  §4.3 and §5.5.
- **Palette:** as Fig. 1.
- **Caption draft:** see Figure 2 in `manuscript/paper.md`.
- **Final check:** 2 Dec 2026.

## Detail block — Fig. 5 (H3 propagation)

- **Panels:** a.) histogram of observed SPI-12 → SRI-12 lags (n = 167);
  b.) dot-and-stem plot of per-model propagation share against the
  pre-registered 0.80 threshold (n = 22 models).
- **Encodings:** bar height = catchment count; dot position = share of
  catchments reproduced within ±1 month; dashed vertical line = falsification
  band; models sorted by share.
- **Statistics / uncertainty:** lag distribution 0:82, 1:68, 2:12, 3:1, 4:3, 5:1
  (median 1); share range 0.909–0.962; ρ(forcing rank, share) = −0.350, parsed
  from `data_processed/prop/h3_verdict.md`, not typed.
- **Palette:** greyscale only (bars `#636363`, ink `#282828`).
- **Caption draft:** see Figure 5 in `manuscript/paper.md`.
- **Final check:** 2 Dec 2026.

## Detail block — Fig. 7 (H4 variance decomposition)

- **Panels:** five facets (Q95, 7-day minimum, low-tail ratio, dry-spell days,
  mean flow), each with three aridity-tercile bars. No panel letters: the
  facets are not panels.
- **Encodings:** horizontal stacked bars, seven terms; facet strip on the right;
  direct white labels give the structure share where it is ≥ 12 %.
- **Statistics / uncertainty:** seven-term exact partition, means over 11,514
  saturated cells (192 catchments × 4 SSPs × 3 windows); shares sum to 1 by
  construction (asserted in the script); bars are means because only means are
  additive — the per-cell medians are the verdict table of §5.5, not the bars.
- **Palette:** the one justified-colour figure (FIGURES.md colour system).
  Main effects are saturated Okabe–Ito hues (GCM `#0072B2`, structure `#009E73`,
  tail policy `#E69F00`); interactions are pale tints of the same families, so
  lightness double-encodes main effect vs interaction. Stack order
  (GCM, structure, tail, interactions) is stable, and the legend follows it.
- **Caption draft:** see Figure 7 in `manuscript/paper.md`.
- **Final check:** 2 Dec 2026.

## Detail block — Fig. 8 (roster map)

- **Panels:** single map of Peninsular India.
- **Encodings:** catchment polygons filled by aridity tercile (dry `#A63603`,
  intermediate `#BDBDBD`, wet `#1F78B4`), white 0.15 pt borders; national
  boundary in grey. No points, no labels: the map is a roster check, not a
  station plot.
- **Statistics / uncertainty:** 192 calibrated catchments, 64/64/64 by
  tercile; the 242 Tier-1/2 roster and the 50 uncalibrated catchments are
  stated in the caption, not drawn.
- **Palette:** three ordered classes; colour is double encoded by the
  legend labels that carry the counts. Not the H4 partition palette.
- **Caption draft:** see Figure 8 in `manuscript/paper.md` §5.6.
- **Final check:** 3 Dec 2026; catchment polygons and roster counts asserted in
  `make_figures.R` (472 polygons, 192 joined, no duplicate ids).

## Conceptual flowcharts — Pele (pele.run)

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
- Roboto Regular/Bold TTFs ship in `manuscript/figures/fonts/`; if they are
  missing the theme falls back to Arial and says so.
- The conceptual figures are drawn with ggplot2 (not Mermaid/pele) so that one
  script, one font and one geometry rule reproduce the whole set.
- PDF and PNG are written from the same plot object at the same physical size;
  the PNG is a 300-dpi raster of the PDF geometry (F6).
