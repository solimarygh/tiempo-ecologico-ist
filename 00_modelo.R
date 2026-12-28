# =====================================================================
# 00_modelo.R
#
# O modelo: as fêmeas encontram machos, escolhem parceiros e montam a rede de
# acasalamento; as medidas dessa rede; e a execução em paralelo com backup.
# Lido por todos os outros scripts. Não simula nada sozinho.
#
# Origem: solimarygh/redes_sexuais_cap1, commit 86a8846, funções copiadas sem
# mudança de 01_metricas_e_utilitarios.R e, a última, de Fase_Controle.R. Ficaram
# de fora as funções da evolução (filhotes, herança, tamanho efetivo), que este
# artigo não usa. Mudar uma linha que sorteia muda as redes de todas as sementes:
# depois de editar, rodar MODO=teste em 04_Estudo1_redes_adicionais.R.
#
# Nos comentários copiados, "Estudo 2" a "Estudo 5" e os "Fase_*" são de
# redes_sexuais_cap1.
# =====================================================================
suppressPackageStartupMessages({
  library(igraph)
  library(bipartite)
})

# Função auxiliar para substituir valores nulos (usada na função de aninhamento)
`%||%` <- function(x, y) if (is.null(x)) y else x

# =====================================================================
# INTRODUÇÃO ÀS FUNÇÕES "SAFE_"
# A seguir incluímos uma parte de funções seguras. Estas funções se chamam 
# safe_ porque usam uma técnica de programação chamada tryCatch (tentar e capturar). 
# Si ocurre un error matemático, en lugar de "explotar", la función simplemente 
# devuelve un NA (Not Available / Dato faltante) y permite que la simulación continúe ;) 
#
# Por ejemplo: Si en una Generación, debido a una selección natural fuertísima, 
# solo sobrevive 1 macho. La red será de 1 macho y 200 hembras. ¡No se puede calcular 
# anidamiento ni modularidad ahí! Si las funciones devuelven 0, meteríamos un sesgo 
# estadístico falso (haciendole creer al modelo que la topología fue cero). 
# Al devolver NA, los gráficos de ggplot2 y los modelos glmer simplemente 
# ignorarán ese punto específico sin que el código explote. #Pero lo ideial es ver quantas simulaciones dieron errado.
# =====================================================================

# ---------------------------------------------------------------------
# 1. Cálculo de Aninhamento (Nestedness / NODF) seguro
# Con Nestedness (NODF) evaluaremos si la red tiene una estructura jerárquica 
# (machos alfa monopolizando a hembras exigentes y generalistas, mientras machos 
# subóptimos solo se aparean con generalistas).
# ---------------------------------------------------------------------
safe_nested_nodf <- function(M) {
  # REGLA DE SEGURIDAD 1: Dimensiones mínimas
  # Si la matriz M no existe, o si tiene menos de 2 filas o 2 columnas, 
  # o si hubo menos de 2 cópulas en total (sum(M) < 2), es matemáticamente
  # imposible calcular el anidamiento. Devolvemos NA.
  if (is.null(M) || any(dim(M) < 2) || sum(M) < 2) return(NA_real_)
  
  # REGLA DE SEGURIDAD 2: Filas o columnas fantasma
  # Si absolutamente TODOS los machos tienen 0 cópulas (rowSums) o 
  # TODAS las hembras tienen 0 cópulas (colSums), devolvemos NA.
  if (all(rowSums(M) == 0) || all(colSums(M) == 0)) return(NA_real_)
  
  # EL ESCUDO (tryCatch): "Intenta hacer esto, si fallas, haz lo otro"
  out <- tryCatch({
    res <- bipartite::nested(M, method = "NODF")
    if (is.list(res)) {
      res$statistic %||% res$NODF %||% as.numeric(res)
    } else {
      as.numeric(res)
    }
  }, error = function(e) NA_real_)
  return(out)
}

