# Graph Report - Noctir-main  (2026-12-13)

## Corpus Check
- Large corpus: 4714 files · ~654,189 words. Semantic extraction will be expensive (many Claude tokens). Consider running on a subfolder.

## Summary
- 380 nodes · 1429 edges · 15 communities (14 shown, 1 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7d9c045`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- HUD, Menus e Interfaces
- Ferramentas de Automação e Build
- Estação Última Órbita, Robôs e Fabricação
- Suíte de Testes Headless
- Marte Experimental, Cânion e Dungeons
- Cenas de Arenas (Campanha)
- Planetas, Arenas e Terrenos
- Core, Orquestração e Persistência
- Cutscenes HQ e Arco Narrativo
- Governança, Lore e Auditoria de Entrega (17/12)
- Combate, Jogador, Inimigos e Armas
- Core, Orquestração e Persistência (progression)
- Combate, Jogador, Inimigos e Armas (enemy)
- Cenas de Atores
- Governança, Lore e Auditoria de Entrega (17/12) (TASK-006)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 118 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 90 edges
3. `game.gd (scripts/core)` - 72 edges
4. `Domínio: tools/ (Automação, Captura & Exportação)` - 53 edges
5. `progression.gd (scripts/core)` - 46 edges
6. `i18n.gd (scripts/core)` - 45 edges
7. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 35 edges
8. `station_services.gd (scripts/station)` - 28 edges
9. `arena_layout.gd (scripts/world)` - 25 edges
10. `dual_grid_layer.gd (scripts/world)` - 21 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz)` --implemented_by--> `combat_fx.gd (scripts/combat)`  [INFERRED]
  docs/PERFORMANCE.md → scripts/combat/combat_fx.gd
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: ANDR-É ausente na Estação v3, ZÉ-K na ordem antiga de planetas e DOCUMENTS de loop` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd

## Import Cycles
- None detected.

## Communities (15 total, 1 thin omitted)

### Community 0 - "HUD, Menus e Interfaces"
Cohesion: 0.11
Nodes (41): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui), pause_menu.tscn (scenes/ui) (+33 more)

### Community 1 - "Ferramentas de Automação e Build"
Cohesion: 0.06
Nodes (42): Domínio: tools/ (Automação, Captura & Exportação), planet_encounters.gd (scripts/world), tool:build_station_pixel_art.py, tool:build_tilesets.gd, tool:capture_item_shop.gd, tool:capture_neptune_super.gd, tool:capture_station_v3.gd, tool:capture_training.gd (+34 more)

### Community 2 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.11
Nodes (38): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), training_session.gd (scripts/combat), weapon_catalog.gd (scripts/combat) (+30 more)

### Community 3 - "Suíte de Testes Headless"
Cohesion: 0.11
Nodes (39): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:astronaut_animation, test:bomb_falloff, test:camera_dash_mars, test:difficulty (+31 more)

### Community 4 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.11
Nodes (32): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), developer_session.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition) (+24 more)

### Community 5 - "Cenas de Arenas (Campanha)"
Cohesion: 0.31
Nodes (22): Domínio: scenes/world (Cenas de Arenas e Estação), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world), jupiter_heart.tscn (scenes/world) (+14 more)

### Community 6 - "Planetas, Arenas e Terrenos"
Cohesion: 0.12
Nodes (25): Domínio: scripts/world (Planetas, Arenas & Clima), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), pixel_effects.gd (scripts/combat), survival.gd (scripts/combat), extraction_rover.gd (scripts/expedition), arena_atmosphere.gdshader (scripts/world), arena_destructibles.gd (scripts/world), arena_lighting.gd (scripts/world) (+17 more)

### Community 7 - "Core, Orquestração e Persistência"
Cohesion: 0.11
Nodes (23): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), i18n_data_ui.gd (scripts/core), i18n_data_world.gd (scripts/core), performance_recorder.gd (scripts/core) (+15 more)

### Community 8 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.32
Nodes (19): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+11 more)

### Community 9 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.13
Nodes (7): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), Domínio: docs/ (Arquitetura, Performance & Lore), projectile.tscn (scenes/actors), projectile.gd (scripts/combat), test:performance_budget, test:station, tool:bake_runtime_art.gd

### Community 10 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.26
Nodes (12): Domínio: scripts/combat (Combate, Atores & Armas), combat_fx.gd (scripts/combat), deployables.gd (scripts/combat), hit_flash.gdshader (scripts/combat), loot_system.gd (scripts/combat), player.gd (scripts/combat), weapon_attacks.gd (scripts/combat), weapon_muzzle.gd (scripts/combat) (+4 more)

### Community 11 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.24
Nodes (10): progression.gd (scripts/core), signal progression.profile_saved, test:abilities_chances, test:density, test:infinite_deployables, test:menu_preview, test:progression, test:spacecoin_prestige (+2 more)

### Community 12 - "Combate, Jogador, Inimigos e Armas (enemy)"
Cohesion: 0.67
Nodes (6): Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat)

### Community 13 - "Cenas de Atores"
Cohesion: 0.40
Nodes (5): Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), player.tscn (scenes/actors), test:enemy_art, test:weapon_music

## Knowledge Gaps
- **28 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+23 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 38 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `HUD, Menus e Interfaces`, `Ferramentas de Automação e Build`, `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Arenas (Campanha)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Combate, Jogador, Inimigos e Armas`, `Core, Orquestração e Persistência (progression)`, `Cenas de Atores`, `Governança, Lore e Auditoria de Entrega (17/12) (TASK-006)`?**
  _High betweenness centrality (0.272) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _28 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `HUD, Menus e Interfaces` be split into smaller, more focused modules?**
  _Cohesion score 0.11224489795918367 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `HUD, Menus e Interfaces` to `Ferramentas de Automação e Build`, `Estação Última Órbita, Robôs e Fabricação`, `Suíte de Testes Headless`, `Marte Experimental, Cânion e Dungeons`, `Cenas de Arenas (Campanha)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Cutscenes HQ e Arco Narrativo`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Combate, Jogador, Inimigos e Armas`, `Core, Orquestração e Persistência (progression)`, `Cenas de Atores`?**
  _High betweenness centrality (0.166) - this node is a cross-community bridge._
- **Should `Ferramentas de Automação e Build` be split into smaller, more focused modules?**
  _Cohesion score 0.05647840531561462 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `HUD, Menus e Interfaces`, `Estação Última Órbita, Robôs e Fabricação`, `Marte Experimental, Cânion e Dungeons`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência (progression)`, `Governança, Lore e Auditoria de Entrega (17/12) (TASK-006)`?**
  _High betweenness centrality (0.140) - this node is a cross-community bridge._