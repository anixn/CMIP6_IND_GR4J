# Project Status

**Last updated:** 2026-12-05 16:31
**Subtitle:** Low-flow-aware CMIP6 model selection for Peninsular India
**Overall status:** In progress
**Current stage:** Communicate
**Last working session:** 20261205

## 1. What is this study about?

- **Summary:** An out-of-sample, low-flow-aware framework that ranks CMIP6 models on their skill
  at reproducing low-flow and drought behaviour through a calibrated hydrological model, rather
  than on precipitation statistics. It then separates three sources of low-flow projection
  uncertainty: GCM choice, hydrological model structure (GR4J vs GR6J), and bias-correction tail
  design.
- **Research question:** Which CMIP6 models are fit for low-flow and drought projection over
  Peninsular India, and how much does the answer depend on the hydrological model and the bias
  correction?

## 2. Research objectives

1. Build a low-flow metric layer and test whether forcing-skill rank diverges from low-flow rank (H1).
2. Quantify the GR4J/GR6J structural divergence and its dependence on aridity and storage (H2).
3. Test whether CMIP6 models differ in reproducing observed SPI-12 to SRI-12 propagation time (H3).
4. Decompose low-flow projection variance into GCM, structure and tail-design shares (H4).
5. Audit whether LSTM projections (CAMELS-IND-Proj) uniformly beat GR4J/GR6J at low flows (H5).

## 3. Overall project status

| Stage                            | Status   | Evidence                                                                                                                                                                 |
| -------------------------------- | -------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Research design                  | Complete | `AGENTS.md`, `05_documents/manuscript/paper.tex`, `05_documents/docs/specs/NOVELTY_AND_ANOVA_SPEC.md` v2, novelty gate in `05_documents/docs/specs/VERIFICATION_MEMO.md` |
| Data acquisition and preparation | Complete | QED chain; 22 all-variable CMIP6 models; 14-model hybrid shortlist in `01_data/processed/hyd/model_shortlist_final.csv`                                                  |
| Analysis and modelling           | Complete | `h1_verdict.md` through `h5_verdict.md`, plus the four-structure partition in `03_results/struct/`                                                                       |
| Validation and uncertainty       | Complete | V1-V4 verdicts complete; structure shares bootstrapped on catchments                                                                                                     |
| Figures, tables, and manuscript  | Complete | `04_figures/` (9 figures), `05_documents/manuscript/paper.pdf` (22 pages)                                                                                                |

| Evidence area                    | State                                |
| -------------------------------- | ------------------------------------ |
| Computational work               | Executed (H1-H5, V1, V3, V4)         |
| Scientific validation            | In progress (validation spine V1-V4) |
| Interpretation and documentation | In progress                          |

## 4. Project metrics

| Metric                                          | Value                                | Source                                     |
| ----------------------------------------------- | ------------------------------------ | ------------------------------------------ |
| Catchments calibrated under all four structures | 192 (64/64/64 aridity terciles)      | `01_data/processed/valid/v1_verdict.md`    |
| H1 pooled rank divergence, rho [95 % CI]        | -0.027 [-0.095, 0.038]               | `01_data/processed/lowflow/h1_verdict.md`  |
| Dry-tercile structure share, Q95 (GCM share)    | 0.693 (0.156)                        | `03_results/struct/shares_tercile_log.csv` |
| Aridity gradient of the structure share         | +0.239 [0.195, 0.290] per unit PET/P | `03_results/struct/gradient_boot_log.csv`  |
| Leave-one-structure-out dry share, Q95          | 0.478-0.781                          | `03_results/struct/loo_log.csv`            |
| H4 summary cells with structure share >= 5 %    | 149 of 180                           | `01_data/processed/decomp/h4_verdict.md`   |
| V4 synthetic resolution of a true 1-month lag   | 0.490-0.499 (threshold 0.80)         | `01_data/processed/valid/v4_verdict.md`    |

## 5. Key findings so far

