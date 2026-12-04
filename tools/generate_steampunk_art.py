#!/usr/bin/env python3
"""Gerador de arte Alienígena / Steampunk Azul (32x32, 48x48, Dual-Grid 4x4 e VFX Aseprite).

Aplica técnicas clássicas da comunidade do Aseprite:
  - Hue-shifting (sombras deslocadas para índigo/azul profundo, luzes para ciano/latão claro)
  - Dual-Grid 4x4 (16 tiles cobrindo todas as bordas e cantos por bitmask TL*1 + TR*2 + BL*4 + BR*8)
  - Squash & stretch + passadas fluidas em 8 quadros (48x48)
  - Partículas VFX com erosão e smear frames (4 quadros por família em 64x64)
"""
from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

CLEAR = (0, 0, 0, 0)

# Paleta Alienígena / Steampunk Azul (hue-shifted)
INDIGO_DEEP = (12, 17, 43, 255)      # #0c112b - contorno e sombra extrema
INDIGO_MID = (23, 37, 84, 255)       # #172554 - sombra fria
COBALT_DARK = (34, 58, 118, 255)     # #223a76 - aço sombreado
COBALT = (42, 77, 143, 255)          # #2a4d8f - aço steampunk base
AZURE = (74, 127, 193, 255)          # #4a7fc1 - aço iluminado
ICE_BLUE = (159, 208, 245, 255)      # #9fd0f5 - brilho metálico

CYAN_DARK = (26, 117, 143, 255)      # #1a758f
CYAN = (68, 206, 227, 255)           # #44cee3
CYAN_GLOW = (126, 242, 255, 255)     # #7ef2ff - energia alienígena
CYAN_CORE = (230, 255, 255, 255)     # #e6ffff - núcleo luminoso

BRASS_DARK = (102, 58, 38, 255)      # #663a26 - sombra quente de cobre
BRASS = (140, 90, 50, 255)           # #8c5a32 - bronze/latão oxidado
BRASS_MID = (212, 154, 84, 255)      # #d49a54 - latão polido
BRASS_HI = (255, 226, 138, 255)      # #ffe28a - destaque dourado

CORAL_MARS = (224, 96, 86, 255)      # #e06056
NEPT_MINT = (112, 232, 168, 255)     # #70e8a8
NEXO_VIOLET = (176, 108, 224, 255)   # #b06ce0
NEXO_PINK = (242, 132, 196, 255)     # #f284c4


def add_outline(im: Image.Image, col=INDIGO_DEEP) -> Image.Image:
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


