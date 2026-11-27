# AGENTS.md — One More Orbit (`Honorato1337/Noctir`)

Este arquivo define o contrato operacional compartilhado entre **Antigravity**, **Codex** e colaboradores humanos no projeto **One More Orbit** (Godot **4.7.2 Standard** / GDScript / `gl_compatibility`).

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

---

## 2. Regras imutáveis do projeto

- **Arte autoral e estética pixel art:** preservar integralmente todos os sprites autorais em `assets/` e `asssets/astronauta/`. Não redesenhar personagens nem inimigos sem pedido explícito. Manter `default_texture_filter=0` / `TEXTURE_FILTER_NEAREST`.
- **Tipografia:** usar `after_burner_neue` **somente nos títulos** e `w95fa` **nas interfaces** (`ui_theme.tres`).
- **Versões vs. Releases:** não confundir versão do código-fonte com pacotes distribuídos. Referência atual antes da nova exportação: **Windows EXE `0.3.3`**, **último Android APK `0.3.0`** (conforme indicação do autor). Sempre deixar explícito o que está só no código-fonte.
- **Área Teste (1000× dano):** exclusiva de desenvolvedor. O modo normal jamais pode herdar multiplicadores de debug/teste.
- **Modularidade (`scripts/game.gd`):** `scripts/game.gd` já tem ~1.750 linhas e **não deve ser inflado**. Todo novo sistema (ex.: `CutscenePlayer`, catálogos, serviços da estação, persistência auxiliar) deve viver em módulos dedicados em `scripts/` e cenas em `scenes/`, integrando-se ao `game.gd` apenas por pontos mínimos de orquestração ou sinais.
- **Orçamento de desempenho:** respeitar rigorosamente `docs/PERFORMANCE.md` (teto de partículas, perfil móvel 24 inimigos / 120 projéteis hostis / 96 partículas, HUD a 30 Hz, sem shaders pesados ou luzes dinâmicas na estação).
- **Persistência segura:** toda gravação em `scripts/progression.gd` deve manter escrita atômica (`.tmp` + rename) e rollback em caso de erro de disco, preservando compatibilidade com saves antigos.
- **Ordem narrativa oficial da campanha:** **Marte (Ato 1) → Júpiter (Ato 2, parte 1) → Netuno (Ato 2, parte 2) → Nexo (Ato 3 / Argos)**. Qualquer novo texto, cutscene, diálogo ou UI deve respeitar esta sequência.
- **Cutscenes em HQ:** pasta fixa `res://assets/cutscenes/cs01/` .. `cs09/` com `p1.png` (Frente) e `p2.png` (Verso), sempre com fallback funcional de *storyboard placeholder* quando a arte ainda não existir. Estado persistido em `seen_cutscenes` em `scripts/progression.gd`.

---

## 3. Validação obrigatória (Godot Headless)

Toda mudança em código GDScript, cenas `.tscn` ou fluxos de gameplay/UI deve ser validada localmente com **Godot 4.7.2 Standard** em modo headless antes de concluir a tarefa ou abrir PR/merge.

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

## 5. Protocolo de revisão cruzada (Antigravity ↔ Codex)

O projeto opera em ciclo coordenado para maximizar velocidade sem perder consistência arquitetural ou narrativa:

1. **Especificação & Arquitetura (Antigravity):** define contratos de dados, documentação, critérios de aceite e registra a tarefa no quadro `docs/HANDOFF_AGENTES.md`.
2. **Implementação & Validação Local (Codex):** cria branch `codex/<tema>`, implementa o código/cenas, executa a suíte `godot --headless` local, corrige eventuais regressões e preenche o bloco de **Passagem de Bastão** em `docs/HANDOFF_AGENTES.md` movendo a tarefa para **EM REVISÃO**.
3. **Revisão Cruzada (Antigravity):** audita o diff (`git diff`), valida aderência às regras imutáveis (sprites, fontes, tamanho de `scripts/game.gd`, `docs/LORE.md`, fallback de cutscenes, rollback de save) e aprova ou lista ajustes objetivos.
4. **Integração (Humano / Codex):** faz merge na `main`, atualiza `docs/HANDOFF_AGENTES.md` para **CONCLUÍDO** e dispara a próxima tarefa do backlog.

### Checklist de revisão cruzada
- [ ] Sprites autorais em `assets/` e `asssets/astronauta/` intactos.
- [ ] Fontes corretas (`after_burner_neue` só títulos; `w95fa` interfaces).
- [ ] `scripts/game.gd` não inflado desnecessariamente (lógica nova isolada em módulo próprio).
- [ ] Suíte headless obrigatória (`smoke`, `station`, `station_expansion`, `performance_budget`) executada e aprovada.
- [ ] Textos, nomes e sequência de planetas 100% alinhados com `docs/LORE.md`.
- [ ] Compatibilidade retroativa de saves (`user://progression.cfg`) verificada.

---

## 6. Matriz de escolha de agente e modelo

Use esta matriz para escolher o agente e o nível de esforço ideais em cada tarefa, otimizando qualidade e consumo de tokens:

| Tipo de tarefa | Agente recomendado | Modelo / Nível | Motivo |
| :--- | :--- | :--- | :--- |
| Arquitetura de novos sistemas, contratos de dados, roadmap, bíblia narrativa (`LORE.md`) | **Antigravity** | **Pro** | Visão sistêmica multi-arquivo e rigor documental/narrativo. |
| Revisão cruzada de diffs grandes, auditoria de regressão e coerência de arquitetura | **Antigravity** | **Pro** | Análise crítica profunda sem viés de quem escreveu a implementação. |
| Atualização rápida de `HANDOFF_AGENTES.md`, buscas no repo, ajustes pontuais de docs | **Antigravity** | **Flash** | Baixa latência e baixo custo para tarefas diretas. |
| Implementação de sistemas complexos em Godot/GDScript + cenas `.tscn` + loop de testes headless (ex.: `CutscenePlayer`, inversão Marte→Júpiter→Netuno) | **Codex** | **Principal (`high`)** | Execução local direta com `godot --headless` e raciocínio profundo em fluxos de estado. |
| Implementação de features médias, integração de UI, diálogos da estação, balanceamento | **Codex** | **Principal (`medium`)** | Equilíbrio entre velocidade e precisão com validação headless imediata. |
| Ajustes pontuais de layout/texto, criação de testes unitários simples, scripts utilitários | **Codex** | **Mini (`low` / `medium`)** | Iteração muito rápida e barata para mudanças bem delimitadas. |
| Geração de builds (EXE, AppImage, APK), capturas `capture_gallery.gd`, validação de pacote | **Codex** | **Principal (`medium`)** ou **Mini (`low`)** | Depende de ferramentas locais do PC (Godot export templates, Android SDK/keystore). |

### Guia rápido de níveis de raciocínio (Codex)
- **`low`**: edições mecânicas, correção de typo, ajustes cosméticos, execução de comandos conhecidos.
- **`medium`**: maioria das features bem especificadas no `HANDOFF_AGENTES.md` e criação de testes.
- **`high`**: refatorações de fluxo de campanha/save, debug de race conditions, integração de sistemas novos com `game.gd`.
