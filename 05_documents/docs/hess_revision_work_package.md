# HESS/JoH Revision Work Package — Novelty & Validation
**Project**: two-stage CMIP6 low-flow model-selection framework, Peninsular India (CAMELS-IND)
**Paper draft**: v0.7, 2 Dec 2026
**Purpose**: agent-executable specification for the revision round. Targets HESS (primary) / JoH (secondary).
**Non-negotiable focus**: (A) instrument + framework **validation**, (B) **novelty reframing**. Everything else is support.

---

## 0. How to use this file

- Each task has: **Goal**, **Why (referee logic)**, **Steps**, **Acceptance criteria**, **Output artifacts**.
- Tasks V1–V4 are the validation spine; do them in order (V1 blocks V3).
- Tasks N1–N4 are writing/reframing; N2 depends on V2.
- Global guardrails in §1 override any task instruction if they conflict.
- All new code follows the existing notebook/modular convention (`QED_*`, `HYD_*`, `LOWFLOW_*`, `GR6J_*`, `PROP_*`, `DECOMP_*`, `BENCH_*`). **New analyses use the new prefix `VALID_*`** so no executed result is ever touched.
- Every task ends with a verdict file: `01_data/processed/valid/<task>_verdict.md` in the same disciplined format as the existing `h1_verdict.md` … `h5_verdict.md`.

---

## 1. Global guardrails (never violate)

1. **Never modify executed result files** under `01_data/processed/lowflow`, `gr6j`, `prop`, `decomp`, `bench`, or the `QED_*`/`HYD_*` notebooks. New work lives in `VALID_*` notebooks/modules and `01_data/processed/valid/`.
2. **Roster numbers are exact and never interchangeable**: 472 = setting (CAMELS-IND universe); 242 = Tier-1/2 with >=30% observed Q; 192 = calibrated under both structures (64/64/64 aridity terciles); 172 = H2 base case; 78 = H1 composite (non-ephemeral); 167 = frozen propagation lags. No analysis may claim a roster n it does not use.
3. **Seeds**: reuse `20261118` for any bootstrap comparable to existing results; any new seed is logged with the date and reason.
4. **Bootstrap default**: 1,000 resamples; catchments are the resampling unit (factor levels within a catchment are not independent).
5. **HadGEM3-GC31-MM has no published ssp245/ssp370**: coverage stays 14/13/13/14. Never pad.
6. **The 2061–2080 archive gap is excluded by design**: it travels as a counted gap, never interpolated.
7. **Negative results are reported as results**, with the same care as positive ones. No hiding, no averaging away small-n cells (report n explicitly).
8. **Pre-registration discipline applies to new decision rules**: any pass/fail criterion used to *conclude* something must be written to a dated `*_PRE_REGISTRATION.md`-style file *before* the corresponding numbers are inspected.
9. **Saturation honesty**: the per-cell ANOVA factorial has 0 residual df. No F-tests, no p-values, no per-cell CIs from the ANOVA itself. Inference = pre-registered rule + catchment bootstrap only.
10. **EQM extrapolation flags** (within_range / extrapolated_low / extrapolated_high / source_nan) must be counted in every new corrected series and reported.
11. **New files are ASCII-safe** (no smart quotes, no raw ρ/±/× glyphs in code or data columns; use `rho`, `+/-`, `x`). Existing mojibake in the manuscript is a writing-task fix (N4), not a data task.
12. **No downloads / no network dependence in analysis code**: work only from the local CMIP6 archive and CAMELS-IND/Proj snapshots already on disk. Log any missing input as a skip with reason code rather than fetching silently.

---

## 2. Task V1 — Certify the instrument: low-flow validation of GR4J/GR6J themselves

**Goal.** Demonstrate that the two hydrological structures possess low-flow skill against observations in the out-of-sample window — before they are used to arbitrate GCM low-flow skill.

**Why.** The paper currently reports only whole-flow validation KGE (median 0.54). A referee will say: an uncertified instrument cannot certify models. This is the #1 survival item.

