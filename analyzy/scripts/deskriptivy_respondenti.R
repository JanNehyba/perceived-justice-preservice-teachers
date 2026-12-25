#!/usr/bin/env Rscript
# Popis respondentů a průměry odpovědí na finální dotazník (jen popisné údaje, bez testů).
#
# Spouštět z analyzy/:  Rscript --no-init-file scripts/deskriptivy_respondenti.R
# Vstup (jen čtení): data/raw/forms_{2020,2021,2022}_anonymized.csv, data/processed/justice_final.csv,
#   data/processed/vinety_final.csv. Výstup: vystupy/tabulky/04_respondenti_cisla.csv (metric,value)
#   a 04_polozky_prumery.csv (průměr a směrodatná odchylka 26 položek).
# Věk = rok sběru minus rok narození; roky mimo 17 až 70 let se berou jako chybné a vynechávají.
# Zkušenost = respondent zaškrtl aspoň jednu nabídnutou pedagogickou zkušenost.
find_root <- function() {
  for (p in c(".", "..", "../..")) if (dir.exists(file.path(p, "data/processed"))) return(normalizePath(p))
  stop("root not found")
}
ROOT <- find_root(); PROC <- file.path(ROOT, "data", "processed"); RAW <- file.path(ROOT, "data", "raw")
M <- list(); put <- function(k, v) M[[k]] <<- v
fin <- read.csv(file.path(PROC, "justice_final.csv"), encoding = "UTF-8")
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
im <- colMeans(fin[, sprintf("item_%02d", 1:26)])
# Průměr a směrodatná odchylka každé položky (tabulka D.9 v příloze D), seřazeno od nejvyššího průměru
PRI <- c(procedural = "procedurální", equality = "rovnost", needs = "potřeby", merit = "zásluhy")
isd <- apply(fin[, sprintf("item_%02d", 1:26)], 2, sd)
pr <- character(26); for (n in names(MAP)) pr[MAP[[n]]] <- PRI[[n]]
pol <- data.frame(polozka = 1:26, princip = pr, prumer = round(im, 2), sd = round(isd, 2))
write.csv(pol[order(-im), ], file.path(ROOT, "vystupy", "tabulky", "04_polozky_prumery.csv"), row.names = FALSE, fileEncoding = "UTF-8")
# Údaje o respondentech z let 2020 až 2022 jsou jen v neveřejných exportech formulářů (data/raw). Ve veřejném repozitáři
# proto skript spočítá průměry položek (tabulka B.1, obrázek 7.1) a tady skončí.
if (!dir.exists(RAW)) { message("Průměry položek jsou spočítané. Popis respondentů potřebuje data/raw, která nejsou veřejná."); quit(save = "no") }
W <- lapply(c(2020, 2021, 2022), function(y) read.csv(file.path(RAW, sprintf("forms_%d_anonymized.csv", y)), encoding = "UTF-8", check.names = FALSE))
names(W) <- c("2020", "2021", "2022")
for (y in c(2023, 2024, 2026)) W[[as.character(y)]] <- fin[fin$wave == y, ]
zeny <- med <- zk <- c()
for (y in names(W)) {
  d <- W[[y]]; poh <- trimws(d$pohlavi); poh <- poh[!is.na(poh) & poh != ""]
  v <- as.integer(y) - suppressWarnings(as.integer(d$rok_narozeni)); v <- v[!is.na(v) & v >= 17 & v <= 70]
  z <- toupper(as.character(d$zkusenost)) == "TRUE"
  put(paste0("n_", y), nrow(d)); put(paste0("n_pohlavi_", y), length(poh))
  put(paste0("zeny_podil_", y), round(mean(grepl("^[Žž]", poh)), 4))
  put(paste0("vek_n_", y), length(v)); put(paste0("vek_median_", y), median(v))
  # Rozpětí věku a rozložení sběru v měsících (tabulka 4.2, oddíl 4.2)
  put(paste0("vek_q1_", y), quantile(v, .25, names = FALSE)); put(paste0("vek_q3_", y), quantile(v, .75, names = FALSE))
  put(paste0("vek_30plus_n_", y), sum(v >= 30)); put(paste0("vek_30plus_podil_", y), round(mean(v >= 30), 4))
  mes <- substr(as.character(d$datum), 1, 7); mes[is.na(mes) | !grepl("^[0-9]{4}-[0-9]{2}$", mes)] <- "bez_data"
  for (k in sort(unique(mes))) { put(paste0("sber_", y, ":", k), sum(mes == k)); put(paste0("sber_podil_", y, ":", k), round(mean(mes == k), 4)) }
  put(paste0("zkusenost_podil_", y), round(mean(z), 4))
  zeny <- c(zeny, mean(grepl("^[Žž]", poh))); med <- c(med, median(v)); zk <- c(zk, mean(z))
}
put("zeny_podil_min", round(min(zeny), 4)); put("zeny_podil_max", round(max(zeny), 4))
put("vek_median_min", min(med)); put("vek_median_max", max(med))
put("zkusenost_podil_min", round(min(zk), 4)); put("zkusenost_podil_max", round(max(zk), 4))
vin <- read.csv(file.path(PROC, "vinety_final.csv"), encoding = "UTF-8")
p <- trimws(vin$pohlavi); p <- p[!is.na(p) & p != ""]; a <- vin$vek[!is.na(vin$vek)]
put("vinety_n_pohlavi", length(p)); put("vinety_zeny_podil", round(mean(grepl("^[ŽžZ]", p)), 4))
put("vinety_n_vek", length(a)); put("vinety_vek_median", median(a))
for (n in names(MAP)) put(paste0("prumer_", n), round(mean(as.matrix(fin[, sprintf("item_%02d", MAP[[n]])])), 3))
put("polozka_min", names(which.min(im))); put("polozka_min_prumer", round(min(im), 3))
put("polozek_pod_stredem", sum(im < 4))
w <- data.frame(metric = names(M), value = vapply(M, as.character, character(1)))
write.csv(w, file.path(ROOT, "vystupy", "tabulky", "04_respondenti_cisla.csv"), row.names = FALSE)
print(w, row.names = FALSE)
