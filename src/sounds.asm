.data

# Arrays de sons sao organizados em: | Nota | Duracao (ms) | Instrumento | Volume |

TowerShotSFX:
	.byte 70, 40, 115, 100		# Simples
	.byte 96, 120, 9, 100		# Gelo
	.byte 40, 80, 116, 110		# Rifle
	.byte 30, 200, 115, 120		# Canhao
	.byte 20, 80, 127, 100		# Player torre
	
# Musicas
# Estrutura: | duracao | nota |
VictorySong:
	.word 200, key_C
	.word 200, key_C
	.word 200, key_Ds
	.word 200, key_C
	.word 200, key_Ds
	.word 400, key_Fs
	.word 200, key_G
	.word 1000, key_C4
	.word 0, 0

DefeatSong:
	.word 200, key_D
	.word 200, key_Ds
	.word 200, key_D
	.word 200, key_Cs
	.word 200, key_D
	.word 200, key_Cs
	.word 1000, key_C
	.word 0, 0



#

.text

# Toca o som de tiro de uma determinada torre
#	a0: indice do tipo de torre
PlayTowerShotSFX:
	la $t0, TowerShotSFX
	sll $a0, $a0, 2
	add $t0, $t0, $a0
	
	li $v0, 31	# syscall de som assincrono
	lbu $a0, 0($t0)
	lbu $a1, 1($t0)
	lbu $a2, 2($t0)
	lbu $a3, 3($t0)
	
	syscall
	
	jr $ra

	
# Toca som de moeda	
PlayCoinSFX:
	li $v0, 31
	li $a0, 88
	li $a1, 60
	li $a2, 11
	li $a3, 64
	syscall
	
	jr $ra
	

# Toca som de perca de vida
PlayLifeDecreaseSFX:
	li $v0, 31
	li $a0, 30
	li $a1, 250
	li $a2, 28
	li $a3, 100
	syscall
	
	jr $ra
	
	
# Toca som de mover a seta de selecao do menu
PlayMenuMoveSFX:
	li $a0, 84
	li $a1, 30
	li $a2, 115
	li $a3, 70
      	li $v0, 31
      	syscall
      	
      	jr $ra
  
  
# Toca som de confirmar uma opcao selecionada do menu
PlayMenuConfirmSFX:
      	li $a0, 79
      	li $a1, 120
      	li $a2, 11
    	li $a3, 90
     	li $v0, 31
     	syscall
      	
      	jr $ra
	

# Toca som de construcao
PlayConstructionSFX:	
	li $v0, 31
	li $a0, 80
	li $a1, 40
	li $a2, 115
	li $a3, 90
	syscall
	
	jr $ra
	

# Toca musica de vitoria
PlayVictorySong:
	la $t0, VictorySong
	
	PlayVictorySongLoop:
	lw $t1, 0($t0) 
	beqz $t1, PlayVictorySongLoopEnd
	
	li $v0, 31
	lw $a0, 4($t0)
	move $a1, $t1
	li $a2, 93
	li $a3, 100
	syscall

	li $v0 32
	lw $a0, 0($t0)
	syscall
	
	addi $t0, $t0, 8
	j PlayVictorySongLoop
	
	PlayVictorySongLoopEnd:
	
	jr $ra
	
	
# Toca musica de derrota
PlayDefeatSong:
	la $t0, DefeatSong
	
	PlayDefeatSongLoop:
	lw $t1, 0($t0) 
	beqz $t1, PlayDefeatSongLoopEnd
	
	li $v0, 31
	lw $a0, 4($t0)
	move $a1, $t1
	li $a2, 93
	li $a3, 100
	syscall

	li $v0 32
	lw $a0, 0($t0)
	syscall
	
	addi $t0, $t0, 8
	j PlayDefeatSongLoop
	
	PlayDefeatSongLoopEnd:
	
	jr $ra
	
