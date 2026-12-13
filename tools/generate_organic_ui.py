#!/usr/bin/env python3
"""Gera kit de UI orgânica em pixel art 32x32 com paleta fixa de 16 cores (estilo Aseprite)."""

import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "ui", "organic")

# Paleta mestre fixa de 16 cores (hue-shifted: sombras frias índigo, luzes menta/creme)
PALETTE = {
    ".": (0, 0, 0, 0),          # transparente
    "0": (8, 10, 22, 255),      # 01 Void Outline
    "1": (17, 22, 42, 255),     # 02 Deep Hull Shadow
    "2": (26, 36, 61, 255),     # 03 Slate Base Dark
    "3": (37, 52, 82, 255),     # 04 Slate Mid
    "4": (54, 75, 112, 255),    # 05 Slate Light
    "5": (83, 110, 148, 255),   # 06 Steel Edge
    "6": (138, 166, 196, 255),  # 07 Rim Highlight
    "7": (18, 54, 63, 255),     # 08 Bio-Teal Shadow
    "8": (31, 92, 100, 255),    # 09 Bio-Teal Mid
    "9": (57, 153, 151, 255),   # 10 Bio-Teal Bright
    "A": (110, 230, 210, 255),  # 11 Mint Glow
    "B": (194, 255, 240, 255),  # 12 Specular Mint
    "C": (112, 64, 34, 255),    # 13 Amber Shadow
    "D": (201, 127, 54, 255),   # 14 Amber Mid
    "E": (242, 201, 107, 255),  # 15 Warm Gold
    "F": (255, 243, 196, 255),  # 16 Cream Spark
}


def corner_cut(x: int, y: int, w: int = 32, h: int = 32, rx: float = 11.5, ry: float = 11.5, flat_bottom: bool = False) -> float:
    """Distância aproximada em pixels para dentro de uma cápsula/superelipse orgânica."""
    cx = rx if x < rx else (w - 1 - rx if x > w - 1 - rx else x)
    if flat_bottom:
        cy = ry if y < ry else y
    else:
        cy = ry if y < ry else (h - 1 - ry if y > h - 1 - ry else y)
    dx = (x - cx) / max(0.001, rx)
    dy = (y - cy) / max(0.001, ry)
    if (x < rx or x > w - 1 - rx) and (y < ry or (not flat_bottom and y > h - 1 - ry)):
        d = (abs(dx) ** 2.05 + abs(dy) ** 2.05) ** (1.0 / 2.05)
        return (1.0 - d) * min(rx, ry)
    return float(min(x, (w - 1) - x, y, (h - 1) - y))


def make_organic_button(
    fill_top: str,
    fill_mid: str,
    fill_bot: str,
    rim_top: str,
    rim_side: str,
    bevel_bot: str,
    gem_hi: str,
    gem_mid: str,
    outline: str = "0",
) -> Image.Image:
    """Botão cápsula bem arredondada (32x32, raio 12px) com chanfro 2.5D e 9-slice limpo (margem 13px)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()

    for y in range(32):
        for x in range(32):
            if y == 0 or y == 31:
                continue
            d = corner_cut(x, y - 1, 32, 30, 12.2, 12.2)
            if d < -0.15:
                continue
            if d < 1.35:
                col = outline
            elif d < 2.85:
                if y <= 8:
                    col = rim_top
                elif y >= 22:
                    col = bevel_bot
                else:
                    col = rim_side
            elif y >= 24 and d < 4.8:
                col = bevel_bot
            else:
                # Centro vertical (y=13..18) 100% uniforme em fill_mid para 9-slice perfeito
                if y <= 6:
                    col = fill_top
                elif y == 7:
                    col = fill_top if (x < 12 or x > 19) else fill_mid
                elif y >= 23:
                    col = fill_bot
                else:
                    col = fill_mid
            px[x, y] = PALETTE[col]

    # Sombra orgânica curva na base (y=31)
    for x in range(10, 22):
        px[x, 31] = PALETTE["0"]

    # Brilho artesanal curvo nas extremidades (dentro da margem 13px do 9-slice)
    for (gx, gy, c) in [
        (6, 6, gem_hi), (7, 5, gem_hi), (8, 5, gem_mid), (5, 8, gem_mid),
        (25, 6, gem_hi), (24, 5, gem_hi), (23, 5, gem_mid), (26, 8, gem_mid),
        (6, 23, bevel_bot), (25, 23, bevel_bot),
    ]:
        px[gx, gy] = PALETTE[c]

    # Linha de brilho suave no topo
    for x in range(10, 22):
        px[x, 3] = PALETTE[rim_top]
    return img


def make_organic_panel(
    outer: str = "0",
    border_hi: str = "6",
    border_mid: str = "5",
    border_lo: str = "3",
    inner_edge: str = "1",
    bg_top: str = "2",
    bg_mid: str = "1",
    gem_hi: str = "E",
    gem_mid: str = "D",
    inset: bool = False,
) -> Image.Image:
    """Painel orgânico 32x32 com cantos curvos largos (raio 10.5px), cantoneiras artesanais e centro limpo (margem 13px)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    radius = 8.5 if inset else 10.8

    for y in range(32):
        for x in range(32):
            d = corner_cut(x, y, 32, 32, radius, radius)
            if d < -0.1:
                continue
            if d < 1.35:
                col = outer
            elif d < 2.85:
                if inset:
                    col = inner_edge if y < 14 else border_lo
                else:
                    if y <= 9:
                        col = border_hi
                    elif y >= 22:
                        col = border_lo
                    else:
                        col = border_mid
            elif d < 4.25:
                if inset:
                    col = outer if y <= 5 else bg_mid
                else:
                    col = border_lo if y < 22 else inner_edge
            elif d < 5.35:
                col = inner_edge if not inset else bg_mid
            else:
                # Centro 13..18 uniforme para 9-slice sem qualquer bloco esticado!
                if not inset and y <= 8:
                    col = bg_top
                else:
                    col = bg_mid
            px[x, y] = PALETTE[col]

    if not inset:
        # Cantoneiras orgânicas douradas/âmbar nos 4 cantos (100% dentro da margem 13px)
        for (cx, cy, sx, sy) in [(6, 6, 1, 1), (25, 6, -1, 1), (6, 25, 1, -1), (25, 25, -1, -1)]:
            px[cx, cy] = PALETTE["F" if sy > 0 else gem_hi]
            px[cx + sx, cy] = PALETTE[gem_hi]
            px[cx, cy + sy] = PALETTE[gem_hi]
            px[cx + sx * 2, cy] = PALETTE[gem_mid]
            px[cx, cy + sy * 2] = PALETTE[gem_mid]
            px[cx + sx, cy + sy] = PALETTE[outer]
        # Rebites sutis dentro das margens laterais/superiores
        for mx in (11, 20):
            px[mx, 3] = PALETTE[border_mid]
            px[mx, 28] = PALETTE[inner_edge]
    return img


