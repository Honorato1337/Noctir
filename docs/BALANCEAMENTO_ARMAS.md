# Revisão das armas e upgrades — 03/11/2026

Escopo aprovado: revisar as seis classes em conjunto, preservar compras e níveis, preços e munição ilimitada; conservar as contrapartidas úteis e comparar resultados antes/depois. Nenhuma arte foi substituída. Não foram acrescentados inimigos, munição limitada ou novas moedas.

## Valores e decisões

| Sistema | Antes | Depois | Motivo |
| --- | --- | --- | --- |
| Pistola | Dano 1; intervalo 0,18s; passiva +60% após dash | Mantido | Referência móvel e precisa |
| Corpo a corpo | Dano 2,8; intervalo 0,55s | Dano 3; intervalo mantido | Pequeno reforço ao risco de aproximação |
| Escopeta | Cinco chumbos de 0,72; intervalo 0,46s | Mantido | Já recompensa acertar o leque de perto |
| Rifle | Dano 1,65; intervalo 0,30s; quarto tiro reforçado/perfurante | Mantido | Precisão e perfuração próprias |
| SMG | Dano 0,5; intervalo 0,085s; oitavo tiro em leque | Mantido | Boa resposta e dispersão própria |
| Metralhadora | Dano 0,75; bônus máximo de cadência 25% | Dano 0,85; bônus máximo 50% | Vantagem maior ao sustentar fogo; movimento -12% preservado |
| Dano permanente | +5% por nível | +10% por nível | No quarto nível, pistola elimina alvo de 2,8 HP em dois acertos; antes ainda exigia três no quinto nível |
| Outros atributos permanentes | Vida, cadência, velocidade, dash e tempo | Valores mantidos | Mostrar ganho marginal antes de ampliar bônus indiscriminadamente |
| Calibração | +6% por nível, três níveis | Mantido | Comparação atual/próxima exposta na oficina |
| Prisma | Penalidade global de dano | Penalidade apenas nos disparos de armas | Corpo a corpo não recebe projéteis adicionais e deixa de pagar essa penalidade |

As compras existentes recebem os novos valores sem reset. Nenhum nível ou propriedade é removido do perfil. O fator temporário de Prisma é separado do dano base e não modifica o save.

## Ofertas e apresentação

Prisma só é oferecido quando pelo menos uma das duas armas equipadas dispara e o limite ainda não foi alcançado. Reator deixa de ser oferecido quando o intervalo base já atingiu o limite, evitando cobrar movimento por nenhum ganho de cadência. Na sobrevivência, Estabilizador só é elegível se sua cura puder beneficiar o jogador.

O arsenal mostra dano por projétil/golpe, quantidade, cadência, alcance aproximado, passiva e limitação. Alcance de projéteis é teórico e pode ser interrompido pela arena ou cobertura. As compras de módulos e atributos permanentes apresentam comparações nos detalhes/tooltip; o popup existente atende mouse e navegação por teclado. A oficina mostra dano atual e próximo da calibração, antes dos demais bônus.

Passivas exibem um aviso breve, limitado a um por 1,5s: Sangue-frio, Contrapeso, Abre-alas, Perfuração, Sobressalto e Volante. São indicações de ativação; não substituem confirmação de dano em um inimigo.

## Comparação automatizada

Simulação a 60 passos/s, alvo parado a 70px, sem obstruções ou escudo. Alvo comum: 2,8 HP; alvo de boss: 64 HP. O empurrão não altera a distância na simulação. Não há IA, esquiva, dano recebido ou representação completa de hordas. Resultados medem tempo de eliminação controlado, não FPS nem diversão.

| Arma | Boss sem upgrades — antes | Depois |
| --- | --- | --- |
| Pistola | 11,567s | 11,567s |
| Corpo a corpo | 12,317s | 11,767s |
| Escopeta | 7,983s | 7,983s |
| Rifle | 10,283s | 10,283s |
| SMG | 10,317s | 10,317s |
| Metralhadora | 11,600s | 9,050s |

Também foram executados os mesmos cenários com build intermediária: quatro níveis permanentes de dano, dois de cadência, uma calibração e módulos Plasma, Prisma e Reator. Na referência anterior, o dano permanente era +20%; agora é +40%. As condições e os efeitos diferem somente pelo balanceamento documentado. Os 24 pares de amostras estão no CSV de auditoria `tmp/week1-baseline/balance-before-after.csv`.

`tests/weapon_balance.gd` verifica compatibilidade de ofertas, penalidade de Prisma por classe, cadência sustentada, descrições e os 24 cenários. Regressões incluem armas, estação, progressão, economia, campanha e salvamento. `tests/skins.gd` foi atualizado para conferir a skin no jogador da estação, pois o retrato antigo do menu não existe mais.

Próximo playtest humano: comparar classes em distâncias variadas, contra grupos, com escudos e movimentação; registrar mortes, facilidade de mira, escolhas de compra e compreensão das passivas. Estes resultados não autorizam concluir que as seis classes estão definitivamente equilibradas.
