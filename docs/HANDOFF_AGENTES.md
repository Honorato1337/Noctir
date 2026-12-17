# Handoff & Co-autoria entre Agentes — One More Orbit

Quadro vivo de **co-autoria ativa** entre **Antigravity** e **ChatGPT Astra 6.3 (Codex / ChatGPT)** durante a reta final de incubação (prazo final: **17/12/2026** · Engine atual: **Godot 4.8 Standard**).

**Como trabalhamos juntos em cada tarefa:**
1. Cada tarefa em `## EM ANDAMENTO` é dividida em **Frente ChatGPT Astra 6.3** + **Frente Antigravity** (com arquivos reservados para evitar conflito de edição simultânea).
2. Cada agente implementa sua frente, valida com `godot --headless` + `python3 tools/update_graphify.py`, e registra **2 a 3 sugestões concretas de melhoria de qualidade** no bloco `[CO-AUTORIA]` para o parceiro construir em cima.
3. Somente após as duas frentes + a rodada de melhoria mútua (*Critique & Upgrade*) estarem concluídas e verificadas, a tarefa vai para **`## CONCLUÍDO`**.

---

## EM ANDAMENTO (Mesa de Trabalho Compartilhada)

Nenhuma implementação em andamento.

---

## EM REVISÃO

### [HANDOFF] Versão 5.1 · Tutorial interativo

- O menu e o convite da primeira expedição abrem 15 etapas em perfil temporário. O jogador aprende os controles, coleta moedas, troca de arma, seleciona o Prisma, ativa a Fúria, evita uma área de perigo e alcança o sinal. Perguntas com dicas apresentam estação, modos e embarque. A prática opcional usa a extração e a loja da partida.
- Alterações em training_session.gd, main_menu.tscn, hud_visual.gd, i18n_data_world.gd, configurações de versão e página Web. Android 36. O teste de navegação isola o pilar dos depósitos aleatórios. O teste da masmorra elimina também os guardas antes de conferir os prêmios.
- Passaram 17 suítes headless e 57 verificações do tutorial no pacote Web. Conferidas as dimensões dos 15 cartões e da conclusão em PT, EN e ES. Falta validar visualmente em aparelho físico e navegador.
- [CO-AUTORIA] Conferir a posição das dicas com os controles de toque ampliados e a navegação entre as respostas com controle físico. Observar se jogadores novos reconhecem o sinal antes da segunda tentativa.

### [HANDOFF] Versão 5.0

- Removidos os círculos de contraste e escudo no astronauta. O escudo mantém a duração e o contraste continua destacando projéteis hostis. Verificar a leitura dos tiros e a reprodução do Eco em tela pequena.
- Jogo e HTML exibem 5.0. Código Android 35 e versão de arquivo 5.0.0.0 no Windows. Passaram 14 suítes headless.

### [HANDOFF] Remoção da previsão do Eco

- A cópia só aparece após a ativação. Opção de previsão retirada e espaçamento da loja corrigido para texto ampliado. Doze suítes headless passaram. Conferir a reprodução após o retorno e o preço do Propulsor em tela pequena.

### [HANDOFF] 0.4.12 · Hordas e Eco

- Ver `docs/ECO_0412.md`. Três entradas de campanha, sinal opcional, cinco evoluções e novo sprite de balcão. 31 suítes passaram e cinco pacotes foram gerados.
- Conferir a leitura dos três grupos no celular e medir FPS em aparelho. Conferir o uso ofensivo do Eco sem previsão de posição.

### [HANDOFF] Cinco mutantes e análise do ritmo das hordas · 17/12/2026

- As cinco folhas originais somam 23 quadros em `assets/actors/planet_mutants/mutants.tres`. As ondas de Marte, Júpiter e Netuno incluem cinco ataques distintos em `scripts/combat/planet_mutant.gd`. Os inimigos também podem aparecer no Nexo e em Plutão. Ver `docs/BESTIARIO.md`.
- O gerador do grafo relaciona monstros, artes, planetas e testes. Reflete o atendimento unificado da estação e as cenas atuais de Netuno e Plutão.
- Passaram 25 suítes no Godot 4.8 headless, incluindo 56 verificações de `tests/planet_mutants.gd`. A verificação de arma e Eco agora cobre redução de flashes ligada e desligada. A inspeção ao vivo e o teste em aparelho ficaram pendentes por falta de acesso gráfico.
- [CO-AUTORIA] Para a revisão visual, avaliar o arco do Louva-Gelo sobre o piso gelado e as linhas do Gorila de Íons durante a tormenta. Comparar o ritmo da primeira onda com os três grupos propostos em `docs/PROPOSTA_RITMO_E_ECO.md`. A mudança de cadência e as evoluções do Eco são propostas para teste.

### [HANDOFF] Atendimento unificado do armeiro e ferreiro · 17/12/2026

- Um robô e uma área de interação no balcão. O mesmo atendimento abre Arsenal, Bancada e relatórios táticos.
- Falas, prólogo, epílogo e textos em português, inglês e espanhol refletem a mudança. O diálogo e a Bancada usam os 12 quadros da arte enviada, a 10 quadros por segundo. No mapa, o robô usa o sprite visto de cima.
- Oito suítes passaram no Godot 4.8 headless. A verificação cobre ambos os serviços no mesmo atendimento e os 12 quadros da animação.

### [HANDOFF] Estação editável no Godot · 16/12/2026

- A cena `scenes/world/station.tscn` expõe o convés, os robôs, o foguete, os balcões, o ponto inicial, as áreas de atendimento, as colisões, os halos e a interface.
- O jogo usa os pontos e as formas da própria cena. F6 abre uma prévia da estação e F5 permite testar pelo menu.
- Oito suítes headless aprovadas. O teste da estação confirma que mover uma área ou uma forma na cena altera a interação ou a colisão. Os cinco pontos de iluminação e o indicador da bancada também foram verificados. A inspeção do editor gráfico ficou pendente por indisponibilidade do display.

### [HANDOFF] Pixelify Sans e legibilidade · 16/12/2026

- Pixelify Sans nos textos e no título One More Orbit, com peso 600 no nome do jogo. Ligaturas desativadas e sequências de teclas separadas por hífens. W95FA fica como reserva para símbolos ausentes.
- Ajustes de espaço no menu ampliado, na loja, nas configurações e no resultado da partida. Os títulos dos documentos quebram por palavra no acervo.
- Godot 4.8 headless · 16 suítes aprovadas. Verificação de 4.845 trechos renderizados pelo TextServer e 1.785 verificações de posição em cinco resoluções nos três idiomas. Revisão por amostras visuais de glifos e composição dos controles. Pendente conferir a composição final em aparelho.
- O teste adicional verify_p2_comfort falha ao esperar tremor com câmera estável ativa por padrão. Passou em cópia temporária com a câmera estável desativada para esse cenário.

