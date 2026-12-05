# Core, Orquestração e Persistência

> 20 nodes · cohesion 0.13

## Key Concepts

- **Domínio: scripts/core (Orquestração & Saves)** (15 connections) — `scripts/core/game.gd`
- **user_settings.gd (scripts/core)** (10 connections) — `scripts/core/user_settings.gd`
- **docs/SALVAMENTO_SEGURO.md** (7 connections) — `docs/SALVAMENTO_SEGURO.md`
- **Persistência Atômica & Rollback (.tmp, .bak, SHA-256)** (6 connections) — `docs/SALVAMENTO_SEGURO.md`
- **game_cursor.gd (scripts/core)** (5 connections) — `scripts/core/game_cursor.gd`
- **menu_visuals.gd (scripts/ui)** (5 connections) — `scripts/ui/menu_visuals.gd`
- **test:save_safety** (5 connections) — `tests/save_safety.gd`
- **tool:record_showcase.gd** (5 connections) — `tools/record_showcase.gd`
- **performance_recorder.gd (scripts/core)** (4 connections) — `scripts/core/performance_recorder.gd`
- **permanent_catalogs.gd (scripts/core)** (4 connections) — `scripts/core/permanent_catalogs.gd`
- **profile_store.gd (scripts/core)** (4 connections) — `scripts/core/profile_store.gd`
- **save_status.gd (scripts/core)** (4 connections) — `scripts/core/save_status.gd`
- **test:interface_settings** (4 connections) — `tests/interface_settings.gd`
- **test:verify_p2_comfort** (4 connections) — `tests/verify_p2_comfort.gd`
- **game_audio.gd (scripts/core)** (3 connections) — `scripts/core/game_audio.gd`
- **game_controls.gd (scripts/core)** (3 connections) — `scripts/core/game_controls.gd`
- **run_rewards.gd (scripts/core)** (3 connections) — `scripts/core/run_rewards.gd`
- **cursor_invert.gdshader (scripts/ui)** (3 connections) — `scripts/ui/cursor_invert.gdshader`
- **test:performance_recorder** (3 connections) — `tests/performance_recorder.gd`
- **run_contracts.gd (scripts/core)** (2 connections) — `scripts/core/run_contracts.gd`

## Relationships

- [Cenas de Arenas (Campanha)](Cenas_de_Arenas_Campanha.md) (10 shared connections)
- [Suíte de Testes Headless](Suíte_de_Testes_Headless.md) (10 shared connections)
- [Core, Orquestração e Persistência (progression)](Core,_Orquestração_e_Persistência_progression.md) (8 shared connections)
- [Governança, Lore e Auditoria de Entrega (17/12)](Governança,_Lore_e_Auditoria_de_Entrega_17-12.md) (7 shared connections)
- [HUD, Menus e Interfaces](HUD,_Menus_e_Interfaces.md) (5 shared connections)
- [Marte Experimental, Cânion e Dungeons](Marte_Experimental,_Cânion_e_Dungeons.md) (3 shared connections)
- [Combate, Jogador, Inimigos e Armas (docs/HISTORICO_IMPLEMENTACAO.md)](Combate,_Jogador,_Inimigos_e_Armas_docs-HISTORICO_IMPLEMENTACAO.md.md) (2 shared connections)
- [Estação Última Órbita, Robôs e Fabricação](Estação_Última_Órbita,_Robôs_e_Fabricação.md) (2 shared connections)
- [Governança, Lore e Auditoria de Entrega (17/12) (docs/GUIA_DA_JAM.md)](Governança,_Lore_e_Auditoria_de_Entrega_17-12_docs-GUIA_DA_JAM.md.md) (1 shared connections)
- [Ferramentas de Automação e Build](Ferramentas_de_Automação_e_Build.md) (1 shared connections)

## Source Files

- `docs/SALVAMENTO_SEGURO.md`
- `scripts/core/game.gd`
- `scripts/core/game_audio.gd`
- `scripts/core/game_controls.gd`
- `scripts/core/game_cursor.gd`
- `scripts/core/performance_recorder.gd`
- `scripts/core/permanent_catalogs.gd`
- `scripts/core/profile_store.gd`
- `scripts/core/run_contracts.gd`
- `scripts/core/run_rewards.gd`
- `scripts/core/save_status.gd`
- `scripts/core/user_settings.gd`
- `scripts/ui/cursor_invert.gdshader`
- `scripts/ui/menu_visuals.gd`
- `tests/interface_settings.gd`
- `tests/performance_recorder.gd`
- `tests/save_safety.gd`
- `tests/verify_p2_comfort.gd`
- `tools/record_showcase.gd`

## Audit Trail

- EXTRACTED: 67 (91%)
- INFERRED: 7 (9%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*