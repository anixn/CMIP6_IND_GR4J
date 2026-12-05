# Prior Art, Novelty and Validation Protocol

**Version:** 3.6 — 2026-12-05  
**Scope:** literature survey, prior-art search, gap framing, objective
formation, novelty checking, and validation design for computational research
in hydrology, water resources, earth science, climate change, and statistics.

This document owns how a study is *justified* before it is built: what exists,
what is missing, why the missing piece matters, and how the answer will be
validated. Project execution rules live in [WORKFLOW.md](WORKFLOW.md); figure
rules live in [FIGURES.md](FIGURES.md); writing and communication rules live in
[WRITING.md](WRITING.md). `MUST`, `SHOULD`, and `MAY` have the meanings
defined in WORKFLOW.md.

A good study rests on three defensible claims, made **in this order**:

1. **Novelty** — this has not credibly been done this way before.
2. **Problem value** — the gap, if filled, changes a conclusion, method, or
   decision that someone cares about.
3. **Validity** — the answer will be tested against evidence it did not see
   during development.

No order of work may reverse this: novelty first, problem second, validation
designed before the first analysis run.

## Rule language for this document

### P1 — Search systematically and record the search itself

- A survey MUST cover more than one discovery channel: at least two indexed
  databases (e.g. Scopus, Web of Science, Geof_Abstracts, CAB Abstracts),
  Google Scholar for recall, and citation tracing (backward references and
  forward citations) from seminal works.
- Every query MUST be recorded in the register: database, full query string,
  filters, date run, and hits returned. A later reader MUST be able to rerun
  the search and get the same set, modulo new publications.
- Screening decisions (included / excluded / reason) MUST be recorded for
  every hit examined beyond title level.
- Supplement the systematic search with at least two of:
  bibliometric or co-citation mapping, review articles and meta-analyses, AI
  discovery tools (e.g. Elicit, Research Rabbit), expert recommendations, and
  preprint servers (e.g. ESSOAr, arXiv, Hydrology-specific lists). Tools
  widen the net; they never replace the recorded database search.
- Before claiming a gap, check whether a review, synthesis, or registered
  protocol already answers the question. If one exists, the study must
  position itself against it.

### P2 — Extract evidence, not impressions

Every source that shapes the gap or objectives MUST have one row in the
evidence register with, at minimum:

- Citation (author–year–DOI), source type (journal, preprint, report, thesis).
- Domain, method family, data (type, period, region, scale).
- Key result, stated in the source's own terms with units.
- **Limitations and future-work statements, quoted or closely paraphrased,
  with section/page** — this is primary gap evidence.
- Assumptions the study depends on.

Phrases such as "most studies assume…", "existing research ignores…",
"little is known about…", and "future work should…" in discussions,
limitations, and conclusions sections are flagged verbatim.

### P3 — State the gap as a claim with evidence and stakes

- The gap statement MUST name three things: what is **known** (with evidence
  rows), what is **unknown or unresolved**, and why closing it **matters**
  (to science, practice, or policy).
- The gap MUST be classified using the typology below and supported by at
  least three independent evidence rows. "No one has done X" is not a gap on
  its own; it must be paired with a reason X is worth doing.

| Gap type | Meaning | Typical hydrology/water example |
|---|---|---|
| Evidence | Absence of data or observations | No in-situ soil moisture in the basin |
| Methodological | Existing methods fail or are untested here | Calibration schemes untested under nonstationarity |
| Empirical | Not yet tested for this population/context | Regionalisation evaluated only in humid climates |
| Theoretical | Contradictory or missing concepts | Two evapotranspiration definitions in use |
| Data | Available data unused, inaccessible, or unsuitable | Reanalysis never benchmarked against local gauges |
| Validation | Claims accepted without independent testing | Model skill reported on the calibration period |

- Do not stop at gap-spotting. Interrogate the assumptions behind the
  literature (problematization): ask what the field takes for granted, who
  the accepted method fails for, and what would change if the assumption
  were false. A problematized question is stronger than a missing-slot one.

### P4 — Trace every objective to the gap

- Each objective MUST be answerable with the available data and MUST link to
  one or more evidence rows that justify it. An objective without a gap link
  is cut or the gap statement is wrong.
- Objectives MUST be specific and falsifiable in principle: what will be
  computed, on what data, compared against what, with what success criterion.
- Hypotheses, where used, MUST state the expected direction or difference and
  the evidence that would refute them.
- The number of objectives SHOULD stay small (typically three to five); every
  objective maps to at least one planned output in `03_results/` or
  `04_figures/`.

### P5 — Pass the novelty gate before building

- Before any substantial model, pipeline, or experiment work, the register
  MUST contain a closest-prior comparison: the three to five nearest studies,
  compared dimension by dimension (data, method, scale, theory, validation).
- Novelty MUST be claimed only on deltas that survive the comparison. Name
  the type: new data, new method, new combination, new context, new theory,
  or stronger validation of an existing claim.
- Search specifically for work that would kill the claim: recent preprints,
  conference abstracts, adjacent fields (e.g. ML venues for a hydrology ML
  method), and the cited-in-their-limitations studies. Finding a near-duplicate
  early is a success, not a failure; record it and reframe.
- If the surviving delta is only "new application area", the study MUST say
  so explicitly and must not overstate it as methodological novelty.
- The novelty gate decision and date MUST be recorded in
  `PROJECT_STATUS.md` (see WORKFLOW.md R9).

### P6 — Design validation before running the analysis

