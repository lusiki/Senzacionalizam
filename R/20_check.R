# Audit the public release independently of archive access.
suppressPackageStartupMessages(library(data.table))
tab <- function(n) fread(file.path("tables", paste0(n, ".csv")), encoding = "UTF-8")
version <- yaml::read_yaml("validation/version.yml")
tests <- character()
check <- function(label, b) {
  if (!isTRUE(b)) stop("Check failed: ", label, call. = FALSE)
  tests <<- c(tests, label)
}

check("Prospective design SHA-256",
      tolower(readLines("research-plan/design.sha256", warn = FALSE)[1]) ==
        digest::digest(file = "research-plan/design.md", algo = "sha256"))
check("Release fingerprint",
      identical(version$version, paste0("HR-", substr(version$release_sha256, 1, 10))))
web <- tab("coverage")[type == "web"]
dates <- seq(as.Date("2022-01-01"), as.Date("2026-11-29"), by = "day")
check("Daily coverage", identical(as.character(web$dt), as.character(dates)))
check("Web inventory", sum(web$total) == 28377395)
a <- tab("annual")
check("Retained article count", sum(a$articles) == version$article_count)
check("Editorial selection", all(tab("selection")$editorial >= a$articles))
for (t in c("topics", "topic-years", "monthly", "scope", "matched-coverage",
            "details", "details-cue", "web-monitor")) {
  x <- tab(t)
  check(paste(t, "article total"), sum(x$articles) == sum(a$articles))
  if ("cues" %in% names(x)) check(paste(t, "cue total"), sum(x$cues) == sum(a$cues))
}
for (t in c("annual", "monthly", "topics", "scope", "topic-years", "longer", "balanced", "without-flagged")) {
  x <- tab(t)
  check(paste(t, "cue rates"), all(abs(x$cue_pct - 100 * x$cues / x$articles) < 1e-10))
}
bmarks <- tab("benchmark")
check("Published peer groups", all(bmarks$sites >= 10 & bmarks$low <= bmarks$med & bmarks$med <= bmarks$high))
check("Stable panel directions", tab("change-sites")[, up + down + same == sites])
s <- tab("similarity")
g <- s[threshold == "0.9"]
check("Matched articles", sum(tab("matched-coverage")$matched) == g$articles)
check("Tighter matches", all(diff(s$articles) < 0) && all(diff(s$pairs) < 0))
for (t in c("stories-topic", "stories-year", "stories-long")) {
  x <- tab(t)
  check(paste(t, "group totals"),
        sum(x$stories) == g$stories && sum(x$wording) == g$wording_stories &&
        sum(x$cues) == g$cue_stories && sum(x$affects) == g$affect_stories)
}
check("Body terms", all(tab("details")[, with_detail == body_only + in_title]))
check("Literal expression pairs", all(tab("same-detail")[, pairs == one_title + both + neither]))
check("Reading partition", sum(tab("annotation")$selected) == 4000 &&
        sum(tab("annotation")$validation) == 1000)
check("Reading inventory", sum(fread("validation/reading.csv")$articles) == 4000)
check("Archived pilot comparison", all(fread("validation/recall.csv")[, same & fast == brute]))
for (t in c("fb-linkage", "any-linkage")) {
  check(t, tab(t)[, posts >= unambiguous && candidates >= unambiguous && unambiguous >= articles])
}
years <- tab("linked-years")
check("Expanded links by year", sum(years$articles) == tab("any-linkage")$articles &&
      all(years$both == years$headline_cue))
check("Expanded link story ranks", all(tab("any-response-stories")[, higher + lower <= stories]))

source(file.path(root,"R/21_breakdowns.R"),encoding="UTF-8")
check("Decompositions, coverage, details and social comparisons", TRUE)
source(file.path(root,"R/22_weights.R"),encoding="UTF-8")
check("Fixed panel summary reconciliation",check_weights())
source(file.path(root,"R/30_followup_check.R"),encoding="UTF-8")
# Recompute the numeric tables from the aggregate inputs for every chart.
source(file.path(root, "R/17_figures.R"), encoding = "UTF-8")
check("Figure coverage", setequal(published$fig, audit$fig_id))
for (id in published$fig) {
  files <- paste0(id, c("-hr.svg", "-en.svg", "-hr.png", "-en.png"))
  check(paste(id, "images and edition"), all(tab(id)$version == version$version) &&
        all(file.size(file.path("figures", files)) > 0))
}
forbidden <- c("url", "headline", "body", "title", "fulltext", "full_text", "author",
               "item_id", "story_id", "pid", "id", "username", "outlet", "page", "host")
check("No record or publisher identifiers in table headers",
      all(vapply(list.files("tables", pattern = "\\.csv$", full.names = TRUE), function(p) {
        !any(tolower(names(fread(p, nrows = 0))) %in% forbidden)
      }, logical(1))))
fwrite(data.table(test = tests, pass = TRUE), "validation/checks.csv", eol = "\n")
cat(sprintf("%s  |  %d checks passed\n", version$version, length(tests)))
cat(sprintf("Articles: %s  |  cue share: %.2f%%\n", sum(a$articles), 100 * sum(a$cues) / sum(a$articles)))
cat(sprintf("Groups at 90%%: %s  |  wording differs: %.2f%%  |  cue differs: %.2f%%\n",
            g$stories, 100 * g$wording_stories / g$stories, 100 * g$cue_stories / g$stories))
