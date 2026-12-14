# Does an incomplete headline change the decision to read?

## Proposed Croatian reader experiment for discussion with HUDI

**Status · Design only.** Recruitment, participant responses and estimates are PENDING-DATA. This proposal assumes no partnership, approval or funding. It is separate from the archive analysis. Numerical settings below are proposed design parameters.

The primary question concerns a choice made in a controlled reading session. Does removing one key fact from an engaging, accurate headline change the probability of opening the article? A second question concerns another publisher. After reading the same article, do readers who saw different headlines differ in the trust they express in a separate news source?

## The comparison to register

| Arm | Croatian headline shown to the reader | What the comparison can address |
|---|---|---|
| A | Plain wording that gives the key fact | Reference condition |
| B | Engaging wording that retains the same key fact | B against A examines style with the answer available |
| C | The same appeal as B, with one key fact replaced by an unresolved reference | C against B examines omission within an engaging presentation |

Use the **difference in recorded opening rates between C and B** as the sole primary contrast. Register a two-sided test. The gap might increase opening, make no detectable difference or discourage it. B against A and C against A are secondary contrasts. C against A combines two changes and cannot distinguish their contributions.

## Preparing the material

Choose archived Croatian articles across prespecified topics, including everyday public information and entertainment. Use only material cleared for the study. Work from a closed list of eligible texts, record exclusions and draw within topics before writing variants. Avoid active warnings, distressing or identifying cases, and material someone might act on outside the study. Label all items as archived. Remove identifying design elements and use two neutral publication labels, X and Y, clearly introduced as study labels.

For each text record the central fact and where it appears, then write the three variants in Croatian. Keep the date, article body, typography, screen position and surrounding material constant. Match the length and line wrapping of B and C as closely as possible. Preserve attribution, uncertainty and factual scope. Exclude any variant that requires a fabricated claim. Store the working texts, rights record and version hashes locally. Do not represent a study headline as an actual publisher's wording.

In a separate pilot, ask independent Croatian readers to identify the key fact and rate curiosity, completeness, credibility and naturalness. Confirm that A and B make the answer recoverable, that B is more engaging than A, and that C removes that answer while retaining the appeal. Revise or discard failed sets before registration. Exclude pilot readers from the main study. Keep manipulation checks in the main study descriptive.

## Enrollment and assignment

Recruit consenting adults who read online news in Croatian and live in Croatia. Prespecify the panel source, age bands, region, frequency of reading and any quotas. Record how recruitment limits generalisation. Use a single eligibility and duplicate check before assignment. Keep contact information with the recruiter. Allow skipping and withdrawal without penalty. Agree on permission to use the texts, ethics review, the participant information sheet, withdrawal process, retention period and disposal before recruitment. Publish only reviewed, coarsened aggregates.

Each reader sees **one** article from X and **one** headline variant. Randomise the order of article blocks. Within each block, three successive eligible readers receive A, B and C once each in concealed random order. Use the same planned number of blocks for every article. Allocate centrally after consent and technical checks. Staff inviting participants must not see the schedule. Store the seed separately. Never replace a participant on the basis of their choice or completion.

## The session

1. **Introduction.** Tell readers that the session uses archived articles with headings prepared for research, that the publication labels are fictional, and that all readers will be shown a text after making a choice. Explain what will be recorded and how to leave. Do not reveal the hypotheses.
2. **Choice.** Display the assigned headline from X. Offer equally prominent buttons for “Open article” and “Skip article”. Log the first valid choice before showing any article text. Opening immediately displays the text. Skipping leads to a separate reading task that displays the same text. Record display failures and exits separately.
3. **Common reading.** Invite everyone in the same block to read the identical article. Record whether it was displayed. Do not infer completion from an open event. Ask the four X questions below before showing the second source.
4. **Second source.** Show every reader the same complete headline and short article from Y, on a different topic. Use identical placement and timing. Ask the Y question without mentioning X. A difference by original assignment is the proposed test of immediate spillover in this specific setting.
5. **Checks and debriefing.** Ask the three checks last. Explain the randomisation, reveal the omitted information to everyone, show the complete headline and clarify that no real outlet authored the experimental variants. Provide the withdrawal route.

