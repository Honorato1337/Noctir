# Guia Prático: Editar Mapas, Grade Dupla (Dual-Grid) e Arte no Aseprite + Godot 4.7

Este guia mostra passo a passo como **mudar o formato dos mapas**, **pintar tiles, cogumelos, lanternas luminosas e ruínas steampunk** direto no editor do Godot 4.7, e como desenhar sprites **32×32 / 48×48** no **Aseprite** no mesmo estilo alienígena/steampunk azul.

---

## 1. Como mudar o formato de um mapa no Godot

Existem **dois tipos de mapa** no projeto — ambos muito fáceis de editar:

### A) Arenas da Campanha (13 arenas + Plutão em `scenes/world/*.tscn`)
1. No Godot, abra qualquer cena em `scenes/world/` (ex.: `arena.tscn`, `mars_hangars.tscn`, `jupiter_docks.tscn`).
2. Na árvore de nós (painel esquerdo), você verá:
   - **`Floor`** (`ColorRect`): define o retângulo jogável externo da arena. Se quiser uma arena mais larga, comprida ou estreita, basta arrastar as alças azuis de `Floor` no viewport 2D!
   - **`Obstacles`** (`Node2D`): contém pilares/rochas (`ColorRect` com `pixel_cover.gd`). Duplique (`Ctrl+D`), mova, redimensione ou apague pilares — a colisão e a rota dos inimigos (`AStarGrid2D`) se atualizam sozinhas quando o jogo roda!
   - **`PlayerSpawn`**, **`Portal`**, **`BossSpawn`** e **`SpawnGates`**: arraste para escolher onde o jogador nasce, onde pousa o foguete de extração e de onde vêm os inimigos.

### B) Marte Experimental ("Estrada das Bifurcações")
O mapa contínuo de Marte Experimental é gerado a partir de curvas suaves em `scripts/expedition/canyon_routes.gd` + `scenes/world/mars_experimental.tscn`:
1. Para mudar o traçado da estrada ou das bifurcações de dungeon, abra `scripts/expedition/canyon_routes.gd`:
   - `PATHS[0]` é a avenida principal (lista de pontos Bezier Sul → Norte).
   - `PATHS[1..3]` são os 3 ramais laterais das dungeons.
   - `widths = [520.0, 240.0, 240.0, 240.0]` controla a metade da largura de cada corredor (`520` = `1040 px` livres).
   - `ROOMS` define os retângulos das clareiras de pouso, boss e entradas das dungeons.
2. Como a cena `mars_experimental.tscn` usa `@tool`, ao salvar `canyon_routes.gd` você enxerga o formato novo diretamente no editor do Godot e pode pintar decorações em cima com `TilesDecoracao`!

---

## 2. Como usar a Grade Dupla (Dual-Grid) no Godot 4.7

Com **Grade Dupla**, em vez de escolher manualmente dezenas de cantos e bordas, você só precisa de **16 tiles (4×4)** e pinta **apenas um marcador lógico ("Piso")**: o script `scripts/world/dual_grid_layer.gd` calcula os cantos arredondados e frisos de latão automaticamente!

### Passo a passo no Editor do Godot:
1. Abra qualquer cena de `scenes/world/*.tscn`.
2. Selecione o nó **`MapaLogico`** na árvore da cena.
3. No painel inferior **`TileMap`**, escolha o **único quadrado ciano** (tile `(0, 0)`) e pinte a silhueta do chão no viewport 2D.
4. Em até `0,25s`, o nó irmão **`TilesDualGrid`** (deslocado automaticamente em `(-16, -16)`) preenche todas as bordas, cantos internos/externos e frisos metálicos sozinho!
5. Ao rodar o jogo (`F5` / `F6`), `MapaLogico` fica invisível automaticamente, deixando só a arte final de `TilesDualGrid`.

---

## 3. Como pintar cogumelos, ruínas e lanternas que acendem luz

Cada cena de arena já traz dois nós prontos acima do chão:

1. **`TilesDecoracao` (`TileMapLayer`)**:
   - Selecione `TilesDecoracao` na árvore e abra a aba inferior **`TileMap`**.
   - Troque a fonte no menu superior do TileMap:
     - **Source 0 (`*_dualgrid_32x32.png`):** os 16 tiles de Grade Dupla.
     - **Source 1 (`decor_props_32x32.png`):** **20 props 32×32 de civilização antiga / steampunk / flora alienígena**:
       - *Linha 0:* Cogumelo azul bioluminescente, cogumelo cobre/ciano, trio de cogumelos, cogumelo gigante de esporos, cogumelo cristalino Nexo.
       - *Linha 1:* Engrenagens antigas enterradas, tubo de cobre com vapor azul, obelisco com glifo, pilar caído, **poste lanterna steampunk**.
       - *Linha 2:* Musgo brilhante, flor azul-dourada, cristal bruto, **cristal de energia brilhante**, laje antiga rachada.
       - *Linha 3:* Caixa rebitada steampunk, **baliza luminosa**, cabo partido com faísca, grade com névoa azul, **lanterna de solo acesa**.
   - **Iluminação automática:** sempre que você pinta uma lanterna `(4,1)` ou `(4,3)`, baliza `(1,3)`, cristal brilhante `(3,2)`, obelisco `(2,1)` ou cogumelo bioluminescente `(0,0)/(2,0)/(3,0)/(4,0)` em `TilesDecoracao`, o sistema `scripts/world/arena_lighting.gd` cria um halo de luz suave ao redor dele quando a fase inicia!
2. **`PropsManuais` (`Node2D`)**:
   - Arraste qualquer `Sprite2D` ou cena `.tscn` sua diretamente para dentro de `PropsManuais` se quiser colocar objetos livres fora da grade de 32×32 (lembre de manter `Filter = Nearest` no Inspector).

---

## 4. Gabarito para desenhar seus próprios tiles Dual-Grid (128×128 no Aseprite)

Para substituir qualquer um dos arquivos em `assets/environment/dual_grid/*_dualgrid_32x32.png` no **Aseprite**:

1. Crie um arquivo **`128 × 128 px`** com grade configurada em **`32 × 32 px`** (`View → Grid → Grid Settings`).
2. Cada célula `(col, row)` corresponde ao bitmask `mask = TL*1 + TR*2 + BL*4 + BR*8` (`mask` de `0` a `15`, em `col = mask % 4`, `row = mask / 4`):

| `col 0` | `col 1` | `col 2` | `col 3` |
| :--- | :--- | :--- | :--- |
| **0** *(vazio)* | **1** *(canto Sup-Esq)* | **2** *(canto Sup-Dir)* | **3** *(borda Topo)* |
| **4** *(canto Inf-Esq)* | **5** *(borda Esquerda)* | **6** *(diagonal ↗↙)* | **7** *(falta Inf-Dir)* |
| **8** *(canto Inf-Dir)* | **9** *(diagonal ↖↘)* | **10** *(borda Direita)* | **11** *(falta Inf-Esq)* |
| **12** *(borda Baixo)* | **13** *(falta Sup-Dir)* | **14** *(falta Sup-Esq)* | **15** *(piso 100% cheio)* |

---

## 5. Dicas de Aseprite no estilo Alienígena / Steampunk Azul

- **Paleta recomendada (Hue-Shifting):**
  - *Contornos e sombras fundas (índigo):* `#0c112b`, `#172554`
  - *Aço steampunk azul:* `#223a76`, `#2a4d8f`, `#4a7fc1`, `#9fd0f5`
  - *Energia alienígena / bioluminescência:* `#1a758f`, `#44cee3`, `#7ef2ff`, `#e6ffff`
  - *Latão / cobre antigo (contraste quente):* `#663a26`, `#8c5a32`, `#d49a54`, `#ffe28a`
- **Personagens (`48×48` ou `32×32`):**
  - O novo traje **`Horizonte Azul 48px`** já está pronto em `assets/actors/steampunk_astronaut/` (`idle_0..3.png` + `walk_0..7.png`, selecionável em **Oficina → Aparência** ou editável direto no Aseprite).
  - Use *squash & stretch* sutil (1–2 px no frame de impulso), balanço de mochila/cabos com 1 frame de atraso (*follow-through*) e 8 frames no ciclo de corrida (`12 FPS`).
- **Exportação:** salve sempre em PNG RGBA sem redimensionamento suave; no Godot, o projeto já usa `default_texture_filter = 0` (`Nearest`) para manter todos os pixels cravados.
