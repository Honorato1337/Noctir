#!/usr/bin/env python3
"""Gera assets pixel art de polimento: backdrop do menu, atlas de projéteis e marcadores do cânion."""

import math
import os
import random
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def px_circle(draw: ImageDraw.ImageDraw, cx: int, cy: int, r: int, color: tuple[int, int, int, int]) -> None:
    for y in range(cy - r, cy + r + 1):
        for x in range(cx - r, cx + r + 1):
            if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r:
                draw.point((x, y), fill=color)


def generate_main_menu_backdrop() -> str:
    w, h = 384, 240
    img = Image.new("RGBA", (w, h), (8, 11, 24, 255))
    px = img.load()

    # Gradiente vertical ditherizado (espaco profundo)
    bands = [
        (0, (7, 9, 20)),
        (60, (11, 16, 34)),
        (135, (18, 24, 50)),
        (195, (28, 30, 58)),
        (240, (16, 18, 34)),
    ]

    def sample_band(y: int) -> tuple[int, int, int]:
        for i in range(len(bands) - 1):
            y0, c0 = bands[i]
            y1, c1 = bands[i + 1]
            if y0 <= y <= y1:
                t = (y - y0) / max(1, y1 - y0)
                return tuple(int(c0[k] + (c1[k] - c0[k]) * t) for k in range(3))
        return bands[-1][1]

    bayer = ((0, 2), (3, 1))
    for y in range(h):
        c_curr = sample_band(y)
        c_next = sample_band(min(h - 1, y + 2))
        for x in range(w):
            mix = bayer[y % 2][x % 2] * 0.25
            r = int(c_curr[0] * (1.0 - mix) + c_next[0] * mix)
            g = int(c_curr[1] * (1.0 - mix) + c_next[1] * mix)
            b = int(c_curr[2] * (1.0 - mix) + c_next[2] * mix)
            px[x, y] = (r, g, b, 255)

    # Nebulosa diagonal sutil em pixel art
    rng = random.Random(42045)
    for _ in range(1800):
        t = rng.random()
        nx = int(w * (0.08 + 0.85 * t) + rng.gauss(0, 28))
        ny = int(h * (0.72 - 0.55 * t) + rng.gauss(0, 18))
        if 0 <= nx < w and 0 <= ny < h:
            r0, g0, b0, _ = px[nx, ny]
            if rng.random() < 0.65:
                px[nx, ny] = (min(255, r0 + 14), min(255, g0 + 18), min(255, b0 + 36), 255)
            else:
                px[nx, ny] = (min(255, r0 + 26), min(255, g0 + 12), min(255, b0 + 28), 255)

    # Estrelas pixeladas + brilhos em cruz
    star_colors = [
        (170, 195, 240, 255),
        (225, 240, 255, 255),
        (255, 214, 175, 255),
        (140, 224, 255, 255),
    ]
    for i in range(150):
        sx = rng.randint(4, w - 5)
        sy = rng.randint(4, h - 48)
        col = star_colors[i % len(star_colors)]
        px[sx, sy] = col
        if i % 19 == 0:
            dim = (col[0] // 2, col[1] // 2, col[2] // 2, 255)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= sx + dx < w and 0 <= sy + dy < h:
                    px[sx + dx, sy + dy] = dim

    # Planeta Marte no horizonte superior esquerdo-centro (sem competir com botões da esquerda nem plataforma à direita)
    pcx, pcy, pr = 186, 68, 34
    for y in range(pcy - pr - 3, pcy + pr + 4):
        for x in range(pcx - pr - 3, pcx + pr + 4):
            if not (0 <= x < w and 0 <= y < h):
                continue
            dx = x - pcx
            dy = y - pcy
            dist = math.hypot(dx, dy)
            if pr < dist <= pr + 2.2:
                # Atmosfera laranja-suave no lado iluminado
                lit = (-dx * 0.65 - dy * 0.55) / max(1.0, pr)
                if lit > -0.1:
                    r0, g0, b0, _ = px[x, y]
                    px[x, y] = (min(255, r0 + 48), min(255, g0 + 24), min(255, b0 + 12), 255)
            elif dist <= pr:
                nx = dx / pr
                ny = dy / pr
                light = -0.68 * nx - 0.52 * ny + 0.18
                # Faixas e crateras de Marte em pixel art
                band = math.sin(ny * 7.5 + nx * 1.8) * 0.12
                crater = ((x // 3) * 17 + (y // 3) * 31) % 13 == 0
                val = light + band - (0.14 if crater else 0.0)
                if val > 0.58:
                    px[x, y] = (255, 166, 98, 255)
                elif val > 0.28:
                    px[x, y] = (218, 96, 52, 255)
                elif val > 0.02:
                    px[x, y] = (152, 54, 38, 255)
                elif val > -0.25:
                    px[x, y] = (86, 30, 36, 255)
                else:
                    px[x, y] = (36, 20, 38, 255)

    # Silhueta distante da Estacao Ultima Orbita (superior direito)
    draw = ImageDraw.Draw(img)
    stx, sty = 296, 46
    # Painel solar esquerdo e direito
    draw.rectangle([stx - 28, sty - 6, stx - 10, sty + 5], fill=(38, 56, 94, 255), outline=(66, 98, 152, 255))
    draw.rectangle([stx + 10, sty - 6, stx + 28, sty + 5], fill=(38, 56, 94, 255), outline=(66, 98, 152, 255))
    for gx in range(stx - 24, stx - 10, 4):
        draw.line([(gx, sty - 5), (gx, sty + 4)], fill=(26, 38, 68, 255))
    for gx in range(stx + 14, stx + 28, 4):
        draw.line([(gx, sty - 5), (gx, sty + 4)], fill=(26, 38, 68, 255))
    # Nucleo da estacao
    draw.rectangle([stx - 9, sty - 8, stx + 9, sty + 7], fill=(74, 92, 128, 255), outline=(128, 154, 198, 255))
    draw.rectangle([stx - 3, sty - 15, stx + 3, sty - 8], fill=(92, 112, 152, 255))
    draw.rectangle([stx - 4, sty + 7, stx + 4, sty + 13], fill=(56, 70, 102, 255))
    # Antena e luzes ciano/âmbar
    draw.line([(stx, sty - 15), (stx, sty - 21)], fill=(154, 180, 222, 255))
    px[stx, sty - 22] = (255, 112, 74, 255)
    draw.rectangle([stx - 5, sty - 3, stx - 2, sty], fill=(96, 232, 255, 255))
    draw.rectangle([stx + 2, sty - 3, stx + 5, sty], fill=(96, 232, 255, 255))

    # Silhuetas de asteroides / rochas orbitais no rodape para enquadrar a plataforma
    ridge_heights = []
    for x in range(w):
        h_val = (
            18
            + 7 * math.sin(x * 0.032)
            + 4 * math.cos(x * 0.085 + 1.2)
            + (3 if (x // 5) % 4 == 0 else 0)
        )
        ridge_heights.append(int(h_val))

    for x in range(w):
        top_y = h - ridge_heights[x]
        for y in range(top_y, h):
            if y == top_y:
                px[x, y] = (58, 72, 110, 255)
            elif y < top_y + 4:
                px[x, y] = (34, 44, 72, 255)
            else:
                px[x, y] = (18, 24, 42, 255)

    # Pequenas luzes ambar de baliza na borda direita
    for bx in (248, 294, 344):
        by = h - ridge_heights[bx] - 1
        draw.rectangle([bx - 1, by - 2, bx + 1, by], fill=(48, 60, 88, 255))
        px[bx, by - 3] = (255, 178, 72, 255)

    out_path = os.path.join(ROOT, "assets", "ui", "main_menu_backdrop.png")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path, "PNG")
    return out_path


def generate_projectiles_atlas() -> str:
    # 64x16 = 4 frames de 16x16: [0] allied, [1] hostile, [2] frost, [3] echo
    img = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Frame 0 (0..15): Allied plasma bolt
    ox = 0
    px_circle(draw, ox + 8, 8, 6, (20, 96, 178, 120))
    px_circle(draw, ox + 8, 8, 4, (56, 206, 255, 255))
    px_circle(draw, ox + 8, 8, 2, (232, 252, 255, 255))
    draw.point((ox + 7, 7), fill=(255, 255, 255, 255))
    draw.rectangle([ox + 2, 7, ox + 4, 8], fill=(120, 232, 255, 200))

    # Frame 1 (16..31): Hostile crimson orb
    ox = 16
    px_circle(draw, ox + 8, 8, 6, (124, 16, 36, 150))
    px_circle(draw, ox + 8, 8, 4, (242, 68, 56, 255))
    px_circle(draw, ox + 8, 8, 2, (255, 224, 148, 255))
    draw.point((ox + 8, 8), fill=(255, 255, 240, 255))
    for dx, dy in ((0, -5), (0, 5), (-5, 0), (5, 0)):
        draw.point((ox + 8 + dx, 8 + dy), fill=(255, 118, 72, 230))

    # Frame 2 (32..47): Frost diamond shard
    ox = 32
    diamond_outer = [(ox + 8, 1), (ox + 14, 8), (ox + 8, 15), (ox + 2, 8)]
    diamond_mid = [(ox + 8, 3), (ox + 12, 8), (ox + 8, 13), (ox + 4, 8)]
    diamond_core = [(ox + 8, 5), (ox + 10, 8), (ox + 8, 11), (ox + 6, 8)]
    draw.polygon(diamond_outer, fill=(44, 146, 212, 220))
    draw.polygon(diamond_mid, fill=(138, 234, 255, 255))
    draw.polygon(diamond_core, fill=(244, 254, 255, 255))

    # Frame 3 (48..63): Echo violet phase ring/crescent
    ox = 48
    px_circle(draw, ox + 8, 8, 6, (108, 32, 168, 140))
    px_circle(draw, ox + 8, 8, 4, (206, 86, 255, 255))
    px_circle(draw, ox + 9, 8, 2, (250, 222, 255, 255))
    draw.rectangle([ox + 11, 5, ox + 13, 10], fill=(255, 255, 255, 255))
    draw.line([(ox + 3, 5), (ox + 5, 5)], fill=(214, 128, 255, 210))
    draw.line([(ox + 3, 10), (ox + 5, 10)], fill=(214, 128, 255, 210))

    out_path = os.path.join(ROOT, "assets", "effects", "projectiles_16x16.png")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path, "PNG")
    return out_path


def generate_canyon_markers() -> str:
    # 144x48 = 3 frames de 48x48: [0] gate pylon, [1] fork arrow sign, [2] exit pad
    img = Image.new("RGBA", (144, 48), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Frame 0 (0..47): Gate emitter pylon
    ox = 0
    draw.rectangle([ox + 8, 34, ox + 40, 44], fill=(26, 34, 52, 255), outline=(72, 92, 128, 255))
    draw.rectangle([ox + 12, 14, ox + 36, 36], fill=(46, 58, 88, 255), outline=(108, 134, 178, 255))
    # Listras de perigo
    for hx in range(ox + 12, ox + 34, 6):
        draw.rectangle([hx, 37, hx + 2, 42], fill=(245, 168, 48, 255))
    # Emissor central
    draw.rectangle([ox + 18, 6, ox + 30, 28], fill=(24, 30, 44, 255), outline=(140, 168, 214, 255))
    draw.rectangle([ox + 20, 10, ox + 28, 24], fill=(255, 92, 58, 255))
    draw.rectangle([ox + 22, 12, ox + 26, 22], fill=(255, 216, 146, 255))
    draw.line([(ox + 24, 2), (ox + 24, 6)], fill=(176, 204, 240, 255))

    # Frame 1 (48..95): Fork directional beacon pointing RIGHT (+X)
    ox = 48
    # Caixa de sinalizacao octogonal / industrial
    draw.rectangle([ox + 4, 8, ox + 43, 39], fill=(20, 28, 46, 255), outline=(74, 98, 142, 255))
    draw.rectangle([ox + 7, 11, ox + 40, 36], fill=(12, 18, 34, 255), outline=(44, 62, 96, 255))
    # Moldura ambar nos cantos
    for cx, cy in ((ox + 5, 9), (ox + 39, 9), (ox + 5, 35), (ox + 39, 35)):
        draw.rectangle([cx, cy, cx + 2, cy + 2], fill=(255, 186, 62, 255))
    # Seta holografica ciano apontando para direita
    draw.rectangle([ox + 11, 20, ox + 27, 27], fill=(56, 208, 255, 255))
    draw.polygon([(ox + 25, 13), (ox + 37, 23), (ox + 25, 34)], fill=(126, 244, 255, 255))
    draw.polygon([(ox + 26, 17), (ox + 33, 23), (ox + 26, 30)], fill=(238, 254, 255, 255))

    # Frame 2 (96..143): Exit extraction pad
    ox = 96
    px_circle(draw, ox + 24, 24, 21, (22, 32, 48, 255))
    px_circle(draw, ox + 24, 24, 19, (46, 62, 92, 255))
    px_circle(draw, ox + 24, 24, 15, (18, 26, 40, 255))
    # Anel verde esmeralda de extracao
    for y in range(48):
        for x in range(ox, ox + 48):
            dist = math.hypot(x - (ox + 24), y - 24)
            if 11.2 <= dist <= 13.8:
                draw.point((x, y), fill=(68, 242, 154, 255))
            elif 4.5 <= dist <= 6.2:
                draw.point((x, y), fill=(168, 255, 208, 255))
    # Mira em cruz
    draw.rectangle([ox + 22, 7, ox + 25, 14], fill=(122, 252, 182, 255))
    draw.rectangle([ox + 22, 34, ox + 25, 41], fill=(122, 252, 182, 255))
    draw.rectangle([ox + 7, 22, ox + 14, 25], fill=(122, 252, 182, 255))
    draw.rectangle([ox + 34, 22, ox + 41, 25], fill=(122, 252, 182, 255))
    draw.rectangle([ox + 22, 22, ox + 25, 25], fill=(242, 255, 248, 255))

    out_path = os.path.join(ROOT, "assets", "environment", "expedition", "canyon_markers_48x48.png")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    img.save(out_path, "PNG")
    return out_path


def main() -> None:
    paths = [
        generate_main_menu_backdrop(),
        generate_projectiles_atlas(),
        generate_canyon_markers(),
    ]
    for path in paths:
        print("OK:", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
