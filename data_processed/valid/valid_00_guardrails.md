# VALID_00 -- global guardrail registry

**Created:** 2026-12-02 14:01:40 | source: `VALID_00_setup.R` | spec: hess_revision_work_package.md section 1

Guardrails are enforced in code, not in prose. Each row names the
function that fails loudly when the rule is broken. The read-only
snapshot of executed results lives in `data_processed/valid/.protected_digest.csv`
and is verified at the end of every VALID_* unit.

| # | guardrail | enforcement |
|---|---|---|
| 1 | Executed results are read-only | valid_digest_check() md5 snapshot of data_processed/{lowflow,gr6j,prop,decomp,bench} + QED_*/HYD_* notebooks; hard error on change |
| 2 | Roster numbers exact, never interchangeable | valid_claim_n(n, key) asserts a claimed n against valid_roster; valid_assert_coverage() for 14/13/13/14 |
| 3 | Seed 20261118 reused; new seeds logged | valid_seed = 20261118; valid_boot_begin() sets one stream per table |
| 4 | Bootstrap: 1000 resamples, catchment unit | valid_boot_n = 1000; valid_boot_median()/valid_boot_share() resample catchments |
| 5 | GCM coverage 14/13/13/14, never padded | valid_gcm_coverage; valid_assert_coverage() |
| 6 | 2061-2080 gap excluded, never interpolated | valid_gap; valid_assert_no_gap(dates) on every window |
| 7 | Negative results reported; n always explicit | valid_exclusion() writes module/catchment/reason_code/detail; tables carry n |
| 8 | Pre-registration before inspection | valid_preregister() writes once and refuses overwrite; valid_require_preregistration() gates the analysis chunk |
| 9 | No ANOVA inference under saturation | valid_inference_rule constant quoted in verdict files |
| 10 | EQM flags counted in every corrected series | valid_flag_summary() refuses a corrected series without the four flag columns |
| 11 | New files ASCII-safe | valid_write_lines()/valid_write_csv() refuse non-ASCII output |
| 12 | Local inputs only; missing input is a logged skip | valid_require_files() logs missing_input and stops instead of fetching |

**Bootstrap defaults:** 1000 resamples, catchment as the resampling
unit, one RNG stream from seed 20261118 per table (stream consumed in
table order, so the table is reproducible and no new seed is invented).

**Roster constants:**

- setting = 472
- tier12 = 242
- calibrated = 192
- h2_base = 172
- h1_composite = 78
- propagation = 167
- gcm_pool = 22
- h4_cells = 11520
- h4_summary_cells = 180
- h4_dropped_cells = 6

**Self-test result:** all checks passed

