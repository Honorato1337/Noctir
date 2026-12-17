# One More Orbit · lutar ao lado do próprio passado

**Proposta de design para teste · 17/12/2026**

A melhor história para o jogador contar depois de uma partida seria “atraí a horda para o corredor, voltei cinco segundos e ataquei pelo outro lado enquanto meu Eco segurava a saída”. Essa jogada já cabe no sistema de gravação. Eu faria dela o centro da evolução das armas e da composição das hordas.

A inspiração em *Vampire Survivors* está no prazer de atravessar uma multidão com uma combinação que acabou de ficar poderosa. Aqui, a combinação também depende do caminho que o astronauta escolheu nos últimos cinco segundos. Manteria o tiro manual, a opção de tiro automático, o dash e a decisão de quando voltar no tempo.

## O que o jogo já faz

Medi a entrada dos inimigos no Godot 4.8 em dificuldade média. Iniciei cada modo do zero, mantive o jogador e os inimigos parados e avancei a lógica da partida a 60 passos por segundo até a fila inicial esvaziar. O perfil móvel foi simulado no computador. A medição representa a entrada da horda, sem medir a duração do combate ou os FPS.

| Primeira onda | Inimigos | Primeiro grupo | Último grupo |
| --- | ---: | ---: | ---: |
| Marte, campanha no PC | 36 | 0,17 s | 3,42 s |
| Marte, perfil móvel | 24 | 0,17 s | 2,12 s |
| Plutão, sobrevivência no PC | 24 | 0,22 s | 4,22 s |
| Plutão, perfil móvel | 16 | 0,22 s | 4,22 s |

As quatro filas acabam antes de o Eco acumular cinco segundos de histórico. A distância até o jogador ainda espalha os encontros. Minha hipótese é que reservar parte da onda para um segundo ataque daria ao jogador um motivo para mudar de direção e usar o Eco de forma ofensiva.

A campanha tem 13 arenas. A loja oferece três escolhas entre seis módulos básicos, com variações conforme a compatibilidade. O arsenal já tem 11 armas. A próxima oportunidade está em mudar o comportamento de uma arma durante a expedição e deixar o jogador prever essa mudança. As ideias abaixo são propostas para protótipos.

## 1 · Primeiro teste em Marte

Preservar o total da onda, o limite de inimigos e os tempos de extração e loja. Comparar a abertura atual com três grupos na primeira arena.

| Entrada sugerida | PC / móvel | Composição e decisão |
| --- | --- | --- |
| Abertura imediata | 12 / 8 | Gosmas e piranhas chegam por um lado. O jogador escolhe onde concentrar a horda. |
| Aos 5 s ou com metade do primeiro grupo eliminada | 12 / 8 | Um Cuspidor de Ferrugem aparece de lado. O leque força uma mudança de direção e o corredor continua livre de um lado. |
| Aos 10 s ou com metade do segundo grupo eliminada | 12 / 8 | Veio Rubro marca a rota de fuga. O jogador pode sair pela lateral ou voltar ao ponto em que começou a atrair a horda. |

Se a arena ficar vazia, antecipar o grupo seguinte imediatamente. Apresentar o Cuspidor sozinho antes de combinar seus tiros com as explosões. Evitar que a passagem livre termine em parede. O miniboss conserva a regra de entrada após o fim da fila e o percentual de abates.

Aproveitar a lógica de pressão de `scripts/expedition/canyon_director.gd` como referência. Em `scripts/core/game.gd`, a mudança ficaria limitada a chamar um módulo de composição de ondas. O ritmo de Plutão é controlado por `scripts/combat/survival.gd`.

## 2 · Deixar o Eco legível antes de torná-lo mais forte

Quando o Eco estiver pronto, mostrar no chão uma pequena silhueta vazada do astronauta no ponto de retorno. Usar a forma do capacete e um contorno duplo para distinguir a silhueta dos avisos de dano. Oferecer uma opção de ocultá-la. O jogador escolhe se vale a pena voltar antes de gastar a habilidade.

Na campanha o Eco fica disponível uma vez por arena. Em Plutão a recarga é de 45 s. Manter essas regras no primeiro teste. O Eco já registra posição, vida, arma, mira e disparos em `scripts/combat/player.gd`. A primeira comparação deve isolar o efeito da informação visual.

