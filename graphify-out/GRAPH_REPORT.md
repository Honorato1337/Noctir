# Graph Report - Noctir-main  (2026-12-03)

## Corpus Check
- 299 files · ~143,423 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 4, .woff 1, .woff2 1)

## Summary
- 322 nodes · 1160 edges · 14 communities
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `dbf20f4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estação Última Órbita, Robôs e Fabricação
- Ferramentas de Automação e Build
- Marte Experimental, Cânion e Dungeons
- Cenas de Interface
- Cenas de Arenas (Campanha)
- Suíte de Testes Headless
- Cutscenes HQ e Arco Narrativo
- Core, Orquestração e Persistência
- Governança, Lore e Auditoria de Entrega (17/12)
- Governança, Lore e Auditoria de Entrega (17/12) (AGENTS.md)
- Planetas, Arenas e Terrenos
- Cenas de Atores
- Combate, Jogador, Inimigos e Armas
- Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 105 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 66 edges
4. `progression.gd (scripts/core)` - 42 edges
5. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 33 edges
6. `Domínio: tools/ (Automação, Captura & Exportação)` - 31 edges
7. `station_services.gd (scripts/station)` - 22 edges
8. `arena_layout.gd (scripts/world)` - 21 edges
9. `planet_terrain.gd (scripts/world)` - 19 edges
10. `Domínio: scripts/expedition (Marte Experimental & Cânion)` - 19 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd
- `Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz)` --implemented_by--> `projectile.gd (scripts/combat)`  [INFERRED]
  docs/PERFORMANCE.md → scripts/combat/projectile.gd

## Import Cycles
- None detected.

## Communities (14 total, 0 thin omitted)

### Community 0 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.10
Nodes (46): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/combat (Combate, Atores & Armas), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), deployables.gd (scripts/combat) (+38 more)

### Community 1 - "Ferramentas de Automação e Build"
Cohesion: 0.06
Nodes (31): Domínio: tools/ (Automação, Captura & Exportação), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), survival.gd (scripts/combat), pluto_terrain.gd (scripts/world), test:pluto_survival, test:survival, tool:capture_gallery.gd, tool:capture_item_shop.gd (+23 more)

### Community 2 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.13
Nodes (28): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition), canyon_routes.gd (scripts/expedition), dungeon_entrance_art.gd (scripts/expedition) (+20 more)

### Community 3 - "Cenas de Interface"
Cohesion: 0.14
Nodes (27): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), player.tscn (scenes/actors), controls.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+19 more)

### Community 4 - "Cenas de Arenas (Campanha)"
Cohesion: 0.23
Nodes (30): Domínio: scenes/world (Cenas de Arenas e Estação), Domínio: scripts/world (Planetas, Arenas & Clima), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world) (+22 more)

### Community 5 - "Suíte de Testes Headless"
Cohesion: 0.15
Nodes (25): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:directional_animation, test:echo_projectile_cap (+17 more)

### Community 6 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.34
Nodes (17): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+9 more)

### Community 7 - "Core, Orquestração e Persistência"
Cohesion: 0.12
Nodes (20): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), developer_session.gd (scripts/core), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core) (+12 more)

### Community 8 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.16
Nodes (7): Domínio: docs/ (Arquitetura, Performance & Lore), test:infinite_deployables, test:menu_preview, test:planet_mechanics, test:rebalance, test:smoke, test:spacecoin_prestige

### Community 9 - "Governança, Lore e Auditoria de Entrega (17/12) (AGENTS.md)"
Cohesion: 0.24
Nodes (10): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), combat_fx.gd (scripts/combat), test:abilities_chances, test:difficulty, test:jupiter_boss_art, test:mobile_optimization, test:performance_budget, test:safe_collection (+2 more)

### Community 10 - "Planetas, Arenas e Terrenos"
Cohesion: 0.19
Nodes (13): travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), mars_colony.gd (scripts/expedition), station_visuals.gd (scripts/station), travel_screen.gd (scripts/ui), arena_weather.gd (scripts/world), expedition_vehicles.gd (scripts/world) (+5 more)

### Community 11 - "Cenas de Atores"
Cohesion: 0.25
Nodes (7): Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), projectile.tscn (scenes/actors), projectile.gd (scripts/combat), test:astronaut_animation, test:enemy_art, test:weapon_music

### Community 12 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.67
Nodes (6): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat)

### Community 13 - "Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)"
Cohesion: 0.33
Nodes (6): economy.gd (scripts/core), planet_encounters.gd (scripts/world), test:density, test:economy, test:neptune, test:route_contracts

## Knowledge Gaps
- **19 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+14 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 25 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Interface`, `Cenas de Arenas (Campanha)`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Governança, Lore e Auditoria de Entrega (17/12) (AGENTS.md)`, `Planetas, Arenas e Terrenos`, `Cenas de Atores`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.313) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _19 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Estação Última Órbita, Robôs e Fabricação` be split into smaller, more focused modules?**
  _Cohesion score 0.09577677224736049 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Cenas de Arenas (Campanha)` to `Estação Última Órbita, Robôs e Fabricação`, `Ferramentas de Automação e Build`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Interface`, `Suíte de Testes Headless`, `Cutscenes HQ e Arco Narrativo`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Governança, Lore e Auditoria de Entrega (17/12) (AGENTS.md)`, `Planetas, Arenas e Terrenos`, `Cenas de Atores`, `Core, Orquestração e Persistência (docs/COMBATE_E_LOJA.md)`?**
  _High betweenness centrality (0.208) - this node is a cross-community bridge._
- **Should `Ferramentas de Automação e Build` be split into smaller, more focused modules?**
  _Cohesion score 0.06050420168067227 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Estação Última Órbita, Robôs e Fabricação`, `Governança, Lore e Auditoria de Entrega (17/12) (AGENTS.md)`, `Cenas de Arenas (Campanha)`, `Core, Orquestração e Persistência`?**
  _High betweenness centrality (0.107) - this node is a cross-community bridge._