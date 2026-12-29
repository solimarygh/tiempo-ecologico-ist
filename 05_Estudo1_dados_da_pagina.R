# =====================================================================
# 05_Estudo1_dados_da_pagina.R
#
# Prepara os dados da página interativa do Estudo 1 e monta o arquivo final.
# Não simula nada: lê todas as redes, inclusive as 800 a mais das 197
# combinações, e calcula
#   - a média e a meia-largura do intervalo de 95% de cada medida em cada uma
#     das 3528 combinações;
#   - o efeito de sigma_p: a diferença entre sigma_p = 2 e sigma_p = 0,2, e em
#     quantas das 126 combinações de sigma_z, A_max e k a medida sobe, desce ou
#     não muda (diferença menor que 1,96 erros-padrão).
#
# Saídas: Resultados/Estudo1/Revisao/efeito_sigma_p.csv e
#         Estudo1_interativo.html, a partir de Estudo1_interativo_modelo.html
#
# Rodar da raiz do projeto, depois do script 04:
#   LC_ALL=en_US.UTF-8 Rscript 05_Estudo1_dados_da_pagina.R
# =====================================================================
if (!l10n_info()[["UTF-8"]]) stop("Rodar com LC_ALL=en_US.UTF-8")
source("01_Estudo1_desenho.R")
suppressPackageStartupMessages(library(data.table))

x <- rbind(ler_estudo1(), as.data.table(readRDS(file.path(DIR_DADOS, "redes_adicionais_rep201-1000.rds"))))
x[, com_parceiro := 200 * (2 - prop_femeas_sem_acasalar - prop_machos_sem_acasalar)]
x[, `:=`(tribos = as.numeric(n_tribos), maior = 100 * frac_maior_componente,
         maior_cp = 100 * maior_componente / com_parceiro,
         machos_sem = 100 * prop_machos_sem_acasalar, femeas_sem = 100 * prop_femeas_sem_acasalar,
         modularidade = Modularity, nodf = Nestedness, Is = I_s, central = Centralization,
         par_machos = grau_medio_machos, par_femeas = grau_medio_femeas)]
medidas <- c("tribos", "maior", "maior_cp", "machos_sem", "femeas_sem", "modularidade",
             "nodf", "Is", "central", "par_machos", "par_femeas")
r <- melt(x, id.vars = CHAVE, measure.vars = medidas, variable.name = "medida")[
  , .(redes = .N, media = mean(value), ep = sd(value) / sqrt(.N)), by = c(CHAVE, "medida")]
stopifnot(nrow(r) == 3528 * length(medidas), !anyNA(r))

# O efeito de sigma_p, de 0,2 a 2, em cada combinação dos outros parâmetros
a <- r[sigma_p == 0.2]; b <- r[sigma_p == 2]
por <- c("tipo_selecao", "sigma_z", "encounters_n", "k_fixo", "medida")
e <- merge(a[, c(por, "media", "ep"), with = FALSE], b[, c(por, "media", "ep"), with = FALSE],
           by = por, suffixes = c("_02", "_2"))
e[, diferenca := media_2 - media_02]
e[, ep_dif := sqrt(ep_02^2 + ep_2^2)]
e[, efeito := fifelse(abs(diferenca) <= 1.96 * ep_dif, "nao_muda", fifelse(diferenca > 0, "sobe", "desce"))]
fwrite(e, file.path(DIR_REVISAO, "efeito_sigma_p.csv"))
if (interactive() || Sys.getenv("VER") == "1") {
  print(dcast(e, medida + tipo_selecao ~ efeito, fun.aggregate = length, value.var = "diferenca"))
}

modelo <- "Estudo1_interativo_modelo.html"
if (file.exists(modelo)) {
  # Uma linha por combinação, na ordem de COMBINACOES; a página recalcula o índice
  num <- function(v) formatC(signif(v, 4), format = "fg", digits = 4, width = 1)
  r[, linha := match(id_combinacao(r), id_combinacao(COMBINACOES))]
  setorder(r, linha)
  bloco <- vapply(medidas, function(m) {
    d <- r[medida == m]; stopifnot(identical(d$linha, seq_len(3528L)))
    sprintf('"%s":{"m":[%s],"h":[%s]}', m, paste(num(d$media), collapse = ","),
            paste(num(qt(.975, d$redes - 1) * d$ep), collapse = ","))
  }, "")
  cont <- dcast(e, medida + tipo_selecao ~ factor(efeito, c("desce", "nao_muda", "sobe")),
                fun.aggregate = length, value.var = "diferenca", drop = FALSE)
  # As frases da página que afirmam uma direção: se deixarem de valer, o script para
  n <- function(m, cu, ef) cont[medida == m & tipo_selecao == cu][[ef]]
  pref <- c("gaussian", "sigmoid", "u-shaped")
  stopifnot(
    all(vapply(pref, function(cu) n("machos_sem", cu, "desce") > 63, NA)),
    all(vapply(pref, function(cu) n("Is", cu, "desce") > 63, NA)),
    n("femeas_sem", "gaussian", "sobe") == 126, n("femeas_sem", "sigmoid", "sobe") == 126,
    n("femeas_sem", "u-shaped", "sobe") == 0, n("tribos", "gaussian", "sobe") > 63,
    n("tribos", "u-shaped", "nao_muda") > 63)
  # O sigma_p com menos machos sem parceira, sob a gaussiana
  mn <- r[medida == "machos_sem" & tipo_selecao == "gaussian"][order(sigma_p)][
    , .(sp = sigma_p[which.min(media)]), by = .(sigma_z, encounters_n, k_fixo)][order(sigma_z)]
  stopifnot(all(mn[, all(diff(sp) >= 0), by = .(encounters_n, k_fixo)]$V1),
            mn[encounters_n == 200 & k_fixo == 5, all(sp == sigma_z)])
  # O exemplo da IST: a maior tribo cresce pouco com A_max = 20 e cai para menos da metade com 200
  mt <- function(am) e[medida == "maior" & tipo_selecao == "gaussian" & sigma_z == 1 & k_fixo == 5 & encounters_n == am]
  stopifnot(mt(20)$efeito == "sobe", mt(20)$media_2 < 1.1 * mt(20)$media_02,
            mt(200)$media_2 < 0.5 * mt(200)$media_02)
  ef <- vapply(medidas, function(m) sprintf('"%s":{%s}', m, paste(cont[medida == m,
    sprintf('"%s":[%d,%d,%d]', tipo_selecao, desce, nao_muda, sobe)], collapse = ",")), "")
  json <- sprintf('{"redes":%d,\n"efeito":{%s},\n"med":{%s}}', nrow(x),
                  paste(ef, collapse = ",\n"), paste(bloco, collapse = ",\n"))
  html <- paste(readLines(modelo, encoding = "UTF-8"), collapse = "\n")
  stopifnot(lengths(regmatches(html, gregexpr("/*DADOS*/null", html, fixed = TRUE))) == 1)
  html <- sub("/*DADOS*/null", json, html, fixed = TRUE)
  writeLines(html, "Estudo1_interativo.html", useBytes = TRUE)
  cat("Gravado: Estudo1_interativo.html,", round(file.size("Estudo1_interativo.html") / 1024), "KB\n")
}
