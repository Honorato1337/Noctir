#!/usr/bin/env python3
"""Gerador de assets pixel art 2.5D para Marte Experimental, Estruturas Externas e Dungeons de Esgoto.

Gera em assets/environment/expedition/:
  - ores_32x32.png (128x64): 4 variantes de cristal x 2 estados (intacto / rachado)
  - nests_64x64.png (128x128): 2 tipos (principal / opcional) x 2 quadros pulsantes
  - debris_props_48x48.png (192x96): 8 objetos/destroços jogados no mapa
  - mesa_buildings_96x96.png (384x96): 4 grandes construções industriais e rochas externas
  - sewer_entrance_64x64.png (128x64): entrada estilo bueiro/esgoto (2 quadros animados)
  - sewer_props_32x32.png (160x64): 10 props tenebrosos para o interior do esgoto
"""
from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets/environment/expedition"

CLEAR = (0, 0, 0, 0)
OUTLINE = (13, 14, 26, 255)      # #0d0e1a
SHADOW = (13, 14, 26, 130)

DARK_SLATE = (22, 26, 44, 255)
COBALT_DARK = (32, 48, 86, 255)
COBALT = (52, 78, 128, 255)
AZURE = (88, 132, 192, 255)
ICE_BLUE = (176, 222, 248, 255)

RUST_DEEP = (46, 22, 28, 255)
RUST_DARK = (78, 34, 40, 255)
RUST = (122, 52, 48, 255)
RUST_MID = (168, 76, 56, 255)
RUST_HI = (212, 114, 74, 255)

BRASS_DARK = (96, 54, 34, 255)
BRASS = (148, 94, 48, 255)
BRASS_MID = (212, 154, 84, 255)
BRASS_HI = (255, 226, 138, 255)

EMBER = (232, 82, 42, 255)
EMBER_GLOW = (255, 168, 68, 255)

CYAN_DARK = (22, 108, 136, 255)
CYAN = (68, 206, 227, 255)
CYAN_GLOW = (128, 244, 255, 255)
CYAN_CORE = (234, 255, 255, 255)

SLIME_DARK = (26, 72, 52, 255)
SLIME = (58, 142, 88, 255)
SLIME_GLOW = (122, 228, 132, 255)

AMETHYST_DARK = (76, 44, 120, 255)
AMETHYST = (148, 86, 212, 255)
AMETHYST_HI = (224, 162, 255, 255)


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


def make_ores() -> None:
    """128x64: 4 variantes x 2 estados (linha 0 intacto, linha 1 rachado)."""
    sheet = Image.new("RGBA", (128, 64), CLEAR)
    palettes = [
        (CYAN_DARK, CYAN, CYAN_GLOW, CYAN_CORE),          # 0: ferrita/ciano brilhante (igual print)
        (COBALT_DARK, AZURE, ICE_BLUE, CYAN_CORE),        # 1: quartzo/gelo
        (RUST, RUST_HI, EMBER_GLOW, BRASS_HI),            # 2: hematita/âmbar marciano
        (AMETHYST_DARK, AMETHYST, AMETHYST_HI, CYAN_CORE),# 3: nexita/prisma
    ]
    for col, (c_dark, c_mid, c_hi, c_core) in enumerate(palettes):
        for row in range(2):
            tile = Image.new("RGBA", (32, 32), CLEAR)
            d = ImageDraw.Draw(tile)
            # Sombra e base rochosa
            d.ellipse([4, 21, 27, 29], fill=SHADOW)
            d.polygon([(5, 23), (8, 18), (23, 18), (26, 23), (22, 27), (9, 27)], fill=RUST_DARK)
            d.line([(8, 19), (22, 19)], fill=RUST_MID, width=1)
            # Pontas cristalinas facetadas 2.5D
            d.polygon([(7, 21), (8, 9), (12, 12), (12, 22)], fill=c_dark)
            d.polygon([(8, 10), (10, 10), (10, 19), (8, 19)], fill=c_mid)
            d.polygon([(19, 22), (20, 8), (25, 13), (24, 22)], fill=c_mid)
            d.polygon([(20, 9), (22, 12), (22, 20), (20, 20)], fill=c_hi)
            # Cristal central alto e brilhante
            d.polygon([(11, 23), (12, 5), (16, 2), (20, 6), (19, 23)], fill=c_mid)
            d.polygon([(13, 6), (16, 3), (16, 22), (12, 22)], fill=c_hi)
            d.line([(14, 5), (14, 15)], fill=c_core, width=1)
            d.point([(15, 4), (21, 11), (9, 12)], fill=c_core)
            if row == 1:
                # Rachaduras escuras e lasca faltando
                d.line([(12, 11), (16, 14), (14, 19), (18, 21)], fill=OUTLINE, width=1)
                d.line([(20, 14), (23, 17)], fill=OUTLINE, width=1)
                d.point([(7, 25), (25, 25)], fill=c_hi)
            sheet.paste(add_outline(tile), (col * 32, row * 32))
    sheet.save(OUT_DIR / "ores_32x32.png")


