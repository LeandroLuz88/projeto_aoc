
.data

# Posicao inicial do jogador em unidades do bitmap
PlayerX: .word 112
PlayerY: .word 0

# Onde o jogador esta desenhado na tela agora (comeca igual a PlayerX/Y)
DrawnUnitX: .word 112
DrawnUnitY: .word 112

# Destino do movimento do jogador (se estah parado, eh a posicao do jogador)
TargetUnitX: .word 112
TargetUnitY: .word 112

# Unidades andadas por frame (16 unidades = 1 tile)
PlayerSpeed: .word 6 # da pra deixar em 2 ou 3

# Indica de ha movimento ou nao, 0 == parado, 1 == movimentando
Moving: .word 0

# 0 == jogador normal, 1 == modo torre
PlayerMode: .word 0

# Sprite usado pelo RenderPlayer. Muda ao entrar no modo Torre
PlayerSprite: .word Player

# Tower sobre a qual o jogador esta posicionado (0 se nao estiver sobre uma torre)
SelectedTower: .word 0

# Quantidade de frames em que o jogador fica com sprite de pulo
PlayerJumpTime: .word 0

.text

ReadInput:
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Se o jogador ja esta se movendo, ignora o teclado
	la $t0, Moving
	lw $t1, 0($t0)
	bne $t1, $zero, InputDone
	
	li $t0, 0xffff0000	# Endereco de registro de controle
	lw $t1, 0($t0)
	andi $t1, $t1, 1
	beq $t1, $zero, InputDone
	
	lw $t1, 4($t0)
	
	# Se esta no turno de construcao
	lw $t0, Turn
	bne $t0, TURN_BUILDING, NotBuildingTurn
	
	# ENTER (\n)
	bne $t1, 10, PlayerInputNotEnter
	jal SetTurnWave
	j InputDone

	PlayerInputNotEnter:
	
	NotBuildingTurn:

	# t == modo torre // ASCII 116
	bne $t1, 116, NotPlayerTower
	jal TogglePlayerMode
	j InputDone
	NotPlayerTower:

	# e == evoluir uma torre especifica
	li $t0, 101
	bne $t1, $t0, NotUpgradeTower
	la $t0, SelectedTower
	lw $a0, 0($t0)
	j UpgradeTower

	NotUpgradeTower:

	# j, k e l evoluem alcance, dano e recarga do jogador 
	addi $t0, $t1, -106
	sltiu $t2, $t0, 3
	beq $t2, $zero, NotUpgradePlayer
	move $a0, $t0
	jal UpgradePlayerStat
	j InputDone

	NotUpgradePlayer:

	# Se o player ta modo torre, ele nao anda
	lw $t0, PlayerMode
	bnez $t0, NoMove

	# w
	li $t0, 119
	beq $t1, $t0, MoveUp
	# a
	li $t0, 97
	beq $t1, $t0, MoveLeft
	# s
	li $t0, 115
	beq $t1, $t0, MoveDown
	# d
	li $t0, 100
	beq $t1, $t0, MoveRight
	
	NoMove:
	
	# q: encerrar partida e voltar para o menu
	li $t0, 113
	beq $t1, $t0, ExitGame
	
	# 1, 2, 3 e 4 constroem simples, gelo, rifle e canhao
	addi $t0, $t1, -49	# ASCII de '1' eh 49
	sltiu $t2, $t0, 4
	bnez $t2, InputBuild
	
	
	InputDone:
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
MoveUp:
	lw $t5, PlayerY

	li $a0, 0
	li $a1, -16
	jal CheckTileAhead
	
	beqz $v0, InputDone
	beq $v0, 1, MoveUpOneTile
	
	li $a0, 0
	li $a1, -32
	j TeleportPlayer
	
	MoveUpOneTile:
	
	addi $t5, $t5, -16	# destino: 1 tile acima
	
	la $t0, TargetUnitY
	sw $t5, 0($t0)
	j StartMove
MoveLeft:
	lw $t5, PlayerX
	
	li $a0, -16
	li $a1, 0
	jal CheckTileAhead
	
	beqz $v0, InputDone
	beq $v0, 1, MoveLeftOneTile
	
	li $a0, -32
	li $a1, 0
	j TeleportPlayer
	
	MoveLeftOneTile:
	
	addi $t5, $t5, -16	# destino: 1 tile a esquerda
	
	la $t0, TargetUnitX
	sw $t5, 0($t0)
	j StartMove
MoveDown:
	lw $t5, PlayerY

	li $a0, 0
	li $a1, 16
	jal CheckTileAhead
	
	beqz $v0, InputDone
	beq $v0, 1, MoveDownOneTile
	
	li $a0, 0
	li $a1, 32
	j TeleportPlayer
	
	MoveDownOneTile:
	
	addi $t5, $t5, 16	# destino: 1 tile abaixo
	
	la $t0, TargetUnitY
	sw $t5, 0($t0)
	j StartMove
