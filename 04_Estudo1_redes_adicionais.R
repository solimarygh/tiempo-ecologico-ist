# =====================================================================
# 04_Estudo1_redes_adicionais.R
#
# Acrescenta 800 redes (réplicas 201 a 1000) às 197 combinações do Estudo 1
# que falham na versão mais exigente do critério de precisão (script 03). O
# número foi fixado antes de rodar, igual para as 197 (NOTA_00, 28/12/2026).
# As réplicas continuam o índice global do desenho, sem repetir sementes.
#
# Rodar da raiz do projeto, depois do script 03:
#   MODO=teste    regenera réplicas já gravadas e exige valores idênticos
#   MODO=rodar    simula as redes novas (N_CORES, padrão 6), com retomada
#   MODO=revisar  recalcula a precisão das 197 com as 1000 redes
#
# MODO=teste serve também para conferir 00_modelo.R depois de o editar.
#
# Origem: solimarygh/redes_sexuais_cap1, commit 86a8846, de
# 40_Redes_adicionais_Estudo1.R.
# =====================================================================
MODO <- Sys.getenv("MODO"); stopifnot(MODO %in% c("teste", "rodar", "revisar"))
source("01_Estudo1_desenho.R")
suppressPackageStartupMessages(library(data.table))
N_CORES <- as.integer(Sys.getenv("N_CORES", unset = "6"))
arquivo <- file.path(DIR_DADOS, "redes_adicionais_rep201-1000.rds")

fora  <- unique(id_combinacao(fread(file.path(DIR_REVISAO, "precisao_nao_cumprem.csv"))))
linha <- sort(match(fora, id_combinacao(COMBINACOES)))
stopifnot(nrow(COMBINACOES) == 3528, length(fora) == 197, length(linha) == 197)

if (MODO == "teste") {
  # As 197 combinações e mais 200 sorteadas entre as outras, nas réplicas 1 e 200
  set.seed(4); outras <- sample(setdiff(seq_len(nrow(COMBINACOES)), linha), 200)
  cen  <- montar_cenarios(sort(c(linha, outras)), c(1, 200))
  novo <- rbindlist(rodar_cenarios(cen, vector("list", nrow(cen)), tempfile(), simulador(cen),
                                   n_cores = N_CORES, seed_base = SEED_BASE, idx_global = cen$idx_global))
  velho <- ler_estudo1()[replica %in% c(1, 200)]
  velho <- velho[match(paste(id_combinacao(novo), novo$replica), paste(id_combinacao(velho), velho$replica))]
  stopifnot(nrow(novo) == nrow(cen), identical(names(novo), names(velho)))
  iguais <- vapply(names(novo), function(v) if (is.numeric(novo[[v]]))
    isTRUE(all.equal(as.numeric(novo[[v]]), as.numeric(velho[[v]]), tolerance = 1e-12)) else
    identical(as.character(novo[[v]]), as.character(velho[[v]])), logical(1))
  cat("Colunas idênticas:", sum(iguais), "de", length(iguais), "em", nrow(novo), "redes\n")
  if (!all(iguais)) stop("Mudaram: ", paste(names(iguais)[!iguais], collapse = ", "))
}

if (MODO == "rodar") {
  if (file.exists(arquivo)) stop(arquivo, " já existe.")
  cen <- montar_cenarios(linha, 201:1000)
  stopifnot(min(cen$idx_global) > nrow(COMBINACOES) * N_REPLICAS)
  rodar_e_gravar(cen, arquivo, N_CORES)
}

if (MODO == "revisar") {
  a <- ler_estudo1(); b <- as.data.table(readRDS(arquivo))
  n <- b[, .(n = .N, u = uniqueN(replica), mn = min(replica), mx = max(replica)), by = CHAVE]
  stopifnot(nrow(b) == 197 * 800, nrow(n) == 197, all(n$n == 800), all(n$u == 800),
            all(n$mn == 201), all(n$mx == 1000), setequal(id_combinacao(n), fora), !anyNA(b))
  # O alvo não muda: 0,1 desvio-padrão das 705 600 redes do desenho original.
  antes <- fread(file.path(DIR_REVISAO, "precisao_todas.csv")); antes[, comb := id_combinacao(antes)]
  antes <- antes[comb %in% fora]
  a[, comb := id_combinacao(a)]; b[, comb := id_combinacao(b)]
  a <- a[comb %in% fora]
  tudo <- rbind(a, b); stopifnot(all(tudo[, .N, by = comb]$N == 1000))
  res <- rbindlist(lapply(unique(antes$medida), function(v) merge(
    tudo[, .(medida = v, media_1000 = mean(get(v)), dp_1000 = sd(get(v))), by = comb],
    merge(a[, .(media_200 = mean(get(v)), v200 = var(get(v)) / 200), by = comb],
          b[, .(media_800 = mean(get(v)), v800 = var(get(v)) / 800), by = comb], by = "comb"), by = "comb")))
  res <- merge(antes[, c("comb", CHAVE, "medida", "alvo", "razao"), with = FALSE], res, by = c("comb", "medida"))
  setnames(res, "razao", "razao_200")
  res[, meia_largura_1000 := qt(.975, 999) * dp_1000 / sqrt(1000)]
  res[, razao_1000 := meia_largura_1000 / alvo]
  res[, z_800_vs_200 := fifelse(v200 + v800 > 0, (media_800 - media_200) / sqrt(v200 + v800), NA_real_)]
  res[, c("comb", "v200", "v800") := NULL]
  fwrite(res, file.path(DIR_REVISAO, "precisao_197_com_1000_redes.csv"))
  print(res[, .(fora_200 = sum(razao_200 > 1), fora_1000 = sum(razao_1000 > 1), pior_200 = max(razao_200),
                pior_1000 = max(razao_1000), z_acima_1.96 = mean(abs(z_800_vs_200) > 1.96, na.rm = TRUE),
                z_max = max(abs(z_800_vs_200), na.rm = TRUE)), by = medida])
  print(res[razao_1000 > 1])
}
