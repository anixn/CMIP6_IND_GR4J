# Results comparison: before and after the audit

All values from `03_results/struct/` (`shares_tercile_log.csv`,
`gradient_boot_log.csv`, `audit_*.csv`).

## What did not change

The headline partition is unchanged: the audit re-derived it and the closure
error is 5.6 × 10⁻¹³ over 11,520 cells.

| Dry tercile | Structure η² | GCM η² |
|---|---|---|
| Q95 | 0.723 [0.660, 0.772] | 0.143 [0.117, 0.168] |
| 7-day minimum | 0.646 [0.553, 0.728] | 0.160 [0.128, 0.218] |
| Low-flow ratio | 0.614 [0.574, 0.650] | 0.162 [0.131, 0.188] |
| Dry-spell | 0.453 [0.392, 0.521] | 0.162 [0.138, 0.179] |
| Mean flow (control) | 0.323 | 0.651 |

## What the audit added

| Quantity | Value | Effect on the claim |
|---|---|---|
| GCM × structure interaction, dry | 0.192 (wet 0.148) | Structure main effect is conservative; structure-associated share reaches 0.843 for Q95 |
| Within/between parameter spread, dry | 0.82 | The share is conditional on the selected parameterisations; not separable from parameter noise at dry sites |
| Spatial blocked R² (vs random 0.337) | 0.268 | Gradient survives; random CV overstates it by ~20 % |
| Residual Moran's I | 0.08 | The linear aridity model captures the spatial structure |
| Leave-one-GCM-out GCM share | 0.104–0.149 | GCM contribution is not one model |
| Tail extrapolation, dry | 2.6 % mean, 14 % worst | Near windows unaffected; far ssp585 cell flagged |
| Design-rule ratio (SSP × window) | 1.14–3.11 | Holds in all 12 combinations; narrows under high forcing |
| Retention bias | 6,484 vs 1,969 km² median area | Large catchments over-represented; stated as a limit |

## What changed in the text

- New §4.6 "Parameter uncertainty inside each structure".
- Interaction paragraph and structure-associated share in §4.5.
- Spatial blocking paragraph in the gradient subsection.
- Leave-one-GCM-out and tail-extrapolation frequencies in the robustness
  subsection.
- Indicator-redundancy paragraph in the Methods.
- Selection-bias numbers in Data; Limitations expanded from six to eight limits.

## Verdict

No headline number moved. Three qualifications were added (parameter
uncertainty, spatial CV, indicator redundancy), one claim was tightened (the
design rule now carries its SSP range), and one was shown to be conservative
(interaction).
