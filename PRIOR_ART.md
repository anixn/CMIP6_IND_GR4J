# Prior Art and Novelty Register

**Last updated:** 2026-12-03
**Owner:** this file owns the register, the gap statement, the novelty gate and the validation
plan. The long-form evidence lives in the documents linked below and is not repeated here.

## Authoritative sources

| Document | Role |
|---|---|
| [`05_documents/docs/specs/LITERATURE_SURVEY.md`](05_documents/docs/specs/LITERATURE_SURVEY.md) | Search log and annotated evidence |
| [`05_documents/docs/specs/NOVELTY_AND_ANOVA_SPEC.md`](05_documents/docs/specs/NOVELTY_AND_ANOVA_SPEC.md) | **Binding** novelty framing and ANOVA specification, v2 (23 Nov 2026) |
| [`05_documents/docs/specs/VERIFICATION_MEMO.md`](05_documents/docs/specs/VERIFICATION_MEMO.md) | Novelty gate record (passed 17 Nov 2026 against live sources) |
| [`AGENTS.md`](AGENTS.md) | Roster discipline and the five hypothesis decision rules |

## Gap

India-wide streamflow projections already exist, and bias-corrected CMIP6 over South Asia already
exists. What does not exist is a **low-flow-aware model-selection framework**: a ranking of CMIP6
models by their skill at reproducing low-flow and drought behaviour through a calibrated
hydrological model, out of sample, with the structural and bias-correction tail axes separated.
Forcing-skill ranking is the current practice; the pilot divergence between forcing rank and
low-flow rank is the empirical wedge this project tests (H1).

## Novelty gate

**Status: passed 17 Nov 2026.** The headline claim, used verbatim or near-verbatim:

> The first low-flow-aware CMIP6 model-selection framework for Peninsular India: a
> rho-divergence test, a GR4J/GR6J structural axis, propagation-reproduction selection, and a
> three-factor decomposition with bias-correction tail design as an explicit uncertainty source.

This is **combination novelty**. The ANOVA method, the low-flow metrics and the SPI/SRI index are
borrowed and must be cited as borrowed; the axes, the selection logic and the application are new.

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
| P1 | The rho-divergence **test**; report rho = -0.027 with its CI | Do not report the pilot 0.14; the metrics are standard |
| P2 | The GR4J/GR6J structural axis; lead the contribution list with it | Never claim GR6J is "better" |
| P3 | The **selection use** of propagation lag; the index is standard | Never infer propagation from near-identity of SPI and SRI (the Machhar trap) |
| P4 | The **factor set** including bias-correction tail design, anchored by Cannon 2015 and Themeßl 2012 | Never say "bias correction" generically; always "tail design" or "tail policy" |
| P5 | The audit lens on CAMELS-IND-Proj | Do not own the projections; the number "239" must never appear (failed the in-data check 19 Nov) |

## Validation plan

The pre-registered tests are the hypothesis rules in `AGENTS.md` and the validation spine in
`01_data/processed/valid/`:

| Test | What it validates | Record |
|---|---|---|
| V1 | Is the low-flow instrument certified where the ranking lives? | `01_data/processed/valid/v1_verdict.md` |
| V2 | Can the selection pipeline recover a known truth? | `01_data/processed/valid/v2_pre_registration*.md` |
| V3 | Is the structural divergence stable across calibration windows and drought epochs? | `01_data/processed/valid/v3_verdict.md` |
| V4 | Can the propagation estimator resolve the lag H3 reports? | `01_data/processed/valid/v4_verdict.md` |
| H1-H5 | The five hypothesis decision rules | `01_data/processed/*/h*_verdict.md` |

The remaining work-package tasks (B1, N2, N1/N3/N4) are tracked in
[`PROJECT_STATUS.md`](PROJECT_STATUS.md). The binding work package file is currently missing from
its recorded path and must be restored before those tasks are executed.

## Citation risks to resolve at camera-ready

- Park et al. 2025: verify the exact factor list.
- Senatore et al. 2022: verify the full citation.
- Liu et al. 2025: the journal was corrected to *Atmosphere* on 23 Nov 2026 (previously mis-cited
  as *Climate*); complete the author list.
- Never let "472" attach to an ANOVA, divergence or correlation sentence; the roster numbers are
  exact and not interchangeable.
