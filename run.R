# Run in the repository root. See REPRODUCE.md for the two data boundaries.
options(encoding = "UTF-8")
if (.Platform$OS.type == "windows") {
  invisible(Sys.setlocale("LC_CTYPE", "English_United States.utf8"))
}
args <- commandArgs(trailingOnly = TRUE)
root <- normalizePath(".", winslash = "/")
stopifnot(file.exists("docs/validation/version.yml"), file.exists("R/20_check.R"))

if (identical(args, "--analyse")) {
  source("R/restricted.R", encoding = "UTF-8")
} else {
  draw <- length(args) == 2L && args[1] == "--figures"
  if (identical(args, "--selftest")) {
    setwd("docs")
    source(file.path(root, "R/match.R"), encoding = "UTF-8")
    stopifnot(match_selftest())
    source(file.path(root, "R/fixtures.R"), encoding = "UTF-8")
    setwd(root)
    message("Matching and dictionary fixtures passed.")
  } else if (length(args) && !draw) {
    stop("Usage: Rscript run.R [--selftest | --figures OUTPUT_DIRECTORY | --analyse]")
  }
  if (draw) {
    out <- args[2]
    if (!nzchar(out) || file.exists(out)) stop("Please choose a new output directory.")
    stopifnot(dir.create(out, recursive = TRUE))
    out <- normalizePath(out, winslash = "/")
  }
  setwd("docs")
  source(file.path(root, "R/20_check.R"), encoding = "UTF-8")
}
