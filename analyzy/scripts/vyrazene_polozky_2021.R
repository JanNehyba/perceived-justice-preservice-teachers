#!/usr/bin/env Rscript
# Deset položek z roku 2021, které do finálního dotazníku nevstoupily (oddíl 6.4 a tabulka C.6).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/vyrazene_polozky_2021.R (po efa2021_vyber36.R)
# Vstup: data/processed/justice_2021_pool36.csv (n = 433, stupnice souhlasu 1 až 7) a vystupy/tabulky/06_vyber36_naboje.csv (n = 346).
# Výstup: vystupy/tabulky/06_vyrazene_2021.csv a 06_vyrazene_2021_cisla.csv. Souhlas = stupně 5 až 7.
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; TAB <- file.path(ROOT, "vystupy", "tabulky")
ZNENI <- c("3" = "Dávám všem žákům stejnou možnost získat dobrou známku.",
  "25" = "Žákům dávám prostor k utvoření si vlastních kritérií pro sebehodnocení jejich práce.",
  "26" = "Zohledňuji pracovní tempo žáků se specifickými vzdělávacími potřebami.",
  "27" = "Na konci roku žáky s nejlepším průměrem známek oceňuji.",
  "29" = "Zajímám se o zájmy žáků, abych je mohl využít například ve výuce.",
  "30" = "Každému žákovi dávám stejnou příležitost, aby si mohl vylepšit svůj prospěch.",
  "32" = "Odměňuji žáka, který vedl tým ostatních žáků ve školní soutěži.",
  "33" = "Ke každému žákovi se chovám se stejnou mírou respektu.",
  "34" = "Při hodnocení žáka se zaměřuji nejen na výkon žáka, ale i na jeho snahu.",
  "35" = "U hodnocení žáků zohledňuji, zda mají žáci specifické vzdělávací potřeby.")
JM <- c(P = "procedurální", R = "rovnost", N = "potřeby", Z = "zásluhy")
P <- read.csv(file.path(ROOT, "data", "processed", "justice_2021_pool36.csv")); L <- read.csv(file.path(TAB, "06_vyber36_naboje.csv"))
k <- as.integer(names(ZNENI)); l <- L[match(k, L$polozka_2021), ]; stopifnot(nrow(P) == 433, !any(as.logical(l$ponechana)), sum(!as.logical(L$ponechana)) == length(k))
x <- P[, sprintf("pool_%02d", k)]; stopifnot(!anyNA(x))
o <- data.frame(polozka_2021 = k, zneni = unname(ZNENI), psana_pro = unname(JM[l$princip]), nejsilnejsi_naboj_na = unname(JM[l$na_faktoru]),
  naboj = l$nejsilnejsi_naboj, prumer = round(colMeans(x), 4), souhlas = round(colMeans(x >= 5), 4)); o <- o[order(match(o$psana_pro, JM), o$polozka_2021), ]
write.csv(o, file.path(TAB, "06_vyrazene_2021.csv"), row.names = FALSE, fileEncoding = "UTF-8")
m <- c(n = nrow(P), k_postupum = sum(o$psana_pro != "procedurální" & o$nejsilnejsi_naboj_na == "procedurální"),
  setNames(o$prumer, paste0("prumer_", o$polozka_2021)), setNames(o$souhlas, paste0("souhlas_", o$polozka_2021)), setNames(o$naboj, paste0("naboj_", o$polozka_2021)))
write.csv(data.frame(metric = names(m), value = unname(m)), file.path(TAB, "06_vyrazene_2021_cisla.csv"), row.names = FALSE)
print(o[, -2], row.names = FALSE); print(m[1:2])
