# Tiempo Ecológico

Modelo baseado em indivíduos de escolha de parceiro pelas fêmeas numa única
estação reprodutiva, sem evolução. A pergunta: como a variação da preferência
entre as fêmeas monta a rede de acasalamento, que estrutura essa rede tem, e
como uma infecção sexualmente transmissível (IST) se espalha por ela.

O artigo tem três partes, como o Miúdo propôs na reunião de 17/12/2026:

1. **Montagem.** As fêmeas encontram machos e escolhem parceiros.
2. **Estrutura.** Modularidade, aninhamento, tribos e números de parceiros ao
   longo do gradiente de σp, o desvio-padrão da preferência entre as fêmeas.
3. **Dinâmica sobre a rede.** Uma IST introduzida num indivíduo, que não muda o
   traço dos machos nem a rede, porque se espalha mais depressa do que a
   população evolui.

A evolução, a demografia e a coevolução ficam para um segundo artigo.

## Estado

| Etapa | Situação |
|---|---|
| Estudo 1: redes simuladas | Pronto: 705 600 redes |
| Estudo 1: revisão | Pronta (NOTA_00, 28/12/2026) |
| Estudo 1: 800 redes a mais em 197 combinações | Pronto: 157 600 redes, e todas as combinações cumprem o critério de precisão |
| Estudo 1: efeito do σp e página interativa | Pronto: `Estudo1_interativo.html` |
| Escolha do σz e do k da IST | Por fazer, com a razão escrita na NOTA_00 antes de rodar a IST |
| IST sobre as redes | Por fazer |

O que está decidido e o que continua aberto está no fim de
`NOTA_00_linha_do_tempo.md`.

## O modelo, em resumo

- 200 machos e 200 fêmeas. O traço de cada macho vem de uma normal com média 5 e
  desvio-padrão σz, e a preferência de cada fêmea, de uma normal com média 5 e
  desvio-padrão σp.
- Cada fêmea avalia A_max machos distintos, sorteados. Ela aceita cada um com a
  probabilidade dada pela sua curva de preferência e acasala com no máximo k dos
  aceitos, os de maior probabilidade.
- Uma fêmea que não aceita nenhum macho fica sem acasalar.

| Curva | Nome no código | O que a fêmea aceita mais |
|---|---|---|
| Aleatória | `uniform` | Todos os machos com a mesma probabilidade, 0,5 |
| Gaussiana | `gaussian` | Machos de traço próximo da sua preferência |
| Sigmoide | `sigmoid` | Machos de traço mais alto |
| Disruptiva | `u-shaped` | Machos de traço distante da sua preferência |

O Estudo 1 cruza as 4 curvas com 7 valores de σp e 7 de σz (0,2 a 2,0), 6 de
A_max (5, 10, 20, 40, 80 e 200) e 3 de k (5, 10 e 20): 3528 combinações, com 200
redes em cada uma.

## O que há aqui

| Arquivo | Para quê |
|---|---|
| `00_modelo.R` | O modelo, as medidas da rede e a execução em paralelo |
| `01_Estudo1_desenho.R` | As combinações, as sementes e as pastas do Estudo 1 |
| `02_Estudo1_simular.R` | Simula as redes |
| `03_Estudo1_revisar.R` | Integridade, coerência, precisão, panorama e comparação com agosto |
| `04_Estudo1_redes_adicionais.R` | As 800 redes a mais nas combinações menos precisas |
| `05_Estudo1_dados_da_pagina.R` | O efeito do σp em cada medida, e a montagem da página interativa |
| `Estudo1_interativo_modelo.html` | O texto e o código da página, sem os dados |
| `Estudo1_interativo.html` | A página pronta, em espanhol, gerada pelo script 05: abre com dois cliques |
| `Proposta_IST_interativa.html` | Proposta para discutir com o Miúdo: a IST sem tempo e com tempo, como ilustração e sem resultados |
| `Resultados/Estudo1/Dados/` | As redes: uma linha por rede, com as suas medidas |
| `Resultados/Estudo1/Revisao/` | As tabelas e as figuras da revisão |
| `NOTA_00_linha_do_tempo.md` | As decisões, com data, e o que continua aberto |
| `ESTILO_de_escrita.md` | As regras de escrita |
| `CLAUDE.md` | Instruções de trabalho para o Claude |

