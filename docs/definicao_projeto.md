# Projeto X

O **Projeto X** é um jogo no estilo *Tower Defense* desenvolvido em Assembly MIPS. No jogo, o jogador controla um personagem que precisa defender o fim do trajeto contra invasões de monstros.

## Funcionalidades Principais

* **Controle do Personagem:** O personagem é capaz de se movimentar livremente pelo mapa, posicionar torres de defesa e também se posicionar estrategicamente para atuar como uma torre.
* **Sistema de Melhorias (Upgrades):** As torres e o personagem principal podem ser melhorados utilizando moedas coletadas. Os upgrades permitem aumentar:
  * Cadência de tiro
  * Poder de ataque
* **Inimigos (Monstros):** Os monstros `m` possuem diferentes níveis de dificuldade e pontos de vida (HP). Quanto maior o desafio do monstro, maior a quantidade de ouro deixada ao ser derrotado.

## Torres

* **Tipos:** simples, gelo, rifle e canhão. Cada tipo tem 3 níveis, com alcance, dano, cadência e efeito próprios (tabela `TowerStats`, valores provisórios).
* **Construção:** o jogador constrói a torre no tile em que está parado, com as teclas `1` (simples), `2` (gelo), `3` (rifle) e `4` (canhão). Só é possível construir em grama, e apenas entre hordas.
* **Tempo de obra:** a torre fica em construção por cerca de dois segundos, com uma barra de progresso no tile, e só então passa a atacar.
* **Ataque:** cada torre ativa mira o inimigo mais avançado no trajeto dentro do alcance, e continua nele até ele morrer ou sair do alcance. O alcance é quadrado e medido em unidades do bitmap. A cadência é medida em frames.
* **Ainda não implementado:** efeito de gelo e do canhão, upgrade das torres comuns, preço de construção.

## Personagem como torre

* **Ativação:** a tecla `t` alterna entre o modo normal e o modo torre. A transformação é instantânea, grátis e ilimitada.
* **Restrições:** só funciona em tile de grama e só durante uma horda. Se a horda acabar com o jogador em modo torre, ele volta ao normal.
* **Em modo torre:** o personagem não anda. Ele ataca sozinho, como uma torre simples, com sprite próprio.
* **Atributos:** alcance, dano e cadência têm nível próprio (1 a 3), e cada um pode ser melhorado de forma independente. Os níveis não se perdem ao sair do modo torre. A tecla e o custo de upgrade dependem do sistema econômico, que ainda não existe.

## Inimigos

* **Tipos:** zumbi comum (30 de HP) e zumbi de armadura (50 de HP, mais lento).
* **Trajeto:** seguem o caminho de terra até o fim, onde são removidos. Por enquanto não atacam o jogador nem as torres.
* **Identificação:** cada inimigo tem um ID único, usado pelas torres para manter o alvo travado.

## Em planejamento

* Sistema econômico: dinheiro, preço de torres, custo de upgrade e ouro dos monstros.
* Hordas: controlam quando se pode construir e quando o jogador pode virar torre.
* Interface: dinheiro, vidas e alcance das torres.
