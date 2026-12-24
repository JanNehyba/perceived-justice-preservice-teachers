#!/usr/bin/env Rscript
# Sítě položek (kniha/GRAFICKY-MANUAL.md, theme_book.R):
#  - 07_network_dvoupanel.png (obrázek 7.2): tatáž sloučená síť dvakrát, A: principy, podle nichž byl dotazník
#    sestaven, B: komunity EGA. Odhad stejný jako v 30_network.qmd (EBICglasso, cor_auto, gamma = 0,5, n = 744).
#  - 07_network_tripanel.png (obrázek C.1): sítě kohort 2023, 2024 a 2026 se společným rozmístěním (averageLayout).
# Žádná nová čísla: obrázky jen zobrazují odhady. Kreslí se v šířce sazby, čísla v uzlech 8 bodů (APA 7).
# Spuštění z analyzy/: Rscript scripts/fig_07_networks.R cs   (bez argumentu anglicky pro companion)
suppressPackageStartupMessages({library(bootnet); library(qgraph); library(EGAnet); library(ggplot2)})
SCR <- Filter(dir.exists, c("../scripts", "analyzy/scripts", "scripts"))[1]
source(file.path(SCR, "theme_book.R"))
ROOT <- normalizePath(file.path(SCR, "..", ".."))
FIG <- file.path(ROOT, "vystupy", "obrazky")
ARGS <- commandArgs(trailingOnly = TRUE)
CS <- length(ARGS) >= 1 && ARGS[1] == "cs"
SUF <- if (CS) "-cs" else ""
GRP <- if (CS) c("Procedurální spravedlnost", "Rovnost", "Potřeby", "Zásluhy") else c("Procedural", "Equality", "Needs", "Merit")
T_AB <- if (CS) c("A. Principy, podle nichž byl dotazník sestaven", "B. Skupiny nalezené v datech") else c("A. A priori principles", "B. EGA communities")
ZNAM <- if (CS) c("Kladný vztah", "Záporný vztah") else c("Positive relation", "Negative relation")

d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv"))
items <- sprintf("item_%02d", 1:26)
X <- d[, items]
MAP <- list(c(1,2,6,7,8,23,24,26), c(3,10,14,15,16,22), c(4,5,9,11,17,18), c(12,13,19,20,21,25))
apriori <- integer(26); for (k in seq_along(MAP)) apriori[MAP[[k]]] <- k

sit <- function(D) estimateNetwork(D, default = "EBICglasso", corMethod = "cor_auto", tuning = 0.5)$graph
W <- sit(X)
ega <- EGA(X, model = "glasso", algorithm = "walktrap", plot.EGA = FALSE)
# komunita dostane barvu principu, k němuž patří většina jejích položek
ega_grp <- as.integer(ave(apriori, ega$wc, FUN = function(v) as.integer(names(which.max(table(v))))))
cat("položky v jiné skupině než podle návrhu:", which(ega_grp != apriori), "\n")

