# Arquivo com todas as contantes utilizadas no programa

# enemy.asm

# Struct Enemy:
# Estrutura de uma posicao no array "Enemies".
# Cada elemento possui ENEMY_SIZE bytes e
# cada byte representa um atributo variavel
# de um inimigo.
.eqv ENEMY_SIZE		8	# Tamanho de cada inimigo no array "Enemies". Recomendado ser multiplo de 4.
.eqv ENEMY_SHIFT	3
.eqv E_X		0
.eqv E_Y		1
.eqv E_PATH		2
.eqv E_HP		3
.eqv E_TYPE		4
.eqv E_SLOWTIME		5
.eqv E_DAMAGETIME	6
.eqv E_ID		7

.eqv MAX_ENEMIES	20
.eqv ENEMY_BYTES	160	# ENEMY_SIZE * MAX_ENEMIES

# Struct EnemyType:
# Armazena atributos constantes de cada tipo
# de inimigo.
.eqv ENEMY_TYPE_SIZE	4	# Tamanho de cada posicao no array "EnemyType"
.eqv ENEMY_TYPE_SHIFT	2
.eqv ET_SPRITE		0	# indice do array EnemySpriteType
.eqv ET_INIT_HP		1	# vida inicial
.eqv ET_VEL		2	# numero de unidades que ele anda a cada salto
.eqv ET_COINS		3	# recompensa por matar o inimigo

# Quantidade de frames entre um passo e o seguinte de todos os inimigos
.eqv ENEMY_FIXED_COOLDOWN 4

# Deslocamentos do array EnemySpriteType
.eqv ENEMY_SPRITE_DAMAGED_OFFSET 16	# 4 * 4
.eqv ENEMY_SPRITE_FROZEN_OFFSET 32	# 4 * 8

# Quantidade de frames padrao que um inimigo fica com sprite de dano apos ser atingido
.eqv DEFAULT_DAMAGE_TIME 2




# game.asm

# Estado de GameState
.eqv STATE_MENU 0
.eqv STATE_GAME 1
.eqv STATE_VICTORY 2
.eqv STATE_DEFEAT 3

# Estados de Turn
.eqv TURN_WAVE		0
.eqv TURN_BUILDING	1

# Posicao da mensagem de vitoria
.eqv VICTORY_LABEL_X	172
.eqv VICTORY_LABEL_Y	104

# Posicao da mensagem de derrota
.eqv DEFEAT_LABEL_X	172
.eqv DEFEAT_LABEL_Y	98

.eqv INITIAL_LIFE	5
.eqv INITIAL_COINS	100




# map.asm

.eqv Y_JUMP_MAP 	15	# Valor necessario para pular 1 tile abaixo
.eqv MAP_TOTAL_TILES	225	# Quantidade total de tiles no mapa (15 * 15)



# menu.asm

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




# player.asm

# Limites do mapa
.eqv TOP_LIMIT		0
.eqv BOTTOM_LIMIT	224	# 14 * 16
.eqv LEFT_LIMIT		0
.eqv RIGHT_LIMIT	224	# 14 * 16

# Tempo em que o jogador fica no estado de "pulo" sobre um caminho
.eqv PLAYER_FIXED_JUMP_TIME 5




# player_tower.asm

# Atributos do jogador. (Status) * 4 e o offset do campo em PlayerStats
# (Range, Damage, Cooldown) - Nao mudar a ordem
.eqv PlayerRange     0
.eqv PlayerDamage    1
.eqv PlayerCooldown  2




# render.asm

# Configurações de bitmap:
#	- Unit Width:		2
#	- Unit Height:		2
#	- Display Width:	1024
#	- Display Height:	512
#	- Base address:		0x100040000 (heap)

.eqv BITMAP_BASE	0x10040000	# Endereço base do bitmap
.eqv BITMAP_END		0x100C0000	# Endereço final do bitmap: BITMAP_BASE + [4 * (1024/2) * (512/2)]
.eqv MAP_BASE		0x10044220	# Endereço da unidade superior esquerda

.eqv Y_JUMP	2048	# Numero de enderecos para deslocar uma unidade para baixo (256 * 4)
.eqv Y_SHIFT	11	# log_2 (Y_JUMP)

.eqv BACKGROUND_COLOR	0x333344
.eqv BOX_COLOR		0x57576c

# Medidas da fonte de caracteres
.eqv CHAR_WIDTH		5
.eqv CHAR_HEIGHT	8

# Posicao do display de vida
.eqv LIFE_DISPLAY_X	405
.eqv LIFE_DISPLAY_Y	14

# Posicao do display de moedas
.eqv COINS_DISPLAY_X	405
.eqv COINS_DISPLAY_Y	30

# Posicao do display de horda
.eqv WAVE_DISPLAY_X	424
.eqv WAVE_DISPLAY_Y	44

