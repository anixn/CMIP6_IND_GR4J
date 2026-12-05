#!/usr/bin/env Rscript
# run_all.R -- single entry point for the CMIP6_IND_GR4J analysis chain.
# ---------------------------------------------------------------------------
# Runs the stages in the order fixed by the phase map in AGENTS.md. Each stage
# is either an R Markdown notebook (rendered) or a plain R producer (run with
# Rscript). Setup notebooks (QED_00_setup.Rmd, HYD_00_setup.Rmd) are not
# stages: every downstream notebook purls and sources them itself.
#
# Nothing here duplicates a threshold, a period or a seed. Those live in the
# notebooks that own them (QED_00_setup.Rmd, HYD_00_setup.Rmd,
# VALID_00_setup.R) and are read from there.
#
# Usage, from the project root:
#   Rscript run_all.R --list                  print the stage table (default)
#   Rscript run_all.R --all --dry-run         print what --all would run
#   Rscript run_all.R --all                   run every stage in order
#   Rscript run_all.R --from lowflow_metrics  run from that stage to the end
#   Rscript run_all.R --stage gr6j_calibrate  run exactly one stage
#
# A stage stops the run on the first failing step. Caches written by the
# VALID_* producers make an interrupted validation stage resumable.
# ---------------------------------------------------------------------------

# Stages live in 02_scripts/; the entry point stays at the project root so a
# single command runs the whole chain from there (toolkit R1/R3).
script_dir <- "02_scripts"
rmd <- function(path) list(kind = "rmd", path = file.path(script_dir, path))
rs  <- function(path, args = character())
   list(kind = "r", path = file.path(script_dir, path), args = args)

