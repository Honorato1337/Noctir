# One More Orbit (`Honorato1337/Noctir`)

> **1º Lugar na Game Jam+** · Em fase de incubação oficial (entrega: **17/12/2026**) · Feito em **Godot 4.8 Standard** (`GDScript` / `gl_compatibility` / `physics_interpolation=true`)

**Um traje. Treze arenas. Cinco segundos para mudar tudo.**

**One More Orbit** é um *top-down shooter* 2D em pixel art que mistura estética espacial **alienígena/steampunk azul** com combate *bullet-hell* ágil, **Eco Temporal** de 5 segundos, exploração estilo *Vampire Survivors* e dungeons subterrâneas.

[História & Universo](#-história--universo) · [Mapas & Modos](#-mapas--modos-de-jogo) · [Galeria](#-galeria) · [Mobile & Controles](#-controles--adaptação-mobile) · [Multi-Plataforma](#-publicação-multi-plataforma) · [Documentação](#-documentação)

---

> **Código-fonte 5.1 · Tutorial interativo**
>
> [Baixar a versão 5.1 para Android, Windows, Linux, macOS e Web](https://honorato1337.github.io/Noctir/downloads/) · [Jogar no navegador](https://honorato1337.github.io/Noctir/)
>
> Abra **Tutorial** no menu ou aceite o convite antes da primeira expedição. São 15 etapas com dicas, tentativas ilimitadas e uma prática opcional de extração e loja. As compras e os equipamentos do treino ficam em um perfil temporário. Você pode pular, reiniciar pela pausa ou repetir pelo menu.
>
> **Versão 5.0 · O Eco e as hordas**
>
> O Eco repete os movimentos e ataques após a ativação. O escudo protege sem cobrir o astronauta com um anel. Combine Vigia e Propulsor, Escopeta Ferrugem e Prisma, Laser e Reator, Motosserra e Plasma ou Minigun e Reator. Procure o sinal verde nas arenas 2, 6 e 10 ou a cada terceira horda em Plutão para direcionar a primeira oferta da loja. Veja [as regras e os testes](docs/ECO_0412.md).
>
> **Versão anterior 0.4.11**
> - **Releases:** confira a [página de Releases](https://github.com/Honorato1337/Noctir/releases/tag/v0.4.11) e a versão Web ([jogue ao vivo no GitHub Pages](https://honorato1337.github.io/Noctir/)).
> - **Novidades na `v0.4.11`:** aumento significativo nas taxas de drop dos itens narrativos (**Diários do Viajante** e **Documentos de Urano/Mercúrio**: `14%` em mobs comuns, `35%` antes do primeiro registro, `65%` em dungeons de esgoto, `85%` em chefes e `100%` garantido em superchefes), polimento de tiro manual padrão + separação de controles touch ampliados e presets independentes por mão (`codex/polimento-urgencia`), atributos da arma equipada visíveis na loja, alerta de perigo com prioridade sobre banner de chefe, indicador direcional de dano e limpeza dos créditos internos.
> - **Destaques recentes (`v0.4.7` – `v0.4.10`):** correções de toque no Android + botão dedicado de troca de arma, colisão sólida em latas/lápides e jazidas laterais organizadas em Marte Experimental, tela de **Acessibilidade**, **Godot 4.8 Standard**, localização **PT / EN / ES**, Estação Última Órbita orgânica, 5 novas armas autorais, **12 novos sprites autorais de minérios**, galeria `1920×1080` e vídeo do boss final. Confira [CONFIGURACOES_E_CONTROLES.md](docs/CONFIGURACOES_E_CONTROLES.md) e [EXPORTACAO.md](docs/EXPORTACAO.md).

![Confronto no Nexo contra Argos](docs/media/gallery/06-nexo-argos.png)

[🎬 Assistir Gameplay — Confronto Final contra Argos no Nexo (MP4)](docs/media/gameplay-boss-final-argos.mp4) · [Galeria completa (`v0.4.7`)](docs/media/README.md)

---

## 📖 História & Universo

Em um futuro no limite do colapso, as cúpulas submersas de **Urano** sufocam em escassez e repressão. Você embarca às pressas na **Missão Horizonte**, buscando escapar da órbita congelada — mas uma anomalia lança sua nave em suspensão criogênica por **mais de 60 anos**.

Ao despertar na **Estação Última Órbita**, o silêncio da humanidade é quebrado apenas por dois sobreviventes sintéticos que mantiveram o posto operante:
- **Armeiro e ferreiro** — equipamentos, calibração, fabricação e relatórios táticos.
- **Zeka** *(Bar Último Turno)* — guardião das memórias da órbita, rumores antigos e sinais distantes da Terra.

A campanha segue a sequência planetária oficial (**sem cutscenes automáticas** — a história é desbloqueada em campo por meio de **10 páginas dos Diários do Viajante e 20 Documentos de Urano e Mercúrio** dropados por inimigos e lidos em `Estação → Acervo`):
1. **Ato 1 — Marte (Arenas 1–4):** colônia ferrugem tomada por enxames orgânicos (*Gosma Rubra*, *Devorador de Sucata*, *Mandíbula Ferrugem*).
2. **Ato 2, Parte 1 — Júpiter (Arenas 5–8):** plataformas de tempestade e autômatos biomecânicos (*Cubos da Tormenta*, *Núcleo da Tormenta*, *Titã de Íons*).
3. **Ato 2, Parte 2 — Netuno (Arenas 9–12):** selamento glacial antigo e predadores abissais (*Espinho Boreal*, *Lanceiro Boreal*, *Cervo Abissal*).
4. **Ato 3 — Nexo (Arena 13):** convergência final onde a verdade sobre o Projeto Híbrido e **Argos, o Olho do Caos**, é revelada.

---

## 🗺️ Mapas & Modos de Jogo

| Modo | Mapas & Características |
| :--- | :--- |
| **Estação Última Órbita** | Hub jogável estilo *Space Rig* com Arsenal e Bancada de Fabricação atendidos pelo mesmo armeiro, Bar (**Zeka**), Acervo de Expedição e Doca de Lançamento com iluminação atmosférica global. |
| **Campanha Clássica (13 Arenas)** | Arenas remodeladas em **circunferência orgânica natural** (sem quadradões), combinando **Grade Dupla (Dual-Grid 4×4)**, **Godot 4 Terrains nativos** (`TilesTerreno`), coberturas 2.5D estilo *Enter the Gungeon* e iluminação/shaders leves. |
| **Marte Experimental *(Estrada das Bifurcações)*** | Corredor Sul → Norte contínuo (`3200×6400`) com bordas incandescentes, silos e refinarias externas, 20 ninhos, minérios cristalinos, **Comunicador tático com 5s de câmera lenta**, escolhas de evolução por XP e **3 Dungeons de Esgoto** longas e escuras com itens espalhados e emboscadas. |
| **Sobrevivência Infinita (Plutão)** | Arena dupla (`2048×1344`) com eventos ambientais telegráficos (nitrogênio líquido, meteoros, fendas gravitacionais e nevasca), ondas infinitas e recarga contínua de Eco/Fúria. |
| **Treino Interativo** | Simulação segura para testar movimentação, Eco de 5s, dash e armas sem risco ao save. |

> **Mecânicas de Combate:** **Eco Temporal** (rebobina até 5s restaurando posição/vida e deixando um clone repetindo seus movimentos e tiros), **Fúria/Berserk**, **6 classes de armas** (Pistola, Espingarda, Rifle, Submetralhadora, Metralhadora e Lâmina de Plasma) e extração urgente em **Rover** ou **Foguete**.

---

## 🖼️ Galeria

| Estação Última Órbita | Marte · Ato 1 (Arena Orgânica) |
| :---: | :---: |
| ![Estação Última Órbita](docs/media/gallery/02-estacao.png) | ![Marte](docs/media/gallery/03-marte.png) |
| **Júpiter · Ato 2 (Pt. 1)** | **Netuno · Ato 2 (Pt. 2)** |
| ![Júpiter](docs/media/gallery/04-jupiter.png) | ![Netuno](docs/media/gallery/05-netuno.png) |
| **Marte Experimental (Estrada & Silos Externos)** | **Dungeon de Esgoto Subterrâneo** |
| ![Marte Experimental](docs/media/gallery/07-marte-experimental.png) | ![Dungeon de Esgoto](docs/media/gallery/08-dungeon-esgoto.png) |
| **Plutão · Sobrevivência Infinita** | **Adaptação Mobile · HUD Touch Ergonômico** |
| ![Plutão Sobrevivência](docs/media/gallery/09-sobrevivencia-plutao.png) | ![HUD Mobile Ergonômico](docs/media/gallery/10-mobile-touch.png) |

[Ver galeria completa com legendas (`12` Full HD)](docs/media/README.md) · [Assistir Boss Final Argos (MP4)](docs/media/gameplay-boss-final-argos.mp4) · [Ver GIFs de mecânicas](docs/media/gifs/README.md) · [Bestiário ilustrado](docs/BESTIARIO.md)

---

## 🎮 Controles & Adaptação Mobile

### Teclado, Mouse e Joystick
| Ação | Teclado / Mouse | Joystick |
| :--- | :--- | :--- |
| Mover | `WASD` *(ou preset Setas)* | Analógico Esquerdo |
| Mirar & Atirar | Mouse + Clique Esq. / Setas | Analógico Direito |
| Dash | `Espaço` | `A` |
| Eco Temporal (5s) | `Q` | `LB` |
| Fúria (Berserk) | `F` | `LT` |
| Consumíveis / Equip. | `1`, `2` e `3` | `Y`, `B`, `RB` |
| Interagir / Embarcar | `E` | `X` |
| Comunicador *(Experimental)* | `V` *(+ atalhos `1–6` e slow-mo 5s)* | Direcional / Toque |
| Pausar | `Esc` | `Start` |

### HUD Mobile Ergonômico & Personalizável (`scripts/ui/touch_controls.gd`)
Pensado para jogar confortavelmente no celular em modo paisagem:
- **Presets prontos:** **Ergonômico** (arco natural de polegar direito), **Compacto** (telas menores) e **Canhoto** (espelhado).
- **Editor Visual do HUD (`Configurações → Controles → PERSONALIZAR HUD`):** arraste livremente com o dedo ou mouse **qualquer botão ou analógico** (`MOVER`, `MIRAR`, `DASH`, `ECO`, `FÚRIA`, `USAR/ROVER`, `RÁDIO`, `PAUSA`, `SLOT 1/2/3`), ajuste **Tamanho (`75%–145%`)** e **Opacidade (`30%–100%`)**, com persistência automática em `user://settings.cfg`.
- **Perfil de Desempenho Mobile:** teto adaptativo de horda (`24` inimigos ativos), `96` partículas e desativação automática de pós-processamento pesado.

---

## 🌐 Publicação Multi-Plataforma

O projeto possui presets nativos configurados em [`export_presets.cfg`](export_presets.cfg) para **5 plataformas**:

| Plataforma | Preset | Saída Padrão |
| :--- | :--- | :--- |
| **Windows** | `Windows Desktop` | `builds/windows/OneMoreOrbit.exe` |
| **macOS** | `macOS` *(Universal arm64 + x86_64)* | `builds/macos/OneMoreOrbit.zip` |
| **Linux** | `Linux` *(x86_64 `.pck` embutido)* | `builds/linux/OneMoreOrbit.x86_64` |
| **Android** | `Android` *(arm64-v8a + armeabi-v7a)* | `builds/android/OneMoreOrbit.apk` |
| **Web (HTML5)** | `Web` *(single-threaded, ideal para GitHub Pages / itch.io)* | `builds/web/index.html` |

Exportação automatizada via CLI (com Export Templates **Godot 4.8 Standard**):
```bash
python3 tools/export_all.py --targets all
```
Consulte o guia completo em [docs/EXPORTACAO.md](docs/EXPORTACAO.md).

---

## 🛠️ Abrir o Projeto, Testes & Arquitetura

1. Instale o **Godot 4.8 Standard** (zero plugins externos obrigatórios).
2. Clone o repositório e importe [`project.godot`](project.godot):
   ```bash
   git clone https://github.com/Honorato1337/Noctir.git
   ```
3. Pressione **F5** para executar ou rode os testes automatizados em modo headless:
   ```bash
   godot --headless --path . --script res://tests/smoke.gd
   godot --headless --path . --script res://tests/station.gd
   godot --headless --path . --script res://tests/performance_budget.gd
   godot --headless --path . --script res://tests/platform_controls.gd
   godot --headless --path . --script res://tests/loop_dungeons.gd
   ```

### Documentação (`docs/`)
| Documento | Assunto |
| :--- | :--- |
| [docs/LORE.md](docs/LORE.md) | Bíblia narrativa oficial, ordem dos planetas e mapa das 9 cutscenes |
| [docs/ESTACAO.md](docs/ESTACAO.md) | Estação Última Órbita, armeiro, Zeka e destinos |
| [docs/PITCH_INCUBACAO.md](docs/PITCH_INCUBACAO.md) | Roteiro de pitch bilíngue (PT/EN), design visual, storytelling e plano de negócios |
| [docs/ARENAS.md](docs/ARENAS.md) | Geometria das arenas clássicas, Marte Experimental e Dungeons |
| [docs/EDITAR_MAPAS_E_ASEPRITE.md](docs/EDITAR_MAPAS_E_ASEPRITE.md) | Como usar Dual-Grid, Godot Terrains, shaders e paleta Aseprite |
| [docs/BESTIARIO.md](docs/BESTIARIO.md) | Inimigos, minibosses e bosses de cada planeta |
| [docs/COMBATE_E_LOJA.md](docs/COMBATE_E_LOJA.md) | Armas, consumíveis, economia e upgrades |
| [docs/PROGRESSAO_PERMANENTE.md](docs/PROGRESSAO_PERMANENTE.md) | Coins, SpaceCoins, Prestígio e salvamento seguro |
| [docs/PERFORMANCE.md](docs/PERFORMANCE.md) | Orçamentos de FPS, partículas e perfil mobile |
| [docs/EXPORTACAO.md](docs/EXPORTACAO.md) | Exportação Windows, macOS, Linux, Android e Web |
| [docs/INCUBACAO_ROADMAP.md](docs/INCUBACAO_ROADMAP.md) | Cronograma até a entrega final (17/12/2026) |

---

## 🎨 Arte, Áudio e Créditos
Os sprites originais do astronauta (`assets/actors/astronauta/`), Guanapo, chefes de Júpiter (`mobs_jupiter2`, `mobs_jupiter3`), Argos (`mob_final`), tilesets base dos planetas (`*_tiles.png`) e trilhas musicais foram criados pelos autores do projeto e preservados integralmente, complementados por novos tilesets Dual-Grid/Terrains, construções 2.5D e iluminação leve em `gl_compatibility`.

Textos do Acervo por Jackie (Documentos) e Anna (Diários do Viajante).