### Os dados

| Arquivo em `Resultados/Estudo1/Dados/` | Conteúdo |
|---|---|
| `redes_rep1-100.rds`, `redes_rep101-200.rds` | As 705 600 redes do desenho |
| `rodada_agosto.rds` | A rodada de agosto de 2026, com 20 réplicas, usada só na comparação |
| `redes_adicionais_rep201-1000.rds` | As 800 redes a mais das 197 combinações |

As colunas que mais se usam:

| Coluna | O que é |
|---|---|
| `tipo_selecao` | A curva de preferência |
| `sigma_p`, `sigma_z` | σp e σz |
| `encounters_n` | A_max, os machos distintos que cada fêmea avalia |
| `k_fixo` | k, o máximo de parceiros por fêmea |
| `replica` | A réplica, de 1 a 200 no desenho original |
| `Modularity`, `Nestedness`, `Centralization` | Modularidade (Louvain), aninhamento (NODF) e centralização |
| `I_s` | Oportunidade de seleção sexual: a variância do número de parceiras dos machos dividida pelo quadrado da média |
| `n_tribos` | Grupos de indivíduos sem nenhuma parceria entre um grupo e outro |
| `maior_componente` | Indivíduos na maior tribo; `frac_maior_componente` é a fração da população de 400 |
| `prop_femeas_sem_acasalar`, `prop_machos_sem_acasalar` | Indivíduos sem parceiro, por sexo |
| `grau_medio_femeas`, `grau_medio_machos` | Número médio de parceiros, entre os que acasalaram |

## Como rodar

Da raiz do projeto. As redes já estão gravadas, então para refazer as tabelas e
as figuras basta o script 03:

```bash
LC_ALL=en_US.UTF-8 Rscript 03_Estudo1_revisar.R
```

O panorama do script 03 inclui as redes a mais do script 04. Ao refazer tudo do
zero, a ordem é 02, 03, 04 (`MODO=rodar` e `MODO=revisar`) e 03 outra vez.

A página interativa se refaz com o script 05. As correções de texto vão em
`Estudo1_interativo_modelo.html`, porque `Estudo1_interativo.html` é gerado:

```bash
LC_ALL=en_US.UTF-8 Rscript 05_Estudo1_dados_da_pagina.R
```

Para conferir que o modelo ainda produz as mesmas redes, depois de editar
`00_modelo.R`:

```bash
MODO=teste Rscript 04_Estudo1_redes_adicionais.R
```

Pacotes de R: igraph, bipartite, data.table, ggplot2 e patchwork.

## Origem

O código do Estudo 1 veio de `solimarygh/redes_sexuais_cap1` (commit 86a8846),
com os arquivos renomeados. O cabeçalho de cada script diz de qual arquivo ele
saiu. Os Estudos 2 a 5 e o artigo da IST já escrito continuam lá.

| Aqui | Em `redes_sexuais_cap1` |
|---|---|
| `00_modelo.R` | `01_metricas_e_utilitarios.R` e `Fase_Controle.R` |
| `01_Estudo1_desenho.R`, `02_Estudo1_simular.R` | `Fase_Controle.R` |
| `03_Estudo1_revisar.R` | `39_Revisao_Estudo1_TE.R` |
| `04_Estudo1_redes_adicionais.R` | `40_Redes_adicionais_Estudo1.R` |

Solimary García Hernández (IB-USP, FAPESP), Erika M. Santana (UNIFESP
Diadema) e Paulo R. Guimarães Jr.
