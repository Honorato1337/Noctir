# Bestiário de One More Orbit

[Voltar ao jogo](../README.md) · [Galeria](media/README.md)

Nomes definidos a partir das artes atuais. As imagens abaixo são os PNGs originais do autor, sem redesenho. Os caminhos dos assets foram preservados para manter as animações e referências.

Classificação na interface: os antigos chefes são **minibosses**; os antigos superchefes são **bosses**. O boss final do Nexo continua sendo Argos. Esta alteração é de nomenclatura: vida, ataques, recompensas e ordem dos encontros permanecem iguais. Os identificadores internos `boss` e `superboss` foram preservados para compatibilidade.

## Cinco mutantes das hordas

| Animação original | Espécie e origem | Ataque e resposta |
| --- | --- | --- |
| ![Verde](../assets/actors/planet_mutants/spitter.png) | **Cuspidor de Ferrugem** · Marte | Três tiros em leque depois de 0,55 s. Mude de direção quando as linhas verdes aparecerem. |
| ![Vermelho](../assets/actors/planet_mutants/ember.png) | **Veio Rubro** · Marte | Até três explosões alinhadas. A primeira marca acende após 0,85 s e as seguintes em intervalos de 0,2 s. Saia pela lateral. |
| ![Roxo](../assets/actors/planet_mutants/gorilla.png) | **Gorila de Íons** · Júpiter | Oito disparos radiais após 0,72 s. Afaste-se e passe entre duas linhas. |
| ![Branco](../assets/actors/planet_mutants/mantis.png) | **Louva-Gelo** · Netuno | Corte de 112 px após 0,52 s. Passe para trás dele ou use uma parede. |
| ![Turquesa](../assets/actors/planet_mutants/sludge.png) | **Lodo Glacial** · Netuno | Marca o chão por 1 s. O gelo causa dano e reduz a velocidade em 38% durante 1,7 s dentro da zona. Saia antes de ela fechar. |

Os mutantes ocupam vagas da onda normal e também aparecem nas misturas do Nexo e de Plutão. Eles causam dano pelos ataques anunciados, sem dano extra de contato. As zonas somem quando o responsável morre.

Para editar as animações no Godot, abra `scenes/actors/enemy.tscn`, selecione **MutantVisual** e abra **Sprite Frames**. As cinco animações estão em `assets/actors/planet_mutants/mutants.tres`. Alcance, aviso, intervalo e escala de movimento ficam em `scripts/combat/planet_mutant.gd`. A validação usa `tests/planet_mutants.gd`.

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
