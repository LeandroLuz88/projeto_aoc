# Combate das torres: alcance, escolha de alvo e ataque.
# Serve para qualquer struct com o layout de Tower (inclusive PlayerTower).
# Depende de tower.asm (T_*, status*) e enemy.asm (E_X, E_Y, E_PATH,
# E_ID, ENEMY_SIZE, Enemies, AliveEnemies).

.text

# O inimigo esta dentro do alcance da torre?
# Alcance quadrado, em unidades: |dx| <= R e |dy| <= R.
# Torre e inimigo sao 16x16, entao comparar os cantos e comparar os centros.
#	a0: endereco da torre
#	a1: endereco do inimigo
#	a2: alcance R, em unidades
#	v0: 1 se esta no alcance, 0 se nao
EnemyInRange:
    lbu $t0, E_X($a1)
    lw $t1, T_TILEX($a0)
    sll $t1, $t1, 4             # tile X da torre -> unidade
    sub $t0, $t0, $t1
    abs $t0, $t0
    slt $t2, $a2, $t0           # 1 se alcance < |dx|
    bne $t2, $zero, EnemyInRangeNo

    lbu $t0, E_Y($a1)
    lw $t1, T_TILEY($a0)
    sll $t1, $t1, 4             # tile Y da torre -> unidade
    sub $t0, $t0, $t1
    abs $t0, $t0
    slt $t2, $a2, $t0           # 1 se alcance < |dy|
    bne $t2, $zero, EnemyInRangeNo

    li $v0, 1
    jr $ra

EnemyInRangeNo:
    li $v0, 0
    jr $ra


# Entre os inimigos no alcance, o mais avancado no caminho.
# Maior E_PATH vence. Em empate fica o de menor indice (nasceu antes).
#	a0: endereco da torre
#	a1: alcance R, em unidades
#	v0: endereco do inimigo, ou 0 se nao houver
FindMostAdvancedEnemy:
    addi $sp, $sp, -28
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)
    sw $s5, 24($sp)

    move $s4, $a0               # torre
    move $s5, $a1               # alcance
    la $s0, Enemies             # inimigo atual
    lw $s1, AliveEnemies        # quantos faltam verificar
    li $s2, 0                   # melhor candidato (endereco)
    li $s3, -1                  # E_PATH do melhor candidato

FindMostAdvancedLoop:
    beq $s1, $zero, FindMostAdvancedEnd
    move $a0, $s4
    move $a1, $s0
    move $a2, $s5
    jal EnemyInRange
    beq $v0, $zero, FindMostAdvancedNext
    li $t2, TOWER_ICE
    lw $t3, T_TYPE($s4)

    bne $t3, $t2, FindMostAdvancedCandidate # verifica se nao eh uma torre de gelo

    lbu $t2, E_SLOWTIME($s0)
    bnez $t2, FindMostAdvancedNext

FindMostAdvancedCandidate:
    lbu $t0, E_PATH($s0)
    slt $t1, $s3, $t0           # 1 se melhor < atual
    beq $t1, $zero, FindMostAdvancedNext
    move $s3, $t0
    move $s2, $s0

FindMostAdvancedNext:
    addi $s0, $s0, ENEMY_SIZE
    addi $s1, $s1, -1
    j FindMostAdvancedLoop

FindMostAdvancedEnd:
    move $v0, $s2
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    lw $s4, 20($sp)
    lw $s5, 24($sp)
    addi $sp, $sp, 28
    jr $ra


# Atualiza o combate de uma torre ativa. Chamar uma vez por frame.
# Conta o cooldown e, quando zerado, tenta atacar.
#	a0: endereco da torre
TowerCombatUpdate:
    lw $t0, T_COOLDOWN($a0)
    blez $t0, TowerAttack       # pronta: desvia sem alterar ra, TowerAttack retorna ao chamador
    addi $t0, $t0, -1
    sw $t0, T_COOLDOWN($a0)
    jr $ra


# Mantem o alvo ate ele morrer ou sair do alcance; se nao tem alvo, escolhe o
# mais avancado no alcance. So reinicia o cooldown se de fato atacou.
#	a0: endereco da torre
TowerAttack:
    addi $sp, $sp, -16
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)

    move $s0, $a0               # torre
    jal GetTowerStats
    move $s2, $v0               # linha de atributos (TowerStats ou PlayerStats)
    lw $t0, T_TYPE($s0)
    beq $t0, TOWER_ICE, TowerAttackFind # se for torre de gelo, nao trava alvo

    # Verifica se o alvo ainda existe ou ta no alcance
    lw $a0, T_TARGET($s0)
    beq $a0, $zero, TowerAttackFind
    jal SearchEnemy
    beq $v0, $zero, TowerAttackFind
    move $s1, $v0
    move $a0, $s0
    move $a1, $s1
    lw $a2, STAT_RANGE($s2)
    jal EnemyInRange
    bne $v0, $zero, TowerAttackHit

