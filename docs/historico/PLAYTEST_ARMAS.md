# Rodada curta de playtest — Windows

Objetivo: descobrir se o jogador entende as ações e percebe diferenças úteis entre armas e upgrades. Não realizar ajustes numéricos com base apenas em preferências isoladas.

## Preparação

Sugestão inicial: três participantes, incluindo ao menos alguém que ainda não conhece o jogo; 25–35 minutos por pessoa. Identificar como P01/P02/P03, sem registrar nome ou contato na ficha. Não foram enviados convites nem coletadas respostas nesta etapa.

No computador atual, `tmp/week1-baseline/JOGAR-PLAYTEST.ps1` abre a cópia de testes com seis armas liberadas, áudio e progressão normais, usando arquivos descartáveis e diretórios de usuário separados. O script depende do Godot instalado neste computador e não é um instalador para distribuição.

```powershell
& '.\tmp\week1-baseline\JOGAR-PLAYTEST.ps1'
# Segunda sessão: quatro níveis de dano, dois de cadência e uma calibração por arma.
& '.\tmp\week1-baseline\JOGAR-PLAYTEST.ps1' -Intermediate
```

Abrir o arsenal para escolher a arma principal ou a reserva. Nenhuma arma precisa ser comprada. A build intermediária humana tem atributos e calibração; módulos temporários continuam sendo escolhas durante a partida. Não é idêntica à build com módulos fixos usada na simulação controlada anterior.

## Roteiro

1. **Primeiro contato, 5 minutos:** pedir apenas “prepare uma expedição para Marte e tente sobreviver”. Não explicar os controles antes. Anotar onde pede ajuda, o que procura e quanto demora para embarcar e disparar. Intervir se houver bloqueio; registrar a intervenção.
2. **Comparação, 12–15 minutos:** testar cada classe por cerca de dois minutos no Médio, retornando à estação entre tentativas. Usar Tab para a arma desejada. Comparar a mesma região e parar no tempo combinado ou na morte; não tratar diferença de sorte como diferença da arma.
3. **Progressão, 5–8 minutos:** repetir duas armas na sessão intermediária. Perguntar o que mudou antes de revelar os bônus. Observar se consulta e compreende as comparações de compra.
4. **Conversa final, 3–5 minutos:** registrar respostas abertas e avaliações de 1 a 5 (1 ruim/difícil, 5 bom/claro). Não sugerir que alguma arma deveria parecer fraca ou forte.

Alternar a ordem para reduzir aprendizado e fadiga: P01 começa com pistola/corpo a corpo; P02 com escopeta/rifle; P03 com SMG/metralhadora. Todos testam as seis, mantendo essa rotação.

Perguntas: “O que você tentou fazer?”, “Como percebeu que a passiva funcionou?”, “Em que situação escolheria esta arma?”, “Qual melhoria mudou sua forma de jogar?”, “O que aconteceu quando você morreu?”, “Que informação faltou ou atrapalhou?”. Ao fim, perguntar quais duas armas escolheria e por quê.

## Registro e decisão

Ficha: `tmp/week1-baseline/FICHA-PLAYTEST.csv`. Uma linha por arma/build. Os campos vazios são respostas humanas ainda não coletadas. Registrar contexto da morte e erros de compreensão, além das notas; não avaliar somente abates.

Priorizar para a próxima proposta problemas que se repetirem em duas pessoas ou impedirem uma ação essencial. Isso é um critério de triagem de amostra pequena, não uma conclusão estatística. Diferenciar problema de interface, aprendizado, preferência, equilíbrio e bug. Submeter mudanças antes de implementar.

## Triagem automatizada complementar

O script descartável `tmp/week1-baseline/project/tests/live_playtest.gd` usa renderização Windows, IA ativa, hordas e boss de Marte. Executa seis armas em duas builds, por até dez segundos de simulação ou a primeira morte, com limite de vinte segundos reais por cenário. O bot mira o alvo mais próximo e aproxima-se conforme o alcance da classe; não usa dash, Eco ou consumíveis. Isso limita fortemente a interpretação dos resultados.

As builds automatizadas incluem Plasma, Reator e Prisma quando compatível. Spawns, caminho e decisões do bot não equivalem a partidas humanas nem oferecem condições suficientes para ranquear armas. O teste procura erros de execução e registra vida, abates, pressão e dano ao boss. Não mede FPS de forma confiável e não demonstra diversão ou acessibilidade.

Resultados automatizados ficam separados em `tmp/week1-baseline/project/tmp/live-playtest-results.json`, com log em `tmp/week1-baseline/logs/live-playtest.log`. Nenhum desses valores preenche as notas da ficha humana.