MoveRight: 
	lw $t5, PlayerX
	
	li $a0, 16
	li $a1, 0
	jal CheckTileAhead
	
	beqz $v0, InputDone
	beq $v0, 1, MoveRightOneTile
	
	li $a0, 32
	li $a1, 0
	j TeleportPlayer
	
	MoveRightOneTile:
	 
	addi $t5, $t5, 16	# destino: 1 tile a direita
	
	la $t0, TargetUnitX
	sw $t5, 0($t0)
	j StartMove	
StartMove:
	la $t0, Moving
	li $t1, 1
	sw $t1, 0($t0)
	j InputDone
ExitGame:
	jal SetGameStateMenu
	j InputDone
InputBuild:
	move $a0, $t0
	jal TryBuildTower
	j InputDone

# Teletransporta o player dx unidade no eixo x e dy unidade no eixo y
#	a0: dx
#	a1: dy
TeleportPlayer:
	lw $t0, PlayerX
	add $t0, $t0, $a0
	sw $t0, PlayerX
	sw $t0, TargetUnitX
	
	lw $t0, PlayerY	
	add $t0, $t0, $a1
	sw $t0, PlayerY
	sw $t0, TargetUnitY
	
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	# Atualiza display de torres
	jal UpdateSelectedTower
	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	# Define estado de pulo do player
	li $t0, PLAYER_FIXED_JUMP_TIME
	sw $t0, PlayerJumpTime
	
	j InputDone
	

# Aproxima um valor do seu destino, sem passar dele
#	a0: Valor atual
#	a1: Destino
#	a2: Velocidade (quanto andar por chamada, > 0)
#	v0: Novo valor
StepToward:
	sub $t0, $a1, $a0	# t0 = distancia ate o destino (com sinal)
	bltz $t0, StepBack
	
	# Destino a frente (ou ja chegou)
	slt $t1, $a2, $t0	# 1 se velocidade < distancia
	beq $t1, $zero, StepArrive
	add $v0, $a0, $a2
	jr $ra
	
	StepBack:
	sub $t0, $zero, $t0	# t0 = |distancia|
	slt $t1, $a2, $t0
	beq $t1, $zero, StepArrive
	sub $v0, $a0, $a2
	jr $ra
	
	StepArrive:
	move $v0, $a1		# Se falta menos que um passo, para exatamente no destino
	jr $ra
	

# Atualiza o estado do jogador a cada frame
UpdatePlayer:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	UPNotJumping:
	
	la $t0, Moving
	lw $t1, 0($t0)
	beq $t1, $zero, UpdateDone	# Parado: nada a fazer
	
	# Avanca PlayerSpeed unidades em direcao ao destino (eixo X)
	la $t0, PlayerX
	lw $a0, 0($t0)
	la $t0, TargetUnitX
	lw $a1, 0($t0)
	la $t0, PlayerSpeed
	lw $a2, 0($t0)
	jal StepToward
	la $t0, PlayerX
	sw $v0, 0($t0)
	
	# O mesmo no eixo Y
	la $t0, PlayerY
	lw $a0, 0($t0)
	la $t0, TargetUnitY
	lw $a1, 0($t0)
	la $t0, PlayerSpeed
	lw $a2, 0($t0)
	jal StepToward
	la $t0, PlayerY
	sw $v0, 0($t0)
	
	# Se ainda não chegou ao destino, continua em movimento
	la $t0, PlayerX
	lw $t1, 0($t0)
	la $t0, TargetUnitX
	lw $t2, 0($t0)
	bne $t1, $t2, UpdateDone
	
	la $t0, PlayerY
	lw $t1, 0($t0)
	la $t0, TargetUnitY
	lw $t2, 0($t0)
	bne $t1, $t2, UpdateDone
	
	# Chegou ao destino
	la $t0, Moving
	sw $zero, 0($t0)
	jal UpdateSelectedTower		# Atualiza o display de torre selecionada

	
	UpdateDone:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra
	

