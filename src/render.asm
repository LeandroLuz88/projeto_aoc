
.data

# Fonte de caracteres, de A a Z e 0 a 9.
# Cada byte é uma linha e cada bit do byte 
# representa um ponto a ser pintado
Font:
    # Letras maiusculas (A-Z)
    .byte 14,17,17,31,17,17,17,17    # A
    .byte 30,17,17,30,17,17,17,30     # B
    .byte 14,17,16,16,16,16,17,14    # C
    .byte 30,17,17,17,17,17,17,30     # D
    .byte 31,16,16,30,16,16,16,31     # E
    .byte 31,16,16,30,16,16,16,16     # F
    .byte 14,17,16,23,17,17,17,15    # G
    .byte 17,17,17,31,17,17,17,17   # H
    .byte 31,4,4,4,4,4,4,31          # I
    .byte 7,2,2,2,18,18,18,12         # J
    .byte 17,18,20,24,20,18,17,17   # K
    .byte 16,16,16,16,16,16,16,31     # L
    .byte 17,27,21,21,17,17,17,17   # M
    .byte 17,25,21,19,17,17,17,17   # N
    .byte 14,17,17,17,17,17,17,14     # O
    .byte 30,17,17,30,16,16,16,16   # P
    .byte 14,17,17,17,21,18,13,1     # Q
    .byte 30,17,17,30,20,18,17,17   # R
    .byte 15,16,16,14,1,1,1,30      # S
    .byte 31,4,4,4,4,4,4,4           # T
    .byte 17,17,17,17,17,17,17,14     # U
    .byte 17,17,17,17,17,10,4,4      # V
    .byte 17,17,17,21,21,21,10,10   # W
    .byte 17,17,10,4,10,17,17,17    # X
    .byte 17,17,10,4,4,4,4,4         # Y
    .byte 31,1,2,4,8,16,16,31         # Z

    # Numeros (0-9)
    .byte 14,17,19,21,25,17,14,0     # 0
    .byte 4,12,4,4,4,4,14,0          # 1
    .byte 14,17,1,2,4,8,31,0         # 2
    .byte 30,1,1,14,1,1,30,0         # 3
    .byte 2,6,10,18,31,2,2,0         # 4
    .byte 31,16,16,30,1,1,30,0       # 5
    .byte 14,16,16,30,17,17,14,0     # 6
    .byte 31,1,2,4,8,8,8,0           # 7
    .byte 14,17,17,14,17,17,14,0     # 8
    .byte 14,17,17,15,1,1,14,0       # 9
    
    # Outros
    .byte 0,0,0,14,0,0,0,0		# -


# Textos para o display de torres
Text_TORRES:	.asciiz "TORRES"
Text_SIMPLES:	.asciiz "1-SIMPLES"
Text_GELO:	.asciiz "2-GELO"
Text_RIFLE:	.asciiz "3-RIFLE"
Text_CANHAO:	.asciiz "4-CANHAO"

# Textos para o display de informacoes da partida
Text_TURNO:	.asciiz "TURNO-"
Text_CONSTRUCAO:.asciiz "CONSTRUCAO"
Text_ATAQUE:	.asciiz "ATAQUE"
Text_FIM:	.asciiz "FIM"
Text_HORDA:	.asciiz "HORDA"

# Textos para o display de atributos do jogador e de torre
Text_ARMA:	.asciiz "ARMA"
Text_STATUS:	.asciiz "STATUS"
Text_NIVEL:	.asciiz "NIVEL"
Text_VALOR:	.asciiz "VALOR"
Text_ALCANCE:	.asciiz "ALC"
Text_DANO:	.asciiz "DANO"
Text_RECARGA:	.asciiz "REC"
Text_SEM_CUSTO: .asciiz "-" # nivel maximo

# Textos e tabela de ponteiros para o display de torre selecionada
Text_TORRE_SIMPLES: .asciiz "TORRE SIMPLES"
Text_TORRE_GELO:    .asciiz "TORRE DE GELO"
Text_TORRE_RIFLE:   .asciiz "TORRE RIFLE"
Text_TORRE_CANHAO:  .asciiz "TORRE CANHAO"
Text_EFEITO_CONGELAMENTO:	.asciiz "EFEITO-CONGELAMENTO"
Text_EFEITO_DANO_EM_AREA:	.asciiz "EFEITO-DANO EM AREA"
.align 2
TowerNames:
	.word Text_TORRE_SIMPLES
      	.word Text_TORRE_GELO
     	.word Text_TORRE_RIFLE
      	.word Text_TORRE_CANHAO




