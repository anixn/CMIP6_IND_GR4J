# STRUCT_71_literal_check.R -- fail if a 3-decimal result is typed into the
# manuscript instead of being read from a macro.
#
#   Rscript 02_scripts/STRUCT_71_literal_check.R
#
# The manuscript's result numbers are defined in paper_numbers_log.tex. This
# check scans paper.tex (prose and captions, excluding equations, math and
# graphics paths) for decimal literals with three or more digits and fails on
# any that is not a macro value. Method settings with two decimals (0.05, 0.10,
# 0.01), years, counts and percentages are not flagged.
#
# Output: 03_results/paper_literal_check.csv

suppressPackageStartupMessages({ library(data.table) })
root <- "."
tex_fp <- file.path(root, "05_documents/manuscript/paper.tex")
mac_fp <- file.path(root, "03_results/struct/paper_numbers_log.tex")
if (!file.exists(tex_fp)) stop("paper.tex not found; run from the repository root")
if (!file.exists(mac_fp)) stop("paper_numbers_log.tex not found")

t <- paste(readLines(tex_fp, warn = FALSE), collapse = "\n")
t <- gsub("%[^\n]*", " ", t)
t <- gsub("\\\\begin\\{equation\\}.*?\\\\end\\{equation\\}", " ", t, perl = TRUE)
t <- gsub("\\\\includegraphics(\\[[^]]*\\])?\\{[^}]*\\}", " ", t, perl = TRUE)
t <- gsub("\\$[^$]*\\$", " ", t, perl = TRUE)

mac <- paste(readLines(mac_fp, warn = FALSE), collapse = "\n")
mm <- gregexpr("\\\\newcommand\\{\\\\([^}]+)\\}\\{([^}]*)\\}", mac, perl = TRUE)
m <- regmatches(mac, mm)[[1]]
vals <- sub("^.*\\}\\{", "", m)
vals <- sub("\\}$", "", vals)
vals <- gsub("\\{,\\}", "", vals)
vals <- vals[grepl("^[-]?[0-9]+(\\.[0-9]+)?$", vals)]
vals <- unique(vals)

hit <- gregexpr("(?<![0-9.])[0-9]+\\.[0-9]{3,}(?![0-9])", t, perl = TRUE)
lit <- regmatches(t, hit)[[1]]
if (!length(lit)) {
   fwrite(data.table(line = integer(), literal = character(), status = character()),
          file.path(root, "03_results/paper_literal_check.csv"))
   cat("literal check: no 3-decimal prose literals\n")
   quit(save = "no", status = 0L)
}

pos <- hit[[1]]
line_of <- function(p) {
   before <- substr(t, 1, p - 1L)
   length(gregexpr("\n", before, fixed = TRUE)[[1]]) + 1L
}
ok <- vapply(lit, function(x) {
   any(abs(as.numeric(x) - as.numeric(vals)) < 5e-4)
}, logical(1))
out <- data.table(line = vapply(pos, line_of, integer(1)),
                  literal = lit, status = ifelse(ok, "macro", "hand-typed"))
fwrite(out, file.path(root, "03_results/paper_literal_check.csv"))
print(out)
if (any(!ok)) {
   stop("hand-typed 3-decimal literals in paper.tex: ",
        paste(unique(out[status == "hand-typed"]$literal), collapse = ", "),
        " (see 03_results/paper_literal_check.csv)")
}
cat("literal check: all", nrow(out), "3-decimal prose literals are macro-driven\n")
