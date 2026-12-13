# Galeria de One More Orbit

[Voltar ao README principal](../../README.md) · [Bestiário](../BESTIARIO.md) · [História / Lore](../LORE.md) · [Arenas e Mapas](../ARENAS.md)

Capturas em **1920×1080**, renderizadas diretamente pelo **Godot 4.8 Standard** (`gl_compatibility`) na versão **`v0.4.10`** via [capture_v045_media.gd](../../tools/capture_v045_media.gd), exibindo o menu orgânico em português, a Estação Última Órbita com bancada unificada dos irmãos **Andrezam + M8** e **Zeka** autoral, as armas autorais (`laser` com 4º feixe ciano, `minigun`, `chainsaw`, `redesigned`, `sheriff`), torreta de 14 quadros, **Piranha** e `PropsManuais` reorganizados e com colisão em Marte, os **12 novos sprites autorais de minérios**, Marte Experimental, dungeons de esgoto, HUD touch corrigido (com botão de arma e acessibilidade ativa) e Acervo multilíngue.

## Vídeo de Gameplay — Boss Final (Argos, o Olho do Caos)

- **[Assistir ao vídeo completo contra Argos (`1152×720`, H.264/MP3, 30 FPS)](gameplay-boss-final-argos.mp4)** — gravado no Nexo (Arena 13) via [record_argos_boss_gameplay.gd](../../tools/record_argos_boss_gameplay.gd), atravessando as **3 fases do Argos**, quebra de escudo, torreta animada de 14 quadros, 4º feixe perfurante do `laser`, Eco Temporal de 5s, Fúria (`Berserk`) e extração final no foguete.

---

## 1. Menu Principal (`v0.4.7`)
![Menu principal](gallery/01-menu.png)

## 2. Estação Última Órbita (Bancada Unificada Andrezam + M8, Zeka & Doca)
![Estação Última Órbita com Andrezam, M8, Zeka e Foguete](gallery/02-estacao.png)

## 3. Ato 1 — Marte (4º Feixe do Laser, Torreta, Novos Minérios & PropsManuais)
![Marte em combate na arena orgânica](gallery/03-marte.png)

## 4. Ato 2, Parte 1 — Júpiter (Titã de Íons)
![Júpiter e Titã de Íons](gallery/04-jupiter.png)

## 5. Ato 2, Parte 2 — Netuno (Cervo Abissal)
![Netuno e Cervo Abissal](gallery/05-netuno.png)

## 6. Ato 3 — Nexo (Argos, o Olho do Caos)
![Confronto final contra Argos no Nexo](gallery/06-nexo-argos.png)

## 7. Marte Experimental (Estrada das Bifurcações, Novos Minérios & Piranha)
![Marte Experimental com minérios autorais, ninhos, estruturas externas e esgoto](gallery/07-marte-experimental.png)

## 8. Dungeon de Esgoto Subterrâneo
![Dungeon de Esgoto escura com lanterna focada e itens espalhados](gallery/08-dungeon-esgoto.png)

## 9. Sobrevivência Infinita — Plutão
![Plutão em modo sobrevivência](gallery/09-sobrevivencia-plutao.png)

## 10. Adaptação Mobile (HUD Touch Ergonômico e Personalizável)
![Controles touch ergonômicos em combate](gallery/10-mobile-touch.png)

## 11. Acervo da Expedição & Diários do Viajante
![Acervo com novos sprites de minérios, Diários e Documentos](gallery/11-acervo-diario.png)

## 12. Prólogo Narrativo — Missão Horizonte
![Prólogo Narrativo ao chegar na Estação Última Órbita](gallery/12-prologo.png)

---

## GIFs de Mecânicas & Pacote ZIP

[Ver os oito GIFs de combate](gifs/README.md) · [Baixar pacote de 12 prints Full HD (`one-more-orbit-prints.zip`)](one-more-orbit-prints.zip) · [Baixar pacote de GIFs em ZIP](one-more-orbit-gifs.zip)

## Como regerar esta galeria

```bash
godot --path . --audio-driver Dummy --script res://tools/capture_v045_media.gd
python3 tools/package_screenshots.py
```
