# Refinamento visual — itens, cenário e animação

Etapa implementada em 03/11/2026 para Windows, após autorização. O objetivo foi dar formas próprias aos objetos e melhorar a leitura em jogo, aproveitando os sistemas existentes. As capturas abaixo são do Godot com recursos realmente integrados; a distribuição alinhada de itens é uma preparação de revisão, não uma mudança nas probabilidades de drop.

## Entrega

- Sete ícones temporários: kit médico, bomba, escudo, sobrecarga, mina, torreta e baliza. As fontes anteriores foram preservadas. As novas referências são compartilhadas pelo inventário, loja, chão, comunicador e equipamentos instalados.
- Consumíveis mantêm círculo azul; equipamentos mantêm moldura/base laranja. Cada item tem sua própria silhueta para acrescentar identificação além da cor.
- O comunicador apresenta imagem, nome completo e preço em regiões separadas. O raio da roda aumenta nas páginas ilustradas, mantendo espaço para os cartões. A navegação, os custos e a entrega no chão permanecem nos sistemas existentes.
- Fragmentos decorativos do canyon agora são baixos e discretos; não usam a mesma imagem dos blocos sólidos. Coberturas mantêm volume e contato escuro com o chão. Minérios usam cristais facetados, veios claros, fissura de dano e um breve retorno visual ao receber tiros.
- O astronauta recebeu oito quadros de caminhada de costas, alinhados à base do ciclo frontal. A seleção de vista acompanha movimento ou mira, com espelhamento lateral. O Eco guarda o nome da animação para reproduzir a vista correta. A skin Guanapo mantém seus recursos originais.

Os limites dos caminhos, a navegação, as colisões do jogador, atributos, preços e IDs de salvamento não foram alterados por esse refinamento.

## Capturas

### Conjunto de itens

![Rascunhos dos sete itens](../media/legibility/item-sheet.png)

### Itens no chão e equipamentos instalados

![Itens e equipamentos na expedição](../media/legibility/items-and-devices.png)

### Minério recebendo dano

![Cristal e retorno visual de impacto](../media/legibility/ore-impact.png)

### Comunicador ilustrado

![Equipamentos no comunicador](../media/legibility/radio-equipment.png)

![Consumíveis no comunicador](../media/legibility/radio-consumables.png)

### Loja entre arenas

![Suprimentos e equipamentos com o mesmo conjunto de ícones](../media/legibility/shop-0.png)

### Vista de costas em execução

![Caminhada de costas](../media/legibility/back-walk.png)

### Menor resolução Windows configurável

![Menu em 960 por 600](../media/legibility/menu-0.png)

![Arsenal em 960 por 600](../media/legibility/arsenal-0.png)

![HUD em 960 por 600](../media/legibility/hud-0.png)

## Verificação

Godot 4.7.2, renderizador Compatibility/OpenGL no Windows. Testes executados em cópia isolada, com configuração e perfil de teste. Nesta etapa passaram **490 verificações**: 461 funcionais/regressões e 29 na revisão gráfica. Contam-se somente as execuções finais, sem duplicar repetições.

| Bateria | Verificações aprovadas |
| --- | ---: |
| Direção, alinhamento e Eco | 10 |
| Animação frontal existente | 8 |
| Skins e persistência | 14 |
| HUD e foco | 20 |
| Revisão visual anterior | 9 |
| Terreno, colisões e rotas das treze arenas | 40 |
| Canyon aberto, mineração e modo desenvolvedor | 50 |
| Smoke da campanha e sistemas existentes | 219 |
| Escopeta | 25 |
| Armas e música | 16 |
| Comunicador e expedição experimental | 39 |
| Cliques reais na estação e pausa | 11 |
| Revisão gráfica, resoluções e pedido com clique real | 29 |

O clique no cartão ilustrado foi enviado como evento real de mouse, atravessando seus elementos visuais, e confirmou um pedido. A entrega posterior acrescentou o item ao chão sem preencher automaticamente o inventário. Os testes da expedição também confirmaram cobrança única, recusa quando cheio, fechamento por Escape e ausência de disparo acidental ao comprar.

Foram examinados menu, estação, arsenal e HUD nas cinco opções de resolução. Quatro rodaram no tamanho solicitado: 960×600, 1152×720, 1280×720 e 1600×900. A opção 1920×1080 rodou em janela a **1813×1020**, reduzida pela política existente para caber na área útil deste monitor; não se declara validação nativa de tela cheia Full HD por esse teste. Os comandos conferidos permaneceram dentro da área visível. Algumas informações do arsenal continuam em área rolável, com retorno à estação sempre acessível.

Logs finais: `tmp/week1-baseline/logs/item-art-*.log` e `legibility-review.log`. Os originais das capturas ficam nessa mesma pasta; as imagens revisadas foram copiadas para `docs/media/legibility/`.

## Arte e limites

Os ícones são fontes vetoriais de pixels editáveis em `assets/drafts/items/`. A nova caminhada de costas foi produzida com a ferramenta integrada ImageGen, usando a referência da equipe e o ciclo frontal existente; fonte e atlas nativo estão em `assets/drafts/`. O prompt completo está em `assets/drafts/astronaut_back_prompt.txt`. O recurso combinado é `astronaut_directions_v1.tres` e o importador está em `tmp/bake_back_walk.gd`.

Há duas vistas desenhadas com espelhamento lateral, não quatro ciclos direcionais independentes. Novas animações de dano/morte, remodelagem dos inimigos e bosses e uma política completa de escala acessível continuam fora desta entrega. Nenhum executável foi exportado e nenhuma portabilidade foi iniciada.

A verificação automatizada não mede reconhecimento ou diversão. Na validação humana posterior, observar se as pessoas identificam cada item sem depender dos nomes, distinguem cristal de cobertura e decoração, reconhecem a direção do astronauta e conseguem pedir/equipar sem explicação verbal.