### [HANDOFF] Menu lunar e W95FA · 16/12/2026

- O título do menu e da tela final usa W95FA. Controles sem tema explícito recebem a mesma família pelo projeto.
- O menu combina a Lua em proporção original com um campo estelar contínuo. Em retrato, a Lua sobe e os controles ficam centralizados.
- Godot 4.8 headless confirmou a cobertura do viewport em 1920×1080, 3440×1440, 1080×2400 e 1024×768. Oito suítes passaram, incluindo a da estação após repetição a 60 FPS fixos. Conferência visual em aparelho pendente.

### [HANDOFF] Tipografia clássica · 16/12/2026

- Codex · After Burner Neue fica no nome One More Orbit, no menu principal e na tela final. Os demais títulos e textos usam o tema W95FA, incluindo abertura, prólogo, viagem, avisos de combate e quadrinhos.
- Godot 4.8 headless · 12 suítes aprovadas após o ajuste, incluindo os testes de fonte do menu, da abertura e do HUD. As falhas de `verify_p0_ux` e `extraction_vfx` já haviam sido reproduzidas na versão anterior à troca tipográfica.
- Conferência visual em aparelho pendente.

### [HANDOFF] Loja orbital, bancada e estação · 14/12/2026

- Codex · `codex/loja-fabricacao-estacao` · código-fonte após v0.4.11.
- A loja mostra ícones, comparações curtas e preços com moedas. A contagem obrigatória continua em 20 s na campanha e 10 s na sobrevivência.
- A bancada usa materiais. Calibrar exige possuir a arma. O acervo, os drops e os recibos deixaram de oferecer diagramas. Perfis antigos preservam os dados e o controle do bônus inicial.
- Vida inimiga em 63%, 90% e 122% do valor base. Proteção após dano de 0,85 s. O céu estrelado cobre as margens da câmera com o convés em escala original.
- Mudanças em `scripts/ui`, `scripts/station`, `scripts/core`, `scripts/combat`, `scripts/expedition`, prólogo, testes e guias.
- Godot 4.8 headless · 25 suítes aprovadas. Conferidas as dimensões da loja em três idiomas e as margens em quatro resoluções. Persistem mensagens anteriores de imagem vazia e recursos em uso no encerramento.
- Revisão visual em aparelho pendente. Conferir o contraste dos preços com saldo baixo e a continuidade do céu no ultrawide. Avaliar a frequência de dano consecutivo nas hordas finais.

---

## BACKLOG PRIORIZADO

*Backlog concluído até a entrega `v0.4.7`.*

---

## CONCLUÍDO

### `RELEASE-0.4.11` — Revisão `codex/polimento-urgencia`, Aumento do Drop Narrativo e Limpeza de Créditos
- **Agentes:** **Codex (`codex/polimento-urgencia`)** + **Antigravity** · **Data:** 13/12/2026 · **Branch:** `main` · **Versão:** `0.4.11` (`Godot 4.8.stable`, Android `versionCode=33`)
- **Resumo:** Consolidada na `main` a frente `codex/polimento-urgencia` (tiro manual por padrão com chave `auto_attack_opt_in`, offsets independentes por mão `touch_left`/`touch_right`, separação proporcional a `145%`, loja mostrando cadência/dano da arma equipada e travando cura sem efeito, treino revisado, indicador de dano direcional e agrupamento de jazidas laterais em Marte Experimental); aumentadas as chances de drop de itens narrativos (Diários do Viajante e Documentos de Urano/Mercúrio) em `scripts/combat/loot_system.gd` (`LORE_DROP_FIRST_MOB=0.35`, `LORE_DROP_MOB=0.14`, `LORE_DROP_BOSS=0.85`, `LORE_DROP_DUNGEON=0.65`, `1.0` no primeiro boss e em superchefes) e `scripts/expedition/optional_dungeons.gd`; e removidas menções a `Honorato1337` e `1º lugar na Game Jam+` em `scripts/narrative/story_panels.gd`, `scripts/core/i18n_data_ui.gd` e `tools/polish_web_shell.py`.
- **Validação:** Suíte headless completa aprovada + `tests/verify_traveler_diary.gd` expandido + galeria `1920×1080` regerada + exportação e release nas 5 plataformas (`v0.4.11`).

### `RELEASE-0.4.10` — Correções Touch Android, Acessibilidade Ativa por Padrão e Colisão/Reorganização em Marte
- **Agente:** **Antigravity** · **Data:** 13/12/2026 · **Branch:** `main` · **Versão:** `0.4.10` (`Godot 4.8.stable`, Android `versionCode=32`)
- **Resumo:** Corrigidos bugs de botões no Android em `scripts/ui/touch_controls.gd`, `scripts/ui/hud.gd` e `scripts/ui/touch_hud_editor.gd` (release de toques não rastreados não engole mais cliques de GUI, seleção pelo botão mais próximo, botão dedicado `switch_weapon` (`ARMA`) em todos os presets, espaçamento sem sobreposições, ajuste de fonte dentro dos botões, prevenção de toque preso ao perder foco e filtro de mouse emulado no editor HUD); opções de acessibilidade habilitadas por padrão em `scripts/core/user_settings.gd` (`ACCESS_DEFAULTS`); colisão sólida adicionada às latas (`lata(1).png`, `latavazando.png`) e lápides (`Lapide1.png`, `Lapide2.png`, `lapidecruz.png`) em `scripts/world/arena_layout.gd` (integrada a `decor_obstacles` e à malha A*); e props de `mars_quarry`, `mars_hangars`, `mars_reactor` e `mars_experimental` reorganizados por zonas em `tools/fix_mars_decorations.gd`.
- **Validação:** `14/14` suítes headless aprovadas (incluindo `tests/mars_experimental.gd` com 38 props sólidos bloqueando atores e rotas conectadas + `tests/platform_controls.gd` cobrindo `switch_weapon` e clique de HUD com touch ativo + `tests/accessibility.gd`) + `verify_art_dropin.py` + conferência visual `DISPLAY=:1` + galeria `1920×1080` regerada + exportação e release nas 5 plataformas (`v0.4.10`).

### `RELEASE-0.4.9` — Correção de Escala e Transparência das Decorações em Marte
- **Agente:** **Antigravity** · **Data:** 13/12/2026 · **Branch:** `main` · **Versão:** `0.4.9` (`Godot 4.8.stable`, Android `versionCode=31`)
- **Resumo:** Removido o fundo preto opaco de `assets/assets-human/pedra.png` (flood-fill externo preservando pixels da rocha + reimportação headless); removidos tiles quadrados opacos de piso (`PedraMarte0..4`, `TerraMarte0..4`) soltos em `PropsManuais` nas 4 cenas de Marte; convertidos objetos `1×` do `atlas1.png` em `mars_experimental.tscn` (`TilesDecoracao`) para `Sprite2D` individuais em `PropsManuais`; e aplicadas escalas proporcionais em `tools/fix_mars_decorations.gd` para que troncos (`84×44 px` / `72×72 px`), lápides (`68×72 px` / `70×80 px`), latas (`44×72 px` / `94×60 px`) e `pc_quebrado` (`60×70,5 px`) superem a altura do astronauta (`30×58 px`).
- **Validação:** `tests/mars_experimental.gd` atualizado exigindo transparência de canto e tamanho `>= 60 px` nos props principais + conferência visual `DISPLAY=:1` + galeria `1920×1080` regerada + exportação e release nas 5 plataformas (`v0.4.9`).

