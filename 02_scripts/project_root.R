# project_root.R -- resolve the repository root without an absolute path.
#
# Toolkit R3: paths must be project-relative and a machine-specific absolute
# path must never be required. The project root is the directory that holds the
# git marker, found by walking up from the working directory, so the same code
# works whether a stage is started from the project root
# (`Rscript 02_scripts/STRUCT_30_decompose.R`) or from inside `02_scripts/`
# (a notebook rendered by knitr, where the working directory is the document
# directory).
#
# Sourced by every *_00_setup file; nothing else should define a root.

project_root <- function(start = getwd()) {
   p <- normalizePath(start, winslash = "/", mustWork = FALSE)
   repeat {
      if (file.exists(file.path(p, ".git"))) return(p)
      parent <- dirname(p)
      if (identical(parent, p)) {
         stop("project_root(): no git marker above ", start,
              " -- run from inside the repository", call. = FALSE)
      }
      p <- parent
   }
}

# Locate a file that may sit either beside the caller or under 02_scripts/, so a
# stage script can be started from the project root or from its own directory.
project_file <- function(name, subdir = "02_scripts") {
   cand <- c(name, file.path(subdir, name))
   hit <- cand[file.exists(cand)]
   if (!length(hit)) {
      stop("project_file(): cannot find ", name, " from ", getwd(),
           call. = FALSE)
   }
   hit[[1]]
}
