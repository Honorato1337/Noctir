# Graph Report - Noctir-main  (2026-12-03)

## Corpus Check
- 313 files · ~155,603 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 336 nodes · 1236 edges · 9 communities
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c71c9e0`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Suíte de Testes Headless
- Ferramentas de Automação e Build
- Estação Última Órbita, Robôs e Fabricação
- Marte Experimental, Cânion e Dungeons
- HUD, Menus e Interfaces
- Cenas de Arenas (Campanha)
- Cutscenes HQ e Arco Narrativo
- Core, Orquestração e Persistência
- Combate, Jogador, Inimigos e Armas

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 105 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 66 edges
4. `progression.gd (scripts/core)` - 42 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 36 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 34 edges
7. `station_services.gd (scripts/station)` - 22 edges
8. `arena_layout.gd (scripts/world)` - 22 edges
9. `dual_grid_layer.gd (scripts/world)` - 20 edges
10. `planet_terrain.gd (scripts/world)` - 19 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: ANDR-É ausente na Estação v3, ZÉ-K na ordem antiga de planetas e DOCUMENTS de loop` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `TASK-003 (04–07/12): Alinhar Diálogos da Estação (ANDR-É, M-8, ZÉ-K) e Documentos à Lore` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd

## Import Cycles
- None detected.

## Communities (9 total, 0 thin omitted)

### Community 0 - "Suíte de Testes Headless"
Cohesion: 0.06
Nodes (64): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), Domínio: docs/ (Arquitetura, Performance & Lore), Domínio: scenes/actors (Cenas de Atores), Domínio: tests/ (Suíte Godot Headless), enemy.tscn (scenes/actors), projectile.tscn (scenes/actors), main.tscn (scenes), combat_fx.gd (scripts/combat) (+56 more)

### Community 1 - "Ferramentas de Automação e Build"
Cohesion: 0.06
Nodes (41): Domínio: tools/ (Automação, Captura & Exportação), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), survival.gd (scripts/combat), canyon_layout.gd (scripts/expedition), extraction_rover.gd (scripts/expedition), mars_colony.gd (scripts/expedition) (+33 more)

### Community 2 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.11
Nodes (39): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/combat (Combate, Atores & Armas), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), player.gd (scripts/combat) (+31 more)

### Community 3 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.11
Nodes (27): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), developer_session.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition), canyon_routes.gd (scripts/expedition) (+19 more)

### Community 4 - "HUD, Menus e Interfaces"
Cohesion: 0.13
Nodes (30): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), player.tscn (scenes/actors), controls.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+22 more)

### Community 5 - "Cenas de Arenas (Campanha)"
Cohesion: 0.28
Nodes (26): Domínio: scenes/world (Cenas de Arenas e Estação), Domínio: scripts/world (Planetas, Arenas & Clima), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world) (+18 more)

### Community 6 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.22
Nodes (24): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+16 more)

### Community 7 - "Core, Orquestração e Persistência"
Cohesion: 0.13
Nodes (19): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+11 more)

### Community 8 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.29
Nodes (10): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat), experimental_nest.gd (scripts/expedition), hud_visual.gd (scripts/ui) (+2 more)

## Knowledge Gaps
- **19 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+14 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 27 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Ferramentas de Automação e Build`, `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `HUD, Menus e Interfaces`, `Cenas de Arenas (Campanha)`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`, `Combate, Jogador, Inimigos e Armas`?**
  _High betweenness centrality (0.301) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _19 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Suíte de Testes Headless` be split into smaller, more focused modules?**
  _Cohesion score 0.061122538936232734 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Cenas de Arenas (Campanha)` to `Suíte de Testes Headless`, `Ferramentas de Automação e Build`, `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `HUD, Menus e Interfaces`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`?**
  _High betweenness centrality (0.199) - this node is a cross-community bridge._
- **Should `Ferramentas de Automação e Build` be split into smaller, more focused modules?**
  _Cohesion score 0.05555555555555555 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Suíte de Testes Headless`, `Estação Última Órbita, Robôs e Fabricação`, `Cenas de Arenas (Campanha)`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`?**
  _High betweenness centrality (0.105) - this node is a cross-community bridge._