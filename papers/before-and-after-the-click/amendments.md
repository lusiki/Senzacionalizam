# Implementation decisions

15 December 2026. Recorded after the primary estimates, including the comparison at 25 words and the alternative sample of 677 cells. The raw and text-matching batch jobs were in progress. Their outcomes had not yet been analysed.

1. As an additional diagnostic, compare all screened articles within the 522 retained cells with the original weights based on the number of articles with a body hit. This holds the sample of outlets, topics and years and the weighting rule constant when changing the denominator. Calculate the exact decomposition of the headline gap within those cells into the terms for body occurrence, conditional headline occurrence, and headlines with an amount in the title alone.
2. Also show each topic's retention and the sensitivity to equal outlet weights. For length and phrase subsets, show coverage explicitly. Where practical hold the three phrase group's support fixed for a comparison of form-specific estimates. Differences across those subgroups need not reflect wording.
3. To accelerate reconstruction of the original cross-outlet graph, some batches used a longer prefix and an additional necessary length rule. The number of distinct five-word hashes lower-bounds the true set size, and the number of five-word windows upper-bounds it. Discard a pair only when even the upper bound for one side is below 90% of the lower bound for the other. The exact test is unchanged. Check all three thresholds against the original aggregate graph.
4. The revised currency check distinguishes distinct magnitudes within currency. A minus sign or a qualifier does not distinguish two identical magnitudes. Interpret only as repetition of a number. The evidence cannot establish equivalence of the underlying entitlement.

## Follow-up record, 15 December 2026

The punctuation check was revised during the analysis. The initial pass in R/money.R did not consistently account for a scale after a prefixed euro symbol or flag potential ranges. R/reparse.R reran the original strings through R/parser.R for every selected article. Only these corrected results enter the alternative currency and value comparisons. The earlier pass in R/extra.R is retained for the audit trail. The baseline dictionary was unchanged. For strict comparisons, ambiguity in either field excludes the article. The flag can also exclude ordinary punctuation.

The common four-form comparison uses the pooled counts of all four forms after requiring five articles per form in each cell. The 90% group-weight analysis divides each group's unit of weight among body-positive members before imposing the cell minimum. The direct-pair results include the less restrictive any-amount test alongside the strict comparison as an additional diagnostic. Leaving out an outlet removes its pairs and keeps the original component labels.

Distribution changes only affect input configuration and disclosure. The host map is now read from an external file. Both columns and their order were checked against the original. The agency is read from the supplied roster. Counts on the two sides of the comparison with zero supported cells are suppressed. No estimates changed.

## Working paper version 2, 15 December 2026

All additions were developed after the version 1 results were known. The original protocol, design and corpus identifier are unchanged. R/placement.R uses only the archived public aggregate tables from version 1. No source was re-sampled or newly collected. External literature supplies context only.

- Calculate where money first appears. Subtract the headline share from cumulative coverage at each cutoff. The share with any amount, less cumulative coverage, gives first mentions later in the article. Its complement before subtracting cumulative coverage is the share with no match anywhere.
- For articles with a body amount, split the difference in new mentions into the contribution from having no headline amount and the contribution from early placement among those cases. Repeat the product identity for the wider population with no headline amount, separating the presence of a body amount and its early placement.
- Ratios use the standardised totals for each group. The two product decompositions describe aggregates. They do not hold constant the cell distribution within a newly selected subgroup. The within-cell decomposition of the overall headline gap is unchanged.
- Omit each topic in turn by renormalising the original pooled counts. The paper highlights the result excluding work because it is the only topic with a positive cumulative difference at 25 words. The open table includes all exclusions.
- Count the coverage and yield of checking cue headlines for a first amount after word 100. Late placement alone carries no judgement about the relevance of the number. The archive has no reader outcomes.
