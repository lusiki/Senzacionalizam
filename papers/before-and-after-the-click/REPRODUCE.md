# Before and After the Click

**Where Monetary Amounts Appear in Croatian News**  
Working paper · Version 2 · 15 December 2026 · HR-7bae13c276-M0f8a7bb4

Luka Sikic and Petra Palić (Catholic University of Croatia) · Ozren Kronja (HUDI)

[Read the paper](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/working-paper.pdf) · [Download all replication materials](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/replication.zip) · [Browse the study](README.md)

The archive covers 1 January 2022 through 29 November 2026. Data come entirely from the existing study. No reader observations were collected. The article reports exploratory descriptive comparisons. The protocol records the results already known at the start.

## Quick start

From the unzipped package or the repository's `papers/before-and-after-the-click` directory, run the command below with R 4.1 or later and the packages data.table, digest, yaml and ggplot2. Choose a new output directory. The script checks the released files, copies the public inputs and manuscript, runs the public analysis and rebuilds the TeX tables and figures there. It leaves the original files unchanged.

~~~sh
Rscript --vanilla reproduce.R rebuilt
~~~

For the complete PDF, change into `rebuilt` and run the pdfLaTeX command below twice. To check the aggregate calculations alone, run `Rscript --vanilla R/check.R` from the package root. The following sections describe the separate steps and the access boundary.

## What changed in version 2

The earlier working paper was titled *Where Is the Amount?* The comparison of articles containing a body amount is unchanged. The new analyses distinguish the first monetary mention in the headline, the opening or later text, and keep an explicit category for articles without a detected amount. The paper also compares the topics at different word cutoffs and calculates how many late mentions a cue-based editorial review would find. A click is a way of describing a possible transition from headline to article. No behavioural, financial or audience variable enters the estimates.

## Read and rebuild

The main file is `paper.tex`. Run commands from the unzipped directory, preserving folder names. The smaller LaTeX archive needs only pdfLaTeX with the listed packages. It includes all table fragments, references and three vector figures. With a current TeX Live installation run the following command twice.

~~~sh
pdflatex -no-shell-escape -halt-on-error -interaction=nonstopmode paper.tex
~~~

The larger replication archive also contains a compiled copy, the R scripts, open aggregate tables, figure files, dictionaries and analysis record. No archive access is needed for these steps.

~~~sh
Rscript --vanilla R/check.R
Rscript --vanilla R/placement.R
Rscript --vanilla R/tables.R
Rscript --vanilla R/figures.R
Rscript --vanilla R/check.R
~~~

The first check uses data.table, digest and yaml. Figure generation also uses ggplot2, Cairo graphics and Arial. The original run used R 4.6.0 on Windows, ggplot2 4.0.3 and yaml 2.3.12. See `session.txt` for the estimation environment. The scripts request a Windows UTF-8 locale. On other platforms use an installed UTF-8 locale and a compatible font if needed. The PDF contains embedded fonts.

The check compares study totals, the 100-word bounds, weighted gaps, the denominator identity, currency transitions, direct pair totals and the data, sample sizes and versions behind all three figures. It also checks the two midpoint calculations, the topic exclusions and the first-mention counts. It checks the hashes of the design and protocol. Preserve original bytes and line endings. Expected output appears in `checks.txt`. After rebuilding the tables and figures, run pdfLaTeX twice again. The prose is authored separately. If the underlying tables change, review every number in the prose.

## Read the data

All CSVs are UTF-8. Rates are percentages and gaps are percentage points, subtracting the group without a cue. Rounding occurs at typesetting. A missing comparison is marked NA. Tables identify no outlet, person, article, URL or individual payment.

