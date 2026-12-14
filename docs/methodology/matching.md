# Cross-outlet matching on the article body

## What the comparison can show

[M] The comparison unit is a pair of archived web articles from different outlets. The score counts shared five-word sequences in the cleaned article bodies. It is symmetric. The separate headline field never enters the similarity score. Residual headline words in the body can still influence it.

[I] Very high overlap makes these pairs useful for comparing presentation. Even a single changed word can reverse a claim. A near match alone cannot establish equal facts, common authorship, a source of copying, intent, or which article appeared first. Formulaic notices, templates, wire copy and incremental updates can all produce high overlap. The identical-body subset is the strictest available check on wording after cleaning.

## Interface and boundaries

Run the following from the study directory in R. The check uses synthetic strings only.

```r
source("R/match.R")
stopifnot(match_selftest())
```

The matching function accepts a data frame with three columns.

| Field | Contract |
|---|---|
| `body` | Cleaned article body from `FULL_TEXT`. The caller normalises case and punctuation, retains Croatian diacritics and strips one exact normalised title prefix. Edited or repeated titles can remain. |
| `outlet` | Stable outlet identifier supplied by the study roster. This tests different recorded outlets, without asserting separate ownership. |
| `day` | Integer local calendar day on the same origin throughout the input. A calendar-day difference is a different quantity from elapsed hours. |

```r
edges <- match_articles(d, threshold = 0.85, max_days = 2L)
pilot <- match_articles(week, threshold = 0.90, max_days = Inf)
audit <- match_articles(small, threshold = 0.85, max_days = 2L, exhaustive = TRUE)
```

These are usage examples. The calling analysis determines the article universe, minimum length, date bounds, reporting thresholds and whether any pairs are collapsed into story groups. For the weekly comparison, restrict the input to the selected week before calling the function. For a longer study in batches, include the appropriate overlap on batch boundaries and count each pair once using stable article keys. Keep the two endpoint indices aligned with the input row order.

The result contains the original one-based row positions `i < j`, exact set similarity `sim`, and the logical flag `exact` for equal cleaned body strings. Both the date limit and the similarity threshold include equality. Missing identifiers, missing days and bodies with fewer than five words are ineligible. A score of one allows repeated or reordered sequences if the distinct sets remain equal. The equality flag tests the stronger condition.

The default collapses whitespace runs and trims each article. Use `clean_spaces = FALSE` only if all separators are already single ASCII spaces without leading or trailing whitespace. An optional DuckDB connection `conn` can be reused between batches. Without one the function creates and closes an in-memory instance. Dependencies are DBI, duckdb, data.table and stringi. The code creates no article-level export.

## Why the fast search preserves the threshold

Write each body as the set of its distinct overlapping five-word sequences. The Jaccard score is the number of sequences common to both sets divided by the number found in either. The implementation uses a deterministic prefix search in DuckDB. Only the surviving candidates need a comparison of the actual words.

1. For a threshold `t` and an article with `n` five-word windows including repeats, set the allowance to `floor((1-t)*n)`, with a tiny upward tolerance for numerical rounding. A qualifying pair must share at least the fraction `t` of each distinct set. Its number of missing sequences on either side cannot exceed that side's allowance. Counting repeated windows makes this bound conservative.
2. Hash each five-word tuple, remove duplicate hashes and sort the result. A hash collision can reduce the number of distinct missing hashes. It cannot increase that number. Keep the first `allowance + 8` distinct hashes or the entire set if shorter. For each article define the minimum overlap as the larger of one and the retained length minus the allowance.
3. If both retained lists end at different hashes, take the smaller ending hash. Any shared hash at or below it is visible in both prefixes. The list ending there can be missing at most its allowance. Thus a qualifying pair shares at least the smaller of the two minimum overlaps. Even when that subtraction gives zero, the smallest shared hash must appear in both prefixes because a qualifying pair has positive overlap and at most its allowance of earlier unmatched hashes.
4. To keep boilerplate from overwhelming the join, temporarily remove hashes that occur in more than 128 prefixes. Subtract the smaller of the two removal counts from the required overlap. This bounds how many shared hashes could disappear. A second join restores all prefixes for pairs where both articles lost at least their own minimum overlap.
5. To see why this second join suffices, consider a pair with at least one endpoint that lost fewer than its own minimum. If both minima are eight, at least one shared hash survives. If a smaller minimum binds, that endpoint's entire hash set is present. If it lost fewer than its minimum, a shared hash survives there. Otherwise the other endpoint retained more than its allowance, so one of those retained hashes must occur in the complete set. If the other endpoint itself has a complete set and retained no more than its allowance, its minimum was one, so it lost no hashes. Positive overlap again suffices. Removal is global for each hash, so a surviving shared value is visible on both sides.
6. Recompute the score on actual words for every candidate. Equal strings receive a score of one. For other pairs, each distinct word receives the same integer identifier on both sides. Encode five adjacent identifiers as a base-`n` integer, where `n` here counts words across the pair. For more than 1,500 words the code instead combines and recodes adjacent pairs four times to keep every integer within the exact range of a double. Sequence start positions that would cross the article boundary are excluded. Compare the resulting distinct sets and apply the requested threshold without rounding.

The constants eight and 128 affect search cost. They do not define similarity. The independent exhaustive mode builds five-word strings directly and checks every eligible pair. Use it for small verification samples because pair counts grow quadratically. The included check covers an exact threshold, an inclusive day boundary, same-outlet exclusions, missing and short inputs, repeated words, diacritics, long texts, highly frequent prefixes and comparisons without a day restriction. Passing these software checks establishes agreement on synthetic cases only. Separate article reading is needed to evaluate whether the retained pairs convey the same factual information.
