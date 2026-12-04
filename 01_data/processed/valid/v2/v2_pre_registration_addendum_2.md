# V2 pre-registration -- addendum 2: pseudo-observed discharge, and the seasonal EQM

**Written before any V2 recovery statistic was reported.** Supersedes the *implementation* of
addendum 1 (not its intent). No V2 statistic has been published; the first pass was discarded on
inspection and nothing from it is reported as a result.

## 1. Defect 1 -- the pseudo-observation had no discharge

`v2_pre_registration.md` section 3 defines the pseudo-observation as the truth model's corrected
**forcing** series, then asks for the v1 metric suite. It never says what discharge the metrics are
computed against. The first implementation used the **real observed discharge**, which is not a
pseudo-observation at all: it asks whether a climate model's forcing reproduces real streamflow,
which is exactly the question LOWFLOW_00 already answers and V1 already tested. It cannot recover a
synthetic truth, and it duly returned the truth at rank 22 of 22 for all three truth models.

**Correction, fixed now.** The pseudo-observed discharge is the discharge simulated from the truth
forcing with the frozen parameters:

- GR4J arm: Q* = RunModel_GR4J(F_T, theta_GR4J), 1981-2014, 365-day warm-up.
- GR6J arm: Q* = RunModel_GR6J(F_T, theta_GR6J), same windows.

Metrics are computed on 2001-2014 against Q*.

**Consequence, stated in advance.** Under this definition the truth candidate reproduces Q*
exactly (identical forcing, identical parameters), so its metrics are perfect and its rank is 1 by
construction. **The main arm is therefore a positive control on the construction** -- it certifies
that the composite has the right sign, aggregates correctly, and contains no leakage. It is *not*
evidence of power, and the verdict must say so rather than presenting rank 1 as a recovery result.

## 2. Defect 2 -- the EQM was not the pipeline's EQM

The first implementation used a single annual quantile map. `QED_20_qm_fit_apply.Rmd` fits
**per season** (DJF/MAM/JJA/SON), requires >= 300 valid days per bin, falls back to an annual fit
when a bin is short, restricts the reference to the overlap window, applies `pr` with constant tail
clamping and temperature with linear tail extrapolation. The pre-registration's phrase "the
pre-registered historical convention" means that machinery, so this is a bug, not a design choice.

**Correction, fixed now.** `seasonal_eqm()` reproduces `QED_20` step for step, and a self-test
re-runs it with source = a model's raw aggregate and reference = the observed forcing, and requires
it to reproduce `qm_corrected/<model>/<tier>/<id>_<var>.csv` to 1e-6 before any V2 number is
computed.

## 3. The power supplement (labelled, and the reason the main arm is not enough)

Because the control is trivially satisfied, the pre-registered pass rule's rank leg carries no
information on its own. A power test needs a pseudo-observation the truth cannot reproduce exactly.
The supplement adds observation error to Q* and re-asks the recovery question:

- Q*_t = Q_T,t * (1 + e_t), with e_t an AR(1) process, phi = 0.7, marginal sd in {0.05, 0.10, 0.20}.
- 10 seeds per level, `set.seed(valid_seed + 1000 * level_index + seed)`.
- Negative values clipped to 0; the number clipped is reported, never hidden.
- Candidates are unchanged: same forcing, same frozen parameters, same 60-catchment subset
  (20/20/20 by ascending gauge id) declared in addendum 1.
- Reported as the distribution of the recovered rank of the truth at each noise level.

This is labelled a **supplement**, exactly as the V3 underpowered-test supplement was. The
pre-registered pass rule is applied to the control and reported as such; the power statement comes
from the supplement, and the verdict must name which is which.

## 4. Addendum 1 is superseded, not deleted

Addendum 1 defined a realisation by block-resampling the truth series and driving *every*
candidate, including the truth, from the resampled series. Under the corrected definition of the
pseudo-observation that is degenerate: the truth candidate is driven by exactly the forcing that
generated Q*, so it is perfect in every realisation. The block-resampling generator is therefore
replaced by the observation-error generator in section 3, and addendum 1 is retained unedited as
the record of what was originally specified.

## 5. Non-goals (unchanged)

No recalibration, no new catchments or models, no change to H1/H2/H4 executed results, no use of
CAMELS-IND-Proj. The 22-model pool and the 78-catchment roster are fixed.
