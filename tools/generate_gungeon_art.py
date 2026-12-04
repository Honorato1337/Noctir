#!/usr/bin/env python3
"""Gerador deterministico de Pixel Art estilo Enter the Gungeon + Alienigena/Steampunk Azul.

Diretrizes visuais:
  - Contornos externos 1px escuros (#0d0e1a) com proporcoes robustas ("chunky")
  - Iluminacao direcional superior-esquerda e hue-shifting (sombras frias indigos, luzes ciano/latao)
  - Profundidade 2.5D em paredes, pilares, caixas e lajes (topo chanfrado + parede frontal rebaixada + sombra no chao)
  - Preserva 100% os sprites autorais originais em assets/actors/astronauta/, assets/mobs_*, assets/mob_final/
    e assets/environment/planet_tiles/*_tiles.png (160x160).
"""
from __future__ import annotations

import hashlib
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

CLEAR = (0, 0, 0, 0)
OUTLINE = (13, 14, 26, 255)        # #0d0e1a
ABYSS_BG = (15, 17, 30, 255)       # #0f111e
ABYSS_HI = (24, 28, 48, 255)       # #181c30
SHADOW_FLOOR = (13, 14, 26, 120)   # Sombra suave de contato

INDIGO_DEEP = (13, 14, 26, 255)
INDIGO_MID = (22, 34, 72, 255)
COBALT_DARK = (32, 54, 104, 255)
COBALT = (44, 80, 142, 255)
AZURE = (82, 136, 202, 255)
ICE_BLUE = (172, 218, 248, 255)

CYAN_DARK = (24, 110, 138, 255)
CYAN = (68, 206, 227, 255)
CYAN_GLOW = (126, 242, 255, 255)
CYAN_CORE = (232, 255, 255, 255)

BRASS_DARK = (96, 54, 34, 255)
BRASS = (148, 94, 48, 255)
BRASS_MID = (212, 154, 84, 255)
BRASS_HI = (255, 226, 138, 255)

CORAL_RED = (218, 86, 76, 255)
CORAL_HI = (255, 152, 122, 255)
NEPT_MINT = (104, 230, 174, 255)
NEXO_VIOLET = (164, 98, 220, 255)
NEXO_PINK = (242, 132, 196, 255)

PLANET_THEMES = {
    "mars": {
        "abyss": (19, 13, 24, 255),
        "abyss_brick": (31, 20, 34, 255),
        "floor": (78, 46, 56, 255),
        "floor_alt": (70, 41, 51, 255),
        "floor_light": (92, 56, 66, 255),
        "floor_grout": (52, 30, 40, 255),
        "rim_top": (198, 120, 96, 255),
        "rim_mid": (146, 78, 68, 255),
        "wall_front": (62, 35, 46, 255),
        "wall_dark": (40, 22, 34, 255),
        "trim": BRASS_MID,
        "vein": CYAN_GLOW,
        "ruin_top": (106, 66, 74, 255),
        "ruin_hi": (148, 96, 98, 255),
        "ruin_side": (60, 36, 46, 255),
    },
    "jupiter": {
        "abyss": (13, 17, 34, 255),
        "abyss_brick": (22, 28, 54, 255),
        "floor": (40, 56, 96, 255),
        "floor_alt": (35, 49, 86, 255),
        "floor_light": (52, 72, 118, 255),
        "floor_grout": (25, 36, 66, 255),
        "rim_top": BRASS_HI,
        "rim_mid": BRASS_MID,
        "wall_front": (46, 52, 90, 255),
        "wall_dark": (26, 32, 62, 255),
        "trim": BRASS_MID,
        "vein": CYAN_GLOW,
        "ruin_top": (64, 82, 128, 255),
        "ruin_hi": (118, 146, 198, 255),
        "ruin_side": (34, 44, 78, 255),
    },
    "neptune": {
        "abyss": (10, 20, 36, 255),
        "abyss_brick": (18, 34, 58, 255),
        "floor": (30, 68, 102, 255),
        "floor_alt": (26, 60, 92, 255),
        "floor_light": (42, 86, 124, 255),
        "floor_grout": (19, 44, 72, 255),
        "rim_top": ICE_BLUE,
        "rim_mid": (88, 152, 196, 255),
        "wall_front": (28, 60, 94, 255),
        "wall_dark": (18, 38, 64, 255),
        "trim": CYAN,
        "vein": NEPT_MINT,
        "ruin_top": (48, 98, 134, 255),
        "ruin_hi": (132, 206, 228, 255),
        "ruin_side": (24, 52, 80, 255),
    },
    "nexo": {
        "abyss": (14, 11, 28, 255),
        "abyss_brick": (26, 20, 48, 255),
        "floor": (44, 34, 80, 255),
        "floor_alt": (38, 29, 72, 255),
        "floor_light": (58, 46, 102, 255),
        "floor_grout": (26, 20, 54, 255),
        "rim_top": NEXO_PINK,
        "rim_mid": NEXO_VIOLET,
        "wall_front": (46, 32, 82, 255),
        "wall_dark": (24, 18, 48, 255),
        "trim": NEXO_VIOLET,
        "vein": CYAN_GLOW,
        "ruin_top": (68, 52, 114, 255),
        "ruin_hi": (194, 134, 228, 255),
        "ruin_side": (36, 26, 68, 255),
    },
}


def hash2d(x: int, y: int, seed: int = 0) -> int:
    h = ((x * 73856093) ^ (y * 19349663) ^ (seed * 83492791)) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return (h ^ (h >> 16)) & 0xFF


def add_outline(im: Image.Image, col=OUTLINE) -> Image.Image:
    w, h = im.size
    out = im.copy()
    px = im.load()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] > 0:
                        opx[x, y] = col
                        break
    return out


def shade(col: tuple[int, int, int, int], mul: float) -> tuple[int, int, int, int]:
    return (
        max(0, min(255, int(col[0] * mul))),
        max(0, min(255, int(col[1] * mul))),
        max(0, min(255, int(col[2] * mul))),
        col[3],
    )


