# Što nedostaje u naslovu?

## Upute za neovisno čitanje i označavanje članaka

**Status · Prijedlog postupka.** Oznake čitatelja i rezultati provjere još se čekaju (PENDING-DATA). Veličina uzorka, pragovi i razine pouzdanosti u nastavku dio su plana. Oba čitatelja rade na hrvatskom jeziku.

Čitajte naslov s portala i pripadajući članak onako kako su pohranjeni u arhivi. Procijenite što iz njih čitatelj može doznati. Ne nagađajte o namjerama uredništva, ne otvarajte današnju inačicu stranice i ne prosuđujte istinitost vijesti. Naslov može biti emocionalno obojen i vjerno prenijeti sadržaj članka.

## Prva provjera iznosa

Za zasebnu vježbu odabrano je 200 članaka o mirovinama te porezima i naknadama, po 20 za svaku temu i godinu. Izraz u naslovu upućuje na nastavak, a pravilo za iznos prepoznalo je iznos samo u tekstu. Ovu vježbu držite odvojeno od uzorka za razvoj i provjeru pravila. Ocjene neovisnih čitatelja još nemamo.

1. Prije čitanja teksta zapišite na koje bi pitanje naslov trebao odgovoriti. Dopustite i mogućnost da čitatelj uopće ne očekuje iznos.
2. Nakon čitanja označite odgovara li na pitanje jedan iznos, više njih ili nijedan. Kad se ne može odlučiti, odaberite »nejasno«.
3. Razlikujte novu isplatu od ranije, najavljenu od potvrđene, prosjek od osobnog iznosa. Navedite kome iznos pripada i ima li naslov mjesta za nužan uvjet.
4. Izbor je namjeran. Za procjenu koliko često iznos izostaje treba provjeriti i naslove bez izraza. [Raspodjela za vježbu](../../docs/tables/money-queue.csv)

## Priprema za čitanje

Planiramo obuhvatiti **4 000 parova** naslova i članaka raspoređenih po godinama i temama. Za svaku skupinu zabilježite koliko je članaka zadovoljilo uvjete, koliko ih je odabrano i gdje nije bilo moguće ispuniti kvotu. U lokalnom popisu uzorka sačuvajte polja `item_id`, `story_id`, `partition`, `year` i `topic`. Svakom čitatelju nasumično promijenite redoslijed članaka. Čitatelj najprije dobiva samo `item_id` i `headline`. Tek nakon što zabilježi prve procjene, dobiva drugu datoteku koja uz ta polja sadržava i izvorni tekst članka (`body`) sa sačuvanom interpunkcijom i velikim i malim slovima. Sakrijte podatke o povezanim člancima, nakladniku, računalnim oznakama i odazivu publike. Zabilježite kada se nakladnik može prepoznati iz samog teksta.

Za završnu provjeru planiramo izdvojiti **25% skupina članaka o istoj vijesti**. Udio pojedinačnih članaka može biti drukčiji. Usporedbom tekstova provjerite jesu li sve inačice ostale na okupu, čak i kad su ih objavili različiti portali ili kad su zapisi obrađeni u različitim vremenskim odsječcima. Tek nakon te provjere članak bez para može činiti vlastitu skupinu. Ako se inačice pojave u oba uzorka, spojite ih i pridružite uzorku za razvoj pravila prije uvida u rezultate provjere. Zabilježite koliko se time smanjio uzorak za provjeru. Ako problem otkrijete nakon uvida u rezultate, izdvojite nov, neovisan uzorak za provjeru.

Dvoje čitatelja koji dobro vladaju hrvatskim najprije neovisno označava isti manji dio uzorka za razvoj pravila. Raspravite granične slučajeve, doradite upute i ponovite postupak na člancima koje još niste čitali. Prije provjere zaključajte upute, postupak čišćenja teksta, pravila, pragove i popis skupina. Uz svaku izmjenu navedite datum. Pri završnom čitanju svatko ponovno samostalno označava sve članke, uključujući one iz vježbe ako ulaze u analizu. Uzorak za provjeru otvorite tek kad zaključate pravila.

## Dva čitanja

1. **Samo naslov.** Šiframa označite o kome je riječ, što se dogodilo i što naslov obećava otkriti. Prije otvaranja članka upišite oznake `curiosity` i `emphasis`. Sačuvajte taj prvi odgovor.
2. **Cijeli članak.** Pročitajte tekst do kraja. Utvrdite što se dogodilo, tko što tvrdi, s koliko sigurnosti i što bi čitatelj mogao poduzeti. Označite preostalih sedam obilježja. Provjerite citate, ograde, datume i naknadne ispravke ako su sačuvani u tekstu.

Upišite **1** kad je uvjet ispunjen, **0** kad imate dovoljno podataka da utvrdite da nije ispunjen i **U** kad se ne može pouzdano odlučiti. Čak i kada nedostaje kraj teksta, neka se obilježja mogu utvrditi iz naslova. Oznaku U nikad ne pretvarajte u nulu. U istom naslovu može se pojaviti više obilježja. Svako bilježite zasebno.

