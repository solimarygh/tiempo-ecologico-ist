# Contexto do projeto

**Tiempo Ecológico**: artigo ecológico de redes sexuais, numa única estação
reprodutiva e sem evolução. As fêmeas escolhem parceiros e montam a rede de
acasalamento; mede-se a estrutura dessa rede ao longo do gradiente de variação
da preferência entre as fêmeas (σp); e uma IST se espalha sobre ela. Solimary
García Hernández (pós-doutoranda, IB-USP, bolsa FAPESP), com Erika M. Santana
(UNIFESP Diadema) e o supervisor Paulo R. Guimarães Jr. (Miúdo).

Este repositório guarda só o que o artigo novo usa. O projeto inteiro, com o
modelo, os Estudos 1 e 2 e o artigo da IST, está em
`solimarygh/redes_sexuais_cap1` (no Mac, `~/REDES_SEXUAIS_cap1`). Um script
que vier de lá entra aqui copiado, com uma linha no cabeçalho dizendo de qual
arquivo e de qual commit veio.

**A ideia ainda não está fechada** (reunião de 17/12/2026, ver
`NOTA_00_linha_do_tempo.md`). O código e os resultados do Estudo 1 estão aqui
desde 28/12/2026, a pedido da Solimary. A IST só roda depois de o σz e o k serem
escolhidos, com a razão escrita na NOTA_00.

**Este repositório é público no GitHub** (confirmado pela Solimary em
28/12/2026, por ora). Antes de subir algo novo que não seja código ou resultado
do artigo, perguntar.

---

## Escrita

**Antes de escrever ou revisar qualquer texto, ler `ESTILO_de_escrita.md`.** Ele
guarda, com o antes e o depois de cada caso, as correções de estilo que já foram
pedidas: frases que anunciam em vez de dizer, antíteses curtas, clivadas de
ênfase, metáforas narrativas, referentes que faltam, aberturas sem verbo. Traz
também a varredura de `grep` para conferir antes de entregar.

**Vale também para a conversa.** As mesmas regras se aplicam às respostas no chat
(que são em espanhol): dizer em vez de anunciar, sem antíteses curtas, sem clivadas,
sem metáforas, sem travessão, o termo inteiro, o que os indivíduos fazem e não a
propriedade formal, e a cláusula interpretativa sem supor o valor. Ela pediu isso
em 07/10/2026, porque assim entende melhor.

**Vale para o texto novo, e não só para a revisão.** O defeito repetido não é
ignorar a lista: é escrever primeiro e conferir depois, quando o texto já foi
entregue. Antes de mostrar ou commitar qualquer parágrafo novo, passar por ele a
seção 3 do arquivo — as três buscas de `grep` e as três conferências que não se
automatizam.

Os quatro que mais voltaram, e que a varredura não pega:

1. **A cláusula que interpreta um número interpolado não pode supor o valor.**
   Ou explica um contraste que os números mostram, ou vem depois deles. Saiu
   impresso "é praticamente plana: quanto mais dispersos os picos, mais a rede se
   reparte", e "existe, e é negativa" ao lado de r = 0.02.
2. **Dizer o que os indivíduos fazem, não a propriedade formal.** "Todas as
   fêmeas ordenam os machos da mesma maneira" é exato e não se entende; "todas
   acasalam com os mesmos machos, os de traço mais alto" sim.
3. **O termo vai inteiro**, mesmo parecendo redundante: "força de preferência", e
   não "força". Desde 10/12/2026, p se chama "preferência" (preference), como em
   Millan et al. 2020, e não "pico de preferência": "pico" só vale na curva
   gaussiana; na sigmoide p é o traço aceito metade das vezes, e na disruptiva
   o menos preferido.