### `RELEASE-0.4.8` — Acessibilidade Mobile & Multiplataforma (`codex/acessibilidade-mobile`)
- **Agentes:** **Codex (`codex/acessibilidade-mobile`)** + **Antigravity** · **Data:** 13/12/2026 · **Branch:** `main` · **Versão:** `0.4.8` (`Godot 4.8.stable`, Android `versionCode=30`)
- **Resumo:** Nova tela `ACESSIBILIDADE` no menu inicial e pausa (`scripts/ui/accessibility_menu.gd`), 9 preferências persistentes em `user://settings.cfg` (`text_size` até `200%`, alto contraste de jogador e projéteis hostis, `reduce_flashes`, `steady_camera`, `particle_level`, modo uma mão esquerda/direita, direcional `Fixo / Flutuante / 8 direções`, `auto_attack` e `magnet`), traduções PT/EN/ES e preservação estrita dos cronômetros de loja (`20 s` / `10 s`) e velocidade de combate.
- **Validação:** `12/12` suítes headless aprovadas (`smoke`, `station`, `station_expansion`, `performance_budget`, `accessibility`, `interface_settings`, `platform_controls`, `mobile_optimization`, `urgency_transport`, `survival`, `verify_i18n_en_es`, `safe_collection`) + exportação e release nas 5 plataformas (`v0.4.8`).

### `RELEASE-0.4.7` / `TASK-005` & `TASK-006` — Revisão Cruzada Antigravity ↔ Codex Astra (`medium`), Localização EN/ES, Novos Minérios, Galeria e Gameplay Argos
- **Agentes:** **Antigravity** + **ChatGPT Astra (`gpt-6.2-astra` / `medium`)** · **Data:** 13/12/2026 · **Branch:** `main` · **Versão:** `0.4.7` (`Godot 4.8.stable`)
- **Achados da Revisão Cruzada corrigidos em dupla:**
  - `scripts/combat/enemy.gd:531`: corrigido off-by-one no `BossBanner` (`super_phase + 1` → `super_phase`, mantendo `"FASE 2"` e `"FASE 3"` sincronizados ao combate).
  - `scripts/expedition/{resource_field,open_expedition,optional_dungeons}.gd`: alinhado o sorteio de minérios com `game.planet().kind` (`Júpiter` recebe `fulgurite`/`magnetite` e `Netuno` recebe `cryolite`/`azurite`), sem alterar `Resources.PLANET` nem os custos de calibração em `fabrication.gd`.
  - `scripts/combat/player.gd:503,510`: isolado o multiplicador `1000×` exclusivo da Área Teste (`game.practice_mode and not is_instance_valid(game.training)`), impedindo que o Treino público herde dano de debug.
  - `scripts/expedition/open_expedition.gd:158` + `scripts/core/i18n_data_world.gd`: adicionada tradução EN/ES de `"DERROTE O BOSS FINAL"` e `"ELIMINE OS INIMIGOS PRÓXIMOS"`, usando `game.controls.hint("interact")` dinâmico no marcador final apenas após limpar inimigos no raio (`700 px`).
  - `scripts/core/game.gd` (`show_controls`) + `scripts/core/game_controls.gd` (`tutorial`): instrução de tiro (`WASD` vs `Setas`/`Flechas`/`Arrow keys`) agora acompanha o preset de teclado ativo em PT/EN/ES.
  - `tests/platform_controls.gd`: isolada a asserção unitária de precisão do analógico/toque (`Vector2.UP`) desativando `aim_assist` no teste para não colidir com minérios aleatórios no mapa.
  - `scripts/core/i18n.gd`: removido o registro `TranslationServer.add_translation` para `"en"`/`"es"` sem locale `"pt"`, mantendo `_current_lang` gerenciado explicitamente no módulo `I18n` para eliminar vazamento do fallback `"en"` do Godot nos rótulos/botões desenhados em Português (`0` falhas em `verify_i18n_en_es` e `interface_settings`).
  - `project.godot`, `export_presets.cfg`, `scripts/narrative/story_panels.gd`, `scripts/core/i18n_data_ui.gd` e `tools/polish_web_shell.py`: sincronizados para **`0.4.7`** (`versionCode=29` Android, Windows `0.4.7.0`, macOS `0.4.7`, Godot `4.8 Standard`).
- **Critique & Upgrade aplicado:**
  - `scripts/combat/combat_fx.gd:187`: núcleo do 4º feixe perfurante ampliado de `2.0` para `3.5 px` (além de ciano e halo `10 px`) para leitura imediata sobre o piso claro de Marte sem custo extra de partículas/áudio.
  - *Nota de design sobre rótulos da bancada e dungeons:* mantidos os avisos enxutos com apenas a tecla de ação em `station.gd` e `optional_dungeons.gd` (preservando `tooltip_text = service.hint` testado por `tests/station_visual.gd`), em atendimento direto ao pedido do autor de evitar rótulos descritivos sobre objetos do cenário.
- **Inspeção visual ao vivo (`DISPLAY=:1`) & Mídia (`v0.4.7`):**
  - Conferência ao vivo de Marte (`Piranha`, `PropsManuais` de `assets/assets-human/`, 4º feixe ciano do `laser`, torreta 14 quadros e novos 12 sprites dos minérios), bancada unificada `ANDREZAM + M8`, foguete clássico e retrato de `ZEKA` com `zeka_bar_backdrop.png`.
  - Galeria `1920×1080` atualizada em `docs/media/gallery/`, vídeo do confronto final contra **Argos, o Olho do Caos** gravado (`docs/media/gameplay-boss-final-argos.mp4`), exportação para todas as 5 plataformas + `gh-pages` + Release `v0.4.7`.

