# One More Orbit — Loop e dungeons / Windows 0.4.0-dev1

Abra `OneMoreOrbit.exe` em Windows 64 bits. A estação usa a planta do croqui: acervo à esquerda, bancada na parte superior, armeiro abaixo da bancada, foguete no lado direito e bar no rebaixo inferior direito. Os atalhos F1 a F5 também abrem os serviços. A bancada é uma área de trabalho sem NPC.

O armeiro é um robô baixo, musculoso e desgastado. Zé-K tem seis lentes, cabos laterais e colete vermelho; o diálogo usa retrato animado, prateleiras, balcão e falas abaixo da cena. As folhas de quatro quadros e os prompts estão em `assets/drafts/station-v2/`. São artes temporárias criadas com a ferramenta integrada imagegen. Mina, torreta e baliza têm animações próprias de instalação e atividade. Ninhos pulsam sobre restos de estruturas humanas; capacetes, trilhas, cabos e marcas de contagem reforçam a história em Marte.

## Roteiro de avaliação

1. Caminhe pelos cinco serviços e confira F1–F5. Entre no bar, mude a fala e observe a animação. Abra a bancada, troque entre armas, calibração, armaduras e módulos de expedição. Os materiais têm ícones, quantidades e nomes ao passar o cursor.
2. Equipe uma arma já fabricada no arsenal com duplo clique. Mire para cima, baixo, esquerda e direita com a escopeta. O corpo da arma é único, o clarão é separado e o Eco usa a mesma apresentação. O dano e a cadência não foram alterados.
3. Na doca, selecione Marte Experimental e escolha a dificuldade. Compare a pressão no início e depois de 40 segundos sem destruir um ninho. Eliminar um ninho reduz a pressão acumulada. A passagem final abre após os sete ninhos principais, mesmo que ainda haja criaturas na região.
4. Nas bifurcações, procure os elevadores do HAB-03, da mina secundária e do laboratório do sinal. Use o comando indicado para entrar. Cada interior tem corredores distintos, minérios, ondas anunciadas e um guardião. O elevador retorna ao canyon; entrar é opcional e não altera a exigência dos sete ninhos. Cada interior pode ser tentado uma vez na mesma run.
5. Colete recursos e Coins, e compare extração, derrota e retorno à estação. O acervo deve refletir a tentativa encerrada; um novo Loop começa com armas e armadura permanentes, sem os módulos temporários da run anterior.
6. Para relatar quedas de FPS, compare trechos em uma mesma resolução. Ao sair da run, use **Configurações → Relatórios de desempenho**. Informe a área, resolução, equipamento e concentração de inimigos. Superfície e subsolo são identificados separadamente nos relatórios locais.

## Regra do Loop

Não há salvamento de posição, horda, inventário temporário ou avanço no meio da run. Uma morte com chances restantes ainda pertence à mesma run. Ao terminar, um único recibo grava recursos coletados, diagramas, documentos, progresso de missão e recompensas. Missões concluídas pagam SpaceCoin no encerramento; uma missão incompleta pode continuar na próxima run elegível.

Os Coins de pontuação e os Coins conquistados e não gastos são pagos integralmente na extração. Na derrota, abandono ou reinício, paga-se metade desse total, arredondada para baixo. O saldo que já estava na estação é preservado. O crédito inicial do comunicador é gasto primeiro e nunca entra no pagamento permanente. Compras na estação e configurações continuam sendo operações próprias, fora da progressão da run.

Se a gravação falhar, a transação reverte os créditos em memória e guarda o recibo para tentar novamente. Outro Loop não descarta um recibo ainda pendente. O formato 2 mantém leitura e verificação dos saves anteriores, usa backups existentes e protege os novos campos contra gravação por versões antigas.

## Recursos e receitas

Ferrita e quartzo aparecem em todos os destinos. Cada destino tem mais dois minérios próprios:

| Destino | Minerais exclusivos |
| --- | --- |
| Marte | Hematita marciana e olivina vermelha |
| Netuno | Criolita boreal e azurita |
| Júpiter | Fulgurita e magnetita |
| Nexo | Nexita e prisma |
| Plutão | Carbono gélido e glacialita |

Atire nos depósitos e recolha os fragmentos. O rendimento aumenta conforme o destino e a dificuldade; no subsolo, os depósitos rendem o dobro. Inimigos fornecem sucata ou fibra, com quantidade maior em dungeons. Guardiões dão material extra, e concluir a dungeon libera suprimentos, Coins e uma rolagem adicional de descobertas.

Chances iniciais por evento: 0,5% de diagrama em miniboss, 1% em boss principal e 2% adicionais na conclusão de dungeon. A conclusão de dungeon tem 8% de chance de documento. São valores de playtest, sujeitos a balanceamento humano. Diagramas desbloqueiam receitas permanentes; a bancada consome os materiais, fabrica armas, calibra dano, produz armaduras de +1/+2 corações e módulos que aumentam a mineração ou disponibilizam um kit inicial. Armas e calibrações já adquiridas são preservadas. A estrutura de recompensas distingue a origem para adicionar vídeos/K7 futuramente; há documentos de texto jogáveis no acervo.

## Arquivos do playtest

- `relatorios/`: medições gráficas controladas e seus limites.
- `validacao/`: resultados dos testes de Loop, perfil, combate, navegação, interface e exportação.
- `licencas/`: licenças e créditos dos recursos de tipografia.
- `MANIFESTO.json`: versão, referência de código e hash do executável.

## Medição da horda

Teste curto em Windows, Intel Core i5-1035G1 e Intel UHD, 1152×720, Compatibility, sem VSync, personagem imóvel e invulnerável, IA e tiros ativos. Comparou a integração da nova etapa com a versão que evita atualizar sprites invisíveis de outros planetas e limita a pose dos inimigos comuns de Marte a 30 Hz. O movimento, a colisão e o limite de 80 criaturas permanecem iguais.

| Cenário | Integração | Versão final | p95 final |
| --- | ---: | ---: | ---: |
| Canyon, 48 inimigos | 78,3 FPS | 119,2 FPS | 14,0 ms |
| Canyon, 80 inimigos | 44,4 FPS | 100,8 FPS | 16,4 ms |

O teste tem aquecimento de 1,2 s e amostra de pelo menos 120 quadros e dois segundos. Também houve variação em cenários sem inimigos, então a diferença entre execuções não pode ser atribuída integralmente à mudança visual. Os quadros mais lentos e as partidas longas ainda precisam de avaliação humana; não há promessa de 60 FPS constantes. Arquivos brutos: `runtime-loop-v4.json` e `runtime-loop-v4-visuals.json`.
