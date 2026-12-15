# Run from the working paper directory. This uses the open aggregates only.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !nzchar(args[1L]) || file.exists(args[1L])) {
  stop("Supply a new output directory, for example Rscript --vanilla reproduce.R rebuilt")
}
needed <- c("data.table", "digest", "yaml", "ggplot2")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Please install ", paste(missing, collapse = ", "))
stopifnot(file.exists("R/check.R"), file.exists("paper.tex"), file.exists("version.yml"))
if (file.exists("SHA256SUMS.txt")) {
  entries <- readLines("SHA256SUMS.txt", warn = FALSE)
  keys <- substring(entries, 67L)
  stopifnot(all(grepl("^[0-9a-f]{64}  [A-Za-z0-9_.\\-/]+$", entries, perl = TRUE)),
            !any(grepl("(^/|(^|/)\\.\\.(/|$))", keys)), !anyDuplicated(keys))
  for (j in seq_along(keys)) {
    if (!file.exists(keys[j]) || digest::digest(file = keys[j], algo = "sha256") != substr(entries[j], 1, 64)) {
      stop("Unexpected file contents. Check ", keys[j])
    }
  }
  message("All package checksums passed.")
}
run <- function(name) {
  path <- file.path("R", paste0(name, ".R"))
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", path))
  if (status != 0L) stop("Check failed in ", path)
}
run("check")
src <- normalizePath(".", winslash = "/")
target <- args[1L]
stopifnot(dir.create(target, recursive = TRUE))
files <- c("paper.tex", "version.yml", "analysis-record.csv", "design.md", "protocol.md", "figure-audit.csv",
           file.path("R",paste0(c("check","placement","figures","tables"),".R")),
           file.path("tex",paste0(c("framework","design","results","interpretation","appendix","references"),".tex")),
           file.path("tables",paste0(c("primary","secondary","flow","reconciliation","denominator","parser",
                                        "group-weight","forms-common","screen-flow","graph","pairs"),".csv")))
for (subdir in c("R","tex","tables","figures")) stopifnot(dir.create(file.path(target,subdir)))
stopifnot(all(file.copy(files, file.path(target,files))))
setwd(target)
for (step in c("placement","tables","figures","check")) run(step)
for (name in c("first-mention","components","omit-topic","review","F01.1","F01.2","F01.3")) {
  rel <- file.path("tables",paste0(name,".csv"))
  read <- function(f) data.table::fread(f, encoding="UTF-8", na.strings="NA")
  stopifnot(isTRUE(all.equal(read(rel), read(file.path(src,rel)), tolerance=1e-8, check.attributes=FALSE)))
}
for (name in c("checks","core","decomp","flow","increments","money","pairs","phrases","review","silent",
               "topic","years","F01.1","F01.2","F01.3")) {
  rel <- file.path("tex",paste0(name,".tex"))
  check <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)
  stopifnot(identical(check(rel), check(file.path(src,rel))))
}
message("Rebuilt public results and manuscript inputs in ",normalizePath(".",winslash="/"))
