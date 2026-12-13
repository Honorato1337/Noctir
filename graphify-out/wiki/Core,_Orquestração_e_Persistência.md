# Core, Orquestração e Persistência

> 16 nodes · cohesion 0.13

## Key Concepts

- **Domínio: scripts/core (Orquestração & Saves)** (18 connections) — `scripts/core/game.gd`
- **user_settings.gd (scripts/core)** (12 connections) — `scripts/core/user_settings.gd`
- **test:accessibility** (6 connections) — `tests/accessibility.gd`
- **permanent_catalogs.gd (scripts/core)** (5 connections) — `scripts/core/permanent_catalogs.gd`
- **save_status.gd (scripts/core)** (5 connections) — `scripts/core/save_status.gd`
- **menu_visuals.gd (scripts/ui)** (5 connections) — `scripts/ui/menu_visuals.gd`
- **game_controls.gd (scripts/core)** (4 connections) — `scripts/core/game_controls.gd`
- **performance_recorder.gd (scripts/core)** (4 connections) — `scripts/core/performance_recorder.gd`
- **test:interface_settings** (4 connections) — `tests/interface_settings.gd`
- **test:verify_p2_comfort** (4 connections) — `tests/verify_p2_comfort.gd`
- **game_audio.gd (scripts/core)** (3 connections) — `scripts/core/game_audio.gd`
- **i18n_data_ui.gd (scripts/core)** (3 connections) — `scripts/core/i18n_data_ui.gd`
- **i18n_data_world.gd (scripts/core)** (3 connections) — `scripts/core/i18n_data_world.gd`
- **run_contracts.gd (scripts/core)** (3 connections) — `scripts/core/run_contracts.gd`
- **run_rewards.gd (scripts/core)** (3 connections) — `scripts/core/run_rewards.gd`
- **test:performance_recorder** (3 connections) — `tests/performance_recorder.gd`

## Relationships

- [Suíte de Testes Headless](Suíte_de_Testes_Headless.md) (21 shared connections)
- [HUD, Menus e Interfaces](HUD,_Menus_e_Interfaces.md) (20 shared connections)
- [Core, Orquestração e Persistência (progression)](Core,_Orquestração_e_Persistência_progression.md) (5 shared connections)
- [Marte Experimental, Cânion e Dungeons](Marte_Experimental,_Cânion_e_Dungeons.md) (3 shared connections)
- [Estação Última Órbita, Robôs e Fabricação](Estação_Última_Órbita,_Robôs_e_Fabricação.md) (2 shared connections)
- [Core, Orquestração e Persistência (game_cursor)](Core,_Orquestração_e_Persistência_game_cursor.md) (1 shared connections)
- [Combate, Jogador, Inimigos e Armas](Combate,_Jogador,_Inimigos_e_Armas.md) (1 shared connections)

## Source Files

- `scripts/core/game.gd`
- `scripts/core/game_audio.gd`
- `scripts/core/game_controls.gd`
- `scripts/core/i18n_data_ui.gd`
- `scripts/core/i18n_data_world.gd`
- `scripts/core/performance_recorder.gd`
- `scripts/core/permanent_catalogs.gd`
- `scripts/core/run_contracts.gd`
- `scripts/core/run_rewards.gd`
- `scripts/core/save_status.gd`
- `scripts/core/user_settings.gd`
- `scripts/ui/menu_visuals.gd`
- `tests/accessibility.gd`
- `tests/interface_settings.gd`
- `tests/performance_recorder.gd`
- `tests/verify_p2_comfort.gd`

## Audit Trail

- EXTRACTED: 67 (97%)
- INFERRED: 2 (3%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*