## Questionnaire

Field the Croatian wording. This English version records meaning. Offer “Cannot assess” and “Prefer to skip” separately from the scale and store both as missing for scoring. Preserve distinct reasons in the local survey log. The endpoints below anchor a **1–7** scale. Keep the order fixed across arms.

| Field | Question | 1 → 7 |
|---|---|---|
| `credibility` | How credible do you find the article from X? | Not at all → Very credible |
| `satisfaction` | How satisfied are you with what you learned from the article? | Very dissatisfied → Very satisfied |
| `return` | How likely are you to visit X again to read news? | Very unlikely → Very likely |
| `subscription` | How willing would you be to consider paying for a subscription to X? | Not at all willing → Very willing |
| `other` | How much do you trust Y as a news source? | No trust at all → Complete trust |
| `complete` | How much of the key information did the headline from X give you? | None → All of it |
| `curious` | How curious did the headline from X make you about the rest of the article? | Not at all → Very curious |
| `recognised` | Had you encountered this story before today’s session? | Yes / No / Unsure |

## Analysis planned before recruitment

**Enrollment target.** First agree the smallest meaningful absolute difference in opening rates. Enter that difference as a proportion, the expected unusable share and the number of approved stories in `plan_size()`. The planning approximation assumes independent binary responses, maximum variance, two-sided **5%** significance and **80%** power. It rounds up to complete blocks per article. Check the target against pilot feasibility and register a fixed schedule before enrollment. This calculation covers the primary contrast only. A precise spillover estimate needs separate planning.

**Primary outcome.** Use all assignments retained for analysis. A recorded voluntary opening earns 1. Skips and slots without a recorded opening earn 0. Flag the latter as missing when a choice was unobservable. Display opening and loss counts by arm. For each block subtract the B outcome from the C outcome. Average over blocks, giving every article equal weight. Multiply by 100 for percentage points.

The script tests the sharp null of no C versus B effect by conditioning on which reader received A. Among discordant B and C pairs, either direction is equally likely under that null. Report the exact two-sided probability alongside the contrast. The approximate **95% interval** uses the within-article variation in block differences and a conservative t critical value. Treat it as conditional on these articles. Where variance cannot be estimated or vanishes, withhold the interval. Report bounds under both extreme assignments of the missing choices. Never confuse missing-choice bounds with confidence limits.

**Departures.** Reconcile each allocated slot with the concealed schedule. Log technical failures, withdrawals and incomplete blocks. Honour withdrawal and deletion requests. Never silently fill a deleted response or drop an incomplete block. If the scheduled design cannot be reconstructed, report the departure, aggregate observed rates and worst-case bounds where allowed, and withhold the planned paired estimate. The helper deliberately rejects incomplete or unbalanced blocks.

**Secondary outcomes.** For each arm report the response denominator, missing share, distribution and mean of each rating. Compare C against B for Y trust, then the remaining contrasts for the X questions. Show the effect on mean ratings of assigning missing answers the two scale endpoints in opposite directions. Treat these comparisons as exploratory. Avoid conditioning on opening, recognition, time spent or passing the manipulation checks. Report observed differences, wide uncertainty and null results equally.

The session measures choices in a research interface, immediate ratings and stated intentions. It cannot establish actual paid conversions, long-term loyalty, trust in named publishers or the revenue consequences for the industry.

## Local implementation

`research/experiment/design.R` contains the sample-size calculation, `balanced_schedule()` for concealed allocation and `paired_openings()` for a completed balanced design. The fields are listed in `research/experiment/response-fields.csv`. Use a separate research environment for any future participants. For a synthetic check from the project directory, run the following command.

```text
Rscript research/experiment/design.R --selftest
```

Keep the registration, approvals and analysis separate from the book corpus. Any later use of participant observations in the book would require its own import decision.
