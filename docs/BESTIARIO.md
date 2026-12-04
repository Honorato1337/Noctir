# Bestiário de One More Orbit

[Voltar ao jogo](../README.md) · [Galeria](media/README.md)

Nomes definidos a partir das artes atuais. As imagens abaixo são os PNGs originais do autor, sem redesenho. Os caminhos dos assets foram preservados para manter as animações e referências.

Classificação na interface: os antigos chefes são **minibosses**; os antigos superchefes são **bosses**. O boss final do Nexo continua sendo Argos. Esta alteração é de nomenclatura: vida, ataques, recompensas e ordem dos encontros permanecem iguais. Os identificadores internos `boss` e `superboss` foram preservados para compatibilidade.

## Gosma Rubra

<img src="../assets/mobs_marte/mob_marte1/pixil-frame-0.png" width="106" alt="Gosma Rubra">

**Marte.** Uma pequena massa rubra, com olhos salientes e corpo de gosma. Persegue o astronauta em grupo.

## Devorador de Sucata

<img src="../assets/mobs_marte/mob_marte2/pixil-frame-0.png" width="106" alt="Devorador de Sucata">

**Marte · miniboss.** Corpo robusto de ferrugem, boca aberta e dentes. Investidas, rajadas e reforços.

## Mandíbula Ferrugem

<img src="../assets/mobs_marte/mob_marte3/pixil-frame-0.png" width="106" alt="Mandíbula Ferrugem">

**Marte · boss.** Uma grande mandíbula serrilhada, com espinhos e textura de sucata. Bombardeio, explosões marcadas e enxames.

## Espinho Boreal

<img src="../assets/mobs_netuno/mob_netuno1/pixil-frame-0.png" width="106" alt="Espinho Boreal">

**Netuno.** Criatura rosa e ciano, com carapaça e projeções pontudas. Mantém distância e dispara estilhaços.

## Lanceiro Boreal

<img src="../assets/mobs_netuno/mob_neturno2/pixil-frame-0.png" width="106" alt="Lanceiro Boreal">

**Netuno · miniboss.** Figura ereta com máscara, orelhas e uma arma alongada de gelo. Escudo, deslocamento lateral e disparos.

## Cervo Abissal

<img src="../assets/mobs_netuno/mob_netuno3/pixil-frame-0.png" width="106" alt="Cervo Abissal">

**Netuno · boss.** Quadrúpede ciano com longas extremidades semelhantes a chifres. Prisão de gelo, geadas e escudo.

## Cubos da Tormenta

<img src="../assets/mobs_jupiter/mob-jupiter1/pixil-frame-0.png" width="106" alt="Cubos da Tormenta">

**Júpiter.** Autômatos cinzentos cúbicos, com uma abertura central. Investidor: dash e minas elétricas. Artilheiro: rajadas anunciadas. Gravitacional: atração e disparos.

## Argos, o Olho do Caos

<img src="../assets/mob_final/pixil-frame-0.png" width="106" alt="Argos, o Olho do Caos">

**Nexo · final.** Organismo vermelho com um grande olho central e olhos nas extremidades. Meteoros, atração, prisões, escudos, rajadas e dash. Gira durante investidas e ataques circulares.

## Júpiter: funções, miniboss e boss

| Nome no jogo | Função e aparência |
| --- | --- |
| Cubo Investidor | Mesmo sprite cúbico; abre antes da investida e deixa minas elétricas. |
| Cubo Artilheiro | Mesmo sprite, com marcador amarelo; abre antes da rajada. |
| Cubo Gravitacional | Mesmo sprite, com aro ciano; cria atração e dispara. |
| Núcleo da Tormenta | Miniboss com núcleo cercado por placas flutuantes; escudo e investidas. Sprite autoral `mob_jupiter2`. |
| Titã de Íons | Boss com sprite autoral `mob_jupiter3`, anéis, gravidade e explosões. |

O miniboss e o boss usam suas próprias animações de 21 frames, com flutuação, pulsação e rotação durante ataques.

<img src="../assets/mobs_jupiter/mob_jupiter2/pixil-frame-0.png" width="128" alt="Núcleo da Tormenta">
<img src="../assets/mobs_jupiter/mob_jupiter3/pixil-frame-0.png" width="128" alt="Titã de Íons">

## Nomes dentro do projeto

O catálogo está em [`scripts/combat/enemy_names.gd`](../scripts/combat/enemy_names.gd). A HUD, os avisos de chegada e as fases dos bosses usam os mesmos nomes. A sobrevivência usa os mesmos nomes quando essas espécies aparecem em Plutão.