stages <- list(
  qed_aggregate = list(
    title = "Aggregate raw CMIP6 to catchment means",
    steps = list(rmd("QED_05_aggregate_cmip6.Rmd"))),
  qed_inventory = list(
    title = "Inventory, availability, tiers and forcing QA",
    steps = list(rmd("QED_10_inventory_tiers.Rmd"))),
  qed_qm = list(
    title = "Seasonal EQM fit and apply",
    steps = list(rmd("QED_20_qm_fit_apply.Rmd"))),
  qed_rank = list(
    title = "Out-of-sample forcing ranking and report",
    steps = list(rmd("QED_30_rank_and_report.Rmd"))),
  qed_ssp_aggregate = list(
    title = "Aggregate SSP CMIP6 to catchment means",
    steps = list(rmd("QED_40_ssp_aggregate.Rmd"))),
  qed_ssp_apply = list(
    title = "Apply EQM to the SSP leg",
    steps = list(rmd("QED_50_ssp_apply.Rmd"))),

  hyd_inputs = list(
    title = "Build GR4J model inputs",
    steps = list(rmd("HYD_10_inputs.Rmd"))),
  hyd_calibrate = list(
    title = "Calibrate GR4J (1982-2000, 1981 warm-up)",
    steps = list(rmd("HYD_20_calibrate.Rmd"))),
  hyd_simulate = list(
    title = "Simulate GR4J discharge (2001-2014)",
    steps = list(rmd("HYD_30_simulate.Rmd"))),

  lowflow_metrics = list(
    title = "Low-flow metric layer (metric_version v1)",
    steps = list(rmd("LOWFLOW_00_metrics.Rmd"))),
  lowflow_ranks = list(
    title = "H1 composite ranking",
    steps = list(rmd("LOWFLOW_10_ranks.Rmd"))),

  gr6j_calibrate = list(
    title = "Calibrate GR6J under identical windows",
    steps = list(rmd("GR6J_20_calibrate.Rmd"))),
  gr6j_divergence = list(
    title = "H2 structural divergence",
    steps = list(rmd("GR6J_30_divergence.Rmd"))),
  gr6j_cmip = list(
    title = "GR6J metrics under CMIP6 forcing",
    steps = list(rmd("GR6J_40_cmip_metrics.Rmd"))),

  prop_indices = list(
    title = "SPI/SRI indices",
    steps = list(rmd("PROP_00_indices.Rmd"))),
  prop_lag = list(
    title = "H3 SPI-12 to SRI-12 propagation lag",
    steps = list(rmd("PROP_10_lag.Rmd"))),

  decomp_anova = list(
    title = "H4 variance decomposition",
    steps = list(rmd("DECOMP_00_anova.Rmd"))),
  decomp_ssp = list(
    title = "SSP low-flow metrics for the decomposition",
    steps = list(rmd("DECOMP_10_ssp_metrics.Rmd"))),

  struct_calibrate = list(
    title = "Six-structure calibration (1982-2000) and roster log",
    steps = list(
      rs("STRUCT_09_exclusions.R"),
      rs("STRUCT_10_calibrate.R", c("1", "4")),
      rs("STRUCT_10_calibrate.R", c("2", "4")),
      rs("STRUCT_10_calibrate.R", c("3", "4")),
      rs("STRUCT_10_calibrate.R", c("4", "4")),
      rs("STRUCT_10b_combine.R"))),
  struct_skill = list(
    title = "Skill table and optimiser check",
    steps = list(
      rs("STRUCT_05_skill_table.R"),
      rs("STRUCT_15_optimiser_check.R"))),
  struct_project = list(
    title = "Project the six structures under the corrected GCMs",
    steps = list(
      rs("STRUCT_20_project.R", c("1", "4")),
      rs("STRUCT_20_project.R", c("2", "4")),
      rs("STRUCT_20_project.R", c("3", "4")),
      rs("STRUCT_20_project.R", c("4", "4")))),
  struct_decompose = list(
    title = "Exact variance partition and mean-flow placebo",
    steps = list(
      rs("STRUCT_30_decompose.R"),
      rs("STRUCT_52_placebo_audit.R"))),
  struct_audit = list(
    title = "Pre-submission audits",
    steps = list(
      rs("STRUCT_55_param_audit.R"),
      rs("STRUCT_60_audit.R"),
      rs("STRUCT_61_gcm_family.R"),
      rs("STRUCT_63_negative_audit.R"),
      rs("STRUCT_65_bound_audit.R"),
      rs("STRUCT_67_gcm_drop_added.R"))),
  struct_report = list(
    title = "Paper numbers, LaTeX tables and audit table",
    steps = list(
      rs("STRUCT_50_design_rule.R"),
      rs("STRUCT_40_report.R"),
      rs("STRUCT_45_latex_tables.R"),
      rs("STRUCT_46_paper_tables.R"),
      rs("STRUCT_51_tail.R"),
      rs("STRUCT_62_audit_table.R"),
      rs("STRUCT_70_mean_shares.R"))),
  struct_high_tail = list(
    title = "Upper-tail precipitation frequency",
    steps = list(
      rs("STRUCT_68_pr_high_tail.R", c("1", "4")),
      rs("STRUCT_68_pr_high_tail.R", c("2", "4")),
      rs("STRUCT_68_pr_high_tail.R", c("3", "4")),
      rs("STRUCT_68_pr_high_tail.R", c("4", "4")),
      rs("STRUCT_69_pr_high_tail_summary.R"))),

  bench_ingest = list(
    title = "H5 ingest CAMELS-IND-Proj",
    steps = list(rmd("BENCH_00_ingest_lstm.Rmd"))),
  bench_lowflow = list(
    title = "H5 low-flow benchmark",
    steps = list(rmd("BENCH_10_lowflow_eval.Rmd"))),

  valid_v1 = list(
    title = "V1 instrument certification",
    steps = list(rmd("VALID_10_hyd_lowflow_validation.Rmd"))),
  valid_v2 = list(
    title = "V2 perfect-model validation",
    steps = list(
      rs("VALID_20_cache.R", "4"),
      rs("VALID_20_compute.R", c("series", "4")),
      rs("VALID_20_metrics.R", "4"),
      rmd("VALID_20_perfect_model.Rmd"))),
  valid_v3 = list(
    title = "V3 differential split-sample",
    steps = list(
      rs("VALID_30_compute.R", "4"),
      rmd("VALID_30_differential_split.Rmd"))),
  valid_v4 = list(
    title = "V4 SPI/SRI robustness and lag power",
    steps = list(
      rs("VALID_40_compute.R", "4"),
      rmd("VALID_40_propagation_robustness.Rmd")))
)

