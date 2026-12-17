# Última Órbita / estação e preparação

O menu principal possui Iniciar expedicao, Configuracoes, Sair e a versao lida de `project.godot`. Iniciar expedicao abre a estacao exploravel, antes da escolha de dificuldade.

O menu apresenta o titulo sem o retrato do astronauta. O foguete da doca utiliza a mesma textura preparada dos foguetes de extração nas arenas.

## Editar a estação no Godot

Abra `res://scenes/world/station.tscn` e selecione a aba **2D**. Arraste os nós para posicionar cada elemento. Use **F6** para visualizar a estação isolada ou **F5 → Entrar na estação** para testar o movimento e os serviços.

| Nó | O que editar |
| --- | --- |
| `Deck` | Arte geral do convés em `assets/station/station_hub_art.png`. O piso, as paredes desenhadas e os móveis pintados fazem parte dessa imagem. |
| `Robots`, `Rocket`, `Counters` | Posições dos dois robôs, do foguete e dos recortes sobrepostos dos balcões. |
| `Spawn` | Posição inicial do jogador. |
| `ServicePoints` | Posições das áreas de atendimento. O raio de cada uma fica em `InteractionShape`. |
| `WalkableDeck/Outline`, `Obstacles` | Contorno caminhável e retângulos que bloqueiam o jogador. Ao mover um balcão ou o foguete, ajuste também o obstáculo correspondente. |
| `Badges`, `Lighting`, `HUD` | Indicadores de novidades, pontos dos halos e interface da estação. |

## Salas e atendentes

- **Armeiro e ferreiro**, a noroeste. O mesmo robô atende no Arsenal e na Bancada. Ele oferece equipamento e armaduras, fabricação, calibração de armas, melhorias do traje e relatórios táticos.
- Bar, a leste: **Zeka**, robô hospitaleiro de chapéu, colete, copo e pandeiro, retratado sobre seu cenário autoral (`zeka_bar_backdrop.png`). Conversar, ouvir rumores e brindar; sorteio sem repetição consecutiva na mesma categoria. Falas originais, sem letras de músicas. Localização completa em PT/EN/ES (`i18n.gd`). Nenhum custo ou bônus de combate obrigatório.
- Anexo Acervo, a sudoeste: consulta a recursos minerais, **10 páginas do Diário do Viajante** e **20 Documentos de Urano e Mercúrio**.
- Doca, ao norte: carta com quatro destinos ilustrados (**Marte, Júpiter, Netuno e Nexo**), modo Clássico ou Experimental, seguida da dificuldade. Plutão permanece como opção separada de sobrevivência infinita.

Use os controles de movimento existentes e E (ou o botao de interacao configurado) perto de cada atendimento. O botao CONVERSAR/EMBARCAR permite a mesma acao pela interface. Dash funciona na estacao e na coleta/saida apos o combate. Tiros, Eco e Berserk continuam restritos ao combate. Pausa e controles por toque sao suportados; nao houve teste em aparelho Android.

Atalhos de preparação: **F1 destinos, F2 arsenal, F3 oficina, F4 bar**. Os quatro botões fixos fazem o mesmo por mouse, toque ou navegação por controle, sem caminhar. Voltar de um serviço mantém a posição. A estação não tem cronômetro de atendimento.

## Expedições por destino

As rotas usam os mapas atuais: Marte (arenas 1–4), Júpiter (5–8), Netuno (9–12), Nexo (13). Ao concluir a rota, o relatório permite voltar à estação. Repetir mantém destino e dificuldade. A campanha completa continua disponível no fluxo interno e nos testes; as arenas e as lojas temporizadas entre elas permanecem existentes. Não houve expansão dos mapas planetários nesta etapa. Os quatro destinos estão selecionáveis, sem novas travas de desbloqueio.

## Arsenal e calibração

Dois espaços de arma, independentes dos três slots de itens: reserva aceita pistola/revólver ou corpo a corpo; principal aceita as demais classes. **Tab**, **R3** ou o botão da HUD alternam as armas no combate. Além das classes originais (`original`, `melee`, `shotgun`, `rifle`, `smg`, `machinegun`), o arsenal conta com as 5 armas autorais integradas (`chainsaw`, `laser`, `minigun`, `redesigned` e `sheriff`) em `assets/weapons/author/`, localização PT/EN/ES e 12 novos sprites autorais de minérios em `assets/items/resources/` com spawn aleatório nos mapas.