rozmisteni <- function(L) { L <- apply(L, 2, function(v) (v - min(v)) / diff(range(v))); data.frame(id = 1:26, x = L[, 1], y = L[, 2]) }
hrany <- function(W, L) {
  e <- which(upper.tri(W) & W != 0, arr.ind = TRUE)
  data.frame(x = L$x[e[, 1]], y = L$y[e[, 1]], xend = L$x[e[, 2]], yend = L$y[e[, 2]], w = W[e])
}
kresli <- function(E, U, ncol, vyska, soubor, legenda_uvnitr = FALSE) {
  E <- E[order(abs(E$w)), ]; E$znam <- factor(ifelse(E$w > 0, ZNAM[1], ZNAM[2]), levels = ZNAM)
  U$grp <- factor(GRP[U$g], levels = GRP)
  p <- ggplot() +
    geom_segment(data = E, aes(x, y, xend = xend, yend = yend, colour = znam, linetype = znam, linewidth = abs(w), alpha = abs(w)), lineend = "round") +
    geom_point(data = U, aes(x, y, fill = grp, shape = grp, size = grp), colour = "white", stroke = .5) +
    geom_text(data = U, aes(x, y, label = id), colour = ifelse(U$g %in% c(1, 4), "white", "black"), size = BOD(8)) +
    facet_wrap(vars(panel), ncol = ncol) +
    scale_colour_manual(values = setNames(c("#5A5AE8", MU_RED), ZNAM), name = NULL) +
    scale_linetype_manual(values = setNames(c("solid", "42"), ZNAM), name = NULL) +
    scale_linewidth_continuous(range = c(.15, 2.2), guide = "none") + scale_alpha_continuous(range = c(.25, 1), guide = "none") +
    scale_fill_manual(values = setNames(c(MUNI_BLUE, PED_ORANGE, MU_GREEN, MU_PURPLE), GRP), name = NULL) +
    scale_shape_manual(values = setNames(c(21, 22, 23, 24), GRP), name = NULL) +
    scale_size_manual(values = setNames(c(5.4, 5.2, 5.4, 6), GRP), guide = "none") +
    scale_x_continuous(expand = expansion(add = .07)) + scale_y_continuous(expand = expansion(add = .07)) +
    guides(fill = guide_legend(order = 1, nrow = 1, override.aes = list(size = 4)), shape = guide_legend(order = 1, nrow = 1),
           colour = guide_legend(order = 2, nrow = 1, override.aes = list(linewidth = 1.1)), linetype = guide_legend(order = 2, nrow = 1)) +
    labs(x = NULL, y = NULL) + theme_book() +
    theme(panel.grid = element_blank(), panel.grid.major.y = element_blank(), axis.text = element_blank(),
          strip.text = element_text(hjust = 0, size = 9), legend.position = "bottom", legend.box = "vertical",
          legend.spacing.y = unit(-4, "pt"), legend.key.spacing.x = unit(14, "pt"), legend.key.width = unit(20, "pt"), legend.text = element_text(margin = margin(0, 0, 0, 3)), legend.margin = margin(1, 0, 1, 0), panel.spacing = unit(8, "pt"))
  # tři kohorty: legenda ve volném čtvrtém poli
  if (legenda_uvnitr) p <- p + theme(legend.position = "inside", legend.position.inside = c(.77, .24), legend.box.just = "left", legend.spacing.y = unit(2, "pt")) +
    guides(fill = guide_legend(order = 1, ncol = 1, override.aes = list(size = 4)), shape = guide_legend(order = 1, ncol = 1),
           colour = guide_legend(order = 2, ncol = 1, override.aes = list(linewidth = 1.1)), linetype = guide_legend(order = 2, ncol = 1))
  save_book_fig(file.path(FIG, soubor), p, height = vyska)
  cat("written:", soubor, "\n")
}

# --- obrázek 7.2 ---------------------------------------------------------------
L <- rozmisteni(qgraph::averageLayout(W)); E <- hrany(W, L)
kresli(rbind(transform(E, panel = T_AB[1]), transform(E, panel = T_AB[2])),
       rbind(transform(L, g = apriori, panel = T_AB[1]), transform(L, g = ega_grp, panel = T_AB[2])),
       2, 3.75, paste0("07_network_dvoupanel", SUF, ".png"))

# --- obrázek C.1 ----------------------------------------------------------------
vlny <- as.character(sort(unique(d$wave)))
site <- lapply(vlny, function(w) sit(d[as.character(d$wave) == w, items]))
L3 <- rozmisteni(qgraph::averageLayout(site))
naz <- sprintf(if (CS) "Kohorta %s" else "Cohort %s", vlny)
kresli(do.call(rbind, Map(function(W, p) transform(hrany(W, L3), panel = p), site, naz)),
       do.call(rbind, lapply(naz, function(p) transform(L3, g = apriori, panel = p))),
       2, 6.1, paste0("07_network_tripanel", SUF, ".png"), legenda_uvnitr = TRUE)
