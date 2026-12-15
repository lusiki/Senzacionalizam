# Where does the amount appear?

> Forward references and the placement of monetary information in Croatian online news

## The idea in two paragraphs

[I] A headline about a pension increase can promise “here’s how much” and leave out the sum. One editor might put the figure in the opening sentence. Another might leave it until the last paragraph. A count of teasing phrases treats those stories alike. We can distinguish them by recording where an amount first appears.

[M] In 105,978 articles with an amount in the body, headlines with a forward-reference cue mentioned an amount less often. Include the opening 100 words and the order reverses. [I] The next question is whether that pattern survives comparisons within the same outlet, subject and year. This needs only the existing archive.

## The preliminary comparison

[M] The same articles enter both rows. A cue is a listed expression such as *evo* or *pogledajte*. The opening counts when a monetary expression starts within the first 100 cleaned body words.

| Where an amount appears | Cue | No cue | Gap |
|---|---:|---:|---:|
| In the headline | 13.34% | 19.00% | −5.66 pp |
| In the headline or opening | 58.85% | 50.13% | +8.72 pp |

[I] **Recommendation.** Write a paper about where concrete information appears. Its strongest contribution would be showing when a conclusion drawn from the headline changes as soon as the opening text enters the comparison. A first amount might be an average, an old rate or a budget total. It cannot certify what an individual will receive.

## What is ready

[M] I recalculated the table in R from the released aggregates of *Same story, different headline* [A]. The underlying comparison pools several expressions. Results for the specific phrase *evo koliko* are PENDING-DATA.

[I] This is an exploratory follow-up. The proposal separates the aggregate results already seen from the comparisons still to run. Throughout, [M] marks recorded evidence or arithmetic, [I] a reading or expectation, and pp denotes percentage points. The proposed checks and time budget are planning decisions.

---

# What the paper would add

> Two stories can leave the same gap in a headline and fill it at very different points in the text.

## A headline can do more than summarise

[I] Dor’s account of relevance explains why a headline can help readers decide whether a story concerns them without carrying its central fact [1]. Blom and Hansen describe how a forward reference directs the reader to material still to come [2]. The distinction matters for this project. A phrase may invite a reader onwards even when the headline already contains a number.

[M] In Croatian research, Lechpammer and colleagues interviewed journalists and editors about their use of clickbait [3]. Podboj and Vitkūnė-Bajorinienė analysed the interaction of headlines and other elements in Croatian and Lithuanian news [4]. Anđelić and colleagues developed a Croatian classification dataset and evaluated automatic detection [5]. [I] These studies motivate three separate questions about editorial motives, presentation and classification. Our text records support a fourth question about placement.

## The closest precedents

[M] Birkner and Keute examine whether basic story elements occur in the opening of German news [6]. Hagen and colleagues and the SemEval team locate or generate the information that satisfies a teaser [7, 8]. Research on quantitative journalism distinguishes reporting a magnitude from explaining a comparison [9]. Numerical headline research also shows why a figure in a title need not be copied literally from the story [10].

[I] We combine the placement question with a specific, repeatable measure. Both groups must contain a monetary expression in the body for the main comparison. Each article then contributes once at each reading point. Keeping the denominator fixed makes it possible to measure a reversal directly.

## Why leave clicks out?

[M] Studies of headline concreteness and numerical wording use data on choices, clicks or memory [11, 12]. [I] Applying those findings to Croatian readers would require evidence about their behaviour. A share count cannot supply that evidence. The paper can make a contribution even if no audience outcome is available.

## Three possible explanations

[I] If outlets defer a figure only until the opening, the gap should close quickly. If they keep the number out of view for longer, the deficit should persist deeper into the text. If certain outlets routinely combine teasing headlines with short payment notices, the reversal could shrink once the comparison holds outlet, subject and length constant. These are competing readings of an observed pattern, each with a different prediction.

---

# What the tables already show

> Among articles with a monetary expression in the body, the cue group gains more when the opening is included.

## Reconstruct the comparison

[M] The public file *details-cue.csv* records the number of articles with an amount in the body, those also mentioning money in the headline, and those whose first body match starts after word 100 with no headline hit. Subtract the last count from the body total to get the cumulative count [A, B].

| First place an amount is detected | Cue | No cue |
|---|---:|---:|
| Headline | 1,673 | 17,749 |
| No headline hit, first body hit by word 100 | 5,708 | 29,093 |
| No headline hit, first body hit after word 100 | 5,160 | 46,595 |
| Total with an amount in the body | 12,541 | 93,437 |
| Headline or opening, first two rows combined | 7,381 | 46,842 |