# ---------------------------------------------------------------------
# 2. Cálculo da Modularidade (Louvain)
# Aquí evaluamos si la red se fractura en sub-redes aisladas (Assortative Mating / 
# Selección Disruptiva). Para esto usaremos la librería igraph y el algoritmo de 
# "Louvain" (bom para detectar comunidades, será que é mesmo o melhor neste caso?!).
#  Louvain sobre esta proyección detecta comunidades que mezclan machos y hembras. hummm ver com Miudo. Para mating networks bipartidas lo más apropiado sería modularidad bipartida. El paquete bipartite tiene computeModules():
# r# Alternativa:
# library(bipartite)
# mod_result <- tryCatch(
#   computeModules(M)@likelihood,
#   error = function(e) NA_real_
# )
# Aunque computeModules es más lento — vale la pena discutir con el Miúdo cuál es más defendible para el paper. El algoritmo de Louvain en la proyección no-dirigida toma 0.01 segundos. El algoritmo computeModules toma a veces hasta 10 segundos por red. Como simulamos +70,000 redes,el código tardaría semanas en correr! Louvain es una heurística ampliamente aceptada y súper correlacionada con la modularidad bipartita real. Por ahora, sigo con esa! :)
# ---------------------------------------------------------------------
safe_modularity <- function(g) {
  tryCatch({
    # REGLA DE SEGURIDAD: 
    # ecount(g) cuenta el número de 'edges' (aristas / cópulas).
    # Si nadie se apareó en esta generación (0 aristas), no hay módulos que detectar.
    # Pero eso tecnicamente es imposible, pois cada hembra se deve aparear con al 
    # menos un macho...pero si cambio esa regla melhor manter isto.
    if (igraph::ecount(g) == 0) return(NA_real_)
    
    # 1. Agrupar (Clustering): Algoritmo de Louvain
    cl <- igraph::cluster_louvain(g)
    
    # 2. Medir a pontuação (de 0 a 1)
    igraph::modularity(cl)
  }, error = function(e) NA_real_) 
}

# ---------------------------------------------------------------------
# 3. Cálculo da Centralização da Rede (Degree Centralization)
# Usamos o pacote igraph de novo. mede o grau em que as interações da rede estão 
# concentradas em poucos indivíduos (aqui podem ser machos o femeas!-- considerar 
# fazer só para machos #Discutir Miudo- ver abaixo a versao comentada) 
# Mantida aqui para comparar com o Is durante as discussões com o Miudo
# ---------------------------------------------------------------------
safe_centralization <- function(g) {
  tryCatch({
    if (igraph::ecount(g) == 0) return(NA_real_)
    
    # mode = "all" = cuenta todas las conexiones del nodo, com la red de copulas 
    # es no dirigida, o sea, una celda 1 solo indica que hubo al menos una cópula 
    # entre macho y hembra, ese modo parece ok. #checar con Miudo
    res <- igraph::centr_degree(g, mode = "all")
    res$centralization
  }, error = function(e) NA_real_)
}

# ---------------------------------------------------------------------
# 4. Cálculo da Oportunidade de Seleção Sexual (Is)
# El "Is" (Índice de Crow) mide el potencial de selección sexual generado por la 
# desigualdad reproductiva. Si un macho acapara a casi todas las hembras y el resto 
# tiene cero cópulas, el Is se dispara, indicando alta oportunidad de selección sexual.
# ---------------------------------------------------------------------
safe_opportunity_sexual_selection <- function(M) {
  if (is.null(M) || nrow(M) == 0 || sum(M) == 0) return(NA_real_)
  
  tryCatch({
    # k_males es el grado (número de hembras con las que copuló cada macho)
    k_males <- rowSums(M)
    mean_k <- mean(k_males)
    
    # Regla de seguridad matemática: No se puede dividir por cero
    if (mean_k <= 1e-9) return(NA_real_)
    
    # Is = Varianza del éxito reproductivo / (Media del éxito reproductivo)^2
    Is <- var(k_males) / (mean_k^2)
    return(Is)
  }, error = function(e) NA_real_)
}