StringBuffer:	.space 11	# Buffer de string que suporta 10 caracteres + 1 terminador



.text

# Pinta todo o bitmap de uma cor
PaintBackground:
	li $t0, BITMAP_BASE
	li $t1, BITMAP_END
	li $t2, BACKGROUND_COLOR	# Cor
	
	PaintBackgroundLoop:
		beq $t0, $t1, EndPaintBackgroundLoop
		sw $t2, 0($t0)
		addi $t0, $t0, 4
	j PaintBackgroundLoop
	EndPaintBackgroundLoop:
	
	jr $ra

# Desenha o mapa no bitmap com base na matriz "Map"
DrawMap:
	li $t0, 0		# índice i
	li $t1, 0		# indice j
	li $t2, 15 		# 15x15 tiles
	li $t3, MAP_BASE	# Endereço base do mapa (Endereço base + 251936960)
	la $t4, Map		# Matriz de mapa
	
	# Argumentos da função DrawSprite constantes
	li $a2, 16
	li $a3, 16
	
	# Push
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	DrawMapLoop1:
	beq $t0, $t2, DrawMapLoop1Exit
		DrawMapLoop2:
		beq $t1, $t2, DrawMapLoop2Exit
			lbu $t5, 0($t4)
			
			# Decidir se é caminho de terra ou grama
			beq $t5, 1, DrawMapBeqElse
			la $a0, Grass
			j DrawMapBeqExit
			DrawMapBeqElse:
			la $a0, Dirt
			DrawMapBeqExit:
			
			move $a1, $t3
			
			# Push
			addi $sp, $sp, -20
			sw $t0, 0($sp)
			sw $t1, 4($sp)
			sw $t2, 8($sp)
			sw $t3, 12($sp)
			sw $t4, 16($sp)
		
			jal DrawSprite
		
			# Pop
			lw $t0, 0($sp)
			lw $t1, 4($sp)
			lw $t2, 8($sp)
			lw $t3, 12($sp)
			lw $t4, 16($sp)
			addi $sp, $sp, 20
			
			addi $t3, $t3, 64
			addi $t4, $t4, 1
			
		addi $t1, $t1, 1	# j++
		j DrawMapLoop2
		DrawMapLoop2Exit:
		addi $t3, $t3, 31808	# Salto para a linha seguinte de 4((512*16)-(15*16))
	li $t1, 0		# j = 0
	addi $t0, $t0, 1	# i++
	j DrawMapLoop1
	DrawMapLoop1Exit:
	
	# Pop
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
	
# Funcao que retorna o endereço na memoria do Tile
# 	a0: Posicao x do tile
#	a1: Posicao y do tile
#	v0: Endereco do tile
GetTileAddress:
	sll $a0, $a0, 6		# x * 16 * 4 = 2^6
	sll $a1, $a1, 14	# y * 512 * 8 * 4 = y * 2^14
	
	li $v0, MAP_BASE	# Endereco base do mapa
	add $v0, $v0, $a0
	add $v0, $v0, $a1
	
	jr $ra
	
	
# Funcao que retorna o endereco na memoria de uma posicao em unidades do mapa do jogo
# 	a0: Posicao x em unidades
#	a1: Posicao y em unidades
#	v0: Endereco da unidade
GetUnitAddress:
	sll $a0, $a0, 2		# x * 4 bytes = 2^2
	sll $a1, $a1, Y_SHIFT
	
	li $v0, MAP_BASE	# Endereco base do mapa
	add $v0, $v0, $a0
	add $v0, $v0, $a1
	
	jr $ra
	
	
# Funcao que retorna o endereco na memoria de uma posicao em unidades do bitmap
# 	a0: Posicao x em unidades
#	a1: Posicao y em unidades
#	v0: Endereco da unidade
GetBitmapUnitAddress:
	sll $a0, $a0, 2	
	sll $a1, $a1, Y_SHIFT	
	
	li $v0, BITMAP_BASE	# Endereco base do bitmap
	add $v0, $v0, $a0
	add $v0, $v0, $a1
	
	jr $ra
	
	
