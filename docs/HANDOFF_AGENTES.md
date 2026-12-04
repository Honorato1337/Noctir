# Handoff entre Agentes — One More Orbit

Quadro vivo de coordenação entre **Antigravity** e **Codex** durante a fase de incubação (prazo final: **17/12/2026**, feature freeze: **11/12/2026**).

**Como usar este arquivo:**
1. Ao iniciar uma tarefa, mova-a de **BACKLOG** para **EM ANDAMENTO**, informando agente, branch e data.
2. Ao concluir a implementação + testes headless, mova para **EM REVISÃO** e preencha o bloco de **Passagem de Bastão**.
3. Após revisão cruzada e merge na `main`, mova para **CONCLUÍDO** com o hash do commit.

---

## EM ANDAMENTO

*(Nenhuma tarefa em execução no momento — próxima pronta para o Codex: `TASK-003`.)*

---

## EM REVISÃO

*(Nenhuma tarefa aguardando revisão cruzada no momento.)*

---

## BACKLOG PRIORIZADO

### `TASK-003` — Alinhar diálogos da Estação Última Órbita (`ANDR-É`, `M-8`, `ZÉ-K`) com `docs/LORE.md`
- **Responsável sugerido:** Codex (`Principal / medium`) · Branch sugerida: `codex/dialogos-estacao-lore`
- **Diagnóstico detalhado:** ver Seção 4.2 de `docs/ANALISE_COMPLETA_INCUBACAO.md` (`graphify explain "TASK-003"`).
- **Escopo:**
  1. Enriquecer falas de `ANDR-É`, `M-8` e `ZÉ-K` em `scripts/station/station_services.gd`, `scripts/station/station_dialogue.gd` e `scripts/station/station.gd` (incluindo presença/voz de `ANDR-É` na Bancada/Oficina e atualização dos 3 `DOCUMENTS` de `scripts/combat/loot_system.gd` que ainda citam loop temporal) com referências sutis à lore oficial (`docs/LORE.md`: origem sob o gelo de Urano, Missão Horizonte, +60 anos em suspensão, Marte biológico, Júpiter biomecânico, Netuno híbrido/governo de Urano, sinal do Nexo e ruído distante da resistência na Terra), seguindo a sequência **Marte → Júpiter → Netuno → Nexo**.
  2. Preservar a personalidade de cada robô definida em `docs/ESTACAO.md` e `docs/LORE.md` (Seção 6), sem letras de músicas existentes e mantendo o sorteio sem repetição consecutiva do ZÉ-K.
- **Critérios de aceite:** `smoke.gd`, `station.gd`, `station_expansion.gd` e `performance_budget.gd` passando em `godot --headless`; textos revisados contra `docs/LORE.md` e `python3 tools/update_graphify.py` executado ao final.

### `TASK-004` — Integrar páginas finais de HQ (`assets/cutscenes/cs01..cs09/p1.png` e `p2.png`) + `docs/ROTEIRO_CUTSCENES.md`
- **Responsável sugerido:** Codex (`Mini / low`) + validação visual · Branch: `codex/cutscenes-artes`
- **Escopo:**
  1. Copiar `Roteiro_das_Cutscenes.md` integral para `docs/ROTEIRO_CUTSCENES.md` assim que entregue.
  2. Adicionar os PNGs finais enviados pelo time de design em `assets/cutscenes/cs01/` .. `cs09/` (`p1.png`, `p2.png`), verificar importação pixel art (`filter=nearest`) e enquadramento em `1152×720` e `1920×1080`.
  3. Validar fallback intacto para quaisquer páginas ainda pendentes.

