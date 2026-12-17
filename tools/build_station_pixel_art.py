#!/usr/bin/env python3
"""Builds assets/station/station_hub_art.png (576x368, 16 colors) in the exact
clean, bold-outlined, flat-shaded Aseprite pixel-art style of One More Orbit's
human-authored sprites (astronauta, zeka_bar_backdrop, pc_quebrado, lata, etc.).

Rendered at 2x integer scale (1152x736) so every art pixel matches the 32x32
sprites (also rendered at 2x) 1:1 with zero mixels and zero AI noise.
"""
from __future__ import annotations

import math
from PIL import Image, ImageDraw

W, H = 576, 368

# 16-color palette sampled directly from the game's real sprites:
# pixil-frame-0, andrezam_sheet, m8_sheet, zeka_bar_backdrop, lata(1), pc_quebrado
C = {
    "outline":    (14, 13, 28),    # 0  #0e0d1c - space & crisp 1px outlines
    "navy":       (28, 33, 58),    # 1  #1c213a - deep steel / workshop floor
    "slate_dk":   (48, 58, 92),    # 2  #303a5c - mid-dark steel / deck plate
    "slate_md":   (82, 102, 144),  # 3  #526690 - mid steel / wall front
    "slate_lt":   (142, 168, 206), # 4  #8ea8ce - steel top bevel / highlight
    "ice":        (193, 217, 242), # 5  #c1d9f2 - bright specular / astronaut match
    "burg_dk":    (60, 30, 36),    # 6  #3c1e24 - bar floor dark / shadow
    "burg_md":    (91, 49, 56),    # 7  #5b3138 - zeka_bar_backdrop wall exact
    "wood_dk":    (82, 35, 23),    # 8  #522317 - zeka_bar_backdrop wood dark
    "wood_md":    (136, 70, 50),   # 9  #884632 - zeka_bar_backdrop wood mid
    "copper":     (182, 114, 56),  # 10 #b67238 - copper / warm trim / Mars mid
    "gold":       (244, 196, 98),  # 11 #f4c462 - warm lamp / brass / caution
    "crimson":    (158, 54, 60),   # 12 #9e363c - Zé-K vest / sofa / rug / Mars
    "teal_dk":    (38, 74, 88),    # 13 #264a58 - archive floor & screen dark
    "cyan":       (66, 198, 202),  # 14 #42c6ca - M-8 / terminal / core glow
    "cream":      (247, 245, 186), # 15 #f7f5ba - pc_quebrado cream / lamp core
}

# Exact deck polygon in 576x368 space (world / 2)
DECK_POLY = [
    (228, 48), (348, 48), (360, 60), (360, 116),
    (380, 132), (384, 160), (520, 160), (534, 174),
    (534, 292), (520, 306), (384, 306), (370, 326),
    (206, 326), (192, 324), (56, 324), (42, 310),
    (42, 134), (56, 120), (216, 120), (216, 60),
]


def px(img: Image.Image, x: int, y: int, col: tuple[int, int, int]) -> None:
    if 0 <= x < W and 0 <= y < H:
        img.putpixel((x, y), col)


def hline(img: Image.Image, x0: int, x1: int, y: int, col: tuple[int, int, int]) -> None:
    for x in range(max(0, x0), min(W, x1 + 1)):
        if 0 <= y < H:
            img.putpixel((x, y), col)


def vline(img: Image.Image, x: int, y0: int, y1: int, col: tuple[int, int, int]) -> None:
    if 0 <= x < W:
        for y in range(max(0, y0), min(H, y1 + 1)):
            img.putpixel((x, y), col)


def fill_rect(img: Image.Image, x: int, y: int, w: int, h: int, col: tuple[int, int, int]) -> None:
    d = ImageDraw.Draw(img)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=col)


def rounded_box(img: Image.Image, x: int, y: int, w: int, h: int, fill, outline=None) -> None:
    """Crisp pixel-art rounded rectangle (1px cut corners, Aseprite style)."""
    x2, y2 = x + w - 1, y + h - 1
    fill_rect(img, x + 1, y, w - 2, h, fill)
    fill_rect(img, x, y + 1, w, h - 2, fill)
    if outline is not None:
        hline(img, x + 1, x2 - 1, y, outline)
        hline(img, x + 1, x2 - 1, y2, outline)
        vline(img, x, y + 1, y2 - 1, outline)
        vline(img, x2, y + 1, y2 - 1, outline)
        px(img, x + 1, y + 1, outline)
        px(img, x2 - 1, y + 1, outline)
        px(img, x + 1, y2 - 1, outline)
        px(img, x2 - 1, y2 - 1, outline)


