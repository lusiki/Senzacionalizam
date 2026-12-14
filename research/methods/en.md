# How to read and reproduce the results

*Technical report · HR-7bae13c276 · standalone research edition · 14 December 2026*

## What was observed

[M] The main input consists of 1,794 daily Determ JSON arrays, from 1 January 2022 through 29 November 2026 in Europe/Zagreb. We scanned every file in R with DuckDB. The extraction recovered 28,377,395 web records, agreeing with the supplied inventory. The archive is a monitored collection. We have no sampling probabilities for the Croatian media system.

[M] The source inventory flags seven dates in 2022 for validation issues. The files were readable. Excluding those dates changes the 2022 cue share from 5.37% to 5.38%. We used the daily arrays only, without the separately parked timestamp records. The 2021 supplement comes from the earlier merged database, with 71,409 cue matches in 1,455,906 eligible articles, or 4.90%. Its acquisition rules and coverage differ. It does not enter the trend.

| Step | Records |
|---|---:|
| Web records on selected hosts including the agency | 8,818,612 |
| After filtering titles, bodies and listing pages and excluding the agency | 7,803,428 |
| After keeping one eligible capture per normalised URL | 7,727,248 |

[M] We used the earlier teaching and media-profile rosters and reviewed frequent hosts during extraction. The selected frame covers 120 editorial outlet groups plus the separate agency check. It includes a list of explicit subdomains. A domain group is an operational identifier. Separate ownership, nationality of every author and completeness of the captured output are unknown.

[M] We excluded root and specified listing paths. We removed the protocol, leading www, trailing slash and query or fragment from the URL key. The first usable archived capture wins. Titles require ten normalised characters. Bodies require 50 words after stripping one matching normalised title prefix. We folded case, preserved letters including Croatian diacritics and digits, replaced other characters with spaces and collapsed spaces. Repeated, edited or prefixed titles can remain in the body. Removing a query string can collapse distinct pages on some sites.

[M] We independently recomputed every headline hash and verified its row against the feature cache. No mismatch was found. Of 5,154 retained keys with multiple usable records at the same timestamp, a text-based tie order would select different title or body wording in 1,660, switch three cue classifications and reduce the cue count by one. The reported snapshot preserves the executed tie order. A fresh rebuild uses a deterministic text sort unless the local tie decisions are supplied. Compare output hashes and treat any changed rebuild as a new edition.

[Coverage](../../docs/tables/coverage.csv) · [Selection](../../docs/tables/selection.csv) · [2021 supplement](../../docs/tables/legacy.csv) · [Flagged days](../../docs/tables/without-flagged.csv) · [Ties](../../docs/validation/tie-order.csv)

## Indicators and the unit of comparison

[M] Each feature is a binary word, phrase or punctuation match. The forward-reference indicator is the union of *evo*, the invitation list and the demonstrative constructions. We did not combine all features into an index. A topic equals the first matching rule in the ordered topic file applied to the title plus 350 cleaned body characters. The residual group contains 4,064,995 articles. The detail indicator checks the whole body against the assigned list and locates the first match in words starting at one. Screens can miss inflections, misread polysemy and respond to an incidental detail. A named risk, urgency or hedge alone cannot establish proportionality or truth.

[M] For full-text matching, we compared sets of distinct five-word sequences. The similarity is the number in both sets divided by the number in either. A deterministic prefix filter proposes candidates, then exact comparisons decide. Five-day batches include up to two following dates, with each pair assigned to its earlier batch. At least one edge at 90% is required. A chain can connect endpoints below the threshold. Only direct pairs enter the common-expression comparison. “Identical” requires equality of the entire cleaned body.

[M] A group changes on a binary feature if both states occur. Larger groups have more opportunities. We therefore also average the proportion of discordant direct pairs within each group. At 90% the average share of pairs differing on forward reference is 5.26%. In 8.02% of groups at least one pair differs on that feature. Groups are assigned to their earliest year. Topic disagreements are shown as mixed. Members of a group may share an original source or a template. We infer no authorship, attribution breach or direction of influence.

