#!/usr/bin/env Rscript
# Prosté průměry čtyř subškál ve třech kohortách finálního dotazníku (tabulka 8.2, jen popisně).
# Skóre respondenta = průměr jeho odpovědí na položky subškály (stupnice 1 až 7).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/prumery_kohorty.R
# Vstup (jen čtení): data/processed/justice_final.csv. Výstup: vystupy/tabulky/08_prumery_kohorty.csv
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22),
            needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv"))
S <- sapply(MAP, function(i) rowMeans(d[, sprintf("item_%02d", i)]))
r <- do.call(rbind, lapply(names(MAP), function(f) {
  a <- tapply(S[, f], d$wave, mean); s <- tapply(S[, f], d$wave, sd)
  rbind(data.frame(ukazatel = "prumer", princip = f, kohorta = names(a), n = as.vector(table(d$wave)), hodnota = round(as.vector(a), 2)),
        data.frame(ukazatel = "sd", princip = f, kohorta = names(s), n = as.vector(table(d$wave)), hodnota = round(as.vector(s), 2)),
        data.frame(ukazatel = "nejvetsi_rozdil_kohort", princip = f, kohorta = "", n = nrow(d), hodnota = round(max(a) - min(a), 2)))
}))
write.csv(r, file.path(ROOT, "vystupy", "tabulky", "08_prumery_kohorty.csv"), row.names = FALSE)
print(r)