def draw_space_background(img: Image.Image) -> None:
    """Clean indie space backdrop with organic pixel star clusters and spherical pixel Mars."""
    fill_rect(img, 0, 0, W, H, C["outline"])

    # Subtle organic pixel-art space dust wisps (irregular small clusters, zero ellipses)
    dust_clusters = [
        (56, 48), (64, 52), (76, 46), (88, 54), (96, 48),
        (430, 86), (442, 92), (452, 84), (492, 98), (506, 94), (518, 102),
        (36, 336), (52, 342), (68, 338), (476, 342), (492, 336), (510, 344),
    ]
    for dx, dy in dust_clusters:
        fill_rect(img, dx, dy, 8, 3, C["navy"])
        fill_rect(img, dx + 3, dy - 1, 5, 5, C["navy"])
        fill_rect(img, dx + 6, dy + 1, 6, 2, C["navy"])

    # Crisp hand-placed pixel stars (1px dots & tiny 4-point cross stars)
    stars_1px = [
        (24, 22, "slate_lt"), (64, 78, "slate_md"), (110, 34, "ice"),
        (158, 66, "slate_md"), (188, 28, "cream"), (392, 36, "ice"),
        (424, 88, "slate_md"), (546, 40, "ice"), (554, 128, "slate_lt"),
        (18, 178, "slate_md"), (22, 266, "ice"), (34, 346, "slate_lt"),
        (142, 352, "cream"), (260, 354, "slate_md"), (418, 348, "ice"),
        (524, 344, "slate_lt"), (558, 240, "slate_md"), (14, 96, "cream"),
        (402, 118, "slate_lt"), (176, 98, "slate_md"), (544, 312, "cream"),
        (134, 18, "slate_md"), (234, 16, "slate_lt"), (346, 20, "slate_md"),
        (518, 24, "slate_md"), (32, 146, "slate_md"), (552, 186, "ice"),
    ]
    for sx, sy, cname in stars_1px:
        px(img, sx, sy, C[cname])

    cross_stars = [
        (48, 46, "ice", "slate_md"),
        (414, 52, "cream", "copper"),
        (552, 82, "ice", "slate_md"),
        (20, 312, "ice", "slate_md"),
        (506, 350, "cream", "slate_md"),
    ]
    for sx, sy, core, arm in cross_stars:
        px(img, sx, sy, C[core])
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            px(img, sx + dx, sy + dy, C[arm])

    # Crisp 16-color spherical pixel Mars in upper-right (curved terminator + organic craters)
    mx, my, mr = 468, 68, 21
    d = ImageDraw.Draw(img)
    d.ellipse([mx - mr - 1, my - mr - 1, mx + mr + 1, my + mr + 1], fill=C["outline"])
    lx, ly = -0.52, -0.48
    for y in range(my - mr, my + mr + 1):
        for x in range(mx - mr, mx + mr + 1):
            nx, ny = (x - mx) / mr, (y - my) / mr
            r2 = nx * nx + ny * ny
            if r2 > 1.0:
                continue
            nz = math.sqrt(max(0.0, 1.0 - r2))
            # True spherical Lambertian dot product -> natural curved crescent!
            dot = nx * lx + ny * ly + nz * 0.70
            # Subtle organic surface variation
            wobble = 0.08 * math.sin(nx * 5.0 + ny * 3.0)
            v = dot + wobble
            if v > 0.78:
                col = C["gold"]
            elif v > 0.50:
                col = C["copper"]
            elif v > 0.22:
                col = C["crimson"]
            elif v > -0.04:
                col = C["burg_md"]
            else:
                col = C["burg_dk"]
            px(img, x, y, col)
    # Organic pixel craters with lit rim
    for cx, cy, cr, ccol, rim in [
        (mx - 6, my - 5, 4, C["crimson"], C["gold"]),
        (mx + 4, my - 8, 3, C["burg_md"], C["copper"]),
        (mx - 8, my + 6, 3, C["burg_dk"], C["crimson"]),
        (mx + 6, my + 4, 2, C["burg_dk"], C["burg_md"]),
    ]:
        d.ellipse([cx - cr, cy - cr, cx + cr, cy + cr], fill=ccol)
        px(img, cx + cr - 1, cy + cr - 1, rim)


def draw_exterior_hull_props(img: Image.Image) -> None:
    """Chunky outlined thrusters, docking struts, and antennas outside the hull."""
    # Bottom 3 main thrusters
    for tx in (120, 260, 316, 456):
        ty = 324 if tx < 380 else 306
        # Housing
        rounded_box(img, tx - 14, ty - 2, 28, 12, C["slate_dk"], C["outline"])
        hline(img, tx - 12, tx + 11, ty, C["slate_md"])
        # Nozzle
        fill_rect(img, tx - 10, ty + 9, 20, 6, C["navy"])
        hline(img, tx - 11, tx + 10, ty + 15, C["outline"])
        vline(img, tx - 11, ty + 9, ty + 14, C["outline"])
        vline(img, tx + 10, ty + 9, ty + 14, C["outline"])
        # Glowing cyan ion vent
        fill_rect(img, tx - 7, ty + 11, 14, 3, C["cyan"])
        hline(img, tx - 5, tx + 4, ty + 12, C["ice"])

    # North dock side stabilizers
    for sx, flip in [(194, -1), (366, 1)]:
        rounded_box(img, sx, 74, 22, 12, C["slate_dk"], C["outline"])
        hline(img, sx + 2, sx + 19, 76, C["slate_lt"])
        hline(img, sx + 2, sx + 19, 78, C["slate_md"])
        px(img, sx + (4 if flip < 0 else 17), 81, C["cyan"])

    # Left hull airlock rib
    rounded_box(img, 30, 196, 14, 52, C["slate_dk"], C["outline"])
    vline(img, 32, 198, 245, C["slate_md"])
    vline(img, 34, 200, 243, C["slate_lt"])
    for ry in (208, 222, 236):
        hline(img, 35, 40, ry, C["navy"])

    # Small exterior communication antennas (clean 1px stems + glowing tips)
    for ax, ay in [(76, 114), (440, 152), (496, 152)]:
        vline(img, ax, ay - 12, ay, C["slate_lt"])
        vline(img, ax - 1, ay - 12, ay, C["outline"])
        vline(img, ax + 1, ay - 12, ay, C["outline"])
        px(img, ax, ay - 13, C["gold"] if ax > 400 else C["cyan"])


