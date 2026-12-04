# Graph Report - Noctir-main  (2026-12-03)

## Corpus Check
- 301 files · ~146,036 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 324 nodes · 1167 edges · 15 communities
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b7b5933`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estação Última Órbita, Robôs e Fabricação
- Marte Experimental, Cânion e Dungeons
- Cenas de Interface
- Ferramentas de Automação e Build
- Cenas de Arenas (Campanha)
- Suíte de Testes Headless
- Cutscenes HQ e Arco Narrativo
- Governança, Lore e Auditoria de Entrega (17/12)
- Planetas, Arenas e Terrenos
- Core, Orquestração e Persistência
- Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)
- Core, Orquestração e Persistência (progression)
- Cenas de Atores
- Combate, Jogador, Inimigos e Armas
- Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 105 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 66 edges
4. `progression.gd (scripts/core)` - 42 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 33 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 33 edges
7. `station_services.gd (scripts/station)` - 22 edges
8. `arena_layout.gd (scripts/world)` - 21 edges
9. `planet_terrain.gd (scripts/world)` - 19 edges
10. `Domínio: scripts/expedition (Marte Experimental & Cânion)` - 19 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz)` --implemented_by--> `combat_fx.gd (scripts/combat)`  [INFERRED]
  docs/PERFORMANCE.md → scripts/combat/combat_fx.gd
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd

## Import Cycles
- None detected.

## Communities (15 total, 0 thin omitted)

### Community 0 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.10
Nodes (43): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/combat (Combate, Atores & Armas), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), deployables.gd (scripts/combat) (+35 more)

### Community 1 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.11
Nodes (32): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition), canyon_routes.gd (scripts/expedition) (+24 more)

### Community 2 - "Cenas de Interface"
Cohesion: 0.15
Nodes (26): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui), pause_menu.tscn (scenes/ui) (+18 more)

### Community 3 - "Ferramentas de Automação e Build"
Cohesion: 0.07
Nodes (30): Domínio: tools/ (Automação, Captura & Exportação), game_cursor.gd (scripts/core), cursor_invert.gdshader (scripts/ui), tool:capture_item_shop.gd, tool:capture_mechanics.gd, tool:capture_neptune_super.gd, tool:capture_station.gd, tool:capture_station_v3.gd (+22 more)

### Community 4 - "Cenas de Arenas (Campanha)"
Cohesion: 0.32
Nodes (24): Domínio: scenes/world (Cenas de Arenas e Estação), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world) (+16 more)

### Community 5 - "Suíte de Testes Headless"
Cohesion: 0.17
Nodes (23): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:directional_animation, test:echo_projectile_cap (+15 more)

### Community 6 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.35
Nodes (18): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+10 more)

### Community 7 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.19
Nodes (11): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), test:difficulty, test:jupiter_boss_art, test:mobile_optimization, test:performance_budget, test:safe_collection, test:station, test:superboss_audio (+3 more)

### Community 8 - "Planetas, Arenas e Terrenos"
Cohesion: 0.16
Nodes (18): Domínio: scripts/world (Planetas, Arenas & Clima), travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), travel_screen.gd (scripts/ui), arena_weather.gd (scripts/world), destination_art.gd (scripts/world), expedition_vehicles.gd (scripts/world) (+10 more)

### Community 9 - "Core, Orquestração e Persistência"
Cohesion: 0.13
Nodes (18): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), developer_session.gd (scripts/core), game_audio.gd (scripts/core), game_controls.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+10 more)

### Community 10 - "Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)"
Cohesion: 0.16
Nodes (4): Domínio: docs/ (Arquitetura, Performance & Lore), combat_fx.gd (scripts/combat), test:planet_mechanics, test:rebalance

### Community 11 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.25
Nodes (9): progression.gd (scripts/core), signal progression.profile_saved, test:abilities_chances, test:density, test:infinite_deployables, test:loop_rewards, test:menu_preview, test:runtime_benchmark (+1 more)

### Community 12 - "Cenas de Atores"
Cohesion: 0.22
Nodes (9): Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), player.tscn (scenes/actors), projectile.tscn (scenes/actors), projectile.gd (scripts/combat), test:astronaut_animation, test:enemy_art, test:smoke (+1 more)

### Community 13 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.67
Nodes (6): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat)

### Community 14 - "Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)"
Cohesion: 0.50
Nodes (4): economy.gd (scripts/core), test:economy, test:neptune, test:route_contracts

## Knowledge Gaps
- **19 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+14 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 25 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Interface`, `Ferramentas de Automação e Build`, `Cenas de Arenas (Campanha)`, `Cutscenes HQ e Arco Narrativo`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)`, `Core, Orquestração e Persistência (progression)`, `Cenas de Atores`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.311) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _19 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Estação Última Órbita, Robôs e Fabricação` be split into smaller, more focused modules?**
  _Cohesion score 0.09948979591836735 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Cenas de Arenas (Campanha)` to `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Interface`, `Ferramentas de Automação e Build`, `Suíte de Testes Headless`, `Cutscenes HQ e Arco Narrativo`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12) (docs/HISTORICO_IMPLEMENTACAO.md)`, `Core, Orquestração e Persistência (progression)`, `Cenas de Atores`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.200) - this node is a cross-community bridge._
- **Should `Marte Experimental, Cânion e Dungeons` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Planetas, Arenas e Terrenos`, `Estação Última Órbita, Robôs e Fabricação`, `Governança, Lore e Auditoria de Entrega (17/12)`?**
  _High betweenness centrality (0.107) - this node is a cross-community bridge._