#!/usr/bin/env python3
"""Rework completo (<= 16 cores por paleta, estilo Aseprite orgânico):
1. 5 armas 32x32 em assets/weapons/
2. debris_props_48x48.png, mesa_buildings_96x96.png e colony_module_32x32.png em assets/environment/expedition/
3. station_tiles_32x32.png (128x64, grade 4x2 de tiles 32x32) em assets/station/
"""

import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WEAPONS_DIR = os.path.join(ROOT, "assets", "weapons")
EXP_DIR = os.path.join(ROOT, "assets", "environment", "expedition")
STATION_DIR = os.path.join(ROOT, "assets", "station")

# Paleta 1 (16 cores): Armas e Equipamento Espacial
WEAPON_PAL = {
    ".": (0, 0, 0, 0),
    "0": (14, 13, 28, 255),     # contorno índigo
    "1": (26, 30, 52, 255),     # aço sombra
    "2": (48, 60, 92, 255),     # aço escuro
    "3": (86, 108, 148, 255),   # aço médio
    "4": (148, 178, 212, 255),  # aço claro
    "5": (232, 244, 255, 255),  # brilho especular
    "6": (22, 86, 98, 255),     # ciano sombra
    "7": (58, 188, 194, 255),   # ciano médio
    "8": (144, 248, 232, 255),  # menta brilhante
    "9": (76, 38, 28, 255),     # madeira sombra
    "A": (128, 66, 40, 255),    # madeira/ferrugem média
    "B": (182, 104, 58, 255),   # madeira/cobre claro
    "C": (132, 74, 34, 255),    # bronze escuro
    "D": (208, 146, 62, 255),   # ouro médio
    "E": (250, 214, 114, 255),  # ouro vivo
    "F": (255, 245, 208, 255),  # creme brilho
}

# Paleta 2 (16 cores): Marte Experimental (terracota, areia, aço oxidado e bio-ciano)
MARS_PAL = {
    ".": (0, 0, 0, 0),
    "0": (22, 14, 26, 255),     # contorno ameixa-escuro
    "1": (44, 24, 36, 255),     # sombra rocha profunda
    "2": (78, 38, 42, 255),     # rocha/tijolo escuro
    "3": (126, 60, 48, 255),    # terracota média
    "4": (176, 94, 62, 255),    # ferrugem quente
    "5": (218, 138, 86, 255),   # areia ocre
    "6": (244, 192, 136, 255),  # destaque areia
    "7": (34, 44, 70, 255),     # casco espacial sombra
    "8": (62, 78, 114, 255),    # casco médio
    "9": (106, 128, 166, 255),  # casco claro
    "A": (166, 188, 218, 255),  # brilho metálico
    "B": (24, 98, 110, 255),    # vidro/energia sombra
    "C": (66, 198, 202, 255),   # ciano energia
    "D": (164, 248, 238, 255),  # menta brilhante
    "E": (244, 194, 96, 255),   # âmbar luz
    "F": (18, 12, 22, 110),     # sombra projetada no solo
}

# Paleta 3 (16 cores): Estação Espacial Space Rig
STATION_PAL = {
    ".": (0, 0, 0, 0),
    "0": (14, 13, 28, 255),
    "1": (24, 29, 52, 255),
    "2": (36, 44, 74, 255),
    "3": (56, 70, 108, 255),
    "4": (92, 114, 158, 255),
    "5": (152, 178, 214, 255),
    "6": (24, 88, 104, 255),
    "7": (66, 198, 202, 255),
    "8": (156, 248, 236, 255),
    "9": (68, 30, 38, 255),
    "A": (108, 44, 52, 255),
    "B": (158, 66, 68, 255),
    "C": (104, 58, 34, 255),
    "D": (176, 110, 56, 255),
    "E": (244, 196, 98, 255),
    "F": (255, 242, 196, 255),
}


def outline_img(img: Image.Image, color) -> Image.Image:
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