[M] Opening mentions add 45.51 percentage points to the cue group and 31.14 to the other group. The difference in those gains is 14.38 points. It more than offsets the initial 5.66-point deficit. Calculations use unrounded counts throughout.

## A weak result matters

| Topic | Body hits | Headline gap | Headline or opening gap |
|---|---:|---:|---:|
| Pensions | 29,660 | −3.65 pp | +8.35 pp |
| Work | 54,911 | −5.76 pp | +11.32 pp |
| Taxes and benefits | 21,407 | −9.09 pp | +0.24 pp |

[M] Each gap subtracts the no-cue rate from the cue rate. Giving both groups the same topic shares, proportional to the pooled body hits above, gives −5.84 points for headlines and +8.25 points for headlines or openings. This adjustment addresses only the mix of the three topics.

[I] Taxes and benefits end in a near tie despite the largest headline difference. Keep that row in the main text. It makes the claim more precise and gives the subsequent analysis a concrete question about variation across topics.

---

# The denominator changes the story

> The archive can tell us that a number appears early in one of two places. It cannot yet tell us which group puts numbers earlier in the body overall.

## Selection into the main comparison

[M] The three topic screens select 294,479 articles. Articles with a cue are much more likely to contain a detected amount in their bodies. This difference precedes the comparison on the previous page.

| What is counted | Cue | No cue |
|---|---:|---:|
| All articles in the three topic screens | 23,071 | 271,408 |
| Body hit as a share of all screened articles | 54.36% | 34.43% |
| Hits in both fields as a share of all screened articles | 7.25% | 6.54% |
| Headline hit among articles with a body hit | 13.34% | 19.00% |

[I] The last two rows use the same headline-and-body counts. Changing the denominator changes the sign. We still need the articles containing an amount in the headline alone to calculate overall headline rates. Present the four possible combinations of headline and body hits in the paper’s first results table.

[M] Of 86,556 articles with an amount in the body alone, 75,688 (87.44%) have no listed cue. [I] An editor who checks only cue headlines would miss most cases of this kind, even though the conditional omission rate is higher among cue headlines.

## What we can bound now

[M] Among articles with a body amount and none in the headline, 52.52% with a cue and 38.44% without one have a first body hit by word 100. That comparison drops every headline hit. Its composition therefore depends on the very feature being studied.

[M] Across all body hits, the public table leaves the early body status of 1,673 and 17,749 articles unknown. If none of those headline hits also have early body hits, the rates start at 45.51% and 31.14%. If all do, they reach 58.85% and 50.13%. Taking opposite extremes, the possible gap spans **−4.62 to +27.72 points**.

[I] These limits follow from the missing cross-tabulation. Either group could lead on body position alone. The most useful next calculation is to count the first body position for every article with a body hit, including those that mention money in the headline. That one cross-tabulation resolves the uncertainty.

---

# Which records enter the study?

> Keep the existing web archive fixed. Published research informs the design. No outside dataset is needed for estimation.

## Establish the sample

[M] The independent study HR-7bae13c276 uses the Determ archive. It covers 7,727,248 retained articles from 120 outlet groups, 1 January 2022 through 29 November 2026 [A]. Researchers selected the outlets deliberately. The archive cannot represent every Croatian outlet. The final year is partial. The earlier 2021 supplement used a different collection procedure and stays outside the study.

[M] The release excludes the agency from its main figures, removes specified listing paths and keeps the earliest usable record per normalised URL. It requires a cleaned headline of at least ten characters and at least 50 body words. Processing removes one matching initial headline from the body. The date comes from the daily archive file [B].

## Reproduce the rules first

[M] The topic rule checks the headline and first 350 cleaned body characters in a fixed order. The first matching topic wins. Pensions, taxes and benefits, and work are mutually exclusive screen results. The cue indicator is the union of *evo*, listed invitations and demonstrative constructions. Neither every question nor every numeral is a cue.

[M] The money rule looks for digits followed by a listed currency form, sometimes with a scale word. The cleaned input loses punctuation and the euro symbol. A match can begin on the fractional part of a decimal. The rule can miss a sum written in words. The public rates are counts of these matches.

## Verify the inputs before proceeding

Use the retained article features described in [B] if available through the authorised research environment. Check the original batch hashes and tie decisions where retained. Reconcile all six topic-by-cue rows, including headline hits and late counts, before running comparisons. A new reconstruction receives its own identifier. Log unresolved differences and keep the two runs separate.

If only the public tables are available, publish the arithmetic, topic adjustment and bounds as a shorter methods note. No API refresh, live page check, survey, experiment, manual annotation, new automated ratings or extra collection enters either version. All calculations on archived text use explicit, documented rules.

