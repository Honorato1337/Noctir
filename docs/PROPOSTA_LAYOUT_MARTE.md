# Proposta de refinamento — cânion de Marte

Status: planta aprovada pelo usuário e implementada em Marte experimental. Atende às escolhas 1A–10A do formulário. A revisão da planta ocorreu antes das alterações jogáveis. Validação humana de ritmo e legibilidade permanece pendente.

Premissa de ambientação: os planetas já foram habitados por seres humanos. Este princípio orienta esta proposta de Marte e os futuros refinamentos dos demais planetas. A execução desta etapa permanece restrita à planta de Marte.

## Direção aprovada

Preservar a escala atual de 7680×8448 unidades. Trocar a leitura de pistas regulares por clareiras irregulares, com corredores curvos e larguras variadas. Manter uma direção geral de avanço ao norte, dois caminhos alternativos que se reencontram e três ramificações opcionais. A planta é esquemática; não representa uma captura do jogo nem nova arte final.

Manter vinte ninhos fixos: sete principais e treze opcionais. Distribuir em pequenas colônias nas bordas de instalações e jazidas, evitando um espaçamento uniforme. Preservar as condições atuais de progresso e as hordas; este refinamento não muda preços, armas, dano, carteiras ou salvamentos.

Concentrar minérios nos paredões e em jazidas opcionais. Colocar entulho nas bordas, destroços próximos de estruturas e pequenas marcas pelo chão. Manter os centros das clareiras livres para movimentação. Separar claramente os elementos decorativos dos obstáculos reais; nenhuma barreira invisível.

## Percurso e ocupação humana

| Local | Função espacial | Pistas da ocupação humana |
| --- | --- | --- |
| 1. Área de pouso, ao sul | Início amplo; primeira escolha de rota | Cargueira abandonada, mantimentos e marcas de desembarque |
| 2. Frente de lavra, a sudoeste | Clareira do caminho principal | Escavadeira parada, trilhas de transporte e contêineres |
| 3. Pátio de transferência, no centro | Reencontro das rotas inferiores | Trilhos interrompidos, sinalização industrial e carga deixada para trás |
| 4. Reservatório e estufas, a noroeste | Caminho alternativo superior | Tanque vazio, tubulação partida e estruturas de cultivo desativadas |
| 5. Colônia abandonada, ao norte | Reencontro das rotas superiores | Módulos residenciais, armários, objetos pessoais e mural de turnos |
| 6. Plataforma de evacuação, extremo norte | Aproximação reconhecível e arena ampla do boss | Balizas apagadas, bagagens e estruturas de embarque |
| 7. Módulo habitacional, braço oeste | Área opcional de suprimentos | Fotografia danificada, armários e caixa de suprimentos existente |
| 8. Mina secundária, braço leste | Área opcional de extração | Perfuratriz, cabos, trilhas de máquinas e pilhas de minério |
| 9. Estação de comunicação, braço nordeste | Área opcional e marco visual | Antena avariada, painéis de manutenção e cabos expostos |

Os vestígios devem sugerir uma sociedade que viveu e trabalhou no planeta, além de uma passagem de astronautas. Combinar infraestrutura de indústria, água/alimento, moradia e transporte. A causa e a cronologia do abandono permanecem abertas ao roteiro; objetos sugerem acontecimentos sem estabelecer uma explicação definitiva. Não criar NPCs humanos, interiores exploráveis, reparo da antena ou novas missões nesta etapa.

## Orientação e arte temporária

Marcos visuais substituem a dependência de setas em cada curva. Preservar a indicação funcional de objetivo e os sinais de ramificação existentes, usando-os como apoio. Distinguir locais pela composição: altura da antena, silhueta da escavadeira, repetição dos módulos e tanque do reservatório.

Usar somente os recursos existentes e rascunhos claramente temporários. Respeitar a resolução, proporções, contornos, paletas, filtro nearest e família visual já usados no projeto. Formas da planta não são sprites a importar. Recursos novos devem ficar separados da lógica e das artes finais para facilitar a substituição pelos artistas.

## Etapas implementadas

1. Refinar somente a geometria de Marte experimental: curvas, clareiras e gargalos; compartilhar limites entre desenho, colisão e navegação.
2. Reposicionar os vinte ninhos em colônias e distribuir jazidas pelas bordas e áreas opcionais, preservando geração local, hordas e limites existentes.
3. Adicionar os rascunhos de ocupação humana e entulho, com centros de combate legíveis. Os marcos principais precisam aparecer durante a aproximação, sem bloquear a leitura dos inimigos.
4. Integrar a aproximação e a arena do boss ao cânion, mantendo a passagem vinculada aos objetivos existentes.
5. Verificar todas as rotas e jazidas, isolamento da arena final, dano dos minérios, alvos fixos, respawn, retorno à estação pelo pause e regressões do comunicador. Gerar capturas de cada marco para revisão visual.

Critérios de aceitação: todos os objetivos e braços acessíveis; vinte ninhos fixos, sete principais e treze opcionais; mesmas regras econômicas e de progressão; ausência de colisão sem correspondência visual; combate legível em clareiras; pistas humanas distribuídas ao longo da exploração; perfil normal preservado. Ritmo, dificuldade e leitura sob pressão continuam sujeitos à validação humana.
