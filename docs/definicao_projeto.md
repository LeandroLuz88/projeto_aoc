# Machine Force TD

O **Machine Force TD** é um jogo no estilo *Tower Defense* desenvolvido em Assembly MIPS para o simulador MARS. O jogador controla um personagem que precisa defender o fim do trajeto contra hordas de zumbis, construindo e melhorando torres e, quando necessário, transformando-se ele mesmo em uma torre.

## Visão geral

* **Objetivo:** impedir que os zumbis cheguem ao fim do caminho. Cada zumbi que chega tira 1 vida do jogador (5 no início). Se a vida chegar a zero, é derrota. Se o jogador sobreviver às 5 hordas, é vitória.
* **Fluxo:** menu inicial, partida e retorno ao menu 2 segundos depois da vitória ou da derrota.
* **Turnos:** a partida alterna entre o **turno de construção** (sem inimigos, com o jogador construindo e melhorando torres) e o **turno de ataque** (a horda atual avança). Enter, no turno de construção, inicia a próxima horda. Quando a horda termina (todos os inimigos gerados e nenhum vivo), volta o turno de construção.
* **Economia:** o jogador começa com 100 moedas. Moedas são ganhas ao derrotar zumbis e gastas em torres e melhorias.
* **Configuração do MARS:** bitmap com Unit Width 2, Unit Height 2, Display Width 1024, Display Height 512 e endereço base `0x10040000` (heap). O simulador de teclado (Keyboard and Display MMIO) precisa estar conectado. O jogo roda a cerca de 62 frames por segundo, com um `syscall 32` de 16 ms por ciclo.

## Controles

O manual de teclas também é impresso no console quando o programa inicia.

| Tecla | Ação |
|---|---|
| `w`, `a`, `s`, `d` | Mover o personagem (1 tile por vez). Bloqueado em modo torre |
| `1`, `2`, `3`, `4` | Construir torre simples, de gelo, rifle ou canhão no tile atual |
| `e` | Evoluir a torre selecionada (a que está sob o jogador) |
| `t` | Alternar entre modo normal e modo torre (só durante a horda) |
| `j`, `k`, `l` | Evoluir alcance, dano e recarga da arma do jogador |
| Enter | Confirmar opção do menu e iniciar a próxima horda |
| `q` | Encerrar a partida e voltar ao menu |

No menu, `w` e `s` movem a seta e Enter confirma INICIAR ou SAIR.

## Mapa

* **Tamanho:** 15 x 15 tiles, cada um com 16 x 16 unidades do bitmap.
* **Tiles:** grama (construção) e terra (caminho dos inimigos).
* **Caminho:** serpentina de 5 passadas horizontais (linhas 1, 4, 7, 10 e 13), com 75 tiles e cerca de 1184 unidades, da esquerda para o fim, no canto inferior direito. Entre as passadas há duas linhas de grama, e uma torre nessa região cobre dois trechos do caminho ao mesmo tempo.
* **Salto:** o jogador não pode ficar sobre o caminho. Ao andar em direção a um tile de terra, ele salta instantaneamente para o tile seguinte, se este for grama (com sprite de pulo por alguns frames). Se o tile seguinte também for terra, ou estiver fora do mapa, ele não se move.

## Torres

* **Tipos:** simples, gelo, rifle e canhão. Cada tipo tem 3 níveis, com atributos próprios.
* **Construção:** o jogador constrói no tile em que está parado, com as teclas `1` a `4`. Só é possível construir em grama e apenas no turno de construção. A torre fica em obra por cerca de 2 segundos (120 frames), com uma barra de progresso no tile, e só então passa a atacar.
* **Evolução:** com `e`, a torre sob o jogador sobe de nível pagando o custo do nível seguinte. Uma torre em obra não pode ser evoluída.
* **Ataque:** cada torre ativa mira o inimigo mais avançado no caminho dentro do alcance e continua nele até ele morrer ou sair do alcance. O alcance é quadrado e medido em unidades do bitmap. A cadência é medida em frames.
* **Efeitos:** a torre de gelo deixa o inimigo atingido mais lento. O canhão causa dano em área, com raio de 1 tile.
* **Torre selecionada:** é a torre sobre a qual o jogador está. O quadro inferior esquerdo mostra seu tipo, nível, alcance, dano, recarga e efeito, e fica vazio quando o jogador não está sobre uma torre.
* **Animação:** ao atirar, a torre troca para um sprite de disparo por 6 frames.

Atributos (alcance em unidades, dano, cadência em frames) e custos (valores provisórios, sujeitos a balanceamento):

| Torre | Nível 1 | Nível 2 | Nível 3 | Construir | Evoluir para o 2 | Evoluir para o 3 |
|---|---|---|---|---|---|---|
| Simples | 56, 8, 40 | 56, 14, 34 | 72, 22, 28 | 45 | 40 | 60 |
| Gelo | 40, 3, 50 | 40, 5, 40 | 56, 8, 32 | 55 | 40 | 80 |
| Rifle | 160, 6, 200 | 208, 14, 180 | 255, 18, 150 | 140 | 130 | 180 |
| Canhão | 40, 12, 110 | 40, 16, 90 | 56, 24, 75 | 95 | 70 | 110 |

