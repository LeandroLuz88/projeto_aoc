# Estado de GameState
.eqv STATE_MENU 0
.eqv STATE_GAME 1
.eqv STATE_VICTORY 2
.eqv STATE_DEFEAT 3

# Estados de Turn
.eqv TURN_WAVE		0
.eqv TURN_BUILDING	1

# Posicao da mensagem de vitoria
.eqv VICTORY_LABEL_X	172
.eqv VICTORY_LABEL_Y	104

# Posicao da mensagem de derrota
.eqv DEFEAT_LABEL_X	172
.eqv DEFEAT_LABEL_Y	98


.data

Life:	.word 5	# Valor temporario de vida
Coins:	.word 0
Turn:	.word 0	# Turno
GameState:	.word 0	# Variavel que indica em que estado esta o programa (0 = menu, 1 = jogo_em_curso, 2 = vitoria, 3 = derrota)




.text


SetTurnWave:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, TURN_WAVE
	sw $t0, Turn
	
	# Desativa construcao
	sw $zero, BuildingEnabled
	
	# Habilita atualizacao de horda
	jal EnableWaves
	jal UpdateWaveDisplay
	jal UpdateTurnDisplay
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	

SetTurnBuilding:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, TURN_BUILDING
	sw $t0, Turn
	
	# Ativa construcao
	li $t0, 1
	sw $t0, BuildingEnabled

	# Desabilita atualizacao de horda
	jal DisableWaves
	jal UpdateWaveDisplay
	jal UpdateTurnDisplay

	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	
	
# Funcao que inicializa elementos como
# interface, mapa e jogador.
InitGame:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, STATE_GAME
	sw $t0, GameState

	jal InitWaves
	jal SetTurnBuilding
	jal PaintBackground
	jal DrawMap

	# Desenha o jogador na posicao inicial
	la $t0, PlayerX
	lw $a0, 0($t0)
	la $t0, PlayerY
	lw $a1, 0($t0)
	la $a2, Player
	jal DrawSpriteOnBackground

	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra


SetGameStateVictory:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, STATE_VICTORY
	sw $t0, GameState
	
	# Imprime mensagem de vitoria na tela
	li $a0, VICTORY_LABEL_X
	li $a1, VICTORY_LABEL_Y
	jal GetBitmapUnitAddress
	
	la $a0, VictoryLabel
	move $a1, $v0
	li $a2, 48
	li $a3, 152
	jal DrawSprite
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


SetGameStateDefeat:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, STATE_DEFEAT
	sw $t0, GameState
	
	# Imprime mensagem de derrota na tela
	li $a0, DEFEAT_LABEL_X
	li $a1, DEFEAT_LABEL_Y
	jal GetBitmapUnitAddress
	
	la $a0, DefeatLabel
	move $a1, $v0
	li $a2, 48
	li $a3, 168
	jal DrawSprite
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	
	
# Diminui vida em 1 unidade
DecreaseLife:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $t0, Life
	addi $t0, $t0, -1
	sw $t0, Life
	
	jal UpdateLifeDisplay
	
	# Se Life <= 0, derrota
	lw $t0, Life
	blez $t0, DLDefeat
	j DLEnd
	
	DLDefeat:
	jal SetGameStateDefeat
	
	DLEnd:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	

# Incrementa a quantidade de moedas
#	a0: Quantidade de moedas a serem somadas a Coins
IncreaseCoins:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $t0, Coins
	add $t0, $t0, $a0
	sw $t0, Coins
	
	jal UpdateCoinsDisplay
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	
	
	
	
	
	