## Devet odluka

| Šifra | Kada upisati 1 | Na što pripaziti |
|---|---|---|
| `emotion` | Izbor riječi pojačava strah, zgražanje ili čuđenje iznad onoga što proizlazi iz teksta. | Vjeran citat ili izravan opis teških posljedica sam po sebi dobiva 0. |
| `withhold` | Naslov upućuje na ključan podatak koji izostavlja, a članak ga donosi. | Za usputnu pojedinost upišite 0. Ako obećanog podatka nema ni u članku, provjerite `mismatch`. |
| `exaggerate` | Naslov uvećava razmjere, opseg, učestalost ili novost pojave opisane u tekstu. | Kod rekorda provjerite na koga i na koje razdoblje se odnose. |
| `urgency` | Naslov traži da čitatelj odmah nešto učini, a rokovi i posljedice u tekstu to ne opravdavaju. | Ako je potrebno odmah djelovati zbog kratkog roka ili opisane opasnosti, upišite 0. |
| `certainty` | Mogućnost, optužba ili prognoza iz članka u naslovu postaje utvrđena činjenica. | Pitanja i tvrdnje pripisane izvoru ocijenite prema tome zadržavaju li stupanj sigurnosti iz teksta. |
| `mismatch` | Cjelovit tekst proturječi glavnoj tvrdnji u naslovu ili ne donosi ono što naslov obećava. | Za obično sažimanje upišite 0. Ako je dio zapisa izgubljen i zato nedostaje kontekst, upišite U. |
| `conflict` | Razlika u mišljenju u naslovu prerasta u osobni napad, obračun ili raskid bez uporišta u tekstu. | Ako tekst izravno opisuje sukob, njegovo spominjanje samo po sebi dobiva 0. |
| `curiosity` | Naslov izrijekom poziva čitatelja da otkrije odgovor, identitet ili ishod koji tek treba doznati. | Ako već naslov odgovara na svoje pitanje, upišite 0. Sam upitnik nije dovoljan. |
| `emphasis` | Riječ je istaknuta velikim slovima, interpunkcijski se znak ponavlja radi učinka ili se čitatelju izravno zapovijeda. | Izuzmite pokrate, uobičajen pravopis, tehničke oznake i redovitu interpunkciju. |

## Može li čitatelj postupiti prema naslovu?

Za svaki važan podatak ispunite po jedan redak u datoteci `facts.csv`. Upišite `1` ako je podatak dovoljno određen, `0` ako nedostaje ili je preopćenit, `U` ako se ne može odlučiti i `X` ako nije primjenjiv. Tekst i naslov ocijenite odvojeno. Pri povlačenju proizvoda razlikujte naziv proizvoda i oznaku serije. Pri vremenskom upozorenju odvojite područje i razdoblje na koje se upozorenje odnosi. Kod naknada zasebno označite iznos, tko ima pravo na naknadu i rok. Popis podataka za svaku temu utvrdite prije provjere.

Podatak računajte kao izostavljen ako članak dobije 1, a naslov 0. Broj takvih izostanaka podijelite s brojem članaka u kojima je podatak prisutan i za koje se naslov može ocijeniti. Zasebno prikažite broj oznaka U i X. Kratak naslov može izostaviti podatak i kad ne poziva čitatelja da otkrije što se dogodilo.

Iz teksta najprije uklonite ponovljeni naslov i poveznice za kretanje stranicom. Oba čitatelja dobivaju jednako razgraničene rečenice, označene brojevima od 1 nadalje. Za svaki pronađeni podatak zapišite broj prve rečenice do čijeg je kraja čitatelj mogao doznati odgovor. Ako su potrebne dvije rečenice, upišite broj kasnije. Kad se mjesto odgovora ne može odrediti, ostavite polje prazno. Raspodjelu prikažite samo za pronađene odgovore i navedite njihov udio.

## Bilježenje i rješavanje neslaganja

Za svakog čitatelja i svaki uzorak pripremite zasebnu lokalnu kopiju datoteke `ratings.csv`. Svakom članku pripada devet redaka. U svaki redak upišite kratku šifru razloga, primjerice `supported` za potvrdu u tekstu, `scope` za opseg, `attribution` za izvor tvrdnje, `omitted` za izostavljen podatak, `unfulfilled` za neispunjeno obećanje, `form` za oblik, `truncated` za prekid teksta ili `ambiguous` za višeznačnost. Kad je moguće, dodajte broj rečenice. Izostavite citate, imena i mrežne adrese. Licencirane članke i sve pojedinačne zapise čuvajte izvan projekta koji se dijeli s drugima.