# =====================================================================
# PARTE C: A FUNÇÃO COMPILADORA (O "Gerente" das Métricas)
# 👉 Esta função pega a Matriz M e o Grafo e roda todas as suas funções 
# "safe_" de uma vez só, devolvendo uma linha limpa de dados.
# =====================================================================
calc_metrics_from_M <- function(M, k_alvo = NULL) {
  grau_femeas <- colSums(M)

  # Os dois números que `mate_with_survivors` pendura na matriz. Vêm como
  # atributo, então somem se quem chamar tiver feito qualquer operação sobre
  # M (o Estudo 5 soma as matrizes das semanas, por exemplo). Nesse caso as
  # colunas saem NA em vez de dar erro.
  av <- attr(M, "n_avaliados"); ac <- attr(M, "n_aceitos")
  tem_aceite <- !is.null(av) && !is.null(ac) && length(av) == ncol(M)
  machos_avaliados_medio <- if (tem_aceite) mean(av) else NA_real_
  machos_aceitos_medio   <- if (tem_aceite) mean(ac) else NA_real_
  # A taxa de aceite é por fêmea e depois promediada, e não a razão das duas
  # médias: são fêmeas diferentes com exigências diferentes, e a média das
  # razões é o que responde "que fração dos machos que viu ela aceitaria".
  taxa_aceite <- if (tem_aceite && all(av > 0)) mean(ac / av) else NA_real_

  # CONECTÂNCIA: a fração dos pares possíveis que de fato acasalaram. A rede é
  # bipartida, então o denominador é machos x fêmeas, e não n(n-1)/2: os pares
  # macho-macho e fêmea-fêmea não são zeros observados, são impossíveis.
  #
  # Entra como COVARIÁVEL e não como quinta métrica de topologia. As outras
  # quatro descrevem como as arestas estão arranjadas; esta descreve quantas
  # são, e aqui é quase um parâmetro: min(k, A_max, censo) / censo. Serve de
  # controle nas análises, porque aninhamento e centralização respondem forte
  # a ela, e é o que torna as células de censo curto incomparáveis.
  #
  # O denominador usa TODAS as fêmeas, inclusive as que não acasalaram: elas
  # estavam disponíveis como parceiras, então os zeros delas são resultado e
  # não impossibilidade.
  conectancia <- if (nrow(M) > 0 && ncol(M) > 0) sum(M) / (nrow(M) * ncol(M)) else NA_real_

  # Proporção de fêmeas que NÃO acasalaram. Sem a regra de escape, esta é a
  # medida direta da força de seleção agindo sobre a preferência feminina.
  prop_sem_acasalar <- if (ncol(M) > 0) mean(grau_femeas == 0) else NA_real_

  # ------------------------------------------------------------------
  # POLIANDRIA REALIZADA (variável resposta, não parâmetro)
  # ------------------------------------------------------------------
  # k é um TETO ("até quantos parceiros ela busca"), não uma cota garantida: a
  # fêmea para em k OU quando esgota os A_max machos avaliados. Quantos parceiros
  # ela de fato consegue depende da disponibilidade (A_max) e da própria curva de
  # preferência, que fixa a taxa de aceite. Por isso a poliandria precisa ser
  # MEDIDA e nunca lida do parâmetro nominal: com A_max = 10 e k = 20 o teto é
  # inalcançável por construção, e mesmo com A_max = 10 e k = 5 só uma parte das
  # fêmeas chega lá, em proporção que varia com a curva.
  grau_medio_femeas <- if (any(grau_femeas > 0)) mean(grau_femeas[grau_femeas > 0]) else NA_real_

  # O LADO DOS MACHOS, que faltava. O Is resume a distribuição do grau dos
  # machos num número só (é o quadrado do coeficiente de variação dela), mas
  # duas distribuições bem diferentes podem dar o mesmo Is. Em particular, o Is
  # não distingue uma população em que metade dos machos ficou de fora de outra
  # em que todos acasalaram alguma vez, e são coisas biologicamente distintas.
  #
  # `prop_machos_sem_acasalar` é o espelho exato de prop_femeas_sem_acasalar, e
  # `grau_medio_machos` o de grau_medio_femeas: a média entre os que acasalaram,
  # para que os dois lados se leiam juntos.
  grau_machos <- rowSums(M)
  prop_machos_sem_acasalar <- if (nrow(M) > 0) mean(grau_machos == 0) else NA_real_
  grau_medio_machos <- if (any(grau_machos > 0)) mean(grau_machos[grau_machos > 0]) else NA_real_
  prop_atingiu_k <- if (!is.null(k_alvo) && !is.na(k_alvo) && ncol(M) > 0) {
    mean(grau_femeas >= as.numeric(k_alvo))
  } else NA_real_
  arestas <- sum(M)

  # TRIBOS: os componentes conexos da rede inteira, isto é, grupos de
  # indivíduos sem nenhuma parceria entre um grupo e outro. É o mesmo número
  # que os autovalores iguais a zero da laplaciana (06_Rede_Representativa,
  # linha 261), calculado por busca no grafo, que custa quase nada. Contam só
  # os componentes com pelo menos uma parceria: um indivíduo sem parceiro é um
  # componente de tamanho um e inflaria a contagem (a contagem do script 06
  # inclui esses isolados, e por isso dá números maiores). O maior componente é
  # o teto de qualquer surto de uma IST, e vai também como fração da população
  # inteira, inclusive os sem parceiro. Pedido da Solimary em 17/12/2026.
  if (sum(M) > 0) {
    n_tot <- nrow(M) + ncol(M)
    adj_tot <- matrix(0L, n_tot, n_tot)
    adj_tot[seq_len(nrow(M)), nrow(M) + seq_len(ncol(M))] <- M
    adj_tot[nrow(M) + seq_len(ncol(M)), seq_len(nrow(M))] <- t(M)
    comp <- igraph::components(igraph::graph_from_adjacency_matrix(adj_tot, mode = "undirected"))
    n_tribos <- sum(comp$csize >= 2)
    maior_componente <- max(comp$csize)
    frac_maior_componente <- maior_componente / n_tot
  } else {
    n_tribos <- 0L
    maior_componente <- if (nrow(M) + ncol(M) > 0) 1L else NA_integer_
    frac_maior_componente <- if (nrow(M) + ncol(M) > 0) 1 / (nrow(M) + ncol(M)) else NA_real_
  }

  # As métricas de rede EXCLUEM as fêmeas sem acasalamento (colunas de zeros):
  # elas entrariam como nós isolados e inflariam artificialmente tribos/modularidade.
  # Machos com grau 0 são MANTIDOS — são justamente o sinal da seleção sexual (Is).
  Mm <- M[, grau_femeas > 0, drop = FALSE]

  if (ncol(Mm) == 0) {
    return(data.frame(I_s = NA_real_, Modularity = NA_real_, Nestedness = NA_real_,
                      Centralization = NA_real_,
                      prop_femeas_sem_acasalar = prop_sem_acasalar,
                      grau_medio_femeas = grau_medio_femeas,
                      prop_femeas_atingiu_k = prop_atingiu_k,
                      prop_machos_sem_acasalar = prop_machos_sem_acasalar,
                      grau_medio_machos = grau_medio_machos,
                      arestas = arestas,
                      conectancia = conectancia,
                      n_tribos = n_tribos,
                      maior_componente = maior_componente,
                      frac_maior_componente = frac_maior_componente,
                      machos_avaliados_medio = machos_avaliados_medio,
                      machos_aceitos_medio = machos_aceitos_medio,
                      taxa_aceite = taxa_aceite))
  }

  n_m <- nrow(Mm); n_f <- ncol(Mm)

  # Cria o grafo bipartido para o igraph
  adj_matrix <- matrix(0L, nrow = n_m + n_f, ncol = n_m + n_f)
  adj_matrix[1:n_m, (n_m + 1):(n_m + n_f)] <- Mm
  adj_matrix[(n_m + 1):(n_m + n_f), 1:n_m] <- t(Mm)
  g <- igraph::graph_from_adjacency_matrix(adj_matrix, mode = "undirected")

  # Retorna um Data Frame com 1 linha contendo todas as métricas
  data.frame(
    I_s = safe_opportunity_sexual_selection(Mm),
    Modularity = safe_modularity(g),
    Nestedness = safe_nested_nodf(Mm),
    Centralization = safe_centralization(g),
    prop_femeas_sem_acasalar = prop_sem_acasalar,
    grau_medio_femeas = grau_medio_femeas,       # poliandria REALIZADA
    prop_femeas_atingiu_k = prop_atingiu_k,      # quantas chegaram ao teto k
    prop_machos_sem_acasalar = prop_machos_sem_acasalar,  # o espelho, nos machos
    grau_medio_machos = grau_medio_machos,       # parceiras do macho que acasalou
    arestas = arestas,                           # nº de acasalamentos
    conectancia = conectancia,                   # arestas / (machos x fêmeas)
    n_tribos = n_tribos,                         # componentes com ao menos uma parceria
    maior_componente = maior_componente,         # indivíduos no maior componente
    frac_maior_componente = frac_maior_componente, # o mesmo, sobre a população inteira
    machos_avaliados_medio = machos_avaliados_medio,  # min(A_max, censo)
    machos_aceitos_medio = machos_aceitos_medio,      # aceitos ANTES do teto k
    taxa_aceite = taxa_aceite                         # aceitos / avaliados
  )
}

