# =====================================================================
# 02_Estudo1_simular.R
#
# Simula as redes do Estudo 1 (01_Estudo1_desenho.R). A semente de cada rede
# vem do índice global, então as duas metades dão as mesmas redes que uma
# rodada só. Cada metade levou cerca de uma hora no Mac, com 6 núcleos.
#
# Rodar da raiz do projeto:
#   REP_MIN=1   REP_MAX=100 Rscript 02_Estudo1_simular.R
#   REP_MIN=101 REP_MAX=200 Rscript 02_Estudo1_simular.R
#
# Os resultados já estão em Resultados/Estudo1/Dados: o script para se o
# arquivo existe, para não gravar por cima.
#
# Origem: solimarygh/redes_sexuais_cap1, commit 86a8846, de Fase_Controle.R.
# =====================================================================
source("01_Estudo1_desenho.R")

REP_MIN <- as.integer(Sys.getenv("REP_MIN", unset = "1"))
REP_MAX <- as.integer(Sys.getenv("REP_MAX", unset = "100"))
N_CORES <- as.integer(Sys.getenv("N_CORES", unset = "6"))
arquivo <- file.path(DIR_DADOS, sprintf("redes_rep%d-%d.rds", REP_MIN, REP_MAX))
if (file.exists(arquivo)) stop(arquivo, " já existe. Mover ou apagar antes de simular de novo.")

rodar_e_gravar(montar_cenarios(replicas = REP_MIN:REP_MAX), arquivo, N_CORES)
