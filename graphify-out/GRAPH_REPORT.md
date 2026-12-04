# Graph Report - Noctir-main  (2026-12-03)

## Corpus Check
- 298 files · ~140,748 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 6 file(s) not represented in the graph (top: (none) 4, .woff 1, .woff2 1)

## Summary
- 291 nodes · 943 edges · 14 communities (13 shown, 1 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 45 edges (avg confidence: 0.5)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7386fe7`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Core, Orquestração e Persistência
- Marte Experimental, Cânion e Dungeons
- Suíte de Testes Headless
- Estação Última Órbita e Fabricação
- Cenas de Interface
- Ferramentas de Automação e Build
- Documentação e Bíblia de Lore
- Cenas de Arenas (Campanha)
- Planetas, Arenas e Terrenos
- Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)
- Combate, Jogador, Inimigos e Armas
- Combate, Jogador, Inimigos e Armas (docs/COMBATE_E_LOJA.md)
- Cenas de Atores
- Suíte de Testes Headless (skins)

## God Nodes (most connected - your core abstractions)
1. `main.tscn (scenes)` - 104 edges
2. `Domínio: tests/ (Suíte Godot Headless)` - 80 edges
3. `game.gd (scripts/core)` - 64 edges
4. `progression.gd (scripts/core)` - 42 edges
5. `Domínio: docs/ (Arquitetura, Performance & Lore)` - 32 edges
6. `Domínio: tools/ (Automação, Captura & Exportação)` - 31 edges
7. `arena_layout.gd (scripts/world)` - 21 edges
8. `Domínio: scripts/expedition (Marte Experimental & Cânion)` - 19 edges
9. `station_services.gd (scripts/station)` - 18 edges
10. `arena_decor.gd (scripts/world)` - 17 edges

## Surprising Connections (you probably didn't know these)
- `Orçamento de Desempenho (PC & Mobile 30Hz/Partículas)` --implemented_by--> `combat_fx.gd (scripts/combat)`  [INFERRED]
  docs/PERFORMANCE.md → scripts/combat/combat_fx.gd
- `Habilidades: Eco Temporal & Berserk (Projeto Híbrido)` --implemented_by--> `player.gd (scripts/combat)`  [INFERRED]
  docs/LORE.md → scripts/combat/player.gd
- `Habilidades: Eco Temporal & Berserk (Projeto Híbrido)` --implemented_by--> `game.gd (scripts/core)`  [INFERRED]
  docs/LORE.md → scripts/core/game.gd
- `main.tscn (scenes)` --attaches_script--> `game_audio.gd (scripts/core)`  [EXTRACTED]
  scenes/main.tscn → scripts/core/game_audio.gd
- `Persistência Atômica & Rollback (profile_store / progression)` --implemented_by--> `progression.gd (scripts/core)`  [INFERRED]
  docs/SALVAMENTO_SEGURO.md → scripts/core/progression.gd

## Import Cycles
- None detected.

## Communities (14 total, 1 thin omitted)

### Community 0 - "Core, Orquestração e Persistência"
Cohesion: 0.15
Nodes (26): Cutscenes em HQ (cs01–cs09 Frente/Verso), Orçamento de Desempenho (PC & Mobile 30Hz/Partículas), Domínio: scripts/narrative (Cutscenes HQ), cutscene_player.tscn (scenes/ui), projectile.gd (scripts/combat), performance_recorder.gd (scripts/core), progression.gd (scripts/core), user_settings.gd (scripts/core) (+18 more)

### Community 1 - "Marte Experimental, Cânion e Dungeons"
Cohesion: 0.12
Nodes (29): Marte Experimental & Cânion das Bifurcações, Domínio: scripts/expedition (Marte Experimental & Cânion), mars_experimental.tscn (scenes/world), canyon_director.gd (scripts/expedition), canyon_draw_chunk.gd (scripts/expedition), canyon_guidance.gd (scripts/expedition), canyon_layout.gd (scripts/expedition), canyon_remnant.gd (scripts/expedition) (+21 more)

### Community 2 - "Suíte de Testes Headless"
Cohesion: 0.13
Nodes (29): Domínio: tests/ (Suíte Godot Headless), main.tscn (scenes), test:ability_cooldowns, test:arena_weather, test:bomb_falloff, test:camera_dash_mars, test:developer_access, test:directional_animation (+21 more)

### Community 3 - "Estação Última Órbita e Fabricação"
Cohesion: 0.16
Nodes (28): Estação Última Órbita (ANDR-É, M-8, ZÉ-K), Domínio: scripts/station (Estação & Fabricação), training_session.gd (scripts/combat), weapon_catalog.gd (scripts/combat), resource_catalog.gd (scripts/expedition), arsenal_panel.gd (scripts/station), fabrication.gd (scripts/station), fabrication_panel.gd (scripts/station) (+20 more)

### Community 4 - "Cenas de Interface"
Cohesion: 0.16
Nodes (25): Domínio: scenes/ui (Cenas de Interface), Domínio: scripts/ui (HUD, Menus & Painéis), controls.tscn (scenes/ui), death_menu.tscn (scenes/ui), difficulty_menu.tscn (scenes/ui), hud.tscn (scenes/ui), main_menu.tscn (scenes/ui), pause_menu.tscn (scenes/ui) (+17 more)

### Community 5 - "Ferramentas de Automação e Build"
Cohesion: 0.08
Nodes (25): Domínio: tools/ (Automação, Captura & Exportação), tool:capture_item_shop.gd, tool:capture_mechanics.gd, tool:capture_neptune_super.gd, tool:capture_station_v3.gd, tool:capture_training.gd, tool:check_pixel_font.gd, tool:codex_next.ps1 (+17 more)

### Community 6 - "Documentação e Bíblia de Lore"
Cohesion: 0.14
Nodes (8): Habilidades: Eco Temporal & Berserk (Projeto Híbrido), Domínio: docs/ (Arquitetura, Performance & Lore), test:infinite_deployables, test:menu_preview, test:planet_mechanics, test:shotgun, test:smoke, test:spacecoin_prestige

### Community 7 - "Cenas de Arenas (Campanha)"
Cohesion: 0.36
Nodes (21): Domínio: scenes/world (Cenas de Arenas e Estação), alien_throne.tscn (scenes/world), arena.tscn (scenes/world), endless_arena.tscn (scenes/world), jupiter_docks.tscn (scenes/world), jupiter_eye.tscn (scenes/world), jupiter_heart.tscn (scenes/world), jupiter_relays.tscn (scenes/world) (+13 more)

### Community 8 - "Planetas, Arenas e Terrenos"
Cohesion: 0.19
Nodes (19): Campanha: Marte → Júpiter → Netuno → Nexo, Domínio: scripts/world (Planetas, Arenas & Clima), travel_screen.tscn (scenes/ui), pixel_effects.gd (scripts/combat), extraction_rover.gd (scripts/expedition), travel_screen.gd (scripts/ui), arena_weather.gd (scripts/world), destination_art.gd (scripts/world) (+11 more)

### Community 9 - "Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)"
Cohesion: 0.15
Nodes (16): Persistência Atômica & Rollback (profile_store / progression), Domínio: scripts/core (Orquestração & Saves), developer_session.gd (scripts/core), game_audio.gd (scripts/core), game_controls.gd (scripts/core), game_cursor.gd (scripts/core), permanent_catalogs.gd (scripts/core), profile_store.gd (scripts/core) (+8 more)

### Community 10 - "Combate, Jogador, Inimigos e Armas"
Cohesion: 0.25
Nodes (8): Domínio: scripts/combat (Combate, Atores & Armas), combat_fx.gd (scripts/combat), enemy.gd (scripts/combat), enemy_names.gd (scripts/combat), player.gd (scripts/combat), survival.gd (scripts/combat), weapon_muzzle.gd (scripts/combat), test:rebalance

### Community 11 - "Combate, Jogador, Inimigos e Armas (docs/COMBATE_E_LOJA.md)"
Cohesion: 0.22
Nodes (10): deployables.gd (scripts/combat), loot_system.gd (scripts/combat), economy.gd (scripts/core), item_visual_category.gd (scripts/ui), planets.gd (scripts/world), test:density, test:economy, test:hud_visual (+2 more)

### Community 12 - "Cenas de Atores"
Cohesion: 0.22
Nodes (8): Domínio: scenes/actors (Cenas de Atores), enemy.tscn (scenes/actors), player.tscn (scenes/actors), projectile.tscn (scenes/actors), test:astronaut_animation, test:enemy_art, test:visual_refresh, test:weapon_music

## Knowledge Gaps
- **20 isolated node(s):** `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd`, `tool:prepare_brand_icons.gd`, `tool:prepare_menu_audio.gd` (+15 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 28 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `main.tscn (scenes)` connect `Suíte de Testes Headless` to `Core, Orquestração e Persistência`, `Marte Experimental, Cânion e Dungeons`, `Estação Última Órbita e Fabricação`, `Cenas de Interface`, `Ferramentas de Automação e Build`, `Documentação e Bíblia de Lore`, `Cenas de Arenas (Campanha)`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)`, `Combate, Jogador, Inimigos e Armas`, `Combate, Jogador, Inimigos e Armas (docs/COMBATE_E_LOJA.md)`, `Cenas de Atores`, `Suíte de Testes Headless (skins)`?**
  _High betweenness centrality (0.352) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `progression.gd (scripts/core)` (e.g. with `Cutscenes em HQ (cs01–cs09 Frente/Verso)` and `Persistência Atômica & Rollback (profile_store / progression)`) actually correct?**
  _`progression.gd (scripts/core)` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `station_robot_art.gd (scripts/station)`, `tool:check_pixel_font.gd`, `tool:prepare_alarm_audio.gd` to the rest of the system?**
  _20 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Core, Orquestração e Persistência` be split into smaller, more focused modules?**
  _Cohesion score 0.14795008912655971 - nodes in this community are weakly interconnected._
- **Why does `game.gd (scripts/core)` connect `Cenas de Arenas (Campanha)` to `Core, Orquestração e Persistência`, `Marte Experimental, Cânion e Dungeons`, `Suíte de Testes Headless`, `Estação Última Órbita e Fabricação`, `Cenas de Interface`, `Documentação e Bíblia de Lore`, `Planetas, Arenas e Terrenos`, `Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)`, `Combate, Jogador, Inimigos e Armas`, `Combate, Jogador, Inimigos e Armas (docs/COMBATE_E_LOJA.md)`, `Cenas de Atores`?**
  _High betweenness centrality (0.238) - this node is a cross-community bridge._
- **Should `Marte Experimental, Cânion e Dungeons` be split into smaller, more focused modules?**
  _Cohesion score 0.12258064516129032 - nodes in this community are weakly interconnected._
- **Why does `Domínio: tools/ (Automação, Captura & Exportação)` connect `Ferramentas de Automação e Build` to `Core, Orquestração e Persistência`, `Planetas, Arenas e Terrenos`, `Estação Última Órbita e Fabricação`, `Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)`?**
  _High betweenness centrality (0.123) - this node is a cross-community bridge._