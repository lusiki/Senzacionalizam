# Before and After the Click

**Where Monetary Amounts Appear in Croatian News**  
Working paper · Version 2 · 15 December 2026

**Luka Sikic** and **Petra Palić** · Catholic University of Croatia  
**Ozren Kronja** · HUDI

[**Read the paper · PDF**](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/working-paper.pdf) · [**Download the replication package · ZIP**](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/replication.zip) · [LaTeX · ZIP](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/latex-source.zip) · [Reproduction guide](REPRODUCE.md)

## Gdje se prvi put spominje iznos?

Naslov o rastu mirovina može najaviti *evo koliko* i pritom izostaviti iznos. Koliko se često iznos spominje u naslovu, a koliko često kad uz naslov uzmemo u obzir i prvih 100 riječi teksta?

**[M]** Među 78.211 članaka u kojima se u tekstu spominje novčani iznos usporedili smo naslove s izrazima poput *evo* ili *pogledajte* i naslove bez takvih izraza. Uspoređivali smo članke o istoj temi objavljene iste godine na portalima iz iste skupine. Za obje vrste naslova primijenili smo iste pondere. U prvoj se skupini iznos u naslovu spominje **6,19 postotnih bodova rjeđe**. Kad uz naslov uključimo prvih 100 riječi, iznos se u toj skupini pojavljuje **7,65 postotnih bodova češće**.

**[I]** Prvi iznos može biti ukupan trošak povećanja mirovina. Čitatelju koji želi znati koliko će dobiti idućeg mjeseca taj podatak možda neće pomoći. Istraživanje ne bilježi klikove ni razumijevanje pročitanoga.

[Rad na engleskom](https://lusiki.github.io/Senzacionalizam/papers/before-and-after-the-click/working-paper.pdf) · [Grafikon na hrvatskom](figures/F01.3-hr.png) · [Ukupni rezultati](tables/F01.1.csv) · [Rezultati po temama](tables/F01.3.csv) · [Opisi svih grafikona](figures/captions.csv)

## Where does the first amount appear?

A headline about pensions can say *evo koliko* (“here’s how much”) without giving a sum. How often does an amount appear in the headline alone, and how often when we include the first 100 words?

**[M]** We compared 78,211 articles with a monetary amount in the body, applying the same outlet-group, topic and year weights to headlines with and without cues such as *evo* or *pogledajte*. Headlines with cues mentioned an amount **6.19 percentage points less often**. Including the first 100 body words reversed the difference to **7.65 points more often**.

**[I]** The first figure could be the total cost of raising pensions. It may tell a reader little about next month’s payment. The study measures text placement. Clicks and comprehension were unobserved.

[![First monetary mention by topic and headline type](figures/F01.3-en.png)](tables/F01.3.csv)

[Overall results](tables/F01.1.csv) · [Results by topic](tables/F01.3.csv) · [All figures](figures/) · [Aggregate tables](tables/) · [Dictionary rules](rules/) · [R scripts](R/) · [LaTeX manuscript](paper.tex)

## Reproduce the results · Ponovite izračun

Extract the replication ZIP, or open this directory in a repository checkout. Run the command below with R, data.table, digest, yaml and ggplot2. It checks the public tables and rebuilds the additional analyses, table rows and bilingual figures in a new directory. See the [full instructions](REPRODUCE.md) for typesetting and the original study.

Raspakirajte paket za ponavljanje izračuna ili otvorite ovu mapu u lokalnoj kopiji repozitorija. Naredba provjerava zbirne tablice te u novoj mapi izrađuje dodatne izračune, retke tablica i grafikone na oba jezika. Potrebni su R i paketi data.table, digest, yaml i ggplot2.

~~~sh
Rscript --vanilla reproduce.R rebuilt
~~~

For a quick check using the supplied figures’ data, run `Rscript --vanilla R/check.R`. [Expected checks](checks.txt) · [Study version](version.yml) · [Analysis record](analysis-record.csv) · [Amendments](amendments.md)

The original article-level estimates require authorised access to the licensed archive and selection records. The public materials contain aggregate tables only.  
Za ponovni izračun iz pojedinačnih članaka potreban je odobren pristup arhivi i zapisima o odabiru članaka. U javnom paketu dostupne su samo zbirne tablice. Rad još nije prošao znanstvenu recenziju.

## Citation and history

Sikic, Luka, Petra Palić and Ozren Kronja (2026). *Before and After the Click. Where Monetary Amounts Appear in Croatian News.* Working paper, version 2, 15 December. [Project and replication files](https://github.com/lusiki/Senzacionalizam/tree/main/papers/before-and-after-the-click).

[Original design](design.md) · [Protocol](protocol.md) · [Proposal and version 1](https://github.com/lusiki/Senzacionalizam/tree/main/papers/before-and-after-the-click/history) · [Upstream study at the analysis revision](https://github.com/lusiki/Senzacionalizam/tree/7598a0b48737adb5c3a7704d00097d77eac03303)

Version 2 is the current working paper. The historical proposal, protocol and earlier draft preserve their original dates, local-review language and research plans. The repository now shares the reviewed research materials. This is a working paper and has not been peer reviewed.
