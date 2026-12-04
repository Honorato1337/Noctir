# Graph Report - Noctir-main  (2026-12-04)

## Corpus Check
- 337 files · ~178,988 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 353 nodes · 1299 edges · 14 communities (13 shown, 1 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `27bdf6f`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estação Última Órbita, Robôs e Fabricação
- Marte Experimental, Cânion e Dungeons
- HUD, Menus e Interfaces
- Suíte de Testes Headless
- Cenas de Arenas (Campanha)
- Governança, Lore e Auditoria de Entrega (17/12)
- Combate, Jogador, Inimigos e Armas
- Ferramentas de Automação e Build
- Planetas, Arenas e Terrenos
- Core, Orquestração e Persistência
- Cutscenes HQ e Arco Narrativo
- Core, Orquestração e Persistência (progression)
- Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)
- Planetas, Arenas e Terrenos (docs/COMBATE_E_LOJA.md)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 111 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 85 edges
3. `game.gd (scripts/core)` - 68 edges
4. `progression.gd (scripts/core)` - 44 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 40 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 34 edges
7. `station_services.gd (scripts/station)` - 26 edges
8. `arena_layout.gd (scripts/world)` - 24 edges
9. `dual_grid_layer.gd (scripts/world)` - 20 edges
10. `Domínio: scripts/expedition (Marte Experimental & Cânion)` - 20 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: ANDR-É ausente na Estação v3, ZÉ-K na ordem antiga de planetas e DOCUMENTS de loop` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `TASK-003 (04–07/12): Alinhar Diálogos da Estação (ANDR-É, M-8, ZÉ-K) e Documentos à Lore` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd

## Import Cycles
- None detected.

## Communities (14 total, 1 thin omitted)

### Community 0 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.11
Nodes (38): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), training_session.gd (scripts/combat), weapon_catalog.gd (scripts/combat) (+30 more)

### Community 1 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.11
Nodes (33): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), loot_system.gd (scripts/combat), developer_session.gd (scripts/core), economy.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_layout.gd (scripts/expedition) (+25 more)

### Community 2 - "HUD, Menus e Interfaces"
Cohesion: 0.13
Nodes (32): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), cutscene_player.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+24 more)

### Community 3 - "Suíte de Testes Headless"
Cohesion: 0.12
Nodes (32): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:difficulty, test:directional_animation (+24 more)

### Community 4 - "Cenas de Arenas (Campanha)"
Cohesion: 0.27
Nodes (25): Domínio: scenes/world (Cenas de Arenas e Estação), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world) (+17 more)

### Community 5 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.17
Nodes (17): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), combat_fx.gd (scripts/combat), projectile.gd (scripts/combat), test:performance_budget, test:safe_collection, test:station, test:superboss_audio, tool:bake_runtime_art.gd (+9 more)

### Community 6 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.11
Nodes (25): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), Domínio: scenes/actors (Cenas de Atores), Domínio: scripts/combat (Combate, Atores & Armas), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), enemy.tscn (scenes/actors) (+17 more)

### Community 7 - "Ferramentas de Automação e Build"
Cohesion: 0.08
Nodes (24): Domínio: tools/ (Automação, Captura & Exportação), tool:capture_item_shop.gd, tool:capture_neptune_super.gd, tool:capture_station_v3.gd, tool:capture_training.gd, tool:check_pixel_font.gd, tool:codex_next.ps1, tool:compose_planet_music.py (+16 more)

### Community 8 - "Planetas, Arenas e Terrenos"
Cohesion: 0.15
Nodes (20): Domínio: scripts/world (Planetas, Arenas & Clima), travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), travel_screen.gd (scripts/ui), arena_atmosphere.gdshader (scripts/world), arena_lighting.gd (scripts/world), arena_weather.gd (scripts/world) (+12 more)

### Community 9 - "Core, Orquestração e Persistência"
Cohesion: 0.12
Nodes (20): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+12 more)

### Community 10 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.38
Nodes (16): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+8 more)

### Community 11 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.27
Nodes (8): progression.gd (scripts/core), signal progression.profile_saved, test:abilities_chances, test:infinite_deployables, test:smoke, test:spacecoin_prestige, tool:capture_mechanics.gd, tool:capture_showcase.gd

### Community 13 - "Planetas, Arenas e Terrenos (docs/COMBATE_E_LOJA.md)"
Cohesion: 0.29
Nodes (6): planet_encounters.gd (scripts/world), planets.gd (scripts/world), test:density, test:economy, test:neptune, test:route_contracts

## Knowledge Gaps
- **21 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+16 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 31 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `HUD, Menus e Interfaces`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Combate, Jogador, Inimigos e Armas`, `Ferramentas de Automação e Build`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência (progression)`, `Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)`, `Planetas, Arenas e Terrenos (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.293) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _21 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Estação Última Órbita, Robôs e Fabricação` be split into smaller, more focused modules?**
  _Cohesion score 0.11149825783972125 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `HUD, Menus e Interfaces` to `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Suíte de Testes Headless`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Combate, Jogador, Inimigos e Armas`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência (progression)`, `Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)`, `Planetas, Arenas e Terrenos (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.187) - this node is a cross-community bridge._
- **Should `Marte Experimental, Cânion e Dungeons` be split into smaller, more focused modules?**
  _Cohesion score 0.1064102564102564 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Estação Última Órbita, Robôs e Fabricação`, `Cenas de Arenas (Campanha)`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.111) - this node is a cross-community bridge._