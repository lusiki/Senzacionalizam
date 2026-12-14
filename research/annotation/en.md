# What the headline leaves out

## Manual for independent Croatian readers

**Status · Proposed protocol.** Human ratings and validation results remain PENDING-DATA. All sample sizes, thresholds and confidence levels below are design choices. The two readers work in Croatian. This English edition describes how another team can apply and check the same rules.

The unit is one archived web headline paired with its own article. Decide what a reader could learn from that pair. Do not infer the newsroom's intentions, consult a live page or assess the truth of an event. A headline can use emotional language and accurately describe the article.

## First reading exercise on money

A separate exercise draws 200 pension and tax or benefit articles, 20 per topic and year. The title carries a cue and only the body matches the amount rule. Keep these records separate from development and validation. Independent ratings remain outstanding.

1. Before seeing the body, record the question the title suggests. Allow the possibility that the reader expects no amount at all.
2. After reading, decide whether one amount, several or none answer that question. Use “unclear” where the evidence is insufficient.
3. Distinguish current payments from earlier ones, proposed sums from confirmed ones and averages from personal entitlements. Record who qualifies and whether the title could retain the necessary condition.
4. This is a targeted exercise. An estimate of missing information also requires reviewing headlines without a cue. [Exercise allocation](../../docs/tables/money-queue.csv)

## Preparing the reading sets

Aim for **4,000 pairs** spread across year and topic. Record the achieved size, the number of eligible and selected items in each stratum, and any unfilled quotas. Preserve the local sample manifest with `item_id`, `story_id`, `partition`, `year` and `topic`. Give each reader a shuffled file with `item_id` and `headline`. Once first-pass decisions are recorded, supply the matching second file with `item_id`, `headline` and the archived `body`, preserving punctuation and case. Keep the group key, source metadata, algorithmic predictions and audience response out of view. Log cases where the text itself reveals a publisher.

Reserve a target **25% of story groups** for validation. Article counts can differ from this proportion. Check that variants of the same article stay together across publishers, including items near dates used to split processing batches. Verify group links from article bodies. An unmatched article forms its own group only after this check. If a link crosses partitions, merge the groups and assign them to development before opening the test labels. Log the resulting loss. If discovered after inspection, retire the contaminated test set and draw a fresh one.

Two fluent Croatian readers first code the same small development batch independently. Discuss boundary cases, revise the manual and repeat on unseen development material. Freeze the manual, cleaning code, rule definitions, thresholds and group manifest before testing. Keep a dated record of changes. For the final reading, code every item independently, including a fresh reading of any calibration items used in the analysis. Keep the validation set sealed until the working rules have been frozen.

## A reading in two passes

1. **Headline alone.** Record the subject, action and promised information using field codes. Mark `curiosity` and `emphasis` before revealing the article. Preserve this first response.
2. **Full article.** Read to the end. Identify the main event, who says what, the level of certainty, and any action a reader could take. Score the other seven dimensions. Check quotations, qualifications and dates, including later corrections that appear within the captured text.

Use **1** for evidence meeting the rule, **0** for a scorable pair without it and **U** when the evidence cannot settle the question. A clipped or corrupted body can leave headline-only dimensions scorable. Never convert an unresolved case to a negative. Multiple dimensions may apply. Keep them separate.

## The nine decisions

| Code | Mark 1 when | Boundary that matters |
|---|---|---|
| `emotion` | Wording amplifies fear, outrage or amazement beyond the account in the body. | A faithful quotation or a plainly reported severe outcome alone scores 0. |
| `withhold` | The headline points to a central fact without identifying it, and the body gives the answer. | An omitted minor detail scores 0. If the article never supplies the promised fact, assess `mismatch` instead. |
| `exaggerate` | The headline expands the magnitude, scope, frequency or novelty supported by the text. | Check the population and time period of any apparent record. |
| `urgency` | A demand to act immediately lacks support in the timing or consequences described in the body. | An immediate action with a stated pressing deadline or hazard scores 0. |
| `certainty` | A possibility, allegation or forecast becomes an established fact in the headline. | Preserve explicit questions and attributed claims when their force matches the body. |
| `mismatch` | A complete text contradicts the main claim or fails to deliver what the headline promises. | Minor compression scores 0. Missing context from a truncated capture warrants U. |
| `conflict` | The headline turns a difference of position into a personal attack, confrontation or rupture unsupported by the text. | Directly documented confrontation alone scores 0. |
| `curiosity` | The wording expressly invites discovery of an unresolved answer, identity or outcome. | A question that supplies its own answer scores 0. A question mark alone is insufficient. |
| `emphasis` | A word is highlighted in capitals, punctuation is repeated for effect, or a direct command stresses the appeal. | Exclude acronyms, proper spelling, metadata and routine punctuation. |