class PixCanvas:
    def __init__(self, w: int, h: int, pal: dict) -> None:
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.w = w
        self.h = h
        self.px = self.img.load()
        self.pal = pal

    def dot(self, x: int, y: int, c: str) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = self.pal[c]

    def rbox(self, x0: int, y0: int, x1: int, y1: int, r: float, fill_fn) -> None:
        cx0, cy0 = x0 + r, y0 + r
        cx1, cy1 = x1 - r, y1 - r
        for y in range(max(0, y0), min(self.h, y1 + 1)):
            for x in range(max(0, x0), min(self.w, x1 + 1)):
                dx = max(0.0, (cx0 - x) if x < cx0 else ((x - cx1) if x > cx1 else 0.0)) / max(0.01, r)
                dy = max(0.0, (cy0 - y) if y < cy0 else ((y - cy1) if y > cy1 else 0.0)) / max(0.01, r)
                if (dx * dx + dy * dy) <= 1.02:
                    c = fill_fn(x, y)
                    if c is not None:
                        self.px[x, y] = self.pal[c]

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, fill_fn) -> None:
        for y in range(max(0, int(cy - ry - 1)), min(self.h, int(cy + ry + 2))):
            for x in range(max(0, int(cx - rx - 1)), min(self.w, int(cx + rx + 2))):
                d = ((x - cx) / max(0.01, rx)) ** 2 + ((y - cy) / max(0.01, ry)) ** 2
                if d <= 1.0:
                    c = fill_fn(x, y, d)
                    if c is not None:
                        self.px[x, y] = self.pal[c]

    def line(self, x0: float, y0: float, x1: float, y1: float, radius: float, fill_fn) -> None:
        steps = int(max(abs(x1 - x0), abs(y1 - y0)) * 2.0) + 1
        for s in range(steps + 1):
            t = s / max(1, steps)
            cx = x0 + (x1 - x0) * t
            cy = y0 + (y1 - y0) * t
            for y in range(max(0, int(cy - radius - 1)), min(self.h, int(cy + radius + 2))):
                for x in range(max(0, int(cx - radius - 1)), min(self.w, int(cx + radius + 2))):
                    if math.hypot(x - cx, y - cy) <= radius:
                        c = fill_fn(x, y, t)
                        if c is not None:
                            self.px[x, y] = self.pal[c]

    def outlined(self) -> Image.Image:
        return outline_img(self.img, self.pal["0"])


def verify(img: Image.Image, pal: dict, name: str) -> None:
    allowed = set(pal.values())
    used = set(img.get_flattened_data()) if hasattr(img, "get_flattened_data") else set(img.getdata())
    extra = used - allowed
    if extra:
        raise ValueError(f"{name} fora da paleta de 16 cores: {extra}")
    cnt = len([c for c in used if c[3] > 0])
    if cnt > 16:
        raise ValueError(f"{name} excedeu 16 cores: {cnt}")
    print(f"OK {name}: {img.size[0]}x{img.size[1]}, {cnt} cores (<= 16)")


# === 1. CINCO ARMAS ORGÂNICAS 32x32 ===

def make_melee() -> Image.Image:
    cv = PixCanvas(32, 32, WEAPON_PAL)
    cv.line(6, 25, 19, 12, 2.3, lambda x, y, t: "B" if (x + y) % 3 == 0 and t < 0.7 else ("A" if y < 22 else "9"))
    cv.ellipse(5.5, 25.5, 2.8, 2.8, lambda x, y, d: "E" if d < 0.4 else ("D" if d < 0.8 else "C"))
    cv.ellipse(20.5, 10.5, 7.2, 6.2, lambda x, y, d: None if (x > 21 and y < 10 and (x - 21) + (10 - y) < 6) else ("5" if y < 7 else ("4" if y < 11 else ("3" if x < 24 else "2"))))
    cv.ellipse(19.5, 11.5, 2.5, 2.5, lambda x, y, d: "5" if d < 0.25 else ("8" if d < 0.65 else "7"))
    cv.rbox(24, 10, 28, 14, 1.4, lambda x, y: "E" if y < 12 else "D")
    return cv.outlined()