# Retorna a cor do fundo em uma posição
#	a0: Posição x em unidades
#	a1: Posição y em unidades
#	v0: Cor (0x00RRGGBB)
BackgroundColor:
	# busca tipo de sprite do fundo do tile
	srl $t2, $a0, 4		# floor(x/16) = x_tile
	srl $t3, $a1, 4		# floor(y/16) = y_tile
	sll $t4, $t3, 4		# y_tile * 16
	sub $t3, $t4, $t3	# (y_tile * 16) - y_tile = y_tile * 15
	add $t2, $t2, $t3
	la $t3, Map
	add $t2, $t2, $t3	# endereco do indice do sprite de fundo
	lbu $t2, 0($t2)		# indice do sprite (0 = Grass, 1 = Dirt)
	move $t5, $t2

	# busca endereco do sprite do fundo do tile do ponto
	sll $t2, $t2,  2
	la $t3, MapSprite
	add $t2, $t2, $t3	# endereco do endereco do sprite de fundo
	lw $t2, 0($t2)		# endereco do sprite de fundo
	
	andi $t0, $a0, 15	# x mod 16
	andi $t1, $a1, 15	# y mod 16
	sll $t1, $t1, 4		# (y mod 16) * 16 = inicio da linha no sprite
	add $t0, $t0, $t1	# indice do ponto no sprite
	move $t6, $t0		# offset do pixel, usado pelo fallback de grama
	add $t0, $t0, $t2
	lbu $t0, 0($t0)		# indice da cor

	# Mostra a grama em baixo da parte transparente de torres
    bne $t0, $zero, BackgroundHasColor
    ble $t5, 1, BackgroundHasColor  # grama ou terra
    la $t2, Grass
    add $t0, $t6, $t2
    lbu $t0, 0($t0)

	
BackgroundHasColor:
	sll $t0, $t0, 2		# indice * 4
	la $t1, Colors
	add $t0, $t0, $t1
	lw $v0, 0($t0)		# cor
	
	jr $ra
	
	
# Desenha um retangulo de uma determinada cor na interface
# 	a0: Posicao x em unidades do bitmap
#	a1: Posicao y em unidades do bitmap
#	a2: Largura
#	a3: Altura
#	t0: cor (0xRRGGBB)
DrawRectangle:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	jal GetBitmapUnitAddress	# os atributos ja estao nos registradores
	
	move $t1, $v0
	move $t2, $zero
	move $t3, $zero
	
	li $t4, Y_JUMP
	sll $t5, $a2, 2
	sub $t4, $t4, $t5	# salto para a linha seguinte
	
	DRecRow:
	beq $t3, $a3, DRecRowExit
		DRecCol:
		beq $t2, $a2, DRecColExit
			sw $t0, 0($t1)		# pinta
			addi $t1, $t1, 4	# desloca para a proxima coluna
		addi $t2, $t2, 1
		j DRecCol
		DRecColExit:
	add $t1, $t1, $t4	# desloca para a proxima linha
	move $t2, $zero
	addi $t3, $t3 1
	j DRecRow
	DRecRowExit:
	
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4

	jr $ra
	

