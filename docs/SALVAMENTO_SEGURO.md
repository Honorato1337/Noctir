# Proteção do perfil no Windows

O perfil de progressão continua em `user://progression.cfg`. O formato 1 acrescenta versão e checksum para detectar alteração ou truncamento do arquivo. Moedas, atributos, habilidades, armas, calibrações, skins e prestígio continuam com suas regras existentes.

## Arquivos e recuperação

- `progression.cfg`: estado confirmado atual.
- `progression.cfg.bak1` e `.bak2`: dois estados confirmados anteriores; gravações idênticas não consomem o histórico.
- `progression.cfg.pre-v1.cfg`: cópia anterior à migração de um perfil legado. Se já houver uma cópia diferente, recebe um sufixo para preservá-la.
- `progression.cfg.invalid.cfg`: arquivo danificado preservado antes de substituir o principal por um backup. Uma segunda ocorrência diferente também recebe sufixo.
- `progression.cfg.diagnostic.cfg`: versão do formato, versão da engine, código de erro e indicação de sessão temporária. Não contém caminhos, nomes de usuário, saldos ou conteúdo do perfil.

Cada gravação prepara e valida um arquivo temporário, atualiza os backups e só então substitui o principal. Falha em qualquer etapa obrigatória impede confirmar a transação. A implementação reduz o risco de perda; não garante gravação diante de falha física do disco ou interrupção forçada do sistema.

Se o principal estiver inválido, o carregamento tenta primeiro `.bak1`, depois `.bak2`. Um backup válido restaura a progressão e o arquivo principal é reparado, preservando o danificado. O aviso informa a recuperação. Se a reparação falhar, o perfil recuperado continua em memória e o aviso de gravação permanece.

Perfis antigos reconhecidos são migrados automaticamente, com cópia anterior à migração. Formatos legados não tinham checksum; a identificação depende da estrutura reconhecida e mantém a sanitização dos valores existente. Um arquivo de versão futura nunca é rebaixado usando um backup antigo.

Sem perfil recuperável, uma janela oferece jogar em sessão temporária ou sair. Os arquivos anteriores são preservados. Essa sessão permite jogar, mas não confirma compras permanentes nem substitui o perfil anterior. Para recuperar arquivos manualmente, use a pasta do save e reinicie o jogo após restaurar uma cópia confiável; não há substituição automática de uma sessão temporária por outro perfil durante a partida.

## Compras, recompensas e saída

Compras e prestígio continuam sendo revertidos se não houver gravação confirmada. Pontuação e SpaceCoins são creditados apenas após gravação. Os pontos de uma recompensa não salva são mantidos em uma fila na memória; o jogo tenta novamente, sem duplicá-los. Os contratos conservam sua pendência e o limite de um pagamento.

Na falha, um aviso permanece disponível. Durante o combate ele é compacto e abre a pausa, sem cobrir a vida. Na pausa há detalhes, **Tentar salvar** e **Pasta do save**. Fora do combate, o aviso também oferece nova tentativa e acesso à pasta. Nenhuma pasta é aberta sem acionar o botão.

Ao sair com erro ou recompensas pendentes, há três opções: tentar salvar e sair, continuar jogando ou sair mesmo assim. Cancelar a saída iniciada durante uma expedição retoma a partida; pontuação já contabilizada não é paga duas vezes. A saída normal pela janela do Windows usa a mesma proteção. Encerramento forçado, queda de energia e fechamento antes de uma gravação bem-sucedida ainda podem perder pendências mantidas somente na memória.

## Escopo e validação

Esta entrega protege o perfil de progressão. Configurações, recordes e retomada de expedição não receberam o mesmo sistema de backups.

`tests/save_safety.gd` usa diretórios exclusivos em `tmp/`. Cobre backups rotativos, checksum, truncamento, recuperação pelo segundo backup, sessão temporária, versão futura, migração, falha de gravação e de rotação, rollback, pagamento posterior e cancelamento de saída sem duplicação. Execute em uma cópia com perfil de usuário isolado, como os demais testes de integração.

Os arquivos novos são `scripts/core/profile_store.gd` (armazenamento e validação) e `scripts/core/save_status.gd` (avisos e confirmação). `scripts/core/progression.gd` mantém as regras de progressão e `scripts/core/game.gd` coordena a entrega das recompensas e a saída.
