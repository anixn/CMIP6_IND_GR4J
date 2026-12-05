# compile_paper.R -- build 05_documents/manuscript/paper.pdf from 05_documents/manuscript/paper.tex
#
# The manuscript is a Copernicus Publications LaTeX file (Hydrology and Earth
# System Sciences). The pipeline is pdflatex -> bibtex -> pdflatex -> pdflatex,
# run inside 05_documents/manuscript/ so the class files and figures/ resolve.
#
#   Rscript 05_documents/manuscript/compile_paper.R
#
# Requires a TeX installation with pdflatex and bibtex on PATH (TinyTeX is
# fine). No R package beyond base is needed.

options(width = 120)

dir <- file.path("05_documents", "manuscript")
tex <- "paper.tex"
if (!file.exists(file.path(dir, tex))) {
   stop("05_documents/manuscript/paper.tex not found; run from the repository root")
}

## result-like 3-decimal literals must come from paper_numbers_log.tex
lit_status <- system2(file.path(R.home("bin"), "Rscript"),
                      "02_scripts/STRUCT_71_literal_check.R")
if (!identical(as.integer(lit_status), 0L)) {
   stop("hand-typed number check failed; see 03_results/paper_literal_check.csv")
}

old_wd <- setwd(dir)
on.exit(setwd(old_wd), add = TRUE)

run <- function(cmd, args) {
   out <- suppressWarnings(system2(cmd, args, stdout = TRUE, stderr = TRUE))
   status <- attr(out, "status")
   if (!is.null(status) && status != 0) {
      cat(out, sep = "\n")
      stop(cmd, " failed with status ", status)
   }
   invisible(out)
}

have <- function(cmd) nzchar(Sys.which(cmd))
if (!have("pdflatex") || !have("bibtex")) {
   stop("pdflatex and bibtex must be on PATH (install TinyTeX: tinytex::install_tinytex())")
}

cat("pass 1/4: pdflatex\n"); run("pdflatex", c("-interaction=nonstopmode", tex))
cat("pass 2/4: bibtex\n");   run("bibtex",   "paper")
cat("pass 3/4: pdflatex\n"); run("pdflatex", c("-interaction=nonstopmode", tex))
cat("pass 4/4: pdflatex\n"); run("pdflatex", c("-interaction=nonstopmode", tex))

pdf <- "paper.pdf"
if (!file.exists(pdf)) stop("PDF was not produced -- check 05_documents/manuscript/paper.log")

# report unresolved citations or cross-references, but do not fail on them
log <- readLines("paper.log", warn = FALSE, encoding = "latin1")
bad <- grep("(Citation|Reference).*undefined", log, value = TRUE, useBytes = TRUE)
if (length(bad)) {
   cat("WARNING: undefined citations/references:\n")
   cat(head(bad, 10), sep = "\n")
} else {
   cat("no undefined citations/references\n")
}

cat("built", file.path(dir, pdf), "-", file.size(pdf), "bytes,",
    format(Sys.time()), "\n")
