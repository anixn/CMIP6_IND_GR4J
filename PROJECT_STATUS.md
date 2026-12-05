# Project Status

**Last updated:** 2026-12-04 10:30
**Subtitle:** Low-flow-aware CMIP6 model selection for Peninsular India
**Overall status:** In progress
**Current stage:** Communicate
**Last working session:** 20261204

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

**Objective:** Execute the HESS improvement checklist: add independent
structures, put every member on one calibration rule, report the claim with
intervals and its conditionality, and replace the bookkeeping figures with
figures that prove the result.
**Outcome:** Completed
**Work completed:** (1) Two independent structures (IHACRES, SIMHYD)
implemented from the published equations and added to the ensemble, with HBV, so
three independent structures now sit beside the nested GR4J family. (2) The
calibration rule was made single: GR4J and GR6J had been on whole-flow KGE while
GR5J and HBV used log-KGE, and 851 of 1,920 HBV parameters lay outside the
published ranges; all six are now calibrated on log-KGE, the non-GR structures
with a bounded search. (3) The exact partition was re-derived for six structures
(84 = 84 and 78 = 78 parameters) and re-run on both arms: 11,520 cells, all
saturated, none excluded. (4) Bootstrap intervals on every share, a crossing-point
interval, and a leave-one-catchment-out jackknife were added. (5) Six result
figures (A-F) were built from the result tables and the paper was re-ordered
around them; the flowchart and the saturated-partition schematic moved to the
appendix.
**Checks performed:** Dry-tercile Q95 structure 0.723 [0.660, 0.772] against GCM
0.143 [0.117, 0.168]; all four low-flow indicators separate and mean flow
reverses. Leave-one-structure-out 0.381-0.758; leave-one-catchment-out
0.717-0.728. Tail policy changes the share by at most 2.20 pp. The whole-flow
arm raises the Q95 share to 0.944 and also structure-dominates mean flow, which
identifies the shift as model failure. The paper builds in 26 pages with no
undefined citations, no undefined references and no overfull boxes.
**Files changed:** See the latest entry in `RUN_SUMMARY.md`.
**Problems and warnings:** The two independently implemented structures are the
weakest at low flows (median validation logNSE 0.47 and 0.49 against 0.52-0.57
for the others) and negative in a quarter of catchments; this is reported as a
limit, not smoothed. The gradient is strong for Q95 and the low-flow ratio, weak
for the 7-day minimum and absent for dry-spell length, so the gradient claim is
scoped to magnitude and the ratio. The three-GCM-coverage SSPs (ssp245, ssp370)
carry 13 models, stated everywhere.

## 7. Pending tasks

| Priority | Task                                                                                 | Dependency / reason                                                                                   | Status  |
| -------- | ------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------- | ------- |
| High     | Confirm the paper's Method section against the new paths                             | Figure and table includes now use `../../04_figures/` and `../../03_results/tables/`                  | Done    |
| Medium   | Re-render the QED/HYD notebooks end to end from `02_scripts/`                        | Only one setup notebook was rendered during the move; a full chain run would confirm every chunk path | Pending |
| Medium   | §11 reporting hygiene: permutation null for "149 of 180", pooled-Spearman definition | Not part of the N1/N3/N4 request                                                                      | Pending |
| Low      | Archive or delete the older module tables still under `01_data/processed/`           | They belong to the withdrawn four-objective manuscript; `03_results/` now holds the paper's numbers   | Pending |

## 8. Next action

Re-render one real analysis notebook (for example `QED_10_inventory_tiers.Rmd`) from `02_scripts/`
to confirm that no chunk-level path is still relative to the old root.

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
