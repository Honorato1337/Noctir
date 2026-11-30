# Auditoria visual — One More Orbit

Data: 03/11/2026. Plataforma desta etapa: Windows. O objetivo é melhorar leitura, distinção de objetos e apresentação, preservando a identidade de pixel art e os sistemas funcionais.

## O que foi observado e o que é recomendação

A base desta análise é o código de interface e renderização, a referência do setor de design enviada pelo usuário, a proposta aprovada de arsenal/HUD e capturas do projeto. A estação revisada foi renderizada e inspecionada em uma cópia com perfil isolado. Os problemas de nomes cortados e imagem encostando no nome foram relatados pelo usuário e precisam também ser conferidos na versão final em diferentes tamanhos de janela. O vídeo deve ser interpretado como evidência visual da situação gravada, sem inferir desempenho ou capacidade de leitura de todos os jogadores a partir dele.

Não existe uma fonte ou quantidade de detalhe universalmente correta para todos os jogos. Há, porém, orientações verificáveis para tornar informação importante mais perceptível:

- Texto precisa ser legível no tamanho em que aparece na tela. Reduzir a fonte sem limite para caber pode substituir um corte por outro problema: informação pequena demais. A XAG 101 orienta tamanho, espaçamento e configuração do texto; sua medição usa a altura visível dos caracteres, que não equivale necessariamente ao `font_size` configurado no Godot. [Microsoft — XAG 101](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/101).
- Elementos importantes precisam se distinguir do fundo nas situações em que são usados, inclusive durante a ação. A cor escolhida isoladamente não prova contraste adequado; é preciso avaliar o par elemento/fundo. [Microsoft — XAG 102](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/102).
- Cor deve reforçar identificação, com apoio de forma, símbolo, texto ou outro canal. Azul e laranja são uma escolha aprovada para este projeto; não são uma convenção universal obrigatória para consumíveis e equipamentos. [Microsoft — XAG 103](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103).
- Escala fracionária pode gerar pixels de espessuras desiguais. O Godot oferece escala inteira e políticas de viewport para controlar esse efeito, com consequências para área visível e barras nas bordas. Trocar apenas o filtro de textura não resolve todos os casos. [Godot — Multiple resolutions](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html).

Aplicar essas orientações não constitui certificação de acessibilidade. Preferência estética, facilidade de aprender os símbolos, conforto e leitura durante hordas continuam exigindo validação humana.

## Identidade a preservar

A referência apresenta astronautas compactos, capacete dominante e visor escuro; veículos e personagens compartilham contornos navy e volumes em poucos tons. Superfícies claras lilás/azul, vidro teal e brilhos pequenos compõem uma família coerente. O código já registra essa direção em `pixel_art_import.gd`: contorno `#12173d`, metais `#6b74b2`, `#909edd`, `#c1d9f2` e vidro `#53a1ad`, além das paletas de cada planeta.

Os objetos precisam manter tamanho relativo, perspectiva, espessura aparente dos contornos e iluminação compatíveis. O fundo deve servir de contexto para astronauta, inimigos e projéteis. A presença humana anterior nos planetas pode ser contada por infraestrutura e objetos cotidianos, sem transformar cada elemento em um letreiro.

O JPEG enviado é uma referência de direção artística. Não é uma especificação confiável da resolução nativa ou dos quadros de animação: compressão e ampliação de imagem alteram cores e bordas. A integração definitiva deve usar os arquivos-fonte transparentes produzidos pela equipe de arte.

## Diagnóstico por área

