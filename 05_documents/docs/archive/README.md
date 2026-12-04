# 05_documents/docs/archive

Superseded documents, kept for provenance. Nothing here is current, and nothing in the analysis
chain reads it.

| File | What it was | Why it is here |
|---|---|---|
| `LOWFLOW_00_inventory.md` | A one-time read-only function/convention scan of `AGENTS.md`, `QED_README.md` and the `QED_*`/`HYD_*` notebooks, generated 18 Nov 2026 before the low-flow module was written | Its content was a snapshot of the codebase at that date; the modules it inventories (`LOWFLOW_00`, `LOWFLOW_10`, `GR6J_*`, `PROP_*`) now document themselves, and the scan's line numbers no longer resolve. Moved out of the repository root on 3 Dec 2026. |
| `QED_README.md` | The original QED module README: how to run the QED chain, the `qed_test_mode` switch, and the outputs of `QED_00`-`QED_30` | It described 20 models and stopped at `QED_30`; the archive now holds 22 all-variable models and the chain runs to `QED_50`. The root [`README.md`](../../README.md) and the notebook headers are the current source. Moved out of the repository root on 3 Dec 2026. |
| `Suggestion-workflow.md` | The original agent brief that specified the CAMELS-IND/QED pipeline: catchment filtering, three tiers, QM settings, thresholds, deliverables (18 Nov 2026) | It is the spec the `QED_*` notebook headers cite, but the implemented chain differs (no `config.yaml`; `QED_00` plays that role) and Toolkit 3.1 `WORKFLOW.md` governs current work. Kept because eight QED headers name it. Moved out of the repository root on 3 Dec 2026. |
| `QED_run_all.Rmd` | A convenience notebook that rendered `QED_10`-`QED_30` in order and wrote a run log; it also pointed at a `PIPELINE_REPORT.md` that does not exist | `run_all.R` is the single entry point and covers all six QED stages, so this was a second, partial entry point (Toolkit R3). Moved out of the repository root on 3 Dec 2026. |

The live equivalents are the repository map and data inventory in [`../../README.md`](../../README.md),
the record index in [`../../PROJECT_STATUS.md`](../../PROJECT_STATUS.md), and the conventions
section of [`../../AGENTS.md`](../../AGENTS.md).
