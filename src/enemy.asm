# Struct Enemy:
# Estrutura de uma posicao no array "Enemies".
# Cada elemento possui ENEMY_SIZE bytes e
# cada byte representa um atributo variavel
# de um inimigo.
.eqv ENEMY_SIZE		16	# Tamanho de cada inimigo no array "Enemies". Recomendado ser multiplo de 4.
.eqv ENEMY_SHIFT	4
.eqv E_RESERVED	0
.eqv E_X	1
.eqv E_Y	2
.eqv E_PATH	3
.eqv E_HP	4
.eqv E_TYPE	5
.eqv E_SLOWTIME	6
.eqv E_ID	7

.eqv MAX_ENEMIES	10
.eqv ENEMY_BYTES	160	# ENEMY_SIZE * MAX_ENEMIES

# Struct EnemyType:
# Armazena atributos constantes de cada tipo
# de inimigo.
.eqv ENEMY_TYPE_SIZE	4	# Tamanho de cada posicao no array "EnemyType"
.eqv ET_SPRITE		0	# indice do array EnemySpriteType
.eqv ET_INIT_HP		1	# vida inicial
.eqv ET_VEL		2	# numero de unidades que ele anda a cada salto
.eqv ET_COINS		3	# recompensa por matar o inimigo

.eqv ENEMY_SPEED 6


.data

Enemies: 	.space ENEMY_BYTES	# Array de inimigos
AliveEnemies:	.word 0			# Inimigos vivos
EnemyCooldown:	.word 0			# Intervalo entre um salto e outro dos inimigos
EnemyNextID:	.word 1		# Prox ID livre (1...255), sem ID 0 (sem alvo identificado)

# Array de tipos de inimigos
# | sprite | hp inicial | velocidade | moedas |
.align 0
EnemyType:
	.byte 0, 30, 6, 5	# Zumbi comum
	.byte 1, 50, 3, 10	# Zumbi com armadura
	.byte 2, 20, 15, 8	# Zumbi corredor
	.byte 3, 10, 8, 3	# Zumbi crianca

# Array de sprites de inimigos
.align 2
EnemySpriteType:
	.word EnemySprite0
	.word EnemySprite1
	.word EnemySprite2
	.word EnemySprite3
	
	
	



.text

# Funcoes que utilizam registradores do tipo s:
#	- UpdateEnemies
#	- EraseAllEnemies
#	- EraseEnemy

# Inicializa o vetor de inimigos
InitEnemies:
	li $t0, 0
	la $t1, Enemies
	
	IELoop:
	beq $t0, MAX_ENEMIES, IELoopExit
		# Define a posição como não reservada
		sb $zero, E_RESERVED($t1)
		addu $t1, $t1, ENEMY_SIZE
	addi $t0, $t0, 1
	j IELoop
	IELoopExit:
	
	jr $ra
	
	
# Gera inimigo no inicio do caminho
#	- a0: tipo do inimigo
# 	- v0 = 1: inimigo alocado com sucesso
#	- v0 = 0: inimigo nao alocado
SpawnEnemy:
	li $t0, 0
	lw $t1, AliveEnemies
	la $t2, Enemies
	
	# Se o vetor de inimigo estiver lotado, encerra
	li $t3, MAX_ENEMIES
	slt $t3, $t1, $t3
	bnez $t3, SEBranch1
	li $v0, 0	# Falha: inimigo nao spawnado
	jr $ra
	
	SEBranch1:
	
	mul $t3, $t1, ENEMY_SIZE
	add $t2, $t2, $t3
	addi $t1, $t1, 1
	sw $t1, AliveEnemies
	la $t3, EnemyType
	mul $t4, $a0, ENEMY_TYPE_SIZE
	add $t3, $t3, $t4
	
	# Carrega os atributos do inimigo na posicao encontrada
	li $t4, 1
	sb $t4, E_RESERVED($t2)		# Reservado = 1
	lbu $t4, Path
	sb $t4, E_X($t2)
	lbu $t4, Path+1
	sb $t4, E_Y($t2)
	li $t4, 0
	sb $t4, E_PATH($t2)
	lbu $t4, ET_INIT_HP($t3)
	sb $t4, E_HP($t2)
	sb $a0, E_TYPE($t2)
	sb $zero, E_SLOWTIME($t2)
	lw $t4, EnemyNextID
	sb $t4, E_ID($t2) # ID

	addi $t4, $t4, 1
	andi $t4, $t4, 0xFF
	bnez $t4, NewID
	li $t4, 1

	NewID:
	sw $t4, EnemyNextID

	li $v0, 1	# Sucesso: inimigo spawnado
	jr $ra


