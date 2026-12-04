# 01_data/processed/valid -- the validation spine (V1-V4)

Outputs of the post-hoc audit of the framework's own claims. The guardrails that govern this
directory are implemented in `VALID_00_setup.R` and registered in
[`valid_00_guardrails.md`](valid_00_guardrails.md); the scientific rules are in `AGENTS.md`.

## How to read this directory

Every task has the same three-part shape:

```
v<N>/v<N>_pre_registration.md   written BEFORE any statistic is computed, never overwritten
v<N>/v<N>_*.csv                 the machine-readable outputs named in the pre-registration
v<N>/v<N>_verdict.md            the disciplined verdict, in the format of h1..h5_verdict.md
```

Each task owns one subfolder, so the 46 tracked files are no longer mixed in a single flat
directory. The pre-registration path is built by `valid_prereg_path(task)` in
`VALID_00_setup.R`; the producers and verdict notebooks write and read `v<N>/` directly.

A pre-registration that proved underpowered or mis-specified is **not** edited. A dated addendum
is added next to it and the verdict states which rule was pre-registered and which is a labelled
supplement. That is why V2 carries three addenda and V3 carries a supplement.

| Task | Folder | Notebook | Producer | Verdict |
|---|---|---|---|---|
| V1 | `v1/` | `VALID_10_hyd_lowflow_validation.Rmd` | - | `v1/v1_verdict.md` |
| V2 | `v2/` | `VALID_20_perfect_model.Rmd` | `VALID_20_cache.R`, `VALID_20_compute.R`, `VALID_20_metrics.R` | `v2/v2_verdict.md` |
| V3 | `v3/` | `VALID_30_differential_split.Rmd` | `VALID_30_compute.R` | `v3/v3_verdict.md` |
| V4 | `v4/` | `VALID_40_propagation_robustness.Rmd` | `VALID_40_compute.R` | `v4/v4_verdict.md` |

## Guardrail registry

| File | Contents |
|---|---|
| `valid_00_guardrails.md` | The G1-G12 registry, the self-test result, and how each guardrail is enforced |
| `.protected_digest.csv` | G1: md5 snapshot of the executed result files; any change is a hard error |

## V1 -- is the low-flow instrument certified where the ranking lives? (`v1/`)

| File | Contents |
|---|---|
| `v1_pre_registration.md` | Pre-registered conditions and the guardrail thresholds |
| `v1_verdict.md` | Verdict: dry-tercile skill two-sided, dry-tercile metric degeneracy |
| `v1_lowflow_skill_by_structure.csv` | Skill by structure and aridity tercile |
| `v1_composite_params_metrics.csv` | Composite ranking inputs under the frozen parameters |
| `v1_composite_all192_divergence.csv` | Divergence over all 192 calibrated catchments |
| `v1_calibration_robustness.csv` | Calibration-window robustness of the instrument |
| `v1_guardrail_conditions_{60,192,base192}.csv` | Per-condition pass/fail tables |
| `v1_ephemeral_degeneracy.csv` | The `q95_bias` / `dry_spell_bias` degeneracy cells |
| `v1_lognse_positive_share.csv` | Share of catchments with positive logNSE |

## V2 -- perfect-model validation of the selection pipeline (`v2/`)

| File | Contents |
|---|---|
| `v2_pre_registration.md` | Truth models, pseudo-observation design, recovery metrics, pass rule |
| `v2_pre_registration_addendum_1.md` | Original realisation definition (superseded, kept unedited) |
| `v2_pre_registration_addendum_2.md` | Pseudo-observed discharge, seasonal EQM, observation-noise power supplement |
| `v2_pre_registration_addendum_3.md` | Per-catchment AR(1) generator (defect 3) and the 78-vs-60 roster deviation |
| `v2_verdict.md` | Verdict: construction certified; power from the labelled noise supplement |
| `v2_control_metrics.csv` | Metric suite for every truth x candidate x catchment x structure (positive control) |
| `v2_recovery_control.csv` | Recovered rank and pair statistic of each truth |
| `v2_sham.csv` | Sham test: metrics permuted within catchment across candidates |
| `v2_noise_ranks.csv` | Recovered rank under per-catchment AR(1) observation noise, 3 levels x 10 seeds |
| `v2_noise_summary.csv` | The same, summarised per truth x structure x level |
| `v2_recovery_terciles.csv` | Recovery stratified by aridity tercile |

## V3 -- differential split-sample and drought episodes (`v3/`)

| File | Contents |
|---|---|
| `v3_pre_registration.md` | The four arms, the six conditions, the drought-episode rule |
| `v3_verdict.md` | Verdict: the divergence sign is calibration-window dependent |
| `v3_arm_metrics_long.csv` | Every metric for every arm x catchment x model x structure |
| `v3_divergence_by_arm.csv` | Divergence per arm, with the sign-flip test |
| `v3_guardrail_conditions.csv` | The six conditions per arm |
| `v3_kge_by_arm.csv`, `v3_lognse_by_arm.csv` | Whole-flow skill per arm |
| `v3_drought_episodes.csv` | Pre-registered episode detection (2002-2003 only) |
| `v3_drought_events.csv`, `v3_event_summary.csv`, `v3_nonevent_summary.csv` | Event vs non-event skill |
| `v3_year_classes.csv` | Year classification used by the split-sample masks |
| `v3_national_drought_months.csv`, `v3_national_drought_share_by_month.csv` | Episode diagnostics |

## V4 -- SPI/SRI robustness and lag-estimator power (`v4/`)

| File | Contents |
|---|---|
| `v4_pre_registration.md` | Six index definitions, block bootstrap, synthetic power rule, guardrail |
| `v4_verdict.md` | Verdict: H3 is a bounded-power consistency check |
| `v4_power_confusion.csv`, `v4_power_confusion_matrix.csv` | True lag x estimated lag |
| `v4_power_lowpass.csv` | Storage-style low-pass scenarios |
| `v4_lag_ci.csv` | Moving-block bootstrap intervals for the observed lags |
| `v4_observed_lags_alt.csv` | Observed lags under all six index definitions |
| `v4_model_lags_alt.csv` | Model lags under all six index definitions (21,412 rows) |
| `v4_reproduction_by_combo.csv`, `v4_reproduction_by_model.csv` | Reproduction shares per index definition and per model |

## Caches (gitignored, regenerable)

| Directory | Contents |
|---|---|
| `.v2_raw/` | Per-model forcing matrices reduced to the 78-catchment roster |
| `.v2_series/` | Daily discharge series per truth x candidate, both structures |
| `.v2_discarded/` | The discarded first noise pass (i.i.d. generator) and its verdict, kept for audit; never reported |
| `.v3_arm_cache/` | Per-catchment calibration results for the four V3 arms |
| `.v4_model_cache/` | Per-catchment propagation lags under the six index definitions |

The cache folders live inside their task folder (`v2/.v2_raw/`, `v3/.v3_arm_cache/`, and so on).

Delete any of them and re-run the corresponding producer; nothing downstream breaks.
