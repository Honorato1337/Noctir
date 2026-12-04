#!/usr/bin/env python3
"""Gera spritesheets pixel art de alta definição para a tela de transição
(travel_rover.png 128x48 e travel_rocket.png 128x64) sem alterar rover.png/rocket.png."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets/optimized"

INK = (13, 14, 26, 255)        # #0d0e1a
STEEL_DARK = (36, 46, 74, 255) # #242e4a
STEEL_MID = (69, 93, 142, 255) # #455d8e
STEEL_HI = (134, 165, 214, 255)# #86a5d6
CYAN_DARK = (41, 145, 184, 255)# #2991b8
CYAN_GLOW = (126, 242, 255, 255)# #7ef2ff
CYAN_WHITE = (232, 253, 255, 255)
BRASS_DARK = (158, 108, 49, 255)
BRASS_HI = (232, 184, 109, 255)
TIRE_DARK = (26, 30, 44, 255)
TIRE_TREAD = (61, 69, 96, 255)
RUST = (196, 92, 68, 255)
FLAME_CORE = (255, 246, 204, 255)
FLAME_MID = (126, 242, 255, 255)
FLAME_OUT = (62, 142, 232, 255)


def outline(img: Image.Image) -> Image.Image:
    w, h = img.size
    src = img.load()
    res = img.copy()
    dst = res.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 0:
                        dst[x, y] = INK
                        break
    return res


def draw_rover_frame(frame_idx: int) -> Image.Image:
    im = Image.new("RGBA", (64, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    dy = 1 if frame_idx == 1 else 0  # suspensão suave no terreno

    # Chassi principal blindado + compartimento traseiro
    d.rectangle([10, 22 + dy, 52, 34 + dy], fill=STEEL_MID)
    d.rectangle([10, 22 + dy, 52, 25 + dy], fill=STEEL_HI)
    d.rectangle([10, 30 + dy, 52, 34 + dy], fill=STEEL_DARK)
    # Cabine angular dianteira com visor ciano brilhante
    d.polygon([(28, 13 + dy), (44, 13 + dy), (50, 22 + dy), (24, 22 + dy)], fill=STEEL_MID)
    d.line([(28, 13 + dy), (44, 13 + dy)], fill=STEEL_HI)
    d.polygon([(31, 15 + dy), (42, 15 + dy), (46, 21 + dy), (29, 21 + dy)], fill=CYAN_GLOW)
    d.rectangle([32, 16 + dy, 39, 18 + dy], fill=CYAN_WHITE)
    d.rectangle([29, 20 + dy, 46, 21 + dy], fill=CYAN_DARK)

    # Módulo traseiro steampunk (cilindro de energia + barra dourada)
    d.rectangle([11, 16 + dy, 23, 22 + dy], fill=STEEL_DARK)
    d.rectangle([13, 17 + dy, 21, 20 + dy], fill=CYAN_DARK if frame_idx == 0 else CYAN_GLOW)
    d.rectangle([10, 26 + dy, 52, 28 + dy], fill=BRASS_HI)
    d.rectangle([10, 28 + dy, 52, 28 + dy], fill=BRASS_DARK)

    # Antena de telemetria + farol frontal
    d.line([(16, 6 + dy), (16, 15 + dy)], fill=STEEL_HI)
    d.rectangle([15, 5 + dy, 17, 7 + dy], fill=CYAN_GLOW if frame_idx == 0 else BRASS_HI)
    d.rectangle([50, 23 + dy, 54, 27 + dy], fill=CYAN_WHITE)

    # Rodas articuladas (3 eixos estilo rover espacial)
    for wx in (16, 32, 46):
        wy = 34 if (wx != 32 or frame_idx == 0) else 33
        d.ellipse([wx - 6, wy - 4, wx + 6, wy + 8], fill=TIRE_DARK)
        d.ellipse([wx - 4, wy - 2, wx + 4, wy + 6], fill=TIRE_TREAD)
        d.ellipse([wx - 2, wy, wx + 2, wy + 4], fill=BRASS_HI if frame_idx == 0 else STEEL_HI)
        # garras da banda de rodagem alternando entre frames
        step = frame_idx * 2
        d.point((wx - 5 + step, wy + 2), fill=STEEL_HI)
        d.point((wx + 4 - step, wy + 2), fill=STEEL_HI)
        d.rectangle([wx - 2, wy - 5 + dy, wx + 2, wy - 2], fill=STEEL_DARK)

    return outline(im)


def draw_rocket_frame(frame_idx: int) -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # Aletas laterais e propulsores auxiliares
    d.polygon([(22, 28), (13, 43), (22, 43)], fill=RUST)
    d.polygon([(42, 28), (51, 43), (42, 43)], fill=RUST)
    d.rectangle([18, 30, 22, 45], fill=STEEL_DARK)
    d.rectangle([42, 30, 46, 45], fill=STEEL_DARK)

    # Fuselagem central aerodinâmica
    d.polygon([(32, 5), (25, 16), (22, 42), (42, 42), (39, 16)], fill=STEEL_MID)
    d.polygon([(32, 5), (28, 16), (26, 42), (33, 42), (33, 16)], fill=STEEL_HI)
    d.polygon([(34, 16), (39, 16), (42, 42), (36, 42)], fill=STEEL_DARK)

    # Ponta cônica + anéis dourados steampunk
    d.polygon([(32, 4), (27, 13), (37, 13)], fill=BRASS_HI)
    d.rectangle([24, 21, 40, 23], fill=BRASS_HI)
    d.rectangle([23, 38, 41, 40], fill=BRASS_HI)

    # Escotilha / cabine ciano iluminada
    d.ellipse([27, 14, 37, 21], fill=CYAN_DARK)
    d.ellipse([28, 15, 36, 20], fill=CYAN_GLOW)
    d.rectangle([29, 16, 32, 18], fill=CYAN_WHITE)

    # Listra central de identificação
    d.rectangle([30, 25, 34, 36], fill=CYAN_GLOW if frame_idx == 0 else CYAN_DARK)

    # Bocal principal + bocais laterais
    d.rectangle([25, 42, 39, 46], fill=TIRE_DARK)
    d.rectangle([27, 43, 37, 45], fill=STEEL_HI)
    d.rectangle([17, 45, 22, 47], fill=TIRE_DARK)
    d.rectangle([42, 45, 47, 47], fill=TIRE_DARK)

    # Chama de plasma animada entre os 2 frames
    f_len = 14 if frame_idx == 0 else 17
    d.polygon([(26, 47), (38, 47), (32, 47 + f_len)], fill=FLAME_OUT)
    d.polygon([(28, 47), (36, 47), (32, 45 + f_len - 3)], fill=FLAME_MID)
    d.polygon([(30, 47), (34, 47), (32, 43 + f_len - 5)], fill=FLAME_CORE)

    s_len = 7 if frame_idx == 1 else 5
    for sx in (19, 44):
        d.polygon([(sx - 2, 48), (sx + 2, 48), (sx, 48 + s_len)], fill=FLAME_MID)
        d.line([(sx, 48), (sx, 48 + s_len - 2)], fill=FLAME_CORE)

    return outline(im)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    rover_sheet = Image.new("RGBA", (128, 48), (0, 0, 0, 0))
    rover_sheet.paste(draw_rover_frame(0), (0, 0))
    rover_sheet.paste(draw_rover_frame(1), (64, 0))
    rover_sheet.save(OUT_DIR / "travel_rover.png")

    rocket_sheet = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
    rocket_sheet.paste(draw_rocket_frame(0), (0, 0))
    rocket_sheet.paste(draw_rocket_frame(1), (64, 0))
    rocket_sheet.save(OUT_DIR / "travel_rocket.png")
    print("Generated travel_rover.png (128x48) and travel_rocket.png (128x64)")


if __name__ == "__main__":
    main()