stage_order <- c(
  "qed_aggregate", "qed_inventory", "qed_qm", "qed_rank",
  "qed_ssp_aggregate", "qed_ssp_apply",
  "hyd_inputs", "hyd_calibrate", "hyd_simulate",
  "lowflow_metrics", "lowflow_ranks",
  "gr6j_calibrate", "gr6j_divergence", "gr6j_cmip",
  "prop_indices", "prop_lag",
  "decomp_anova", "decomp_ssp",
  "struct_calibrate", "struct_skill", "struct_project", "struct_decompose",
  "struct_audit", "struct_report", "struct_high_tail",
  "bench_ingest", "bench_lowflow",
  "valid_v1", "valid_v2", "valid_v3", "valid_v4"
)

describe_step <- function(s) {
  if (s$kind == "rmd") return(sprintf("render %s", s$path))
  sprintf("Rscript %s %s", s$path, paste(s$args, collapse = " "))
}

print_stages <- function() {
  cat("CMIP6_IND_GR4J -- analysis stages (in run order)\n\n")
  for (i in seq_along(stage_order)) {
    nm <- stage_order[i]
    cat(sprintf("%2d. %-18s %s\n", i, nm, stages[[nm]]$title))
    for (s in stages[[nm]]$steps) cat(sprintf("      %s\n", describe_step(s)))
  }
  cat("\nUsage:\n")
  cat("  Rscript run_all.R --all\n")
  cat("  Rscript run_all.R --from <stage>\n")
  cat("  Rscript run_all.R --stage <stage>\n")
  cat("  Rscript run_all.R --all --dry-run\n")
}

run_stage <- function(nm, dry) {
  st <- stages[[nm]]
  cat(sprintf("\n== %s -- %s ==\n", nm, st$title))
  for (s in st$steps) {
    cat(sprintf("  %s\n", describe_step(s)))
    if (dry) next
    if (s$kind == "rmd") {
      ok <- tryCatch({
        rmarkdown::render(s$path, quiet = TRUE)
        TRUE
      }, error = function(e) {
        message("render error: ", conditionMessage(e))
        FALSE
      })
      if (!ok) stop(sprintf("stage %s failed at %s", nm, s$path), call. = FALSE)
    } else {
      rscript <- file.path(R.home("bin"), "Rscript")
      status <- system2(rscript, c(s$path, s$args))
      if (!identical(status, 0L)) {
        stop(sprintf("stage %s failed at %s (exit %s)", nm, s$path, status),
             call. = FALSE)
      }
    }
  }
}

args <- commandArgs(trailingOnly = TRUE)

if (length(args) == 0L || "--help" %in% args || "-h" %in% args) {
  print_stages()
  quit(save = "no", status = 0L)
}

value_of <- function(flag) {
  i <- match(flag, args)
  if (is.na(i) || i == length(args)) return(NULL)
  args[i + 1L]
}

if ("--list" %in% args) {
  print_stages()
  quit(save = "no", status = 0L)
}

dry <- "--dry-run" %in% args

selected <- NULL
if ("--all" %in% args) {
  selected <- stage_order
} else if (!is.null(value_of("--from"))) {
  from <- value_of("--from")
  if (!from %in% stage_order) stop("unknown stage: ", from, call. = FALSE)
  selected <- stage_order[seq.int(match(from, stage_order), length(stage_order))]
} else if (!is.null(value_of("--stage"))) {
  one <- value_of("--stage")
  if (!one %in% stage_order) stop("unknown stage: ", one, call. = FALSE)
  selected <- one
} else {
  stop("no action requested; use --list, --all, --from <stage> or --stage <stage>",
       call. = FALSE)
}

for (nm in selected) run_stage(nm, dry)

cat("\nDone.\n")
