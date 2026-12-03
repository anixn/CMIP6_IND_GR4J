# CMIP6_IND_GR4J

Out-of-sample, low-flow-aware model selection framework for CMIP6 climate models over
Peninsular India. Models are ranked on **low-flow and drought skill through a calibrated
hydrological model** (GR4J, with GR6J as a structural axis), not on precipitation statistics.
Three sources of low-flow projection uncertainty are separated: GCM choice, hydrological model
structure, and bias-correction tail design.

The binding scientific rules, roster numbers and hypothesis decision rules live in
[`AGENTS.md`](AGENTS.md). Read that before touching anything; this file is only a map.

## Two-track design

- **Track A (ours, the substrate).** Our own QED-corrected CMIP6 series (14 shortlisted GCMs x
  4 SSPs) driven through GR4J/GR6J.
- **Track B (theirs, the benchmark).** CAMELS-IND-Proj is used *only* as the audited object of H5.
  It is never substrate and never an input to our models.

## Repository map

### Notebooks (repo root, numbered by phase)

| Range | Role |
|---|---|
| `QED_00`-`QED_50` | Forcing selection: setup, CMIP6 aggregation, inventory/tiers, EQM fit and apply, ranking, SSP aggregation and apply |
| `HYD_00`-`HYD_30` | GR4J calibration and discharge evaluation |
| `LOWFLOW_00`-`LOWFLOW_10` | Low-flow metric layer (`metric_version = "v1"`) and the H1 composite ranking |
| `GR6J_00`-`GR6J_40` | GR6J structural axis: setup, calibration, divergence, CMIP-driven metrics |
| `PROP_00`-`PROP_10` | SPI/SRI indices and the SPI-12 -> SRI-12 propagation lag |
| `DECOMP_00`-`DECOMP_10` | H4 variance decomposition and SSP low-flow metrics |
| `BENCH_00`-`BENCH_10` | Track-B ingest and the H5 low-flow benchmark |
| `VALID_00`-`VALID_40` | Out-of-sample validation spine (see below) |

### Validation spine (`VALID_*`)

A post-hoc audit of the framework's own claims. Guardrails are **enforced in code**, not prose:

| File | Role |
|---|---|
| `VALID_00_setup.R` | Guardrail module G1-G12: digest of executed results, roster assertions, seeded catchment bootstrap, non-overwriting pre-registration writer, ASCII-safe writers |
| `VALID_10_hyd_lowflow_validation.Rmd` | V1 - is the low-flow instrument certified where the ranking lives? |
| `VALID_20_*.Rmd` + `VALID_20_cache/compute/metrics.R` | V2 - perfect-model validation of the selection pipeline |
| `VALID_30_*.Rmd` + `VALID_30_compute.R` | V3 - differential split-sample and drought-episode robustness |
| `VALID_40_*.Rmd` + `VALID_40_compute.R` | V4 - SPI/SRI robustness and lag-estimator power |

Every task writes a pre-registration before computing and a verdict in
`data_processed/valid/`. See [`data_processed/valid/README.md`](data_processed/valid/README.md)
for the output index.

### Data and outputs

| Path | Role |
|---|---|
| `data_processed/qed/` | Forcing selection outputs, EQM parameters, corrected series |
| `data_processed/hyd/` | GR4J calibration parameters, model inputs |
| `data_processed/lowflow/` | Low-flow metrics and the H1 composite ranking |
| `data_processed/gr6j/` | GR6J parameters, metrics, divergence table, H2 verdict |
| `data_processed/prop/` | Frozen observed lags, model lags, H3 verdict |
| `data_processed/decomp/` | H4 ANOVA cells and summary |
| `data_processed/bench/` | Track-B ingest, unit check, H5 verdict |
| `data_processed/valid/` | Validation spine outputs (V1-V4) |
| `data_processed/logs/` | `<module>_exclusions.csv` - every drop carries a reason code |
| `data_raw/` | Raw inputs (gitignored, re-downloadable) |

Bulk series (corrected forcings, per-catchment discharge, benchmark matrices) are **regenerated,
never committed**; see `.gitignore`.

### Documentation

| Path | Role |
|---|---|
| `AGENTS.md` | Binding guardrails, roster discipline, hypothesis decision rules, phase map |
| `Suggestion-workflow.md` | Governing workflow spec for the QED notebooks (referenced by their headers) |
| `manuscript/` | `paper.md` and build, novelty/ANOVA spec, H4 pipeline, agent log, literature survey |
| `manuscript/AGENT_LOG.md` | `date \| agent \| module \| what changed \| why` |
| `RUN_SUMMARY.md` | Run registry, newest first; failed and partial runs kept |
| `FIGURES.md` | Figure register and type standards |
| `docs/` | Install notes; `docs/archive/` holds superseded scans |
| `scripts/acquisition/` | Historical SSP download/validation helpers (not part of the reproducible pipeline) |
| `research_plan/` | Paper portfolio |

## Reproducing

R 4.5.x with `airGR` (1.7.9), `data.table`, `MASS`, `knitr`/`rmarkdown`. See
[`docs/INSTALL.md`](docs/INSTALL.md).

Run order follows the phase map in `AGENTS.md`:

```
QED_00 -> QED_05 -> QED_10 -> QED_20 -> QED_30      (forcing selection)
HYD_00 -> HYD_10 -> HYD_20 -> HYD_30                (GR4J calibration)
LOWFLOW_00 -> LOWFLOW_10                            (low-flow metrics, H1)
GR6J_00 -> GR6J_20 -> GR6J_30 -> GR6J_40            (structure axis, H2)
PROP_00 -> PROP_10                                  (propagation, H3)
DECOMP_00 -> DECOMP_10                              (variance decomposition, H4)
BENCH_00 -> BENCH_10                                (benchmark, H5)
```

Validation tasks are independent of that chain and read its outputs read-only.

## Conventions

- Calibration window is **1981-2000**; scoring window is **2001-2014**. Never score on fit data.
- New modules are **parallel, not invasive**: add `MODULE_*.Rmd`, never edit `QED_*`/`HYD_*`.
- Every output table carries `n_gap_filled` and `extrapolation_share`.
- No silent drops: every exclusion is a logged row with a reason code.
- Seeds are fixed (`20261118` for the catchment bootstrap); resampling is catchment-level, never
  row-level.
- Roster numbers are exact and never interchangeable (472 / 242 / 192 / 172 / 78 / 167 / 22 /
  14-13-13-14 / 11,520 / 180). See `AGENTS.md`.
