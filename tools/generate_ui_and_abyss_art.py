#!/usr/bin/env python3
"""Gera PNGs pixel art (RGBA8) substituindo os SVGs de UI e adicionando props dos abismos planetários."""

import os
import re
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def parse_hex(color: str) -> tuple[int, int, int, int]:
    c = color.lstrip("#")
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), 255)


def rasterize_pixel_svg(svg_path: str, width: int, height: int) -> Image.Image:
    """Rasteriza SVG composto por caminhos ortogonais de coordenadas inteiras (M/m/h/v/H/V/z)."""
    with open(svg_path, "r", encoding="utf-8") as f:
        text = f.read()
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    for fill_hex, d in re.findall(r'fill="([^"]+)"[^>]*d="([^"]+)"', text):
        rgba = parse_hex(fill_hex)
        tokens = re.findall(r"[A-Za-z]|-?\d+", d)
        idx = 0
        x = y = 0
        sub_x = sub_y = 0
        cmd = ""
        pts: list[tuple[int, int]] = []

        def flush_poly() -> None:
            if len(pts) < 3:
                pts.clear()
                return
            xs = [p[0] for p in pts]
            ys = [p[1] for p in pts]
            # O SVG usa contorno horario ou anti-horario; preenchimento via scanline ortogonal:
            edges = []
            for i in range(len(pts)):
                x1, y1 = pts[i]
                x2, y2 = pts[(i + 1) % len(pts)]
                if y1 != y2:
                    if y1 > y2:
                        x1, y1, x2, y2 = x2, y2, x1, y1
                    edges.append((y1, y2, x1))
            for sy in range(max(0, min(ys)), min(height, max(ys))):
                xs_cross = sorted(ex for ey1, ey2, ex in edges if ey1 <= sy < ey2)
                for k in range(0, len(xs_cross) - 1, 2):
                    for sx in range(max(0, xs_cross[k]), min(width, xs_cross[k + 1])):
                        img.putpixel((sx, sy), rgba)
            pts.clear()

        while idx < len(tokens):
            tok = tokens[idx]
            if tok.isalpha():
                cmd = tok
                idx += 1
                if cmd in ("z", "Z"):
                    flush_poly()
                    x, y = sub_x, sub_y
                continue
            val = int(tok)
            if cmd == "M":
                flush_poly()
                x = val
                y = int(tokens[idx + 1])
                idx += 2
                sub_x, sub_y = x, y
                pts.append((x, y))
                cmd = "L"
            elif cmd == "m":
                flush_poly()
                x += val
                y += int(tokens[idx + 1])
                idx += 2
                sub_x, sub_y = x, y
                pts.append((x, y))
                cmd = "l"
            elif cmd == "L":
                x = val
                y = int(tokens[idx + 1])
                idx += 2
                pts.append((x, y))
            elif cmd == "l":
                x += val
                y += int(tokens[idx + 1])
                idx += 2
                pts.append((x, y))
            elif cmd == "h":
                x += val
                idx += 1
                pts.append((x, y))
            elif cmd == "H":
                x = val
                idx += 1
                pts.append((x, y))
            elif cmd == "v":
                y += val
                idx += 1
                pts.append((x, y))
            elif cmd == "V":
                y = val
                idx += 1
                pts.append((x, y))
            else:
                idx += 1
        flush_poly()
    return img


def build_slider_handle() -> Image.Image:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = img.load()
    dark = parse_hex("12173d")
    body = parse_hex("53a1ad")
    cyan = parse_hex("78fae6")
    hi = parse_hex("c1d9f2")
    for y in range(2, 14):
        for x in range(4, 12):
            if y in (2, 13) or x in (4, 11):
                px[x, y] = dark
            elif x <= 6 or y <= 4:
                px[x, y] = hi if y == 3 else cyan
            else:
                px[x, y] = body
    for y in range(5, 11):
        px[7, y] = dark
        px[8, y] = hi
    return img


def draw_px_rect(draw: ImageDraw.ImageDraw, x: int, y: int, w: int, h: int, color: tuple[int, int, int, int]) -> None:
    if w > 0 and h > 0:
        draw.rectangle([x, y, x + w - 1, y + h - 1], fill=color)


