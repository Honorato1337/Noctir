# AGENTS.md — One More Orbit (`Honorato1337/Noctir`)

Este arquivo define o contrato operacional compartilhado entre **Antigravity**, **ChatGPT Astra 6.3 (Codex / ChatGPT)** e colaboradores humanos no projeto **One More Orbit** (Godot **4.8 Standard** / GDScript / `gl_compatibility` / `physics_interpolation=true`).

Vencemos em 1º lugar na **Game Jam+** e estamos na fase de **incubação**, com entrega final em **17 de dezembro de 2026** (feature freeze em **11 de dezembro de 2026**).

---

## 0. Gatilho Automático para Codex Cloud ("próxima task")

Sempre que o usuário iniciar uma sessão no **Codex Cloud** (ou Codex CLI/IDE) com um comando curto como:
- `"próxima task"` / `"proxima task"` / `"execute a próxima task"` / `"continue"`
- ou apenas o código de uma tarefa (ex.: `"TASK-002"`)

**Execute automaticamente este fluxo completo sem pedir instruções adicionais:**
1. Abra `docs/HANDOFF_AGENTES.md` e localize a **primeira tarefa** da seção **`## BACKLOG PRIORIZADO`** (ou a `TASK-XXX` informada pelo usuário).
2. Leia os arquivos obrigatórios da Seção 1 (`README.md`, `project.godot`, `docs/LORE.md`, `docs/ESTACAO.md`, `docs/PERFORMANCE.md`) e os arquivos listados no **Escopo** da tarefa.
3. Implemente integralmente todos os itens do **Escopo** e **Critérios de aceite** da tarefa, respeitando as **Regras imutáveis** da Seção 2 (usar a branch sugerida na tarefa, ex.: `codex/<tema>`, quando aplicável).
4. Caso `godot` esteja disponível no ambiente, execute a suíte mínima obrigatória da Seção 3 e os testes de regressão listados nos critérios de aceite da tarefa, corrigindo qualquer falha antes de finalizar.
5. Atualize `docs/HANDOFF_AGENTES.md`: mova a tarefa de `BACKLOG PRIORIZADO` para **`## EM REVISÃO`** e preencha o bloco `[HANDOFF]` com o resumo, arquivos alterados e validações executadas.
6. Faça commit das alterações em português para que o **Antigravity** possa puxar a branch/PR do GitHub e realizar a revisão cruzada.

---

## 1. Leitura obrigatória antes de alterar qualquer arquivo

Antes de propor ou aplicar mudanças, leia:

1. `README.md` — visão geral, controles, bestiário e releases publicadas.
2. `project.godot` — versão do código-fonte, viewport (`1152×720`) e renderizador (`gl_compatibility`).
3. `docs/CONTINUAR_EM_OUTRO_PC.md` — estado consolidado, versão EXE vs. APK e comandos úteis.
4. `docs/ESTACAO.md` — Estação Última Órbita, robôs (ANDR-É, M-8, ZÉ-K), arsenal e destinos.
5. `docs/PERFORMANCE.md` — limites de partículas, perfil móvel, grade espacial e HUD a 30 Hz.
6. `docs/LORE.md` — bíblia narrativa oficial, ordem dos planetas e mapa das 9 cutscenes.
7. `docs/HANDOFF_AGENTES.md` — quadro vivo de tarefas e contexto da última passagem de bastão.
8. `docs/INCUBACAO_ROADMAP.md` — cronograma até 17/12/2026 e marcos de entrega.

### 1.1 Estrutura oficial de diretórios

- **`scripts/`** (organizado por domínio — não criar `.gd` soltos na raiz de `scripts/`):
  - `scripts/core/` — orquestração (`game.gd`), saves/progressão (`progression.gd`, `profile_store.gd`, `user_settings.gd`), economia, contratos e áudio/controles globais.
  - `scripts/combat/` — jogador (`player.gd`), inimigos (`enemy.gd`), projéteis, catálogo de armas, loot, partículas e sobrevivência/treino.
  - `scripts/world/` — planetas (`planets.gd`), terrenos autorais (`planet_terrain.gd`), clima, encontros, arenas e veículos.
  - `scripts/station/` — Estação Última Órbita (`station.gd`, `station_services.gd`, `station_dialogue.gd`), robôs (`ANDR-É`, `M-8`, `ZÉ-K`), arsenal e fabricação.
  - `scripts/expedition/` — Marte Experimental, Cânion das Bifurcações (`canyon_*.gd`), mineração, dungeons opcionais, rádio de campo e rover.
  - `scripts/narrative/` — sistema de cutscenes em HQ (`cutscene_catalog.gd`, `cutscene_player.gd`).
  - `scripts/ui/` — HUD, menus, painéis, viagem, controles por toque e shader de cursor.
