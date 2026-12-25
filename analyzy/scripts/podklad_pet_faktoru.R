#!/usr/bin/env Rscript
# Doplňkový výpočet ke kapitole 7: pětifaktorové řešení, které na vlně 2023 naznačila
# paralelní analýza, a bifaktorový ESEM (obecný faktor + čtyři principy).
# Data a nastavení jako v notebooks/20_psychometrie.qmd. Spouštět z habilitace-1/analyzy.
# Výstup: vystupy/tabulky/07_podklad_pet_faktoru_cisla.csv, 07_podklad_efa5_naboje.csv,
#         07_podklad_bifaktorovy_esem_naboje.csv
suppressPackageStartupMessages({library(psych); library(lavaan)})
options(mc.cores = 1); set.seed(744)
ROOT <- Filter(function(p) dir.exists(file.path(p, "data", "processed")), c("..", ".", "../.."))[1]
TAB <- file.path(ROOT, "vystupy", "tabulky")
ITEMS <- sprintf("item_%02d", 1:26)
MAP <- list(procedural = c(1,2,6,7,8,23,24,26), equality = c(3,10,14,15,16,22),
            needs = c(4,5,9,11,17,18), merit = c(12,13,19,20,21,25))
PR <- character(26); for (f in names(MAP)) PR[MAP[[f]]] <- f
d <- read.csv(file.path(ROOT, "data", "processed", "justice_final.csv"))
W <- list(`2023` = d[d$wave == 2023, ITEMS], `2024` = d[d$wave == 2024, ITEMS],
          `2026` = d[d$wave == 2026, ITEMS], pooled = d[, ITEMS])
M <- list(); p <- function(k, v) { M[[k]] <<- v; cat(k, "=", v, "\n") }
cong <- function(a, b) sum(a * b) / sqrt(sum(a^2) * sum(b^2))

## 1. EFA se čtyřmi a pěti faktory v každé kohortě
LD <- list()
for (n in names(W)) for (k in 4:5) {
  f <- suppressWarnings(fa(W[[n]], nfactors = k, fm = "minres", rotate = "oblimin", cor = "poly"))
  L <- unclass(f$loadings); LD[[paste(n, k)]] <- L
  p(sprintf("efa%d_%s_var_pct", k, n), round(sum(f$Vaccounted["Proportion Var", ]) * 100, 1))
  top <- apply(abs(L), 1, which.max)
  for (j in seq_len(k)) p(sprintf("efa%d_%s_f%d_polozky", k, n, j),
    paste(sprintf("%s%d(%.2f)", substr(PR[top == j], 1, 1), which(top == j), L[top == j, j]), collapse = " "))
}
out <- do.call(cbind, lapply(names(W), function(n) { x <- round(LD[[paste(n, 5)]], 3)
  colnames(x) <- paste0(n, "_F", 1:5); x }))
write.csv(data.frame(item = ITEMS, principle = PR, out), file.path(TAB, "07_podklad_efa5_naboje.csv"), row.names = FALSE)

## 2. Opakuje se pátý faktor? Nejlepší přiřazení faktorů mezi kohortami (Tuckerova kongruence)
perms <- function(v) if (length(v) < 2) list(v) else do.call(c, lapply(seq_along(v), function(i) lapply(perms(v[-i]), function(r) c(v[i], r))))
for (k in 4:5) for (pr in list(c("2023","2024"), c("2023","2026"), c("2024","2026"))) {
  A <- LD[[paste(pr[1], k)]]; B <- LD[[paste(pr[2], k)]]
  C <- abs(outer(1:k, 1:k, Vectorize(function(i, j) cong(A[, i], B[, j]))))
  P <- perms(1:k); s <- sapply(P, function(q) sum(C[cbind(1:k, q)])); q <- P[[which.max(s)]]
  p(sprintf("kongruence_efa%d_%s_%s", k, pr[1], pr[2]), paste(round(C[cbind(1:k, q)], 2), collapse = " "))
}

## 3. Konfirmace: čtyřfaktorová CFA, pětifaktorová CFA podle EFA 2023, ESEM se 4 a 5 faktory
fit <- function(m) { x <- fitMeasures(m, c("chisq.scaled","df.scaled","cfi.robust","rmsea.robust","srmr")); 
  paste(round(x, 3), collapse = " | ") }
syn <- function(map) paste(sapply(names(map), function(f) paste0(f, " =~ ", paste(ITEMS[map[[f]]], collapse = " + "))), collapse = "\n")
esem <- function(k) paste(sapply(1:k, function(j) paste0('efa("e1")*F', j, " =~ ", paste(ITEMS, collapse = " + "))), collapse = "\n")
ordc <- function(m, x, ...) tryCatch(suppressWarnings(cfa(m, data = x, ordered = ITEMS, estimator = "WLSMV",
  parameterization = "theta", std.lv = TRUE, ...)), error = function(e) { message(conditionMessage(e)); NULL })