---

# The main test

> Compare articles from the same outlet group, in the same topic and calendar year. Use the same mix of those groups for both outcomes.

## Define the comparisons before opening the records

Take one retained URL as one observation. For the main comparison require a detected body amount. Let H indicate a headline amount. Let B(k) indicate a first body match starting at or before cleaned word k, regardless of the headline. C(k) counts an article once if H or B(k) is present. Use 100 as the primary cutoff because the earlier report already tabulates it. It has no assumed psychological significance.

Calculate cue minus no-cue differences in percentage points. The joint question asks whether the H gap is negative and the C(100) gap positive. The B(100) gap compares the shares with a first body hit by word 100. Reserve broader timing claims for a consistent pattern across cutoffs. These within-group results are PENDING-DATA.

## Keep the comparison fair

**1. Establish overlap.** Form outlet × topic × year groups. Retain groups with at least five eligible articles of each cue status. Show counts and the fraction retained on each side, overall and by topic. Report the full sample, the restricted sample before weighting and the weighted comparison separately.

**2. Calculate rates.** Within each group, divide the number of hits by the number of eligible articles of that cue status. Use the group’s pooled article count divided by all retained articles as its weight. Multiply each within-group difference by that weight and sum. Hold membership and weights fixed for H, B and C at every cutoff.

**3. Inspect stability.** Repeat with minimum counts of one and ten per side. Give each outlet equal total weight in a separate calculation, retaining its internal article mix. Omit each outlet, then each year, in turn. Report ranges and sign changes. If either side loses more than half its articles, lead with that limitation. If no groups overlap, report that failure.

[I] The comparison describes the observed archive. Publishers can run different types of stories inside the same group. The weights address observed composition without creating a causal estimate. The omission ranges measure sensitivity to particular contributors. They carry no probability guarantee.

## What goes into the analysis record

Before any article-level calculation, save the dated protocol, the aggregate results already seen, the code version and the proposed thresholds. Record later changes separately. Treat additional subgroup findings as exploratory. No part of this design supplies an untouched test of the public result.

---

# Ways the result could fail

> Each check has a specific rival explanation. Record every result, including those that weaken the proposed argument.

## The rules may create the pattern

**Selection.** Start over with all screened articles. Report headline only, body only, both and neither by cue. Recompute H and C with that denominator and its own common weights. Separately assign topics using only the first 350 cleaned body characters, then the whole body. Keep dictionary order fixed. Report entries and exits. Early wording can determine topic eligibility in the original rule.

**Length and position.** Compare H with C and B at 25, 50, 100, 150 and 200 words. Keep short articles in the primary sample. Repeat among bodies of at least 200 words, within length bands of 50 to 149, 150 to 299 and 300 or more, and with the first quarter of the body as the boundary. An apparent advantage could reflect shorter copy.

**Currency.** Where archived originals remain available, match amounts before punctuation is stripped. Preserve decimal commas, grouped thousands, spaces and currency symbols. Keep currency, scale and numeric value together. Reject ambiguous parses from the exact-value check and report their count. Separate 2022 and subsequent years and report currency forms. Compare articles with a single distinct value against those with several. Recheck cases with and without a repeated headline prefix.

## The type of story may matter

**Wording.** Compare literal adjacent *evo koliko* against no cue. Then compare other *evo* uses and remaining cues against no cue, assigning overlaps in that order. Separately restrict the headline outcome to repetition of the first body value in the same currency. An exact match still cannot establish the figure’s relevance [10].

**Timing.** Use January through 29 November of each year, then remove the seven previously flagged 2022 days and check April 2024 separately [B]. Repeat with the existing panel of 99 outlets contributing at least 100 articles in every observed year. Treat these as sensitivity checks. No change date is proposed.

[M] **A comparison outside money.** For weather articles containing a listed place term, the headline gap is −4.68 points and the cumulative gap is −0.20 points [A]. [I] This example cautions against generalising from money to all missing details. The accompanying table reports every available topic and its own marker.

If original strings are unavailable, mark the currency, wording and alternative topic checks that require them as unavailable. Keep the claim at the level of the original dictionary. No new article retrieval is needed.

---

# A second comparison across outlets

> What happens when two outlets have nearly the same body text and the same monetary amount to put in the headline?

## A narrow test of presentation

[M] The existing study reports 296,200 connected groups at 90% body overlap, with both cue types in 23,752 groups. Across all topics just 703 groups with identical cleaned bodies contain both cue types [A]. The usable money subset is PENDING-DATA. Counting shared five-word sequences has precedent in studies of news reuse [13, 14].

