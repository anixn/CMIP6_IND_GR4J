# CMIP6_IND_GR4J

**Toolkit version:** 3.6 (frozen copy in `00_project-info/standards/`)
**Last updated:** 2026-12-05

## Question

Which CMIP6 models are fit for low-flow and drought projection over Peninsular India, and how
much does the answer depend on the hydrological model and the bias correction? Models are ranked
on **low-flow and drought skill through a calibrated hydrological model** (GR4J, with GR6J as a
structural axis), not on precipitation statistics. Three sources of low-flow projection
uncertainty are separated: GCM choice, hydrological model structure, and bias-correction tail
design.

The binding scientific rules, roster numbers and hypothesis decision rules live in
[`AGENTS.md`](AGENTS.md). Read that before touching anything; this file is the map and the data
inventory.

## Data

| Dataset                | Provider / DOI / URL                                  | Period                                                 | Units / CRS                                             | Licence / access   | Checksum / known gaps                                                                                                                                                             |
| ---------------------- | ----------------------------------------------------- | ------------------------------------------------------ | ------------------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| CAMELS-IND             | Mangukiya et al. 2025, *ESSD* 17:461; Zenodo 14999580 | 1980-2020, daily                                       | mm/day (P, PET), degC, m3/s                             | CC BY 4.0          | 472 catchments; 228 have observed streamflow on >= 30 % of days. Tier 1 n=180, Tier 2 n=62, Tier 3 n=230 excluded. Local: `01_data/raw/camels_ind_forcings/`, `01_data/raw/catchments/` |
| CMIP6 historical + SSP | ESGF (CMIP6 archive)                                  | 1981-2014 historical; 2015-2100 for ssp126/245/370/585 | daily pr, tasmax, tasmin (converted to mm/day and degC) | CMIP6 terms of use | 22 all-variable models in the archive; 14 shortlisted. Projection coverage is 14/13/13/14 GCMs for ssp126/245/370/585 and is stated, never padded. Local: `01_data/raw/cmip6/`       |
| CAMELS-IND-Proj        | Singh et al. 2026, Zenodo 21775597                    | 2015-2100 plus historical per GCM, daily               | mm/day                                                  | CC BY 4.0          | 13 GCMs x 4 SSPs x 472 catchments, LSTM. **Track B only** (the audited object of H5); never substrate and never an input to our models                                            |
| India shapefiles       | `01_data/external/india_shp/`                         | -                                                      | WGS84 / project CRS                                     | as distributed     | Mapping only; no analysis reads them                                                                                                                                              |

Source SHA-256 checksums are **not** recorded: the raw archives are re-downloadable from ESGF and
Zenodo, and R4 permits stating why. Executed result files are protected by an md5 snapshot
(`01_data/processed/valid/.protected_digest.csv`, guardrail G1); any change to them is a hard error.

Two archives are too large to commit, so their location is resolved rather than typed (R3):
`CMIP6_SSP_ROOT` points at the SSP netCDF archive (default `01_data/raw/cmip6`), and
`CAMELS_IND_PROJ_ZIP` or `CAMELS_IND_PROJ_DIR` points at the CAMELS-IND-Proj download (default
`01_data/raw/`). A local external copy is accepted as a last fallback, never required.

## Setup

R 4.5.1 with `airGR` 1.7.9, `data.table`, `MASS`, `knitr`/`rmarkdown`, `lme4` for the labelled
H4 sensitivity, and `grImport2` (with `rsvg`) for the vector north arrow in the map figure. The
exact environment export is
[`05_documents/docs/environment.txt`](05_documents/docs/environment.txt) (R version, direct
dependency versions, full `sessionInfo()`). Installation notes are in
[`05_documents/docs/INSTALL.md`](05_documents/docs/INSTALL.md).

## Run

From the project root:

```powershell
Rscript run_all.R --list        # print the stages and their commands
Rscript run_all.R --all         # run the analysis chain in order
Rscript run_all.R --from lowflow_metrics
Rscript run_all.R --stage valid_v2
Rscript run_all.R --all --dry-run

Rscript 05_documents/manuscript/compile_paper.R   # build the PDF
```

`compile_paper.R` runs `02_scripts/STRUCT_71_literal_check.R` first: a
three-decimal result typed into `paper.tex` instead of a macro fails the build.

`run_all.R` renders the notebooks and runs the `VALID_*` producers in the order fixed by the phase
map; every stage lives under `02_scripts/`. Configuration has one home per chain and is **not**
duplicated in `run_all.R`:

