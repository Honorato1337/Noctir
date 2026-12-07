# Roadmap de Incubação — One More Orbit

**Período:** 26 de novembro de 2026 a **17 de dezembro de 2026** (3 semanas)  
**Marco crítico — Feature Freeze:** **11 de dezembro de 2026**  
**Objetivo:** entregar uma build estável, narrativamente coerente (Marte → Júpiter → Netuno → Nexo) e jogável ponta a ponta para o encerramento da incubação (pós-1º lugar na Game Jam+), com sistema de cutscenes em HQ integrado, Estação Última Órbita alinhada à lore e pacotes distribuíveis verificados.

---

## Visão geral das 3 semanas

| Semana | Datas | Foco principal | Entregáveis-chave |
| :--- | :--- | :--- | :--- |
| **Semana 1** | 26/11 – 03/12 | Fundação narrativa, `CutscenePlayer` e ordem dos planetas | `AGENTS.md`, `LORE.md`, `cutscene_catalog.gd`, `CutscenePlayer` + `seen_cutscenes`, campanha reordenada (**Marte → Júpiter → Netuno → Nexo**) |
| **Semana 2** | 04/12 – 11/12 | Integração de HQs, diálogos da estação, balanceamento e **Feature Freeze** | Páginas de HQ (`cs01`–`cs09`), falas de Andrezam/M8/Zeka atualizadas, balanceamento pós-reordenação, congelamento de features em **11/12** |
| **Semana 3** | 12/12 – 17/12 | QA completo, polimento, builds finais e entrega | Suíte headless 100% verde, playtest completo, builds **EXE / AppImage / APK**, mídia/pitch atualizados, entrega em **17/12** |

---

## Semana 1 (26/11 – 03/12): Fundação Narrativa & Arquitetura de Campanha

### 26/11 – 27/11 · Infraestrutura e Catálogo (`TASK-000` — Concluído)
- [x] `AGENTS.md` na raiz com regras imutáveis, testes headless, convenção `agy/*` e `codex/*` e matriz de modelos.
- [x] `docs/HANDOFF_AGENTES.md`, `docs/INCUBACAO_ROADMAP.md` e `docs/LORE.md`.
- [x] `scripts/narrative/cutscene_catalog.gd` com estrutura das 9 cutscenes (`cs01`–`cs09`), gatilhos, caminhos fixos `assets/cutscenes/csXX/p1.png` e `p2.png` e textos placeholder.
- [ ] Copiar `Roteiro_das_Cutscenes.md` integral para `docs/ROTEIRO_CUTSCENES.md`.

### 27/11 – 30/11 · Sistema de Cutscenes (`TASK-001`)
- [ ] Implementar `scenes/ui/cutscene_player.tscn` e `scripts/narrative/cutscene_player.gd` (2 páginas Frente/Verso, navegação teclado/mouse/toque/controle, botão pular, pausa do combate/relógio).
- [ ] Implementar fallback de *storyboard placeholder* (pixel art limpa com `w95fa` + `after_burner_neue`) para qualquer página sem PNG ainda entregue.
- [ ] Persistir `seen_cutscenes` em `scripts/core/progression.gd` (com escrita atômica e migração segura de saves antigos).
- [ ] Conectar os 9 gatilhos (`cs01`→`cs02` no 1º embarque até `cs09` no embarque para o Nexo) com impacto mínimo em `scripts/core/game.gd`.
- [ ] Criar e validar `tests/cutscenes.gd` + suíte obrigatória em `godot --headless`.

### 01/12 – 03/12 · Alinhamento da Ordem dos Planetas (`TASK-002`)
- [ ] Reordenar campanha e doca da estação de `Marte → Netuno → Júpiter → Nexo` para **`Marte → Júpiter → Netuno → Nexo`** (`scripts/world/planets.gd`, `scripts/station/station.gd`, `scripts/station/station_services.gd`, `scripts/world/planet_encounters.gd`).
- [ ] Ajustar progressão de dificuldade (velocidade, HP/dano, hazards de Tempestade em Júpiter e Geada em Netuno) para refletir Júpiter como Ato 2 Parte 1 e Netuno como Ato 2 Parte 2.
- [ ] Atualizar testes headless impactados e validar regressão completa.

---

## Semana 2 (04/12 – 11/12): Integração de Arte, Diálogos & Feature Freeze

### 04/12 – 07/12 · Estação e Narrativa Viva (`TASK-003`)
- [x] Revisar e expandir falas de **Andrezam**, **M8** e **Zeka** em `scripts/station/station_services.gd` e `station_dialogue.gd` para conectar a Estação Última Órbita à lore oficial (Urano, Missão Horizonte, +60 anos, projeto híbrido, rumores coerentes com Marte → Júpiter → Netuno → Nexo) + 9 Diários e 15 Documentos de Urano no Acervo.
- [ ] Adicionar opção (opcional na estação/bar ou menu, se couber antes do freeze) de rever cutscenes já desbloqueadas em `seen_cutscenes`.