Use existing direct cross-outlet links within two calendar days. Require at least 90% Jaccard similarity between sets of consecutive five-word sequences in the cleaned body. Retain pairs with the same screened topic, one cue headline, one other headline, and the same single unambiguous monetary value and currency in both bodies. Only cleaned body sequences enter the score. Residual headline words in the body can affect it.

Count whether just the cue headline repeats that value, just the other headline does, both do, or neither does. Include ties. Score the first case +1, the second −1 and ties zero. Average direct pair scores within each original connected group, then average the contributing groups equally and multiply by 100. Report groups, pairs, distinct articles, outlets and the number of groups with unequal headline outcomes.

## What would count as evidence?

Repeat at 95% and with identical cleaned strings. Rebuild groups at each threshold from the full network before filtering eligible direct pairs. Never treat an indirect link as a pair. With identical bodies, body position is fixed, so this test concerns headline wording alone. If exact parsing fails, require a dictionary hit in each body and compare any headline amount. Drop the shared-value claim. If links are unavailable, omit the test.

[I] A negative gap would be consistent with differences in presentation even among similar texts. A near-zero gap would leave differences in story choice as a stronger rival. A reversal would qualify the pooled interpretation. Shared copy, templates and updates prevent assigning authorship, copying direction or intent.

As a separate check on repeated coverage in the main analysis, give each connected group a total weight of one divided evenly among its eligible articles. Give every unlinked article weight one. Keep the original overlap rule on counts, then recompute rates and common weights using these article weights. Report how much the result changes.

If no eligible groups remain, give the attrition counts. If one outlet determines the sign, label the comparison unstable. Preserve the primary analysis whatever this narrower test returns. It cannot represent stories with no close match.

---

# How to decide what to write

> The paper has a useful conclusion even if the opening advantage disappears.

## Decisions for the results section

| Observed outcome | Claim the paper can support |
|---|---|
| H is lower and C(100) higher after adjustment | The direction of the gap depends on how much text enters the comparison. Report the size of each difference. |
| C(100) is higher while B(100) is flat or lower | Keep the result about either location. Withdraw any claim of earlier body placement overall. |
| The signs change on restriction or weighting | Lead with selection or publisher composition. Identify the step at which the sign changed. |
| One topic, outlet or word cutoff carries the result | Name the narrow setting. Report the conflicting estimates alongside it. |
| A revised money rule removes the pattern | Treat measurement sensitivity as the main finding. Keep the original result visible as a benchmark. |
| Neither within-group contrast is supported | Write the methods note about how headline counts depend on the comparison population. |

Treat zero as no directional difference. Show magnitudes to two decimals and avoid a universal claim from a small positive value. If either sign changes on removing a single outlet or year, call the pattern sensitive to composition. Display each topic even when the pooled comparison appears stable.

## Uncertainty and disclosure

[I] Missing outlets, extraction rules and repeated reporting matter more here than a narrow interval calculated as if articles were independent random draws. Show support, omission ranges and the currency, length and wording checks together. Do not select the cutoff that produces the largest contrast.

Release only reviewed aggregate tables, the rules, version record and R code. Withhold full text, identifying fragments, URLs, source rosters, outlet results, internal keys and individual monetary values. Suppress small cells and recoverable complements before external distribution. Existing literature is background only. The project needs no new empirical import. This proposal is a local working document.

---

# From calculation to working paper

> Working title  /  Where does the amount appear? Forward references and monetary information in Croatian online news

## An abstract to build on

[M] A Croatian news archive offers two ways to measure how quickly articles present monetary information. Among 105,978 articles on pensions, work, or taxes and benefits containing an amount in the body, 13.34% of headlines with a forward-reference cue also contain an amount, compared with 19.00% of headlines without one. When the headline and the first 100 body words are considered together, those shares are 58.85% and 50.13%. The gap at this second point is largest for work and close to zero for taxes and benefits.

[I] We propose to test whether these differences persist within outlet, topic and year, and whether the same monetary value appears under alternative headlines for closely matching texts. The distinction between the placement of an amount and the resolution of a reader’s question sets the limit of the evidence.

## Order of the paper

**Introduction and theory.** Open with the two reading points. Connect forward reference to the convention of giving key facts early. Explain why a teaser and an informative opening can coexist.

**Data and methods.** Describe the bounded archive and prior analyses. Show the sample flow, definitions, selection into the body-positive group, common weights and alternatives before any adjusted result.

**Results.** Start with the four headline/body combinations. Follow with the fixed-denominator comparison by topic, then the adjusted estimates and omission ranges. End with the matched headlines only if usable. Put every specification and exclusion in the appendix.