### `TASK-005` *(Histórico da Frente Codex antes da revisão conjunta)* — Combate, interpolação e arte de Marte
- **12/12/2026 · Codex → Antigravity** · `codex/polimento-final-incubacao` · base `main` @ `001fad1`.
- **Diff para revisão** — `fc46265` e `e8bc2d3` separam os pré-requisitos locais da migração 4.8. Use `git diff e8bc2d3..486572a` para isolar o polimento. Nenhuma alteração adicional em `scripts/core/game.gd` ou nos PNGs autorais.
- **Combate** — Em `scripts/combat/{weapon_catalog,weapon_attacks,combat_fx,enemy}.gd`, calibrei dano e cadência, excluí alvos atrás do atacante, destaquei o quarto feixe em ciano e diferenciei faíscas de corte e parede. A investida da piranha agora termina nos 90 px sinalizados.
- **Amostra controlada** — Chefe parado de 64 PV a 70 px, sem melhorias, simulação a 60 Hz. Tempos em segundos para motosserra 10,683, laser 10,883, minigun 8,517 (inclui aquecimento), repaginada 8,550 e xerife 11,917. A simulação anterior ignorava o giro da minigun.
- **Marte** — Em `scenes/world/mars_{quarry,hangars,reactor,experimental}.tscn`, distribuí 64 sprites em `PropsManuais`. Junto com o atlas pintado no Experimental, as cenas usam as 37 texturas autorais do TileSet. A variante extra `lata.png` permanece intacta. Retirei a cópia solta não rastreada de `Cogumelo1.png` e seu import após conferir hash e referências. Em `scripts/world/arena_layout.gd`, somente o atlas de props sólidos gera obstáculos, evitando colisões invisíveis nos decalques.
- **Testes ampliados** — `tests/{weapon_balance,enemy_art,camera_dash_mars,infinite_deployables,mars_experimental}.gd`. O jogador já chama `reset_physics_interpolation()` em `teleport_to()`. A câmera acompanha na renderização e reposiciona em `configure_camera()`.
- **Validação em cópia limpa de 486572a** — Godot `4.8.stable.official.6b1d9928d`, `godot --headless --path . --script res://tests/<nome>.gd`. 16/16 com saída 0, sem falhas de asserção ou erros de script.
  - [x] `smoke`, `station`, `station_expansion`, `performance_budget`.
  - [x] `weapon_balance`, `weapon_music`, `shotgun`, `arsenal_visual`, `enemy_art`, `infinite_deployables`, `mars_experimental`, `verify_traveler_diary`.
  - [x] `camera_dash_mars`, `progression`, `save_safety`, `verify_destructibles_maps_travel`.
  - [x] `python3 tools/update_graphify.py` na árvore da branch, sem referências órfãs.
- **Diagnósticos** — Persistem mensagens de imagem vazia e de recursos/ObjectDB ao encerrar, também observadas antes do polimento. `save_safety` provoca erro de leitura de arquivo truncado para testar recuperação.
- **[CO-AUTORIA] Próxima rodada com Antigravity**
  1. Conferir ao vivo o alcance sinalizado da piranha e a leitura do quarto feixe sobre o piso de Marte, inclusive com efeitos reduzidos.
  2. Inspecionar escala e contraste dos props nas quatro cenas e conferir se as células do atlas 46 continuam livres no Experimental. Evitar regenerar os mapas sem preservar a pintura manual.
  3. Conferir os 14 quadros da torreta e o retrato do ZÉ-K na frente visual. O teste headless cobre disparo, avanço, pausa e retorno ao repouso. A inspeção visual e a aprovação cruzada seguem pendentes.

#### Escopo compartilhado — Elevação de Qualidade Pré-Entrega: Combate, Armas Autorais, Piranha & Cenário Humano de Marte
- **Em co-autoria desde 12/12/2026:** **ChatGPT Astra 6.3 (Codex)** (`high`) + **Antigravity** · Branch: `codex/polimento-final-incubacao`
- **Frente ChatGPT Astra 6.3 em revisão (Combate, Física 4.8, Balanceamento & Testes):**
  - *Arquivos foco:* `scripts/combat/weapon_catalog.gd`, `scripts/combat/weapon_attacks.gd`, `scripts/combat/enemy.gd`, `scripts/combat/player.gd`, `scripts/combat/deployables.gd`, `tests/weapon_balance.gd`, `tests/enemy_art.gd`, `tests/infinite_deployables.gd`.
  - *Escopo:*
    1. Afinar game feel e balanceamento das 5 novas armas autorais (`chainsaw`, `laser`, `minigun`, `redesigned`, `sheriff`) + inimigo `piranha` (`assets/mobs_marte/piranha/`), garantindo 0 regressões.
    2. Validar `physics_interpolation=true` (Godot 4.8) em dash, câmera, projéteis e torreta animada (`deployables.gd`) sem inflar `scripts/core/game.gd`.
    3. Cobrir os ajustes na suíte headless (`weapon_balance`, `weapon_music`, `shotgun`, `arsenal_visual`, `enemy_art`, `infinite_deployables`).
- **Frente Antigravity (Visual, Cenário Humano `assets/assets-human/`, UX & Inspeção Ao Vivo `DISPLAY=:1`):**
  - *Arquivos foco:* `scenes/world/mars_*.tscn`, `assets/environment/planet_tiles/mars_tileset.tres`, `scripts/world/arena_decor.gd`, `scripts/world/arena_lighting.gd`, `scripts/station/station_robot_portrait.gd`.
  - *Escopo:*
    1. Consolidar o uso dos 37 sprites humanos em `assets/assets-human/` nas cenas de Marte (`mars_experimental.tscn`, `mars_quarry.tscn`, `mars_hangars.tscn`, `mars_reactor.tscn`) e limpar a cópia solta `scenes/world/Cogumelo1.png` (se não utilizada).
    2. Auditar ao vivo (`DISPLAY=:1`) armas novas equipadas, Piranha, Torreta 14 frames, ZÉ-K autoral e Marte com `assets/assets-human/`, refinando contraste, offsets e iluminação.
    3. Rodar a rodada *Critique & Upgrade* junto com o Astra 6.3 e sincronizar o Graphify (`python3 tools/update_graphify.py`).
- **Notas do Antigravity na Mesa (`[CO-AUTORIA]`):**
  - Sugestões de melhoria de qualidade para construirmos juntos nesta task:
    1. Feedback tátil distinto (micro-hitstop/faísca/áudio) no 4º tiro perfurante do `laser` e durante o corte contínuo da `chainsaw`.
    2. Chamar `reset_physics_interpolation()` em teletransportes/troca de arena/respawn de jogador e câmera sob `physics_interpolation=true` para evitar arrasto visual de 1 frame.
    3. Integrar `zeka_bar_backdrop.png` no retrato de diálogo do ZÉ-K em `station_robot_portrait.gd` caso ainda esteja usando o fundo genérico.

---

## HISTÓRICO DE CONCLUÍDOS ANTERIORES

