# Graph Report - Noctir-main  (2026-12-04)

## Corpus Check
- 322 files · ~172,544 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 345 nodes · 1264 edges · 13 communities
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `3acd2fd`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estação Última Órbita, Robôs e Fabricação
- Ferramentas de Automação e Build
- Combate, Jogador, Inimigos e Armas
- Cenas de Interface
- Cenas de Arenas (Campanha)
- Suíte de Testes Headless
- Marte Experimental, Cânion e Dungeons
- Planetas, Arenas e Terrenos
- Governança, Lore e Auditoria de Entrega (17/12)
- Cutscenes HQ e Arco Narrativo
- Core, Orquestração e Persistência
- Core, Orquestração e Persistência (progression)
- Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 106 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 67 edges
4. `progression.gd (scripts/core)` - 43 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 40 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 34 edges
7. `arena_layout.gd (scripts/world)` - 24 edges
8. `station_services.gd (scripts/station)` - 22 edges
9. `dual_grid_layer.gd (scripts/world)` - 20 edges
10. `planet_terrain.gd (scripts/world)` - 19 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd
- `Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz)` --implemented_by--> `projectile.gd (scripts/combat)`  [INFERRED]
  docs/PERFORMANCE.md → scripts/combat/projectile.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `game.gd (scripts/core)`  [INFERRED]
  docs/LORE.md → scripts/core/game.gd

## Import Cycles
- None detected.

## Communities (13 total, 0 thin omitted)

### Community 0 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.12
Nodes (35): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), loot_system.gd (scripts/combat), training_session.gd (scripts/combat) (+27 more)

### Community 1 - "Ferramentas de Automação e Build"
Cohesion: 0.07
Nodes (33): Domínio: tools/ (Automação, Captura & Exportação), tool:build_tilesets.gd, tool:capture_gallery.gd, tool:capture_item_shop.gd, tool:capture_neptune_super.gd, tool:capture_station.gd, tool:capture_station_v3.gd, tool:capture_training.gd (+25 more)

### Community 2 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.09
Nodes (28): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), Domínio: scenes/actors (Cenas de Atores), Domínio: scripts/combat (Combate, Atores & Armas), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), enemy.tscn (scenes/actors) (+20 more)

### Community 3 - "Cenas de Interface"
Cohesion: 0.14
Nodes (27): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), cutscene_player.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+19 more)

### Community 4 - "Cenas de Arenas (Campanha)"
Cohesion: 0.30
Nodes (25): Domínio: scenes/world (Cenas de Arenas e Estação), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world), jupiter_heart.tscn (scenes/world) (+17 more)

### Community 5 - "Suíte de Testes Headless"
Cohesion: 0.13
Nodes (29): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:difficulty, test:directional_animation (+21 more)

### Community 6 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.15
Nodes (25): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), developer_session.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), dungeon_entrance_art.gd (scripts/expedition), dungeon_layout.gd (scripts/expedition) (+17 more)

### Community 7 - "Planetas, Arenas e Terrenos"
Cohesion: 0.11
Nodes (27): Domínio: scripts/world (Planetas, Arenas & Clima), travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), canyon_draw_chunk.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition), canyon_routes.gd (scripts/expedition), extraction_rover.gd (scripts/expedition), mars_colony.gd (scripts/expedition) (+19 more)

### Community 8 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.17
Nodes (7): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), Domínio: docs/ (Arquitetura, Performance & Lore), combat_fx.gd (scripts/combat), test:mobile_optimization, test:performance_budget, test:station, tool:bake_runtime_art.gd

### Community 9 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.32
Nodes (18): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+10 more)

### Community 10 - "Core, Orquestração e Persistência"
Cohesion: 0.12
Nodes (20): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+12 more)

### Community 11 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.24
Nodes (10): progression.gd (scripts/core), signal progression.profile_saved, test:abilities_chances, test:density, test:infinite_deployables, test:menu_preview, test:smoke, test:spacecoin_prestige (+2 more)

### Community 12 - "Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)"
Cohesion: 0.40
Nodes (5): economy.gd (scripts/core), planet_encounters.gd (scripts/world), test:economy, test:neptune, test:route_contracts

## Knowledge Gaps
- **21 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+16 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 31 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Combate, Jogador, Inimigos e Armas`, `Cenas de Interface`, `Cenas de Arenas (Campanha)`, `Marte Experimental, Cânion e Dungeons`, `Planetas, Arenas e Terrenos`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`, `Core, Orquestração e Persistência (progression)`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.296) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _21 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Estação Última Órbita, Robôs e Fabricação` be split into smaller, more focused modules?**
  _Cohesion score 0.11962833914053426 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Cenas de Arenas (Campanha)` to `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Combate, Jogador, Inimigos e Armas`, `Cenas de Interface`, `Suíte de Testes Headless`, `Marte Experimental, Cânion e Dungeons`, `Planetas, Arenas e Terrenos`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`, `Core, Orquestração e Persistência (progression)`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.194) - this node is a cross-community bridge._
- **Should `Ferramentas de Automação e Build` be split into smaller, more focused modules?**
  _Cohesion score 0.06756756756756757 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Estação Última Órbita, Robôs e Fabricação`, `Cenas de Arenas (Campanha)`, `Planetas, Arenas e Terrenos`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.113) - this node is a cross-community bridge._