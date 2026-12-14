# Which fact would let a reader act?

*Public-interest information · HR-7bae13c276*

[I] A pension headline may leave you asking how much you will receive. Before calling that omission a problem, check whether the article offers a single amount that applies to you. A national average, a proposed increase and a payment already made could all trigger the same search.

## From topic words to a missing detail

[M] We searched the headline and first 350 cleaned body characters for topic terms. We then read the whole cleaned body computationally for a second, more concrete category of words. The denominator below includes only articles with that second match. A location in a headline counts even if it is a different location. The stricter comparison in the next section addresses that weakness.

| Topic screen | Detail sought | Body hits | No hit of that kind in title | First hit, median word when missing |
|---|---|---:|---:|---:|
| Product withdrawal | Product category | 1,275 | 624 | 42.5 |
| Weather | Location | 60,504 | 47,473 | 40 |
| Traffic | Location | 91,476 | 69,290 | 41 |
| Public safety | Location | 281,956 | 205,858 | 39 |
| Pension | Money expression | 29,660 | 24,307 | 115 |
| Work | Money expression | 54,911 | 44,575 | 138 |
| Tax or benefit | Money expression | 21,407 | 17,674 | 136 |
| Health | Risk expression | 128,601 | 101,626 | 94 |

![Position in words of first body detail when absent from title](../../docs/figures/F03.2-en.png)

[M] In the pension screen 13,296 body-only matches occurred after word 100. In the weather screen the corresponding count was 9,776. [I] Position measures how far a reader would have to move through this archived text to reach the first dictionary match. It cannot tell us when someone understood the story.

## A more demanding comparison

[M] In 7,798 direct pairs of pension articles with closely matching text and the same first monetary expression, neither headline repeated it in 6,874 pairs (88.15%). One did in 514 pairs (6.59%) and both did in 410. One widely distributed article can enter several pairs.

[M] For weather, one headline repeated the location in 296 of 3,524 pairs. For the withdrawal screen, 53 pairs repeated the expression in both headlines, 43 in one and 80 in neither. Among 11 pairs of identical cleaned texts, three differed. Such small groups cannot carry a national estimate.

[I] Croatian inflection can conceal a correct place reference. The list omits many municipalities, and *Jadran* can refer to a club. Normalisation can split decimals and remove a currency symbol. A product category seldom identifies a specific batch. The common string strengthens the comparison while leaving relevance and meaning open.

## Three questions about money

[M] **Does the article mention money?** In pension stories, the body contained a monetary expression in 61.69% of articles with a forward-reference cue in the headline and 36.33% without. When only the body contained an amount, the first one appeared sooner with a cue, at median word 87 versus 120.

[M] **If the body mentions money, does the headline?** In those pension articles, 14.93% of cue headlines and 18.57% of others mentioned an amount. Pooling pensions, work and taxes or benefits gives 13.34% and 19.00%. This test accepts any amount of the specified kind.

[M] **How many omissions would a search for cues miss?** Of 86,556 articles across those three screens with money in the body alone, 75,688 (87.44%) had no cue. In the individual screens the proportion ranged from 85.06% to 88.67%.

[M] For place names, the direction varied. Among articles with a place match in the body, titles with and without a cue mentioned a place in 29.19% versus 26.89% of safety coverage, 25.70% versus 24.20% of traffic coverage and 21.68% versus 20.81% of entertainment coverage. Weather went the other way at 17.42% versus 22.09%.

[Denominators and rates](../../docs/tables/breakdown-detail.csv) · [Same expression in both articles](../../docs/tables/breakdown-pairs.csv)

## Why the withdrawal screen needs care

![Forward-reference cues in selected topic screens](../../docs/figures/F03.1-en.png)

[M] The withdrawal rule selected 5,569 articles. Only 22.89% included a listed product word in the body. Of 899 cue headlines, 684 used *provjerite* or *pogledajte*. The cue rate was 15.42% in 2022 and 14.76% in the available part of 2026.

[I] The expression *povlači se* can refer to a person stepping down or troops withdrawing. The product list also misses genuine recalls. An invitation to check a product can be the useful action itself. The chart compares word searches, with no ranking of harm.

[Topic checks](../../docs/tables/breakdown-topic.csv) · [Wording by topic and year](../../docs/tables/forms-topic.csv)

[I] The same caution applies to a headline that names a region and invites readers to check a detailed map. The invitation and the place can both be present. Record them separately.

## What went wrong in a reading check

[I] An AI reviewer read 12 flagged titles and their complete normalised texts. Seven concerned forecasts, one looked back at the weather and four were mainly about something else. All eight weather items supplied geographic detail missing from the title. Incidental snow references, event names and locations in credits produced false matches.

[I] This was a targeted check of winter material selected for likely omissions. It gives no general accuracy estimate. It is a reason to require independent decisions on topic, relevance and the exact missing fact before describing public harm.

## The decision for an editor

[I] Ask whether the article contains an affected area, a product identifier, an eligibility condition or a deadline. Record one fact that changes the reader’s decision. Test whether a reader can retrieve it from the headline alone. Allow “unknown” when the body itself is unclear. The [manual](../annotation/en.md) sets out the two reading passes.

[First matches](../../docs/tables/details.csv) · [With and without cues](../../docs/tables/details-cue.csv) · [Common expressions](../../docs/tables/same-detail.csv) · [Reading check](../../docs/validation/context-check.md)
