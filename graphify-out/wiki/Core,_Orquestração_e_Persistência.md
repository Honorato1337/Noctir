# Core, Orquestração e Persistência

> 24 nodes · cohesion 0.13

## Key Concepts

- **progression.gd (scripts/core)** (43 connections) — `scripts/core/progression.gd`
- **Domínio: scripts/core (Orquestração & Saves)** (15 connections) — `scripts/core/game.gd`
- **user_settings.gd (scripts/core)** (10 connections) — `scripts/core/user_settings.gd`
- **docs/SALVAMENTO_SEGURO.md** (7 connections) — `docs/SALVAMENTO_SEGURO.md`
- **Persistência Atômica & Rollback (.tmp, .bak, SHA-256)** (6 connections) — `docs/SALVAMENTO_SEGURO.md`
- **test:progression** (6 connections) — `tests/progression.gd`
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
- **developer_session.gd (scripts/core)** (3 connections) — `scripts/core/developer_session.gd`
- **game_audio.gd (scripts/core)** (3 connections) — `scripts/core/game_audio.gd`
- **game_controls.gd (scripts/core)** (3 connections) — `scripts/core/game_controls.gd`
- **run_rewards.gd (scripts/core)** (3 connections) — `scripts/core/run_rewards.gd`
- **cursor_invert.gdshader (scripts/ui)** (3 connections) — `scripts/ui/cursor_invert.gdshader`
- **test:performance_recorder** (3 connections) — `tests/performance_recorder.gd`
- **run_contracts.gd (scripts/core)** (2 connections) — `scripts/core/run_contracts.gd`
- **signal progression.profile_saved** (1 connections) — `scripts/core/progression.gd`

## Relationships

- [HUD, Menus e Interfaces](HUD,_Menus_e_Interfaces.md) (20 shared connections)
- [Suíte de Testes Headless](Suíte_de_Testes_Headless.md) (14 shared connections)
- [Estação Última Órbita, Robôs e Fabricação](Estação_Última_Órbita,_Robôs_e_Fabricação.md) (9 shared connections)
- [Governança, Lore e Auditoria de Entrega (17/12)](Governança,_Lore_e_Auditoria_de_Entrega_17-12.md) (8 shared connections)
- [Ferramentas de Automação e Build (docs/HANDOFF_AGENTES.md)](Ferramentas_de_Automação_e_Build_docs-HANDOFF_AGENTES.md.md) (6 shared connections)
- [Combate, Jogador, Inimigos e Armas](Combate,_Jogador,_Inimigos_e_Armas.md) (5 shared connections)
- [Marte Experimental, Cânion e Dungeons](Marte_Experimental,_Cânion_e_Dungeons.md) (5 shared connections)
- [Combate, Jogador, Inimigos e Armas (docs/PROGRESSAO_PERMANENTE.md)](Combate,_Jogador,_Inimigos_e_Armas_docs-PROGRESSAO_PERMANENTE.md.md) (5 shared connections)
- [Cutscenes HQ e Arco Narrativo](Cutscenes_HQ_e_Arco_Narrativo.md) (3 shared connections)
- [Ferramentas de Automação e Build](Ferramentas_de_Automação_e_Build.md) (3 shared connections)
- [Planetas, Arenas e Terrenos](Planetas,_Arenas_e_Terrenos.md) (2 shared connections)

## Source Files

- `docs/SALVAMENTO_SEGURO.md`
- `scripts/core/developer_session.gd`
- `scripts/core/game.gd`
- `scripts/core/game_audio.gd`
- `scripts/core/game_controls.gd`
- `scripts/core/game_cursor.gd`
- `scripts/core/performance_recorder.gd`
- `scripts/core/permanent_catalogs.gd`
- `scripts/core/profile_store.gd`
- `scripts/core/progression.gd`
- `scripts/core/run_contracts.gd`
- `scripts/core/run_rewards.gd`
- `scripts/core/save_status.gd`
- `scripts/core/user_settings.gd`
- `scripts/ui/cursor_invert.gdshader`
- `scripts/ui/menu_visuals.gd`
- `tests/interface_settings.gd`
- `tests/performance_recorder.gd`
- `tests/progression.gd`
- `tests/save_safety.gd`

## Audit Trail

- EXTRACTED: 109 (94%)
- INFERRED: 7 (6%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*