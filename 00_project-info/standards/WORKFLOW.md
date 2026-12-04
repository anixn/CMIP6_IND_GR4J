# Reproducible Research Workflow

**Version:** 3.1 — 2026-11-30  
**Scope:** computational research in any discipline or language.

This document owns project structure, naming, execution, data integrity, run
reporting, and handover. Figure rules live only in [FIGURES.md](FIGURES.md).

## Rule language

- **MUST** — required; any exception is recorded with its reason.
- **SHOULD** — expected unless there is a clear, documented reason not to.
- **MAY** — optional.

Legal, ethical, licence, and funder requirements take precedence. A project
decision may refine this workflow but MUST NOT weaken data integrity or make
results untraceable.

## Core rules

### R1 — Use the smallest structure that works

New projects SHOULD use the numbered layout below. Create a folder only when
its first real file arrives.

```text
project-name/
├── 00_project-info/       # standards copy or release link; decisions only if needed
├── 01_data/
│   ├── raw/               # untouched originals
│   ├── processed/         # script-generated, regenerable data
│   └── external/          # licensed boundaries, layers, third-party inputs
├── 02_scripts/            # code, shared configuration, environment files
├── 03_results/            # tables, metrics, model outputs
├── 04_figures/            # working and publication figures, when needed
├── 05_documents/          # manuscript, reports, supplementary material
├── 06_references/         # sources, bibliography, prior-art register support
├── 07_archive/            # superseded material retained for audit
├── README.md
├── PROJECT_STATUS.md
├── RUN_SUMMARY.md
├── PRIOR_ART.md           # when a literature survey or gap framing exists
└── FIGURES.md             # when figures exist
```

- Raw data, code, results, figures, and documents MUST NOT be mixed.
- `03_results/` contains numbers and tables; `04_figures/` contains pictures.
- Existing working layouts MUST be preserved. Record their mapping in the
  project README instead of reorganising only for conformity.
- Empty folders and speculative hierarchies SHOULD NOT be created.

### R2 — Name files so order and purpose are obvious

| Item | Rule | Example |
|---|---|---|
| Custom folder | lowercase kebab-case | `low-flow-analysis/` |
| Standard folder | numbered prefix + underscore | `02_scripts/` |
| Ordered script | zero-padded order + snake_case | `03_calculate_indices.R` |
| Other file | lowercase snake_case | `model_performance.csv` |
| Result table | `table_NN_description` | `table_02_model_performance.csv` |
| Figure | `fig_NN_description` | `fig_04_model_performance.pdf` |
| Date | `YYYYMMDD` in names; `YYYY-MM-DD` in prose | `20261128_meeting_notes.md` |
| Snapshot | zero-padded version | `manuscript_v002.docx` |

- File and folder names MUST NOT contain spaces.
- Use `.R` for R scripts and lowercase extensions elsewhere.
- Names such as `final`, `latest`, `new`, `copy`, `old`, and `final_final` MUST
  NOT be used to indicate status or version.
- One file MUST have one clear purpose. Avoid `misc`, `temp`, and `script2`.
- Version history for code and text SHOULD use Git or an equivalent; explicit
  versions are used only for deliverables that need frozen snapshots.

### R3 — Provide one entry point, one config, and one environment record

- The project README MUST give exact setup and run commands that work from the
  project root.
- A project with multiple stages MUST have one entry-point script that runs
  them in order. A small single-script project MAY use that script directly.
- Paths, periods, thresholds, seeds, split definitions, and acceptance criteria
  MUST have one authoritative configuration source. Scripts MUST NOT duplicate
  these values.
- Paths MUST be project-relative. Machine-specific absolute paths MUST NOT be
  required to reproduce the work.
- Software and package versions MUST be recoverable through a lockfile or an
  exact environment export: for example `renv.lock`, a pinned
  `requirements.txt`, or a platform-specific Conda lock.
- The README MUST identify any manual step that cannot be automated.

### R4 — Protect raw data and record provenance

- Raw data MUST be read-only. Corrections and transformations go to
  `processed/`; originals MUST NOT be overwritten.
- The README `Data` section is the single data inventory. For each dataset,
  record provider, DOI/URL, access date, period, resolution, units, CRS where
  relevant, licence, known gaps, and how to obtain it.
- Source checksums SHOULD be recorded using SHA-256. If a source cannot be
  checksummed, state why.
- Restricted data MUST NOT be redistributed without permission. Large data
  SHOULD NOT be committed to Git; document retrieval instead.
- Processed data MUST be regenerable from raw data and scripts. A processed
  file MUST NOT be the only copy of irreplaceable input.

### R5 — Make analyses deterministic and testable

- Random methods MUST set and record seeds in configuration.
- Training, calibration, validation, and test splits MUST be defined once and
  reused. Data used for fitting or tuning MUST NOT later be presented as
  independent validation.
- Scripts MUST validate the properties that matter for the analysis, such as
  expected files, row counts, date ranges, units, missing values, and spatial
  alignment. A failed check MUST stop or clearly flag the run.
- Manual edits to data or results MUST be avoided. If unavoidable, record the
  file, reason, date, and reproducible procedure.
