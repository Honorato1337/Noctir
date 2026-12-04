# Core, Orquestração e Persistência (docs/SALVAMENTO_SEGURO.md)

> 17 nodes · cohesion 0.15

## Key Concepts

- **Domínio: scripts/core (Orquestração & Saves)** (15 connections) — `scripts/core/game.gd`
- **docs/SALVAMENTO_SEGURO.md** (7 connections) — `docs/SALVAMENTO_SEGURO.md`
- **Persistência Atômica & Rollback (profile_store / progression)** (6 connections) — `docs/SALVAMENTO_SEGURO.md`
- **test:progression** (6 connections) — `tests/progression.gd`
- **game_cursor.gd (scripts/core)** (5 connections) — `scripts/core/game_cursor.gd`
- **menu_visuals.gd (scripts/ui)** (5 connections) — `scripts/ui/menu_visuals.gd`
- **test:save_safety** (5 connections) — `tests/save_safety.gd`
- **tool:record_showcase.gd** (5 connections) — `tools/record_showcase.gd`
- **permanent_catalogs.gd (scripts/core)** (4 connections) — `scripts/core/permanent_catalogs.gd`
- **profile_store.gd (scripts/core)** (4 connections) — `scripts/core/profile_store.gd`
- **save_status.gd (scripts/core)** (4 connections) — `scripts/core/save_status.gd`
- **developer_session.gd (scripts/core)** (3 connections) — `scripts/core/developer_session.gd`
- **run_rewards.gd (scripts/core)** (3 connections) — `scripts/core/run_rewards.gd`
- **cursor_invert.gdshader (scripts/ui)** (3 connections) — `scripts/ui/cursor_invert.gdshader`
- **game_audio.gd (scripts/core)** (2 connections) — `scripts/core/game_audio.gd`
- **game_controls.gd (scripts/core)** (2 connections) — `scripts/core/game_controls.gd`
- **run_contracts.gd (scripts/core)** (2 connections) — `scripts/core/run_contracts.gd`

## Relationships

- [Core, Orquestração e Persistência](Core,_Orquestração_e_Persistência.md) (13 shared connections)
- [Cenas de Arenas (Campanha)](Cenas_de_Arenas_Campanha.md) (9 shared connections)
- [Suíte de Testes Headless](Suíte_de_Testes_Headless.md) (7 shared connections)
- [Cenas de Interface](Cenas_de_Interface.md) (4 shared connections)
- [Documentação e Bíblia de Lore](Documentação_e_Bíblia_de_Lore.md) (2 shared connections)
- [Marte Experimental, Cânion e Dungeons](Marte_Experimental,_Cânion_e_Dungeons.md) (2 shared connections)
- [Estação Última Órbita e Fabricação](Estação_Última_Órbita_e_Fabricação.md) (2 shared connections)
- [Combate, Jogador, Inimigos e Armas (docs/COMBATE_E_LOJA.md)](Combate,_Jogador,_Inimigos_e_Armas_docs-COMBATE_E_LOJA.md.md) (1 shared connections)
- [Ferramentas de Automação e Build](Ferramentas_de_Automação_e_Build.md) (1 shared connections)

## Source Files

- `docs/SALVAMENTO_SEGURO.md`
- `scripts/core/developer_session.gd`
- `scripts/core/game.gd`
- `scripts/core/game_audio.gd`
- `scripts/core/game_controls.gd`
- `scripts/core/game_cursor.gd`
- `scripts/core/permanent_catalogs.gd`
- `scripts/core/profile_store.gd`
- `scripts/core/run_contracts.gd`
- `scripts/core/run_rewards.gd`
- `scripts/core/save_status.gd`
- `scripts/ui/cursor_invert.gdshader`
- `scripts/ui/menu_visuals.gd`
- `tests/progression.gd`
- `tests/save_safety.gd`
- `tools/record_showcase.gd`

## Audit Trail

- EXTRACTED: 55 (90%)
- INFERRED: 6 (10%)
- AMBIGUOUS: 0 (0%)

---

*Part of the graphify knowledge wiki. See [index](index.md) to navigate.*