[Expressions](../../docs/dictionaries/rules.csv) · [Topic order](../../docs/dictionaries/topics.csv) · [Matching details](../../docs/methodology/matching.md) · [Thresholds](../../docs/tables/similarity.csv)

## Repeating the proposed pilot

[M] For 6–12 October 2025 we used the 12 outlet families in lecture 06, including the agency. We applied the title and length criteria, deduplicated URLs and allowed comparisons throughout that week. In this pilot the host selection stands in for the archive-wide listing exclusions. We retrieved 18,616 web records and retained 17,477 articles. At 90% there were 1,082 qualifying pairs with 989 wording differences, or 91.40%.

The original selection and cleaning rules for the preliminary comparison were unavailable. This calculation establishes feasibility. The discrepancy with the preliminary comparison remains unresolved.

[M] On 182 pilot articles, including known linked endpoints, the accelerated and exhaustive searches both returned the same 80 pairs at 85%. This checks the search algorithm on that subset. It does not validate semantic equivalence. The [AI reading check](../../docs/validation/context-check.md) concerns topic and location errors. Independent human assessment remains open.

[Pilot](../../docs/tables/pilot.csv) · [Exhaustive check](../../docs/validation/recall.csv) · [Design](../../docs/research-plan/design.md) · [Amendments](../../docs/research-plan/amendments.md)

## Response and visibility

[M] Among web records in the analytical frame, 65.68% had at least one positive response count in January 2026. In March only 70 of 147,817 did, or 0.05%. The comparison documents availability. We fit no break model and use no web response series as a performance measure.

[M] We selected 25 Facebook page names and retained posts with at least ten normalised characters in the first 350 recorded characters. Primary linkage uses the full normalised headline of at least 35 characters as an opening phrase, with an explicit same-outlet mapping and at most one calendar day apart. An additional check permits it anywhere within those 350 characters. Each post must have a unique candidate. We keep the first linked post per article. The association is sensitive to that choice. A copied headline embedded in a post may be part of a preview. Linkage is unverified at the URL level.

[M] The outcome is a recorded count of likes, comments or shares. For each outcome we exclude missing and negative counts. We average cue cases and comparison posts within the same page, calendar month and screened topic. Only cells with both states contribute. Both sides use the number of cue cases as the cell weight. Additional checks use six-hour blocks, omit one page at a time, or apply the expression search directly to the recorded opening text without requiring linkage. In the shared-story check a rank equals the average rank of tied counts minus half a rank, divided by the number of linked posts in that page-month. We average ranks by cue within story and then across stories.

[M] For comment records the archive title must identify one of the selected page names. We retained only text availability and hits on specified clickbait or headline-complaint phrases. The source rows can include replies and repeated statements. The unit is a captured comment record. No measure describes unique people.

[Web diagnostic](../../docs/tables/web-monitor.csv) · [Wider links by year](../../docs/tables/linked-years.csv) · [Link sensitivity](../../docs/research-plan/sensitivity.md) · [Outcomes](../../docs/tables/any-response.csv)

## Validation and release boundary

[M] We drew 4,000 items across year and topic strata, with roughly equal allocations. We grouped related records using the wider 85% comparison before assigning partitions. The development set holds 3,000 articles in 2,996 groups and the validation set 1,000 articles in 998 groups. Matching across more distant dates and missed links still require review. The reading files preserve archived case and punctuation. They remain outside the project. The sampling design overrepresents uncommon topics and would need stratum weights for prevalence estimation.

[I] No independent human labels, error rates, reader outcomes or publisher analytics are available. The [annotation guide](../annotation/en.md) and [reader experiment](../experiment/en.md) describe future work. The rates in this edition are exact for the recorded rules and inputs, subject to capture and classification errors. Sensitivity checks describe alternative decisions. They cannot correct unobserved coverage.

The [study version](../../docs/validation/version.yml) identifies the underlying analysis. This edition includes aggregate tables and code to check results. Repeating the extraction requires separate access to the archive and source lists. Original texts and individual outlet and page results are excluded.
