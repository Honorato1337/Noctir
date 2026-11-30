# One More Orbit — playtest Windows 0.3.4-dev1

Etapa aprovada: todas as opções A do formulário de 03/11/2026. Pacote local em `builds/playtest-0.3.4-dev1`, Windows x86_64, Godot 4.7.2, renderizador Compatibility. Artes temporárias e identidade visual existentes mantidas.

## O que testar

1. Abra `OneMoreOrbit.exe`. O menu mostra a versão. Entre na estação e escolha uma expedição: antes do primeiro embarque aparece a oferta de treino. Também é possível abrir **Treinamento** diretamente no menu.
2. No treino, alcance o losango, elimine o alvo, use dash, consuma o kit, coloque a mina e use o Eco depois de andar por um segundo. Cada etapa mostra uma imagem e o comando configurado. Após 12 segundos sem concluir, aparece uma dica adicional.
3. Experimente pular, pausar, recomeçar e voltar à estação. O treino usa um perfil descartável: não entrega moedas, compras ou recordes ao perfil real. A oferta vista e a conclusão são lembradas nas configurações. Falha ao gravar a conclusão é informada na tela.
4. No canyon, explore as bifurcações, atire nos minérios, recolha o recurso, destrua ninhos e peça um item no comunicador. As dicas aparecem perto das descobertas. Ocultar uma dica não registra a ação como aprendida.
5. No arsenal, clique uma vez numa arma adquirida para inspecionar e duas vezes para equipar no slot compatível. Confira a troca na próxima partida.
6. Compare uma campanha e uma expedição no canyon, na mesma resolução. Observe entrada no mapa, exploração, concentração de inimigos, tiros, equipamentos e chefe. Teste inicialmente sem modo desenvolvedor; ele altera os atributos do personagem.
7. Saia da expedição pela pausa para a estação. Em **Configurações → RELATÓRIOS DE DESEMPENHO**, abra a pasta dos arquivos JSON. Relacione o arquivo com o horário e a situação observada.

Registre: versão, processador, GPU, RAM, resolução, trecho do mapa, arma/equipamentos, momento da queda e duração aproximada. Para o tutorial: em qual etapa houve dúvida, se a imagem/comando ajudou e se foi possível terminar sem instrução de outra pessoa. A próxima avaliação humana permanece necessária.

## Desempenho medido

Computador disponível: Intel Core i5-1035G1, Intel UHD Graphics. Janela 1152×720, VSync desligado apenas no benchmark. Cenários fixos com semente 314159, personagem imóvel e invulnerável; IA e projéteis ativos. Carga: 48 inimigos iniciais, oito tiros sem dano e 12 partículas a cada 100 ms. Aquecimento de 1,2 s; amostra de pelo menos dois segundos e 120 quadros por cenário. São amostras curtas e locais, sem garantia para toda partida ou outro computador.

| Cenário | FPS antes | FPS depois | p95 antes → depois | Chamadas de desenho antes → depois |
| --- | ---: | ---: | ---: | ---: |
| Campanha, sem inimigos | 246,2 | 277,7 | 6,07 → 5,34 ms | 42 → 41 |
| Campanha, 48 inimigos | 73,4 | 69,7 | 26,86 → 20,15 ms | 145 → 144 |
| Canyon, sem inimigos | 68,6 | 194,9 | 20,11 → 8,42 ms | 1.921 → 89 |
| Canyon, 48 inimigos | 22,6 | 64,4 | 76,66 → 22,99 ms | 2.028 → 192 |

O canyon com horda ficou aproximadamente 2,85 vezes mais rápido nessa comparação. A campanha variou entre execuções; não se atribui ganho de desempenho a ela. O p95 do canyon com horda ainda supera 16,67 ms: **60 FPS constantes não estão comprovados**. A próxima investigação deve usar partidas longas no computador afetado, especialmente IA, navegação e picos de física em multidões.

Memória estática monitorada no canyon com horda: aproximadamente 68,5 → 72,6 MiB. As malhas e caches usam cerca de 4,2 MiB adicionais nessa amostra para reduzir trabalho repetido. Esse monitor não representa toda a memória do processo nem a memória de vídeo. Os campos `cpu_p95_ms` e `physics_p95_ms` dos benchmarks são leituras amostradas do monitor da engine, que pode atualizar em outra cadência; não substituem os intervalos reais de quadro usados na tabela.

