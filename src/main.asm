.include "constants.asm"

.data

.text
.globl main

main:
	Menu:
	
	jal InitMenu
	li $t0, STATE_MENU
	sw $t0, GameState
	
	MenuLoop:
		lw $t0, MenuEnabled
		beqz $t0, MenuLoopEnd
		
		jal ReadMenuInput
	
		li $v0, 32
		li $a0, 16	# ~ 60 fps
		syscall
	j MenuLoop
	MenuLoopEnd:
	
	jal InitGame
	jal InitEnemies
	jal InitWaves
	jal InitTowers
	jal InitMap
	jal InitGameLayout

	#li $a0, 0
	#jal SpawnEnemy
	
	#li $s7, 100

	
	GameLoop:
		lw $t0, GameState
		bne $t0, STATE_GAME, GameLoopEnd
		
		jal ReadInput
		jal UpdatePlayer
		jal UpdateTowers
		jal UpdatePlayerTower
		li $a0, 0
		jal RenderPlayer
		jal UpdateWave
		jal UpdateEnemies
		
#		bnez $s7, Testbranch
#		li $a0, 1
#		li $s7 100
#		jal SpawnEnemy
#		Testbranch:
		
		li $v0, 32
		li $a0, 16	# ~ 60 fps
		syscall
	j GameLoop
	GameLoopEnd:
	
	# Pausa de 2 segundos
	li $v0, 32
	li $a0, 2000
	syscall
	
	j Menu
	
	j Exit



Exit:
	li $v0, 10
	syscall


.include "render.asm"
.include "sprites.asm"
.include "player.asm"
.include "tower.asm"
.include "enemy.asm"
.include "map.asm"
.include "player_tower.asm"
.include "tower_combat.asm"
.include "game.asm"
.include "menu.asm"
.include "wave.asm"
.include "sounds.asm"