def make_shotgun() -> Image.Image:
    cv = PixCanvas(32, 32, WEAPON_PAL)
    cv.line(4, 23, 12, 15, 2.6, lambda x, y, t: "B" if y < 18 else ("A" if x < 10 else "9"))
    cv.rbox(10, 12, 18, 17, 2.2, lambda x, y: "4" if y <= 13 else ("3" if y < 16 else "2"))
    cv.rbox(17, 11, 29, 14, 1.3, lambda x, y: "5" if (y == 11 and x < 27) else ("4" if y == 12 else "3"))
    cv.rbox(17, 14, 27, 16, 1.1, lambda x, y: "2" if y == 14 else "1")
    cv.rbox(18, 15, 25, 18, 1.4, lambda x, y: "E" if y == 15 else ("D" if x % 2 == 0 else "C"))
    cv.dot(14, 14, "8"); cv.dot(15, 14, "7")
    cv.dot(29, 12, "E"); cv.dot(29, 13, "D")
    return cv.outlined()


def make_rifle() -> Image.Image:
    cv = PixCanvas(32, 32, WEAPON_PAL)
    cv.line(3, 21, 10, 15, 2.4, lambda x, y, t: "A" if y < 18 else "9")
    cv.line(11, 16, 9, 22, 1.6, lambda x, y, t: "B" if t < 0.4 else "9")
    cv.line(15, 17, 17, 24, 1.7, lambda x, y, t: "3" if x < 16 else "2")
    cv.rbox(9, 12, 21, 17, 2.2, lambda x, y: "4" if y <= 13 else ("3" if y < 16 else "2"))
    cv.rbox(11, 8, 19, 11, 1.4, lambda x, y: "E" if x in (11, 18) else ("4" if y == 8 else "2"))
    cv.dot(15, 9, "8")
    cv.rbox(20, 12, 29, 15, 1.2, lambda x, y: "5" if y == 12 else ("3" if y == 14 else "2"))
    for x in range(21, 28):
        cv.dot(x, 13, "8" if x < 26 else "5")
    return cv.outlined()


def make_smg() -> Image.Image:
    cv = PixCanvas(32, 32, WEAPON_PAL)
    cv.line(4, 15, 9, 14, 1.5, lambda x, y, t: "3")
    cv.line(10, 16, 8, 23, 1.7, lambda x, y, t: "B" if t < 0.4 else "A")
    cv.line(18, 17, 20, 25, 1.6, lambda x, y, t: "4" if t < 0.3 else "2")
    cv.rbox(8, 11, 22, 17, 2.8, lambda x, y: "5" if y == 11 else ("4" if y == 12 else ("3" if y < 15 else "2")))
    cv.rbox(12, 13, 17, 15, 1.0, lambda x, y: "F" if x == 13 else ("E" if x < 16 else "D"))
    cv.rbox(21, 12, 28, 15, 1.2, lambda x, y: "4" if y == 12 else "3")
    cv.dot(28, 13, "8")
    return cv.outlined()


def make_machinegun() -> Image.Image:
    cv = PixCanvas(32, 32, WEAPON_PAL)
    cv.line(8, 11, 14, 9, 1.5, lambda x, y, t: "4")
    cv.line(14, 9, 19, 12, 1.5, lambda x, y, t: "3")
    cv.rbox(4, 12, 18, 19, 2.8, lambda x, y: "4" if y <= 13 else ("3" if y < 17 else "2"))
    cv.ellipse(13.5, 20.5, 4.8, 4.8, lambda x, y, d: "E" if abs(x - 13.5) < 1.2 else ("B" if (y < 19 and d < 0.6) else ("A" if y < 22 else "9")))
    cv.dot(13, 20, "8")
    for cy in (12, 15, 18):
        cv.rbox(17, cy - 1, 29, cy + 1, 0.8, lambda x, y, c=cy: "5" if y < c else ("3" if y == c else "2"))
    for bx in (21, 26):
        for y in range(11, 19):
            cv.dot(bx, y, "E" if y < 14 else ("D" if y < 17 else "C"))
    return cv.outlined()


# === 2. MARTE EXPERIMENTAL (debris_props_48x48, mesa_buildings_96x96, colony_module_32x32) ===

