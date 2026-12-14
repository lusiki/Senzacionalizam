# Kako čitati i ponoviti izračune

*Metodološki izvještaj · HR-7bae13c276 · samostalno istraživačko izdanje · 14. prosinca 2026.*

## Što smo promatrali

[M] Glavni izvor čine 1.794 dnevne datoteke Determove arhive u obliku JSON, od 1. siječnja 2022. do 29. studenoga 2026. prema zagrebačkom vremenu. U R-u smo pomoću DuckDB-a pročitali svaku datoteku. Pronašli smo 28.377.395 mrežnih zapisa, što se slaže s popisom u arhivi. Ne znamo s kojom je vjerojatnošću pojedina objava hrvatskih medija ušla u zbirku.

[M] U izvornom je popisu sedam dana iz 2022. označeno zbog poteškoća pri provjeri. Datoteke su bile čitljive. Kad izostavimo te dane, udio naslova koji upućuju na nastavak u 2022. mijenja se s 5,37 % na 5,38 %. Uključili smo samo dnevne datoteke, bez zasebno izdvojenih zapisa sa spornim vremenom. U dopuni za 2021. iz starije spojene baze našli smo 71.409 naslova s izrazom u 1.455.906 članaka, odnosno 4,90 %. Zbog razlika u prikupljanju i obuhvatu taj podatak izostavljamo iz vremenskog niza.

| Korak | Zapisi |
|---|---:|
| Zapisi s odabranih domena, uključujući agenciju | 8.818.612 |
| Nakon provjere naslova, tekstova i stranica s popisima te izdvajanja agencije | 7.803.428 |
| Nakon odabira jednog uporabljivog zapisa po pročišćenoj adresi | 7.727.248 |

[M] Pošli smo od ranijih nastavnih popisa i popisa medijskih profila te pregledali česte domene tijekom izdvajanja. Odabrali smo 120 portala i skupina domena te izdvojeno provjerili agenciju. Uključili smo i izričito navedene poddomene. Skupina domena služi za brojanje. Ne znamo jesu li vlasnici uvijek različiti, koje je državljanstvo svakog autora ni koliko je objava ostalo izvan zbirke.

[M] Izostavili smo početne stranice i određene putanje s popisima. Iz adrese smo uklonili protokol, početni www, završnu kosu crtu te upit ili oznaku dijela stranice. Zadržali smo prvi uporabljivi zapis. U naslovu tražimo deset znakova nakon čišćenja, a u tekstu 50 riječi nakon uklanjanja prvog ponavljanja naslova na početku. Tekst smo preveli u mala slova, sačuvali slova s dijakritičkim znakovima i znamenke te ostale znakove zamijenili razmacima. Višestruke razmake sveli smo na jedan. Izmijenjen naslov ili naslov iza uvodnog umetka može ostati u tekstu. Uklanjanje upita iz adrese na nekim portalima može spojiti različite stranice.

[M] Ponovno smo izračunali kontrolni otisak svakog naslova i usporedili ga s pripadajućim retkom. Nismo pronašli nepodudarnosti. Među 5.154 zadržane adrese s više uporabljivih zapisa u istom trenutku, razvrstavanje po tekstu promijenilo bi naslov ili tijelo članka u 1.660 slučajeva, oznaku upućivanja na nastavak u tri, a broj naslova s tim obilježjem smanjilo za jedan. Ovo izdanje čuva izvorni redoslijed. Pri ponovnom izračunu od početka redoslijed određuje tekst ako nisu priložene lokalno sačuvane odluke o odabiru. Ako se kontrolni otisci razlikuju, riječ je o novom izdanju.

[Obuhvat](../../docs/tables/coverage.csv) · [Odabir](../../docs/tables/selection.csv) · [Dopuna za 2021.](../../docs/tables/legacy.csv) · [Sporni dani](../../docs/tables/without-flagged.csv) · [Istodobni zapisi](../../docs/validation/tie-order.csv)

## Obilježja i jedinica usporedbe

