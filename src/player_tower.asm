# Jogador em modo torre.
# Alcance, dano e cadencia tem niveis separados (1..MAX_LEVEL).
# PlayerStats tem o formato de uma linha de TowerStats
# As funcoes GetTowerStats e TowerAttack sao reaproveitadas

# Atributos do jogador. (Status) * 4 e o offset do campo em PlayerStats
# (Range, Damage, Cooldown) - Nao mudar a ordem
.eqv PlayerRange     0
.eqv PlayerDamage    1
.eqv PlayerCooldown  2

.data

.align 2
# Nivel atual de cada atributo, na ordem (Status)
PlayerStatLevels: .word 1, 1, 1

# Valor de cada atributo por nivel. Linha = atributo, coluna = nivel
# Endereco = PlayerStatValues + (atributo * MAX_LEVEL + nivel - 1) * 4
# VALORES PROVISORIOS: o balanceamento do jogador eh so mexer aqui.
PlayerStatValues:
    .word 40, 48, 56    # alcance (unidades): 2 tiles, 2.5 tiles, 3 tiles
    .word 14, 20, 28    # dano
    .word 34, 28, 22    # cadencia (frames entre tiros)

# Valores atuais do jogador, no formato de TowerStats:
# alcance, dano, cadencia, efeito
# Comeca igual a coluna do nivel 1 de PlayerStatValues.
PlayerStats:
    .word 40, 14, 34, 0

.text
