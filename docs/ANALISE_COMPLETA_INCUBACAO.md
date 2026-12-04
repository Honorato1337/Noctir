# Análise Completa do Jogo — Rumo à Entrega Final (17/12/2026)

> **Data da auditoria:** 03 de dezembro de 2026  
> **Versão auditada no código-fonte:** `0.4.0-dev11` (`project.godot`) · Branch: `agy/reorganizacao-graphify`  
> **Marcos críticos:** **Feature Freeze em 11/12/2026** (8 dias) · **Entrega Final da Incubação em 17/12/2026** (14 dias)

Este documento registra a radiografia técnica, narrativa, artística e operacional completa de **One More Orbit**, servindo também como fonte estruturada para o grafo de conhecimento em `graphify-out/`.

---

## 1. Resumo Executivo de Prontidão

| Dimensão | Estado Atual | Prontidão p/ 17/12 | Bloqueadores / Ações até o Freeze (11/12) |
| :--- | :--- | :---: | :--- |
| **Campanha Clássica (13 arenas)** | Ordem canônica **Marte → Júpiter → Netuno → Nexo**, tilesets 160×160 autorais, 4 bosses e extração funcional | **92%** | Revisão final de ritmo/curva em playtest humano (`TASK-005`) |
| **Sistema de Cutscenes HQ (`cs01`–`cs09`)** | `CutscenePlayer` Frente/Verso, 9 gatilhos, fallback placeholder e `seen_cutscenes` atômico prontos | **70% (código 100% / arte 0%)** | Receber e integrar as 18 páginas PNG em `assets/cutscenes/cs01..cs09/` + `docs/ROTEIRO_CUTSCENES.md` (`TASK-004`) |
| **Estação Última Órbita & Lore Viva** | Estação v3 funcional (Bancada, Armeiro `M-8`, Bar `ZÉ-K`, Doca Clássico/Experimental, Acervo) | **65%** | Alinhar diálogos e documentos à lore oficial (`docs/LORE.md`): restaurar/integrar voz de `ANDR-É`, expandir `M-8`, corrigir ordem dos planetas em `ZÉ-K` e revisar `DOCUMENTS` de loop temporal (`TASK-003`) |
| **Marte Experimental & Fabricação** | Cânion `7.680×8.448`, 20 ninhos, 217 minérios, 3 dungeons, rádio, rover e bancada com diagramas | **88%** | Ajustar os 2 casos de teste (`open_expedition.gd` e `loop_director.gd`) e revisar densidade inicial (`TASK-005`) |
| **Combate, 6 Armas, Eco, Berserk & Plutão** | 6 classes com passivas, troca de armas, calibração, Eco temporal, Berserk, Plutão infinito e Treino | **95%** | Validar controles touch pós-cutscene (`platform_controls.gd`) |
| **Arte, Tipografia & Áudio** | Sprites autorais intactos + tilesets novos; 5 grupos de drafts provisórios ativos; divergência de fonte em `ui_theme.tres` | **78%** | Decidir entre `PixelifySans` (atual em `ui_theme.tres`) vs. `w95fa` (regra do `AGENTS.md`); opcionalmente substituir drafts de itens/armas/walk e trilha dedicada do Nexo |
| **Desempenho & Persistência Segura** | Orçamento PC/Mobile respeitado (`performance_budget.gd`), `profile_store.gd` com `.tmp`, `.bak` e SHA-256 | **98%** | Manter `scripts/core/game.gd` (`2.061` linhas) sem novo acoplamento |
| **Builds & Exportação (EXE / Linux / APK)** | Presets configurados e `graphify-out/` excluído do pacote | **75%** | Sincronizar `version/name` Android (`0.3.3` → `0.4.0`), templates Godot 4.7.2, SDK Android e keystore (`TASK-006`) |

---

## 2. Arquitetura e Métricas do Código (`0.4.0-dev11`)

- **Volume total em `scripts/`:** **86 scripts GDScript** (+ `cursor_invert.gdshader`), somando **11.178 linhas**, distribuídos em 7 domínios:
  - `scripts/core/` (15 arquivos) — orquestração, persistência, economia, contratos, áudio e controles.
  - `scripts/combat/` (12 arquivos) — jogador, inimigos, projéteis, armas, loot, implantáveis, partículas, sobrevivência e treino.
  - `scripts/world/` (12 arquivos) — planetas, terrenos autorais, encontros, clima, arenas e veículos.
  - `scripts/station/` (12 arquivos) — Estação v3, serviços, diálogos, retratos robóticos, arsenal e fabricação.
  - `scripts/expedition/` (19 arquivos) — Marte Experimental, Cânion das Bifurcações, dungeons opcionais, mineração, rádio e rover.
  - `scripts/narrative/` (2 arquivos) — catálogo das 9 cutscenes e reprodutor Frente/Verso.
  - `scripts/ui/` (15 arquivos) — HUD compacta a 30 Hz, menus, painéis, viagem, controles touch e shader do cursor.
