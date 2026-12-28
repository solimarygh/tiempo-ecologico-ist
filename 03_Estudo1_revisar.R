# =====================================================================
# 03_Estudo1_revisar.R
#
# Revisão das 705 600 redes do Estudo 1, na ordem da entrada de 21/12/2026 da
# NOTA_00. Não simula nada: lê os .rds e grava tabelas e figuras em
# Resultados/Estudo1/Revisao.
#
#   0. Integridade: linhas, réplicas, repetidas, NA.
#   1. Coerência: os k que nenhuma fêmea alcança dão a mesma distribuição, e
#      com a curva aleatória as tribos não mudam com sigma_p nem com sigma_z.
#   2. Precisão, combinação por combinação (critério de 13/12): meia-largura
#      do intervalo de 95% da média contra 0,1 desvio-padrão do estudo inteiro.
#   3. Panorama das tribos e do maior componente na matriz sigma_p x sigma_z.
#   4. Comparação com a rodada de agosto, com o erro padrão da diferença. As
#      combinações com valores iguais nas 20 redes de agosto têm erro padrão
#      subestimado; por isso o valor p vem de uma permutação das 220 redes.
#
# Rodar da raiz do projeto:   LC_ALL=en_US.UTF-8 Rscript 03_Estudo1_revisar.R
#
# Origem: solimarygh/redes_sexuais_cap1, commit 86a8846, de
# 39_Revisao_Estudo1_TE.R; a parte 1 é nova aqui.
# =====================================================================
suppressPackageStartupMessages({library(data.table); library(ggplot2); library(patchwork)})
# Sem UTF-8 as figuras perdem os acentos e o sigma, sem dar erro.
if (!l10n_info()[["UTF-8"]]) stop("Rodar com LC_ALL=en_US.UTF-8")
source("01_Estudo1_desenho.R")
saida <- DIR_REVISAO; chave <- CHAVE

x   <- ler_estudo1()
ago <- as.data.table(readRDS(file.path(DIR_DADOS, "rodada_agosto.rds")))[selecao_natural == FALSE]
medidas <- c("I_s", "Modularity", "Nestedness", "Centralization", "n_tribos",
             "maior_componente", "prop_femeas_sem_acasalar", "grau_medio_femeas",
             "prop_femeas_atingiu_k", "prop_machos_sem_acasalar", "grau_medio_machos",
             "arestas", "machos_aceitos_medio", "taxa_aceite")

# 0. Integridade -------------------------------------------------------
n <- x[, .(n = .N, u = uniqueN(replica)), by = chave]
stopifnot(nrow(x) == 705600, nrow(n) == 3528, all(n$n == 200), all(n$u == 200), !anyNA(x))

# 1. Coerência ---------------------------------------------------------
comparar_k <- function(A, k1, k2) rbindlist(lapply(setdiff(medidas, "prop_femeas_atingiu_k"), function(v) {
  d <- x[encounters_n == A & k_fixo %in% c(k1, k2),
         .(m1 = mean(get(v)[k_fixo == k1]), m2 = mean(get(v)[k_fixo == k2]),
           ep = sqrt((var(get(v)[k_fixo == k1]) + var(get(v)[k_fixo == k2])) / 200)),
         by = .(tipo_selecao, sigma_p, sigma_z)][ep > 0]
  z <- abs(d$m1 - d$m2) / d$ep
  data.table(A_max = A, k_a = k1, k_b = k2, medida = v, combinacoes = nrow(d),
             prop_p_menor_05 = mean(z > 1.96), maior_diferenca_em_ep = max(z))
}))
coer <- rbind(comparar_k(5, 5, 10), comparar_k(5, 5, 20), comparar_k(5, 10, 20), comparar_k(10, 10, 20))
fwrite(coer, file.path(saida, "coerencia_k.csv"))
cat(sprintf("k redundante: diferenças com p < 0,05 de %.1f%% a %.1f%% por medida; a maior é de %.2f erros-padrão (limite corrigido: %.2f)\n",
            100 * min(coer$prop_p_menor_05), 100 * max(coer$prop_p_menor_05), max(coer$maior_diferenca_em_ep),
            qnorm(1 - .025 / 196 / nrow(coer))))
ale <- x[tipo_selecao == "uniform", rbindlist(lapply(c("n_tribos", "maior_componente"), function(v) {
  y <- get(v)
  p <- if (var(y) == 0) rep(NA_real_, 3) else anova(lm(y ~ factor(sigma_p) * factor(sigma_z)))[1:3, 5]
  data.table(medida = v, media = mean(y), p_sigma_p = p[1], p_sigma_z = p[2], p_interacao = p[3])
})), by = .(encounters_n, k_fixo)]
fwrite(ale, file.path(saida, "coerencia_aleatoria.csv"))
pv <- na.omit(unlist(ale[, .(p_sigma_p, p_sigma_z, p_interacao)]))
cat(sprintf("Curva aleatória: %d de %d testes com p < 0,05; menor p corrigido (Holm): %.2f\n",
            sum(pv < .05), length(pv), min(p.adjust(pv, "holm"))))

# 2. Precisão ----------------------------------------------------------
prec <- rbindlist(lapply(medidas, function(v) {
  dpT <- sd(x[[v]])
  x[, .(medida = v, media = mean(get(v)), dp = sd(get(v)), alvo = 0.1 * dpT), by = chave]
}))
prec[, meia_largura := qt(.975, 199) * dp / sqrt(200)]
prec[, razao := meia_largura / alvo]
prec[, redes_necessarias := ceiling((1.96 * dp / alvo)^2)]
fwrite(prec, file.path(saida, "precisao_todas.csv"))
fwrite(prec[razao > 1][order(medida, -razao)], file.path(saida, "precisao_nao_cumprem.csv"))
print(prec[, .(cumprem = sum(razao <= 1), nao = sum(razao > 1), razao_max = max(razao)), by = medida])
fora <- unique(prec[razao > 1, ..chave]); cat("Combinações com alguma medida fora:", nrow(fora), "de 3528\n")

