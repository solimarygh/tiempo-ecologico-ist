# As notas em ordem: o que se decidiu, e quando

Este documento reúne em ordem cronológica as decisões do artigo Tiempo
Ecológico, com a data de cada uma, e termina com duas listas: o que está
decidido e o que continua aberto. As decisões anteriores (o modelo, os Estudos
1 e 2, o artigo da IST) estão na NOTA_00 de `solimarygh/redes_sexuais_cap1`;
a entrada de 17/12/2026 abaixo foi copiada de lá.

---

## 17 de dezembro de 2026: reunião com o Miúdo, a ideia de juntar o Estudo 1 e a epidemia (nada fechado)

**Nada disto está decidido.** É o registro de uma ideia que surgiu no fim da
reunião, e que ainda vamos discutir com o Miúdo. A decisão de 19/11 (o artigo da
IST separado dos Estudos 1 e 2) continua valendo até essa conversa.

**A ideia.** Um artigo ecológico de redes, numa só geração e sem evolução, com
três partes: a montagem da rede (as fêmeas escolhem, como no Estudo 1), a
estrutura que resulta (modularidade, aninhamento e números de parceiros ao longo
do gradiente de σp, com um só valor de σz, o da epidemia) e a dinâmica de uma
infecção sobre essa rede. Para o Miúdo, essas três partes fazem um artigo de
redes completo. A evolução, a demografia e a coevolução (parasita e hospedeiro,
machos e fêmeas) ficam para um segundo artigo, porque cada uma pede decisões em
parte arbitrárias e alonga o texto e o material suplementar.

O que se manteria: transmissão simétrica entre os sexos; o número de machos que
cada fêmea encontra (A_max) como componente ecológico; um modelo só com
suscetíveis e infectados, em que a infecção não muda o traço do macho, porque se
espalha mais depressa do que a população evolui.

Forma: o artigo iria como anexo do relatório à FAPESP (relatório curto, anexo
com o rascunho do artigo), com o link da página interativa, capturas e uma
explicação de como usá-la. O Miúdo disse que a prioridade é fechar bem o
relatório e pensar no próximo passo da Solimary, e não publicar os dois artigos;
quer pelo menos um com ela.

**As medidas que o Miúdo pediu.** O número médio de infectados; quanto o
resultado varia conforme quem é o primeiro infectado (numa rede aninhada, um
surto que começa na periferia pode não infectar ninguém, e um que começa no
indivíduo mais conectado pode infectar quase todos); e o tempo até o número
final de infectados. Ele propôs montar a rede e depois simular a infecção sobre
ela com o tempo correndo (a cada passo, um infectado tenta transmitir por alguma
das suas parcerias, numa certa ordem), com a justificativa de que a infecção não
muda a rede, como nas simulações de um traço que evolui sobre uma filogenia já
montada. Pediu que a Solimary escreva o código e o compartilhe.

**O caminho que a Solimary prefere propor.** Manter o tratamento que o artigo da
IST já usa (percolação de ligações, sem tempo, a ordem das parcerias ignorada),
se ele continuar viável e defensável para os revisores, e levar essa proposta ao
Miúdo com bons argumentos. Argumentos já disponíveis: (1) com a transmissão por
parceria com probabilidade T, a infecção pode não chegar a todo o componente
mesmo havendo ligações, e aparecem os dois regimes que o Miúdo descreveu (a
infecção se extingue ou se espalha), que no modelo atual são o T_c e o corte de
surto grande; (2) ignorar a ordem dá o maior surto que a rede permite, um limite
superior para o surto de um modelo com tempo (Rocha et al. 2011), o que já está
nos Métodos; (3) a variação conforme o primeiro infectado sai dos dados atuais,
sem tempo: a variância do tamanho do surto entre as introduções de cada rede,
que hoje não é registrada de forma explícita mas sai das mesmas tiradas. Só o
tempo até o número final de infectados exige o tempo no modelo.

