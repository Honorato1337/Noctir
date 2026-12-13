#!/usr/bin/env python3
"""Rework orgânico Aseprite (<= 16 cores) de todas as artes procedurais/quadradas restantes.

Preserva integralmente sprites feitos por artistas humanos:
  assets/actors/astronauta/*, assets/gun/*, assets/gun2/*, assets/guanapo/*,
  assets/mobs_marte/*, assets/mobs_jupiter/*, assets/mobs_netuno/*, assets/mob_final/*,
  assets/ui/Mira.png.
"""
from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

CLEAR = (0, 0, 0, 0)
OUTLINE = (13, 14, 26, 255)      # #0d0e1a
SHADOW = (13, 14, 26, 112)       # sombra suave semi-transparente
INK_DARK = (22, 20, 40, 255)

PLANET_THEMES = {
    "mars": {
        "floor": (78, 46, 56, 255),
        "floor_alt": (70, 41, 51, 255),
        "floor_light": (94, 58, 68, 255),
        "floor_grout": (54, 31, 41, 255),
        "rim_top": (198, 120, 96, 255),
        "rim_mid": (146, 78, 68, 255),
        "wall_front": (62, 35, 46, 255),
        "wall_dark": (40, 22, 34, 255),
        "trim": (212, 154, 84, 255),
        "vein": (126, 242, 255, 255),
        "ruin_top": (106, 66, 74, 255),
        "ruin_alt": (92, 55, 64, 255),
        "ruin_hi": (148, 96, 98, 255),
        "ruin_side": (60, 36, 46, 255),
        "ruin_deep": (44, 26, 36, 255),
    },
    "jupiter": {
        "floor": (40, 56, 96, 255),
        "floor_alt": (35, 49, 86, 255),
        "floor_light": (54, 74, 120, 255),
        "floor_grout": (26, 37, 68, 255),
        "rim_top": (255, 226, 138, 255),
        "rim_mid": (212, 154, 84, 255),
        "wall_front": (46, 52, 90, 255),
        "wall_dark": (26, 32, 62, 255),
        "trim": (212, 154, 84, 255),
        "vein": (126, 242, 255, 255),
        "ruin_top": (64, 82, 128, 255),
        "ruin_alt": (54, 70, 114, 255),
        "ruin_hi": (118, 146, 198, 255),
        "ruin_side": (34, 44, 78, 255),
        "ruin_deep": (24, 31, 58, 255),
    },
    "neptune": {
        "floor": (30, 68, 102, 255),
        "floor_alt": (26, 60, 92, 255),
        "floor_light": (44, 88, 126, 255),
        "floor_grout": (20, 46, 74, 255),
        "rim_top": (172, 218, 248, 255),
        "rim_mid": (88, 152, 196, 255),
        "wall_front": (28, 60, 94, 255),
        "wall_dark": (18, 38, 64, 255),
        "trim": (68, 206, 227, 255),
        "vein": (104, 230, 174, 255),
        "ruin_top": (48, 98, 134, 255),
        "ruin_alt": (40, 84, 118, 255),
        "ruin_hi": (132, 206, 228, 255),
        "ruin_side": (24, 52, 80, 255),
        "ruin_deep": (17, 38, 60, 255),
    },
    "nexo": {
        "floor": (44, 34, 80, 255),
        "floor_alt": (38, 29, 72, 255),
        "floor_light": (58, 46, 102, 255),
        "floor_grout": (26, 20, 54, 255),
        "rim_top": (242, 132, 196, 255),
        "rim_mid": (164, 98, 220, 255),
        "wall_front": (46, 32, 82, 255),
        "wall_dark": (24, 18, 48, 255),
        "trim": (164, 98, 220, 255),
        "vein": (126, 242, 255, 255),
        "ruin_top": (68, 52, 114, 255),
        "ruin_alt": (58, 43, 98, 255),
        "ruin_hi": (194, 134, 228, 255),
        "ruin_side": (36, 26, 68, 255),
        "ruin_deep": (25, 18, 50, 255),
    },
}


def verify_and_save(im: Image.Image, path: Path, max_colors: int = 16) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    im = im.convert("RGBA")
    colors = {px for px in im.getdata() if px[3] > 0}
    assert 1 <= len(colors) <= max_colors, (
        f"{path.name}: esperado 1..{max_colors} cores não-transparentes, obtido {len(colors)}"
    )
    im.save(path)
    print(f"OK {path.relative_to(ROOT)} ({im.width}x{im.height}, {len(colors)} cores)")


def quantize_to_palette(im: Image.Image, palette: list[tuple[int, int, int, int]]) -> Image.Image:
    """Mapeia todo pixel não-transparente para a cor exata mais próxima da paleta fixa."""
    out = im.copy()
    px = out.load()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 16:
                px[x, y] = CLEAR
                continue
            best = palette[0]
            best_d = 10**9
            for c in palette:
                d = (r - c[0]) ** 2 + (g - c[1]) ** 2 + (b - c[2]) ** 2 + ((a - c[3]) ** 2) // 2
                if d < best_d:
                    best_d = d
                    best = c
            px[x, y] = best
    return out