def make_nests() -> None:
    """128x128: 2 tipos (col 0 principal ciano/laranja, col 1 opcional rubro) x 2 quadros."""
    sheet = Image.new("RGBA", (128, 128), CLEAR)
    for col in range(2):
        for frame in range(2):
            tile = Image.new("RGBA", (64, 64), CLEAR)
            d = ImageDraw.Draw(tile)
            p = 2 if frame == 1 else 0
            # Sombra orgânica no chão
            d.ellipse([6, 40, 57, 57], fill=SHADOW)
            # Raízes/veias rastejantes saindo da colmeia
            roots = [
                [(18, 36), (6, 46), (4, 50)],
                [(45, 36), (57, 46), (59, 50)],
                [(16, 22), (7, 15)],
                [(47, 22), (56, 15)],
            ]
            for seg in roots:
                d.line(seg, fill=RUST_DEEP, width=5)
                d.line(seg, fill=RUST_MID if col == 0 else RUST, width=2)
            # Carcaça metálica antiga engolida pela biomassa na base
            d.rectangle([12, 41, 51, 50], fill=COBALT_DARK)
            d.rectangle([14, 42, 49, 46], fill=COBALT)
            d.rectangle([17, 44, 23, 46], fill=ICE_BLUE)
            d.rectangle([40, 44, 46, 46], fill=ICE_BLUE)
            # Massa orgânica da colmeia
            d.ellipse([10, 14 - p // 2, 53, 46], fill=RUST_DEEP)
            d.ellipse([13, 17 - p // 2, 50, 43], fill=RUST_DARK)
            d.ellipse([17, 20 - p // 2, 46, 40], fill=RUST)
            # Saco de ovos pulsantes incandescentes
            eggs = [
                (17, 22 - p, 11, 13 + p),
                (29, 15 - p, 12, 15 + p),
                (39, 25 - p, 10, 12 + p),
                (23, 30, 10, 11),
                (34, 32, 9, 10),
            ]
            glow_outer = EMBER if col == 0 else RUST_MID
            glow_inner = CYAN_GLOW if (col == 0 and frame == 1) else EMBER_GLOW
            core_dot = CYAN_CORE if col == 0 else BRASS_HI
            for ex, ey, ew, eh in eggs:
                d.ellipse([ex, ey, ex + ew, ey + eh], fill=glow_outer)
                d.ellipse([ex + 2, ey + 2, ex + ew - 2, ey + eh - 3], fill=glow_inner)
                d.point([(ex + 4, ey + 3), (ex + 5, ey + 3)], fill=core_dot)
            sheet.paste(add_outline(tile), (col * 64, frame * 64))
    sheet.save(OUT_DIR / "nests_64x64.png")


def make_debris_props() -> None:
    """192x96: 4x2 props 48x48 de destroços/objetos espalhados em Marte Experimental."""
    sheet = Image.new("RGBA", (192, 96), CLEAR)

    def place(col: int, row: int, fn) -> None:
        t = Image.new("RGBA", (48, 48), CLEAR)
        d = ImageDraw.Draw(t)
        fn(d)
        sheet.paste(add_outline(t), (col * 48, row * 48))

    def rover_wreck(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 31, 43, 42], fill=SHADOW)
        d.rectangle([8, 28, 17, 36], fill=DARK_SLATE)
        d.rectangle([30, 29, 40, 37], fill=DARK_SLATE)
        d.polygon([(7, 28), (13, 18), (33, 18), (41, 26), (37, 32), (10, 32)], fill=RUST_MID)
        d.polygon([(14, 19), (30, 19), (34, 24), (12, 24)], fill=COBALT)
        d.rectangle([17, 20, 27, 23], fill=CYAN_DARK)
        d.line([(34, 19), (41, 9)], fill=BRASS_MID, width=2)
        d.point([(41, 8)], fill=EMBER_GLOW)

    def relay_wreck(d: ImageDraw.Draw) -> None:
        d.ellipse([7, 32, 41, 41], fill=SHADOW)
        d.polygon([(10, 33), (17, 24), (34, 24), (39, 34)], fill=RUST_DARK)
        d.line([(23, 27), (21, 13), (32, 6)], fill=AZURE, width=3)
        d.polygon([(27, 5), (38, 8), (36, 15), (27, 12)], fill=ICE_BLUE)
        d.rectangle([15, 29, 23, 33], fill=CYAN_GLOW)

    def habitat_scrap(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 31, 42, 41], fill=SHADOW)
        d.polygon([(7, 31), (15, 19), (34, 18), (41, 30), (35, 36), (11, 36)], fill=COBALT)
        d.rectangle([15, 22, 31, 29], fill=RUST_HI)
        d.line([(16, 22), (30, 29)], fill=RUST_DARK, width=2)
        d.rectangle([20, 30, 27, 34], fill=CYAN)

    def crate_cluster(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 32, 42, 42], fill=SHADOW)
        # Caixa traseira grande 2.5D
        d.rectangle([8, 14, 27, 24], fill=RUST_HI)
        d.rectangle([8, 24, 27, 35], fill=RUST_DARK)
        d.rectangle([10, 16, 25, 22], fill=BRASS_MID)
        # Barril frontal deitado/em pé
        d.ellipse([26, 20, 39, 27], fill=BRASS_HI)
        d.rectangle([26, 23, 39, 36], fill=COBALT)
        d.rectangle([26, 29, 39, 32], fill=CYAN)

    def broken_pipe(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 30, 42, 39], fill=SHADOW)
        d.rectangle([6, 22, 28, 30], fill=BRASS)
        d.rectangle([7, 23, 27, 25], fill=BRASS_HI)
        d.rectangle([24, 19, 30, 32], fill=BRASS_DARK)
        d.ellipse([32, 23, 41, 32], fill=COBALT_DARK)
        d.ellipse([11, 26, 17, 32], fill=SLIME_GLOW)

    def rusted_drum(d: ImageDraw.Draw) -> None:
        d.ellipse([8, 30, 40, 39], fill=SHADOW)
        d.ellipse([10, 20, 21, 35], fill=RUST_DARK)
        d.rectangle([15, 20, 35, 35], fill=RUST_MID)
        d.line([(16, 22), (34, 22)], fill=RUST_HI, width=2)
        d.ellipse([30, 20, 38, 35], fill=EMBER_GLOW)
        d.ellipse([25, 32, 37, 38], fill=SLIME)

    def steam_gen(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 32, 42, 42], fill=SHADOW)
        d.rectangle([9, 15, 38, 24], fill=AZURE)
        d.rectangle([9, 24, 38, 36], fill=COBALT_DARK)
        d.rectangle([13, 8, 20, 16], fill=BRASS_MID)
        d.rectangle([28, 9, 34, 16], fill=BRASS_DARK)
        d.rectangle([15, 26, 23, 32], fill=EMBER_GLOW)

    def basalt_boulder(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 31, 43, 41], fill=SHADOW)
        d.polygon([(8, 32), (11, 18), (22, 12), (35, 16), (40, 30), (33, 36), (14, 36)], fill=RUST_DARK)
        d.polygon([(12, 20), (22, 14), (33, 18), (30, 25), (14, 25)], fill=RUST_MID)
        d.line([(16, 16), (28, 16)], fill=RUST_HI, width=2)

    grid = [
        [rover_wreck, relay_wreck, habitat_scrap, crate_cluster],
        [broken_pipe, rusted_drum, steam_gen, basalt_boulder],
    ]
    for r, row_fns in enumerate(grid):
        for c, fn in enumerate(row_fns):
            place(c, r, fn)
    sheet.save(OUT_DIR / "debris_props_48x48.png")