def _dual_inside(lx: float, ly: float, tl: bool, tr: bool, bl: bool, br: bool) -> bool:
    """Forma organica arredondada de Dual-Grid (cantos curvos suaves sem ser quadrado duro)."""
    # Distancia dos quadrantes ao centro com suavidade Gungeon
    q_weights = [
        (tl, 0.25, 0.25),
        (tr, 0.75, 0.25),
        (bl, 0.25, 0.75),
        (br, 0.75, 0.75),
    ]
    # Campo de influencia suave (metaball discreta que conecta cardinalmente e arredonda cantos)
    score = 0.0
    for active, cx, cy in q_weights:
        if not active:
            continue
        dx = lx - cx
        dy = ly - cy
        d = (dx * dx + dy * dy) ** 0.5
        score += max(0.0, 1.0 - d * 1.48) ** 1.35
    # Garante preenchimento solido quando dois cantos adjacentes formam borda reta
    if tl and tr and ly <= 0.56:
        return True
    if bl and br and ly >= 0.44:
        return True
    if tl and bl and lx <= 0.56:
        return True
    if tr and br and lx >= 0.44:
        return True
    return score >= 0.36


def _paint_floor_pixel(x: int, y: int, pal: dict, seed: int) -> tuple[int, int, int, int]:
    """Lajes sutis de baixo contraste para leitura limpa de combate."""
    brick_y = y // 8
    offset = 8 if (brick_y % 2 == 1) else 0
    brick_x = (x + offset) // 16
    local_y = y % 8
    local_x = (x + offset) % 16
    if local_y == 0 or local_x == 0:
        if hash2d(x, y, seed + 11) % 5 != 0:
            return pal["floor_grout"]
    v = hash2d(brick_x, brick_y, seed)
    if v < 65:
        base = pal["floor_alt"]
    elif v > 218:
        base = pal["floor_light"]
    else:
        base = pal["floor"]
    # Micro desgaste sutil (sem poluir o chao)
    n = hash2d(x, y, seed + 3)
    if n == 7:
        return pal["floor_light"]
    if n == 19:
        return pal["floor_grout"]
    return base