# Redesenha o jogador so quando ele muda de lugar
#	a0: 1 = forca renderizacao, 0 = nao forca renderizacao
RenderPlayer:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	bnez $a0, RPDrawBackground
	
	# Se o jogador estiver pulando um bloco de terra/caminho
	li $t1, 0	# 1 = forca redesenho
	lw $t0, PlayerJumpTime
	beqz $t0, RPJumpDone
	addi $t0, $t0, -1
	sw $t0, PlayerJumpTime
	bnez $t0, RPJumpDone
	li $t1, 1	# o pulo acabou e volta ao sprite normal
	
	RPJumpDone:
	
	bnez $t1, RPDrawBackground
	
	# Se a posição atual e a mesma que esta na tela, nao ha o que fazer
	la $t0, PlayerX
	lw $t1, 0($t0)
	la $t0, DrawnUnitX
	lw $t2, 0($t0)
	bne $t1, $t2, RPDrawBackground
	
	la $t0, PlayerY
	lw $t1, 0($t0)
	la $t0, DrawnUnitY
	lw $t2, 0($t0)
	beq $t1, $t2, RenderDone
	
	RPDrawBackground:
	# 1) Repinta o fundo na parte da posicao antiga que ficou descoberta
	la $t0, DrawnUnitX
	lw $a0, 0($t0)
	la $t0, DrawnUnitY
	lw $a1, 0($t0)
	la $t0, PlayerX
	lw $a2, 0($t0)
	la $t0, PlayerY
	lw $a3, 0($t0)
	jal RestoreBackground
	
	# 2) Desenha o jogador na posicao nova, ja com o fundo por trás
	lw $t0, PlayerJumpTime
	beqz $t0, RPNotJumping
	la $a2, PlayerJumping
	j RPDrawPlayer
  
	RPNotJumping:
	la $a2, Player
	
	RPDrawPlayer:

	la $t0, PlayerX
	lw $a0, 0($t0)
	la $t0, PlayerY
	lw $a1, 0($t0)
	jal DrawSpriteOnBackground
	
	# 3) Guarda onde o jogador ficou desenhado
	la $t0, PlayerX
	lw $t1, 0($t0)
	la $t0, DrawnUnitX
	sw $t1, 0($t0)
	
	la $t0, PlayerY
	lw $t1, 0($t0)
	la $t0, DrawnUnitY
	sw $t1, 0($t0)
	
	RenderDone:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	
	jr $ra

	
# Verifica o tile seguinte e se eh possivel se mover para ele
#	a0: variacao de x (-16, 0 ou 16)
#	a1: variacao de y (-16, 0 ou 16)
#	v0:
#		0: nao pode se mover (se for o limite do mapa ou se for terra seguida de limite)
#		1: pode mover 1 tile (se nao for terra e estiver no limite)
#		2: pode mover 2 tiles (se for terra e puder e o seguinte nao for terra)
# obs: usa registradores t0 a t4
CheckTileAhead:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $t0, PlayerX
	lw $t1, PlayerY
	move $t2, $a0
	move $t3, $a1
	
	add $t0, $t0, $t2
	add $t1, $t1, $t3

	# 1) Verifica se a nova posicao esta dentro dos limites do mapa
	li $t4, LEFT_LIMIT
	slt $t4, $t0, $t4
	bnez $t4, CantMove
	li $t4, RIGHT_LIMIT
	sgt $t4, $t0, $t4
	bnez $t4, CantMove
	li $t4, TOP_LIMIT
	slt $t4, $t1, $t4
	bnez $t4, CantMove
	li $t4, BOTTOM_LIMIT
	sgt $t4, $t1, $t4
	bnez $t4, CantMove
	
	# 2) Verifica se a nova posicao eh terra
	move $a0, $t0
	move $a1, $t1
	jal GetTileType
	bne $v0, 1, CanMoveOneTile	# se nao for terra, pode pular 1 tile
	
	# Ponto seguinte ao tile de terra
	add $t0, $t0, $t2
	add $t1, $t1, $t3
	
	# 3) Verifica se a posicao apos a terra esta dentro dos limites
	li $t4, LEFT_LIMIT
	slt $t4, $t0, $t4
	bnez $t4, CantMove
	li $t4, RIGHT_LIMIT
	sgt $t4, $t0, $t4
	bnez $t4, CantMove
	li $t4, TOP_LIMIT
	slt $t4, $t1, $t4
	bnez $t4, CantMove
	li $t4, BOTTOM_LIMIT
	sgt $t4, $t1, $t4
	bnez $t4, CantMove
	
	# 4) Verifica se o tile apos a terra eh terra tambem
	move $a0, $t0
	move $a1, $t1
	jal GetTileType
	bne $v0, 1, CanMoveTwoTiles
	
	j CantMove	# O tile seguinte a terra eh terra tambem
	

	CantMove:
	li $v0, 0
	j CTAExit
	
	CanMoveOneTile:
	li $v0, 1
	j CTAExit
	
	CanMoveTwoTiles:
	li $v0, 2
	j CTAExit
	
	
	CTAExit:	
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
	

# Atualiza SelectedTower (torre em que o jogador esta posicionado)
UpdateSelectedTower:
	addi $sp, $sp, -4
	sw $ra, 0($sp)
	
	lw $t0, PlayerX
	lw $t1, PlayerY
	srl $a0, $t0, 4	# Tile_X = piso(Unit_X / 16)
	srl $a1, $t1, 4	# Tile_Y = piso(Unit_Y / 16)
	jal FindTowerAt
	
	bnez $v0, ChangeSelectedTower
	
	# Se nao ha torre selecionada e nem havia antes,
	# nao atualiza o display
	lw $t0, SelectedTower
	beqz $t0, USTEnd
	
	ChangeSelectedTower:
	
	sw $v0, SelectedTower
	jal UpdateTowerStatsDisplay

	
	USTEnd:
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra
