# 02_scripts/acquisition

Historical helper scripts from the CMIP6 SSP download and validation leg (Nov 2026). They are
**not** part of the reproducible pipeline and are kept only as the record of how the archive was
checked while it was being acquired. Nothing in the analysis chain calls them.

| Script | What it did |
|---|---|
| `ssp_status.R` | Polled the SSP archive and reported per-combo completeness (years present) while downloads were in flight |
| `ssp_combo_report.R` | Summarised which model x SSP x variable combos were complete |
| `validate_ssp_nc.R` | Opened individual NetCDF files and checked magic bytes, layer count and date coverage |
| `test_agg_one.R` | Aggregated a single combo end to end as a path validation before the production run |

The production equivalents live in the notebooks: `QED_40_ssp_aggregate.Rmd` (aggregation, with
the magic-byte and completeness gates) and `QED_50_ssp_apply.Rmd` (EQM apply). Those are the
authoritative implementations; these scripts predate them and duplicate their checks in a rougher
form.

They were moved here from the repository root on 3 Dec 2026 so the root contains only numbered
phase notebooks and the governing documents. Their provenance is recorded in
`manuscript/AGENT_LOG.md` (entries of 19 and 21 Nov 2026).
