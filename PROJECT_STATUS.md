# Project Status

**Last updated:** 2026-12-03 12:30
**Subtitle:** Low-flow-aware CMIP6 model selection for Peninsular India
**Overall status:** In progress
**Current stage:** Validate
**Last working session:** 20261203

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

| Stage | Status | Evidence |
|---|---|---|
| Research design | Complete | `AGENTS.md`, `manuscript/paper.md` v0.2, `manuscript/NOVELTY_AND_ANOVA_SPEC.md` v2, novelty gate in `manuscript/VERIFICATION_MEMO.md` |
| Data acquisition and preparation | Complete | QED chain; 22 all-variable CMIP6 models; 14-model hybrid shortlist in `data_processed/hyd/model_shortlist_final.csv` |
| Analysis and modelling | Complete | `h1_verdict.md` through `h5_verdict.md` |
| Validation and uncertainty | In progress | V1, V3 and V4 verdicts complete; V2 metrics pass running |
| Figures, tables, and manuscript | In progress | `manuscript/figures/` (7 figures), `paper.md` draft v0.2 |

| Evidence area | State |
|---|---|
| Computational work | Executed (H1-H5, V1, V3, V4) |
| Scientific validation | In progress (validation spine V1-V4) |
| Interpretation and documentation | In progress |

## 4. Project metrics

| Metric | Value | Source |
|---|---|---|
| Catchments calibrated under both GR4J and GR6J | 192 (64/64/64 aridity terciles) | `data_processed/valid/v1_verdict.md` |
| H1 pooled rank divergence, rho [95 % CI] | -0.027 [-0.095, 0.038] | `data_processed/lowflow/h1_verdict.md` |
| H4 summary cells with structure share >= 5 % | 149 of 180 | `data_processed/decomp/h4_verdict.md` |
| V4 synthetic resolution of a true 1-month lag | 0.490-0.499 (threshold 0.80) | `data_processed/valid/v4_verdict.md` |

## 5. Key findings so far

- **Validated** - H1 is supported: forcing-skill rank and low-flow-skill rank diverge
  (rho = -0.027, CI excludes 0.6 by a wide margin). Evidence: `data_processed/lowflow/h1_verdict.md`.
- **Validated** - H2 stands: GR4J and GR6J diverge materially in at least one aridity tercile on
  172 catchments. Evidence: `data_processed/gr6j/h2_verdict.md`.
- **Validated (negative result)** - H3 cannot be used as a selection dimension: the SPI/SRI lag
  estimator cannot resolve a true 1-month lag at realistic noise (0.490-0.499), so H3 is a
  bounded-power consistency check. Evidence: `data_processed/valid/v4_verdict.md`.
- **Validated** - H4 stands: GCM dominates, but the structure share reaches >= 5 % in 149 of 180
  summary cells. Evidence: `data_processed/decomp/h4_verdict.md`.
- **Validated** - H5 stands: LSTM does not uniformly beat GR4J/GR6J at low flows; the decisive
  exception is `dry_spell_bias`. Evidence: `data_processed/bench/h5_verdict.md`.
- **Uncertain / instrument limit** - V1 fails its own guardrail: dry-tercile logNSE is not
  distinguishable from zero for GR4J (median -0.130), and `dry_spell_bias`/`q95_bias` are defined
  in only 8/64 and 7/64 dry catchments. Evidence: `data_processed/valid/v1_verdict.md`.
- **Uncertain / robustness limit** - V3 reverses the H2 divergence sign in all four arms for
  `lf_volume` (+157.9 pp base to -155.4 pp under `W_short`), so the divergence is calibration-window
  dependent. Evidence: `data_processed/valid/v3_verdict.md`.

## 6. Current session

**Objective:** Reduce top-level clutter without touching the analysis layout, and make the two
largest data folders self-describing.
**Outcome:** Completed
**Work completed:** Folded `research_plan/` and `Low-Flow-Profile/` into `docs/` (portfolio under
`docs/`, 5-year roadmap under `docs/roadmap/`) and removed the emptied folders; added `docs/README.md`
and `data_processed/README.md`; fixed the path references in `AGENTS.md`, `README.md`,
`manuscript/paper.md` and `docs/PAPER_PORTFOLIO.md`; deleted the stale gitignored root render
`VALID_20_perfect_model.html`; tracked `manuscript/archive/README.md`.
**Checks performed:** `git status` shows the three moves as renames with no content change; the only
stale references left are append-only `AGENT_LOG.md` history; both new indexes ASCII-checked; no
protected notebook touched; `.protected_digest.csv` untouched.
**Files changed:** See the latest entry in `RUN_SUMMARY.md`.
**Problems and warnings:** The binding work package
`D:\OneDrive\Desktop\hess_revision_work_package.md` is no longer at that path. Tasks B1, N2 and
N1/N3/N4 cannot be started until it is restored or re-pointed. The 66 `agg_*.csv` (~4.5 GB) stay at
the `data_processed/` root because `QED_00_setup.Rmd` pins that path and is protected.

## 7. Pending tasks

| Priority | Task | Dependency / reason | Status |
|---|---|---|---|
| High | Finish V2: metrics pass, render `VALID_20_perfect_model.Rmd`, write `v2_verdict.md` | Producer running | In progress |
| High | Group `data_processed/valid/` into `v1/`-`v4/` and update the `VALID_*` paths | V2 producer must finish first; about 40 path edits | Pending |
| High | Restore or re-point `hess_revision_work_package.md` | File missing from its recorded path | Blocked |
| High | Execute remaining work-package tasks B1, N2, N1/N3/N4 | Work package file | Pending |
| Medium | Add the labelled `lme4` H4 sensitivity to the supplement | Spec v2 requires it as a labelled sensitivity | Pending |
| Medium | Update manuscript sections with V1-V4 wording | Verdicts complete for V1/V3/V4 | Pending |

## 8. Next action

Wait for `VALID_20_metrics.R` to finish, then render `VALID_20_perfect_model.Rmd`, review
`data_processed/valid/v2_verdict.md`, and group `data_processed/valid/` by task.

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
