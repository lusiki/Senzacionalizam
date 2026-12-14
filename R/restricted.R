# Restricted reruns are staged outside the repository. No source data are
# needed for the ordinary public checks or chart reproduction.
absolute <- function(name) {
  path <- Sys.getenv(name)
  if (!nzchar(path) || !grepl("^([A-Za-z]:[/\\\\]|/)", path)) {
    stop("Supply an absolute path for ", name, ". See REPRODUCE.md.")
  }
  path
}
external <- function(path) {
  full <- normalizePath(path, winslash = "/", mustWork = TRUE)
  if (startsWith(tolower(paste0(full, "/")), tolower(paste0(root, "/")))) {
    stop("Place all restricted material outside this repository.")
  }
  full
}
archive <- external(absolute("SENS_ARCHIVE"))
frame <- external(absolute("SENS_FRAME"))
legacy <- external(absolute("SENS_LEGACY"))
stopifnot(dir.exists(archive), dir.exists(frame), !dir.exists(legacy))
if (nzchar(Sys.getenv("SENS_TIES"))) external(absolute("SENS_TIES"))
for (f in c("roster.csv", "hosts.csv", "pilot.csv", "pages.csv")) {
  external(file.path(frame, f))
}
workdir <- absolute("SENS_WORK")
if (file.exists(workdir)) stop("Choose a fresh, unused SENS_WORK path.")
parent <- external(dirname(workdir))
stopifnot(dir.create(workdir))
workdir <- external(workdir)
Sys.setenv(SENS_WORK = workdir, SENS_ROOT = root, SENS_FRAME = frame,
           SENS_ARCHIVE = archive, SENS_LEGACY = legacy)

# Each step runs in a fresh R process. Relative writes target the new workspace.
stopifnot(file.copy("R", workdir, recursive = TRUE),
          file.copy("docs/dictionaries", workdir, recursive = TRUE))
setwd(workdir)
stopifnot(dir.create("research-plan"))
for (f in c("design.md", "design.sha256")) {
  stopifnot(file.copy(file.path(root, "docs/research-plan", f), "research-plan"))
}
step <- function(script, arguments = character()) {
  status <- system2(file.path(R.home("bin"), "Rscript"),
                    c("--vanilla", "--encoding=UTF-8", file.path("R", paste0(script, ".R")), arguments))
  if (status != 0L) stop("Step failed: ", script)
}
step("01_archive")
step("01_archive", c("1", "1", "1"))
for (script in c("02_web", "03_pairs", "04_pilot", "05_features", "06_social",
                 "07_legacy", "08_dedup", "09_links", "10_counts", "11_stories",
                 "12_response", "13_reading", "14_anywhere")) step(script)
step("12_response", "any")
for (script in c("15_sensitivity", "16_version", "18_integrity", "19_ties")) step(script)
# Optional follow-up. Run only on a reconciled workspace. The script for the
# 60% comparison can also be divided into workers using start and stride.
if (identical(Sys.getenv("SENS_EXTENSION"), "yes")) {
  for (script in c("24_overlap", "25_forms", "26_openings", "27_summaries", "28_bands", "29_queue")) step(script)
}
message("Restricted run complete. All workspace files require separate review.")
