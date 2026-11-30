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

# Torre do jogador, no layout de Tower
# T_LEVEL nao e usado: os niveis ficam em PlayerStatLevels.
#       estado, tileX, tileY, tipo, nivel, cooldown, timer, alvo
PlayerTower:
    .word STATE_ACTIVE, 0, 0, TOWER_PLAYER, 1, 0, 0, 0

# Sprite do jogador em modo torre
PlayerTowerSprite: .word PlayerTowerMode



.text


# Sobe um nivel de um atributo do jogador e atualiza PlayerStats.
#	a0: atributo (PlayerRange, PlayerDamage ou PlayerCooldown)
#	v0: 1 se subiu, 0 se o atributo ja estava no nivel maximo
UpgradePlayerStat:
    sll $t0, $a0, 2             # atributo * 4
    la $t1, PlayerStatLevels
    add $t1, $t1, $t0
    lw $t2, 0($t1)              # nivel atual do atributo
    beq $t2, MAX_LEVEL, UpgradePlayerStatFail

    # Parte de economia quando tiver
    # Se nao tem dinheiro, falha, senao upa

    addi $t2, $t2, 1
    sw $t2, 0($t1)

    # novo valor = PlayerStatValues[atributo * MAX_LEVEL + nivel - 1]
    mul $t3, $a0, MAX_LEVEL
    add $t3, $t3, $t2
    addi $t3, $t3, -1
    sll $t3, $t3, 2
    la $t4, PlayerStatValues
    add $t4, $t4, $t3
    lw $t4, 0($t4)

    # o campo do atributo em PlayerStats fica em atributo * 4
    la $t5, PlayerStats
    add $t5, $t5, $t0
    sw $t4, 0($t5)

    li $v0, 1
    jr $ra

UpgradePlayerStatFail:
    li $v0, 0
    jr $ra
