"""Assemble the offline reading editions. Run python build/render.py [reports executive ...]."""
from pathlib import Path
import argparse
import base64
import html
import os
import re
import shutil
import subprocess
from urllib.parse import unquote, urlsplit

from bs4 import BeautifulSoup
import fitz
from playwright.sync_api import sync_playwright

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
RESEARCH = ROOT / "research"
OUT = ROOT / "docs"
PUBLIC = "https://lusiki.github.io/Senzacionalizam/"
PANDOC = os.environ.get("PANDOC") or shutil.which("pandoc") or "C:/Program Files/Quarto/bin/tools/pandoc.exe"
SECTIONS = {
    "reports": ("Istraživački izvještaj", "Research report"),
    "executive": ("Sažetak nalaza", "Executive summary"),
    "public-interest": ("Javni interes", "Public interest"),
    "benchmark": ("Usporedba portala", "Publisher comparisons"),
    "policy": ("Preporuke za redakcije", "Editorial recommendations"),
    "methods": ("Metode i provjere", "Methods and checks"),
    "literature": ("Pregled istraživanja", "Literature review"),
    "annotation": ("Upute za označavanje", "Annotation guide"),
    "experiment": ("Nacrt pokusa", "Experiment protocol"),
}
SERIES = ("SENZACIONALIZAM U NASLOVIMA", "SENSATIONALISM IN HEADLINES")
LABELS = {"M": ("Izmjereno", "Measured"), "I": ("Tumačenje", "Interpretation"), "V": ("Izmišljeno", "Invented")}


def local(dest, source):
    original = (source.parent / unquote(urlsplit(dest).path)).resolve()
    rel = original.relative_to(OUT if original.is_relative_to(OUT) else RESEARCH)
    if rel.suffix == ".md" and rel.parent.name in SECTIONS and rel.stem in ("hr", "en"):
        if not (RESEARCH / rel).is_file():
            raise ValueError(f"Unknown report {rel}")
        return OUT / rel.stem / (rel.parent.name + ".html")
    path = (OUT / rel).resolve()
    if not path.is_relative_to(OUT) or not path.is_file():
        raise ValueError(f"Missing local resource in {source.name}: {dest}")
    return path


def rewrite(dest, source, out):
    url = urlsplit(dest)
    if url.scheme in ("https", "http", "mailto") or not url.path:
        return dest
    if url.scheme or url.netloc:
        raise ValueError(f"Absolute path in {source.name}")
    original = local(dest, source)
    return Path(os.path.relpath(original, out.parent)).as_posix() + ("#" + url.fragment if url.fragment else "")


def fonts():
    families = (("Manrope", "Manrope"), ("Source Sans 3", "SourceSans3"))
    rules = []
    for family, basename in families:
        path = OUT / "assets" / f"{basename}.woff2"
        if path.is_file():
            data = base64.b64encode(path.read_bytes()).decode("ascii")
            rules.append(f"@font-face{{font-family:'{family}';src:url(data:font/woff2;base64,{data}) format('woff2');font-style:normal;font-weight:400 800;font-display:swap}}")
    return "\n".join(rules)


# Two front pages carry the same body lines and different heading blocks.
EMBLEM = """<svg class="emblem" viewBox="0 0 310 228" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
<defs><g id="columns" stroke-linecap="square" stroke-width="2.6">
<path d="M0 0h44m-44 10h44m-44 10h44m-44 10h30M0 48h44m-44 10h44m-44 10h44m-44 10h36"/>
<path d="M62 0h44m-44 10h44m-44 10h44m-44 10h44m-44 10h44m-44 10h44m-44 10h23"/></g></defs>
<g transform="translate(2 3)">
<rect x="1" y="1" width="144" height="194" stroke="#96a29c" stroke-width="2"/>
<path d="M18 20h42" stroke="#96a29c" stroke-width="3"/>
<path d="M18 44h109M18 62h84" stroke="white" stroke-width="12"/>
<use href="#columns" x="20" y="94" stroke="#96a29c"/></g>
<g transform="translate(163 30)">
<rect x="1" y="1" width="144" height="194" fill="#63f485"/>
<path d="M18 20h42" stroke="#006344" stroke-width="3"/>
<path d="M18 44h69M18 62h109" stroke="#191c1b" stroke-width="12"/>
<use href="#columns" x="20" y="94" stroke="#006344"/></g>
</svg>"""


