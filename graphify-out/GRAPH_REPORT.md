# Graph Report - Noctir-main  (2026-12-04)

## Corpus Check
- 318 files · ~165,437 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 341 nodes · 1255 edges · 14 communities
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c674c65`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Planetas, Arenas e Terrenos
- Marte Experimental, Cânion e Dungeons
- Suíte de Testes Headless
- Estação Última Órbita, Robôs e Fabricação
- Ferramentas de Automação e Build
- Cenas de Interface
- Governança, Lore e Auditoria de Entrega (17/12)
- Core, Orquestração e Persistência
- Cutscenes HQ e Arco Narrativo
- Combate, Jogador, Inimigos e Armas
- Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)
- Combate, Jogador, Inimigos e Armas (skin_catalog)
- Planetas, Arenas e Terrenos (expedition_vehicles)
- Core, Orquestração e Persistência (progression)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 105 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 66 edges
4. `progression.gd (scripts/core)` - 42 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 37 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 34 edges
7. `arena_layout.gd (scripts/world)` - 24 edges
8. `station_services.gd (scripts/station)` - 22 edges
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

## Communities (14 total, 0 thin omitted)

### Community 0 - "Planetas, Arenas e Terrenos"
Cohesion: 0.17
Nodes (39): Domínio: scenes/world (Cenas de Arenas e Estação), Domínio: scripts/world (Planetas, Arenas & Clima), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), Planeta 4: Nexo — Trono da Convergência (Arena 13 Final), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world) (+31 more)

### Community 1 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.10
Nodes (29): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition), canyon_routes.gd (scripts/expedition), dungeon_entrance_art.gd (scripts/expedition) (+21 more)

### Community 2 - "Suíte de Testes Headless"
Cohesion: 0.12
Nodes (35): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:abilities_chances, test:ability_cooldowns, test:arena_weather, test:astronaut_animation, test:bomb_falloff, test:camera_dash_mars (+27 more)

### Community 3 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.14
Nodes (31): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), weapon_catalog.gd (scripts/combat), resource_catalog.gd (scripts/expedition) (+23 more)

### Community 4 - "Ferramentas de Automação e Build"
Cohesion: 0.07
Nodes (31): Domínio: tools/ (Automação, Captura & Exportação), tool:build_tilesets.gd, tool:capture_gallery.gd, tool:capture_item_shop.gd, tool:capture_neptune_super.gd, tool:capture_station.gd, tool:capture_station_v3.gd, tool:capture_training.gd (+23 more)

### Community 5 - "Cenas de Interface"
Cohesion: 0.17
Nodes (27): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), cutscene_player.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+19 more)

### Community 6 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.16
Nodes (8): Domínio: docs/ (Arquitetura, Performance & Lore), Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), player.tscn (scenes/actors), test:density, test:enemy_art, test:smoke, tool:bake_runtime_art.gd

### Community 7 - "Core, Orquestração e Persistência"
Cohesion: 0.13
Nodes (19): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), developer_session.gd (scripts/core), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core) (+11 more)

### Community 8 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.41
Nodes (15): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+7 more)

### Community 9 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.25
Nodes (14): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), Domínio: scripts/combat (Combate, Atores & Armas), deployables.gd (scripts/combat), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat) (+6 more)

### Community 10 - "Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)"
Cohesion: 0.20
Nodes (11): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), projectile.tscn (scenes/actors), combat_fx.gd (scripts/combat), loot_system.gd (scripts/combat), projectile.gd (scripts/combat), economy.gd (scripts/core), test:economy, test:mobile_optimization (+3 more)

### Community 11 - "Combate, Jogador, Inimigos e Armas (skin_catalog)"
Cohesion: 0.17
Nodes (8): Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), survival.gd (scripts/combat), skin_catalog.gd (scripts/core), main_menu_visual.gd (scripts/ui), pluto_terrain.gd (scripts/world), test:pluto_survival, test:survival, test:visual_refresh

### Community 12 - "Planetas, Arenas e Terrenos (expedition_vehicles)"
Cohesion: 0.25
Nodes (11): travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), mars_colony.gd (scripts/expedition), travel_screen.gd (scripts/ui), arena_weather.gd (scripts/world), expedition_vehicles.gd (scripts/world), pixel_art_import.gd (scripts/world) (+3 more)

### Community 13 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.39
Nodes (7): progression.gd (scripts/core), signal progression.profile_saved, test:infinite_deployables, test:menu_preview, test:progression, test:spacecoin_prestige, tool:capture_mechanics.gd

## Knowledge Gaps
- **19 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+14 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 27 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Planetas, Arenas e Terrenos`, `Marte Experimental, Cânion e Dungeons`, `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Cenas de Interface`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Combate, Jogador, Inimigos e Armas (skin_catalog)`, `Planetas, Arenas e Terrenos (expedition_vehicles)`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.294) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _19 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Marte Experimental, Cânion e Dungeons` be split into smaller, more focused modules?**
  _Cohesion score 0.10256410256410256 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Planetas, Arenas e Terrenos` to `Marte Experimental, Cânion e Dungeons`, `Suíte de Testes Headless`, `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Cenas de Interface`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Combate, Jogador, Inimigos e Armas (skin_catalog)`, `Planetas, Arenas e Terrenos (expedition_vehicles)`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.194) - this node is a cross-community bridge._
- **Should `Suíte de Testes Headless` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Planetas, Arenas e Terrenos`, `Estação Última Órbita, Robôs e Fabricação`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.103) - this node is a cross-community bridge._