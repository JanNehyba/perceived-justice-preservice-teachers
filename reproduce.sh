#!/usr/bin/env bash
# Reprodukce analýz knihy od anonymizovaných dat po manifesty čísel a figury.
# Předpoklady: R + renv (renv.lock), Quarto, Python 3.11 (pro brány).
# Datové vstupy: anonymizovaná podmnožina v data/processed/ (surová data
# s přímými identifikátory nejsou součástí companionu).
# Spouštět z kořene publikovaného repozitáře (tam, kde leží analyzy/ a vystupy/).
set -euo pipefail
cd "$(dirname "$0")"

echo "── R prostředí (renv)"
# Zámek renv.lock leží v analyzy/, balíčky se obnoví do vlastní knihovny a nezmění se tím nainstalované prostředí.
mkdir -p analyzy/.repro-library
Rscript --vanilla -e 'if (!requireNamespace("renv", quietly=TRUE)) install.packages("renv", repos="https://cloud.r-project.org"); renv::restore(project="analyzy", library="analyzy/.repro-library", prompt=FALSE)'
export R_LIBS_USER="$PWD/analyzy/.repro-library"

echo "── notebooky (render → manifesty čísel + reporty)"
for nb in analyzy/notebooks/10_vinety.qmd analyzy/notebooks/20_psychometrie.qmd \
          analyzy/notebooks/30_network.qmd analyzy/notebooks/40_crosswave.qmd \
          analyzy/notebooks/50_typology.qmd; do
  [ -f "$nb" ] && quarto render "$nb" || \
    echo "   (přeskočeno: $nb vyžaduje data mimo companion)"
done

echo "── doplňkové skripty (tabulky 7.1, 8.2, 8.4, B.1, C.6 a C.9, výběr položek 2021, pilot 2020, citlivost, stabilita, velikost kohorty, čtyři a pět dimenzí, sítě kohort)"
for s in deskriptivy_respondenti prumery_kohorty reliabilita_kompozit alfa_kohorty efa2020_pilot efa2021_vyber36 \
         tier3_2020 citlivost_ordinal podklad_pet_faktoru stabilita_polozek_dimenze parallel2021_stabilita \
         vesnice_osoby ohledy_na_zaka vyrazene_polozky_2021 skupiny_srovnani shoda_velikost_vzorku \
         doplnky_struktury ega_kohorty citlivost_vek; do
  (cd analyzy && Rscript "scripts/$s.R") || echo "   (skript $s selhal)"
done

echo "── figury knihy (z manifestů)"
[ -x analyzy/figures/render_figures.sh ] && analyzy/figures/render_figures.sh || true

echo "── kontrolní brány (čísla ↔ manifesty, reference; potřebují zdrojové kapitoly kapitoly/cs, bez nich hlásí „nic k ověření“)"
python3 analyzy/scripts/95_check_cisla.py || true
python3 analyzy/scripts/96_check_references.py || true

echo "HOTOVO. Manifesty: vystupy/tabulky/ | figury: vystupy/obrazky/"
