# V3 verdict -- differential split-sample, epoch robustness, drought events

**Date:** 2026-12-02 19:36:42 | metric_version v1 | task V3 (hess_revision_work_package.md section 4)
**Roster:** 192 catchments, both structures; pre-registration `v3_pre_registration.md` (md5 `cbfd667ec8ed1fcf06ac2f5a79245044`).

## 1. Skill per arm

| arm | structure | n | median validation KGE | 95 % CI |
|---|---|---:|---:|---|
| DSP_dry_cal | GR4J | 180 | 0.656 | [0.588, 0.684] |
| DSP_dry_cal | GR6J | 180 | 0.639 | [0.578, 0.682] |
| DSP_wet_cal | GR4J | 181 | 0.490 | [0.398, 0.543] |
| DSP_wet_cal | GR6J | 181 | 0.480 | [0.437, 0.559] |
| W_early | GR4J | 153 | 0.602 | [0.531, 0.658] |
| W_early | GR6J | 153 | 0.586 | [0.539, 0.658] |
| W_short | GR4J | 184 | 0.545 | [0.495, 0.590] |
| W_short | GR6J | 184 | 0.535 | [0.476, 0.585] |

KGE moves from a median of 0.656 (DSP_dry_cal, GR4J) to 0.490 (DSP_wet_cal, GR4J) across arms; the differential split-sample is the demanding case because the calibration years are deliberately unrepresentative of the validation years.

## 2. H2 guardrail across arms (pre-registered: sign and ordering must not flip)

Base case at 192 catchments, for reference:

| # | condition | n (dry/int/wet) | dry | intermediate | wet | pass |
|---|---|---|---:|---:|---:|---|
| 1 | mam7 divergence negative | 29/47/51 | -449.5 | -29.8 | -47.0 | yes |
| 2 | q95 divergence negative | 7/31/32 | -111.2 | 12.6 | -11.9 | NO |
| 3 | lf_volume divergence positive | 8/36/34 | 157.9 | 31.6 | 51.7 | yes |
| 4 | mam7 dry |div| largest | 29/47/51 | -449.5 | -29.8 | -47.0 | yes |
| 5 | q95 dry |div| largest | 7/31/32 | -111.2 | 12.6 | -11.9 | yes |
| 6 | lf_volume dry |div| largest | 8/36/34 | 157.9 | 31.6 | 51.7 | yes |

| arm | conditions passed | n (dry/int/wet) | dry mam7 (pp) | dry q95 (pp) | dry lf_volume (pp) | failed conditions |
|---|---:|---|---:|---:|---:|---|
| DSP_dry_cal | 1 of 6 | 32/39/42 | 12.9 | -51.2 | -13.3 | 1 (mam7_bias: dry 12.9); 2 (q95_bias: dry -51.2); 3 (lf_volume_bias: dry -13.3); 4 (mam7_bias: dry 12.9); 6 (lf_volume_bias: dry -13.3) |
| DSP_wet_cal | 3 of 6 | 29/38/41 | -330.5 | -292.3 | -161.3 | 1 (mam7_bias: dry -330.5); 2 (q95_bias: dry -292.3); 3 (lf_volume_bias: dry -161.3) |
| W_short | 4 of 6 | 28/46/51 | -312.8 | -133.6 | -155.4 | 2 (q95_bias: dry -133.6); 3 (lf_volume_bias: dry -155.4) |
| W_early | 5 of 6 | 29/39/47 | -360.9 | -124.6 | -95.8 | 3 (lf_volume_bias: dry -95.8) |

**Guardrail verdict: FAIL.** At least one arm reverses the sign or the dry-tercile ordering of the H2 divergence, so the divergence is not stable across calibration condition or window.

Which conditions fail where: mam7 in DSP_dry_cal, DSP_wet_cal; q95 in DSP_dry_cal, DSP_wet_cal, W_short; lf_volume in DSP_dry_cal, DSP_wet_cal, W_short, W_early.

The lf_volume sign reverses in 4 of the 4 arms. W_short validates on exactly the base validation window (2001-2014) and differs from base only in the calibration window (1989-2000 instead of 1982-2000), so for that arm the reversal cannot be a validation-period artefact: it is caused by how many years calibrate the model. That is the strongest form of the negative result and must be stated as such.

## 3. Drought episodes and event skill

| episode | start | end | months | catchments in drought | catchments with a defined metric |
|---|---|---|---:|---:|---:|
| E1 | 2002-07-01 | 2002-08-01 | 2 | 76 | 65 |
| E2 | 2002-11-01 | 2003-06-01 | 8 | 95 | 36 |

Episode detection is strict by design: the pre-registered rule requires >= 30 % of the 192 catchments below SPI-12 -1.5. Under it only the 2002-2003 episodes qualify; 2009 peaks at 15 % of catchments and does not enter. The rule is not relaxed after the fact, but the 2009 shortfall is disclosed so a reader can see what the threshold excludes.

| episode | structure | n | median mam7 window bias (pp) | 95 % CI | median spell ratio | 95 % CI |
|---|---|---:|---:|---|---:|---|
| E1 | GR4J | 65 | 4.7 | [-20.4, 39.2] | 4.250 | [0.000, 16.000] |
| E1 | GR6J | 65 | -28.2 | [-57.0, -5.5] | 2.286 | [0.000, 32.000] |
| E2 | GR4J | 36 | 216.3 | [55.8, 680.1] | 0.000 | [0.000, 1.156] |
| E2 | GR6J | 36 | 2.8 | [-65.3, 303.0] | 0.000 | [0.000, 1.862] |

| period | structure | n | median mam7 window bias (pp) | median spell ratio |
|---|---|---:|---:|---:|
| non-event days | GR4J | 48 | 404.1 | 0.000 |
| non-event days | GR6J | 48 | 32.7 | 0.890 |

The event statistics keep 65 / 65 / 36 / 36 catchments per episode out of the 76 / 95 in drought: the window % bias is undefined where the observed window minimum is zero, which is common in dry catchments. The non-event arm keeps 48 of 192 for the same reason. Both arms are therefore selected toward catchments with perennial flow, and the event/non-event contrast must be read as a comparison within that subset, not across the roster.

Event metrics use thresholds fixed on the full 2001-2014 window, so event and non-event days are comparable; the window variants are not the annual metrics of section 5 and are labelled as such.

## 4. Reproduction

- Arm metrics: 6990 rows over 188 catchments; arm failures 69 (logged to `data_processed/logs/VALID_30_exclusions.csv`).
- Bootstrap: 1000 resamples, unit = catchment, seed = 20261118.
- Year classification: mean dry years 8.0, mean wet years 8.8, mean invalid years 2.3 per catchment.
- Guardrail 1 digest of executed results verified at the end of this notebook; pre-registration hash re-checked.

