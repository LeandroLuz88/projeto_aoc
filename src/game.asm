.eqv STATE_MENU 0
.eqv STATE_GAME 1

.eqv TURN_WAVE		0
.eqv TURN_BUILDING	1




.data

Life:	.word 5	# Valor temporario de vida
Coins:	.word 0
Turn:	.word 0	# Turno
GameState:	.word 0	# Variavel que indica em que estado esta o programa (0 = menu, 1 = jogo_em_curso, 2 = vitoria, 3 = derrota)




.text


SetTurnWave:
	li $t0, TURN_WAVE
	sw $t0, Turn
	
	# Desativa construcao
	sw $zero, BuildingEnabled
	
	jr $ra
	

SetTurnBuilding:
	li $t0, TURN_BUILDING
	sw $t0, Turn
	
	# Ativa construcao
	li $t0, 1
	sw $t0, BuildingEnabled
	
	jr $ra
	
	
# Funcao que inicializa elementos como
# interface, mapa e jogador.
InitGame:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, STATE_GAME
	sw $t0, GameState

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