| Área | Evidência / problema | Direção recomendada | Prioridade | Dificuldade | Risco / verificação |
| --- | --- | --- | --- | --- | --- |
| Arsenal e slots | A versão anterior repetia atributos, troca e passiva em todas as cartas; o relato aponta nomes incompletos e texto próximo da imagem | Slots Reserva/Principal com opções compatíveis; imagem predominante; um painel de inspeção; confirmação explícita; espaçamento reservado para imagem e nome | P1 | Média | Compra e seleção precisam continuar usando Progression; inspecionar nunca pode gastar ou equipar |
| Ajuste de texto | A proposta usava W95F e larguras rígidas; trocar fonte altera métricas | Medir texto, adaptar largura/espaçamento e reduzir tamanho somente até um limite legível; quebrar por palavra ou reorganizar o painel, nunca cortar uma palavra arbitrariamente | P1 | Média | Conferir nomes longos, acentos, fontes substitutas e todas as resoluções Windows oferecidas |
| HUD | Vários contadores, instruções e avisos disputavam atenção com o combate | Vida, objetivo, armas, inventário e habilidades visíveis; secundários sob consulta; boss, perigo e falha de salvamento continuam perceptíveis | P1 | Média | Não esconder um estado necessário para sobreviver; validar foco, pausa e remapeamentos |
| Consumíveis e equipamentos de chão | Ícones pequenos e tratamento parecido dificultam distinguir categorias | Consumíveis: aura azul e base circular. Equipamentos: aura laranja e base angular. Reforçar com silhuetas próprias e o espaço de inventário correto | P1 | Baixa–média | Auras não devem encobrir projéteis ou imitar avisos de ataque; verificar em tons de cinza e sobre cada planeta |
| Tipografia global | A face retro acompanha o estilo, mas não garante leitura; a percepção de inadequação também é relato do usuário | Testar fonte de interface mais legível e manter identidade por composição, sprites e cor; usar fallback e métricas reais | P1 | Média | `SystemFont` varia conforme a máquina; verificar português e considerar fonte distribuída com licença adequada para consistência futura |
| Menu inicial | O usuário o considera pobre; a base apresenta três ações funcionais e pouca ambientação | Uma composição forte com astronauta/mundo/estação, hierarquia do título e três ações claras; movimento discreto apenas se não competir com foco e texto | P2 | Média | Mais botões ou efeitos não são melhoria por si só; preservar navegação e tempo para entrar no jogo |
| Estação orbital | Era identificada por títulos e frases; o centro acumulava informação estática | Quatro marcos pictóricos, atalhos com imagens, nomes apenas ao se aproximar, doca reconhecível e pistas de vida humana | P2 | Média | Manter rotas e balcões físicos; não criar decorativo que pareça uma nova interação funcional |
| Texturas de chão | Repetição de detalhes finos pode disputar atenção com alvos pequenos | Reduzir contraste e frequência do ruído decorativo, preservar silhuetas e diferenciar materiais por massas maiores | P2 | Média | Não escurecer atores ou perigos junto do cenário; testar cenas estáticas e ação real |
| Pedras e paredões | Decoração, cobertura e limite de navegação podem parecer equivalentes | Separar visualmente rocha decorativa de cobertura real; iluminar bordas importantes; manter desenho e colisão correspondentes | P2 | Média | Nenhum bloqueio invisível; verificar dash, navegação e tiros perto de curvas |
| Ícones individuais | Auras distinguem categoria, mas não resolvem semântica de cada objeto | Kit com símbolo médico, bomba com silhueta própria, escudo reconhecível; mina baixa, torreta com cano/base e baliza com antena. Mesmo grid e perspectiva | P2 | Média | Precisa de teste de identificação sem ler nomes; não tratar a aura como redesign completo dos sete ícones |
| Astronauta e skins | A referência oferece uma silhueta forte; o catálogo possui identidades e animações existentes | Refinar volumes e poses mantendo capacete, visor e proporções; apresentar skins por imagem/seleção, sem nomes decorativos obrigatórios | P2 | Alta | Preservar âncoras da arma, hitbox, sombra e posição dos pés; skins cosméticas não se tornam armaduras |
| Inimigos e bosses | Classes e fases existem, mas a unidade visual deve ser avaliada em cada encontro | Silhuetas e antecipação de ataques distinguíveis, leitura de dano e fases, sem depender só da cor | P2 | Alta | Não prometer remodelagem de todos os bosses nesta entrega; revisar individualmente e preservar a IA funcional |
| Animação | Um ciclo novo não garante que todos os estados estejam cobertos | Validar idle, caminhada, ação, dano e morte conforme o sistema existente; frames com dimensão e apoio consistentes | P2 | Média–alta | Evitar salto de origem, deslizamento dos pés, arma solta e flashes excessivos; medir legibilidade em movimento |
| Configuração visual | Estilo e tamanho confortáveis variam por jogador e monitor | Oferecer escala de texto/interface e contraste ajustáveis, preservando conteúdo e ação | P2 | Média–alta | Não está concluído apenas pela troca de fonte; medir texto visível em capturas e testar ampliação |
| Arte ambiental avançada | Novos marcos humanos já contam parte da história | Expandir variação por planeta, animações ambientais discretas e pequenos detalhes de narrativa visual | P3 | Alta | Só após leitura e desempenho estarem estáveis; evitar adicionar ruído e custo de produção sem benefício perceptível |

Não foi comprovado nesta auditoria um P0 de estabilidade causado pela arte. Se vida, ameaça, objetivo ou ação obrigatória ficarem impossíveis de ler/acionar em uma resolução suportada, isso passa a ser bloqueio de entrega P0. O restante das prioridades acima não deve ser confundido com defeitos críticos já demonstrados.

## Organização visual proposta

### Menu e estação

O menu deve comunicar aventura espacial perigosa em uma composição, sem explicar o jogo inteiro. Uma cena com silhuetas claras e três ações preserva a entrada rápida. O texto pequeno da interface não precisa imitar uma fonte de sprite para que o jogo continue sendo pixel art.

