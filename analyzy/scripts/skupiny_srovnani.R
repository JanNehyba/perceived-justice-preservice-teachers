#!/usr/bin/env Rscript
# Hodnotí jinak ženy a muži a studenti s pedagogickou zkušeností a bez ní? (oddíl 8.2.2, příloha C.7)
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/skupiny_srovnani.R (referenční prostředí R 4.5, lavaan 0.6-21)
# Vstup (jen čtení): data/processed/justice_final.csv. Výstup: vystupy/tabulky/08_skupiny.csv, 08_skupiny_cisla.csv.
# 1. Srovnatelnost měření: čtyřfaktorová CFA (MLR jako v 8.2.1), konfigurální, metrický a skalární krok, změna robustního CFI.
# 2. Rozdíl průměru položek každého principu: Welchův interval, standardizovaný rozdíl d (společná směrodatná odchylka). Holm na osm srovnání.
suppressPackageStartupMessages(library(lavaan))
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; TAB <- function(f) file.path(ROOT, "vystupy", "tabulky", f)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv")); it <- function(i) sprintf("item_%02d", i)
d$g_pohlavi <- ifelse(d$pohlavi == "Žena", "a", "b"); d$g_zkusenost <- ifelse(as.character(d$zkusenost) %in% c("True", "TRUE"), "a", "b")
MOD <- paste(sapply(names(MAP), function(f) paste(f, "=~", paste(it(MAP[[f]]), collapse = " + "))), collapse = "\n"); m <- list()
for (g in c("pohlavi", "zkusenost")) {
  G <- paste0("g_", g); m[[paste0(g, "_n_a")]] <- sum(d[[G]] == "a"); m[[paste0(g, "_n_b")]] <- sum(d[[G]] == "b")
  F <- lapply(list(NULL, "loadings", c("loadings", "intercepts")), function(e) if (is.null(e)) cfa(MOD, d, group = G, estimator = "MLR", std.lv = TRUE, meanstructure = TRUE) else
    cfa(MOD, d, group = G, estimator = "MLR", std.lv = TRUE, meanstructure = TRUE, group.equal = e))
  c0 <- sapply(F, function(f) fitMeasures(f, "cfi.robust")); m[[paste0(g, "_cfi")]] <- paste(round(c0, 4), collapse = " ")
  m[[paste0(g, "_dcfi_metric")]] <- round(c0[2] - c0[1], 4); m[[paste0(g, "_dcfi_scalar")]] <- round(c0[3] - c0[2], 4)
}
R <- do.call(rbind, lapply(c("pohlavi", "zkusenost"), function(g) do.call(rbind, lapply(names(MAP), function(f) {
  s <- rowMeans(d[, it(MAP[[f]])]); a <- s[d[[paste0("g_", g)]] == "a"]; b <- s[d[[paste0("g_", g)]] == "b"]; t <- t.test(a, b)
  sp <- sqrt(((length(a) - 1) * var(a) + (length(b) - 1) * var(b)) / (length(a) + length(b) - 2))
  data.frame(skupina = g, princip = f, prumer_a = mean(a), prumer_b = mean(b), rozdil = mean(a) - mean(b), lo = t$conf.int[1], hi = t$conf.int[2], d = (mean(a) - mean(b)) / sp, p = t$p.value) }))))
R$p_holm <- p.adjust(R$p, "holm"); num <- sapply(R, is.numeric); R[num] <- lapply(R[num], round, 4)
write.csv(R, TAB("08_skupiny.csv"), row.names = FALSE); print(R)
z <- subset(R, skupina == "zkusenost"); m$zkusenost_rozdil_min <- min(z$rozdil); m$zkusenost_rozdil_max <- max(z$rozdil); m$zkusenost_nejkrajnejsi_mez <- max(abs(c(z$lo, z$hi)))
# Čím je rozdíl žen a mužů u postupů: rozdíly jednotlivých položek
x <- sapply(MAP$procedural, function(i) mean(d[[it(i)]][d$g_pohlavi == "a"]) - mean(d[[it(i)]][d$g_pohlavi == "b"])); m$pohlavi_postupy_polozky <- paste(sprintf("%d: %.2f", MAP$procedural, x), collapse = "; ")
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, TAB("08_skupiny_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