# =====================================================================
# CENSO DE ADULTOS CONSTANTE
# =====================================================================
# A seleção natural de viabilidade age sobre JUVENIS, antes do censo de adultos.
# O pool adulto tem sempre N_adultos machos, com ou sem seleção natural.
#
# POR QUE ISTO IMPORTA
# Na versão anterior a viabilidade agia sobre os 200 machos adultos, então o
# número de machos disponíveis para acasalar CAÍA com sigma_z: cerca de 198 com
# sigma_z = 0.2 e cerca de 124 com sigma_z = 2.0, porque a fração que sobrevive é
# 1/sqrt(1 + 2*gamma*sigma_z^2). Como o número de fêmeas e o k não mudavam, o
# mesmo número de arestas se repartia entre menos machos e o grau médio dos machos
# subia de ~5.1 para ~8.1 ao longo do gradiente. Isso mexia sozinho em Is,
# centralização e aninhamento, sem nenhuma relação com a escolha feminina, e
# confundia justamente o eixo dos Estudos 1 e 3.
# Agora a seleção natural muda QUAIS machos estão disponíveis (a distribuição do
# traço, que é o que queremos) sem mudar QUANTOS (que era o confundimento).
#
# Devolve ÍNDICES e não valores, para que características pareadas (o p que o
# macho carrega no Estudo 3, e o par (z, p) no Estudo 4) acompanhem o mesmo macho.
# =====================================================================
# DOIS REGIMES, e a diferença entre eles é biológica e não técnica.
#
# "teto" — o comportamento até aqui. Cada juvenil sobrevive com probabilidade V,
#   de forma independente, e o censo é quem sobrou, até o limite de N_adultos.
#   200 é um MÁXIMO, e o tamanho da população é um resultado do modelo: a
#   viabilidade é mortalidade absoluta. O problema aparece quando o traço se
#   afasta muito de phi: V desaba para todos ao mesmo tempo e o censo cai a
#   punhados, o que muda N junto com o tratamento.
#
# "cota" — sorteia sempre exatamente N_adultos entre os juvenis, com peso
#   proporcional a V. 200 é a CAPACIDADE DE SUPORTE, e a viabilidade decide
#   QUAIS machos ocupam as vagas, nunca QUANTAS vagas há. A população fica
#   regulada por densidade e N deixa de depender do tratamento.
#
# O sorteio da cota é feito em escala logarítmica de propósito. Com o traço
# longe de phi, V = exp(-gamma (z-phi)^2) chega a 1e-300 e vira zero em ponto
# flutuante, e aí todos os pesos seriam zero e o sorteio degeneraria. O truque
# de Gumbel (chave = log(peso) + ruído de Gumbel, e ficar com as N maiores) faz
# amostragem sem reposição com probabilidade proporcional ao peso sem nunca
# calcular o peso em si.
selecionar_machos_adultos <- function(z_juv, N_adultos, phi = 5, gamma = 0.2,
                                      selecao_natural = TRUE,
                                      regime = c("teto", "cota")) {
  regime <- match.arg(regime)
  n <- length(z_juv)

  if (!selecao_natural) {
    # V_j = 1: nenhuma mortalidade seletiva, o censo é uma amostra aleatória
    return(if (n <= N_adultos) seq_len(n) else sample.int(n, N_adultos))
  }

  if (regime == "cota") {
    log_V   <- -gamma * (z_juv - phi)^2
    chaves  <- log_V - log(-log(runif(n)))
    return(order(chaves, decreasing = TRUE)[seq_len(min(N_adultos, n))])
  }

  V   <- exp(-gamma * (z_juv - phi)^2)
  idx <- which(runif(n) <= V)

  if (length(idx) > N_adultos) {
    # sobraram mais do que as vagas: censo aleatório entre os sobreviventes
    idx <- idx[sample.int(length(idx), N_adultos)]
  } else if (length(idx) < 2) {
    # trava de segurança (equivalente ao antigo ensure_min_survivors): a rede
    # precisa de ao menos 2 machos para as métricas fazerem sentido
    idx <- order(V, decreasing = TRUE)[seq_len(min(2, n))]
  }
  idx
}

