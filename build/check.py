"""Verify the publication and optionally compare the deployed files with this checkout."""
import argparse
import csv
import hashlib
import os
import re
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.parse import urlsplit, unquote
from urllib.request import urlopen, Request

import fitz
from bs4 import BeautifulSoup
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[1]
site = root/"docs"
url = "https://lusiki.github.io/Senzacionalizam/"
gh = "https://github.com/lusiki/Senzacionalizam/"
args = argparse.ArgumentParser(description=__doc__)
args.add_argument("--live",action="store_true",help="Also check the GitHub Pages deployment")
live = args.parse_args().live
report_files = sorted(site.glob("*/*.html"))
assert len(report_files)==18
nlinks = 0

def verify(href,src):
    global nlinks
    if href.startswith(url):
        src,href = site/"index.html",href[len(url):] or "index.html"
    for prefix in [gh+"tree/main/",gh+"blob/main/"]:
        if href.startswith(prefix):
            src,href = root/"README.md",href[len(prefix):]
    u=urlsplit(href)
    if u.scheme in ("https","http","data") or not u.path:
        return
    assert not u.scheme and not u.netloc,(src,href)
    path=(src.parent/unquote(u.path)).resolve()
    assert path.is_relative_to(root) and path.exists(),(src,href)
    assert path.name in os.listdir(path.parent),(src,href)
    if src.is_relative_to(site):
        assert path.is_relative_to(site) and path.is_file()
    nlinks += 1

for md in [root/"README.md", root/"REPRODUCE.md",root/"build/README.md",*root.glob("research/*/*.md")]:
    for href in re.findall(r"\]\(([^)]+)\)",md.read_text(encoding="utf-8")):
        verify(href,md)

pdf_links = 0
for doc in report_files + [site/"index.html",site/"en.html"]:
    txt=doc.read_text(encoding="utf-8")
    page=BeautifulSoup(txt,"html.parser")
    assert len(page.select("h1"))==1
    assert "\ufffd" not in txt
    assert not re.search(r"file:/|[A-Za-z]:[\\/]Users[\\/]",txt,re.I)
    for it in page.select("a[href], link[href], img[src], script[src]"):
        h=it.get("href",it.get("src"))
        verify(h,doc)
        if h.startswith("#"):
            assert page.find(id=unquote(h[1:])),(doc,h)
    if doc.parent==site:
        continue
    imgs=page.select("img[src]")
    assert all(im["src"].startswith("data:image/") for im in imgs)
    with fitz.open(doc.with_suffix(".pdf")) as pdf:
        assert sum(len(p.get_images()) for p in pdf)==len(imgs)
        if doc.stem=="executive":
            assert len(pdf)==1
        for p in pdf:
            assert len(p.get_text().strip())>50 and "\ufffd" not in p.get_text()
            for l in p.get_links():
                assert not l.get("file")
                if "uri" in l:
                    verify(l["uri"],doc)
                    pdf_links+=1

with sync_playwright() as pw:
    chrome=pw.chromium.launch(channel=os.getenv("READER_BROWSER","chrome"),headless=True)
    b=chrome.new_page()
    errors=[]
    b.on("pageerror",lambda e: errors.append(str(e)))
    b.route("https://**/*",lambda route:route.abort())
    for lang in ["hr","en"]:
        b.goto((site/"index.html").as_uri()+"?lang="+lang)
        b.wait_for_selector("html[lang="+lang+"]")
        b.evaluate("document.fonts.ready")
        assert not b.evaluate("Array.from(document.fonts).some(f=>f.status==='error')")
        paths={a.get_attribute("href") for a in b.locator("#reports a").all()}
        assert paths=={p.relative_to(site).as_posix() for p in (site/lang).iterdir() if p.suffix in (".pdf",".html")}
        assert b.locator("#choose option").count()==8
        for w in [320,390,768,820,1280,1600]:
            b.set_viewport_size({"width":w,"height":864})
            assert b.evaluate("document.documentElement.scrollWidth <= innerWidth+1"),(lang,w)
        for i in range(8):
            b.locator("#choose").select_option(index=i)
            image=b.locator("figure:visible img")
            image.scroll_into_view_if_needed()
            image.evaluate("el=>el.decode()")
            assert image.count()==1
    assert not errors,errors
    chrome.close()
print(f"Verified both home pages, {len(report_files)} HTML/PDF pairs, {nlinks} local destinations and {pdf_links} PDF links.")

def check_host(path):
    rel=path.relative_to(site).as_posix()
    name = url + ("" if rel=="index.html" else rel)
    expected=path.read_bytes()
    for attempt in range(4):
        try:
            with urlopen(Request(name,headers={"User-Agent":"publication-link-check/1.0"}),timeout=30) as resp:
                data=resp.read()
                assert resp.status==200 and resp.geturl()==name,name
                if rel.endswith(".pdf"):
                    assert data.startswith(b"%PDF-") and "application/pdf" in resp.headers["Content-Type"],name
                if rel.endswith(".html"):
                    assert "text/html" in resp.headers["Content-Type"],name
                if path.suffix not in (".png",".pdf",".woff2",".csv") and path.name!="design.md":
                    data, expected = [s.replace(b"\r\n",b"\n") for s in (data,expected)]
                assert data==expected,name
            return
        except Exception as e:
            if attempt==3:
                raise RuntimeError(f"Deployment differs at {name}: {e}") from e
            time.sleep(2**attempt)

if live:
    files=sorted(p for p in site.rglob("*") if p.is_file() and not p.name.startswith("."))
    with ThreadPoolExecutor(5) as pool:
        list(pool.map(check_host,files))
    print(f"Verified {len(files)} deployed files against the checkout at {url}")
