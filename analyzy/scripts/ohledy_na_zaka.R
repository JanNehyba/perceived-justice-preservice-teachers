#!/usr/bin/env Rscript
# Na čem se budoucí učitelé shodnou, co je rozděluje a které výjimky uznávají (oddíl 7.2.2, tabulka 7.1; dílčí diskuse 7.7).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/ohledy_na_zaka.R
# Vstup (jen čtení): data/processed/justice_final.csv (n = 744), justice_2021_pool36.csv (n = 433), justice_2020_clean.csv.
# Výstup: vystupy/tabulky/07_podily_polozek.csv, 07_ohledy_cisla.csv. Spravedlivé = 5 až 7, nespravedlivé = 1 až 3.
# Rok 2021 měl stupnici souhlasu, proto se uvádí jen podíl souhlasu a s průměry finálního dotazníku se nesrovnává.
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]
D <- function(f) read.csv(file.path(ROOT, "data", "processed", f)); TAB <- function(f) file.path(ROOT, "vystupy", "tabulky", f)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
d <- D("justice_final.csv"); I <- d[, sprintf("item_%02d", 1:26)]; m <- list(n = nrow(d))
P <- data.frame(polozka = 1:26, princip = rep(names(MAP), lengths(MAP))[order(unlist(MAP))], prumer = colMeans(I), sd = apply(I, 2, sd),
                spravedlive = colMeans(I >= 5), nespravedlive = colMeans(I <= 3), row.names = NULL)
Q <- P; Q[3:6] <- round(Q[3:6], 4); write.csv(Q, TAB("07_podily_polozek.csv"), row.names = FALSE); print(Q)
for (f in names(MAP)) { m[[paste0("podil_min_", f)]] <- round(min(P$spravedlive[MAP[[f]]]), 4); m[[paste0("podil_max_", f)]] <- round(max(P$spravedlive[MAP[[f]]]), 4)
  m[[paste0("nespr_max_", f)]] <- round(max(P$nespravedlive[MAP[[f]]]), 4) }
o <- order(-P$sd); m$nejvic_rozdeluje <- paste(sprintf("%d (SD %.2f)", o[1:6], P$sd[o[1:6]]), collapse = "; ")
# Pořadí 26 jednání v jednotlivých kohortách (Spearman)
W <- sapply(split(I, d$wave), colMeans); r <- cor(W, method = "spearman"); m$poradi_shoda_min <- round(min(r[lower.tri(r)]), 3); m$poradi_shoda_max <- round(max(r[lower.tri(r)]), 3)
# Nejvýš a nejníž hodnocené jednání každého principu v každé kohortě
for (f in names(MAP)) { h <- W[sprintf("item_%02d", MAP[[f]]), ]; m[[paste0("nejvys_", f)]] <- paste(unique(apply(h, 2, function(x) MAP[[f]][which.max(x)])), collapse = " "); m[[paste0("nejniz_", f)]] <- paste(unique(apply(h, 2, function(x) MAP[[f]][which.min(x)])), collapse = " ") }
# Rozdíly sousedních principů u téhož člověka (průměr položek), párový t interval
S <- sapply(MAP, function(i) rowMeans(I[, i])); for (q in list(c("procedural", "merit"), c("merit", "equality"), c("equality", "needs"))) { t <- t.test(S[, q[1]], S[, q[2]], paired = TRUE)
  k <- paste0("rozdil_", q[1], "_", q[2]); m[[k]] <- round(t$estimate[[1]], 4); m[[paste0(k, "_lo")]] <- round(t$conf.int[1], 4); m[[paste0(k, "_hi")]] <- round(t$conf.int[2], 4) }
# Dvojí zásada u téhož člověka: stejná pozornost všem (14) a víc péče nejpotřebnějším (5)
m$oboji_14_a_5 <- round(mean(I$item_14 >= 5 & I$item_05 >= 5), 4); m$oboji_16_a_11 <- round(mean(I$item_16 >= 5 & I$item_11 >= 5), 4)
# Skupiny ohledů: pojmenovaná nebo vnější okolnost (4 rozvod, 17 nemoc, 18 přestup) proti potížím s učivem (9 obtížný předmět, 11 jiné úkoly)
a <- rowMeans(I[, c("item_04", "item_17", "item_18")]); b <- rowMeans(I[, c("item_09", "item_11")]); t <- t.test(a, b, paired = TRUE)
m$okolnost_prumer <- round(mean(a), 4); m$ucivo_prumer <- round(mean(b), 4); m$okolnost_ucivo_rozdil <- round(t$estimate[[1]], 4)
m$okolnost_ucivo_lo <- round(t$conf.int[1], 4); m$okolnost_ucivo_hi <- round(t$conf.int[2], 4); m$okolnost_vys_podil <- round(mean(a > b), 4)
for (w in sort(unique(d$wave))) m[[paste0("okolnost_ucivo_rozdil_", w)]] <- round(mean((a - b)[d$wave == w]), 4)
# Rok 2021, 36 položek: podíl souhlasu u ohledů na žáka
p <- D("justice_2021_pool36.csv"); m$n_2021 <- nrow(p)
N <- c(svp_tempo = 26, svp_hodnoceni = 35, nemoc = 17, rozvod = 5, pece = 6, prestup = 19, jine_ukoly = 12, obtiznost = 10, nejlepsi_prumer = 27)
for (k in names(N)) { x <- p[[sprintf("pool_%02d", N[[k]])]]; m[[paste0("souhlas_2021_", k)]] <- round(mean(x >= 5), 4); m[[paste0("prumer_2021_", k)]] <- round(mean(x), 2) }
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, TAB("07_ohledy_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
