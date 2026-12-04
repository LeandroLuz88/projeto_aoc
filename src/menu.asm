# Posicoes dos textos de opcoes do menu
.eqv TEXT_INICIAR_X 220
.eqv TEXT_INICIAR_Y 128
.eqv TEXT_SAIR_X 220
.eqv TEXT_SAIR_Y 140

# Dados da seta de selecao
.eqv SELECT_INITIAL_X 	205
.eqv SELECT_INITIAL_Y 	129
.eqv SELECT_COLOR	0xffd300
.eqv SELECT_JUMP	12	# Unidades que o select deve pular para avancar de opcao

# Opcoes do menu
.eqv OPT_MAX	2
.eqv OPT_INICIAR 0
.eqv OPT_SAIR	1




.data

Text_INICIAR: .asciiz "INICIAR"
Text_SAIR: .asciiz "SAIR"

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
	
	li $a0, TEXT_INICIAR_X
	li $a1, TEXT_INICIAR_Y
	la $a2, Text_INICIAR
	li $a3, 0xFFFFFF
	jal DrawText
	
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
	
	