# Desenha um caractere no bitmap
#	a0: Posicao x em unidades do bitmap
#	a1: Posicao y em unidades do bitmap
#	a2: Codigo ascii. Apenas letras MAIUSCULAS ou numeros
#	a3: Cor (0xRRGGBB)
DrawChar:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# 1) Checando se o char é uma letra, um numero ou invalido
	
	bne $a2, 45, IsNotHyphen
	li $t0, 36
	j DCBranch
	
	IsNotHyphen:

	li $t0, 65
	slt $t0, $a2, $t0	# < 'A'
	bnez $t0, CharIsNumber
	
	li $t0, 90
	slt $t0, $t0, $a2	# > 'Z'
	bnez $t0, DCExit
	
	# Indice do array Font como letra
	addi $t0, $a2, -65
	
	j DCBranch
	
	CharIsNumber:
	li $t0, 48
	slt $t0, $a2, $t0	# < '0'
	bnez $t0, DCExit
	
	li $t0, 57
	slt $t0, $t0, $a2	# > '9'
	bnez $t0, DCExit
	
	# Indice do array Font como numero
	addi $t0, $a2, -22	# -48 + 26
	
	
	# 2) Desenha o char no bitmap se for valido
	
	DCBranch:

	# Ajusta o array Font para o indice
	sll $t0, $t0, 3		# CHAR_HEIGHT = 8 = 2^3
	la $t1, Font
	add $t0, $t1, $t0	# Posicao que armazena os bytes do caractere
	
	jal GetBitmapUnitAddress	# Os atributos ja estao nos registradores
	move $t1, $v0		# Posicao no bitmap
	
	move $t2, $zero
	DCRow:
	beq $t2, CHAR_HEIGHT, DCRowEnd
		li $t4, 16	# 2^(CHAR_WIDTH) = 2^5
		lbu $t5, 0($t0)	# Byte da linha
		move $t3, $zero
		DCCol:
		beq $t3, CHAR_WIDTH, DCColEnd
			#Verifica se determinado bit do byte da linha eh 1 (pinta) ou 0 (nao pinta)
			and $t6, $t4, $t5
			beqz $t6, DCColBranch
			
			sw $a3, 0($t1)	# Pinta
			
			DCColBranch:
			
			srl $t4, $t4, 1		# Proximo bit
			addi $t1, $t1, 4	# Proxima posicao
		addi $t3, $t3, 1	# Proxima coluna
		j DCCol
		DCColEnd:
		addi $t0, $t0, 1
		addi $t1, $t1, 2028		# 4 * (512 - CHAR_WIDTH) = 4 * (512 - 5)
	addi $t2, $t2, 1	# Proxima linha
	j DCRow
	DCRowEnd:
	
	DCExit:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


# Desenha um texto no bitmap de acordo com uma string
#	a0: Posicao x em unidades do bitmap
#	a1: Posicao y em unidades do bitmap
#	a2: Endereco da string
#	a3: Cor (0xRRGGBB)
DrawText:
	addi $sp, $sp -4
	sw $ra, 0($sp)
	
	move $t0, $a0
	move $t1, $a1
	move $t2, $a2
	
	DTLoop:
		lbu $a2, 0($t2)
		beqz $a2, DTLoopEnd	# = '\0'
		beq $a2, 32, DTJump	# Caractere de espaco
		
		move $a0, $t0
		move $a1, $t1
		
		addi $sp, $sp, -12
		sw $t0, 0($sp)
		sw $t1, 4($sp)
		sw $t2, 8($sp)
		
		jal DrawChar
		
		lw $t0, 0($sp)
		lw $t1, 4($sp)
		lw $t2, 8($sp)
		addi $sp, $sp, 12
		
		DTJump:
		
		addi $t0, $t0, 6	# CHAT_WIDTH + 1
		addi $t2, $t2, 1	
	j DTLoop
	DTLoopEnd:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


# Converte um inteiro nao negativo em string ASCII terminada em '\0'
#	a0: Numero (unsigned)
#	a1: Endereco do buffer
#	v0: Quantidade de caracteres (sem o terminador)
IntToString:
	li $t1, 10
	move $t0, $a0
	move $t2, $zero           # Quantidade de digitos
	
	# Conta o numero de digitos decimais
	ITSCount:
		addi $t2, $t2, 1
		divu $t0, $t1
		mflo $t0	# Quociente
	bnez $t0, ITSCount      # Do-while: o 0 gera 1 digito
	
	add $t3, $a1, $t2       # Posicao do terminador
	sb $zero, 0($t3)
	move $v0, $t2
	move $t0, $a0
  
	ITSFill:
		addi $t3, $t3, -1
		divu $t0, $t1
		mflo $t0        # Quociente
		mfhi $t4        # Resto = digito
		addi $t4, $t4, 48
		sb $t4, 0($t3)
	bne $t3, $a1, ITSFill

	jr $ra

# Escreve um preco na cor COST_COLOR
#	a0: x
#   a1: y
#	a2: preco (0 = nivel maximo, escreve "-")
DrawCost:
	addi $sp, $sp, -12
	sw $ra, 0($sp)
	sw $a0, 4($sp)
	sw $a1, 8($sp)

	la $t9, Text_SEM_CUSTO
	beqz $a2, DCDraw
	move $a0, $a2
	la $a1, StringBuffer
	jal IntToString

	la $t9, StringBuffer

	DCDraw:
	lw $a0, 4($sp)
	lw $a1, 8($sp)
	move $a2, $t9
	li $a3, COST_COLOR
	jal DrawText

	lw $ra, 0($sp)
	addi $sp, $sp, 12
	jr $ra