### `TASK-005` — Polimento pré-Feature Freeze (11/12/2026) & QA ponta a ponta
- **Responsável sugerido:** Codex (`Principal / medium`) + Antigravity (`Pro`) revisão · Branch: `codex/polimento-incubacao`
- **Diagnóstico detalhado:** ver Seções 3.2 e 5 de `docs/ANALISE_COMPLETA_INCUBACAO.md` (`graphify explain "TASK-005"`).
- **Escopo:**
  1. Corrigir os ajustes pendentes mapeados na auditoria: slots cheios no rádio em modo dev (`tests/open_expedition.gd`), alvo inicial 20 vs. 24 no cânion (`tests/loop_director.gd`) e sequência pausa/cutscene/touch em `tests/platform_controls.gd`.
  2. Playtest completo: Novo Save → CS1/CS2 → Estação → Marte → Júpiter → Netuno → Nexo → Vitória + Plutão.
  3. Definir e alinhar tipografia (`PixelifySans` atual em `ui_theme.tres` vs. `w95fa` / `after_burner_neue` do `AGENTS.md`), áudio, transições de cena e orçamento de desempenho (`performance_budget.gd`).
  4. Garantir que a Área Teste (1000×) permaneça isolada de desenvolvedor e que `scripts/core/game.gd` não receba novas responsabilidades.

### `TASK-006` — Builds finais (EXE / AppImage / APK), mídia atualizada e entrega da incubação (17/12/2026)
- **Responsável sugerido:** Codex (`Principal / medium`) + Humano · Branch: `codex/release-incubacao`
- **Escopo:**
  1. Atualizar versão em `project.godot` (ex.: `0.4.0`), rodar `tools/bake_runtime_art.gd` se houve mudança de arte-fonte.
  2. Exportar e verificar Windows EXE, Linux AppImage/`tar.gz` e Android APK (com keystore se disponível; documentar assinatura caso nova).
  3. Regenerar galeria (`tools/capture_gallery.gd`, `tools/capture_station.gd`) e alinhar `README.md` / `docs/EXPORTACAO.md` / pitch de encerramento.

---

## CONCLUÍDO

### `TASK-002B` — Reorganização Estrutural de Pastas (`scripts/`, `assets/`, `docs/`) + Integração Graphify
- **Agente:** Antigravity · **Data:** 03/12/2026 · **Branch:** `agy/reorganizacao-graphify`
- **Resumo do que foi feito:**
  - Removidos arquivos órfãos/duplicados (`docs/project.godot`, `.gitignore.txt`, `sobre.txt`).
  - Pastas de mídia unificadas: `asssets/astronauta/` → `assets/actors/astronauta/` e `musica/` → `assets/audio/menu/`.
  - `docs/` limpa: 66 imagens soltas movidas para `docs/media/previews/`, 11 relatórios antigos arquivados em `docs/historico/` e adicionado `docs/.gdignore`.
  - Todos os 86 scripts GDScript (+ `cursor_invert.gdshader`) organizados em 7 domínios sob `scripts/` (`core/`, `combat/`, `world/`, `station/`, `expedition/`, `narrative/`, `ui/`), com 100% das referências `res://` atualizadas em cenas, recursos, testes, ferramentas e docs.
  - Integração **Graphify** configurada (`.graphifyrc`, `.graphifyignore`, `.agents/rules/graphify.md`, `AGENTS.md` e `tools/update_graphify.py`), gerando `graphify-out/` (`graph.json`, `GRAPH_REPORT.md`, `graph.html` e `wiki/index.md` com 291 nós, 941 conexões e 0 links órfãos).
- **Validação:** 27 suítes aprovadas com 0 falhas em `godot --headless` (`smoke`, `station`, `station_expansion`, `station_visual`, `performance_budget`, `cutscenes`, `terrain_art`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `mars_experimental`, `progression`, `save_safety`, `training_session`, `loop_crafting`, `loop_dungeons`, `loop_presentation`, `loop_rewards`, `mars_colony`, `canyon_layout`, `canyon_guidance`, `shotgun`, `hud_inventory`, `difficulty`, `safe_collection`, `interface_settings`, `spacecoin_prestige`).