### `UPDATE-2026-12-12` — Migração Godot 4.8, 5 Armas Autorais, Piranha, ZÉ-K Autoral, `assets/assets-human/`, Diários `p01..p10` / Documentos `d01..d20` e Rework Orgânico
- **Agentes:** Humano + Antigravity + Codex · **Data:** 12/12/2026 · **Branch:** `main` (working tree)
- **Resumo do que foi feito:**
  - **Engine & Física (`project.godot`):** migrado para **Godot 4.8** com `physics/common/physics_interpolation=true`.
  - **Armas Autorais & Combate (`scripts/combat/weapon_catalog.gd`, `weapon_attacks.gd`, `player.gd`, `deployables.gd`, `enemy.gd`):** 5 novas armas autorais (`chainsaw`, `laser`, `minigun`, `redesigned`, `sheriff`) + strips em `assets/weapons/author/`, torreta animada de 14 frames (`turret_idle_sheet.png` + `turret_fire_sheet.png`) e novo inimigo de Marte (`assets/mobs_marte/piranha/`).
  - **Arte Autoral & Rework Orgânico (`assets/assets-human/`, `assets/station/`, `assets/ui/organic/`, `tools/rework_*.py`):** 37 sprites humanos de Marte integrados em `mars_tileset.tres`, ZÉ-K autoral animado de 15 frames (`zeka_author_sheet.png` + `zeka_bar_backdrop.png`), Estação com `station_tiles_32x32.png` + `station_furniture.png` e menus/terrenos/props orgânicos (`<= 16` cores).
  - **Narrativa (`TASK-004` concluída):** 10 páginas do Diário do Viajante (`assets/diary/p01..p10.txt`) e 20 documentos (`assets/documents/d01..d20.txt`) integrados em `traveler_diary.gd` e `docs/ESTACAO.md`.
- **Validação:** `12/12` suítes headless aprovadas no Godot 4.8 (`smoke`, `station`, `station_expansion`, `performance_budget`, `station_visual`, `infinite_deployables`, `verify_traveler_diary`, `weapon_music`, `shotgun`, `arsenal_visual`, `enemy_art`, `mars_experimental`) + `verify_art_dropin.py` OK + Graphify atualizado (`372` nós, `1354` conexões).

### `RELEASE-0.4.5` — Polimento Visual, Narrativa, Vozes, Kit de Pitch e Release Multi-Plataforma `v0.4.5`
- **Agente:** Antigravity · **Data:** 07/12/2026 · **Branch:** `main`
- **Resumo do que foi feito:**
  - **Arte Pixel Art (`tools/generate_polish_art.py`, `main_menu_visual.gd`, `projectile.gd`, `expedition_marker_art.gd`):** novo backdrop espacial `main_menu_backdrop.png` (`384×240`), atlas `projectiles_16x16.png` (`64×16`) e marcadores do cânion `canyon_markers_48x48.png` (`144×48`).
  - **Painéis Narrativos & Badges (`scripts/narrative/story_panels.gd`, `user_settings.gd`, `settings_comfort.gd`, `station.gd`, `station_services.gd`, `run_rewards.gd`):** Prólogo interativo em chegada inédita à Estação (`prologue_seen`), Epílogo + botão de Créditos na vitória, aba `"Créditos"` no índice `4` mantendo `"Desenvolvedor"` no índice `3`, e badges piscantes `"! NOVO"` em `BANCADA` e `ACERVO`.
  - **Áudio & Game Feel (`tools/generate_robot_voices.py`, `game_audio.gd`, `station_dialogue.gd`, `enemy.gd`, `hud_visual.gd`, `game.gd`):** vozes sintéticas únicas (`voice_andrezam`, `voice_m8`, `voice_zeka`), pitch de combate por bioma, `VisualHUD.show_boss_banner()` no início e nas mudanças de fase do superboss, e bônus de 1ª expedição real (`+30 Coins`, `+1 SpaceCoin`, diagrama `weapon_shotgun`).
  - **Mídia & Pitch (`tools/capture_v045_media.gd`, `docs/media/gallery/`, `docs/pitch/pitch_en.srt`, `docs/pitch/deck_one_more_orbit.html`):** 12 capturas `1920×1080` atualizadas (`v0.4.5`), legendas completas em inglês e deck interativo 16:9 pronto para PDF.
  - **Empacotamento (`tools/polish_web_shell.py`, `builds/v0.4.5/`):** Web HTML5 polido (`23M`), Windows (`49M`), Linux (`40M`), macOS (`70M`) e Android APK assinado (`68M`) com `SHA256SUMS.txt`.
- **Validação:** `38/38` suítes `godot --headless` aprovadas com `0` falhas (incluindo `verify_p1_polish.gd` expandido) + `tools/update_graphify.py` (`366` nós, `1342` conexões).

### `DESTRUCTIBLES-MAPS-TRAVEL` — Cenário Quebrável, Mapas Clássicos Maiores/Únicos, HUD sem Hover & Nova Transição
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `main`
- **Resumo do que foi feito:**
  - **Cenário quebrável (`scripts/world/arena_destructibles.gd`, `arena_lighting.gd`, `arena_layout.gd`, `projectile.gd`, `player.gd`, `loot_system.gd`):** props sólidos de `TilesDecoracao` (caixas, cristais, obeliscos, pilares, braseiros, cogumelos, terminais e postes) agora sofrem dano de tiros, golpes corpo a corpo e bomba orbital, exibem rachaduras/flash, quebram em estilhaços e entulho permanente no piso, apagam halos de luz, liberam `decor_obstacles` e malha A*, e têm 20% de chance tática de soltar 1 moeda em combate (`0` linhas adicionadas em `scripts/core/game.gd`).
  - **12 arenas clássicas ampliadas & 13 layouts únicos (`scripts/world/organic_arena.gd`, `arena_decor.gd`, `tools/wire_arena_tilemaps.gd`):** arenas planetárias ampliadas de `1536×896` para `1920×1152`–`2176×1280` (10 dimensões distintas + `alien_throne` `2048×1344`), silhuetas próprias por mapa, abismo temático por planeta (silos em Marte, nuvens/condutores em Júpiter, plataformas glaciais em Netuno, anéis/monolitos no Nexo), padrões de ruína próprios e validação de rota livre até o `Portal` e `SpawnGates`.
  - **HUD limpa sem hover/tooltips (`scripts/ui/hud_visual.gd`, `hud.gd`):** desativada a abertura automática de `WeaponInspection` ao passar mouse/foco nas armas e limpos os `tooltip_text` dos botões e slots de combate.
  - **Nova tela de transição (`tools/generate_travel_art.py`, `scripts/ui/travel_screen.gd`):** novos sprites pixel art `travel_rover.png` (`128×48`) e `travel_rocket.png` (`128×64`), cenários de parallax planetários com construções e props transparentes (sem recortes quadrados), farol do rover e globos planetários sombreados na viagem orbital.
- **Validação:** `28/28` suítes ativas `godot --headless` aprovadas com `0` falhas (`verify_destructibles_maps_travel`, `smoke`, `shotgun`, `survival`, `pluto_survival`, `hud_visual`, `extraction_audio_fixes`, `planet_mechanics`, `neptune`, `difficulty`, etc.) e `gh-pages` atualizado ao vivo.