# Percorre o vetor de inimigos e atualiza suas posicoes atuais
# e, se necessario, suas posicoes alvo e renderiza o sprite no
# mapa
UpdateEnemies:
	# Verifica se esta no tempo do inimigo dar um passo
	lw $t0, EnemyCooldown
	beqz $t0, CooldownCheckBranch
	addi $t0, $t0, -1
	sw $t0, EnemyCooldown
	jr $ra
	CooldownCheckBranch:
	li $t0, 15	# Intervalo de cooldown
	sw $t0, EnemyCooldown

	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	jal EraseAllEnemies

	move $s0, $zero
	lw $s1, AliveEnemies
	la $s2, Enemies
	la $s3, EnemyType
	
	# Loop para percorrer vetor de inimigos
	UELoop:
	beq $s0, $s1, UELoopExit
		
		# Se a posicao nao estiver reservada, pula
		lbu $t6, 0($s2)
		beqz $t6, UEBranch
		
		lbu $t8, E_PATH($s2)		# Carrega ponto do caminho
		sll $t8, $t8, 1		# ponto * 2
		la $t5, Path
		add $t8, $t8, $t5
		lbu $s5, 0($t8)		# TargetX
		lbu $s6, 1($t8)		# TargetY
		
		# Verifica se chegou ao fim do caminho
		li $t1, 225
		bne $s5, $t1, UEBranch1
		
		move $a0, $s0
		
		addi $sp, $sp, -28
		sw $s0, 0($sp)
		sw $s1, 4($sp)
		sw $s2, 8($sp)
		sw $s3, 12($sp)
		sw $s4, 16($sp)
		sw $s5, 20($sp)
		sw $s6, 24($sp)
		
		jal KillEnemy
		jal DecreaseLife
		
		lw $s0, 0($sp)
		lw $s1, 4($sp)
		lw $s2, 8($sp)
		lw $s3, 12($sp)
		lw $s4, 16($sp)
		lw $s5, 20($sp)
		lw $s6, 24($sp)
		addi $sp, $sp, 28
		
		lw $t0, GameState
		bne $t0, 1, UELoopExit
		
		lw $s1, AliveEnemies
		j UELoop
		
		UEBranch1:
		
		lbu $s4, E_TYPE($s2)		# Carrega o tipo
		mul $s4, $s4, ENEMY_TYPE_SIZE	# tipo especifico
		add $s4, $s4, $s3
		lbu $a2, ET_VEL($s4)		# Carrega velocidade
		
		# Se estiver lento, anda na metade da velocidade (minimo 1)
		lbu $t0, E_SLOWTIME($s2)
		beqz $t0, UESlowEnd
		addi $t0, $t0, -1
		sb $t0, E_SLOWTIME($s2)
		srl $a2, $a2, 1
		bnez $a2, UESlowEnd
		li $a2, 1
		
		UESlowEnd:

		# 1) Avanca inimigo na direcao X
		lbu $a0, E_X($s2)
		move $a1, $s5
		jal StepToward
		sb $v0, E_X($s2)
		
		# 2) Avanca inimigo na direcao Y
		lbu $a0, E_Y($s2)
		move $a1, $s6
		jal StepToward
		sb $v0, E_Y($s2)
			
		# 3) Renderiza o inimigo
		lbu $a0, E_X($s2)
		lbu $a1, E_Y($s2)
		jal GetUnitAddress
		move $a1, $v0
		
		lbu $t6, ET_SPRITE($s4)		# Carrega indice de sprite
		sll $t6, $t6, 2
		la $t7, EnemySpriteType
		add $t6, $t6, $t7
		lw $a0, 0($t6)
		li $a2, 16
		li $a3, 16
		
		jal DrawSprite
		
		# 4) Se chegou ao destino, muda o destino
		lbu $t8, E_X($s2)
		lbu $t9, E_Y($s2)
		
		bne $t8, $s5, UEBranch	# Pule se X != TargetX
		bne $t9, $s6, UEBranch	# Pule se Y != TergetY
		
		# Incrementa o E_PATH do inimigo
		lbu $t6, E_PATH($s2)
		addi $t6, $t6, 1
		sb $t6, E_PATH($s2)
		
		UEBranch:
		addi $s2, $s2, ENEMY_SIZE	# Endereco atual no vetor + ENEMY_SIZE
	addi $s0, $s0, 1
	j UELoop
	UELoopExit:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
	

	# Apaga todos os sprites de inimigos do mapa
