# Which fact would let a reader act?

*Public-interest information · HR-7bae13c276*

[I] A weather alert is immediately useful if readers can locate themselves inside or outside the affected area. The relevant detail in a pension story might instead be eligibility. The archive lets us check the presence of candidate information. Deciding which detail matters requires a reader.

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

[M] We compared titles of closely matching articles whose bodies contain the same first matching expression. Within each pair, the two article screens must also agree on the topic. In the recall screen, both headlines repeated the expression in 53 pairs, one did in 43 and neither did in 80. Of the 11 pairs with identical normalised bodies, three differed. Such small groups cannot carry a national estimate.

[M] In the weather screen only one headline repeated the expression in 296 of 3,524 pairs. For pensions the count was 514 of 7,798. These are direct pairs. A widely republished text can contribute several.

[I] Croatian inflection can conceal a correct place reference. The list omits many municipalities, and *Jadran* can refer to a club. Normalisation can split decimals and remove a currency symbol. A product category seldom identifies a specific batch. The common string strengthens the comparison while leaving relevance and meaning open.

## Does the invitation coincide with less detail?

[M] Among pension articles with a money match, 85.07% of cue titles and 81.43% of other titles lacked that kind of expression. The corresponding figures were 82.58% and 77.91% for weather locations, and 56.13% and 47.16% for product categories in the withdrawal screen.

[I] A useful counterexample is a headline that names the region and invites readers to check a detailed map. The invitation is a cue even when the location is supplied. Allow both judgements in the review form.

## What went wrong in a reading check

[I] An AI reviewer read 12 flagged titles and their complete normalised texts. Seven concerned forecasts, one looked back at the weather and four were mainly about something else. All eight weather items supplied geographic detail missing from the title. Incidental snow references, event names and locations in credits produced false matches.

[I] This was a targeted check of winter material selected for likely omissions. It gives no general accuracy estimate. It is a reason to require independent decisions on topic, relevance and the exact missing fact before describing public harm.

## The decision for an editor

[I] Ask whether the article contains an affected area, a product identifier, an eligibility condition or a deadline. Record one fact that changes the reader’s decision. Test whether a reader can retrieve it from the headline alone. Allow “unknown” when the body itself is unclear. The [manual](../annotation/en.md) sets out the two reading passes.

[First matches](../../docs/tables/details.csv) · [With and without cues](../../docs/tables/details-cue.csv) · [Common expressions](../../docs/tables/same-detail.csv) · [Reading check](../../docs/validation/context-check.md)