# V2 pre-registration -- addendum 3: the observation-noise generator, and the noise roster

**Written before the corrected noise statistic was computed.** No V2 noise result has been
reported. The first noise pass was inspected, found not to implement the pre-registered AR(1)
process, and is discarded; nothing from it is reported as a result.

## 1. Defect 3 -- the noise was not AR(1) within a catchment

Addendum 2 section 3 defines `e_t` as an AR(1) process with `phi = 0.7`, one series per catchment
along time. The implementation generated a single AR(1) series of length `n_catch * n_time` and
multiplied the discharge matrix by it. R recycles that vector column-major, so day `j` receives
`n_catch` consecutive values and a catchment sees every `n_catch`-th value of the series. With 78
catchments the lag-1 autocorrelation within a catchment is **0.009** instead of **0.700**
(`0.7^78` is 8e-13; the residual 0.009 is sampling noise). The pass was therefore i.i.d.
multiplicative noise with a cross-catchment dependence, not the pre-registered process.

**Correction, fixed now.** One AR(1) series per catchment along the evaluation window:
`ar1_noise(n_catch, n_time, sd, phi, seed)` returns a matrix, each row generated with
`set.seed(seed + i)` and `arima.sim(list(ar = phi), n = n_time, sd = sd)`. A unit test on three
catchments gives lag-1 autocorrelation 0.716 and 0.699 against the target 0.700. The noise arm is
rerun; the control and sham arms do not use this generator and are unchanged.

## 2. Deviation -- the noise supplement ran on 78 catchments, not 60

Addendum 2 section 3 names "the same 60-catchment subset (20/20/20 by ascending gauge id) declared
in addendum 1". Addendum 1's 60-catchment subset belonged to the block-resampling realisation arm
that addendum 2 superseded. The metric evaluator in `VALID_20_metrics.R` runs on the 78-catchment
H1 composite roster, and the noise arm inherited it. The corrected run keeps the 78-catchment
roster: it is a superset of the declared subset, it is the roster the pass rule and the control
use, and it enlarges rather than shrinks the sample. This is a deviation from the letter of
addendum 2, recorded here rather than corrected post hoc.

## 3. What is not changed

- The pass rule in `v2_pre_registration.md` section 7.
- The truth models, the candidate pool, the composite, the metrics, and the seed.
- The status of the main arm as a positive control (addendum 2 section 1).
- The noise arm remains a labelled supplement, not part of the pass rule.

## 4. Reporting

The corrected noise arm is reported as the distribution of the recovered rank at each level. The
verdict states the level at which recovery degrades, if any, and does not describe the noise as
AR(1) unless the generator above produced it. The discarded first pass is not reported.
