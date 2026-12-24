# Jak ověřit čísla v knize

**Najít číslo.** V tabulce dole najděte soubor, otevřete ho ve složce `vystupy/tabulky/` a číslo porovnejte.

**Přepočítat v prohlížeči.** [Spusťte Binder](https://mybinder.org/v2/gh/JanNehyba/perceived-justice-preservice-teachers/HEAD?urlpath=rstudio). První spuštění trvá asi čtvrt hodiny. V RStudiu otevřete notebook ve složce `analyzy/notebooks/` a klikněte na **Render**.

| Notebook | Kapitola | Výpočet trvá asi |
|---|---|---|
| `10_vinety.qmd` | 5 | 2 minuty |
| `20_psychometrie.qmd` | 6 a 7 | 20 minut |
| `30_network.qmd` | 7 | 20 minut |
| `40_crosswave.qmd` | 8 | 45 minut |
| `50_typology.qmd` | v knize není | 1 minutu |

Tabulky 8.2, 8.4, B.1 a výběr položek v oddílu 6.4 počítají krátké skripty ve složce `analyzy/scripts/`: `prumery_kohorty.R`, `alfa_kohorty.R`, `deskriptivy_respondenti.R` a `efa2021_vyber36.R`. V RStudiu otevřete skript a klikněte na **Source**.

Tabulku C.2, popis respondentů z let 2020 až 2022 a čištění dat z roku 2021 z veřejných dat spočítat nejde, protože původní odpovědi nejsou veřejné.

**Přepočítat na vlastním počítači.** Spusťte `./reproduce.sh`, požadavky uvádí [README](README.md).

## Kde je která tabulka a obrázek

| V knize | Přesná čísla | Kód obrázku |
|---|---|---|
| tabulka 1.1, obrázek 4.1 | `05_cisla.csv`, `06_cisla.csv`, `07_cisla.csv`, `08_cisla.csv` (velikosti vzorků) | `fig_04_timeline.R` |
| tabulka 5.2 | `05_vinety_deskriptiva.csv` | |
| obrázek 5.1 | `data/processed/vinety_final.csv` | `fig_05_vinety.R` |
| obrázek 7.1, tabulka B.1 | `04_polozky_prumery.csv` | `fig_07_prumery.R` |
| tabulka 7.1 | `07_cfa_modelfit.csv` | |
| obrázek 7.2 | `07_network_cisla.csv`, `07_network_crosstab_apriori_ega.csv` | `fig_07_networks.R` |
| tabulka 8.1 | `08_tier1_invariance.csv` | |
| tabulka 8.2 | `08_prumery_kohorty.csv` | |
| tabulka 8.3 | `08_tier2_congruence.csv`, `08_tier2_ega_membership.csv` | |
| tabulka 8.4 | `08_alfa_kohorty.csv` | |
| tabulka B.2 | `data/processed/item_map_full.csv` | |
| tabulka C.1 | `07_efa2023_loadings.csv` | |
| tabulka C.2 | `D4_obory.csv` | |
| tabulka C.3 | `07_esem_loadings_2024.csv`, `07_esem_loadings_2026.csv` | |
| tabulka C.4 | `05_vinety_posthoc.csv` | |
| tabulka C.5 | `07_factor_correlations_4F.csv`, `07_factor_correlations_ESEM.csv` | |
| tabulka C.6 | `08_omega_trajectory.csv`, sloučený vzorek `07_cisla.csv` | |
| tabulka C.7 | `08_tier1_latent_means.csv` | |
| obrázek C.1 | `data/processed/justice_final.csv` | `fig_07_networks.R` |

Kód obrázků je ve složce `analyzy/scripts/`. Obrázky 2.1 a 6.1 jsou schémata (`analyzy/figures/`).
