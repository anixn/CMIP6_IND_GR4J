# HESS submission assessment

**Date:** 4 December 2026
**Manuscript:** Hydrological structure is a first-order source of projected
low-flow uncertainty in the dry tercile of Peninsular India: a six-structure,
aridity-resolved decomposition.

## Assessment by criterion

| Criterion | State | Basis |
|---|---|---|
| Novelty | Adequate | First low-flow-aware, aridity-resolved structural decomposition of this kind for Peninsular India; six structures including three non-nested; method itself declared borrowed |
| Methodological validity | Strengthened | Exact saturated factorial verified (closure 5.6 × 10⁻¹³); six structures on one calibration rule; bounded optimiser; interaction reported |
| Hydrological significance | Adequate | Dry-tercile structure share 0.453–0.723 against GCM 0.143–0.162; mean-flow control reverses, with the residual explained by model-concept bias |
| Statistical robustness | Adequate with caveats | Bootstrap CIs on every share; jackknife 0.717–0.728; leave-one-structure-out 0.381–0.758; LOO-GCM 0.104–0.149; blocked CV 0.268 vs random 0.337 |
| Uncertainty quantification | Partial by design | Structural, GCM and interaction quantified; parameter uncertainty measured on 12 catchments (ratio 0.82 dry, 0.15 wet) but not budgeted across the roster; internal climate variability not separated |
| Reproducibility | Strong | Versioned scripts, fixed seed, tracked parameter sets and tables, single-command rebuild; DOI still to be minted |

## Remaining weaknesses a reviewer will still find

1. **Parameter uncertainty is measured, not decomposed.** The audit shows it is
   of the same order as the structural spread in dry catchments, but the paper
   does not add a parameter factor to the factorial. A reviewer may ask for the
   full parameter ensemble; the response is that the factorial is saturated and
   a third factor would break the exact partition, so the diagnostic is the
   defensible compromise.
2. **Three independent structures are still three.** The claim is scoped to the
   ensemble; the leave-one-out range states the dependence.
3. **One ensemble member per GCM.** Internal variability is a stated limit, not
   a quantified term.
4. **Large-catchment selection.** Median area 6,484 km² retained against
   1,969 km² excluded; transferability to small headwaters is limited.
5. **Indicator redundancy.** Q95 and the 7-day minimum are effectively one
   variable (ρ = 1.00); the paper now says so, which weakens the rhetorical
   "four indicators agree" but not the evidence.
6. **DOI.** Code availability points at the GitHub repository; a Zenodo DOI is
   required before submission.

## Recommendation

**Submit after minor changes.** The scientific claim is supported, the
uncertainty statements are now honest about their conditions, and the two
substantive gaps (parameter uncertainty, spatial validation) have been measured
and reported rather than asserted. The remaining items are textual (DOI) or
declared limitations, which HESS accepts when they are explicit and quantified.

Conditions before submission:

1. Mint the repository DOI and replace the GitHub-only availability statement.
2. Confirm the Zenodo licence and version tag match the manuscript.
3. Final proofread of the nine tables for column-width rendering.

## Honest statement on the central claim

The claim that structure is a first-order source of projected low-flow
uncertainty in dry Peninsular India survives every check run here. What the
audit changed is its scope: it holds for the six structures carried, at one
calibrated parameter set each, under log-transformed calibration, for the
magnitude and minima of low flows, and for the selected 14-GCM shortlist. The
dry-tercile parameter spread being of the same order as the structural spread
means the share should be read as "structure plus parameterisation", not as
structure alone.