[M] Za svako obilježje bilježimo postoji li određena riječ, izraz ili interpunkcijski znak. Upućivanje na nastavak obuhvaća *evo*, odabrane pozive i pokazne izraze. Obilježja ne spajamo u indeks. Temu određuje prvo pravilo s uređenog popisa koje odgovara naslovu ili prvim 350 znakovima pročišćenog članka. U ostalim temama završilo je 4.064.995 članaka. U cijelom tekstu tražimo određenu vrstu podatka i bilježimo položaj prvog podudaranja brojeći riječi od jedan. Pravilo može propustiti padežni oblik, pogriješiti zbog višeznačnosti ili zabilježiti usputan podatak. Riječ koja označava rizik, hitnost ili ogradu sama ne određuje ni primjerenost ni istinitost naslova.

[M] Uspoređujemo skupove različitih nizova od pet uzastopnih riječi. Broj zajedničkih nizova dijelimo brojem nizova koji se pojavljuju u barem jednom tekstu. Najprije izdvajamo moguće parove, a potom računamo točno preklapanje. Svakoj petodnevnoj skupini pri obradi dodajemo najviše dva sljedeća dana. Par pripada ranijoj skupini. Za povezivanje je potrebna barem jedna izravna veza uz prag od 90 %. Dva krajnja članka u lancu mogu biti manje slična. Isti se izraz uspoređuje samo u izravnim parovima. Za oznaku jednakosti tražimo da pročišćeni tekstovi budu jednaki u cijelosti.

[M] Razliku bilježimo ako se u istom skupu pojave naslovi s obilježjem i bez njega. Veći skupovi daju više prilika za razliku. Zato računamo i prosjek udjela različitih parova po skupovima. Pri pragu od 90 % prosječni udio parova koji se razlikuju po upućivanju na nastavak iznosi 5,26 %. U 8,02 % skupova postoji barem jedan takav par. Skup pripada godini prvog članka. Neslaganja oko teme prikazana su zasebno. Članci mogu imati zajednički izvor ili obrazac. Ne zaključujemo o autorstvu, povredi prava na navođenje izvora ni smjeru utjecaja.

[Izrazi](../../docs/dictionaries/rules.csv) · [Redoslijed tema](../../docs/dictionaries/topics.csv) · [Tehnički opis uparivanja](../../docs/methodology/matching.md) · [Pragovi](../../docs/tables/similarity.csv)

## Ponavljanje pokusnog tjedna

[M] Za razdoblje od 6. do 12. listopada 2025. uzeli smo 12 skupina domena iz šestog predavanja, uključujući agenciju. Primijenili smo uvjete za naslov i duljinu, uklonili ponavljanja adresa i uspoređivali članke unutar cijelog tjedna. U toj se provjeri oslanjamo na popis domena bez dodatnog izdvajanja putanja s popisima. Od 18.616 zapisa zadržali smo 17.477 članaka. Uz prag od 90 % našli smo 1.082 para. U njih 989, odnosno 91,40 %, naslovi su se razlikovali po riječima.

Izvorna pravila odabira domena i obrade teksta iz ranije provjere nisu dostupna. Ovaj izračun pokazuje izvedivost postupka. Razlika u odnosu na raniju provjeru ostaje nerazjašnjena.

[M] Na 182 članka iz pokusnog tjedna, među kojima su bili i poznati parovi, ubrzana pretraga i provjera svih parova dale su istih 80 parova uz prag od 85 %. Time smo na tom podskupu provjerili pretragu. Jednakost značenja ostaje zasebno pitanje. [Provjera umjetnom inteligencijom](../../docs/validation/context-check.md) bavi se pogreškama u prepoznavanju teme i lokacije. Procjene neovisnih čitatelja tek slijede.

[Pokusni tjedan](../../docs/tables/pilot.csv) · [Provjera svih parova](../../docs/validation/recall.csv) · [Plan](../../docs/research-plan/design.md) · [Dopune](../../docs/research-plan/amendments.md)

## Odaziv i vidljivost

[M] U siječnju 2026. barem jedan pozitivan broj odaziva imalo je 65,68 % analiziranih članaka. U ožujku ih je bilo samo 70 od 147.817, odnosno 0,05 %. Provjeravamo dostupnost zapisa. Ne procjenjujemo trenutak prijeloma i odaziv uz mrežne zapise ne koristimo kao mjeru uspješnosti.

