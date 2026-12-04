# STRUCT verdict -- four-structure decomposition

Run: 2026-12-04 00:16:07.415076 | seed 20261118 | 1000 bootstrap resamples

## Design
- structures: GR4J, GR5J, GR6J, HBV
- cells decomposed: 11319, all saturated: TRUE
- GCMs per SSP: ssp126=0, ssp245=0, ssp370=0, ssp585=0

## Decision
- structure share > GCM share in 4 of 4 dry-tercile low-flow summary cells
- structure share across low-flow indicators: 0.507 to 0.977 (all terciles); 0.539 to 0.954 (dry)
- mean flow: structure 0.051, GCM 0.929 (dry)
- within-family 0.510 vs cross-family 0.384 (dry, median over low-flow indicators)

## Aridity gradient
- dry_spell_days: slope -0.0191 per PET/P unit [-0.0714, 0.0341], crossing at -5.41
- lf_ratio_q95: slope -0.0705 per PET/P unit [-0.0946, -0.0477], crossing at 11.23
- log10_mam7: slope -0.0033 per PET/P unit [-0.0360, 0.0250], crossing at -179.25
- log10_meanq: slope -0.0787 per PET/P unit [-0.1040, -0.0540], crossing at -3.32
- log10_q95: slope 0.0027 per PET/P unit [-0.0319, 0.0366], crossing at -63.42

## Robustness
- leave-one-out: GR4J dropped -> dry structure share 0.940
- leave-one-out: GR5J dropped -> dry structure share 0.879
- leave-one-out: GR6J dropped -> dry structure share 0.982
- leave-one-out: HBV dropped -> dry structure share 0.896
