# Rascunhos de itens

Fontes SVG editáveis, grade 32×32, coordenadas inteiras e `shape-rendering="crispEdges"`. Exibir com filtro nearest. Não são artes finais da equipe.

| Arquivo | Forma principal |
| --- | --- |
| `medkit-v2.svg` | Maleta com alça e cruz |
| `bomb-v2.svg` | Corpo redondo e pavio |
| `shield-v2.svg` | Placa pontuda de escudo |
| `overdrive-v2.svg` | Cápsula com raio |
| `mine-v2.svg` | Disco baixo com três pontos de ativação |
| `turret-v2.svg` | Tripé, corpo e cano lateral |
| `beacon-v2.svg` | Base baixa e antena alta |

Paleta principal: `#12173d`, `#6b74b2`, `#909edd`, `#c1d9f2`, `#53a1ad`, branco; acentos existentes `#ffaa6e` e `#ff695a`. As auras de categoria são desenhadas separadamente para não confundir o item com um efeito de luz gravado na imagem.

Integração: referências em `scripts/combat/loot_system.gd`, desenho compartilhado em `scripts/ui/item_visual_category.gd` e `scripts/combat/deployables.gd`. A roda do comunicador reserva uma linha para a imagem, outra para o nome e outra para o preço. IDs, probabilidades de drop, efeitos e preços não mudaram nesta etapa.

Quando a equipe entregar a versão final, substituir as referências visuais mantendo as mesmas chaves de item. O reconhecimento sem ler nomes deve ser confirmado em teste humano.