| Scope | Authoritative configuration |
|---|---|
| Forcing selection (QED) | `02_scripts/QED_00_setup.Rmd` |
| GR4J calibration (HYD) | `02_scripts/HYD_00_setup.Rmd` |
| Six-structure analysis (STRUCT) | `02_scripts/STRUCT_00_setup.R` |
| Validation spine | `02_scripts/VALID_00_setup.R` (guardrails, roster constants, seed `20261118`) |
| Project root | `02_scripts/project_root.R` (resolved from the git marker, never typed — toolkit R3) |

Manual steps that cannot be automated:

1. Set `qed_test_mode <- FALSE` in `QED_00_setup.Rmd` before a production run.
2. Download CAMELS-IND-Proj from Zenodo and point `CAMELS_IND_PROJ_ZIP` (or
   `CAMELS_IND_PROJ_DIR`) at it for the H5 benchmark; it is not committed. Point
   `CMIP6_SSP_ROOT` at the SSP netCDF archive if it is not under `01_data/raw/cmip6`.
3. Re-run `qed_aggregate` (`QED_05`) whenever the raw CMIP6 archive changes.
4. The 14-GCM shortlist is a curated CSV, `01_data/processed/hyd/model_shortlist_final.csv`: ten models in the top 14 on both the forcing and GR4J-discharge ranks plus four recorded judgement calls. The composition and the rule are stated in Sect. 2.2 and Table 3; the file is tracked.
5. Four manuscript-specific robustness arms are separate side-runs, not part of `run_all.R --all`; their commands are in "Manuscript-specific side-runs" below.

## Manuscript-specific side-runs

`run_all.R --all` produces the primary chain. The paper also reports the constant tail policy, a 500 mm d-1 precipitation cap, a convergence re-run and the upper-tail frequency. Each changes one factor level or is a post-hoc diagnostic, so it is kept out of the primary chain. Run them from the project root, then rebuild `paper_numbers_log.tex` with `STRUCT_40_report.R` and the PDF.

```powershell
# Constant tail policy (reproduces \tailPP)
$env:QED_SSP_TAIL="constant"; Rscript -e "rmarkdown::render('02_scripts/QED_50_ssp_apply.Rmd')"
$env:STRUCT_TAIL="constant"; $env:STRUCT_STRUCTURES="GR4J,GR6J"
Rscript 02_scripts/STRUCT_20_project.R 1 4   # and shards 2-4
Remove-Item Env:STRUCT_TAIL, Env:STRUCT_STRUCTURES
Rscript 02_scripts/STRUCT_51_tail.R

# 500 mm/d precipitation cap (reproduces \capPP)
$env:STRUCT_TAIL="cap500"; $env:STRUCT_STRUCTURES="GR4J,GR6J"
Rscript 02_scripts/STRUCT_20_project.R 1 4   # and shards 2-4
Remove-Item Env:STRUCT_TAIL, Env:STRUCT_STRUCTURES
Rscript 02_scripts/STRUCT_51_tail.R

# Upper-tail precipitation frequency (reproduces \prHighDry, \prHighWorst)
Rscript 02_scripts/STRUCT_68_pr_high_tail.R 1 4   # and shards 2-4
Rscript 02_scripts/STRUCT_69_pr_high_tail_summary.R
```

The convergence re-run is a seeded repetition of the six-structure calibration with the convergence columns added. Its artefacts are archived at `07_archive/struct_convergence_run_20261205/`; `STRUCT_64_convergence_audit.R` reports the rates and `STRUCT_66_param_reproduction.R` compares the re-run with `07_archive/struct_calibration_20261205/`. To repeat it, move `01_data/processed/struct/one_log` aside, run the four `STRUCT_10_calibrate.R` shards, and archive the new `one_log`/`params_log` under `07_archive/struct_convergence_run_20261205/`.

A 2,000 mm/d cap cannot be reconstructed from the primary tree because the linear precipitation is already capped at 1,000; the 500 mm/d arm is the conservative test (README note, Sect. 4.7).

## Outputs

