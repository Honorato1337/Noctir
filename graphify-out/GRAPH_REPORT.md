# Graph Report - Noctir-main  (2026-12-04)

## Corpus Check
- 343 files · ~187,934 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 15 file(s) not represented in the graph (top: (none) 13, .woff 1, .woff2 1)

## Summary
- 359 nodes · 1325 edges · 14 communities
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 99 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `e0501f9`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Marte Experimental, Cânion e Dungeons
- HUD, Menus e Interfaces
- Ferramentas de Automação e Build
- Planetas, Arenas e Terrenos
- Estação Última Órbita, Robôs e Fabricação
- Suíte de Testes Headless
- Combate, Jogador, Inimigos e Armas
- Core, Orquestração e Persistência
- Governança, Lore e Auditoria de Entrega (17/12)
- Cutscenes HQ e Arco Narrativo
- Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)
- Planetas, Arenas e Terrenos (pixel_effects)
- Cenas de Atores
- Core, Orquestração e Persistência (progression)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 114 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 88 edges
3. `game.gd (scripts/core)` - 69 edges
4. `progression.gd (scripts/core)` - 44 edges
5. `Domínio: tools/ (Automação, Captura & Exportação)` - 41 edges
6. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 34 edges
7. `station_services.gd (scripts/station)` - 26 edges
8. `arena_layout.gd (scripts/world)` - 25 edges
9. `dual_grid_layer.gd (scripts/world)` - 20 edges
10. `Domínio: scripts/expedition (Marte Experimental & Cânion)` - 20 edges

