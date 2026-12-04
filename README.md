# One More Orbit

Um traje. Treze arenas. Cinco segundos para mudar tudo.

**Sobreviva às hordas, rebobine o combate e alcance a extração antes que o tempo acabe.** One More Orbit é um jogo 2D de ação em pixel art, com campanha pelo Sistema Solar, sobrevivência infinita e progressão entre tentativas.

[**Windows — v0.3.3**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/OneMoreOrbit.exe) · [**Linux x64 — v0.3.3**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/OneMoreOrbit-Linux-x86_64.tar.gz) · [**Android — v0.3.3**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/OneMoreOrbit.apk) · [Todas as versões](https://github.com/Honorato1337/Noctir/releases)

Versão **0.3.3** para Windows, Linux x64 e Android, com molduras pixeladas nos slots 1, 2, 3 e Eco, nome ECO abaixo do ícone e indicação de recarga. Inclui as otimizações de desempenho, botão Sair e dano de 1000× exclusivo do Teste. Os novos ports passaram nas verificações de pacote; execução em Linux e aparelho Android ainda não foi validada. **O APK usa assinatura nova: pode exigir desinstalar a versão antiga, apagando o progresso.** [Instruções e verificações](docs/EXPORTACAO.md).

Linux também disponível em [**AppImage x86_64**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/OneMoreOrbit-x86_64.AppImage). Dê permissão com `chmod +x OneMoreOrbit-x86_64.AppImage` e execute o arquivo.

[**Vídeo de 30 segundos na arena final**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/OneMoreOrbit-Nexo-30s.mp4) · [**Dez prints em ZIP**](https://github.com/Honorato1337/Noctir/releases/download/v0.3.3/one-more-orbit-prints.zip)

O vídeo é uma demonstração controlada por script, com atributos e módulos elevados, dano ativo e uma continuação após morte. [Detalhes da gravação](docs/GRAVACAO.md).

Vai continuar em outro computador? Leia o [guia de continuidade](docs/CONTINUAR_EM_OUTRO_PC.md).

No código-fonte, **Iniciar expedição** leva à estação Última Órbita: átrio com quatro alas próximas, escadarias, iluminação e atalhos F1–F4. A doca oferece Marte, Júpiter, Netuno e Nexo antes da dificuldade; o arsenal tem seis classes com passivas e dois espaços de arma; ANDR-É cuida do personagem e dos equipamentos, e ZÉ-K recebe o jogador no bar. O dash permanece disponível após limpar a arena. Esta etapa ainda não foi reexportada: Windows distribuído 0.3.3; último APK 0.3.0 conforme indicação do autor. [Fluxo, balanceamento, controles e limites](docs/ESTACAO.md).

![Argos, o Olho do Caos, cercado por hordas e rajadas](docs/media/gallery/06-caos-argos.png)

## Só mais uma órbita

- **Eco temporal:** volte até cinco segundos e deixe uma cópia repetindo seus movimentos e disparos.
- **Armas:** comece com a arma original de tiro simples. Desbloqueie a espingarda por 3 SpaceCoins em Loja → Equipamentos: três projéteis, cadência menor e animação própria. Escolha a arma das próximas runs na aba Equipamentos; compra e seleção ficam salvas.
- **Campanha:** quatro arenas em Marte, quatro em Júpiter, quatro em Netuno e o confronto final no Nexo. Os quatro destinos da campanha usam tilesets autorais com cores próprias.
- **Sobrevivência:** hordas crescentes em Plutão, inimigos dos três planetas e loja de dez segundos entre ondas.
- **Bosses:** ataques próprios, escudos, investidas e eventos de arena. Cada boss planetário da campanha devolve uma chance.
- **Bomba com alcance limitado:** no máximo 12 alvos próximos, com dano de 100%/50%/25% nas faixas de 120/240/360 px.
- **Extração urgente:** quinze segundos para coletar e embarcar. Atrasar custa os três slots e um terço das moedas da run.
- **Escolhas entre partidas:** melhorias permanentes, contratos por SpaceCoin, habilidades, Prestígio e skins.
- **Perfil móvel:** menos inimigos por horda, até 24 ativos, partículas reduzidas e renderização interna com limites próprios de efeitos, incluídos no APK 0.3.3.
- **Três dificuldades:** Fácil, Médio e Difícil; teclado, joystick e controles por toque.

[Ver a espingarda em Loja → Equipamentos](docs/media/equipamentos-espingarda.png). Compra permanente de **3 SpaceCoins**, seleção salva e arma original gratuita.

## Galeria

| Marte · Mandíbula Ferrugem | Netuno · Cervo Abissal |
| --- | --- |
| ![Marte em combate](docs/media/gallery/02-marte.png) | ![Netuno em combate](docs/media/gallery/03-netuno.png) |
| **Júpiter · Cubos da Tormenta** | **Plutão · Sobrevivência** |
| ![Júpiter e Titã de Íons](docs/media/gallery/04-jupiter.png) | ![Hordas em Plutão](docs/media/gallery/05-sobrevivencia.png) |
| **Extração · Três segundos restantes** | **Loja · Decisões sob pressão** |
| ![Foguete e prazo de extração](docs/media/gallery/07-extracao.png) | ![Loja entre arenas](docs/media/gallery/08-loja.png) |
| **Menu principal** | **Eco e slots pixelados** |
| ![Menu principal](docs/media/gallery/01-menu.png) | ![Eco e slots pixelados](docs/media/gallery/09-eco-e-slots.png) |

[**Baixar as 10 prints em ZIP**](docs/media/one-more-orbit-prints.zip) · [Galeria completa e legendas](docs/media/README.md)

Capturas Full HD **1920×1080**, renderizadas no Godot a partir da branch `main`. São cenários de demonstração montados por script para mostrar as artes, o combate e as interfaces atuais. Os PNGs não receberam montagens ou efeitos externos. As imagens antigas foram mantidas fora da galeria principal.

## Mecânicas em movimento

| Movimento | Andando e atirando |
| --- | --- |
| ![Astronauta andando](docs/media/gifs/01-andando.gif) | ![Astronauta andando e disparando](docs/media/gifs/03-andando-atirando.gif) |
| **Espingarda** | **Eco temporal** |
| ![Espingarda: três projéteis](docs/media/gifs/02-espingarda.gif) | ![Eco temporal repetindo os tiros](docs/media/gifs/06-eco.gif) |

[**Ver os oito GIFs**](docs/media/gifs/README.md) · [**Baixar o pacote em ZIP**](docs/media/one-more-orbit-gifs.zip)

Inclui movimento, espingarda comprada, movimento com a arma original, Prisma, dash, Eco, Berserk e tiro simples. A arma original é a inicial gratuita; a espingarda é um equipamento opcional de 3 SpaceCoins. A arma escolhida na aba Equipamentos inicia as próximas runs.

## Habitantes de cada órbita

| Local | Inimigos | Miniboss | Boss |
| --- | --- | --- | --- |
| Marte | Gosma Rubra | Devorador de Sucata | Mandíbula Ferrugem |
| Netuno | Espinho Boreal | Lanceiro Boreal | Cervo Abissal |
| Júpiter | Cubo Investidor, Cubo Artilheiro e Cubo Gravitacional | Núcleo da Tormenta | Titã de Íons |
| Nexo | Espécies dos três planetas | **Argos, o Olho do Caos** | Confronto final |

Os nomes acompanham as silhuetas: gosmas e mandíbulas de ferrugem em Marte, espinhos e formas animais em Netuno, autômatos cúbicos em Júpiter e um organismo de vários olhos no Nexo.

[**Ver o bestiário ilustrado**](docs/BESTIARIO.md)

## Como jogar

No Windows, baixe o `.exe` e execute. No Android, instale o `.apk` da seção Releases. Não é necessário instalar o Godot para jogar.

| Ação | Tecla padrão |
| --- | --- |
| Mover | WASD |
| Mirar e atirar | Mouse + botão esquerdo ou setas |
| Dash | Espaço |
| Eco temporal | Q |
| Berserk, após desbloquear | F |
| Consumíveis | 1 e 2 |
| Equipamento de chão | 3 |
| Embarcar | E, próximo ao veículo |
| Pausar | Esc |

Em Configurações, ajuste os volumes de música, efeitos e interface, a resolução e as teclas. Há preset de movimento pelas setas, suporte a joystick e controles por toque. [Detalhes dos controles](docs/CONFIGURACOES_E_CONTROLES.md).

Você começa com **três chances por run**. Na campanha, o Eco tem uma carga por arena e Berserk é usado uma vez por run; na sobrevivência, ambos recarregam durante o combate. A loja da campanha dura vinte segundos. Rover transporta entre arenas do mesmo planeta; foguete faz as viagens entre planetas.

## Abrir o projeto

Feito em **Godot 4.7.2 Standard / GDScript**, sem plugins obrigatórios.

```powershell
git clone https://github.com/Honorato1337/Noctir.git
```

Importe o `project.godot` da raiz, espere a importação dos recursos e pressione **F5**. Telas e arenas têm cenas editáveis em `scenes/`; o código fica em `scripts/`.

| Documentação | Conteúdo |
| --- | --- |
| [Editar no Godot](docs/EDITAR_NO_GODOT.md) | Cenas, HUD e menus |
| [Arenas](docs/ARENAS.md) | Organização dos mapas |
| [Bestiário](docs/BESTIARIO.md) | Artes, nomes e comportamentos |
| [Combate e loja](docs/COMBATE_E_LOJA.md) | Itens, economia e módulos |
| [Progressão](docs/PROGRESSAO_PERMANENTE.md) | Coins, atributos e saves |
| [Exportação](docs/EXPORTACAO.md) | Gerar e verificar EXE/APK |
| [Desempenho](docs/PERFORMANCE.md) | Limites, otimizações e verificações |
| [Continuar em outro PC](docs/CONTINUAR_EM_OUTRO_PC.md) | Estado atual, instalação e contexto para retomar |
| [Histórico de implementação](docs/HISTORICO_IMPLEMENTACAO.md) | Registro das etapas anteriores |

Para gerar as capturas atuais:

```powershell
godot --path . --script tools/capture_gallery.gd
python tools/package_screenshots.py
```

Testes de referência: `tests/smoke.gd`, `tests/enemy_art.gd`, `tests/shotgun.gd` e `tests/planet_mechanics.gd`. Execute com `godot --headless --path . --script CAMINHO_DO_TESTE`.

## Arte e áudio

Os sprites do astronauta, Guanapo, espingarda e inimigos foram criados pelo autor do projeto. As artes originais ficam preservadas em `assets/` e `assets/actors/astronauta/`. O miniboss e o boss de Júpiter usam os sprites autorais `mob_jupiter2` e `mob_jupiter3`, com animações e transformações durante ataques. Há cenários e efeitos gerados durante o desenvolvimento. O menu usa o áudio fornecido pelo autor, e as trilhas planetárias originais combinam eletrônica espacial com identidades próprias: Marte a 128 BPM, Netuno com post-punk a 160 BPM e Júpiter a 216 BPM.

Projeto em desenvolvimento. As capturas mostram o estado atual da branch principal; os instaladores seguem a versão indicada na release.

## Atualização 0.3.3

Os três slots de inventário compartilham uma moldura de metal e energia na paleta do astronauta. O Eco fica no canto inferior, com seu nome abaixo, indicação de uso e recarga no modo sobrevivência. A moldura é desenhada pelo Godot e permanece nítida em diferentes resoluções. Foram renovadas dez capturas de computador e uma demonstração de 30 segundos com dano ativo.

## Histórico: atualização 0.3.2

As otimizações da 0.3.1 estão incorporadas: limites por quadro para partículas, densidade adaptativa, busca espacial para colisões, HUD a 30 Hz e texturas preparadas. O modo Teste causa 1000× de dano; as partidas normais conservam seu dano. A documentação, os links de download e o guia para continuar em outro computador foram atualizados. Veja [desempenho](docs/PERFORMANCE.md) e [tela de conclusão](docs/media/previews/preview-victory.png).

## Histórico: atualização 0.3.0

Argos ficou duas vezes maior, e os Cubos da Tormenta, 50% maiores, com colisões e navegação ajustadas. As artes existentes ganharam pulsação, flutuação e pequenos saltos por transformação dos sprites. O Android possui perfil automático de desempenho; veja os [limites e detalhes](docs/CONFIGURACOES_E_CONTROLES.md#perfil-de-desempenho-do-celular-030).
