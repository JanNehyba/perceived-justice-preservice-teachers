#!/usr/bin/env Rscript
# Proč modely odpovídají datům slabě a proč na kohortě 2026 ještě slaběji (oddíly 7.3.2 a 7.3.4).
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/shoda_velikost_vzorku.R [počet výběrů CFA] [počet výběrů ESEM]
# (referenční prostředí R 4.5, lavaan 0.6-21). Vstup (jen čtení): data/processed/justice_final.csv. Výstup: vystupy/tabulky/07_velikost_vzorku_cisla.csv.
# 1. Rozptýlená neshoda: reziduální korelace přísné čtyřfaktorové CFA (2024), podíl nad 0,10 celkem a u jednotlivých položek.
# 2. Z kohorty 2024 (n = 333) se opakovaně náhodně vybere 164 lidí, tedy tolik, kolik má kohorta 2026, a spočítá se táž CFA a ESEM.
suppressPackageStartupMessages(library(lavaan))
A <- as.integer(commandArgs(TRUE)); NC <- if (length(A) >= 1 && !is.na(A[1])) A[1] else 500; NE <- if (length(A) >= 2 && !is.na(A[2])) A[2] else 200
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; IT <- sprintf("item_%02d", 1:26)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
CFA <- paste(sapply(names(MAP), function(f) paste(f, "=~", paste(IT[MAP[[f]]], collapse = " + "))), collapse = "\n")
ESEM <- paste(sapply(1:4, function(j) paste0('efa("e1")*F', j, " =~ ", paste(IT, collapse = " + "))), collapse = "\n")
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv")); W <- list(`2024` = d[d$wave == 2024, IT], `2026` = d[d$wave == 2026, IT])
odhad <- function(mod, x, ...) tryCatch(suppressWarnings(cfa(mod, data = x, ordered = IT, estimator = "WLSMV", parameterization = "theta", std.lv = TRUE, ...)), error = function(e) NULL)
cfi <- function(f) if (is.null(f) || !lavInspect(f, "converged")) NA else tryCatch(unname(suppressWarnings(fitMeasures(f, "cfi.robust"))), error = function(e) NA)
m <- list(); f24 <- odhad(CFA, W[["2024"]]); r <- lavResiduals(f24, type = "cor.bollen")$cov; r <- r[IT, IT]; u <- abs(r[lower.tri(r)])
m$residua_n_dvojic <- length(u); m$residua_podil_nad_010 <- round(mean(u > .10), 4); m$residua_podil_nad_020 <- round(mean(u > .20), 4)
z <- sapply(IT, function(i) mean(abs(r[i, setdiff(IT, i)]) > .10)); m$residua_polozka_min <- round(min(z), 4); m$residua_polozka_max <- round(max(z), 4)
m$residua_polozka_nejvic <- paste(sprintf("%s %.2f", sub("item_", "", names(sort(-z))[1:5]), sort(z, decreasing = TRUE)[1:5]), collapse = "; ")
m$cfa_2024 <- round(cfi(f24), 4); m$cfa_2026 <- round(cfi(odhad(CFA, W[["2026"]])), 4)
m$esem_2024 <- round(cfi(odhad(ESEM, W[["2024"]], rotation = "geomin")), 4); m$esem_2026 <- round(cfi(odhad(ESEM, W[["2026"]], rotation = "geomin")), 4)
set.seed(20261225); V <- lapply(seq_len(max(NC, NE)), function(i) sample.int(nrow(W[["2024"]]), nrow(W[["2026"]])))
for (q in c("cfa", "esem")) { t0 <- Sys.time(); k <- if (q == "cfa") NC else NE
  s <- vapply(V[seq_len(k)], function(i) { x <- W[["2024"]][i, ]; cfi(if (q == "cfa") odhad(CFA, x) else odhad(ESEM, x, rotation = "geomin")) }, 0)
  m[[paste0(q, "_vyberu")]] <- k; m[[paste0(q, "_vyberu_dopocteno")]] <- sum(!is.na(s)); s <- s[!is.na(s)]
  m[[paste0(q, "_vyber_prumer")]] <- round(mean(s), 4); m[[paste0(q, "_vyber_lo")]] <- round(quantile(s, .025)[[1]], 4); m[[paste0(q, "_vyber_hi")]] <- round(quantile(s, .975)[[1]], 4)
  m[[paste0(q, "_vyber_podil_pod_2026")]] <- round(mean(s <= m[[paste0(q, "_2026")]]), 4); message(q, ": ", round(as.numeric(Sys.time() - t0, units = "mins"), 1), " min") }
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, file.path(ROOT, "vystupy", "tabulky", "07_velikost_vzorku_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
