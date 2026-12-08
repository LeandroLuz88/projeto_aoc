# Jogador em modo torre.
# Alcance, dano e cadencia tem niveis separados (1..MAX_LEVEL).
# PlayerStats tem o formato de uma linha de TowerStats
# As funcoes GetTowerStats e TowerAttack sao reaproveitadas




.data

.align 2
# Nivel atual de cada atributo, na ordem (Status)
PlayerStatLevels: .word 1, 1, 1

# Valor de cada atributo por nivel. Linha = atributo, coluna = nivel
# Endereco = PlayerStatValues + (atributo * MAX_LEVEL + nivel - 1) * 4
# Valores provisorios
PlayerStatValues:
      .word 40, 48, 56    # alcance (unidades): 2 tiles, 2.5 tiles, 3 tiles
      .word 8, 12, 20    # dano
      .word 38, 32, 26    # cadencia (frames entre tiros)

# Custo para subir cada atributo de nivel
# Endereco = PlayerUpgradeCosts + (atributo * 2 + nivel - 1) * 4
# Os valores sao provisorios
PlayerUpgradeCosts:
      .word 50, 90    # alcance
      .word 60, 110   # dano
      .word 50, 100    # recarga



# Valores atuais do jogador, no formato de TowerStats:
# alcance, dano, cadencia, efeito
# Comeca igual a coluna do nivel 1 de PlayerStatValues.
PlayerStats:
      .word 40, 10, 38, 0
OldPlayerStats:
    .word 40, 14, 34, 0

# Torre do jogador, no layout de Tower
# T_LEVEL nao e usado: os niveis ficam em PlayerStatLevels.
#       estado, tileX, tileY, tipo, nivel, cooldown, timer, alvo
PlayerTower:
    .word STATE_ACTIVE, 0, 0, TOWER_PLAYER, 1, 0, 0, 0

# Sprite do jogador em modo torre
PlayerTowerSprite: .word PlayerTowerMode

# Sprite do jogador em modo torre, atirando
PlayerTowerShotSprite: .word PlayerTowerShooting




.text


# Sobe um nivel de um atributo do jogador se tiver moedas e atualiza PlayerStats.
#	a0: atributo (PlayerRange, PlayerDamage ou PlayerCooldown)
#	v0: 1 se subiu, 0 se o atributo ja estava no nivel maximo ou nao tem moeda suficiente
UpgradePlayerStat:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    sll $t0, $a0, 2             # atributo * 4
    la $t1, PlayerStatLevels
    add $t1, $t1, $t0
    lw $t2, 0($t1)              # nivel atual do atributo
    beq $t2, MAX_LEVEL, UpgradePlayerStatFail

    # custo = PlayerUpgradeCosts[atributo * 2 + nivel - 1]
    sll $t3, $a0, 1
    add $t3, $t3, $t2
    addi $t3, $t3, -1
    sll $t3, $t3, 2
    la $t4, PlayerUpgradeCosts
    add $t4, $t4, $t3
    lw $t4, 0($t4)

    # Sem moedas suficientes, nao evolui
    lw $t5, Coins
    blt $t5, $t4, UpgradePlayerStatFail
    sub $t5, $t5, $t4
    sw $t5, Coins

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

    jal UpdateCoinsDisplay
    jal UpdatePlayerStatsDisplay

    li $v0, 1
    j UpgradePlayerStatEnd

UpgradePlayerStatFail:
    li $v0, 0

UpgradePlayerStatEnd:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# Redesenha o jogador agora, com o sprite atual de PlayerSprite
# O sprite so pinta fundo nos pixels transparentes, entao cobre o anterior
DrawPlayerNow:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    lw $a0, PlayerX
    lw $a1, PlayerY
    lw $a2, PlayerSprite
    jal DrawSpriteOnBackground

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# Desenha o jogador atirando
DrawPlayerShot:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    lw $t0, PlayerTowerShotSprite
    sw $t0, PlayerSprite
    jal DrawPlayerNow

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra



# Volta ao jogador normal, sempre permitido 
ExitPlayerTower:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    sw $zero, PlayerMode
    la $t0, Player
    sw $t0, PlayerSprite
    jal DrawPlayerNow
    
    la $t0, PlayerTower
    sw $zero, T_SHOTTIME($t0)

    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# Alterna entre jogador e torre
# Para entrar: precisa estar em uma horda (BuildingEnabled == 0) e em tile de grama
TogglePlayerMode:
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    lw $t0, PlayerMode
    bne $t0, $zero, TogglePlayerModeOff

    # Entre hordas nao pode virar torre
    lw $t0, BuildingEnabled
    bne $t0, $zero, TogglePlayerModeEnd

    # Tile do jogador (ele esta parado, entao PlayerX/Y sao multiplos de 16)
    lw $t0, PlayerX
    srl $s0, $t0, 4
    lw $t0, PlayerY
    srl $s1, $t0, 4

    # So em grama
    move $a0, $s0
    move $a1, $s1
    jal MapTileAddress
    lbu $t0, 0($v0)
    bne $t0, $zero, TogglePlayerModeEnd

    # Posiciona a torre e liga o modo. O cooldown nao e zerado
    la $t1, PlayerTower
    sw $s0, T_TILEX($t1)
    sw $s1, T_TILEY($t1)
    sw $zero, T_TARGET($t1)

    li $t0, 1
    sw $t0, PlayerMode
    lw $t0, PlayerTowerSprite
    sw $t0, PlayerSprite
    jal DrawPlayerNow
    j TogglePlayerModeEnd

TogglePlayerModeOff:
    jal ExitPlayerTower

TogglePlayerModeEnd:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    addi $sp, $sp, 12
    jr $ra

# Atualiza o jogador em modo torre
# Chamar uma vez por frame no GameLoop
UpdatePlayerTower:
    lw $t0, PlayerMode
    beqz $t0, UpdatePlayerTowerEnd
    
    # A horda acabou: sai do modo torre (j, para ExitPlayerTower retornar ao GameLoop)
    lw $t0, BuildingEnabled
    bnez $t0, ExitPlayerTower

    addi $sp, $sp, -4
    sw $ra, 0($sp)
  
    # Animacao de disparo: conta o tempo e volta ao sprite normal
    la $t1, PlayerTower
    lw $t0, T_SHOTTIME($t1)
    blez $t0, UPTNoShot
    addi $t0, $t0, -1
    sw $t0, T_SHOTTIME($t1)
    bnez $t0, UPTNoShot
    lw $t0, PlayerTowerSprite
    sw $t0, PlayerSprite
    jal DrawPlayerNow
    UPTNoShot:
    
    la $a0, PlayerTower
    jal TowerCombatUpdate         # conta cooldown e ataca, retorna ao GameLoop

    lw $ra, 0($sp)
    addi $sp, $sp, 4

UpdatePlayerTowerEnd:
    jr $ra
