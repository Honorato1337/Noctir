# Estação orbital — revisão visual

Os quatro serviços, seus atalhos F1–F4, pontos de interação, balcões e limites físicos foram preservados. Esta revisão altera apresentação e ambientação, sem novas regras de jogo.

- Identificação por pictograma e rótulo curto: Oficina, Arsenal, Bar e Doca. O nome do personagem e o comando de interação aparecem ao se aproximar; detalhes adicionais ficam na dica do prompt.
- Atalhos inferiores usam imagens e textos curtos. O cabeçalho mantém apenas identificação da estação, carteiras e retorno ao menu. Frases decorativas permanentes foram retiradas do centro da tela.
- Piso com juntas menos densas e de menor contraste, deixando o caminho entre serviços legível.
- Doca com piso de pouso, balizas, bordas e marcações de segurança. O foguete continua usando sua arte existente.
- Pistas de uso humano: traje de manutenção, fotografia, mudas e bagagens. Não adicionam colisões ou interações fictícias.
- Os três robôs mantêm suas identidades e recebem idle discreto: visor pisca em intervalos desencontrados; ferreiro move a ferramenta, intendente inclina a ponta da antena e bartender move a mão com o copo. São variações de até um pixel nativo, sem deslocar pés, corpo ou ponto de interação. Não há flashes de tela.
- Cores e formas seguem o contorno navy, metal lilás, superfícies claras e vidro teal da referência enviada. Os desenhos novos são temporários e ficam em `scripts/station/station_visuals.gd`; os arquivos de arte existentes permanecem intactos.

`station.gd` utiliza `game.font` para a sinalização do mundo, acompanhando a escolha global de tipografia. Ícones reutilizam o catálogo de armas e a textura real do foguete; a caneca é um pequeno desenho pixelado separado.

`tests/station_visual.gd` verifica dezenove condições: quatro acessos físicos, quatro pictogramas, contexto e comando remapeado dos quatro serviços, preservação do balcão e ausência de mensagem ociosa. Passou em headless e no renderizador Windows em cópia com perfil isolado. A captura de revisão está em `tmp/station-visual/station-visual-preview.png`.

O zoom fracionário original da câmera da estação continua definido em `game.gd`. Para a revisão global de nitidez, recomenda-se avaliá-lo junto à política de resolução e escala inteira do jogo; a estação não o substitui localmente.