# Posicao do display de turno
.eqv TURN_DISPLAY_X	424
.eqv TURN_DISPLAY_Y	60

# Posicao do display das informacoes da arma do jogador
.eqv PLAYER_STATS_DISPLAY_X	422
.eqv PLAYER_STATS_DISPLAY_Y	164

# Posicao do display da torre selecionada
.eqv TOWER_STATS_DISPLAY_X	56
.eqv TOWER_STATS_DISPLAY_Y	184

# Cores dos atributos na tela
.eqv RANGE_COLOR	0xFFF200
.eqv DAMAGE_COLOR	0xFF7152
.eqv COOLDOWN_COLOR	0x7DB0FF
.eqv COST_COLOR 0x6EE07A # cor de precos




# sounds.asm

# Notas musicais
.eqv key_C 60
.eqv key_Cs 61
.eqv key_D 62
.eqv key_Ds 63
.eqv key_E 64
.eqv key_F 65
.eqv key_Fs 66
.eqv key_G 67
.eqv key_Gs 68
.eqv key_A 69
.eqv key_As 70
.eqv key_B 71
.eqv key_C4 72






# tower.asm

# Sistema de torres
# Posicoes de torre sao guardadas em tiles (0..14)
# Tempos sao contados em frames do GameLoop

# Tipos de torre, identifica qual eh
.eqv TOWER_SIMPLE  0
.eqv TOWER_ICE     1
.eqv TOWER_RIFLE   2
.eqv TOWER_CANNON  3
.eqv TOWER_PLAYER  4

# Limites e estados
.eqv MAX_TOWERS      32
.eqv MAX_LEVEL       3
.eqv BUILD_FRAMES    120 # contador de frames pra construcao
.eqv TILE_TOWER      3 # indica a presenca de uma torre no mapa de tile
.eqv TILE_BUILDING_TOWER 2 # indica um tile no qual uma torre esta em processo de construcao

.eqv STATE_EMPTY     0
.eqv STATE_BUILDING  1
.eqv STATE_ACTIVE    2

# Struct Tower: 8 words = 32 bytes
# Guarda so o que e proprio de cada torre e muda com o tempo
# Alcance, dano, cadencia e efeito ficam em TowerStats, buscados por tipo e nivel
.eqv TOWER_SIZE      32
.eqv T_STATE          0
.eqv T_TILEX          4 # coordenada X
.eqv T_TILEY          8 # coordenada Y
.eqv T_TYPE          12
.eqv T_LEVEL         16
.eqv T_COOLDOWN      20 # cooldown do tiro
.eqv T_TIMER         24 # tempo pra construcao
.eqv T_SHOTTIME      24  # mesmo offset de T_TIMER: so vale com STATE_ACTIVE
.eqv T_TARGET        28 # ID inimigo que ta mirando agora, se 0 nao tem alvo

# Linha de TowerStats: 4 words = 16 bytes
# Informacoes fundamentais dos tipos e level de cada torre
.eqv STAT_SIZE       16
.eqv STAT_RANGE       0
.eqv STAT_DAMAGE      4
.eqv STAT_COOLDOWN    8
.eqv STAT_EFFECT     12

# Barra de progresso da construcao, em unidades do bitmap
.eqv BAR_WIDTH        12
.eqv BAR_HEIGHT        5
.eqv BAR_OFFSET_X      2
.eqv BAR_OFFSET_Y      6
.eqv BAR_ROW_SKIP   2000 # 512 unidades por linha * 4 bytes - BAR_WIDTH * 4 bytes
.eqv BAR_FILL_COLOR   0x40A107 # verde
.eqv BAR_EMPTY_COLOR  0x484848 # cinza escuro

# Para animacao de tiro:
.eqv TOWER_SHOT_TIME        6   # frames com o sprite de disparo (~0,1 s)
.eqv TOWER_SPRITE_SHOT_OFFSET   48  # 12 sprites * 4 bytes




# wave.asm

# Struct Wave Spawn
# - Um spawn de um inimigo, contendo o tempo para ser gerado e o seu tipo
# - Eh uma posicao do tipo de array "Wave*", responsavel pela organizacao de uma
# horda/wave.
.eqv WS_SIZE 		8	# Tamanho de uma Struct Wave Spawn/posicao de um array Wave*
.eqv WS_COUNTER		0	# Numero de ciclos ate gerar
.eqv WS_ENEMY_TYPE	4	# Tipo do inimigo

# Numero de hordas/waves em PhaseWaves
.eqv NUM_WAVES 5

# Conversoes de frames para segundos, considerando ~ 62 fps (16 ms para cada ciclo)
.eqv s1_2 31	# 1/2 s
.eqv s1 62	# 1/0.0016 = 62.5
.eqv s2 124
.eqv s5 312









