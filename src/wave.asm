

.data

# Habilitacao da atualizacao de hordas
WavesEnabled:	.word 0	# 0: hordas desabilitadas; 1: hordas habilitadas

# Indice da horda atual, relativa ao array PhaseWaves
# Varia de 0  a (NUM_WAVES - 1)
WaveIndex: .word 0

# Armazena o endereco da Wave Spawn atual
CurrentWaveSpawn: .word 0

# Variavel que armazena o numero de ciclo atual ate o proximo spawn de inimigo
CurrentWaveCounter: .word 0

# Array com os endereços das Waves da fase
# Para calcular: PhaseWaves + (WaveIndex * WAVE_JUMP)
PhaseWaves:
	.word Wave1
	.word Wave2
	.word Wave3
	.word Wave4
	.word Wave5

# 1s ~ 62 ciclos
# 5s ~ 312 ciclos
# 10s ~ 625 ciclos
# Arrays de Wave
# - Cada posicao eh um spawn de um inimigo (Struct Wave Spawn)
# - Cada posicao do array possui o numero de ciclos ate
# poder gerar o inimigo e o tipo do inimigo.
# - Ha varias array Wave (Wave1, Wave2, etc...)
# - A ultima posicao deve ter valores negativos
# | contador | tipo_inimigo |
Wave1:
	.word s1, 0
	.word s2, 0
	.word s1, 0
	.word s1, 0
	.word s5, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s5, 0
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word -1, -1
Wave2:
	.word s2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 1
	.word s1, 1
	.word -1, -1
Wave3:
	.word s2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s5, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word -1, -1
Wave4:
	.word s2, 3
	.word s2, 1
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s1, 1
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 1 
	.word s1_2, 3
	.word s1_2, 1 
	.word s1_2, 3
	.word s1_2, 1 
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1, 1
	.word -1, -1
Wave5:
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 2
	.word s1_2, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1, 0
	.word s1, 0
	.word s1_2, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word s2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1_2, 3
	.word s1, 0
	.word s1_2, 0
	.word s1, 0
	.word s1, 0
	.word s1, 2
	.word s1_2, 2
	.word s1, 1
	.word -1, -1


.text


# Inicializa hordas
# Deve ser chamada antes de comecar a chamar UpdateWave
InitWaves:	
	sw $zero, WaveIndex
	
	# Armazena endereço de Wave1 em CurrentWave
	la $t0, PhaseWaves
	lw $t0, 0($t0)
	sw $t0, CurrentWaveSpawn
	
	# Seta o contador atual
	lw $t0, WS_COUNTER($t0)
	sw $t0, CurrentWaveCounter
	
	jr $ra


# Habilita a aualizacao de horda
EnableWaves:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, 1
	sw $t0, WavesEnabled
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	

# Desabilita a atualizacao de horda
DisableWaves:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	sw $zero, WavesEnabled
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra

# Funcao que atualiza as hordas do jogo.
# Deve ser chamado a cada loop de jogo.
UpdateWave:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Se a atualizacao de hordas esta habilitada
	lw $t0, WavesEnabled
	beqz $t0, UpdateWaveEnd
	
	# 1) Se a horda acabou (CurrentWaveSpawn < 0)
	lw $t0, CurrentWaveCounter
	slt $t1, $t0, $zero
	beqz $t1, WaveNotEnded
	
	# 1.1) Se a horda acabou e ha inimigo vivo
	lw $t1, AliveEnemies
	bnez $t1, UpdateWaveEnd
	
	# 1.2) Se a horda acabou e NAO ha inimigo vivo
	j InitNextWave	# Inicializa a proxima horda
	
	# Se a horda NAO acabou
	WaveNotEnded:
	
	# 2) Se o contador atual eh zero
	bnez $t0, CounterNotZero
	
	# 2.1) Se o contador atual eh zero e ha espaco para mais inimigos
	j SpawnNextEnemy
	
	# 3) Se o contador atual eh maior zero
	CounterNotZero:
	
	lw $t0, CurrentWaveCounter
	addi $t0, $t0, -1
	sw $t0, CurrentWaveCounter
	
	UpdateWaveEnd:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
InitNextWave:
	# Incrementa indice de horda
	lw $t0, WaveIndex
	addi $t0, $t0, 1
	li $t1 NUM_WAVES
	slt $t1, $t0, $t1
	bnez $t1, ThereAreWaves
	
	# Acabaram as hordas
	jal SetGameStateVictory
	jal DisableWaves
	jal UpdateWaveDisplay
	jal UpdateTurnDisplay
	j UpdateWaveEnd
	
	ThereAreWaves:
	sw $t0, WaveIndex
	
	la $t1, PhaseWaves
	sll $t0, $t0, 2		# WaveIndex * 4
	add $t0, $t0, $t1
	
	lw $t0, 0($t0)
	sw $t0, CurrentWaveSpawn
	
	lw $t0, WS_COUNTER($t0)
	sw $t0, CurrentWaveCounter
	
	jal SetTurnBuilding
	jal UpdateTurnDisplay
	jal UpdateWaveDisplay
	
	j UpdateWaveEnd
SpawnNextEnemy:
	lw $t1, AliveEnemies
	li $t0, MAX_ENEMIES
	slt $t1, $t1, $t0
	beqz $t1, UpdateWaveEnd		# Enemy Cheio: espera

	lw $t0, CurrentWaveSpawn
	lw $a0, WS_ENEMY_TYPE($t0)
	jal SpawnEnemy
	beqz $v0, UpdateWaveEnd     # Falhou: tenta de novo no proximo frame

	lw $t0, CurrentWaveSpawn
	addi $t0, $t0, WS_SIZE
	sw $t0, CurrentWaveSpawn
	lw $t0, WS_COUNTER($t0)
	sw $t0, CurrentWaveCounter
	
	j UpdateWaveEnd
