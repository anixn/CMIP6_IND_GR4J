# Reviewer-concern audit

**Manuscript:** Hydrological structure is a first-order source of projected
low-flow uncertainty in the dry tercile of Peninsular India: a six-structure,
aridity-resolved decomposition.
**Date:** 4 December 2026. **Evidence:** all numbers below are reproducible from
`02_scripts/STRUCT_55_param_audit.R`, `STRUCT_60_audit.R`, `STRUCT_30_decompose.R`
and the tables in `03_results/struct/audit_*.csv`.

| # | Concern | Class | Evidence found | Action taken |
|---|---|---|---|---|
| 1 | Saturated factorial may be mis-implemented, interaction ignored | Already addressed (implementation), confirmed gap (interpretation) | Partition closes to 5.6 × 10⁻¹³ across all 11,520 cells; 84 = 84 and 78 = 78 parameters; interaction median 0.192 dry vs 0.148 wet (Wilcoxon p = 5 × 10⁻⁴¹); structure + interaction = 0.843 for Q95 | Interaction and the combined measure now reported in Results; claim labelled conservative |
| 2 | Results conditional on one parameter set per structure | **Confirmed issue** | Behavioural ensemble (12 catchments, 4/tercile, 200 draws, KGE within 0.10): within/between spread ratio 0.82 in the dry tercile, 0.15 in the wet | New Results subsection "Parameter uncertainty inside each structure" and a Limitations sentence; the claim is now explicitly conditional |
| 3 | Structures may be too weak at low flows for the interpretation | Potential, mostly addressed | Dry-tercile median logNSE −0.15 to 0.22; weakest is IHACRES; dropping IHACRES leaves the dry share at 0.670 | Already reported in the skill table and LOO table; parameter-boundary frequency added (IHACRES 12 %) |
| 4 | Random cross-validation ignores spatial dependence | **Confirmed issue** | Moran's I: aridity 0.59, share 0.26, residuals 0.08; random 5-fold R² 0.337 vs spatial 10-block 0.268 | Spatial diagnostic and blocked R² added to the gradient subsection |
| 5 | 472 → 242 → 192 may bias the aridity sample | **Confirmed issue** (mild) | Retained catchments larger (median 6,484 vs 1,969 km²) and slightly more arid (0.760 vs 0.724); retention flat across aridity quartiles (39–43 %) | Stated in Data and Limitations |
| 6 | GCM ensemble not independent; one member each | Potential | Leave-one-GCM-out: GCM share 0.104–0.149, structure 0.712–0.784; no single model carries the GCM contribution | LOO-GCM added; genealogy table not attempted (see below) |
| 7 | EQM tail treatment may drive the result | Already addressed, now quantified | Extrapolated fraction 2.6 % of dry-tercile days on average, 14 % in ssp585/2082–2100; ρ(extrapolation, structure share) = −0.30; tail-policy change ≤ 2.2 pp | Frequency table added; sign of the association reported |
| 8 | Calibration/optimiser differences may drive the contrast | Partially addressed | Bound-frequency 0–12 % across structures; Michel-vs-generic GR4J arm already reported (ρ 0.48–0.71) | Boundary frequency reported; extra-start experiment not repeated (cost, and the existing optimiser arm already bounds the effect) |
| 9 | Low-flow indicators may be redundant | **Confirmed issue** | Spearman ρ = 1.00 (Q95 vs 7-day minimum), 0.94 (Q95 vs low-flow ratio), −0.54 to −0.61 (dry-spell) | Methods now states the indicators carry two families of evidence, not four |
| 10 | Mechanism over-claimed | Already addressed | Attribute regressions are descriptive; the paper states no causal claim; no baseflow index exists in CAMELS-IND | No change needed |
| 11 | Design rule over-generalised | Potential, now bounded | Dry-tercile structure/GCM range ratio above one in all 12 scenario–window combinations (1.14–3.11); narrows as forcing rises | Text states the range and the ensemble-size caveat |

## Not done, and why

- **Full parameter ensemble over 192 catchments × 6 structures.** Cost is
  disproportionate (≈ 10⁵ simulations) for a diagnostic that the 12-catchment
  experiment already answers in direction and order of magnitude.
- **GCM genealogy table.** Model centres and shared lineages are external
  metadata not carried in this repository; asserting them without a verified
  source would be worse than stating the limitation. The leave-one-GCM-out test
  gives the quantitative part of the concern.
- **Nonlinear aridity models.** The residual spatial autocorrelation is 0.08 and
  the blocked R² is 0.27; there is no evidence that a nonlinear form is needed,
  and the task instructs not to add alternatives without justification.
