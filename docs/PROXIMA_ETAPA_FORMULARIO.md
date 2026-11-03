# Próxima etapa — formulário após avaliação humana

## Evidências recebidas

- As quedas de FPS foram percebidas somente no modo novo/canyon.
- A experiência está compreensível; é necessário um tutorial interativo.
- Há novas observações de arte a serem enviadas futuramente.
- Publicação solicitada no GitHub.
- Ajuste imediato: duplo clique equipa armas adquiridas pelo mesmo caminho de salvamento existente. Clique simples inspeciona; desbloqueios e calibrações usam os botões com preço explícito.

## Escolhas propostas

Responder com os códigos, por exemplo: `1A, 2A, 3A...`. A coluna A contém as recomendações para esta etapa. Trata-se de proposta; a implementação do tutorial e das novas estratégias de otimização aguarda as escolhas.

| Nº | Decisão | A — Recomendada | B — Alternativa |
| --- | --- | --- | --- |
| 1 | Ordem do trabalho | Medir e corrigir FPS do canyon, depois tutorial | Começar pelo tutorial e depois o FPS |
| 2 | Diagnóstico do modo novo | Comparar campanha e canyon com cenários fixos de inimigos, tiros e efeitos | Concentrar a primeira análise no trecho em que ocorreu a queda |
| 3 | Meta de desempenho | Buscar 60 FPS no computador de referência, medindo também os piores quadros | Definir primeiro uma meta de 30 FPS estáveis para máquinas mais fracas |
| 4 | Estratégia inicial de otimização | Limitar trabalho fora da câmera e distribuir cálculos entre quadros, conforme o perfil medido | Oferecer primeiro uma opção visual mais leve para o modo novo |
| 5 | Entrada no tutorial | Treino seguro e curto, oferecido na primeira partida | Instruções práticas distribuídas durante a primeira expedição |
| 6 | Conteúdo do tutorial | Fundamentos no treino; mineração, ninhos e comunicador apresentados no contexto do canyon | Concentrar todas as mecânicas em um treino completo |
| 7 | Como ensinar | Mostrar imagem/tecla atual e avançar quando a ação for realizada, com dicas após dificuldade | Prática livre em uma área com objetivos disponíveis para escolha |
| 8 | Acesso ao tutorial | Permitir pular e repetir pelo menu, lembrando a conclusão | Deixar o treino apenas como opção manual no menu |
| 9 | Progresso do treino | Registrar conclusão; recursos usados no treino ficam isolados da progressão | Dar uma pequena recompensa única por concluir |
| 10 | Entrega para a próxima avaliação | Pacote Windows identificado, roteiro curto e relatório local de desempenho | Entregar primeiro o projeto Godot e o roteiro de teste |

## Informações úteis sobre a queda de FPS

Se possível, informar processador, placa de vídeo, RAM, resolução e se a queda apareceu ao entrar no modo novo, explorar, usar equipamentos ou enfrentar hordas. Esses dados ajudam a definir o computador de referência e a reproduzir o problema. Não é preciso repetir toda a avaliação humana agora.

## Critérios de conclusão propostos

Comparar os mesmos cenários antes/depois com tempo por quadro e memória; conferir que inimigos, mineração, rotas e ataques mantêm o comportamento esperado. No tutorial, comprovar as ações usando os comandos configurados pelo jogador, permitir saída/repetição e preservar o progresso normal. Registrar o identificador da versão Windows entregue para relacionar o próximo feedback ao código correspondente.