| File under tables/ | Contents |
|---|---|
| flow.csv and reconciliation.csv | Six topic-by-cue rows, four mutually exclusive locations and a check against the upstream aggregates. The by100 field includes a headline hit and body100 uses the opening alone. |
| primary.csv | Main results, eligibility rules, topics, years, lengths and calendar checks. Full rates precede the cell restriction. Retained rates use each side's own mix. The columns cue_pct and other_pct apply one pooled mix to both sides. |
| denominator.csv | Same cells and weights, with and without the body-amount condition. The last three terms per topic sum to H_screened. |
| secondary.csv, parser.csv and screen-flow.csv | Alternative screens, phrase and currency measures, and changes of sample. Zero supported cells yield no estimate. |
| forms-common.csv | Four headline types with a common distribution of 109 cells. |
| graph.csv, group-weight.csv and pairs.csv | Full graph diagnostics, sensitivity to repeated texts and direct cross-outlet comparisons. Groups are connected components. Group means weight each contributing component equally. |
| first-mention.csv | Exclusive first locations, rates conditional on no headline amount and the proportion of body-only articles with an early first mention. N is the parent comparison size across both groups. The four-form rows use the full four-way comparison size. |
| components.csv | Equation 2 for the incremental share or for the opening rate conditional on a headline with no amount. Each row names its target. The two columns ending in _pp sum to the gap before rounding. |
| omit-topic.csv | Reweighted contrasts at each cutoff after omitting one topic at a time. The rows marked none reconstruct the pooled estimates. |
| review.csv | Unweighted records grouped by cue status. The late_rate column gives the frequency of late mentions within a group. The share_late column gives the group's share of all late mentions. |
| F01.1.csv, F01.2.csv and F01.3.csv | Values and labels for Figures 1 through 3. See figures/captions.csv for both languages. |

In first-mention.csv and components.csv, **body** uses the primary article population. **Fixed** uses the same cells and weights on the wider screen. **Screened** uses the wider screen to form both cells and weights. **Unweighted** counts the complete screen. The **form_** entries compare each indicated construction to no cue with common weights across four forms. For all ratios, weight the article shares first, then divide. The mix of cells within a conditioned subset may therefore differ by cue status.

The five absolute cutoffs use the start of the first matching expression. For repeat_first and repeat_single the headline outcome requires repetition of the first detected body value in the same currency. A numeric match can refer to a different quantity. For any_amount, the two matched articles can contain different figures. The omit_min and omit_max columns report the extremes after dropping each participating outlet group in turn.

## Restricted reproduction from existing records

The open tables support consistency checks and document rebuilding. Re-estimating the comparisons requires access to the original licensed daily archive and restricted selection records. No download step is provided. Keep these records and the working directory outside the replication directory.

| Environment variable | Existing input or working location |
|---|---|
| DETERM_TEACHING_ARCHIVE | Directory of 1,794 daily JSON arrays named v2-YYYY-MM-DD.json. |
| PLACEMENT_INPUTS | Original study root with research-plan/roster.csv and validation/input-hashes.csv. |
| PLACEMENT_HOSTS | External CSV with columns outlet,host. Use the original study's hosts object from R/frame.R, constructed with that study's roster, teaching map and aliases. |
| PLACEMENT_TIES | Original selection-ties.rds with uk, ts and signature. |
| PLACEMENT_CODE | Original release tree containing docs/tables/annual.csv, details-cue.csv and similarity.csv under docs/tables. |
| PLACEMENT_WORK | Fresh, empty, access-controlled directory outside the package. Several stages skip completed batches. Never mix versions. |

Work in a separate copy of the package. Set those six variables before running the restricted stages. Additional R packages are DBI, duckdb and stringi. Run these commands in order, stopping on any failed command. No stage requires a live news service.

~~~sh
Rscript --vanilla R/extract.R
Rscript --vanilla R/dedup.R
Rscript --vanilla R/validate.R
Rscript --vanilla R/reconcile.R
Rscript --vanilla R/primary.R
Rscript --vanilla R/denominator.R
Rscript --vanilla R/extra.R
Rscript --vanilla R/reparse.R
Rscript --vanilla R/secondary.R
Rscript --vanilla R/accelerate.R
Rscript --vanilla R/graph.R
Rscript --vanilla R/paired.R
~~~

Then run R/placement.R, R/tables.R, R/figures.R and R/check.R in that order, followed by both typesetting passes. The two comparison implementations are checked against one another in R/estimate.R and R/primary.R. The graph stage checks all three original overlap totals. R/overlap.R is a slower alternative to R/accelerate.R. Use one matching pass. The original run used both implementations on separate unfinished batches. R/reparse.R supplies the final punctuation-aware comparisons. Keep it even if R/extra.R has finished.

The working directory contains licensed text and internal identifiers. Dispose of temporary derivatives once verified. Neither the distribution nor a source archive for typesetting should include the working directory, mappings or original records.

## Study history

The original source release is HR-7bae13c276. The files design.md and protocol.md preserve the planning record, including then-unresolved quantities and links relative to the original workspace. They are historical documents. See analysis-record.csv for their hashes, amendments.md for implementation decisions, version.yml for coverage, and the paper for the completed results. The analysis identifier describes the upstream evidence and protocol. The package checksum list covers the final files.