def make_dual_grid_tilesheets() -> None:
    """Gera 4 tilesets Dual-Grid 128x128 (4x4 de tiles 32x32) + marcador lógico 64x32."""
    dg_dir = ROOT / "assets/environment/dual_grid"
    dg_dir.mkdir(parents=True, exist_ok=True)

    # Logic marker 64x32: (0,0) Piso (ciano translúcido), (1,0) Vazio/Muro (laranja translúcido)
    logic = Image.new("RGBA", (64, 32), CLEAR)
    ld = ImageDraw.Draw(logic)
    ld.rectangle([1, 1, 30, 30], fill=(68, 206, 227, 90), outline=(126, 242, 255, 220))
    ld.rectangle([13, 13, 18, 18], fill=(230, 255, 255, 220))
    ld.rectangle([33, 1, 62, 30], fill=(224, 96, 86, 90), outline=(255, 226, 138, 220))
    ld.line([(37, 5), (58, 26)], fill=(255, 226, 138, 200), width=2)
    ld.line([(58, 5), (37, 26)], fill=(255, 226, 138, 200), width=2)
    logic.save(dg_dir / "logic_marker_32x32.png")

    themes = {
        "mars": {
            "base": (58, 34, 48, 255),
            "mid": (82, 46, 62, 255),
            "edge": BRASS_MID,
            "trim": CORAL_MARS,
            "vein": CYAN_GLOW,
        },
        "jupiter": {
            "base": INDIGO_MID,
            "mid": COBALT_DARK,
            "edge": BRASS_HI,
            "trim": BRASS,
            "vein": CYAN_GLOW,
        },
        "neptune": {
            "base": (22, 48, 84, 255),
            "mid": (34, 78, 122, 255),
            "edge": ICE_BLUE,
            "trim": CYAN,
            "vein": NEPT_MINT,
        },
        "nexo": {
            "base": (30, 22, 66, 255),
            "mid": (54, 38, 102, 255),
            "edge": NEXO_PINK,
            "trim": NEXO_VIOLET,
            "vein": CYAN_GLOW,
        },
    }

    for name, pal in themes.items():
        sheet = Image.new("RGBA", (128, 128), CLEAR)
        # Bitmask: mask = TL*1 + TR*2 + BL*4 + BR*8 -> (col=mask%4, row=mask//4)
        for mask in range(16):
            tl = bool(mask & 1)
            tr = bool(mask & 2)
            bl = bool(mask & 4)
            br = bool(mask & 8)
            tile = Image.new("RGBA", (32, 32), CLEAR)
            px = tile.load()

            # Distância suavizada por quadrante para formar cantos arredondados alienígenas/steampunk
            for y in range(32):
                for x in range(32):
                    # Subquadrantes com canto arredondado suave
                    inside = False
                    if x < 16 and y < 16:
                        if tl:
                            inside = True
                        elif tr and bl:
                            inside = (x + y) >= 14
                    elif x >= 16 and y < 16:
                        if tr:
                            inside = True
                        elif tl and br:
                            inside = ((31 - x) + y) >= 14
                    elif x < 16 and y >= 16:
                        if bl:
                            inside = True
                        elif tl and br:
                            inside = (x + (31 - y)) >= 14
                    else:
                        if br:
                            inside = True
                        elif tr and bl:
                            inside = ((31 - x) + (31 - y)) >= 14

                    # Preencher também ligação ortogonal suave entre 2 vizinhos adjacentes
                    if not inside:
                        if tl and tr and y < 18:
                            dx = max(0, 15 - x) if not bl and x < 16 else (max(0, x - 16) if not br and x >= 16 else 0)
                            if (y - 12) + dx * 0.6 <= 4:
                                inside = True
                        if bl and br and y >= 14:
                            dx = max(0, 15 - x) if not tl and x < 16 else (max(0, x - 16) if not tr and x >= 16 else 0)
                            if (19 - y) + dx * 0.6 <= 4:
                                inside = True
                        if tl and bl and x < 18:
                            dy = max(0, 15 - y) if not tr and y < 16 else (max(0, y - 16) if not br and y >= 16 else 0)
                            if (x - 12) + dy * 0.6 <= 4:
                                inside = True
                        if tr and br and x >= 14:
                            dy = max(0, 15 - y) if not tl and y < 16 else (max(0, y - 16) if not bl and y >= 16 else 0)
                            if (19 - x) + dy * 0.6 <= 4:
                                inside = True

                    if inside:
                        # Textura interna de placas metálicas/ruínas alienígenas
                        is_seam = (x in (0, 15, 16, 31) and y % 4 != 0) or (y in (0, 15, 16, 31) and x % 4 != 0)
                        if mask == 15 and ((x == 15 and y == 15) or (x == 16 and y == 16)):
                            px[x, y] = pal["vein"]
                        elif is_seam and mask == 15 and (x % 8 == 0 or y % 8 == 0):
                            px[x, y] = pal["mid"]
                        elif (x + y) % 11 == 0:
                            px[x, y] = pal["mid"]
                        else:
                            px[x, y] = pal["base"]

            # Borda steampunk: contorno escuro externo + friso metálico/latão + rebite azul/ciano
            tcopy = tile.copy()
            tpx = tcopy.load()
            for y in range(32):
                for x in range(32):
                    if tpx[x, y][3] > 0:
                        edge_dist = 0
                        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                            nx, ny = x + dx, y + dy
                            if not (0 <= nx < 32 and 0 <= ny < 32) or tpx[nx, ny][3] == 0:
                                edge_dist = 1
                                break
                        if edge_dist == 1:
                            # Ignorar borda que continua no tile vizinho do mesmo lado
                            touches_world_outer = (
                                (x == 0 and (tl or bl))
                                or (x == 31 and (tr or br))
                                or (y == 0 and (tl or tr))
                                or (y == 31 and (bl or br))
                            )
                            is_internal_seam = (
                                (x == 0 and (tl and bl))
                                or (x == 31 and (tr and br))
                                or (y == 0 and (tl and tr))
                                or (y == 31 and (bl and br))
                            )
                            if not is_internal_seam and not touches_world_outer:
                                px[x, y] = INDIGO_DEEP
                            elif not is_internal_seam and ((x in (0, 31) and y in (0, 31)) is False):
                                pass
                        else:
                            # 2px adentro: friso de latão / energia alienígena
                            near_void = False
                            for dx, dy in ((-2, 0), (2, 0), (0, -2), (0, 2)):
                                nx, ny = x + dx, y + dy
                                if 0 <= nx < 32 and 0 <= ny < 32 and tpx[nx, ny][3] == 0:
                                    near_void = True
                                    break
                            if near_void:
                                px[x, y] = pal["edge"] if (x + y) % 5 != 0 else pal["trim"]

            # Rebite/runa luminosa no centro dos tiles de borda (ajuda a ler civilização antiga)
            if mask in (3, 5, 10, 12, 7, 11, 13, 14):
                px[15, 15] = pal["vein"]
                px[16, 15] = pal["trim"]

            col = mask % 4
            row = mask // 4
            sheet.paste(tile, (col * 32, row * 32))

        sheet.save(dg_dir / f"{name}_dualgrid_32x32.png")


