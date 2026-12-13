#!/usr/bin/env python3
"""Pós-processa builds/web/index.html com tema espacial v0.4.10, OpenGraph, tela cheia e dica de áudio."""

import os
import re
import sys

HEAD_SNIPPET = """
<!-- omo-web-polish-head -->
<meta name="description" content="One More Orbit (v0.4.10) — Twin-stick sci-fi em pixel art com extração rogue-lite. 1º lugar Game Jam+." />
<meta property="og:title" content="One More Orbit — Jogue Agora (v0.4.10)" />
<meta property="og:description" content="Explore Marte, Júpiter, Netuno e o Nexo de Argos direto no navegador. Sobreviva à órbita e volte à Estação Última Órbita." />
<meta property="og:type" content="website" />
<meta name="theme-color" content="#080b18" />
<style id="omo-web-polish">
  html, body {
    background: radial-gradient(circle at 75% 20%, #141c38 0%, #080b18 65%, #04060e 100%) !important;
    color: #dce8f5 !important;
    font-family: monospace, sans-serif;
  }
  #canvas {
    image-rendering: pixelated;
    image-rendering: crisp-edges;
  }
  #status {
    background: rgba(8, 11, 24, 0.94) !important;
  }
  #status-progress {
    background-color: #10172b !important;
    border: 2px solid #78fae6 !important;
    border-radius: 4px !important;
    box-shadow: 0 0 18px rgba(120, 250, 230, 0.25);
  }
  #status-progress-inner {
    background: linear-gradient(90deg, #78fae6, #ffe58a) !important;
  }
  #omo-web-bar {
    position: fixed;
    top: 10px;
    right: 12px;
    z-index: 9999;
    display: flex;
    align-items: center;
    gap: 8px;
    pointer-events: none;
  }
  #omo-audio-hint {
    background: rgba(16, 23, 43, 0.86);
    border: 1px solid #ffe58a;
    color: #ffe58a;
    padding: 5px 10px;
    font-size: 12px;
    border-radius: 3px;
    transition: opacity 0.45s ease;
  }
  #omo-fs-btn {
    pointer-events: auto;
    background: rgba(16, 23, 43, 0.88);
    border: 1px solid #78fae6;
    color: #78fae6;
    padding: 5px 10px;
    font-size: 12px;
    font-family: monospace, sans-serif;
    border-radius: 3px;
    cursor: pointer;
  }
  #omo-fs-btn:hover {
    background: #1a2848;
    color: #ffe58a;
    border-color: #ffe58a;
  }
</style>
"""

BODY_SNIPPET = """
<!-- omo-web-polish-body -->
<div id="omo-web-bar">
  <span id="omo-audio-hint">Clique no jogo para ativar o áudio</span>
  <button id="omo-fs-btn" type="button" title="Alternar tela cheia">⛶ Tela Cheia</button>
</div>
<script>
  (function () {
    const hint = document.getElementById('omo-audio-hint');
    const fsBtn = document.getElementById('omo-fs-btn');
    function hideHint() {
      if (!hint) return;
      hint.style.opacity = '0';
      setTimeout(() => { if (hint.parentNode) hint.style.display = 'none'; }, 500);
    }
    window.addEventListener('pointerdown', hideHint, { once: true });
    window.addEventListener('keydown', hideHint, { once: true });
    if (fsBtn) {
      fsBtn.addEventListener('click', () => {
        hideHint();
        const target = document.getElementById('canvas') || document.documentElement;
        if (!document.fullscreenElement) {
          (target.requestFullscreen || document.documentElement.requestFullscreen)?.call(document.documentElement);
        } else {
          document.exitFullscreen?.();
        }
      });
    }
  })();
</script>
"""


def polish_html(path: str) -> None:
    with open(path, "r", encoding="utf-8") as f:
        html = f.read()

    if "omo-web-polish-head" in html:
        print("OK (já polido):", path)
        return

    html = re.sub(r"<title>.*?</title>", "<title>One More Orbit — Jogue Agora (v0.4.10)</title>", html, count=1, flags=re.S)
    if "</head>" in html:
        html = html.replace("</head>", HEAD_SNIPPET + "\n</head>", 1)
    if "</body>" in html:
        html = html.replace("</body>", BODY_SNIPPET + "\n</body>", 1)

    with open(path, "w", encoding="utf-8") as f:
        f.write(html)
    print("OK (web shell polido):", path)


def main() -> int:
    target = sys.argv[1] if len(sys.argv) > 1 else os.path.join("builds", "web", "index.html")
    if not os.path.isfile(target):
        print(f"ERRO: arquivo não encontrado: {target}", file=sys.stderr)
        return 1
    polish_html(target)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