def make_mesa_buildings() -> None:
    """384x96: 4 grandes estruturas industriais/rochas para a parte de FORA do mapa (igual ao print)."""
    sheet = Image.new("RGBA", (384, 96), CLEAR)

    def place(col: int, fn) -> None:
        t = Image.new("RGBA", (96, 96), CLEAR)
        d = ImageDraw.Draw(t)
        fn(d)
        sheet.paste(add_outline(t), (col * 96, 0))

    # Col 0: Silo cilíndrico enferrujado com luz quente na porta (como o print)
    def silo(d: ImageDraw.Draw) -> None:
        d.ellipse([10, 70, 86, 90], fill=SHADOW)
        # Corpo cilíndrico
        d.rectangle([16, 36, 79, 78], fill=RUST_DARK)
        d.rectangle([20, 38, 64, 76], fill=RUST)
        d.rectangle([22, 38, 42, 74], fill=RUST_MID)
        # Costuras verticais
        for sx in (34, 50, 66):
            d.line([(sx, 36), (sx, 77)], fill=RUST_DEEP, width=2)
        # Teto cônico achatado 2.5D
        d.ellipse([14, 16, 81, 46], fill=RUST_MID)
        d.ellipse([18, 18, 76, 40], fill=RUST_HI)
        d.ellipse([38, 22, 57, 32], fill=BRASS_MID)
        # Porta iluminada em âmbar quente
        d.rectangle([40, 56, 55, 78], fill=RUST_DEEP)
        d.rectangle([42, 58, 53, 77], fill=EMBER)
        d.rectangle([44, 60, 51, 75], fill=EMBER_GLOW)
        # Tubo e barris laterais
        d.rectangle([76, 44, 86, 74], fill=BRASS_DARK)
        d.rectangle([8, 64, 17, 79], fill=COBALT_DARK)
        d.rectangle([8, 62, 17, 66], fill=BRASS_MID)

    # Col 1: Galpão/cabana colonial com telhado 2 águas e janelas acesas
    def cabin(d: ImageDraw.Draw) -> None:
        d.ellipse([8, 72, 88, 90], fill=SHADOW)
        # Parede frontal
        d.rectangle([14, 46, 81, 80], fill=RUST_DARK)
        d.rectangle([16, 48, 78, 78], fill=RUST)
        # Telhado 2.5D
        d.polygon([(8, 48), (22, 22), (74, 22), (87, 48)], fill=RUST_MID)
        d.polygon([(13, 44), (24, 24), (71, 24), (82, 44)], fill=RUST_HI)
        for rx in range(20, 76, 10):
            d.line([(rx, 25), (rx - 4, 45)], fill=RUST_DARK, width=2)
        # Chaminé + fumaça leve
        d.rectangle([62, 10, 71, 27], fill=COBALT_DARK)
        d.rectangle([61, 8, 72, 12], fill=BRASS_MID)
        # Porta e janelas quentes
        d.rectangle([38, 56, 52, 79], fill=EMBER)
        d.rectangle([41, 59, 49, 77], fill=EMBER_GLOW)
        d.rectangle([20, 56, 30, 65], fill=EMBER_GLOW)
        d.rectangle([62, 56, 72, 65], fill=BRASS_HI)
        # Caixotes na frente
        d.rectangle([10, 68, 22, 81], fill=BRASS)
        d.rectangle([72, 68, 84, 81], fill=BRASS_DARK)

    # Col 2: Refinaria com tanques, tubulações e torre fumegante
    def refinery(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 72, 89, 91], fill=SHADOW)
        d.rectangle([12, 40, 62, 80], fill=RUST_DARK)
        d.rectangle([14, 42, 58, 76], fill=RUST)
        d.rectangle([16, 22, 54, 42], fill=RUST_MID)
        d.rectangle([18, 24, 52, 34], fill=RUST_HI)
        # Chaminés duplas
        for cx in (22, 38):
            d.rectangle([cx, 6, cx + 8, 24], fill=COBALT_DARK)
            d.rectangle([cx - 1, 5, cx + 9, 9], fill=BRASS_MID)
        # Tanque lateral de pressão + cano ligando
        d.ellipse([62, 36, 86, 50], fill=BRASS_MID)
        d.rectangle([62, 43, 86, 79], fill=COBALT)
        d.rectangle([54, 48, 66, 55], fill=BRASS_HI)
        # Frestas incandescentes de fornalha
        d.rectangle([24, 56, 48, 76], fill=RUST_DEEP)
        d.rectangle([27, 60, 45, 74], fill=EMBER)
        d.rectangle([30, 63, 42, 72], fill=EMBER_GLOW)

    # Col 3: Aglomerado rochoso de penhasco + barris e tubulação de borda
    def cliff_cluster(d: ImageDraw.Draw) -> None:
        d.ellipse([8, 66, 88, 90], fill=SHADOW)
        d.polygon([(10, 74), (16, 40), (34, 22), (56, 20), (74, 34), (84, 68), (70, 82), (20, 82)], fill=RUST_DEEP)
        d.polygon([(18, 52), (24, 30), (46, 22), (66, 30), (72, 54), (54, 62), (26, 62)], fill=RUST_DARK)
        d.polygon([(26, 38), (38, 24), (56, 26), (62, 42), (44, 48), (28, 46)], fill=RUST_MID)
        d.line([(34, 27), (54, 28)], fill=RUST_HI, width=2)
        # Tubo e barris na base
        d.rectangle([12, 62, 46, 70], fill=BRASS_DARK)
        d.rectangle([12, 63, 46, 65], fill=BRASS_MID)
        d.rectangle([58, 60, 70, 78], fill=RUST)
        d.rectangle([72, 64, 83, 80], fill=COBALT)

    for col, fn in enumerate((silo, cabin, refinery, cliff_cluster)):
        place(col, fn)
    sheet.save(OUT_DIR / "mesa_buildings_96x96.png")


