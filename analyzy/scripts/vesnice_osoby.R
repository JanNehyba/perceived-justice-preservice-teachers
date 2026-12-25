#!/usr/bin/env Rscript
# Uznává člověk jediné pravidlo rozdělování, nebo víc? Hodnocení šesti vinět u jednotlivých lidí (oddíl 5.4.3).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/vesnice_osoby.R
# Vstup (jen čtení): data/processed/vinety_final.csv (n = 315). Výstup: vystupy/tabulky/05_osoby_cisla.csv. Spravedlivé = 5 až 7.
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]
d <- read.csv(file.path(ROOT, "data", "processed", "vinety_final.csv")); V <- c("v_rovnost", "v_nahoda", "v_potreby", "v_zasluhy", "v_rovne_prilezitosti", "v_kasty")
X <- d[complete.cases(d[, V]), V]; M <- do.call(pmax, X); top <- X == M; m <- list(n = nrow(X))
for (v in V) { m[[paste0("nejvys_sama_", v)]] <- round(mean(top[, v] & rowSums(top) == 1), 4); m[[paste0("nejvys_i_se_shodou_", v)]] <- round(mean(top[, v]), 4) }
S <- X >= 5; k <- rowSums(S); for (i in 0:6) m[[paste0("spravedlivych_vesnic_", i)]] <- round(mean(k == i), 4)
m$aspon_dve <- round(mean(k >= 2), 4); m$dve_az_tri <- round(mean(k %in% 2:3), 4)
m$rovnost_i_potreby <- round(mean(S[, "v_rovnost"] & S[, "v_potreby"]), 4); m$rovnost_i_zasluhy <- round(mean(S[, "v_rovnost"] & S[, "v_zasluhy"]), 4)
m$potreby_i_zasluhy <- round(mean(S[, "v_potreby"] & S[, "v_zasluhy"]), 4); m$rovnost_potreby_nebo_zasluhy <- round(mean(S[, "v_rovnost"] & (S[, "v_potreby"] | S[, "v_zasluhy"])), 4)
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, file.path(ROOT, "vystupy", "tabulky", "05_osoby_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