Na estação, os quatro serviços precisam ser reconhecíveis antes da leitura: ferramenta/forja, arma/arsenal, caneca/bar e foguete/doca. Paredes, piso e linhas de circulação ficam em contraste menor que robôs, sinais e ações. A revisão de `station.gd` mantém os limites, balcões e serviços; `station_visuals.gd` acrescenta pictogramas, doca, janela, traje de manutenção, fotografia, mudas e bagagens. Nenhuma dessas pistas cria uma nova mecânica.

### Arsenal, HUD e informação sob demanda

No arsenal, o nome nunca deve invadir a imagem. O quadro da imagem, o nome e os atributos precisam ter regiões próprias. Um slot selecionado filtra as alternativas; cursor, foco e seleção mostram o mesmo painel. Confirmar continua sendo uma ação separada. A comparação usa valores e sinais, sem chamar toda seta positiva de uma arma objetivamente melhor: alcance, dispersão, cadência e comportamento atendem a papéis diferentes.

No combate, nomes e explicações longas dão lugar a imagens e estados curtos. Os dois slots mostram o que está equipado; a arma ativa deve ser reconhecível por contorno/estado, além da cor. O comando Tab permanece para armas; 1 e 2 permanecem para consumíveis e 3 para equipamento de chão. Erros de salvamento, boss e perigo não devem desaparecer por uma limpeza puramente estética.

### Itens e cenários

Azul/círculo e laranja/base angular são camadas de identificação de categoria. Silhueta, tamanho e pictograma precisam continuar distinguindo os itens dentro de cada grupo. O brilho deve ser contido, com o centro do item nítido. Projéteis hostis e avisos de ataque precisam de uma linguagem diferente para não parecerem recursos coletáveis.

No cenário, reduzir o contraste de textura não equivale a apagar o mundo. Rochas grandes, caminhos, jazidas e instalações podem ser reconhecíveis por massa, contorno e disposição. O que deve recuar é a informação fina repetida que disputa com o combate. Paleta, iluminação e densidade podem variar por planeta sem abandonar a família visual do projeto.

## Situação desta entrega e limites da análise

| Componente | Situação documentada |
| --- | --- |
| Estação física | Implementada; 19 verificações aprovadas e captura da versão integrada revisada. Idle discreto dos robôs e quatro serviços preservados. Onze verificações adicionais de mouse cobrem entrada, serviços, conversa e retorno da pausa |
| Arsenal/HUD e identificação dos itens | Integrados: 16 verificações do arsenal e 20 do HUD aprovadas. Seleção por slots, comparação, confirmação e inspeção por cursor/foco; consumíveis azuis/circulares e equipamentos laranja/angulares. Capturas da versão combinada em `tmp/week1-baseline/logs/visual-*.png` |
| Fonte global, arte do menu e sprite animado novo | Integrados e importados no projeto. Fonte de interface legível, título separado, menu ilustrado e rascunho de caminhada com oito quadros; seis ícones temporários de armas. Nove verificações da revisão visual, oito de animação e catorze de skins aprovadas |
| Política completa de escala, contraste e acessibilidade configurável | Recomendada; não certificada nem considerada concluída nesta auditoria |
| Ícones de itens | Sete rascunhos individuais integrados ao inventário, chão, comunicador, equipamentos instalados e loja; capturas e detalhes na etapa seguinte |
| Remodelagem de todos os inimigos e bosses | Não concluída e não prometida por esta etapa; requer revisão e produção individual |
| Armaduras | Somente preparação visual futura. Não adicionar defesa, durabilidade, raridade ou economia sem especificação própria |

Os sprites temporários devem ficar separados dos arquivos finais da equipe. Oito quadros novos, por exemplo, não provam suporte a oito direções ou a todos os estados de combate. É necessário conferir o mapeamento de estados e a integração real.

## Critérios para aceitar a revisão

1. Nomes de armas, botões e instruções obrigatórias ficam completos, sem quebra arbitrária de palavra e sem sobreposição com imagens.
2. Troca e compra de equipamento preservam compatibilidade, preços, transações e salvamentos; inspeção não executa essas ações.
3. Consumível e equipamento podem ser diferenciados sem depender apenas de azul/laranja e continuam legíveis em cada planeta.
4. Vida, perigos, boss, objetivo e problemas de salvamento permanecem perceptíveis durante hordas e menus sobrepostos.
5. Navegação por foco oferece as mesmas características da inspeção por cursor; os comandos exibidos acompanham remapeamentos.
6. Não há filtros ou overlays reduzindo por engano o destaque de jogador, inimigos, tiros e coletáveis.
7. Escala e tipografia são avaliadas nas resoluções Windows oferecidas e em texto com acentos. Medir corpo visível dos caracteres, não apenas o número no editor.
8. Novas animações não deslocam âncora, arma, hitbox ou apoio dos pés entre quadros; skins existentes continuam selecionáveis.
9. Um teste humano curto pede identificação de itens, escolha de arma e retorno à estação sem explicação verbal prévia. Registrar erros de interpretação e tempo para encontrar ações, sem inventar uma taxa de sucesso antes do teste.