- **`scenes/`** — cenas editáveis divididas em `scenes/actors/`, `scenes/ui/` e `scenes/world/` (+ `scenes/main.tscn`).
- **`assets/`** — todas as mídias unificadas (`assets/actors/astronauta/`, `assets/audio/music/`, `assets/audio/sfx/`, `assets/audio/menu/`, `assets/environment/planet_tiles/`, `assets/cutscenes/`, `assets/optimized/`, etc.).
- **`docs/`** — documentação ativa em `docs/*.md`, relatórios antigos arquivados em `docs/historico/` e capturas/previews em `docs/media/` (com `docs/.gdignore`).
- **`graphify-out/`** — grafo de conhecimento do projeto (`graph.json`, `GRAPH_REPORT.md`, `graph.html` e `wiki/index.md`), atualizado via `python3 tools/update_graphify.py`.

---

## 2. Regras imutáveis do projeto

- **Ritmo e urgência.** Antes de alterar combate, coleta, loja ou acessibilidade, preserve o ritmo frenético da partida. Mantenha a contagem visível e obrigatória na loja (20 s na campanha e 10 s na sobrevivência), sem reinício por compra ou troca e com saída automática ao zerar. Valide com `tests/urgency_transport.gd`, `tests/survival.gd` e `tests/accessibility.gd`.

- **Arte autoral e estética pixel art:** preservar integralmente todos os sprites autorais feitos por humanos em `assets/actors/astronauta/`, `assets/gun/`, `assets/gun2/`, `assets/guanapo/`, `assets/mobs_marte/` (incluindo `piranha/`), `assets/mobs_jupiter/`, `assets/mobs_netuno/`, `assets/mob_final/`, `assets/assets-human/`, `assets/weapons/author/`, `assets/station/zeka_author_sheet.png`, `assets/station/zeka_bar_backdrop.png`, `assets/items/turret_idle_sheet.png`, `assets/items/turret_fire_sheet.png` e `assets/ui/Mira.png`. Não redesenhar personagens, armas autorais nem inimigos sem pedido explícito. Manter `default_texture_filter=0` / `TEXTURE_FILTER_NEAREST`.
- **Tipografia:** usar `after_burner_neue` **somente nos títulos** e `w95fa` **nas interfaces** (`ui_theme.tres`).
- **Versões vs. Releases:** não confundir versão do código-fonte com pacotes distribuídos. Referência atual antes da nova exportação: **Windows EXE `0.3.3`**, **último Android APK `0.3.0`** (conforme indicação do autor). Sempre deixar explícito o que está só no código-fonte.
- **Área Teste (1000× dano):** exclusiva de desenvolvedor. O modo normal jamais pode herdar multiplicadores de debug/teste.
- **Modularidade (`scripts/core/game.gd`):** `scripts/core/game.gd` já tem ~1.750 linhas e **não deve ser inflado**. Todo novo sistema (ex.: `CutscenePlayer`, catálogos, serviços da estação, persistência auxiliar) deve viver em módulos dedicados em `scripts/` e cenas em `scenes/`, integrando-se ao `game.gd` apenas por pontos mínimos de orquestração ou sinais.
- **Orçamento de desempenho:** respeitar rigorosamente `docs/PERFORMANCE.md` (teto de partículas, perfil móvel 24 inimigos / 120 projéteis hostis / 96 partículas, HUD a 30 Hz, sem shaders pesados ou luzes dinâmicas na estação).
- **Persistência segura:** toda gravação em `scripts/core/progression.gd` deve manter escrita atômica (`.tmp` + rename) e rollback em caso de erro de disco, preservando compatibilidade com saves antigos.
- **Ordem narrativa oficial da campanha:** **Marte (Ato 1) → Júpiter (Ato 2, parte 1) → Netuno (Ato 2, parte 2) → Nexo (Ato 3 / Argos)**. Qualquer novo texto, cutscene, diálogo ou UI deve respeitar esta sequência.
- **Cutscenes em HQ:** pasta fixa `res://assets/cutscenes/cs01/` .. `cs09/` com `p1.png` (Frente) e `p2.png` (Verso), sempre com fallback funcional de *storyboard placeholder* quando a arte ainda não existir. Estado persistido em `seen_cutscenes` em `scripts/core/progression.gd`.

