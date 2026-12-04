# Otimização Windows — 03/11/2026

Foram reduzidos custos de CPU da interface e das consultas do canyon. As artes, dimensões das arenas e limites de partículas existentes foram preservados. A grade de colisão de projéteis e os limites de efeitos já existiam e foram mantidos.

## Alterações

- `scripts/ui/hud_visual.gd`: estilos imutáveis são reutilizados por cor; as substituições de tema só ocorrem quando o estilo muda. O painel de detalhes monta textos apenas quando aberto, com atualização imediata ao abrir. A interface visual deixa de atualizar seu layout quando está oculta. O HUD já tinha atualização limitada a 30 Hz: a redução retira até 180 criações de estilos por segundo nesse fluxo, além das invalidações de tema correspondentes.
- `scripts/expedition/canyon_routes.gd`: índice espacial de células de 512 unidades seleciona as áreas próximas antes do teste exato nos polígonos originais. Não há aproximação dos limites nem mudança da navegação.
- `scripts/combat/enemy.gd`: percepção de obstáculos no Windows passa a ter intervalo de 100 ms para inimigos comuns e 50 ms para bosses. O modo móvel já possuía intervalo de 200 ms. Movimento, colisões e danos continuam sendo processados a cada passo físico; a decisão de procurar um caminho pode reagir com esse pequeno intervalo.

## Medições

Godot 4.7.2, benchmark headless em cópia isolada. Tempos locais de funções, não uma medição de FPS do jogo inteiro.

| Operação | Antes | Depois | Redução observada |
| --- | ---: | ---: | ---: |
| Atualização do HUD, mediana de cinco lotes de 500 chamadas | 5,965 ms | 2,854 ms | aproximadamente 52% |
| Consultar 10 mil pontos do canyon, varredura original versus índice na mesma execução | 131,224 ms | 87,977 ms | aproximadamente 33% |

Os 10 mil resultados geométricos coincidiram com a varredura original. Há variação de tempo entre lotes e carga do computador; esses percentuais não representam aumento equivalente de FPS nem medem carregamento, memória ou GPU.

## Validação

Passaram as baterias de orçamento de desempenho (6 verificações), HUD (20), expedição aberta/mineração/modo desenvolvedor (50) e smoke de campanha (219). O teste da grade existente encontrou todos os impactos e usou 1.435 candidatos em vez de 60 mil na amostra. Esse resultado confirma a otimização anterior; não é uma alteração nova desta etapa.

Scripts reproduzíveis: `tests/hud_benchmark.gd` e `tests/canyon_spatial_budget.gd`. Logs: `tmp/week1-baseline/logs/perf-before.log` e `optimized-*.log`.

Para a próxima investigação, distinguir demora de carregamento de queda de FPS durante hordas e medir uma partida gráfica representativa no computador afetado. Esta etapa não declara redução de memória ou tempo de abertura, pois esses ganhos não foram medidos. A percepção de obstáculos deve ser observada em combate junto a coberturas; suas colisões continuam imediatas.