- **Cenas editáveis (`scenes/`):** **35 cenas `.tscn`** (`scenes/main.tscn`, 3 em `scenes/actors/`, 14 em `scenes/ui/` e 17 em `scenes/world/`).
- **Alerta de modularidade (`God Nodes` no Graphify):**
  1. `scenes/main.tscn` (103 conexões)
  2. `scripts/core/game.gd` (**2.061 linhas**, 64 conexões) — cresceu além das ~1.750 linhas após a unificação da `0.4.0-dev11`. **Regra estrita até 17/12:** nenhuma tarefa restante (`TASK-003`..`TASK-006`) deve adicionar lógica de negócio dentro de `scripts/core/game.gd`.
  3. `scripts/core/progression.gd` (405 linhas, 42 conexões)

---

## 3. Censo Completo das 63 Suítes de Teste (`godot --headless`)

Executamos todas as **63 suítes não-interativas** de `tests/*.gd` no **Godot 4.7.2 Standard (`ed1daf0bf`)**:

### 3.1 Suítes 100% Aprovadas (47 suítes — 0 falhas)
- **Núcleo obrigatório (`AGENTS.md`):** `smoke`, `station`, `station_expansion`, `performance_budget`.
- **Campanha, planetas e terrenos:** `planet_mechanics`, `difficulty`, `safe_collection`, `neptune`, `jupiter_boss_art`, `terrain_art`, `arena_weather`, `urgency_transport`, `pluto_survival`, `survival`.
- **Narrativa, progressão e salvamento:** `cutscenes`, `progression`, `save_safety`, `spacecoin_prestige`, `route_contracts`, `economy`, `skins`.
- **Marte Experimental, Cânion e Fabricação:** `mars_experimental`, `mars_colony`, `canyon_layout`, `canyon_guidance`, `canyon_collision_equivalence`, `canyon_spatial_budget`, `loop_crafting`, `loop_dungeons`, `loop_presentation`, `loop_rewards`, `extraction_rewards`.
- **Combate, armas, UI e mobile:** `shotgun`, `weapon_balance`, `rebalance`, `bomb_falloff`, `enemy_art`, `astronaut_animation`, `arsenal_visual`, `station_visual`, `hud_inventory`, `hud_visual`, `hud_benchmark`, `interface_settings`, `training_session`, `mobile_optimization`, `performance_recorder`, `extraction_audio_fixes`.

### 3.2 Falhas Atuais Mapeadas por Categoria (16 suítes)

#### Categoria A — Ajustes reais da `0.4.0-dev11` para corrigir na `TASK-005` (4 suítes)
1. **`tests/open_expedition.gd` (1 falha — causa raiz confirmada):**
   - *Sintoma:* `FAIL: developer order bypasses finite balance and never charges` (`open_expedition.gd:80`).
   - *Causa raiz:* No modo desenvolvedor, `crafted.map_supply` e `crafted.mars_kit` vêm habilitados e preenchem **ambos os slots de consumíveis** (`slots = ["medkit", "shield"]` em `scripts/combat/loot_system.gd:50-52`). Quando o teste solicita `"medkit"` no rádio (`scripts/expedition/field_radio.gd:184`), `available("medkit")` retorna `false` porque `slots` está cheio, não por cobrança de moedas.
   - *Correção simples:* esvaziar um slot no teste antes de pedir consumível no rádio (ou testar categoria `"melhorias"`).
2. **`tests/loop_director.gd` (1 falha — causa raiz confirmada):**
   - *Sintoma:* `FAIL: continuous hordes reach campaign-like density early in the canyon` (`loop_director.gd:13`).
   - *Causa raiz:* `scripts/expedition/canyon_director.gd:16` foi rebalanceado para limitar o alvo inicial de horda em `medium` a `20` inimigos (`roundi(20 * waves)`), mas o teste ainda exige `>= 24` nos primeiros 10 segundos.
3. **`tests/platform_controls.gd` (4 falhas em sequência — atenção para Android/Joystick):**
   - *Causa raiz:* após desconectar o controle (`on_joy_connection_changed`), o painel de pausa não expôs um nó chamado `ResumeButton`, caindo no fallback `game.start_run()`, que em perfil virgem dispara a cutscene `cs01` (`CutscenePlayer`), bloqueando os eventos `InputEventScreenTouch` seguintes porque `game.state` não está em `"playing"`. Vale verificar tanto o nome do botão de retomar na pausa quanto garantir `seen_cutscenes` preenchido nos testes de input.
