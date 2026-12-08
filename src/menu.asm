
.data

Text_INICIAR: .asciiz "INICIAR"
Text_SAIR: .asciiz "SAIR"
Text_Line: .asciiz "\n============================================================\n"
Text_KeysManual: .asciiz "MANUAL DE TECLAS\n\n'w', 'a', 's' e 'd': movimentar personagem\n'q': retornar ao menu\n'1', '2', '3' e '4': construir torres\n'e': evoluir torre selecionada\n't': alternar modo torre\nENTER: confirmar opção/iniciar horda\n'j': evoluir alcance da arma do jogador\n'k':evoluir dano da arma do jogador\n'l': evoluir (diminuir) tempo de recarga da arma do jogador" 

Selected_option:.word 0	# Opcao do menu selecionada (0 = INICIAR, 1 = SAIR)
Select_X:	.word SELECT_INITIAL_X
Select_Y:	.word SELECT_INITIAL_Y

MenuEnabled:	.word 0	# 1: menu habilitado; 0: menu desabilitado




.text

InitMenu:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	li $t0, 1
	sw $t0, MenuEnabled
	
	jal PaintBackground
	
	# Titulo do jogo
	li $a0, 80
	li $a1, 32
	jal GetBitmapUnitAddress
	move $a1, $v0
	la $a0, GameTitle
	li $a2, 32
	li $a3, 352
	jal DrawSprite
	
	
	# Texto de opcao iniciar
	li $a0, TEXT_INICIAR_X
	li $a1, TEXT_INICIAR_Y
	la $a2, Text_INICIAR
	li $a3, 0xFFFFFF
	jal DrawText
	
	# Textp de opcao sair
	li $a0, TEXT_SAIR_X
	li $a1, TEXT_SAIR_Y
	la $a2, Text_SAIR
	li $a3, 0xFFFFFF
	jal DrawText
	
	jal RenderSelect
	
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
	

ReadMenuInput:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	la $t0, 0xffff0000
	lw $t1, 0($t0)
	beqz $t1, MenuInputDone
	
	lw $t1, 4($t0)	# Carrega codigo ascii
	
	# Enter (\n)
	beq $t1, 10, TreatEnter
	# w
	beq $t1, 119, TryMoveSelectUp
	# s
	beq $t1, 115, TryMoveSelectDown
	

	MenuInputDone:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra


TreatEnter:
	lw $t0, Selected_option
	
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	jal PlayMenuConfirmSFX
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	# Iniciar
	li $t1, OPT_INICIAR
	bne $t0, $t1, NotIniciar
	sw $zero, MenuEnabled
	j MenuInputDone
	NotIniciar:
	
	# Sair
	beq $t0, OPT_SAIR, Exit
	
	j MenuInputDone
	
TryMoveSelectUp:
	lw $t0, Selected_option
	beqz $t0, MenuInputDone
	
	addi $sp, $sp, -4
	sw $t0, 0($sp)
	jal EraseSelect
	jal PlayMenuMoveSFX
	lw $t0, 0($sp)
	addi $sp, $sp, 4
	
	addi $t0, $t0, -1	# Uma opcao para cima
	sw $t0, Selected_option
	
	lw $t0, Select_Y
	addi $t0, $t0, -SELECT_JUMP
	sw $t0, Select_Y
	
	jal RenderSelect
	
	j MenuInputDone


TryMoveSelectDown:
	lw $t0, Selected_option
	li $t1, OPT_MAX
	addi $t1, $t1, -1
	bge $t0, $t1, MenuInputDone
	
	addi $sp, $sp, -4
	sw $t0, 0($sp)
	jal EraseSelect
	jal PlayMenuMoveSFX
	lw $t0, 0($sp)
	addi $sp, $sp, 4
	
	addi $t0, $t0, 1	# Uma opcao para baixo
	sw $t0, Selected_option
	
	lw $t0, Select_Y
	addi $t0, $t0, SELECT_JUMP
	sw $t0, Select_Y
	
	jal RenderSelect
	
	j MenuInputDone
	
	
# Apaga a seta de selecao
EraseSelect:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $a0, Select_X
	lw $a1, Select_Y
	li $a2, 6
	li $a3, 6
	li $t0, BACKGROUND_COLOR
	jal DrawRectangle
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra

	
# Desenha a seta de selecao na sua devida posicao	
RenderSelect:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $a0,	Select_X
	lw $a1, Select_Y
	jal GetBitmapUnitAddress
	
	la $a0, Select
	move $a1, $v0
	li $a2, 6
	li $a3, 6
	jal DrawSprite
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
	
	
PrintKeysManual:
	la $a0, Text_Line
	li $v0, 4
	syscall

	la $a0, Text_KeysManual
	li $v0, 4
	syscall
	
	la $a0, Text_Line
	li $v0, 4
	syscall
	
	jr $ra








