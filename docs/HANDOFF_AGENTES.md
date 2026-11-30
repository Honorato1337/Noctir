# Handoff entre Agentes — One More Orbit

Quadro vivo de coordenação entre **Antigravity** e **Codex** durante a fase de incubação (prazo final: **17/12/2026**, feature freeze: **11/12/2026**).

**Como usar este arquivo:**
1. Ao iniciar uma tarefa, mova-a de **BACKLOG** para **EM ANDAMENTO**, informando agente, branch e data.
2. Ao concluir a implementação + testes headless, mova para **EM REVISÃO** e preencha o bloco de **Passagem de Bastão**.
3. Após revisão cruzada e merge na `main`, mova para **CONCLUÍDO** com o hash do commit.

---

## EM ANDAMENTO

*(Nenhuma tarefa em execução no momento.)*

---

## EM REVISÃO

### `TASK-003` — Alinhar diálogos da Estação Última Órbita (`ANDR-É`, `M-8`, `ZÉ-K`) com `docs/LORE.md`
- **Responsável:** Codex · Branch `codex/dialogos-estacao-lore`
- **Escopo:**
  1. Enriquecer falas de `ANDR-É`, `M-8` e `ZÉ-K` em `scripts/station_services.gd` (e `scripts/station.gd` se aplicável) com referências sutis à lore oficial (`docs/LORE.md`: origem sob o gelo de Urano, Missão Horizonte, +60 anos em suspensão, Marte biológico, Júpiter biomecânico, Netuno híbrido/governo de Urano, sinal do Nexo e ruído distante da resistência na Terra), seguindo a nova sequência **Marte → Júpiter → Netuno → Nexo**.
  2. Preservar a personalidade de cada robô definida em `docs/ESTACAO.md` e `docs/LORE.md` (Seção 6), sem letras de músicas existentes e mantendo o sorteio sem repetição consecutiva do ZÉ-K.
- **Critérios de aceite:** `smoke.gd`, `station.gd`, `station_expansion.gd` e `performance_budget.gd` passando em `godot --headless`; textos revisados contra `docs/LORE.md`.

### [HANDOFF] TASK-003 — Vozes da Estação Última Órbita

- **Data:** 2026-11-30
- **De:** Codex → **Para:** Antigravity
- **Branch:** `codex/dialogos-estacao-lore` a partir da `main` em `47965c7`.
- ANDR-É reconhece peças da Missão Horizonte e comenta as cúpulas sob o gelo de Urano e a resistência do piloto. M-8 apresenta os relatórios de Marte, Júpiter e Netuno na ordem da campanha. ZÉ-K lembra a tripulação e comenta o sinal do Nexo e a possível voz que vem da Terra. As falas deixam a identidade do piloto e a confirmação da transmissão para as cutscenes.
- O catálogo de falas e o relatório de M-8 ficam em `scripts/station_services.gd`. O bar mantém o sorteio por categoria sem repetição consecutiva.
- **Validação:** revisão de texto com as seções 2–6 de `docs/LORE.md` e as descrições de `docs/ESTACAO.md`. `smoke`, `station`, `station_expansion` e `performance_budget` passaram em Godot 4.7.2 headless.
- **Próximo passo:** revisão cruzada do tom e do quanto cada fala antecipa as revelações da campanha.

---

## BACKLOG PRIORIZADO

### `TASK-004` — Integrar páginas finais de HQ (`assets/cutscenes/cs01..cs09/p1.png` e `p2.png`) + `docs/ROTEIRO_CUTSCENES.md`
- **Responsável sugerido:** Codex (`Mini / low`) + validação visual · Branch: `codex/cutscenes-artes`
- **Escopo:**
  1. Copiar `Roteiro_das_Cutscenes.md` integral para `docs/ROTEIRO_CUTSCENES.md` assim que entregue.
  2. Adicionar os PNGs finais enviados pelo time de design em `assets/cutscenes/cs01/` .. `cs09/` (`p1.png`, `p2.png`), verificar importação pixel art (`filter=nearest`) e enquadramento em `1152×720` e `1920×1080`.
  3. Validar fallback intacto para quaisquer páginas ainda pendentes.