## Could someone act on the headline?

For each applicable fact, fill a separate row in `facts.csv`. Use `1` for sufficiently specific, `0` for absent or too vague, `U` for unclear and `X` for inapplicable. Score body and headline separately. In a recall, distinguish product identity from the batch. For a forecast, distinguish location from warning period. For a benefit, distinguish amount from eligible group and deadline. Register the fact list by topic before validation.

Count a specific omission only when the body scores 1 and the headline scores 0 for that field. Divide by the number with body 1 and a determinate headline. Report U and X counts separately. A short headline can omit a fact without making an explicit appeal to curiosity.

Number body sentences from 1 after removing repeated titles and navigation. Use the same frozen sentence boundaries for both readers. For each supplied fact, record the first sentence by whose end the answer can be reconstructed. If the answer spans two sentences, use the later one. Leave the position blank where it cannot be located. Report positional distributions only among located answers and give their coverage.

## Recording and settling decisions

Create one local copy of `ratings.csv` per reader and partition. Each item takes nine rows. Enter a short reason code in every row, such as `supported`, `scope`, `attribution`, `omitted`, `unfulfilled`, `form`, `truncated` or `ambiguous`. Enter a sentence number when available. Keep quotations, names and URLs out of coding files. Keep the licensed reading files and all row-level records outside the distributable project.

Calculate agreement **before** reconciliation. Retain the full 3 by 3 table for each dimension and the count of pairs with two binary decisions. Among those decisions report raw agreement, positive agreement and Cohen's kappa. Positive agreement counts twice the joint positives divided by the sum of both readers' positive calls. Report an undefined value if its denominator vanishes. Look for agreement driven by a large number of negatives.

A third reader, blind to the predicted labels and original decisions, reviews disagreements and any U. Accept a binary majority only with a documented reason. Leave the rest unresolved. Preserve both originals, the third reading and a separate adjudicated file. Record any challenge to a joint decision as a dated correction. Never tune on the adjudicated validation file.

## What counts as validation?

Compare a rule only with a matching human definition. An occurrence of an emotional word can be tested as a predictor of intensification, provided this distinction is explicit. Keep untested dimensions out of performance summaries.

- Use the held-out articles for the primary test. Publish the confusion counts for each rule. Report unresolved reference cases and rule abstentions by reference class.
- Precision is the share of positive calls confirmed. Sensitivity is the share of reference positives detected. Specificity is the share of reference negatives correctly rejected. Abstentions reduce sensitivity or specificity. Coverage is the share of determinate references receiving a binary prediction.
- Report **95% intervals** by drawing entire story groups with replacement **2,000 times**. Keep the seed. Repeat the error review by topic, year and outlet where the evidence allows. Examine whether a publisher's standard format or a recurring wire formula drives a result.
- As a proposed minimum for a provisional interpretive label, require positive agreement of at least **0.80**, reference resolution and prediction coverage of at least **90%** each, and lower interval limits of at least **0.80** for precision and sensitivity. Treat missing intervals or weak subgroups as insufficient for claims in that scope. These are project decisions, open to revision before testing.
- If any condition fails, report the observable cue, the error table and the uncertainty. A later rule needs a new independent test. A pass establishes performance on the stated sample only.

## Reproducible checks

Run the following from the project directory in R. The paths in this example point to local working files. The manifest covers both partitions. The other files contain validation items only. An algorithm must supply every item for each dimension it attempts in the format of `predictions.csv`.

```r
source("research/annotation/validation.R")
m <- load_local("manifest.csv")
g <- agreement(m, load_local("a.csv"), load_local("b.csv"))
v <- validate(m, load_local("adjudicated.csv"), load_local("rules.csv"))
```

To prepare the third reading, call `resolve_votes(m, a, b)` with the two loaded rating tables. It returns only the disputed item keys and dimensions. Supply the completed third table as the fourth argument to propose the adjudicated file. Review the reasons before accepting that file.

The script reports unweighted performance on the validation sample. It withholds degenerate intervals and intervals with fewer than **95%** usable draws. Remove duplicate summary values before adding counts across rows. The nine cells in each agreement table share a summary. Each performance measure repeats its dimension's confusion counts. To estimate an archive rate from a stratified sample, document inclusion probabilities and apply the corresponding weights. Without them, confine the rates to the sample. Story resampling cannot repair gaps in archive coverage.
