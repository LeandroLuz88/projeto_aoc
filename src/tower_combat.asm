# Combate das torres: alcance, escolha de alvo e ataque.
# Serve para qualquer struct com o layout de Tower (inclusive PlayerTower).
# Depende de tower.asm (T_*, status*) e enemy.asm (EnemyX, EnemyY, EnemyPath,
# EnemyID, ENEMY_SIZE, Enemies, AliveEnemies).

.text

# O inimigo esta dentro do alcance da torre?
# Alcance quadrado, em unidades: |dx| <= R e |dy| <= R.
# Torre e inimigo sao 16x16, entao comparar os cantos e comparar os centros.
#	a0: endereco da torre
#	a1: endereco do inimigo
#	a2: alcance R, em unidades
#	v0: 1 se esta no alcance, 0 se nao
EnemyInRange:
    lbu $t0, EnemyX($a1)
    lw $t1, T_TILEX($a0)
    sll $t1, $t1, 4             # tile X da torre -> unidade
    sub $t0, $t0, $t1
    abs $t0, $t0
    slt $t2, $a2, $t0           # 1 se alcance < |dx|
    bne $t2, $zero, EnemyInRangeNo

    lbu $t0, EnemyY($a1)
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
# Maior EnemyPath vence. Em empate fica o de menor indice (nasceu antes).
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
    li $s3, -1                  # EnemyPath do melhor candidato

FindMostAdvancedLoop:
    beq $s1, $zero, FindMostAdvancedEnd
    move $a0, $s4
    move $a1, $s0
    move $a2, $s5
    jal EnemyInRange
    beq $v0, $zero, FindMostAdvancedNext
    lbu $t0, EnemyPath($s0)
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
