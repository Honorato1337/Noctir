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

### `TASK-002` — Alinhar ordem da campanha e integrar os tilesets autorais
- **Responsável:** Codex · Branch `codex/ordem-planetas-narrativa`
- **Dependência:** `TASK-001` concluída na `main`.
- **Escopo:**
  1. Reordenar a progressão planetária de `Marte (1–4) → Netuno (5–8) → Júpiter (9–12) → Nexo (13)` para **`Marte (1–4) → Júpiter (5–8) → Netuno (9–12) → Nexo (13)`** em `scripts/planets.gd`, `scripts/station.gd`, `scripts/station_services.gd`, `scripts/planet_encounters.gd` e pontos de campanha em `scripts/game.gd`.
  2. Verificar e alinhar todos os módulos que indexam planetas ou artes por ordem/kind (`scripts/destination_art.gd`, `scripts/planet_terrain.gd`, `scripts/arena_weather.gd`, `scripts/game_audio.gd`, `PORTRAITS` em `scripts/cutscene_player.gd`) para que cada planeta conserve seu visual, clima, trilha sonora e retrato corretos.
  3. **Integrar os novos tilesets autorais 160×160 (grade 5×5 de 32×32 px, conforme `assets/environment/planet_tiles/tile_grid_32x32_ref.png`) preservando as cores originais dos PNGs (SEM recolorir pelas paletas antigas de `scripts/pixel_art_import.gd`):**
     - **Marte (setor 0):** `res://assets/environment/planet_tiles/mars_tiles.png` (terracota)
     - **Júpiter (setor 1 na nova ordem):** `res://assets/environment/planet_tiles/jupiter_tiles.png` (âmbar)
     - **Netuno (setor 2 na nova ordem):** `res://assets/environment/planet_tiles/neptune_tiles.png` (verde)
     - **Nexo (setor 3):** `res://assets/environment/planet_tiles/nexo_tiles.png` (rosa/magenta)
     - Mapear as regiões da grade 5×5 (chão base, cratera 2×2 no canto superior esquerdo `0..64×0..64`, parede vertical no topo central, rocha isolada inferior esquerda e parede horizontal inferior central) em `scripts/planet_terrain.gd`, mantendo `TEXTURE_FILTER_NEAREST` e `tests/terrain_art.gd` atualizado.
  4. Revisar curva de dificuldade (velocidade, hazards, HP/dano de inimigos e bosses) para que **Júpiter** funcione como Ato 2 Parte 1 e **Netuno** escale adequadamente como Ato 2 Parte 2 antes do **Nexo**.
  5. Atualizar testes que assumem índices antigos de planeta (`tests/planet_mechanics.gd`, `tests/station.gd`, `tests/station_expansion.gd`, `tests/neptune.gd`, `tests/jupiter_boss_art.gd`, `tests/smoke.gd`, `tests/cutscenes.gd`, `tests/terrain_art.gd`) e documentação (`README.md`, `docs/ESTACAO.md`, `docs/ARENAS.md`).
- **Critérios de aceite:** `smoke.gd`, `station.gd`, `station_expansion.gd`, `performance_budget.gd`, `cutscenes.gd`, `planet_mechanics.gd`, `neptune.gd`, `jupiter_boss_art.gd`, `difficulty.gd`, `safe_collection.gd` e `terrain_art.gd` passando em `godot --headless`, com sequência Marte → Júpiter → Netuno → Nexo e novos tilesets com cores originais preservadas.

### [HANDOFF] TASK-002 — Ordem narrativa e tilesets da campanha

- **Data:** 2026-11-26
- **De:** Codex (Principal) → **Para:** Antigravity (Pro)
- **Branch:** `codex/ordem-planetas-narrativa`, criada da `main` em `81da765` e atualizada com os tilesets de `cb4bae8`.
- **Implementação:** a campanha, a carta de navegação e o seletor de arenas de teste seguem Marte (1–4), Júpiter (5–8), Netuno (9–12) e Nexo (13). A doca e a HQ consultam os retratos pelo ID do planeta. O rover usa o setor visual da cena e cada planeta indica sua música e seu clima no catálogo.
- **Terreno:** os setores 0–3 usam os quatro PNGs autorais com filtro nearest no cenário e no rover. A grade de 32 px fornece chão, cratera, rocha e as duas orientações de parede. As coberturas usam os mesmos limites de colisão. Plutão mantém o setor 4 e o terreno de sobrevivência.
- **Balanceamento:** velocidade-base local dos inimigos comuns de 82 px/s em Júpiter e 88 px/s em Netuno. O poço gravitacional do Titã dá 1,3 s de aviso em Júpiter. Ondas, reforços e vida acompanham a posição da arena. Encontros mistos no Nexo e em Plutão usam a velocidade de cada espécie.
- **Arquivos:** catálogo em `scripts/planets.gd`, sequência em `scripts/game.gd`, sistemas de combate, clima, viagem e doca em `scripts/`, seletor em `scenes/ui/test_arena_menu.tscn`, testes em `tests/` e seletores de arena das capturas em `tools/`. Documentação atualizada em `README.md`, `docs/ARENAS.md`, `docs/ESTACAO.md` e `docs/CONTINUAR_EM_OUTRO_PC.md`.
- **Validação:** passaram as onze suítes obrigatórias em Godot 4.7.2 Standard, com `godot --headless --path . --script res://tests/<suíte>.gd`: `smoke`, `station`, `station_expansion`, `performance_budget`, `cutscenes`, `planet_mechanics`, `neptune`, `jupiter_boss_art`, `difficulty`, `safe_collection` e `terrain_art`. O teste de terreno compara todos os pixels das texturas importadas com os dos PNGs originais e verifica o setor e o filtro nearest em todas as arenas. O teste de cutscenes percorre a campanha contínua e verifica os nove IDs na ordem do catálogo, além dos embarques pela doca.
- **Regressões adicionais aprovadas:** `arena_weather`, `terrain_art`, `enemy_art`, `rebalance`, `mobile_optimization`, `camera_dash_mars`, `neptune_fullhd`, `art_revision_travel`, `infinite_deployables`, `extraction_audio_fixes` e `pluto_survival`. Algumas suítes emitiram os avisos de recursos/ObjectDB ao encerrar.
- **Revalidação após integrar os PNGs:** além dos onze testes de aceite, passaram `shotgun`, `pluto_survival` e `art_revision_travel`.
- **Próximo passo:** revisão cruzada e playtest do Titã de Íons na arena 8 e do Cervo Abissal na arena 12 para avaliar a dificuldade em combate. Alteração disponível no código-fonte.

---

## BACKLOG PRIORIZADO

### `TASK-003` — Alinhar diálogos da Estação Última Órbita (`ANDR-É`, `M-8`, `ZÉ-K`) com `docs/LORE.md`
- **Responsável sugerido:** Antigravity (`Pro`) para redação + Codex (`Mini / medium`) para integração · Branch: `codex/dialogos-estacao-lore`
- **Escopo:**
  1. Enriquecer falas de `ANDR-É`, `M-8` e `ZÉ-K` em `scripts/station_services.gd` (e `station.gd` se aplicável) com referências sutis à lore oficial (Urano, Missão Horizonte, +60 anos, Marte biológico, Júpiter biomecânico, Netuno híbrido/governo de Urano, sinal do Nexo/Terra).
  2. Preservar a personalidade de cada robô definida em `docs/ESTACAO.md` e o sorteio sem repetição consecutiva do ZÉ-K.
- **Critérios de aceite:** testes `station.gd` e `station_expansion.gd` passando; texto revisado contra `docs/LORE.md`.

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
