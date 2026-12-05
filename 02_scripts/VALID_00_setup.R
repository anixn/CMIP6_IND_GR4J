# VALID_00_setup.R -- global guardrails for the validation leg
# ---------------------------------------------------------------------------
# Implements section 1 of hess_revision_work_package.md (HESS/JoH revision).
# Sourced by every VALID_* analysis unit (VALID_10, VALID_20, VALID_30,
# VALID_40, VALID_50). Nothing here writes to the executed result trees:
# all new outputs go to 01_data/processed/valid/.
#
# This file is ASCII-only by rule (guardrail 11). No smart quotes, no raw
# rho / +/- / x glyphs. Use "rho", "+/-", "x".
# ---------------------------------------------------------------------------

## ---------------------------------------------------------------------------
## 0. Root and directories
## ---------------------------------------------------------------------------
## Root is resolved from the git marker, never typed (toolkit R3).
source(c("project_root.R", file.path("02_scripts", "project_root.R"))[
   file.exists(c("project_root.R", file.path("02_scripts", "project_root.R")))][1])

valid_root    <- Sys.getenv("VALID_ROOT", unset = project_root())
# Shared periods and seed: one authoritative source (toolkit R3).
source(project_file("project_config.R"))
valid_dir     <- file.path(valid_root, "01_data/processed", "valid")
valid_log_dir <- file.path(valid_root, "01_data/processed", "logs")
dir.create(valid_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(valid_log_dir, recursive = TRUE, showWarnings = FALSE)

## ---------------------------------------------------------------------------
## 1. Guardrail 2 -- roster numbers are exact and never interchangeable
## ---------------------------------------------------------------------------
# 472 = setting (CAMELS-IND universe)
# 242 = Tier-1/2 with >= 30 % observed Q
# 192 = calibrated under both structures (64/64/64 aridity terciles)
# 172 = H2 base case (paired low-flow metrics available)
#  78 = H1 composite (non-ephemeral catchments)
# 167 = frozen propagation lags
#  22 = historical GCM pool
# 180 = H4 summary cells; 11520 = H4 cells
valid_roster <- c(
   setting            = 472L,
   tier12             = 242L,
   calibrated         = 192L,
   h2_base            = 172L,
   h1_composite       =  78L,
   propagation        = 167L,
   gcm_pool           =  22L,
   h4_cells           = 11520L,
   h4_summary_cells   = 180L,
   h4_dropped_cells   =   6L
)
valid_tercile_n <- 64L   # 3 x 64 = 192

# Assert-and-return: use wherever a document or table claims a roster n.
# Any mismatch is a hard error, never a warning.
valid_claim_n <- function(n, key, what = key) {
   if (!key %in% names(valid_roster))
      stop("valid_claim_n: unknown roster key '", key, "'", call. = FALSE)
   expected <- valid_roster[[key]]
   if (!identical(as.integer(n), as.integer(expected)))
      stop(sprintf("guardrail 2 violated: %s claims n = %s but the roster fixes %s = %d",
                   what, format(n), key, expected), call. = FALSE)
   as.integer(expected)
}

# Coverage claim for the GCM shortlist (guardrail 5): 14/13/13/14, never padded.
valid_gcm_coverage <- c(ssp126 = 14L, ssp245 = 13L, ssp370 = 13L, ssp585 = 14L)
valid_assert_coverage <- function(cov, what = "GCM coverage") {
   cov <- as.integer(cov)
   if (!identical(unname(cov), unname(valid_gcm_coverage)))
      stop(sprintf("guardrail 5 violated: %s is %s, expected %s (14/13/13/14)",
                   what, paste(cov, collapse = "/"),
                   paste(valid_gcm_coverage, collapse = "/")), call. = FALSE)
   invisible(TRUE)
}

## ---------------------------------------------------------------------------
## 2. Guardrails 3 and 4 -- seed and bootstrap defaults
## ---------------------------------------------------------------------------
valid_seed      <- proj_seed   # reused from H1/H4: comparable bootstraps
valid_boot_n    <- 1000L
valid_boot_unit <- "catchment" # never rows: factor levels are not independent

# Start one RNG stream per table. Do NOT reseed inside the per-cell loop: the
# stream is consumed in table order, so the whole table is reproducible from
# the single seed above (and no new seed is invented).
valid_boot_begin <- function(seed = valid_seed) {
   set.seed(as.integer(seed))
   invisible(seed)
}

valid_boot_index <- function(n, boot_n = valid_boot_n) {
   matrix(sample.int(n, n * boot_n, replace = TRUE), nrow = boot_n)
}

# Bootstrap CI of a median (percentile method), from the current RNG stream.
valid_boot_median <- function(x, probs = c(0.025, 0.975), boot_n = valid_boot_n) {
   x <- x[is.finite(x)]
   n <- length(x)
   if (n < 3L)
      return(c(n = n, est = if (n) stats::median(x) else NA_real_,
               lo = NA_real_, hi = NA_real_))
   idx  <- valid_boot_index(n, boot_n)
   boot <- apply(idx, 1L, function(i) stats::median(x[i]))
   qs   <- stats::quantile(boot, probs = probs, names = FALSE, type = 7)
   c(n = n, est = stats::median(x), lo = qs[1], hi = qs[2])
}

# Bootstrap CI of a proportion (percentile method), from the current stream.
valid_boot_share <- function(is_true, probs = c(0.025, 0.975), boot_n = valid_boot_n) {
   x <- is_true[!is.na(is_true)]
   n <- length(x)
   if (n < 3L)
      return(c(n = n, est = if (n) mean(x) else NA_real_, lo = NA_real_, hi = NA_real_))
   idx  <- valid_boot_index(n, boot_n)
   boot <- apply(idx, 1L, function(i) mean(x[i]))
   qs   <- stats::quantile(boot, probs = probs, names = FALSE, type = 7)
   c(n = n, est = mean(x), lo = qs[1], hi = qs[2])
}

## ---------------------------------------------------------------------------
## 3. Guardrail 6 -- the 2061-2080 archive gap is excluded by design
## ---------------------------------------------------------------------------
valid_gap <- c(as.Date("2061-01-01"), as.Date("2080-12-31"))
valid_assert_no_gap <- function(dates, what = "analysis window") {
   d <- as.Date(dates)
   if (any(d >= valid_gap[1] & d <= valid_gap[2]))
      stop("guardrail 6 violated: ", what, " intersects the 2061-2080 archive gap",
           call. = FALSE)
   invisible(TRUE)
}

## ---------------------------------------------------------------------------
## 4. Guardrail 8 -- pre-registration before inspection
## ---------------------------------------------------------------------------
valid_hash <- function(path) {
   if (!file.exists(path)) return(NA_character_)
   unname(tools::md5sum(path))
}

valid_prereg_path <- function(task) {
   file.path(valid_dir, task, paste0(task, "_pre_registration.md"))
}

# Writes a pre-registration exactly once. Never overwrites: a pre-registration
# that can be edited after the numbers are seen is not a pre-registration.
valid_preregister <- function(task, lines) {
   path <- valid_prereg_path(task)
   if (file.exists(path))
      stop("guardrail 8: pre-registration for '", task,
           "' already exists and is never overwritten (", path, ")", call. = FALSE)
   valid_write_lines(c(lines,
      "",
      sprintf("**Registered:** %s (before the corresponding numbers were inspected).",
              format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
      "**File hash (md5):** recorded in the task verdict file.",
      ""), path)
   cat("pre-registration written:", path, "\n")
   invisible(path)
}

valid_require_preregistration <- function(task) {
   path <- valid_prereg_path(task)
   if (!file.exists(path))
      stop("guardrail 8: no pre-registration for '", task,
           "' -- write it before looking at the numbers", call. = FALSE)
   cat("pre-registration:", basename(path), "| md5", valid_hash(path), "\n")
   invisible(path)
}

## ---------------------------------------------------------------------------
## 5. Guardrail 1 -- executed results are read-only
## ---------------------------------------------------------------------------
valid_protected_dirs <- c("lowflow", "gr6j", "prop", "decomp", "bench")

valid_protected_files <- function() {
   d <- file.path(valid_root, "01_data/processed", valid_protected_dirs)
   f <- unlist(lapply(d, function(x)
      list.files(x, recursive = TRUE, full.names = TRUE)), use.names = FALSE)
   nb <- list.files(valid_root, pattern = "^(QED|HYD)_[0-9].*[.]Rmd$",
                    full.names = TRUE)
   sort(unique(c(f, nb)))
}

valid_digest <- function() {
   f <- valid_protected_files()
   md <- tools::md5sum(f)
   data.frame(file = sub(paste0(valid_root, "/"), "", names(md), fixed = TRUE),
              md5 = unname(md), stringsAsFactors = FALSE)
}

valid_digest_path <- file.path(valid_dir, ".protected_digest.csv")

# First call snapshots; later calls verify. Any change is a hard error.
valid_digest_check <- function() {
   now <- valid_digest()
   if (!file.exists(valid_digest_path)) {
      data.table::fwrite(now, valid_digest_path)
      cat("guardrail 1: snapshot taken of", nrow(now), "executed files\n")
      return(invisible(TRUE))
   }
   ref <- data.table::fread(valid_digest_path)
   m <- merge(ref, now, by = "file", all = TRUE, suffixes = c("_ref", "_now"))
   changed <- m$file[is.na(m$md5_ref) | is.na(m$md5_now) | m$md5_ref != m$md5_now]
   if (length(changed))
      stop("guardrail 1 violated: executed results changed -> ",
           paste(utils::head(changed, 8), collapse = ", "),
           if (length(changed) > 8) sprintf(" (+%d more)", length(changed) - 8) else "",
           call. = FALSE)
   cat("guardrail 1: executed results unchanged (", nrow(now), " files)\n", sep = "")
   invisible(TRUE)
}

## ---------------------------------------------------------------------------
## 6. Guardrail 10 -- EQM extrapolation flags are always counted
## ---------------------------------------------------------------------------
valid_flag_cols <- c("within_range", "extrapolated_low", "extrapolated_high",
                     "source_nan")

valid_flag_summary <- function(dt, label = "series") {
   miss <- setdiff(valid_flag_cols, names(dt))
   if (length(miss))
      stop("guardrail 10 violated: ", label, " lacks flag column(s): ",
           paste(miss, collapse = ", "), call. = FALSE)
   out <- vapply(valid_flag_cols, function(k) sum(as.logical(dt[[k]]), na.rm = TRUE),
                 numeric(1))
   c(n = nrow(dt), out,
     extrapolation_share = if (nrow(dt)) (out[["extrapolated_low"]] +
        out[["extrapolated_high"]]) / nrow(dt) else NA_real_)
}

## ---------------------------------------------------------------------------
## 7. Guardrail 12 -- local inputs only, missing input is a logged skip
## ---------------------------------------------------------------------------
valid_require_files <- function(paths, module) {
   miss <- paths[!file.exists(paths)]
   if (length(miss)) {
      valid_exclusion(module, NA_character_, "missing_input",
                      paste(utils::head(miss, 5), collapse = "; "))
      stop("guardrail 12: missing local input(s): ",
           paste(utils::head(miss, 5), collapse = ", "), call. = FALSE)
   }
   invisible(TRUE)
}

## ---------------------------------------------------------------------------
## 8. Guardrails 7 and 11 -- no silent drops; ASCII-safe outputs
## ---------------------------------------------------------------------------
valid_exclusion <- function(module, catchment, reason_code, detail) {
   path <- file.path(valid_log_dir, paste0(module, "_exclusions.csv"))
   new <- !file.exists(path)
   data.table::fwrite(
      data.table::data.table(module = module, catchment = catchment,
                             reason_code = reason_code, detail = detail),
      path, append = !new)
   invisible(path)
}

valid_ascii_ok <- function(x) {
   !anyNA(iconv(as.character(x), "UTF-8", "ASCII"))
}

valid_write_lines <- function(lines, path) {
   lines <- as.character(lines)
   bad <- which(!valid_ascii_ok(lines))
   if (length(bad))
      stop("guardrail 11: non-ASCII characters in line(s) ",
           paste(utils::head(bad, 5), collapse = ", "), " of ", basename(path),
           call. = FALSE)
   dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
   con <- file(path, open = "wb")
   on.exit(close(con), add = TRUE)
   writeLines(lines, con, useBytes = TRUE)
   invisible(path)
}

valid_write_csv <- function(dt, path) {
   dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
   data.table::fwrite(dt, path, na = "NA")
   raw <- readBin(path, "raw", file.size(path))
   if (any(raw > as.raw(127)))
      stop("guardrail 11: non-ASCII byte in ", basename(path), call. = FALSE)
   invisible(path)
}

## ---------------------------------------------------------------------------
## 9. Guardrail 9 -- saturation honesty (documentation constant)
## ---------------------------------------------------------------------------
valid_inference_rule <- paste(
   "Saturation: the per-cell factorial has 0 residual df, so no F-test, no",
   "p-value and no per-cell CI is reported from the ANOVA. Inference is the",
   "pre-registered rule plus the catchment bootstrap only.")

## ---------------------------------------------------------------------------
## 10. Registry + self-test
## ---------------------------------------------------------------------------
valid_guardrails <- function() {
   data.frame(
      id = 1:12,
      guardrail = c(
         "Executed results are read-only",
         "Roster numbers exact, never interchangeable",
         "Seed 20261118 reused; new seeds logged",
         "Bootstrap: 1000 resamples, catchment unit",
         "GCM coverage 14/13/13/14, never padded",
         "2061-2080 gap excluded, never interpolated",
         "Negative results reported; n always explicit",
         "Pre-registration before inspection",
         "No ANOVA inference under saturation",
         "EQM flags counted in every corrected series",
         "New files ASCII-safe",
         "Local inputs only; missing input is a logged skip"),
      enforcement = c(
         "valid_digest_check() md5 snapshot of 01_data/processed/{lowflow,gr6j,prop,decomp,bench} + QED_*/HYD_* notebooks; hard error on change",
         "valid_claim_n(n, key) asserts a claimed n against valid_roster; valid_assert_coverage() for 14/13/13/14",
         "valid_seed = 20261118; valid_boot_begin() sets one stream per table",
         "valid_boot_n = 1000; valid_boot_median()/valid_boot_share() resample catchments",
         "valid_gcm_coverage; valid_assert_coverage()",
         "valid_gap; valid_assert_no_gap(dates) on every window",
         "valid_exclusion() writes module/catchment/reason_code/detail; tables carry n",
         "valid_preregister() writes once and refuses overwrite; valid_require_preregistration() gates the analysis chunk",
         "valid_inference_rule constant quoted in verdict files",
         "valid_flag_summary() refuses a corrected series without the four flag columns",
         "valid_write_lines()/valid_write_csv() refuse non-ASCII output",
         "valid_require_files() logs missing_input and stops instead of fetching"),
      stringsAsFactors = FALSE)
}

valid_selftest <- function(write_registry = TRUE) {
   ok <- TRUE
   chk <- function(label, expr) {
      res <- tryCatch({ force(expr); TRUE }, error = function(e) {
         cat("  FAIL:", label, "--", conditionMessage(e), "\n"); FALSE })
      if (res) cat("  PASS:", label, "\n")
      ok <<- ok && res
   }
   cat("VALID_00 guardrail self-test\n")
   chk("roster arithmetic 3 x 64 = 192",
       stopifnot(valid_tercile_n * 3L == valid_roster[["calibrated"]]))
   chk("roster key rejected when wrong",
       stopifnot(inherits(try(valid_claim_n(191L, "calibrated"), silent = TRUE),
                          "try-error")))
   chk("coverage 14/13/13/14 accepted",
       valid_assert_coverage(c(14L, 13L, 13L, 14L)))
   chk("padded coverage rejected",
       stopifnot(inherits(try(valid_assert_coverage(c(14L, 14L, 14L, 14L)),
                              silent = TRUE), "try-error")))
   chk("gap window rejected",
       stopifnot(inherits(try(valid_assert_no_gap(seq(as.Date("2060-12-31"),
                                                     by = "day", length.out = 800)),
                              silent = TRUE), "try-error")))
   chk("non-ASCII rejected by writer",
       stopifnot(inherits(try(valid_write_lines("rho = 0.5", tempfile()), silent = TRUE),
                          "try-error") == FALSE &&
                    inherits(try(valid_write_lines("caf\u00e9", tempfile()),
                                 silent = TRUE), "try-error")))
   chk("bootstrap reproducible from the seed", {
      valid_boot_begin(); a <- valid_boot_median(stats::rnorm(50))
      valid_boot_begin(); b <- valid_boot_median(stats::rnorm(50))
      stopifnot(identical(a, b))
   })
   chk("bootstrap returns n, est, lo, hi",
       stopifnot(identical(names(valid_boot_median(1:20)), c("n", "est", "lo", "hi"))))
   chk("executed results unchanged", valid_digest_check())

   if (write_registry) {
      g <- valid_guardrails()
      valid_write_lines(c(
         "# VALID_00 -- global guardrail registry",
         "",
         paste0("**Created:** ", format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
                " | source: `VALID_00_setup.R` | spec: hess_revision_work_package.md section 1"),
         "",
         "Guardrails are enforced in code, not in prose. Each row names the",
         "function that fails loudly when the rule is broken. The read-only",
         "snapshot of executed results lives in `01_data/processed/valid/.protected_digest.csv`",
         "and is verified at the end of every VALID_* unit.",
         "",
         "| # | guardrail | enforcement |",
         "|---|---|---|",
         sprintf("| %d | %s | %s |", g$id, g$guardrail, g$enforcement),
         "",
         "**Bootstrap defaults:** 1000 resamples, catchment as the resampling",
         "unit, one RNG stream from seed 20261118 per table (stream consumed in",
         "table order, so the table is reproducible and no new seed is invented).",
         "",
         "**Roster constants:**",
         "",
         paste0("- ", names(valid_roster), " = ", valid_roster),
         "",
         paste0("**Self-test result:** ",
                if (ok) "all checks passed" else "FAILURES ABOVE"),
         ""), file.path(valid_dir, "valid_00_guardrails.md"))
      cat("registry written:", file.path(valid_dir, "valid_00_guardrails.md"), "\n")
   }
   invisible(ok)
}