# Atualiza o display de vida de acordo com a vida atual
UpdateLifeDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Apaga o display
	li $a0, LIFE_DISPLAY_X
	li $a1, LIFE_DISPLAY_Y
	li $a2, 24
	li $a3, CHAR_HEIGHT
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	lw $a0, Life
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, LIFE_DISPLAY_X
	li $a1, LIFE_DISPLAY_Y
	la $a2, StringBuffer
	li $a3, 0xFFFFFF
	jal DrawText
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


# Atualiza o display de moedas de acordo com a quantidade de moedas atual
UpdateCoinsDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Apaga o display
	li $a0, COINS_DISPLAY_X
	li $a1, COINS_DISPLAY_Y
	li $a2, 24
	li $a3, CHAR_HEIGHT
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	lw $a0, Coins
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, COINS_DISPLAY_X
	li $a1, COINS_DISPLAY_Y
	la $a2, StringBuffer
	li $a3, COST_COLOR
	jal DrawText
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	
	
# Atualiza display de horda
UpdateWaveDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Apaga o display
	li $a0, WAVE_DISPLAY_X
	li $a1, WAVE_DISPLAY_Y
	li $a2, 24
	li $a3, CHAR_HEIGHT
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	lw $a0, WaveIndex
	addi $a0, $a0, 1
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, WAVE_DISPLAY_X
	li $a1, WAVE_DISPLAY_Y
	la $a2, StringBuffer
	li $a3, 0xFFFFFF
	jal DrawText

	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


# Atualiza o display de turno
UpdateTurnDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Apaga o display
	li $a0, TURN_DISPLAY_X
	li $a1, TURN_DISPLAY_Y
	li $a2, 60
	li $a3, CHAR_HEIGHT
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	lw $t0, GameState
	beq $t0, STATE_VICTORY, UTDEndGame	# STATE_VICTORY
	beq $t0, STATE_DEFEAT, UTDEndGame	# STATE_DEFEAT
	
	lw $t0, Turn
	
	li $t1, TURN_WAVE
	beq $t0, $t1, UTDWave
	la $a2, Text_CONSTRUCAO
	li $a3, 0xCDCCFF	# Azul claro
	
	j UTDDraw
		
	UTDWave:
	la $a2, Text_ATAQUE
	li $a3, 0xFA7A7A	# Vermelho claro
	
	j UTDDraw
	
	UTDEndGame:
	la $a2, Text_FIM
	li $a3, 0xFFFFFF
	
	UTDDraw:
	li $a0, TURN_DISPLAY_X
	li $a1, TURN_DISPLAY_Y
	
	jal DrawText
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	

