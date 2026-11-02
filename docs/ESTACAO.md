# Primeira etapa da estacao espacial

O menu principal possui Iniciar expedicao, Configuracoes, Sair e a versao lida de `project.godot`. Iniciar expedicao abre a estacao exploravel, antes da escolha de dificuldade.

O menu apresenta o titulo sem o retrato do astronauta. O foguete da doca utiliza a mesma arte e o mesmo renderizador dos foguetes de extracao nas arenas (`expedition_vehicles.gd`), na mesma escala pixelada.

## Salas e atendentes

- Oficina, a noroeste: SOLDA / K-04, robo de reparos com olho substituido, esteiras e braco de solda. Abre atributos, habilidades e Prestigio existentes.
- Suprimentos, a nordeste: ESTOQUE / M-8, robo com antena, visor largo, roda e caixa de estoque. Abre equipamentos, compra/selecao de armas e skins existentes.
- Bar, a sudoeste: DOSADOR / B-AR, robo com olho central, gravata e bracos de atendimento. Possui conversas curtas; ainda nao vende bebidas nem concede bonus.
- Doca, a sudeste: foguete abre a selecao existente de campanha/sobrevivencia e dificuldade. Cancelar retorna a estacao, mantendo a posicao.

Use os controles de movimento existentes e E (ou o botao de interacao configurado) perto de cada atendimento. O botao CONVERSAR/EMBARCAR permite a mesma acao pela interface. Dash funciona na estacao e na coleta/saida apos o combate. Tiros, Eco e Berserk continuam restritos ao combate. Pausa e controles por toque sao suportados; nao houve teste em aparelho Android.

## Direcao visual

Estrutura original em 2D, com corredores e quatro setores, construida por desenho pixelado nativo do Godot. Paleta lilas, carcasas claras e detalhes azul-petroleo acompanham o astronauta e o rover do video de referencia fornecido pelo autor. Rachaduras, oxido, vazamentos, cabos expostos e iluminacao de emergencia representam o abandono. Os sprites autorais e a fonte w95fa permanecem preservados; After Burner Neue fica no titulo.

## Limites desta etapa

A campanha planetaria e a loja temporizada entre arenas permanecem como antes. A mudanca desta etapa retira o acesso a loja do menu principal e distribui a progressao na estacao. Selecao livre de planetas, novas missoes, bebidas com efeitos e novos sistemas de inventario nao fazem parte desta entrega.

O numero mostrado continua sendo 0.3.3, a versao atual do projeto. Esta etapa altera o codigo-fonte; nao cria uma nova release nem reexporta EXE ou APK. Referencia de continuidade: Windows 0.3.3; APK 0.3.0 conforme orientacao do autor.

## Verificacao

`tests/station.gd` verifica menu, rotas para as quatro salas, colisao dos balcoes, compras na oficina, fornecedor, conversa do bar, pausa, embarque, retorno e dash apos o ultimo inimigo.

Tambem foram executados os testes de campanha (`smoke.gd`), configuracoes (`interface_settings.gd`) e progressao (`progression.gd`). Os avisos antigos de encerramento de ObjectDB em alguns testes nao sao uma medicao de desempenho ou diagnostico de aparelho.

`tools/capture_station.gd` gera as capturas em `docs/media/station/`. A visao geral usa camera afastada para mostrar a planta; as capturas das salas aproximam a camera para revisao visual.