| Classe | Compra em SC | Intervalo base | Dano base | Passiva e limite |
| --- | --- | --- | --- | --- |
| Pistola Vigia | Grátis | 0,18s | 1 | Primeiro tiro após dash causa +60%; alvo único |
| Corpo a corpo / Chave | 2 | 0,55s | 2,8 | Acertar o arco reduz 0,25s do dash; alcance de 100px |
| Escopeta Ferrugem | 3 | 0,46s | 5 × 0,72 | Chumbos empurram; alcance de aproximadamente 300px, minibosses e bosses resistem ao empurrão |
| Rifle Linha de Frente | 4 | 0,30s | 1,65 | Quarto tiro: +60% de dano e atravessa um alvo |
| Submetralhadora Vaga-lume | 4 | 0,085s | 0,5 | Oitavo disparo vira leque de três balas; dispersão alternada |
| Metralhadora Lastro | 5 | 0,16s | 0,75 | Até +25% de cadência após 15 tiros; -12% de movimento disparando, esfria após 0,5s sem atirar |

Valores anteriores às melhorias permanentes e de run. A escopeta recompensa acertar o leque de perto; seu dano por alvo cai à distância. É um balanceamento inicial, validado funcionalmente, ainda sujeito a sessões de playtest.

A oficina oferece três calibrações por arma: **+6% de dano por nível**, por **60 / 140 / 260 Coins**. Compra, dois espaços de arma e calibrações ficam salvos e sobrevivem ao Prestígio. Saves anteriores com a escopeta são migrados sem nova cobrança. Falha de gravação reverte compra, custo e seleção. Berserk conserva seu dano próprio; Eco reproduz os disparos e o ataque corpo a corpo.

Munição permanece ilimitada nesta etapa. Airdrops, árvores especializadas, novos módulos defensivos e consumíveis do bar não foram implementados neste pedido.

## Direcao visual

Estrutura original em 2D inspirada na organização da referência fornecida: átrio central, quatro alas próximas, cantos chanfrados, cascos em camadas, escadarias largas, janela de observação e caminhos livres. Oficina verde com forja e ferramentas, arsenal lilás com armas organizadas, bar âmbar com tapete, rádio e bancos; doca azul com o foguete das arenas. Placas remendadas e ferrugem periférica mostram a idade da base, sem lixo nas rotas. Luzes suaves e estáveis, sem urgência visual. Sprites autorais e w95fa preservados. A estrutura é desenho pixelado nativo do Godot; os retratos planetários são ilustrações pequenas geradas por código, sem novos shaders ou partículas ambientais.

## Limites desta etapa

Minigames e salas adicionais ficam para depois. A estação foca em preparação, progressão e narrativa. Não altera os cenários, pedras ou colisões dos planetas.

O numero mostrado no codigo-fonte atual e `0.4.11` (Godot `4.8 Standard`, mesma versão da release multiplataforma `v0.4.11`). Referencia anterior de continuidade: Windows 0.3.3; APK 0.3.0.

## Verificacao

`tests/station.gd` verifica menu, rotas, colisão dos balcões, oficina, arsenal, bar, pausa, embarque, retorno e dash após o último inimigo. `tests/station_expansion.gd` verifica as seis classes e passivas, troca de armas, calibração, persistência e rollback, quatro destinos, dificuldade, conclusão por planeta e sobrevivência em Plutão.

Regressões: `shotgun.gd`, `smoke.gd`, `progression.gd`, `difficulty.gd`, `safe_collection.gd`, `interface_settings.gd` e `performance_budget.gd`. Troca de arma também pode ser remapeada em Configurações. Os avisos antigos de encerramento de ObjectDB em alguns testes não são uma medição de desempenho ou diagnóstico de aparelho.

`tools/capture_station.gd` gera as capturas em `docs/media/station/`. A visao geral usa camera afastada para mostrar a planta; as capturas das salas aproximam a camera para revisao visual.