- **Validated** - H1 is supported: forcing-skill rank and low-flow-skill rank diverge
  (rho = -0.027, CI excludes 0.6 by a wide margin). Evidence: `data_processed/lowflow/h1_verdict.md`.
- **Validated** - H2 stands: GR4J and GR6J diverge materially in at least one aridity tercile on
  172 catchments. Evidence: `data_processed/gr6j/h2_verdict.md`.
- **Validated (negative result)** - H3 cannot be used as a selection dimension: the SPI/SRI lag
  estimator cannot resolve a true 1-month lag at realistic noise (0.490-0.499), so H3 is a
  bounded-power consistency check. Evidence: `data_processed/valid/v4/v4_verdict.md`.
- **Validated** - H4 stands: GCM dominates, but the structure share reaches >= 5 % in 149 of 180
  summary cells. Evidence: `data_processed/decomp/h4_verdict.md`.
- **Validated** - H5 stands: LSTM does not uniformly beat GR4J/GR6J at low flows; the decisive
  exception is `dry_spell_bias`. Evidence: `data_processed/bench/h5_verdict.md`.
- **Uncertain / instrument limit** - V1 fails its own guardrail: dry-tercile logNSE is not
  distinguishable from zero for GR4J (median -0.130), and `dry_spell_bias`/`q95_bias` are defined
  in only 8/64 and 7/64 dry catchments. Evidence: `data_processed/valid/v1/v1_verdict.md`.
- **Uncertain / robustness limit** - V3 reverses the H2 divergence sign in all four arms for
  `lf_volume` (+157.9 pp base to -155.4 pp under `W_short`), so the divergence is calibration-window
  dependent. Evidence: `data_processed/valid/v3/v3_verdict.md`.
- **Validated** - V2 certifies the selection logic: a perfect candidate is recovered at rank 1 for
  all three truths x two structures, the sham bootstrap covers chance (1-18 against 11.5), and
  per-catchment AR(1) noise leaves recovery at rank 1 in every replicate. Evidence:
  `01_data/processed/valid/v2/v2_verdict.md`.
- **Validated** - the single-objective result: with four structures calibrated on log-KGE, the
  dry-tercile structure share is 0.693 for Q95 against 0.156 for GCM choice, the share falls with
  aridity (+0.239 [0.195, 0.290] per unit PET/P), and mean flow reverses the ordering (structure
  0.101, GCM 0.876). Evidence: `03_results/struct/shares_tercile_log.csv`,
  `03_results/struct/gradient_boot_log.csv`, `03_results/struct/loo_log.csv`.

## 6. Current session

**Objective:** Close the path-migration check left open on 4 Dec, adopt toolkit 3.6
(R3 paths, F9 maps) in the parts it touches, and keep the records current.
**Outcome:** Completed
**Work completed:** Re-rendered the first three QED notebooks from the single
entry point (`qed_inventory`, `qed_qm`, `qed_rank`), confirmed their inputs exist
(472 forcing CSVs, streamflow table, catchment shapefile, 22 aggregated model
CSVs), and made two external archive roots portable. `run_all.R --list` resolves
all 24 stages under `02_scripts/`. The one map (Figure 8, now Figure 7) was
brought to the toolkit 3.6 map rules and the paper rebuilt. Figure 2
(`figM5_concepts`) was withdrawn at the user's direction and archived. A
standards audit against `00_project-info/standards/` followed, and four fixes
were applied: the W3 em-dash pass, rounded nodes in Figure A1 (F9), the
prior-art register re-aligned to the single-objective paper (R9/P7) with a new
`06_references/` policy, and size/status columns in the figure register (F1).
**Checks performed:** QED_10: period assertion 12,418 days, tiers T1 = 180,
T2 = 62, T3 = 230, decision tables byte-identical. QED_20: 15,972 fits (15,641
seasonal + 331 annual fallback), no skipped row, summary table byte-identical.
QED_30: 22 models ranked, 66 by-variable rows, ranking CSVs byte-identical;
`PIPELINE_REPORT.md` changed only its timestamp and setup MD5. Resolution of
`CMIP6_SSP_ROOT` finds 10,692 SSP files and the BENCH_00 zip and `extract/` are
still found. Figure 8: EPSG:7755, toolkit arrow, 500 km zebra bar, caption
rewritten; PNG and PDF page inspected; paper 28 pages, 0 overfull boxes, no
undefined references. Figure 2 removed: its label had no `\ref`, all seven
citations in its caption remain in the text, and the paper rebuilt at 27 pages
with no undefined references or overfull boxes.
**Problems and warnings:** Pandoc printed a deprecated `--mathjax` warning
(harmless). QED_10-QED_30 are re-rendered and byte-identical; QED_40-QED_50 and
the HYD stages are not yet. The figure's north arrow is now vector geometry
(`grImport2`), so the earlier raster deviation is removed.
**Files changed:** See the latest entries in `RUN_SUMMARY.md`; tracked changes are
the QED logs, `PIPELINE_REPORT.md` (stamp and MD5), the two Rmd config blocks,
Figure 7 (PDF/PNG) with its producer and caption, `paper.pdf`, `FIGURES.md`, and
the record files.

