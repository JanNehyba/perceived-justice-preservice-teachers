#!/usr/bin/env Rscript
# Cronbachova alfa čtyř subškál ve všech kohortách kromě pilotní (tabulka 8.4 knihy).
#
# Spouštět z analyzy/:  Rscript --no-init-file scripts/alfa_kohorty.R
# Vstup: data/processed (jen čtení). Výstup: vystupy/tabulky/08_alfa_kohorty.csv.
#
# Alfa patří k prostému součtu bodů. Data se připravují stejně jako v notebooku 40_crosswave.qmd
# (oddíl Tier 2 a omega-traj): položky z roku 2021 se řadí k finálnímu číslování přes pool2021_id
# a položka 16 se v letech 2021 a 2022 překóduje 8 - x, protože měla ještě obrácené znění.
suppressPackageStartupMessages(library(psych))

find_root <- function() {
  for (p in c(".", "..", "../..")) if (dir.exists(file.path(p, "data/processed"))) return(normalizePath(p))
  stop("root not found")
}
ROOT <- find_root()
PROC <- file.path(ROOT, "data", "processed")
TAB  <- file.path(ROOT, "vystupy", "tabulky")

ITEMS <- sprintf("item_%02d", 1:26)
MAP <- list(
  procedural = sprintf("item_%02d", c(1,2,6,7,8,23,24,26)),
  equality   = sprintf("item_%02d", c(3,10,14,15,16,22)),
  needs      = sprintf("item_%02d", c(4,5,9,11,17,18)),
  merit      = sprintf("item_%02d", c(12,13,19,20,21,25)))

imf <- read.csv(file.path(PROC, "item_map_full.csv"), stringsAsFactors = FALSE)
imf <- imf[match(ITEMS, sprintf("item_%02d", as.integer(imf$item_id_final))), ]
pool <- read.csv(file.path(PROC, "justice_2021_pool36.csv"), check.names = FALSE)
X21 <- pool[, sprintf("pool_%02d", as.integer(imf$pool2021_id))]; names(X21) <- ITEMS
X21 <- X21[complete.cases(X21), ]; X21$item_16 <- 8 - X21$item_16
X22 <- read.csv(file.path(PROC, "justice_2022_clean.csv"))[, ITEMS]
X22 <- X22[complete.cases(X22), ]; X22$item_16 <- 8 - X22$item_16
d <- read.csv(file.path(PROC, "justice_final.csv"))

SETS <- list("2021" = X21, "2022" = X22, "2023" = d[d$wave == 2023, ITEMS],
             "2024" = d[d$wave == 2024, ITEMS], "2026" = d[d$wave == 2026, ITEMS])
stopifnot(identical(unname(sapply(SETS, nrow)), c(433L, 263L, 247L, 333L, 164L)))

a <- function(X, it) round(suppressWarnings(psych::alpha(X[, it], check.keys = FALSE)$total$raw_alpha), 3)
tab <- data.frame(wave = names(SETS), n = sapply(SETS, nrow),
                  t(sapply(SETS, function(X) sapply(MAP, function(it) a(X, it)))))

# Kontrola: vlny 2024 a 2026 musí souhlasit s 07_reliabilita_kompozit_cisla.csv.
ref <- read.csv(file.path(TAB, "07_reliabilita_kompozit_cisla.csv"))
for (vv in c("24", "26")) {
  r <- as.numeric(ref$value[match(paste0("alpha", vv, "_", c("proc", "equal", "needs", "merit")), ref$metric)])
  stopifnot(max(abs(r - unlist(tab[tab$wave == paste0("20", vv), names(MAP)]))) < 1e-9)
}
print(tab, row.names = FALSE)
write.csv(tab, file.path(TAB, "08_alfa_kohorty.csv"), row.names = FALSE)