**Steps.**
1. On the 192 both-structure calibrated catchments, compute the existing low-flow metric suite (metric_version v1: logNSE, q95_bias, lf_volume_bias, dry_spell_bias, mam7_bias) for GR4J and GR6J driven by **observed forcings**, validation window 2001–2014. Notebook: `VALID_10_hyd_lowflow_validation.Rmd`.
2. Report per-structure distributions (tercile-stratified medians + bootstrap CIs), not just pooled numbers.
3. **Calibration-objective robustness**: on a subset of >=60 catchments spanning the three terciles (20/20/20, chosen by a fixed rule logged in advance), recalibrate both structures with a low-flow-weighted composite objective, e.g. `J = 0.5*(1-KGE) + 0.5*(1-logNSE)` (state exact weights in the pre-registration; keep Michel local search, same warm-up/windows). Recompute validation low-flow metrics.
4. Pre-register (dated, before inspecting step-3 outputs) the guardrail: *H2's qualitative tercile ordering of GR6J-GR4J divergence (dry tercile largest, and the sign pattern of mam7 vs lf_volume divergence) must survive the alternative calibration objective.* Report verdict explicitly.
5. Report the ephemeral-catchment degeneracy separately: dry_spell_bias = -100% by construction where simulated flow never crosses observed Q90. State that this is a metric-definition artifact, not a skill finding.

**Acceptance criteria.**
- Per-tercile validation low-flow skill table for both structures exists with bootstrap CIs.
- Calibration-objective robustness verdict file exists and states clearly whether H2's ordering survives.
- If either structure fails validation low-flow skill broadly (e.g., median validation logNSE <= 0 in the dry tercile), the verdict file must say so in plain language and the Discussion must carry the consequence (conclusions conditioned on instrument skill).

**Outputs.** `VALID_10_hyd_lowflow_validation.Rmd`; `01_data/processed/valid/v1_lowflow_skill_by_structure.csv`; `01_data/processed/valid/v1_verdict.md`; `01_data/processed/valid/v1_pre_registration.md`.

---

## 3. Task V2 — Perfect-model validation of the selection pipeline

**Goal.** Show the two-stage framework *recovers* a known-truth model when truth is synthetic. This converts the framework from recipe to validated method and is the strongest novelty repair available.

**Why.** Reviewers increasingly demand validation of selection/weighting frameworks, not just their outputs. H1's near-zero correlation is only useful if the pipeline has demonstrable rank-recovery power.