def make_sewer_entrance() -> None:
    """128x64: 2 quadros animados de entrada de dungeon estilo esgoto."""
    sheet = Image.new("RGBA", (128, 64), CLEAR)
    for frame in range(2):
        im = Image.new("RGBA", (64, 64), CLEAR)
        d = ImageDraw.Draw(im)
        # Sombra externa e poça de lodo tóxico vazando pela frente
        d.ellipse([6, 44, 57, 60], fill=SLIME_DARK)
        d.ellipse([12, 47, 50, 58], fill=SLIME)
        if frame == 1:
            d.ellipse([22, 50, 38, 56], fill=SLIME_GLOW)
        # Moldura pesada de concreto/ferro rebitado do bueiro
        d.rounded_rectangle([8, 10, 55, 50], radius=12, fill=COBALT_DARK)
        d.rounded_rectangle([11, 13, 52, 47], radius=10, fill=COBALT)
        d.arc([11, 13, 52, 47], 180, 360, fill=ICE_BLUE, width=2)
        # Poço abissal escuro com grade quebrada e escada de ferro descendo
        d.rounded_rectangle([16, 18, 47, 44], radius=7, fill=OUTLINE)
        for bar_x in (21, 27, 37, 42):
            d.line([(bar_x, 19), (bar_x, 43)], fill=BRASS_DARK, width=2)
        # Vão central quebrado com escada descendo na escuridão
        d.rectangle([28, 19, 36, 43], fill=(8, 10, 16, 255))
        for rung_y in range(22, 43, 5):
            d.line([(27, rung_y), (37, rung_y)], fill=BRASS_HI if rung_y < 30 else BRASS, width=2)
        # Tampa pesada redonda semi-aberta encostada no lado direito
        d.ellipse([44, 16, 61, 33], fill=RUST_MID)
        d.ellipse([46, 18, 59, 31], fill=BRASS_MID)
        d.line([(48, 24), (57, 24)], fill=OUTLINE, width=2)
        # Brilho verde-tóxico/vapor subindo do fundo
        vy = 14 if frame == 0 else 11
        d.ellipse([28, vy, 36, vy + 6], fill=(122, 228, 132, 160))
        d.point([(31, vy + 2), (34, vy + 4)], fill=CYAN_CORE)
        sheet.paste(add_outline(im), (frame * 64, 0))
    sheet.save(OUT_DIR / "sewer_entrance_64x64.png")


