# Follow-up weighting for the stable 99-outlet panel, 2022 to partial 2026.
# Restricted inputs stay outside the repository. Pass data frames to
# outlet_weights(available, aligned) and give the returned list to
# write_weights() from docs/ to regenerate just the two anonymous summaries.
# Both inputs use the original stable designation based on all available
# dates. For the aligned comparison each year stops on 29 November.
suppressPackageStartupMessages(library(data.table))

outlet_weights <- function(available, aligned = NULL) {
  counts <- function(x) {
    required <- c("outlet", "year", "stable", "articles", "cues")
    stopifnot(all(required %in% names(x)))
    x <- as.data.table(x)[stable == TRUE, ..required]
    stopifnot(!anyNA(x), !anyDuplicated(x, by = c("outlet", "year")),
              all(x$articles > 0), all(x$cues >= 0 & x$cues <= x$articles),
              setequal(x$year, 2022:2026), uniqueN(x$outlet) == 99L, nrow(x) == 99L * 5L)
    setorder(x, outlet, year)
    x
  }

  full <- counts(available)
  stopifnot(all(full$articles >= 100))
  inputs <- list(available = full)
  if (!is.null(aligned)) {
    same <- counts(aligned)
    stopifnot(identical(as.character(full$outlet), as.character(same$outlet)),
              all(full$year == same$year), all(full$articles >= same$articles),
              all(full$cues >= same$cues),
              all(full$articles - same$articles >= full$cues - same$cues),
              all(full[year == 2026, articles] == same[year == 2026, articles]),
              all(full[year == 2026, cues] == same[year == 2026, cues]))
    inputs$through_nov29 <- same
  }

  # Each window has its own 2022 denominator. Signed contributions in
  # percentage points sum to the fixed-weight change, including declines.
  summarize <- function(d, window_name) {
    d[, rate := 100 * cues / articles]
    base_total <- d[year == 2022, sum(articles)]
    d[, weight := articles[year == 2022] / base_total, by = outlet]
    stopifnot(all(d[, .(ok = abs(sum(weight) - 1) < 1e-10), by = year]$ok))
    annual <- d[, .(outlets = .N, articles = sum(articles), cues = sum(cues),
                    observed_pct = 100 * sum(cues) / sum(articles),
                    fixed_2022_pct = sum(weight * rate), equal_pct = mean(rate)),
                by = year][order(year)]
    annual[, window := window_name]
    move <- d[, .(change = weight[1] * (rate[year == 2026] - rate[year == 2022])), by = outlet]$change
    pos <- sort(move[move > 0], decreasing = TRUE)
    half <- function(total) {
      if (total <= 0) return(NA_integer_)
      which(cumsum(pos) >= total / 2)[1]
    }
    summary <- data.table(
      window = window_name, outlets = length(move), up = length(pos),
      down = sum(move < 0), unchanged = sum(move == 0),
      observed_change_pp = diff(annual$observed_pct[c(1, 5)]),
      equal_change_pp = diff(annual$equal_pct[c(1, 5)]),
      fixed_change_pp = sum(move), positive_pp = sum(pos), negative_pp = sum(move[move < 0]),
      outlets_to_half_net = half(sum(move)), outlets_to_half_positive = half(sum(pos)))
    stopifnot(abs(summary$fixed_change_pp - diff(annual$fixed_2022_pct[c(1, 5)])) < 1e-10)
    list(annual = annual, concentration = summary)
  }
  panels <- Map(summarize, inputs, names(inputs))
  list(annual = rbindlist(lapply(panels, "[[", "annual")),
       concentration = rbindlist(lapply(panels, "[[", "concentration")))
}

write_weights <- function(results) {
  fwrite(results$annual, "tables/weights.csv", eol = "\n")
  fwrite(results$concentration, "tables/weights-concentration.csv", eol = "\n")
}

# Aggregate reconciliations only. Outlet-specific rates and the rank ordering
# of contributions can be reconstructed only from the restricted input rows.
check_weights <- function() {
  w <- fread("tables/weights.csv")
  cts <- fread("tables/weights-concentration.csv")
  eq <- fread("tables/equal-site.csv")[order(year)]
  bal <- fread("tables/balanced.csv")[order(year)]
  close <- function(x, y) length(x) == length(y) && all(abs(x - y) < 1e-9)
  stopifnot(!anyDuplicated(w, by = c("window", "year")), !anyDuplicated(cts$window),
            setequal(w$window, cts$window), "available" %in% w$window,
            all(w$outlets == 99), all(cts$outlets == 99),
            all(w$articles >= w$cues & w$cues >= 0),
            close(w$observed_pct, 100 * w$cues / w$articles),
            close(w[year == 2022, fixed_2022_pct], w[year == 2022, observed_pct]),
            close(w[window == "available"][order(year), equal_pct], eq$mean_pct))
  if ("through_nov29" %in% w$window) {
    same <- w[window == "through_nov29"][order(year)]
    stopifnot(close(same$articles, bal$articles), close(same$cues, bal$cues),
              close(same$observed_pct, bal$cue_pct))
  }
  for (win in cts$window) {
    a <- w[window == win][order(year)]
    b <- cts[window == win]
    stopifnot(identical(a$year, 2022:2026),
              close(diff(a$observed_pct[c(1, 5)]), b$observed_change_pp),
              close(diff(a$equal_pct[c(1, 5)]), b$equal_change_pp),
              close(diff(a$fixed_2022_pct[c(1, 5)]), b$fixed_change_pp),
              close(b$fixed_change_pp, b$positive_pp + b$negative_pp),
              b$positive_pp > 0, b$negative_pp <= 0, b$fixed_change_pp > 0,
              b$up + b$down + b$unchanged == b$outlets,
              b$outlets_to_half_net >= 1, b$outlets_to_half_net <= b$outlets_to_half_positive,
              b$outlets_to_half_positive <= b$up)
  }
  TRUE
}