Se o tempo entrar, decisões a tomar antes do código: passos discretos ou tempo
contínuo; quantas cópulas por parceria (fixo ou ao acaso); se a estação tem fim
(a infecção pode parar no meio) ou se roda até não haver mais transmissões
possíveis; e que parte do Estudo 1 entra (valor de σz, valores de A_max, mesmas
redes ou redes novas com o desenho do artigo da IST).

**Repositório.** O artigo novo teria um repositório próprio, "Tiempo Ecológico",
só com o que ele usa. A Solimary vai criá-lo no GitHub.


## 17 de dezembro de 2026, mais tarde: a sequência do artigo (proposta)

O Estudo 1 entra como o panorama inicial da estrutura em toda a matriz σp × σz,
e é a partir dele que se escolhe a fatia em que se estuda a IST, como se
pensava fazer no início do Estudo 4. A sequência proposta:

1. **Fechar os ajustes do Estudo 1** (decididos com o Miúdo em 17/12, ver a
   NOTA_00 de `redes_sexuais_cap1`): A_max = 20 no desenho, o NODF só entre os
   machos relativo às redes reconectadas, cerca de 100 réplicas com critério de
   precisão, a comparação de modularidade entre o Louvain e o Louvain bipartido
   numa amostra (material suplementar), e o curveball em C++.
2. **Fixar, antes de rodar, o critério que escolhe o σz da IST.** O critério não
   pode usar a estrutura nem a IST que se quer mostrar. Duas opções: σz = 1 como
   escala de referência (σp lido como múltiplo de σz, como em Millan et al. 2020
   e no artigo da IST), ou outro critério escrito aqui com data, que use só a
   curva aleatória.
   *Posição da Solimary (17/12), a discutir com o Miúdo:* o Estudo 1 é
   exploratório, feito justamente para orientar a etapa seguinte, de modo que
   escolher a combinação depois de vê-lo não é um teste de hipótese a
   posteriori. Ela prefere escolher um σz que faça sentido biológico, e o de
   Millan et al. (2020) lhe parece bom. Para que a escolha fique defensável: a
   combinação escolhida e a razão ficam escritas aqui com data antes de rodar a
   IST, o artigo diz que ela saiu da exploração do Estudo 1, e a IST roda sobre
   redes novas, com sementes distintas das do Estudo 1.
3. **Rodar o Estudo 1 completo**: o panorama da modularidade, do aninhamento e
   dos números de parceiros na matriz σp × σz.
4. **Tomar a fatia escolhida**: o gradiente inteiro de σp, com o σz escolhido.
5. **A IST sobre essa fatia**, com o tratamento do artigo da IST (percolação sem
   tempo, T_c, reconexão, gradiente de A_max), mais a variação do tamanho do
   surto conforme o primeiro infectado. Se o tempo até o número final de
   infectados entrar, entra aqui.
6. **Escrever** com as três partes: montagem, estrutura e propagação.

**Duas decisões antes do passo 1.**

- *O artigo da IST já escrito.* O artigo novo o absorveria, porque a parte de
  propagação seria quase a mesma. Isso muda a decisão de 19/11, que o mantinha
  separado.
- *O mesmo desenho nos dois estudos.* Se as redes do Estudo 1 alimentam a IST,
  o Estudo 1 precisa da mesma regra de escolha, do mesmo N, do mesmo k e dos
  mesmos A_max da IST. Hoje o Estudo 1 usa A_max = 10, 40 e 200, e a IST usa 20
  como valor principal e um gradiente de 5 a 200. O mais simples é rodar o
  Estudo 1 com o gradiente da IST e usar as mesmas redes na propagação.


## 17 de dezembro de 2026, noite: o artigo novo absorve o da IST, e o desenho é um só

Decidido pela Solimary:

- **O artigo novo absorve o artigo da IST já escrito.** Tudo o que existe dele
  (os dois Rmd, os apêndices, os scripts 30 a 37, a página interativa, as
  apresentações) fica em `redes_sexuais_cap1` como referência, sem apagar nada.
- **O Estudo 1 é a base da IST, e os desenhos têm que coincidir.**

O que hoje difere entre os dois, e precisa ser reconciliado antes de rodar o
Estudo 1 de novo (valores de `Fase_Controle.R` e de `30_desenho_IST.R`):

| | Estudo 1 hoje | IST hoje |
|---|---|---|
| Regra de escolha | melhor de *n*, sem regra de escape | a mesma (o passo 1 da IST usa o motor dos Estudos 1 e 2) |
| Machos e fêmeas | 200 e 200 | 200 e 200 |
| σp | 0.2 a 2.0, sete valores | os mesmos sete |
| σz | os mesmos sete valores, cruzados com σp | 1 |
| A_max | 10, 40 e 200 | 20 (principal) e o gradiente 5, 10, 20, 40, 80, 200 |
| k | 5, 10 e 20 | 5 (3 e 10 na sensibilidade) |
| Seleção natural | com e sem | sem |
| Réplicas | 20 (exploração); cerca de 100 decidido em 17/12 | 200 redes por combinação |

Para coincidir, o Estudo 1 passaria a usar o gradiente de A_max da IST (5, 10,
20, 40, 80, 200). Ficam abertos: se k = 10 e 20 continuam no Estudo 1 ou se o
Estudo 1 fica com k = 5 e os outros k vão para a sensibilidade, como na IST; e
se a metade com seleção natural entra num artigo sem evolução (a seleção de
viabilidade age dentro da geração e é ecológica, mas acrescenta uma decisão de
desenho).

As redes da IST continuam sendo novas, com sementes distintas das do Estudo 1:
o mesmo desenho, e não as mesmas redes, porque o Estudo 1 é o que escolhe a
fatia (entrada anterior).


## 21 de dezembro de 2026: o Estudo 1 rodou completo, e o que revisar primeiro

**Estado.** O Estudo 1 rodou no Mac da Solimary com o desenho de 17/12
(`Fase_Controle.R` em `redes_sexuais_cap1`, commit ad875ac e seguintes): 4
curvas × 7 σp × 7 σz × 6 A_max (5, 10, 20, 40, 80, 200) × 3 k (5, 10, 20) ×
200 redes = 705 600 redes, sem seleção natural, com as tribos e o maior
componente gravados em cada rede. Rodou em duas metades, sem falhas:

- `Resultados_Artigo/Fase_Controle/Dados/resultados_Controle_TE_rep1-100.rds`
  (352 800 linhas, 28 MB)
- `Resultados_Artigo/Fase_Controle/Dados/resultados_Controle_TE_rep101-200.rds`
  (352 800 linhas, 28 MB)

Os arquivos estão só no Mac (os `.rds` ficam fora do git). A próxima conversa
começa com a Solimary trazendo os dois.

Sobre a máquina: o MacBook Air tem 8 núcleos (4 de desempenho). Com
`N_CORES=20` travou e o backup ficou com 0 bytes; com `N_CORES=6` cada metade
levou cerca de uma hora. O backup agora é gravado por troca de nome (commit
75e8ad3), e um corte no meio da gravação não o apaga mais.

**O que revisar primeiro, na ordem:**

1. **Precisão**, com o critério de 13/12 (NOTA_00 de `redes_sexuais_cap1`): a
   meia-largura do intervalo de 95% da média de cada medida de rede, em cada
   combinação, contra o alvo de 0,1 desvio-padrão do estudo inteiro. Dizer
   quantas combinações passam e nomear as que não passam.
2. **O panorama das tribos e do maior componente** na matriz σp × σz, por
   curva, A_max e k.
3. **A comparação com a rodada de agosto** nas combinações em comum (A_max =
   10, 40 e 200, sem seleção natural), para conferir que o desenho novo
   reproduz o antigo.

