# Run Summary

**Project:** Low-flow-aware CMIP6 model selection for Peninsular India (CMIP6_IND_GR4J)
**Last updated:** 2026-12-05 16:31

## Entries

<!-- Newest run first. Keep failed and partial runs. -->

## 2026-12-05 23:35 — Phase 4: mean-table supplement, size-bias audit, literal build check, clean tree

**Command:** `Rscript 02_scripts/STRUCT_70_mean_shares.R`; `Rscript 02_scripts/STRUCT_60_audit.R`; `Rscript 02_scripts/STRUCT_40_report.R`; `Rscript 02_scripts/STRUCT_71_literal_check.R`; `Rscript 05_documents/manuscript/compile_paper.R`; `git add`/`commit`/`push`.
**Result:** Completed.
**Inputs / configuration:** `variance_shares_6struct_log.csv`, `audit_selection`, `design_rule`, `optimiser_check`, `gradient_boot`, existing macros; seed 20261118.
**Outputs changed:** new `02_scripts/STRUCT_70_mean_shares.R`, `STRUCT_71_literal_check.R`; edited `STRUCT_60_audit.R`, `STRUCT_40_report.R`, `STRUCT_45_latex_tables.R` (removed unused `tab_shares.tex`), `run_all.R` (design rule before macros, mean table), `compile_paper.R` (literal check), `.gitignore` (per-cell table tracked), `README.md`, `paper.tex`, `paper.pdf`; new `03_results/tables/tab_shares_mean.tex`, `03_results/paper_literal_check.csv`, `03_results/struct/audit_mean_shares_log.csv`; updated `audit_selection_log.csv`, `paper_numbers_log.tex`.
**Checks:** mean Q95 dry 0.650/0.188/0.162; retained <1,000 km² 8.9 % vs excluded 29.3 %, calibration-excluded median 2,128 km²; literal check reports no 3-decimal prose literals; compile 31 pages, 0 overfull boxes, no undefined references, abstract 248 words.
**Key results:** The mean-based supplement, the size-bias quantification and macro coverage are closed; the 3.9 MB per-cell variance-share table is tracked; the build now fails on a hand-typed 3-decimal result.
**Warnings / incomplete work:** None.
**Next action:** None; the manuscript is final and pushed.

## 2026-12-05 23:15 — Phase 3: single entry point, README side-runs and W10 text pass

