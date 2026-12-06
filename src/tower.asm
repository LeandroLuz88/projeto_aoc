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


.data

# Uma linha por tipo e nivel, na ordem: simples 1-3, gelo 1-3, rifle 1-3, canhao 1-3
# Endereco da linha = TowerStats + (tipo * MAX_LEVEL + nivel - 1) * STAT_SIZE
# Alcance em unidades: R tiles equivale a R * 16 + 8
# VALORES PROVISORIOS: o balanceamento e so mexer nesta tabela.
#       alcance (tiles), dano, cadencia (frames), efeito
TowerStats:
    # simples
    .word 56,  10,  40, 0
    .word 56,  15,  32, 0
    .word 72,  22,  26, 0
    # gelo (efeito = duracao da lentidao em passos de 15 frames)
    .word 40,   3,  50, 4
    .word 40,   5,  40, 6
    .word 56,   8,  32, 8
    # rifle (cobre o mapa inteiro)
    .word 255, 25, 120, 0
    .word 255, 38,  96, 0
    .word 255, 50,  76, 0
    # canhao (efeito = raio da explosao, em tiles)
    .word 40,  15, 100, 1
    .word 40,  22,  80, 1
    .word 56,  30,  64, 1

# Valores para construcao e evolucao das torres (valores provisorios)
TowerUpgradeCosts:
    # simples
    .word 30, 20, 40
    # gelo
    .word 40, 15, 30
    # rifle
    .word 60, 25, 45
    # canhao
    .word 80, 30, 55

TowerSprites:
    .word TowerSimple, TowerSimple2, TowerSimple3
    .word TowerIce, TowerIce2, TowerIce3
    .word TowerRifle, TowerRifle2, TowerRifle3
    .word TowerCannon, TowerCannon2, TowerCannon3


# MAX_TOWERS * TOWER_SIZE = 32 * 32
Towers: .space 1024

# O sistema de hordas deve deixar 1 entre hordas e 0 durante uma horda.
BuildingEnabled: .word 0

# Ultima posicao do jogador para a qual as torres vizinhas foram redesenhadas
LastRedrawX: .word 112
LastRedrawY: .word 112



.text

# a0: tile X
# a1: tile Y
# v0: endereco do byte correspondente em Map
MapTileAddress:
    mul $t0, $a1, 15       # y * numero de colunas
    add $t0, $t0, $a0      # y * 15 + x
    la $t1, Map
    add $v0, $t1, $t0
    jr $ra

# Grava no mapa o tile certo da torre, por tipo e nivel
# tile = TILE_TOWER + tipo * MAX_LEVEL + nivel - 1
#   a0: endereco da torre 
SetTowerTile:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $s0, 4($sp)

    move $s0, $a0
    lw $a0, T_TILEX($s0)
    lw $a1, T_TILEY($s0)
    jal MapTileAddress # v0 = endereco do tile

    lw $t0, T_TYPE($s0)
    lw $t1, T_LEVEL($s0)
    mul $t0, $t0, MAX_LEVEL
    add $t0, $t0, $t1
    addi $t0, $t0, TILE_TOWER
    addi $t0, $t0, -1
    sb $t0, 0($v0)

    move $a0, $s0

    lw $ra, 0($sp)
    lw $s0, 4($sp)
    addi $sp, $sp, 8
    jr $ra


# v0: endereco de um slot vazio em Towers, 0 se todos estiverem ocupados
FindFreeTowerSlot:
    la $t0, Towers
    li $t1, 0
FindFreeTowerSlotLoop:
    beq $t1, MAX_TOWERS, FindFreeTowerSlotNone
    lw $t2, T_STATE($t0)
    beq $t2, STATE_EMPTY, FindFreeTowerSlotFound
    addi $t0, $t0, TOWER_SIZE
    addi $t1, $t1, 1
    j FindFreeTowerSlotLoop
FindFreeTowerSlotFound:
    move $v0, $t0
    jr $ra
FindFreeTowerSlotNone:
    move $v0, $zero
    jr $ra


# a0: tile X
# a1: tile Y
# v0: endereco da torre nesse tile, 0 se nao houver
FindTowerAt:
    la $t0, Towers
    li $t1, 0
FindTowerAtLoop:
    beq $t1, MAX_TOWERS, FindTowerAtNone
    lw $t2, T_STATE($t0)
    beq $t2, STATE_EMPTY, FindTowerAtNext
    lw $t3, T_TILEX($t0)
    bne $t3, $a0, FindTowerAtNext
    lw $t3, T_TILEY($t0)
    bne $t3, $a1, FindTowerAtNext
    move $v0, $t0
    jr $ra
FindTowerAtNext:
    addi $t0, $t0, TOWER_SIZE
    addi $t1, $t1, 1
    j FindTowerAtLoop
FindTowerAtNone:
    move $v0, $zero
    jr $ra