# =====================================================================
# A REGRA DE ESCOLHA (decisão da reunião com o Miudo, 2026-08)
# =====================================================================
# São duas famílias clássicas na literatura de escolha de parceiro, e a
# diferença entre elas é biológica e não técnica: elas supõem coisas
# diferentes sobre o que a fêmea consegue fazer.
#
# "sequencial" — regra de umbral fixo (Janetos 1980; Real 1990). A fêmea
#   avalia um macho de cada vez, decide na hora, nunca compara nem volta
#   atrás, e PARA assim que junta k parceiros. É o que o modelo fazia até
#   agora. Barata cognitivamente, e realista quando os machos aparecem
#   espalhados no tempo ou no espaço.
#
#   O problema que isso trouxe: com a parada antecipada, A_max deixava de
#   ser o número de machos avaliados e virava um teto que quase nunca era
#   alcançado. Com a curva aleatória e k = 5, a fêmea junta 5 aceites em
#   umas 10 avaliações, então o cenário A_max = 200 e o cenário A_max = 40
#   eram na prática o mesmo: o custo de busca que dizíamos modelar não
#   chegava a ser pago.
#
# "best_of_n" — comparação em pool. A fêmea avalia os A_max machos, todos,
#   e só depois escolhe. É o default agora. Supõe que ela consegue amostrar
#   antes de decidir, que é o típico de leks e agregações.
#
#   Aqui a escolha tem dois passos, e os dois importam. Primeiro cada macho
#   avaliado é aceitável ou não, com probabilidade P_ij, que é o filtro da
#   curva de preferência. Depois, entre os aceitáveis, ela fica com os k de
#   maior P_ij. Manter o primeiro passo é o que preserva duas coisas que o
#   modelo precisa: a exigência s continua importando (ela governa quantos
#   passam o filtro), e uma fêmea que não aceita ninguém continua ficando
#   sem acasalar, que é a variância de fitness de que o estudo dos machos
#   depende.
#
#   O filtro do primeiro passo não é um detalhe de implementação. Uma
#   versão sem ele, em que a fêmea ficasse direto com os k machos mais bem
#   ajustados, quebraria duas coisas: a exigência s viraria um parâmetro
#   inerte, porque o ranking só depende da ORDEM que a curva induz e
#   exp(-s d^2) é monótona em d para qualquer s > 0; e toda fêmea
#   conseguiria exatamente k parceiros, de modo que NENHUMA ficaria sem
#   acasalar. Sem variância de sucesso reprodutivo entre fêmeas não há
#   seleção sobre a preferência, e o estudo dos machos variando deixaria de
#   funcionar. Foi por isso que essa variante foi descartada.
#
# Nas duas regras o ranking por P_ij faz a coisa certa em cada curva:
# gaussiana ordena do mais parecido ao mais diferente, u-shaped o inverso,
# sigmoide do maior z ao menor, e a aleatória empata tudo — e como a ordem
# de avaliação já é um sorteio, o empate se resolve ao acaso, que é
# exatamente o que "não discriminar" quer dizer.
# =====================================================================
mate_with_survivors <- function(male_z_surv, female_p, female_s, tipo_selecao,
                                min_cop = 1, max_cop = 5, encounters_n = 200,
                                k_fixo = NULL,
                                regra = c("best_of_n", "sequencial")) {
  regra <- match.arg(regra)
  n_m <- length(male_z_surv); n_f <- length(female_p)
  # k_fixo aceita um escalar (todas as fêmeas com o mesmo teto) ou um vetor com
  # um valor por fêmea. O vetor serve ao Estudo 5, em que o teto é da TEMPORADA
  # e vai sendo gasto ao longo das rondas, de modo que cada fêmea chega a cada
  # ronda com uma cota diferente. Com escalar o comportamento é o de sempre, e
  # o consumo de números aleatórios não muda em nenhum dos dois casos.
  matings_per_female <- if (!is.null(k_fixo)) rep_len(as.integer(k_fixo), n_f) else sample(min_cop:max_cop, n_f, replace = TRUE)
  M <- matrix(0L, nrow = n_m, ncol = n_f)

  prob_aceite <- function(z, p_i, s_i) {
    if (tipo_selecao == "uniform")       rep(0.5, length(z))
    else if (tipo_selecao == "gaussian") exp(-s_i * (z - p_i)^2)
    else if (tipo_selecao == "sigmoid")  1 / (1 + exp(-s_i * (z - p_i)))
    else if (tipo_selecao == "u-shaped") 1 - exp(-s_i * (z - p_i)^2)
    else stop("tipo_selecao desconhecido: ", tipo_selecao)
  }

  # Quantos machos cada fêmea AVALIOU e quantos ACEITOU, antes de o teto k
  # cortar. São os dois números que faltavam para separar as três coisas que
  # limitam a poliandria: a busca (avaliados), a exigência da curva (aceitos)
  # e o teto (k). Sem eles, só se via o resultado dos três juntos.
  #
  # Os avaliados também registram um efeito que era invisível: quando o censo
  # de machos encurta, `n_aval <- min(encounters_n, n_m)` faz o tratamento de
  # A_max deixar de valer, e até agora nada gravava isso.
  n_avaliados <- integer(n_f)
  n_aceitos   <- integer(n_f)

  for (i in seq_len(n_f)) {
    p_i <- female_p[i]; s_i <- female_s[i]; k_i <- matings_per_female[i]

    # SEM reposição: A_max é o número de machos DISTINTOS avaliados
    # (decisão da reunião com Erika e Miudo). A ordem é um sorteio novo
    # para cada fêmea, então não existe viés de posição.
    n_aval    <- min(encounters_n, n_m)
    avaliados <- sample(seq_len(n_m), size = n_aval, replace = FALSE)
    P         <- prob_aceite(male_z_surv[avaliados], p_i, s_i)
    n_avaliados[i] <- n_aval

    escolhidos <-
      if (regra == "sequencial") {
        aceitos <- integer(0)
        for (j in seq_len(n_aval)) {
          if (length(aceitos) >= k_i) break          # PARA ao atingir k
          if (runif(1) <= P[j]) aceitos <- c(aceitos, avaliados[j])
        }
        # Aqui o número de aceitos é CENSURADO em k, porque a fêmea para ao
        # atingi-lo. Não é a taxa de aceite da curva, e não se compara com a
        # do best_of_n. Fica gravado do mesmo jeito, para não haver um NA
        # silencioso, mas quem ler precisa saber disso.
        n_aceitos[i] <- length(aceitos)
        aceitos

      } else {                                       # best_of_n
        aceitos <- which(runif(n_aval) <= P)         # avalia TODOS, sem parar
        n_aceitos[i] <- length(aceitos)              # ANTES de o teto cortar
        if (length(aceitos) > k_i)                    # e só então compara
          aceitos <- aceitos[order(P[aceitos], decreasing = TRUE)][seq_len(k_i)]
        avaliados[aceitos]
      }

    if (length(escolhidos)) M[escolhidos, i] <- 1L
  }

  # Vão como atributos e não como uma lista, de propósito: assim a função
  # continua devolvendo uma matriz e nenhum dos motores precisa mudar.
  attr(M, "n_avaliados") <- n_avaliados
  attr(M, "n_aceitos")   <- n_aceitos

  # SEM regra de escape (decisão Erika/Miudo, 2026-07): uma fêmea que não
  # aceita nenhum macho fica SEM acasalar e deixa 0 filhotes. Isso cria
  # variância de fitness entre fêmeas, que é condição necessária para a
  # preferência poder estar sob seleção no estudo dos machos variando.
  M
}

