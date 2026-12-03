.eqv STATE_MENU 0
.eqv STATE_GAME 1

.data

Life:	.word 5	# Valor temporario de vida
Coins:	.word 0
GameState: .word 0	# Variavel que indica em que estado esta o programa (0 = menu, 1 = jogo)

.text
