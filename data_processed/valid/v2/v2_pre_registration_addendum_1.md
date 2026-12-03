# V2 pre-registration -- addendum 1: definition of a realisation

**Registered before any V2 recovery statistic was computed.** Extends
`v2_pre_registration.md` section 6, which required 20 realisations per truth without defining
what varies between them. This addendum fixes the generator so the choice cannot drift after
results are seen.

## 1. What a realisation is

A realisation is a synthetic replicate of the pseudo-observation built from the *same* truth
model, so that the truth's identity is fixed and only its sampling variability changes.

Generator, fixed now:

- Take the truth model's EQM-corrected historical series (pr, tasmax, tasmin), 1981-2014.
- Resample it by **contiguous 3-year blocks with replacement** until the original length is
  restored (12 blocks of 3 years = 36 years, truncated to 34), using
  `set.seed(valid_seed + r)` for realisation r = 1..20.
- The resampled series becomes the pseudo-observation for that realisation.
- For every candidate C, including C = T, EQM is refitted with reference = the resampled
  pseudo-observation and applied to C's raw aggregate. **C = T is therefore not forced to be
  perfect in a realisation** -- it sees the resampled truth, exactly as the other candidates do,
  which is what makes the realisation informative about rank recovery rather than degenerate.

Three-year blocks preserve multi-year wet/dry structure (the thing a low-flow ranking depends
on) while perturbing the sequence; single-year resampling would destroy drought persistence and
overstate the variation.

## 2. What a realisation is not

- Not a perturbation of the calibrated parameters (never recalibrated).
- Not a change of roster, model pool, metrics, or composite construction.
- Not part of the pass rule. The pass/fail verdict is decided on the full-roster point estimate
  in `v2_pre_registration.md` section 7. The realisation arm is a stability check and is reported
  as the distribution of the recovered rank, never substituted for the point estimate.

## 3. Compute scoping (unchanged)

3 truths x 20 realisations x 60 catchments (20/20/20 by ascending gauge id) x 22 candidates x
2 structures = 158,400 simulations. Declared in advance; if the arm cannot complete, the
partial count is reported and the verdict says so.