# =====================================================================
# EXECUÇÃO PARALELA DE CENÁRIOS (com backup e retomada)
# =====================================================================
# Roda os cenários PENDENTES em blocos, repartindo cada bloco entre vários
# núcleos com parallel::mclapply. O backup é salvo ao fim de cada bloco, então
# a retomada ("resume mágico") continua funcionando igual à versão serial.
#
# IMPORTANTE — os números não mudam: a semente é definida DENTRO de cada tarefa
# (set.seed(seed_base + i)), exatamente como na versão em série. Portanto o
# resultado do cenário i é idêntico ao que a execução sequencial produziria.
# A paralelização só muda a ORDEM em que os cenários são calculados.
#
#   cenarios       data.frame do desenho experimental (uma linha por cenário)
#   lista          lista de resultados (NULL onde ainda falta)
#   arquivo_backup caminho do .rds de backup
#   simular_i      função(i) que roda o cenário i e devolve o data.frame
#   n_cores        núcleos a usar
# =====================================================================
rodar_cenarios <- function(cenarios, lista, arquivo_backup, simular_i,
                           n_cores = 5, seed_base = 2026, tamanho_bloco = NULL,
                           idx_global = NULL) {
  # idx_global: índice ORIGINAL de cada cenário no desenho completo. Serve para que
  # a semente seja set.seed(seed_base + idx_global[i]) mesmo quando rodamos só um
  # subconjunto de réplicas em cada máquina — assim o cenário produz EXATAMENTE o
  # mesmo resultado que produziria numa corrida única e inteira.
  if (is.null(idx_global)) idx_global <- seq_len(nrow(cenarios))

  if (.Platform$OS.type == "windows" && n_cores > 1) {
    warning("mclapply não paraleliza no Windows; rodando com 1 núcleo.")
    n_cores <- 1
  }
  if (is.null(tamanho_bloco)) tamanho_bloco <- max(1, n_cores * 20)

  pendentes <- which(vapply(lista, is.null, logical(1)))
  if (length(pendentes) == 0) { cat("Nada pendente: todos os cenários já estão prontos.\n"); return(lista) }

  cat(sprintf("Pendentes: %d de %d cenários | %d núcleos | blocos de %d\n",
              length(pendentes), nrow(cenarios), n_cores, tamanho_bloco))
  flush.console()

  blocos <- split(pendentes, ceiling(seq_along(pendentes) / tamanho_bloco))
  t0 <- Sys.time(); feitos <- 0L; falhas <- 0L

  for (b in seq_along(blocos)) {
    idx <- blocos[[b]]

    res <- parallel::mclapply(idx, function(i) {
      set.seed(seed_base + idx_global[i])   # semente pelo índice GLOBAL
      tryCatch(simular_i(i), error = function(e) NULL)
    }, mc.cores = n_cores)

    for (j in seq_along(idx)) {
      r <- res[[j]]
      if (!is.null(r) && !inherits(r, "try-error") && is.data.frame(r) && nrow(r) > 0) {
        lista[[idx[j]]] <- r
      } else {
        falhas <- falhas + 1L
      }
    }

    # Backup ao fim de cada bloco, gravado num arquivo temporário e só depois
    # renomeado. Em 21/12/2026 o Mac travou no meio de um saveRDS e o backup
    # ficou com 0 bytes, perdendo os blocos já feitos; com a troca de nome, um
    # corte no meio da gravação deixa intacto o backup do bloco anterior.
    tmp_backup <- paste0(arquivo_backup, ".tmp")
    saveRDS(lista, tmp_backup)
    file.rename(tmp_backup, arquivo_backup)
    feitos <- feitos + length(idx)
    dt     <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
    resta  <- (length(pendentes) - feitos) * dt / feitos
    cat(sprintf("Bloco %d/%d | %d/%d cenários | %.1f min decorridos | ~%.0f min restantes | falhas: %d\n",
                b, length(blocos), feitos, length(pendentes), dt, resta, falhas))
    flush.console()
  }

  if (falhas > 0) cat(sprintf("ATENÇÃO: %d cenários falharam e ficaram NULL.\n", falhas))
  lista
}