[M] Odabrali smo 25 naziva stranica na Facebooku i zadržali objave s barem deset znakova nakon čišćenja prvih 350 pohranjenih znakova. U prvoj usporedbi tražimo cijeli pročišćeni naslov od barem 35 znakova na početku objave pripadajućeg medija, uz razmak od najviše jednoga kalendarskog dana. U dodatnoj provjeri naslov može biti bilo gdje unutar tih 350 znakova. Svaka objava mora imati samo jedan mogući članak. Zadržavamo prvu povezanu objavu po članku. Rezultat je osjetljiv na to pravilo. Naslov može biti dio pretpregleda. Povezanost nismo provjerili preko mrežne adrese.

[M] Mjerimo zabilježene oznake »sviđa mi se«, komentare i dijeljenja. Za svaku mjeru izostavljamo nedostajuće i negativne vrijednosti. Unutar iste stranice, kalendarskog mjeseca i teme računamo prosjek za objave s izrazom i bez njega. Uključujemo samo skupine u kojima postoji oboje. Oba prosjeka dobivaju težinu broja objava s izrazom u skupini. U dodatnim provjerama uzimamo šestosatne dijelove dana, redom izostavljamo po jednu stranicu ili tražimo izraze na početku pohranjenog teksta bez povezivanja s člankom. Za zajedničke vijesti izračunamo prosječni rang kod izjednačenih vrijednosti, oduzmemo pola mjesta i podijelimo brojem povezanih objava na stranici u tom mjesecu. Položaje prvo uprosječimo prema prisutnosti izraza unutar iste vijesti, a zatim među vijestima.

[M] U naslovu zapisa komentara mora biti prepoznat jedan od odabranih naziva stranica. Zadržali smo samo dostupnost teksta i podatak o tome sadrži li odabrane izraze o mamcima za klikove ili prigovorima naslovu. Među komentarima mogu biti odgovori i ponovljene izjave. Broje se zapisi komentara. Broj pojedinačnih osoba ostaje nepoznat.

[Provjera portala](../../docs/tables/web-monitor.csv) · [Šire povezivanje po godinama](../../docs/tables/linked-years.csv) · [Promjena pravila](../../docs/research-plan/sensitivity.md) · [Odaziv](../../docs/tables/any-response.csv)

## Provjera i granice objave

[M] Odabrali smo 4.000 članaka prema godini i temi, uz približno jednak broj iz svake skupine. Prije razdiobe povezali smo članke uz širi prag od 85 %. Za razvoj pravila izdvojili smo 3.000 članaka iz 2.996 skupova, a za provjeru 1.000 članaka iz 998 skupova. Moguće veze na većim vremenskim razmacima i propuštena podudaranja još treba provjeriti. Datoteke za čitanje čuvaju izvorno pisanje velikih i malih slova i interpunkciju. Ostaju izvan projekta. Rjeđe su teme u uzorku zastupljenije nego u zbirci. Za procjenu udjela u zbirci trebalo bi primijeniti odgovarajuće težine.

[I] Nemamo neovisne ljudske ocjene, stope pogrešaka, rezultate čitateljskog pokusa ni internu analitiku nakladnika. [Upute za označavanje](../annotation/hr.md) i [nacrt pokusa](../experiment/hr.md) opisuju budući rad. Udjeli u ovom izdanju vrijede za zabilježena pravila i ulazne podatke, uz moguće pogreške mjerenja i prikupljanja. Provjere osjetljivosti pokazuju učinak drukčijih odluka. Ne mogu nadoknaditi nepoznate praznine u obuhvatu.

Uz [oznaku istraživanja](../../docs/validation/version.yml) objavljujemo zbirne tablice te kod za provjeru rezultata. Za ponavljanje obrade od početka potreban je zaseban pristup arhivi i popisima izvora. Izvorni tekstovi i rezultati za pojedine portale i stranice ostaju izvan javnog izdanja.
