#!/usr/bin/env Rscript
# Vyjdou hlavní výsledky dotazníku stejně i bez respondentů, kterým bylo 30 a víc let? (oddíl 4.2, příloha C.7.2)
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/citlivost_vek.R (referenční prostředí R 4.5, lavaan 0.6-21, psych)
# Vstup (jen čtení): data/processed/justice_final.csv, justice_2021_clean.csv, justice_2021_pool36.csv, data/raw/forms_2021_anonymized.csv
# (rok narození z roku 2021 je jen v neveřejném exportu; bez něj se část za rok 2021 přeskočí).
# Výstup: vystupy/tabulky/07_citlivost_vek_cisla.csv. Věk = rok sběru minus rok narození, chybějící věk se nevyřazuje.
suppressPackageStartupMessages({library(lavaan); library(psych); library(GPArotation)}); options(mc.cores = 1)
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; IT <- sprintf("item_%02d", 1:26)
D <- function(f) read.csv(file.path(ROOT, "data", "processed", f), check.names = FALSE)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
CFA <- paste(sapply(names(MAP), function(f) paste(f, "=~", paste(IT[MAP[[f]]], collapse = " + "))), collapse = "\n")
d <- D("justice_final.csv"); v <- d$wave - suppressWarnings(as.integer(d$rok_narozeni)); st <- !is.na(v) & v >= 30 & v <= 70; m <- list(n = nrow(d), n_30plus = sum(st), n_bez = sum(!st))
A <- colMeans(d[, IT]); B <- colMeans(d[!st, IT]); m$polozky_max_rozdil <- round(max(abs(A - B)), 4); m$polozky_poradi <- round(cor(A, B, method = "spearman"), 4)
P <- function(x) sapply(MAP, function(i) mean(as.matrix(x[, IT[i]]))); a <- P(d); b <- P(d[!st, ]); m$principy_max_rozdil <- round(max(abs(a - b)), 4); m$principy_stejne_poradi <- identical(order(a), order(b))
for (n in names(MAP)) { m[[paste0("prumer_", n)]] <- round(a[[n]], 3); m[[paste0("prumer_bez_", n)]] <- round(b[[n]], 3); m[[paste0("prumer_30plus_", n)]] <- round(P(d[st, ])[[n]], 3) }
odhad <- function(x) suppressWarnings(cfa(CFA, data = x, ordered = IT, estimator = "WLSMV", parameterization = "theta", std.lv = TRUE))
naboje <- function(f) { l <- standardizedSolution(f); l$est.std[l$op == "=~"] }
for (w in list(2024, c(2023, 2024, 2026))) { k <- if (length(w) == 1) "2024" else "vse"; i <- d$wave %in% w; f <- odhad(d[i, IT]); g <- odhad(d[i & !st, IT])
  m[[paste0("cfa_n_bez_", k)]] <- sum(i & !st); for (q in c("cfi.robust", "rmsea.robust", "srmr")) { m[[paste0("cfa_", q, "_", k)]] <- round(fitMeasures(f, q)[[1]], 4); m[[paste0("cfa_", q, "_bez_", k)]] <- round(fitMeasures(g, q)[[1]], 4) }
  m[[paste0("cfa_naboje_max_rozdil_", k)]] <- round(max(abs(naboje(f) - naboje(g))), 4) }
raw <- file.path(ROOT, "data", "raw", "forms_2021_anonymized.csv")
if (file.exists(raw)) { p <- D("justice_2021_pool36.csv")[, sprintf("pool_%02d", 1:36)]; r <- read.csv(raw, encoding = "UTF-8", check.names = FALSE); stopifnot(nrow(p) == nrow(r), all(p$pool_01 == r[["Na začátku roku je pro mě důležité zřetelně stanovit pravidla fungování ve třídě."]]))
  v <- 2021 - suppressWarnings(as.integer(r$rok_narozeni)); st <- !is.na(v) & v >= 30 & v <= 70; p$pool_18 <- 8 - p$pool_18; POOL <- c(1, 2, 4:24, 28, 31, 36)
  C <- D("justice_2021_clean.csv"); C <- as.matrix(as.data.frame(lapply(C[, (ncol(C) - 25):ncol(C)], as.numeric))); klic <- function(M) apply(M, 1, paste, collapse = "-"); kp <- klic(as.matrix(p[, POOL])); u <- integer(0)
  for (k in klic(C)) u <- c(u, setdiff(which(kp == k), u)[1]); stopifnot(!anyNA(u), length(u) == 346); j <- sort(u[!st[u]]); m$n_2021 <- length(u); m$n_2021_bez <- length(j)
  PRI <- c("P","P","R","R","N","N","P","P","P","N","R","N","Z","Z","R","R","N","R","N","Z","Z","Z","R","P","P","N","Z","P","N","R","Z","Z","R","Z","N","P")[POOL]
  efa <- function(i) { L <- unclass(suppressWarnings(fa(p[i, POOL], nfactors = 4, fm = "minres", rotate = "oblimin", cor = "poly"))$loadings); s <- sapply(1:4, function(k) names(which.max(tapply(L[, k]^2, PRI, sum)))); stopifnot(!anyDuplicated(s)); sum(s[apply(abs(L), 1, which.max)] == PRI) }
  set.seed(2021); m$efa2021_na_svem <- efa(sort(u)); m$efa2021_na_svem_bez <- efa(j) }
# Bez neveřejných dat zůstanou v tabulce dřívější hodnoty za rok 2021
f0 <- file.path(ROOT, "vystupy", "tabulky", "07_citlivost_vek_cisla.csv"); if (!file.exists(raw) && file.exists(f0)) { h <- read.csv(f0, colClasses = "character"); h <- h[grepl("2021", h$metric), ]; m[h$metric] <- h$value }
o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, file.path(ROOT, "vystupy", "tabulky", "07_citlivost_vek_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