- Outputs SHOULD be written only after checks pass, so a failed run does not
  silently replace the last good result.
- A computational success MUST NOT be described as scientific validation.

### R6 — Advance only when the stage gate passes

A computational stage passes only when its command exits successfully, expected
outputs exist, and its declared checks pass. Scientific claims require the
additional evidence below.

| Stage | Required output | Additional completion evidence |
|---|---|---|
| Define | Question, objectives, hypotheses | Gap stated with evidence and novelty gate passed ([PRIOR_ART.md](PRIOR_ART.md)); answerable with the available data |
| Acquire | Raw/external data + README inventory | Sources, licences, periods, and units verified |
| Prepare | Processed data + preparation script | Counts, dates, missingness, units, and exclusions checked |
| Analyse | Results in `03_results/` | End-to-end run and output checks pass |
| Validate | Validation results | Independent split and documented metrics/uncertainty |
| Communicate | Figures, tables, manuscript | Sources traceable; figure checklist passed |
| Archive | Frozen handover package | Clean rerun succeeds from the README |

A later stage MUST NOT silently recompute an earlier stage. It reads declared
outputs so each result has one producer.

### R7 — Keep one record for each purpose

| Record | Owns | Update trigger |
|---|---|---|
| `README.md` | Stable question, data, setup, commands, outputs, structure | Setup, commands, dependencies, or structure change |
| `PROJECT_STATUS.md` | Current state, findings, blockers, decisions, next action | End of each substantive session |
| `RUN_SUMMARY.md` | Newest-first evidence of each run, including failures | After every run |
| `PRIOR_ART.md` | Search log, evidence, gap, objectives, novelty gate, validation plan | Survey, gap, novelty, or validation change ([PRIOR_ART.md](PRIOR_ART.md)) |
| `FIGURES.md` | Figure source, inputs, design, status, and checks | Whenever a figure is planned, changed, or approved |

Do not paste run logs into the status file or repeat the README in the status
file. Link to the authoritative record instead.

### R8 — Report what actually happened

Every run entry MUST answer:

1. What exact command ran, with which inputs/configuration?
2. Did it complete, partly complete, or fail?
3. What files changed?
4. What do the actual output numbers show, with units and evidence paths?
5. What is incomplete, and what is the single next action?

- Results and counts MUST be read from outputs or logs, never estimated.
- Checks that were not performed MUST be stated as not performed.
- Use these states precisely: **attempted**, **executed**, **validated**.
- Keep failed and partial runs. Newest entries go first; history is not deleted.
- A short chat receipt MAY summarise a run, but it does not replace the run
  entry.

### R9 — Record decisions before changing scientific meaning

A change to data, methods, parameters, exclusions, splits, or interpretation
MUST be recorded in `PROJECT_STATUS.md` with its date, reason, and impact.
Affected stages MUST be rerun and dependent tables, figures, and text updated.

Cosmetic changes follow [FIGURES.md](FIGURES.md). No exported result or figure
may be edited by hand in a way that cannot be regenerated.

### R10 — Start and finish each session cleanly

At the start:

- Read the README, current status, latest run entry, and the prior-art or
  figure register when the change touches gap framing or figures.
- Inspect the actual inputs and outputs before assuming their state.
- Confirm the next stage and its gate.

At the end:

- Add the run entry and update current status.
- Record files changed, checks performed, warnings, and unresolved work.
- Leave one concrete next action.
- Update the README only when stable setup or navigation changed.

A project is ready for handover when another researcher can follow the README,
run the entry point in the recorded environment, and reproduce the declared
outputs and checks. Known limitations and unfinished work remain visible.

---

## Templates

Copy only the needed block into the project. Delete instructional text and
unused rows.

### README template

````markdown
# Project title

**Toolkit version:** 3.1 or a tagged release/commit
**Last updated:** YYYY-MM-DD

## Question

One paragraph stating the problem and research question.

## Data

| Dataset | Provider / DOI / URL | Period | Units / CRS | Licence / access | Checksum / known gaps |
|---|---|---|---|---|---|
| | | | | | |

State how restricted or large data can be obtained.

## Setup

Required software, environment/lockfile, and installation commands.

## Run

Run from the project root:

```powershell
# Replace with the real command.
Rscript 02_scripts/run_all.R
```

Configuration: `02_scripts/00_config.R`.
Optional stage or smoke-test command: `...`.

## Outputs

| Output | Location | Check |
|---|---|---|
| Processed data | `01_data/processed/` | Preparation-stage row/date/unit checks |
| Results | `03_results/` | Stage assertions and run log |
| Figures | `04_figures/` | `FIGURES.md` checklist |

## Structure

Use this table to map an existing layout or explain the standard layout.

| Path | Purpose |
|---|---|
| `01_data/` | Raw, processed, and external data |
| `02_scripts/` | Entry point, stages, configuration |
| `03_results/` | Generated tables and metrics |
| `04_figures/` | Generated figures |
| `05_documents/` | Manuscript and reports |

## Manual steps and limitations