# substituindo-os pelo sprite de terra
EraseAllEnemies:
	# Push
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	move $s0, $zero
	lw $s1, AliveEnemies
	la $s2, Enemies
	
	# Percorre vetor de inimigos
	EAELoop:
	beq $s0, $s1, EAELoopExit
		# Se a posicao estiver vazia, pule
		lbu $t0, E_RESERVED($s2)
		beqz $t0, EAEBranch0
		
		# identifica tiles
		lbu $s3, E_X($s2)		# X
		lbu $s4, E_Y($s2)		# Y
		addi $a0, $s3, 15	# X da ponta superior direita
		addi $a1, $s4, 15	# Y da ponta inferior esquerda
		andi $s3, $s3, 0xFFF0	# trunca X para o maior multiplo de 16
		andi $s4, $s4, 0xFFF0	# trunca Y para o maior multiplo de 16
		andi $a0, $a0, 0xFFF0	# trunca X da ponta superior direita
		andi $a1, $a1, 0xFFF0	# trunca Y da ponta superior direita
		
		# 1) Caso o inimigo esteja ocupando 2 tiles no eixo
		# horizontal, pinte antes o da direita
		beq $s3, $a0, EAEBranch1
		
		move $a1, $s4
		
		jal GetUnitAddress
		
		la $a0, Dirt
		move $a1, $v0
		li $a2, 16
		li $a3, 16
		
		jal DrawSprite
		
		j EAEBranch2
		
		# 2) Caso o inimigo esteja ocupando 2 tiles no eixo
		# vertical, pinte antes o de baixo
		EAEBranch1:
		beq $s4, $a1, EAEBranch2
		
		move $a0, $s3
		
		jal GetUnitAddress
		
		la $a0, Dirt
		move $a1, $v0
		li $a2, 16
		li $a3, 16
		
		jal DrawSprite
		
		# 3) Pinta o tile da posicao do inimigo truncada
		EAEBranch2:
		
		move $a0, $s3
		move $a1, $s4
		
		jal GetUnitAddress
		
		la $a0, Dirt
		move $a1, $v0
		li $a2, 16
		li $a3, 16
		
		jal DrawSprite

		EAEBranch0:
		addi $s2, $s2, ENEMY_SIZE
	addi $s0, $s0, 1
	j EAELoop
	EAELoopExit:
	
	# Pop
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra


# Apaga um inimigo especifico.
#	- a0: indice do inimigo
EraseEnemy:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	la $s2, Enemies
	mul $t0, $a0, ENEMY_SIZE
	add $s2, $s2, $t0
	
	# identifica tiles
	lbu $s3, E_X($s2)
	lbu $s4, E_Y($s2)
	addi $a0, $s3, 15	# X da ponta superior direita
	addi $a1, $s4, 15	# Y da ponta inferior esquerda
	andi $s3, $s3, 0xFFF0	# trunca X para o maior multiplo de 16
	andi $s4, $s4, 0xFFF0	# trunca Y para o maior multiplo de 16
	andi $a0, $a0, 0xFFF0	# trunca X da ponta superior direita
	andi $a1, $a1, 0xFFF0	# trunca Y da ponta superior direita
	
	# 1) Caso o inimigo esteja ocupando 2 tiles no eixo
	# horizontal, pinte antes o da direita
	beq $s3, $a0, EEBranch1
		
	move $a1, $s4
	
	jal GetUnitAddress
		
	la $a0, Dirt
	move $a1, $v0
	li $a2, 16
	li $a3, 16
	
	jal DrawSprite
	
	j EEBranch2
	
	# 2) Caso o inimigo esteja ocupando 2 tiles no eixo
	# vertical, pinte antes o de baixo
	EEBranch1:
	beq $s4, $a1, EEBranch2
	
	move $a0, $s3
		
	jal GetUnitAddress
		
	la $a0, Dirt
	move $a1, $v0
	li $a2, 16
	li $a3, 16
		
	jal DrawSprite
		
	# 3) Pinta o tile da posicao do inimigo truncada
	EEBranch2:
		
	move $a0, $s3
	move $a1, $s4
		
	jal GetUnitAddress
		
	la $a0, Dirt
	move $a1, $v0
	li $a2, 16
	li $a3, 16
		
	jal DrawSprite
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra


# Mata um determinado inimigo e organiza o array de inimigos
#	- a0: indice do inimigo
# OBS: Essa funcao necessita que ENEMY_SIZE seja multiplo de 4
KillEnemy:	
	lw $t1, AliveEnemies
	
	# Se o array estiver vazio, encerra
	bnez $t1, KEBranch0
	jr $ra
	KEBranch0:
	
	# Apaga o sprite
	addi $sp, $sp, -12
	sw $ra, 0($sp)
	sw $t1, 4($sp)
	sw $a0, 8($sp)
	jal EraseEnemy
	lw $ra, 0($sp)
	lw $t1, 4($sp)
	lw $a0, 8($sp)
	addi $sp, $sp, 12
	
	la $t0, Enemies
	mul $t2, $a0, ENEMY_SIZE
	add $t0, $t0, $t2
	sub $t3, $t1, $a0
	addi $t3, $t3, -1	# (inimigos vivos) - (indice) - 1
	
	# Se o indice for do ultimo inimigo, nao reordena
	beqz $t3, KEBranch1
	
	# Se o indice for de um inimigo do meio do array
	# organiza o array para que nao haja espacos
	# vazios entre os espacos reservados
	KELoop:
		addi $t3, $t3, -1
	
		# Copia o inimigo seguinte para a posicao atual,
		# uma word (4 bytes) por vez (ENEMY_SIZE / 4 words)
		li $t5, 0
		KECopyLoop:
			add $t6, $t0, $t5
			lw $t4, ENEMY_SIZE($t6)
			sw $t4, 0($t6)
			addi $t5, $t5, 4
		blt $t5, ENEMY_SIZE, KECopyLoop
	
		# Pula para a posicao seguinte
		addi $t0, $t0, ENEMY_SIZE
	bnez $t3, KELoop
	
	KEBranch1:
	
	addi $t1, $t1, -1
	sw $t1, AliveEnemies	# Decrementa inimigos vivos
	
	sb $zero, E_RESERVED($t0)	# Reservado = 0
	
	
	jr $ra	

	
# Tira E_HP do inimigo. Se E_HP == 0, mata o inimigo
#	- a0: indice do inimigo
#	- a1: dano
#	- v0: 0 se sobreviveu, 1 se morreu
DamageEnemy:
	la $t0, Enemies
	sll $t1, $a0, ENEMY_SHIFT
	add $t0, $t1, $t0 # inimigo especifico no vetor
	lbu $t2, E_HP($t0)
	sub $t2, $t2, $a1
	bgtz $t2, EnemyAlive
	
	# Caso o inimigo Morra
	
	# Carrega moedas ganhas
	lbu $t0, E_TYPE($t0)
	mul $t0, $t0, ENEMY_TYPE_SIZE
	la $t1, EnemyType
	add $t1, $t1, $t0
	lbu $t0, ET_COINS($t1)
	
	# KillEnemy -> EraseEnemy
	# (como Erase escreve em s2 -- s4, temos que salvar
	addi $sp, $sp, -20
	sw $ra, 0($sp)
	sw $s2, 4($sp)
	sw $s3, 8($sp)
	sw $s4, 12($sp)
	sw $t0, 16($sp)
	
	jal KillEnemy
	
	# Incrementa moedas
	lw $a0, 16($sp)
	jal IncreaseCoins
	
	lw $ra, 0,($sp)
	lw $s2, 4,($sp)
	lw $s3, 8,($sp)
	lw $s4, 12,($sp)
	addi $sp, $sp, 20
	
	li $v0, 1
	jr $ra


	EnemyAlive:
	sb $t2, E_HP($t0)
	li $v0, 0
	jr $ra


# Encontra o inimigo pelo ID
#	- a0: ID
#	- v0: endereco do inimigo, 0 se nao existe
SearchEnemy:
	la $t0, Enemies
	lw $t1, AliveEnemies
	li $t2, 0
	SearchLoop:
	beq $t2, $t1, SearchNone # id nao existe
		lbu $t3, E_ID($t0)
		beq $t3, $a0, EnemyFound
		addi $t0, $t0, ENEMY_SIZE
		addi $t2, $t2, 1
	j SearchLoop

	EnemyFound:
	move $v0, $t0
	jr $ra

	SearchNone:
	li $v0, 0
	jr $ra

# Deixa o inimigo lento. Substitui a lentidao atual.
#	- a0: endereco do inimigo
#	- a1: duracao, em passos (1 passo = 15 frames)
SlowEnemy:
	sb $a1, E_SLOWTIME($a0)
	jr $ra