def make_steampunk_decor_props() -> None:
    """Atlas 160x128 (5x4 de 32x32) de cogumelos, ruínas steampunk, cristais e lanternas azuis."""
    out_dir = ROOT / "assets/environment/planet_tiles"
    out_dir.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (160, 128), CLEAR)

    def put(col: int, row: int, im: Image.Image, outlined: bool = True) -> None:
        sheet.paste(add_outline(im) if outlined else im, (col * 32, row * 32))

    def new_32():
        im = Image.new("RGBA", (32, 32), CLEAR)
        return im, ImageDraw.Draw(im)

    # ROW 0 — Cogumelos Alienígenas Bioluminescentes
    # (0,0) Cogumelo azul bioluminescente clássico
    im, d = new_32()
    d.rectangle([13, 17, 18, 27], fill=COBALT)
    d.rectangle([14, 18, 16, 26], fill=ICE_BLUE)
    d.ellipse([7, 9, 24, 19], fill=COBALT_DARK)
    d.ellipse([8, 9, 23, 16], fill=CYAN_DARK)
    d.ellipse([10, 10, 21, 14], fill=CYAN_GLOW)
    d.point([(12, 12), (18, 11), (15, 13)], fill=CYAN_CORE)
    put(0, 0, im)

    # (1,0) Cogumelo steampunk cobre/ciano
    im, d = new_32()
    d.rectangle([14, 17, 17, 27], fill=BRASS)
    d.rectangle([14, 21, 17, 22], fill=BRASS_HI)
    d.ellipse([8, 10, 23, 19], fill=BRASS_DARK)
    d.ellipse([9, 10, 22, 16], fill=CORAL_MARS)
    d.ellipse([12, 11, 19, 14], fill=BRASS_HI)
    d.point([(11, 14), (20, 14)], fill=CYAN_GLOW)
    put(1, 0, im)

    # (2,0) Trio de cogumelos brilhantes
    im, d = new_32()
    for cx, cy, body, cap, dot in [
        (8, 21, COBALT, CYAN, CYAN_CORE),
        (16, 17, ICE_BLUE, NEXO_VIOLET, CYAN_GLOW),
        (23, 21, BRASS_MID, NEPT_MINT, CYAN_CORE),
    ]:
        d.rectangle([cx - 1, cy, cx + 1, 27], fill=body)
        d.ellipse([cx - 4, cy - 5, cx + 4, cy + 1], fill=cap)
        d.point([(cx - 1, cy - 3), (cx + 2, cy - 2)], fill=dot)
    put(2, 0, im)

    # (3,0) Cogumelo gigante de esporos antigos
    im, d = new_32()
    d.rectangle([12, 16, 19, 28], fill=COBALT)
    d.rectangle([14, 17, 17, 27], fill=ICE_BLUE)
    d.ellipse([4, 6, 27, 19], fill=CYAN_DARK)
    d.ellipse([6, 7, 25, 14], fill=CYAN)
    d.rectangle([9, 9, 12, 11], fill=CYAN_CORE)
    d.rectangle([19, 10, 22, 12], fill=CYAN_CORE)
    d.point([(6, 22), (25, 21), (8, 25)], fill=CYAN_GLOW)
    put(3, 0, im)

    # (4,0) Cogumelo cristalino Nexo
    im, d = new_32()
    d.rectangle([14, 18, 17, 27], fill=COBALT_DARK)
    d.polygon([(16, 6), (6, 16), (11, 19), (21, 19), (25, 16)], fill=NEXO_VIOLET)
    d.polygon([(16, 8), (10, 15), (20, 15)], fill=NEXO_PINK)
    d.point([(15, 11), (16, 11)], fill=CYAN_CORE)
    put(4, 0, im)

    # ROW 1 — Ruínas de Civilização & Steampunk
    # (0,1) Engrenagens de latão antigas enterradas
    im, d = new_32()
    d.ellipse([6, 12, 21, 27], fill=BRASS_DARK)
    d.ellipse([8, 14, 19, 25], fill=BRASS_MID)
    d.ellipse([11, 17, 16, 22], fill=INDIGO_MID)
    for tx, ty in [(13, 10), (20, 14), (21, 21), (5, 18)]:
        d.rectangle([tx, ty, tx + 2, ty + 2], fill=BRASS_HI)
    d.ellipse([17, 17, 26, 26], fill=COBALT)
    d.ellipse([19, 19, 24, 24], fill=CYAN_GLOW)
    put(0, 1, im)

    # (1,1) Tubulação steampunk de cobre vazando vapor azul
    im, d = new_32()
    d.rectangle([5, 18, 26, 24], fill=BRASS)
    d.rectangle([6, 19, 25, 20], fill=BRASS_HI)
    d.rectangle([12, 14, 17, 25], fill=BRASS_MID)
    d.rectangle([13, 10, 16, 14], fill=CYAN_GLOW)
    d.point([(12, 8), (15, 6), (18, 9)], fill=CYAN_CORE)
    put(1, 1, im)

    # (2,1) Obelisco alienígena com glifo azul
    im, d = new_32()
    d.polygon([(16, 4), (10, 12), (9, 27), (22, 27), (21, 12)], fill=COBALT_DARK)
    d.polygon([(16, 6), (12, 12), (12, 26), (18, 26), (18, 12)], fill=COBALT)
    d.rectangle([14, 12, 17, 15], fill=CYAN_GLOW)
    d.rectangle([15, 17, 16, 23], fill=CYAN)
    put(2, 1, im)

    # (3,1) Pilar antigo caído (vestígio de arquitetura)
    im, d = new_32()
    d.rectangle([5, 17, 25, 25], fill=COBALT_DARK)
    d.rectangle([6, 18, 24, 21], fill=AZURE)
    d.rectangle([9, 16, 11, 25], fill=BRASS_MID)
    d.rectangle([19, 16, 21, 25], fill=BRASS_MID)
    d.point([(15, 19)], fill=CYAN_GLOW)
    put(3, 1, im)

    # (4,1) Poste / lanterna steampunk de rua antiga (emite luz no jogo!)
    im, d = new_32()
    d.rectangle([13, 24, 18, 28], fill=BRASS)
    d.rectangle([15, 10, 16, 24], fill=COBALT)
    d.rectangle([15, 9, 22, 11], fill=BRASS_MID)
    d.rectangle([19, 11, 23, 16], fill=CYAN)
    d.rectangle([20, 12, 22, 15], fill=CYAN_CORE)
    put(4, 1, im)

    # ROW 2 — Flora, Cristais & Solo
    # (0,2) Musgo bioluminescente
    im, d = new_32()
    d.ellipse([6, 19, 16, 27], fill=CYAN_DARK)
    d.ellipse([14, 18, 25, 27], fill=COBALT)
    d.ellipse([9, 16, 22, 26], fill=NEPT_MINT)
    d.ellipse([12, 17, 19, 22], fill=CYAN_GLOW)
    put(0, 2, im)

    # (1,2) Flor azul-dourada alienígena
    im, d = new_32()
    d.rectangle([15, 16, 16, 27], fill=CYAN_DARK)
    d.rectangle([11, 21, 15, 23], fill=NEPT_MINT)
    d.rectangle([17, 19, 21, 21], fill=NEPT_MINT)
    d.ellipse([10, 8, 21, 17], fill=AZURE)
    d.ellipse([13, 10, 18, 15], fill=BRASS_HI)
    d.point([(15, 12)], fill=CYAN_CORE)
    put(1, 2, im)

    # (2,2) Cristal azul bruto (pequeno)
    im, d = new_32()
    d.polygon([(11, 26), (9, 15), (14, 9), (18, 16), (16, 26)], fill=AZURE)
    d.polygon([(14, 9), (16, 16), (14, 25), (12, 15)], fill=ICE_BLUE)
    d.polygon([(17, 26), (18, 17), (22, 14), (23, 25)], fill=CYAN)
    put(2, 2, im)

    # (3,2) Cristal de energia brilhante (emite luz!)
    im, d = new_32()
    d.polygon([(8, 26), (7, 16), (11, 12), (14, 26)], fill=CYAN)
    d.polygon([(13, 26), (13, 10), (17, 5), (20, 13), (19, 26)], fill=CYAN_GLOW)
    d.polygon([(16, 8), (18, 14), (17, 25), (15, 14)], fill=CYAN_CORE)
    d.polygon([(19, 26), (20, 16), (24, 14), (24, 26)], fill=AZURE)
    put(3, 2, im)

    # (4,2) Laje antiga rachada com runa
    im, d = new_32()
    d.polygon([(5, 16), (24, 12), (27, 23), (8, 27)], fill=COBALT_DARK)
    d.polygon([(7, 17), (23, 14), (24, 18), (8, 21)], fill=COBALT)
    d.line([(12, 16), (17, 23)], fill=INDIGO_DEEP, width=2)
    d.point([(19, 17), (20, 17)], fill=CYAN_GLOW)
    put(4, 2, im)

    # ROW 3 — Infraestrutura Colonial & Sinalização
    # (0,3) Caixa rebitada steampunk
    im, d = new_32()
    d.rectangle([7, 11, 24, 26], fill=COBALT)
    d.rectangle([8, 12, 23, 15], fill=ICE_BLUE)
    d.rectangle([9, 17, 22, 24], fill=COBALT_DARK)
    d.rectangle([13, 18, 18, 22], fill=BRASS_MID)
    d.point([(9, 13), (22, 13), (9, 24), (22, 24)], fill=BRASS_HI)
    put(0, 3, im)

    # (1,3) Baliza luminosa (emite luz!)
    im, d = new_32()
    d.rectangle([12, 23, 19, 27], fill=COBALT)
    d.rectangle([14, 11, 17, 23], fill=BRASS_MID)
    d.rectangle([13, 7, 18, 11], fill=CYAN)
    d.rectangle([14, 8, 17, 10], fill=CYAN_CORE)
    put(1, 3, im)

    # (2,3) Cabo azul partido com faísca
    im, d = new_32()
    d.line([(4, 23), (12, 18), (18, 21), (26, 15)], fill=INDIGO_MID, width=3)
    d.line([(4, 22), (12, 17), (18, 20), (26, 14)], fill=CYAN, width=1)
    d.point([(27, 13), (28, 15)], fill=BRASS_HI)
    put(2, 3, im)

    # (3,3) Grade metálica com névoa azul
    im, d = new_32()
    d.rectangle([6, 10, 25, 25], fill=INDIGO_MID)
    d.rectangle([7, 11, 24, 24], fill=COBALT)
    for gx in (9, 13, 17, 21):
        d.rectangle([gx, 13, gx + 1, 22], fill=CYAN_DARK)
    d.point([(12, 16), (18, 19)], fill=CYAN_GLOW)
    put(3, 3, im)

    # (4,3) Lanterna de solo acesa (emite luz!)
    im, d = new_32()
    d.rectangle([11, 23, 20, 27], fill=COBALT)
    d.rectangle([12, 14, 19, 23], fill=BRASS_MID)
    d.rectangle([13, 15, 18, 21], fill=CYAN)
    d.rectangle([14, 16, 17, 20], fill=CYAN_CORE)
    d.rectangle([11, 12, 20, 14], fill=BRASS_HI)
    put(4, 3, im)

    sheet.save(out_dir / "decor_props_32x32.png")


