# perceived-justice-preservice-teachers

> ⚠️ **Draft, not an official submission.** This is a working draft of a habilitation monograph. It is **not** an officially submitted, filed, or defended habilitation thesis.

Companion repository — data, analysis code, and reproducible outputs for the habilitation monograph *Perceived Justice and Its Measurement Among Czech Pre-Service Teachers* (Jan Nehyba, Faculty of Education, Masaryk University, 2026).

Repository: <https://github.com/JanNehyba/perceived-justice-preservice-teachers>

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/JanNehyba/perceived-justice-preservice-teachers/HEAD?urlpath=rstudio)

The first launch takes about 15 minutes.

> **Work in progress.** This repository and the included monograph PDFs are being updated while the monograph is finalized. They are not a formal archival release.

## What is here
- `data/processed/` — **anonymized** analytic datasets (no direct identifiers), codebooks, and the item/version crosswalk. Data-boundary notes in `data/processed/DATA_README.md`.
- `analyzy/scripts/` — Python data-preparation scripts (01–03) and R scripts that compute part of the tables.
- `analyzy/notebooks/` — R (Quarto) analysis notebooks: four for the empirical chapters 5 to 8 and one (`50_typology.qmd`) that is not used in the book.
- `analyzy/figures/` — figure sources (Graphviz).
- `vystupy/tabulky/` — frozen number manifests (`<chapter>_cisla.csv`); every number in the book traces here.
- `vystupy/obrazky/` — figures as used in the book.
- `vystupy/export/habilitace-CZ.pdf` — the rendered monograph (in Czech, with an English abstract). For every table and figure with results, [`JAK-OVERIT-CISLA.md`](JAK-OVERIT-CISLA.md) names the file with the exact numbers and the script that computes them.
- `kniha/` — Quarto book build configuration.
- `docs/` — a plain-language landing page (GitHub Pages) for non-technical readers.

## What is deliberately NOT here
Raw data (contains or derives from identifiers), source questionnaire exports, third-party materials (other theses, MU brand assets and fonts), and all personal/administrative documents. Only anonymized, redistributable, reproducibility-relevant material is published.

## Verify the book's numbers (three ways)
Every hard number in the book is anchored to a **number manifest** (`vystupy/tabulky/<chapter>_cisla.csv`) produced by an analysis notebook. A plain-language Czech guide is in [`JAK-OVERIT-CISLA.md`](JAK-OVERIT-CISLA.md).
1. **No install (2 min).** Open the manifest CSV for a chapter and look up the number from the book. When the book is built, every hard number in its text is automatically searched for in the output tables in `vystupy/tabulky/`; the build fails if a number is missing.
2. **In the browser (Binder).** Click the Binder badge above and render a notebook in `analyzy/notebooks/`. The first launch takes about 15 minutes. The environment uses R 4.5 with the package versions of `renv.lock` (CRAN snapshot of 10 July 2026); the notebooks and scripts behind the numbers in the book were last run in it on 26 December 2026, with no difference from the published tables.
3. **Locally.** `./reproduce.sh` restores the R environment (`renv`), renders the notebooks, regenerates figures, and runs the gates.

## Reproduce
- Analyses: render the Quarto notebooks in `analyzy/notebooks/` (R 4.5.3; packages pinned in `renv.lock`, completed on 10 October 2026 with the packages used only by the notebooks). Each notebook writes its manifest to `vystupy/tabulky/`.
- Data prep: `analyzy/scripts/01_prepare_data.py` to `03_prepare_forms.py` document how the files in `data/processed/` were created. They need the original form exports, which are not public, so they cannot be run here.
- Gates: `python3 analyzy/scripts/95_check_cisla.py` (every hard number in the prose is searched for in the output tables) and `analyzy/scripts/96_check_references.py` (citations ↔ references). Both need the chapter sources (`kapitoly/cs/`), which are not part of this repository; here the number gate stops with "nic k ověření" (nothing to check) instead of reporting success.
- Book: `cd kniha && ./build.sh cs pdf` (Quarto; the book is in Czech; MUNI fonts not included — substitute or install locally).

## Ethics
Participation was voluntary; the consent statement described anonymous academic and research use of the data (see the monograph's ethics appendix). In every year except 2022 the online forms also recorded an e-mail address if the respondent entered one; addresses and other direct identifiers were removed before analysis and are not present in this repository. The data keep gender, year of birth, fields of study and prior teaching experience; in combination these can be unique within a cohort.

## Cite
See `CITATION.cff`. Please cite the monograph and the GitHub repository URL shown there.

## License
The whole repository (code, data, text, and figures) is licensed under **CC BY-NC 4.0** (non-commercial, with attribution). See `LICENSE`.
