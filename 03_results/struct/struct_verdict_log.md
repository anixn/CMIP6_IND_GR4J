# STRUCT verdict -- four-structure decomposition

Run: 2026-12-04 01:56:22.850132 | objective: log | seed 20261118 | 1000 bootstrap resamples

## Design
- structures: GR4J, GR5J, GR6J, HBV
- cells decomposed: 11520, all saturated: TRUE
- GCMs per SSP: ssp126=0, ssp245=0, ssp370=0, ssp585=0

## Decision
- structure share > GCM share in 4 of 4 dry-tercile low-flow summary cells
- structure share across low-flow indicators: 0.234 to 0.693 (all terciles); 0.445 to 0.693 (dry)
- mean flow (dry): structure 0.101, GCM 0.876

## Aridity gradient
- dry_spell_days: slope 0.0978 per PET/P unit [0.0403, 0.1486], R2 0.052, CV R2 0.025
- lf_ratio_q95: slope 0.1504 per PET/P unit [0.1122, 0.1974], R2 0.147, CV R2 0.124
- log10_mam7: slope 0.1355 per PET/P unit [0.0849, 0.1940], R2 0.073, CV R2 0.044
- log10_meanq: slope -0.0783 per PET/P unit [-0.1134, -0.0434], R2 0.077, CV R2 0.042
- log10_q95: slope 0.2393 per PET/P unit [0.1953, 0.2896], R2 0.233, CV R2 0.215

## Robustness
- leave-one-out: GR4J dropped -> dry structure share 0.478
- leave-one-out: GR5J dropped -> dry structure share 0.631
- leave-one-out: GR6J dropped -> dry structure share 0.781
- leave-one-out: HBV dropped -> dry structure share 0.517
