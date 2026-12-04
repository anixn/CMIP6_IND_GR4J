# STRUCT verdict -- four-structure decomposition

Run: 2026-12-04 16:15:45.364747 | objective: kge | seed 20261118 | 1000 bootstrap resamples

## Design
- structures: GR4J, GR5J, GR6J, HBV, IHACRES, SIMHYD
- cells decomposed: 11514, all saturated: TRUE
- GCMs per SSP: ssp126=0, ssp245=0, ssp370=0, ssp585=0

## Decision
- structure share > GCM share in 4 of 4 dry-tercile low-flow summary cells
- structure share across low-flow indicators: 0.600 to 0.986 (all terciles); 0.600 to 0.948 (dry)
- mean flow (dry): structure 0.582, GCM 0.352

## Aridity gradient
- dry_spell_days: slope -0.0370 per PET/P unit [-0.0782, 0.0062], R2 0.008, CV R2 -0.007
- lf_ratio_q95: slope -0.0929 per PET/P unit [-0.1106, -0.0760], R2 0.203, CV R2 0.183
- log10_mam7: slope -0.0525 per PET/P unit [-0.0715, -0.0329], R2 0.089, CV R2 0.073
- log10_meanq: slope 0.0729 per PET/P unit [0.0067, 0.1491], R2 0.014, CV R2 -0.034
- log10_q95: slope -0.0467 per PET/P unit [-0.0678, -0.0259], R2 0.044, CV R2 0.009

## Robustness
- leave-one-out: GR4J dropped -> dry structure share 0.942
- leave-one-out: GR5J dropped -> dry structure share 0.875
- leave-one-out: GR6J dropped -> dry structure share 0.964
- leave-one-out: HBV dropped -> dry structure share 0.954
- leave-one-out: IHACRES dropped -> dry structure share 0.947
- leave-one-out: SIMHYD dropped -> dry structure share 0.931
