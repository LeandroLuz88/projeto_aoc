
.eqv Y_JUMP_MAP 	15	# Valor necessario para pular 1 tile abaixo




.data

.align 0
Map:	# 15x15 tiles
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
    .word TowerSimple1, TowerSimple2, TowerSimple3
    .word TowerIce1,    TowerIce2,    TowerIce3
    .word TowerRifle1,  TowerRifle2,  TowerRifle3
    .word TowerCannon1, TowerCannon2, TowerCannon3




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
	
