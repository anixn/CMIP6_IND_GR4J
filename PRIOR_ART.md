# Prior Art and Novelty Register

**Last updated:** 2026-12-05
**Owner:** this file owns the register, the gap statement, the novelty gate and the validation
plan. The long-form evidence lives in the documents linked below and is not repeated here.

## Authoritative sources

| Document | Role |
|---|---|
| [`05_documents/manuscript/paper.tex`](05_documents/manuscript/paper.tex) | The current claims (single-objective six-structure paper); title, abstract and results are authoritative |
| [`05_documents/docs/specs/LITERATURE_SURVEY.md`](05_documents/docs/specs/LITERATURE_SURVEY.md) | Search log and annotated evidence |
| [`05_documents/docs/specs/NOVELTY_AND_ANOVA_SPEC.md`](05_documents/docs/specs/NOVELTY_AND_ANOVA_SPEC.md) | Pre-registration record for the earlier five-hypothesis phase (v2, 23 Nov 2026); the manuscript was narrowed to one objective on 4 Dec 2026 (`PROJECT_STATUS.md`) |
| [`05_documents/docs/specs/VERIFICATION_MEMO.md`](05_documents/docs/specs/VERIFICATION_MEMO.md) | Novelty gate record (passed 17 Nov 2026 against live sources; reframed 4 Dec 2026) |
| [`AGENTS.md`](AGENTS.md) | Roster discipline and the research guardrails |

## Gap

Peninsular India already has India-wide streamflow projections, bias-corrected CMIP6 over South
Asia, and regional LSTM projections. What is missing is a **decomposition of projected low-flow
variance that treats hydrological structure as a factor at catchment scale**. Existing
decompositions are single-structure (SWAT) or single-basin and are set in Korea or the
Mediterranean; none carries six structures on 192 Indian catchments with a saturated exact
partition, and none tests whether the structure share is organised by aridity. Forcing-skill
selection is the current practice, so the question a water manager needs answered is how much of
the projected low-flow uncertainty is structural rather than a GCM choice.

## Novelty gate

**Status: passed 17 Nov 2026; reframed 4 Dec 2026 to the single-objective design.** The headline
claim, used verbatim or near-verbatim:

> The first catchment-scale exact partition of projected low-flow variance in Peninsular India
> that carries six hydrological structures and tests whether the structure share is organised by
> aridity, validated out of sample and spatially.

This is **combination novelty**. The ANOVA method (Park et al. 2025; Kim and Chung 2026; Senatore
et al. 2022), the low-flow indicators and the six hydrological models are borrowed and must be
cited as borrowed; the six-structure ensemble, the within-family/cross-family split of the
structure degrees of freedom, the saturated exact partition at 192 catchments, and the aridity
gradient are the contribution.

## Differentiation anchors

Cite and differentiate; never ignore. Full text and citation status are in the binding spec.

| Group / product | What they own | Why this lane survives |
|---|---|---|
| India Drought Monitor and Drought Atlas of India (Chuphal et al. 2024); bias-corrected CMIP6 South Asia (Mishra et al. 2020) | Meteorological/agricultural drought at 0.05 deg; coarse-scale corrected CMIP6 | No catchment-scale streamflow drought; their correction is not catchment-tuned, not seasonally stratified, not hydrologically evaluated, not out-of-sample ranked |
| CAMELS-IND (Mangukiya et al. 2025) and CAMELS-IND-Proj (Singh et al. 2026); MARRMoT adequacy benchmark (Mangukiya et al. 2026) | Datasets, regional LSTM projections, model-adequacy benchmarking | No low-flow-aware analysis of their own product; the LSTM dry tail is unaudited; this project is the first critical process-based user (H5) |
| Sharma, Barbhuiya and Gupta 2026 (*Hydrol. Process.* 40(3), e70476) | India-wide future streamflow, four structures, 12 GCMs, 128 basins | No GR6J, no low-flow-specific selection, no forcing-vs-low-flow rank-divergence test, no propagation-time selection, no uncertainty decomposition |
| Tiwary and Mondal 2026 (EGU abstract) | Historical Q7min trends on 55 minimally regulated CAMELS-IND catchments | Historical description only; this project is projections, selection and uncertainty |
| Park, Kim, Sung and Chung 2025 (*J. Hydrol.: Reg. Stud.* 62:102991) | ANOVA of uncertainty contributions to hydrologic drought, South Korea | Method borrowed; Korea not India; no GR4J/GR6J axis; no tail-policy factor |
| Kim and Chung 2026 (*HESS* 30:227-247) | ANOVA of GCM x SSP x calibration condition x calibration length, South Korea | Method borrowed; single structure (SWAT), so no structural axis; no bias-correction factor |
| Senatore et al. 2022 (Mediterranean ANOVA of GCM and bias correction) | ANOVA with bias-correction method as a factor | Method borrowed; the claim must say **tail design**, never "bias correction" generically |
| Cannon, Sobie and Murdock 2015 (*J. Climate* 28(17):6938-6959); Themeßl, Gobiet and Heinrich 2012 (*Climatic Change* 112(2):449-468) | Quantile mapping alters trends and extremes; error-correction choice alters the signal | Methodological anchors for the tail-policy factor; cite in the tail-policy definition |
| Liu et al. 2025 (*Atmosphere* 16(6):691) | CMIP6 selection plus streamflow plus hydrological drought (SWAT+MODFOOD) | Single-basin scale; no 192-catchment out-of-sample rank; no rank-divergence test |

