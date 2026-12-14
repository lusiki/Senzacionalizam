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
        current = i==2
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
<div class="jump"><a href="#findings">{nav[0]}</a><a href="#reports">{nav[1]}</a><a href="#figures">{nav[2]}</a></div>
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
<h2>{t("Što se mijenja u naslovu?","What changes in the headline?")}</h2>
<p class="intro"><span class="tag">[M]</span> {t("Pregledali smo 7.727.248 članaka sa 120 portala i skupina domena. Članke s različitih portala povezali smo ako su objavljeni u razmaku do dva kalendarska dana i ako je sličnost tekstova bila barem 90&nbsp;%. Tako smo dobili 296.200 skupova.","We examined 7,727,248 articles from 120 outlet groups. We linked articles from different outlets published within two calendar days of each other when their full texts were at least 90% similar. Those links formed 296,200 groups.")}</p>
<div class="stats">
<div><strong>{t("83,77 %","83.77%")}</strong><p>{t("U 248.112 skupova naslovi su se razlikovali po riječima.","In 248,112 groups, headlines differed in wording.")}</p></div>
<div><strong>{t("8,02 %","8.02%")}</strong><p>{t("U 23.752 skupa neki su naslovi sadržavali izraz poput »evo« ili »pogledajte«, a drugi nisu.","In 23,752 groups, some headlines used a forward reference such as <i>evo</i> or <i>pogledajte</i> and others did not.")}</p></div></div>
<p class="intro"><span class="tag">[I]</span> {t("Promjena riječi mnogo je češća od promjene u upućivanju na nastavak. Iz tih udjela ne možemo zaključiti koliko je naslova senzacionalističko ni zašto je uredništvo odabralo određene riječi.","Wording varied far more often than the use of forward references. Neither percentage tells us how many headlines were sensationalist or why editors chose particular words.")}</p>
<div class="links"><a href="tables/similarity.csv">{t("Usporedba pragova","Compare thresholds")} · CSV ↓</a><a href="{lang}/methods.html">{t("Kako smo povezali članke","How we matched articles")} ↗</a></div>
<p class="period">{date} &nbsp; · &nbsp; {t("Podaci za 2026. obuhvaćaju dio godine.","2026 is a partial year.")}</p></section>
<div class="band"><section class="wrap" id="reports"><div class="kicker">02 &nbsp; / &nbsp; {nav[1]}</div>
<h2>{t("Izvještaji i prilozi","Reports and supporting materials")}</h2>
<p class="intro">{t("Za brz pregled otvorite sažetak. U posljednja dva priloga opisujemo kako bi se tvrdnje mogle provjeriti neovisnim čitanjem i pokusom. Taj dio istraživanja tek slijedi.","Start with the summary for a quick read. The last two documents describe proposed human review and a reader experiment. Neither has been carried out.")}</p>
<ol>{rows}</ol></section></div>
<section class="wrap" id="figures"><div class="kicker">03 &nbsp; / &nbsp; {nav[2]}</div>
<div class="explore"><div><h2>{t("Pogled u podatke","Explore the data")}</h2>
<label for="choose">{t("Odaberite grafikon","Choose a figure")}</label>
<select id="choose">{choices}</select>
<p>{t("Uz svaki grafikon možete preuzeti tablicu iz koje je nastao. U mjesečnom nizu označene su i promjene u prikupljanju podataka.","Every chart includes a link to its source table. The monthly series also marks changes in data collection.")}</p>
<div class="links"><a href="{GH}/tree/main/docs/tables">{t("Sve tablice","All tables")} ↗</a>
<a href="validation/diary.csv">{t("Dnevnik prikupljanja","Collection diary")} ↓</a></div></div>
<div aria-live="polite">{charts}</div></div></section>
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