**Discussion.** Explain which account survived. Distinguish the availability of a number, the relevance of that number and any response by readers. Close with the practical question an editor can check directly. Which amount appears first, and whom does it describe?

## One researcher, one laptop

If retained features are available, budget day 1 for reconciliation and a dated analysis record, days 2 and 3 for the main comparisons, days 4 and 5 for sensitivity and matching, days 6 and 7 for writing, and day 8 for independent checks and revision. If inputs are missing, use the public-table version and state what remains unidentified.

The public calculation uses base R. For the larger run, project only the necessary fields from retained features, use R and DuckDB to process archived text in batches, and keep only aggregate outputs for review. Avoid rerunning the earlier social-media extraction.

---

# Sources and further reading

> Study materials are listed first. Each linked reference identifies the source used for a design decision. No external records enter the calculations.

## A  /  Evidence and code

[A] *Same story, different headline* (14 December 2026). [Study](https://lusiki.github.io/Senzacionalizam/en/reports.html) · [Counts by cue](https://lusiki.github.io/Senzacionalizam/tables/details-cue.csv) · [Published percentages](https://lusiki.github.io/Senzacionalizam/tables/breakdown-detail.csv) · [Matching counts](https://lusiki.github.io/Senzacionalizam/tables/similarity.csv)

[B] [Methods](https://lusiki.github.io/Senzacionalizam/en/methods.html) · [Rules](https://lusiki.github.io/Senzacionalizam/dictionaries/rules.csv) · [Topic order](https://lusiki.github.io/Senzacionalizam/dictionaries/topics.csv) · [Feature extraction](https://github.com/lusiki/Senzacionalizam/blob/7598a0b48737adb5c3a7704d00097d77eac03303/R/features.R) · [Counting code](https://github.com/lusiki/Senzacionalizam/blob/7598a0b48737adb5c3a7704d00097d77eac03303/R/10_counts.R) · [Study amendments](https://github.com/lusiki/Senzacionalizam/blob/7598a0b48737adb5c3a7704d00097d77eac03303/docs/research-plan/amendments.md)

## B  /  Headlines and Croatian journalism

[1] Dor (2003). [On newspaper headlines as relevance optimizers](https://doi.org/10.1016/S0378-2166%2802%2900134-0). Journal of Pragmatics.

[2] Blom & Hansen (2015). [Forward-reference as lure in online news headlines](https://www.sciencedirect.com/science/article/pii/S0378216614002410). Journal of Pragmatics.

[3] Lechpammer, Kanižaj & Beck (2024). [Mamilice kao prodavanje magle](https://hrcak.srce.hr/en/clanak/463500). Medijske studije.

[4] Podboj & Vitkūnė-Bajorinienė (2025). [Online Headlines in Croatian and Lithuanian News Media](https://www.journals.vu.lt/respectus-philologicus/en/article/view/37888). Respectus Philologicus.

[5] Anđelić, Šipek, Majer & Šnajder (2025). [What Makes You CLIC](https://aclanthology.org/2025.bsnlp-1.14/). Slavic NLP.

## C  /  Placement, numbers and audience evidence

[6] Birkner & Keute (2026). [Is Digitization Turning the Inverted Pyramid Upside Down?](https://doi.org/10.1080/1461670X.2026.2699782) Journalism Studies.

[7] Hagen et al. (2022). [Clickbait Spoiling via Question Answering and Passage Retrieval](https://aclanthology.org/2022.acl-long.484/). ACL.

[8] Fröbe et al. (2023). [SemEval Task 5 on clickbait spoiling](https://aclanthology.org/2023.semeval-1.312/). SemEval.

[9] Voiklis et al. (2022). [Surveying the Landscape of Numbers in U.S. News](https://digitalcommons.usf.edu/numeracy/vol15/iss1/art2/). Numeracy.

[10] Huang et al. (2024). [NumHG, a dataset for number-focused headline generation](https://aclanthology.org/2024.lrec-main.1078/). LREC-COLING.

[11] Aubin Le Quéré & Matias (2025). [When curiosity gaps backfire](https://www.nature.com/articles/s41598-024-81575-9). Scientific Reports.

[12] Peters et al. (2026). [Numerals in news headlines](https://www.nature.com/articles/s41598-026-77133-0). Scientific Reports.

## D  /  Comparing shared texts

[13] Nicholls (2019). [Detecting Textual Reuse in News Stories, At Scale](https://ijoc.org/index.php/ijoc/article/view/9904). International Journal of Communication.

[14] Cagé, Hervé & Viaud (2020). [The Production of Information in an Online World](https://academic.oup.com/restud/article-abstract/87/5/2126/5673396). Review of Economic Studies.