def make_html(source, out, section, lang):
    pos = int(lang == "en")
    def t(hr, en):
        return en if pos else hr
    article = subprocess.run([PANDOC, "-f", "gfm+footnotes", "-t", "html5", "--wrap=none",
                              "--syntax-highlighting=none"], input=source.read_bytes(),
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if article.returncode:
        raise RuntimeError(article.stderr.decode("utf-8", "replace"))
    soup = BeautifulSoup(article.stdout.decode("utf-8"), "html.parser")
    h1 = soup.find("h1")
    if len(soup.find_all("h1")) != 1:
        raise ValueError(f"Expected one title in {source}")
    title = html.escape(h1.get_text(" ", strip=True))
    h1.extract()
    if section == "reports" and ", " in title:
        start, rest = title.split(", ",1)
        h1 = f"<h1>{start}, <span>{rest}</span></h1>"
    dek = ""
    meta = soup.find("p")
    if meta and meta.find("em") and meta.get_text(strip=True)==meta.em.get_text(strip=True):
        meta["class"] = "dek"
        dek = str(meta.extract())
    for a in soup.find_all("a", href=True):
        a["href"] = rewrite(a["href"], source, out)
    for img in soup.find_all("img"):
        fig = local(img["src"], source)
        if not fig.is_relative_to(OUT / "figures") or not fig.is_file():
            raise ValueError(f"Missing figure {img['src']}")
        mime = {".png": "png", ".svg": "svg+xml", ".jpg": "jpeg"}[fig.suffix.lower()]
        img["src"] = "data:image/" + mime + ";base64," + base64.b64encode(fig.read_bytes()).decode("ascii")
        if not img.get("alt"):
            img["alt"] = t("Slika ", "Figure ") + fig.stem
        fig_id = re.sub(r"-(?:hr|en)$", "", fig.stem)
        if re.fullmatch(r"F\d+\.\d+", fig_id):
            table = OUT / "tables" / f"{fig_id}.csv"
            if not table.is_file():
                raise ValueError(f"No plotting table found for {fig_id}")
            tools = soup.new_tag("span", attrs={"class":"tools"})
            for path, label in ((fig, t("Puna veličina", "Full size")),
                                (table, t("Podaci za sliku", "Figure data") + " · CSV")):
                button = soup.new_tag("a", href=Path(os.path.relpath(path, out.parent)).as_posix())
                button["aria-label"] = f"{fig_id} · {label}"
                button.string = label
                if path == table:
                    button["download"] = ""
                tools.append(button)
            img.insert_after(tools)
    for table in soup.find_all("table"):
        wrap = soup.new_tag("div")
        wrap["class"] = "scroll"
        table.wrap(wrap)
        for th in table.find_all("th"):
            th["scope"] = "col"
    toc = []
    for i, sub in enumerate(soup.find_all("h2"), 1):
        sub["id"] = sub.get("id") or f"s{i}"
        toc.append(f'<li><a href="#{html.escape(sub["id"])}">{html.escape(sub.get_text(" ", strip=True))}</a></li>')
    toc = "<ol>" + "".join(toc) + "</ol>"
    toc_label = t("Sadržaj", "Contents")
    body = re.sub(r"(?<=\d) %", "\u00a0%", str(soup))
    legend = []
    for tag, labels in LABELS.items():
        mark = f"[{tag}]"
        if mark in body:
            token = f'<span class="tag {tag}" title="{labels[pos]}">{mark}</span>'
            body = body.replace(mark, token)
            legend.append(f"<span>{token} {labels[pos]}</span>")
    key = f'<div class="legend">{"".join(legend)}</div>' if legend else ""
    section_name = SECTIONS[section][pos]
    theme = (HERE / "reader.css").read_text("utf-8").replace("@LANG@", lang.upper())
    theme = fonts() + theme.replace("@SECTION@", section_name).replace("@SERIES@", SERIES[pos])
    other = t("en", "hr")
    switch = f'<a href="../{other}/{out.name}" lang="{other}" hreflang="{other}">{t("English", "Hrvatski")}</a>'
    app = t("Istraživanje", "Study index")
    return f"""<!doctype html>
<html lang="{lang}">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · {section_name}</title>
<style>{theme}</style></head>
<body id="top" class="{'flagship' if section=='reports' else 'companion'}">
<a class="skip" href="#paper">{t('Prijeđi na tekst', 'Skip to article')}</a>
<header class="screenbar"><div class="barbody">
<a class="home" href="../index.html?lang={lang}">{app}</a>
{switch}<a class="download" href="{section}.pdf" download>PDF ↓</a></div></header>
<main>
<div class="opening">
<div class="coverline"><span>{SERIES[pos]}</span><span>{lang.upper()}</span></div>
<div class="grid"><div><div class="kicker">{section_name}</div>{h1}{dek}</div>{EMBLEM}</div>
<div class="coverend"><span>{t("Digitalni mediji u Hrvatskoj","Digital media in Croatia")}</span><span>{t("Hrvatsko izdanje","English edition")}</span></div>
</div>
<div class="layout"><article id="paper">{key}
<details class="mobtoc"><summary>{toc_label}</summary>{toc}</details>
{body}
</article><aside><nav aria-label="{toc_label}"><h2>{toc_label}</h2>{toc}</nav></aside></div></main>
<footer class="end"><a href="../index.html?lang={lang}">← {app}</a><a href="#top">{t("Na početak","Back to top")} ↑</a></footer>
<script>
const heads=[...document.querySelectorAll('article h2')], refs=[...document.querySelectorAll('aside a')];
function mark() {{
  const i=Math.max(0,heads.filter(el=>el.getBoundingClientRect().top<140).length-1);
  refs.forEach((a,j)=>j===i?a.setAttribute('aria-current','location'):a.removeAttribute('aria-current'));
}}
addEventListener('scroll',mark,{{passive:true}});mark();
</script></body></html>"""


def print_reader(page, document, out):
    page.set_content(document, wait_until="load")
    page.evaluate("document.fonts.ready")
    if page.evaluate("Array.from(document.fonts).some(font=>font.status==='error')"):
        raise ValueError("An embedded font failed to load")
    if page.evaluate("Array.from(document.images).some(img=>!img.complete || !img.naturalWidth)"):
        raise ValueError("Unreadable image")
    for width in (360, 960, 1290):
        page.set_viewport_size({"width":width, "height":880})
        if page.evaluate("document.documentElement.scrollWidth>innerWidth+1"):
            raise ValueError(f"Overflow at {width}px")
    page.emulate_media(media="print")
    page.evaluate("document.fonts.ready")
    live = PUBLIC + out.relative_to(OUT).with_suffix(".html").as_posix()
    targets = page.evaluate("""base => {
        const refs=[];
        for(const a of document.querySelectorAll('a[href]')) {
          if(!a.getClientRects().length) continue;
          const dest = a.getAttribute('href');
          if(!/^(https?:|mailto:|#)/.test(dest)) {
            const link = new URL(dest, base).href;
            a.href = link;
            refs.push(link);
          }
        }
        for(const t of document.querySelectorAll('table'))
          if(t.getBoundingClientRect().height<480) t.style.breakInside='avoid';
        return refs;
    }""", live)
    if any(not dest.startswith(PUBLIC) for dest in targets):
        raise ValueError(f"Outside the public site in {out.name}")
    # Prefer the largest font with a useful last page. Shorten spacing before reducing type.
    options = ["/* default */", "p{margin:.44em 0 .58em} h2{margin-top:1em}",
               "body{font-size:10.95pt;line-height:1.355} p{margin:.44em 0 .6em} h2{margin-top:1em}"]
    choices = []
    for num, style in enumerate(options):
        change = page.add_style_tag(content=style)
        page.evaluate("document.fonts.ready")
        raw = page.pdf(print_background=True, prefer_css_page_size=True, tagged=True, outline=True)
        change.evaluate("el=>el.remove()")
        with fitz.open(stream=raw,filetype="pdf") as doc:
            margins = [p.rect.height - 40 for p in doc]
            blocks = [b[3] for b in doc[-1].get_text("blocks") if 47 < b[1] < margins[-1]]
            end = max(blocks or [0])
            choices.append((len(doc),num,raw))
            if len(doc) == 1 or end > 233:
                break
    _,num,raw = min(choices)
    with fitz.open(stream=raw, filetype="pdf") as doc:
        uris = {link.get("uri", "") for p in doc for link in p.get_links()}
        missing = set(targets) - uris
        if missing:
            raise ValueError(f"PDF lacks expected links in {out.name}: {sorted(missing)}")
        if any(re.search(r"file:/|[A-Za-z]:[\\/]Users[\\/]", dest, re.I) for dest in uris):
            raise ValueError("Local path in a PDF address")
        for i,p in enumerate(doc):
            words = [w for w in p.get_text("words") if 47 < w[1] < p.rect.height-40]
            if not words and not p.get_images():
                raise ValueError(f"Empty page {i+1} in {out}")
            if any(w[0]<36 or w[2]>p.rect.width-36 for w in words):
                raise ValueError(f"Outside print area page {i+1} in {out}")
            if any(link.get("file") or link.get("uri","").startswith("file:") for link in p.get_links()):
                raise ValueError("Local path in PDF")
            if "\ufffd" in p.get_text():
                raise ValueError("Encoding problem")
        if out.name == "reports.pdf" and len(doc) > 1:
            if "1   /" in doc[0].get_text():
                raise ValueError("Cover page carries a running footer")
        print(f"{out.parent.name}/{out.name} {len(doc)} pages, layout {num}",flush=True)
    out.write_bytes(raw)
    page.emulate_media(media="screen")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sections", nargs="*")
    parser.add_argument("--lang", choices=["hr","en"])
    args = parser.parse_args()
    with sync_playwright() as ctx:
        browser = ctx.chromium.launch(channel=os.getenv("READER_BROWSER","chrome"),headless=True)
        page = browser.new_page()
        page.route("https://**/*",lambda route:route.abort())
        for section in args.sections or SECTIONS:
            if section not in SECTIONS:
                parser.error(f"Unknown section {section}")
            for lang in ([args.lang] if args.lang else ["hr","en"]):
                source = RESEARCH / section / (lang+".md")
                if not source.exists():
                    continue
                out = OUT / lang / (section+".html")
                out.parent.mkdir(exist_ok=True,parents=True)
                document = make_html(source,out,section,lang)
                if re.search(r"file:/|[A-Za-z]:[\\/]Users[\\/]",document,re.I):
                    raise ValueError("Absolute path in HTML")
                print_reader(page,document,out.with_suffix(".pdf"))
                out.write_text(document,encoding="utf-8")
        browser.close()


if __name__ == "__main__":
    main()