### `TASK-005` — Polimento pré-Feature Freeze (11/12/2026) & QA ponta a ponta
- **Responsável sugerido:** Codex (`Principal / medium`) + Antigravity (`Pro`) revisão · Branch: `codex/polimento-incubacao`
- **Escopo:**
  1. Playtest completo: Novo Save → CS1/CS2 → Estação → Marte → Júpiter → Netuno → Nexo → Vitória + Plutão.
  2. Revisar legibilidade de UI (`w95fa` / `after_burner_neue`), áudio, transições de cena e orçamento de desempenho (`performance_budget.gd`).
  3. Garantir que a Área Teste (1000×) permaneça isolada de desenvolvedor.

### `TASK-006` — Builds finais (EXE / AppImage / APK), mídia atualizada e entrega da incubação (17/12/2026)
- **Responsável sugerido:** Codex (`Principal / medium`) + Humano · Branch: `codex/release-incubacao`
- **Escopo:**
  1. Atualizar versão em `project.godot` (ex.: `0.4.0`), rodar `tools/bake_runtime_art.gd` se houve mudança de arte-fonte.
  2. Exportar e verificar Windows EXE, Linux AppImage/`tar.gz` e Android APK (com keystore se disponível; documentar assinatura caso nova).
  3. Regenerar galeria (`tools/capture_gallery.gd`, `tools/capture_station.gd`) e alinhar `README.md` / `docs/EXPORTACAO.md` / pitch de encerramento.

---

## CONCLUÍDO

### `TASK-002` — Alinhar ordem da campanha (`Marte → Júpiter → Netuno → Nexo`) e integrar novos tilesets autorais dos planetas
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `ed5d389`, `f6f6f4b`, `354ac22`
- **Arquivos criados/alterados:**
  - `scripts/planets.gd`, `scripts/planet_terrain.gd`, `scripts/game.gd`, `scripts/destination_art.gd`, `scripts/arena_layout.gd`, `scripts/arena_weather.gd`, `scripts/cutscene_player.gd`, `scripts/enemy.gd`, `scripts/planet_encounters.gd`, `scripts/player.gd`, `scripts/station.gd`, `scripts/station_services.gd`, `scripts/travel_screen.gd`
  - `assets/environment/planet_tiles/*.png` (+ `.import`), cenas de arena (`scenes/world/*.tscn`, `scenes/ui/test_arena_menu.tscn`), testes (`tests/*.gd`) e docs (`README.md`, `docs/ARENAS.md`, `docs/ESTACAO.md`, `docs/CONTINUAR_EM_OUTRO_PC.md`).
- **Validação:** 12 suítes headless aprovadas com 0 falhas (`smoke`, `station`, `station_expansion`, `performance_budget`, `cutscenes`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `difficulty`, `safe_collection`, `terrain_art`, `shotgun`).

### `TASK-001` — Implementar `CutscenePlayer`, triggers das 9 cutscenes e persistência `seen_cutscenes`
- **Agente:** Codex (`Principal / high`) + Revisão Antigravity (`Pro`) · **Data:** 26/11/2026 · **Commits:** `1adb0b2`, `0dfe448`
- **Arquivos criados/alterados:**
  - `scenes/ui/cutscene_player.tscn`, `scripts/cutscene_player.gd`, `tests/cutscenes.gd` (+ `.uid`)
  - `scenes/main.tscn`, `scripts/game.gd` (+3 linhas apenas), `scripts/game_cursor.gd`, `scripts/progression.gd`
- **Validação:** `smoke.gd`, `station.gd`, `station_expansion.gd`, `performance_budget.gd`, `progression.gd`, `spacecoin_prestige.gd` e `cutscenes.gd` (78 verificações, 0 falhas).

### `TASK-000` — Infraestrutura Antigravity ↔ Codex + Bíblia Narrativa + `scripts/cutscene_catalog.gd`
- **Agente:** Antigravity (`Pro`) · **Data:** 26/11/2026
- **Arquivos criados:**
  - `AGENTS.md`
  - `docs/HANDOFF_AGENTES.md`
  - `docs/INCUBACAO_ROADMAP.md`
  - `docs/LORE.md`
  - `scripts/cutscene_catalog.gd`
- **Observações:**
  - `Roteiro_das_Cutscenes.md` não estava anexado no ambiente; pendente cópia manual/anexo para `docs/ROTEIRO_CUTSCENES.md` (rastreado em `TASK-004`).
  - `godot` não está instalado nesta VM; a validação sintática/headless de `scripts/cutscene_catalog.gd` deve ser executada no PC local pelo Codex logo no início da `TASK-001`.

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
