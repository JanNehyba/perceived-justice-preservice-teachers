#!/usr/bin/env Rscript
# Podle čeho se v roce 2021 vybralo 26 z 36 položek (oddíl 6.4 knihy).
# Explorativní faktorová analýza celého výchozího souboru 36 položek na týchž 346 odpovědích, z nichž vychází publikovaná
# analýza: polychorické korelace, čtyři faktory, minres, rotace oblimin (jako v notebooku EFA_justice2021_public.ipynb).
# Odpovědi publikované analýzy se ve výchozím souboru (433 osob) dohledají podle shody 26 položek.
# Spouštět z analyzy/: Rscript --no-init-file scripts/efa2021_vyber36.R
# Vstup: data/processed/justice_2021_pool36.csv, justice_2021_clean.csv, item_map_full.csv.
# Výstup: vystupy/tabulky/06_vyber36_naboje.csv (náboje 36 položek) a 06_vyber36_cisla.csv (metric,value).
suppressPackageStartupMessages({library(psych); library(GPArotation)})
options(mc.cores = 1); set.seed(2021)
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]
PROC <- file.path(ROOT, "data", "processed"); TAB <- file.path(ROOT, "vystupy", "tabulky")
P <- read.csv(file.path(PROC, "justice_2021_pool36.csv"))[, sprintf("pool_%02d", 1:36)]
C <- read.csv(file.path(PROC, "justice_2021_clean.csv"), check.names = FALSE)
C <- as.matrix(as.data.frame(lapply(C[, (ncol(C) - 25):ncol(C)], as.numeric)))
POOL <- c(1, 2, 4:24, 28, 31, 36)                      # čísla 26 publikovaných položek ve výchozím souboru
stopifnot(length(POOL) == 26, setequal(POOL, read.csv(file.path(PROC, "item_map_full.csv"))$pool2021_id))
P18 <- P; P18$pool_18 <- 8 - P$pool_18                 # položka 18 je obrácená, v publikovaných datech už překódovaná
klic <- function(M) apply(M, 1, paste, collapse = "-")
kp <- klic(as.matrix(P18[, POOL])); kc <- klic(C); pouzite <- integer(0)
for (k in kc) { i <- setdiff(which(kp == k), pouzite)[1]; stopifnot(!is.na(i)); pouzite <- c(pouzite, i) }
X <- P18[sort(pouzite), ]; stopifnot(nrow(X) == 346)
PRI <- c("P","P","R","R","N","N","P","P","P","N","R","N","Z","Z","R","R","N","R","N","Z","Z","Z","R","P","P","N","Z","P","N","R","Z","Z","R","Z","N","P")
f <- suppressWarnings(fa(X, nfactors = 4, fm = "minres", rotate = "oblimin", cor = "poly"))
L <- unclass(f$loadings); nej <- apply(abs(L), 1, max); kde <- apply(abs(L), 1, which.max)
nazev <- sapply(1:4, function(k) names(which.max(tapply(L[, k]^2, PRI, sum)))); stopifnot(!anyDuplicated(nazev))
r <- data.frame(polozka_2021 = 1:36, princip = PRI, ponechana = 1:36 %in% POOL, nejsilnejsi_naboj = round(nej, 3),
                na_faktoru = nazev[kde], svuj_faktor = nazev[kde] == PRI)
write.csv(r, file.path(TAB, "06_vyber36_naboje.csv"), row.names = FALSE)
v <- c(n = nrow(X), ponechane_na_svem = sum(r$svuj_faktor[r$ponechana]), vyrazene = sum(!r$ponechana),
       vyrazene_na_jinem = sum(!r$svuj_faktor[!r$ponechana]), ponechane_pod_040 = sum(r$nejsilnejsi_naboj[r$ponechana] < .40),
       vyrazene_pod_040 = sum(r$nejsilnejsi_naboj[!r$ponechana] < .40))
write.csv(data.frame(metric = names(v), value = v), file.path(TAB, "06_vyber36_cisla.csv"), row.names = FALSE)
print(v); print(r[!r$ponechana | r$nejsilnejsi_naboj < .40, ], row.names = FALSE)