## Pillar claims and do-not-claims

| Pillar | Claim | Do not claim |
|---|---|---|
| P1 | In the dry tercile, structure is a first-order source of projected low-flow variance (Q95 0.723 against GCM 0.143, with bootstrap intervals) | Do not claim structure dominates overall; mean flow reverses (GCM 0.651 against structure 0.323) |
| P2 | Six structures with the five structure df split into within-family (2 df) and cross-family (3 df) blocks | Do not claim the cross-family block carries the result alone (0.401 in the dry tercile); report both blocks |
| P3 | The share is organised as an aridity gradient and holds out of sample and spatially | Do not overclaim predictability: blocked cross-validated $R^{2}=0.268$, modest rather than predictive |
| P4 | EQM tail policy is tested as a labelled sensitivity and moves the share by at most 2.20 percentage points | Never call the tail policy a driver, and never say "bias correction" generically where "tail design" is meant |
| P5 | Every structural share is conditional on log-transformed calibration; the whole-flow arm is the conditionality test | Do not present the whole-flow arm as an alternative primary result; it exposes model failure |

## Validation plan

The pre-registered tests are the hypothesis rules in `AGENTS.md` and the validation spine in
`01_data/processed/valid/`:

| Test | What it validates | Record |
|---|---|---|
| V1 | Is the low-flow instrument certified where the ranking lives? | `01_data/processed/valid/v1_verdict.md` |
| V2 | Can the selection pipeline recover a known truth? | `01_data/processed/valid/v2_pre_registration*.md` |
| V3 | Is the structural divergence stable across calibration windows and drought epochs? | `01_data/processed/valid/v3_verdict.md` |
| V4 | Can the propagation estimator resolve the lag the earlier H3 reports? | `01_data/processed/valid/v4_verdict.md` |
| Leave-one-out | Is the share carried by one structure or one catchment? | `03_results/struct/loo_log.csv` |
| Blocked CV | Does the aridity gradient survive spatial dependence (Moran's I 0.59)? | `03_results/struct/audit_spatial_cv_log.csv` |
| Earlier H1-H5 | The five-hypothesis decision rules, retained in the repository but no longer manuscript claims | `01_data/processed/*/h*_verdict.md` |

The remaining work-package tasks (B1, N2, N1/N3/N4) are tracked in
[`PROJECT_STATUS.md`](PROJECT_STATUS.md). The binding work package is at
[`05_documents/docs/hess_revision_work_package.md`](05_documents/docs/hess_revision_work_package.md).

## Citation risks to resolve at camera-ready

- Park et al. 2025: verify the exact factor list.
- Senatore et al. 2022: verify the full citation.
- Liu et al. 2025: the journal was corrected to *Atmosphere* on 23 Nov 2026 (previously mis-cited
  as *Climate*); complete the author list.
- Never let "472" attach to an ANOVA, divergence or correlation sentence; the roster numbers are
  exact and not interchangeable.