4. **`tests/developer_access.gd` (1 falha de variável de ambiente):**
   - *Causa raiz:* exige `OMO_DEV_TEST_PASSWORD` definida no ambiente do shell para validar o desbloqueio da sessão dev.

#### Categoria B — Testes legados da `0.3.x` superados pela UI/Economia da `0.4.0-dev11` (12 suítes)
Estes testes cobrem contratos antigos que mudaram intencionalmente na `0.4.0-dev11` (ex.: habilidades/armas migradas para Fabricação, escopeta reequilibrada de 3 para 5 chumbos, novo menu principal com Estação + Treino, retratos/camadas de arma com draft direcional):
- `abilities_chances`, `ability_cooldowns`, `camera_dash_mars`, `directional_animation`, `echo_projectile_cap` (esperava 3 pellets na escopeta; atual tem 5), `extraction_vfx`, `infinite_deployables`, `input_flow`, `run_chances`, `shop_music`, `superboss_audio`, `weapon_music`, além dos 2 scripts visuais antigos com timeout (`visual_refresh`, `arsenal_visual_stub`).
- **Recomendação para `TASK-005`:** atualizar as asserções úteis (ex.: `run_chances`, `superboss_audio`) ou arquivar formalmente os scripts obsoletos para que a suíte de CI/QA reflita 100% o design atual.

---

## 4. Auditoria Narrativa e de Conteúdo (`docs/LORE.md` vs. Jogo Atual)

### 4.1 O que já está 100% alinhado à Bíblia Narrativa
- Sequência oficial **`Marte (1–4) → Júpiter (5–8) → Netuno (9–12) → Nexo (13)`** em `scripts/world/planets.gd`, `scripts/core/game.gd`, `scripts/world/planet_encounters.gd` e cenas de mundo.
- Catálogo completo das **9 cutscenes (`cs01`–`cs09`)** em `scripts/narrative/cutscene_catalog.gd` fiel à origem em Urano, Missão Horizonte, +60 anos em suspensão, Marte biológico, Júpiter biomecânico, Netuno híbrido/governo de Urano, Plot Twist (`cs07` / Projeto Híbrido / Berserk), Virada (`cs08` / resistência na Terra) e Nexo (`cs09` / Argos).

### 4.2 Divergências Narrativas Encontradas para Corrigir na `TASK-003`
1. **ANDR-É sem presença física/diálogo na Estação v3:**
   - Em `scripts/station/station.gd:21` e `:45`, apenas `M-8` (`kind=1`) e `ZÉ-K` (`kind=2`) aparecem na planta; a antiga Oficina de `ANDR-É` virou `BANCADA DE FABRICAÇÃO` sem personagem ou falas, embora o retrato procedural de `ANDR-É` (`kind=0`) continue implementado em `scripts/station/station_robot_portrait.gd`.
2. **M-8 com fala única genérica:**
   - Em `scripts/station/station_dialogue.gd:46`, `M-8` exibe apenas `"Põe a arma no balcão. O que voltou inteiro ainda dá serviço."`, sem opção de ouvir seus relatórios táticos sobre Marte, Júpiter e os arquivos confidenciais de Urano em Netuno.
3. **ZÉ-K com ordem antiga dos planetas e vestígios de lore de "Loop Temporal":**
   - Em `scripts/station/station_services.gd:10`, `TALES.rumor` lista Marte, depois **Netuno**, depois **Júpiter**, e ainda não menciona o ruído distante de voz humana no rádio (prenúncio da resistência na Terra / `cs08`).
   - Em `scripts/station/station.gd:23` e `:90`, o título diz `"ESTAÇÃO / MAIS UMA ÓRBITA"` (em vez de `Estação Última Órbita`) e o hint de ZÉ-K fala em `"memórias do Loop"`.
4. **Documentos do Acervo (`scripts/combat/loot_system.gd:7` — `DOCUMENTS`):**
   - Os 3 registros colecionáveis (`mars_log`, `evacuation_log`, `signal_log`) ainda descrevem um loop temporal abstrato em vez de conectar-se aos experimentos biológicos de Marte, à evacuação da Missão Horizonte/Urano e à telemetria do Nexo/Terra.