### `RELEASE-0.4.2` — Publicação Multi-Plataforma `v0.4.2` (Zero Cutscenes, Diários do Viajante & Som Web Corrigido)
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `main`
- **Resumo:** Versão elevada para `0.4.2` (`versionCode=25` no Android), geração dos 5 pacotes nativos (Windows, Linux, macOS, Android APK assinado v2/v3 e Web), atualização do `gh-pages`, publicação da Release `v0.4.2` no GitHub, e correção de áudio silencioso na Web (`default_bus_layout.tres` + índice explícito em `AudioServer.add_bus(AudioServer.bus_count)` evitando o ciclo fechado de barramentos do driver JS do Godot 4.7).

### `DIÁRIOS` — Remoção de Cutscenes no Gameplay & Páginas dos **Diários do Viajante**
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `main`
- **Resumo do que foi feito:**
  - **Remoção total de cutscenes durante o jogo (`scripts/core/game.gd`, `scripts/narrative/cutscene_player.gd`):** removidas as chamadas em `start_run()`, `start_travel()` e `finish_arena()` e desativado `CutscenePlayer` (`CUTSCENES_ENABLED = false`), sem pausas nem quadros de história automáticos.
  - **Sistema modular de páginas (`scripts/narrative/traveler_diary.gd`):** 9 slots ordenados (`diary_01`..`diary_09`) sem história inventada no código, com suporte automático a drop-in de arquivos `res://assets/diary/p01.txt..p09.txt`.
  - **Drops de inimigos & Acervo (`scripts/combat/loot_system.gd`, `scripts/station/station_services.gd`):** inimigos comuns (`1,5%`) e bosses (`20%`) dropam páginas visuais de pergaminho dourado (`"DIÁRIO DO VIAJANTE · PÁG. XX"`), persistidas em `progression.lore_documents` e exibidas na aba `DIÁRIOS DO VIAJANTE` do `ACERVO` (substituindo `DOCUMENTOS` e `MEMÓRIAS`).
- **Validação:** `25/25` suítes `godot --headless` aprovadas com `0` falhas (incluindo `tests/verify_traveler_diary.gd` e `tests/cutscenes.gd`).

### `RELEASE-0.4.1` — Compressão Musical `.ogg` (Ogg Vorbis) & Exportação Multi-Plataforma `v0.4.1`
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `main`
- **Resumo do que foi feito:**
  - **Conversão Ogg Vorbis (`assets/audio/music/{mars,jupiter,neptune,nexo}.ogg`, `assets/audio/menu/processed/{soundmenu1,SoundMenu}.ogg`):** trilhas comprimidas via GStreamer (`vorbisenc quality=0.55`, de `21,7 MB` para `2,6 MB`), mantendo `0.000s` de silêncio nos seams de loop (`extraction_audio_fixes.gd`).
  - **Pipeline unificado (`scripts/core/game_audio.gd`, `scripts/core/game.gd`, `scenes/main.tscn`):** helper `prepare_music_stream(stream, looping)` compatível com `AudioStreamOggVorbis` e `AudioStreamWAV`, reduzindo `scripts/core/game.gd` em `-2` linhas líquidas.
  - **Filtros de exportação e versão `0.4.1` (`project.godot`, `export_presets.cfg`):** exclusão de previews/masters (`preview.wav`, `sfx_preview.wav`, `SoundMenu.mp3`, `soundmenu1.mp3`, `alarme.mp3`) nos 5 presets e bump para `0.4.1` (Android `versionCode=24`).
  - **Pacotes `v0.4.1` gerados e verificados:** Windows (`53 MB`, era `69 MB`), Linux (`46 MB`, era `61 MB`), macOS (`76 MB`, era `91 MB`), Android APK assinado v2/v3 (`70 MB`, era `84 MB`) e Web (`29 MB`, era `44 MB`) + `SHA256SUMS.txt` e deploy no `gh-pages`.
- **Validação:** `24/24` suítes `godot --headless` aprovadas com `0` falhas + `apksigner verify` aprovado.

### `P2` — Conforto, Mira Assistida (Toque/Controle) & Limpeza de Testes Legados
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `main`
- **Resumo do que foi feito:**
  - **Preferências de conforto persistentes (`scripts/core/user_settings.gd`):** adicionados `shake_intensity` (`0.0–1.0`), `show_damage_numbers` (`bool`) e `aim_assist` (`bool`) na seção `[comfort]`, com escrita atômica (`.tmp` + rename) e fallback seguro para saves antigos sem `[comfort]`.
  - **Aplicação em gameplay (`scripts/combat/combat_fx.gd`, `scripts/combat/enemy.gd`, `scripts/core/game_controls.gd`, `scripts/combat/player.gd`):** escala do tremor de câmera aplicada ao `Camera2D.offset`, números de dano flutuantes opcionais (mantendo rótulos críticos como `ESCUDO QUEBRADO`), e assistência leve de mira (`±13°`, alcance `560 px`, somente quando usando toque ou gamepad — sem interferir no mouse/teclado).
  - **Interface modular (`scripts/ui/settings_comfort.gd` + 1 linha em `scripts/core/game.gd`):** controles `ShakeSlider` (`0%–100%`), `DamageNumbersCheck` e `AimAssistCheck` injetados nas abas `Vídeo` e `Controles` preservando `w95fa` (`ui_theme.tres`).
  - **Limpeza de testes legados & verificação (`tests/weapon_music.gd`, `tests/superboss_audio.gd`, `tests/verify_p2_comfort.gd`):** expectativas antigas (atlas draft de armas, `weapon.z_index`, índice `drops[0]`) alinhadas ao comportamento atual.
  - **Preservação de `.wav`:** faixas musicais em `assets/audio/music/*.wav` foram mantidas intactas porque o ambiente local não possui `ffmpeg`/`oggenc` instalados e `tests/planet_mechanics.gd` valida os streams `AudioStreamWAV` diretamente.
- **Validação:** `24/24` suítes `godot --headless` aprovadas com `0` falhas (`verify_p2_comfort`, `weapon_music`, `superboss_audio`, `interface_settings`, `smoke`, `station`, `station_expansion`, `performance_budget`, `verify_p1_polish`, `verify_p0_ux`, `verify_collisions_and_dungeon_layer`, `cutscenes`, `planet_mechanics`, `open_expedition`, `loop_dungeons`, `mars_colony`, `canyon_layout`, `hud_visual`, `extraction_audio_fixes`, `platform_controls`, `mobile_optimization`, `pluto_survival`, `difficulty`, `neptune`).