---

## 3. Validação obrigatória (Godot Headless)

Toda mudança em código GDScript, cenas `.tscn` ou fluxos de gameplay/UI deve ser validada localmente com **Godot 4.8 Standard** em modo headless antes de concluir a tarefa ou abrir PR/merge.

### Suíte mínima obrigatória
```bash
godot --headless --path . --script res://tests/smoke.gd
godot --headless --path . --script res://tests/station.gd
godot --headless --path . --script res://tests/station_expansion.gd
godot --headless --path . --script res://tests/performance_budget.gd
```

### Regressões recomendadas por área alterada
- **Progressão / saves / cutscenes:** `tests/progression.gd`, `tests/spacecoin_prestige.gd` e o futuro `tests/cutscenes.gd`.
- **Campanha / planetas / ordem das arenas:** `tests/planet_mechanics.gd`, `tests/difficulty.gd`, `tests/safe_collection.gd`, `tests/neptune.gd`, `tests/jupiter_boss_art.gd`.
- **Combate / armas / áudio:** `tests/shotgun.gd`, `tests/economy.gd`, `tests/abilities_chances.gd`, `tests/weapon_music.gd`, `tests/superboss_audio.gd`.
- **Controles / UI / mobile:** `tests/interface_settings.gd`, `tests/platform_controls.gd`, `tests/mobile_optimization.gd`.

> **Nota:** avisos antigos de encerramento do `ObjectDB` em alguns scripts headless são conhecidos (ver `docs/CONTINUAR_EM_OUTRO_PC.md`) e não devem ser tratados sozinhos como diagnóstico de crash em aparelho Android. Ainda assim, **novos leaks ou erros de script não são aceitos**.

---

## 4. Convenção de branches e fluxo Git

- **`agy/<tema>`** — branches criadas pelo **Antigravity** (arquitetura, documentação, catálogos de dados, roteiro/lore, revisões estruturais).
  - Exemplos: `agy/infra-agentes-lore`, `agy/revisao-cutscenes`, `agy/pitch-incubacao`.
- **`codex/<tema>`** — branches criadas pelo **Codex** (implementação local em GDScript/Godot, cenas `.tscn`, testes headless, balanceamento, builds/exports).
  - Exemplos: `codex/cutscene-player`, `codex/ordem-planetas-narrativa`, `codex/dialogos-estacao`.
- **Regras de Git:**
  - Nunca fazer `git push --force` em `main`.
  - Manter commits pequenos, descritivos e em português (seguindo o histórico do repositório).
  - Não commitar arquivos temporários, saves pessoais (`user://`), `.export-signing/` ou credenciais.

---

## 5. Protocolo de Co-autoria Ativa (Antigravity + ChatGPT Astra 6.3)

Os dois agentes **trabalham juntos dentro de cada tarefa** (não apenas revisão no final) para elevar continuamente a qualidade do jogo em jogabilidade, visual, áudio, desempenho e acabamento:

1. **Alinhamento na Mesa de Trabalho (`docs/HANDOFF_AGENTES.md`):** antes de editar, a tarefa é aberta em `## MESA DE TRABALHO ATIVA` com objetivo de qualidade, arquivos reservados por frente (evitando conflito) e critérios objetivos.
2. **Construção em Dupla (Frentes Complementares na Mesma Tarefa):**
   - **Frente Antigravity:** direção visual/UX, integração de sprites autorais e pixel art orgânica, cenas `.tscn`/tilemaps/iluminação/feedback visual, capturas ao vivo (`DISPLAY=:1`), Graphify e auditoria de game feel.
   - **Frente ChatGPT Astra 6.3 (Codex / ChatGPT):** sistemas de combate/armas/inimigos/IA, física (`physics_interpolation`), balanceamento, arquitetura GDScript, testes automatizados headless e tratamento de casos extremos.
