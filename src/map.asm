
.data

.align 0
Map:	# 15x15 tiles
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
      .byte 1,1,1,1,1,1,1,1,1,1,1,1,1,1,0
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,1,0
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,1,0
      .byte 0,1,1,1,1,1,1,1,1,1,1,1,1,1,0
      .byte 0,1,0,0,0,0,0,0,0,0,0,0,0,0,0
      .byte 0,1,0,0,0,0,0,0,0,0,0,0,0,0,0
      .byte 0,1,1,1,1,1,1,1,1,1,1,1,1,1,0
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,1,0
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,1,0
      .byte 0,1,1,1,1,1,1,1,1,1,1,1,1,1,0
      .byte 0,1,0,0,0,0,0,0,0,0,0,0,0,0,0
      .byte 0,1,0,0,0,0,0,0,0,0,0,0,0,0,0
      .byte 0,1,1,1,1,1,1,1,1,1,1,1,1,1,1
      .byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0




OldMap:
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0
    .byte 0, 1, 1, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0
    .byte 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0
    .byte 0, 1, 0, 0, 1, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0
    .byte 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0
    .byte 0, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0
    .byte 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

# Vetor de posicoes target dos inimigos 
# (Todos os valores são multiplicados por 16)
Path:
      .byte 0, 16       # (0, 1)
      .byte 208, 16     # (13, 1)
      .byte 208, 64     # (13, 4)
      .byte 16, 64      # (1, 4)
      .byte 16, 112     # (1, 7)
      .byte 208, 112    # (13, 7)
      .byte 208, 160    # (13, 10)
      .byte 16, 160     # (1, 10)
      .byte 16, 208     # (1, 13)
      .byte 224, 208    # (14, 13)
      .byte 225, 225    # Fim

OldPath:
    .byte 0, 16	        # (0, 1)
    .byte 176, 16   	# (11, 1)
    .byte 176, 80   	# (11, 5)
    .byte 128, 80   	# (8, 5)
    .byte 128, 128  	# (8, 8)
    .byte 192, 128 	# (12, 8)
    .byte 192, 160  	# (12, 10)
    .byte 64, 160    	# (4, 10)
    .byte 64, 80     	# (4, 5)
    .byte 16, 80    	# (1, 5)
    .byte 16, 208	# (1, 13)
    .byte 224, 208	# (14, 13)
    .byte 225, 225	# Fim

.align 2
# Vetor de sprites do mapa
MapSprite: # tile indo de 3 + tipo*3 + nivel - 1
	.word Grass, Dirt, Grass
    .word TowerSimple, TowerSimple2, TowerSimple3
    .word TowerIce,    TowerIce2,    TowerIce3
    .word TowerRifle,  TowerRifle2,  TowerRifle3
    .word TowerCannon, TowerCannon2, TowerCannon3




.text

# Devolve o tipo de tile em uma determinada posicao do mapa
#	a0: x (em unidades do mapa)
#	a1: y (em unidades do mapa)
#	v0: tipo do tile (0 = grama, 1 = terra, ...)
GetTileType:
	srl $a0, $a0, 4		# piso(x/16)
	srl $a1, $a1, 4		# piso(y/16)
	mul $a1, $a1, Y_JUMP_MAP
	add $a0, $a0, $a1
	
	la $a1, Map
	add $a1, $a1, $a0
	lbu $v0, 0($a1)
	
	jr $ra
	
	
# Inicializa Map, definindo todos os tiles
# diferentes de 0 ou 1 como 0 (grama).
# Util para limpar torres posicionadas
# no mapa de partidas anteriores.
InitMap:
	la $t0, Map
	li $t1, 0

InitMapLoop:
	beq $t1, MAP_TOTAL_TILES, InitMapLoopEnd
	lbu $t2, 0($t0)
	
	# Mantem sprite se for 0 (Dirt) ou 1 (Grass)
	ble $t2, 1 InitMapKeep
	sb $zero, 0($t0)
	
	InitMapKeep:	
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	j InitMapLoop
InitMapLoopEnd:
	jr $ra
	
	
	
	
	
	
	
	
	
