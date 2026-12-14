# Follow-up arithmetic from the published tables, run from docs/.
# To regenerate, set write_breakdowns <- TRUE before sourcing. The default
# recomputes all values and verifies the archived CSVs without changing them.
# Full 2022 and 2026 through 29 November have different calendar coverage.
suppressPackageStartupMessages(library(data.table))
local({
  write_files <- isTRUE(get0("write_breakdowns", ifnotfound = FALSE))
  read <- function(name) fread(file.path("tables", paste0(name, ".csv")), encoding = "UTF-8")
  emit <- function(name, x) {
    key <- paste0("breakdown-", name)
    stopifnot(nrow(x) > 0, !anyNA(x))
    if (write_files) fwrite(x, file.path("tables", paste0(key, ".csv")), eol = "\n")
    y <- read(key)
    stopifnot(identical(names(x), names(y)), nrow(x) == nrow(y))
    for (col in names(x)) {
      a <- x[[col]]
      b <- y[[col]]
      same <- if (is.numeric(a)) {
        is.numeric(b) && all(is.finite(a)) && all(is.finite(b)) && all(abs(a - b) < 1e-9)
      } else identical(a, b)
      if (!same) stop("Check failed for ", key, " / ", col)
    }
  }

  annual <- read("annual")[order(year)]
  stopifnot(identical(annual$year, 2022:2026))
  annual[, rate := 100 * cues / articles]
  rise <- annual[year == 2026, rate] - annual[year == 2022, rate]
  stopifnot(rise != 0)
  first <- read("matched-coverage")[order(year)]
  longer <- read("longer")[order(year)]
  ty <- read("topic-years")
  service <- c("recall", "pensions", "taxes", "work", "weather", "traffic", "health", "safety")
  stopifnot(identical(first$year, annual$year), identical(longer$year, annual$year),
            identical(first$articles, annual$articles), identical(first$cue_articles, annual$cues),
            all(service %in% ty$topic))

  # Each partition counts every retained article once within its own year.
  counts <- rbindlist(list(
    first[, .(year, partition = "match", group = "matched", articles = matched, cues = cue_matched)],
    first[, .(year, partition = "match", group = "unmatched",
              articles = articles - matched, cues = cue_articles - cue_matched)],
    longer[, .(year, partition = "length", group = "150+", articles, cues)],
    annual[, .(year, partition = "length", group = "50-149",
               articles = articles - longer$articles, cues = cues - longer$cues)],
    ty[, .(year, partition = "topic", group = topic, articles, cues)],
    ty[, .(articles = sum(articles), cues = sum(cues)),
       by = .(year, partition = rep("topic_pool", length(topic)),
              group = fifelse(topic %in% service, "public_interest", "other_screens"))]
  ), use.names = TRUE)
  setorder(counts, partition, group, year)
  totals <- counts[, .(n = sum(articles), k = sum(cues)), by = .(partition, year)]
  stopifnot(all(counts[, .N, by = .(partition, group)]$N == nrow(annual)),
            !anyDuplicated(counts, by = c("partition", "group", "year")),
            all(totals$n == annual$articles[match(totals$year, annual$year)]),
            all(totals$k == annual$cues[match(totals$year, annual$year)]),
            all(counts$articles > 0), all(counts$cues >= 0 & counts$cues <= counts$articles))
  counts[, weight := articles / sum(articles), by = .(partition, year)]
  counts[, rate := 100 * cues / articles]
  counts[, archive_pp := 100 * cues / sum(articles), by = .(partition, year)]
  emit("rates", counts[partition != "topic", .(year, partition, group, articles, cues,
                                               article_share_pct = 100 * weight, cue_pct = rate)])

  # The change in each group's contribution is exactly its within-rate term
  # plus its mix term. Do not add across partitions. A net share may be negative.
  change <- counts[year %in% c(2022, 2026),
    .(rate_2022_pct = rate[1], rate_2026_pct = rate[2],
      rate_change_pp = diff(rate),
      within_pp = mean(weight) * diff(rate),
      mix_pp = mean(rate) * diff(weight),
      archive_2022_pp = archive_pp[1], archive_2026_pp = archive_pp[2],
      net_pp = diff(archive_pp)),
    by = .(partition, group)]
  change[, `:=`(within_share_of_total_change_pct = 100 * within_pp / rise,
                mix_share_of_total_change_pct = 100 * mix_pp / rise,
                share_of_total_change_pct = 100 * net_pp / rise)]
  stopifnot(all(abs(change$net_pp - change$within_pp - change$mix_pp) < 1e-9),
            all(change[, .(ok = abs(sum(net_pp) - rise) < 1e-9), by = partition]$ok))
  change[, partition_mix_pp := sum(mix_pp), by = partition]
  emit("change", change)

  # Rate denominators differ. The look family also contains doznajte, saznajte,
  # and pogledaj. No single form can be isolated from that pooled family.
  topics <- read("topics")[, .(topic, cue_pct = 100 * cues / articles,
                              evo_among_cues_pct = 100 * evo / cues,
                              look_family_among_cues_pct = 100 * look / cues)]
  topics[read("details"), on = "topic", body_detail_pct := 100 * i.with_detail / i.articles]
  for (y in c(2022, 2026)) {
    t <- ty[year == y]
    topics[t, on = "topic", (paste0("demonstrative_family_", y, "_pct")) :=
             100 * i.demonstrative / i.articles]
  }
  emit("topic", topics[order(topic)])

  # The title and body flags in selection.csv are separate tests. Their ratio
  # is not the conditional probability of a usable body among titled records.
  yr <- annual[, .(year, cue_pct = rate, evo_pct = 100 * evo / articles,
                    cue_without_evo_pct = 100 * (cues - evo) / articles,
                    question_pct = 100 * question / articles,
                    bang_pct = 100 * bang / articles, caps_pct = 100 * capitals / articles)]
  yr[read("selection"), on = .(year = yr), body_to_title_count_ratio_pct := 100 * i.bodies / i.titled]
  yr[read("balanced"), on = "year", stable_to_nov29_article_pct := i.cue_pct]
  yr[read("equal-site"), on = "year", stable_available_equal_site_pct := i.mean_pct]
  weeks <- read("weather-weeks")
  yr[weeks[peak == TRUE], on = .(year = yr), peak_weather_pct := 100 * i.cues / i.weather_articles]
  yr[weeks[peak == FALSE], on = .(year = yr), other_weather_pct := 100 * i.cues / i.weather_articles]
  links <- read("linked-years")
  stopifnot(all(links$both == links$headline_cue),
            all(links$both <= links$post_cue & links$post_cue <= links$articles))
  links[, linked_share_pct := 100 * articles / sum(articles)]
  yr[links, on = .(year = yr), `:=`(
    linked_share_pct = i.linked_share_pct,
    linked_web_without_cue = i.articles - i.headline_cue,
    linked_post_only_cue = i.post_cue - i.both,
    post_only_given_no_web_cue_pct = 100 * (i.post_cue - i.both) / (i.articles - i.headline_cue))]
  emit("year", yr)
  emit("month", read("monthly")[order(mo), .(mo,
    question_pct = 100 * question / articles, bang_pct = 100 * bang / articles,
    caps_pct = 100 * capitals / articles)])

  # A detail of the same kind need not be the same literal amount or location.
  # The pooled money row combines counts, never averages of subgroup medians.
  d <- read("details-cue")[, .(topic, detail, cue, articles, with_detail, in_title, body_only)]
  pooled <- d[detail == "amount", lapply(.SD, sum), by = .(detail, cue),
              .SDcols = c("articles", "with_detail", "in_title", "body_only")]
  pooled[, topic := "pensions_work_taxes"]
  d <- rbind(d, pooled, use.names = TRUE)
  stopifnot(all(d$with_detail == d$in_title + d$body_only))
  detail <- d[, .(
    body_pct_cue = 100 * with_detail[cue] / articles[cue],
    body_pct_no_cue = 100 * with_detail[!cue] / articles[!cue],
    title_given_body_pct_cue = 100 * in_title[cue] / with_detail[cue],
    title_given_body_pct_no_cue = 100 * in_title[!cue] / with_detail[!cue],
    body_only_total = sum(body_only), body_only_no_cue = body_only[!cue],
    no_cue_among_body_only_pct = 100 * body_only[!cue] / sum(body_only)),
    by = .(topic, detail)]
  emit("detail", detail[order(detail, topic)])
  emit("pairs", read("same-detail")[order(topic), .(topic,
       neither_pct = 100 * neither / pairs, one_pct = 100 * one_title / pairs,
       both_pct = 100 * both / pairs)])

  # Group ties mean equal proportions, even if a side has several headlines.
  geo <- read("same-story-geography")
  scopes <- read("scope")[scope %in% c("national", "regional"), .(scope,
    question_pct = 100 * question / articles, digit_pct = 100 * numbers / articles,
    bang_pct = 100 * bang / articles, cue_pct = 100 * cues / articles)]
  scopes[, shared_group_mean_pct := 100 * c(geo$national, geo$regional)[match(scope, c("national", "regional"))]]
  scopes[, equal_group_rates := geo$stories - geo$n_higher - geo$r_higher]
  scopes[, equal_group_rates_pct := 100 * equal_group_rates / geo$stories]
  emit("geography", scopes[order(scope)])

  # One vote per comparable cell for the median comparison. A separate vote
  # per shared story for the rank comparison, using the wider linkage rule.
  fb <- read("any-response")[yr == "all" & sample == "linked" & flag == "cue" & !time_block,
    .(outcome, cells, higher_median, lower_median, tied_median = cells - higher_median - lower_median)]
  fb[read("any-response-stories"), on = "outcome", `:=`(
    stories = i.stories, higher_rank = i.higher, lower_rank = i.lower,
    tied_rank = i.stories - i.higher - i.lower, lower_rank_pct = 100 * i.lower / i.stories)]
  stopifnot(nrow(fb) == 3, all(fb$tied_median >= 0), all(fb$tied_rank >= 0))
  emit("facebook", fb[order(outcome)])
})