| Output | Location | Check |
|---|---|---|
| Raw and external inputs | `01_data/raw/`, `01_data/external/` | Read-only; never written by a script |
| Processed forcing and discharge series | `01_data/processed/{qed,hyd,ssp}/` | Regenerated, never committed; `.gitignore` |
| Module result tables (H1-H5) | `01_data/processed/{lowflow,gr6j,prop,decomp,bench}/` | Every table carries `n_gap_filled` and `extrapolation_share` |
| Current paper's result tables | `03_results/struct/` | Written by `STRUCT_30`, `STRUCT_40`, `STRUCT_50` and `STRUCT_70`; the numbers the manuscript quotes |
| Per-cell variance shares | `01_data/processed/struct/variance_shares_6struct_log.csv` | Tracked (3.9 MB); the per-cell result the tables and figures read |
| LaTeX table fragments | `03_results/tables/` | Written by `STRUCT_45`, `STRUCT_46`, `STRUCT_62` and `STRUCT_70`; included by `paper.tex` |
| Validation spine | `01_data/processed/valid/` | Pre-registration, outputs, verdict per task; index in [`01_data/processed/valid/README.md`](01_data/processed/valid/README.md) |
| Figures | `04_figures/` | One producer, one style; register in [`FIGURES.md`](FIGURES.md) |
| Manuscript | `05_documents/manuscript/paper.tex`, `paper.pdf` | Build with `Rscript 05_documents/manuscript/compile_paper.R` |
| Exclusions | `01_data/processed/logs/<module>_exclusions.csv` | Every drop carries a reason code |
| Directory indexes | [`01_data/processed/README.md`](01_data/processed/README.md), [`05_documents/docs/README.md`](05_documents/docs/README.md) | Each folder states its role, producer, and why it is laid out this way |

## Structure

The project uses the toolkit 3.6 numbered layout (R1). It was reorganised onto the
numbered layout on 4 Dec 2026 (under 3.1); before that the same folders sat at the
root under their old names. The frozen standards copy now tracks 3.6.

| Path | Purpose |
|---|---|
| `00_project-info/standards/` | Frozen Toolkit 3.6 copy |
| `01_data/raw/` | Untouched originals: CAMELS-IND, CMIP6 historical and SSP archives (17 GB, not committed) |
| `01_data/processed/` | Script-generated series, caches and module tables (140 GB; bulk is git-ignored) |
| `01_data/external/india_shp/` | India shapefiles; mapping only, no analysis reads them |
| `02_scripts/` | Every notebook and producer, numbered by phase; `project_root.R`, `style_academic.css`, `acquisition/` |
| `03_results/struct/` | The aggregate result tables and `paper_numbers.tex` that the manuscript cites |
| `03_results/tables/` | The LaTeX table fragments the paper includes |
| `04_figures/` | The ten publication figures, their producers, house style and fonts |
| `05_documents/manuscript/` | `paper.tex`, `paper.pdf`, `references.bib`, Copernicus class, `compile_paper.R` |
| `05_documents/docs/` | Specs, roadmap, install notes, environment export, agent log, archive |
| `06_references/` | Reference-source policy; publisher PDFs are not redistributed, citations resolve by DOI in `references.bib` |
| `07_archive/` | Superseded material kept for audit; `README.md` states what and why |
| root | The R7 records, `AGENTS.md`, the figure register, `run_all.R`, `LICENSE` |

Notebook ranges: `QED_00`-`QED_50` (forcing selection), `HYD_00`-`HYD_30` (GR4J), `LOWFLOW_00`-
`LOWFLOW_10` (low-flow metrics and H1), `GR6J_00`-`GR6J_40` (structure axis and H2), `PROP_00`-
`PROP_10` (propagation and H3), `DECOMP_00`-`DECOMP_10` (variance decomposition and H4),
`BENCH_00`-`BENCH_10` (benchmark and H5), `VALID_00`-`VALID_40` (validation spine),
`STRUCT_00`-`STRUCT_69` (the six-structure calibration, projection, exact partition,
audits and paper tables).

## Records

| Record | Owns |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Guardrails, roster discipline, hypothesis decision rules, phase map |
| [`PROJECT_STATUS.md`](PROJECT_STATUS.md) | Current state, findings, blockers, decisions, next action |
| [`RUN_SUMMARY.md`](RUN_SUMMARY.md) | Newest-first evidence of every run, including failures |
| [`PRIOR_ART.md`](PRIOR_ART.md) | Prior-art register, gap, novelty gate, validation plan |
| [`FIGURES.md`](FIGURES.md) | Figure source, inputs, design, status, checks |
| [`05_documents/docs/AGENT_LOG.md`](05_documents/docs/AGENT_LOG.md) | `date \| agent \| module \| what changed \| why` |

## Conventions

- Calibration window is **1982-2000** (1981 is warm-up); scoring window is **2001-2014**. Never score on fit data.
- New modules are **parallel, not invasive**: add `MODULE_*.Rmd`, never edit `QED_*`/`HYD_*`.
- Seeds are fixed (`20261118`); resampling is catchment-level, never row-level.
- Roster numbers are exact and never interchangeable (472 / 242 / 192 / 172 / 78 / 167 / 22 /
  14-13-13-14 / 11,520 / 180). See `AGENTS.md`.
- Negative results are results; pre-registered rules are never relaxed after inspection.
- Figure files follow `Figure_XX_slug` (main text), `Figure_AX_slug` (appendix) and `SXX_slug` (supplementary); every format of one figure shares the stem.
