#!/usr/bin/env python3
"""Refaz sprites quadradões da Estação (robôs 32x32, móveis) e veículos 32x32 com paleta <= 16 cores e estilo orgânico Aseprite."""

import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATION_DIR = os.path.join(ROOT, "assets", "station")
OPT_DIR = os.path.join(ROOT, "assets", "optimized")

# Paleta mestre fixa de 16 cores da Estação (hue-shifted estilo Aseprite)
PAL = {
    ".": (0, 0, 0, 0),
    "0": (14, 13, 28, 255),     # 01 contorno índigo escuro
    "1": (28, 33, 58, 255),     # 02 casco sombra profunda
    "2": (48, 58, 92, 255),     # 03 casco médio
    "3": (82, 102, 144, 255),   # 04 casco claro
    "4": (142, 168, 206, 255),  # 05 brilho metálico
    "5": (232, 244, 255, 255),  # 06 especular branco-gelo
    "6": (24, 92, 108, 255),    # 07 ciano sombra
    "7": (66, 198, 202, 255),   # 08 ciano luminoso
    "8": (152, 248, 236, 255),  # 09 menta brilho
    "9": (92, 34, 46, 255),     # 10 bordô/vinho sombra
    "A": (162, 56, 66, 255),    # 11 bordô/estofado médio
    "B": (222, 104, 86, 255),   # 12 coral/cobre claro
    "C": (112, 62, 36, 255),    # 13 madeira/couro sombra
    "D": (182, 114, 56, 255),   # 14 bronze/madeira médio
    "E": (244, 196, 98, 255),   # 15 ouro/âmbar brilhante
    "F": (255, 242, 194, 255),  # 16 brilho creme
}


def outline_img(img: Image.Image, color=PAL["0"]) -> Image.Image:
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 0:
                continue
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] == 255:
                    dst[x, y] = color
                    break
    return out


def rounded_box(img: Image.Image, x0: int, y0: int, x1: int, y1: int, r: float, fill_fn) -> None:
    w, h = img.size
    px = img.load()
    cx0, cy0 = x0 + r, y0 + r
    cx1, cy1 = x1 - r, y1 - r
    for y in range(max(0, y0), min(h, y1 + 1)):
        for x in range(max(0, x0), min(w, x1 + 1)):
            dx = 0.0
            dy = 0.0
            if x < cx0:
                dx = (cx0 - x) / max(0.01, r)
            elif x > cx1:
                dx = (x - cx1) / max(0.01, r)
            if y < cy0:
                dy = (cy0 - y) / max(0.01, r)
            elif y > cy1:
                dy = (y - cy1) / max(0.01, r)
            if (dx * dx + dy * dy) <= 1.02:
                c = fill_fn(x, y)
                if c is not None:
                    px[x, y] = PAL[c]


def ellipse(img: Image.Image, cx: float, cy: float, rx: float, ry: float, fill_fn) -> None:
    w, h = img.size
    px = img.load()
    for y in range(max(0, int(cy - ry - 1)), min(h, int(cy + ry + 2))):
        for x in range(max(0, int(cx - rx - 1)), min(w, int(cx + rx + 2))):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d <= 1.0:
                c = fill_fn(x, y, d)
                if c is not None:
                    px[x, y] = PAL[c]


def verify(img: Image.Image, name: str, max_colors: int = 16) -> None:
    allowed = set(PAL.values())
    used = set(img.get_flattened_data()) if hasattr(img, "get_flattened_data") else set(img.getdata())
    extra = used - allowed
    if extra:
        raise ValueError(f"{name} tem cores fora da paleta de 16 cores: {extra}")
    cnt = len([c for c in used if c[3] > 0])
    if cnt > max_colors:
        raise ValueError(f"{name} excedeu {max_colors} cores: {cnt}")
    print(f"OK {name}: {img.size[0]}x{img.size[1]}, {cnt} cores (<= {max_colors})")


# === 1. ROBÔS DA ESTAÇÃO (4 FRAMES DE 32x32 EM 64x64) ===