top5 <- apply(abs(LD[["2023 5"]]), 1, which.max)
MAP5 <- split(1:26, paste0("V", top5))
E <- list()
for (n in c("2024", "2026")) {
  a <- ordc(syn(MAP), W[[n]]); b <- ordc(syn(MAP5), W[[n]])
  e4 <- ordc(esem(4), W[[n]], rotation = "geomin"); e5 <- ordc(esem(5), W[[n]], rotation = "geomin")
  E[[n]] <- e5
  L <- list(cfa4 = a, cfa5 = b, esem4 = e4, esem5 = e5)
  for (k in names(L)) if (!is.null(L[[k]])) {
    p(sprintf("%s_%s_chi_df_cfi_rmsea_srmr", k, n), fit(L[[k]]))
    p(sprintf("%s_%s_cfi", k, n), sprintf("%.3f", fitMeasures(L[[k]], "cfi.robust")))
    p(sprintf("%s_%s_konvergence_pripustnost", k, n), paste(lavInspect(L[[k]], "converged"),
      suppressWarnings(lavInspect(L[[k]], "post.check"))))
  }
  if (!is.null(b)) { R <- lavInspect(b, "cor.lv"); p(sprintf("cfa5_%s_korelace", n), paste(round(R[lower.tri(R)], 2), collapse = " ")) }
  if (!is.null(e5)) { S <- unclass(lavInspect(e5, "std")$lambda); t5 <- apply(abs(S), 1, which.max)
    for (j in 1:5) p(sprintf("esem5_%s_f%d_polozky", n, j), paste(sprintf("%s%d(%.2f)", substr(PR[t5 == j], 1, 1), which(t5 == j), S[t5 == j, j]), collapse = " ")) }
}

## 4. Bifaktorový ESEM = tentýž pětifaktorový prostor, jen jinak natočený (cílová ortogonální rotace)
TG <- matrix(0, 26, 5); TG[, 1] <- NA; for (j in 1:4) TG[MAP[[j]], j + 1] <- NA
for (n in c("2024", "2026")) {
  S <- unclass(lavInspect(E[[n]], "std")$lambda); PHI <- lavInspect(E[[n]], "cor.lv")
  A0 <- S %*% t(chol(PHI))                       # ortogonální tvar téhož řešení
  best <- NULL
  for (s in 1:50) { set.seed(s); T0 <- qr.Q(qr(matrix(rnorm(25), 5)))
    r <- tryCatch(GPArotation::pstT(A0, Tmat = T0, W = 1 * !is.na(TG), Target = ifelse(is.na(TG), 0, TG), maxit = 5000), error = function(e) NULL)
    if (is.null(r)) { r <- tryCatch(GPArotation::pstT(A0, Tmat = T0, W = 1 * !is.na(TG), Target = ifelse(is.na(TG), 0, TG)), error = function(e) NULL) }
    if (!is.null(r)) { v <- min(r$Table[, 2]); if (is.null(best) || v < best$v) best <- list(v = v, L = unclass(r$loadings)) } }
  B <- best$L; for (j in 1:5) { idx <- if (j == 1) 1:26 else MAP[[j - 1]]; if (sum(B[idx, j]) < 0) B[, j] <- -B[, j] }
  U <- 1 - rowSums(B^2); tot <- sum(colSums(B)^2) + sum(U)
  p(sprintf("biesem_%s_omegaH_soucet", n), round(sum(B[, 1])^2 / tot, 3))
  p(sprintf("biesem_%s_omega_celkem", n), round(sum(colSums(B)^2) / tot, 3))
  p(sprintf("biesem_%s_ecv", n), round(sum(B[, 1]^2) / sum(B^2), 3))
  own <- sapply(1:26, function(i) B[i, 1 + match(PR[i], names(MAP))])
  oth <- sapply(1:26, function(i) max(abs(B[i, -c(1, 1 + match(PR[i], names(MAP)))])))
  p(sprintf("biesem_%s_polozek_vlastni_princip_nejsilnejsi", n), sum(own > oth))
  p(sprintf("biesem_%s_obecny_naboj_rozsah", n), paste(round(range(B[, 1]), 2), collapse = " az "))
  p(sprintf("biesem_%s_naboj_G_podle_principu", n), paste(names(MAP), round(tapply(B[, 1], factor(PR, names(MAP)), mean), 2), collapse = " "))
  p(sprintf("biesem_%s_naboj_S_podle_principu", n), paste(names(MAP), round(tapply(own, factor(PR, names(MAP)), mean), 2), collapse = " "))
  colnames(B) <- c("G", names(MAP)); write.csv(data.frame(item = ITEMS, principle = PR, round(B, 3)),
    file.path(TAB, sprintf("07_podklad_bifaktorovy_esem_naboje_%s.csv", n)), row.names = FALSE)
}
p("lavaan_version", as.character(packageVersion("lavaan")))
write.csv(data.frame(metric = names(M), value = unlist(lapply(M, as.character))),
          file.path(TAB, "07_podklad_pet_faktoru_cisla.csv"), row.names = FALSE)