# Linha de TowerStats que vale para o tipo e o nivel atuais da torre
#   ou os status do jogador quando eh torre
# a0: endereco da torre
# v0: endereco da linha (STAT_RANGE, STAT_DAMAGE, STAT_COOLDOWN, STAT_EFFECT)
GetTowerStats:
    lw $t0, T_TYPE($a0)
    beq $t0, TOWER_PLAYER, GetTowerStatsPlayer
    mul $t0, $t0, MAX_LEVEL     # primeira linha do tipo
    lw $t1, T_LEVEL($a0)
    add $t0, $t0, $t1
    addi $t0, $t0, -1           # nivel comeca em 1
    mul $t0, $t0, STAT_SIZE
    la $t1, TowerStats
    add $v0, $t1, $t0
    jr $ra

GetTowerStatsPlayer:
    la $v0, PlayerStats
    jr $ra

# a0: tipo da torre 
# v0: 1 se iniciou a construcao, 0 se nao iniciou
TryBuildTower:
    addi $sp, $sp, -24
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)

    move $s0, $a0

    la $t0, BuildingEnabled
    lw $t0, 0($t0)
    beq $t0, $zero, TryBuildTowerFail

    # PlayerX/Y sao em unidades. Dividir por 16 converte em tile
    la $t0, PlayerX
    lw $t0, 0($t0)
    srl $s1, $t0, 4       # s1 = tile X do jogador
    la $t0, PlayerY
    lw $t0, 0($t0)
    srl $s2, $t0, 4       # s2 = tile Y do jogador

    # O tile deve ser grama: Map[tile] == 0
    move $a0, $s1
    move $a1, $s2
    jal MapTileAddress
    move $s4, $v0
    lbu $t0, 0($s4)
    bne $t0, $zero, TryBuildTowerFail

    jal FindFreeTowerSlot
    beq $v0, $zero, TryBuildTowerFail
    move $s3, $v0
    
    # Custo de construir == TowerUpgradeCosts[tipo * MAX_LEVEL]
    mul $t2, $s0, MAX_LEVEL     # $s0 == tipo da torre
    sll $t2, $t2, 2             # * 4 bytes
    la $t3, TowerUpgradeCosts
    add $t3, $t3, $t2
    lw $t3, 0($t3)              # custo

    # Sem moeda suficiente, nao compra
    la $t0, Coins
    lw $t1, 0($t0) # num de moedas
    blt $t1, $t3, TryBuildTowerFail
    sub $t1, $t1, $t3
    sw $t1, 0($t0)

    # O tile agora esta ocupado por uma torre em construcao
    li $t0, TILE_BUILDING_TOWER
    sb $t0, 0($s4)

    # Inicializa a torre em construcao
    li $t0, STATE_BUILDING
    sw $t0, T_STATE($s3)
    sw $s1, T_TILEX($s3)
    sw $s2, T_TILEY($s3)
    sw $s0, T_TYPE($s3)
    li $t0, 1
    sw $t0, T_LEVEL($s3)
    li $t0, BUILD_FRAMES
    sw $t0, T_TIMER($s3)
    sw $zero, T_COOLDOWN($s3)
    sw $zero, T_TARGET($s3)

    move $a0, $s3
    jal DrawTower
    jal UpdateSelectedTower
    jal UpdateCoinsDisplay      # atualiza saldo na tela

    li $v0, 1
    j TryBuildTowerEnd

TryBuildTowerFail:
    move $v0, $zero

TryBuildTowerEnd:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    lw $s4, 20($sp)
    addi $sp, $sp, 24
    jr $ra


# Desenha a barra de progresso da construcao no tile da torre
# Pinta a barra inteira a cada chamada (parte cheia + parte vazia),
# para nao precisa apagar o desenho anterior
# a0: endereco da torre em construcao
DrawBuildProgress:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # colunas cheias = (BUILD_FRAMES - T_TIMER) * BAR_WIDTH / BUILD_FRAMES
    lw $t0, T_TIMER($a0)
    li $t1, BUILD_FRAMES
    sub $t1, $t1, $t0
    mul $t1, $t1, BAR_WIDTH
    li $t0, BUILD_FRAMES
    div $t1, $t0
    mflo $t1 # t1 = colunas cheias 

    # canto superior esquerdo da barra, em unidades
    lw $t2, T_TILEX($a0)
    sll $t2, $t2, 4
    addi $t2, $t2, BAR_OFFSET_X
    lw $t3, T_TILEY($a0)
    sll $t3, $t3, 4
    addi $a1, $t3, BAR_OFFSET_Y
    move $a0, $t2
    jal GetUnitAddress # v0 = endereco da unidade, usa so a0, a1 e v0
    move $t4, $v0

    li $t5, 0 # linha

BuildBarRow:
    beq $t5, BAR_HEIGHT, BuildBarEnd
    li $t6, 0 # coluna

BuildBarCol:
    beq $t6, BAR_WIDTH, BuildBarNextRow
    li $t8, BAR_EMPTY_COLOR
    slt $t7, $t6, $t1 # 1 se esta coluna ja esta cheia
    beq $t7, $zero, BuildBarPaint
    li $t8, BAR_FILL_COLOR

BuildBarPaint:
    sw $t8, 0($t4)
    addi $t4, $t4, 4
    addi $t6, $t6, 1
    j BuildBarCol