# Atualiza todo o quadro que mostra a torre selecionada
# (sobre a qual o jogador esta) com base em SelectedTower
UpdateTowerStatsDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Apaga o display
	li $a0, 8
	li $a1, 136
	li $a2, 120
	li $a3, 112
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	lw $t0, SelectedTower
	beqz $t0, UTSDEnd
	
	# 1) Escreve textos fixos
	
	# 1.1) Escreve NIVEL
	li $a0, 12
	li $a1, 156
	la $a2, Text_NIVEL
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 1.2) Escreve STATUS
	li $a0, 12
	li $a1, 172
	la $a2, Text_STATUS
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 1.3) Escreve VALOR
	li $a0, TOWER_STATS_DISPLAY_X
	li $a1, TOWER_STATS_DISPLAY_Y
	addi $a1, $a1, -12
	la $a2, Text_VALOR
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 1.4) Escreve ALC
	li $a0, 12
	li $a1, 184
	la $a2, Text_ALCANCE
	li $a3,	RANGE_COLOR
	jal DrawText
	
	# 1.5) Escreve DANO
	li $a0, 12
	li $a1, 196
	la $a2, Text_DANO
	li $a3,	DAMAGE_COLOR
	jal DrawText
	
	# 1.6) Escreve REC
	li $a0, 12
	li $a1, 208
	la $a2, Text_RECARGA
	li $a3,	COOLDOWN_COLOR
	jal DrawText
	
	
	
	
	# 2) Escreve textos variaveis
	
	lw $t0, SelectedTower
	
	# 2.1) Escreve o nome da torre
	lw $t1, T_TYPE($t0)
	sll $t1, $t1, 2
	la $t2, TowerNames
	add $t1, $t1, $t2
	lw $a2, 0($t1)
	li $a0, 12
	li $a1, 140
	li $a3, 0xFFFFFF
	jal DrawText
	

	# 2.2) Escreve o nivel da torre
	lw $t0, SelectedTower
	lw $a0, T_LEVEL($t0)
	la $a1, StringBuffer
	jal IntToString
	move $a2, $a1
	li $a0, 50
	li $a1, 156
	li $a3, 0XFFFFFF
	jal DrawText

	# 2.2.1) Escreve o preco para evoluir a torre
	lw $t0, SelectedTower
	lw $t1, T_LEVEL($t0)
	move $a2, $zero
	bge $t1, MAX_LEVEL, UTSDCost
	lw $t2, T_TYPE($t0)
	mul $t2, $t2, MAX_LEVEL
	add $t2, $t2, $t1
	sll $t2, $t2, 2
	lw $a2, TowerUpgradeCosts($t2)

	UTSDCost:
	li $a0, 64
	li $a1, 156
	jal DrawCost

	
	# Carrega stats da torre
	lw $a0, SelectedTower
	jal GetTowerStats
	move $t0, $v0
	
	# Armazena os stats da torre na pilha
	addi $sp, $sp, -4
	sw $t0, 0($sp)
	
	
	# 2.3) Escreve valor do alcance
	lw $a0, STAT_RANGE($t0)
	la $a1, StringBuffer
	jal IntToString
	move $a2, $a1
	li $a0, TOWER_STATS_DISPLAY_X
	li $a1, TOWER_STATS_DISPLAY_Y
	li $a3, RANGE_COLOR
	jal DrawText
	
	# 2.4) Escreve valor do dano
	lw $t0, 0($sp)
	lw $a0, STAT_DAMAGE($t0)
	la $a1, StringBuffer
	jal IntToString
	move $a2, $a1
	li $a0, TOWER_STATS_DISPLAY_X
	li $a1, TOWER_STATS_DISPLAY_Y
	addi $a1, $a1, 12
	li $a3, DAMAGE_COLOR
	jal DrawText
	
	# 2.5) Escreve valor da recarga
	lw $t0, 0($sp)
	lw $a0, STAT_COOLDOWN($t0)
	la $a1, StringBuffer
	jal IntToString
	move $a2, $a1
	li $a0, TOWER_STATS_DISPLAY_X
	li $a1, TOWER_STATS_DISPLAY_Y
	addi $a1, $a1, 24
	li $a3, COOLDOWN_COLOR
	jal DrawText
	
	addi $sp, $sp, 4
	
	
	# 3) Escreve efeito, se tiver
	
	lw $t0, SelectedTower
	lw $t0, T_TYPE($t0)
	
	# Se for de gelo, escreve o efeito
	bne $t0, TOWER_ICE, SelectedTowerNotIce
	li $a0, 12
	li $a1, 224
	la $a2, Text_EFEITO_CONGELAMENTO
	li $a3, 0xFFFFFF
	jal DrawText
	
	SelectedTowerNotIce:
	# Se for canhao, escreve o efeito
	bne $t0, TOWER_CANNON, UTSDEnd
	li $a0, 12
	li $a1, 224
	la $a2, Text_EFEITO_DANO_EM_AREA
	li $a3, 0xFFFFFF
	jal DrawText
	
	UTSDEnd:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra

		