## 7. Pending tasks

| Priority | Task                                                                                 | Dependency / reason                                                                                   | Status  |
| -------- | ------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------- | ------- |
| High     | Confirm the paper's Method section against the new paths                             | Figure and table includes now use `../../04_figures/` and `../../03_results/tables/`                  | Done    |
| Medium   | Re-render the QED/HYD notebooks end to end from `02_scripts/`                        | QED_10-QED_30 verified 5 Dec (CSVs byte-identical); QED_40-QED_50 and HYD_10-HYD_30 still to render | In progress |
| Medium   | §11 reporting hygiene: permutation null for "149 of 180", pooled-Spearman definition | Checked 5 Dec: the single-objective manuscript carries no such count and no pooled-Spearman statistic; its design claim is the median-share comparison at `paper.tex` line 164 | Not applicable |
| Low      | Archive or delete the older module tables still under `01_data/processed/`           | Retained: they are cited by the verdict records and prior-art notes; `03_results/` holds the paper's numbers | Retained |
| Medium   | Rebuild the literature search log in the P1/P2 format (query, filters, hits, screening) | Current log records the method and verified facts but is not rerunnable as a query table | Pending |
| Low      | Decide whether the module-prefixed script names stay as a documented R2 exception    | Decided 5 Dec: they stay, recorded in the decision table | Done |

## 8. Next action

Run `Rscript run_all.R --stage qed_ssp_aggregate` (set `CMIP6_SSP_ROOT` if the
archive is not under `01_data/raw/cmip6`; 10,692 source files, so expect a long
run) and confirm its chunk-level paths.

## 9. Decisions and limitations