5. **Fluxo Doca Clássico vs. Experimental vs. `docs/ESTACAO.md`:**
   - Na `0.4.0-dev11`, a Doca abre `CLÁSSICO` (campanha linear iniciando em Marte) vs. `EXPERIMENTAL` (seletor de planetas onde só Marte está liberado e Júpiter/Netuno/Nexo aparecem como `"BLOQUEADO"`). `docs/ESTACAO.md` ainda descreve o seletor antigo de 4 planetas liberados.

---

## 5. Auditoria de Arte, Tipografia e Áudio

1. **Divergência crítica de Tipografia (`AGENTS.md` vs. `ui_theme.tres`):**
   - `AGENTS.md` (Seção 2) define `after_burner_neue` nos títulos e `w95fa` nas interfaces.
   - Porém, `ui_theme.tres` e `scenes/ui/main_menu.tscn` apontam hoje para `fonts/interface_readable.tres` e `fonts/interface_title.tres`, que usam **`PixelifySans.ttf`** (enquanto `cutscene_player.tscn` usa `after_burner_neue`).
   - **Decisão recomendada antes de 11/12:** validar visualmente se o time prefere manter `PixelifySans` pela legibilidade em resoluções baixas (atualizando `AGENTS.md`) ou restaurar `w95fa` + `after_burner_neue`.
2. **Artes pendentes obrigatórias (`TASK-004`):**
   - Diretório `assets/cutscenes/` ainda não existe (`0/18` arquivos `cs01..cs09/p1.png` e `p2.png`). O fallback placeholder garante 100% de jogabilidade caso alguma página atrase, mas a entrega artística é prioridade da Semana 2.
   - Falta adicionar `docs/ROTEIRO_CUTSCENES.md` quando o arquivo integral for disponibilizado.
3. **Conjuntos de sprites provisórios (`assets/drafts/`) ativos em execução:**
   - `assets/drafts/astronaut_directions_v1.tres` (animação direcional de 8 quadros em `skin_catalog.gd`).
   - `assets/drafts/weapons_icons_v1.png` (atlas provisório de armas em `weapon_catalog.gd`).
   - `assets/drafts/items/*-v2.svg` (7 ícones vetoriais de consumíveis/implantáveis em `loot_system.gd` e `shop_screen.tscn`).
   - `assets/optimized/{rover,rocket,particles,terrain,floors}.png` e `scripts/world/pluto_terrain.gd`.
4. **Áudio:**
   - Marte (`mars.wav`), Júpiter (`jupiter.wav`) e Netuno (`neptune.wav`) têm trilhas próprias; o **Nexo** (`scripts/world/planets.gd:23`) atualmente reutiliza `"music": "jupiter"`. Se houver tempo antes do freeze, uma variação sonora/trilha dedicada para `Argos` elevaria o impacto do clímax.

---

## 6. Riscos e Plano de Ação Direto até 17/12/2026

| Prazo | Tarefa | Ações Objetivas | Risco Mitigado |
| :--- | :--- | :--- | :--- |
| **04/12 – 07/12** | **`TASK-003`** (Narrativa na Estação) | Atualizar `station_services.gd`, `station_dialogue.gd`, `station.gd` e `loot_system.gd` (`DOCUMENTS`) com a lore de `docs/LORE.md` (incluindo `ANDR-É`, relatórios de `M-8` e rumores de `ZÉ-K` na ordem Marte→Júpiter→Netuno→Nexo + sinal da Terra). | Campanha parecer desconectada da Estação Última Órbita na banca da incubação. |
| **07/12 – 10/12** | **`TASK-004`** (HQs `cs01`–`cs09`) | Inserir `assets/cutscenes/cs01..cs09/p1.png` e `p2.png` (`TEXTURE_FILTER_NEAREST`) + `docs/ROTEIRO_CUTSCENES.md`; testar em `1152×720` e `1920×1080`. | Placeholders visíveis na build final (com fallback seguro se algum PNG atrasar). |
| **Até 11/12 (Freeze)** | **`TASK-005`** (Polimento & QA) | Corrigir `open_expedition.gd`, `loop_director.gd` e `platform_controls.gd` (pausa/touch pós-cutscene); alinhar decisão da fonte (`w95fa` vs. `PixelifySans`); playtest humano completo Novo Save → Vitória. | Bugs de controle mobile/joystick ou regressões pós-freeze. |
| **15/12 – 17/12** | **`TASK-006`** (Builds & Entrega) | Atualizar `project.godot` e `export_presets.cfg` (incluindo Android `version/name="0.4.0"` e `version/code`), rodar `bake_runtime_art.gd` se necessário, exportar **EXE + AppImage/Linux + APK**, atualizar galeria e `README.md`. | Versão divergente no APK ou pacote contendo arquivos de desenvolvimento. |