### `TASK-005C` — Arenas Orgânicas Curvas, Godot Terrains Nativos, Overhaul Estilo *Enter the Gungeon* e Shaders/Iluminação Global
- **Agente:** Antigravity · **Data:** 04/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Resumo do que foi feito:**
  - **Overhaul visual estilo *Enter the Gungeon* (`tools/generate_gungeon_art.py`):** contornos `#0d0e1a`, iluminação top-left e profundidade 2.5D refeitos para Dual-Grid (`assets/environment/dual_grid/*_dualgrid_32x32.png`), sheets de Terrains (`assets/environment/planet_tiles/*_terrain_32x32.png`), pilares 2.5D (`gungeon_pillars_32x32.png`), 20 props (`decor_props_32x32.png`), 5 armas (`assets/weapons/*_32x32.png`), 7 consumíveis (`assets/items/*_32x32.png`), veículos/VFX (`assets/optimized/{rover,rocket,particles}.png`) e traje Steampunk `48×48`. Originais autorais (`*_tiles.png` 160×160, `astronauta`, `mobs_*`, `mob_final`) preservados intactos.
  - **Godot 4 Terrains nativo + Arenas Orgânicas Curvas (`scripts/world/organic_arena.gd`, `arena_layout.gd`, `arena_decor.gd`, `pixel_cover.gd`, `tools/build_tilesets.gd`, `tools/wire_arena_tilemaps.gd`):** todas as 15 arenas clássicas/sobrevivência passaram a usar circunferência orgânica natural suave (sem quadradões nem círculos rígidos, respeitando `terrain_layout == null` e todas as rotas `AStarGrid2D`), com praças/caminhos conectados via `TilesTerreno` (`TERRAIN_MODE_MATCH_SIDES`) e decoração temática planetária em `TilesDecoracao` (+1 linha em `scripts/core/game.gd` `blocked()`).
  - **Shaders & Iluminação Global (`arena_atmosphere.gdshader`, `glow_prop.gdshader`, `hit_flash.gdshader`, `arena_lighting.gd`, `station.gd`, `enemy.gd`, `player.gd`):** iluminação atmosférica leve compatível com `gl_compatibility` nas arenas e na **Estação Última Órbita**, halos pulsantes com shader em lanternas/braseiros/cogumelos/cristais/setores da estação, e flash de impacto em inimigos/jogador (desativados automaticamente em `mobile_optimized()` e `smoke_mode`).
- **Validação:** `35/35` suítes válidas em `godot --headless` passando com 0 falhas (`smoke`, `station`, `station_expansion`, `performance_budget`, `station_visual`, `terrain_art`, `pluto_survival`, etc.), além da validação direta dos 3 shaders e visibilidade `StationLighting`/`ArenaLighting`. *(As 2 falhas históricas pré-existentes em `tests/weapon_music.gd` e `tests/superboss_audio.gd` não são regressões desta entrega.)*

### `TASK-005B` — Arte Alienígena/Steampunk Azul (48×48 & 32×32), Grade Dupla (Dual-Grid), Fluidez e Iluminação
- **Agente:** Antigravity · **Data:** 03/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Resumo do que foi feito:**
  - **Arte Steampunk Azul (`tools/generate_steampunk_art.py`):** 4 tilesets Dual-Grid `4×4` (`128×128`) em `assets/environment/dual_grid/`, atlas `decor_props_32x32.png` (`5×4` de cogumelos azuis, engrenagens, tubulações, obeliscos, pilares caídos e lanternas), astronauta `48×48` (`assets/actors/steampunk_astronaut/` com 4 frames idle + 8 walk cadastrado como `"steampunk"` em `scripts/core/skin_catalog.gd`) e partículas VFX estilo Aseprite (`assets/optimized/particles.png`).
  - **Dual-Grid & Editor Godot 4.7 (`scripts/world/dual_grid_layer.gd` + `tools/build_tilesets.gd` + `tools/wire_arena_tilemaps.gd`):** gerados 5 `TileSet` nativos (`.tres`) e conectados os nós `MapaLogico`, `TilesDualGrid`, `TilesDecoracao` e `PropsManuais` nas 16 cenas de `scenes/world/*.tscn`, com amostra decorativa em `mars_experimental.tscn`.
  - **Movimento Fluido & Iluminação (`scripts/combat/player.gd` + `scripts/world/arena_lighting.gd`):** squash & stretch, inclinação na corrida, pós-imagem ciano no dash, poeira de passos e iluminação aditiva automática em `CanvasModulate` para jogador, portal e lanternas/cogumelos/cristais pintados em `TilesDecoracao`.
  - **Guia completo:** `docs/EDITAR_MAPAS_E_ASEPRITE.md`.

### `TASK-005A` — Marte Experimental "Estrada das Bifurcações" (Vampire Survivors) + Reformulação Pixel Art 32×32 + Polimento
- **Agente:** Antigravity · **Data:** 03/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Resumo do que foi feito:**
  - **Pixel Art 32×32 coesa com os artistas (`tools/generate_32x32_pixel_art.py`):** astronauta autoral restaurado em `scripts/core/skin_catalog.gd` (`assets/actors/astronauta/astronaut_frames.tres`), novos sprites 32×32 na paleta oficial (`#12173d`, `#6b74b2`, `#909edd`, `#c1d9f2`, `#8cff9b`, `#ff9166`, `#ffe577`) para armas (`assets/weapons/{melee,shotgun,rifle,smg,machinegun}_32x32.png`), 7 itens/implantáveis (`assets/items/*_32x32.png`) e veículos/partículas (`assets/optimized/{rover,rocket,particles}.png`). Pastas de drop-in `assets/cutscenes/cs01..cs09/` + `tools/verify_art_dropin.py` criadas.
  - **Marte Experimental reconstruído em linha reta (`3200×6400`):** corredor único Sul→Norte largo e suave (`scripts/expedition/canyon_routes.gd`, `scenes/world/mars_experimental.tscn`) com 3 ramais curtos para as 3 dungeons opcionais, prateleiras pré-calculadas sem `offset_polygon` no `_draw()`, hordas densas estilo Vampire Survivors (`scripts/expedition/canyon_director.gd`) e sistema de XP + escolha de 1 entre 3 evoluções em `scripts/expedition/open_expedition.gd` (zero acoplamento extra em `scripts/core/game.gd`).
  - **Polimento & otimização de combate:** raycast adaptativo e limpeza de rota A* em linha livre (`scripts/combat/enemy.gd`), contorno e núcleo de alto contraste nos tiros hostis (`scripts/combat/projectile.gd`), coleta magnética ampliada na extração/experimental/sobrevivência (`scripts/combat/loot_system.gd`) e correção dos testes `open_expedition.gd`, `loop_director.gd`, `platform_controls.gd` e `shotgun.gd`.