def build_debris_props() -> Image.Image:
    sheet = Image.new("RGBA", (192, 96), (0, 0, 0, 0))

    def finish(cv: PixCanvas, gx: int, gy: int) -> None:
        outlined = cv.outlined()
        sh = PixCanvas(48, 48, MARS_PAL)
        sh.ellipse(24.0, 39.5, 17.5, 4.8, lambda x, y, d: "F")
        sh.img.alpha_composite(outlined)
        sheet.alpha_composite(sh.img, (gx * 48, gy * 48))

    # [0,0] Cápsula de escape rachada arredondada
    c = PixCanvas(48, 48, MARS_PAL)
    c.ellipse(24.0, 26.0, 14.5, 11.5, lambda x, y, d: "A" if y < 18 else ("9" if y < 24 else ("8" if y < 31 else "7")))
    c.ellipse(22.0, 24.0, 5.2, 4.5, lambda x, y, d: "D" if (x < 21 and y < 23) else ("C" if d < 0.7 else "B"))
    c.line(27, 17, 33, 28, 1.1, lambda x, y, t: "1")
    finish(c, 0, 0)

    # [1,0] Antena parabólica inclinada quebrada
    c = PixCanvas(48, 48, MARS_PAL)
    c.ellipse(24.0, 34.0, 11.0, 5.5, lambda x, y, d: "8" if y < 32 else "7")
    c.line(23, 33, 21, 20, 2.2, lambda x, y, t: "9" if t > 0.5 else "7")
    c.ellipse(21.0, 16.0, 12.5, 8.2, lambda x, y, d: "A" if d > 0.72 else ("5" if y < 15 else ("4" if d < 0.4 else "3")))
    c.line(21, 16, 28, 11, 1.3, lambda x, y, t: "E" if t > 0.75 else "8")
    finish(c, 1, 0)

    # [2,0] Gerador cilíndrico enferrujado com tubos curvos
    c = PixCanvas(48, 48, MARS_PAL)
    c.line(11, 29, 8, 37, 1.8, lambda x, y, t: "C")
    c.ellipse(24.0, 27.0, 13.5, 10.0, lambda x, y, d: "5" if y < 21 else ("4" if y < 28 else ("3" if y < 33 else "2")))
    c.ellipse(14.0, 27.0, 4.5, 8.5, lambda x, y, d: "9" if d < 0.6 else "7")
    c.ellipse(34.0, 27.0, 3.8, 7.5, lambda x, y, d: "D" if d < 0.45 else "8")
    finish(c, 2, 0)

    # [3,0] Barris tombados em monte de areia marciana
    c = PixCanvas(48, 48, MARS_PAL)
    c.ellipse(24.0, 34.5, 16.0, 6.2, lambda x, y, d: "5" if y < 32 else ("4" if y < 36 else "3"))
    c.ellipse(18.0, 27.0, 6.8, 7.2, lambda x, y, d: "9" if y < 23 else ("8" if y < 29 else "7"))
    c.ellipse(29.0, 29.0, 8.2, 5.2, lambda x, y, d: "6" if y < 26 else ("5" if y < 31 else "3"))
    finish(c, 3, 0)

    # [0,1] Cápsula criogênica oval aberta
    c = PixCanvas(48, 48, MARS_PAL)
    c.rbox(10, 20, 37, 36, 8.0, lambda x, y: "A" if y <= 23 else ("9" if y < 30 else "7"))
    c.ellipse(24.0, 24.0, 10.5, 5.5, lambda x, y, d: "D" if d < 0.35 else ("C" if d < 0.75 else "B"))
    finish(c, 0, 1)

    # [1,1] Afloramento rochoso com placa metálica encravada
    c = PixCanvas(48, 48, MARS_PAL)
    c.ellipse(21.0, 31.0, 13.0, 8.5, lambda x, y, d: "5" if y < 26 else ("4" if y < 32 else ("3" if y < 36 else "2")))
    c.ellipse(30.0, 27.0, 8.0, 9.5, lambda x, y, d: "4" if x < 28 else ("3" if y < 31 else "2"))
    c.rbox(16, 17, 27, 28, 3.0, lambda x, y: "9" if y < 21 else "8")
    c.dot(22, 21, "E")
    finish(c, 1, 1)

    # [2,1] Terminal geodésico curvo avariado
    c = PixCanvas(48, 48, MARS_PAL)
    c.rbox(14, 15, 34, 37, 7.0, lambda x, y: "9" if y < 22 else ("8" if y < 31 else "7"))
    c.rbox(17, 19, 31, 27, 3.0, lambda x, y: "D" if (x < 23 and y < 23) else ("C" if y < 25 else "B"))
    c.line(28, 12, 24, 17, 1.2, lambda x, y, t: "E")
    finish(c, 2, 1)

    # [3,1] Tanque pressurizado esférico com cúpula e mangueira
    c = PixCanvas(48, 48, MARS_PAL)
    c.line(12, 33, 8, 38, 1.6, lambda x, y, t: "C")
    c.ellipse(24.0, 26.0, 12.2, 11.8, lambda x, y, d: "6" if (y < 20 and x < 24) else ("5" if d < 0.45 else ("4" if y < 30 else "3")))
    c.ellipse(24.0, 14.0, 4.5, 2.8, lambda x, y, d: "A" if y < 14 else "8")
    finish(c, 3, 1)

    return sheet