# ---------------------------------------------------------------------
# Uma única geração, sem herança
# ---------------------------------------------------------------------
simulate_controle <- function(N_machos = 200, N_femeas = 200,
                              sigma_z = 1.0, sigma_p = 1.0, sigma_s = 0.2,
                              phi = 5, gamma = 0.2,
                              tipo_selecao = "gaussian", encounters_n = 200,
                              selecao_natural = TRUE, k_fixo = NULL,
                              fecundidade_base = 50,
                              regra = c("best_of_n", "sequencial"),
                              regime_censo = c("teto", "cota"),
                              # Devolve também a rede e as características, para
                              # poder desenhar a réplica que os dados escolheram.
                              # É só cópia de objetos que já existem, sem chamar
                              # nada que sorteie, então o consumo de números
                              # aleatórios é idêntico com ou sem.
                              return_details = FALSE) {
  regra        <- match.arg(regra)
  regime_censo <- match.arg(regime_censo)

  # (1) Sorteio da população: nada vem de geração anterior.
  # Os machos são sorteados como JUVENIS, porque é sobre eles que a viabilidade
  # age. O tamanho do pool é o mesmo dos outros estudos, ou seja, o que a
  # fecundidade produziria, para que o censo adulto seja comparável entre eles.
  N_juvenis  <- N_femeas * fecundidade_base %/% 2
  male_z_juv <- pmax(0, rnorm(N_juvenis, phi, sigma_z))
  female_p   <- pmax(0, rnorm(N_femeas, phi, sigma_p))
  female_s   <- pmax(0, rnorm(N_femeas, mean = 2, sd = sigma_s))

  # (2) Censo de adultos constante (mesma regra dos outros estudos).
  # Aqui a seleção natural é puramente um filtro ecológico: muda quais machos
  # estão disponíveis, mas não tem consequência evolutiva porque não existe
  # geração seguinte. E, com o censo constante, ela também não muda quantos são.
  idx_adultos <- selecionar_machos_adultos(male_z_juv, N_machos, phi, gamma,
                                           selecao_natural, regime_censo)
  male_z_surv <- male_z_juv[idx_adultos]

  # (3) Rede de acasalamentos (mesma função dos outros estudos, sem regra de escape)
  M <- mate_with_survivors(male_z_surv, female_p, female_s, tipo_selecao,
                           encounters_n = encounters_n, k_fixo = k_fixo, regra = regra)
  metrics <- calc_metrics_from_M(M, k_alvo = k_fixo)

  saida <- data.frame(
    tipo_selecao = tipo_selecao, regra = regra, regime_censo = regime_censo,
    sigma_p = sigma_p, sigma_z = sigma_z,
    encounters_n = encounters_n,
    k_fixo = ifelse(is.null(k_fixo), NA_integer_, as.integer(k_fixo)),
    selecao_natural = selecao_natural,
    zbar_males = mean(male_z_surv), varz_males = var(male_z_surv),
    pbar_femeas = mean(female_p),   varp_femeas = var(female_p),
    n_machos_surv = length(male_z_surv),
    metrics
  )

  if (return_details)
    return(list(dados_tabela = saida,
                rede = list(M = M, male_z = male_z_surv, female_p = female_p,
                            geracao = 1L, metrics = metrics)))
  saida
}
