# V3 pre-registration -- differential split-sample, epoch robustness, drought events

**Task:** V3 (hess_revision_work_package.md section 4) | **Registered before any V3 arm was computed.**

The only prior computation was a single-catchment API check (catchment 03005) confirming that
`Calibration_Michel` accepts a masked observation series; no divergence or guardrail quantity
was inspected.

## 1. Question

Do the calibration and the H2 divergence reproduce under (a) calibration restricted to a
different climate condition, (b) a different calibration or validation window, and (c) the
drought episodes that motivate the study?

## 2. Floating definition: "differential split-sample" (Klemes 1986)

Per catchment, over the calibration era 1982-2000:

- Annual runoff value for a calendar year = mean observed Q (mm/day) over that year.
- A year enters the series only with >= 300 valid observed Q days; otherwise it is
  dropped for that catchment and counted in the log.
- Median annual runoff computed over the years that enter.
- **Dry years** = annual value strictly below the median. **Wet years** = value at or
  above the median (ties go to wet, so the two sets are exhaustive).

Calibration is performed on the masked series: observations outside the selected years are
set to NA, so the model runs continuously but the KGE objective is evaluated only on the
selected years. Validation is the complementary year set.

## 3. Arms (all with the KGE objective, Michel, 365-day warm-up, identical inputs)

| arm | calibration days | validation days |
|---|---|---|
| base | 1982-01-01 .. 2000-12-31 (all years) | 2001-01-01 .. 2014-12-31 |
| DSP_dry_cal | dry years of 1982-2000 | wet years of 1982-2000 |
| DSP_wet_cal | wet years of 1982-2000 | dry years of 1982-2000 |
| W_short | 1989-01-01 .. 2000-12-31 | 2001-01-01 .. 2014-12-31 |
| W_early | 1982-01-01 .. 1995-12-31 | 1996-01-01 .. 2014-12-31 |

Base is not recomputed: it is the executed `struct_metrics.csv` (metric_version v1), which
V1 already reproduced to 5e-06.

**Screening rule.** The standard 3,650-valid-day rule is kept for base, W_short and W_early.
The DSP arms necessarily have about half the window masked, so they use a 1,825-day
(5-year) minimum; a catchment below it is skipped and logged with a reason code. This is a
declared deviation from identical treatment, forced by the design of the test.

## 4. Metrics

The metric_version v1 suite (logNSE, q95_bias, lf_volume_bias, dry_spell_bias, mam7_bias) is
computed on each arm's validation day set, with the same formulas, the same 3,068-day
minimum (fewer days -> NA, logged) and the same quantile types as GR6J_30.

Divergence is always GR6J - GR4J on the paired catchment set of that arm.

## 5. Bootstrap

1,000 resamples, catchment as the unit, seed 20261118, one RNG stream per table consumed in
table order. Percentile 95 % intervals. Reported for validation KGE and for the logNSE
medians per arm x tercile.

## 6. Guardrail (pre-registered decision)

H2's **sign and tercile ordering must not flip under any calibration arm or window.**

For each of the four alternative arms, and for each of mam7_bias, q95_bias, lf_volume_bias:

1. the sign of the dry-tercile median divergence matches the base case
   (mam7 negative, q95 negative, lf_volume positive);
2. the dry tercile has the largest absolute median divergence of the three terciles.

Twelve conditions per arm check, six per arm (3 metrics x 2 properties). An arm passes when
all six hold. The guardrail passes when **all four arms pass**. Partial passes are reported
condition by condition and are never rounded up.

Note recorded in advance: V1 already showed that the dry-tercile mam7 divergence changes sign
under a low-flow-weighted calibration objective (composite J). V3 tests a different axis --
climate condition and window -- and does not repeat the composite arms. A sign flip here would
mean the divergence depends on which years calibrate the model, not only on the objective.

## 7. Drought episodes and event metrics

- SPI-12 from observed precipitation, gamma-MLE / normal-quantile, exactly the PROP_00
  convention and constants (>= 80 % valid days per month, >= 144 valid months).
- A **national drought month** is a month in 2001-01 .. 2014-12 in which **>= 30 % of the 192
  catchments** have SPI-12 <= -1.5.
- Episodes are maximal runs of national drought months separated by gaps of at most 1 month;
  episodes shorter than 2 months are dropped and logged. The rule is derived
  programmatically; 2002 and 2009 are expected but are not assumed.
- A catchment is **in drought during an episode** when its own SPI-12 <= -1.5 in at least one
  episode month.

Event metrics are window variants of the standard ones, with thresholds fixed on the full
2001-2014 observed window so that event and non-event days are comparable:

- `mam7_window_bias`: 100 x (min of 7-day rolling mean of Qsim - min of 7-day rolling mean of
  Qobs) / min of 7-day rolling mean of Qobs, computed inside the window.
- `spell_ratio_window`: (longest run of Qsim below the full-window observed Q90) / (longest
  run of Qobs below that same Q90), inside the window. NA when the observed run is 0, logged.

Non-event comparison: for each catchment, all validation days that fall in no national
drought month, same two metrics.

## 8. Acceptance and verdict rules

- Per-arm tables with bootstrap CIs for validation KGE and logNSE, both structures.
- Per-arm divergence table with n, median and tercile ordering.
- Guardrail verdict per arm and overall, condition by condition.
- Event table with n per event (catchments in drought), and event vs non-event medians for
  both structures.
- Any arm or event that cannot be computed is logged with a reason code, never silently
  dropped.

## 9. Non-goals

No change to the base calibration or to H2's executed numbers; no new catchments; no composite
objective rerun (that was V1); no reuse of CAMELS-IND-Proj.