Depois disso, com o panorama em mãos: escolher o σz e o k da IST, com a razão
escrita aqui com data antes de rodar a IST (entradas de 17/12). Continuam
pendentes, de antes: o modelo nulo do curveball (modularidade e NODF relativos)
e a comparação de modularidade entre o Louvain e o Louvain bipartido, com o
critério proposto em 17/12 ainda a confirmar.

## 28 de dezembro de 2026: a revisão do Estudo 1 (precisão, panorama e comparação com agosto)

A revisão seguiu a ordem de 21/12 e não rodou nenhuma simulação nova. O σz e o k
da IST continuam por escolher. As tabelas e as figuras saem de
`39_Revisao_Estudo1_TE.R`, em `redes_sexuais_cap1`, e ficam em
`Resultados_Artigo/Fase_Controle/Revisao_TE/`. As duas verificações de coerência
rodaram à parte e ainda não estão nesse script.

**Integridade.** As duas metades somam 705 600 redes: 3528 combinações com 200
réplicas cada uma, nenhuma repetida e nenhum NA nas medidas.

**Coerência.**

- *k com A_max = 5 e 10.* Com A_max = 5, k = 5, 10 e 20 dão a mesma
  distribuição, e com A_max = 10, k = 10 e 20 também, como esperado, porque
  nenhuma fêmea pode ter mais parceiros do que os machos que encontra. Em 13
  medidas e 196 combinações por par de k, a proporção de diferenças com p < 0,05
  vai de 2,6% a 8,7%, conforme a medida (5% esperado), e a maior diferença, de
  3,9 erros-padrão, fica abaixo do limite corrigido de 4,6.
- *Curva aleatória.* As tribos e o maior componente não mudam com σp nem com σz:
  de 63 testes, 6 dão p < 0,05 (3 esperados), e nenhum resiste à correção de Holm
  (menor p corrigido: 0,16).

**1. Precisão.** O critério de 13/12 calcula o número de redes com o
desvio-padrão da curva aleatória. Por essa conta bastam 60 redes (a medida que
mais pede é o número de tribos), e as 200 cumprem o critério. A revisão aplicou
também uma versão mais exigente, combinação por combinação e com o desvio-padrão
de cada curva: 3331 das 3528 combinações passam em todas as medidas, e 197 falham
em pelo menos uma. A curva aleatória passa em todas.

| Medida | Passam | Não passam | Onde falham | Redes para o pior caso |
|---|---|---|---|---|
| Número de tribos | 3427 | 101 | gaussiana e disruptiva, A_max = 5 e 10 | 729 |
| Maior componente | 3476 | 52 | gaussiana, A_max = 80 (k = 5) e 200 (k = 5 e 10) | 617 |
| Parceiras por macho, entre os machos com parceira | 3492 | 36 | sigmoide (34) e disruptiva (2), A_max = 200 | 543 |
| Aninhamento (NODF) | 3521 | 7 | gaussiana (1), A_max = 80, k = 20; sigmoide (6), A_max = 200, k = 20 | 409 |
| I_s | 3526 | 2 | disruptiva, A_max = 200, k = 5 | 424 |

As outras nove medidas passam nas 3528 combinações: modularidade, centralização,
fêmeas sem parceiro, machos sem parceira, parceiros por fêmea, fêmeas que chegam
a k, número de parcerias, machos aceitos e taxa de aceitação. No pior caso, a
meia-largura é de 1,03 tribo e de 11,4 indivíduos (de 400) no maior componente.
A lista das combinações que falham, uma a uma, está em
`precisao_nao_cumprem.csv`.

**2. Panorama das tribos e do maior componente.** Cada valor é a média das 200
redes de uma combinação, e cada faixa cobre as 49 combinações de σp × σz. O maior
componente vem em % da população de 400.