## 3 · Evoluções da expedição

Começar com uma combinação disponível para quem acabou de instalar o jogo. Mostrar a evolução no cartão da loja e ativá-la ao comprar o módulo correspondente. Usar as três ofertas atuais e o prazo de 20 s na campanha ou 10 s na sobrevivência. Sem janela adicional, nova moeda ou botão.

| Combinação sugerida | Mudança visível | Decisão que ela cria |
| --- | --- | --- |
| Vigia + Propulsor · **Tiro de retorno** | O primeiro tiro após o dash deixa uma marca por cinco segundos. Se o Eco acertar o alvo marcado, a bala atravessa mais um inimigo. | Fazer o dash para alinhar a horda antes de rebobinar. |
| Escopeta Ferrugem + Prisma · **Pinça** | Os chumbos do Eco puxam os inimigos comuns para perto dele. Os do astronauta mantêm o empurrão. | Colocar o grupo entre o Eco e o jogador. Manter chefes imunes à atração. |
| Laser + Reator · **Fogo cruzado** | Quando os dois feixes atingem o mesmo alvo em até 0,4 s, ele libera um pulso curto. | Sustentar a mira no mesmo alvo a partir de duas posições. Limitar o pulso a um por segundo. |

Começar pela Vigia. Jogadores que guardarem o Eco para recuperar vida ainda recebem o benefício normal do Propulsor. As outras combinações só entram se a primeira for reconhecida sem tutorial longo. Consultar `scripts/combat/weapon_catalog.gd`, `scripts/combat/weapon_attacks.gd`, `scripts/world/planets.gd` e `scripts/core/economy.gd`.

## 4 · Uma pergunta diferente em cada destino

| Destino | Experimento |
| --- | --- |
| Marte | Onde concentrar a horda? Piranhas fecham distância e o Veio Rubro corta a rota em linha. Reservar um flanco para esquiva. |
| Júpiter | Quando atravessar o anel? Alternar a rajada do Gorila de Íons e a atração do Cubo Gravitacional. Ensinar cada padrão separadamente. |
| Netuno | Qual trecho do chão preciso preservar? O Lodo Glacial marca o caminho e o Louva-Gelo cobre a aproximação. Evitar sobrepor os dois avisos à primeira geada global. |
| Nexo | Que dupla já aprendi a enfrentar? Reunir duas ameaças conhecidas por vez e suspender novas marcas durante o primeiro aviso de cada fase de Argos. |
| Plutão | Quanto risco aceito por uma evolução? A cada terceira horda, oferecer um desvio opcional até um sinal de rádio. Quem o alcançar escolhe uma oferta dirigida à arma atual na próxima loja. |

No Marte Experimental, os ninhos e as dungeons já dão motivos para sair da rota. Uma opção de baixo custo seria o armeiro sugerir um módulo compatível com a arma escolhida antes do embarque. Na volta, Zeka poderia comentar a jogada mais marcante da última saída.

## 5 · Como saber se vale a pena

Testar uma mudança por rodada, primeiro o ritmo da onda, depois a silhueta de retorno e por último a evolução da Vigia. Alternar a ordem das versões entre jogadores. Usar a mesma arma, dificuldade e progressão.

- **Ritmo.** Registrar a maior pausa sem inimigos antes do miniboss e o tempo para chegar até ele. Se o jogador ficar esperando a fila, antecipar a próxima entrada.
- **Intenção.** Anotar posição e vida ao usar o Eco. Perguntar “o que você queria fazer quando voltou?”. Separar resgate, ataque planejado e acionamento acidental.
- **Leitura.** Após uma derrota, pedir que a pessoa identifique o golpe e mostre por onde poderia ter escapado. Repetir com toque, contraste alto e redução de flashes.
- **Vontade de repetir.** No fim, perguntar qual combinação a pessoa tentaria na próxima partida. Registrar se ela escolhe jogar outra vez por iniciativa própria.

Manter no perfil móvel os tetos de 24 inimigos, 120 projéteis hostis e 96 partículas. Conferir `tests/planet_mutants.gd`, `tests/echo_projectile_cap.gd`, `tests/urgency_transport.gd`, `tests/survival.gd` e `tests/mobile_optimization.gd`. A diversão e a legibilidade precisam de partidas com pessoas.
