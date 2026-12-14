# Izrada izdanja · Publication build

Za čitanje otvorite [početnu stranicu](../docs/index.html) ili jedan od [hrvatskih izvještaja](../docs/hr). Svi izvještaji sadržavaju vlastite fontove i slike. Za otvaranje lokalnih poveznica sačuvajte raspored mapa. Poveznice iz PDF-a vode na javno mrežno izdanje.

Open the [English home page](../docs/en.html) or any [English report](../docs/en) locally. The reading copies embed fonts and illustrations. Keep the directory layout for offline links. PDF links point to the public site.

## Alati · Tools

- R and packages listed in [REPRODUCE.md](../REPRODUCE.md) for the analytical checks.
- Python 3.10+, Pandoc and Chrome for formatting. Set `PANDOC` to an executable path or `READER_BROWSER` to another installed Chromium channel if needed.

Run from the repository root in an environment with these tools installed.

```sh
python -m pip install beautifulsoup4 pymupdf playwright
Rscript run.R
python build/render.py
python build/home.py
python build/check.py
```

Generate individual reports with `python build/render.py reports executive`. The rendering scripts read the paired Markdown files and public charts. They do not process any original article data. The check opens the local site at six widths and verifies the local destinations in both languages. Once GitHub Pages serves the main branch from `/docs`, run `python build/check.py --live` to compare its public files against the checkout.

## Izvori dizajna · Design credits

Neovisno izdanje. HUDI nije nakladnik ovog istraživanja. Vizualni uzori bili su [Annual Insights](https://hudi.hr/wp-content/uploads/2026/11/HUDI_Annual_Insights_2026.pdf), [istraživanje čitatelja](https://hudi.hr/wp-content/uploads/2026/10/USAGE-AND-ATTITUDES-OF-CROATIAN-DIGITAL-NEWS-READERS.pdf) i [istraživanje pretplata](https://hudi.hr/wp-content/uploads/2025/10/HUDI_Usage_and_attitudes.pdf).

This independent edition draws visual inspiration from those HUDI reports. The front-page artwork and layouts were created for this study. No HUDI branding, photographs or pages are included.

[Manrope](../docs/assets/Manrope-LICENSE.txt) and [Source Sans 3](../docs/assets/SourceSans3-LICENSE.txt) are distributed as WOFF2 with their SIL Open Font Licenses.
