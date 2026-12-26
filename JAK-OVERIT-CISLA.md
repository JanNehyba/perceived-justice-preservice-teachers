# Jak ověřit čísla v knize

**1. Najít číslo.** Najděte v tabulce dole řádek, otevřete soubor ve sloupci „Přesná čísla“ a porovnejte.

**2. Přepočítat v prohlížeči.** [Spusťte Binder](https://mybinder.org/v2/gh/JanNehyba/perceived-justice-preservice-teachers/HEAD?urlpath=rstudio), první spuštění trvá asi čtvrt hodiny. V RStudiu otevřete soubor ze sloupce „Co je počítá“:

- soubor `.qmd` (složka `analyzy/notebooks/`): klikněte na **Render**
- soubor `.R` (složka `analyzy/scripts/`): klikněte na **Source**
- soubor `.py` (složka `analyzy/scripts/`): v záložce Terminal napište `python3 analyzy/scripts/` a jméno souboru

V Binderu trvá většina výpočtů do minuty. Déle počítají `20_psychometrie.qmd` a `ega_kohorty.R` (asi 4 minuty), `30_network.qmd` (asi 20 minut) a `shoda_velikost_vzorku.R` (20 až 50 minut). Sezení v Binderu může po hodině skončit, proto dlouhé výpočty pouštějte po jednom.

**3. Přepočítat na vlastním počítači.** Spusťte `./reproduce.sh`, požadavky uvádí [README](README.md).

## Co je kde

| V knize | Přesná čísla | Co je počítá | Obrázek kreslí |
|---|---|---|---|
| tabulka 1.1, obrázek 4.1 (velikosti vzorků) | [`05_cisla.csv`](vystupy/tabulky/05_cisla.csv), [`06_cisla.csv`](vystupy/tabulky/06_cisla.csv), [`07_cisla.csv`](vystupy/tabulky/07_cisla.csv), [`08_cisla.csv`](vystupy/tabulky/08_cisla.csv) | [`10_vinety.qmd`](analyzy/notebooks/10_vinety.qmd), [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd), [`40_crosswave.qmd`](analyzy/notebooks/40_crosswave.qmd) | [`fig_04_timeline.R`](analyzy/scripts/fig_04_timeline.R) |
| tabulka 4.2, oddíl 4.2, kdo odpovídal na dotazník | [`04_respondenti_cisla.csv`](vystupy/tabulky/04_respondenti_cisla.csv) | [`deskriptivy_respondenti.R`](analyzy/scripts/deskriptivy_respondenti.R) (údaje z let 2020 až 2022 nejsou veřejné) |  |
| oddíly 4.2 a C.7.2, výsledky bez lidí od 30 let | [`07_citlivost_vek_cisla.csv`](vystupy/tabulky/07_citlivost_vek_cisla.csv) | [`citlivost_vek.R`](analyzy/scripts/citlivost_vek.R) (část za rok 2021 potřebuje neveřejná data) |  |
| tabulka 5.2 | [`05_vinety_deskriptiva.csv`](vystupy/tabulky/05_vinety_deskriptiva.csv) | [`10_vinety.qmd`](analyzy/notebooks/10_vinety.qmd) |  |
| obrázek 5.1 | [`vinety_final.csv`](data/processed/vinety_final.csv) | přímo data | [`fig_05_vinety.R`](analyzy/scripts/fig_05_vinety.R) |
| oddíl 5.4.3, kolik pravidel uznává jeden člověk | [`05_osoby_cisla.csv`](vystupy/tabulky/05_osoby_cisla.csv) | [`vesnice_osoby.R`](analyzy/scripts/vesnice_osoby.R) |  |
| oddíl 6.3, pilotní verze 2020 | [`06_pilot2020_cisla.csv`](vystupy/tabulky/06_pilot2020_cisla.csv) | [`efa2020_pilot.R`](analyzy/scripts/efa2020_pilot.R) |  |
| oddíl 6.4, výběr 26 z 36 položek | [`06_vyber36_naboje.csv`](vystupy/tabulky/06_vyber36_naboje.csv) | [`efa2021_vyber36.R`](analyzy/scripts/efa2021_vyber36.R) |  |
| oddíl 6.6, poznámky respondentů k položkám | [`06_poznamky_cisla.csv`](vystupy/tabulky/06_poznamky_cisla.csv) | [`poznamky_respondentu.py`](analyzy/scripts/poznamky_respondentu.py) (počty poznámek, jejich texty veřejné nejsou) |  |
| obrázek 7.1, tabulka B.1 | [`04_polozky_prumery.csv`](vystupy/tabulky/04_polozky_prumery.csv), [`07_podily_polozek.csv`](vystupy/tabulky/07_podily_polozek.csv) | [`deskriptivy_respondenti.R`](analyzy/scripts/deskriptivy_respondenti.R), [`ohledy_na_zaka.R`](analyzy/scripts/ohledy_na_zaka.R) | [`fig_07_prumery.R`](analyzy/scripts/fig_07_prumery.R) |
| tabulka 7.1, oddíl 7.2.2 | [`07_podily_polozek.csv`](vystupy/tabulky/07_podily_polozek.csv), [`07_ohledy_cisla.csv`](vystupy/tabulky/07_ohledy_cisla.csv) | [`ohledy_na_zaka.R`](analyzy/scripts/ohledy_na_zaka.R) |  |
| tabulka 7.2 | [`07_cfa_modelfit.csv`](vystupy/tabulky/07_cfa_modelfit.csv) | [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd) |  |
| oddíly 7.3.2 a 7.3.4, neshoda modelu a velikost kohorty | [`07_velikost_vzorku_cisla.csv`](vystupy/tabulky/07_velikost_vzorku_cisla.csv) | [`shoda_velikost_vzorku.R`](analyzy/scripts/shoda_velikost_vzorku.R) |  |
| oddíl 7.3.4, čtyři a pět faktorů | [`07_doplnky_struktury_cisla.csv`](vystupy/tabulky/07_doplnky_struktury_cisla.csv), [`07_podklad_pet_faktoru_cisla.csv`](vystupy/tabulky/07_podklad_pet_faktoru_cisla.csv) | [`doplnky_struktury.R`](analyzy/scripts/doplnky_struktury.R), [`podklad_pet_faktoru.R`](analyzy/scripts/podklad_pet_faktoru.R) |  |
| oddíl 7.4.2, skupiny položek v jednotlivých kohortách | [`07_ega_kohorty_cisla.csv`](vystupy/tabulky/07_ega_kohorty_cisla.csv) | [`ega_kohorty.R`](analyzy/scripts/ega_kohorty.R) |  |
| oddíly 7.2.1, 7.6, 8.2.2 a C.7.5, nejvyšší stupně, druhé skórování sebeklamání, složení kohorty 2026 | [`07_doplnky_struktury_cisla.csv`](vystupy/tabulky/07_doplnky_struktury_cisla.csv) | [`doplnky_struktury.R`](analyzy/scripts/doplnky_struktury.R) |  |
| obrázek 7.2 | [`07_network_cisla.csv`](vystupy/tabulky/07_network_cisla.csv), [`07_network_crosstab_apriori_ega.csv`](vystupy/tabulky/07_network_crosstab_apriori_ega.csv) | [`30_network.qmd`](analyzy/notebooks/30_network.qmd) | [`fig_07_networks.R`](analyzy/scripts/fig_07_networks.R) |
| tabulka 8.1 | [`08_tier1_invariance.csv`](vystupy/tabulky/08_tier1_invariance.csv) | [`40_crosswave.qmd`](analyzy/notebooks/40_crosswave.qmd) |  |
| tabulka 8.2 | [`08_prumery_kohorty.csv`](vystupy/tabulky/08_prumery_kohorty.csv) | [`prumery_kohorty.R`](analyzy/scripts/prumery_kohorty.R) |  |
| tabulka 8.3 | [`08_tier2_congruence.csv`](vystupy/tabulky/08_tier2_congruence.csv), [`08_tier2_ega_membership.csv`](vystupy/tabulky/08_tier2_ega_membership.csv) | [`40_crosswave.qmd`](analyzy/notebooks/40_crosswave.qmd) |  |
| tabulka 8.4 | [`08_alfa_kohorty.csv`](vystupy/tabulky/08_alfa_kohorty.csv) | [`alfa_kohorty.R`](analyzy/scripts/alfa_kohorty.R) |  |
| tabulka B.2 | [`item_map_full.csv`](data/processed/item_map_full.csv) | přímo data |  |
| tabulka C.1 | [`07_efa2023_loadings.csv`](vystupy/tabulky/07_efa2023_loadings.csv) | [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd) |  |
| tabulka C.2 | [`D4_obory.csv`](vystupy/tabulky/D4_obory.csv) | z veřejných dat spočítat nejde |  |
| tabulka C.3 | [`07_esem_loadings_2024.csv`](vystupy/tabulky/07_esem_loadings_2024.csv), [`07_esem_loadings_2026.csv`](vystupy/tabulky/07_esem_loadings_2026.csv) | [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd) |  |
| tabulka C.4 | [`05_vinety_posthoc.csv`](vystupy/tabulky/05_vinety_posthoc.csv) | [`10_vinety.qmd`](analyzy/notebooks/10_vinety.qmd) |  |
| tabulka C.5 | [`07_factor_correlations_4F.csv`](vystupy/tabulky/07_factor_correlations_4F.csv), [`07_factor_correlations_ESEM.csv`](vystupy/tabulky/07_factor_correlations_ESEM.csv) | [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd) |  |
| tabulka C.6 | [`06_vyrazene_2021.csv`](vystupy/tabulky/06_vyrazene_2021.csv) | [`vyrazene_polozky_2021.R`](analyzy/scripts/vyrazene_polozky_2021.R) |  |
| tabulka C.7 | [`08_omega_trajectory.csv`](vystupy/tabulky/08_omega_trajectory.csv), [`07_cisla.csv`](vystupy/tabulky/07_cisla.csv) | [`40_crosswave.qmd`](analyzy/notebooks/40_crosswave.qmd), [`20_psychometrie.qmd`](analyzy/notebooks/20_psychometrie.qmd) |  |
| tabulka C.8 | [`08_tier1_latent_means.csv`](vystupy/tabulky/08_tier1_latent_means.csv) | [`40_crosswave.qmd`](analyzy/notebooks/40_crosswave.qmd) |  |
| tabulka C.9 | [`08_skupiny.csv`](vystupy/tabulky/08_skupiny.csv) | [`skupiny_srovnani.R`](analyzy/scripts/skupiny_srovnani.R) |  |
| obrázek C.1 | [`justice_final.csv`](data/processed/justice_final.csv) | přímo data | [`fig_07_networks.R`](analyzy/scripts/fig_07_networks.R) |

Obrázky 2.1 a 6.1 jsou schémata ve složce `analyzy/figures/`. Notebook [`50_typology.qmd`](analyzy/notebooks/50_typology.qmd) v knize není. Tabulku C.2, popis respondentů z let 2020 až 2022 a čištění dat z roku 2021 z veřejných dat spočítat nejde, protože původní odpovědi nejsou veřejné.