# Atualiza o display de atributos da arma do jogador
# com base nos dados atuais de PlayerStats e PlayerStatsLevels
UpdatePlayerStatsDisplay:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Apaga o display
	li $a0, PLAYER_STATS_DISPLAY_X
	li $a1, PLAYER_STATS_DISPLAY_Y
	li $a2, 68	# Largura
	li $a3, 32	# Altura
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	# 1) Desenha os niveis
	
	# 1.1) Nivel do alcance
	la $t0, PlayerStatLevels
	lw $a0, 0($t0)		# 0 = PlayerRange * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	li $a1, PLAYER_STATS_DISPLAY_Y
	la $a2, StringBuffer
	li $a3, RANGE_COLOR
	jal DrawText
	
	# 1.2) Nivel do dano
	la $t0, PlayerStatLevels
	lw $a0, 4($t0)		# 4 = PlayerDamage * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 12
	la $a2, StringBuffer
	li $a3, DAMAGE_COLOR
	jal DrawText
	
	# 1.3) Nivel da recarga
	la $t0, PlayerStatLevels
	lw $a0, 8($t0)		# 8 = PlayerCooldown * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 24
	la $a2, StringBuffer
	li $a3, COOLDOWN_COLOR
	jal DrawText
	
	# 2) Escreve os valores dos atributos
	
	# 2.1) Valor do alcance
	la $t0, PlayerStats
	lw $a0, 0($t0)		# 0 = PlayerRange * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 38
	li $a1, PLAYER_STATS_DISPLAY_Y
	la $a2, StringBuffer
	li $a3, RANGE_COLOR
	jal DrawText
	
	# 2.2) Valor do dano
	la $t0, PlayerStats
	lw $a0, 4($t0)		# 4 = PlayerDamage * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 38
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 12
	la $a2, StringBuffer
	li $a3, DAMAGE_COLOR
	jal DrawText
	
	# 2.3) Valor da recarga
	la $t0, PlayerStats
	lw $a0, 8($t0)		# 8 = PlayerCooldown * 4
	la $a1, StringBuffer
	jal IntToString
	
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 38
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 24
	la $a2, StringBuffer
	li $a3, COOLDOWN_COLOR
	jal DrawText

	# 3) Escreve o preco para evoluir cada atributo
	# 3.1) Preco do alcance
	la $t0, PlayerStatLevels
	lw $t1, 0($t0)
	move $a2, $zero
	bge $t1, MAX_LEVEL, UPSDCost0
	sll $t1, $t1, 2
	lw $a2, PlayerUpgradeCosts+-4($t1)

	UPSDCost0:
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 56
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 0
	jal DrawCost
	
	# 3.2) Preco do dano
	la $t0, PlayerStatLevels
	lw $t1, 4($t0)
	move $a2, $zero
	bge $t1, MAX_LEVEL, UPSDCost1
	sll $t1, $t1, 2
	lw $a2, PlayerUpgradeCosts+4($t1)

	UPSDCost1:
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 56
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 12
	jal DrawCost
	
	# 3.3) Preco da recarga
	la $t0, PlayerStatLevels
	lw $t1, 8($t0)
	move $a2, $zero
	bge $t1, MAX_LEVEL, UPSDCost2
	sll $t1, $t1, 2
	lw $a2, PlayerUpgradeCosts+12($t1)

	UPSDCost2:
	li $a0, PLAYER_STATS_DISPLAY_X
	addi $a0, $a0, 56
	li $a1, PLAYER_STATS_DISPLAY_Y
	addi $a1, $a1, 24
	jal DrawCost

	
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra


# Inicializa elementos visuais do layout de jogo
InitGameLayout:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# 1) Quadro das torres
	
	li $a0, 8
	li $a1, 8
	li $a2, 120
	li $a3, 112
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	# 1.1) Desenha os textos
	
	li $a0, 12
	li $a1, 12
	la $a2, Text_TORRES
	li $a3, 0xFFFFFF
	jal DrawText
	
	li $a0, 32
	li $a1, 28
	la $a2, Text_SIMPLES
	li $a3, 0xFFFFFF
	jal DrawText
	
	li $a0, 32
	li $a1, 48
	la $a2, Text_GELO
	li $a3, 0xFFFFFF
	jal DrawText
	
	li $a0, 32
	li $a1, 68
	la $a2, Text_RIFLE
	li $a3, 0xFFFFFF
	jal DrawText
	
	li $a0, 32
	li $a1, 88
	la $a2, Text_CANHAO
	li $a3, 0xFFFFFF
	jal DrawText

	# 1.1.1) Preco de cada torre
	
	la $t0, TowerUpgradeCosts
	lw $a2, 0($t0) # simples
	li $a0, 104
	li $a1, 28
	jal DrawCost
	
	la $t0, TowerUpgradeCosts
	lw $a2, 12($t0) # gelo
	li $a0, 104
	li $a1, 48
	jal DrawCost
	
	la $t0, TowerUpgradeCosts
	lw $a2, 24($t0) # rifle
	li $a0, 104
	li $a1, 68
	jal DrawCost
	
	la $t0, TowerUpgradeCosts
	lw $a2, 36($t0) # canhao
	li $a0, 104
	li $a1, 88
	jal DrawCost
	
	# 1.2) Desenha torres
	
	li $a0, 12
	li $a1, 24
	li $a2, 16
	li $a3, 16
	li $t0, 0xAAAAAA
	jal DrawRectangle
	
	li $a0, 12
	li $a1, 24
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, TowerSimple
	li $a2, 16
	li $a3, 16
	jal DrawSprite
	
	li $a0, 12
	li $a1, 44
	li $a2, 16
	li $a3, 16
	li $t0, 0xAAAAAA
	jal DrawRectangle
	
	li $a0, 12
	li $a1, 44
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, TowerIce
	li $a2, 16
	li $a3, 16
	jal DrawSprite
	
	li $a0, 12
	li $a1, 64
	li $a2, 16
	li $a3, 16
	li $t0, 0xAAAAAA
	jal DrawRectangle
	
	li $a0, 12
	li $a1, 64
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, TowerRifle
	li $a2, 16
	li $a3, 16
	jal DrawSprite
	
	li $a0, 12
	li $a1, 84
	li $a2, 16
	li $a3, 16
	li $t0, 0xAAAAAA
	jal DrawRectangle
	
	li $a0, 12
	li $a1, 84
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, TowerCannon
	li $a2, 16
	li $a3, 16
	jal DrawSprite
	
	# 2) Quadro da torre selecionada
	
	li $a0, 8
	li $a1, 136
	li $a2, 120
	li $a3, 112
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	# 3) Quadro das informacoes da partida
	
	li $a0, 384
	li $a1, 8
	li $a2, 120
	li $a3, 112
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	# 3.1) Desenha coracao
	li $a0, 388
	li $a1, 12
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, Heart
	li $a2, 12
	li $a3, 13
	jal DrawSprite
	jal UpdateLifeDisplay
	
	# 3.2) Desenha moeda
	li $a0, 388
	li $a1, 28
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, Coin
	li $a2, 13
	li $a3, 13
	jal DrawSprite
	jal UpdateCoinsDisplay
	
	# 3.3) Escreve horda
	li $a0, 388
	li $a1, 44
	la $a2, Text_HORDA
	li $a3, 0xFFFFFF
	jal DrawText
	jal UpdateWaveDisplay
	
	# 3.4) Escreve turno
	li $a0, 388
	li $a1, 60
	la $a2, Text_TURNO
	li $a3, 0xFFFFFF
	jal DrawText
	jal UpdateTurnDisplay
	
	# 4) Quadro de atributos da arma do jogador
	
	li $a0, 384
	li $a1, 136
	li $a2, 120
	li $a3, 112
	li $t0, BOX_COLOR
	jal DrawRectangle
	
	# 4.1) Esccreve ARMA
	li $a0, 388
	li $a1, 140
	la $a2, Text_ARMA
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 4.2) Escreve STATUS
	li $a0, 388
	li $a1, 152
	la $a2, Text_STATUS
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 4.3) Escreve NIVEL
	li $a0, 432
	li $a1, 152
	la $a2, Text_NIVEL
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 4.4) Escreve VALOR
	li $a0, 470
	li $a1, 152
	la $a2, Text_VALOR
	li $a3, 0xFFFFFF
	jal DrawText
	
	# 4.5) Escreve ALC
	li $a0, 388
	li $a1, 164
	la $a2, Text_ALCANCE
	li $a3,	RANGE_COLOR
	jal DrawText
	
	# 4.6) Escreve DANO
	li $a0, 388
	li $a1, 176
	la $a2, Text_DANO
	li $a3,	DAMAGE_COLOR
	jal DrawText
	
	# 4.7) Escreve REC
	li $a0, 388
	li $a1, 188
	la $a2, Text_RECARGA
	li $a3,	COOLDOWN_COLOR
	jal DrawText
	
	jal UpdatePlayerStatsDisplay
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