def make_sewer_props() -> None:
    """160x64: 5x2 props 32x32 de esgoto tenebroso."""
    sheet = Image.new("RGBA", (160, 64), CLEAR)

    def place(col: int, row: int, fn) -> None:
        t = Image.new("RGBA", (32, 32), CLEAR)
        d = ImageDraw.Draw(t)
        fn(d)
        sheet.paste(add_outline(t), (col * 32, row * 32))

    # (0,0) Grade de drenagem com lodo
    def drain(d: ImageDraw.Draw) -> None:
        d.rectangle([4, 6, 27, 26], fill=COBALT_DARK)
        d.rectangle([6, 8, 25, 24], fill=OUTLINE)
        for bx in range(8, 25, 4):
            d.line([(bx, 8), (bx, 24)], fill=AZURE, width=2)
        d.ellipse([10, 14, 24, 24], fill=SLIME)
        d.point([(15, 18), (19, 20)], fill=SLIME_GLOW)

    # (1,0) Cano vazando lodo verde
    def leaky_pipe(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 23, 25, 29], fill=SLIME_DARK)
        d.ellipse([9, 24, 22, 28], fill=SLIME_GLOW)
        d.rectangle([6, 8, 25, 16], fill=BRASS_DARK)
        d.rectangle([7, 9, 24, 12], fill=BRASS_MID)
        d.rectangle([13, 15, 18, 25], fill=SLIME)

    # (2,0) Caixotes mofados/quebrados
    def damp_crate(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 24, 26, 29], fill=SHADOW)
        d.rectangle([7, 8, 24, 17], fill=BRASS)
        d.rectangle([7, 17, 24, 27], fill=BRASS_DARK)
        d.line([(9, 19), (22, 25)], fill=SLIME, width=2)

    # (3,0) Barril tóxico vazando
    def toxic_barrel(d: ImageDraw.Draw) -> None:
        d.ellipse([5, 22, 26, 29], fill=SLIME)
        d.ellipse([10, 7, 21, 12], fill=SLIME_GLOW)
        d.rectangle([10, 10, 21, 26], fill=COBALT_DARK)
        d.rectangle([10, 16, 21, 19], fill=SLIME_GLOW)

    # (4,0) Ossada / capacete quebrado no chão
    def relic_skull(d: ImageDraw.Draw) -> None:
        d.ellipse([7, 22, 24, 28], fill=SHADOW)
        d.ellipse([9, 12, 22, 24], fill=ICE_BLUE)
        d.rectangle([11, 17, 20, 21], fill=OUTLINE)
        d.point([(13, 19), (18, 19)], fill=SLIME_GLOW)

    # (0,1) Lanterna enferrujada de esgoto
    def sewer_lantern(d: ImageDraw.Draw) -> None:
        d.ellipse([10, 25, 21, 29], fill=SHADOW)
        d.rectangle([14, 12, 17, 27], fill=RUST_MID)
        d.rectangle([11, 5, 20, 13], fill=BRASS_DARK)
        d.rectangle([12, 7, 19, 11], fill=EMBER_GLOW)
        d.rectangle([14, 8, 17, 10], fill=BRASS_HI)

    # (1,1) Válvula enferrujada
    def valve(d: ImageDraw.Draw) -> None:
        d.ellipse([6, 24, 25, 29], fill=SHADOW)
        d.rectangle([12, 14, 19, 27], fill=COBALT_DARK)
        d.ellipse([7, 5, 24, 22], outline=RUST_HI, width=3)
        d.line([(15, 6), (15, 21)], fill=RUST_MID, width=2)
        d.line([(8, 13), (23, 13)], fill=RUST_MID, width=2)

    # (2,1) Poça tóxica borbulhante
    def slime_pool(d: ImageDraw.Draw) -> None:
        d.ellipse([4, 9, 27, 24], fill=SLIME_DARK)
        d.ellipse([7, 11, 24, 22], fill=SLIME)
        d.ellipse([11, 13, 19, 19], fill=SLIME_GLOW)
        d.point([(14, 15), (21, 17)], fill=CYAN_CORE)

    # (3,1) Pilar 2.5D de tijolo úmido de esgoto
    def wet_pillar(d: ImageDraw.Draw) -> None:
        d.rectangle([4, 26, 27, 30], fill=SHADOW)
        d.rectangle([4, 4, 27, 16], fill=COBALT)
        d.rectangle([6, 6, 25, 14], fill=AZURE)
        d.rectangle([4, 16, 27, 28], fill=COBALT_DARK)
        d.rectangle([6, 20, 13, 27], fill=SLIME)

    # (4,1) Grade de ferro enferrujada
    def iron_grate(d: ImageDraw.Draw) -> None:
        d.rectangle([4, 6, 27, 26], fill=RUST_DEEP)
        for bx in range(6, 27, 5):
            d.line([(bx, 6), (bx, 26)], fill=BRASS_DARK, width=2)
        d.line([(4, 15), (27, 15)], fill=RUST_MID, width=2)

    grid = [
        [drain, leaky_pipe, damp_crate, toxic_barrel, relic_skull],
        [sewer_lantern, valve, slime_pool, wet_pillar, iron_grate],
    ]
    for r, row_fns in enumerate(grid):
        for c, fn in enumerate(row_fns):
            place(c, r, fn)
    sheet.save(OUT_DIR / "sewer_props_32x32.png")


if __name__ == "__main__":
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    make_ores()
    make_nests()
    make_debris_props()
    make_mesa_buildings()
    make_sewer_entrance()
    make_sewer_props()
    print("Expedition and sewer assets generated in", OUT_DIR)