# 3. Panorama ----------------------------------------------------------
# Aqui entram também as 800 redes a mais das 197 combinações (script 04), se já
# rodaram. A média é por combinação, então nenhuma combinação pesa mais.
arq_ad <- file.path(DIR_DADOS, "redes_adicionais_rep201-1000.rds")
xt <- if (file.exists(arq_ad)) rbind(x, as.data.table(readRDS(arq_ad))) else copy(x)
stopifnot(!anyDuplicated(xt, by = c(chave, "replica")))
xt[, com_parceiro := 200 * (2 - prop_femeas_sem_acasalar - prop_machos_sem_acasalar)]
pan <- xt[, .(redes = .N, tribos = mean(n_tribos), ep_tribos = sd(n_tribos) / sqrt(.N),
             prop_uma_tribo = mean(n_tribos == 1),
             maior_pct_populacao = 100 * mean(frac_maior_componente),
             ep_maior_pct_populacao = 100 * sd(frac_maior_componente) / sqrt(.N),
             com_parceiro_pct = 100 * mean(com_parceiro) / 400,
             maior_pct_com_parceiro = 100 * mean(maior_componente / com_parceiro)), by = chave]
stopifnot(nrow(pan) == 3528)
print(pan[, .(combinacoes = .N), by = redes])
fwrite(pan, file.path(saida, "panorama.csv"))

nomes <- c(uniform = "Aleatória", gaussian = "Gaussiana", sigmoid = "Sigmoide", "u-shaped" = "Disruptiva")
pan[, curva := factor(nomes[tipo_selecao], levels = nomes)]
pan[, A := factor(paste("A_max =", encounters_n), levels = paste("A_max =", c(5, 10, 20, 40, 80, 200)))]
azul <- c("#cce3fd", "#84b9f3", "#338ced", "#1b64be", "#0e3d7e")
mapa <- function(d, v, titulo, legenda, ...) ggplot(d, aes(factor(sigma_z), factor(sigma_p), fill = .data[[v]])) +
  geom_tile(colour = "white", linewidth = .3) + facet_grid(curva ~ A) + coord_equal() +
  scale_fill_gradientn(colours = azul, name = legenda, ...) +
  labs(title = titulo, x = "Desvio-padrão do traço dos machos (σz)", y = "Desvio-padrão da preferência das fêmeas (σp)") +
  theme_minimal(base_size = 10) + theme(panel.grid = element_blank(), axis.text = element_text(size = 6.5, colour = "#666666"),
        plot.title = element_text(size = 11), strip.text = element_text(colour = "#191919"))
for (kk in c(5, 10, 20)) {
  d <- pan[k_fixo == kk]
  p <- mapa(d, "tribos", sprintf("Número médio de tribos por rede, com k = %d", kk), "Tribos\n(escala log)",
            trans = "log10", limits = c(1, 60), breaks = c(1, 3, 10, 30)) /
       mapa(d, "maior_pct_populacao", sprintf("Tamanho médio do maior componente, com k = %d", kk), "% da\npopulação",
            limits = c(0, 100))
  ggsave(file.path(saida, sprintf("panorama_k%d.png", kk)), p, width = 10, height = 13.5, dpi = 150, bg = "white")
}

# 4. Comparação com agosto ---------------------------------------------
comuns <- c("I_s", "Modularity", "Nestedness", "Centralization", "prop_femeas_sem_acasalar",
            "grau_medio_femeas", "prop_femeas_atingiu_k", "arestas")
set.seed(39); B <- 20000; I <- t(replicate(B, sample.int(220, 20)))
perm <- function(v) {            # as 20 primeiras são as de agosto
  if (max(v) == min(v)) return(NA_real_)
  s <- rowSums(matrix(v[I], B)); e <- 20 * mean(v)
  (1 + sum(abs(s - e) >= abs(sum(v[1:20]) - e) - 1e-9)) / (B + 1)
}
y <- rbind(ago[, c(chave, comuns), with = FALSE], x[encounters_n %in% c(10, 40, 200), c(chave, comuns), with = FALSE])
cmp <- rbindlist(parallel::mclapply(comuns, function(v) y[, {
  a <- get(v)[1:20]; b <- get(v)[21:220]
  .(medida = v, media_agosto = mean(a), media_nova = mean(b), diferenca = mean(b) - mean(a),
    erro_padrao = sqrt(var(a) / 20 + var(b) / 200), p_permutacao = perm(c(a, b)))
}, by = chave], mc.cores = 4))
cmp[, dif_em_ep := fifelse(erro_padrao > 0, diferenca / erro_padrao, NA_real_)]
fwrite(cmp, file.path(saida, "comparacao_agosto.csv"))
print(cmp[, .(combinacoes = .N, identicas = sum(is.na(p_permutacao)), ate_2ep = mean(abs(dif_em_ep) <= 2, na.rm = TRUE),
              p_menor_05 = mean(p_permutacao < .05, na.rm = TRUE), p_min = min(p_permutacao, na.rm = TRUE)), by = medida])
# Sem correção de Holm: com 20000 permutações o menor p possível (5e-5) não chega
# ao limiar corrigido. O que informa é quantos p pequenos há contra o esperado.
np <- sum(!is.na(cmp$p_permutacao))
cat("p < 0,001:", sum(cmp$p_permutacao < .001, na.rm = TRUE), "observados,", round(.001 * np, 1), "esperados ao acaso, em", np, "testes\n")
