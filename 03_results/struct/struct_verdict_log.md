# STRUCT verdict -- four-structure decomposition

Run: 2026-12-04 15:34:10.702508 | objective: log | seed 20261118 | 1000 bootstrap resamples

## Design
- structures: GR4J, GR5J, GR6J, HBV, IHACRES, SIMHYD
- cells decomposed: 11520, all saturated: TRUE
- GCMs per SSP: ssp126=0, ssp245=0, ssp370=0, ssp585=0

## Decision
- structure share > GCM share in 4 of 4 dry-tercile low-flow summary cells
- structure share across low-flow indicators: 0.334 to 0.723 (all terciles); 0.453 to 0.723 (dry)
- mean flow (dry): structure 0.323, GCM 0.651

## Aridity gradient
- dry_spell_days: slope 0.0323 per PET/P unit [-0.0101, 0.0727], R2 0.009, CV R2 -0.036
- lf_ratio_q95: slope 0.1664 per PET/P unit [0.1323, 0.2039], R2 0.236, CV R2 0.215
- log10_mam7: slope 0.0826 per PET/P unit [0.0395, 0.1333], R2 0.038, CV R2 0.025
- log10_meanq: slope 0.0827 per PET/P unit [0.0302, 0.1423], R2 0.031, CV R2 0.008
- log10_q95: slope 0.1923 per PET/P unit [0.1548, 0.2395], R2 0.251, CV R2 0.225

## Robustness
- leave-one-out: GR4J dropped -> dry structure share 0.616
- leave-one-out: GR5J dropped -> dry structure share 0.703
- leave-one-out: GR6J dropped -> dry structure share 0.758
- leave-one-out: HBV dropped -> dry structure share 0.741
- leave-one-out: IHACRES dropped -> dry structure share 0.670
- leave-one-out: SIMHYD dropped -> dry structure share 0.717
