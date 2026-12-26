#!/usr/bin/env Rscript
# Najde explorativní grafová analýza čtyři skupiny položek i v každé kohortě zvlášť? (oddíl 7.4.2)
# Spouštět z habilitace-1/analyzy: Rscript --no-init-file scripts/ega_kohorty.R [počet převzorkování] (referenční prostředí R 4.5, EGAnet 2.4.1)
# Vstup (jen čtení): data/processed/justice_final.csv. Výstup: vystupy/tabulky/07_ega_kohorty_cisla.csv. Nastavení jako v 30_network.qmd (glasso, walktrap).
# U každé kohorty: počet skupin, kolik položek leží ve skupině, v níž převažuje jejich princip, a v jakém podílu náhodných výběrů z téže kohorty vyjdou čtyři.
suppressPackageStartupMessages(library(EGAnet))
A <- as.integer(commandArgs(TRUE)); NB <- if (length(A) && !is.na(A[1])) A[1] else 1000
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]; IT <- sprintf("item_%02d", 1:26)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22), needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25)); PR <- character(26); for (f in names(MAP)) PR[MAP[[f]]] <- f
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv")); m <- list()
ega <- function(x) suppressWarnings(suppressMessages(EGA(x, model = "glasso", algorithm = "walktrap", plot.EGA = FALSE)))
prevazuje <- function(e) vapply(split(PR, e$wc), function(p) names(which.max(table(p))), "")   # princip, který v každé skupině převažuje
mimo <- function(e) which(unname(prevazuje(e)[as.character(e$wc)]) != PR)                       # položky ve skupině s jiným principem
jadra <- if (.Platform$OS.type == "unix") 2L else 1L   # dva procesy, výsledek na jejich počtu nezávisí; na serveru s mnoha jádry by jich víc zaplnilo paměť (Binder má 2 GB)
set.seed(20261225)
for (w in c(2023, 2024, 2026)) { x <- d[d$wave == w, IT]; z <- ega(x); m[[paste0("skupin_", w)]] <- z$n.dim; o <- mimo(z); m[[paste0("polozek_u_sveho_principu_", w)]] <- 26 - length(o); m[[paste0("polozka_jinde_", w)]] <- paste(o, collapse = "+")
  print(split(IT, z$wc)); radky <- replicate(NB, sample.int(nrow(x), replace = TRUE), simplify = FALSE)
  r <- unlist(parallel::mclapply(radky, function(i) tryCatch(ega(x[i, ])$n.dim, error = function(e) NA), mc.cores = jadra))
  m[[paste0("vyberu_dopocteno_", w)]] <- sum(!is.na(r)); m[[paste0("podil_ctyri_", w)]] <- round(mean(r == 4, na.rm = TRUE), 4); print(table(r, useNA = "ifany"))
  m[[paste0("nejcastejsi_pocet_", w)]] <- as.integer(names(which.max(table(r)))) }
m$prevzorkovani <- NB; o <- data.frame(metric = names(m), value = vapply(m, as.character, "")); write.csv(o, file.path(ROOT, "vystupy", "tabulky", "07_ega_kohorty_cisla.csv"), row.names = FALSE); print(o, row.names = FALSE)
