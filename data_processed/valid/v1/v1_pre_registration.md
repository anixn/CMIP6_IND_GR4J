# V1 pre-registration -- instrument certification and calibration-objective robustness

**Task:** V1 (hess_revision_work_package.md section 2) | **Registered before any V1 number was computed.**

## 1. Question

Do GR4J and GR6J possess low-flow skill against observations in the out-of-sample
window 2001-2014, and does the H2 qualitative divergence pattern survive a
low-flow-weighted calibration objective?

## 2. Inputs (read-only, guardrail 1)

- `data_processed/gr6j/struct_metrics.csv` -- existing metric layer (metric_version v1), 192 catchments x 2 structures x 5 metrics.
- `data_processed/gr6j/series/<id>.rds` -- cached validation series (obs, GR4J sim, GR6J sim), observed forcings.
- `data_processed/hyd/params/<id>.rds`, `data_processed/gr6j/params/<id>.rds` -- calibrated parameters.
- `data_processed/hyd/model_inputs/<id>_obs.csv` -- observed P, PET, Q.
- `data_processed/gr6j/gr6j_calib_summary.csv`, `data_processed/hyd/hyd_calib_summary.csv` -- roster status.

## 3. Roster

192 catchments calibrated under both structures, 64/64/64 aridity terciles
(terciles from the observed aridity index PET/P, cut at the 1/3 and 2/3
quantiles, as fixed in GR6J_30_divergence.Rmd). Validation window 2001-01-01
to 2014-12-31. No catchment is added, dropped or re-tiered by V1.

## 4. Metric definitions (metric_version v1, unchanged)

Copied verbatim from GR6J_30_divergence.Rmd so that V1 is comparable with H2:

- `logNSE`: NSE on log10(Q + 0.01).
- `q95_bias`: 100 * (Q95_sim - Q95_obs) / Q95_obs, quantile type 7, paired days.
- `lf_volume_bias`: 100 * (sum_sim - sum_obs) / sum_obs over days with obs <= observed Q90.
- `dry_spell_bias`: 100 * (mean annual longest run below observed Q90, sim - obs) / obs.
- `mam7_bias`: 100 * (mean of annual minima of the 7-day rolling mean, sim - obs) / obs.

Minimum 3068 paired evaluation days, else NA (logged with a reason code).

## 5. Bootstrap

1000 resamples, catchment as the resampling unit, seed 20261118, one RNG
stream per table consumed in table order. Percentile 95 % interval.

## 6. Ephemeral-catchment degeneracy (declared in advance)

A catchment is called ephemeral for `dry_spell_bias` when the simulated series
never falls below the observed Q90, so the simulated mean annual longest spell
is 0 and the metric returns exactly -100 %. This is a metric-definition
artifact, not a skill finding, and will be reported as a count and a share by
structure x tercile.

## 7. Calibration-objective robustness -- design fixed now

**Subset rule (metric-independent, fixed before seeing any output):** within
each aridity tercile, catchments are ordered by ascending CAMELS-IND gauge id
and the first 20 are taken, giving 20/20/20 = 60 catchments.

**Alternative objective:** `J = 0.5 * (1 - KGE) + 0.5 * (1 - logNSE)`, with
KGE on Q in mm/day and logNSE on log10(Q + 0.01) (same epsilon as the metric
layer). Implemented as the maximised criterion `0.5*KGE + 0.5*logNSE`, which is
1 - J. Same optimizer (`Calibration_Michel`), same default calibration options,
same warm-up (365 days), same windows (calibrate 1982-2000, validate
2001-2014), same screening (< 3650 valid observed Q-days in calibration).

**Guardrail (the pre-registered decision).** H2's qualitative pattern must
survive the alternative objective on the same 60 catchments. Six conditions,
all evaluated on the paired subset:

1. `mam7_bias` median divergence is negative (GR6J below GR4J).
2. `q95_bias` median divergence is negative.
3. `lf_volume_bias` median divergence is positive.
4. `mam7_bias` dry tercile has the largest absolute median divergence of the three terciles.
5. `q95_bias` dry tercile has the largest absolute median divergence.
6. `lf_volume_bias` dry tercile has the largest absolute median divergence.

Conditions 1-3 and 4-6 are the sign pattern and the tercile ordering named in
section 2 step 4 of the work package. **PASS = all six conditions hold.**
Partial pass is reported condition by condition; it is not rounded up to a pass.

## 8. V1 verdict rule

- **Instrument skill:** a structure is reported as having low-flow skill in a
  tercile when its median validation logNSE > 0 there. The work package's
  failure example -- median validation logNSE <= 0 in the dry tercile -- is
  reported in plain language, and the consequence (conclusions conditioned on
  instrument skill) is stated, if it occurs.
- **Guardrail:** pass/fail per section 7, no post-hoc redefinition.
- **V1 overall:** reported as three independent statements (skill by tercile,
  guardrail, ephemeral degeneracy). No single composite "V1 passes" verdict is
  issued, because the three answer different questions.

## 9. What would falsify a favourable reading

- Median validation logNSE <= 0 in the dry tercile for either structure.
- Any of the six guardrail conditions failing.
- A large share of dry-tercile catchments whose `dry_spell_bias` is the
  -100 % degeneracy, which would mean the metric carries no information there.

## 10. Non-goals

No re-tuning of the base-case calibration, no change to the H2 numbers, no new
catchments, no use of CAMELS-IND-Proj. The base-case results stay bit-identical
(guardrail 1 digest check at the end of the run).
