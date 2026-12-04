#!/usr/bin/env python3
"""Gera sprites pixel art 32x32 autorais na paleta dos artistas do projeto.

Substitui os rascunhos/SVGs provisórios de IA por sprites 32x32 nítidos
com contorno #12173d e paleta extraída diretamente de:
  - assets/actors/astronauta/pixil-frame-0.png
  - assets/gun/gun.png
  - assets/environment/planet_tiles/*.png
"""
from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent

# Paleta oficial extraída das artes dos artistas
OUTLINE = (18, 23, 61, 255)      # #12173d
SHADOW = (22, 55, 85, 255)       # #163755
DARK_BLUE = (53, 74, 178, 255)   # #354ab2
STEEL = (107, 116, 178, 255)     # #6b74b2
STEEL_HI = (144, 158, 221, 255)  # #909edd
ICE = (193, 217, 242, 255)       # #c1d9f2
WHITE = (255, 255, 255, 255)     # #ffffff
TEAL = (83, 161, 173, 255)       # #53a1ad
MINT_DARK = (20, 102, 91, 255)   # #14665b
MINT = (66, 188, 127, 255)       # #42bc7f
MINT_HI = (140, 255, 155, 255)   # #8cff9b
GOLD = (255, 229, 119, 255)      # #ffe577
AMBER = (243, 166, 94, 255)      # #f3a65e
MARS = (255, 145, 102, 255)      # #ff9166
RED = (234, 86, 75, 255)         # #ea564b
ROSE = (255, 106, 151, 255)      # #ff6a97
ROSE_LT = (255, 181, 182, 255)   # #ffb5b6
CLEAR = (0, 0, 0, 0)


def add_outline(im: Image.Image, outline_col=OUTLINE) -> Image.Image:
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
                        opx[x, y] = outline_col
                        break
    return out


def new_32() -> tuple[Image.Image, ImageDraw.ImageDraw]:
    im = Image.new("RGBA", (32, 32), CLEAR)
    return im, ImageDraw.Draw(im)


def make_weapons() -> None:
    out_dir = ROOT / "assets/weapons"
    out_dir.mkdir(parents=True, exist_ok=True)

    # 1. Chave de Impacto (melee) - 32x32 heavy tech wrench with energy jaws
    im, d = new_32()
    d.rectangle([5, 13, 22, 18], fill=STEEL)
    d.rectangle([5, 14, 22, 15], fill=STEEL_HI)
    d.rectangle([4, 12, 8, 19], fill=SHADOW)
    d.rectangle([6, 14, 7, 17], fill=AMBER)
    # Wrench head
    d.rectangle([20, 8, 28, 23], fill=STEEL_HI)
    d.rectangle([21, 9, 27, 22], fill=ICE)
    d.rectangle([24, 12, 28, 19], fill=CLEAR)
    d.rectangle([20, 10, 22, 21], fill=GOLD)
    d.rectangle([24, 9, 27, 11], fill=GOLD)
    d.rectangle([24, 20, 27, 22], fill=GOLD)
    add_outline(im).save(out_dir / "melee_32x32.png")

    # 2. Rifle Linha de Frente - long precision rail rifle with mint energy core
    im, d = new_32()
    d.rectangle([2, 15, 7, 21], fill=SHADOW)     # stock
    d.rectangle([7, 13, 18, 18], fill=STEEL)     # receiver
    d.rectangle([8, 14, 18, 15], fill=ICE)
    d.rectangle([18, 13, 29, 16], fill=STEEL_HI) # barrel
    d.rectangle([26, 13, 29, 16], fill=MINT_HI)  # muzzle tip
    d.rectangle([10, 10, 17, 12], fill=TEAL)     # scope
    d.rectangle([12, 10, 15, 11], fill=MINT_HI)
    d.rectangle([11, 18, 14, 23], fill=SHADOW)   # grip
    d.rectangle([15, 18, 18, 22], fill=MINT)     # mag
    add_outline(im).save(out_dir / "rifle_32x32.png")

    # 3. Submetralhadora Vaga-lume - compact SMG with gold/amber battery
    im, d = new_32()
    d.rectangle([5, 13, 19, 18], fill=STEEL)
    d.rectangle([6, 13, 18, 14], fill=ICE)
    d.rectangle([19, 14, 26, 16], fill=STEEL_HI)
    d.rectangle([24, 14, 26, 16], fill=GOLD)
    d.rectangle([8, 18, 11, 23], fill=SHADOW)
    d.rectangle([14, 18, 17, 24], fill=AMBER)
    d.rectangle([15, 19, 16, 23], fill=GOLD)
    d.rectangle([9, 11, 15, 12], fill=STEEL_HI)
    add_outline(im).save(out_dir / "smg_32x32.png")

    # 4. Metralhadora Lastro - heavy rotary barrel with rose plasma drum
    im, d = new_32()
    d.rectangle([3, 14, 8, 20], fill=SHADOW)
    d.rectangle([8, 11, 20, 18], fill=STEEL)
    d.rectangle([9, 12, 19, 14], fill=STEEL_HI)
    d.rectangle([20, 12, 29, 17], fill=ICE)
    d.rectangle([21, 14, 28, 15], fill=SHADOW)
    d.rectangle([27, 12, 29, 17], fill=ROSE)
    d.rectangle([13, 18, 20, 24], fill=DARK_BLUE) # drum
    d.rectangle([14, 19, 19, 23], fill=ROSE)
    d.rectangle([15, 20, 18, 22], fill=ROSE_LT)
    d.rectangle([10, 9, 17, 11], fill=ICE)       # top handle
    add_outline(im).save(out_dir / "machinegun_32x32.png")


    # 5. Escopeta Ferrugem (right-facing 32x32 matching artist palette)
    im, d = new_32()
    d.rectangle([4, 15, 9, 20], fill=SHADOW)      # stock
    d.rectangle([9, 13, 18, 17], fill=STEEL)      # receiver
    d.rectangle([10, 13, 18, 14], fill=ICE)
    d.rectangle([18, 13, 28, 16], fill=STEEL_HI)  # barrel
    d.rectangle([16, 16, 25, 18], fill=MARS)      # rust pump forend
    d.rectangle([17, 16, 24, 17], fill=AMBER)
    d.rectangle([10, 17, 13, 22], fill=SHADOW)    # grip
    d.rectangle([26, 13, 28, 16], fill=RED)       # muzzle tip
    add_outline(im).save(out_dir / "shotgun_32x32.png")