- *Aleatória.* Com A_max = 5, 4,0 a 4,8 tribos e maior componente de 92% a 93%.
  Com A_max = 10, no máximo 1,06 tribo, e com 20 ou mais, uma só; o maior
  componente passa de 99%.
- *Gaussiana.* Com A_max = 5, as tribos vão de 1,0 (σp = σz = 0,2) a 56 ou 57
  (σp = σz = 2), e o maior componente, de 99% a 9% ou 10%, conforme o k. O máximo
  de tribos cai para 21 ou 22 com A_max = 10 e para cerca de 7 com A_max = 20.
  Com A_max = 200 o k muda o resultado: 1,7 a 10,4 tribos com k = 5, no máximo
  1,9 com k = 10 e no máximo 1,2 com k = 20. Com k = 5, o maior componente fica
  entre 29% e 76%. Uma explicação possível, ainda não testada: cada fêmea
  encontra todos os machos e acasala com os 5 de traço mais próximo da sua
  preferência, e fêmeas de preferências distantes não têm machos em comum.
- *Sigmoide.* No máximo 5,9 tribos em todo o desenho. Com A_max = 200 e k = 5, o
  maior componente reúne 51% a 68% da população.
- *Disruptiva.* Com σp = σz = 0,2, 54 tribos com A_max = 5 e 26 com A_max = 10, o
  canto oposto ao da gaussiana. Com A_max = 200, no máximo 2,8 tribos (k = 5).

*O maior componente pequeno tem duas causas.* Com A_max = 200 e k = 5, o maior
componente da sigmoide e o da disruptiva reúnem pelo menos 95% dos indivíduos com
parceiro: ele é pequeno porque muitos machos ficam sem parceira. Na gaussiana ele
chega a 31% dos indivíduos com parceiro, porque a rede se divide. O
`panorama.csv` traz as duas frações.

**3. Comparação com agosto** (`resultados_Controle_bestOfN.rds`, 20 réplicas).
As 1764 combinações em comum reproduzem a rodada antiga nas 8 medidas de rede que
agosto gravou. As médias das duas rodadas têm correlação acima de 0,999 em cada
medida, e 94% a 95% das diferenças ficam dentro de 2 erros-padrão. Num teste de
permutação, 11 de 11 751 comparações dão p < 0,001, e 11,8 seriam esperadas por
acaso. Agosto não gravou as tribos nem o maior componente, e essas duas medidas
ficam sem comparação.

**A decidir, antes de escolher o σz e o k:** se as 200 redes ficam, pelo critério
de 13/12, ou se as combinações que falham na versão mais exigente ganham mais
redes.

## 28 de dezembro de 2026, mais tarde: 800 redes a mais nas 197 combinações (escrito antes de rodar)

Decidido pela Solimary: as 197 combinações que falham na versão mais exigente do
critério de precisão ganham mais redes. As outras 3331 ficam com 200.

- **Quantas.** 800 redes a mais em cada uma, 1000 no total, o mesmo número para
  as 197. O pior caso pedia 729 redes, e essa conta usa um desvio-padrão estimado
  com 200 redes, com erro de cerca de 5% (10% no número de redes); 1000 deixa
  margem. O número fica fixo: a rodada não para quando a precisão é atingida, nem
  continua até atingi-la.
- **Sementes.** As réplicas 201 a 1000 continuam o índice global de
  `Fase_Controle.R`, sem repetir nenhuma semente das 705 600 redes.
- **Alvo.** Continua sendo 0,1 desvio-padrão das 705 600 redes do desenho
  original, para que as redes novas não o mudem.
- **O que conferir depois.** Quantas das 197 passam com 1000 redes, nomeando as
  que ainda falharem, e se as médias das 800 redes novas concordam com as das 200
  primeiras.

O script é `40_Redes_adicionais_Estudo1.R`, em `redes_sexuais_cap1`. Antes da
rodada, ele regenerou 394 redes já gravadas (réplicas 1 e 200 das 197
combinações) com valores idênticos nas 31 colunas.

