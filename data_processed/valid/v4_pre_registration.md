# V4 pre-registration -- SPI/SRI robustness and lag-estimator power

**Task:** V4 (hess_revision_work_package.md section 5) | **Registered before any V4 statistic was computed.**

## 1. Question

H3 currently rests on all 22 models reproducing an observed 0-1 month SPI-12 -> SRI-12 lag. If the
estimator cannot resolve lags of one month or more at 12-month accumulation, that "universal
reproduction" is vacuous. V4 bounds what the estimator could ever have detected and tests whether
the frozen-lag distribution survives alternative index definitions.

## 2. Index construction (identical on both sides, per the existing rule)

- Monthly totals: >= 80 % valid days per calendar month, else the month is NA (PROP_00 rule).
- Accumulation: 12-month rolling sum by default; 6 and 24 months in the sensitivity. NA unless all
  months in the window are valid.
- Standardisation, gamma-MLE branch: gamma fit by maximum likelihood to the accumulated series,
  transformed by the normal quantile (PROP_00 convention).
- Standardisation, empirical branch: ranks transformed by qnorm((rank - 0.5) / n), with ties
  broken by average rank. Applied identically to SPI and SRI.
- Lag estimator: argmax of the cross-correlation between SPI and SPI lagged SRI over lags 0-12
  months, minimum 60 overlapping months, ties resolved to the smallest lag (PROP_00 rule).

## 3. Step 1 -- lag uncertainty (block bootstrap)

- Moving-block bootstrap of the paired (SPI, SRI) monthly series, block length 24 months,
  1000 replicates, seed 20261118, per catchment, baseline definition (SPI-12, gamma).
- Report per catchment: point lag, bootstrap 2.5 / 50 / 97.5 percentiles, the share of replicates
  equal to the point estimate, and the width of the 95 % interval.
- A lag is called **distinguishable from k** when k lies outside the 2.5-97.5 percentile interval.
  Report counts for k = 0 and k = 1.

## 4. Step 2 -- synthetic power (the part that bounds H3)

Generator, fixed now:

- Base series: the observed SPI-12 series of a catchment, used as the driver (real autocorrelation,
  no invented climate).
- True lag L: SRI_t = (1/(L+1)) * sum_{j=0..L} SPI_{t-j}, for L = 0, 1, 2, 3.
- Low-pass variant (storage-style): SRI_t = (1 - a) * SRI_{t-1} + a * SPI_t, with a = 0.5
  (effective memory ~2 months) and a = 0.25 (effective memory ~4 months), as a second family of
  smoothing that a moving average does not represent.
- Noise: AR(1) with phi = 0.5 added to SRI, with standard deviation 0.5 and 1.0 times the standard
  deviation of the filtered signal, so the power analysis spans optimistic and realistic conditions.
- Replicates: 500 per (true lag x noise level), on the month grid of the observed series.
- The estimator is the production estimator, unchanged.

**Power rule (pre-registered).** A true lag L is *resolved* when the modal estimated lag equals L
in at least 80 % of replicates (the same 0.80 threshold the project uses for the reproduction
falsification test). Report the confusion matrix (true lag x estimated lag) and the resolved set.

**Guardrail.** If a true lag of 1 month at 12-month accumulation is **not resolved** at the
realistic noise level, H3 must be described in the manuscript as a consistency check with bounded
power, not as a selection dimension, and the wording drafted in N3 applies.

## 5. Step 3 -- accumulation and distribution sensitivity

- Observed leg: repeat the propagation estimate for SPI-6, SPI-12, SPI-24 and for the gamma and
  empirical transforms (6 combinations), on the frozen roster of catchments.
- Report the lag distribution per combination (share 0, 1, 2, 3+) and whether the baseline
  distribution (150 of 167 at 0-1 months) is reproduced.

## 6. Step 4 -- model reproduction under the alternatives

For every model x catchment with a cached full-period simulation, recompute SPI and SRI under each
of the 6 combinations and the reproduction share (model lag within +/-1 month of the observed lag
for the same combination). Report per model and pooled, and state whether the near-universal
reproduction survives.

## 7. Verdict rules

- **Power statement:** the set of true lags resolved at each noise level, in plain language.
- **Robustness statement:** whether the observed 0-1 month dominance and the model reproduction
  shares survive accumulation and transform changes, per combination.
- **H3 consequence:** if the guardrail fires, H3 is reported as bounded-power consistency check.

## 8. Non-goals

No re-freezing of observed lags (the frozen file stays authoritative for H3); no new catchments;
no change to PROP_00/PROP_10 outputs; no use of CAMELS-IND-Proj.