def draw_andrezam_frame(frame: int) -> Image.Image:
    """Andrezam: ferreiro robusto com capacete abobadado, ombreiras curvas, avental de cobre e martelo de plasma."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    bob = 1 if frame in (1, 3) else 0
    hammer_lift = -2 if frame in (1, 2) else 0
    blink = frame == 2

    for fx in (10, 18):
        rounded_box(img, fx - 2, 26, fx + 2, 29, 1.5, lambda x, y: "3" if y == 26 else ("2" if y < 29 else "1"))
        px[fx, 27] = PAL["E"]

    rounded_box(img, 8, 15 + bob, 22, 26 + bob, 3.8, lambda x, y: "4" if y <= 16 + bob else ("3" if x < 17 else ("2" if y < 24 + bob else "1")))
    rounded_box(img, 11, 17 + bob, 19, 25 + bob, 2.2, lambda x, y: "E" if y == 18 + bob else ("D" if x < 17 else "C"))
    ellipse(img, 7.5, 19.0 + bob, 3.2, 4.0, lambda x, y, d: "5" if (y < 17 + bob and d < 0.7) else ("4" if y < 19 + bob else ("3" if y < 21 + bob else "2")))

    ellipse(img, 15.0, 10.5 + bob, 6.2, 5.2, lambda x, y, d: "5" if (y < 7 + bob and x < 16) else ("4" if y < 10 + bob else ("3" if y < 13 + bob else "2")))
    for ox in (10, 20):
        px[ox, 5 + bob] = PAL["E"]
        px[ox, 6 + bob] = PAL["D"]
    rounded_box(img, 11, 9 + bob, 19, 12 + bob, 1.4, lambda x, y: "1")
    for x in range(12, 19):
        if blink:
            px[x, 11 + bob] = PAL["E"]
        else:
            px[x, 10 + bob] = PAL["8" if x in (13, 14, 17) else "7"]
            px[x, 11 + bob] = PAL["7" if x in (13, 14, 17) else "6"]

    for y in range(15 + bob + hammer_lift, 24 + bob + hammer_lift):
        px[24, y] = PAL["D" if y % 2 == 0 else "C"]
        px[25, y] = PAL["C"]
    rounded_box(
        img, 21, 10 + bob + hammer_lift, 28, 15 + bob + hammer_lift, 1.8,
        lambda x, y: ("F" if frame in (1, 3) else "8") if (23 <= x <= 26 and 12 + bob + hammer_lift <= y <= 13 + bob + hammer_lift) else ("4" if y <= 11 + bob + hammer_lift else "3")
    )
    return outline_img(img)


def draw_m8_frame(frame: int) -> Image.Image:
    """M8: armeiro tático esguio com capacete oval, antena pulsante, ombreira âmbar e tablet holográfico."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    bob = 1 if frame in (1, 3) else 0
    blink = frame == 3

    for fx in (11, 18):
        rounded_box(img, fx - 2, 25, fx + 2, 29, 1.5, lambda x, y: "3" if y == 25 else ("2" if y < 28 else "1"))
        px[fx, 27] = PAL["7"]

    sway = 1 if frame in (1, 2) else 0
    for y in range(4 + bob, 9 + bob):
        px[11 + (sway if y < 6 + bob else 0), y] = PAL["4" if y < 6 + bob else "3"]
    bulb_col = "F" if frame in (1, 3) else "8"
    px[11 + sway, 3 + bob] = PAL[bulb_col]
    px[12 + sway, 3 + bob] = PAL["E" if frame in (1, 3) else "7"]

    rounded_box(img, 9, 16 + bob, 21, 25 + bob, 3.6, lambda x, y: "4" if y <= 17 + bob else ("3" if y < 22 + bob else "2"))
    rounded_box(img, 11, 18 + bob, 19, 22 + bob, 1.4, lambda x, y: "1")
    px[13, 20 + bob] = PAL["E"]
    px[14, 20 + bob] = PAL["E"]
    px[16, 20 + bob] = PAL["8"]
    px[17, 20 + bob] = PAL["7"]

    ellipse(img, 7.5, 19.5 + bob, 3.0, 3.2, lambda x, y, d: "F" if y < 18 + bob else ("E" if y < 20 + bob else ("D" if y < 22 + bob else "C")))

    ellipse(img, 15.0, 11.5 + bob, 5.6, 4.8, lambda x, y, d: "5" if (y < 9 + bob and x < 16) else ("4" if y < 11 + bob else ("3" if y < 14 + bob else "2")))
    rounded_box(img, 11, 10 + bob, 19, 13 + bob, 1.4, lambda x, y: "1")
    if blink:
        for x in range(12, 19):
            px[x, 12 + bob] = PAL["6"]
    else:
        for ox in (13, 17):
            px[ox, 11 + bob] = PAL["8"]
            px[ox + 1, 11 + bob] = PAL["7"]
            px[ox, 12 + bob] = PAL["7"]

    tab_y = 16 + bob - (1 if frame in (1, 2) else 0)
    rounded_box(img, 21, tab_y, 27, tab_y + 7, 1.6, lambda x, y: "4" if y == tab_y else "3")
    rounded_box(img, 22, tab_y + 1, 26, tab_y + 6, 1.0, lambda x, y: "8" if (x == 23 and y == tab_y + 2) else "7")
    return outline_img(img)


