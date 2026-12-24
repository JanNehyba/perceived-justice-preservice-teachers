#!/usr/bin/env Rscript
# Figura kap. 7: průměrné hodnocení 26 položek finálního dotazníku podle principů
# (kohorty 2023, 2024 a 2026 dohromady, n = 744). Tečka = průměr, čára = prostředních 80 %
# odpovědí (10. až 90. percentil; na rozdíl od průměru ± SD nepřesahuje stupnici 1-7).
# Styl a pevné barvy principů: kniha/GRAFICKY-MANUAL.md (theme_book.R).
# Spuštění z analyzy/: Rscript --no-init-file scripts/fig_07_prumery.R
SCR <- Filter(dir.exists, c("../scripts", "analyzy/scripts", "scripts"))[1]
source(file.path(SCR, "theme_book.R"))
ROOT <- normalizePath(file.path(SCR, "..", ".."))
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv"), encoding = "UTF-8")
POPIS <- c(
  `1` = "stanovit na začátku roku jasná pravidla", `2` = "vysvětlit, na co klade důraz při ústním zkoušení",
  `6` = "předem říct, jak řeší konflikty ve třídě", `7` = "nabídnout konzultaci k vyhodnocení písemky",
  `8` = "předem oznámit kritéria písemných prací", `23` = "vysvětlit, jak si dávat vrstevnickou zpětnou vazbu",
  `24` = "nechat žáky spoluvytvářet pravidla chování", `26` = "mít jasná kritéria hodnocení",
  `3` = "stejně času každému při ústní zkoušce", `10` = "stejná pozornost problémům každého žáka",
  `14` = "stejná pozornost všem žákům", `15` = "stejná kritéria při hodnocení chování",
  `16` = "zacházet se všemi stejně", `22` = "vyvolávat všechny stejně pravidelně",
  `4` = "zohlednit obtížnou životní situaci", `5` = "víc péče tomu, kdo ji nejvíc potřebuje",
  `9` = "zohlednit, že je předmět pro žáka obtížný", `11` = "jiné úkoly při dlouhodobých potížích s učivem",
  `17` = "čas navíc po nemoci", `18` = "přizpůsobit hodnocení žákovi z jiné školy",
  `12` = "ocenit, kdo je s prací hotový dřív", `13` = "ocenit úkol navíc", `19` = "ocenit výjimečnou snahu v hodině",
  `20` = "ocenit reprezentaci školy na soutěži", `21` = "uznat snahu nad rámec úkolu", `25` = "ocenit, kdo zrealizuje třídní aktivity")
MAP <- list(Procedural = c(1,2,6,7,8,23,24,26), Merit = c(12,13,19,20,21,25), Equality = c(3,10,14,15,16,22), Needs = c(4,5,9,11,17,18))
CZ <- c(Procedural = "Procedurální spravedlnost", Merit = "Zásluhy", Equality = "Rovnost", Needs = "Potřeby")
x <- do.call(rbind, lapply(names(MAP), function(p) do.call(rbind, lapply(MAP[[p]], function(i) {
  v <- d[[sprintf("item_%02d", i)]]
  data.frame(princip = p, polozka = i, m = mean(v), q1 = quantile(v, .10, type = 1), q3 = quantile(v, .90, type = 1))
}))))
stopifnot(nrow(x) == 26, nrow(d) == 744, all(x$q1 <= x$m & x$m <= x$q3))
x <- x[order(x$m), ]
x$popis <- sprintf("%s (%d)", POPIS[as.character(x$polozka)], x$polozka); x$popis <- factor(x$popis, levels = x$popis)
x$panel <- factor(CZ[x$princip], levels = CZ)
g <- ggplot(x, aes(m, popis, colour = princip)) +
  geom_vline(xintercept = 4, colour = GREY_LINE, linewidth = .5) +
  geom_segment(aes(x = q1, xend = q3, yend = popis), linewidth = 1.6, alpha = .3, lineend = "butt") +
  geom_point(aes(shape = princip), size = 2.1) +
  facet_wrap(vars(panel), ncol = 1, scales = "free_y", space = "free_y") +
  scale_x_continuous(limits = c(1, 7.05), breaks = 1:7, expand = expansion(mult = c(.01, .03)),
                     labels = c("1\nzcela\nnespravedlivé", "2", "3", "4\nani tak,\nani tak", "5", "6", "7\nzcela\nspravedlivé")) +
  scale_colour_manual(values = PAL_PRINCIPLES, guide = "none") +
  scale_shape_manual(values = c(Procedural = 16, Merit = 17, Equality = 15, Needs = 18), guide = "none") +
  labs(x = "Hodnocení", y = NULL) + theme_book() +
  theme(panel.grid.major.y = element_blank(), panel.grid.major.x = element_line(colour = GREY_FILL),
        strip.text = element_text(face = "bold", hjust = 0, size = 9, margin = margin(3, 0, 2, 0)),
        axis.text.y = element_text(size = 8), axis.text.x = element_text(size = 8, vjust = 1), panel.spacing.y = unit(2, "pt"), plot.margin = margin(2, 14, 2, 2))
save_book_fig(file.path(ROOT, "vystupy", "obrazky", "07_polozky_prumery-cs.png"), g, height = 6)
cat("hotovo: 07_polozky_prumery-cs.png\n")