The validation plan MUST be written into the register **before** the first
analysis run, covering:

- **Independent evidence.** Held-out data, periods, or sites the model never
  sees during development. Calibration/tuning and validation sets MUST be
  disjoint (WORKFLOW.md R5).
- **Baselines.** At least one simple or established method (climatology,
  persistence, linear model, an operational benchmark) so skill has a
  reference.
- **Metrics with uncertainty.** Predefined metrics plus uncertainty
  estimates (intervals, ensemble spread, or bootstrap); a single best score
  is not evidence.
- **Sensitivity and ablation.** Which choices (parameters, thresholds,
  preprocessing, seeds) the conclusion depends on.
- **Failure conditions.** In advance: what result would falsify the claim or
  make it uninteresting. State it so a negative result is still a result.

A computational success is never scientific validation (WORKFLOW.md R6).
Validation claims MUST cite the independent evidence they rest on.

### P7 — Keep the records in their homes

| Record | Owns | Update trigger |
|---|---|---|
| `PRIOR_ART.md` (project root) | Search log, evidence register, gap statement, objectives, novelty comparison, validation plan | New query run, source screened, gap/objective/novelty/validation change |
| `06_references/` | Source files, named `author_year_short-title.pdf` | New source |
| `PROJECT_STATUS.md` | Gap/novelty/validation decisions and their impact (R9) | Decision made |
| `README.md` | Data inventory and links to the register | Stable change |

The register is append-only in its log sections; screening and gap entries
are never deleted, only superseded with a dated note.

---

## Domain validation annex

Use the row for the field; combine rows when the study spans fields.

| Field | Required validation practice |
|---|---|
| Hydrology / water resources | Split-sample testing on independent periods (Kleměs); differential split-sample when the climate is nonstationary; benchmarking against simpler models; evaluation beyond a single efficiency score (e.g. flow signatures, high/low-flow behaviour, decomposition of error into bias, variance, correlation); cross-validation across gauges for regionalisation; uncertainty from forcing, parameters, and structure |
| Earth science / remote sensing / GIS | Independent ground truth not used in training; spatially blocked cross-validation so neighbouring correlated samples do not leak; accuracy reported per class with class balance; sensitivity to resolution, scale, and thresholds; correct CRS and NoData handling (FIGURES.md F5) |
| Climate change | Verification against out-of-sample observed periods; hindcast skill before projection; ensemble spread reported as uncertainty; clear separation of detection, attribution, and scenario-based projection; emissions scenarios described as assumptions, not predictions |
| Statistics / ML | Metrics and hypotheses fixed before touching held-out data; effect sizes with intervals, not only p-values; correction for multiple comparisons; blocked or grouped cross-validation honouring dependence (time, space, clusters); seed and ablation sensitivity reported; no tuning on test data |

---

## Discovery tools

| Tool | Use for |
|---|---|
| Scopus / Web of Science | Recorded, rerunnable database searches and forward citation tracing |
| Google Scholar | Recall check and citation alerts on seminal works |
| Zotero (or equivalent) | Reference library shared with `06_references/` |
| Research Rabbit | Citation and co-authorship networks around seed papers |
| Elicit | Screening support and structured extraction tables (verify against the source) |
| Preprint servers (ESSOAr, arXiv) | Catching near-duplicate work before it is indexed |
| Wikenigma | Curated catalogue of documented open questions |

Tool output is a lead, never evidence: every claim taken from a tool is
verified against the source and recorded per P2.

---

## Template

Copy this block to the project root as `PRIOR_ART.md` when the first search is
run. Keep one register for the whole project. Delete unused sections; never
delete recorded searches or screened sources.

```markdown
# Prior Art Register

**Project:** Project title
**Question area:** Short topic statement
**Standard:** Toolkit 3.6 or a tagged release/commit
**Novelty gate:** Not passed / Passed YYYY-MM-DD / Reframed YYYY-MM-DD

## Search log

| Date | Database / channel | Query (verbatim) | Filters | Hits | Screened |
|---|---|---|---|---|---|
| YYYY-MM-DD | | | | | |

Review/synthesis check: list existing reviews found and how this study
positions against them. Write `None found` if none.

## Evidence register

| Citekey | Source type | Method family | Data (type, period, region) | Key result | Limitations / future work (quoted) | Gap link |
|---|---|---|---|---|---|---|
| author_year | | | | | | |

## Gap statement

- **Known:** … (evidence rows: …)
- **Unknown / unresolved:** …
- **Why it matters:** …
- **Gap type:** Evidence / Methodological / Empirical / Theoretical / Data / Validation
- **Supporting evidence rows:** ≥ 3

## Objectives

| # | Objective | Answerable with | Compared against | Success criterion | Gap link | Planned output |
|---|---|---|---|---|---|---|
| 1 | | | | | | `03_results/…` |

## Novelty comparison

| Closest prior study | Data | Method | Scale/context | Validation | Delta of this study |
|---|---|---|---|---|---|
| | | | | | |

Novelty type: new data / method / combination / context / theory / validation.
Anti-search performed: preprints, conferences, adjacent fields — date and result.

## Validation plan (written before first analysis run)

- **Independent evidence:** held-out periods/sites/data; split definition.
- **Baselines:** …
- **Metrics and uncertainty:** …
- **Sensitivity / ablation:** …
- **Falsification conditions:** what result would refute the claim.
- **Domain annex rows applied:** hydrology / earth science / climate / statistics.
```