Slaganje izračunajte **prije usuglašavanja**. Za svako obilježje sačuvajte tablicu svih devet kombinacija te broj parova u kojima su se oba čitatelja odlučila za 0 ili 1. Za te parove prikažite udio jednakih odluka, slaganje o prisutnosti obilježja i Cohenov koeficijent kapa. Za slaganje o prisutnosti obilježja udvostručite broj zajedničkih jedinica i podijelite ga zbrojem svih jedinica obaju čitatelja. Ako je nazivnik nula, vrijednost nije određena. Provjerite potječe li visoko ukupno slaganje pretežno od velikog broja nula.

Treći čitatelj bez uvida u prve dvije ocjene i računalne oznake pregledava sva neslaganja i sve slučajeve s oznakom U. Prihvatite većinsku odluku o prisutnosti ili odsutnosti obilježja samo uz zabilježeno obrazloženje. Ostalo zadržava oznaku U. Sačuvajte obje izvorne ocjene, treće čitanje i zasebnu datoteku konačnih odluka. Svaki naknadni prigovor na usuglašenu odluku upišite s datumom. Prema konačnim oznakama iz uzorka za provjeru ne mijenjajte pravila.

## Kada je provjera uspjela?

Za svako pravilo odredite što bi trebalo predvidjeti. Možete provjeriti predviđa li emocionalno obojena riječ pojačavanje emocija ako jasno navedete razliku između tih dvaju obilježja. U sažetak uspješnosti uključite samo ono što je provjereno.

- Glavnu provjeru provedite na izdvojenom uzorku. Za svako pravilo objavite broj točnih i pogrešnih odluka. Prikažite koliko je ocjena čitatelja ostalo neriješeno i koliko je puta pravilo ostalo bez odgovora za svaku konačnu ocjenu.
- Preciznost je udio potvrđenih među pozitivnim računalnim oznakama. Osjetljivost je udio otkrivenih među potvrđenim slučajevima. Specifičnost je udio točno prepoznatih među slučajevima u kojima obilježje izostaje. Kad pravilo ne da odgovor, smanjuje se osjetljivost ili specifičnost. Pokrivenost je udio slučajeva s konačnom ocjenom čitatelja za koje je pravilo dalo 0 ili 1.
- Za **95-postotne intervale** ponovite uzorkovanje s vraćanjem **2 000 puta**. Svaki put birajte cijele skupine članaka o istoj vijesti. Zabilježite početnu vrijednost generatora slučajnih brojeva. Pogreške provjerite i po temama, godinama i portalima gdje ima dovoljno građe. Provjerite utjecaj stalnog načina oblikovanja naslova ili ponavljane agencijske formulacije.
- Za privremenu primjenu oznake koja traži tumačenje predlažemo slaganje o prisutnosti obilježja od najmanje **0,80**, udio riješenih slučajeva i pokrivenost pravilom od najmanje **90%** svaki te donju granicu intervala za preciznost i osjetljivost od najmanje **0,80**. Ako interval nedostaje ili su rezultati slabi u nekoj skupini, za nju se suzdržite od zaključka. Ovi se pragovi mogu izmijeniti prije provjere.
- Ako neki od uvjeta nije ispunjen, prikažite vidljivo obilježje, tablicu pogrešaka i neizvjesnost. Za izmijenjeno pravilo trebate novu neovisnu provjeru. Uspjeh vrijedi za uzorak na kojem je pravilo provjereno.

## Ponovljiva provjera

Iz mape projekta u R-u pokrenite sljedeće naredbe. Putanje u primjeru vode do lokalnih radnih datoteka. Popis uzorka obuhvaća oba dijela. Ostale datoteke sadržavaju samo članke za provjeru. Za svako obilježje koje računalni postupak pokušava prepoznati u datoteku prema predlošku `predictions.csv` unesite predviđanje za svaki članak iz uzorka za provjeru.

```r
source("research/annotation/validation.R")
m <- load_local("manifest.csv")
g <- agreement(m, load_local("a.csv"), load_local("b.csv"))
v <- validate(m, load_local("adjudicated.csv"), load_local("rules.csv"))
```

Za pripremu trećeg čitanja pozovite `resolve_votes(m, a, b)` s dvjema učitanim tablicama ocjena. Dobit ćete samo šifre spornih članaka i obilježja. Dodajte popunjenu treću tablicu kao četvrti argument kako biste dobili prijedlog konačnih odluka. Prije prihvaćanja pregledajte obrazloženja.

Program računa uspješnost bez ponderiranja. Ne prikazuje interval koji se svodi na jednu vrijednost ili ima manje od **95%** upotrebljivih ponavljanja. Prije zbrajanja uklonite ponovljene sažetke. Devet polja tablice slaganja ima isti sažetak. Brojevi točnih i pogrešnih odluka za pojedino obilježje ponavljaju se uz svaku mjeru uspješnosti. Za procjenu udjela u arhivi iz uzorka po skupinama dokumentirajte vjerojatnosti odabira i primijenite odgovarajuće pondere. Bez njih se ograničite na uzorak. Ponovljeno uzorkovanje ne može nadoknaditi praznine u arhivi.
