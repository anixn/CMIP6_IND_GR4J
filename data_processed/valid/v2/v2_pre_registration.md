# V2 pre-registration -- perfect-model validation of the selection pipeline

**Task:** V2 (hess_revision_work_package.md section 3) | **Registered before any V2 recovery statistic was computed.**

## 1. Question

Does the two-stage pipeline recover a known-truth model when the truth is synthetic? V1 certified the
instrument where the ranking lives; V2 tests the *selection logic* itself, which does not depend on
real-world instrument skill.

## 2. Truth models (fixed by the published low-flow ranks)

Chosen from `data_processed/lowflow/model_ranking_lowflow.csv` before any V2 number exists:

| role | model | published low-flow rank |
|---|---|---|
| strong | NorESM2-MM | 1 |
| median | INM-CM4-8 | 12 |
| weak | MIROC-ES2L | 22 |

## 3. Pseudo-observation design

For truth model T:

1. Pseudo-observations = T's EQM-corrected historical series (`qm_corrected/<T>/<tier>/<id>_<var>.csv`)
   for pr, tasmax, tasmin, 1981-2014.
2. For every candidate C (all 22 models, including T itself):
   - C = T: the pseudo-forcing is T's corrected series unchanged.
   - C != T: refit EQM with source = C's raw historical aggregate
     (`data_processed/agg_<var>_<C>.csv`) and reference = T's corrected series, then apply to C's raw
     series. Extrapolation policy "constant" (clamped), the pre-registered historical convention; the
     SSP per-tail linear variant is not used here.
3. PET from the corrected tasmax/tasmin by the Oudin method with the catchment latitude, identical to
   the observed-input pipeline.
4. Drive the existing calibrated GR4J and GR6J parameters (same parameters as the base case, never
   recalibrated) over 1981-2014 with a 365-day warm-up, and compute the metric_version v1 suite on
   2001-2014.

## 4. Ranking and recovery metrics

- Composite rank exactly as H1/LOWFLOW_10: per catchment, models ranked on each of the four kept
  metrics (logNSE, lf_volume_bias, dry_spell_bias, mam7_bias), rank sums aggregated across
  catchments; lower is better.
- Roster: the 78 catchments where all four kept metrics are defined (the H1 composite roster).
- Recovery metrics per truth model:
  1. rank of T in the composite (1 = best of 22);
  2. top-14 membership (the published shortlist size);
  3. pair statistic: fraction of (T, C) pairs where T's composite is better (AUC-style);
  4. chance baselines: rank 11.5 expected, top-14 share 14/22 = 0.636, pair statistic 0.5.
- Uncertainty: 1,000-resample catchment bootstrap (seed 20261118), recomputing the composite rank in
  each resample.
- Stratification: report the composite restricted to each aridity tercile as well as pooled.

## 5. Sham test (must collapse)

Replace the four kept metrics by their values permuted **within catchment across models** (seed
20261118), recompute the composite, and recompute the three recovery metrics. Recovery must collapse
to the chance baselines; if it does not, the pipeline's apparent recovery is mechanical and the
verdict says so.

## 6. Compute scoping (declared now, not after seeing results)

- Main recovery: 3 truths x 22 candidates x 78 catchments x 2 structures, one realisation per truth.
- The work package asks for >= 20 pseudo-observation realisations per truth. Each realisation requires
  a full EQM refit and simulation pass, so the realisations are run on a fixed 60-catchment subset
  (20/20/20 by ascending gauge id) rather than the full roster, and reported as a stability check
  alongside the full-roster point estimate. This is a declared reduction forced by cost, recorded here
  before computing, and any verdict must state it.

## 7. Pass rule (pre-registered)

- **PASS** when, for the strong truth model, the catchment-bootstrap 95 % interval of the recovered
  rank excludes the chance rank 11.5, the pair statistic is above 0.5 with an interval excluding 0.5,
  and the sham test collapses to chance (interval covering the null).
- **PARTIAL** when recovery is demonstrated but the sham does not fully collapse, or vice versa.
- **FAIL** when the strong truth's interval covers chance, in which case the pipeline has no
  demonstrated rank-recovery power and the paper's claims are weakened accordingly. This outcome is
  allowed and must not be spun.

## 8. Non-goals

No recalibration, no new catchments or models, no changes to H1/H2/H4 executed results, no use of
CAMELS-IND-Proj. The 22-model pool and the 78-catchment roster are fixed.