### 07/12 – 10/12 · Integração das 18 páginas de HQ (`TASK-004`)
- [ ] Receber lotes de arte do time de design e colocar diretamente em `assets/cutscenes/cs01..cs09/p1.png` e `p2.png` (sem exigir mudança de código).
- [ ] Validar nitidez pixel art (`TEXTURE_FILTER_NEAREST`), proporção em `1152×720` e `1920×1080` e legibilidade de balões/textos.
- [ ] Rodar sessão de playtest interno focado em ritmo de combate, economia (Coins/SpaceCoins), 6 classes de armas e transição de cutscenes.

### 11/12 · **FEATURE FREEZE** (`TASK-005`)
- **Regra do Freeze:** a partir de 11/12 às 23h59, **nenhuma nova mecânica ou refatoração estrutural entra na `main`**.
- Permitido após o freeze apenas:
  1. Correção de bugs/regressões encontrados no QA.
  2. Substituição de PNGs finais em `assets/cutscenes/csXX/`.
  3. Ajustes finos de texto, volume de áudio e documentação/mídia.

---

## Semana 3 (12/12 – 17/12): QA, Builds Finais e Entrega da Incubação

### 12/12 – 14/12 · QA Ponta a Ponta & Estabilização
- [ ] Executar toda a suíte `tests/*.gd` em `godot --headless` (mínimo obrigatório: `smoke`, `station`, `station_expansion`, `performance_budget`, `cutscenes`, `progression`, `planet_mechanics`, `difficulty`, `safe_collection`, `shotgun`, `interface_settings`, `mobile_optimization`).
- [ ] Playtest humano completo de ponta a ponta:
  - Novo Save → `CS1` + `CS2` → Estação Última Órbita (Oficina/Arsenal/Bar/Doca) → Marte (`CS3`, `CS4`) → Júpiter (`CS5`, `CS6`) → Netuno (`CS7`, `CS8`) → Nexo (`CS9` → Argos → Vitória).
  - Modo Sobrevivência (Plutão) + troca de armas + Eco + Berserk.
  - Verificar que Área Teste (1000×) está inacessível no fluxo normal do jogador.

### 15/12 · Exportação & Verificação de Pacotes (`TASK-006`)
- [ ] Atualizar `config/version` em `project.godot` (sugestão: `0.4.0` para o marco da incubação).
- [ ] Rodar `godot --headless --path . --script res://tools/bake_runtime_art.gd` caso alguma arte-fonte otimizada tenha mudado.
- [ ] Exportar e testar **Windows EXE** (`OneMoreOrbit.exe`).
- [ ] Exportar e testar **Linux x64** (`OneMoreOrbit-x86_64.AppImage` e/ou `tar.gz`).
- [ ] Exportar **Android APK** (`OneMoreOrbit.apk`), registrando claramente no `README.md` e `docs/EXPORTACAO.md` se foi assinado com a keystore original ou com nova chave, e se houve teste em aparelho físico.

### 16/12 · Mídia, Documentação e Pitch
- [ ] Regenerar capturas oficiais (`tools/capture_gallery.gd`, `tools/capture_station.gd`) refletindo a nova ordem dos planetas e as cutscenes.
- [ ] Atualizar `README.md`, `docs/CONTINUAR_EM_OUTRO_PC.md`, `docs/ESTACAO.md` e rascunho do itch.io com a versão correta de cada plataforma.
- [ ] Fechar material de apresentação/pitch da incubação 100% alinhado com `docs/LORE.md`.

### 17/12 · **ENTREGA FINAL DA INCUBAÇÃO**
- [ ] Tag e Release oficial no GitHub (`v0.4.0`) com binários anexados e changelog claro.
- [ ] Apresentação e submissão final da incubação.

---

## Gestão de Riscos e Planos B

| Risco | Impacto | Mitigação / Plano B |
| :--- | :--- | :--- |
| Atraso em parte das 18 páginas de HQ do time de design | Médio | `CutscenePlayer` usa *storyboard placeholder* automático por página (`p1.png`/`p2.png`); o jogo fecha 100% jogável mesmo com entrega parcial e aceita drop-in dos PNGs até 16/12. |
| Regressões ao inverter Júpiter ↔ Netuno | Alto | Fazer a reordenação na Semana 1 (`TASK-002`) com testes headless dedicados e revisão cruzada Antigravity ↔ Codex antes do freeze. |
| Crescimento descontrolado de `scripts/core/game.gd` | Médio | Regra imutável em `AGENTS.md`: `CutscenePlayer`, catálogo e helpers em módulos separados; revisão cruzada verifica delta de linhas em `game.gd`. |
| Ausência da keystore Android antiga no PC de build | Médio | Gerar APK assinado apenas se solicitado e sinalizar explicitamente no `README.md` (assim como feito na `0.3.3`) que nova assinatura exige desinstalar versão anterior. |
| Queda de desempenho em arenas densas | Alto | Rodar `tests/performance_budget.gd` em toda PR; nenhuma cutscene ou cena da estação pode carregar shaders pesados ou manter texturas gigantes em memória após fechar. |
