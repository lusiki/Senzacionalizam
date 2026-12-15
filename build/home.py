"""Build the bilingual static home pages and the GitHub banner from public inputs."""
import csv
import os
from html import escape
from pathlib import Path
from playwright.sync_api import sync_playwright

OUT = Path(__file__).resolve().parents[1] / 'docs'
GH = 'https://github.com/lusiki/Senzacionalizam'
SITE = 'https://lusiki.github.io/Senzacionalizam/'
FILES = [
    ('reports', 'Istraživački izvještaj', 'Research report'),
    ('executive', 'Sažetak na jednoj stranici', 'One-page summary'),
    ('public-interest', 'Vijesti od javnog interesa', 'Public-interest news'),
    ('benchmark', 'Usporedba skupina portala', 'Comparing groups of publishers'),
    ('policy', 'Preporuke za uredništva', 'Newsroom recommendations'),
    ('methods', 'Metode i provjere', 'Methods and checks'),
    ('literature', 'Pregled istraživanja', 'Literature review'),
    ('annotation', 'Upute za neovisno čitanje', 'Independent annotation guide'),
    ('experiment', 'Nacrt čitateljskog pokusa', 'Reader experiment protocol'),
]
FIGS = [
    ('Kretanje po mjesecima','Monthly trend'),
    ('Obilježja naslova','Headline features'),
    ('Razlike u naslovima','Headline differences'),
    ('Prag sličnosti','Similarity threshold'),
    ('Razlike među temama','Topics'),
    ('Mjesto podatka u tekstu','Position in the article'),
    ('Skupine portala','Publisher groups'),
    ('Dijeljenja na Facebooku','Facebook shares'),
    ('Članci s parom i bez njega','Articles with and without a match'),
]

def read(name):
    with (OUT/name).open(encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f))

