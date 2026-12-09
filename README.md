# Machine Force TD
  
  Jogo de *Tower Defense* em Assembly MIPS para o simulador MARS. Você defende o fim do trajeto contra hordas de zumbis, construindo e melhorando torres, e pode se transformar em uma torre.
  
  ## Como executar
  
  1. Baixe o [MARS 4.5](https://courses.missouristate.edu/kenvollmar/mars/) (precisa de Java), ou pelo arquivo `mars/MarsOtimizado.zip`.
  2. Abra `src/main.asm` no MARS. O arquivo inclui os outros.
  3. Em **Tools > Bitmap Display**, configure:
     - Unit Width: 2, Unit Height: 2
     - Display Width: 1024, Display Height: 512
     - Base address: `0x10040000` (heap)
     - Clique em **Connect to MIPS**.
  4. Em **Tools > Keyboard and Display MMIO Simulator**, clique em **Connect to MIPS**. As teclas devem ser digitadas na caixa de texto inferior desse simulador.
  5. Monte (**Assemble**) e execute (**Run**).
  
  ## Como jogar
  
  Defenda o fim do caminho. Cada zumbi que chega tira 1 de vida. Sobreviva às 5 hordas para vencer.
  
  | Tecla | Ação |
  |---|---|
  | `w` `a` `s` `d` | Mover o personagem |
  | `1` `2` `3` `4` | Construir torre simples, gelo, rifle ou canhão |
  | `e` | Evoluir a torre sob o personagem |
  | `t` | Alternar o modo torre (só durante a horda) |
  | `j` `k` `l` | Evoluir alcance, dano e recarga do personagem |
  | Enter | Iniciar a próxima horda |
  | `q` | Voltar ao menu |
  
  Mais detalhes em [docs/definicao_projeto.md](docs/definicao_projeto.md).
  
  ## Estrutura
  
  - `src/`: código-fonte em Assembly MIPS (`main.asm` é o ponto de entrada).
  - `sprites/`: imagens dos sprites e o conversor para Assembly.
  - `docs/`: definição do projeto e convenções.
  
  ## Sprites
  
  `sprites/conversor.py` converte um PNG em uma matriz de índices de cor (`.byte`) usando a paleta `sprites/palette.gpl`. Requer Python 3 e Pillow (`pip install pillow`).
  
  ## Contribuindo
  
  Veja [docs/convencoes.md](docs/convencoes.md) para o fluxo de branches e o padrão de commits.
  
  ## Autores
  
  - Leandro Luz da Silva (https://github.com/LeandroLuz88)
  - André Ferreira Santos (https://github.com/AndreFerreira20)