4. **Um número calculado para uma curva não se escreve para todas.** Saiu "com a
   infecção de 5 semanas, todos os β50 sobem 1,5 a 1,6 vezes", e isso só valia
   para a aleatória; nas outras curvas a subida ia de 1,4 a 1,6. O erro passou
   para duas diapositivas e para a linha do tempo antes de ser visto. Antes de
   escrever uma faixa ou uma generalização ("todas", "nas quatro curvas",
   "sempre"), calcular o número para cada grupo (curva, σp, γ, modelo) com
   código, escrever a faixa que cobre todos, e nomear o grupo que escapa. Quando
   o erro aparecer, procurar a mesma frase em todos os lugares onde ela foi
   copiada (tutorial, apresentação, notas, artigo) e corrigir todos juntos.

É um arquivo vivo: quando aparecer uma correção de estilo nova, acrescentá-la
ali, com o exemplo concreto, em vez de só aplicá-la.

Os relatórios são escritos em **primeira pessoa**: quem relata é a Solimary.

---

## Fluxo de trabalho

- **Por enquanto, commit e push juntos.** Desde 21/10/2026 ela pediu que eu
  suba cada mudança assim que a commitar, sem esperar o pedido. Sempre na
  `main`, e só depois de conferir que o push avança a `main` remota sem
  conflito (fast-forward). Antes disso a combinação era fazer commits e subir só
  quando ela pedisse; ela vai avisar quando quiser voltar a ela.
- Mensagens de commit em português, dizendo por que a mudança foi feita e não só
  o que mudou.
- **Os commits não registram o Claude** (pedido dela em 17/12/2026). O autor é
  `Solimary GH <solimarygarcia@gmail.com>`, configurado no git deste repositório,
  e a mensagem não leva as linhas `Co-Authored-By` nem `Claude-Session`, nem
  nenhuma outra menção ao Claude. O mesmo vale para descrições de pull request.
- **Entre um desenho mais rápido e um mais exato, propor o mais exato**, mesmo
  que custe horas de simulação: mais réplicas, mais níveis de um fator, todas as
  métricas. O tempo de máquina se resolve (servidores do laboratório, uma noite);
  um resultado que depende de um valor escolhido a dedo, não. Pedido dela em
  20/10/2026, quando eu tinha proposto manter só dois valores de β no desenho
  fatorial por economia.
- **Os valores de um parâmetro se escolhem com um critério fixado antes, e não se
  justificam depois.** O critério usa só a curva de referência (a aleatória),
  nunca a diferença entre curvas que se quer medir; fica escrito com data em
  `NOTA_00_linha_do_tempo.md` antes de ver os resultados; e a rodada que escolhe
  os valores usa sementes distintas da que os testa (as sementes de cada script). Se um valor já usado não seguiu isso, propor refazer, mesmo
  que seja preciso rodar de novo. Pedido dela em 20/10/2026, quando os dois β da
  produção estavam justificados com o barrido feito depois deles.

---

## O modelo e as sementes

`00_modelo.R` é cópia literal do motor de `redes_sexuais_cap1`. A semente de cada
rede é `SEED_BASE` + índice global, e o índice depende da ordem das linhas em
`01_Estudo1_desenho.R`: mudar a ordem dos fatores ou uma linha que sorteia muda
todas as redes. Depois de editar qualquer um dos dois, rodar `MODO=teste` em
`04_Estudo1_redes_adicionais.R`, que regenera redes gravadas e exige valores
idênticos.

---

## Os números dos documentos

Nenhum número é escrito à mão: todos se interpolam dos dados com `` `r ...` ``,
para que o texto mude quando a rodada mudar. Ao acrescentar um número a um
texto, calculá-lo, não transcrevê-lo.

---

## Histórico das decisões

`NOTA_00_linha_do_tempo.md` põe em ordem cronológica o que se decidiu e
quando, e termina com duas listas: o que está decidido e o que continua
aberto. Consultar antes de reabrir uma discussão fechada. As decisões
anteriores a este repositório estão na NOTA_00 de `redes_sexuais_cap1`.

---

## Ambiente

O repositório **não deve ficar dentro de `~/Documents`**, que o iCloud
sincroniza: um render que levava 4 minutos levava 91. Está em
`~/tiempo-ecologico-ist`, ao lado de `~/REDES_SEXUAIS_cap1`.
