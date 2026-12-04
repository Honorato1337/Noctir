# Marte experimental — cânion ampliado

Entrada: **Iniciar expedição → Doca / Destinos → Marte experimental**. A rota normal continua disponível. O mapa experimental usa dificuldade Média, três chances, munição ilimitada e os equipamentos atuais.

## Mapa e objetivos

O desenho fornecido orienta um cânion alongado com caminhos curvos, áreas abertas, duas rotas que se reencontram e três ramificações opcionais. A área de referência mede **7680×8448 unidades**. O jogador começa ao sul e avança para o confronto final ao norte. As bifurcações possuem sinalização ciano; a seta próxima ao astronauta aponta ao ninho principal mais próximo.

Existem **20 ninhos fixos**: sete principais e treze opcionais. Destruir os sete principais e limpar os inimigos próximos à passagem libera a área do boss. Não é necessário destruir os ninhos opcionais para concluir. O boss reutiliza o sistema e os recursos existentes. Depois de vencê-lo e limpar a região final, pressione **E** no marcador.

Cada ninho próximo do jogador tem orçamento de seis criaturas, com aviso de 0,9s e intervalo de 2,5s. Ninhos distantes ficam inativos. Hordas periódicas continuam durante a busca dos ninhos principais: primeira após 12s, depois a cada 22s, com até seis entradas por evento. Avisos simultâneos e inimigos móveis respeitam limites globais. Ninhos e depósitos são alvos estáticos separados, sem consumir vagas das hordas.

Depósitos de minério estão espalhados pelos corredores: possuem oito pontos de vida e podem ser quebrados com tiros ou ataques existentes. Cada depósito deixa três fragmentos coletáveis, convertidos em recursos da tentativa e contados no HUD. Não há nova carteira permanente. Destruir um ninho concede doze moedas temporárias. O jogador começa com quarenta; a ramificação oeste contém uma recompensa de vinte, recebida uma vez.

Entulho, pedras e marcas no solo reaproveitam a família visual de Marte. As formas de contorno definem tanto o desenho quanto a colisão; a navegação considera os mesmos limites e a passagem fechada. Entulho decorativo não bloqueia movimento. Ninhos permanecem imóveis, inclusive sob tiros com empurrão.

O cronômetro mede duração, sem derrota automática. A reconstrução após morrer mantém a região e respeita a passagem fechada. Contratos, recompensas permanentes e recordes não são concedidos nessa expedição, inclusive ao reiniciar ou abandonar. O ritmo e a dificuldade ainda precisam de validação humana.

## Vestígios da ocupação humana

O refinamento aprovado preserva a escala e reorganiza o cânion em curvas e clareiras assimétricas. Os marcos incluem cargueira abandonada, frente de lavra com escavadeira, pátio de transferência, reservatório com estufas desativadas, colônia residencial, plataforma de evacuação, abrigo de suprimentos, mina secundária e estação de comunicação.

Bagagens, capacete, cadeira caída, mural de turnos, armários e fotografia sugerem o cotidiano dos antigos habitantes. A causa do abandono permanece aberta ao roteiro. São rascunhos nativos na paleta existente, sem substituir as artes finais ou adicionar NPCs e missões. Os corpos sólidos das estruturas alimentam também a colisão e a navegação. Trilhos, estufas baixas, cabos e pequenos objetos são decoração no chão.

Os ninhos ficam próximos das instalações, com jazidas agrupadas e depósitos menores junto aos paredões. Entulho se concentra nas bordas para liberar o centro das clareiras. A caixa de suprimentos está no braço oeste; a mina secundária fica a leste e a antena a nordeste. A plataforma final é chão transitável para o boss, sem estrutura sólida cobrindo o ponto de aparecimento.