BuildBarNextRow:
    addi $t4, $t4, BAR_ROW_SKIP
    addi $t5, $t5, 1
    j BuildBarRow

BuildBarEnd:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

# a0: endereco da torre
DrawTower:
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    lw $t0, T_TILEX($a0)
    sll $t0, $t0, 4       # tile X * 16 = unidade X
    lw $t1, T_TILEY($a0)
    sll $t1, $t1, 4       # tile Y * 16 = unidade Y

    lw $t2, T_STATE($a0)
    beq $t2, STATE_BUILDING, DrawTowerBuilding

    lw $t3, T_TYPE($a0)
    lw $t5, T_LEVEL($a0)
    mul $t3, $t3, MAX_LEVEL
    add $t3, $t3, $t5
    addi $t3, $t3, -1
    sll $t3, $t3, 2       # cada endereco ocupa 4 bytes
    la $t4, TowerSprites
    add $t4, $t4, $t3
    lw $a2, 0($t4)
    j DrawTowerPaint

DrawTowerBuilding:
    jal DrawBuildProgress     # a0 ainda e o endereco da torre
    j DrawTowerEnd

DrawTowerPaint:
    move $a0, $t0
    move $a1, $t1
    jal DrawSpriteOnBackground

DrawTowerEnd:
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra


# Termina a construcao: a torre passa a atacar
# quem precisar do atributo da torre busca em TowerStats com GetTowerStats.
# a0: endereco da torre em construcao
ActivateTower:
    addi $sp, $sp, -8
    sw $ra, 0($sp)
    sw $s0, 4($sp)

    move $s0, $a0

    sw $zero, T_COOLDOWN($s0) # pode atacar assim que ficar pronta
    li $t0, STATE_ACTIVE
    sw $t0, T_STATE($s0)
    
    move $a0, $s0
    jal SetTowerTile # considera a torre e o nivel dela

    move $a0, $s0
    jal DrawTower

    lw $ra, 0($sp)
    lw $s0, 4($sp)
    addi $sp, $sp, 8
    jr $ra


# Atualiza todas as torres
# Chamar uma vez por frame no GameLoop.
UpdateTowers:
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    la $s0, Towers
    li $s1, 0

UpdateTowersLoop:
    beq $s1, MAX_TOWERS, UpdateTowersEnd
    lw $t0, T_STATE($s0)
    beq $t0, STATE_BUILDING, UpdateTowerBuilding
    bne $t0, STATE_ACTIVE, UpdateTowerNext
    move $a0, $s0
    jal TowerCombatUpdate
    j UpdateTowerNext

UpdateTowerBuilding:
    lw $t1, T_TIMER($s0)
    addi $t1, $t1, -1
    sw $t1, T_TIMER($s0)
    blez $t1, UpdateTowerBuilt
    move $a0, $s0
    jal DrawTower # atualiza a barra de progresso
    j UpdateTowerNext
    
UpdateTowerBuilt:
    move $a0, $s0
    jal ActivateTower

UpdateTowerNext:
    addi $s0, $s0, TOWER_SIZE
    addi $s1, $s1, 1
    j UpdateTowersLoop

UpdateTowersEnd:
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    addi $sp, $sp, 12
    jr $ra

# Funcao para upar a torre. Se nao tem dinheiro nao upa
#   $a0: endereco da torre
UpgradeTower:
    beqz $a0, InputDone # sem torre sob o jogador
    lw $t5, T_STATE($a0) # so evolui torre pronta
    bne $t5, STATE_ACTIVE, InputDone
    lw $t5, T_LEVEL($a0) # nao passa do nivel maximo
    bge $t5, MAX_LEVEL, InputDone

    lw $s0, T_TYPE($a0)
    mul $t0, $s0, MAX_LEVEL # inicio da linha do tipo (3 words por tipo)
    lw $t1, T_LEVEL($a0)
    add $t0, $t0, $t1 # indice certo do array de custos

    la $s2, Coins
    lw $t2, 0($s2)
    sll $t0, $t0, 2 # indice * 4 bytes
    la $t3, TowerUpgradeCosts
    add $t3, $t3, $t0 # base + deslocamento
    lw $t3, 0($t3)
    slt $t4, $t2, $t3 # verifica se tem dinheiro suficiente
    bnez $t4, InputDone # se nao tem dinheiro, o input nao funciona

    sub $t2, $t2, $t3
    sw $t2, 0($s2)

    addi $t5, $t5, 1 # sobe o nivel da torre
    sw $t5, T_LEVEL($a0)
    addi $sp, $sp, -4
    sw $a0, 0($sp) # a0 e o endereco da torre. DrawTower sobrescreve a0
    jal SetTowerTile # tile do mapa passa a ser o do novo nivel
    lw $a0, 0($sp)
    jal DrawTower # sprite novo na torre
    addi $sp, $sp, 4

    jal DrawPlayerNow # jogador volta por cima da torre
    jal UpdateCoinsDisplay # atualiza saldo na tela
    jal UpdateTowerStatsDisplay # atualiza painel da torre
    j InputDone