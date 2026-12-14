# Provjera rezultata u R-u · Reproducing the results in R

[Hrvatski](#hrvatski) · [English](#english) · [Ulazne datoteke / Input files](#inputs) · [HR-7bae13c276](docs/validation/version.yml)

## Hrvatski

**Iz javnih tablica možete ponovno izraditi grafikone i provjeriti zbirne izračune. Za ponovni izračun medijana na grafikonu F03.2 i ponderiranih prosjeka na grafikonu F04.2 potrebni su izvorni zapisi.** Za ponovno povezivanje članaka i objava potrebni su licencirani zapisi, popis izvora i pravila pridruživanja portala i stranica. Ti podaci ostaju izvan repozitorija.

Pokrenite naredbe iz korijenske mape repozitorija. Prva naredba provjerava zbrojeve, nazivnike, udjele, podatke za svaki grafikon i tekstove na oba jezika uz grafikone. Rezultate sprema u [popis provjera](docs/validation/checks.csv). Druga naredba provjerava pretraživanje i rječnike na izmišljenim primjerima. Treća izrađuje grafikone u novoj mapi koju sami odaberete.

## English

**You can reconstruct the figures and check aggregate arithmetic from the public tables. Recomputing the medians in F03.2 and weighted means in F04.2 requires the underlying records.** Repeating article matching and post linkage requires licensed records and the corresponding source mappings, which are excluded from this release.

Run the commands below from the repository root. The first reconciles counts, denominators, rates, figure inputs and bilingual captions. It refreshes the [check log](docs/validation/checks.csv). The second also tests the search algorithm and dictionaries on synthetic examples. The third draws both language editions into a new directory of your choice.

### R

```r
# Required for aggregate checks
install.packages(c("data.table", "digest", "yaml"))

# Additional packages for --selftest and for the restricted analysis
install.packages(c("DBI", "duckdb", "stringi"))

# Additional packages for --figures
install.packages(c("ggplot2", "svglite"))
```

```sh
Rscript run.R
Rscript run.R --selftest
Rscript run.R --figures ../redrawn-figures
```

[M] Provjereno u R-u 4.6.0 na sustavu Windows. Izgled slova može se razlikovati na drugim računalima.  
[M] Tested with R 4.6.0 on Windows. Fonts can vary across systems.

| Package | Version | Package | Version |
|---|---|---|---|
| data.table | 1.18.4 | digest | 0.6.39 |
| yaml | 2.3.12 | DBI | 1.3.0 |
| duckdb | 1.5.4 | stringi | 1.8.7 |
| ggplot2 | 4.0.3 | svglite | 2.2.2 |

### Primjer · Example

[M] Za svaku skupinu povezanih članaka na pragu sličnosti od 90 % provjeravamo razlikuje li se izbor riječi i pojavljuje li se odabrani izraz samo u nekim naslovima. Svaka skupina jednako pridonosi rezultatu.  
[M] At the 90% similarity threshold, each connected group counts once. The two percentages measure variation in wording and variation in the presence of a forward-reference cue.

```r
groups <- read.csv("docs/tables/similarity.csv")
g <- subset(groups, threshold == "0.9")
round(100 * c(wording = g$wording_stories, cue = g$cue_stories) / g$stories, 2)
```

[Tablica / Table](docs/tables/similarity.csv) · [Grafikon / Figure F02.1](docs/tables/F02.1.csv) · [Postupak / Matching](docs/methodology/matching.md) · [R](R/match.R)

## Inputs

**Samo za ovlaštene korisnike izvorne građe.** Naredba `Rscript run.R --analyse` pokreće izdvojenu obradu. Prije pokretanja postavite apsolutne putanje iz tablice. Radna mapa mora biti nova, a sve putanje izvan repozitorija. Radna mapa sadržavat će i izvorne tekstove, podatke o pojedinim izvorima i materijale za čitanje. Nemojte je objavljivati. U javnom izdanju provjereni su rad sa zbirnim tablicama i primjeri za provjeru koda. Prilagođeni postupak izdvajanja izvornih podataka ovdje nije ponovno pokrenut.

**For authorised archive users only.** `Rscript run.R --analyse` starts a separate analysis. Set the absolute paths below first. Choose a new workspace and keep every path outside the repository. The workspace will contain full texts, individual source data and reading files. Keep it restricted. Verification of the public edition covered aggregate calculations and software fixtures. The adapted extraction pipeline has not been rerun on the licensed inputs.

| Variable | Sadržaj · Contents |
|---|---|
| `SENS_WORK` | Nova mapa unutar postojeće mape · A new directory under an existing parent |
| `SENS_ARCHIVE` | Dnevne JSON datoteke · Daily JSON arrays, `v2-YYYY-MM-DD.json`, 2022-01-01 – 2026-11-29. Fields in [01_archive.R](R/01_archive.R) |
| `SENS_LEGACY` | Zasebna baza za 2021. · Read-only DuckDB supplement for 2021, table `media_data_all`, fields in [07_legacy.R](R/07_legacy.R) |
| `SENS_FRAME` | Mapa s četiri datoteke u kodiranju UTF-8 · Directory containing the four UTF-8 CSV mappings below |
| `SENS_TIES` | Neobvezna datoteka za odabir zapisa s jednakim vremenom · Optional RDS table of tie decisions with `uk`, `ts`, `signature` as in [02_web.R](R/02_web.R) and [frame.R](R/frame.R) |

| CSV | Stupci · Columns |
|---|---|
| `roster.csv` | `scope,outlets` · Oznake portala po skupinama, odvojene razmacima, uz zaseban redak `agency` · Space-separated outlet identifiers by scope, including a separate `agency` row |
| `hosts.csv` | `outlet,host` · Domene i poddomene malim slovima, bez početnog `www.` · Explicit host aliases, lowercase with leading `www.` removed |
| `pilot.csv` | `outlet,host` · Popis za probni tjedan · Pilot week mapping |
| `pages.csv` | `page,outlet,batch` · Svaka stranica pripada točno jednoj skupini za izdvajanje, `base` ili `extra` · Each page belongs to exactly one extraction batch, `base` or `extra` |

Bez datoteke `SENS_TIES` kod za zapise s jednakim vremenom primjenjuje stalni redoslijed prema sadržaju. To može promijeniti odabrane članke. Rezultati nove obrade dobivaju vlastitu oznaku jer se u izračun uključuju i vanjske datoteke s popisima izvora.

Without `SENS_TIES`, the code resolves ties by a deterministic content sort. This can change the selected records. A fresh run receives a distinct fingerprint that also covers the external mapping files.

[Provjera redoslijeda / Tie sensitivity](docs/validation/tie-order.csv) · [Pokretanje / Driver](R/restricted.R) · [Izračun grafikona / Figure calculations](R/17_figures.R) · [Provjere / Checks](R/20_check.R)