**Steps.**
1. Pre-register (dated): pseudo-observation generator, candidate-truth models, recovery metrics, pass rule.
2. **Design (recommended)**: pick 3 truth models spanning the observed skill range (one strong, one median, one weak under the existing composite — pick by the final published ranks, log the picks). For each truth model T: treat T's bias-corrected historical forcings as pseudo-observations; re-fit EQM treating T as the reference class against each of the other 21 models (this mirrors the real pipeline's obs-vs-model structure); drive the existing calibrated GR4J/GR6J parameters; compute the low-flow metric layer and composite low-flow rank.
3. **Recovery metrics**: (a) rank of T in the low-flow composite; (b) top-k membership (k=14, the shortlist size); (c) rank-recovery over repeated pseudo-obs draws (block-bootstrap the 1981–2014 window to make >=20 pseudo-realisations per truth model; seed logged); (d) AUC-style summary: fraction of (T better than competitor) pairs ordered correctly by the composite, per truth model.
4. Also run a **null/sham test**: same pipeline but with composite built on the *guardrail-5-de-duplicated* metrics replaced by random permutation within catchment (seeded) — the recovery metrics must collapse. This proves the pipeline signal is not mechanical.
5. Report separately for GR4J and GR6J and for a structure-pooled composite (match whatever the paper's headline shortlist uses).

**Acceptance criteria.**
- Mean recovered rank of the strong-truth model is significantly better than chance (bootstrap CI excludes the null-rank mean), and the sham test collapses as expected. If it does not, the verdict file says so and the paper's claims are weakened accordingly — this outcome is allowed and must not be spun.
- Results are stratified by aridity tercile (does recovery degrade in the dry tercile, where decisions matter most?).

**Outputs.** `VALID_20_perfect_model.Rmd`; `01_data/processed/valid/v2_rank_recovery.csv`; `01_data/processed/valid/v2_verdict.md`; `01_data/processed/valid/v2_pre_registration.md`.

---

## 4. Task V3 — Differential split-sample + drought-event validation

**Goal.** Test temporal robustness of the calibration and of the H2/H4 ordering under non-stationarity.

**Why.** One 14-year split, one calibration window, rare drought events: a referee can reject the whole low-flow layer on this basis alone.

**Steps.**
1. **Differential split-sample test (Klemes 1986 style)** on the 192 catchments, both structures: dry-calibrated (calibrate 1982–2000 only on years below the median annual runoff, validate on the complementary years) vs wet-calibrated, and vice versa. Report validation KGE and the low-flow metric suite per arm.
2. **Epoch robustness**: repeat the standard calibration with two additional windows (e.g., calibrate 1982–1995 / validate 1996–2014; calibrate 1989–2000 / validate 2001–2014 is already the base case). Report whether the H2 divergence tercile ordering (from V1's guardrail) and the sign pattern survive across windows.
3. **Drought-event validation**: identify the dominant drought episodes in the validation window from the observed record (expected: 2002, 2009; derive programmatically from SPI-12 <= -1.5 months and log the rule). Report per-event low-flow metric skill (mam7 bias, dry-spell reproduction) for both structures during event months vs non-event months.
4. Pre-register the guardrail: *the sign and tercile ordering of H2 divergence must not flip under any calibration arm or window.* Verdict explicitly.

**Acceptance criteria.** Per-arm tables with bootstrap CIs; explicit verdict on guardrail; event-level table with n per event.

**Outputs.** `VALID_30_differential_split.Rmd`; `01_data/processed/valid/v3_*_by_arm.csv`; `01_data/processed/valid/v3_drought_events.csv`; `01_data/processed/valid/v3_verdict.md`; `01_data/processed/valid/v3_pre_registration.md`.

---

## 5. Task V4 — SPI/SRI robustness and lag-estimator power

**Goal.** Put uncertainty bounds on the propagation lags and demonstrate the lag estimator has discriminative power at all (H3 currently risks being an uninformative test by construction).

**Why.** All 22 models reproduce the 0–1 month lag — a referee's first suspicion is that 12-month aggregated SPI/SRI cannot resolve lags, making H3's "universal reproduction" vacuous.

**Steps.**
1. **Lag uncertainty**: block-bootstrap (moving blocks, block length 24 months, seed logged) the SPI/SRI series per catchment; recompute the cross-correlation lag; report per-catchment lag CI coverage and how many lags are statistically distinguishable from 0 and from 1 month.
2. **Power demonstration (synthetic)**: generate synthetic SRI series = SPI passed through known lag filters (0, 1, 2, 3 months; storage-style low-pass variants) with realistic noise; run the identical estimator; report the confusion matrix. State plainly at which true lags the estimator retains power and at which it is blind. This bounds what H3 could ever have detected.
3. **Accumulation/distribution sensitivity**: repeat the propagation computation for SPI-6/SPI-24 alongside SPI-12, and with empirical-quantile transform instead of gamma-MLE for both indices (identical convention both sides, per the existing rule). Report whether the frozen-lag distribution (currently 150/167 at 0–1 months) is robust.
4. Recompute the model-vs-observed reproduction shares under the alternatives; report whether the near-universal reproduction survives (expected: yes, but the paper must show it, not assume it).
5. Pre-register the guardrail: *if the synthetic power analysis shows the estimator cannot resolve lags >= 1 month at 12-month accumulation, H3 must be described in the paper as a consistency check with bounded power — exact wording drafted in N3.*

**Acceptance criteria.** Synthetic confusion matrix exists; lag CIs reported; sensitivity table across accumulation periods and transforms; verdict file.

**Outputs.** `VALID_40_propagation_robustness.Rmd`; `01_data/processed/valid/v4_lag_ci.csv`; `01_data/processed/valid/v4_power_confusion.csv`; `01_data/processed/valid/v4_verdict.md`; `01_data/processed/valid/v4_pre_registration.md`.

---

## 6. Task N1 — Reframe the headline claim and abstract

**Goal.** Move the paper's center of gravity from "combination of four axes" (one of which — H3 — executed into a null result) to the two defensible contributions:

1. **The aridity-structured structural-uncertainty atlas**: structure share 34–68% of projected low-flow variance, *largest single source in dry catchments* (66–68% vs ~23% GCM for Q95/mam7), with GCM dominance returning in wetter catchments. This is the decision-relevant product.
2. **Demonstrated selection consequence**: the forcing-only vs low-flow shortlists differ in named models (GISS-E2-1-G and INM-CM5-0 out; MPI-ESM1-2-HR and GFDL-ESM4 in), i.e., selection logic changes the ensemble composition.

**Steps.**
- Rewrite the headline claim (currently in NOVELTY spec v2 §1) around contributions 1–2; keep the forcing-vs-low-flow rank divergence as motivation, not as the claim.
- Rewrite the abstract: state contributions 1–2 first, results second, machinery last. Fix the garbled H5 sentence and the mojibake (ρ, ≤, ×, en-dashes) in the same pass. Abstract must name exact roster numbers (192-catchment decomposition; 78-catchment H1 composite; 22-model pool) — never bare "472".
- Add one inoculation paragraph in the Introduction citing the "expected result" lineage directly: Ehret et al. (2012, HESS), Mizukami et al. (2016), Addor & Fischer (2015), Vidal & Wade (2008), Prudhomme et al. (2010) — acknowledge that forcing-skill/impact-skill disconnection is suspected, and state precisely what is new: the formal out-of-sample test at 22 models, the demonstration that it changes the shortlist (N2), and the low-flow-specific metric layer.
- Title: consider replacing "472-catchment scale" with wording that reflects the analysis n (e.g., "a 192-catchment, aridity-stratified evaluation within the 472-catchment CAMELS-IND universe"), or keep 472 only as the setting named in the abstract.

**Acceptance criteria.** New headline claim <= 90 words; abstract <= 300 words; Introduction gains the inoculation paragraph with full citations; no sentence claims novelty for H3 as a selection dimension.

---

## 7. Task N2 — Quantify shortlist divergence (novelty evidence)

**Depends on V2.** Compute and visualize the projection-ensemble difference between the forcing-only top-14 and the final hybrid shortlist: for the 192-catchment roster and the 4 SSPs x 3 windows, compare the distribution of the five projection indicators (log10_q95, log10_mam7, lf_ratio_q95, dry_spell_days, log10_meanq) under both shortlists. Report shifts in ensemble median and spread per aridity tercile. One strong figure + one table. This is the empirical answer to "so what?" — keep it in the main paper, not the supplement.

**Outputs.** `VALID_50_shortlist_divergence.Rmd`; `01_data/processed/valid/n2_shortlist_projection_diff.csv`; figure for the main text.

---

## 8. Task N3 — Demote H3 from novelty axis to falsification/consistency check

**Steps.**
- Move H3's detailed reproduction results toward the supplement or compress to ~1 column; keep the artefact audit (mean |SRI-SPI| 0.29–0.34 vs the ~0.013 signature) and add the V4 power-analysis one-liner ("the estimator resolves lags up to X months at 12-month accumulation; see synthetic power analysis").
- Remove "drought-propagation reproduction as a selection dimension" from the abstract's novelty list; describe H3 as a pre-registered falsification test that passed in the negative (universal reproduction => propagation carries no selection information once low-flow skill is measured directly).
- Update Figure 1 caption: H3 enters as a consistency gate, not a ranking axis.

**Acceptance criteria.** No remaining text anywhere (abstract, headline claim, Figure 1 caption, Discussion) describes propagation as a selection dimension.

---

## 9. Task N4 — Precision fixes on two fragile claims

**9a. Tail-policy claim.** Restate the H4 tail-policy conclusion everywhere as conditional: *"once per-tail linear extension is robustly estimated and physically bounded (1000 mm/d ceiling on extrapolated precipitation), the clamp-vs-extrapolate choice contributes <=0.5% of projected low-flow variance."* Add one sentence acknowledging the unbounded pre-fix variant produced 4x10^4 mm/d artefacts — the negative result is conditional on the bounded design. Also add the scope limit: the conclusion is about low-flow indicators; storm-maximum/flood responses were not tested.

**9b. lmer sensitivity gap.** The random-intercept vs fixed-effects share discrepancy (median +11.5 pp, 95th |diff| 65 pp) needs an honest paragraph, not a parenthesis: state that the two estimators estimate different estimands (ICC-style share conditions on GCM + residual variance; the fixed share partitions all variance including structure/tail effects), report both per-cell in the supplement, and state why the fixed partition remains primary (design is a saturated exact partition). If V1–V3 change any H4 inputs, re-run the sensitivity.

**Acceptance criteria.** Wording changes are grep-verifiable (no sentence may claim tail policy is negligible unconditionally; no mention of the sensitivity without the estimand explanation).

---

## 10. Task B1 — LSTM benchmark disclosure

**Steps.**
- Establish from the CAMELS-IND-Proj documentation and metadata (not inference) the LSTM training window. If training used any of 2001–2014, the H5 comparison is partly in-sample for the LSTM: state this explicitly in one sentence in §5.4 and add the consequence (win shares are an upper bound on the LSTM's out-of-sample advantage; the dry-spell loss is if anything understated for the LSTM).
- Justify the cross-model-median configuration in one sentence: it follows the multi-basin training philosophy the benchmark's own literature mandates (cite Kratzert et al. 2024), making it the strongest defensible configuration for the benchmark.
- Keep the 8/14 GCM intersection facts exactly as reported.

**Acceptance criteria.** Training-window fact is sourced (doc section or metadata file cited in the text), not asserted.

---

## 11. Multiplicity and reporting hygiene (cross-cutting)

- For every new bootstrap CI, state resample count, unit, and seed.
- Wherever "149 of 180 cells" is claimed, add the permutation-null context: distribution of the number of exceeding cells under label permutation (seeded) so the reader can judge the disjunction under a global null.
- Define the pooled Spearman statistic precisely in §5.1 (what is pooled across what units, how the catchment bootstrap is done) — currently ambiguous in a way a referee will exploit.
- Every new figure/table states its exact n in the caption, tercile-stratified where applicable.

---

## 12. Execution order and dependencies

| Order | Task | Depends on |
|---|---|---|
| 1 | V1 | — |
| 2 | V3 | V1 (guardrail definition) |
| 3 | V4 | — |
| 4 | V2 | — |
| 5 | B1 | — (documentation only) |
| 6 | N2 | V2 |
| 7 | N1, N3, N4 | V1–V4 verdicts (wording must reflect verdicts) |

Rule: **no reframing task may contradict a VALID_* verdict file.** If a validation result is negative (e.g., V1 shows poor low-flow skill, or V2 shows weak rank recovery), the manuscript states that plainly and limits claims accordingly. Honest negative results are a publishable outcome; contradictions are not.

---

## 13. Deliverables checklist

- [ ] `01_data/processed/valid/v1_verdict.md` + per-tercile low-flow skill table (both structures)
- [ ] `01_data/processed/valid/v2_verdict.md` + rank-recovery metrics + sham test
- [ ] `01_data/processed/valid/v3_verdict.md` + differential split arms + drought-event table
- [ ] `01_data/processed/valid/v4_verdict.md` + lag CIs + synthetic power confusion matrix + accumulation sensitivity
- [ ] `01_data/processed/valid/n2_shortlist_projection_diff.csv` + main-text figure
- [ ] `01_data/processed/valid/b1_lstm_training_window.md` (sourced fact)
- [ ] Updated abstract + headline claim + Figure 1 caption + §1 inoculation paragraph (N1, N3)
- [ ] Tail-policy conditional wording + lmer estimand paragraph (N4)
- [ ] Pooled-Spearman definition paragraph (§11)
- [ ] All new files ASCII-safe; seeds logged; verdict files dated

---

## 14. Explicit non-goals (do not do these)

- Do not re-run or alter H1–H5 executed results, the EQM correction chain, or the ANOVA decomposition inputs, except where a task above explicitly requires a robustness variant (V1 calibration subset, V3 re-calibrations). The base-case numbers must remain bit-identical.
- Do not add new GCMs, SSPs, ensemble members, or catchments.
- Do not treat the lmer sensitivity as the primary H4 estimator.
- Do not use CAMELS-IND-Proj as substrate (Track B stays audit-only).
- Do not extrapolate the tail-policy conclusion beyond low-flow indicators.
- Do not claim the framework is validated until V2's acceptance criteria are met — if V2 fails, the paper's claims must be weakened in the text, not the criteria.