def build_mesa_buildings() -> Image.Image:
    sheet = Image.new("RGBA", (384, 96), (0, 0, 0, 0))

    def paste_bld(b: PixCanvas, idx: int) -> None:
        outlined = b.outlined()
        sh = PixCanvas(96, 96, MARS_PAL)
        sh.ellipse(48.0, 81.0, 38.0, 8.0, lambda x, y, d: "F")
        sh.img.alpha_composite(outlined)
        sheet.alpha_composite(sh.img, (idx * 96, 0))

    # 0: Domo geodésico habitacional
    b = PixCanvas(96, 96, MARS_PAL)
    b.ellipse(48.0, 62.0, 32.0, 17.0, lambda x, y, d: "8" if y < 56 else ("7" if y < 71 else "1"))
    b.ellipse(48.0, 48.0, 28.0, 24.0, lambda x, y, d: "6" if (y < 34 and x < 48) else ("5" if y < 44 else ("4" if y < 54 else "3")))
    b.rbox(41, 56, 55, 77, 5.0, lambda x, y: "E" if (y < 63 and 45 <= x <= 51) else ("9" if y < 60 else "7"))
    b.ellipse(30.0, 56.0, 6.0, 6.0, lambda x, y, d: "7" if d > 0.6 else ("D" if x < 29 else "C"))
    b.ellipse(66.0, 56.0, 6.0, 6.0, lambda x, y, d: "7" if d > 0.6 else ("D" if x < 65 else "C"))
    b.line(64, 29, 66, 15, 1.5, lambda x, y, t: "D" if t > 0.85 else "9")
    paste_bld(b, 0)

    # 1: Posto avançado com teto em arco e chaminé curva
    b = PixCanvas(96, 96, MARS_PAL)
    b.rbox(60, 16, 70, 38, 3.0, lambda x, y: "9" if x < 65 else "7")
    b.rbox(16, 42, 80, 79, 10.0, lambda x, y: "4" if y < 54 else ("3" if y < 68 else "2"))
    b.ellipse(48.0, 42.0, 36.0, 15.0, lambda x, y, d: "6" if y < 34 else ("5" if (x // 6) % 2 == 0 else "4"))
    b.rbox(42, 54, 54, 78, 4.5, lambda x, y: "C" if y < 62 else "8")
    b.ellipse(28.0, 58.0, 5.5, 5.5, lambda x, y, d: "E" if d < 0.45 else "3")
    b.ellipse(68.0, 58.0, 5.5, 5.5, lambda x, y, d: "E" if d < 0.45 else "3")
    paste_bld(b, 1)

    # 2: Refinaria de dois silos cilíndricos + caldeira
    b = PixCanvas(96, 96, MARS_PAL)
    b.rbox(55, 22, 82, 78, 12.0, lambda x, y: "D" if y < 32 else ("C" if y < 44 else ("8" if x < 68 else "7")))
    b.rbox(14, 38, 60, 79, 11.0, lambda x, y: "9" if y < 46 else ("8" if y < 66 else "7"))
    for cx in (28, 46):
        b.rbox(cx - 5, 16, cx + 5, 42, 4.0, lambda x, y, c=cx: "E" if y < 21 else ("9" if x < c else "7"))
    b.ellipse(37.0, 62.0, 10.0, 10.0, lambda x, y, d: "E" if d < 0.35 else ("5" if d < 0.7 else "3"))
    paste_bld(b, 2)

    # 3: Abrigo escavado na rocha curva de Marte
    b = PixCanvas(96, 96, MARS_PAL)
    b.ellipse(48.0, 58.0, 38.0, 31.0, lambda x, y, d: "5" if y < 38 else ("4" if y < 52 else ("3" if y < 68 else "2")))
    b.rbox(22, 50, 74, 80, 11.0, lambda x, y: "9" if y < 58 else ("8" if y < 70 else "7"))
    b.rbox(30, 58, 52, 79, 8.0, lambda x, y: "E" if y == 66 else ("1" if y < 72 else "7"))
    b.ellipse(64.0, 65.0, 5.0, 5.0, lambda x, y, d: "D" if d < 0.45 else "C")
    paste_bld(b, 3)

    return sheet


def build_colony_module() -> Image.Image:
    cv = PixCanvas(32, 32, MARS_PAL)
    cv.rbox(1, 1, 30, 30, 7.5, lambda x, y: "A" if y <= 5 else ("9" if y <= 14 else ("8" if y <= 24 else "7")))
    cv.rbox(5, 5, 26, 26, 5.5, lambda x, y: "9" if y <= 7 else "8")
    for (rx, ry) in [(6, 6), (25, 6), (6, 25), (25, 25)]:
        cv.dot(rx, ry, "E")
        cv.dot(rx + (1 if rx < 16 else -1), ry, "4")
    return cv.outlined()


# === 3. TILES DA ESTAÇÃO 128x64 (4x2 DE TILES 32x32) ===

def build_station_tiles() -> Image.Image:
    sheet = Image.new("RGBA", (128, 64), (0, 0, 0, 0))

    # [0,0] Piso espacial chanfrado com juntas suaves e micro-rebites
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 0, 31, 31, 0.0, lambda x, y: "1")
    t.rbox(1, 1, 30, 30, 5.0, lambda x, y: "3" if y <= 3 else ("2" if (x + y) % 11 != 0 else "3"))
    for (rx, ry) in [(5, 5), (26, 5), (5, 26), (26, 26)]:
        t.dot(rx, ry, "4")
    sheet.alpha_composite(t.img, (0, 0))

    # [1,0] Piso quente do bar Último Turno (tábuas orgânicas com veios)
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 0, 31, 31, 0.0, lambda x, y: "9")
    for row in range(2):
        y0 = row * 16 + 1
        t.rbox(1, y0, 30, y0 + 13, 3.0, lambda x, y: "A" if (y % 16 > 2) else "B")
        for x in range(5, 27, 7):
            t.dot(x, y0 + 6, "9")
    sheet.alpha_composite(t.img, (32, 0))

    # [2,0] Grade metálica arredondada de passarela/airlock
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 0, 31, 31, 0.0, lambda x, y: "0")
    for gx in range(2, 30, 7):
        t.rbox(gx, 2, gx + 4, 29, 2.0, lambda x, y: "4" if y <= 5 else ("3" if y < 25 else "2"))
    sheet.alpha_composite(t.img, (64, 0))

    # [3,0] Piso da Doca com trilho chanfrado sutil
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 0, 31, 31, 0.0, lambda x, y: "1")
    t.rbox(1, 1, 30, 30, 5.0, lambda x, y: "2")
    t.rbox(10, 6, 21, 25, 4.0, lambda x, y: "3" if (y < 10 or y > 21) else "2")
    sheet.alpha_composite(t.img, (96, 0))

    # [0,1] Módulo de parede fria arredondada
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 1, 31, 29, 5.0, lambda x, y: "5" if y <= 5 else ("4" if y <= 9 else ("3" if y <= 23 else "2")))
    t.rbox(5, 11, 26, 21, 3.0, lambda x, y: "2")
    t.rbox(10, 15, 21, 18, 1.4, lambda x, y: "8" if x < 16 else "7")
    sheet.alpha_composite(t.outlined(), (0, 32))

    # [1,1] Módulo de parede quente do Bar
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(0, 1, 31, 29, 5.0, lambda x, y: "E" if y <= 4 else ("D" if y <= 9 else ("A" if y <= 23 else "9")))
    t.rbox(5, 11, 26, 21, 3.0, lambda x, y: "C")
    t.rbox(10, 15, 21, 18, 1.4, lambda x, y: "F" if x < 16 else "E")
    sheet.alpha_composite(t.outlined(), (32, 32))

    # [2,1] Tapete orgânico 9-patch
    t = PixCanvas(32, 32, STATION_PAL)
    t.rbox(1, 1, 30, 30, 8.0, lambda x, y: "B" if (x in (3, 28) or y in (3, 28)) else ("E" if (x in (5, 26) or y in (5, 26)) else "A"))
    t.rbox(6, 6, 25, 25, 5.0, lambda x, y: "9")
    sheet.alpha_composite(t.outlined(), (64, 32))

    # [3,1] Propulsor / domo externo arredondado da Estação
    t = PixCanvas(32, 32, STATION_PAL)
    t.ellipse(15.5, 14.0, 12.0, 10.0, lambda x, y, d: "4" if y < 11 else ("3" if y < 18 else "2"))
    t.ellipse(15.5, 23.0, 7.0, 4.5, lambda x, y, d: "8" if d < 0.45 else "7")
    sheet.alpha_composite(t.outlined(), (96, 32))

    return sheet