### `TASK-003` — Alinhar diálogos da Estação Última Órbita (`ANDR-É`, `M-8`, `ZÉ-K`) com `docs/LORE.md`
- **Agente:** Antigravity · **Data:** 03/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Arquivos alterados:** `scripts/station/station.gd`, `scripts/station/station_services.gd`, `scripts/station/station_dialogue.gd`, `scripts/combat/loot_system.gd`.
- **Resumo:** Título corrigido para `ESTAÇÃO / ÚLTIMA ÓRBITA`, `ANDR-É` reintegrado na Bancada/Oficina com falas da Missão Horizonte, `M-8` ganhou o botão `RELATÓRIO TÁTICO` (Marte biológico, Júpiter biomecânico, Netuno/Urano selado, Nexo), `ZÉ-K` atualizado para a sequência oficial **Marte → Júpiter → Netuno → Nexo** + +60 anos em suspensão + sinal distante da Terra, e os 3 `DOCUMENTS` colecionáveis atualizados para a lore oficial.

### `TASK-002B` — Reorganização Estrutural de Pastas (`scripts/`, `assets/`, `docs/`) + Integração Graphify
- **Agente:** Antigravity · **Data:** 03/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Resumo do que foi feito:**
  - Removidos arquivos órfãos/duplicados (`docs/project.godot`, `.gitignore.txt`, `sobre.txt`).
  - Pastas de mídia unificadas: `asssets/astronauta/` → `assets/actors/astronauta/` e `musica/` → `assets/audio/menu/`.
  - `docs/` limpa: 66 imagens soltas movidas para `docs/media/previews/`, 11 relatórios antigos arquivados em `docs/historico/` e adicionado `docs/.gdignore`.
  - Todos os 86 scripts GDScript (+ `cursor_invert.gdshader`) organizados em 7 domínios sob `scripts/` (`core/`, `combat/`, `world/`, `station/`, `expedition/`, `narrative/`, `ui/`), com 100% das referências `res://` atualizadas em cenas, recursos, testes, ferramentas e docs.
  - Integração **Graphify** configurada (`.graphifyrc`, `.graphifyignore`, `.agents/rules/graphify.md`, `AGENTS.md` e `tools/update_graphify.py`), gerando `graphify-out/` (`graph.json`, `GRAPH_REPORT.md`, `graph.html` e `wiki/index.md` com 291 nós, 941 conexões e 0 links órfãos).
- **Validação:** 27 suítes aprovadas com 0 falhas em `godot --headless` (`smoke`, `station`, `station_expansion`, `station_visual`, `performance_budget`, `cutscenes`, `terrain_art`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `mars_experimental`, `progression`, `save_safety`, `training_session`, `loop_crafting`, `loop_dungeons`, `loop_presentation`, `loop_rewards`, `mars_colony`, `canyon_layout`, `canyon_guidance`, `shotgun`, `hud_inventory`, `difficulty`, `safe_collection`, `interface_settings`, `spacecoin_prestige`).

### `TASK-002` — Alinhar ordem da campanha (`Marte → Júpiter → Netuno → Nexo`) e integrar novos tilesets autorais dos planetas
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `ed5d389`, `f6f6f4b`, `354ac22`
- **Arquivos criados/alterados:**
  - `scripts/world/planets.gd`, `scripts/world/planet_terrain.gd`, `scripts/core/game.gd`, `scripts/world/destination_art.gd`, `scripts/world/arena_layout.gd`, `scripts/world/arena_weather.gd`, `scripts/narrative/cutscene_player.gd`, `scripts/combat/enemy.gd`, `scripts/world/planet_encounters.gd`, `scripts/combat/player.gd`, `scripts/station/station.gd`, `scripts/station/station_services.gd`, `scripts/ui/travel_screen.gd`
  - `assets/environment/planet_tiles/*.png` (+ `.import`), cenas de arena (`scenes/world/*.tscn`, `scenes/ui/test_arena_menu.tscn`), testes (`tests/*.gd`) e docs (`README.md`, `docs/ARENAS.md`, `docs/ESTACAO.md`, `docs/CONTINUAR_EM_OUTRO_PC.md`).
- **Validação:** 12 suítes headless aprovadas com 0 falhas (`smoke`, `station`, `station_expansion`, `performance_budget`, `cutscenes`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `difficulty`, `safe_collection`, `terrain_art`, `shotgun`).

### `TASK-001` — Implementar `CutscenePlayer`, triggers das 9 cutscenes e persistência `seen_cutscenes`
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `1adb0b2`, `0dfe448`
- **Arquivos criados/alterados:**
  - `scenes/ui/cutscene_player.tscn`, `scripts/narrative/cutscene_player.gd`, `tests/cutscenes.gd` (+ `.uid`)
  - `scenes/main.tscn`, `scripts/core/game.gd` (+3 linhas apenas), `scripts/core/game_cursor.gd`, `scripts/core/progression.gd`
- **Validação:** `smoke.gd`, `station.gd`, `station_expansion.gd`, `performance_budget.gd`, `progression.gd`, `spacecoin_prestige.gd` e `cutscenes.gd` (78 verificações, 0 falhas).

### `TASK-000` — Infraestrutura Antigravity ↔ Codex + Bíblia Narrativa + `scripts/narrative/cutscene_catalog.gd`
- **Agente:** Antigravity (`Pro`) · **Data:** 26/11/2026
- **Arquivos criados:**
  - `AGENTS.md`
  - `docs/HANDOFF_AGENTES.md`
  - `docs/INCUBACAO_ROADMAP.md`
  - `docs/LORE.md`
  - `scripts/narrative/cutscene_catalog.gd`
- **Observações:**
  - `Roteiro_das_Cutscenes.md` não estava anexado no ambiente; pendente cópia manual/anexo para `docs/ROTEIRO_CUTSCENES.md` (rastreado em `TASK-004`).
  - `godot` não está instalado nesta VM; a validação sintática/headless de `scripts/narrative/cutscene_catalog.gd` deve ser executada no PC local pelo Codex logo no início da `TASK-001`.

---

## Template de Co-autoria (`[CO-AUTORIA]`, copiar e preencher)

```markdown
### [CO-AUTORIA] TASK-XXX — <Título curto>
- **Data:** YYYY-MM-DD
- **Agente:** <Antigravity / ChatGPT Astra 6.3> → **Parceiro:** <ChatGPT Astra 6.3 / Antigravity>
- **Branch:** `<agy|codex>/<tema>` (base: `main` @ `<commit>`)
- **O que entreguei nesta frente:**
  - ...
- **Arquivos criados/alterados:**
  - `caminho/arquivo`
- **Validações executadas:**
  - [ ] `godot --headless --path . --script res://tests/smoke.gd`
  - [ ] `godot --headless --path . --script res://tests/station.gd`
  - [ ] `godot --headless --path . --script res://tests/station_expansion.gd`
  - [ ] `godot --headless --path . --script res://tests/performance_budget.gd`
  - [ ] `python3 tools/update_graphify.py`
  - [ ] Outros testes: `<listar>`
- **Sugestões de melhoria de qualidade para construirmos juntos (Critique & Upgrade):**
  1. ...
  2. ...
- **Próximo micro-passo conjunto:**
  - ...
```