def make_focus_ring() -> Image.Image:
    """Moldura orgânica de foco 32x32 em cápsula dourada (centro transparente)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    for y in range(32):
        for x in range(32):
            d = corner_cut(x, y, 32, 32, 12.2, 12.2)
            if d < -0.1 or d >= 2.8:
                continue
            if d < 0.9:
                col = "C"
            elif d < 2.0:
                col = "F" if y <= 9 else ("E" if y <= 22 else "D")
            else:
                col = "C"
            px[x, y] = PALETTE[col]
    for (fx, fy) in [(6, 6), (25, 6), (6, 25), (25, 25)]:
        px[fx, fy] = PALETTE["F"]
    return img


def make_tab(selected: bool) -> Image.Image:
    """Aba 32x32 com arco superior bem arredondado (raio 10px) e base conectada."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    for y in range(32):
        for x in range(32):
            if y == 0:
                continue
            d = corner_cut(x, y - 1, 32, 31, 10.2, 10.2, flat_bottom=True)
            if d < -0.1:
                continue
            if y == 31:
                col = "8" if selected else "0"
            elif d < 1.35:
                col = "0"
            elif d < 2.85:
                if selected:
                    col = "B" if y <= 6 else ("A" if y <= 14 else "9")
                else:
                    col = "5" if y <= 6 else "4"
            else:
                if selected:
                    col = "8" if y <= 7 else "7"
                else:
                    col = "3" if y <= 7 else "2"
            px[x, y] = PALETTE[col]
    if selected:
        for x in range(10, 22):
            px[x, 3] = PALETTE["B"]
        px[6, 6] = PALETTE["F"]
        px[25, 6] = PALETTE["F"]
    return img


def make_slider_bar(filled: bool) -> Image.Image:
    """Trilho / preenchimento de slider 32x32 (cápsula grossa centralizada em y=8..24)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    top, bot = 8, 24
    for y in range(top, bot):
        for x in range(32):
            d = corner_cut(x, y - top, 32, bot - top, 7.2, 7.2)
            if d < -0.1:
                continue
            if d < 1.2:
                col = "0"
            elif d < 2.4:
                if filled:
                    col = "B" if y <= 12 else ("A" if y <= 18 else "8")
                else:
                    col = "4" if y <= 12 else "2"
            else:
                if filled:
                    col = "A" if y <= 14 else "9"
                else:
                    col = "1"
            px[x, y] = PALETTE[col]
    return img


def make_slider_grabber() -> Image.Image:
    """Orbe tátil 32x32 para slider (esfera orgânica com aro metálico e núcleo luminoso)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 15.5, 15.5
    for y in range(32):
        for x in range(32):
            r = math.hypot(x - cx, y - cy)
            if r > 11.4:
                continue
            if r > 9.9:
                col = "0"
            elif r > 7.8:
                col = "6" if y < 14 else ("4" if y < 20 else "2")
            elif r > 6.5:
                col = "0"
            else:
                rl = math.hypot(x - (cx - 2.2), y - (cy - 2.4))
                if rl < 2.3:
                    col = "F"
                elif rl < 4.0:
                    col = "B"
                elif rl < 5.8:
                    col = "A"
                elif rl < 7.4:
                    col = "9"
                else:
                    col = "7"
            px[x, y] = PALETTE[col]
    return img