List unavoidable manual steps, access restrictions, known limitations, and any
approved deviation from the toolkit. Write `None recorded` where appropriate.
````

### PROJECT_STATUS template

```markdown
# Project Status

**Last updated:** YYYY-MM-DD HH:MM
**Subtitle:** Short project descriptor
**Overall status:** Planning / In progress / Blocked / Complete
**Current stage:** Define / Acquire / Prepare / Analyse / Validate / Communicate / Archive
**Last working session:** YYYYMMDD

## 1. What is this study about?

- **Summary:** One plain-language paragraph.
- **Research question:** The question this project answers.

## 2. Research objectives

1. Objective 1.
2. Objective 2.
3. Objective 3.

## 3. Overall project status

| Stage | Status | Evidence |
|---|---|---|
| Research design | Not started | |
| Data acquisition and preparation | Not started | |
| Analysis and modelling | Not started | |
| Validation and uncertainty | Not started | |
| Figures, tables, and manuscript | Not started | |

Allowed stage statuses: `Not started`, `In progress`, `Complete`, `Blocked`.
Use `Complete` only when the stage gate in WORKFLOW.md is met.

| Evidence area | State |
|---|---|
| Computational work | Not assessed |
| Scientific validation | Not assessed |
| Interpretation and documentation | Not started |

## 4. Project metrics

Optional: at most four headline metrics. Every value needs a source.

| Metric | Value | Source |
|---|---|---|
| | | `path/to/output.csv` |

## 5. Key findings so far

- **[Preliminary / Validated / Uncertain]** Finding — evidence: `output path`.

Optional headline rows; do not repeat the same finding again.

| Finding | Value | Evidence |
|---|---|---|
| | | `path/to/output.csv` |

## 6. Current session

**Objective:**  
**Outcome:** Completed / Partly completed / Failed  
**Work completed:**  
**Checks performed:**  
**Files changed:** See the latest entry in `RUN_SUMMARY.md`.  
**Problems and warnings:**  

## 7. Pending tasks

| Priority | Task | Dependency / reason | Status |
|---|---|---|---|
| High | | | Pending |

## 8. Next action

One concrete action.

## 9. Decisions and limitations

Append-only record. Include decisions that affect scientific meaning and known
limitations; do not repeat routine session detail.

| Date | Decision or limitation | Reason | Impact / required action |
|---|---|---|---|
| YYYY-MM-DD | | | |
```

### RUN_SUMMARY template

```markdown
# Run Summary

**Project:** Project title
**Last updated:** YYYY-MM-DD HH:MM

## Entries

<!-- Newest run first. Keep failed and partial runs. -->

## YYYY-MM-DD HH:MM — Short title

**Command:** `exact command`
**Result:** Completed / Partly completed / Failed
**Inputs / configuration:** Files, dataset version, config, and seed where relevant.
**Outputs changed:** Paths and what changed; write `None` if nothing was written.
**Checks:** Checks actually performed and their result; state `Not performed` where needed.
**Key results:** Actual values with units and source paths; write `None` if unavailable.
**Warnings / incomplete work:** Errors, skipped steps, and unresolved issues.
**Next action:** One concrete step.
```

Optional one-line receipt for chat:

```text
Run YYYY-MM-DD HH:MM: <command/stage> → <result>; <key output>; changed <files>; next: <action>.
```

---

## Project addendum — folder layout and document placement (2026-12-04)

This project uses the toolkit 3.1 numbered layout (R1) and applies R2/R7 by role:

- `01_data/raw/` is read-only source data; `01_data/processed/` holds every
  script-generated series, cache and module table, including the git-ignored
  bulk; `01_data/external/` holds third-party layers (the India shapefiles,
  mapping only).
- `02_scripts/` holds every notebook and producer, numbered by phase. The entry
  point `run_all.R` stays at the project root and renders from there.
  `02_scripts/project_root.R` resolves the repository root from the git marker;
  no script may carry a machine-specific absolute path (R3).
- `03_results/` holds numbers and tables: `03_results/struct/` for the aggregate
  result tables and `paper_numbers.tex` that the manuscript cites,
  `03_results/tables/` for the LaTeX fragments `paper.tex` includes.
- `04_figures/` holds the publication figures, their producers, the house style
  and the fonts. A figure is written only by its producer.
- `05_documents/manuscript/` holds only the paper and its build inputs:
  `paper.tex`, `paper.pdf`, `references.bib`, `compile_paper.R` and the
  Copernicus class (`copernicus.cls`, `.bst`, `.cfg` and screen styles).
- `05_documents/docs/` holds governing analysis documents that are not the
  paper: `specs/`, `roadmap/`, install notes, the environment export, the agent
  log and its `archive/`.
- `07_archive/` holds superseded material kept for audit; its `README.md` states
  what is there and what superseded it.
- The R7 records (`README.md`, `PROJECT_STATUS.md`, `RUN_SUMMARY.md`,
  `PRIOR_ART.md`) and `FIGURES.md` stay at the project root.
- A document MUST NOT sit in `05_documents/manuscript/` merely because the paper
  cites it; cite it by its `05_documents/docs/specs/` path.