def main() -> None:
    os.makedirs(WEAPONS_DIR, exist_ok=True)
    os.makedirs(EXP_DIR, exist_ok=True)
    os.makedirs(STATION_DIR, exist_ok=True)

    weapons = {
        "melee_32x32.png": make_melee(),
        "shotgun_32x32.png": make_shotgun(),
        "rifle_32x32.png": make_rifle(),
        "smg_32x32.png": make_smg(),
        "machinegun_32x32.png": make_machinegun(),
    }
    for fname, im in weapons.items():
        verify(im, WEAPON_PAL, fname)
        im.save(os.path.join(WEAPONS_DIR, fname), "PNG")

    debris = build_debris_props()
    verify(debris, MARS_PAL, "debris_props_48x48.png")
    debris.save(os.path.join(EXP_DIR, "debris_props_48x48.png"), "PNG")

    mesas = build_mesa_buildings()
    verify(mesas, MARS_PAL, "mesa_buildings_96x96.png")
    mesas.save(os.path.join(EXP_DIR, "mesa_buildings_96x96.png"), "PNG")

    colony_mod = build_colony_module()
    verify(colony_mod, MARS_PAL, "colony_module_32x32.png")
    colony_mod.save(os.path.join(EXP_DIR, "colony_module_32x32.png"), "PNG")

    station_tiles = build_station_tiles()
    verify(station_tiles, STATION_PAL, "station_tiles_32x32.png")
    station_tiles.save(os.path.join(STATION_DIR, "station_tiles_32x32.png"), "PNG")

    w_sheet = Image.new("RGBA", (390, 240), (14, 14, 24, 255))
    for i, im in enumerate(weapons.values()):
        w_sheet.alpha_composite(im, (8 + i * 38, 8))
    w_sheet.alpha_composite(colony_mod, (206, 8))
    w_sheet.alpha_composite(station_tiles, (246, 8))
    w_sheet.alpha_composite(debris, (8, 80))
    w_sheet.alpha_composite(mesas.resize((192, 48), Image.NEAREST), (8, 184))
    p_path = os.path.join(ROOT, "tmp", "rework_all_4x.png")
    os.makedirs(os.path.dirname(p_path), exist_ok=True)
    w_sheet.resize((w_sheet.width * 3, w_sheet.height * 3), Image.NEAREST).save(p_path, "PNG")
    print("Preview salvo em:", os.path.relpath(p_path, ROOT))


if __name__ == "__main__":
    main()
