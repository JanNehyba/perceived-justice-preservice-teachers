#!/usr/bin/env Rscript
# Obrázek 4.1 — výzkum na časové ose: dva proudy, kohorty 2019-2026, tři stupně srovnatelnosti,
# hranice stupnice 2022|2023. Manuál: kniha/GRAFICKY-MANUAL.md. Kreslí se v šířce sazby, písmo 8 až 9 bodů (APA 7).
# Velikosti vzorků se čtou z manifestů čísel (vystupy/tabulky/*_cisla.csv), nikdy natvrdo.
# Výstup: 04_tri_stupne-cs.png/.pdf (kniha, česky) a 04_tri_stupne.png/.pdf (anglicky, companion).
suppressPackageStartupMessages(library(ggplot2))
SCR <- Filter(dir.exists, c("../scripts", "analyzy/scripts", "scripts"))[1]
source(file.path(SCR, "theme_book.R"))
FIG <- normalizePath(file.path(SCR, "..", "..", "vystupy", "obrazky"))
TAB <- normalizePath(file.path(SCR, "..", "..", "vystupy", "tabulky"))

man <- function(file, key) {
  m <- read.csv(file.path(TAB, file), colClasses = "character")
  v <- m$value[m$metric == key]
  if (length(v) != 1) stop("manifest ", file, ": klíč ", key, " chybí")
  v
}
N <- c(vinety = man("05_cisla.csv", "n_total"), y2020 = man("08_cisla.csv", "n_2020"),
       y2021 = man("06_cisla.csv", "n_2021_pool36_raw"), y2022 = man("08_cisla.csv", "n_2022"),
       y2023 = man("07_cisla.csv", "n_2023"), y2024 = man("07_cisla.csv", "n_2024"),
       y2026 = man("07_cisla.csv", "n_2026"), pooled = man("07_cisla.csv", "n_total"))
nn <- function(k) sprintf("italic(n)*' = %s'", N[[k]])   # n kurzívou (APA 7)

TXT <- list(
  cs = list(
    coh = list(c("pilotní", "verze 1"), c(nn("y2020"), "pilotní", "verze 2"), c(nn("y2021"), "výchozí", "soubor", "položek"),
               c(nn("y2022"), "26", "položek", "+ BIDR"), c(nn("y2023"), "finální", "nástroj"),
               c(nn("y2024"), "finální", "nástroj"), c(nn("y2026"), "finální", "nástroj")),
    bands = c("Stupeň 3\ndoplňkové\nsrovnání", "Stupeň 2\njen struktura", "Stupeň 1\ntest invariance a latentní průměry"),
    boundary = "Hranice srovnatelnosti: stupnice se změnila ze souhlasu na spravedlnost",
    rady = c("Viněty", "Dotazník"), vign = c("6 vesnic", nn("vinety")),
    pooled = sprintf("'sloučeno '*italic(n)*' = %s (studie 3)'", N[["pooled"]]), out = "04_tri_stupne-cs.png"),
  en = list(
    coh = list(c("pilot", "version 1"), c(nn("y2020"), "pilot", "version 2"), c(nn("y2021"), "item", "pool"),
               c(nn("y2022"), "26 items", "+ BIDR"), c(nn("y2023"), "final", "instrument"),
               c(nn("y2024"), "final", "instrument"), c(nn("y2026"), "final", "instrument")),
    bands = c("Tier 3\nconfigural only", "Tier 2\nstructure only", "Tier 1\nfull invariance and latent means"),
    boundary = "Comparability boundary: scale changed from agreement to fairness",
    rady = c("Vignettes", "Questionnaire"), vign = c("6 villages", nn("vinety")),
    pooled = sprintf("'pooled '*italic(n)*' = %s (Study 3)'", N[["pooled"]]), out = "04_tri_stupne.png"))