## Surprising Connections (you probably didn't know these)
- `TASK-006 (15–17/12): Builds Finais (EXE, Linux AppImage, APK 0.4.0) e Galeria Oficial` --tracks_target--> `tool:export_game.py`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → tools/export_game.py
- `Achado de Auditoria: Slots cheios no Rádio Dev (open_expedition) e Alvo 20 vs 24 (loop_director)` --tracks_target--> `loot_system.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/loot_system.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd
- `Achado de Auditoria: 5 Conjuntos de Sprites Draft Ativos e APK Preset ainda em 0.3.3` --tracks_target--> `weapon_catalog.gd (scripts/combat)`  [INFERRED]
  docs/ANALISE_COMPLETA_INCUBACAO.md → scripts/combat/weapon_catalog.gd
- `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` --implemented_by--> `game.gd (scripts/core)`  [INFERRED]
  docs/LORE.md → scripts/core/game.gd

## Import Cycles
- None detected.

## Communities (14 total, 0 thin omitted)

### Community 0 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.09
Nodes (39): Marte Experimental & Cânion das Bifurcações (20 Ninhos + 3 Dungeons), Domínio: scripts/expedition (Marte Experimental & Cânion), developer_session.gd (scripts/core), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition) (+31 more)

### Community 1 - "HUD, Menus e Interfaces"
Cohesion: 0.13
Nodes (34): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), cutscene_player.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui) (+26 more)

### Community 2 - "Ferramentas de Automação e Build"
Cohesion: 0.07
Nodes (33): Domínio: tools/ (Automação, Captura & Exportação), tool:build_tilesets.gd, tool:capture_gallery.gd, tool:capture_item_shop.gd, tool:capture_neptune_super.gd, tool:capture_station_v3.gd, tool:capture_training.gd, tool:check_pixel_font.gd (+25 more)

### Community 3 - "Planetas, Arenas e Terrenos"
Cohesion: 0.22
Nodes (30): Domínio: scenes/world (Cenas de Arenas e Estação), Domínio: scripts/world (Planetas, Arenas & Clima), Planeta 2: Júpiter — Plataforma Olho da Tempestade (Arenas 5–8), Planeta 1: Marte — Colônia Ferrugem (Arenas 1–4 / Experimental), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world) (+22 more)

### Community 4 - "Estação Última Órbita, Robôs e Fabricação"
Cohesion: 0.14
Nodes (29): Domínio: scripts/station (Estação & Fabricação), Robô ANDR-É (Oficina / Bancada — pendente reativar voz na Estação v3), Robô M-8 (Armeiro / Intendente do Arsenal), Robô ZÉ-K (Bar Último Turno / Rumores e Brinde), station.tscn (scenes/world), loot_system.gd (scripts/combat), traveler_diary.gd (scripts/narrative), arsenal_panel.gd (scripts/station) (+21 more)

### Community 5 - "Suíte de Testes Headless"
Cohesion: 0.11
Nodes (34): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:abilities_chances, test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:difficulty (+26 more)

### Community 6 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.11
Nodes (26): Arsenal: 6 Classes de Armas (Pistola, Chave, Escopeta, Rifle, SMG, Metralhadora), Vilão Final (Nexo): Argos, o Olho do Caos, Boss Netuno: Cervo Abissal (+ Lanceiro Boreal), Boss Marte: Mandíbula Ferrugem (+ Devorador de Sucata), Boss Júpiter: Titã de Íons (+ Núcleo da Tormenta), Domínio: scripts/combat (Combate, Atores & Armas), Extra: Plutão — Fronteira Gelada (Sobrevivência Infinita), deployables.gd (scripts/combat) (+18 more)

### Community 7 - "Core, Orquestração e Persistência"
Cohesion: 0.12
Nodes (21): Persistência Atômica & Rollback (.tmp, .bak, SHA-256), Domínio: scripts/core (Orquestração & Saves), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), performance_recorder.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+13 more)

### Community 8 - "Governança, Lore e Auditoria de Entrega (17/12)"
Cohesion: 0.22
Nodes (5): Domínio: docs/ (Arquitetura, Performance & Lore), test:performance_budget, test:station, tool:bake_runtime_art.gd, tool:capture_station.gd

### Community 9 - "Cutscenes HQ e Arco Narrativo"
Cohesion: 0.38
Nodes (16): Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07), HQ CS01: A MISSÃO E O CHAMADO (PRÓLOGO), HQ CS02: A EMBOSCADA E O DESPERTAR (PRÓLOGO), HQ CS03: O PESADELO DE CARNE E INSETOS (ATO 1 — MARTE), HQ CS04: A CORRUPÇÃO DE METAL E GÁS (ATO 1 → ATO 2), HQ CS05: O ECO DO PASSADO (ATO 2 — JÚPITER), HQ CS06: OS PRIMITIVOS DO GELO (ATO 2 — PARTE 1 → PARTE 2), HQ CS07: O MONSTRO QUE CRIARAM (ATO 2 — NETUNO) (+8 more)

### Community 10 - "Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)"
Cohesion: 0.19
Nodes (11): Orçamento de Desempenho (600 PC / 96 Mobile Partículas & HUD 30Hz), combat_fx.gd (scripts/combat), projectile.gd (scripts/combat), economy.gd (scripts/core), planet_encounters.gd (scripts/world), planets.gd (scripts/world), test:density, test:economy (+3 more)

### Community 11 - "Planetas, Arenas e Terrenos (pixel_effects)"
Cohesion: 0.24
Nodes (10): pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), station_visuals.gd (scripts/station), arena_weather.gd (scripts/world), expedition_vehicles.gd (scripts/world), pixel_art_import.gd (scripts/world), test:art_revision_travel, test:extraction_audio_fixes (+2 more)

### Community 12 - "Cenas de Atores"
Cohesion: 0.25
Nodes (8): Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), player.tscn (scenes/actors), projectile.tscn (scenes/actors), test:astronaut_animation, test:enemy_art, test:verify_enemy_dash_smash, test:weapon_music

### Community 13 - "Core, Orquestração e Persistência (progression)"
Cohesion: 0.36
Nodes (7): progression.gd (scripts/core), signal progression.profile_saved, test:infinite_deployables, test:menu_preview, test:spacecoin_prestige, tool:capture_mechanics.gd, tool:capture_showcase.gd

## Knowledge Gaps
- **21 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+16 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 31 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Marte Experimental, Cânion e Dungeons`, `HUD, Menus e Interfaces`, `Ferramentas de Automação e Build`, `Planetas, Arenas e Terrenos`, `Estação Última Órbita, Robôs e Fabricação`, `Combate, Jogador, Inimigos e Armas`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Planetas, Arenas e Terrenos (pixel_effects)`, `Cenas de Atores`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.296) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `game.gd (scripts/core)` (e.g. with `Habilidades: Eco Temporal (5s) & Berserk (Projeto Híbrido / CS07)` and `Alerta Arquitetural: scripts/core/game.gd atingiu 2.061 linhas (congelar novas responsabilidades)`) actually correct?**
  _`game.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _21 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Marte Experimental, Cânion e Dungeons` be split into smaller, more focused modules?**
  _Cohesion score 0.09413067552602436 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `HUD, Menus e Interfaces` to `Marte Experimental, Cânion e Dungeons`, `Ferramentas de Automação e Build`, `Planetas, Arenas e Terrenos`, `Estação Última Órbita, Robôs e Fabricação`, `Suíte de Testes Headless`, `Combate, Jogador, Inimigos e Armas`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Cutscenes HQ e Arco Narrativo`, `Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)`, `Planetas, Arenas e Terrenos (pixel_effects)`, `Cenas de Atores`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.185) - this node is a cross-community bridge._
- **Should `HUD, Menus e Interfaces` be split into smaller, more focused modules?**
  _Cohesion score 0.13048780487804879 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Marte Experimental, Cânion e Dungeons`, `Estação Última Órbita, Robôs e Fabricação`, `Core, Orquestração e Persistência`, `Governança, Lore e Auditoria de Entrega (17/12)`, `Core, Orquestração e Persistência (progression)`?**
  _High betweenness centrality (0.110) - this node is a cross-community bridge._