def make_items() -> None:
    out_dir = ROOT / "assets/items"
    out_dir.mkdir(parents=True, exist_ok=True)

    # 1. Medkit
    im, d = new_32()
    d.rectangle([12, 6, 19, 9], fill=STEEL)
    d.rectangle([13, 7, 18, 9], fill=CLEAR)
    d.rectangle([6, 9, 25, 25], fill=ICE)
    d.rectangle([7, 10, 24, 23], fill=WHITE)
    d.rectangle([6, 22, 25, 25], fill=STEEL_HI)
    d.rectangle([14, 12, 17, 21], fill=MINT)
    d.rectangle([11, 15, 20, 18], fill=MINT)
    d.rectangle([15, 13, 16, 20], fill=MINT_HI)
    add_outline(im).save(out_dir / "medkit_32x32.png")

    # 2. Orbital Bomb
    im, d = new_32()
    d.ellipse([7, 9, 24, 26], fill=STEEL)
    d.ellipse([9, 11, 22, 24], fill=STEEL_HI)
    d.ellipse([12, 14, 19, 21], fill=MARS)
    d.ellipse([14, 16, 17, 19], fill=GOLD)
    d.rectangle([14, 6, 17, 9], fill=RED)
    d.rectangle([16, 4, 20, 6], fill=GOLD)
    add_outline(im).save(out_dir / "bomb_32x32.png")

    # 3. Shield
    im, d = new_32()
    pts = [(8, 6), (23, 6), (24, 16), (16, 26), (7, 16)]
    d.polygon(pts, fill=TEAL)
    d.polygon([(10, 8), (21, 8), (22, 15), (16, 23), (9, 15)], fill=ICE)
    d.rectangle([14, 10, 17, 20], fill=WHITE)
    d.rectangle([11, 13, 20, 16], fill=MINT_HI)
    add_outline(im).save(out_dir / "shield_32x32.png")

    # 4. Overdrive
    im, d = new_32()
    d.polygon([(17, 4), (9, 17), (15, 17), (13, 27), (23, 14), (17, 14)], fill=ROSE)
    d.polygon([(16, 7), (11, 16), (16, 16), (15, 23), (21, 15), (16, 15)], fill=GOLD)
    d.point([(16, 12), (17, 11)], fill=WHITE)
    add_outline(im).save(out_dir / "overdrive_32x32.png")

    # 5. Mine
    im, d = new_32()
    d.rectangle([6, 16, 25, 23], fill=STEEL)
    d.rectangle([8, 17, 23, 21], fill=STEEL_HI)
    d.rectangle([11, 12, 20, 16], fill=RED)
    d.rectangle([13, 13, 18, 15], fill=GOLD)
    d.rectangle([5, 20, 7, 23], fill=SHADOW)
    d.rectangle([24, 20, 26, 23], fill=SHADOW)
    add_outline(im).save(out_dir / "mine_32x32.png")

    # 6. Turret
    im, d = new_32()
    d.rectangle([9, 9, 21, 16], fill=STEEL_HI)
    d.rectangle([11, 10, 19, 14], fill=ICE)
    d.rectangle([21, 11, 26, 14], fill=TEAL)
    d.rectangle([24, 11, 26, 14], fill=MINT_HI)
    d.rectangle([14, 16, 17, 21], fill=STEEL)
    d.line([(14, 20), (8, 26)], fill=SHADOW, width=2)
    d.line([(17, 20), (23, 26)], fill=SHADOW, width=2)
    add_outline(im).save(out_dir / "turret_32x32.png")

    # 7. Containment Beacon
    im, d = new_32()
    d.rectangle([10, 21, 21, 26], fill=STEEL)
    d.rectangle([13, 11, 18, 21], fill=STEEL_HI)
    d.rectangle([12, 6, 19, 12], fill=MINT)
    d.rectangle([14, 7, 17, 11], fill=MINT_HI)
    d.rectangle([8, 14, 10, 18], fill=TEAL)
    d.rectangle([21, 14, 23, 18], fill=TEAL)
    add_outline(im).save(out_dir / "beacon_32x32.png")