def make_steampunk_astronaut_48x48() -> None:
    """Cria astronauta 48x48 steampunk azul (4 idle + 8 walk com squash & stretch)."""
    out_dir = ROOT / "assets/actors/steampunk_astronaut"
    out_dir.mkdir(parents=True, exist_ok=True)

    def draw_suit(bob_y: int, lean_x: int, leg_l: int, leg_r: int, arm_swing: int, visor_bright: bool, steam: bool) -> Image.Image:
        im = Image.new("RGBA", (48, 48), CLEAR)
        d = ImageDraw.Draw(im)

        # Sombra sutil no chão
        d.ellipse([15, 40, 32, 44], fill=(12, 17, 43, 110))

        # Mochila steampunk de cobre/latão + tubo ciano nas costas
        bx = 12 + lean_x
        by = 19 + bob_y
        d.rectangle([bx, by, bx + 6, by + 13], fill=BRASS_DARK)
        d.rectangle([bx + 1, by + 1, bx + 5, by + 11], fill=BRASS_MID)
        d.rectangle([bx + 2, by + 3, bx + 4, by + 8], fill=CYAN_GLOW if visor_bright else CYAN)
        if steam:
            d.ellipse([bx - 3, by - 4, bx + 1, by], fill=CYAN_CORE)
            d.point([(bx - 4, by - 6)], fill=CYAN_GLOW)

        # Pernas com passada dinâmica
        lx = 18 + lean_x + leg_l
        rx = 25 + lean_x + leg_r
        ly = 33 + (0 if leg_l == 0 else -1)
        ry = 33 + (0 if leg_r == 0 else -1)
        d.rectangle([lx, ly, lx + 4, 41], fill=COBALT_DARK)
        d.rectangle([lx, 39, lx + 5, 42], fill=BRASS_MID)  # bota reforçada
        d.rectangle([rx, ry, rx + 4, 41], fill=COBALT)
        d.rectangle([rx, 39, rx + 5, 42], fill=BRASS_HI)

        # Tronco azul steampunk + placa peitoral ciano
        tx = 16 + lean_x
        ty = 21 + bob_y
        d.rectangle([tx, ty, tx + 15, ty + 13], fill=COBALT)
        d.rectangle([tx + 2, ty + 1, tx + 13, ty + 10], fill=AZURE)
        d.rectangle([tx + 1, ty + 10, tx + 14, ty + 12], fill=BRASS_MID)  # cinto de latão
        d.rectangle([tx + 6, ty + 4, tx + 10, ty + 7], fill=CYAN_GLOW)     # núcleo no peito
        d.point([(tx + 8, ty + 5)], fill=CYAN_CORE)

        # Capacete grande estilizado 48x48 (colarinho de latão + visor ciano brilhante)
        hx = 14 + lean_x
        hy = 6 + bob_y
        d.ellipse([hx, hy, hx + 19, hy + 16], fill=AZURE)
        d.ellipse([hx + 2, hy + 1, hx + 17, hy + 12], fill=ICE_BLUE)
        d.rectangle([hx + 2, hy + 14, hx + 17, hy + 16], fill=BRASS_HI)   # anel de latão
        # Antena lateral de latão
        d.rectangle([hx + 1, hy + 2, hx + 2, hy + 7], fill=BRASS_MID)
        d.point([(hx + 1, hy + 1)], fill=CYAN_CORE if visor_bright else CYAN)
        # Visor largo com reflexo hue-shifted
        d.rectangle([hx + 6, hy + 5, hx + 17, hy + 12], fill=INDIGO_MID)
        d.rectangle([hx + 7, hy + 6, hx + 16, hy + 11], fill=CYAN if visor_bright else CYAN_DARK)
        d.rectangle([hx + 9, hy + 7, hx + 14, hy + 9], fill=CYAN_GLOW)
        d.point([(hx + 10, hy + 7), (hx + 11, hy + 7)], fill=CYAN_CORE)

        # Braço frontal animado
        ax = 21 + lean_x + arm_swing
        ay = 23 + bob_y
        d.rectangle([ax, ay, ax + 5, ay + 8], fill=ICE_BLUE)
        d.rectangle([ax + 1, ay + 6, ax + 5, ay + 9], fill=BRASS_HI)

        return add_outline(im)

    # 4 quadros de idle (respiração suave + pulso do visor)
    for i, (by, vb, st) in enumerate([(0, False, False), (0, True, False), (1, True, True), (0, False, False)]):
        draw_suit(by, 0, 0, 0, 0, vb, st).save(out_dir / f"idle_{i}.png")

    # 8 quadros de corrida fluida (contato, abaixado, passagem, topo)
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

    # Escrever SpriteFrames .tres nativo do Godot 4
    tres_lines = ['[gd_resource type="SpriteFrames" load_steps=13 format=3]', ""]
    for i in range(4):
        tres_lines.append(f'[ext_resource type="Texture2D" path="res://assets/actors/steampunk_astronaut/idle_{i}.png" id="idle_{i}"]')
    for i in range(8):
        tres_lines.append(f'[ext_resource type="Texture2D" path="res://assets/actors/steampunk_astronaut/walk_{i}.png" id="walk_{i}"]')
    tres_lines.append("")
    tres_lines.append("[resource]")
    idle_frames = ", ".join(f'{{"duration": 1.0, "texture": ExtResource("idle_{i}")}}' for i in range(4))
    walk_frames = ", ".join(f'{{"duration": 1.0, "texture": ExtResource("walk_{i}")}}' for i in range(8))
    tres_lines.append(
        'animations = [{"frames": [' + idle_frames + '], "loop": true, "name": &"idle", "speed": 6.0}, '
        '{"frames": [' + walk_frames + '], "loop": true, "name": &"walk", "speed": 12.0}]'
    )
    (out_dir / "steampunk_frames.tres").write_text("\n".join(tres_lines) + "\n", encoding="utf-8")