def make_menu_crest() -> Image.Image:
    """Emblema orbital 32x32 (planeta com anel curvo e estrela-guia, 16 cores)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 15.5, 16.0

    for y in range(32):
        for x in range(32):
            dx = (x - cx) * math.cos(-0.42) - (y - cy) * math.sin(-0.42)
            dy = (x - cx) * math.sin(-0.42) + (y - cy) * math.cos(-0.42)
            ell = math.hypot(dx / 13.2, dy / 4.2)
            if 0.80 <= ell <= 1.06 and dy < 0.4:
                px[x, y] = PALETTE["E" if ell < 0.94 else "D"]

    for y in range(32):
        for x in range(32):
            r = math.hypot(x - cx, y - cy)
            if r > 8.4:
                continue
            if r > 7.3:
                px[x, y] = PALETTE["0"]
            else:
                lx = (x - (cx - 2.6)) / 7.5
                ly = (y - (cy - 2.6)) / 7.5
                lit = 1.0 - math.hypot(lx, ly) * 0.78
                band = 0.08 * math.sin((y - cy) * 0.9 + (x - cx) * 0.25)
                v = lit + band
                if v > 0.74:
                    col = "B"
                elif v > 0.50:
                    col = "A"
                elif v > 0.26:
                    col = "9"
                elif v > 0.06:
                    col = "8"
                else:
                    col = "7"
                px[x, y] = PALETTE[col]

    for y in range(32):
        for x in range(32):
            dx = (x - cx) * math.cos(-0.42) - (y - cy) * math.sin(-0.42)
            dy = (x - cx) * math.sin(-0.42) + (y - cy) * math.cos(-0.42)
            ell = math.hypot(dx / 13.2, dy / 4.2)
            if 0.78 <= ell <= 1.08 and dy >= -0.2:
                if ell > 1.00 or ell < 0.83:
                    px[x, y] = PALETTE["C"]
                elif dx < 2.0:
                    px[x, y] = PALETTE["F"]
                else:
                    px[x, y] = PALETTE["E"]

    for (sx, sy, c) in [(26, 6, "F"), (26, 5, "E"), (26, 7, "E"), (25, 6, "E"), (27, 6, "E"), (6, 25, "A")]:
        px[sx, sy] = PALETTE[c]
    return img


def verify_palette(img: Image.Image, name: str) -> None:
    allowed = set(PALETTE.values())
    used = set(img.get_flattened_data()) if hasattr(img, "get_flattened_data") else set(img.getdata())
    extra = used - allowed
    if extra:
        raise ValueError(f"{name} usa cores fora da paleta de 16 cores: {extra}")
    opaque_count = len([c for c in used if c[3] > 0])
    print(f"OK {name}: {img.size[0]}x{img.size[1]}, {opaque_count} cores (<= 16)")


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    assets = {
        "panel_card_32x32.png": make_organic_panel(),
        "panel_inset_32x32.png": make_organic_panel(inset=True),
        "btn_normal_32x32.png": make_organic_button("4", "3", "2", "6", "5", "1", "6", "5"),
        "btn_hover_32x32.png": make_organic_button("9", "8", "7", "B", "A", "1", "F", "E"),
        "btn_primary_32x32.png": make_organic_button("B", "A", "9", "F", "B", "8", "F", "E"),
        "btn_primary_hover_32x32.png": make_organic_button("F", "B", "A", "F", "E", "9", "F", "E"),
        "btn_disabled_32x32.png": make_organic_button("2", "1", "1", "3", "2", "0", "3", "2"),
        "btn_focus_32x32.png": make_focus_ring(),
        "tab_normal_32x32.png": make_tab(False),
        "tab_selected_32x32.png": make_tab(True),
        "slider_track_32x32.png": make_slider_bar(False),
        "slider_fill_32x32.png": make_slider_bar(True),
        "slider_grabber_32x32.png": make_slider_grabber(),
        "menu_crest_32x32.png": make_menu_crest(),
    }

    for fname, img in assets.items():
        verify_palette(img, fname)
        img.save(os.path.join(OUT_DIR, fname), "PNG")


if __name__ == "__main__":
    main()
