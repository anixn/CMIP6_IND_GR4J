# V2 verdict -- perfect-model validation of the selection pipeline

**Date:** 2026-12-03 15:21:00 | task V2 (hess_revision_work_package.md section 3) | pre-registration `v2_pre_registration.md` (md5 `1e1aed569979da51e09a98a9cde812de`), addendum 1 (md5 `c2db1808d1a1ae8fac812e3b70381c3a`), addendum 2 (md5 `aafb9878a5cb2d774e245ef982291843`), addendum 3 (md5 `4cce73b4ef53b84157582362f401ce48`).

**Verdict: PASS on the pre-registered rule, with the power leg reported separately (power: strong).**

## 1. Positive control

Pseudo-observed discharge is the discharge simulated from the truth forcing with the frozen
parameters. The truth candidate is therefore perfect by construction, so the control certifies
**the construction** -- sign of the metrics, per-catchment ranking, aggregation, absence of
leakage -- and is not evidence that the pipeline can pick a truth it cannot reproduce.

| truth | structure | recovered rank | pair statistic |
|---|---|---:|---:|
| NorESM2-MM | GR4J | 1 | 1.000 |
| NorESM2-MM | GR6J | 1 | 1.000 |
| INM-CM4-8 | GR4J | 1 | 1.000 |
| INM-CM4-8 | GR6J | 1 | 1.000 |
| MIROC-ES2L | GR4J | 1 | 1.000 |
| MIROC-ES2L | GR6J | 1 | 1.000 |

All three truths are recovered at rank 1 in both structures, as they must be. The composite is built correctly.

## 2. Sham test (metrics permuted within catchment across candidates)

| truth | structure | sham recovered rank |
|---|---|---:|
| NorESM2-MM | GR4J | 3 |
| NorESM2-MM | GR6J | 21 |
| INM-CM4-8 | GR4J | 18 |
| INM-CM4-8 | GR6J | 19 |
| MIROC-ES2L | GR4J | 20 |
| MIROC-ES2L | GR6J | 16 |

The strong truth's sham rank is 3 of 22 against a chance rank of 11.5; the catchment bootstrap of the sham rank is 1-18 and covers the chance rank. The sham therefore collapses to chance; the pre-registered rule's sham leg is satisfied and there is no evidence that the recovery is mechanical.

## 3. Power supplement (observation noise, addenda 2 and 3)

Per-catchment multiplicative AR(1) noise (phi = 0.7) on the pseudo-observed discharge, 10 seeds per level, 78-catchment roster (addendum 3).
This is the only arm in which the truth is not perfect, so it is the only arm that measures power.

| truth | structure | noise sd | seeds | median rank | 5-95 % | P(rank 1) | P(top-5) |
|---|---|---:|---:|---:|---|---:|---:|
| INM-CM4-8 | GR4J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| INM-CM4-8 | GR4J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| INM-CM4-8 | GR4J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR4J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR4J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR4J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR4J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR4J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR4J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| INM-CM4-8 | GR6J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| INM-CM4-8 | GR6J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| INM-CM4-8 | GR6J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR6J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR6J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| MIROC-ES2L | GR6J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR6J | 0.05 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR6J | 0.10 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |
| NorESM2-MM | GR6J | 0.20 | 10 | 1.0 | 1-1 | 1.00 | 1.00 |

At 10 % noise the strong truth is recovered at rank 1 in 1.00 of seeds and inside the top 5 in 1.00; median rank 1.0. At 20 % noise the rank-1 share is 1.00 and the median rank is 1.0. Recovery does not degrade over the tested range, so the power statement is 'strong' at every level rather than a claim about how it falls with error.

## 4. Stratification by aridity tercile (control)

| truth | structure | tercile | catchments | recovered rank |
|---|---|---|---:|---:|
| NorESM2-MM | GR4J | dry | 8 | 1 |
| NorESM2-MM | GR4J | intermediate | 36 | 1 |
| NorESM2-MM | GR4J | wet | 34 | 1 |
| NorESM2-MM | GR6J | dry | 8 | 1 |
| NorESM2-MM | GR6J | intermediate | 36 | 1 |
| NorESM2-MM | GR6J | wet | 34 | 1 |
| INM-CM4-8 | GR4J | dry | 8 | 1 |
| INM-CM4-8 | GR4J | intermediate | 36 | 1 |
| INM-CM4-8 | GR4J | wet | 34 | 1 |
| INM-CM4-8 | GR6J | dry | 8 | 1 |
| INM-CM4-8 | GR6J | intermediate | 36 | 1 |
| INM-CM4-8 | GR6J | wet | 34 | 1 |
| MIROC-ES2L | GR4J | dry | 8 | 1 |
| MIROC-ES2L | GR4J | intermediate | 36 | 1 |
| MIROC-ES2L | GR4J | wet | 34 | 1 |
| MIROC-ES2L | GR6J | dry | 8 | 1 |
| MIROC-ES2L | GR6J | intermediate | 36 | 1 |
| MIROC-ES2L | GR6J | wet | 34 | 1 |

## 5. Consequence for the manuscript

Three statements, kept separate because they answer different questions:

1. **Construction is certified.** The composite recovers a perfect candidate at rank 1 for all 3 truths x 2 structures, and the sham collapses to chance. There is no sign error, no aggregation error and no leakage in the selection logic.
2. **Power against the tested noise model is strong.** With 10 % per-catchment AR(1) noise the strong truth is first in 1.00 of seeds; at 20 % it is first in 1.00. This is a bounded statement: it covers AR(1) noise (phi = 0.7) on the 78-catchment roster, not arbitrary observational error.
3. **The main arm is a control, not a result.** Reporting rank 1 from the noise-free arm as evidence of recovery would be circular, and the manuscript must not do it.

## 6. Reproduction

- Self-test: the seasonal EQM reproduces `qm_corrected` with max absolute difference 0 over 223,524 cells.
- Series: `VALID_20_compute.R series` -- 3 truths x 22 candidates x 78 catchments x 2 structures = 10,296 simulations, 8.5 min on 4 workers, cached per (truth, candidate).
- Metrics: `VALID_20_metrics.R` -- control 51480 rows; noise 180 rows over 3 levels x 10 seeds x 3 truths x 2 structures.
- Noise: per-catchment AR(1) (phi = 0.7) on the 78-catchment roster; `v2_pre_registration_addendum_3.md` records the generator defect and the 60-vs-78 deviation.
- Guardrail 1 digest of executed results verified at the end of this notebook.