TowerAttackFind:
    move $a0, $s0
    lw $a1, STAT_RANGE($s2)
    jal FindMostAdvancedEnemy
    move $s1, $v0
    beq $s1, $zero, TowerAttackNoTarget
    lbu $t0, E_ID($s1)
    sw $t0, T_TARGET($s0)       # trava no novo alvo

TowerAttackHit:
    lw $a0, T_TYPE($s0)
    jal PlayTowerShotSFX
    
    # Desenha sprite de tiro
    li $t0, TOWER_SHOT_TIME
    sw $t0, T_SHOTTIME($s0)
    
    lw $t0, T_TYPE($s0)
    bne $t0, TOWER_PLAYER, TAHShotTower
    jal DrawPlayerShot          # torre do jogador
    j TAHShotDone

    TAHShotTower:    
    move $a0, $s0
    jal DrawTower

    TAHShotDone:
    
    lw $t0, T_TYPE($s0)
    bne $t0, TOWER_ICE, TowerAttackNotIce
    move $a0, $s1
    lw $a1, STAT_EFFECT($s2)
    jal SlowEnemy
    
    TowerAttackNotIce:

    lw $t0, T_TYPE($s0)
    bne $t0, TOWER_CANNON, TowerAttackNotCannon # verifica se eh canhao
    move $a0, $s1
    lw $a1, STAT_DAMAGE($s2)
    jal CannonBlast
    j TowerAttackCooldown # ja deu dano

    TowerAttackNotCannon:

    la $t0, Enemies
    sub $a0, $s1, $t0
    srl $a0, $a0, ENEMY_SHIFT  # indice = (endereco - Enemies) / ENEMY_SIZE
    lw $a1, STAT_DAMAGE($s2)
    jal DamageEnemy
    
    beq $v0, $zero, TowerAttackCooldown
    sw $zero, T_TARGET($s0)     # alvo morreu

TowerAttackCooldown:
    lw $t0, STAT_COOLDOWN($s2)
    sw $t0, T_COOLDOWN($s0)
    j TowerAttackEnd

TowerAttackNoTarget:
    sw $zero, T_TARGET($s0)

TowerAttackEnd:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    addi $sp, $sp, 16
    jr $ra


# Explosao: da dano em todos os inimigos a ate 1 tile do alvo.
# Percorre do ultimo indice para o primeiro: quando DamageEnemy mata alguem,
# KillEnemy so desloca os inimigos de indice maior, que ja foram vistos.
#	a0: endereco do inimigo central
#	a1: dano
CannonBlast:
    addi $sp, $sp, -24
    sw $ra, 0($sp)
    sw $s1, 4($sp)
    sw $s2, 8($sp)
    sw $s3, 12($sp)
    sw $s4, 16($sp)
    sw $s5, 20($sp)

    move $s4, $a1               # dano
    li $s5, 16                  # raio em unidades
    lbu $s2, E_X($a0)           # centro da explosao
    lbu $s3, E_Y($a0)
    lw $s1, AliveEnemies
    addi $s1, $s1, -1           # comeca pelo ultimo indice

CannonBlastLoop:
    bltz $s1, CannonBlastEnd
    la $t2, Enemies
    sll $t0, $s1, ENEMY_SHIFT   # indice * ENEMY_SIZE
    add $t2, $t2, $t0

    lbu $t0, E_X($t2)
    sub $t0, $t0, $s2
    abs $t0, $t0
    slt $t1, $s5, $t0           # 1 se raio < |dx|
    bne $t1, $zero, CannonBlastNext

    lbu $t0, E_Y($t2)
    sub $t0, $t0, $s3
    abs $t0, $t0
    slt $t1, $s5, $t0           # 1 se raio < |dy|
    bne $t1, $zero, CannonBlastNext

    move $a0, $s1
    move $a1, $s4
    jal DamageEnemy             # salva s2-s4 antes de KillEnemy

CannonBlastNext:
    addi $s1, $s1, -1
    j CannonBlastLoop

CannonBlastEnd:
    lw $ra, 0($sp)
    lw $s1, 4($sp)
    lw $s2, 8($sp)
    lw $s3, 12($sp)
    lw $s4, 16($sp)
    lw $s5, 20($sp)
    addi $sp, $sp, 24

    jr $ra