### `TASK-002` — Alinhar ordem da campanha (`Marte → Júpiter → Netuno → Nexo`) e integrar novos tilesets autorais dos planetas
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `ed5d389`, `f6f6f4b`, `354ac22`
- **Arquivos criados/alterados:**
  - `scripts/world/planets.gd`, `scripts/world/planet_terrain.gd`, `scripts/core/game.gd`, `scripts/world/destination_art.gd`, `scripts/world/arena_layout.gd`, `scripts/world/arena_weather.gd`, `scripts/narrative/cutscene_player.gd`, `scripts/combat/enemy.gd`, `scripts/world/planet_encounters.gd`, `scripts/combat/player.gd`, `scripts/station/station.gd`, `scripts/station/station_services.gd`, `scripts/ui/travel_screen.gd`
  - `assets/environment/planet_tiles/*.png` (+ `.import`), cenas de arena (`scenes/world/*.tscn`, `scenes/ui/test_arena_menu.tscn`), testes (`tests/*.gd`) e docs (`README.md`, `docs/ARENAS.md`, `docs/ESTACAO.md`, `docs/CONTINUAR_EM_OUTRO_PC.md`).
- **Validação:** 12 suítes headless aprovadas com 0 falhas (`smoke`, `station`, `station_expansion`, `performance_budget`, `cutscenes`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `difficulty`, `safe_collection`, `terrain_art`, `shotgun`).

### `TASK-001` — Implementar `CutscenePlayer`, triggers das 9 cutscenes e persistência `seen_cutscenes`
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `1adb0b2`, `0dfe448`
- **Arquivos criados/alterados:**
  - `scenes/ui/cutscene_player.tscn`, `scripts/narrative/cutscene_player.gd`, `tests/cutscenes.gd` (+ `.uid`)
  - `scenes/main.tscn`, `scripts/core/game.gd` (+3 linhas apenas), `scripts/core/game_cursor.gd`, `scripts/core/progression.gd`
- **Validação:** `smoke.gd`, `station.gd`, `station_expansion.gd`, `performance_budget.gd`, `progression.gd`, `spacecoin_prestige.gd` e `cutscenes.gd` (78 verificações, 0 falhas).

### `TASK-000` — Infraestrutura Antigravity ↔ Codex + Bíblia Narrativa + `scripts/narrative/cutscene_catalog.gd`
- **Agente:** Antigravity (`Pro`) · **Data:** 26/11/2026
- **Arquivos criados:**
  - `AGENTS.md`
  - `docs/HANDOFF_AGENTES.md`
  - `docs/INCUBACAO_ROADMAP.md`
  - `docs/LORE.md`
  - `scripts/narrative/cutscene_catalog.gd`
- **Observações:**
  - `Roteiro_das_Cutscenes.md` não estava anexado no ambiente; pendente cópia manual/anexo para `docs/ROTEIRO_CUTSCENES.md` (rastreado em `TASK-004`).
  - `godot` não está instalado nesta VM; a validação sintática/headless de `scripts/narrative/cutscene_catalog.gd` deve ser executada no PC local pelo Codex logo no início da `TASK-001`.

---

## Template de Passagem de Bastão (copiar e preencher)

```markdown
### [HANDOFF] TASK-XXX — <Título curto>
- **Data:** YYYY-MM-DD
- **De:** <Antigravity / Codex> (**Modelo/Nível**) → **Para:** <Codex / Antigravity> (**Modelo/Nível**)
- **Branch:** `<agy|codex>/<tema>` (base: `main` @ `<commit>`)
- **Resumo do que foi feito:**
  - ...
- **Arquivos criados/alterados:**
  - `caminho/arquivo`
- **Validações executadas:**
  - [ ] `godot --headless --path . --script res://tests/smoke.gd`
  - [ ] `godot --headless --path . --script res://tests/station.gd`
  - [ ] `godot --headless --path . --script res://tests/station_expansion.gd`
  - [ ] `godot --headless --path . --script res://tests/performance_budget.gd`
  - [ ] Outros testes: `<listar>`
- **Riscos / Pontos de atenção para o revisor:**
  - ...
- **Próximo passo esperado:**
  - ...
```