**Command:** edits to `run_all.R`, `README.md`, `05_documents/manuscript/paper.tex`, `02_scripts/STRUCT_51_tail.R`; `Rscript run_all.R --list`; `Rscript 05_documents/manuscript/compile_paper.R`.
**Result:** Completed.
**Inputs / configuration:** WORKFLOW 3.6 R3/R7/R8; WRITING 3.6 W3/W6/W10; existing results and macros.
**Outputs changed:** `run_all.R` (seven STRUCT stages: calibration 4 shards, skill, projection 4 shards, decomposition/placebo, audits, report, high-tail; `hyd_calibrate` title corrected to 1982–2000 with 1981 warm-up); `README.md` (six-structure config, 1982–2000, shortlist manual step, manuscript-specific side-runs with commands, table producers 45/46/62); `paper.tex` (removed “robust rather than rhetorical”, split six over-long sentences, 0.198 → the table's 0.197, code-availability audit list); `STRUCT_51_tail.R` (skips gracefully when the constant arm is absent); `paper.pdf` (30 pages).
**Checks:** `run_all.R --list` shows the STRUCT stages; `STRUCT_51_tail.R` and `run_all.R` parse; em-dash count 0; no “closes the objection”; no non-technical “robust”; compile has 0 overfull boxes, no undefined citations/references, abstract 248 words; the figure register's current set matches the ten `Figure_*` files.
**Key results:** The single entry point now reaches the six-structure chain the paper uses; the README states the shortlist manual step and the four side-runs; the text passes the W10 items checked here.
**Warnings / incomplete work:** The constant-tail, cap500, convergence and upper-tail arms remain separate side-runs; the paper build needs their macros, so run them before the final `STRUCT_40_report.R`. A 2,000 mm/d cap is not testable from the capped primary tree. A full sentence-level review still finds 39 sentences ≥ 40 words, mostly multi-clause method sentences.
**Next action:** Complete the reviewer-response mapping or continue the sentence-level W10 edits.

## 2026-12-05 22:10 — Phase 1 sensitivities: drop-two-GCM and upper-tail precipitation done; 500 mm/d cap running

**Command:** `Rscript 02_scripts/STRUCT_67_gcm_drop_added.R`; four `STRUCT_68_pr_high_tail.R` shards; `Rscript 02_scripts/STRUCT_69_pr_high_tail_summary.R`; four `STRUCT_20_project.R` cap500 shards with `STRUCT_TAIL=cap500` and `STRUCT_STRUCTURES=GR4J,GR6J`.
**Result:** Completed: all three Phase 1 arms are done (drop-two-GCM, upper-tail precipitation, 500 mm/d cap).
**Inputs / configuration:** existing `input_metrics_struct_shard*_log.csv`, `qm_corrected_linear/`, `struct_calib_summary_log.csv`, stored parameters; seed 20261118; cap applied after reading the linear pr series.
**Outputs changed:** new `02_scripts/STRUCT_67_gcm_drop_added.R`, `STRUCT_68_pr_high_tail.R`, `STRUCT_69_pr_high_tail_summary.R`; edited `STRUCT_00_setup.R` (`cap500`/`cap2000` policy), `STRUCT_51_tail.R` (cap arm), `STRUCT_40_report.R` (`\prHighDry`, `\prHighWorst`, `\capPP`); `03_results/struct/audit_gcm_drop_added_log.csv`, `audit_pr_high_tail_shard*_log.csv`, `audit_pr_high_tail_summary_log.csv`, `audit_pr_high_tail_headline_log.csv`, `tail_policy_cap_log.csv`, `input_metrics_struct_shard*_log_cap500.csv`; `paper.tex` (drop-GCM sentence, upper-tail and cap sentences, EQM climate-signal paragraph, eligibility/missing-data paragraph, 360-day paragraph, block construction, inferential scope, contrast table, 5 % threshold); `paper.pdf` (30 pages).
**Checks:** Drop-GCM cells are saturated at 12 (11 where HadGEM3 is absent) GCMs; Q95 dry GCM 0.148, structure 0.712 (full: 0.143/0.723). Upper-tail count has 31,104 rows over 192 catchments; dry-tercile mean 0.078 %, worst cell 1.30 %. Cap500 projections: 311,040 rows, 192 catchments, `pr_max_mm` exactly 500; Q95 dry share 0.445 linear and 0.445 cap500, lf-ratio 0.451 vs 0.452, max |change| 0.11 pp.
**Key results:** Neither the two discharge-added GCMs, the upper precipitation tail, nor the 1,000 mm/d ceiling carries the result: removing MPI-ESM1-2-HR and GFDL-ESM4 leaves Q95 GCM 0.148 and structure 0.712; the upper pr tail is extrapolated on 0.078 % of dry-tercile days (1.30 % worst); capping the tail at 500 mm/d changes the GR4J/GR6J structure share by at most 0.11 pp.
**Warnings / incomplete work:** A 2,000 mm/d cap cannot be tested from the primary tree because it is already capped at 1,000; the 500 mm/d arm is the conservative test, and only 1.27 % of projection series reach the 1,000 cap. The full WRITING/W10 pass is still due.
**Next action:** Complete the remaining Phase 2 text/editorial pass (repetition, table/figure consistency, W10 checklist).

## 2026-12-05 20:35 — Reviewer-response Phase 0: seven defects fixed, audits and tables regenerated

**Command:** `Rscript 02_scripts/STRUCT_09_exclusions.R`; `Rscript 02_scripts/STRUCT_60_audit.R`; `Rscript 02_scripts/STRUCT_55_param_audit.R`; `Rscript 02_scripts/STRUCT_63_negative_audit.R`; `Rscript 02_scripts/STRUCT_65_bound_audit.R`; `Rscript 02_scripts/STRUCT_45_latex_tables.R`; `Rscript 02_scripts/STRUCT_46_paper_tables.R`; `Rscript 02_scripts/STRUCT_40_report.R`; `Rscript 02_scripts/STRUCT_62_audit_table.R`; `Rscript 05_documents/manuscript/compile_paper.R`; four background shards `Rscript 02_scripts/STRUCT_10_calibrate.R <k> 4`.
**Result:** Partly completed: all audit, table and paper fixes completed; the four-shard convergence re-run is still running.
**Inputs / configuration:** Existing `variance_shares_6struct_log.csv`, `input_metrics_struct_shard*_log.csv`, `hyd_calib_summary.csv`, `gr6j_calib_summary.csv`, `struct_calib_summary_log.csv`, stored parameter sets; seed 20261118; Phase 0 decisions recorded in `PROJECT_STATUS.md`.
**Outputs changed:** new `02_scripts/STRUCT_09_exclusions.R`, `STRUCT_63_negative_audit.R`, `STRUCT_64_convergence_audit.R`, `STRUCT_65_bound_audit.R`; edited `STRUCT_05_models.R`, `STRUCT_10_one.R`, `STRUCT_40_report.R`, `STRUCT_45_latex_tables.R`, `STRUCT_46_paper_tables.R`, `STRUCT_55_param_audit.R`, `STRUCT_60_audit.R`, `STRUCT_62_audit_table.R`; `01_data/processed/logs/STRUCT_10_exclusions.csv` (50 upstream skips, replacing 192 stale worker-error rows); `03_results/struct/audit_closure_log.csv`, `audit_spatial_moran_log.csv`, `audit_spatial_cv_log.csv`, `audit_extrapolation_log.csv`, `audit_param_sets_log.csv`, `audit_param_ratio_log.csv`, `audit_param_bounds_log.csv`, `audit_negative_hbv_log.csv`, `paper_numbers_log.tex`; `03_results/tables/tab_skill.tex`, `tab_gradient.tex`, `tab_blocks.tex` (new), `tab_roster.tex`, `tab_audit.tex`; `05_documents/manuscript/paper.tex` (KGE equation, Table 7/8 captions, skill range, LOSO defence, crossings, spatial CV, roster reason, six checks, shortlist disclosure, limitations, abstract trimmed); `paper.pdf` (29 pages); `07_archive/struct_calibration_20261205/` (pre-run `one_log`, `params_log`, calibration summary).
**Checks:** Spatial audit now merges all 192 catchments (`stopifnot` inside `STRUCT_60`); random 5-fold R² 0.225, 10-block 0.213, Moran's I aridity 0.662 / residual 0.105 (p = 0.002). Tail worst catchment cell 0.627. Table 7 tercile columns now match `skill_by_structure_log.csv` (dry logNSE 0.248/0.288/0.134/0.317/−0.071/0.218). Parameter audit has 72 catchment–structure cells (six structures), one cell with <5 sets dropped; dry ratio of medians 0.808, median per-catchment ratio 1.550; wet 0.219/0.195. Full-roster at-a-bound 0.6–7.1 % (HBV 7.1 %, GR5J 6.0 %). Negative HBV days 0 in both windows. Audit table family-reduced row now 0.143/0.729. Convergence re-run: 192 catchments, 1,152 rows, 0 failures; 74.3 % of the 576 Nelder–Mead fits converged (IHACRES 95.8 %, SIMHYD 73.4 %, HBV 53.6 %); 1,132 of 1,152 parameter sets reproduced exactly, 7 catchments (20 sets) differ, max ΔKGE 0.309. Paper compiles with no undefined references and no overfull boxes; abstract 248 words.
**Key results:** The seven defects are fixed: spatial ID join, Table 7 KGE/logNSE mix-up, extrapolation “worst cell”, blank family-reduced row, HBV missing from the parameter audit, stale exclusion log, uncounted negative HBV. The corrected spatial numbers are 0.225/0.213 (not 0.337/0.268), Moran 0.662/0.105 (not 0.59/0.08), worst extrapolation cell 0.627 (not 0.14), and `assocQ` 0.857 (not 0.843). The convergence run adds the rates and the start-sensitivity the reviewer asked for.
**Warnings / incomplete work:** The re-run reproduced 1,132 of 1,152 parameter sets; 7 catchments (20 sets) reached a different local optimum, with calibration KGE differences up to 0.309. That is a start-sensitivity of the Nelder–Mead search, not a data or code change. The re-run's `one_log` and `params_log` are archived at `07_archive/struct_convergence_run_20261205/`; the live tree was restored to the paper's sets, and the live `struct_calib_summary_log.csv` hash and all 1,152 live parameter files match `07_archive/struct_calibration_20261205/`. The cap sensitivity, drop-two-GCM sensitivity and upper-tail precipitation frequency (Phase 1) are not started. A full WRITING/W10 pass is still due.
**Next action:** Start Phase 1 with the 500/1000/2000 mm/d cap sensitivity on the GR4J/GR6J pair.

## 2026-12-05 16:31 — Figure files renamed; one authoritative config; paper rebuilt

**Command:** `git mv` for 30 figure files; `Rscript 04_figures/make_figures_paper.R`; `Rscript 04_figures/make_figures_method.R`; `Rscript 05_documents/manuscript/compile_paper.R`; source tests for `STRUCT_00_setup.R` and `VALID_00_setup.R`; `knitr::purl` + `parse` for DECOMP_10, QED_40 and BENCH_00.
**Result:** Completed.
**Inputs / configuration:** User directive on figure names; toolkit R2 (naming exception recorded) and R3 (one config source).
**Outputs changed:** 30 files in `04_figures/` renamed (main `Figure_01`-`Figure_08`, appendix `Figure_A1`/`A2`, supplementary `S01`-`S05`, each PDF and PNG); `04_figures/make_figures_paper.R`, `make_figures_method.R`, `make_figures_struct.R` (output stems); `paper.tex` (10 include paths); all 10 current figures regenerated under the new names; `paper.pdf` rebuilt (27 pages, 6,941,901 bytes); `FIGURES.md` (register, naming rule, stale duplicate register removed); `README.md` (naming convention); new `02_scripts/project_config.R`; `QED_00_setup.Rmd`, `HYD_00_setup.Rmd`, `STRUCT_00_setup.R`, `VALID_00_setup.R`, `DECOMP_10_ssp_metrics.Rmd`, `QED_40_ssp_aggregate.Rmd`, `BENCH_00_ingest_lstm.Rmd`.
**Checks:** No old figure stem remains in `paper.tex` or the register; the rebuilt PDF has 27 pages, 0 overfull boxes and no undefined references, and all 10 includes resolve. Every regenerated figure reports `wrote Figure_...` with its previous size. Config: `proj_calib_end` 2000-12-31 and `proj_seed` 20261118 verified; `STRUCT_00_setup.R` sources and yields the same windows (2021-2040, 2041-2060, 2082-2100); VALID_00 seed 20261118; the three edited notebooks parse after purl. No date or seed value changed.
**Key results:** File naming only, plus a single source for periods, windows, scenarios and seed; no analysis was rerun and no number changed.
**Warnings / incomplete work:** The `S01`-`S05` producers were updated to the new stems but not re-run, because those figures are withdrawn and their four-structure inputs are historical. The three edited notebooks are parse-verified, not rendered.
**Next action:** Render the remaining QED/HYD stages (`qed_ssp_aggregate` next) or commit the batch.

## 2026-12-05 15:47 — Standards compliance pass: em dashes, rounded diagram nodes, register

**Command:** edits to `paper.tex`, `04_figures/make_figures_method.R`, `PRIOR_ART.md`, `FIGURES.md`; `Rscript 04_figures/make_figures_method.R figM1`; `Rscript 05_documents/manuscript/compile_paper.R`
**Result:** Completed.
**Inputs / configuration:** Toolkit 3.6 `WRITING.md` (W3/W10), `FIGURES.md` (F1/F9), `PRIOR_ART.md` (P7), `WORKFLOW.md` (R1/R9).
**Outputs changed:** `paper.tex` (32 prose em dashes replaced with commas, parentheses or colons; two table placeholders now read "Not applicable"); `paper.pdf` rebuilt (27 pages, 6,941,773 bytes); `04_figures/make_figures_method.R` (`box()` now draws a 2 mm rounded rectangle; figM1 label separators changed to colons); `figM1_workflow.pdf`/`.png`; `PRIOR_ART.md`; `FIGURES.md`; new `06_references/README.md`; `README.md`.
**Checks:** Em-dash count in `paper.tex` fell from 34 to 0; `pdf_text` finds one em dash, inside the Nash and Sutcliffe (1970) reference title, which is preserved under W8. figM1 page 24 inspected at 120 dpi: all process nodes rounded, connectors step-type, nothing clipped. Build: no undefined citations/references, 0 overfull boxes, 27 pages. FIGURES current-set table now carries size, status/version and date; sizes were measured from the PNGs (300 dpi), which corrected two stale entries (figM2 160 x 140, figB 160 x 112).
**Key results:** No scientific number changed; text and figure furniture only.
**Warnings / incomplete work:** P1/P2 search-log format (rerunnable query table) and the R2 script-naming convention remain as documented deviations. `PRIOR_ART.md` now matches the single-objective paper, and the work-package path is corrected.
**Next action:** Resume the remaining QED/HYD stages (`qed_ssp_aggregate`).

## 2026-12-05 15:17 — Figure 7 furniture consolidated on panel (a); scale clear of the frame

**Command:** `Rscript 04_figures/make_figures_paper.R figF`; `Rscript 05_documents/manuscript/compile_paper.R`
**Result:** Completed.
**Inputs / configuration:** Same `figF` block in `04_figures/make_figures_paper.R`; `b0 = prj(71.0, 8.7)` for the bar and canvas `y = 0.18` for the arrow.
**Outputs changed:** `figF_map.pdf` / `.png`; `paper.tex` caption; `paper.pdf` (27 pages, 6,932,865 bytes); `FIGURES.md`.
**Checks:** The bar had sat ~0.4 mm above the bottom frame at its first placement. Three placements were inspected at 3x zoom; the final one leaves the label baseline about 2.5 mm above the frame and clear of the southern tip. The north arrow moved up to the 10-20 mm band and now sits above the bar without overlap. Furniture is drawn once, on panel (a); the caption states that both panels share orientation and scale. Full PNG and PDF page 18 inspected; the arrow remains vector (no image XObject in the PDF); build has no undefined references and 0 overfull boxes.
**Key results:** No data or encoding changed; only furniture placement.
**Warnings / incomplete work:** The bar labels sit over the light graticule line at 75 E, which is behind the text and does not reduce legibility.
**Next action:** Compliance audit against `00_project-info/standards/`.

## 2026-12-05 14:58 — Figure 7 north arrow is now vector; paper rebuilt

**Command:** `Rscript 04_figures/make_figures_paper.R figF`; `Rscript 05_documents/manuscript/compile_paper.R`
**Result:** Completed.
**Inputs / configuration:** `00_project-info/standards/assets/north-arrow-2.svg`; `grImport2` 0.3.3 and `rsvg` (both now installed); the figF block in `04_figures/make_figures_paper.R`.
**Outputs changed:** `figF_map.pdf` and `.png` regenerated; `paper.pdf` rebuilt (27 pages, 6,941,197 bytes); `FIGURES.md` publisher-exception note; `README.md` Setup line; `05_documents/docs/environment.txt`.
**Checks:** The arrow is imported as vector geometry (`rsvg_svg` normalisation, `readPicture`, `pictureGrob`) and drawn once per panel with `cowplot::draw_grob`. A byte scan of `figF_map.pdf` finds **no `/Subtype /Image`**, so the arrow is vector. Full-resolution PNG inspected at each step (the first attempt drew at native SVG units and was fixed by passing `unit(1, "npc")`; the second put the `N` on the frame edge, fixed by moving it to `y = 0.10`, height `0.155` ≈ 10.2 mm). PDF page 18 inspected: arrow clear of the frame, bar and labels legible. Build: no undefined citations or references, 0 overfull boxes.
**Key results:** Map content unchanged; the arrow is now true vector, so the previously recorded F8 deviation is removed.
**Warnings / incomplete work:** `grImport2` prints a harmless "may not have been generated by Cairo graphics" notice (the normalised copy is Cairo-generated; the notice refers to the source artwork). The build log has no other warnings.
**Next action:** Resume the remaining QED/HYD stages (`qed_ssp_aggregate` next).

## 2026-12-05 14:42 — Figure 2 (figM5_concepts) retired; paper rebuilt at 27 pages

**Command:** `git mv 04_figures/figM5_concepts.pdf 04_figures/figM5_concepts.png 04_figures/make_figures_scheme.R 04_figures/make_schematics_svg.R 07_archive/2026-12-05_figM5_concepts/`; `Rscript 05_documents/manuscript/compile_paper.R`
**Result:** Completed.
**Inputs / configuration:** `05_documents/manuscript/paper.tex` (Figure 2 block), `04_figures/figM5_concepts.pdf` and `.png`, its two producers, `04_figures/make_figures_method.R` (dead comment only).
**Outputs changed:** `paper.tex` (the `fig:concepts` figure block removed); `paper.pdf` rebuilt (27 pages, 6,989,016 bytes); `FIGURES.md`, `07_archive/README.md`, `README.md`, `04_figures/make_figures_method.R`; four files moved to `07_archive/2026-12-05_figM5_concepts/`.
**Checks:** `\label{fig:concepts}` had no `\ref` anywhere, and there are no hard-coded figure numbers in the text. All seven citations carried by the removed caption (Perrin, Le Moine, Pushpalatha, Bergstrom, Croke/Jakeman, Jakeman, Chiew) are still cited in the Introduction and Methods, so no reference is lost. Build: no undefined citations or references and 0 overfull boxes. PDF text confirms the component matrix is Figure 1 (page 8), the windows schematic is now Figure 2 (page 9) and the map is Figure 7 (page 18).
**Key results:** Figure count 11 to 10 (eight main text, two appendix); no caption or number in the text needed editing because all references are dynamic.
**Warnings / incomplete work:** `07_archive/README.md` carries pre-existing mojibake in its 4 Dec row; the new row was added as plain ASCII. The vector north-arrow change is still being tested.
**Next action:** Confirm the `grImport2` vector-arrow test and, if it passes, re-export Figure 7 with a vector arrow.

## 2026-12-05 13:55 — QED_30 (out-of-sample forcing ranking) rendered from the entry point

**Command:** `Rscript run_all.R --stage qed_rank`
**Result:** Completed.
**Inputs / configuration:** QED_20 seasonal EQM outputs (`qm_corrected/`, `qm_params/`), the QED_10 inventory, and `QED_00_setup.Rmd` (calibration 1981-2000, scoring 2001-2014).
**Outputs changed:** `01_data/processed/qed/qed_30_log.txt` appended; `model_ranking_overall.csv` and `model_ranking_by_var.csv` rewritten (tracked, no diff against the previous run); `PIPELINE_REPORT.md` changed only in its `Generated:` stamp and the `QED_00_setup.Rmd` MD5 (the setup file was edited during the path migration), no number changed; `02_scripts/QED_30_rank_and_report.html` (656,806 bytes, git-ignored).
**Checks:** Render exited 0 and logged all 22 models plus `Notebook 30 done`. The overall ranking has 22 rows and the by-variable table 66 rows (22 models x 3 variables), all with `n_vars = 3`. Top forcing composite: EC-Earth3-Veg-LR (13.67), then FGOALS-g3 (16.83), MIROC-ES2L (22.00); bottom: MPI-ESM1-2-HR (49.67).
**Key results:** 22 historical models ranked; ordering unchanged from the version committed before the migration (byte-identical CSVs).
**Warnings / incomplete work:** Pandoc's deprecated `--mathjax` warning only. QED_40-QED_50 and HYD_10-HYD_30 remain unrendered from the new paths.
**Next action:** Run `Rscript run_all.R --stage qed_ssp_aggregate` (needs `CMIP6_SSP_ROOT`; 10,692 source files, so expect a long run).

## 2026-12-05 13:44 — Figure 8 (figF_map) brought to the toolkit 3.6 map rules; paper rebuilt

**Command:** `Rscript 04_figures/make_figures_paper.R figF`; `Rscript 05_documents/manuscript/compile_paper.R`
**Result:** Completed.
**Inputs / configuration:** `03_results/struct/variance_shares_6struct_log.csv`, `01_data/raw/catchments/merged/all_catchments.shp`, `01_data/external/india_shp/IndiaBoundary.shp`, `01_data/raw/camels_ind_forcings/attributes_csv/camels_ind_topo.csv`; toolkit asset `00_project-info/standards/assets/north-arrow-2.svg`.
**Outputs changed:** `04_figures/figF_map.pdf` and `.png` (160 x 66 mm) regenerated; `04_figures/make_figures_paper.R` (figF block); `05_documents/manuscript/paper.tex` (Figure 8 caption); `05_documents/manuscript/paper.pdf` rebuilt (28 pages, 7,036,101 bytes); `FIGURES.md` (register row and detail block).
**Checks:** Map reprojected from EPSG:4326 to WGS 84 / India NSF LCC (EPSG:7755); the north arrow is the toolkit SVG placed undistorted at ~12 mm; the bar is a 0-250-500 km zebra strip drawn in projected metres. The full-resolution PNG was inspected after each render (the inset label overflowed on the first two attempts and was fixed), and PDF page 19 was inspected: figure and caption agree, nothing is clipped. The build reports no undefined citations or references and 0 overfull hboxes.
**Key results:** Figure content unchanged: 192 catchments, Q95 share in (a), PET/P in (b); only the projection, furniture and caption changed.
**Warnings / incomplete work:** The arrow is embedded as a ~2,800 dpi raster because no vector SVG importer is installed; recorded as a deviation in the `FIGURES.md` detail block (superseded at 14:58 the same day: `grImport2` installed and the arrow re-exported as vector). The paper grew from 27 to 28 pages, from the longer caption.
**Next action:** Check the `qed_rank` run now in progress, then record it.

## 2026-12-05 13:37 — QED_20 (seasonal EQM fit and apply) rendered from the entry point

**Command:** `Rscript run_all.R --stage qed_qm`
**Result:** Completed.
**Inputs / configuration:** `01_data/processed/qed/inventory.csv` from QED_10; 22 aggregated CMIP6 model CSVs (`01_data/processed/agg_*.csv`); 472-catchment reference forcings; configuration from `QED_00_setup.Rmd`.
**Outputs changed:** `01_data/processed/qed/qed_20_log.txt` appended (tracked); `01_data/processed/qed/qm_params/` and `qm_corrected/` rewritten (15,972 files each, git-ignored); `qm_run_summary.csv` came back byte-identical (no git diff); `02_scripts/QED_20_qm_fit_apply.html` (656,152 bytes, git-ignored).
**Checks:** Render exited 0 through every chunk and logged `rows=15972 fitted=15972`. The summary has 22 models x 3 variables (pr, tasmax, tasmin) x tiers 1-2 only; status is 15,641 `fitted` plus 331 `fitted_annual_fallback`, with no `skipped_*` row. The HTML carries no `data_raw/`, `data_processed/` or `India_Shp/` path.
**Key results:** 15,972 fits, of which 2.1 % fell back to the annual CDF; source `01_data/processed/qed/qm_run_summary.csv`.
**Warnings / incomplete work:** Pandoc's deprecated `--mathjax` warning only. QED_30 and the HYD stages are still unrendered from the new paths.
**Next action:** Run `Rscript run_all.R --stage qed_rank` and check the ranking output against the 22-model roster.

## 2026-12-05 13:05 — SSP and benchmark archive roots resolved, not typed (R3)

**Command:** `Select-String -Path 02_scripts\*.R,02_scripts\*.Rmd,run_all.R -Pattern "[A-Za-z]:[/\\\\]"`; resolution snippets sourcing `02_scripts/project_root.R` for the QED_40 and BENCH_00 root blocks.
**Result:** Completed.
**Inputs / configuration:** Unchanged inputs. `CMIP6_SSP_ROOT` (QED_40) and `CAMELS_IND_PROJ_ZIP` / `CAMELS_IND_PROJ_DIR` / `CAMELS_IND_PROJ_EXTRACT` (BENCH_00) are now the documented overrides; project-relative defaults (`01_data/raw/cmip6`, `01_data/raw/`) come before a legacy local fallback.
**Outputs changed:** `02_scripts/QED_40_ssp_aggregate.Rmd` (root block), `02_scripts/BENCH_00_ingest_lstm.Rmd` (zip and extract paths), `02_scripts/DECOMP_10_ssp_metrics.Rmd` (prose path), `README.md` (Data and manual-step notes). No data file written.
**Checks:** With the environment unset, QED_40 resolves `01_data/raw/cmip6` plus the legacy tree and finds 10,692 `_day_*_ssp*.nc` files (the full external archive; the in-repo tree holds only historical). BENCH_00 resolves the existing zip and its `extract/` folder, so the cached CSVs are still found. A drive-letter scan of `02_scripts/`, `04_figures/` and the manuscript scripts found no other code-level absolute path.
**Key results:** None scientific; no number changed.
**Warnings / incomplete work:** Neither notebook was re-rendered (QED_40 needs the full 13 GB SSP archive; BENCH_00 needs a CRC pass over the 11.3 GB zip). Their config chunks are verified in isolation only.
**Next action:** Run `Rscript run_all.R --stage qed_qm` to render the next QED notebook from the entry point.

## 2026-12-05 12:48 — QED_10 re-rendered from the numbered layout

**Command:** `Rscript -e "rmarkdown::render('02_scripts/QED_10_inventory_tiers.Rmd', quiet = TRUE, envir = new.env())"`; `Rscript run_all.R --list`
**Result:** Completed.
**Inputs / configuration:** `02_scripts/QED_00_setup.Rmd` sourced by purl (`qed_test_mode = FALSE`, period 1981-01-01 to 2014-12-31); root from `project_root()` (git-marker walk). CAMELS-IND raw inputs: 472 forcing CSVs, `streamflow_observed.csv`, `01_data/raw/catchments/merged/all_catchments.shp`.
**Outputs changed:** `02_scripts/QED_10_inventory_tiers.html` (650,822 bytes, git-ignored); `01_data/processed/qed/qed_10_log.txt` appended (only tracked change). The six decision tables rewritten by the notebook (`inventory_cross_check.csv`, `availability_report.csv`, `tier_assignment.csv`, `tier1/2/3_id` lists, `forcing_availability.csv`, `inventory.csv`) came back byte-identical — `git status` shows no diff.
**Checks:** Render exited 0 through every chunk; the 12,418-day period assertion passed; tier counts reproduced exactly (T1 = 180, T2 = 62, T3 = 230); the HTML contains no `data_raw/`, `data_processed/`, `India_Shp/` or `manuscript/` path, only `01_data/...`. `run_all.R --list` resolves all 24 stage paths under `02_scripts/`.
**Key results:** Universe for QM = 472 catchments; tiers T1 = 180, T2 = 62, T3 = 230; source `01_data/processed/qed/qed_10_log.txt`.
**Warnings / incomplete work:** Pandoc emitted a deprecated `--mathjax` warning (harmless). Only one notebook of the QED leg was re-rendered; the remaining QED/HYD notebooks are not yet re-run from the new paths.
**Next action:** Run `Rscript run_all.R --stage qed_qm` to render the next QED notebook from the entry point and check its chunk paths.

## 2026-12-04 10:30 — Numbered layout: data, scripts, results, figures and documents moved

**Command:** `Rscript 02_scripts/STRUCT_45_latex_tables.R`; `Rscript 02_scripts/STRUCT_40_report.R`;
`Rscript 04_figures/make_figures_struct.R figS5`; `Rscript 05_documents/manuscript/compile_paper.R`;
`Rscript run_all.R --list`; `Rscript run_all.R --all --dry-run`;
`rmarkdown::render("02_scripts/GR6J_00_setup.Rmd")`.
**Result:** Completed. No analysis was recalibrated or recomputed; this is a path migration.
**Inputs / configuration:** Repository moved onto the toolkit 3.1 numbered layout:
`data_raw/` → `01_data/raw/`, `data_processed/` → `01_data/processed/`, `India_Shp/` →
`01_data/external/india_shp/`, 43 scripts → `02_scripts/`, `manuscript/figures/` → `04_figures/`,
`manuscript/tables/` → `03_results/tables/`, the STRUCT aggregate tables → `03_results/struct/`,
`manuscript/` → `05_documents/manuscript/`, `docs/` → `05_documents/docs/`. `run_all.R` stays at the
root as the single entry point. Absolute roots in the five setup files replaced by
`project_root()` (git-marker walk, `02_scripts/project_root.R`).
**Outputs changed:** Every script and document that named an old root (66 files under
`02_scripts`/`04_figures`/`05_documents`/`00_project-info`, 34 lines in `.opencode/commands/`);
`README.md` structure/outputs/run sections; `PROJECT_STATUS.md`; `00_project-info/standards/WORKFLOW.md`
addendum; `.gitignore`; `paper.tex` include paths.
**Checks:** Paper rebuilt from the new paths — 22 pages, 2,450,728 bytes, no undefined citations, the
same nine figure placements (pages 6, 7, 9, 11, 15, 16, 17, 18) and no overfull boxes. `STRUCT_45`
rewrote the three table fragments into `03_results/tables/`; `STRUCT_40` reprinted the same macros
(`\looMin` 0.291, `\looMax` 0.781) and wrote `03_results/struct/paper_numbers.tex`; `figS5`
regenerated into `04_figures/`. Setup sourcing tested from the project root and from `02_scripts/`
(both resolve the same root). One notebook rendered from the root, confirming knitr's
document-directory working directory still resolves the project root. `run_all.R --list`/`--dry-run`
print the new `02_scripts/` stage paths. Migration was verified idempotent (files already carrying
the new roots were skipped).
**Key results:** Unchanged. Dry-tercile structure share 0.693 (Q95) against GCM 0.156; mean flow
0.101 against 0.876; gradient +0.239 [0.195, 0.290].
**Warnings / incomplete work:** Only the setup notebook was rendered; no full analysis notebook was
re-run, so a chunk that hard-codes a root-relative path would not yet have failed loudly. The 66
`agg_*.csv` stay at the `01_data/processed/` root because `QED_00_setup.Rmd` pins that location.
**Next action:** Render one real analysis notebook (for example `QED_10_inventory_tiers.Rmd`) from
`02_scripts/` and confirm no chunk-level path still assumes the old root.


## 2026-12-03 17:33 — Figure config codified; manuscript/docs separation

**Command:** `git mv` moves; path updates; `Rscript manuscript/compile_paper.R`

**Result:** Completed — the flowchart rule is in the project standard and `manuscript/` now holds only the paper

**Inputs / configuration:** Existing documents; no analysis, notebook or verdict changed

**Outputs changed:** `00_project-info/standards/FIGURES.md` gains a dated project addendum with the Pele flowchart rules (rounded nodes, `curve: step`, `--pele-radius: 8px`, Chrome print at 160 mm); `00_project-info/standards/WORKFLOW.md` gains a document-placement addendum; `NOVELTY_AND_ANOVA_SPEC.md`, `H4_PIPELINE.md`, `LITERATURE_SURVEY.md` and `VERIFICATION_MEMO.md` moved to `docs/specs/`; `AGENT_LOG.md` moved to `docs/AGENT_LOG.md`; live references updated in `AGENTS.md`, `README.md`, `PRIOR_ART.md`, `paper.md`, `docs/INSTALL.md`, `docs/README.md` and the command files; `paper.pdf` rebuilt

**Checks:** `manuscript/` now contains only `paper.md`, `paper.tex`, `paper.pdf`, `references.bib`, `header.tex`, `compile_paper.R` and `figures/`; no live file points at the old `manuscript/` doc paths (only append-only `AGENT_LOG.md`/`RUN_SUMMARY.md` history retains them); the standards addenda are labelled project-specific; PDF builds with no undefined citations

**Key results:** The rounded-corner/step-connector configuration is now part of the project-info figure standard, not only the project register. Governing documents live in `docs/specs/`; the paper folder is a paper folder.

**Warnings / incomplete work:** Historical log rows were deliberately not rewritten. B1 and N2 are unchanged and still open.

**Next action:** Source the Proj training window for B1; choose the N2 route.

## 2026-12-03 17:22 — Pele flowcharts: rounded corners and step connectors

**Command:** `Rscript manuscript/figures/flowcharts/render_pele.R`; `Rscript manuscript/compile_paper.R`

**Result:** Completed — fig00, fig01 and fig02 rebuilt through Pele (pele.run) and the PDF rebuilt at 33 pages

**Inputs / configuration:** Mermaid sources in `manuscript/figures/flowcharts/`; vendored `pele.global.js` (`pele@1`, MIT, jsDelivr); local Edge driven by `chromote`; every node is a Mermaid rounded rectangle and connectors use `curve: step`

**Outputs changed:** new `manuscript/figures/flowcharts/` (three single sources plus two fig02 column sources, SVG captures, `render_pele.R`, `pele.global.js`, README); regenerated `fig00`, `fig01`, `fig02` PDF/PNG; `make_figures.R` no longer draws the conceptual figures and now checks their artefacts instead; `FIGURES.md` records the new sources, sizes and the two-producer split; `paper.pdf` rebuilt

**Checks:** printed figure PDFs measure 160.2 mm wide; Figure 1 is embedded at 159.8 mm on page 9 (measured from the rendered page); connectors are present in the PDF (Chrome print; librsvg was rejected because it drops Pele's CSS-variable strokes); fig02 keeps the two-column layout by composing two Pele diagrams side by side; PDF has 33 pages and no undefined citations or references

**Key results:** fig00 160 x 34 mm, fig01 160 x 104 mm, fig02 160 x 183 mm; rounded corner radius 8 px; step connectors on every edge. Pele is the actual renderer, so the output matches pele.run rather than a hand-drawn approximation.

**Warnings / incomplete work:** rendering needs a Chromium browser (Edge is at the default path here; set `CHROMOTE_CHROME` elsewhere). fig02 was reduced from six to four pipeline rows per column so the figure stays under a page; every count is preserved and the caption still matches. `pele.global.js` (717 KB) is vendored so no network is needed.

**Next action:** Source the Proj training window for B1, and decide the N2 route.

## 2026-12-03 17:07 — HESS revision N1, N3 and N4; work package restored

**Command:** `manuscript/paper.md` edits; `manuscript/NOVELTY_AND_ANOVA_SPEC.md` amendment; `manuscript/references.bib` additions; `Rscript manuscript/compile_paper.R`

**Result:** Completed — abstract and headline reframed, H3 demoted, tail and lmer claims made precise, PDF rebuilt at 33 pages

**Inputs / configuration:** `docs/hess_revision_work_package.md` (copied from `D:\OneDrive\Desktop\`), existing verdicts V1-V4, `data_processed/logs/linear_pr_extreme_before_fix.csv`; five new citations verified against Crossref before use

**Outputs changed:** abstract rewritten to 273 words (was 350), contributions first, roster numbers 192/78/22 with 472 named only as the setting; headline restated at 78 words around the structural-uncertainty atlas and the shortlist consequence; new "Expected-result lineage" paragraph; §5.3 compressed to one consistency-check paragraph; §6.5 retitled "Propagation as a consistency check"; Figure 1 caption and O3 table row updated; tail-policy conclusions made conditional and given a low-flow-only scope; lmer paragraph reports both estimators per cell; `NOVELTY_AND_ANOVA_SPEC.md` §1 carries a dated amendment; `docs/README.md` indexes the work package

**Checks:** abstract 273 words <= 300; headline 78 words <= 90; five citations (`ehret2012hess`, `mizukami2016jhm`, `addor2015jgr`, `vidal2008ijc`, `prudhomme2010jhyd`) each cited once and resolved in the PDF with no undefined references; `pdfinfo` reports 33 pages; "propagation as a selection dimension" survives only in negations; page 1 visually checked

**Key results:** N1, N3 and N4 acceptance conditions met. **N4 correction against the audit log:** the pre-fix EQM maximum is **1.0x10^7 mm/d**, not the paper's 4x10^9 and not the work package's suggested 4x10^4, and **10,142 of 13,068** precipitation series exceeded 1,000 mm/d, not 9,985. The §4.3 and §6.3 sentences now quote the log and name its path.

**Warnings / incomplete work:** B1 still needs the CAMELS-IND-Proj training window, which the local description PDF/txt do not state. N2 remains blocked for a like-for-like 14-vs-14 projection comparison because GISS-E2-1-G and INM-CM5-0 have no SSP archive or projections on disk. §11 hygiene (permutation null, pooled-Spearman definition) was not part of this request and is still pending.

**Next action:** Source the Proj training window for B1, and decide the N2 route (acquire two models' SSP data, or a labelled 12-common-model comparison).

## 2026-12-03 15:40 — Stale-file cleanup

**Command:** `git mv` to `docs/archive/`; `Remove-Item` for two gitignored build artifacts; reference and empty-file sweeps

**Result:** Completed — the root has one entry point and no build artifacts

**Inputs / configuration:** Existing files only; no analysis, notebook, result table or pre-registration changed

**Outputs changed:** `Suggestion-workflow.md` -> `docs/archive/Suggestion-workflow.md` (the superseded QED build brief, cited by eight QED headers); `QED_run_all.Rmd` -> `docs/archive/QED_run_all.Rmd` (a second, partial entry point); deleted `VALID_20_perfect_model.html` (648 KB) and `manuscript/paper.log` (59 KB), both gitignored and regenerable; root `README.md` record row for the build brief removed; `docs/archive/README.md` documents both moves

**Checks:** eight `QED_*` headers cite `Suggestion-workflow.md`, so it was archived rather than deleted; `QED_run_all.Rmd` renders only `QED_10`-`QED_30` and points at a `PIPELINE_REPORT.md` that does not exist, whereas `Rscript run_all.R --list` covers all six QED stages; no empty files or directories remain outside the bulk data trees; no dangling `QED_run_all` references

**Key results:** Root now holds 28 phase notebooks, their producers, five governing records plus `FIGURES.md` and `PROP_PRE_REGISTRATION.md`, and `run_all.R`. `PROP_PRE_REGISTRATION.md` was checked and **kept**: `PROP_00`/`PROP_10` cite it as the binding H3 rule, the novelty spec defers to it, and `paper.md` cites it.

**Warnings / incomplete work:** The eight QED headers still name `Suggestion-workflow.md` by filename; their path is now `docs/archive/`. Those notebooks are protected and were not edited. `PROP_PRE_REGISTRATION.md` stays at the root because moving it would require editing the `PROP_*` notebooks.

**Next action:** Commit and push the cleanup.

## 2026-12-03 15:26 — V2 closes, full figure rebuild, manuscript draft built

**Command:** `Rscript VALID_20_metrics.R 4`; `rmarkdown::render('VALID_20_perfect_model.Rmd')`; `Rscript manuscript/figures/make_figures.R`; `Rscript manuscript/compile_paper.R`

**Result:** Completed — V2 PASS, nine figures written, `manuscript/paper.pdf` built at 32 pages

**Inputs / configuration:** 78-catchment V2 roster; seed 20261118; 10 seeds per noise level; procedures unchanged from addendum 3

**Outputs changed:** `data_processed/valid/v2/` now holds the five V2 CSVs, the noise summary and `v2_verdict.md` (the V2 metrics producer wrote to the old root path until exit, then the files were moved); `v2_pre_registration_addendum_3.md` hash recorded in the verdict; new `manuscript/figures/fig08_roster_map.pdf/.png` (192 catchments by aridity tercile) and a `fig08` block in `make_figures.R`; `FIGURES.md` registers Figure 8; `paper.md` gains §5.6 (V1–V4 validation, 1,000 words plus a summary table), §6.7 (what survives the audit) and a validation-bounds paragraph in §7; `header.tex` maps `− ± φ ρ ×`; all figures regenerated; `paper.tex` and `paper.pdf` rebuilt

**Checks:** V2 verdict computed from the pre-registered rule (control recovery + sham interval covering chance), not hard-coded: control rank 1/22 for all three truths × two structures, sham ranks 3/21/18/19/20/16, sham bootstrap 1–18 covers chance 11.5, noise rank 1 in 1.00 of seeds at 5/10/20 %; corrected AR(1) generator verified at lag-1 acf 0.716/0.699; all ten `VALID_*` files parse; all nine figure PDFs/PNGs written; `pdftools::pdf_info` reports 32 pages, §5.6 on page 23, the map caption found in the text, no undefined citations or references

**Key results:** V2: **PASS**, power strong on the labelled AR(1) supplement (rank 1 in every replicate). V1/V3 remain guardrail FAIL, V4 remains bounded power, as their verdicts state. Table rebuild corrected two manuscript values against source: calibration share of NSE > 0.5 is **0.693** (133/192), not 0.66, and the hybrid shortlist now orders MIROC-ES2L (5.0) before MIROC6 (5.5). H4 range reconciled to the mean-based partition: **18–62 % across terciles (33–62 % dry)** in §5.5, §6.1 and the prior-art table; the caption was already correct.

**Warnings / incomplete work:** The `Tee-Object` log flush failed after its directory was moved mid-run, which produced a cosmetic PowerShell error after all outputs were written; nothing was lost. LaTeX emits microtype protrusion warnings for the newly mapped symbols, which do not affect the PDF. The H4 reconciliation changes a reported range (34–68 → 18–62); it is a text correction against `variance_shares.csv`, recorded in the decision log, and the underlying H4 verdict is unchanged.

**Next action:** Commit and push the V2 close-out and manuscript build; then resume the blocked work-package tasks once `hess_revision_work_package.md` is restored.

## 2026-12-03 13:58 — Group the validation spine by task

**Command:** folder moves plus path edits; `Rscript` parse check and a path-existence check over all `VALID_*` modules

**Result:** Completed for V1/V3/V4 and the V2 metadata; the V2 metric CSVs move when the producer exits

**Inputs / configuration:** `data_processed/valid/` (46 tracked files); no statistic recomputed

**Outputs changed:** `data_processed/valid/{v1,v2,v3,v4}/` created; 11 V1, 14 V3, 10 V4 files and the four V2 pre-registration documents moved into their task folder; V3/V4/V2 caches moved under their task folder; `VALID_00_setup.R` (`valid_prereg_path` now resolves to `valid/<task>/`, and the writers create the directory), `VALID_10`, `VALID_20_*`, `VALID_30_*`, `VALID_40_*` paths updated at about 40 call sites; `.gitignore` cache paths updated; `data_processed/valid/README.md` and `data_processed/README.md` describe the new layout

**Checks:** all ten `VALID_*` R/Rmd files parse (`knitr::purl` + `parse`); every `file.path(valid_dir, "vN", ...)` reference for V1/V3/V4 resolves on disk; the only unresolved paths are the V2 outputs still being written by the running producer; no protected notebook touched; `.protected_digest.csv` untouched

**Key results:** the `data_processed/valid/` root now holds only `README.md`, `valid_00_guardrails.md` and `.protected_digest.csv`; each task is self-contained.

**Warnings / incomplete work:** The V2 producer (PID 17748) writes `v2_*.csv` to the old root path until it exits; those files and the `.v2_raw`/`.v2_series` caches are moved immediately afterwards, then the notebook is re-rendered. The `Tee-Object` log stayed at the old cache path because the file handle was open; it moves with the cache.

**Next action:** On producer exit, move the V2 CSVs and caches, render `VALID_20_perfect_model.Rmd`, review `v2_verdict.md`.

## 2026-12-03 13:43 — Document consolidation and folder indexes

**Command:** `git mv` moves plus documentation; no analysis re-run

**Result:** Completed — two loose top-level document folders folded into `docs/`, and the two largest data folders now self-describe

**Inputs / configuration:** Existing files only; no notebook, producer, result table or validation output edited

**Outputs changed:** `research_plan/PAPER_PORTFOLIO.md` -> `docs/PAPER_PORTFOLIO.md`; `Low-Flow-Profile/*.docx`/`.xlsx` -> `docs/roadmap/`; both now-empty folders removed; new `docs/README.md` (document index) and `data_processed/README.md` (data-tree index, including why the 66 `agg_*.csv` stay at the root); `README.md` layout mapping and outputs table updated; path references fixed in `AGENTS.md` and `manuscript/paper.md`; stale root render `VALID_20_perfect_model.html` deleted; `manuscript/archive/README.md` tracked

**Checks:** `git status` shows the three moves as renames with no content change; the only stale references left are historical `AGENT_LOG.md` entries, which are append-only and deliberately not rewritten; both new indexes ASCII-checked; no protected notebook touched; `.protected_digest.csv` untouched

**Key results:** Top-level directories reduced from 10 to 8; `docs/` now holds install notes, the environment export, the paper portfolio, the 5-year roadmap and the archive under one index. The 66 aggregate CSVs (~4.5 GB) remain at `data_processed/` root because `QED_00_setup.Rmd` pins that path and is a protected notebook; that constraint is now documented rather than silently ignored.

**Warnings / incomplete work:** `data_processed/valid/` is still a flat 46-file folder. Grouping it into `v1/`-`v4/` needs the V2 producer to finish first (it is writing there now) and about 40 path edits across the four `VALID_*` modules.

**Next action:** Finish V2, then group `data_processed/valid/` by task and re-render the four verdict notebooks.

## 2026-12-03 12:35 — Toolkit 3.1 record and layout compliance pass

**Command:** `Rscript run_all.R --list`; `Rscript run_all.R --stage valid_v2 --dry-run`; documentation and file moves only, no analysis re-run

**Result:** Completed — the four R7 records now exist and the layout mapping is documented

**Inputs / configuration:** `00_project-info/standards/` Toolkit 3.1 (R1-R10); existing outputs read, none recomputed

**Outputs changed:** new `PROJECT_STATUS.md` (stage table, four sourced metrics, findings, blocker, pending tasks, decision log); new `PRIOR_ART.md` (gap, novelty gate, differentiation anchors, do-not-claims, validation plan); new `run_all.R` (single entry point, 24 stages, `--list`/`--all`/`--from`/`--stage`/`--dry-run`); new `docs/environment.txt` (R 4.5.1 and dependency versions, full `sessionInfo()`); `README.md` rewritten to the template with the four-dataset inventory, setup, run commands, outputs, layout mapping, manual steps and limitations; `QED_README.md` moved to `docs/archive/`; `docs/archive/README.md` and `manuscript/AGENT_LOG.md` updated; 24 stale HTML renders deleted (gitignored, regenerable)

**Checks:** `run_all.R --list` prints 24 stages in order; `--stage valid_v2 --dry-run` prints the four expected steps; no `.Rmd` notebook or result table edited; `.protected_digest.csv` untouched; all new files ASCII-checked

**Key results:** None — records and navigation only. The four R7 records are `README.md`, `PROJECT_STATUS.md`, `RUN_SUMMARY.md`, `PRIOR_ART.md`; `FIGURES.md` already existed.

**Warnings / incomplete work:** The binding work package `D:\OneDrive\Desktop\hess_revision_work_package.md` is no longer at that path, so tasks B1, N2 and N1/N3/N4 are blocked. The V2 metrics producer is still running.

**Next action:** Finish V2: render `VALID_20_perfect_model.Rmd` and review `data_processed/valid/v2_verdict.md`.

## 2026-12-03 12:20 — Repository organisation pass

**Command:** `git mv` moves plus documentation; no analysis re-run

**Result:** Completed — root reduced to numbered notebooks, governing documents, and paired producers

**Inputs / configuration:** none

**Outputs changed:** `README.md` rewritten from a 16-byte stub to the repository map; new `scripts/README.md`, `scripts/acquisition/` (4 SSP helpers moved), `docs/archive/` (superseded `LOWFLOW_00_inventory.md` moved, with index), `data_processed/valid/README.md` (validation-spine index). Stale local renders deleted.

**Checks:** no `.Rmd` notebook edited, no output table changed, no result recomputed. `.gitignore` extended for `.v2_raw/` and `.v2_series/`.

**Key results:** none — housekeeping only.

**Warnings / incomplete work:** `Suggestion-workflow.md` was checked and **kept**: it is referenced by 8 QED notebook headers and is the governing workflow spec, not an orphan.

**Next action:** finish V2 (metrics pass running), render `VALID_20_perfect_model.Rmd`, then V2 verdict.


## 2026-12-03 10:05 — V4 SPI/SRI robustness and lag-estimator power

**Command:** `Rscript VALID_40_compute.R 4` then `rmarkdown::render("VALID_40_propagation_robustness.Rmd")`

**Result:** Completed — verdict: H3 is a bounded-power consistency check (guardrail fires)

**Inputs / configuration:** 167 frozen-lag catchments; observed P/Q from `hyd/model_inputs`; corrected pr and cached full-period Qsim for the 22-model leg. Index grid SPI-6/12/24 × gamma/empirical; block bootstrap 1,000 × 24-month blocks, seed 20261118; synthetic 60 drivers × 500 replicates × 6 scenarios × 2 noise levels.

**Outputs changed:** new `VALID_40_compute.R` and `VALID_40_propagation_robustness.Rmd`; `data_processed/valid/` gains `v4_pre_registration.md`, `v4_verdict.md` and 7 tables (incl. `v4_model_lags_alt.csv`, 21,412 rows).

**Checks:** baseline leg agrees with the frozen lags for 159 of 167 catchments (8 differ by 1–3 months, traced to the frozen leg dropping interior NA months); 360,000 synthetic runs; all outputs ASCII; executed results unchanged.

**Key results:** true 0-month lag resolved (0.993–1.000); true 1-month NOT resolved (0.490–0.499); 2-month 0.022–0.139; 3-month 0.002–0.044. Bootstrap: mean CI width 1.00 month, 1 catchment distinguishable from lag 0, 79 from lag 1. Sensitivity: 0–1 dominance 0.788–0.940, weakest at SPI-24; model reproduction 0.987 (SPI-6 emp) → 0.818 (SPI-24 gamma).

**Warnings / incomplete work:** the frozen H3 lags came from dropping incomplete months (time-compressing) — reported as a finding, baseline left untouched. SPI-6 gamma standardisation fails for 128 catchments (zero accumulations) and is reported as n = 39, never imputed. V2 not started.

**Next action:** V2 perfect-model validation (rank recovery + sham test) is the last validation task in §12.

## 2026-12-02 19:35 — V3 differential split-sample, epoch robustness, drought events

**Command:** `Rscript VALID_30_compute.R 4` then `rmarkdown::render("VALID_30_differential_split.Rmd")`

**Result:** Completed — verdict: H2 guardrail FAIL (sign not stable across calibration window)

**Inputs / configuration:** 192 paired catchments; observed P/PET/Q from `hyd/model_inputs`; base-case parameters and cached series untouched. Four arms: DSP_dry_cal (calibrate below-median annual runoff, validate complementary years), DSP_wet_cal (reverse), W_short (1989–2000 → 2001–2014), W_early (1982–1995 → 1996–2014). KGE objective, Michel, 365-day warm-up; 1,825-day screening for masked arms, 3,650-day otherwise.

**Outputs changed:** new `VALID_30_compute.R` (resumable 4-worker producer, 16.4 min) and `VALID_30_differential_split.Rmd`; `data_processed/valid/` gains `v3_pre_registration.md`, `v3_verdict.md` and 11 tables; `VALID_30_exclusions.csv` logs 69 arm-level skips; `.v3_arm_cache/` gitignored.

**Checks:** 6,990 arm metric rows over 188 catchments; 69 skips, all `insufficient_calib_days` (W_early loses 38 catchments, a real record-length limit); all outputs ASCII; executed results unchanged (guardrail 1 digest); pre-registration hash unchanged.

**Key results:** lf_volume divergence reverses sign in all four arms (base +157.9 pp → −155.4 pp under W_short, which shares the base validation window, so the cause is the calibration window); mam7 reverses in both DSP arms; q95 in three. Only 1 of 4 arms satisfies all six conditions. Validation KGE 0.490–0.656 (GR4J). Pre-registered episode rule finds 2002–2003 only; 2009 peaks at 15 % of catchments and does not qualify. Event skill: E2 GR4J +216 pp [55.8, 680.1] vs GR6J +2.8 pp [−65.3, 303.0].

**Warnings / incomplete work:** SPI-12 bug found and fixed mid-run (positional `scale` read as `rate` → every SPI Inf, empty episodes); `valid_write_csv` now writes `na = "NA"` after `fread` typed a numeric column as character; airGR requires contiguous run indices, so DSP arms mask observations. Event/non-event arms are selected toward perennial-flow catchments (48 of 192 non-event). V4 and V2 not started — awaiting review.

**Next action:** review `v3_verdict.md`; V4 (propagation robustness and lag-estimator power) is next in §12 order.

## 2026-12-02 14:50 — §1 guardrails implemented; V1 instrument certification executed

**Command:** `Rscript VALID_00_setup.R` (self-test) then `rmarkdown::render("VALID_10_hyd_lowflow_validation.Rmd")`

**Result:** Completed — verdict: negative on dry-tercile instrument skill, guardrail FAIL

**Inputs / configuration:** `data_processed/gr6j/struct_metrics.csv` and `gr6j/series/*.rds` (192 cached validation series), `hyd/model_inputs/*_obs.csv`, calibrated GR4J/GR6J parameters. Composite objective J = 0.5*(1-KGE) + 0.5*(1-logNSE), Michel, windows 1982–2000 / 2001–2014, warm-up 365 d, screening < 3650 valid Q-days. Bootstrap 1,000 catchment resamples, seed 20261118.

**Outputs changed:** new `VALID_00_setup.R` (guardrail module + self-test) and `VALID_10_hyd_lowflow_validation.Rmd`; new `data_processed/valid/` with `v1_pre_registration.md`, `v1_verdict.md`, `valid_00_guardrails.md`, `.protected_digest.csv` (1,285 executed files) and 9 result tables. No executed result file was modified (digest verified at the end of the run).

**Checks:** metric layer recomputed from the cached series reproduces `struct_metrics.csv` to 5e-06; 252 catchments × 2 structures recalibrated with 0 failures; all outputs ASCII-only by the guardrail writer; pre-registration hash unchanged after the run.

**Key results:** Dry-tercile median validation logNSE −0.130 [−0.286, 0.296] (GR4J) and 0.098 [−0.266, 0.232] (GR6J) — both intervals include zero, so dry-tercile skill is not distinguishable from none; intermediate/wet are positive (0.40–0.54). `dry_spell_bias` defined in 8 of 64 dry catchments, `q95_bias` in 7 of 64; GR6J at the −100 % q95 floor in 3 of 7. H2 guardrail FAIL at both scales: dry-tercile mam7 divergence flips sign from −449.5 pp (base) to +59.1 pp (composite) at n = 29, while the dry-largest ordering survives.

**Warnings / incomplete work:** the pre-registered 60-catchment subset proved underpowered (n = 1–2 in the decisive dry cells), so a labelled full-roster supplement (Test B) was added after the fact and both are reported; the six-condition rule is also not exactly satisfied by the base case (5 of 6), which limits attribution. V2–V4 not started — awaiting review.

**Next action:** review `v1_verdict.md`, then proceed to V3 (differential split + drought events) per §12.

## 2026-12-02 10:20 — Figure set rebuilt to FIGURES.md; manuscript reorganised

**Command:** `Rscript manuscript/figures/make_figures.R` then `Rscript manuscript/compile_paper.R`

**Result:** Completed

**Inputs / configuration:** `data_processed/lowflow/h1_rank_pairs.csv` + `lowflow/h1_verdict.md`; `gr6j/struct_metrics.csv`; `prop/observed_lags.csv`, `prop/prop_model_scores.csv` + `prop/h3_verdict.md`; `bench/h5_lstm_win_rates_pooled.csv`; `decomp/variance_shares.csv`. Style from `manuscript/figures/theme_academic.R` (Roboto TTFs in `manuscript/figures/fonts/`); no resampling, no seed.

**Outputs changed:** Eight figures regenerated as PDF + 300-dpi PNG at 160 mm final width (`fig00_graphical_abstract` 160 × 80 mm, `fig01_framework` 160 × 124 mm, `fig02_dataflow` 160 × 140 mm, `fig03_h1_rank_divergence` 160 × 100 mm, `fig04_h2_structural_divergence` 160 × 185 mm, `fig05_h3_propagation` 160 × 185 mm, `fig06_h5_lstm_win_rates` 160 × 105 mm, `fig07_h4_variance_decomposition` 160 × 180 mm). `manuscript/paper.md` v0.7 (captions, embeds, H4/H5 numbering); `manuscript/paper.tex` and `manuscript/paper.pdf` rebuilt (29 pages); new root `FIGURES.md`; new `manuscript/header.tex`; Appendix A moved to `manuscript/archive/introduction_background_bank.md`.

**Checks:** Every figure re-opened at print size: no clipping or overlap, panel labels `a.)`/`b.)` clear of data, minimum text 9 pt, greyscale-first (colour only in fig07, with lightness double-encoding and a fixed stack order). PDF and PNG geometry agree to < 0.3 mm by construction and were spot-checked (fig04 PDF renders 159.8 × 185.0 mm; PNG 1889 × 2185 px at 300 dpi). Figure numbers now follow citation order (H5 = Fig. 6, H4 = Fig. 7). Figure 7 values re-derived from `variance_shares.csv` and re-checked against the verdict: structure means 0.183–0.622 (dry tercile 0.328–0.622), GCM mean flow 0.888–0.932, tail ≤ 0.005, 3-way ≤ 0.0012, and each row sums to 1. Figure 4 medians re-checked against `h2_verdict.md` (-449.46, -111.23, +157.89 pp; logNSE +0.046 / -0.011 / -0.026). PDF text scan confirms ≤, ≥ and ≈ now survive the xelatex build (they were dropped before `header.tex`).

**Key results:** None new — no analysis was rerun and no number changed. The figure values are the saved results: H1 ρ = −0.027 [−0.095, 0.038]; H2 dry 7-day-minimum median −449 pp, logNSE medians inside ±0.10; H3 propagation share 0.909–0.962, ρ(forcing, share) = −0.350; H4 structure means 18–62 % (dry 33–62 %), tail ≤ 0.5 %; H5 win shares 0.39–0.95.

**Warnings / incomplete work:** fig04 emits ggplot's "removed N rows containing non-finite values" for the catchments where a bias metric is undefined (415 of 768 bias pairs, 32 of 192 logNSE pairs); these are the documented n per metric, not data loss. The H4 text of §5.5 quotes per-cell medians while Figure 7 shows additive means; the caption states the distinction explicitly — keep it if either is edited. The graphical abstract is built but not embedded in the manuscript. Camera-ready `VERIFY` items in §9 are unchanged.

**Next action:** Review the rebuilt PDF page by page for typesetting (figures float on pages 9, 12, 14, 16, 17, 19, 21) before the next content edit.

## 2026-12-04 16:45 - Six structures: calibration, both projection arms, partition, figures

**Command:** `STRUCT_10_calibrate.R` (16 shards per arm), `STRUCT_20_project.R` (16 shards), `STRUCT_30_decompose.R`, `STRUCT_40_report.R`, `STRUCT_45_latex_tables.R`, `STRUCT_46_paper_tables.R`, `STRUCT_50_design_rule.R`, `STRUCT_51_tail.R`, `make_figures_paper.R`, `compile_paper.R`.
**Result:** Completed.
**Inputs / configuration:** 192 catchments; six structures; log-KGE arm (primary) and whole-flow KGE arm (sensitivity); EQM `linear` tail plus a `constant` run for the GR4J/GR6J pair; seed 20261118.
**Outputs changed:** `01_data/processed/struct/` (1,152 parameter sets per arm, caches, per-cell tables), `03_results/struct/` (shares, gradient, controls, LOO, jackknife, design rule, tail policy), `03_results/tables/` (9 fragments), `04_figures/figA-F`, `paper.tex` and `paper.pdf`.
**Checks:** 11,520 cells, all saturated, 0 excluded. Dry Q95 structure 0.723 [0.660, 0.772] against GCM 0.143 [0.117, 0.168]; 7-day minimum 0.646 against 0.160; low-flow ratio 0.614 against 0.162; dry-spell 0.453 against 0.162; mean flow 0.323 against 0.651. Within 0.136, cross 0.401. Gradient 0.192 [0.155, 0.239], CV R2 0.225, crossing 1.05 [0.90, 1.18]. LOO 0.381-0.758; jackknife 0.717-0.728, drop-five 0.700. Tail 2.20 pp. Whole-flow arm: Q95 0.944, mean flow structure-dominated. Paper: 26 pages, no undefined citations or references, no overfull boxes.
**Warnings / incomplete work:** the whole-flow arm writes with the empty suffix (`shares_tercile.csv`), so the two arms are separated by suffix rather than by directory; IHACRES and SIMHYD are the weakest structures at low flows (median validation logNSE 0.47 and 0.49) and are reported as such; no full re-render of the QED/HYD notebooks has been done since the folder move.
**Next action:** resolve the two checklist items that need new evidence (a permutation null for the share-above-GCM statement, and a repository DOI) before submission.

## 2026-12-04 23:30 - Pre-submission audit (11 concerns) and six deliverable documents

**Command:** `STRUCT_55_param_audit.R`, `STRUCT_60_audit.R`, `STRUCT_40_report.R`, `compile_paper.R`.
**Result:** Completed.
**Inputs / configuration:** 192-catchment roster; 12-catchment behavioural sample (4 per tercile, 200 draws, KGE band 0.10); seed 20261118; k = 6 nearest neighbours for Moran's I; 10 spatial blocks for blocked CV.
**Outputs changed:** `03_results/struct/audit_*.csv` (11 tables), `05_documents/manuscript/paper.tex` (new subsection, interaction and spatial paragraphs, selection-bias text, eight-item Limitations), `05_documents/docs/audit/` (six deliverables), `paper.pdf` (27 pages).
**Checks:** partition closure 5.6e-13; interaction 0.192 dry vs 0.148 wet (p = 5e-41); parameter within/between 0.82 dry, 0.15 wet; blocked R2 0.268 vs random 0.337; residual Moran 0.08; LOO-GCM 0.104-0.149; tail 2.6 % mean and 14 % worst; design-rule ratio 1.14-3.11; indicator rho 1.00/0.94/-0.6; retention 39-43 % flat by aridity.
**Warnings / incomplete work:** parameter uncertainty is a diagnostic on 12 catchments, not a variance component; the GCM genealogy table was not attempted because model-centre metadata is not in the repository; internal climate variability remains unquantified.
**Next action:** mint the repository DOI and replace the GitHub-only availability statement before submission.