ROK <- c(2019:2024, 2026); W <- 0.45                       # polovina šířky rámečku v letech
VYPLN <- c("#FFFFFF", GREY_FILL, "#FFD9B8", "#FFD9B8", MUNI_BLUE, MUNI_BLUE, MUNI_BLUE)
OKRAJ <- c("#6E6E6E", "#6E6E6E", PED_ORANGE, PED_ORANGE, MUNI_BLUE, MUNI_BLUE, MUNI_BLUE)
PISMO <- c(rep("black", 4), rep("white", 3))
RADEK <- 0.155                                              # výška řádku textu v jednotkách osy y
radky <- function(x, y, txt, barva) data.frame(x = x, barva = barva,
  y = y + (length(txt) - 1) / 2 * RADEK - (seq_along(txt) - 1) * RADEK,
  t = txt, vzorec = grepl("^italic", txt))

make_fig <- function(L) {
  QY <- 1.05; VY <- 2.55; H <- 0.36
  pasy <- data.frame(xmin = c(2019.53, 2020.53, 2022.53), xmax = c(2020.47, 2022.47, 2026.47),
                     lab = L$bands, f = c(GREY_FILL, "#FFF0E3", "#E6E9FB"))
  box <- data.frame(x = ROK, f = VYPLN, o = OKRAJ)
  txt <- do.call(rbind, lapply(seq_along(ROK), function(i) radky(ROK[i], QY, L$coh[[i]], PISMO[i])))
  txt <- rbind(txt, radky(2019, VY, L$vign, "black"))
  ggplot() +
    geom_rect(data = pasy, aes(xmin = xmin, xmax = xmax, fill = f), ymin = QY - H - 0.09, ymax = QY + H + 0.66) +
    geom_text(data = pasy, aes(x = (xmin + xmax) / 2, label = lab), y = QY + H + 0.35, size = BOD(8), fontface = "bold", lineheight = .95) +
    geom_rect(data = box, aes(xmin = x - W, xmax = x + W, fill = f, colour = o), ymin = QY - H, ymax = QY + H, linewidth = .5) +
    annotate("rect", xmin = 2019 - W, xmax = 2019 + W, ymin = VY - 0.23, ymax = VY + 0.23, fill = "white", colour = MU_GREEN, linewidth = .6) +
    geom_text(data = txt[!txt$vzorec, ], aes(x, y, label = t, colour = barva), size = BOD(8)) +
    geom_text(data = txt[txt$vzorec, ], aes(x, y, label = t, colour = barva), size = BOD(8), parse = TRUE) +
    annotate("segment", x = 2022.5, xend = 2022.5, y = 0.12, yend = 2.98, linetype = "dashed", colour = MU_RED, linewidth = .6) +
    annotate("text", x = 2022.5, y = 3.08, label = L$boundary, colour = "#C00000", size = BOD(8.5), fontface = "bold") +
    annotate("segment", x = 2022.6, xend = 2026.44, y = QY - H - 0.2, yend = QY - H - 0.2, colour = MUNI_BLUE, linewidth = .8) +
    annotate("text", x = 2024.55, y = QY - H - 0.34, label = L$pooled, parse = TRUE, colour = MUNI_BLUE, size = BOD(8.5)) +
    scale_fill_identity() + scale_colour_identity() +
    scale_x_continuous(breaks = 2019:2026, limits = c(2018.5, 2026.6), expand = c(0, 0)) +
    scale_y_continuous(breaks = c(VY, QY), labels = L$rady, limits = c(0.12, 3.18), expand = c(0, 0)) +
    labs(x = NULL, y = NULL) + theme_book() +
    theme(panel.grid = element_blank(), axis.line.x = element_line(colour = "black", linewidth = .4),
          axis.ticks.x = element_line(colour = "black", linewidth = .4), axis.text.x = element_text(size = 9), axis.text.y = element_text(size = 9))
}
for (lang in names(TXT)) {
  save_book_fig(file.path(FIG, TXT[[lang]]$out), make_fig(TXT[[lang]]), height = 3.5)
  cat("written:", TXT[[lang]]$out, "\n")
}
