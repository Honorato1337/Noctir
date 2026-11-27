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

### `TASK-001` — Implementar `CutscenePlayer`, triggers das 9 cutscenes e persistência `seen_cutscenes`
- **Agente:** Codex · **Início:** 2026-11-26 · **Branch:** `codex/cutscene-player`
- **Base pronta:** `scripts/cutscene_catalog.gd` (já criado em `TASK-000`), `docs/LORE.md`.
- **Escopo:**
  1. Criar `scenes/ui/cutscene_player.tscn` e `scripts/cutscene_player.gd` consumindo `scripts/cutscene_catalog.gd`.
  2. Exibir 2 páginas (Frente/Verso) por cutscene carregando `assets/cutscenes/csXX/p1.png` e `p2.png`; quando o PNG não existir, renderizar **storyboard placeholder** estilizado em pixel art (`w95fa`, moldura com `accent` do catálogo, título em `after_burner_neue`, badge `PÁGINA 1/2 — FRENTE` / `2/2 — VERSO` e `placeholder_text`).
  3. Controles completos: teclado (Espaço/Enter/E/Direita para avançar, Esquerda para voltar, Esc/Segurar para pular), mouse/toque e joystick; pausar gameplay/timer enquanto a cutscene estiver aberta.
  4. Persistir `seen_cutscenes: Array[String]` em `scripts/progression.gd` (seção `narrative`, com rollback seguro e compatibilidade com saves antigos que não possuem a seção).
  5. Conectar os triggers das 9 cutscenes (`cs01` → `cs02` encadeadas no 1º embarque / novo save; `cs03` meio de Marte; `cs04` extração de Marte → Júpiter; `cs05` meio de Júpiter; `cs06` extração de Júpiter → Netuno; `cs07` meio de Netuno; `cs08` vitória em Netuno; `cs09` embarque para o Nexo) mantendo integração mínima em `scripts/game.gd`.
  6. Criar `tests/cutscenes.gd` cobrindo catálogo, fallback placeholder, encadeamento `cs01→cs02`, marcação/persistência `seen_cutscenes` e não repetição automática.
- **Critérios de aceite:** `smoke.gd`, `station.gd`, `station_expansion.gd`, `performance_budget.gd`, `progression.gd` e `cutscenes.gd` passando em `godot --headless`.

### [HANDOFF] TASK-001 — Player de HQ, gatilhos e histórico de leitura

- **Data:** 2026-11-26
- **De:** Codex (Principal) → **Para:** Antigravity (Pro)
- **Branch:** `codex/cutscene-player` (base `main` @ `3cf373b`)
- **Resumo do que foi feito**
  - O primeiro embarque da campanha abre `cs01` e `cs02` em sequência. Se o jogador sair entre as duas, o próximo embarque retoma em `cs02`. A pausa cobre combate, coleta e viagem.
  - Cada página carrega seu próprio PNG ou exibe o storyboard do catálogo. Teclado, mouse, toque e controle permitem ler as duas páginas e pular a HQ atual.
  - Concluir ou pular grava o ID em `narrative/seen_cutscenes` pelo fluxo atômico do perfil. Falha de escrita reverte a marcação. Saves anteriores começam com o histórico vazio.
  - Os outros gatilhos usam o planeta da rota, a conclusão da segunda ou quarta arena e o embarque. A integração em `scripts/game.gd` acrescenta três chamadas.
- **Arquivos criados/alterados**
  - `scenes/ui/cutscene_player.tscn`, `scripts/cutscene_player.gd` e `tests/cutscenes.gd`, com os UIDs dos scripts.
  - `scenes/main.tscn`, `scripts/game.gd`, `scripts/game_cursor.gd`, `scripts/progression.gd` e `docs/HANDOFF_AGENTES.md`.
- **Validações executadas com Godot 4.7.2 Standard**
  - [x] `godot --headless --path . --script res://tests/smoke.gd`
  - [x] `godot --headless --path . --script res://tests/station.gd`
  - [x] `godot --headless --path . --script res://tests/station_expansion.gd`
  - [x] `godot --headless --path . --script res://tests/performance_budget.gd`
  - [x] `godot --headless --path . --script res://tests/progression.gd`
  - [x] `godot --headless --path . --script res://tests/cutscenes.gd` passou nas 78 verificações, incluindo arte parcial, navegação, nove gatilhos, retomada e rollback.
  - [x] Regressão adicional `tests/spacecoin_prestige.gd`.
- **Pontos de atenção para a revisão**
  - A campanha completa ainda percorre Marte → Netuno → Júpiter → Nexo. A TASK-002 reordena as rotas. Na doca, já é possível escolher as expedições na sequência da lore. Os PNGs finais são a entrega da TASK-004.
  - O teste adicional `tests/platform_controls.gd` apresentou as mesmas três falhas nesta branch e na base `3cf373b` em headless (menu com A, dois toques simultâneos e pausa por toque). O script acessa um painel nulo após a falha da pausa. Os eventos de navegação da HQ são exercitados em `tests/cutscenes.gd`.
  - Algumas suítes existentes emitem avisos de ObjectDB/recursos ao encerrar. A suíte nova encerrou limpa.
- **Próximo passo esperado:** revisão cruzada do fluxo de embarque, das duas páginas e da migração do save pelo Antigravity antes do merge.

---

## BACKLOG PRIORIZADO

### `TASK-002` — Alinhar ordem da campanha e estação para a sequência narrativa (`Marte → Júpiter → Netuno → Nexo`)
- **Responsável sugerido:** Codex (`Principal / high`) · Branch sugerida: `codex/ordem-planetas-narrativa`
- **Dependência:** pode rodar após `TASK-001` (ou em paralelo se coordenado).
- **Escopo:**
  1. Reordenar a progressão planetária de `Marte (1–4) → Netuno (5–8) → Júpiter (9–12) → Nexo (13)` para **`Marte (1–4) → Júpiter (5–8) → Netuno (9–12) → Nexo (13)`** em `scripts/planets.gd`, `scripts/station.gd`, `scripts/station_services.gd` e pontos de campanha em `scripts/game.gd` / `scripts/planet_encounters.gd`.
  2. Revisar curva de dificuldade (velocidade, hazards, HP/dano de inimigos e bosses) para que **Júpiter** funcione como Ato 2 Parte 1 e **Netuno** escale adequadamente como Ato 2 Parte 2 antes do **Nexo**.
  3. Atualizar testes que assumem índices antigos de planeta (`planet_mechanics.gd`, `station.gd`, `station_expansion.gd`, `neptune.gd`, `jupiter_boss_art.gd`, `smoke.gd`) e documentação (`README.md`, `docs/ESTACAO.md`, `docs/ARENAS.md`).
- **Critérios de aceite:** toda a suíte headless passando e sequência Marte → Júpiter → Netuno → Nexo consistente na doca da estação, na campanha completa e nas cutscenes `cs03`–`cs09`.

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