Arquivos: `scripts/expedition/mars_colony.gd` contém os nove marcos e seus corpos sólidos; `scripts/expedition/canyon_routes.gd` compartilha as curvas com colisão, navegação e desenho. Detalhes e planta aprovada em `docs/historico/PROPOSTA_LAYOUT_MARTE.md`. O teste adicional `tests/mars_colony.gd` verifica acesso, colisão, recursos e isolamento do boss.

## Comunicador

**V**, remapeável, invoca o comunicador na posição do jogador e abre a roda na própria tela. No controle, use **Select/Back**. Selecione uma categoria e depois o item. **Voltar** retorna às categorias; V, Esc ou cancelar fecham a roda. A movimentação e o combate dos inimigos continuam; confirmar um pedido não dispara armas nem consome itens acidentalmente.

- **Consumíveis:** kit médico, bomba, escudo e sobrecarga.
- **Equipamentos:** mina, torreta e baliza, usando o espaço [3].
- **Melhorias:** módulos existentes, respeitando compatibilidade e limites.
- **Munição:** informa que é ilimitada; não vende itens sem efeito.

Pedidos usam moedas temporárias e preços existentes. Sem saldo ou espaço, não há cobrança. Há uma solicitação por vez, entrega em 1,2s e recarga de cinco segundos. Consumíveis e equipamentos aparecem no chão; módulos são aplicados na entrega. Pausa e morte fecham a roda e congelam a entrega. Sair descarta os pedidos e recursos dessa tentativa.

## Modo desenvolvedor

Em **Configurações → Desenvolvedor**, a autenticação existente agora libera todos os equipamentos e cosméticos, habilidades, calibrações e atributos máximos. Moedas da tentativa, Coins, SpaceCoins e prestígio são ilimitados, com indicação **∞** nas carteiras. Compras da tentativa não descontam saldo; as carteiras permanentes são repostas em memória.

O acesso usa um perfil temporário completo, separado do perfil normal. Operações nesse perfil não gravam progressão nem recordes normais. Bloquear o acesso restaura o perfil original; uma nova sessão começa bloqueada. A senha e sua validação não foram alteradas. A validação automatizada do perfil de desenvolvedor simula o estado autenticado, sem conhecer ou expor a senha.

## Recursos temporários para a equipe de arte

| Elemento | Referência em unidades de mundo |
| --- | --- |
| Ninho | Corpo 72×56, alvo circular de raio 30; barra ciano principal ou dourada opcional |
| Minério | Silhueta aproximada 44×38, alvo de raio 18; dano e fragmentos |
| Comunicador | Base 40×24, torre 24×28 e antena; emerge e aguarda entrega |
| Passagem do boss | Faixa horizontal 1700×48; fechada/aberta |
| Marcador final | 64×64; interação E |

Os recursos existentes continuam preservados. Novos elementos são rascunhos nativos nas cores existentes; não representam arte final. O astronauta usa sprite 32×32 ampliado 2×; dimensões de mundo não equivalem à resolução dos arquivos.

## Arquivos e verificação

Cena: `scenes/world/mars_experimental.tscn`. Geometria: `scripts/expedition/canyon_routes.gd`. Controlador: `scripts/expedition/open_expedition.gd`. Alvos estáticos: `scripts/expedition/expedition_prop.gd`. Comunicador: `scripts/expedition/field_radio.gd`. Perfil de desenvolvedor: `scripts/core/developer_session.gd` e `scripts/core/progression.gd`.

Testes executados na cópia isolada: `tests/canyon_layout.gd`, `tests/mars_experimental.gd`, `tests/open_expedition.gd`, contratos, salvamento seguro, balanceamento de armas e smoke. Verificam conexões, dano real de projéteis, imóveis, mineração, hordas, boss, compras, bloqueio de comandos, morte, retorno ao fluxo normal e integridade do arquivo do perfil. `tests/open_expedition_preview.gd` captura visão de jogo e visão geral com o renderizador Windows. O teste de salvamento injeta arquivos inválidos e gera mensagens de parsing esperadas.