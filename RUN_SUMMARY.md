# Run Summary

**Project:** Low-flow-aware CMIP6 model selection for Peninsular India (CMIP6_IND_GR4J)
**Last updated:** 2026-12-02 10:20

## Entries

<!-- Newest run first. Keep failed and partial runs. -->

## 2026-12-02 10:20 — Figure set rebuilt to FIGURES.md; manuscript reorganised

**Command:** `Rscript manuscript/figures/make_figures.R` then `Rscript manuscript/compile_paper.R`

**Result:** Completed

**Inputs / configuration:** `data_processed/lowflow/h1_rank_pairs.csv` + `lowflow/h1_verdict.md`; `gr6j/struct_metrics.csv`; `prop/observed_lags.csv`, `prop/prop_model_scores.csv` + `prop/h3_verdict.md`; `bench/h5_lstm_win_rates_pooled.csv`; `decomp/variance_shares.csv`. Style from `manuscript/figures/theme_academic.R` (Roboto TTFs in `manuscript/figures/fonts/`); no resampling, no seed.

**Outputs changed:** Eight figures regenerated as PDF + 300-dpi PNG at 160 mm final width (`fig00_graphical_abstract` 160 × 80 mm, `fig01_framework` 160 × 124 mm, `fig02_dataflow` 160 × 140 mm, `fig03_h1_rank_divergence` 160 × 100 mm, `fig04_h2_structural_divergence` 160 × 185 mm, `fig05_h3_propagation` 160 × 185 mm, `fig06_h5_lstm_win_rates` 160 × 105 mm, `fig07_h4_variance_decomposition` 160 × 180 mm). `manuscript/paper.md` v0.7 (captions, embeds, H4/H5 numbering); `manuscript/paper.tex` and `manuscript/paper.pdf` rebuilt (29 pages); new root `FIGURES.md`; new `manuscript/header.tex`; Appendix A moved to `manuscript/archive/introduction_background_bank.md`.

**Checks:** Every figure re-opened at print size: no clipping or overlap, panel labels `a.)`/`b.)` clear of data, minimum text 9 pt, greyscale-first (colour only in fig07, with lightness double-encoding and a fixed stack order). PDF and PNG geometry agree to < 0.3 mm by construction and were spot-checked (fig04 PDF renders 159.8 × 185.0 mm; PNG 1889 × 2185 px at 300 dpi). Figure numbers now follow citation order (H5 = Fig. 6, H4 = Fig. 7). Figure 7 values re-derived from `variance_shares.csv` and re-checked against the verdict: structure means 0.183–0.622 (dry tercile 0.328–0.622), GCM mean flow 0.888–0.932, tail ≤ 0.005, 3-way ≤ 0.0012, and each row sums to 1. Figure 4 medians re-checked against `h2_verdict.md` (-449.46, -111.23, +157.89 pp; logNSE +0.046 / -0.011 / -0.026). PDF text scan confirms ≤, ≥ and ≈ now survive the xelatex build (they were dropped before `header.tex`).

**Key results:** None new — no analysis was rerun and no number changed. The figure values are the saved results: H1 ρ = −0.027 [−0.095, 0.038]; H2 dry 7-day-minimum median −449 pp, logNSE medians inside ±0.10; H3 propagation share 0.909–0.962, ρ(forcing, share) = −0.350; H4 structure means 18–62 % (dry 33–62 %), tail ≤ 0.5 %; H5 win shares 0.39–0.95.

**Warnings / incomplete work:** fig04 emits ggplot's "removed N rows containing non-finite values" for the catchments where a bias metric is undefined (415 of 768 bias pairs, 32 of 192 logNSE pairs); these are the documented n per metric, not data loss. The H4 text of §5.5 quotes per-cell medians while Figure 7 shows additive means; the caption states the distinction explicitly — keep it if either is edited. The graphical abstract is built but not embedded in the manuscript. Camera-ready `VERIFY` items in §9 are unchanged.

**Next action:** Review the rebuilt PDF page by page for typesetting (figures float on pages 9, 12, 14, 16, 17, 19, 21) before the next content edit.
