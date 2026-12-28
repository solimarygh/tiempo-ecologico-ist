# =====================================================================
# 01_Estudo1_desenho.R
#
# O desenho do Estudo 1, num lugar só, lido pelos scripts 02, 03 e 04
# (NOTA_00, 17/12/2026): 4 curvas de preferência x 7 sigma_p x 7 sigma_z x
# 6 A_max x 3 k = 3528 combinações, com 200 redes cada uma, 200 machos e 200
# fêmeas, sem seleção natural.
#
# Origem: solimarygh/redes_sexuais_cap1, commit 86a8846, de Fase_Controle.R.
# =====================================================================
source("00_modelo.R")

DIR_DADOS   <- "Resultados/Estudo1/Dados"
DIR_REVISAO <- "Resultados/Estudo1/Revisao"
for (d in c(DIR_DADOS, DIR_REVISAO)) dir.create(d, recursive = TRUE, showWarnings = FALSE)

N_REPLICAS <- 200
# A semente de cada rede é SEED_BASE + índice global. As sementes da IST são
# outras (5101 e 5201 mais o índice), para que as redes também sejam outras.
SEED_BASE  <- 10000000
CHAVE      <- c("tipo_selecao", "sigma_p", "sigma_z", "encounters_n", "k_fixo")

valores_sigma <- c(0.2, 0.5, 0.8, 1.0, 1.2, 1.5, 2.0)
# A ordem das linhas fixa as sementes: não mudar a ordem dos fatores nem dos
# níveis. encounters_n é o A_max, os machos distintos que cada fêmea avalia.
COMBINACOES <- expand.grid(
  tipo_selecao = c("uniform", "gaussian", "sigmoid", "u-shaped"),
  sigma_p      = valores_sigma,
  sigma_z      = valores_sigma,
  encounters_n = c(5, 10, 20, 40, 80, 200),
  k_fixo       = c(5L, 10L, 20L),
  stringsAsFactors = FALSE
)

# Uma linha por rede: as combinações pedidas x as réplicas pedidas, cada uma
# com o seu índice global.
montar_cenarios <- function(linhas = seq_len(nrow(COMBINACOES)), replicas = 1:N_REPLICAS) {
  g <- expand.grid(linha = linhas, replica = replicas)
  cbind(COMBINACOES[g$linha, ], replica = g$replica,
        idx_global = g$linha + (g$replica - 1) * nrow(COMBINACOES))
}

# Devolve a função que simula a rede i da tabela de cenários
simulador <- function(cen) function(i) {
  r <- simulate_controle(N_machos = 200, N_femeas = 200,
                         tipo_selecao = cen$tipo_selecao[i], sigma_p = cen$sigma_p[i],
                         sigma_z = cen$sigma_z[i], encounters_n = cen$encounters_n[i],
                         k_fixo = cen$k_fixo[i], selecao_natural = FALSE)
  r$replica <- cen$replica[i]
  r
}

# Simula os cenários com retomada: se o backup existe, continua de onde parou.
# n_cores = 6 no Mac de 8 núcleos; com 20 ele travou (NOTA_00, 21/12/2026).
rodar_e_gravar <- function(cen, arquivo, n_cores) {
  stopifnot(!anyDuplicated(cen$idx_global))
  backup <- sub("\\.rds$", "_backup.rds", arquivo)
  lista  <- if (file.exists(backup)) readRDS(backup) else vector("list", nrow(cen))
  stopifnot(length(lista) == nrow(cen))
  lista <- rodar_cenarios(cen, lista, backup, simulador(cen), n_cores = n_cores,
                          seed_base = SEED_BASE, tamanho_bloco = n_cores * 400,
                          idx_global = cen$idx_global)
  if (any(vapply(lista, is.null, logical(1))))
    stop("Ficaram cenários por rodar: rodar de novo retoma o backup.")
  saveRDS(as.data.frame(data.table::rbindlist(lista)), arquivo, compress = "xz")
  cat("Gravado:", arquivo, "\n")
}

# As 705 600 redes do desenho original
ler_estudo1 <- function() data.table::rbindlist(lapply(c("1-100", "101-200"), function(s)
  readRDS(file.path(DIR_DADOS, sprintf("redes_rep%s.rds", s)))))

# Um nome por combinação, sem comparar números decimais entre si
id_combinacao <- function(d) paste(d$tipo_selecao, sprintf("%.1f", d$sigma_p), sprintf("%.1f", d$sigma_z),
                                   d$encounters_n, d$k_fixo)