def build_sector_abyss_props() -> Image.Image:
    sheet = Image.new("RGBA", (192, 64), (0, 0, 0, 0))
    draw = ImageDraw.Draw(sheet)

    outline = parse_hex("12173d")
    # --- Coluna 0 (0..63): Jupiter — Condutor / Bobina da Tempestade ---
    j_dark = parse_hex("19233d")
    j_mid = parse_hex("28385c")
    j_hi = parse_hex("5b6f9e")
    j_cyan = parse_hex("78fae6")
    j_gold = parse_hex("e8b86d")
    draw_px_rect(draw, 10, 44, 44, 14, outline)
    draw_px_rect(draw, 12, 46, 40, 10, j_dark)
    draw_px_rect(draw, 14, 46, 36, 4, j_mid)
    draw_px_rect(draw, 22, 14, 20, 32, outline)
    draw_px_rect(draw, 24, 16, 16, 28, j_mid)
    draw_px_rect(draw, 24, 16, 4, 28, j_hi)
    for ry in (20, 28, 36):
        draw_px_rect(draw, 18, ry, 28, 5, outline)
        draw_px_rect(draw, 20, ry + 1, 24, 3, j_hi)
    draw_px_rect(draw, 27, 23, 10, 12, outline)
    draw_px_rect(draw, 29, 25, 6, 8, j_cyan)
    draw_px_rect(draw, 26, 6, 12, 10, outline)
    draw_px_rect(draw, 28, 8, 8, 6, j_gold)
    draw_px_rect(draw, 30, 3, 4, 5, j_cyan)

    # --- Coluna 1 (64..127): Netuno / Plutao — Pinaculo Glacial ---
    ox = 64
    n_dark = parse_hex("13263d")
    n_mid = parse_hex("234a6b")
    n_light = parse_hex("4e88ad")
    n_ice = parse_hex("78fae6")
    n_hi = parse_hex("c1d9f2")
    draw_px_rect(draw, ox + 8, 44, 48, 14, outline)
    draw_px_rect(draw, ox + 10, 46, 44, 10, n_dark)
    draw_px_rect(draw, ox + 12, 46, 40, 4, n_mid)
    draw_px_rect(draw, ox + 18, 28, 28, 18, outline)
    draw_px_rect(draw, ox + 20, 30, 24, 14, n_mid)
    draw_px_rect(draw, ox + 20, 30, 8, 14, n_light)
    draw_px_rect(draw, ox + 24, 12, 16, 18, outline)
    draw_px_rect(draw, ox + 26, 14, 12, 14, n_light)
    draw_px_rect(draw, ox + 28, 16, 4, 10, n_hi)
    draw_px_rect(draw, ox + 28, 5, 8, 9, outline)
    draw_px_rect(draw, ox + 30, 7, 4, 5, n_ice)
    draw_px_rect(draw, ox + 11, 35, 9, 13, outline)
    draw_px_rect(draw, ox + 13, 37, 5, 9, n_light)
    draw_px_rect(draw, ox + 44, 34, 9, 14, outline)
    draw_px_rect(draw, ox + 46, 36, 5, 10, n_ice)

    # --- Coluna 2 (128..191): Nexo — Monolito Obsidiana Alienigena ---
    ox = 128
    x_dark = parse_hex("1a1430")
    x_mid = parse_hex("36275e")
    x_hi = parse_hex("6b74b2")
    x_cyan = parse_hex("7ef2ff")
    x_mag = parse_hex("f284c4")
    draw_px_rect(draw, ox + 14, 48, 36, 10, outline)
    draw_px_rect(draw, ox + 16, 50, 32, 6, x_dark)
    draw_px_rect(draw, ox + 20, 12, 24, 38, outline)
    draw_px_rect(draw, ox + 22, 14, 20, 34, x_mid)
    draw_px_rect(draw, ox + 22, 14, 5, 34, x_hi)
    draw_px_rect(draw, ox + 24, 6, 16, 8, outline)
    draw_px_rect(draw, ox + 26, 8, 12, 4, x_mid)
    draw_px_rect(draw, ox + 29, 20, 6, 14, outline)
    draw_px_rect(draw, ox + 30, 21, 4, 12, x_cyan)
    draw_px_rect(draw, ox + 30, 37, 4, 6, x_mag)
    draw_px_rect(draw, ox + 11, 24, 6, 12, outline)
    draw_px_rect(draw, ox + 13, 26, 2, 8, x_mag)
    draw_px_rect(draw, ox + 47, 22, 6, 12, outline)
    draw_px_rect(draw, ox + 49, 24, 2, 8, x_cyan)

    return sheet


def main() -> None:
    os.makedirs(os.path.join(ROOT, "assets/ui"), exist_ok=True)
    os.makedirs(os.path.join(ROOT, "assets/environment/expedition"), exist_ok=True)

    menu_png = rasterize_pixel_svg(os.path.join(ROOT, "assets/environment/menu_icons.svg"), 224, 16)
    menu_png.save(os.path.join(ROOT, "assets/ui/menu_icons_16x16.png"))

    attr_png = rasterize_pixel_svg(os.path.join(ROOT, "assets/environment/attribute_icons.svg"), 128, 16)
    attr_png.save(os.path.join(ROOT, "assets/ui/attribute_icons_16x16.png"))

    slider_png = build_slider_handle()
    slider_png.save(os.path.join(ROOT, "assets/ui/slider_handle_16x16.png"))

    abyss_png = build_sector_abyss_props()
    abyss_png.save(os.path.join(ROOT, "assets/environment/expedition/sector_abyss_props_64x64.png"))

    print("Generated UI & abyss pixel art PNGs cleanly.")


if __name__ == "__main__":
    main()