def draw_zeka_frame(frame: int) -> Image.Image:
    """Zeka: bartender carismático com chapéu curvo inclinado, colete bordô, medalha dourada e caneca espumante."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    bob = 1 if frame in (1, 3) else 0
    mug_lift = -2 if frame in (1, 2) else 0
    happy = frame == 2

    for fx in (11, 18):
        rounded_box(img, fx - 2, 25, fx + 2, 29, 1.5, lambda x, y: "3" if y == 25 else "2")
        px[fx, 27] = PAL["E"]

    rounded_box(img, 8, 16 + bob, 21, 25 + bob, 3.8, lambda x, y: "B" if y <= 17 + bob else ("A" if y < 23 + bob else "9"))
    rounded_box(img, 13, 18 + bob, 16, 24 + bob, 1.2, lambda x, y: "F" if y == 19 + bob else ("E" if y < 22 + bob else "D"))
    ellipse(img, 6.8, 20.5 + bob, 2.6, 3.5, lambda x, y, d: "4" if y < 19 + bob else ("3" if y < 22 + bob else "2"))

    ellipse(img, 14.5, 12.2 + bob, 5.4, 4.6, lambda x, y, d: "4" if y < 11 + bob else ("3" if y < 14 + bob else "2"))
    rounded_box(img, 10, 10 + bob, 19, 14 + bob, 1.6, lambda x, y: "1")
    eye_hi = "F" if happy else "8"
    eye_lo = "E" if happy else "7"
    for ox in (12, 16):
        px[ox, 11 + bob] = PAL[eye_hi]
        px[ox + 1, 11 + bob] = PAL[eye_lo]
        px[ox, 12 + bob] = PAL[eye_lo]
        px[ox + 1, 12 + bob] = PAL[eye_lo]

    ellipse(img, 14.5, 7.8 + bob, 7.6, 2.0, lambda x, y, d: "3" if y < 8 + bob else "1")
    rounded_box(img, 10, 3 + bob, 19, 7 + bob, 2.2, lambda x, y: "2" if y < 6 + bob else "E")
    for x in range(10, 20):
        px[x, 6 + bob] = PAL["F" if x < 14 else "E"]

    my = 14 + bob + mug_lift
    rounded_box(img, 22, my + 2, 28, my + 9, 1.8, lambda x, y: "E" if x <= 24 else ("D" if x <= 26 else "C"))
    ellipse(img, 25.0, my + 1.8, 3.4, 2.0, lambda x, y, d: "5" if y <= my + 1 else "F")
    return outline_img(img)


def build_robot_sheet(draw_fn) -> Image.Image:
    sheet = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    for i in range(4):
        frame_img = draw_fn(i)
        sheet.alpha_composite(frame_img, ((i % 2) * 32, (i // 2) * 32))
    return sheet


# === 2. MÓVEIS ORGÂNICOS DA ESTAÇÃO (128x96, MESMAS REGIÕES PARTS) ===

def build_station_furniture() -> Image.Image:
    atlas = Image.new("RGBA", (128, 96), (0, 0, 0, 0))

    def paste_part(part: Image.Image, x: int, y: int) -> None:
        atlas.alpha_composite(outline_img(part), (x, y))

    # 1. bench: (0,0, 48, 24)
    bench = Image.new("RGBA", (48, 24), (0, 0, 0, 0))
    px = bench.load()
    for lx in (7, 36):
        rounded_box(bench, lx, 18, lx + 5, 22, 1.5, lambda x, y: "2" if y < 21 else "1")
    rounded_box(bench, 2, 6, 45, 19, 3.8, lambda x, y: "4" if y <= 8 else ("3" if y <= 14 else ("2" if y <= 17 else "1")))
    for lx in (9, 18, 28, 37):
        px[lx, 15] = PAL["F"]
        px[lx + 1, 15] = PAL["E"]
        px[lx, 16] = PAL["D"]
    rounded_box(bench, 6, 2, 15, 7, 1.8, lambda x, y: "5" if y == 2 else ("3" if y < 6 else "2"))
    rounded_box(bench, 19, 3, 28, 8, 1.8, lambda x, y: "8" if (21 <= x <= 25 and y == 5) else ("7" if y < 7 else "6"))
    rounded_box(bench, 32, 3, 41, 7, 1.6, lambda x, y: "E" if y == 3 else ("D" if y < 6 else "C"))
    paste_part(bench, 0, 0)

    # 2. bar: (48,0, 52, 20)
    bar = Image.new("RGBA", (52, 20), (0, 0, 0, 0))
    rounded_box(bar, 3, 6, 48, 17, 3.2, lambda x, y: "B" if y == 7 else ("A" if y < 14 else "9"))
    rounded_box(bar, 6, 16, 45, 18, 1.0, lambda x, y: "F" if y == 16 else ("E" if y == 17 else "D"))
    rounded_box(bar, 1, 3, 50, 7, 2.2, lambda x, y: "E" if y == 3 else ("D" if y <= 5 else "C"))
    rounded_box(bar, 9, 1, 13, 5, 1.2, lambda x, y: "5" if y == 1 else ("E" if x < 12 else "D"))
    rounded_box(bar, 37, 1, 41, 5, 1.5, lambda x, y: "8" if y <= 2 else ("7" if x < 40 else "6"))
    paste_part(bar, 48, 0)

    # 3. rack: (0,24, 48, 22)
    rack = Image.new("RGBA", (48, 22), (0, 0, 0, 0))
    px = rack.load()
    rounded_box(rack, 2, 1, 45, 20, 3.8, lambda x, y: "4" if y <= 2 else ("2" if y < 18 else "1"))
    rounded_box(rack, 5, 4, 42, 17, 2.2, lambda x, y: "1")
    rounded_box(rack, 7, 6, 23, 8, 0.8, lambda x, y: "4" if y == 6 else "3")
    rounded_box(rack, 8, 8, 13, 10, 0.6, lambda x, y: "D")
    rounded_box(rack, 27, 6, 40, 9, 1.0, lambda x, y: "8" if x > 32 else ("7" if y == 7 else "3"))
    rounded_box(rack, 9, 12, 24, 15, 1.0, lambda x, y: "E" if y == 12 else ("D" if y == 13 else "C"))
    rounded_box(rack, 28, 12, 39, 15, 1.0, lambda x, y: "4" if y == 12 else "3")
    for ly in (7, 13):
        px[3, ly] = PAL["E"]
        px[44, ly] = PAL["7"]
    paste_part(rack, 0, 24)

    # 4. shelf: (48,24, 52, 17)
    shelf = Image.new("RGBA", (52, 17), (0, 0, 0, 0))
    px = shelf.load()
    rounded_box(shelf, 1, 1, 50, 15, 2.6, lambda x, y: "E" if y == 1 else ("D" if y == 2 else ("C" if y >= 13 else "9")))
    bottles = [
        (6, "8", "7", 3), (14, "F", "E", 4), (22, "B", "A", 3),
        (30, "7", "6", 4), (38, "8", "7", 3), (45, "E", "D", 4),
    ]
    for bx, hi, mid, top_y in bottles:
        px[bx, top_y] = PAL["5"]
        px[bx, top_y + 1] = PAL[hi]
        rounded_box(shelf, bx - 2, top_y + 2, bx + 2, 12, 1.8, lambda x, y, h=hi, m=mid, cx=bx: h if x < cx else m)
    paste_part(shelf, 48, 24)

    # 5. terminal: (100,0, 28, 31)
    term = Image.new("RGBA", (28, 31), (0, 0, 0, 0))
    rounded_box(term, 2, 2, 25, 29, 4.2, lambda x, y: "4" if y <= 4 else ("3" if y <= 18 else ("2" if y <= 26 else "1")))
    rounded_box(term, 5, 6, 22, 16, 2.4, lambda x, y: "8" if (y == 8 and 8 <= x <= 17) else ("7" if (y == 11 and 8 <= x <= 14) else "6"))
    rounded_box(term, 6, 19, 21, 25, 2.0, lambda x, y: "1")
    rounded_box(term, 8, 21, 12, 23, 0.8, lambda x, y: "E")
    rounded_box(term, 15, 21, 19, 23, 0.8, lambda x, y: "8")
    paste_part(term, 100, 0)

    # 6. cabinet: (100,34, 24, 28)
    cab = Image.new("RGBA", (24, 28), (0, 0, 0, 0))
    px = cab.load()
    rounded_box(cab, 2, 2, 21, 26, 3.6, lambda x, y: "4" if y <= 4 else ("3" if y < 22 else "2"))
    rounded_box(cab, 4, 5, 10, 23, 1.6, lambda x, y: "4" if y <= 7 else ("3" if x < 8 else "2"))
    rounded_box(cab, 13, 5, 19, 23, 1.6, lambda x, y: "4" if y <= 7 else ("3" if x < 17 else "2"))
    for my in (12, 13, 14):
        px[9, my] = PAL["E"]
        px[14, my] = PAL["E"]
    paste_part(cab, 100, 34)

    # 7. seat: (48,44, 44, 20)
    seat = Image.new("RGBA", (44, 20), (0, 0, 0, 0))
    for sx in (6, 34):
        rounded_box(seat, sx, 16, sx + 3, 18, 1.0, lambda x, y: "2")
    rounded_box(seat, 2, 3, 41, 16, 4.0, lambda x, y: "4" if y >= 13 else ("3" if y >= 11 else "2"))
    rounded_box(seat, 6, 4, 20, 12, 3.2, lambda x, y: "B" if y <= 6 else ("A" if y <= 10 else "9"))
    rounded_box(seat, 23, 4, 37, 12, 3.2, lambda x, y: "B" if y <= 6 else ("A" if y <= 10 else "9"))
    paste_part(seat, 48, 44)

    # 8. lamp: (0,48, 24, 24)
    lamp = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rounded_box(lamp, 5, 15, 7, 21, 0.8, lambda x, y: "3" if x == 5 else "2")
    rounded_box(lamp, 16, 15, 18, 21, 0.8, lambda x, y: "3" if x == 16 else "2")
    rounded_box(lamp, 2, 12, 21, 15, 1.8, lambda x, y: "E" if y == 12 else ("D" if y == 13 else "C"))
    rounded_box(lamp, 5, 6, 9, 12, 1.5, lambda x, y: "F" if y == 6 else ("E" if x < 8 else "D"))
    rounded_box(lamp, 14, 9, 17, 12, 1.0, lambda x, y: "C")
    ellipse(lamp, 15.5, 6.5, 4.2, 3.0, lambda x, y, d: "5" if (y < 6 and d < 0.4) else ("8" if y < 7 else "7"))
    paste_part(lamp, 0, 48)

    # 9. window: (24,70, 42, 25)
    win = Image.new("RGBA", (42, 25), (0, 0, 0, 0))
    px = win.load()
    rounded_box(win, 1, 1, 40, 23, 6.0, lambda x, y: "4" if y <= 3 else ("3" if y <= 16 else "2"))
    rounded_box(win, 4, 4, 37, 20, 4.2, lambda x, y: "0")
    for y in range(4, 21):
        px[20, y] = PAL["2"]
        px[21, y] = PAL["1"]
    for (sx, sy, c) in [(9, 8, "5"), (14, 14, "8"), (33, 7, "F"), (26, 16, "7")]:
        px[sx, sy] = PAL[c]
    ellipse(win, 29.0, 12.0, 4.8, 4.8, lambda x, y, d: "E" if (x < 28 and y < 11) else ("B" if x < 30 else ("A" if y < 14 else "9")))
    paste_part(win, 24, 70)

    return atlas


# === 3. VEÍCULOS 32x32 ORGÂNICOS (rocket.png & rover.png = 64x32) ===

def draw_rocket_frame(frame: int) -> Image.Image:
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Paleta enxuta de 8 cores exatas: 0, 2, 3, 4, 5, 7, A, E
    for side in (-1, 1):
        for y in range(16, 25):
            t = (y - 16.0) / 8.0
            x_in = 15.5 + side * 4.5
            x_out = 15.5 + side * (5.5 + t * 5.2)
            lo, hi = int(min(x_in, x_out)), int(max(x_in, x_out))
            for x in range(lo, hi + 1):
                px[x, y] = PAL["A" if (y > 19 or side < 0) else "3"]
    for y in range(3, 25):
        t = (y - 3.0) / 21.0
        hw = 1.2 + 5.4 * math.sin(min(1.0, t * 1.15) * math.pi * 0.5) * (1.0 - 0.16 * max(0.0, t - 0.65))
        for x in range(9, 23):
            dx = x - 15.5
            if abs(dx) <= hw:
                if y <= 6:
                    col = "A"
                elif dx < -hw * 0.25:
                    col = "5" if t < 0.7 else "4"
                elif dx < hw * 0.35:
                    col = "4" if t < 0.78 else "3"
                else:
                    col = "3" if t < 0.78 else "2"
                px[x, y] = PAL[col]
    ellipse(img, 15.5, 13.0, 3.2, 3.2, lambda x, y, d: "2" if d > 0.62 else ("5" if (x < 15 and y < 12) else "7"))
    rounded_box(img, 13, 24, 18, 25, 0.8, lambda x, y: "2")
    flame_h = 4 if frame == 0 else 6
    for y in range(26, 26 + flame_h):
        t = (y - 26.0) / max(1.0, flame_h - 1)
        hw = max(0.8, (2.8 - t * 2.0))
        for x in range(12, 20):
            if abs(x - 15.5) <= hw:
                px[x, y] = PAL["5" if t < 0.28 else ("E" if t < 0.7 else "A")]
    return outline_img(img)


def draw_rover_frame(frame: int) -> Image.Image:
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Paleta enxuta de 8 cores exatas: 0, 1, 2, 3, 4, 5, 7, E
    for y in range(6, 13):
        px[8, y] = PAL["3"]
    px[8, 5] = PAL["7" if frame == 0 else "E"]
    px[9, 5] = PAL["7" if frame == 0 else "E"]
    rounded_box(img, 4, 12, 13, 21, 2.8, lambda x, y: "4" if y <= 14 else ("3" if y < 19 else "2"))
    rounded_box(img, 11, 10, 27, 21, 4.2, lambda x, y: "5" if y <= 11 else ("4" if y <= 14 else ("3" if y <= 18 else "2")))
    rounded_box(img, 18, 12, 26, 17, 2.4, lambda x, y: "5" if (x == 20 and y == 13) else "7")
    px[27, 18] = PAL["E"]
    px[27, 19] = PAL["E"]
    for wx in (8, 16, 24):
        ellipse(img, float(wx), 22.5, 3.6, 3.6, lambda x, y, d: "1" if d > 0.36 else ("4" if (frame == 0 and x <= wx) or (frame == 1 and y <= 22) else "3"))
    return outline_img(img)


def main() -> None:
    os.makedirs(STATION_DIR, exist_ok=True)
    os.makedirs(OPT_DIR, exist_ok=True)

    andrezam = build_robot_sheet(draw_andrezam_frame)
    m8 = build_robot_sheet(draw_m8_frame)
    zeka = build_robot_sheet(draw_zeka_frame)
    furniture = build_station_furniture()

    rocket = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    rocket.alpha_composite(draw_rocket_frame(0), (0, 0))
    rocket.alpha_composite(draw_rocket_frame(1), (32, 0))

    rover = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    rover.alpha_composite(draw_rover_frame(0), (0, 0))
    rover.alpha_composite(draw_rover_frame(1), (32, 0))

    outputs = [
        (os.path.join(STATION_DIR, "andrezam_sheet.png"), andrezam, "andrezam_sheet.png", 16),
        (os.path.join(STATION_DIR, "m8_sheet.png"), m8, "m8_sheet.png", 16),
        (os.path.join(STATION_DIR, "zeka_sheet.png"), zeka, "zeka_sheet.png", 16),
        (os.path.join(STATION_DIR, "station_furniture.png"), furniture, "station_furniture.png", 16),
        (os.path.join(OPT_DIR, "rocket.png"), rocket, "rocket.png", 8),
        (os.path.join(OPT_DIR, "rover.png"), rover, "rover.png", 8),
    ]
    for path, im, name, max_c in outputs:
        verify(im, name, max_c)
        im.save(path, "PNG")

    prev = Image.new("RGBA", (272, 144), (16, 20, 36, 255))
    prev.alpha_composite(furniture, (4, 4))
    prev.alpha_composite(andrezam.crop((0, 0, 32, 32)), (140, 4))
    prev.alpha_composite(m8.crop((0, 0, 32, 32)), (180, 4))
    prev.alpha_composite(zeka.crop((0, 0, 32, 32)), (220, 4))
    prev.alpha_composite(rocket, (140, 46))
    prev.alpha_composite(rover, (140, 86))
    p_path = os.path.join(ROOT, "tmp", "rework_station_4x.png")
    os.makedirs(os.path.dirname(p_path), exist_ok=True)
    prev.resize((prev.width * 4, prev.height * 4), Image.NEAREST).save(p_path, "PNG")
    print("Preview 4x salvo em:", os.path.relpath(p_path, ROOT))


if __name__ == "__main__":
    main()
