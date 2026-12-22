# Kam připadly položky 22 a 26 při převzorkování sítě (bootEGA, 1000 opakování; oddíl 7.4.2 knihy).
# Vstup: cache/bootEGA_1000.rds z notebooku 30_network.qmd (seed 744). Výstup: vystupy/tabulky/07_network_itemstability_dimenze.csv
# Spouštět z habilitace-1/analyzy: Rscript scripts/stabilita_polozek_dimenze.R
b <- readRDS("cache/bootEGA_1000.rds")
m <- b$stability$item.stability$item.stability$all.dimensions
# Komunita se pojmenuje podle principu položek, které v ní zůstaly vždy (1 procedurální, 3 rovnost, 4 potřeby, 19 zásluhy).
kotva <- c(proceduralni = "item_01", rovnost = "item_03", potreby = "item_04", zasluhy = "item_19")
k <- sapply(kotva, function(i) which.max(m[i, ])); stopifnot(!anyDuplicated(k))
r <- data.frame(polozka = rownames(m), round(m[, k], 3)); names(r)[-1] <- names(kotva)
r$jinam <- round(1 - rowSums(r[, -1]), 3)
write.csv(r, file.path("..", "vystupy", "tabulky", "07_network_itemstability_dimenze.csv"), row.names = FALSE)
print(r[c(22, 26), ])
