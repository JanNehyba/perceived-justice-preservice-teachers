#!/usr/bin/env Rscript
# Čtyři doplňkové výpočty ke kapitolám 7 a 8 (oddíly 7.2.1, 7.3.4, 8.6 a C.7.5).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/doplnky_struktury.R (referenční prostředí R 4.5, lavaan 0.6-21)
# Vstup (jen čtení): data/processed/justice_final.csv, bidr_2023_2026.csv. Výstup: vystupy/tabulky/07_doplnky_struktury_cisla.csv.
# 1. Podíl nejvyššího stupně odpovědi podle principů (strop).
# 2. Čtyři, nebo pět dimenzí: přísná čtyřfaktorová CFA proti téže CFA, v níž tři položky o zapojení žáků (7, 23, 24) tvoří vlastní faktor.
#    Ostatní položky zůstávají u svého principu, takže se modely liší jen tímto faktorem. Shoda, test rozdílu, korelace obou faktorů.
# 3. Sebeklamání skórované podle počtu krajních odpovědí (stupně 6 a 7) místo průměru: korelace s faktorovými skóry (jako v 30_network.qmd).
# 4. Zůstává vyšší hodnocení postupů v kohortě 2026, když se vezme v úvahu pohlaví, pedagogická zkušenost a obor?
suppressPackageStartupMessages(library(lavaan))
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; P <- function(f) file.path(ROOT, "data", "processed", f)
IT <- sprintf("item_%02d", 1:26); MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
d <- read.csv(P("justice_final.csv")); m <- list()
for (f in names(MAP)) m[[paste0("podil_nejvyssiho_stupne_", f)]] <- round(mean(d[, IT[MAP[[f]]]] == 7), 4)
syn <- function(M) paste(sapply(names(M), function(f) paste(f, "=~", paste(IT[M[[f]]], collapse = " + "))), collapse = "\n")
M5 <- c(list(postupy = c(1,2,6,8,26), zapojeni = c(7,23,24)), MAP[-1])
odhad <- function(M, x) suppressWarnings(cfa(syn(M), data = x, ordered = IT, estimator = "WLSMV", parameterization = "theta", std.lv = TRUE))
for (w in c(2024, 2026)) { x <- d[d$wave == w, IT]; a <- odhad(MAP, x); b <- odhad(M5, x); stopifnot(lavInspect(a, "converged"), lavInspect(b, "converged"))
  m[[paste0("cfi_4_", w)]] <- sprintf("%.3f", fitMeasures(a, "cfi.robust")); m[[paste0("cfi_5_", w)]] <- sprintf("%.3f", fitMeasures(b, "cfi.robust"))
  t <- suppressWarnings(lavTestLRT(a, b)); m[[paste0("test_chi_", w)]] <- round(t[2, "Chisq diff"], 2); m[[paste0("test_df_", w)]] <- t[2, "Df diff"]; m[[paste0("test_p_", w)]] <- signif(t[2, "Pr(>Chisq)"], 3)
  m[[paste0("r_postupy_zapojeni_", w)]] <- round(lavInspect(b, "cor.lv")["postupy", "zapojeni"], 3) }
fs <- as.data.frame(lavPredict(odhad(MAP, d[, IT]))); b <- read.csv(P("bidr_2023_2026.csv")); stopifnot(all(b$resp_id == d$resp_id))
B <- as.matrix(b[, sprintf("bidr_%02d", 1:19)]); R <- c(2,4,6,8,10,12,14,16,19); B[, R] <- 8 - B[, R]
for (f in names(MAP)) { m[[paste0("r_prumer_", f)]] <- round(cor(fs[[f]], rowMeans(B)), 3); m[[paste0("r_krajni_", f)]] <- round(cor(fs[[f]], rowSums(B >= 6)), 3) }
d$y <- rowMeans(d[, IT[MAP$procedural]]); d$w <- factor(d$wave)
for (z in list(list("bez", y ~ w), list("se_slozenim", y ~ w + pohlavi + zkusenost + factor(obor1)))) { g <- lm(z[[2]], d); k <- confint(g)["w2026", ]
  m[[paste0("kohorta2026_", z[[1]])]] <- round(coef(g)[["w2026"]], 4); m[[paste0("kohorta2026_", z[[1]], "_lo")]] <- round(k[[1]], 4); m[[paste0("kohorta2026_", z[[1]], "_hi")]] <- round(k[[2]], 4) }
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, file.path(ROOT, "vystupy", "tabulky", "07_doplnky_struktury_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
