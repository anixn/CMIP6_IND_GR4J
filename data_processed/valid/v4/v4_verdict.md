# V4 verdict -- SPI/SRI robustness and lag-estimator power

**Date:** 2026-12-03 10:18:31 | task V4 (hess_revision_work_package.md section 5) | pre-registration `v4_pre_registration.md` (md5 `9c2edd1c5808c14c41d260dc120b72f4`).

## 1. Can the estimator see a one-month lag?

| scenario | noise (x signal sd) | n | modal lag | share modal | share correct | resolved (>= 0.80) |
|---|---|---:|---:|---:|---:|---|
| lag0 | 0.5 | 30000 | 0 | 1.000 | 1.000 | yes |
| lag1 | 0.5 | 30000 | 0 | 0.501 | 0.499 | NO |
| lag2 | 0.5 | 30000 | 1 | 0.958 | 0.022 | NO |
| lag3 | 0.5 | 30000 | 1 | 0.498 | 0.002 | NO |
| lag0 | 1 | 30000 | 0 | 0.993 | 0.993 | yes |
| lag1 | 1 | 30000 | 0 | 0.506 | 0.490 | NO |
| lag2 | 1 | 30000 | 1 | 0.721 | 0.139 | NO |
| lag3 | 1 | 30000 | 2 | 0.453 | 0.044 | NO |

| low-pass scenario | noise | n | median estimate | share modal |
|---|---|---:|---:|---:|
| lowpass_a0.5 | 0.5 | 30000 | 1.0 | 0.613 |
| lowpass_a0.5 | 1 | 30000 | 1.0 | 0.501 |
| lowpass_a0.25 | 0.5 | 30000 | 2.0 | 0.721 |
| lowpass_a0.25 | 1 | 30000 | 2.0 | 0.445 |

**Guardrail:** a true one-month lag at 12-month accumulation is NOT RESOLVED at the realistic noise level (share correct 0.490, threshold 0.80). H3 must be described as a consistency check with bounded power, not as a selection dimension; the N3 wording applies.

## 2. Lag uncertainty on the observed series

Moving-block bootstrap, 24-month blocks, 1000 replicates, seed 20261118. Mean 95 % interval width 1.00 months; 46.7 % of 167 catchments have an interval containing a single lag value; 1 catchments are distinguishable from a 0-month lag and 79 from a 1-month lag.

For most catchments the interval spans 0 and 1 month together, so the observed lags are not individually distinguishable from either: the estimator's own uncertainty is of the same size as the effect H3 reports.

## 3. Accumulation and distribution sensitivity (observed)

| accumulation | transform | n | share at 0-1 month | median lag |
|---|---|---:|---:|---:|
| SPI-6 | emp | 167 | 0.940 | 1.0 |
| SPI-6 | gamma | 39 | 0.821 | 1.0 |
| SPI-12 | emp | 167 | 0.898 | 1.0 |
| SPI-12 | gamma | 167 | 0.892 | 1.0 |
| SPI-24 | emp | 160 | 0.794 | 1.0 |
| SPI-24 | gamma | 156 | 0.788 | 1.0 |

The 0-1 month dominance ranges from 0.788 to 0.940 across the six definitions. It holds at 6 and 12 months and weakens at 24 months (0.788 gamma, 0.794 empirical), where the index smooths away the monthly structure the estimator is asked to resolve.

**Estimator detail found in the process.** The frozen H3 lags were computed after dropping months in which either accumulated series is incomplete. That removal closes interior gaps and compresses time, so a catchment with missing months can show a different lag than the same series on its true monthly grid. This notebook keeps the grid and masks NA inside the correlation: the two agree for 159 of 167 catchments, and the 8 exceptions move by 1, 3 month(s). H3's frozen baseline is unchanged and remains authoritative; the reproduction shares below are computed against the gap-preserving baseline, and the discrepancy is reported here rather than absorbed.

## 4. Model reproduction under the alternatives

| accumulation | transform | pairs | share reproduced (+/-1 month) |
|---|---|---:|---:|
| SPI-6 | emp | 3674 | 0.987 |
| SPI-6 | gamma | 851 | 0.964 |
| SPI-12 | emp | 3674 | 0.935 |
| SPI-12 | gamma | 3562 | 0.931 |
| SPI-24 | emp | 3520 | 0.839 |
| SPI-24 | gamma | 3296 | 0.818 |

Reproduction falls with accumulation, from 0.987 at SPI-6 to 0.818 at SPI-24. Near-universal reproduction is therefore a property of the 6- and 12-month indices, not of the estimator in general; at 24 months roughly one pair in six falls outside the +/-1 month window.

## 5. Consequence for the manuscript

H3 is a bounded-power consistency check. The near-universal reproduction is evidence that the two indices are tightly coupled (the Machhar artefact direction), not that the models carry propagation information. The artefact audit and the V4 power table must both appear wherever H3 is discussed.

## 6. Reproduction

- Observed leg: 167 catchments x 3 accumulations x 2 transforms; baseline leg reproduces the frozen lags for 159 of 167 catchments.
- Synthetic leg: 60 drivers x 500 replicates x 6 scenarios x 2 noise levels = 360000 runs.
- Model leg: 21412 lag rows over 22 models and 167 catchments (see v4_model_lags_alt.csv).
- Guardrail 1 digest of executed results verified at the end of this notebook.

