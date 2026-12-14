# Called by the analysis subprocesses in the external working directory only.
if (.Platform$OS.type == "windows") {
  invisible(Sys.setlocale("LC_CTYPE", "English_United States.utf8"))
}
options(encoding = "UTF-8", warn = 1)
suppressPackageStartupMessages({
  library(DBI)
  library(duckdb)
  library(data.table)
  library(stringi)
  library(digest)
})
setDTthreads(3)
cache <- Sys.getenv("SENS_WORK")
frame <- Sys.getenv("SENS_FRAME")
archive <- Sys.getenv("SENS_ARCHIVE")
root <- Sys.getenv("SENS_ROOT")
stopifnot(nzchar(root), nzchar(cache), nzchar(frame), nzchar(archive),
          identical(normalizePath(".", winslash = "/"), cache),
          !startsWith(tolower(paste0(cache, "/")), tolower(paste0(root, "/"))))
cp <- function(...) file.path(cache, ...)
for (p in c("raw", "work", "matches", "validation", "tables")) {
  dir.create(cp(p), recursive = TRUE, showWarnings = FALSE)
}
connect <- function(threads = 3) {
  z <- dbConnect(duckdb())
  dbExecute(z, paste("set threads =", threads))
  dbExecute(z, "set memory_limit = '3GB'")
  dbExecute(z, "SET preserve_insertion_order = false")
  z
}
q <- function(x) paste0("'", gsub("'", "''", gsub("\\\\", "/", x), fixed = TRUE), "'")
map <- function(filename) fread(file.path(frame, filename), encoding = "UTF-8")
page_map <- map("pages.csv")
stopifnot(all(c("page","outlet","batch") %in% names(page_map)), !anyNA(page_map),
          !anyDuplicated(page_map$page), setequal(page_map$batch, c("base", "extra")))
pages <- page_map$page
files <- sort(list.files(archive, "^v2-20[0-9]{2}-[0-9]{2}-[0-9]{2}\\.json$", full.names = TRUE))
dates <- substr(basename(files), 4, 13)
stopifnot(identical(dates, as.character(seq(as.Date("2022-01-01"), as.Date("2026-11-29"), by = "day"))))
rawpath <- function(day) cp("raw", paste0(day, ".parquet"))
sha <- function(f) digest(file = f, algo = "sha256")
stopifnot(tolower(readLines("research-plan/design.sha256")[1]) == sha("research-plan/design.md"))