def make_dual_grid_tilesheets() -> None:
    """Gera Dual-Grid 4x4 estilo Enter the Gungeon + marcador logico."""
    dg_dir = ROOT / "assets/environment/dual_grid"
    dg_dir.mkdir(parents=True, exist_ok=True)

    # Logic marker 64x32: (0,0) Piso jogavel, (1,0) Vazio
    logic = Image.new("RGBA", (64, 32), CLEAR)
    ld = ImageDraw.Draw(logic)
    ld.rectangle([1, 1, 30, 30], fill=(68, 206, 227, 92), outline=(126, 242, 255, 220))
    ld.rectangle([13, 13, 18, 18], fill=(232, 255, 255, 220))
    ld.rectangle([33, 1, 62, 30], fill=(218, 86, 76, 84), outline=(255, 226, 138, 210))
    ld.line([(37, 5), (58, 26)], fill=(255, 226, 138, 190), width=2)
    ld.line([(58, 5), (37, 26)], fill=(255, 226, 138, 190), width=2)
    logic.save(dg_dir / "logic_marker_32x32.png")

    for p_idx, (name, pal) in enumerate(PLANET_THEMES.items()):
        sheet = Image.new("RGBA", (128, 128), CLEAR)
        seed = 100 + p_idx * 37
        for mask in range(16):
            tl = bool(mask & 1)
            tr = bool(mask & 2)
            bl = bool(mask & 4)
            br = bool(mask & 8)
            tile = Image.new("RGBA", (32, 32), CLEAR)
            px = tile.load()

            inside_map = [[False] * 32 for _ in range(32)]
            for y in range(32):
                for x in range(32):
                    lx = (x + 0.5) / 32.0
                    ly = (y + 0.5) / 32.0
                    inside_map[y][x] = _dual_inside(lx, ly, tl, tr, bl, br)

            for y in range(32):
                for x in range(32):
                    if not inside_map[y][x]:
                        # Se estiver logo abaixo de uma borda interna, projeta contorno 2.5D escuro
                        has_top = any(0 <= y - dy < 32 and inside_map[y - dy][x] for dy in (1, 2))
                        has_adj = any(
                            0 <= x + dx < 32 and 0 <= y + dy < 32 and inside_map[y + dy][x + dx]
                            for dx, dy in ((-1, 0), (1, 0), (0, 1))
                        )
                        if has_top or has_adj:
                            px[x, y] = OUTLINE
                        continue

                    # Checa distancia ate a borda superior (parede 2.5D de frente) e outras bordas
                    top_dist = 99
                    for d_up in range(1, 7):
                        if y - d_up < 0:
                            # Se o quadrante superior correspondente for vazio, borda continua fora do tile
                            top_active = tl if x < 16 else tr
                            if not top_active:
                                top_dist = min(top_dist, d_up)
                        elif not inside_map[y - d_up][x]:
                            top_dist = min(top_dist, d_up)

                    side_edge = False
                    for dx, dy in ((-1, 0), (1, 0), (0, 1), (-2, 0), (2, 0), (0, 2)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < 32 and 0 <= ny < 32:
                            if not inside_map[ny][nx]:
                                side_edge = True
                                break

                    if top_dist <= 2:
                        # Contorno/Chanfro luminoso da borda superior Gungeon
                        px[x, y] = OUTLINE if top_dist == 1 else pal["rim_top"]
                    elif top_dist <= 5:
                        # Parede vertical 2.5D rebaixada com juntas de tijolo e veios
                        if top_dist == 5:
                            px[x, y] = pal["wall_dark"]
                        elif (x + (mask * 5)) % 8 == 0:
                            px[x, y] = pal["wall_dark"]
                        elif (x + y) % 13 == 0:
                            px[x, y] = pal["vein"]
                        else:
                            px[x, y] = pal["wall_front"]
                    elif side_edge:
                        # Borda lateral/inferior chanfrada com rebite steampunk ocasional
                        if (x == 0 or x == 31 or y == 31) and (x + y) % 6 == 0:
                            px[x, y] = pal["trim"]
                        else:
                            px[x, y] = pal["rim_mid"]
                    else:
                        px[x, y] = _paint_floor_pixel(x, y, pal, seed + mask)

            # Rebites de latao e pequenos acentos nos cantos internos (masks mistas)
            if 0 < mask < 15:
                for ry in (6, 25):
                    for rx in (6, 25):
                        if inside_map[ry][rx] and inside_map[ry - 2][rx] and (rx + ry + mask) % 3 == 0:
                            px[rx, ry] = pal["trim"]

            col, row = mask % 4, mask // 4
            sheet.paste(tile, (col * 32, row * 32))
        sheet.save(dg_dir / f"{name}_dualgrid_32x32.png")


def make_gungeon_terrain_sheets() -> None:
    """Gera sheets 128x128 (4x4, 32x32) para Godot 4 Terrains (TERRAIN_MODE_MATCH_SIDES).

    Mascara cardinal: bit 0 = Top (1), bit 1 = Right (2), bit 2 = Bottom (4), bit 3 = Left (8).
    Representa lajes/plataformas de civilizacao antiga estilo Enter the Gungeon.
    """
    pt_dir = ROOT / "assets/environment/planet_tiles"
    pt_dir.mkdir(parents=True, exist_ok=True)

    for p_idx, (name, pal) in enumerate(PLANET_THEMES.items()):
        sheet = Image.new("RGBA", (128, 128), CLEAR)
        seed = 300 + p_idx * 41
        for mask in range(16):
            conn_t = bool(mask & 1)
            conn_r = bool(mask & 2)
            conn_b = bool(mask & 4)
            conn_l = bool(mask & 8)

            tile = Image.new("RGBA", (32, 32), CLEAR)
            px = tile.load()
            for y in range(32):
                for x in range(32):
                    # Recorte leve nos cantos abertos para aspecto organico/arredondado
                    in_tl = (x < 3 and y < 3) and not (conn_t or conn_l)
                    in_tr = (x > 28 and y < 3) and not (conn_t or conn_r)
                    in_bl = (x < 3 and y > 28) and not (conn_b or conn_l)
                    in_br = (x > 28 and y > 28) and not (conn_b or conn_r)
                    if in_tl or in_tr or in_bl or in_br:
                        continue

                    ed_t = (not conn_t) and y == 0
                    ed_l = (not conn_l) and x == 0
                    ed_r = (not conn_r) and x == 31
                    ed_b = (not conn_b) and y >= 29

                    if ed_t or ed_l or ed_r or (not conn_b and y == 31):
                        px[x, y] = OUTLINE
                    elif not conn_b and y >= 27:
                        # Borda inferior 2.5D escura
                        px[x, y] = pal["wall_dark"] if (x % 8 == 0 or y == 30) else pal["ruin_side"]
                    elif (not conn_t and y <= 2) or (not conn_l and x <= 2):
                        # Chanfro de luz superior-esquerdo Gungeon
                        px[x, y] = pal["ruin_hi"]
                    elif (not conn_r and x >= 29):
                        px[x, y] = pal["ruin_side"]
                    else:
                        # Padrao de lajes antigas com sulcos e rebites
                        gx = x % 16
                        gy = y % 16
                        if gx == 0 or gy == 0:
                            px[x, y] = pal["ruin_side"]
                        elif (gx == 1 or gy == 1) and hash2d(x, y, seed) % 3 == 0:
                            px[x, y] = pal["ruin_hi"]
                        elif hash2d(x // 16, y // 16, seed + mask) % 7 == 0 and gx in (3, 12) and gy in (3, 12):
                            px[x, y] = pal["trim"]
                        else:
                            px[x, y] = pal["ruin_top"]

            # Circuito / glifo sutil no centro em lajes bem conectadas
            if conn_t and conn_b and conn_l and conn_r and (mask % 2 == 1):
                for k in range(13, 19):
                    px[k, 15] = pal["floor_grout"]
                px[15, 15] = pal["vein"]
                px[16, 15] = pal["vein"]

            col, row = mask % 4, mask // 4
            sheet.paste(tile, (col * 32, row * 32))
        sheet.save(pt_dir / f"{name}_terrain_32x32.png")


def make_gungeon_pillars() -> None:
    """Gera pilares/obstaculos 2.5D estilo Gungeon (128x64: 4 planetas x 2 variantes de 32x32)."""
    out_dir = ROOT / "assets/environment/planet_tiles"
    sheet = Image.new("RGBA", (128, 64), CLEAR)

    for s_idx, name in enumerate(("mars", "jupiter", "neptune", "nexo")):
        pal = PLANET_THEMES[name]
        for var in range(2):
            tile = Image.new("RGBA", (32, 32), CLEAR)
            d = ImageDraw.Draw(tile)
            # Sombra inferior sutil
            d.rectangle([2, 26, 29, 31], fill=SHADOW_FLOOR)
            # Topo iluminado (rows 2..16)
            d.rounded_rectangle([2, 2, 29, 17], radius=4, fill=pal["rim_mid"], outline=OUTLINE)
            d.rounded_rectangle([4, 4, 27, 15], radius=3, fill=pal["ruin_top"])
            d.line([(5, 4), (25, 4)], fill=pal["rim_top"], width=1)
            d.line([(4, 5), (4, 14)], fill=pal["rim_top"], width=1)

            # Face frontal 2.5D rebaixada (rows 17..28)
            d.rectangle([2, 16, 29, 28], fill=pal["wall_front"], outline=OUTLINE)
            d.line([(3, 27), (28, 27)], fill=pal["wall_dark"], width=1)
            for bx in (9, 16, 23):
                d.line([(bx, 17), (bx, 26)], fill=pal["wall_dark"], width=1)

            if var == 0:
                # Variante 0: monolito com glifo steampunk/alienigena brilhante e faixas de latao
                d.rectangle([12, 6, 19, 12], fill=pal["wall_dark"], outline=OUTLINE)
                d.rectangle([14, 8, 17, 10], fill=pal["vein"])
                d.point([(15, 8)], fill=CYAN_CORE)
                d.rectangle([6, 18, 9, 24], fill=pal["trim"])
                d.rectangle([22, 18, 25, 24], fill=pal["trim"])
            else:
                # Variante 1: pilar chanfrado com rachadura, tubo lateral e rebites
                d.line([(8, 6), (13, 11), (11, 14)], fill=pal["wall_dark"], width=1)
                d.rectangle([18, 7, 24, 13], fill=pal["trim"], outline=OUTLINE)
                d.rectangle([20, 9, 22, 11], fill=pal["vein"])
                d.line([(13, 19), (16, 23), (14, 26)], fill=OUTLINE, width=1)
                d.point([(5, 19), (26, 19), (5, 25), (26, 25)], fill=pal["trim"])

            sheet.paste(tile, (s_idx * 32, var * 32))

    sheet.save(out_dir / "gungeon_pillars_32x32.png")


def make_gungeon_decor_props() -> None:
    """Gera 20 props decorativos 32x32 estilo Enter the Gungeon (5x4 = 160x128)."""
    out_dir = ROOT / "assets/environment/planet_tiles"
    sheet = Image.new("RGBA", (160, 128), CLEAR)

    def place(col: int, row: int, draw_fn) -> None:
        t = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(t)
        draw_fn(d, t)
        t = add_outline(t, OUTLINE)
        sheet.paste(t, (col * 32, row * 32))

    # Row 0: Cogumelos bioluminescentes Gungeon (sombra no chao + caule + chapeu com manchas claras)
    def shroom_blue(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([7, 24, 24, 29], fill=SHADOW_FLOOR)
        d.rectangle([13, 17, 18, 27], fill=ICE_BLUE)
        d.rectangle([16, 17, 18, 27], fill=COBALT)
        d.ellipse([6, 7, 25, 20], fill=CYAN_DARK)
        d.ellipse([7, 6, 24, 17], fill=CYAN)
        d.ellipse([10, 8, 21, 14], fill=CYAN_GLOW)
        d.point([(12, 10), (17, 9), (20, 12)], fill=CYAN_CORE)

    def shroom_copper(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([7, 24, 24, 29], fill=SHADOW_FLOOR)
        d.rectangle([13, 18, 18, 27], fill=BRASS_HI)
        d.ellipse([7, 9, 24, 20], fill=BRASS_DARK)
        d.ellipse([8, 8, 23, 17], fill=BRASS_MID)
        d.rectangle([11, 11, 14, 13], fill=CYAN_GLOW)
        d.rectangle([17, 10, 20, 12], fill=CYAN)

    def shroom_trio(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([4, 24, 27, 29], fill=SHADOW_FLOOR)
        for cx, top_y, rad, col in ((8, 17, 4, CYAN), (16, 11, 6, CYAN_GLOW), (24, 18, 4, NEPT_MINT)):
            d.rectangle([cx - 1, top_y + 3, cx + 1, 26], fill=ICE_BLUE)
            d.ellipse([cx - rad, top_y - 2, cx + rad, top_y + 4], fill=col)
            d.point([(cx - 1, top_y)], fill=CYAN_CORE)

    def shroom_giant(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([5, 24, 26, 30], fill=SHADOW_FLOOR)
        d.rectangle([11, 15, 20, 28], fill=AZURE)
        d.rectangle([16, 15, 20, 28], fill=COBALT_DARK)
        d.ellipse([4, 4, 27, 18], fill=COBALT)
        d.ellipse([5, 3, 26, 15], fill=CYAN)
        d.ellipse([8, 5, 22, 12], fill=CYAN_GLOW)
        d.ellipse([10, 6, 14, 9], fill=CYAN_CORE)
        d.point([(20, 8), (22, 11), (6, 20), (26, 19)], fill=CYAN_CORE)

    def shroom_crystal(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([7, 24, 24, 29], fill=SHADOW_FLOOR)
        d.rectangle([13, 17, 18, 27], fill=COBALT)
        d.polygon([(7, 16), (11, 7), (20, 7), (24, 16)], fill=NEXO_VIOLET)
        d.polygon([(9, 14), (12, 8), (19, 8), (22, 14)], fill=NEXO_PINK)
        d.point([(13, 10), (16, 9)], fill=CYAN_CORE)

    # Row 1: Steampunk / Ruinas Antigas
    def gear_brass(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([5, 24, 26, 29], fill=SHADOW_FLOOR)
        d.ellipse([6, 7, 25, 26], fill=BRASS_DARK)
        d.ellipse([7, 6, 24, 23], fill=BRASS_MID)
        for tx, ty in ((14, 3), (14, 24), (3, 13), (24, 13), (6, 6), (22, 6), (6, 21), (22, 21)):
            d.rectangle([tx, ty, tx + 3, ty + 3], fill=BRASS_HI)
        d.ellipse([11, 10, 20, 19], fill=COBALT_DARK)
        d.ellipse([13, 12, 18, 17], fill=CYAN_GLOW)

    def steam_pipe(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([6, 25, 25, 30], fill=SHADOW_FLOOR)
        d.rectangle([7, 15, 24, 24], fill=COBALT_DARK)
        d.rectangle([8, 16, 23, 21], fill=AZURE)
        d.rectangle([12, 8, 19, 26], fill=COBALT)
        d.rectangle([11, 6, 20, 9], fill=BRASS_HI)
        d.rectangle([14, 12, 17, 14], fill=CYAN_GLOW)

    def obelisk(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([7, 25, 24, 30], fill=SHADOW_FLOOR)
        d.polygon([(16, 3), (22, 9), (22, 27), (10, 27), (10, 9)], fill=COBALT_DARK)
        d.polygon([(16, 4), (20, 9), (19, 25), (12, 25), (12, 9)], fill=AZURE)
        d.rectangle([14, 11, 17, 21], fill=CYAN_GLOW)
        d.point([(15, 13), (16, 17)], fill=CYAN_CORE)
        d.rectangle([9, 24, 22, 28], fill=BRASS_MID)

    def broken_pillar(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([6, 24, 25, 29], fill=SHADOW_FLOOR)
        d.rectangle([9, 13, 22, 27], fill=COBALT_DARK)
        d.rectangle([10, 12, 21, 19], fill=AZURE)
        d.polygon([(10, 12), (14, 9), (18, 13), (21, 10), (21, 15), (10, 15)], fill=ICE_BLUE)
        d.line([(13, 18), (16, 23)], fill=INDIGO_DEEP, width=1)
        d.rectangle([8, 24, 23, 28], fill=BRASS)

    def lamp_post(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([10, 26, 21, 30], fill=SHADOW_FLOOR)
        d.rectangle([14, 12, 17, 28], fill=BRASS_DARK)
        d.rectangle([15, 12, 16, 27], fill=BRASS_MID)
        d.rectangle([10, 5, 21, 13], fill=BRASS_HI)
        d.rectangle([12, 7, 19, 12], fill=CYAN_GLOW)
        d.rectangle([14, 8, 17, 11], fill=CYAN_CORE)
        d.rectangle([12, 26, 19, 29], fill=COBALT)

    # Row 2: Props Gungeon 2.5D
    def supply_crate(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([5, 25, 26, 30], fill=SHADOW_FLOOR)
        d.rectangle([6, 7, 25, 16], fill=AZURE)
        d.rectangle([6, 16, 25, 27], fill=COBALT_DARK)
        d.rectangle([8, 9, 23, 14], fill=ICE_BLUE)
        d.rectangle([6, 14, 25, 17], fill=BRASS_HI)
        d.line([(8, 19), (23, 25)], fill=BRASS_MID, width=2)
        d.rectangle([14, 15, 17, 18], fill=CYAN_GLOW)

    def floor_vent(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.rectangle([6, 7, 25, 26], fill=COBALT_DARK)
        d.rectangle([8, 9, 23, 24], fill=INDIGO_DEEP)
        for yy in (11, 15, 19, 22):
            d.rectangle([9, yy, 22, yy + 1], fill=AZURE)
        d.rectangle([6, 7, 9, 9], fill=BRASS_HI)
        d.rectangle([22, 7, 25, 9], fill=BRASS_HI)
        d.point([(12, 13), (18, 17), (15, 21)], fill=CYAN_GLOW)

    def alien_moss(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([5, 10, 26, 26], fill=CYAN_DARK)
        d.ellipse([7, 12, 23, 24], fill=NEPT_MINT)
        d.ellipse([10, 14, 19, 21], fill=CYAN_GLOW)
        d.point([(9, 14), (21, 18), (15, 12)], fill=CYAN_CORE)

    def crystal_cluster(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([6, 24, 25, 29], fill=SHADOW_FLOOR)
        d.polygon([(8, 25), (10, 12), (14, 25)], fill=CYAN_DARK)
        d.polygon([(13, 26), (16, 5), (20, 26)], fill=CYAN_GLOW)
        d.polygon([(19, 25), (23, 11), (25, 25)], fill=AZURE)
        d.line([(16, 7), (16, 20)], fill=CYAN_CORE, width=1)

    def rune_slab(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([5, 25, 26, 30], fill=SHADOW_FLOOR)
        d.polygon([(6, 10), (24, 9), (26, 25), (7, 26)], fill=COBALT)
        d.polygon([(8, 11), (22, 10), (23, 22), (9, 23)], fill=AZURE)
        d.rectangle([12, 13, 19, 19], fill=CYAN_DARK)
        d.point([(14, 15), (17, 15), (15, 17), (16, 17)], fill=CYAN_GLOW)

    # Row 3: Luzes & Reliquias de civilizacao antiga
    def brazier(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([6, 25, 25, 30], fill=SHADOW_FLOOR)
        d.polygon([(9, 16), (22, 16), (20, 26), (11, 26)], fill=BRASS_DARK)
        d.rectangle([8, 14, 23, 18], fill=BRASS_HI)
        d.polygon([(11, 14), (16, 4), (20, 14)], fill=CORAL_RED)
        d.polygon([(13, 14), (16, 7), (18, 14)], fill=BRASS_HI)
        d.point([(16, 10), (15, 12)], fill=CYAN_CORE)

    def beacon_prop(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([9, 25, 22, 30], fill=SHADOW_FLOOR)
        d.rectangle([12, 22, 19, 27], fill=COBALT)
        d.rectangle([14, 10, 17, 23], fill=BRASS_MID)
        d.ellipse([11, 5, 20, 13], fill=CYAN_GLOW)
        d.ellipse([13, 7, 18, 11], fill=CYAN_CORE)

    def ancient_helmet(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([7, 23, 24, 28], fill=SHADOW_FLOOR)
        d.ellipse([8, 11, 23, 24], fill=COBALT_DARK)
        d.ellipse([9, 10, 21, 20], fill=AZURE)
        d.rectangle([11, 15, 20, 19], fill=INDIGO_DEEP)
        d.point([(14, 17), (17, 17)], fill=CYAN_DARK)
        d.rectangle([9, 21, 21, 23], fill=BRASS_MID)

    def broken_terminal(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([6, 25, 25, 30], fill=SHADOW_FLOOR)
        d.rectangle([8, 8, 23, 27], fill=COBALT)
        d.rectangle([10, 10, 21, 17], fill=INDIGO_DEEP)
        d.line([(11, 12), (16, 15), (19, 11)], fill=CYAN_GLOW, width=1)
        d.rectangle([10, 19, 21, 24], fill=BRASS_MID)

    def ground_lantern(d: ImageDraw.Draw, _t: Image.Image) -> None:
        d.ellipse([8, 24, 23, 29], fill=SHADOW_FLOOR)
        d.rectangle([10, 11, 21, 25], fill=BRASS_DARK)
        d.rectangle([11, 10, 20, 13], fill=BRASS_HI)
        d.rectangle([11, 22, 20, 25], fill=BRASS_MID)
        d.rectangle([12, 13, 19, 22], fill=BRASS_HI)
        d.rectangle([14, 15, 17, 20], fill=CYAN_CORE)

    grid = [
        [shroom_blue, shroom_copper, shroom_trio, shroom_giant, shroom_crystal],
        [gear_brass, steam_pipe, obelisk, broken_pillar, lamp_post],
        [supply_crate, floor_vent, alien_moss, crystal_cluster, rune_slab],
        [brazier, beacon_prop, ancient_helmet, broken_terminal, ground_lantern],
    ]
    for r, row_fns in enumerate(grid):
        for c, fn in enumerate(row_fns):
            place(c, r, fn)
    sheet.save(out_dir / "decor_props_32x32.png")


def make_gungeon_weapons() -> None:
    """Refaz armas 32x32 estilo Enter the Gungeon (apontando para a direita, chunky + latao/ciano)."""
    w_dir = ROOT / "assets/weapons"
    w_dir.mkdir(parents=True, exist_ok=True)

    def save_weapon(name: str, fn) -> None:
        im = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(im)
        fn(d)
        add_outline(im, OUTLINE).save(w_dir / f"{name}_32x32.png")

    def draw_shotgun(d: ImageDraw.Draw) -> None:
        # Coronha de latao/madeira steampunk + cano duplo robusto + bobina ciano
        d.polygon([(3, 18), (9, 14), (11, 19), (5, 24)], fill=BRASS_DARK)
        d.rectangle([9, 13, 17, 19], fill=COBALT)
        d.rectangle([10, 14, 16, 17], fill=AZURE)
        d.rectangle([16, 12, 28, 17], fill=ICE_BLUE)
        d.rectangle([17, 15, 28, 17], fill=COBALT_DARK)
        d.rectangle([17, 18, 25, 21], fill=BRASS_MID)  # bomba/pump de latao
        d.rectangle([19, 13, 21, 15], fill=CYAN_GLOW)
        d.rectangle([26, 12, 28, 17], fill=BRASS_HI)   # boca do cano

    def draw_rifle(d: ImageDraw.Draw) -> None:
        # Rifle longo de precisao azul steampunk com mira telescópica ciano
        d.polygon([(2, 17), (8, 14), (9, 19), (4, 22)], fill=BRASS)
        d.rectangle([8, 13, 21, 18], fill=COBALT)
        d.rectangle([9, 14, 20, 16], fill=AZURE)
        d.rectangle([12, 9, 19, 12], fill=BRASS_MID)   # luneta
        d.point([(13, 10), (18, 10)], fill=CYAN_CORE)
        d.rectangle([20, 14, 30, 17], fill=ICE_BLUE)
        d.rectangle([14, 18, 17, 23], fill=BRASS_DARK) # carregador
        d.rectangle([23, 14, 26, 16], fill=CYAN_GLOW)

    def draw_smg(d: ImageDraw.Draw) -> None:
        # Submetralhadora compacta e agressiva estilo Gungeon
        d.rectangle([6, 15, 10, 23], fill=BRASS_DARK)
        d.rectangle([7, 12, 21, 18], fill=COBALT)
        d.rectangle([8, 13, 20, 15], fill=ICE_BLUE)
        d.rectangle([14, 18, 17, 25], fill=COBALT_DARK)
        d.rectangle([21, 13, 27, 17], fill=BRASS_MID)
        d.rectangle([11, 14, 14, 16], fill=CYAN_GLOW)
        d.rectangle([25, 13, 27, 17], fill=CYAN_CORE)

    def draw_machinegun(d: ImageDraw.Draw) -> None:
        # Metralhadora giratoria pesada com tambor de energia azul e canos múltiplos
        d.rectangle([4, 13, 14, 21], fill=COBALT_DARK)
        d.rectangle([5, 14, 13, 19], fill=AZURE)
        d.ellipse([9, 18, 16, 25], fill=BRASS_MID)   # tambor de municao
        d.ellipse([11, 20, 14, 23], fill=CYAN_GLOW)
        d.rectangle([14, 12, 29, 15], fill=ICE_BLUE)
        d.rectangle([14, 16, 29, 19], fill=COBALT)
        d.rectangle([14, 20, 27, 22], fill=BRASS_DARK)
        d.rectangle([20, 12, 22, 22], fill=BRASS_HI)  # abracadeira

    def draw_melee(d: ImageDraw.Draw) -> None:
        # Chave-espada de plasma steampunk apontando em diagonal/direita
        d.rectangle([4, 14, 9, 19], fill=BRASS_MID)   # pomo
        d.rectangle([9, 15, 14, 18], fill=BRASS_DARK)
        d.rectangle([13, 11, 16, 22], fill=BRASS_HI)  # guarda
        d.polygon([(16, 13), (28, 14), (30, 16), (28, 19), (16, 19)], fill=ICE_BLUE)
        d.rectangle([17, 15, 27, 17], fill=CYAN_GLOW)
        d.point([(28, 16), (22, 16)], fill=CYAN_CORE)

    for wname, fn in (
        ("shotgun", draw_shotgun),
        ("rifle", draw_rifle),
        ("smg", draw_smg),
        ("machinegun", draw_machinegun),
        ("melee", draw_melee),
    ):
        save_weapon(wname, fn)


def make_gungeon_items() -> None:
    """Refaz os 7 consumiveis/itens 32x32 no estilo Enter the Gungeon."""
    it_dir = ROOT / "assets/items"
    it_dir.mkdir(parents=True, exist_ok=True)

    def save_item(name: str, fn) -> None:
        im = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(im)
        fn(d)
        add_outline(im, OUTLINE).save(it_dir / f"{name}_32x32.png")

    def medkit(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 24, 26, 28], fill=SHADOW_FLOOR)
        d.rectangle([11, 5, 20, 9], fill=BRASS_MID)
        d.rectangle([5, 8, 26, 25], fill=ICE_BLUE)
        d.rectangle([5, 21, 26, 25], fill=COBALT)
        d.rectangle([14, 11, 17, 20], fill=CORAL_RED)
        d.rectangle([11, 14, 20, 17], fill=CORAL_RED)
        d.point([(15, 12), (12, 15)], fill=CORAL_HI)

    def shield(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 25, 25, 29], fill=SHADOW_FLOOR)
        d.polygon([(6, 6), (25, 6), (24, 18), (16, 26), (7, 18)], fill=BRASS_MID)
        d.polygon([(8, 8), (23, 8), (22, 17), (16, 24), (9, 17)], fill=AZURE)
        d.polygon([(11, 10), (20, 10), (19, 16), (16, 21), (12, 16)], fill=CYAN_GLOW)
        d.point([(13, 12), (14, 12)], fill=CYAN_CORE)

    def overdrive(d: ImageDraw.Draw) -> None:
        d.ellipse([7, 25, 24, 29], fill=SHADOW_FLOOR)
        d.rectangle([10, 5, 21, 8], fill=BRASS_HI)
        d.rectangle([9, 8, 22, 25], fill=COBALT)
        d.rectangle([11, 10, 20, 23], fill=CYAN_DARK)
        d.polygon([(17, 9), (12, 16), (16, 16), (14, 23), (20, 15), (16, 15)], fill=CYAN_CORE)

    def bomb(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 24, 25, 29], fill=SHADOW_FLOOR)
        d.ellipse([6, 9, 25, 26], fill=COBALT_DARK)
        d.ellipse([8, 10, 20, 20], fill=AZURE)
        d.rectangle([13, 6, 18, 10], fill=BRASS_MID)
        d.line([(16, 6), (20, 3), (23, 5)], fill=BRASS_HI, width=1)
        d.ellipse([21, 3, 25, 7], fill=CORAL_HI)
        d.point([(23, 5), (12, 13)], fill=CYAN_CORE)

    def mine(d: ImageDraw.Draw) -> None:
        d.ellipse([4, 23, 27, 28], fill=SHADOW_FLOOR)
        d.ellipse([5, 13, 26, 25], fill=COBALT)
        d.ellipse([7, 14, 24, 22], fill=AZURE)
        d.rectangle([12, 11, 19, 15], fill=CORAL_RED)
        d.point([(15, 12), (16, 12)], fill=CORAL_HI)
        for sx in (6, 15, 24):
            d.rectangle([sx, 18, sx + 1, 20], fill=BRASS_HI)

    def turret(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 24, 26, 29], fill=SHADOW_FLOOR)
        d.polygon([(7, 26), (12, 17), (19, 17), (24, 26)], fill=BRASS_DARK)
        d.rectangle([9, 9, 20, 18], fill=AZURE)
        d.rectangle([19, 11, 28, 15], fill=ICE_BLUE)
        d.rectangle([12, 11, 16, 15], fill=CYAN_GLOW)
        d.point([(13, 12), (26, 12)], fill=CYAN_CORE)

    def beacon(d: ImageDraw.Draw) -> None:
        d.ellipse([7, 25, 24, 29], fill=SHADOW_FLOOR)
        d.rectangle([9, 21, 22, 26], fill=BRASS_MID)
        d.rectangle([13, 11, 18, 21], fill=AZURE)
        d.ellipse([11, 4, 20, 13], fill=CYAN_GLOW)
        d.ellipse([13, 6, 18, 11], fill=CYAN_CORE)

    for name, fn in (
        ("medkit", medkit),
        ("shield", shield),
        ("overdrive", overdrive),
        ("bomb", bomb),
        ("mine", mine),
        ("turret", turret),
        ("beacon", beacon),
    ):
        save_item(name, fn)


def make_gungeon_vehicles_and_particles() -> None:
    """Refaz rover.png (64x32), rocket.png (64x32) e particles.png (64x64) estilo Gungeon."""
    opt_dir = ROOT / "assets/optimized"
    opt_dir.mkdir(parents=True, exist_ok=True)

    # Rover 64x32 (2 quadros de 32x32)
    rover_sheet = Image.new("RGBA", (64, 32), CLEAR)
    for frame in range(2):
        im = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(im)
        bob = 0 if frame == 0 else -1
        d.ellipse([3, 25, 28, 29], fill=SHADOW_FLOOR)
        # Rodas com garras
        for wx in (5, 19):
            d.ellipse([wx, 20, wx + 7, 27], fill=COBALT_DARK)
            d.ellipse([wx + 2, 22, wx + 5, 25], fill=BRASS_MID if frame == 0 else BRASS_HI)
        # Chassi blindado azul + faixa latao + cabine ciano
        d.rectangle([4, 12 + bob, 27, 22 + bob], fill=COBALT)
        d.rectangle([6, 13 + bob, 25, 18 + bob], fill=AZURE)
        d.rectangle([5, 19 + bob, 26, 21 + bob], fill=BRASS_MID)
        d.polygon([(8, 12 + bob), (12, 7 + bob), (22, 7 + bob), (25, 12 + bob)], fill=ICE_BLUE)
        d.rectangle([13, 8 + bob, 21, 11 + bob], fill=CYAN_GLOW)
        d.point([(15, 9 + bob), (16, 9 + bob)], fill=CYAN_CORE)
        # Antena traseira
        d.line([(7, 12 + bob), (7, 5 + bob)], fill=BRASS_HI, width=1)
        d.point([(7, 4 + bob)], fill=CYAN_CORE if frame == 1 else CYAN)
        rover_sheet.paste(add_outline(im, OUTLINE), (frame * 32, 0))
    rover_sheet.save(opt_dir / "rover.png")

    # Rocket 64x32 (2 quadros de 32x32; station_v2_decor recorta topo y=0..23)
    rocket_sheet = Image.new("RGBA", (64, 32), CLEAR)
    for frame in range(2):
        im = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(im)
        # Aletas laterais
        d.polygon([(7, 18), (11, 13), (11, 22), (6, 23)], fill=BRASS_MID)
        d.polygon([(24, 18), (20, 13), (20, 22), (25, 23)], fill=BRASS_MID)
        # Fuselagem azul/prata
        d.polygon([(16, 2), (21, 9), (21, 22), (10, 22), (10, 9)], fill=AZURE)
        d.polygon([(16, 3), (19, 9), (18, 21), (12, 21), (12, 9)], fill=ICE_BLUE)
        # Nariz e cinta de latao
        d.polygon([(16, 2), (19, 7), (12, 7)], fill=CORAL_RED)
        d.rectangle([11, 19, 20, 21], fill=BRASS_HI)
        # Vigia ciano brilhante
        d.ellipse([13, 10, 18, 15], fill=COBALT_DARK)
        d.ellipse([14, 11, 17, 14], fill=CYAN_GLOW)
        d.point([(15, 11)], fill=CYAN_CORE)
        # Chama do propulsor abaixo de y=23 (oculta na bancada estatica da estacao, animada em voo)
        flame_h = 28 if frame == 0 else 30
        d.polygon([(12, 23), (19, 23), (16, flame_h)], fill=CORAL_RED if frame == 0 else BRASS_HI)
        d.polygon([(14, 23), (17, 23), (16, flame_h - 2)], fill=CYAN_CORE)
        rocket_sheet.paste(add_outline(im, OUTLINE), (frame * 32, 0))
    rocket_sheet.save(opt_dir / "rocket.png")

    # Particulas 64x64 (4x4 frames de 16x16 estilo Enter the Gungeon / Aseprite VFX)
    p_sheet = Image.new("RGBA", (64, 64), CLEAR)
    for frame in range(4):
        # Row 0: Starburst / faisca de impacto
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.polygon([(8, 1), (10, 6), (14, 8), (10, 10), (8, 14), (6, 10), (1, 8), (6, 6)], fill=CYAN_CORE)
        elif frame == 1:
            d.polygon([(8, 2), (9, 7), (13, 8), (9, 9), (8, 13), (7, 9), (2, 8), (7, 7)], fill=CYAN_GLOW)
        elif frame == 2:
            d.point([(8, 3), (8, 12), (3, 8), (12, 8), (5, 5), (10, 10)], fill=CYAN)
        else:
            d.point([(8, 4), (4, 9), (11, 7)], fill=AZURE)
        p_sheet.paste(t, (frame * 16, 0))

        # Row 1: Fumaca Gungeon com contorno e erosao oca
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.ellipse([3, 3, 12, 12], fill=ICE_BLUE, outline=COBALT)
            d.ellipse([5, 5, 10, 10], fill=CYAN_CORE)
        elif frame == 1:
            d.ellipse([2, 2, 13, 13], fill=AZURE, outline=COBALT_DARK)
            d.ellipse([5, 5, 10, 10], fill=CLEAR)
        elif frame == 2:
            d.arc([3, 3, 12, 12], 20, 260, fill=ICE_BLUE)
            d.point([(11, 11), (4, 4)], fill=CYAN)
        else:
            d.point([(3, 6), (12, 9), (7, 2)], fill=COBALT)
        p_sheet.paste(t, (frame * 16, 16))

        # Row 2: Anel de energia de dash / choque
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        r = 2 + frame
        d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], outline=CYAN_GLOW if frame < 2 else AZURE, width=1)
        if frame == 0:
            d.ellipse([6, 6, 10, 10], fill=CYAN_CORE)
        p_sheet.paste(t, (frame * 16, 32))

        # Row 3: Explosao plasma azul + brasa dourada (tambem usada na cauda do foguete)
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.ellipse([2, 2, 13, 13], fill=BRASS_HI, outline=CORAL_RED)
            d.ellipse([5, 5, 10, 10], fill=CYAN_CORE)
        elif frame == 1:
            d.ellipse([3, 3, 12, 12], fill=CORAL_RED, outline=BRASS_MID)
            d.ellipse([5, 6, 9, 10], fill=CYAN_GLOW)
        elif frame == 2:
            d.point([(4, 4), (11, 5), (5, 11), (11, 11), (8, 3), (8, 12)], fill=BRASS_HI)
        else:
            d.point([(3, 5), (12, 10), (7, 13)], fill=COBALT)
        p_sheet.paste(t, (frame * 16, 48))

    p_sheet.save(opt_dir / "particles.png")


def make_gungeon_steampunk_astronaut_48x48() -> None:
    """Refaz a skin Steampunk 48x48 com silhueta Gungeon (cabeca expressiva, capa e ombreiras)."""
    out_dir = ROOT / "assets/actors/steampunk_astronaut"
    out_dir.mkdir(parents=True, exist_ok=True)

    def draw_suit(bob_y: int, lean_x: int, leg_l: int, leg_r: int, arm_swing: int, visor_bright: bool, cloak_flare: bool) -> Image.Image:
        im = Image.new("RGBA", (48, 48), CLEAR)
        d = ImageDraw.Draw(im)

        # Sombra oval no chao (ancorada)
        d.ellipse([14, 40, 33, 45], fill=SHADOW_FLOOR)

        # Capa azul-petroleo com balanco fluindo atras
        cx = 10 + lean_x - (3 if cloak_flare else 1)
        cy = 20 + bob_y
        d.polygon([(cx + 6, cy), (cx + 12, cy), (cx + 7, cy + 19), (cx - 1, cy + 17)], fill=COBALT_DARK)
        d.line([(cx + 5, cy + 2), (cx + 1, cy + 16)], fill=AZURE, width=1)

        # Mochila steampunk com manometro ciano
        d.rectangle([10 + lean_x, 19 + bob_y, 17 + lean_x, 32 + bob_y], fill=BRASS_DARK)
        d.rectangle([11 + lean_x, 20 + bob_y, 15 + lean_x, 30 + bob_y], fill=BRASS_MID)
        d.ellipse([11 + lean_x, 22 + bob_y, 15 + lean_x, 26 + bob_y], fill=CYAN_GLOW if visor_bright else CYAN)

        # Pernas chunky e botas com bico de latao
        lx = 17 + lean_x + leg_l
        rx = 25 + lean_x + leg_r
        ly = 33 + (0 if leg_l == 0 else -1)
        ry = 33 + (0 if leg_r == 0 else -1)
        d.rectangle([lx, ly, lx + 5, 41], fill=COBALT_DARK)
        d.rectangle([lx, 39, lx + 6, 42], fill=BRASS_MID)
        d.rectangle([rx, ry, rx + 5, 41], fill=COBALT)
        d.rectangle([rx, 39, rx + 6, 42], fill=BRASS_HI)

        # Tronco curto estilo Gungeon + ombreiras de latao
        tx = 16 + lean_x
        ty = 22 + bob_y
        d.rectangle([tx, ty, tx + 15, ty + 12], fill=COBALT)
        d.rectangle([tx + 2, ty + 1, tx + 13, ty + 9], fill=AZURE)
        d.rectangle([tx + 1, ty + 9, tx + 14, ty + 11], fill=BRASS_MID)
        d.rectangle([tx - 1, ty, tx + 3, ty + 4], fill=BRASS_HI)  # ombreira esq
        d.rectangle([tx + 13, ty, tx + 16, ty + 4], fill=BRASS_HI)  # ombreira dir
        d.rectangle([tx + 6, ty + 3, tx + 10, ty + 7], fill=CYAN_GLOW)
        d.point([(tx + 8, ty + 4)], fill=CYAN_CORE)

        # Capacete grande e expressivo (estilo Enter the Gungeon)
        hx = 13 + lean_x
        hy = 5 + bob_y
        d.ellipse([hx, hy, hx + 21, hy + 18], fill=AZURE)
        d.ellipse([hx + 2, hy + 1, hx + 19, hy + 13], fill=ICE_BLUE)
        d.rectangle([hx + 3, hy + 15, hx + 18, hy + 18], fill=BRASS_HI)  # colar de latao
        # Antena lateral
        d.rectangle([hx + 1, hy + 1, hx + 2, hy + 7], fill=BRASS_MID)
        d.point([(hx + 1, hy)], fill=CYAN_CORE if visor_bright else CYAN)
        # Visor amplo azulado
        d.rectangle([hx + 6, hy + 6, hx + 19, hy + 14], fill=INDIGO_MID)
        d.rectangle([hx + 7, hy + 7, hx + 18, hy + 13], fill=CYAN if visor_bright else CYAN_DARK)
        d.rectangle([hx + 9, hy + 8, hx + 16, hy + 10], fill=CYAN_GLOW)
        d.point([(hx + 10, hy + 8), (hx + 11, hy + 8)], fill=CYAN_CORE)

        # Braco frontal animado
        ax = 21 + lean_x + arm_swing
        ay = 24 + bob_y
        d.rectangle([ax, ay, ax + 5, ay + 7], fill=ICE_BLUE)
        d.rectangle([ax + 1, ay + 5, ax + 5, ay + 8], fill=BRASS_HI)

        return add_outline(im, OUTLINE)

    for i, (by, vb, flare) in enumerate([(0, False, False), (0, True, False), (1, True, True), (0, False, False)]):
        draw_suit(by, 0, 0, 0, 0, vb, flare).save(out_dir / f"idle_{i}.png")

    walk_poses = [
        (-1, 1, -3, 3, 2, True, True),
        (1, 1, -2, 2, 1, True, False),
        (0, 1, 0, 0, 0, False, False),
        (-2, 1, 3, -3, -2, True, True),
        (-1, 1, 4, -2, -3, True, False),
        (1, 1, 2, -1, -1, False, False),
        (0, 1, 0, 1, 1, False, True),
        (-2, 1, -2, 3, 2, True, False),
    ]
    for i, pose in enumerate(walk_poses):
        draw_suit(*pose).save(out_dir / f"walk_{i}.png")


if __name__ == "__main__":
    make_dual_grid_tilesheets()
    make_gungeon_terrain_sheets()
    make_gungeon_pillars()
    make_gungeon_decor_props()
    make_gungeon_weapons()
    make_gungeon_items()
    make_gungeon_vehicles_and_particles()
    make_gungeon_steampunk_astronaut_48x48()
    print("Gungeon-style assets generated successfully.")