def build(lang):
    en = lang == 'en'
    def t(hr,eng): return eng if en else hr
    title = t("Ista vijest, drugi naslov", "Same story, different headline")
    name = t("Senzacionalizam", "Sensationalism")
    sub = t("Kako se mijenjaju naslovi kad portali objave gotovo isti tekst?", "How do headlines change when different publishers run nearly identical stories?")
    date = t("1. siječnja 2022. – 29. studenoga 2026.", "1 January 2022 – 29 November 2026")
    nav = t("Nalazi","Findings"),t("Izvještaji","Reports"),t("Grafikoni","Figures")
    home = t("index.html","en.html")
    rows = ""
    for i,(file,hr,eng) in enumerate(FILES,1):
        label = t(hr,eng)
        head = (OUT.parent/'research'/file/f'{lang}.md').read_text(encoding="utf-8").splitlines()[0][2:]
        rows += f"""<li><span class="num">{i:02}</span><div><h3><a href="{lang}/{file}.html">{label}</a></h3>
        <p>{escape(head)}</p></div><div class="formats">
        <a href="{lang}/{file}.html" aria-label="{label} · HTML">HTML <span>↗</span></a>
        <a href="{lang}/{file}.pdf" aria-label="{label} · PDF">PDF <span>↓</span></a></div></li>"""
    choices = charts = ""
    captions = read("figures/captions.csv")
    assert len(captions) == len(FIGS)
    for i,(c,f) in enumerate(zip(captions, FIGS)):
        key = c["fig"]
        label = t(*f)
        current = key=="F05.1"
        choices += f'<option value="{key}" {"selected" if current else ""}>{key} · {label}</option>'
        charts += f"""<figure id="fig-{key}" {'' if current else 'hidden'}>
        <a href="figures/{key}-{lang}.svg"><img alt="{label} · {key}" src="figures/{key}-{lang}.png" loading="lazy"></a>
        <figcaption><span class="tag">[M] {key}</span> {escape(c[lang])}</figcaption>
        <div class="links"><a href="tables/{key}.csv">{t('Podaci','Data')} · CSV ↓</a>
        <a href="figures/{key}-{lang}.svg">{t('Puna veličina','Full size')} · SVG ↗</a>
        <span>{c['version']}</span></div></figure>"""
    return f"""<!doctype html>
<html lang="{lang}"><head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · {name}</title><meta name="description" content="{sub}">
<meta property="og:title" content="{title}"><meta property="og:description" content="{sub}">
<meta property="og:image" content="{SITE}assets/cover.png"><meta name="theme-color" content="#191c1b">
<link rel="alternate" hreflang="hr" href="{SITE}"><link rel="alternate" hreflang="en" href="{SITE}en.html">
<link rel="icon" href="assets/mark.svg" type="image/svg+xml">
<link rel="stylesheet" href="assets/home.css"><script defer src="assets/home.js"></script>
</head><body>
<a class="skip" href="#main">{t("Na sadržaj","Skip to content")}</a>
<header><div class="wrap"><nav><a class="brand" href="{home}"><img width="30" height="30" alt="" src="assets/mark.svg">{name}</a>
<div class="jump"><a href="#findings">{nav[0]}</a><a href="#reports">{nav[1]}</a><a href="#figures">{nav[2]}</a><a href="#paper">{t('Rad','Paper')}</a></div>
<div class="languages" aria-label="{t("Jezik","Language")}">
<a lang="hr" href="index.html" {t('aria-current="page"','')}>HR</a>
<a lang="en" href="en.html" {t('','aria-current="page"')}>EN</a></div></nav>
<div class="hero"><div><div class="kicker">{t("Hrvatski digitalni mediji","Croatian digital media")} &nbsp; / &nbsp; 2022–2026</div>
<h1>{title.split(", ")[0]},<br><em>{title.split(", ")[1]}</em></h1>
<p>{sub}</p>
<div class="actions"><a class="primary" href="{lang}/reports.html">{t("Čitaj izvještaj","Read report")} <small>HTML</small> <b>↗</b></a>
<a class="secondary" href="{lang}/reports.pdf">{t("Preuzmi PDF","Get the PDF")} <b>↓</b></a></div></div>
<img class="papers" src="assets/papers.svg" alt=""></div></div></header>
<main id="main"><section class="wrap" id="findings">
<div class="kicker">01 &nbsp; / &nbsp; {nav[0]}</div>
<h2>{t("Gdje su takvi naslovi postali češći?","Where did these headlines become more common?")}</h2>
<p class="intro"><span class="tag">[M]</span> {t("U 7.727.248 članaka sa 120 portala i skupina domena tražili smo izraze poput <i>evo</i> i <i>pogledajte</i>. Od 2022. do dostupnog dijela 2026. udio naslova s barem jednim takvim izrazom porastao je s 5,37&nbsp;% na 7,48&nbsp;%. Razdvojili smo članke prema tome jesmo li u razmaku do dva kalendarska dana na drugom portalu našli tekst sličan barem 90&nbsp;%.","We looked for expressions such as <i>evo</i> and <i>pogledajte</i> in the headlines of 7,727,248 articles from 120 outlet groups. The share of headlines with at least one such expression rose from 5.37% in 2022 to 7.48% in partial 2026. We checked whether each article had a match at another outlet within two calendar days, using a minimum full-text similarity of 90%.")}</p>
<div class="stats">
<div><p>{t("Bez bliskog para","Without a close match")}</p><strong>{t("5,68 → 7,94 %","5.68 → 7.94%")}</strong></div>
<div><p>{t("S bliskim parom","With a close match")}</p><strong>{t("3,78 → 4,01 %","3.78 → 4.01%")}</strong></div></div>
<p class="intro"><span class="tag">[M]</span> {t("Porast udjela u prvoj skupini objašnjava 1,94 od ukupno 2,11 postotnih bodova. Drugo je pitanje koliko se razlikuju naslovi uz vrlo sličan tekst. U 83,77&nbsp;% od 296.200 skupova razlikovale su se riječi. U 8,02&nbsp;% skupova samo su neki naslovi sadržavali izraz koji upućuje na nastavak.","The rate increase among articles without a close match accounts for 1.94 of the overall 2.11 percentage points. A separate comparison asks how headlines vary on closely matching text. Across 296,200 groups, 83.77% differed in wording and 8.02% contained headlines both with and without a forward-reference cue.")}</p>
<p class="intro caution"><span class="tag">[I]</span> {t("I prerađena vijest može ostati bez para. Sam izraz ne otkriva koliko je naslova senzacionalističko.","Rewritten stories can miss the threshold. These expressions alone cannot establish how many headlines are sensationalist.")}</p>
<div class="links"><a href="#figures">{t("Usporedite godine","Compare years")} ↓</a><a href="tables/breakdown-change.csv">{t("Raščlamba porasta","Components of the rise")} · CSV ↓</a><a href="{lang}/methods.html">{t("Kako smo povezali članke","How we matched articles")} ↗</a></div>
<p class="period">{date} &nbsp; · &nbsp; {t("Podaci za 2026. obuhvaćaju dio godine.","2026 is a partial year.")}</p></section>
<div class="band"><section class="wrap" id="reports"><div class="kicker">02 &nbsp; / &nbsp; {nav[1]}</div>
<h2>{t("Izvještaji i prilozi","Reports and supporting materials")}</h2>
<p class="intro">{t("Za brz pregled otvorite sažetak. U posljednja dva priloga opisujemo kako bi se tvrdnje mogle provjeriti neovisnim čitanjem i pokusom. Taj dio istraživanja tek slijedi.","Start with the summary for a quick read. The last two documents describe proposed human review and a reader experiment. Neither has been carried out.")}</p>
<ol>{rows}</ol></section></div>
<section class="wrap" id="figures"><div class="kicker">03 &nbsp; / &nbsp; {nav[2]}</div>
<div class="explore"><div><h2>{t("Pogled u podatke","Explore the data")}</h2>
<label for="choose">{t("Odaberite grafikon","Choose a figure")}</label>
<select id="choose">{choices}</select>
<p>{t("Uz svaki grafikon možete preuzeti tablicu iz koje je nastao. U vremenskim nizovima označene su i promjene u prikupljanju podataka.","Every chart includes a link to its source table. The time series also mark changes in data collection.")}</p>
<div class="links"><a href="{GH}/tree/main/docs/tables">{t("Sve tablice","All tables")} ↗</a>
<a href="validation/diary.csv">{t("Dnevnik prikupljanja","Collection diary")} ↓</a></div></div>
<div aria-live="polite">{charts}</div></div></section>
<div class="band"><section class="wrap" id="paper">
<div class="kicker">04 &nbsp; / &nbsp; {t("Radna verzija članka","Working paper")} &nbsp; · &nbsp; v2</div>
<h2 lang="en">Before and After the Click</h2>
<p class="intro">{t("Kad u naslovu piše <i>evo koliko</i>, gdje se prvi put spominje iznos? Usporedili smo naslove i početke članaka o mirovinama, radu te porezima i naknadama.","When a headline promises <i>here’s how much</i>, where does the first amount appear? We compare headlines and openings in Croatian coverage of pensions, work, taxes and benefits.")}</p>
<p class="period">Luka Sikic, Petra Palić, Ozren Kronja &nbsp; · &nbsp; {t("15. prosinca 2026.","15 December 2026")}</p>
<div class="links"><a href="papers/before-and-after-the-click/working-paper.pdf">{t("Rad na engleskom","Read the paper")} · PDF ↗</a>
<a href="{GH}/tree/main/papers/before-and-after-the-click">{t("Podaci i upute","Data and instructions")} ↗</a>
<a href="papers/before-and-after-the-click/replication.zip">{t("Ponovite izračun","Replication package")} · ZIP ↓</a>
<a href="papers/before-and-after-the-click/latex-source.zip">LaTeX · ZIP ↓</a></div>
</section></div>
</main><footer><div class="wrap"><div class="kicker">{name} &nbsp; / &nbsp; HR-7bae13c276</div>
<p>{t("Neovisno istraživanje hrvatskih digitalnih medija. [M] označava mjerenje, a [I] tumačenje. Javno izdanje sadržava zbirne podatke. Za izvornu obradu potreban je zaseban pristup arhivi.","An independent study of Croatian digital media. [M] marks measurements and [I] interpretation. This edition shares aggregate data. Repeating the original extraction requires separate archive access.")}</p>
<div class="links"><a href="{GH}">GitHub ↗</a><a href="{GH}/blob/main/REPRODUCE.md">{t("Provjera u R-u","Reproduce in R")} ↗</a>
<a href="{GH}/blob/main/research/references/bibliography.csv">{t("Izvori","References")} ↗</a>
<a href="#main">{t("Na početak","Back to top")} ↑</a></div></div></footer>
</body></html>"""

def banner():
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel=os.getenv("READER_BROWSER","chrome"),headless=True)
        page = browser.new_page(viewport={"width":1500,"height":450})
        page.goto((OUT/'index.html').as_uri())
        page.evaluate("""() => {
          document.body.innerHTML='<header class="banner"><div><div class="brand"><img width="34" height="34" alt="" src="assets/mark.svg">Senzacionalizam &nbsp; / &nbsp; 2022–2026</div><h1>Ista vijest,<br><em>drugi naslov</em></h1><p>Same story, different headline</p></div><img class="papers" src="assets/papers.svg" alt=""></header>';
        }""")
        page.evaluate("document.fonts.ready")
        page.evaluate("Promise.all(Array.from(document.images, i=>i.decode()))")
        page.screenshot(path=str(OUT/'assets/cover.png'))
        browser.close()

if __name__=='__main__':
    for lang, name in [('hr','index'),('en','en')]:
        (OUT/f'{name}.html').write_text(build(lang),encoding='utf-8',newline='\n')
    banner()