def hash2d(x: int, y: int, seed: int = 0) -> int:
    h = ((x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return (h ^ (h >> 16)) & 0xFF


def add_outline(im: Image.Image, col: tuple[int, int, int, int] = OUTLINE, skip_shadow: bool = True) -> Image.Image:
    w, h = im.size
    out = im.copy()
    px = im.load()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0 or (skip_shadow and px[x, y][3] < 200):
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] >= 200:
                        if px[x, y][3] == 0:
                            opx[x, y] = col
                        break
    return out


def torus_voronoi(x: int, y: int, pts: list[tuple[int, int]]) -> tuple[int, float, float]:
    """Voronoi periódico 32×32 sem costuras nas bordas."""
    d1, d2 = 1e9, 1e9
    idx1 = 0
    for idx, (px_c, py_c) in enumerate(pts):
        dx = abs(x - px_c)
        dy = abs(y - py_c)
        if dx > 16:
            dx = 32 - dx
        if dy > 16:
            dy = 32 - dy
        d = (dx * dx + dy * dy) ** 0.5
        if d < d1:
            d2 = d1
            d1 = d
            idx1 = idx
        elif d < d2:
            d2 = d
    return idx1, d1, d2


# ---------------------------------------------------------------------------
# 1. Dual-Grid e Terreno Orgânico (4 planetas)
# ---------------------------------------------------------------------------

def _dual_inside(lx: float, ly: float, tl: bool, tr: bool, bl: bool, br: bool) -> bool:
    """Função matemática exata de preenchimento do Dual-Grid 4×4."""
    q_weights = [
        (tl, 0.25, 0.25),
        (tr, 0.75, 0.25),
        (bl, 0.25, 0.75),
        (br, 0.75, 0.75),
    ]
    score = 0.0
    for active, cx, cy in q_weights:
        if not active:
            continue
        dx = lx - cx
        dy = ly - cy
        d = (dx * dx + dy * dy) ** 0.5
        score += max(0.0, 1.0 - d * 1.48) ** 1.35
    if tl and tr and ly <= 0.56:
        return True
    if bl and br and ly >= 0.44:
        return True
    if tl and bl and lx <= 0.56:
        return True
    if tr and br and lx >= 0.44:
        return True
    return score >= 0.36


def _organic_ground_pixel(x: int, y: int, pal: dict, seed: int) -> tuple[int, int, int, int]:
    """Solo natural contínuo (sem tijolos retangulares 16×8): ondas, seixos e micro-fissuras."""
    wave = math.sin((x + y * 0.6) * math.tau / 32.0 + seed) * 0.5 + math.cos((x * 0.7 - y) * math.tau / 16.0) * 0.5
    n = hash2d(x % 32, y % 32, seed + 17)
    n2 = hash2d((x // 2) % 16, (y // 2) % 16, seed + 53)
    # Pequenas manchas orgânicas arredondadas (seixos/dunas)
    if n < 10 and n2 < 90:
        return pal["floor_light"]
    if n > 246:
        return pal["floor_grout"]
    if wave > 0.58 and n2 % 3 == 0:
        return pal["floor_alt"]
    if wave < -0.58 and n % 5 == 0:
        return pal["floor_alt"]
    return pal["floor"]


def make_dual_grid_tilesheets() -> None:
    dg_dir = ROOT / "assets/environment/dual_grid"
    for p_idx, (name, pal) in enumerate(PLANET_THEMES.items()):
        sheet = Image.new("RGBA", (128, 128), CLEAR)
        seed = 100 + p_idx * 37
        for mask in range(16):
            tl, tr, bl, br = bool(mask & 1), bool(mask & 2), bool(mask & 4), bool(mask & 8)
            tile = Image.new("RGBA", (32, 32), CLEAR)
            px = tile.load()
            inside_map = [[_dual_inside((x + 0.5) / 32.0, (y + 0.5) / 32.0, tl, tr, bl, br) for x in range(32)] for y in range(32)]

            for y in range(32):
                for x in range(32):
                    if not inside_map[y][x]:
                        has_top = any(0 <= y - dy < 32 and inside_map[y - dy][x] for dy in (1, 2))
                        has_adj = any(0 <= x + dx < 32 and 0 <= y + dy < 32 and inside_map[y + dy][x + dx] for dx, dy in ((-1, 0), (1, 0), (0, 1)))
                        if has_top or has_adj:
                            px[x, y] = OUTLINE
                        continue

                    top_dist = 99
                    for d_up in range(1, 7):
                        if y - d_up < 0:
                            if not (tl if x < 16 else tr):
                                top_dist = min(top_dist, d_up)
                        elif not inside_map[y - d_up][x]:
                            top_dist = min(top_dist, d_up)

                    side_edge = any(
                        0 <= x + dx < 32 and 0 <= y + dy < 32 and not inside_map[y + dy][x + dx]
                        for dx, dy in ((-1, 0), (1, 0), (0, 1), (-2, 0), (2, 0), (0, 2))
                    )

                    if top_dist <= 2:
                        px[x, y] = OUTLINE if top_dist == 1 else pal["rim_top"]
                    elif top_dist <= 5:
                        # Estrato rochoso ondulado 2.5D sem linhas verticais rígidas
                        strata = hash2d((x + y * 2) // 3, top_dist + mask, seed)
                        if top_dist == 5 or strata < 36:
                            px[x, y] = pal["wall_dark"]
                        elif strata > 236:
                            px[x, y] = pal["vein"]
                        else:
                            px[x, y] = pal["wall_front"]
                    elif side_edge:
                        if hash2d(x, y, seed + mask) < 28:
                            px[x, y] = pal["trim"]
                        else:
                            px[x, y] = pal["rim_mid"]
                    else:
                        px[x, y] = _organic_ground_pixel(x, y, pal, seed)

            col, row = mask % 4, mask // 4
            sheet.paste(tile, (col * 32, row * 32))
        verify_and_save(sheet, dg_dir / f"{name}_dualgrid_32x32.png", max_colors=12)


# Sementes fixas periódicas 32x32 para calçamento orgânico natural
VORONOI_SEEDS = [
    (4, 5), (14, 3), (24, 6), (9, 14), (20, 13), (29, 16),
    (5, 23), (15, 24), (25, 25), (11, 30), (22, 29), (1, 15),
]


def _terrain_mask_map(conn_t: bool, conn_r: bool, conn_b: bool, conn_l: bool) -> list[list[bool]]:
    """Máscara 32x32 com bordas conectadas até a extremidade e cantos externos arredondados (raio 7)."""
    inside = [[True] * 32 for _ in range(32)]
    r = 7.0
    corners = [
        (not conn_t and not conn_l, 7.0, 7.0, lambda x, y: x < 7 and y < 7),
        (not conn_t and not conn_r, 24.0, 7.0, lambda x, y: x > 24 and y < 7),
        (not conn_b and not conn_l, 7.0, 24.0, lambda x, y: x < 7 and y > 24),
        (not conn_b and not conn_r, 24.0, 24.0, lambda x, y: x > 24 and y > 24),
    ]
    for y in range(32):
        for x in range(32):
            for active, cx, cy, region in corners:
                if active and region(x, y):
                    if ((x - cx) ** 2 + (y - cy) ** 2) > (r + 0.35) ** 2:
                        inside[y][x] = False
                        break
    return inside


def make_organic_terrain_sheets() -> None:
    """Tileset 4x4 (TERRAIN_MODE_MATCH_SIDES) com pedras orgânicas e cantos arredondados — zero x%16."""
    pt_dir = ROOT / "assets/environment/planet_tiles"
    for p_idx, (name, pal) in enumerate(PLANET_THEMES.items()):
        sheet = Image.new("RGBA", (128, 128), CLEAR)
        seed = 300 + p_idx * 41
        for mask in range(16):
            conn_t = bool(mask & 1)
            conn_r = bool(mask & 2)
            conn_b = bool(mask & 4)
            conn_l = bool(mask & 8)
            inside = _terrain_mask_map(conn_t, conn_r, conn_b, conn_l)

            tile = Image.new("RGBA", (32, 32), CLEAR)
            px = tile.load()

            def is_open(x: int, y: int) -> bool:
                if x < 0:
                    return not conn_l
                if x >= 32:
                    return not conn_r
                if y < 0:
                    return not conn_t
                if y >= 32:
                    return not conn_b
                return not inside[y][x]

            for y in range(32):
                for x in range(32):
                    if not inside[y][x]:
                        continue
                    # Borda externa de 1px = OUTLINE seguindo perfeitamente curvas e lados abertos
                    near_1 = any(is_open(x + dx, y + dy) for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
                    if near_1:
                        px[x, y] = OUTLINE
                        continue
                    # Profundidade 2.5D inferior (quando lado de baixo é aberto)
                    if is_open(x, y + 1) or is_open(x, y + 2) or is_open(x, y + 3):
                        px[x, y] = pal["ruin_deep"] if is_open(x, y + 2) else pal["ruin_side"]
                        continue
                    # Chanfro de luz superior-esquerdo (2px)
                    if is_open(x, y - 1) or is_open(x, y - 2) or is_open(x - 1, y) or is_open(x - 2, y):
                        px[x, y] = pal["ruin_hi"]
                        continue
                    if is_open(x + 1, y) or is_open(x + 2, y):
                        px[x, y] = pal["ruin_side"]
                        continue

                    # Calçamento natural de lajes arredondadas irregulares contínuas em módulo 32
                    cell_id, d1, d2 = torus_voronoi(x, y, VORONOI_SEEDS)
                    gap = d2 - d1
                    if gap < 1.15:
                        px[x, y] = pal["ruin_side"]
                    elif gap < 1.85 and hash2d(x, y, seed) % 3 == 0:
                        px[x, y] = pal["ruin_hi"]
                    else:
                        h = hash2d(cell_id, p_idx, seed + 9)
                        if h % 4 == 0:
                            px[x, y] = pal["ruin_alt"]
                        else:
                            px[x, y] = pal["ruin_top"]

            col, row = mask % 4, mask // 4
            sheet.paste(tile, (col * 32, row * 32))
        verify_and_save(sheet, pt_dir / f"{name}_terrain_32x32.png", max_colors=10)


# ---------------------------------------------------------------------------
# 2. Pilares e Props das Arenas + Marte Experimental
# ---------------------------------------------------------------------------

def make_gungeon_pillars() -> None:
    """8 coberturas orgânicas (4 planetas x 2 variantes) em paleta unificada <= 16 cores."""
    PAL = [
        OUTLINE, SHADOW,
        (68, 40, 50, 255), (126, 70, 62, 255), (198, 120, 96, 255),   # Marte ferrugem/rocha
        (36, 52, 92, 255), (72, 114, 174, 255), (168, 214, 246, 255), # Júpiter/gelo aço
        (148, 94, 48, 255), (212, 154, 84, 255), (255, 226, 138, 255),# Latão / Âmbar
        (24, 110, 138, 255), (68, 206, 227, 255), (170, 250, 255, 255),# Ciano plasma
        (82, 50, 132, 255), (218, 122, 214, 255),                      # Nexo violeta/magenta
    ]
    sheet = Image.new("RGBA", (128, 64), CLEAR)

    def build_tile(draw_fn) -> Image.Image:
        t = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(t)
        d.ellipse([4, 24, 27, 30], fill=SHADOW)
        draw_fn(d)
        return add_outline(t, OUTLINE)

    def mars_0(d: ImageDraw.Draw) -> None:
        d.polygon([(7, 25), (5, 16), (9, 8), (15, 5), (22, 7), (26, 15), (24, 25)], fill=PAL[3])
        d.polygon([(7, 25), (16, 25), (16, 12), (9, 8), (5, 16)], fill=PAL[2])
        d.polygon([(9, 8), (15, 5), (21, 7), (17, 13), (10, 12)], fill=PAL[4])
        d.line([(17, 11), (19, 17), (16, 22)], fill=PAL[9], width=2)
        d.point([(19, 15), (17, 20)], fill=PAL[10])

    def mars_1(d: ImageDraw.Draw) -> None:
        d.chord([6, 7, 25, 26], 180, 360, fill=PAL[4])
        d.rounded_rectangle([6, 15, 25, 26], radius=4, fill=PAL[3])
        d.rounded_rectangle([8, 17, 23, 25], radius=3, fill=PAL[2])
        d.ellipse([12, 10, 19, 16], fill=PAL[9])
        d.ellipse([14, 12, 17, 14], fill=PAL[10])

    def jup_0(d: ImageDraw.Draw) -> None:
        d.rounded_rectangle([7, 12, 24, 26], radius=5, fill=PAL[5])
        d.ellipse([8, 7, 23, 17], fill=PAL[9])
        d.ellipse([11, 9, 20, 14], fill=PAL[10])
        d.ellipse([12, 18, 19, 24], fill=PAL[12])
        d.point([(15, 20), (16, 20)], fill=PAL[13])

    def jup_1(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 10, 25, 26], fill=PAL[6])
        d.chord([7, 6, 24, 20], 180, 360, fill=PAL[7])
        d.arc([4, 14, 12, 24], 90, 270, fill=PAL[9], width=2)
        d.arc([20, 14, 27, 24], 270, 90, fill=PAL[8], width=2)
        d.ellipse([13, 16, 18, 21], fill=PAL[12])

    def nept_0(d: ImageDraw.Draw) -> None:
        d.polygon([(7, 25), (6, 15), (11, 7), (15, 13), (12, 25)], fill=PAL[6])
        d.polygon([(11, 25), (13, 10), (17, 4), (21, 11), (19, 25)], fill=PAL[7])
        d.polygon([(18, 25), (20, 14), (24, 9), (26, 18), (24, 25)], fill=PAL[12])
        d.line([(16, 6), (16, 18)], fill=PAL[13], width=1)

    def nept_1(d: ImageDraw.Draw) -> None:
        d.rounded_rectangle([8, 6, 23, 26], radius=7, fill=PAL[6])
        d.rounded_rectangle([10, 8, 21, 22], radius=5, fill=PAL[11])
        d.ellipse([12, 10, 19, 17], fill=PAL[12])
        d.ellipse([14, 12, 17, 15], fill=PAL[13])

    def nexo_0(d: ImageDraw.Draw) -> None:
        d.polygon([(15, 4), (22, 10), (24, 23), (15, 27), (7, 23), (9, 10)], fill=PAL[14])
        d.polygon([(15, 4), (9, 10), (10, 21), (15, 18)], fill=PAL[15])
        d.polygon([(15, 11), (19, 16), (15, 22), (11, 16)], fill=PAL[12])
        d.point([(15, 15), (15, 16)], fill=PAL[13])

    def nexo_1(d: ImageDraw.Draw) -> None:
        d.polygon([(10, 26), (7, 17), (12, 6), (18, 5), (24, 15), (21, 26)], fill=PAL[5])
        d.polygon([(12, 7), (18, 6), (20, 13), (14, 14)], fill=PAL[14])
        d.line([(15, 10), (13, 17), (16, 23)], fill=PAL[15], width=2)
        d.point([(14, 16), (15, 20)], fill=PAL[13])

    grid = [[mars_0, jup_0, nept_0, nexo_0], [mars_1, jup_1, nept_1, nexo_1]]
    for r in range(2):
        for c in range(4):
            sheet.paste(build_tile(grid[r][c]), (c * 32, r * 32))
    verify_and_save(sheet, ROOT / "assets/environment/planet_tiles/gungeon_pillars_32x32.png", max_colors=16)


def make_decor_props() -> None:
    """Folha 160x128 (5x4 de 32x32) sem ovais cinzas e sem caixotes, <= 16 cores."""
    PAL = [
        OUTLINE, SHADOW,
        (34, 52, 92, 255), (68, 104, 164, 255), (164, 212, 246, 255), # Aço/pedra fria
        (96, 54, 34, 255), (154, 96, 50, 255), (222, 164, 88, 255),   # Madeira/latão/cobre
        (255, 224, 132, 255), (226, 86, 72, 255),                     # Luz quente / brasa
        (22, 108, 136, 255), (68, 206, 227, 255), (154, 250, 255, 255),# Ciano / cristal
        (30, 128, 108, 255), (96, 226, 172, 255),                     # Musgo / menta
        (216, 120, 202, 255),                                         # Cristal rosado
    ]
    sheet = Image.new("RGBA", (160, 128), CLEAR)

    def place(col: int, row: int, draw_fn, has_shadow: bool = True) -> None:
        t = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(t)
        if has_shadow:
            d.ellipse([6, 23, 25, 29], fill=SHADOW)
        draw_fn(d)
        t = add_outline(t, OUTLINE)
        sheet.paste(t, (col * 32, row * 32))

    # Row 0: Cogumelos bioluminescentes
    def c00(d):  # azul
        d.rounded_rectangle([13, 16, 18, 26], radius=2, fill=PAL[4])
        d.chord([7, 7, 24, 21], 180, 360, fill=PAL[11])
        d.ellipse([10, 9, 15, 13], fill=PAL[12])
        d.point([(18, 12), (20, 11)], fill=PAL[12])

    def c10(d):  # cobre
        d.rounded_rectangle([13, 17, 18, 26], radius=2, fill=PAL[8])
        d.ellipse([8, 9, 23, 19], fill=PAL[6])
        d.ellipse([10, 10, 18, 15], fill=PAL[7])
        d.point([(12, 12), (19, 13)], fill=PAL[12])

    def c20(d):  # trio brilhante (LIT)
        for sx, sy, w, col_c in [(7, 17, 4, PAL[11]), (14, 13, 5, PAL[12]), (21, 18, 4, PAL[14])]:
            d.line([(sx + w // 2, sy), (sx + w // 2, 25)], fill=PAL[4], width=2)
            d.ellipse([sx - 1, sy - 3, sx + w + 2, sy + 2], fill=col_c)

    def c30(d):  # gigante spore
        d.polygon([(12, 26), (13, 15), (19, 15), (20, 26)], fill=PAL[3])
        d.chord([5, 5, 26, 22], 180, 360, fill=PAL[10])
        d.ellipse([7, 7, 23, 15], fill=PAL[11])
        d.ellipse([10, 8, 15, 12], fill=PAL[12])
        d.point([(6, 20), (25, 19)], fill=PAL[12])

    def c40(d):  # cristalino lilás (LIT)
        d.rounded_rectangle([13, 17, 18, 26], radius=2, fill=PAL[3])
        d.polygon([(7, 17), (11, 9), (20, 8), (24, 17)], fill=PAL[15])
        d.line([(12, 10), (18, 10)], fill=PAL[12], width=1)

    # Row 1: Steampunk / Ruínas
    def c01(d):  # engrenagem inclinada
        d.ellipse([6, 9, 25, 24], fill=PAL[5])
        d.ellipse([8, 7, 23, 21], fill=PAL[7])
        for a in range(0, 360, 45):
            gx = 15 + int(9 * math.cos(math.radians(a)))
            gy = 14 + int(8 * math.sin(math.radians(a)))
            d.ellipse([gx - 2, gy - 2, gx + 2, gy + 2], fill=PAL[8])
        d.ellipse([12, 11, 18, 17], fill=PAL[2])

    def c11(d):  # tubo curvo de vapor
        d.rounded_rectangle([13, 14, 18, 26], radius=2, fill=PAL[3])
        d.chord([9, 8, 22, 17], 180, 360, fill=PAL[7])
        d.ellipse([11, 10, 20, 14], fill=PAL[8])
        d.point([(22, 7), (24, 5)], fill=PAL[12])

    def c21(d):  # pedra rúnica pontiaguda (LIT)
        d.polygon([(9, 26), (8, 14), (15, 5), (23, 13), (22, 26)], fill=PAL[2])
        d.polygon([(10, 25), (10, 15), (15, 6), (17, 18), (15, 25)], fill=PAL[3])
        d.line([(15, 11), (15, 18)], fill=PAL[11], width=2)
        d.point([(15, 12)], fill=PAL[12])

    def c31(d):  # coluna antiga quebrada
        d.rounded_rectangle([9, 14, 22, 26], radius=3, fill=PAL[2])
        d.polygon([(9, 15), (13, 10), (17, 13), (22, 9), (22, 16)], fill=PAL[3])
        d.line([(12, 14), (16, 22)], fill=PAL[6], width=2)

    def c41(d):  # poste-lanterna gancho curvo (LIT)
        d.ellipse([12, 22, 19, 27], fill=PAL[2])
        d.line([(15, 24), (15, 8), (21, 8), (22, 11)], fill=PAL[6], width=2)
        d.ellipse([18, 11, 25, 18], fill=PAL[11])
        d.ellipse([20, 13, 23, 16], fill=PAL[12])

    # Row 2: Baú abaulado / Exaustor / Musgo / Cristais / Runa
    def c02(d):  # baú/barril abaulado (wood) — zero quadrado!
        d.rounded_rectangle([6, 13, 25, 26], radius=5, fill=PAL[5])
        d.chord([6, 7, 25, 20], 180, 360, fill=PAL[6])
        d.line([(7, 15), (24, 15)], fill=PAL[7], width=2)
        d.ellipse([13, 13, 18, 18], fill=PAL[8])
        d.point([(15, 15)], fill=PAL[11])

    def c12(d):  # exaustor circular
        d.ellipse([7, 7, 24, 24], fill=PAL[2])
        d.ellipse([9, 9, 22, 22], fill=PAL[3])
        d.line([(11, 15), (20, 15)], fill=PAL[10], width=2)
        d.line([(15, 11), (15, 20)], fill=PAL[10], width=2)
        d.ellipse([13, 13, 18, 18], fill=PAL[7])

    def c22(d):  # musgo bioluminescente
        d.ellipse([5, 12, 26, 25], fill=PAL[13])
        d.ellipse([8, 14, 22, 22], fill=PAL[14])
        d.ellipse([11, 16, 17, 20], fill=PAL[12])
        d.point([(21, 17), (9, 19)], fill=PAL[8])

    def c32(d):  # drusa de cristais (LIT)
        d.polygon([(7, 25), (6, 16), (11, 10), (14, 25)], fill=PAL[10])
        d.polygon([(11, 25), (13, 7), (17, 4), (20, 14), (18, 25)], fill=PAL[11])
        d.polygon([(17, 25), (20, 13), (25, 10), (24, 25)], fill=PAL[12])
        d.line([(16, 7), (15, 18)], fill=PAL[12], width=1)

    def c42(d):  # pedra entalhada irregular
        d.polygon([(6, 25), (7, 11), (14, 7), (24, 10), (25, 25)], fill=PAL[2])
        d.polygon([(8, 23), (9, 13), (15, 9), (22, 12), (22, 23)], fill=PAL[3])
        d.arc([11, 13, 20, 21], 40, 310, fill=PAL[11], width=2)

    # Row 3: Luzes & Relíquias
    def c03(d):  # braseiro em taça curva (LIT)
        d.polygon([(10, 26), (12, 20), (19, 20), (21, 26)], fill=PAL[2])
        d.chord([6, 12, 25, 23], 0, 180, fill=PAL[5])
        d.ellipse([9, 11, 22, 17], fill=PAL[9])
        d.polygon([(10, 14), (13, 7), (16, 11), (19, 6), (21, 14)], fill=PAL[8])
        d.ellipse([13, 10, 18, 14], fill=PAL[12])

    def c13(d):  # baliza cristalina (LIT)
        d.ellipse([10, 20, 21, 27], fill=PAL[2])
        d.rounded_rectangle([14, 12, 17, 22], radius=1, fill=PAL[7])
        d.ellipse([10, 5, 21, 15], fill=PAL[11])
        d.ellipse([13, 7, 18, 12], fill=PAL[12])

    def c23(d):  # capacete ancestral
        d.chord([7, 9, 24, 26], 180, 360, fill=PAL[3])
        d.rounded_rectangle([7, 16, 24, 25], radius=4, fill=PAL[2])
        d.ellipse([10, 15, 21, 22], fill=PAL[10])
        d.point([(13, 17), (18, 17)], fill=PAL[12])

    def c33(d):  # console curvo quebrado
        d.rounded_rectangle([8, 9, 23, 26], radius=5, fill=PAL[2])
        d.rounded_rectangle([10, 11, 21, 18], radius=3, fill=PAL[10])
        d.line([(12, 14), (16, 16), (19, 13)], fill=PAL[12], width=1)
        d.ellipse([11, 20, 19, 23], fill=PAL[7])

    def c43(d):  # lanterna campânula (LIT)
        d.ellipse([10, 21, 21, 26], fill=PAL[6])
        d.chord([9, 8, 22, 18], 180, 360, fill=PAL[7])
        d.ellipse([11, 13, 20, 22], fill=PAL[8])
        d.ellipse([13, 15, 18, 19], fill=PAL[12])

    rows = [
        [c00, c10, c20, c30, c40],
        [c01, c11, c21, c31, c41],
        [c02, c12, c22, c32, c42],
        [c03, c13, c23, c33, c43],
    ]
    for r in range(4):
        for c in range(5):
            place(c, r, rows[r][c], has_shadow=(r, c) not in [(2, 1), (2, 2)])
    verify_and_save(sheet, ROOT / "assets/environment/planet_tiles/decor_props_32x32.png", max_colors=16)


def make_canyon_markers() -> None:
    """144x48 (3x1 de 48x48) — zero caixas quadradas."""
    PAL = [
        OUTLINE, SHADOW,
        (44, 52, 82, 255), (78, 94, 138, 255), (156, 182, 220, 255),
        (168, 98, 48, 255), (232, 166, 92, 255), (255, 224, 150, 255),
        (218, 86, 76, 255), (255, 130, 102, 255),
        (28, 118, 142, 255), (68, 206, 227, 255), (144, 248, 255, 255),
        (46, 178, 128, 255), (113, 228, 197, 255),
    ]
    sheet = Image.new("RGBA", (144, 48), CLEAR)

    # (0,0) Pilone orgânico do portão
    p0 = Image.new("RGBA", (48, 48), CLEAR)
    d0 = ImageDraw.Draw(p0)
    d0.ellipse([10, 38, 37, 45], fill=SHADOW)
    d0.polygon([(12, 42), (10, 32), (14, 16), (19, 10), (28, 10), (33, 16), (37, 32), (35, 42)], fill=PAL[2])
    d0.polygon([(15, 39), (14, 22), (20, 13), (27, 13), (33, 22), (32, 39)], fill=PAL[3])
    d0.arc([13, 6, 34, 24], 160, 380, fill=PAL[6], width=3)
    d0.ellipse([18, 14, 29, 25], fill=PAL[8])
    d0.ellipse([20, 16, 27, 23], fill=PAL[9])
    d0.ellipse([22, 18, 25, 21], fill=PAL[7])
    sheet.paste(add_outline(p0, OUTLINE), (0, 0))

    # (1,0) Seta/Insígnia aerodinâmica chanfrada (sem retângulo!)
    p1 = Image.new("RGBA", (48, 48), CLEAR)
    d1 = ImageDraw.Draw(p1)
    d1.ellipse([11, 29, 36, 40], fill=SHADOW)
    d1.polygon([(9, 24), (21, 11), (39, 24), (21, 37)], fill=PAL[2])
    d1.polygon([(13, 24), (22, 15), (35, 24), (22, 33)], fill=PAL[10])
    d1.polygon([(18, 24), (24, 16), (34, 24), (24, 32)], fill=PAL[11])
    d1.polygon([(22, 24), (25, 19), (32, 24), (25, 29)], fill=PAL[12])
    d1.ellipse([14, 21, 19, 27], fill=PAL[6])
    sheet.paste(add_outline(p1, OUTLINE), (48, 0))

    # (2,0) Selo circular de extração
    p2 = Image.new("RGBA", (48, 48), CLEAR)
    d2 = ImageDraw.Draw(p2)
    d2.ellipse([4, 4, 43, 43], fill=PAL[2])
    d2.ellipse([7, 7, 40, 40], fill=PAL[3])
    d2.ellipse([11, 11, 36, 36], fill=PAL[13])
    d2.ellipse([14, 14, 33, 33], fill=PAL[2])
    d2.ellipse([18, 18, 29, 29], fill=PAL[14])
    d2.ellipse([21, 21, 26, 26], fill=PAL[12])
    for x0, y0, x1, y1 in [(23, 6, 24, 12), (23, 35, 24, 41), (6, 23, 12, 24), (35, 23, 41, 24)]:
        d2.line([(x0, y0), (x1, y1)], fill=PAL[6], width=2)
    sheet.paste(add_outline(p2, OUTLINE), (96, 0))

    verify_and_save(sheet, ROOT / "assets/environment/expedition/canyon_markers_48x48.png", max_colors=15)


def make_ores() -> None:
    """128x64 (4x2 de 32x32) sem oval cinza opaco, <= 16 cores."""
    PAL = [
        OUTLINE, SHADOW, (44, 26, 34, 255), (76, 46, 54, 255),
        (24, 110, 138, 255), (68, 206, 227, 255), (170, 250, 255, 255),
        (46, 86, 152, 255), (112, 168, 228, 255), (212, 242, 255, 255),
        (164, 82, 46, 255), (232, 156, 76, 255), (255, 224, 136, 255),
        (106, 54, 156, 255), (174, 112, 228, 255), (242, 186, 255, 255),
    ]
    groups = [(PAL[4], PAL[5], PAL[6]), (PAL[7], PAL[8], PAL[9]), (PAL[10], PAL[11], PAL[12]), (PAL[13], PAL[14], PAL[15])]
    sheet = Image.new("RGBA", (128, 64), CLEAR)
    for col, (dark, mid, hi) in enumerate(groups):
        for row in range(2):
            t = Image.new("RGBA", (32, 32), CLEAR)
            d = ImageDraw.Draw(t)
            d.ellipse([4, 22, 27, 29], fill=SHADOW)
            d.polygon([(6, 25), (4, 20), (9, 17), (22, 17), (27, 21), (24, 26)], fill=PAL[2])
            d.polygon([(7, 23), (10, 18), (21, 18), (24, 23)], fill=PAL[3])
            d.polygon([(6, 20), (5, 11), (9, 8), (12, 19)], fill=dark)
            d.polygon([(18, 20), (22, 9), (26, 13), (24, 21)], fill=mid)
            d.polygon([(11, 21), (12, 7), (16, 4), (19, 9), (18, 21)], fill=mid)
            d.polygon([(13, 18), (14, 6), (16, 5), (16, 17)], fill=hi)
            if row == 1:
                d.line([(12, 11), (16, 15), (14, 19)], fill=OUTLINE, width=1)
                d.line([(20, 13), (23, 16)], fill=OUTLINE, width=1)
            sheet.paste(add_outline(t, OUTLINE), (col * 32, row * 32))
    verify_and_save(sheet, ROOT / "assets/environment/expedition/ores_32x32.png", max_colors=16)


def make_nests() -> None:
    """128x128 (2x2 de 64x64) — cratera orgânica viva, SEM caixa retangular e SEM oval cinza."""
    PAL = [
        OUTLINE, SHADOW,
        (46, 22, 32, 255), (78, 38, 50, 255), (118, 56, 66, 255),
        (164, 74, 66, 255), (224, 116, 72, 255), (255, 178, 98, 255), (255, 234, 156, 255),
        (26, 112, 136, 255), (74, 208, 228, 255), (176, 252, 255, 255),
    ]
    sheet = Image.new("RGBA", (128, 128), CLEAR)
    for col in range(2):
        for row in range(2):
            t = Image.new("RGBA", (64, 64), CLEAR)
            d = ImageDraw.Draw(t)
            d.ellipse([6, 30, 57, 56], fill=SHADOW)
            # Tentáculos / raízes orgânicas sinuosas
            roots = [
                [(18, 42), (9, 36), (5, 24)],
                [(45, 42), (55, 34), (58, 22)],
                [(15, 48), (8, 52)],
                [(48, 48), (56, 53)],
                [(22, 28), (14, 18)],
                [(42, 28), (50, 17)],
            ]
            for pts in roots:
                d.line(pts, fill=PAL[2], width=4)
                d.line(pts, fill=PAL[4], width=2)
            # Corpo da colmeia orgânica irregular
            d.ellipse([10, 22, 53, 52], fill=PAL[2])
            d.ellipse([13, 18, 50, 48], fill=PAL[3])
            d.ellipse([17, 20, 46, 43], fill=PAL[4])
            # Ovos pulsantes ovais assimétricos (col 0 = âmbar quente, col 1 = ciano bio-incandescente)
            if col == 0:
                egg_b, egg_m, egg_h = PAL[6], PAL[7], PAL[8]
            else:
                egg_b, egg_m, egg_h = PAL[9], PAL[10], PAL[11]
            pulse = 1 if row == 0 else -1
            eggs = [
                (27 - pulse, 15, 37 + pulse, 28),
                (17, 24 - pulse, 26, 35),
                (37, 24, 47, 36 + pulse),
                (24, 31, 33, 41),
                (33, 32, 41, 41),
            ]
            for x0, y0, x1, y1 in eggs:
                d.ellipse([x0, y0, x1, y1], fill=PAL[5] if col == 0 else PAL[9])
                d.ellipse([x0 + 1, y0 + 1, x1 - 1, y1 - 1], fill=egg_b)
                d.ellipse([x0 + 2, y0 + 2, x1 - 3, y1 - 4], fill=egg_m)
                d.point([(x0 + 3, y0 + 3), (x0 + 4, y0 + 3)], fill=egg_h)
            sheet.paste(add_outline(t, OUTLINE), (col * 64, row * 64))
    verify_and_save(sheet, ROOT / "assets/environment/expedition/nests_64x64.png", max_colors=13)


def make_sewer_assets() -> None:
    # A) sewer_entrance_64x64.png (128x64, <= 15 cores)
    PAL_E = [
        OUTLINE, SHADOW,
        (36, 48, 78, 255), (62, 82, 124, 255), (108, 142, 188, 255),
        (114, 62, 44, 255), (174, 102, 58, 255), (226, 162, 88, 255),
        (22, 68, 48, 255), (48, 128, 82, 255), (108, 224, 142, 255), (188, 252, 206, 255),
        (14, 14, 24, 255),
    ]
    ent = Image.new("RGBA", (128, 64), CLEAR)
    for frame in range(2):
        t = Image.new("RGBA", (64, 64), CLEAR)
        d = ImageDraw.Draw(t)
        d.ellipse([6, 38, 56, 58], fill=PAL_E[8])
        d.ellipse([12, 42, 50, 55], fill=PAL_E[9])
        if frame == 1:
            d.ellipse([22, 45, 38, 52], fill=PAL_E[10])
        # Aro circular chanfrado de ferro e pedra
        d.ellipse([10, 10, 50, 48], fill=PAL_E[2])
        d.ellipse([12, 11, 48, 45], fill=PAL_E[3])
        d.ellipse([16, 15, 44, 41], fill=PAL_E[12])
        # Escada orgânica descendo
        d.line([(25, 16), (25, 40)], fill=PAL_E[6], width=2)
        d.line([(35, 16), (35, 40)], fill=PAL_E[6], width=2)
        for sy in range(18, 39, 5):
            d.line([(25, sy), (35, sy)], fill=PAL_E[7] if sy < 28 else PAL_E[5], width=2)
        # Tampa pesada aberta apoiada ao lado
        d.ellipse([36, 14, 58, 36], fill=PAL_E[5])
        d.ellipse([38, 16, 56, 34], fill=PAL_E[6])
        d.line([(42, 25), (52, 25)], fill=PAL_E[7], width=2)
        # Vapor tóxico subindo
        by = 12 - frame * 2
        d.ellipse([26, by, 33, by + 6], fill=PAL_E[10])
        d.point([(29, by + 2)], fill=PAL_E[11])
        ent.paste(add_outline(t, OUTLINE), (frame * 64, 0))
    verify_and_save(ent, ROOT / "assets/environment/expedition/sewer_entrance_64x64.png", max_colors=15)

    # B) sewer_props_32x32.png (160x64, <= 16 cores)
    PAL_S = [
        OUTLINE, SHADOW,
        (36, 48, 78, 255), (66, 86, 128, 255), (122, 152, 198, 255),
        (108, 60, 40, 255), (174, 102, 58, 255), (226, 162, 88, 255),
        (20, 62, 44, 255), (42, 120, 74, 255), (104, 220, 134, 255), (186, 252, 206, 255),
    ]
    props = Image.new("RGBA", (160, 64), CLEAR)

    def place_s(c: int, r: int, fn, shad: bool = True) -> None:
        t = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(t)
        if shad:
            d.ellipse([6, 23, 25, 29], fill=SHADOW)
        fn(d)
        props.paste(add_outline(t, OUTLINE), (c * 32, r * 32))

    place_s(0, 0, lambda d: (d.ellipse([5, 6, 26, 25], fill=PAL_S[2]), d.ellipse([8, 9, 23, 22], fill=PAL_S[8]), d.line([(10, 12), (21, 12)], fill=PAL_S[3], width=2), d.line([(10, 18), (21, 18)], fill=PAL_S[3], width=2), d.ellipse([14, 12, 22, 20], fill=PAL_S[10])), False)
    place_s(1, 0, lambda d: (d.ellipse([6, 20, 25, 27], fill=PAL_S[9]), d.ellipse([10, 22, 21, 26], fill=PAL_S[10]), d.arc([8, 6, 24, 22], 180, 360, fill=PAL_S[6], width=5), d.line([(15, 13), (15, 23)], fill=PAL_S[10], width=3)), False)
    place_s(2, 0, lambda d: (d.rounded_rectangle([7, 10, 24, 26], radius=6, fill=PAL_S[5]), d.ellipse([8, 10, 23, 17], fill=PAL_S[6]), d.ellipse([12, 16, 21, 24], fill=PAL_S[9])))
    place_s(3, 0, lambda d: (d.rounded_rectangle([9, 8, 22, 26], radius=4, fill=PAL_S[2]), d.line([(9, 15), (22, 15)], fill=PAL_S[10], width=3), d.ellipse([8, 22, 24, 28], fill=PAL_S[9])))
    place_s(4, 0, lambda d: (d.chord([8, 11, 23, 25], 180, 360, fill=PAL_S[4]), d.rounded_rectangle([8, 17, 23, 24], radius=3, fill=PAL_S[3]), d.ellipse([11, 16, 20, 21], fill=PAL_S[10])))
    place_s(0, 1, lambda d: (d.line([(15, 13), (15, 26)], fill=PAL_S[5], width=3), d.ellipse([11, 6, 20, 15], fill=PAL_S[6]), d.ellipse([13, 8, 18, 13], fill=PAL_S[7])))
    place_s(1, 1, lambda d: (d.rounded_rectangle([12, 15, 19, 26], radius=2, fill=PAL_S[2]), d.ellipse([8, 6, 23, 21], fill=PAL_S[6]), d.ellipse([11, 9, 20, 18], fill=PAL_S[8]), d.line([(9, 13), (22, 13)], fill=PAL_S[7], width=2), d.line([(15, 7), (15, 20)], fill=PAL_S[7], width=2)))
    place_s(2, 1, lambda d: (d.ellipse([5, 9, 26, 24], fill=PAL_S[8]), d.ellipse([9, 12, 22, 21], fill=PAL_S[9]), d.ellipse([13, 14, 18, 19], fill=PAL_S[10]), d.point([(21, 15), (10, 18)], fill=PAL_S[11])), False)
    place_s(3, 1, lambda d: (d.rounded_rectangle([7, 8, 24, 26], radius=6, fill=PAL_S[2]), d.ellipse([8, 6, 23, 15], fill=PAL_S[4]), d.rounded_rectangle([9, 12, 22, 24], radius=4, fill=PAL_S[3]), d.ellipse([11, 18, 19, 24], fill=PAL_S[9])))
    place_s(4, 1, lambda d: (d.ellipse([4, 6, 27, 26], fill=PAL_S[2]), d.ellipse([7, 9, 24, 23], fill=PAL_S[3]), d.ellipse([10, 12, 21, 20], fill=PAL_S[8]), d.line([(13, 11), (13, 21)], fill=PAL_S[7], width=2), d.line([(18, 11), (18, 21)], fill=PAL_S[7], width=2), d.line([(13, 15), (18, 15)], fill=PAL_S[7], width=2)), False)
    verify_and_save(props, ROOT / "assets/environment/expedition/sewer_props_32x32.png", max_colors=15)


def make_sector_abyss_props() -> None:
    """192x64 (3x1 de 64x64) — bobina de Júpiter, iceberg de Netuno e monólito do Nexo (<= 15 cores)."""
    PAL = [
        OUTLINE, SHADOW,
        (36, 52, 92, 255), (68, 104, 164, 255), (168, 218, 248, 255),
        (148, 94, 48, 255), (212, 154, 84, 255), (255, 226, 138, 255),
        (24, 110, 138, 255), (68, 206, 227, 255), (170, 250, 255, 255),
        (78, 46, 132, 255), (164, 98, 220, 255), (242, 132, 196, 255),
    ]
    sheet = Image.new("RGBA", (192, 64), CLEAR)

    # Júpiter: bobina elétrica orgânica curva
    t0 = Image.new("RGBA", (64, 64), CLEAR)
    d0 = ImageDraw.Draw(t0)
    d0.ellipse([14, 48, 49, 57], fill=SHADOW)
    d0.polygon([(18, 52), (24, 20), (39, 20), (45, 52)], fill=PAL[2])
    d0.ellipse([18, 42, 45, 54], fill=PAL[5])
    d0.ellipse([21, 30, 42, 40], fill=PAL[6])
    d0.ellipse([24, 18, 39, 27], fill=PAL[7])
    d0.ellipse([26, 8, 37, 19], fill=PAL[9])
    d0.ellipse([29, 10, 34, 15], fill=PAL[10])
    d0.line([(20, 18), (13, 14), (18, 10)], fill=PAL[10], width=2)
    d0.line([(43, 18), (50, 13), (45, 9)], fill=PAL[10], width=2)
    sheet.paste(add_outline(t0, OUTLINE), (0, 0))

    # Netuno: formação glacial orgânica flutuante
    t1 = Image.new("RGBA", (64, 64), CLEAR)
    d1 = ImageDraw.Draw(t1)
    d1.polygon([(12, 46), (20, 56), (44, 55), (52, 45), (42, 36), (20, 36)], fill=PAL[2])
    d1.polygon([(14, 42), (18, 19), (26, 14), (30, 42)], fill=PAL[3])
    d1.polygon([(24, 43), (28, 7), (36, 9), (42, 42)], fill=PAL[9])
    d1.polygon([(36, 42), (43, 18), (50, 26), (47, 43)], fill=PAL[4])
    d1.line([(31, 11), (29, 34)], fill=PAL[10], width=2)
    sheet.paste(add_outline(t1, OUTLINE), (64, 0))

    # Nexo: cristal flutuante do vazio com fragmentos orbitais
    t2 = Image.new("RGBA", (64, 64), CLEAR)
    d2 = ImageDraw.Draw(t2)
    d2.ellipse([18, 50, 45, 57], fill=SHADOW)
    d2.polygon([(31, 6), (45, 22), (41, 46), (31, 54), (21, 46), (17, 22)], fill=PAL[11])
    d2.polygon([(31, 7), (18, 22), (24, 41), (31, 34)], fill=PAL[12])
    d2.polygon([(31, 19), (37, 29), (31, 41), (25, 29)], fill=PAL[9])
    d2.ellipse([28, 26, 34, 32], fill=PAL[10])
    d2.polygon([(10, 24), (13, 19), (15, 26)], fill=PAL[13])
    d2.polygon([(49, 28), (53, 22), (54, 30)], fill=PAL[13])
    sheet.paste(add_outline(t2, OUTLINE), (128, 0))

    verify_and_save(sheet, ROOT / "assets/environment/expedition/sector_abyss_props_64x64.png", max_colors=15)


# ---------------------------------------------------------------------------
# 3. Veículos de Viagem, Fundo do Menu Principal, Planetas e Recursos
# ---------------------------------------------------------------------------

def make_travel_vehicles() -> None:
    # travel_rover.png: 128x48 exact!
    PAL_RV = [
        OUTLINE, SHADOW,
        (46, 56, 88, 255), (86, 106, 148, 255), (158, 186, 224, 255),
        (146, 86, 48, 255), (216, 152, 84, 255), (255, 224, 138, 255),
        (36, 128, 156, 255), (112, 232, 246, 255), (214, 252, 255, 255),
    ]
    rv = Image.new("RGBA", (128, 48), CLEAR)
    for frame in range(2):
        t = Image.new("RGBA", (64, 48), CLEAR)
        d = ImageDraw.Draw(t)
        bob = -1 if frame == 1 else 0
        d.ellipse([8, 37, 55, 44], fill=SHADOW)
        # Chassi arredondado orgânico + faixa âmbar + cabine inclinada
        d.rounded_rectangle([10, 21 + bob, 53, 33 + bob], radius=5, fill=PAL_RV[2])
        d.rounded_rectangle([11, 21 + bob, 51, 26 + bob], radius=4, fill=PAL_RV[3])
        d.line([(12, 26 + bob), (50, 26 + bob)], fill=PAL_RV[6], width=2)
        d.polygon([(22, 21 + bob), (27, 11 + bob), (42, 11 + bob), (48, 21 + bob)], fill=PAL_RV[3])
        d.polygon([(28, 12 + bob), (41, 12 + bob), (44, 15 + bob), (26, 15 + bob)], fill=PAL_RV[4])
        # Para-brisa e módulo traseiro curvo
        d.polygon([(35, 13 + bob), (41, 13 + bob), (45, 20 + bob), (35, 20 + bob)], fill=PAL_RV[8])
        d.line([(36, 15 + bob), (40, 15 + bob)], fill=PAL_RV[10], width=1)
        d.rounded_rectangle([11, 15 + bob, 21, 22 + bob], radius=3, fill=PAL_RV[5])
        d.ellipse([14, 17 + bob, 18, 20 + bob], fill=PAL_RV[9])
        # Antena parabólica curva e farol
        d.line([(15, 15 + bob), (15, 7 + bob)], fill=PAL_RV[4], width=2)
        d.ellipse([13, 4 + bob, 17, 8 + bob], fill=PAL_RV[9] if frame == 0 else PAL_RV[7])
        d.ellipse([50, 22 + bob, 55, 27 + bob], fill=PAL_RV[10])
        # 3 rodas robustas com suspensão articulada
        for wx, wy_off in [(17, 0 if frame == 0 else 1), (32, 1 if frame == 0 else 0), (47, 0 if frame == 0 else 1)]:
            wy = 34 + wy_off
            d.ellipse([wx - 6, wy - 6, wx + 6, wy + 6], fill=PAL_RV[2])
            d.ellipse([wx - 4, wy - 4, wx + 4, wy + 4], fill=PAL_RV[3])
            d.ellipse([wx - 2, wy - 2, wx + 2, wy + 2], fill=PAL_RV[6] if frame == 0 else PAL_RV[4])
        rv.paste(add_outline(t, OUTLINE), (frame * 64, 0))
    verify_and_save(rv, ROOT / "assets/optimized/travel_rover.png", max_colors=12)

    # travel_rocket.png: 128x64 exact!
    rk = Image.new("RGBA", (128, 64), CLEAR)
    for frame in range(2):
        t = Image.new("RGBA", (64, 64), CLEAR)
        d = ImageDraw.Draw(t)
        # Chama orgânica de plasma (2 frames)
        flame_len = 56 if frame == 0 else 59
        d.polygon([(26, 44), (37, 44), (31, flame_len)], fill=PAL_RV[8])
        d.polygon([(28, 44), (35, 44), (31, flame_len - 4)], fill=PAL_RV[9])
        d.polygon([(30, 44), (33, 44), (31, flame_len - 8)], fill=PAL_RV[10])
        # Aletas laterais orgânicas em cobre/ferrugem
        d.polygon([(22, 26), (13, 39), (22, 41)], fill=PAL_RV[5])
        d.polygon([(41, 26), (50, 39), (41, 41)], fill=PAL_RV[5])
        # Fuselagem ogival curva
        d.polygon([(31, 5), (38, 14), (41, 28), (39, 43), (24, 43), (22, 28), (25, 14)], fill=PAL_RV[2])
        d.polygon([(31, 7), (36, 15), (37, 30), (35, 42), (26, 42), (24, 28), (27, 15)], fill=PAL_RV[3])
        d.polygon([(31, 6), (34, 12), (28, 12)], fill=PAL_RV[6])
        d.line([(28, 12), (34, 12)], fill=PAL_RV[7], width=2)
        d.line([(25, 39), (37, 39)], fill=PAL_RV[6], width=2)
        # Escotilha circular com reflexo
        d.ellipse([26, 17, 36, 27], fill=PAL_RV[8])
        d.ellipse([28, 19, 34, 25], fill=PAL_RV[9])
        d.ellipse([29, 20, 32, 22], fill=PAL_RV[10])
        rk.paste(add_outline(t, OUTLINE), (frame * 64, 0))
    verify_and_save(rk, ROOT / "assets/optimized/travel_rocket.png", max_colors=11)


def make_main_menu_backdrop() -> None:
    """384x240, <= 16 cores estilo Aseprite (crateras redondas, estação orgânica e falésias sinuosas)."""
    PAL = [
        (11, 13, 25, 255),   # 0 céu profundo
        (20, 22, 44, 255),   # 1 nebulosa escura
        (33, 36, 68, 255),   # 2 nebulosa média
        (56, 62, 102, 255),  # 3 estrela / metal médio
        (118, 142, 186, 255),# 4 metal claro / estrela fria
        (204, 226, 248, 255),# 5 estrela brilhante
        (48, 22, 34, 255),   # 6 Marte sombra profunda
        (98, 42, 48, 255),   # 7 Marte médio-escuro
        (158, 68, 56, 255),  # 8 Marte médio
        (218, 118, 74, 255), # 9 Marte luz
        (248, 186, 116, 255),# 10 Marte borda iluminada
        (68, 206, 227, 255), # 11 brilho ciano
        (18, 18, 34, 255),   # 12 silhueta montanha fundo
        (30, 26, 46, 255),   # 13 silhueta montanha frente
        (78, 46, 56, 255),   # 14 destaque borda penhasco
        (242, 212, 138, 255),# 15 estrela quente
    ]
    w, h = 384, 240
    im = Image.new("RGBA", (w, h), PAL[0])
    px = im.load()

    # Faixa diagonal de nebulosa com dithering ordenado 2x2
    bayer = ((0, 2), (3, 1))
    for y in range(h):
        for x in range(w):
            band = math.exp(-((y - (182 - x * 0.34)) / 42.0) ** 2)
            b = bayer[y & 1][x & 1] * 0.16
            v = band + (hash2d(x, y, 7) / 255.0 - 0.5) * 0.25
            if v > 0.72 + b:
                px[x, y] = PAL[2]
            elif v > 0.36 + b:
                px[x, y] = PAL[1]

    # Estrelas limpas
    d = ImageDraw.Draw(im)
    for idx in range(135):
        sx = (idx * 97 + 19) % w
        sy = (idx * 53 + 11) % (h - 46)
        if idx % 17 == 0:
            col = PAL[5] if idx % 34 == 0 else PAL[15]
            px[sx, sy] = col
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                if 0 <= sx + dx < w and 0 <= sy + dy < h:
                    px[sx + dx, sy + dy] = PAL[4]
        elif idx % 3 == 0:
            px[sx, sy] = PAL[4] if idx % 6 == 0 else PAL[3]

    # Marte grande em crescente + crateras redondas com dithering
    mx, my, mr = 186, 68, 36
    craters = [(-10, -8, 6.0), (9, 8, 7.5), (-6, 13, 4.5)]
    for y in range(my - mr - 2, my + mr + 3):
        for x in range(mx - mr - 2, mx + mr + 3):
            dx, dy = x - mx, y - my
            dist = (dx * dx + dy * dy) ** 0.5
            if dist <= mr + 1.1 and dist > mr - 0.2:
                if dx + dy < 12:
                    px[x, y] = PAL[8]
                else:
                    px[x, y] = PAL[6]
            elif dist <= mr - 0.2:
                nx, ny = dx / mr, dy / mr
                lit = (-0.65 * nx - 0.55 * ny + (1.0 - min(1.0, nx * nx + ny * ny)) ** 0.5 * 0.52)
                for cx, cy, cr in craters:
                    cd = ((dx - cx) ** 2 + (dy - cy) ** 2) ** 0.5
                    if cd < cr:
                        lit -= 0.32 if (dx - cx + dy - cy) < 0 else -0.16
                lit += bayer[y & 1][x & 1] * 0.14
                if lit > 0.72:
                    px[x, y] = PAL[10]
                elif lit > 0.44:
                    px[x, y] = PAL[9]
                elif lit > 0.14:
                    px[x, y] = PAL[8]
                elif lit > -0.14:
                    px[x, y] = PAL[7]
                else:
                    px[x, y] = PAL[6]

    # Silhueta orgânica distante da Estação Última Órbita (anel + domo + painéis chanfrados)
    ex, ey = 294, 48
    d.arc([ex - 26, ey - 8, ex + 26, ey + 10], 0, 360, fill=PAL[3], width=3)
    d.chord([ex - 11, ey - 12, ex + 11, ey + 8], 180, 360, fill=PAL[4])
    d.rounded_rectangle([ex - 12, ey - 2, ex + 12, ey + 7], radius=3, fill=PAL[3])
    d.ellipse([ex - 4, ey + 6, ex + 4, ey + 12], fill=PAL[2])
    d.polygon([(ex - 28, ey - 3), (ex - 14, ey - 3), (ex - 14, ey + 4), (ex - 26, ey + 4)], fill=PAL[2])
    d.polygon([(ex + 14, ey - 3), (ex + 28, ey - 3), (ex + 26, ey + 4), (ex + 14, ey + 4)], fill=PAL[2])
    d.line([(ex, ey - 18), (ex, ey - 11)], fill=PAL[4], width=1)
    d.point([(ex, ey - 19), (ex - 3, ey + 1), (ex + 3, ey + 1)], fill=PAL[11])

    # Falésias marcianas sinuosas e orgânicas na base (sem ameias quadradas!)
    for x in range(w):
        ridge_far = int(198 + math.sin(x * 0.032) * 9 + math.cos(x * 0.075) * 4)
        ridge_near = int(212 + math.sin(x * 0.045 + 1.4) * 8 + math.cos(x * 0.11) * 3)
        for y in range(ridge_far, h):
            px[x, y] = PAL[12]
        if ridge_far < ridge_near:
            px[x, ridge_far] = PAL[3]
        for y in range(ridge_near, h):
            px[x, y] = PAL[13]
        px[x, ridge_near] = PAL[14] if (x % 5 != 0) else PAL[8]
        if ridge_near + 1 < h:
            px[x, ridge_near + 1] = PAL[6]

    verify_and_save(im, ROOT / "assets/ui/main_menu_backdrop.png", max_colors=16)


def make_planet_portraits() -> None:
    """Retratos 128x88 em <= 15 cores sem crateras triangulares, listras retas ou barras quadradas."""
    w, h = 128, 88
    cx, cy, radius = 64, 44, 28
    bayer = ((0, 2), (3, 1))
    specs = {
        "mars": (
            (11, 13, 25, 255), (24, 20, 42, 255),
            [(52, 24, 34, 255), (104, 46, 50, 255), (168, 76, 58, 255), (222, 126, 80, 255), (250, 192, 122, 255)],
        ),
        "jupiter": (
            (11, 13, 25, 255), (22, 26, 48, 255),
            [(48, 36, 54, 255), (96, 68, 74, 255), (156, 114, 92, 255), (214, 174, 130, 255), (248, 224, 172, 255)],
        ),
        "neptune": (
            (11, 13, 25, 255), (18, 28, 52, 255),
            [(22, 40, 78, 255), (36, 76, 126, 255), (62, 128, 178, 255), (112, 198, 232, 255), (192, 244, 255, 255)],
        ),
        "nexo": (
            (11, 13, 25, 255), (24, 18, 46, 255),
            [(34, 20, 66, 255), (66, 36, 116, 255), (114, 62, 172, 255), (176, 108, 224, 255), (242, 168, 234, 255)],
        ),
    }
    accent_mars = (82, 34, 42, 255)
    accent_jup = (212, 82, 62, 255)
    accent_jup2 = (248, 138, 92, 255)
    accent_cyan = (108, 236, 248, 255)
    accent_core = (224, 254, 255, 255)

    for name, (bg, neb, shades) in specs.items():
        im = Image.new("RGBA", (w, h), bg)
        px = im.load()
        for y in range(h):
            for x in range(w):
                if ((x - y * 0.7 + 18) % 52) < 16 and hash2d(x, y, len(name)) % 3 == 0:
                    px[x, y] = neb
                elif hash2d(x, y, 91 + len(name)) == 0:
                    px[x, y] = shades[3]

        # Anel de fundo (Netuno / Nexo)
        if name in ("neptune", "nexo"):
            ring_col = accent_cyan if name == "neptune" else shades[4]
            for a_deg in range(180, 360, 2):
                rad = math.radians(a_deg)
                rx = int(cx + math.cos(rad) * 44)
                ry = int(cy + math.sin(rad) * 11 - math.cos(rad) * 6)
                if 0 <= rx < w and 0 <= ry < h:
                    px[rx, ry] = ring_col
                    if ry + 1 < h:
                        px[rx, ry + 1] = shades[1]

        for y in range(cy - radius - 2, cy + radius + 3):
            for x in range(cx - radius - 2, cx + radius + 3):
                dx, dy = x - cx, y - cy
                dist = (dx * dx + dy * dy) ** 0.5
                if dist <= radius + 0.8:
                    if dist > radius - 0.5:
                        px[x, y] = OUTLINE
                        continue
                    nx, ny = dx / radius, dy / radius
                    z = max(0.0, 1.0 - nx * nx - ny * ny) ** 0.5
                    lit = -0.62 * nx - 0.55 * ny + 0.55 * z

                    special = None
                    if name == "mars":
                        for cr_x, cr_y, cr_r in [(-9, -8, 5.5), (10, 9, 6.8), (-4, 12, 4.0)]:
                            cd = ((dx - cr_x) ** 2 + (dy - cr_y) ** 2) ** 0.5
                            if cd < cr_r:
                                lit -= 0.34 if (dx - cr_x + dy - cr_y) < 0 else -0.14
                                if cd < cr_r - 1.5 and (dx - cr_x + dy - cr_y) < -1.0:
                                    special = accent_mars
                    elif name == "jupiter":
                        lat = ny + 0.08 * math.sin(nx * 5.2 + 1.0)
                        lit += 0.14 * math.sin(lat * 11.0)
                        if ((dx - 8) / 8.0) ** 2 + ((dy - 6) / 4.5) ** 2 < 1.0:
                            special = accent_jup2 if lit > 0.25 else accent_jup
                    elif name == "neptune":
                        if ny < -0.66:
                            lit += 0.35
                        if ((dx + 7) / 6.5) ** 2 + ((dy - 4) / 4.0) ** 2 < 1.0:
                            lit -= 0.28
                    elif name == "nexo":
                        crack = abs(dy - (math.sin(dx * 0.24) * 7.0 - dx * 0.25))
                        crack2 = abs(dx - (math.sin(dy * 0.26) * 5.0 + 4.0))
                        if crack < 1.5 or crack2 < 1.3:
                            special = accent_core if crack < 0.7 else accent_cyan

                    if special is not None:
                        px[x, y] = special
                    else:
                        dith = lit + bayer[y & 1][x & 1] * 0.14
                        idx = 4 if dith > 0.72 else 3 if dith > 0.42 else 2 if dith > 0.12 else 1 if dith > -0.18 else 0
                        px[x, y] = shades[idx]

        # Parte frontal do anel
        if name in ("neptune", "nexo"):
            ring_col = accent_cyan if name == "neptune" else shades[4]
            for a_deg in range(0, 181, 2):
                rad = math.radians(a_deg)
                rx = int(cx + math.cos(rad) * 44)
                ry = int(cy + math.sin(rad) * 11 - math.cos(rad) * 6)
                if 0 <= rx < w and 0 <= ry < h:
                    px[rx, ry] = ring_col
                    if ry + 1 < h:
                        px[rx, ry + 1] = accent_core if name == "neptune" else shades[2]

        verify_and_save(im, ROOT / f"assets/ui/planets/{name}.png", max_colors=15)


def make_resource_icons() -> None:
    """scanner.png, scrap.png, armor.png (32x32, <= 12 cores cada) sem silhuetas quadradas."""
    PAL = [
        OUTLINE, SHADOW,
        (46, 56, 88, 255), (86, 106, 148, 255), (168, 198, 232, 255),
        (146, 86, 48, 255), (216, 152, 84, 255), (255, 224, 138, 255),
        (24, 110, 138, 255), (68, 206, 227, 255), (188, 252, 255, 255),
    ]

    # scanner.png: visor ergonômico curvo + tela circular + antena inclinada
    sc = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(sc)
    d.ellipse([6, 25, 25, 29], fill=SHADOW)
    d.line([(21, 10), (24, 4)], fill=PAL[4], width=2)
    d.ellipse([22, 3, 25, 6], fill=PAL[7])
    d.rounded_rectangle([6, 9, 25, 24], radius=7, fill=PAL[2])
    d.rounded_rectangle([7, 10, 23, 20], radius=6, fill=PAL[3])
    d.ellipse([9, 11, 20, 22], fill=PAL[8])
    d.arc([11, 13, 18, 20], 0, 360, fill=PAL[9], width=1)
    d.point([(14, 16), (16, 14)], fill=PAL[10])
    d.ellipse([20, 18, 23, 21], fill=PAL[6])
    verify_and_save(add_outline(sc, OUTLINE), ROOT / "assets/items/resources/scanner.png", max_colors=12)

    # scrap.png: engrenagem cobre + placa curva rebitada (zero quadrado azul)
    sp = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(sp)
    d.ellipse([6, 25, 25, 29], fill=SHADOW)
    d.ellipse([6, 7, 21, 22], fill=PAL[5])
    d.ellipse([8, 9, 19, 20], fill=PAL[6])
    for a in range(0, 360, 45):
        gx = 13 + int(8 * math.cos(math.radians(a)))
        gy = 14 + int(8 * math.sin(math.radians(a)))
        d.ellipse([gx - 2, gy - 2, gx + 2, gy + 2], fill=PAL[7])
    d.ellipse([11, 12, 15, 16], fill=CLEAR)
    d.polygon([(12, 17), (19, 13), (26, 18), (24, 25), (14, 24)], fill=PAL[3])
    d.line([(14, 17), (19, 14), (24, 18)], fill=PAL[4], width=2)
    d.point([(15, 22), (22, 23)], fill=PAL[7])
    verify_and_save(add_outline(sp, OUTLINE), ROOT / "assets/items/resources/scrap.png", max_colors=11)

    # armor.png: peitoral anatômico curvo com ombreiras e núcleo ciano chanfrado
    ar = Image.new("RGBA", (32, 32), CLEAR)
    d = ImageDraw.Draw(ar)
    d.ellipse([7, 25, 24, 29], fill=SHADOW)
    d.polygon([(7, 9), (12, 7), (16, 10), (20, 7), (25, 9), (27, 16), (22, 17), (21, 25), (11, 25), (10, 17), (5, 16)], fill=PAL[2])
    d.polygon([(8, 10), (12, 8), (15, 11), (15, 23), (12, 23), (10, 15), (6, 15)], fill=PAL[3])
    d.line([(7, 10), (12, 9), (20, 9), (24, 10)], fill=PAL[4], width=2)
    d.polygon([(16, 12), (20, 15), (16, 20), (12, 15)], fill=PAL[9])
    d.ellipse([14, 14, 18, 18], fill=PAL[10])
    verify_and_save(add_outline(ar, OUTLINE), ROOT / "assets/items/resources/armor.png", max_colors=11)


def main() -> None:
    make_dual_grid_tilesheets()
    make_organic_terrain_sheets()
    make_gungeon_pillars()
    make_decor_props()
    make_canyon_markers()
    make_ores()
    make_nests()
    make_sewer_assets()
    make_sector_abyss_props()
    make_travel_vehicles()
    make_main_menu_backdrop()
    make_planet_portraits()
    make_resource_icons()


if __name__ == "__main__":
    main()