Relatórios reproduzíveis: `docs/media/performance/runtime-controlled-before.json` e `runtime-mesh-after.json`. O relatório intermediário `runtime-controlled-after.json` registra a primeira etapa de divisão do desenho, antes das malhas. Benchmark: `tests/runtime_benchmark.gd` (requer renderizador gráfico).

## Como funciona a otimização

O canyon divide paredes e detritos em blocos de 512 unidades, com malhas estáticas. Assim a engine descarta blocos fora da câmera e reutiliza a geometria. Os nove locais de ocupação humana e os marcos de navegação têm elementos visuais separados, com os mesmos pontos, obstáculos e objetivos. A geometria original dos caminhos continua responsável pelas colisões.

Um cache conservador de células de 32 unidades evita repetir testes de polígonos no interior do terreno. Toda célula atravessada por uma borda mantém o teste exato; o atalho para raios pequenos só ocorre quando a caixa inteira está livre de bordas. A comparação com o predicado anterior passou em 55.272 casos, incluindo vértices, offsets e diferentes raios. A primeira percepção de cada inimigo é imediata; as consultas seguintes são distribuídas no tempo. Movimento e colisões permanecem a cada passo físico.

## Relatórios locais durante uma partida

O gravador mantém um histograma de quadros com resolução de 1 ms, média, p95/p99, maior intervalo e pico de memória estática. Pausa, treino e modo de prática ficam fora da amostra. Um arquivo é fechado ao trocar arena, sair da partida ou encerrar normalmente o jogo. Encerramento forçado pode perder a amostra em andamento. Não há envio pela rede.

Os percentis são limites superiores dos intervalos do histograma; para a faixa acima de 999 ms usa-se o maior intervalo observado como limite conservador. Metadados incluem versão, modo, arena, dificuldade, resolução, GPU e uso do modo desenvolvedor. A pasta é `user://performance`, acessível pelo botão das configurações.

## Validação técnica

Passaram as verificações de treino, gravador/configurações (8), expedição (50), colônia (18), canyon/comunicador (39), HUD (20), arsenal (20) e campanha completa (219), além de dez verificações das dicas contextuais e 55.272 comparações de colisão. O treino valida dano por projétil, dash, cura, instalação e reprodução real do Eco; verifica também saída, reinício, modo desenvolvedor, falha de gravação, preservação do arquivo do perfil e de pagamentos de contratos pendentes. Cancelar uma saída durante o treino restaura a estação com um personagem válido.

O teste gráfico com cliques reais passou em 13 verificações, incluindo duplo clique para equipar. A inicialização nativa do executável com dados isolados terminou com código 0. O conteúdo empacotado também foi exercitado pela engine, a partir de uma pasta sem fontes do projeto; o teste confirma que os scripts de teste foram excluídos do pacote. A avaliação humana de uma partida longa continua pendente.

Capturas em `docs/media/training/` mostram oferta, etapas, conclusão, menu e canyon. Conferência visual em 960×600 e 1152×720. O pacote exclui testes, ferramentas, documentação interna, anexos de conversa e o ZIP de cenários fornecido pelo usuário.

## Reproduzir o pacote

No PowerShell, com Godot 4.7.2 instalado:

```powershell
./tools/fetch_windows_template.ps1
./tools/export_playtest_windows.ps1 -GodotConsole 'C:/caminho/Godot_v4.7.2-stable_win64_console.exe'
```

A primeira ferramenta obtém apenas a entrada Windows do arquivo oficial de templates usando HTTPS e intervalos de bytes. A segunda usa dados de editor isolados, aplica o caminho local do template apenas durante a exportação e restaura o preset ao terminar. O template fica no cache `.godot`, fora do Git. Não exporta Android ou Linux.

## Publicação

O pacote é local. O envio ao GitHub continua pendente da confirmação específica de destino/conteúdo solicitada após a recusa da revisão automática; nenhuma publicação foi realizada nesta etapa.