## 28 de dezembro de 2026, à tarde: o código e os resultados do Estudo 1 passam para este repositório

Decidido pela Solimary: este repositório guarda tudo o que é preciso para o
Estudo 1 e, depois, para a IST. Vieram de `redes_sexuais_cap1` (commit 86a8846)
o modelo, os scripts do Estudo 1, com nomes novos, as 705 600 redes, a rodada de
agosto e as tabelas e figuras da revisão. O README traz a correspondência entre
os nomes. O repositório continua público, por ora.

- As funções do modelo são cópia literal, sem as da evolução. Conferência: 794
  redes regeneradas aqui são idênticas às gravadas nas 31 colunas, e a revisão
  refeita aqui dá as mesmas quatro tabelas.
- As duas verificações de coerência, que tinham rodado à parte, agora fazem parte
  de `03_Estudo1_revisar.R`.
- As 800 redes a mais das 197 combinações estão rodando em `redes_sexuais_cap1` e
  entram aqui quando terminarem.
- Os scripts da IST ainda não vieram: entram depois da escolha do σz e do k.

## 28 de dezembro de 2026, fim da tarde: com 1000 redes, as 197 combinações passam

As 157 600 redes novas rodaram em 40 minutos no Mac, sem falhas. Estão em
`Resultados/Estudo1/Dados/redes_adicionais_rep201-1000.rds`, e a revisão delas em
`Resultados/Estudo1/Revisao/precisao_197_com_1000_redes.csv`.

- **Precisão.** As 197 combinações passam nas 14 medidas, na versão mais exigente
  do critério. O pior caso é o número de tribos sob a gaussiana, com σp = σz =
  1,5, A_max = 5 e k = 20: a meia-largura é 0,83 do alvo (0,45 tribo). Como as
  outras 3331 já passavam com 200 redes, o Estudo 1 inteiro cumpre o critério.
- **Redes novas contra as 200 primeiras.** A diferença entre as duas médias passa
  de 1,96 erro-padrão em 6,5% de 2632 comparações (de 4,9% a 7,7%, conforme a
  medida; 5% esperado). A maior diferença é de 3,8 erros-padrão, abaixo do limite
  corrigido de 4,3. A proporção fica um pouco acima do esperado, e as
  comparações não são independentes, porque as medidas vêm das mesmas redes.

**O panorama refeito com todas as redes (mesmo dia).** O `panorama.csv` e as três
figuras agora usam as 1000 redes das 197 combinações e as 200 das outras. A tabela
ganhou o número de redes e o erro-padrão das médias de tribos e do maior
componente. Nas 197, a média de tribos mudou no máximo 1,2 (de 43,0 para 41,8, sob
a gaussiana, com σp = 2, σz = 1,2, A_max = 5 e k = 20), e o maior componente, no
máximo 2,7 pontos percentuais (de 83,2% para 80,5%, sob a gaussiana, com σp = 1,5,
σz = 0,5, A_max = 200 e k = 10). As faixas da entrada da revisão, acima, são das
200 primeiras redes. O σz e o k continuam por escolher.

## 28 de dezembro de 2026, noite: o efeito do σp na rede e a página interativa

`Estudo1_interativo.html` reúne os resultados do Estudo 1, em espanhol. O script
`05_Estudo1_dados_da_pagina.R` calcula os números e monta a página. Nenhuma rede
nova foi guardada: a página sorteia redes no navegador só para mostrá-las.

Comparei σp = 2 com σp = 0,2 em cada uma das 126 combinações de σz, A_max e k. Uma
medida "muda" quando a diferença passa de 1,96 erro-padrão. Em cada célula, em
quantas combinações a medida desce / não muda / sobe:

| Medida | Gaussiana | Sigmoide | Disruptiva |
|---|---|---|---|
| Machos sem parceira | 96 / 1 / 29 | 98 / 0 / 28 | 119 / 1 / 6 |
| Fêmeas sem parceiro | 0 / 0 / 126 | 0 / 0 / 126 | 43 / 83 / 0 |
| Oportunidade de seleção sexual, I_s | 97 / 0 / 29 | 86 / 1 / 39 | 119 / 0 / 7 |
| Tribos | 1 / 9 / 116 | 21 / 27 / 78 | 40 / 64 / 22 |

- **Controle.** Na aleatória, entre 117 e 124 das 126 combinações não mudam,
  conforme a medida.
- **Gaussiana: o mínimo de machos sem parceira.** O σp com menos machos sem
  parceira é igual ao σz em 44 das 126 combinações, maior em 70 e menor em 12. Ele
  nunca desce quando o σz sobe. O σp vai só até 2, então o mínimo pode estar além.
- **Conferência da página.** O modelo do navegador, em 60 combinações com 100 redes
  cada, difere das médias guardadas em mais de 1,96 erro-padrão em 4,8% de 187
  comparações (5% esperado).
- A modularidade e o NODF são valores brutos: falta o modelo nulo.

O σz e o k da IST continuam por escolher.

## 28 de dezembro de 2026, noite: a proposta da IST, sem tempo e com tempo (nada decidido)

`Proposta_IST_interativa.html` serve para a conversa com o Miúdo. Mostra a mesma
rede, com o mesmo primeiro infectado e os mesmos contágios sorteados, em três
alternativas:

1. **Sem tempo.** A infecção chega a todos os ligados ao primeiro infectado por
   parcerias que transmitem. Dá para contar os passos, mas não as semanas.
2. **Com tempo, cada infectado tenta uma vez com cada parceiro.** O número final é
   o mesmo da alternativa 1, e a simulação dá também quanto demora.
3. **Com tempo, as cópulas têm data e a temporada termina.** O número final é igual
   ou menor, porque quem se infecta tarde já teve parte das suas cópulas.

A página é uma ilustração e não traz resultados. Usa σz = 1, A_max = 20 e k = 5
como exemplo, do artigo anterior. As 20 semanas de temporada e a espera média de 2
semanas são exemplos sem base biológica. Continuam abertos o tempo, o número de
cópulas por parceria, o σz, o k e o A_max.

---

## O que está decidido

- **O artigo novo absorve o artigo da IST**, que fica em `redes_sexuais_cap1` como referência. *(17/12)*
- **O Estudo 1 é a base da IST, com o mesmo desenho**; as redes da IST são novas, com sementes distintas. *(17/12)*
- **Estudo 1 sem seleção natural, com 200 redes por combinação e o gradiente de A_max da IST (5 a 200); as tribos e o maior componente gravados em cada rede.** Implementado em `redes_sexuais_cap1` (commit c67233b). *(17/12)*
- **197 combinações do Estudo 1 têm 1000 redes, e as outras 3331 têm 200.** Com isso, todas cumprem a versão mais exigente do critério de precisão. *(28/12)*

## O que continua aberto

- **O k da IST**, a escolher a partir do Estudo 1 (que roda com k = 5, 10 e 20), com a razão escrita aqui antes de rodar a IST, como o σz. *(17/12)*

- **Se a propagação da IST tem tempo.** O Miúdo propôs simular a infecção com o tempo correndo sobre a rede já montada, para medir o tempo até o número final de infectados. A Solimary prefere propor a percolação sem tempo do artigo da IST, se for defensável para os revisores, com os argumentos da entrada de 17/12. *(17/12)*
- **Que parte do Estudo 1 entra:** valor de σz, valores de A_max, e se as redes são as mesmas do Estudo 1 ou novas, com o desenho do artigo da IST. *(17/12)*
- **A variação do resultado conforme o primeiro infectado:** que medida usar (por exemplo, a variância do tamanho do surto entre as introduções de cada rede). *(17/12)*