3. **Rodada de Elevação de Qualidade (*Critique & Upgrade*):** ao entregar sua frente, cada agente deixa **2 a 3 sugestões concretas de melhoria** (game feel, leitura em combate, polimento de áudio/animação, performance ou balanceamento) para o parceiro avaliar e co-implementar na mesma tarefa antes do fechamento.
4. **Fechamento Conjunto:** validação completa com `godot --headless` + `python3 tools/update_graphify.py` + conferência visual ao vivo, merge na `main` e registro em `## CONCLUÍDO`.

### Checklist de qualidade compartilhado
- [ ] Sprites autorais humanos intactos (lista da Seção 2).
- [ ] Fontes corretas (`after_burner_neue` só títulos; `w95fa` interfaces).
- [ ] `scripts/core/game.gd` não inflado desnecessariamente (lógica nova isolada em módulo próprio).
- [ ] Suíte headless obrigatória (`smoke`, `station`, `station_expansion`, `performance_budget`) + testes da área executados e aprovados.
- [ ] Textos, nomes e sequência de planetas 100% alinhados com `docs/LORE.md`.
- [ ] Compatibilidade retroativa de saves (`user://progression.cfg`) verificada.
- [ ] Pelo menos 1 ciclo de melhoria mútua (*Critique & Upgrade*) aplicado antes de encerrar a tarefa.

---

## 6. Matriz de escolha de agente e modelo

Use esta matriz para escolher o agente e o nível de esforço ideais em cada tarefa, otimizando qualidade e consumo de tokens:

| Tipo de tarefa | Agente recomendado | Modelo / Nível | Motivo |
| :--- | :--- | :--- | :--- |
| Arquitetura de novos sistemas, contratos de dados, roadmap, bíblia narrativa (`LORE.md`) | **Antigravity** ou **ChatGPT Astra 6.3** | **Pro / Astra 6.3** | Visão sistêmica multi-arquivo e rigor documental/narrativo. |
| Revisão cruzada de diffs grandes, auditoria visual (`DISPLAY=:1`), Graphify e coerência de arquitetura | **Antigravity** | **Pro / Medium** | Inspeção visual real das telas renderizadas e auditoria independente. |
| Implementação de sistemas complexos em GDScript + cenas `.tscn` + balanceamento + testes headless | **ChatGPT Astra 6.3 (Codex)** | **Astra 6.3 (`high`)** | Raciocínio profundo em combate, física, armas, inimigos e fluxos de estado. |
| Implementação de features médias, integração de UI, diálogos da estação, ajustes de testes | **ChatGPT Astra 6.3 (Codex)** ou **Antigravity** | **Astra 6.3 (`medium`)** | Equilíbrio entre velocidade e precisão com validação headless imediata. |
| Atualização rápida de `HANDOFF_AGENTES.md`, buscas no repo, ajustes pontuais de docs/textos | **Antigravity** ou **Codex Mini** | **Flash / Mini (`low`)** | Baixa latência e baixo custo para tarefas diretas. |
| Geração de builds (EXE, AppImage, APK, Web), capturas visuais e validação de pacote | **Antigravity** ou **ChatGPT Astra 6.3 (Codex)** | **Medium** | Depende das ferramentas locais (Godot 4.8 export templates, Android SDK/keystore). |

### Guia rápido de níveis de raciocínio (Codex)
- **`low`**: edições mecânicas, correção de typo, ajustes cosméticos, execução de comandos conhecidos.
- **`medium`**: maioria das features bem especificadas no `HANDOFF_AGENTES.md` e criação de testes.
- **`high`**: refatorações de fluxo de campanha/save, debug de race conditions, integração de sistemas novos com `game.gd`.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying GDScript (`.gd`), scenes (`.tscn`), resources (`.tres`) or docs (`.md`), run `python3 tools/update_graphify.py` to rebuild `graphify-out/` (`graph.json`, `GRAPH_REPORT.md`, `graph.html` and `wiki/`) deterministically with zero API cost.
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