def make_aseprite_particles() -> None:
    """Refaz assets/optimized/particles.png (64x64 = 4x4 de 16x16) com técnicas Aseprite VFX."""
    opt_dir = ROOT / "assets/optimized"
    opt_dir.mkdir(parents=True, exist_ok=True)
    sheet = Image.new("RGBA", (64, 64), CLEAR)

    for frame in range(4):
        # Row 0: Faísca elétrica ciano (smear -> quebra -> pontos)
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.polygon([(8, 2), (11, 8), (8, 14), (5, 8)], fill=CYAN_CORE)
            d.point([(8, 1), (8, 15)], fill=CYAN_GLOW)
        elif frame == 1:
            d.polygon([(8, 3), (10, 8), (8, 13), (6, 8)], fill=CYAN_GLOW)
        elif frame == 2:
            d.rectangle([7, 5, 8, 6], fill=CYAN_GLOW)
            d.rectangle([7, 10, 8, 11], fill=CYAN)
        else:
            d.point([(8, 4), (8, 12)], fill=AZURE)
        sheet.paste(t, (frame * 16, 0))

        # Row 1: Fumaça / vapor steampunk com erosão (técnica clássica Aseprite)
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.ellipse([3, 3, 12, 12], fill=ICE_BLUE)
            d.ellipse([5, 5, 10, 10], fill=CYAN_CORE)
        elif frame == 1:
            d.ellipse([2, 2, 13, 13], fill=AZURE)
            d.ellipse([6, 6, 9, 9], fill=CLEAR)
        elif frame == 2:
            d.point([(3, 5), (12, 4), (4, 11), (11, 12), (8, 2)], fill=ICE_BLUE)
        else:
            d.point([(2, 6), (13, 10)], fill=COBALT)
        sheet.paste(t, (frame * 16, 16))

        # Row 2: Anel de energia azul (dash / impacto)
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        r = 3 + frame
        d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], outline=CYAN_GLOW if frame < 2 else AZURE, width=1)
        if frame < 2:
            d.point([(8, 8)], fill=CYAN_CORE)
        sheet.paste(t, (frame * 16, 32))

        # Row 3: Explosão plasma azul + brasa de latão
        t = Image.new("RGBA", (16, 16), CLEAR)
        d = ImageDraw.Draw(t)
        if frame == 0:
            d.ellipse([2, 2, 13, 13], fill=BRASS_HI)
            d.ellipse([5, 5, 10, 10], fill=CYAN_CORE)
        elif frame == 1:
            d.ellipse([3, 3, 12, 12], fill=CORAL_MARS)
            d.ellipse([6, 6, 9, 9], fill=CYAN_GLOW)
        elif frame == 2:
            d.point([(3, 4), (12, 5), (5, 12), (11, 11), (8, 2), (8, 13)], fill=BRASS_MID)
        else:
            d.point([(2, 3), (13, 12), (8, 14)], fill=COBALT)
        sheet.paste(t, (frame * 16, 48))

    sheet.save(opt_dir / "particles.png")


if __name__ == "__main__":
    make_dual_grid_tilesheets()
    make_steampunk_decor_props()
    make_steampunk_astronaut_48x48()
    make_aseprite_particles()
    print("Generated Dual-Grid 4x4 tilesheets, steampunk/alien props, 48x48 astronaut, and Aseprite VFX particles.")