def make_vehicles_and_particles() -> None:
    opt_dir = ROOT / "assets/optimized"
    opt_dir.mkdir(parents=True, exist_ok=True)

    # Rover 64x32 (2 frames of 32x32, artist suit palette)
    rover = Image.new("RGBA", (64, 32), CLEAR)
    for f in range(2):
        im, d = new_32()
        # Body hull
        d.rectangle([5, 11, 26, 20], fill=STEEL)
        d.rectangle([7, 12, 24, 16], fill=ICE)
        d.rectangle([18, 12, 23, 16], fill=TEAL)    # cockpit glass
        d.rectangle([19, 13, 21, 14], fill=WHITE)
        d.rectangle([7, 7, 9, 11], fill=STEEL_HI)   # antenna
        d.point([(8, 6)], fill=MINT_HI if f == 0 else GOLD)
        d.rectangle([26, 14, 28, 16], fill=GOLD)    # headlamp
        # Wheels with subtle suspension bounce in frame 1
        wy = 19 if f == 0 else 18
        for wx in (6, 14, 22):
            d.ellipse([wx, wy, wx + 5, wy + 5], fill=SHADOW)
            d.ellipse([wx + 1, wy + 1, wx + 4, wy + 4], fill=STEEL_HI)
        rover.paste(add_outline(im), (f * 32, 0))
    rover.save(opt_dir / "rover.png")

    # Rocket 64x32 (2 frames of 32x32, vertical extraction ship)
    rocket = Image.new("RGBA", (64, 32), CLEAR)
    for f in range(2):
        im, d = new_32()
        # Nose & hull
        d.polygon([(15, 2), (10, 10), (21, 10)], fill=MARS)
        d.rectangle([10, 10, 21, 22], fill=ICE)
        d.rectangle([12, 11, 17, 21], fill=WHITE)
        d.rectangle([18, 11, 20, 21], fill=STEEL_HI)
        d.rectangle([13, 12, 18, 16], fill=TEAL)    # porthole
        d.point([(14, 13)], fill=WHITE)
        # Fins
        d.polygon([(10, 17), (5, 23), (10, 22)], fill=RED)
        d.polygon([(21, 17), (26, 23), (21, 22)], fill=RED)
        # Thruster glow (flickers between frame 0 & 1)
        d.rectangle([12, 22, 19, 24], fill=STEEL)
        flame_h = 28 if f == 0 else 30
        d.polygon([(12, 24), (19, 24), (15, flame_h)], fill=MARS)
        d.polygon([(14, 24), (17, 24), (15, flame_h - 2)], fill=GOLD)
        rocket.paste(add_outline(im), (f * 32, 0))
    rocket.save(opt_dir / "rocket.png")

    # Particles 64x64 (4 rows x 4 cols of 16x16 crisp pixel sprites)
    particles = Image.new("RGBA", (64, 64), CLEAR)
    colors = [ICE, GOLD, MINT_HI, MARS]
    for kind in range(4):
        col = colors[kind]
        for frame in range(4):
            tile = Image.new("RGBA", (16, 16), CLEAR)
            td = ImageDraw.Draw(tile)
            r = max(1, 5 - frame)
            cx, cy = 8, 8
            if kind == 0:  # crisp diamond spark
                td.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=col)
                if r >= 3:
                    td.point([(cx, cy)], fill=WHITE)
            elif kind == 1:  # pixel square puff
                td.rectangle([cx - r, cy - r, cx + r - 1, cy + r - 1], fill=col)
            elif kind == 2:  # energy ring/cross
                td.rectangle([cx - r, cy - 1, cx + r, cy + 1], fill=col)
                td.rectangle([cx - 1, cy - r, cx + 1, cy + r], fill=col)
            else:  # explosion burst
                td.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col)
                if r >= 3:
                    td.rectangle([cx - 1, cy - 1, cx + 1, cy + 1], fill=WHITE)
            particles.paste(tile, (frame * 16, kind * 16))
    particles.save(opt_dir / "particles.png")


if __name__ == "__main__":
    make_weapons()
    make_items()
    make_vehicles_and_particles()
    print("Generated cohesive 32x32 pixel art in assets/weapons/, assets/items/, and assets/optimized/.")