Depois dessa validação, priorizar os ajustes observados em jogo antes de produzir mais detalhe ambiental ou remodelar toda a biblioteca de personagens.

## Evidência adicional e interações

O vídeo enviado tem 27,53s. Foram inspecionados seis quadros distribuídos em 0,55s, 5,51s, 11,01s, 16,52s, 22,02s e 26,70s, extraídos sem alterar o arquivo original. Ele mostra o trabalho da equipe em três silhuetas de rocha e quatro vistas do astronauta, com contornos escuros e sombreamento por massas. Isso reforça a necessidade de distinguir rocha pequena, pilha triangular e cobertura arredondada e de planejar animações por direção; o rascunho atual de oito quadros é um ciclo de caminhada, não uma biblioteca completa de quatro direções.

Após o pedido para retornar as interações, a validação gráfica confirmou onze casos com eventos reais de mouse: entrada pelo menu, abertura dos quatro serviços, retorno por seus botões, conversa no bar e saída da pausa para a estação. As conversas e serviços foram preservados; reduzir texto permanente não deve retirar ações. A prévia interativa do chat foi mantida, com fonte mais legível e quebra somente entre palavras.

A revisão também distinguiu o ícone de equipamento de um quadro de disparo/efeito: a imagem pequena da pistola anterior parecia um efeito de energia, e a da escopeta enfatizava disparos. A interpretação visual motivou rascunhos de silhuetas de armas para inspeção; isso é uma decisão artística orientada por legibilidade, não uma regra universal de aparência.

### Inspeção e preservação dos comandos

O botão de informações permanece clicável. No combate, **I** abre/fecha a inspeção e oferece entrada deliberada no foco de interface; no controle, o padrão é **direcional para cima**. O comando pode ser remapeado pelas configurações existentes. Tab continua trocando armas. Após clicar no HUD, o foco do mouse é liberado para que Espaço continue acionando o dash. Clicar nos controles do HUD não dispara a arma por acidente. O bloqueio também aguarda o primeiro posicionamento dos controles para não impedir o disparo/Eco quando o ponteiro começa no canto da janela.

A bateria de smoke com 219 verificações passou após essa integração. Os testes de armas e do efeito original da escopeta também passaram. As capturas e os testes foram produzidos em cópia isolada com perfil de teste; isso não substitui a validação humana de leitura e diversão, ainda pendente. A política completa de escala de interface, ciclos direcionais independentes e o redesenho dos inimigos continuam como trabalho recomendado.

O teste adicional de controles passou com 24 verificações no renderizador Windows, incluindo remapeamento, controle, resoluções e entrada simulada por toque. Em headless, quatro casos de toque falharam; o mesmo comportamento já estava registrado no log anterior de 02/11 e não se reproduziu na execução gráfica. Isso não constitui validação de uma versão para celular. A importação no editor terminou, mas registrou dois avisos de erro de configuração do preset de exportação 2 (`include_filter` ausente); essa configuração deve ser conferida antes de uma futura exportação. Nenhum executável foi exportado nesta revisão.

## Etapa seguinte — itens e direção do astronauta

**Atualização de tipografia:** após a avaliação do usuário, a interface passou da fonte de sistema para Pixelify Sans, com desenho pixelado e pesos distintos para texto e título. A configuração de rasterização foi revista para preservar os traços menores em janelas reduzidas. Fonte, licença e justificativa estão em `fonts/pixelify_sans/README.md`; capturas atuais em `docs/media/pixel-font/`. As observações anteriores sobre a fonte de sistema registram a versão anterior da revisão.

A etapa autorizada de refinamento está descrita em [Refinamento de itens, cenário e animação](REFINO_VISUAL_ITENS_E_ANIMACAO.md). Foram acrescentados os sete ícones temporários, cartões ilustrados do comunicador, diferenciação entre fragmento decorativo/cobertura/cristal e oito quadros de caminhada de costas. O astronauta agora alterna entre duas vistas desenhadas, com espelhamento lateral; o Eco reproduz a vista registrada. Isso amplia a animação sem representar uma biblioteca completa de estados ou quatro ciclos direcionais independentes.

As 490 verificações dessa etapa passaram em cópia isolada, incluindo cliques reais no pedido ilustrado e entrega no chão. A opção de janela 1920×1080 foi limitada a 1813×1020 pela área útil do monitor; quatro opções menores foram examinadas no tamanho solicitado. Detalhes, limites e capturas estão no relatório da etapa. Reconhecimento dos itens e leitura durante hordas aguardam o teste humano já previsto.