O alcance 255 do rifle cobre o mapa inteiro.

## Personagem como torre

* **Ativação:** a tecla `t` alterna entre o modo normal e o modo torre. A transformação é instantânea, grátis e ilimitada.
* **Restrições:** só funciona em tile de grama e só durante uma horda. Se a horda acabar com o jogador em modo torre, ele volta ao normal. A tecla `q` volta ao menu mesmo em modo torre.
* **Em modo torre:** o personagem não anda. Ele ataca sozinho, como uma torre, com sprite próprio (um para o modo torre e outro para o disparo).
* **Atributos:** alcance, dano e recarga têm nível próprio (1 a 3) e são melhorados de forma independente com `j`, `k` e `l`, em qualquer momento. Os níveis não se perdem ao sair do modo torre.

| Atributo | Nível 1 | Nível 2 | Nível 3 | Custo 1 para 2 | Custo 2 para 3 |
|---|---|---|---|---|---|
| Alcance | 40 | 48 | 56 | 50 | 90 |
| Dano | 8 | 12 | 20 | 60 | 110 |
| Recarga (frames) | 38 | 32 | 26 | 50 | 100 |

## Inimigos

Os zumbis seguem o caminho de terra até o fim, onde são removidos e tiram 1 vida. Eles não atacam o jogador nem as torres. Todos dão um passo a cada 5 frames, e a velocidade de cada tipo é a distância em unidades de cada passo.

| Tipo | HP | Velocidade | Recompensa |
|---|---|---|---|
| Comum | 60 | 5 | 6 |
| Com armadura | 110 | 3 | 8 |
| Corredor | 50 | 10 | 7 |
| Criança | 30 | 8 | 1 |

* **Estados visuais:** cada tipo tem sprite normal, de dano (ao ser atingido) e de congelado (sob efeito da torre de gelo).
* **Lentidão:** um inimigo congelado anda na metade da velocidade, no mínimo 1 unidade por passo.
* **Identificação:** cada inimigo tem um ID único (1 a 255), usado pelas torres para manter o alvo travado.
* **Limite:** no máximo 20 inimigos vivos ao mesmo tempo. Se o limite for atingido, a horda espera uma vaga.

## Hordas

* **Estrutura:** cada horda é uma lista de pares (frames até o spawn, tipo de inimigo), terminada por `-1, -1`. Os intervalos usam as constantes `s1_2` (31 frames), `s1` (62), `s2` (124) e `s5` (312).
* **Quantidade:** 5 hordas, com dificuldade crescente.

| Horda | Inimigos | Tipos |
|---|---|---|
| 1 | 21 | Comum |
| 2 | 42 | Comum e com armadura |
| 3 | 55 | Comum, com armadura e corredor |
| 4 | 124 | Todos |
| 5 | 123 | Todos |

* **Estratégia:** os inimigos saem em levas, com rajadas de inimigos fracos na frente e os mais fortes depois, para que as torres gastem tiros no inimigo mais avançado.

## Interface

* **Lado esquerdo:** quadro das torres (teclas `1` a `4`) e, abaixo, o quadro da torre selecionada.
* **Lado direito:** vida, moedas, número da horda, turno atual (construção ou ataque) e atributos da arma do jogador (nível e valor de alcance, dano e recarga).
* **Telas de fim:** mensagem de vitória ou de derrota sobre o mapa, com música própria, seguida do retorno ao menu.

## Som

O jogo usa os syscalls de MIDI do MARS (31, assíncrono, e 32, espera). Há efeitos para o tiro de cada tipo de torre, ganho de moeda, perda de vida, construção e evolução, e movimento e confirmação no menu, além de uma música para a vitória e outra para a derrota.

## Organização do código (`src/`)

| Arquivo | Conteúdo |
|---|---|
| `main.asm` | Ponto de entrada, loop do menu e loop da partida |
| `constants.asm` | Todas as constantes do projeto |
| `menu.asm` | Menu inicial e manual de teclas |
| `game.asm` | Estado da partida, turnos, vida, moedas, vitória e derrota |
| `map.asm` | Matriz do mapa, caminho dos inimigos e funções de consulta |
| `player.asm` | Entrada de teclado, movimento, salto e renderização do jogador |
| `player_tower.asm` | Jogador em modo torre e atributos do jogador |
| `tower.asm` | Torres: construção, evolução, desenho e atualização |
| `tower_combat.asm` | Ataque das torres, alvo, gelo e canhão |
| `enemy.asm` | Inimigos: geração, movimento, dano, remoção e desenho |
| `wave.asm` | Hordas |
| `render.asm` | Desenho de mapa, texto e quadros da interface |
| `sprites.asm` | Matrizes de sprites e paleta de cores |
| `sounds.asm` | Efeitos sonoros e músicas |

As imagens dos sprites e o `conversor.py`, que gera a matriz em assembly a partir de um PNG e da paleta `palette.gpl`, ficam em `sprites/`.

