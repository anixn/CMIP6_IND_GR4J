# Methodological improvements

**Date:** 4 December 2026

Two new audit modules were added. Neither replaces an existing analysis; both
add diagnostics that bound the central claim.

## 1. `STRUCT_55_param_audit.R` — within-structure parameter variability

**Question.** The decomposition carries one calibrated parameter set per
structure. How does that choice compare with the between-structure difference?

**Design.** Twelve catchments (four per aridity tercile), all six structures.
For each catchment × structure:

1. evaluate the selected parameter set and record its calibration KGE on log
   flows (the calibration objective);
2. draw 200 candidate sets by perturbing each parameter around the selected
   value — multiplicative in log space for positive parameters (σ = 0.15 for
   HBV/IHACRES/SIMHYD, 0.05 for the airGR models, whose Michel optimum is much
   sharper), additive for exchange terms with a step scaled from the calibrated
   value rather than from the search box;
3. retain a candidate only if its calibration KGE is within 0.10 of the selected
   set — this is the behavioural filter, so arbitrary combinations are never
   treated as plausible;
4. score retained sets on validation Q95 and 7-day minimum.

**Comparison.** Within-structure spread (5th–95th percentile of the retained
sets) against between-structure spread (range across the six selected sets) in
the same catchments.

| Tercile | Within / between (Q95) |
|---|---|
| dry | 0.82 |
| intermediate | 0.48 |
| wet | 0.15 |

**Decision.** The dry-tercile share is not a small effect that parameter noise
could explain, but it is not sharply separable from parameter uncertainty
either. This is now stated in a Results subsection and in the Limitations.

**Boundary solutions.** Selected sets sit at a parameter bound in 0 % (GR4J),
8 % (GR5J), 1 % (GR6J), 12 % (IHACRES), 3 % (SIMHYD) of values — reported as a
data-quality note.

## 2. `STRUCT_60_audit.R` — audit without new simulation

| Concern | Method | Result |
|---|---|---|
| Factorial validity | closure check over all cells | max error 5.6 × 10⁻¹³ |
| Interaction | median share by tercile; Wilcoxon dry vs wet | 0.192 vs 0.148, p = 5 × 10⁻⁴¹ |
| Selection bias | 472 / 242 / 192 on aridity, P, PET, area, slope; retention by aridity quartile | larger and slightly more arid catchments retained; retention flat 39–43 % |
| GCM dependence | leave-one-GCM-out recomputation of the cell partition | GCM share 0.104–0.149 |
| Tail extrapolation | per-cell `extrapolation_share`; association with the structure share | 2.6 % dry on average, 14 % worst cell, ρ = −0.30 |
| Indicator overlap | Spearman matrix of per-catchment indicator values | Q95–7-day 1.00; Q95–ratio 0.94; dry-spell −0.61 to −0.54 |
| Design rule | structure/GCM range ratio by SSP × window | 1.14–3.11, always > 1 |
| Spatial dependence | Moran's I (k = 6) on share, aridity, residuals; random vs blocked CV | 0.26 / 0.59 / 0.08; R² 0.337 → 0.268 |

## Statistical position

- The partition remains an **exact saturated factorial**; no residual degrees of
  freedom were manufactured, and no F or p is reported per cell.
- The interaction is treated as **structure-dependent-on-GCM**, not as error.
  The `structure + interaction` measure is reported as a descriptive
  supplementary quantity, as instructed.
- The blocked cross-validation is a **robustness check on the gradient**, not a
  replacement for the reported random cross-validation.
- The behavioural parameter ensemble is a **diagnostic**, not a new uncertainty
  decomposition.