| Date | Decision or limitation | Reason | Impact / required action |
|---|---|---|---|
| 2026-11-18 | Calibration window 1981-2000; scoring window 2001-2014 | Out-of-sample discipline | Fixed for every structure and metric; never score on fit data |
| 2026-11-18 | ssp370 added to the SSP plan | AR6 core matrix and CAMELS-IND-Proj comparability | 4 SSPs; coverage stated as 14/13/13/14 |
| 2026-11-23 | H4 per-cell factorial is saturated: exact variance partition, no F/p/eta-squared | 56 or 52 observations equal the parameter count | Report SS shares; inference only via the 5 % disjunction rule and catchment bootstrap |
| 2026-12-03 | Existing working layout preserved; mapping recorded in `README.md` | Toolkit R1 allows this for existing projects | No files moved only for conformity |
| 2026-12-03 | Superseded `QED_README.md` and `LOWFLOW_00_inventory.md` archived | Their content is superseded by the root README and the modules they describe | Kept under `docs/archive/` for provenance |
| 2026-12-03 | `docs/environment.txt` is the exact environment export; no renv lockfile | R3 requires an exact export, not a specific tool | Regenerate when dependencies change |
| 2026-12-03 | Validation producers stay separate from their notebooks | A full render exceeded the 60-minute window and lost a run | Producers are resumable and cached; `run_all.R` runs them before the render |
| 2026-12-03 | Document folders `research_plan/` and `Low-Flow-Profile/` consolidated into `docs/` | They are documents, not analysis, and `docs/` is the mapped `05_documents/` | No code path changed; README mapping and all path references updated |
| 2026-12-03 | Validation spine grouped by task (`v1/`-`v4/`); `valid_prereg_path` resolves the task folder | 46 flat files were hard to read and a new task could write to the wrong level | Code paths and `.gitignore` updated; caches moved; no statistic changed |
| 2026-12-03 | Manuscript tables rebuilt against source: calibration NSE > 0.5 share 0.693; shortlist ordered by `hybrid_rank_mean` | The paper carried 0.66 and had MIROC-ES2L/MIROC6 out of order | Values now match `hyd_calib_summary.csv` and `model_shortlist_final.csv` |
| 2026-12-03 | H4 range reconciled to the mean-based partition: 18-62 % across terciles, 33-62 % in the dry tercile | `variance_shares.csv` gives tercile x metric means of 0.182-0.622; the Figure 7 caption already used this range | §5.5, §6.1 and the prior-art table corrected; the H4 verdict is unchanged |
| 2026-12-03 | Figure 8 added (roster map) | The spatial structure of the analysis roster was undocumented | `make_figures.R` fig08, registered in `FIGURES.md`, cited in §5.6 |
| 2026-12-03 | N1: headline and abstract restated around the structural-uncertainty atlas and the shortlist consequence | The old headline led with a four-axis combination, one axis of which (H3) is a bounded consistency check | Spec v2 §1 carries a dated amendment; abstract 273 words, headline 78 words |
| 2026-12-03 | N3: H3 demoted to a pre-registered consistency check | All 22 models reproduce the lag and V4 shows the estimator cannot resolve one month, so propagation carries no selection information | Abstract, O3 row, Figure 1 caption, §5.3 and §6.5 updated; no positive selection-dimension claim remains |
| 2026-12-03 | N4: pre-fix EQM magnitude and affected count corrected to the audit log: 1.0x10^7 mm/d and 10,142 of 13,068 series | `linear_pr_extreme_before_fix.csv` gives max 9.998e6 mm/d; the paper carried 4x10^9 and 9,985, the work package suggested 4x10^4 | §4.3 and §6.3 now quote the log and name its path; tail conclusion stated conditionally and scoped to low-flow indicators |
| 2026-12-03 | Work package copied to `docs/hess_revision_work_package.md` | It had gone missing from the Desktop path and blocked B1/N2/N1-N4 | Versioned in the repository; `docs/README.md` indexes it |
| 2026-12-03 | `QED_run_all.Rmd` retired and `Suggestion-workflow.md` archived | `run_all.R` is the single entry point (R3) and the brief is superseded by `WORKFLOW.md` | Root has one entry point; eight QED headers still name the archived brief |
| 2026-12-03 | Conceptual flowcharts moved from ggplot to Pele/Mermaid with rounded nodes and `curve: step` | User directive; Pele renders Mermaid with CSS-variable theming and gives consistent rounded corners and step connectors | New `flowcharts/` producer; `make_figures.R` checks the artefacts; `FIGURES.md` records the two-producer split and new sizes |
| 2026-12-03 | Flowchart configuration codified in `00_project-info/standards/FIGURES.md` | The project standard must own the rounded-node/step-connector rule, not only the project register | Dated project addendum; the frozen Toolkit text is unchanged |
| 2026-12-03 | `manuscript/` reserved for the paper and build inputs; governing documents moved to `docs/specs/`, agent log to `docs/AGENT_LOG.md` | Toolkit R2/R7 separate document roles; a paper folder should not hold specs, surveys and memos | All live references updated; append-only history left untouched; `paper.pdf` rebuilt |
| 2026-12-04 | Single-objective revision: four structures (GR4J, GR5J, GR6J, HBV-type) calibrated on log-KGE, one claim, one objective | A shared whole-flow objective lets a member fail at the decomposed quantity and inflates the structural share as model failure (dry Q95 0.95 under KGE) | Shares recomputed as method-ledger numbers; the five-hypothesis framing withdrawn from the paper, results retained in the repository |
| 2026-12-04 | Repository moved onto the toolkit 3.1 numbered layout (`01_data`, `02_scripts`, `03_results`, `04_figures`, `05_documents`, `07_archive`) | User directive; the mapping-only arrangement recorded on 3 Dec no longer matched what the project needed | Every path reference rewritten; absolute roots replaced by `project_root()`; paper rebuilt and the two read-only STRUCT stages rerun |
| 2026-12-04 | `03_results/` now holds the paper's aggregate tables and LaTeX fragments; bulk per-cell tables stay in `01_data/processed/struct/` | R1 separates numbers/tables from processed data, and the per-cell table is a git-ignored 92 MB intermediate | `STRUCT_30`/`STRUCT_40` write to `struct_res_dir`; `STRUCT_45` writes `03_results/tables/`; readers resolve results first, then the processed tree |
| 2026-12-04 | Six-structure ensemble (GR4J, GR5J, GR6J, HBV, IHACRES, SIMHYD); all calibrated on log-KGE | One independent structure could not rule out 'one outsider disagreeing with a nested family'; two members had been on a different objective | Five structure df split 2 (within) + 3 (cross); 84 = 84 and 78 = 78 parameters; whole-flow arm is a labelled sensitivity |
| 2026-12-04 | Bounded search for every optimiser-calibrated structure; HBV recalibrated | 851 of 1,920 HBV parameter values lay outside the TUWmodel ranges under the unconstrained search | Every parameter set is now inside its published range; skill table and partitions regenerated |
| 2026-12-04 | Result figures A-F replace the five earlier result figures; flowchart and partition schematic to the appendix | The main text needed figures that prove the claim, bound it, or show its consequence | Figure order: component matrix, windows, then A-F; methods-only figures in the appendix |
| 2026-12-04 | Mean flow is kept as the placebo, but with an explicit audit: six-structure share 0.323 vs GCM 0.651, nested family alone 0.018 vs 0.977 | The residual structural third is real and traces to the independent structures (mean-flow bias +13 to +23 % for the GR family, -7 % for IHACRES and SIMHYD), so the placebo cannot be reported as clean | The Results state both levels and the LOO table carries a mean-flow column |
| 2026-12-04 | Abstract held to 249 words | The previous abstract was 340 words, over the journal limit | Same claims, no dropped caveat |
| 2026-12-04 | Parameter uncertainty measured on 12 catchments rather than decomposed over the roster; within/between ratio 0.82 dry, 0.15 wet | A full parameter ensemble across 192 x 6 would break the saturated factorial and cost ~1e5 simulations; a diagnostic answers the direction and magnitude | Every structural share is now stated as conditional on the selected parameterisations |
| 2026-12-04 | Spatially blocked cross-validation (10 blocks) reported next to the random 5-fold value | Catchments are spatially dependent; Moran's I on aridity is 0.59 | Gradient claim now cites R2 = 0.268 (blocked) as the defensible value |
| 2026-12-04 | The four low-flow indicators are described as two families of evidence, not four independent tests | Q95 and the 7-day minimum correlate at rho = 1.00 across catchments; the low-flow ratio at 0.94 | Methods and Limitations updated; no share changed |
| 2026-12-05 | External archive roots resolved from environment variables instead of typed drive letters | Toolkit 3.6 R3: a machine-specific absolute path must never be required to reproduce the work | `CMIP6_SSP_ROOT` (QED_40), `CAMELS_IND_PROJ_ZIP`/`_DIR` (BENCH_00); project-relative defaults first; no analysis value changed |
| 2026-12-05 | The §11 reporting-hygiene items are closed as not applicable, not implemented | The single-objective manuscript no longer claims "149 of 180 cells" and states no pooled-Spearman statistic; its criterion is the median dry-tercile share against the GCM share (`paper.tex` line 164) | No permutation null or pooled definition added; re-open only if a count-based or pooled-rank claim returns |
| 2026-12-05 | Figure 8 reprojected to WGS 84 / India NSF LCC (EPSG:7755) and given the toolkit north arrow and a 500 km zebra bar; caption states CRS, scale and source | Toolkit 3.6 F9 requires a projected CRS and both furniture elements on every map | Figure regenerated from its producer; no input, share or claim changed; paper rebuilt at 28 pages |
| 2026-12-05 | Figure 2 (`figM5_concepts`) withdrawn from the manuscript and archived | Its label was never referenced, and the component matrix (Figure 1) carries the same bookkeeping; the user judged it unnecessary | Figure numbers shift down one (windows becomes Figure 2, map Figure 7); figure, PNG and two producers moved to `07_archive/2026-12-05_figM5_concepts/`; paper rebuilt at 27 pages |
| 2026-12-05 | Figure 7 north arrow changed from a high-resolution raster to vector geometry (`grImport2` + `rsvg`) | The standard requires the arrow to be placed as an undistorted vector; the earlier raster embedding was a recorded deviation, now removed | `grImport2` added to the direct dependencies; exported PDF contains no raster image; no visible change to the map |
| 2026-12-05 | Em dashes removed from the manuscript prose | Toolkit 3.6 W3 forbids em dashes (W10 repeats the check) | 32 prose occurrences replaced with commas, parentheses or colons; the one remaining em dash is inside the Nash and Sutcliffe (1970) reference title and is preserved under W8; paper rebuilt at 27 pages |
| 2026-12-05 | Figure A1 (`figM1_workflow`) process nodes rounded to 2 mm | Toolkit 3.6 F9 requires rounded rectangles for flow-diagram process nodes | `box()` now draws `roundrectGrob`; label separators changed from em dashes to colons; figM1 is v002 and the paper rebuilt |
| 2026-12-05 | Prior-art register re-aligned to the single-objective paper; `06_references/` created with a recorded policy | R9/P7 require the records to match the current study and its sources | Gap, novelty gate, pillar claims and validation plan now describe the six-structure partition; source PDFs are not stored (licence) and citations resolve by DOI; work-package path corrected |
| 2026-12-05 | Figure register gained size, status and date columns | FIGURES.md F1 template requires them | Current-set table updated from measured PNG sizes; figF v003 (2026-12-05), figM1 v002 (2026-12-05), others v001 (2026-12-04) |
| 2026-12-05 | Figure files renamed to `Figure_XX_slug` (main), `Figure_AX_slug` (appendix) and `SXX_slug` (supplementary) | User directive; replaces the earlier `figM*/figA*` file stems while keeping the internal selection codes | 30 files moved with `git mv`; producers, paper includes and the register updated; archived figures keep their historical names |
| 2026-12-05 | Periods, projection windows, scenarios and seed moved into `02_scripts/project_config.R` | Toolkit R3: values must have one authoritative source, not four copies | QED/HYD/STRUCT/VALID setups source it; DECOMP_10, QED_40 and BENCH_00 read the window sets from it; every value unchanged |
| 2026-12-05 | Module-prefixed script names (`QED_10_...`, `STRUCT_30_...`) retained as the recorded R2 exception | The phase map, `run_all.R` and every record reference these names; renaming would break the entry point and history for no scientific gain | No rename; new files follow the same scheme |
| 2026-12-05 | Withdrawn four-objective module tables retained under `01_data/processed/` | They are cited by the verdict records, the metrics source column and the prior-art notes; `03_results/` holds the numbers the paper quotes | Not archived; README outputs section points readers to `03_results/` for paper values |
| 2026-12-05 | Reviewer-response Phase 0: share estimand fixed as the median catchment-level η²; component medians reported as non-additive; `assocQ` is the median of per-cell structure-plus-interaction sums | Reviewer 1d–1e: 0.136 + 0.401 did not add to 0.723, and 0.843 was the sum of two medians | Table 8 (blocks) added; §4.1/§4.4 and the audit table updated; mean-based shares reserved for the supplement |
| 2026-12-05 | Spatial CV and Moran's I recomputed on all 192 catchments | `STRUCT_60` joined the zero-padded shapefile ID to the integer roster ID and kept only 73 catchments | Random 0.225, blocked 0.213; Moran aridity 0.662, residual 0.105 (p = 0.002); §4.5 and the audit table updated |
| 2026-12-05 | Table 7 tercile columns rebuilt for both KGE and logNSE | The columns held KGE but were labelled logNSE; the text quoted the KGE range as logNSE | Dry logNSE 0.248/0.288/0.134/0.317/−0.071/0.218; text range corrected to −0.07–0.32; LOSO defence added |
| 2026-12-05 | Crossings reported only when the bootstrap interval lies inside the observed aridity range | Table reported 7-day, dry-spell and mean-flow crossings that were not identified | Q95 1.05 [0.90, 1.18] and ratio 1.12 [0.99, 1.22] retained; others blank; mean-flow 3.48 flagged as extrapolation |
| 2026-12-05 | Parameter audit includes HBV, uses a common 5th–95th band, and reports both ratio summaries | Five structures and a 90 % versus 100 % band made the old comparison not like-for-like | Dry 0.808 (ratio of medians) and 1.550 (median ratio); wet 0.219/0.195; conclusion softened |
| 2026-12-05 | Roster funnel reason corrected to the 3,650-day calibration rule; negative HBV counted; extrapolation worst cell corrected | `hyd_calib_summary` shows all 50 skipped for the 3,650-day rule; HBV negatives are 0; the worst cell is 0.627 | Table 2, §3.3/§4.7 and the audit table updated |
| 2026-12-05 | GCM shortlist disclosed as ten top-14-on-both plus four judgement calls, with the GR4J-driven discharge rank | The shortlist was manually assembled and the paper described a threshold rule that was not applied | §2.2/§3.1/§5.4 state the GR4J selection and that GCM shares are not structure-free; drop-two-GCM sensitivity is Phase 1 |
| 2026-12-05 | Convergence codes added to the NM calibration and a seeded re-run launched | The reviewer asked for convergence/failure rates; the old outputs stored only parameters | Re-run uses the same seeds; parameters must be hash-compared before downstream results are declared unchanged |
| 2026-12-05 | Phase 1 sensitivities completed: drop-two-GCM, upper-tail precipitation, 500 mm/d cap | The reviewer asked for shortlist dependence, the upper-tail frequency and the ceiling sensitivity | Drop-two-GCM Q95 GCM 0.148/structure 0.712 (full 0.143/0.723); upper pr tail 0.078 % dry mean / 1.30 % worst; cap500 changes the GR4J/GR6J share by at most 0.11 pp. A 2,000 mm/d cap is not testable from the primary tree (already capped at 1,000), so the 500 mm/d arm is the conservative test. |
| 2026-12-05 | `run_all.R` extended with seven STRUCT stages; README documents the four manuscript-specific side-runs | R3: one entry point must reach the paper's chain; the previous `--all` stopped at DECOMP | The primary chain is reproducible from `Rscript run_all.R --all`; constant/cap500/convergence/upper-tail remain documented side-runs, and their macros must be regenerated before the final paper build |
| 2026-12-05 | Mean table (Table A2), size-bias audit, per-cell table tracked, literal build check | Close all pending reviewer-response deliverables | Q95 dry mean 0.650/0.188/0.162; retained <1,000 km² 8.9 % vs excluded 29.3 %; per-cell table tracked; `compile_paper.R` fails on a hand-typed 3-decimal result |