def build_deck_mask() -> Image.Image:
    mask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(mask).polygon(DECK_POLY, fill=255)
    return mask


def draw_hull_and_floors(img: Image.Image, deck_mask: Image.Image) -> None:
    """Draws the thick beveled pixel-art hull shell and calm 16x16 (=32x32 screen) floor tiles."""
    d = ImageDraw.Draw(img)

    # Outer dark outline + thick beveled hull rim (expand deck polygon slightly via morphological dilation)
    # Build dilated masks for outer hull (thickness 8px) and outline (thickness 10px)
    from PIL import ImageFilter
    hull_outer = deck_mask.filter(ImageFilter.MaxFilter(15))
    hull_edge = deck_mask.filter(ImageFilter.MaxFilter(17))
    hull_inner_bevel = deck_mask.filter(ImageFilter.MaxFilter(7))

    # Paint hull exterior layers cleanly
    for y in range(H):
        for x in range(W):
            if deck_mask.getpixel((x, y)) > 0:
                continue
            if hull_inner_bevel.getpixel((x, y)) > 0:
                # Top-lit inner rim
                img.putpixel((x, y), C["slate_lt"] if y < 290 else C["slate_dk"])
            elif hull_outer.getpixel((x, y)) > 0:
                # Main hull plating with subtle panel seam every 32px
                if x % 32 == 0 or y % 32 == 0:
                    img.putpixel((x, y), C["navy"])
                else:
                    img.putpixel((x, y), C["slate_md"] if y < 250 else C["slate_dk"])
            elif hull_edge.getpixel((x, y)) > 0:
                img.putpixel((x, y), C["outline"])

    # Fill calm, uncluttered modular 16x16 (=32x32 screen) floor tiles per zone
    for y in range(48, 330):
        for x in range(40, 536):
            if deck_mask.getpixel((x, y)) == 0:
                continue
            tx, ty = x // 16, y // 16
            lx, ly = x % 16, y % 16

            # Determine room zone
            if x >= 380:
                # BAR ÚLTIMO TURNO: warm dark wood planks matching zeka_bar_backdrop
                plank_row = y % 8
                plank_off = ((y // 8) % 2) * 12
                plank_col = (x + plank_off) % 24
                if plank_row == 0 or plank_col == 0:
                    col = C["outline"] if (plank_row == 0 and (y // 8) % 2 == 0) else C["burg_dk"]
                elif plank_row == 1:
                    col = C["burg_md"] if (tx + ty) % 3 == 0 else C["wood_dk"]
                else:
                    col = C["wood_dk"] if ((tx * 3 + ty) % 5 == 0 and lx in (4, 5, 6) and ly in (3, 4)) else C["burg_dk"]
                img.putpixel((x, y), col)
            elif x < 204 and y >= 256:
                # ACERVO (SW): calm deep-teal lab tiles
                if lx == 0 or ly == 0:
                    col = C["navy"]
                elif lx == 1 and ly == 1:
                    col = C["slate_dk"]
                else:
                    col = C["teal_dk"] if (tx + ty) % 2 == 0 else (34, 62, 76) if False else C["teal_dk"]
                # Keep strictly in 16-color palette
                if lx == 14 and ly == 14 and (tx + ty) % 2 == 0:
                    col = C["navy"]
                img.putpixel((x, y), col)
            else:
                # WORKSHOP (West) & CENTRAL PLAZA & NORTH DOCK: calm, unified steel deck plates (zero checkerboard)
                if lx == 0 or ly == 0:
                    col = C["outline"]
                elif (lx == 2 and ly == 2) or (lx == 13 and ly == 13):
                    # Subtle corner bolt only on sparse tiles so floor stays super calm
                    col = C["slate_dk"] if (tx * 7 + ty * 3) % 5 == 0 else C["navy"]
                elif ly == 1 and lx in (4, 5, 6, 7) and (tx + ty * 2) % 4 == 0:
                    # Occasional subtle floor scuff / plate lip
                    col = C["slate_dk"]
                else:
                    col = C["navy"]
                img.putpixel((x, y), col)

    # Crisp 1px inner perimeter outline along the deck border
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if deck_mask.getpixel((x, y)) > 0:
                if (
                    deck_mask.getpixel((x - 1, y)) == 0
                    or deck_mask.getpixel((x + 1, y)) == 0
                    or deck_mask.getpixel((x, y - 1)) == 0
                    or deck_mask.getpixel((x, y + 1)) == 0
                ):
                    img.putpixel((x, y), C["outline"])


def draw_back_walls(img: Image.Image) -> None:
    """2.5D top-down north interior walls (clean flat shaded bands with 1px outlines, matching zeka_bar_backdrop)."""
    # 1. West Workshop north wall (x=48..200, y=120..136)
    fill_rect(img, 48, 120, 154, 16, C["slate_dk"])
    hline(img, 48, 201, 120, C["outline"])
    hline(img, 48, 201, 121, C["slate_lt"])
    hline(img, 48, 201, 122, C["slate_md"])
    hline(img, 48, 201, 134, C["navy"])
    hline(img, 48, 201, 135, C["outline"])
    # Wall ribbing & cyan accent lamps
    for wx in range(60, 196, 24):
        vline(img, wx, 123, 134, C["navy"])
        hline(img, wx + 6, wx + 12, 125, C["cyan"])
        hline(img, wx + 7, wx + 11, 126, C["ice"])

    # 2. Bar Último Turno north wall (x=384..526, y=160..192) — DIRECTLY inspired by zeka_bar_backdrop.png!
    fill_rect(img, 384, 160, 142, 32, C["burg_md"])
    hline(img, 384, 525, 160, C["outline"])
    hline(img, 384, 525, 161, C["copper"])   # warm wooden crown molding
    hline(img, 384, 525, 162, C["wood_md"])
    hline(img, 384, 525, 163, C["wood_dk"])
    hline(img, 384, 525, 164, C["outline"])
    # Baseboard molding at bottom of bar wall
    hline(img, 384, 525, 189, C["wood_dk"])
    hline(img, 384, 525, 190, C["outline"])
    hline(img, 384, 525, 191, C["burg_dk"])  # soft contact shadow on floor

    # 3. North Dock back wall (x=222..354, y=48..66)
    fill_rect(img, 222, 48, 132, 18, C["slate_dk"])
    hline(img, 222, 353, 48, C["outline"])
    hline(img, 222, 353, 49, C["slate_lt"])
    hline(img, 222, 353, 50, C["slate_md"])
    hline(img, 222, 353, 64, C["navy"])
    hline(img, 222, 353, 65, C["outline"])
    # Dock hazard caution trim
    for hx in range(230, 346, 8):
        fill_rect(img, hx, 60, 4, 3, C["gold"])
        fill_rect(img, hx + 4, 60, 4, 3, C["outline"])


def draw_partitions(img: Image.Image) -> None:
    """Clean outlined interior partition walls matching exact PARTITIONS rects (world/2)."""
    walls = [
        (200, 120, 8, 72),   # West-Center upper
        (200, 272, 8, 52),   # West-Center lower
        (376, 160, 8, 36),   # Center-Bar upper
        (376, 268, 8, 36),   # Center-Bar lower
        (44, 252, 86, 12),   # Archive north divider
    ]
    for wx, wy, ww, wh in walls:
        fill_rect(img, wx, wy, ww, wh, C["slate_dk"])
        # 1px outline
        hline(img, wx, wx + ww - 1, wy, C["outline"])
        hline(img, wx, wx + ww - 1, wy + wh - 1, C["outline"])
        vline(img, wx, wy, wy + wh - 1, C["outline"])
        vline(img, wx + ww - 1, wy, wy + wh - 1, C["outline"])
        if ww > wh:
            # Horizontal wall: top bevel + front face
            hline(img, wx + 1, wx + ww - 2, wy + 1, C["slate_lt"])
            hline(img, wx + 1, wx + ww - 2, wy + 2, C["slate_md"])
            hline(img, wx + 1, wx + ww - 2, wy + wh - 2, C["navy"])
            # Subtle cyan stripe on archive divider
            hline(img, wx + 8, wx + 28, wy + 5, C["cyan"])
            hline(img, wx + 52, wx + 74, wy + 5, C["cyan"])
        else:
            # Vertical wall: clean bevel + amber indicator pips
            vline(img, wx + 1, wy + 1, wy + wh - 2, C["slate_lt"])
            vline(img, wx + 2, wy + 1, wy + wh - 2, C["slate_md"])
            vline(img, wx + ww - 2, wy + 1, wy + wh - 2, C["navy"])
            for py in range(wy + 10, wy + wh - 8, 16):
                fill_rect(img, wx + 3, py, 2, 4, C["gold"])


def draw_grates_and_central_deck(img: Image.Image) -> None:
    """Clean pixel-art floor grates, octagonal central pad, and docking bay markings."""
    # Grated walkways connecting Central Plaza to West, East, and North Dock
    grates = [
        (196, 212, 32, 36, "v"),  # West doorway grate
        (352, 212, 32, 36, "v"),  # East (Bar) doorway grate
        (268, 126, 40, 42, "h"),  # North Dock ramp grate
        (268, 280, 40, 38, "h"),  # South maintenance grate
    ]
    for gx, gy, gw, gh, orient in grates:
        fill_rect(img, gx, gy, gw, gh, C["outline"])
        fill_rect(img, gx + 1, gy + 1, gw - 2, gh - 2, C["slate_dk"])
        if orient == "v":
            for sx in range(gx + 3, gx + gw - 2, 4):
                vline(img, sx, gy + 2, gy + gh - 3, C["navy"])
                vline(img, sx + 1, gy + 2, gy + gh - 3, C["slate_md"])
        else:
            for sy in range(gy + 3, gy + gh - 2, 4):
                hline(img, gx + 2, gx + gw - 3, sy, C["navy"])
                hline(img, gx + 2, gx + gw - 3, sy + 1, C["slate_md"])
        # Side caution ticks
        if orient == "v":
            fill_rect(img, gx + 2, gy + 4, 4, 2, C["gold"])
            fill_rect(img, gx + 2, gy + gh - 6, 4, 2, C["gold"])

    # Central rounded deck hub pad (hand-pixeled beveled steel deck with recessed corner bolts, not a stark octagon)
    cx, cy = 288, 224
    rounded_box(img, cx - 48, cy - 48, 96, 96, C["slate_dk"], C["outline"])
    rounded_box(img, cx - 45, cy - 45, 90, 90, C["navy"], C["slate_md"])
    # Subtle recessed corner deck bolts + short floor conduits
    for bx, by in [(cx - 38, cy - 38), (cx + 34, cy - 38), (cx - 38, cy + 34), (cx + 34, cy + 34)]:
        fill_rect(img, bx, by, 4, 4, C["slate_dk"])
        px(img, bx + 1, by + 1, C["slate_lt"])
    d = ImageDraw.Draw(img)

    # Central recessed landing ring (clean pixel-art medallion with 4 cardinal pips)
    for r, col in [(26, C["outline"]), (25, C["slate_md"]), (23, C["slate_dk"]), (20, C["outline"]), (19, C["navy"])]:
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col)
    # Subtle cyan & gold cardinal status pips
    for dx, dy in [(0, -23), (0, 23), (-23, 0), (23, 0)]:
        fill_rect(img, cx + dx - 2, cy + dy - 1, 4, 3, C["cyan"])
        px(img, cx + dx, cy + dy, C["ice"])
    # Guide lights leading north to the Rocket Dock
    for i, gy in enumerate((188, 174, 160, 146, 132)):
        col = C["cyan"] if i % 2 == 0 else C["gold"]
        fill_rect(img, cx - 2, gy - 1, 5, 3, C["outline"])
        fill_rect(img, cx - 1, gy, 3, 1, col)

    # North Dock launch bay frame around the rocket (world 512,118,128,96 -> art 256,59,64,48)
    # Framing rails + caution pad without competing with the rocket sprite
    for rx in (250, 322):
        fill_rect(img, rx, 66, 6, 46, C["slate_dk"])
        hline(img, rx, rx + 5, 66, C["outline"])
        hline(img, rx, rx + 5, 111, C["outline"])
        vline(img, rx, 66, 111, C["outline"])
        vline(img, rx + 5, 66, 111, C["outline"])
        vline(img, rx + 1, 67, 110, C["slate_lt"])
        fill_rect(img, rx + 2, 84, 2, 6, C["gold"])
    # Launch bay south caution strip
    for bx in range(256, 320, 8):
        fill_rect(img, bx, 115, 5, 3, C["gold"])
        fill_rect(img, bx + 5, 115, 3, 3, C["outline"])


def draw_barrel_prop(img: Image.Image, x: int, y: int) -> None:
    """Mini outlined metal barrel directly echoing assets/assets-human/lata(1).png."""
    # Shadow
    fill_rect(img, x + 1, y + 14, 12, 3, C["outline"])
    # Barrel silhouette (12x15)
    rounded_box(img, x, y, 12, 15, C["slate_md"], C["outline"])
    # Top rim ellipse
    fill_rect(img, x + 2, y + 1, 8, 3, C["slate_lt"])
    hline(img, x + 3, x + 8, y + 2, C["ice"])
    # Left highlight & right shadow (clean cluster shading like lata(1).png!)
    fill_rect(img, x + 2, y + 4, 4, 9, C["slate_lt"])
    fill_rect(img, x + 2, y + 5, 2, 7, C["ice"])
    fill_rect(img, x + 7, y + 4, 3, 9, C["slate_dk"])
    # Two horizontal barrel ribs
    hline(img, x + 1, x + 10, y + 6, C["ice"])
    hline(img, x + 1, x + 10, y + 7, C["slate_dk"])
    hline(img, x + 1, x + 10, y + 10, C["ice"])
    hline(img, x + 1, x + 10, y + 11, C["slate_dk"])


def draw_brothers_workshop_area(img: Image.Image) -> None:
    """Unified twin-brothers shop: ANDR-É (Ferreiro) & M-8 (Armeiro) sharing one long
    counter (72,160,102,21 -> world 144,320,204,42) and one joined tool+weapon wall rack."""
    # Two lata-style barrels tucked cleanly by the west wall
    draw_barrel_prop(img, 48, 150)
    draw_barrel_prop(img, 48, 170)

    # 1. Unified back-wall board behind BOTH brothers (forge pegboard + weapon rack)
    rx, ry, rw, rh = 76, 125, 94, 23
    rounded_box(img, rx, ry, rw, rh, C["navy"], C["outline"])
    fill_rect(img, rx + 2, ry + 2, rw - 4, rh - 4, C["navy"])
    hline(img, rx + 2, rx + rw - 3, ry + 1, C["slate_lt"])
    # Center divider seam between Ferreiro's tools (left) and Armeiro's guns (right)
    vline(img, rx + 46, ry + 2, ry + rh - 3, C["slate_dk"])
    vline(img, rx + 47, ry + 2, ry + rh - 3, C["outline"])
    # Left half: Ferreiro's hanging forge tools (hammer, wrench, copper gear, blueprint)
    hline(img, rx + 4, rx + 44, ry + 11, C["slate_dk"])
    # Hanging forge hammer
    fill_rect(img, rx + 8, ry + 4, 8, 4, C["slate_lt"])
    hline(img, rx + 9, rx + 14, ry + 4, C["ice"])
    fill_rect(img, rx + 11, ry + 8, 2, 9, C["copper"])
    # Hanging wrench
    fill_rect(img, rx + 21, ry + 5, 3, 12, C["slate_lt"])
    fill_rect(img, rx + 20, ry + 4, 5, 2, C["ice"])
    px(img, rx + 22, ry + 4, C["navy"])
    # Copper gear + small cyan blueprint card
    rounded_box(img, rx + 30, ry + 4, 11, 7, C["teal_dk"], C["outline"])
    hline(img, rx + 32, rx + 38, ry + 6, C["cyan"])
    hline(img, rx + 32, rx + 36, ry + 8, C["ice"])
    fill_rect(img, rx + 31, ry + 14, 9, 5, C["copper"])
    hline(img, rx + 33, rx + 37, ry + 15, C["gold"])

    # Right half: Armeiro's weapon rack (rifle, plasma SMG, shotgun)
    hline(img, rx + 49, rx + rw - 4, ry + 11, C["slate_dk"])
    # Rifle (top row)
    fill_rect(img, rx + 53, ry + 5, 20, 3, C["slate_lt"])
    fill_rect(img, rx + 53, ry + 6, 7, 3, C["copper"])
    fill_rect(img, rx + 73, ry + 5, 8, 2, C["ice"])
    px(img, rx + 64, ry + 4, C["cyan"])
    # Plasma SMG (bottom left)
    fill_rect(img, rx + 52, ry + 14, 15, 4, C["slate_md"])
    fill_rect(img, rx + 56, ry + 14, 7, 2, C["cyan"])
    fill_rect(img, rx + 56, ry + 18, 3, 2, C["slate_dk"])
    # Shotgun (bottom right)
    fill_rect(img, rx + 71, ry + 14, 17, 3, C["slate_lt"])
    fill_rect(img, rx + 71, ry + 15, 6, 3, C["wood_md"])
    hline(img, rx + 78, rx + 86, ry + 13, C["ice"])

    # 2. Unified shared counter (cut out by the counter sprites in station.tscn so both brothers stand behind it)
    x, y, w, h = 72, 160, 102, 21
    fill_rect(img, x + 2, y + h, w - 4, 2, C["outline"])
    rounded_box(img, x, y, w, h, C["slate_dk"], C["outline"])
    # Continuous counter tabletop
    fill_rect(img, x + 1, y + 1, w - 2, 8, C["slate_lt"])
    hline(img, x + 2, x + w - 3, y + 1, C["ice"])
    hline(img, x + 1, x + w - 2, y + 8, C["slate_md"])
    hline(img, x + 1, x + w - 2, y + 9, C["outline"])
    # Continuous bolted front panel
    fill_rect(img, x + 1, y + 10, w - 2, h - 11, C["slate_md"])
    hline(img, x + 1, x + w - 2, y + h - 3, C["navy"])
    # Center twin-brother reinforcement pillar & shared warm desk light
    vline(img, x + 50, y + 10, y + h - 2, C["outline"])
    vline(img, x + 51, y + 10, y + h - 2, C["slate_lt"])
    vline(img, x + 52, y + 10, y + h - 2, C["outline"])
    rounded_box(img, x + 47, y + 2, 8, 5, C["gold"], C["outline"])
    fill_rect(img, x + 49, y + 3, 4, 2, C["cream"])

    # Left half (ANDR-É Ferreiro): copper coil, blueprint pad, wrench
    rounded_box(img, x + 6, y + 2, 11, 5, C["copper"], C["outline"])
    hline(img, x + 8, x + 14, y + 3, C["gold"])
    rounded_box(img, x + 22, y + 2, 13, 5, C["teal_dk"], C["outline"])
    hline(img, x + 24, x + 32, y + 4, C["cyan"])
    hline(img, x + 38, x + 44, y + 4, C["gold"])
    for rx_riv in (x + 10, x + 24, x + 38):
        px(img, rx_riv, y + 14, C["gold"])
        px(img, rx_riv, y + 17, C["navy"])

    # Right half (M-8 Armeiro): cyan calibration screen, ammo case
    rounded_box(img, x + 60, y + 2, 14, 5, C["teal_dk"], C["outline"])
    hline(img, x + 62, x + 71, y + 4, C["cyan"])
    rounded_box(img, x + 82, y + 2, 12, 5, C["copper"], C["outline"])
    hline(img, x + 84, x + 91, y + 3, C["gold"])
    for lx in (x + 62, x + 76, x + 90):
        px(img, lx, y + 14, C["cyan"])
        px(img, lx, y + 17, C["navy"])


def draw_archive_area(img: Image.Image) -> None:
    """Southwest Archive: retro PC desk directly inspired by assets/assets-human/pc_quebrado.png + locker."""
    # 1. Steel archive locker (45, 264, 22, 24)
    lx, ly, lw, lh = 45, 264, 22, 24
    fill_rect(img, lx + 1, ly + lh, lw - 2, 2, C["outline"])
    rounded_box(img, lx, ly, lw, lh, C["slate_dk"], C["outline"])
    fill_rect(img, lx + 2, ly + 2, lw - 4, 4, C["slate_lt"])
    # Two locker doors
    fill_rect(img, lx + 2, ly + 7, 8, 15, C["slate_md"])
    fill_rect(img, lx + 12, ly + 7, 8, 15, C["slate_md"])
    vline(img, lx + 10, ly + 7, ly + 22, C["outline"])
    vline(img, lx + 11, ly + 7, ly + 22, C["navy"])
    # Handles + vents
    vline(img, lx + 8, ly + 13, ly + 15, C["gold"])
    vline(img, lx + 13, ly + 13, ly + 15, C["gold"])
    hline(img, lx + 4, lx + 7, ly + 9, C["navy"])
    hline(img, lx + 14, lx + 17, ly + 9, C["navy"])

    # 2. Working retro PC desk modeled directly on pc_quebrado.png (72, 265, 32, 26)
    dx, dy, dw, dh = 72, 265, 32, 26
    # Desk legs & drawers
    fill_rect(img, dx + 1, dy + 16, dw - 2, 10, C["slate_dk"])
    hline(img, dx, dx + dw - 1, dy + 25, C["outline"])
    vline(img, dx, dy + 15, dy + 25, C["outline"])
    vline(img, dx + dw - 1, dy + 15, dy + 25, C["outline"])
    # Drawer block on right
    fill_rect(img, dx + 16, dy + 17, 14, 7, C["slate_md"])
    hline(img, dx + 17, dx + 28, dy + 20, C["outline"])
    hline(img, dx + 21, dx + 24, dy + 18, C["navy"])
    hline(img, dx + 21, dx + 24, dy + 22, C["navy"])
    # Cream desktop surface (matching pc_quebrado.png!)
    rounded_box(img, dx, dy + 9, dw, 8, C["cream"], C["outline"])
    hline(img, dx + 2, dx + dw - 3, dy + 15, C["gold"])
    # Chunky cream CRT monitor (matching pc_quebrado.png!)
    rounded_box(img, dx + 4, dy, 16, 12, C["cream"], C["outline"])
    fill_rect(img, dx + 6, dy + 2, 12, 8, C["teal_dk"])
    # Glowing cyan text lines on screen
    hline(img, dx + 8, dx + 14, dy + 4, C["cyan"])
    hline(img, dx + 8, dx + 12, dy + 6, C["ice"])
    px(img, dx + 15, dy + 8, C["gold"])
    # Mini keyboard in front of monitor
    rounded_box(img, dx + 6, dy + 12, 11, 4, C["ice"], C["outline"])
    # Vertical PC tower on right side of desk
    rounded_box(img, dx + 22, dy + 3, 7, 11, C["cream"], C["outline"])
    hline(img, dx + 24, dx + 26, dy + 5, C["slate_md"])
    px(img, dx + 25, dy + 11, C["cyan"])


def draw_bar_area(img: Image.Image) -> None:
    """Bar Último Turno: directly matching assets/station/zeka_bar_backdrop.png!"""
    # 1. Warm woven crimson rug in center of bar floor (with fringe tassels & diamond weave)
    rx, ry, rw, rh = 414, 230, 92, 38
    # Subtle woven fringe tassels on left & right edges
    for fy in range(ry + 2, ry + rh - 2, 3):
        hline(img, rx - 3, rx - 1, fy, C["copper"])
        hline(img, rx + rw, rx + rw + 2, fy, C["copper"])
    rounded_box(img, rx, ry, rw, rh, C["burg_md"], C["outline"])
    fill_rect(img, rx + 2, ry + 2, rw - 4, rh - 4, C["crimson"])
    fill_rect(img, rx + 5, ry + 5, rw - 10, rh - 10, C["burg_md"])
    # Subtle golden rug trim + woven center motif
    hline(img, rx + 4, rx + rw - 5, ry + 4, C["copper"])
    hline(img, rx + 4, rx + rw - 5, ry + rh - 5, C["copper"])
    vline(img, rx + 4, ry + 4, ry + rh - 5, C["copper"])
    vline(img, rx + rw - 5, ry + 4, ry + rh - 5, C["copper"])
    for dx in (-22, 0, 22):
        mx, my = rx + rw // 2 + dx, ry + rh // 2
        for k in range(5):
            px(img, mx - 4 + k, my - k, C["crimson"])
            px(img, mx + 4 - k, my - k, C["crimson"])
            px(img, mx - 4 + k, my + k, C["crimson"])
            px(img, mx + 4 - k, my + k, C["crimson"])
        px(img, mx, my, C["copper"])

    # Two cozy bar stools flanking the player's interaction spot in front of Zé-K's counter
    for sx in (430, 482):
        sy = 220
        rounded_box(img, sx, sy, 10, 8, C["crimson"], C["outline"])
        hline(img, sx + 2, sx + 7, sy + 1, C["copper"])
        fill_rect(img, sx + 3, sy + 8, 4, 2, C["slate_dk"])

    # 2. Back wall bottle & glass shelves (directly inspired by zeka_bar_backdrop.png)
    # Upper bottle shelf (x=420..490, y=174)
    fill_rect(img, 420, 174, 70, 3, C["wood_dk"])
    hline(img, 420, 489, 173, C["outline"])
    hline(img, 420, 489, 177, C["outline"])
    # Distinct pixel bottles on top shelf
    bottles = [
        (424, 7, C["copper"]), (431, 8, C["cyan"]), (438, 6, C["crimson"]),
        (445, 9, C["slate_lt"]), (453, 7, C["gold"]), (460, 8, C["teal_dk"]),
        (468, 6, C["crimson"]), (475, 8, C["ice"]), (482, 7, C["copper"]),
    ]
    for bx, bh, bcol in bottles:
        fill_rect(img, bx, 173 - bh, 4, bh, bcol)
        vline(img, bx - 1, 174 - bh, 172, C["outline"])
        vline(img, bx + 4, 174 - bh, 172, C["outline"])
        px(img, bx + 1, 172 - bh, C["outline"])
        px(img, bx + 2, 172 - bh, C["cream"])  # bottle neck highlight

    # Lower glass shelf (x=424..486, y=184)
    fill_rect(img, 424, 184, 62, 2, C["wood_dk"])
    hline(img, 424, 485, 186, C["outline"])
    for gx in range(428, 482, 9):
        fill_rect(img, gx, 180, 4, 4, C["ice"])
        px(img, gx + 1, 181, C["burg_md"])

    # 3. Viewport window on bar north wall looking out at Mars (x=496..522, y=166..182)
    rounded_box(img, 496, 166, 26, 16, C["outline"], C["outline"])
    fill_rect(img, 497, 167, 24, 14, C["slate_dk"])
    fill_rect(img, 499, 169, 20, 10, C["outline"])
    px(img, 502, 172, C["ice"])
    px(img, 506, 176, C["cream"])
    # Mini Mars in porthole
    ImageDraw.Draw(img).ellipse([510, 170, 517, 177], fill=C["crimson"])
    ImageDraw.Draw(img).ellipse([510, 170, 514, 174], fill=C["copper"])

    # 4. Bar counter (visual rect 422,198,76,20 -> world 844,396,152,40)
    # Cut out by the counter sprites in station.tscn so ZÉ-K stands behind it!
    bx, by, bw, bh = 422, 198, 76, 20
    fill_rect(img, bx + 2, by + bh, bw - 4, 2, C["outline"])
    rounded_box(img, bx, by, bw, bh, C["wood_dk"], C["outline"])
    # Rich wooden bar top (matching zeka_bar_backdrop.png!)
    fill_rect(img, bx + 1, by + 1, bw - 2, 7, C["wood_md"])
    hline(img, bx + 2, bx + bw - 3, by + 1, C["copper"])
    hline(img, bx + 1, bx + bw - 2, by + 7, C["wood_dk"])
    hline(img, bx + 1, bx + bw - 2, by + 8, C["outline"])
    # Front crimson/burgundy panel + brass footrail
    fill_rect(img, bx + 1, by + 9, bw - 2, bh - 10, C["burg_md"])
    fill_rect(img, bx + 4, by + 11, bw - 8, 4, C["crimson"])
    hline(img, bx + 4, bx + bw - 5, by + bh - 3, C["gold"])
    hline(img, bx + 4, bx + bw - 5, by + bh - 2, C["copper"])
    # Two mugs on the bar counter
    for mx, mcol in [(bx + 12, C["cream"]), (bx + 60, C["cyan"])]:
        fill_rect(img, mx, by + 2, 4, 4, mcol)
        vline(img, mx - 1, by + 2, by + 5, C["outline"])
        vline(img, mx + 4, by + 2, by + 5, C["outline"])

    # 5. Side table + warm glowing lamp (x=497..521, y=184..202)
    tx, ty = 499, 186
    # Table legs
    fill_rect(img, tx + 3, ty + 10, 3, 6, C["wood_dk"])
    fill_rect(img, tx + 14, ty + 10, 3, 6, C["wood_dk"])
    rounded_box(img, tx, ty + 5, 20, 7, C["wood_md"], C["outline"])
    hline(img, tx + 2, tx + 17, ty + 6, C["copper"])
    # Cozy warm lamp on table
    rounded_box(img, tx + 10, ty - 2, 8, 7, C["gold"], C["outline"])
    fill_rect(img, tx + 12, ty, 4, 3, C["cream"])
    # Little glass next to lamp
    fill_rect(img, tx + 4, ty + 2, 3, 4, C["ice"])

    # 6. Cozy crimson booth sofa (x=481..525, y=268..288)
    sx, sy, sw, sh = 481, 268, 44, 20
    fill_rect(img, sx + 2, sy + sh, sw - 4, 2, C["outline"])
    rounded_box(img, sx, sy, sw, sh, C["slate_dk"], C["outline"])
    # Two plush crimson cushions
    rounded_box(img, sx + 3, sy + 3, 18, 12, C["crimson"], C["outline"])
    hline(img, sx + 5, sx + 18, sy + 4, C["copper"])
    rounded_box(img, sx + 23, sy + 3, 18, 12, C["crimson"], C["outline"])
    hline(img, sx + 25, sx + 38, sy + 4, C["copper"])
    # Front base trim
    hline(img, sx + 2, sx + sw - 3, sy + sh - 3, C["slate_lt"])


def main() -> None:
    img = Image.new("RGB", (W, H), C["outline"])
    draw_space_background(img)
    draw_exterior_hull_props(img)
    deck_mask = build_deck_mask()
    draw_hull_and_floors(img, deck_mask)
    draw_back_walls(img)
    draw_partitions(img)
    draw_grates_and_central_deck(img)
    draw_brothers_workshop_area(img)
    draw_archive_area(img)
    draw_bar_area(img)

    # Verify strict 16-color compliance
    used = set(img.get_flattened_data())
    assert len(used) <= 16, f"Palette exceeded 16 colors: {len(used)}"
    out = "assets/station/station_hub_art.png"
    img.save(out, optimize=True)
    print(f"Saved {out}: {img.size}, exact_colors={len(used)}")


if __name__ == "__main__":
    main()
