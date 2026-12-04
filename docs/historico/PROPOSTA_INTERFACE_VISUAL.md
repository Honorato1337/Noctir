# Arsenal e HUD visuais — proposta para aprovação

Status: layout aprovado e implementado; ajustes de fonte, espaçamento e interações em validação. A demonstração aqui no chat continua interativa e usa um estado local de exemplo. As alterações no jogo são verificadas em perfil isolado.

## Fluxo de equipamento

1. O arsenal apresenta o astronauta e dois slots com imagens: Reserva e Principal.
2. Selecionar um slot abre somente as escolhas compatíveis, preservando a regra atual: Reserva aceita pistola ou corpo a corpo; Principal aceita escopeta, rifle, submetralhadora ou metralhadora. Não adicionar novos slots de arma nesta etapa.
3. Passar o cursor, dar foco com teclado/controle ou selecionar uma carta atualiza um único painel de inspeção. A imagem domina; nome, quatro atributos curtos e uma frase de comportamento explicam a arma. A passiva ocupa no máximo duas linhas curtas.
4. Comparar com o equipamento do mesmo slot usando valores, setas e sinais, sem depender apenas de cor. Dano da escopeta deve distinguir dano por chumbo, quantidade e comparação por disparo; isso não é uma estimativa de DPS real.
5. Equipar exige confirmação explícita. Inspecionar nunca compra ou troca equipamento. Armas bloqueadas continuam inspecionáveis, com preço e ação de desbloqueio; preservar os preços e transações existentes.

As teclas 1 e 2 continuam reservadas para consumíveis. Troca das duas armas continua em Tab ou no comando remapeado; evitar atribuir essas mesmas teclas aos slots de arma. No HUD, os slots alternam entre armas já equipadas; não permitem trocar o arsenal durante o combate.

## Armaduras futuras

Reservar uma área visual ao lado do equipamento do astronauta, identificada como futura e sem oferecer itens ou atributos fictícios. Esta proposta não implementa defesa, raridade, durabilidade, novas moedas ou salvamento de armaduras. Após a definição desse sistema, o padrão de slot → escolhas → inspeção pode ser reaproveitado. Preservar os dois slots de armas e a distinção entre armadura e skins cosméticas.

## HUD de combate

Exibir vida, objetivo imediato, dois slots de armas, consumíveis/equipamento e habilidades com imagens e indicação discreta dos comandos. O ativo recebe contorno e estado acessível. Detalhes das armas aparecem por cursor ou foco. Preservar munição ilimitada e não mostrar capacidade de pente inexistente.

Tempo, pontuação, saldo e chances ficam em uma consulta compacta expansível, acessível por mouse, teclado e controle. Avisos importantes usam uma mensagem curta por vez com símbolo e contraste; elementos decorativos do cenário perdem contraste, enquanto jogador, inimigos, tiros e coletáveis mantêm destaque. Esta prévia demonstra a hierarquia; a implementação deverá aplicar a mudança por camada no renderizador, sem escurecer os atores junto com o cenário.

## Nitidez, navegação e expansão

Usar uma fonte funcional legível (Segoe UI com fallback Noto Sans/DejaVu Sans), preservando as fontes e artes anteriores no repositório. Imagens permanecem com filtro nearest, proporções preservadas e escala inteira, sem suavização. Ajustar espaçamento, alinhamento e contraste, evitando textos permanentes em todas as cartas. Onde faltam pictogramas específicos, a prévia usa símbolos de interface provisórios; sua versão no jogo deve respeitar a grade de pixels e a identidade visual.

Na implementação, navegação direcional do controle e teclado deve abrir a mesma inspeção que o cursor. O painel permanece disponível durante a confirmação, sem cobrir o alvo de ação. Resolver reposicionamento, limites da tela e foco após equipar/comprar; revalidar textos longos e resoluções Windows. Os comandos exibidos vêm do mapeamento real, nunca de teclas fixas.

Aplicar depois o mesmo padrão visual a upgrades, consumíveis, menus e serviços da estação: imagem predominante, nome curto, preço/estado quando necessário, uma ação clara e descrição sob demanda. Preservar narrativa disponível por interação, com menos exposição simultânea de falas e instruções.

## Etapas após aprovação

1. Implementar os slots, seleção e painel de inspeção no arsenal, reutilizando WeaponCatalog, loadout e Progression.
2. Refinar o HUD sem mudar combate, economia, cooldowns ou salvamentos; manter indicadores de alerta/salvamento acessíveis.
3. Ajustar contraste por camada no cenário, preservando todos os atores e a arte original.
4. Expandir o padrão aos upgrades, consumíveis e serviços da estação.
5. Validar compatibilidade, comparações, compra/equipamento, teclado/controle, foco, remapeamentos, nitidez e resolução. Submeter as capturas e o fluxo à validação humana.

## Verificação da demonstração

O código da demonstração passou na verificação de sintaxe e em 21 verificações de interação executadas contra um modelo mínimo do DOM: filtros dos dois slots, inspeção sem compra, foco, confirmação, preço do catálogo, compra única, troca no HUD, informações recolhíveis e identificação acessível das imagens. Isso não equivale à inspeção do layout em um navegador nem à validação da interface no Godot. A demonstração não grava configurações ou perfil, não altera balanceamento e não implementa armaduras. O jogo permanece com a interface anterior até a aprovação visual.
# Ajuste aprovado após avaliação humana

Duplo clique em uma arma adquirida no arsenal equipa imediatamente, usando a transação e o salvamento existentes. Clique simples continua mostrando os detalhes; o botão Equipar permanece disponível. Desbloqueio pago e calibração conservam suas ações explícitas. Foram aprovadas 20 verificações do arsenal e 13 de interação gráfica, incluindo o duplo clique real. As prioridades seguintes e as respostas da avaliação humana estão em `PROXIMA_ETAPA_FORMULARIO.md`.
