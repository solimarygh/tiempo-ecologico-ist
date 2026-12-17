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

---

## O que está decidido

- Nada ainda. *(17/12)*

## O que continua aberto

- **Se a propagação da IST tem tempo.** O Miúdo propôs simular a infecção com o tempo correndo sobre a rede já montada, para medir o tempo até o número final de infectados. A Solimary prefere propor a percolação sem tempo do artigo da IST, se for defensável para os revisores, com os argumentos da entrada de 17/12. *(17/12)*
- **Que parte do Estudo 1 entra:** valor de σz, valores de A_max, e se as redes são as mesmas do Estudo 1 ou novas, com o desenho do artigo da IST. *(17/12)*
- **A variação do resultado conforme o primeiro infectado:** que medida usar (por exemplo, a variância do tamanho do surto entre as introduções de cada rede). *(17/12)*
