# Reproducibility report

**Date:** 4 December 2026

## Environment

| Item | Value |
|---|---|
| R | 4.5.1 (packages compiled under 4.5.2/4.5.3; see `05_documents/docs/environment.txt`) |
| Model packages | airGR 1.7.9, TUWmodel 1.1.1 |
| Analysis | data.table, sf, spdep, ggplot2, cowplot, ragg, showtext |
| Dependencies export | `05_documents/docs/environment.txt` (direct versions + `sessionInfo()`) |

## Seeds and settings

| Setting | Value |
|---|---|
| Master seed | `20261118` |
| Bootstrap resamples | 1,000, catchments (not rows) |
| Cross-validation | 5-fold random and 10-block spatial |
| Calibration window | 1982–2000 (warm-up 1981) |
| Validation window | 2001–2014 |
| Calibration objective | KGE on log₁₀(Q + 0.01), all six structures |
| Behavioural band (audit) | KGE within 0.10 of the selected set |

## Pipeline, in order

| Step | Script | Output |
|---|---|---|
| Calibration (6 structures × 192) | `02_scripts/STRUCT_10_calibrate.R` (16 shards) → `STRUCT_10_one.R` | `01_data/processed/struct/params_log/`, `one_log/` |
| Skill table | `STRUCT_05_skill_table.R`, `STRUCT_10b_combine.R` | `skill_table_log.csv`, `struct_calib_summary_log.csv` |
| Projections | `STRUCT_20_project.R` (16 shards) | `input_metrics_struct_shard*_log.csv` |
| Partition | `STRUCT_30_decompose.R` | `variance_shares_6struct_log.csv`, `shares_tercile_log.csv`, `gradient_boot_log.csv`, `jackknife_dry_log.csv`, `loo_log.csv` |
| Numbers and macros | `STRUCT_40_report.R` | `paper_numbers_log.tex` |
| Tables | `STRUCT_45_latex_tables.R`, `STRUCT_46_paper_tables.R` | `03_results/tables/*.tex` |
| Design rule | `STRUCT_50_design_rule.R` | `design_rule*.csv` |
| Tail policy | `STRUCT_51_tail.R` (constant-tail run of `STRUCT_20`) | `tail_policy_log.csv` |
| Control audit | `STRUCT_52_placebo_audit.R` | `placebo_*.csv` |
| Parameter audit | `STRUCT_55_param_audit.R` | `audit_param_sets_log.csv` |
| Concern audit | `STRUCT_60_audit.R` | `audit_*.csv` |
| Figures | `04_figures/make_figures_paper.R`, `make_figures_method.R` | `figA`–`figF`, `figM1`–`figM4` |
| Manuscript | `05_documents/manuscript/compile_paper.R` | `paper.pdf` |

## Execution

```powershell
# from the repository root
$env:STRUCT_OBJECTIVE = "log"          # primary arm; "kge" for the sensitivity
Rscript 02_scripts/STRUCT_10_calibrate.R 1 16   # shards 1..16
Rscript 02_scripts/STRUCT_10b_combine.R
Rscript 02_scripts/STRUCT_20_project.R 1 16     # shards 1..16
Rscript 02_scripts/STRUCT_30_decompose.R
Rscript 02_scripts/STRUCT_40_report.R
Rscript 02_scripts/STRUCT_45_latex_tables.R
Rscript 02_scripts/STRUCT_46_paper_tables.R
Rscript 02_scripts/STRUCT_50_design_rule.R
Rscript 02_scripts/STRUCT_51_tail.R
Rscript 02_scripts/STRUCT_52_placebo_audit.R
Rscript 02_scripts/STRUCT_55_param_audit.R
Rscript 02_scripts/STRUCT_60_audit.R
Rscript 04_figures/make_figures_paper.R
Rscript 05_documents/manuscript/compile_paper.R
```

## Runtime and outputs

| Stage | Wall clock | Output size |
|---|---|---|
| Calibration, six structures, 192 catchments | ~2 h (16 shards) | 1,152 parameter sets per arm |
| Projections, 11,520 cells | ~40 min (16 shards) | 92 MB per-cell table (git-ignored) |
| `STRUCT_55` parameter audit | ~7 min | `audit_param_sets_log.csv` |
| `STRUCT_60` audit | ~3 min | 8 `audit_*.csv` |

## Data provenance

Raw inputs are read-only: CAMELS-IND (`01_data/raw/`), CMIP6 corrected series
(`01_data/processed/ssp/qm_corrected_linear/`), catchment polygons
(`01_data/raw/catchments/merged/all_catchments.shp`). No input was modified by
any audit script. Bulk outputs are git-ignored and regenerated; small tables and
parameter sets are tracked.
