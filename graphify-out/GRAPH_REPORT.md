# Graph Report - Noctir-main  (2026-12-17)

## Corpus Check
- Large corpus: 4727 files · ~668,468 words. Semantic extraction will be expensive (many Claude tokens). Consider running on a subfolder.

## Summary
- 402 nodes · 1539 edges · 14 communities
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 97 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `2ee5fc9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estação Última Órbita, Robôs e Fabricação
- HUD, Menus e Interfaces
- Marte Experimental, Cânion e Dungeons
- Combate, Jogador, Inimigos e Armas
- Ferramentas de Automação e Build
- Suíte de Testes Headless
- Cenas de Arenas (Campanha)
- Governança, Lore e Auditoria de Entrega (17/12)
- Core, Orquestração e Persistência
- Planetas, Arenas e Terrenos
- Cutscenes HQ e Arco Narrativo
- Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)
- Cenas de Atores
- Suíte de Testes Headless (docs/ARENAS.md)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 120 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 92 edges
3. `game.gd (scripts/core)` - 74 edges
4. `Domínio: tools/ (Automação, Captura & Exportação)` - 55 edges
5. `i18n.gd (scripts/core)` - 47 edges
6. `progression.gd (scripts/core)` - 46 edges
7. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 37 edges
8. `station_services.gd (scripts/station)` - 27 edges
9. `arena_layout.gd (scripts/world)` - 25 edges
10. `dual_grid_layer.gd (scripts/world)` - 21 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Auditoria histórica: ANDR-É ausente na Estação v3, ZÉ-K na ordem antiga de planetas e DOCUMENTS de loop` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `TASK-003 (04–07/12): Alinhar Diálogos da Estação (ANDR-É, M-8, ZÉ-K) e Documentos à Lore` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd

## Import Cycles
- None detected.

## Communities (14 total, 0 thin omitted)

### Community 0 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.08
Nodes (51): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/station (Estação & Fabricação), Armeiro e ferreiro (Arsenal e Bancada), Zeka (Bar Último Turno / Rumores e Brinde), station_badge.tscn (scenes/world), station.tscn (scenes/world), training_session.gd (scripts/combat), weapon_catalog.gd (scripts/combat) (+43 more)

### Community 1 - "HUD, Menus e Interfaces"
Cohesion: 0.12
Nodes (43): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), cutscene_player.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+35 more)

### Community 2 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.09
Nodes (35): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), developer_session.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition) (+27 more)

### Community 3 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.14
Nodes (28): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), Domínio: scripts/combat (Combate, Atores & Armas), Veio Rubro, Gorila de Íons, Louva-Gelo (+20 more)

### Community 4 - "Ferramentas de Automação e Build"
Cohesion: 0.06
Nodes (34): Domínio: tools/ (Automação, Captura & Exportação), tool:build_station_pixel_art.py, tool:capture_item_shop.gd, tool:capture_mechanics.gd, tool:capture_neptune_super.gd, tool:capture_showcase.gd, tool:capture_station_v3.gd, tool:capture_training.gd (+26 more)

### Community 5 - "Suíte de Testes Headless"
Cohesion: 0.12
Nodes (32): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:abilities_chances, test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:difficulty (+24 more)

### Community 6 - "Cenas de Arenas (Campanha)"
Cohesion: 0.26
Nodes (25): Domínio: scenes/world (Cenas de Arenas e Estação), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world), jupiter_heart.tscn (scenes/world) (+17 more)

### Community 7 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.15
Nodes (7): Domínio: docs/ (Arquitetura, Performance & Lore), test:mobile_optimization, test:performance_budget, test:safe_collection, tool:bake_runtime_art.gd, tool:capture_gallery.gd, tool:prepare_pages.py

### Community 8 - "Core, Orquestração e Persistência"
Cohesion: 0.11
Nodes (22): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), i18n_data_ui.gd (scripts/core), i18n_data_world.gd (scripts/core), performance_recorder.gd (scripts/core) (+14 more)

### Community 9 - "Planetas, Arenas e Terrenos"
Cohesion: 0.14
Nodes (22): Domínio: scripts/world (Planetas, Arenas & Clima), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), station_v2_decor.gd (scripts/station), arena_atmosphere.gdshader (scripts/world), arena_destructibles.gd (scripts/world), arena_lighting.gd (scripts/world), arena_weather.gd (scripts/world) (+14 more)

### Community 10 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.41
Nodes (15): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+7 more)

### Community 11 - "Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)"
Cohesion: 0.23
Nodes (10): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), combat_fx.gd (scripts/combat), loot_system.gd (scripts/combat), projectile.gd (scripts/combat), economy.gd (scripts/core), planets.gd (scripts/world), test:economy (+2 more)

### Community 12 - "Cenas de Atores"
Cohesion: 0.18
Nodes (8): Domínio: scenes/actors (Cenas de Atores), player.tscn (scenes/actors), projectile.tscn (scenes/actors), station_npc.tscn (scenes/actors), skin_catalog.gd (scripts/core), test:astronaut_animation, test:visual_refresh, test:weapon_music

### Community 13 - "Suíte de Testes Headless (docs/ARENAS.md)"
Cohesion: 0.36
Nodes (5): test:density, test:infinite_deployables, test:progression, test:smoke, test:spacecoin_prestige

## Knowledge Gaps
- **28 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+23 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 37 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Estação Última Órbita, Robôs e Fabricação`, `HUD, Menus e Interfaces`, `Marte Experimental, Cânion e Dungeons`, `Combate, Jogador, Inimigos e Armas`, `Ferramentas de Automação e Build`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Planetas, Arenas e Terrenos`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Cenas de Atores`, `Suíte de Testes Headless (docs/ARENAS.md)`?**
  _High betweenness centrality (0.257) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _28 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Estação Última Órbita, Robôs e Fabricação` be split into smaller, more focused modules?**
  _Cohesion score 0.08333333333333333 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `HUD, Menus e Interfaces` to `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Combate, Jogador, Inimigos e Armas`, `Suíte de Testes Headless`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Planetas, Arenas e Terrenos`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Cenas de Atores`, `Suíte de Testes Headless (docs/ARENAS.md)`?**
  _High betweenness centrality (0.157) - this node is a cross-community bridge._
- **Should `HUD, Menus e Interfaces` be split into smaller, more focused modules?**
  _Cohesion score 0.11655874190564293 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Estação Última Órbita, Robôs e Fabricação`, `HUD, Menus e Interfaces`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Planetas, Arenas e Terrenos`?**
  _High betweenness centrality (0.134) - this node is a cross-community bridge._