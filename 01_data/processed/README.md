# 01_data/processed/ -- index

Script-generated, regenerable data and result tables. Bulk series are regenerated
and never committed; the module result tables and the whole validation spine are
tracked. See `.gitignore` for the exclusions.

## Layout

| Path | Role | Producer |
|---|---|---|
| `agg_<var>_<model>.csv` | Catchment-mean CMIP6 forcing, 22 models x 3 variables, 1981-2014 | `QED_05_aggregate_cmip6.Rmd` |
| `qed/` | QM-corrected historical and SSP forcing series | `QED_20`, `QED_50` |
| `ssp/` | Aggregated SSP projections, 14 models x 4 SSPs | `QED_40` |
| `hyd/` | GR4J calibration, parameters, simulated discharge | `HYD_*` |
| `lowflow/` | Low-flow metrics, ranks, `h1_verdict.md` | `LOWFLOW_*` |
| `gr6j/` | GR6J calibration and `h2_verdict.md` | `GR6J_*` |
| `prop/` | SPI/SRI propagation lags and `h3_verdict.md` | `PROP_*` |
| `decomp/` | H4 ANOVA cells and `h4_verdict.md` | `DECOMP_*` |
| `bench/` | H5 LSTM benchmark and `h5_verdict.md` | `BENCH_*` |
| `valid/` | Validation spine V1-V4, one folder per task (`v1/`-`v4/`), plus the guardrail registry | `VALID_*` |
| `struct/` | Four-structure bulk: parameter sets (`params_log/`), per-catchment caches, and the 92 MB per-cell tables (git-ignored). The aggregate result tables are in `03_results/struct/` | `STRUCT_00`-`STRUCT_30` |
| `logs/` | Machine-readable exclusion and provenance logs | all modules |

## Why the aggregate CSVs sit at this level

`QED_00_setup.Rmd` pins `qed_agg_dir <- file.path(qed_project_root, "01_data/processed")`
and is a protected notebook (AGENTS.md guardrail 1). The 66 `agg_*.csv` files
therefore stay here. Moving them into a subfolder would require editing a
protected notebook, so the layout is documented rather than changed.

## Regeneration

`run_all.R` rebuilds every folder in phase order. `qed/`, `ssp/` and `hyd/` hold
bulk daily series and are not committed; the module result tables and `valid/` are.
