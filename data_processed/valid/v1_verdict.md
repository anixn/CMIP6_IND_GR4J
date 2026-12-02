# V1 verdict -- instrument certification: low-flow skill of GR4J and GR6J

**Date:** 2026-12-02 15:42:56 | metric_version v1 | task V1 (hess_revision_work_package.md section 2)
**Roster:** 192 catchments calibrated under both structures, 64/64/64 aridity terciles; validation window 2001-01-01 to 2014-12-31. Pre-registration: `v1_pre_registration.md` (md5 `4ec98e70bd85966a8ab185338f75c22a`).

**Verdict: three separate statements (skill, metric degeneracy, objective robustness).**
V1 answers three different questions and is not collapsed into one word.

## 1. Low-flow skill by structure and tercile (bootstrap CIs)

| structure | tercile | n | median logNSE | 95 % CI | median mam7_bias (pp) | median lf_volume_bias (pp) | median q95_bias (pp) |
|---|---|---:|---:|---|---:|---:|---:|
| GR4J | dry | 53 | -0.130 | [-0.286, 0.296] | 1254.9 | 2147.2 | 1153.9 |
| GR4J | intermediate | 59 | 0.539 | [0.290, 0.681] | 238.9 | 791.8 | 143.6 |
| GR4J | wet | 60 | 0.426 | [0.272, 0.565] | 300.2 | 331.2 | 169.0 |
| GR6J | dry | 53 | 0.098 | [-0.266, 0.232] | 805.4 | 1873.1 | -100.0 |
| GR6J | intermediate | 59 | 0.474 | [0.220, 0.601] | 100.8 | 551.7 | 69.8 |
| GR6J | wet | 60 | 0.399 | [0.333, 0.532] | 136.5 | 271.2 | 113.8 |

Bootstrap: 1000 catchment resamples, percentile 95 % interval, seed 20261118, one RNG stream per table.

**Instrument skill is not established in the dry tercile by the work package's own criterion.** Median validation logNSE <= 0 for GR4J (median -0.130). The dry-tercile logNSE interval includes zero for GR4J and GR6J, so dry-tercile skill is not distinguishable from no skill at n = 53. The 95 % interval is wide because dry-catchment logNSE is two-sided: about half the catchments have positive skill (0.49 / 0.53, GR4J/GR6J).

The percentage-bias metrics are large in every tercile and explosive in the dry tercile. That is the arithmetic of relative bias on near-zero denominators, not evidence of a diverging instrument; it is why the paper ranks on logNSE-type skill and reports bias metrics as diagnostics.

Note the GR6J q95_bias floor: the dry-tercile median is -100.0 pp, i.e. simulated Q95 collapses to zero in the median dry catchment, and 3 of the 7 defined dry catchments sit at the -100 % floor. Part of the H2 dry-tercile 'divergence' is therefore a floor effect, not a proportional difference.

## 2. Ephemeral-catchment degeneracy (metric-definition artifact)

In the dry tercile, dry_spell_bias is defined for 8 of 64 catchments (GR4J) and 8 of 64 (GR6J); of those defined, 62.5 % and 50.0 % are the -100 % degeneracy, and 56 (GR4J) / 56 (GR6J) catchments have no defined value because the observed mean annual spell is zero. q95_bias is undefined for 57 (GR4J) / 57 (GR6J) of the 64 dry catchments because the observed Q95 is zero.

dry_spell_bias therefore carries information in only a minority of dry catchments; no dry-tercile claim may rest on it alone.

## 3. Calibration-objective robustness (pre-registered guardrail)

Alternative objective: J = 0.5*(1-KGE) + 0.5*(1-logNSE), Michel local search, identical windows, warm-up and screening. Pre-registered subset: 20/20/20 = 60 catchments by ascending gauge id within tercile, fixed before any output was seen.

**Test A -- pre-registered (60 catchments).**

| # | condition | n (dry/int/wet) | dry | intermediate | wet | pass |
|---|---|---|---:|---:|---:|---|
| 1 | mam7 divergence negative | 10/15/18 | 359.4 | -92.1 | -62.2 | NO |
| 2 | q95 divergence negative | 1/9/12 | -111.2 | -111.9 | -48.7 | yes |
| 3 | lf_volume divergence positive | 2/12/13 | 2402.3 | 0.3 | 22.7 | yes |
| 4 | mam7 dry |div| largest | 10/15/18 | 359.4 | -92.1 | -62.2 | yes |
| 5 | q95 dry |div| largest | 1/9/12 | -111.2 | -111.9 | -48.7 | NO |
| 6 | lf_volume dry |div| largest | 2/12/13 | 2402.3 | 0.3 | 22.7 | yes |

Test A: 4 of 6 conditions pass. **FAIL**

For reference, the same six conditions evaluated on the base case (KGE objective) over the same 60 catchments:

| # | condition | n (dry/int/wet) | dry | intermediate | wet | pass |
|---|---|---|---:|---:|---:|---|
| 1 | mam7 divergence negative | 10/15/18 | -8.6 | 114.6 | -60.5 | NO |
| 2 | q95 divergence negative | 1/9/12 | -1253.9 | 147.5 | -135.9 | NO |
| 3 | lf_volume divergence positive | 2/12/13 | 1919.4 | 297.1 | 60.1 | yes |
| 4 | mam7 dry |div| largest | 10/15/18 | -8.6 | 114.6 | -60.5 | NO |
| 5 | q95 dry |div| largest | 1/9/12 | -1253.9 | 147.5 | -135.9 | yes |
| 6 | lf_volume dry |div| largest | 2/12/13 | 1919.4 | 297.1 | 60.1 | yes |
Base case on the subset: 3 of 6 conditions pass. The base case itself does not satisfy the pattern on this subset, which is why Test A cannot discriminate.

And the base case at full roster, which is what Test B must be compared with:

| # | condition | n (dry/int/wet) | dry | intermediate | wet | pass |
|---|---|---|---:|---:|---:|---|
| 1 | mam7 divergence negative | 29/47/51 | -449.5 | -29.8 | -47.0 | yes |
| 2 | q95 divergence negative | 7/31/32 | -111.2 | 12.6 | -11.9 | NO |
| 3 | lf_volume divergence positive | 8/36/34 | 157.9 | 31.6 | 51.7 | yes |
| 4 | mam7 dry |div| largest | 29/47/51 | -449.5 | -29.8 | -47.0 | yes |
| 5 | q95 dry |div| largest | 7/31/32 | -111.2 | 12.6 | -11.9 | yes |
| 6 | lf_volume dry |div| largest | 8/36/34 | 157.9 | 31.6 | 51.7 | yes |
Base case at 192 catchments: 5 of 6 conditions pass. Condition(s) not satisfied: 2 (q95 divergence negative). The pre-registered pattern is therefore not exactly a property of the base case either, which is what limits how far Test B can attribute a change to the objective.

**Test B -- supplement, full 192-catchment roster (same conditions, same estimator; added 2026-12-02 because Test A leaves n = 1-2 in the decisive dry cells).**

| # | condition | n (dry/int/wet) | dry | intermediate | wet | pass |
|---|---|---|---:|---:|---:|---|
| 1 | mam7 divergence negative | 29/47/51 | 59.1 | -36.8 | -40.2 | NO |
| 2 | q95 divergence negative | 7/31/32 | -111.2 | -11.8 | -13.3 | yes |
| 3 | lf_volume divergence positive | 8/36/34 | 101.0 | 37.4 | 6.7 | yes |
| 4 | mam7 dry |div| largest | 29/47/51 | 59.1 | -36.8 | -40.2 | yes |
| 5 | q95 dry |div| largest | 7/31/32 | -111.2 | -11.8 | -13.3 | yes |
| 6 | lf_volume dry |div| largest | 8/36/34 | 101.0 | 37.4 | 6.7 | yes |

Test B: 5 of 6 conditions pass. **FAIL**

**Guardrail reading.** Both scales fail. At full roster the base case satisfies 5 of 6 conditions and the composite objective 5 of 6, but not the same ones: the base case fails 2 (q95 divergence negative), the composite objective fails 1 (mam7 divergence negative). The material change is the dry-tercile mam7 divergence, which moves from -449.5 pp at base to 59.1 pp under the composite objective (n = 29). The tercile ordering (conditions 4-6) is unaffected at both scales. Because the six-condition pattern is not exactly satisfied by the base case either, the pre-registered guardrail cannot cleanly attribute the change to the objective; what it does establish is that the dry-tercile 7-day-minimum divergence is sensitive to the calibration objective. The manuscript must therefore present that divergence with its n and with this sensitivity named, and must not describe it as a fixed property of the structures.

Compute: Test A 60 catchments x 2 structures, 0 failures; Test B 192 catchments x 2 structures, 0 failures (logged to `data_processed/logs/VALID_10_exclusions.csv`).

## 4. Consequences for the manuscript (per the acceptance criteria)

1. The Discussion must state that low-flow conclusions are conditioned on instrument skill, which is weak and two-sided in the dry tercile: the median logNSE interval includes zero for both structures, and roughly half of dry catchments have no positive logNSE skill.
2. No dry-tercile claim may lean on dry_spell_bias or q95_bias alone: the first is undefined in 56 of 64 dry catchments, the second is undefined in 57 of 64 and floored at -100 % in the rest for GR6J.
3. The H2 dry-tercile divergence must be presented with its n (7-29 catchments, depending on metric), with the q95 floor effect named, and with the calibration-objective sensitivity of the 7-day-minimum divergence stated (its sign reverses under the composite objective at n = 29); it is not a clean structural signal.
4. The paper must not describe GR4J or GR6J as a validated low-flow instrument in dry catchments. It may describe the H2 divergence as a divergence between two structures with comparable, limited dry-tercile skill.

## 5. Reproduction

- Recomputed metric rows: 1920; maximum absolute deviation from executed `struct_metrics.csv`: 5e-06 (tolerance 1e-4).
- Bootstrap: 1000 resamples, unit = catchment, seed = 20261118.
- Guardrail 1 digest of executed results verified at the end of this notebook; pre-registration hash re-checked.

