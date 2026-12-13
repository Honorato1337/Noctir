#!/usr/bin/env python3
"""Refaz sprites 32x32 de itens/equipamentos e cria sprites 32x32 de tornados/tempestades (<= 16 cores, orgânico)."""

import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ITEMS_DIR = os.path.join(ROOT, "assets", "items")
STORMS_DIR = os.path.join(ROOT, "assets", "effects", "storms")

# Paleta 1 (16 cores): Itens e Equipamentos de Combate (hue-shifted estilo Aseprite)
ITEM_PAL = {
    ".": (0, 0, 0, 0),
    "0": (12, 11, 24, 255),     # 01 contorno índigo escuro
    "1": (27, 30, 54, 255),     # 02 metal sombra profunda
    "2": (48, 60, 92, 255),     # 03 metal base
    "3": (86, 112, 152, 255),   # 04 metal luz
    "4": (152, 184, 214, 255),  # 05 metal especular
    "5": (235, 246, 255, 255),  # 06 branco gelo
    "6": (22, 86, 94, 255),     # 07 ciano sombra
    "7": (54, 178, 178, 255),   # 08 ciano médio
    "8": (126, 245, 224, 255),  # 09 menta brilhante
    "9": (118, 28, 46, 255),    # 10 carmesim sombra
    "A": (212, 62, 68, 255),    # 11 vermelho vivo
    "B": (255, 132, 92, 255),   # 12 coral chama
    "C": (112, 62, 32, 255),    # 13 bronze sombra
    "D": (196, 122, 52, 255),   # 14 âmbar quente
    "E": (248, 206, 102, 255),  # 15 ouro brilhante
    "F": (255, 246, 204, 255),  # 16 brilho creme
}

# Paleta 2 (16 cores): Tempestade de Areia / Meteoro (Marte)
SAND_PAL = {
    ".": (0, 0, 0, 0),
    "0": (26, 14, 22, 255),     # 01 sombra profunda vinho
    "1": (54, 24, 30, 255),     # 02 sombra terracota
    "2": (92, 40, 36, 255),     # 03 poeira escura
    "3": (136, 62, 44, 255),    # 04 marrom areia
    "4": (178, 92, 54, 255),    # 05 ferrugem média
    "5": (214, 130, 70, 255),   # 06 ocre quente
    "6": (238, 172, 102, 255),  # 07 areia iluminada
    "7": (252, 214, 152, 255),  # 08 crista dourada
    "8": (255, 242, 212, 255),  # 09 brilho poeira
    "9": (184, 52, 40, 255),    # 10 brasa escura
    "A": (244, 96, 52, 255),    # 11 fogo laranja
    "B": (255, 178, 66, 255),   # 12 fogo amarelo
    "C": (68, 48, 56, 255),     # 13 rocha sombra
    "D": (112, 86, 88, 255),    # 14 rocha média
    "E": (162, 132, 124, 255),  # 15 rocha clara
    "F": (42, 20, 28, 175),     # 16 sombra de base translúcida
}

# Paleta 3 (16 cores): Ciclone Iônico de Júpiter & Raios
JUPITER_PAL = {
    ".": (0, 0, 0, 0),
    "0": (24, 10, 30, 255),     # 01 contorno abissal
    "1": (58, 18, 52, 255),     # 02 vinho tempestade
    "2": (106, 30, 68, 255),    # 03 púrpura carmesim
    "3": (162, 48, 78, 255),    # 04 magenta tempestade
    "4": (212, 84, 88, 255),    # 05 coral ciclone
    "5": (244, 136, 106, 255),  # 06 salmão brilhante
    "6": (255, 194, 146, 255),  # 07 crista quente
    "7": (76, 52, 124, 255),    # 08 violeta nuvem
    "8": (124, 88, 178, 255),   # 09 lilás elétrico
    "9": (182, 136, 232, 255),  # 10 aura arco elétrico
    "A": (68, 178, 224, 255),   # 11 azul arco
    "B": (144, 236, 255, 255),  # 12 raio ciano
    "C": (242, 252, 255, 255),  # 13 núcleo raio branco
    "D": (255, 212, 92, 255),   # 14 faísca ouro
    "E": (255, 246, 184, 255),  # 15 brilho faísca
    "F": (36, 14, 42, 175),     # 16 sombra base translúcida
}

# Paleta 4 (16 cores): Tornado Gravitacional / Fenda & Tempestade de Gelo
RIFT_PAL = {
    ".": (0, 0, 0, 0),
    "0": (12, 12, 30, 255),     # 01 contorno vazio
    "1": (26, 24, 62, 255),     # 02 índigo profundo
    "2": (48, 40, 104, 255),    # 03 azul-violeta
    "3": (78, 62, 148, 255),    # 04 roxo médio
    "4": (118, 92, 194, 255),   # 05 lavanda fenda
    "5": (166, 136, 232, 255),  # 06 lilás brilhante
    "6": (218, 196, 255, 255),  # 07 crista etérea
    "7": (24, 72, 118, 255),    # 08 gelo sombra
    "8": (46, 128, 182, 255),   # 09 gelo médio
    "9": (92, 188, 232, 255),   # 10 gelo claro
    "A": (156, 232, 255, 255),  # 11 cristal gelo
    "B": (236, 252, 255, 255),  # 12 branco especular
    "C": (62, 206, 186, 255),   # 13 turquesa energia
    "D": (146, 252, 228, 255),  # 14 brilho energia
    "E": (255, 132, 212, 255),  # 15 faísca magenta
    "F": (18, 18, 44, 175),     # 16 sombra base translúcida
}


def outline_pass(img: Image.Image, outline_rgba: tuple[int, int, int, int]) -> Image.Image:
    """Adiciona contorno orgânico de 1px apenas onde há vizinho opaco."""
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
                    dst[x, y] = outline_rgba
                    break
    return out


def verify_sprite(img: Image.Image, pal: dict[str, tuple[int, int, int, int]], name: str) -> None:
    if img.size != (32, 32):
        raise ValueError(f"{name} deve ser 32x32, veio {img.size}")
    allowed = set(pal.values())
    used = set(img.get_flattened_data()) if hasattr(img, "get_flattened_data") else set(img.getdata())
    extra = used - allowed
    if extra:
        raise ValueError(f"{name} fora da paleta de 16 cores: {extra}")
    opaque_or_semi = len([c for c in used if c[3] > 0])
    if opaque_or_semi > 16:
        raise ValueError(f"{name} excedeu 16 cores: {opaque_or_semi}")
    print(f"OK {name}: 32x32, {opaque_or_semi} cores (<= 16)")


# === 1. SPRITES 32x32 ORGÂNICOS DE ITENS / EQUIPAMENTOS ===

def make_bomb() -> Image.Image:
    """Bomba orbital esférica artesanal com cinta metálica, pavio curvo e faísca."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 14.5, 18.0
    # Sombra no chão
    for y in range(26, 30):
        for x in range(6, 24):
            if ((x - 14.5) / 8.5) ** 2 + ((y - 27.5) / 2.2) ** 2 <= 1.0:
                px[x, y] = ITEM_PAL["1"]
    # Corpo esférico orgânico com iluminação volumétrica deslocada
    for y in range(9, 28):
        for x in range(5, 25):
            r = math.hypot(x - cx, y - cy)
            if r <= 8.8:
                rl = math.hypot(x - (cx - 3.0), y - (cy - 3.2))
                if rl < 2.2:
                    col = "5"
                elif rl < 4.5:
                    col = "4"
                elif rl < 7.4:
                    col = "3"
                elif r < 7.5:
                    col = "2"
                else:
                    col = "1"
                # Cinta de bronze curvada no meio da bomba
                if abs((y - cy) - 0.18 * (x - cx)) < 1.35:
                    col = "E" if rl < 5.5 else ("D" if rl < 9.0 else "C")
                px[x, y] = ITEM_PAL[col]
    # Bocal superior de bronze
    for y in range(7, 11):
        for x in range(12, 18):
            px[x, y] = ITEM_PAL["E" if x <= 14 else ("D" if x <= 16 else "C")]
    # Pavio curvo
    for (fx, fy, c) in [(16, 6, "D"), (17, 5, "E"), (18, 4, "E"), (19, 4, "D"), (20, 5, "C")]:
        px[fx, fy] = ITEM_PAL[c]
    # Estrela/faísca viva na ponta do pavio
    for (sx, sy, c) in [
        (22, 6, "F"), (22, 5, "E"), (22, 7, "E"), (21, 6, "E"), (23, 6, "E"),
        (21, 5, "B"), (23, 5, "B"), (21, 7, "B"), (23, 7, "B"),
        (22, 3, "B"), (22, 9, "A"), (25, 6, "B"), (24, 4, "E"),
    ]:
        px[sx, sy] = ITEM_PAL[c]
    return outline_pass(img, ITEM_PAL["0"])


def make_medkit() -> Image.Image:
    """Kit médico espacial orgânico (maleta arredondada com alça, brilho e cápsula de cruz)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Alça superior arredondada
    for x in range(11, 21):
        px[x, 6] = ITEM_PAL["D"]
        px[x, 7] = ITEM_PAL["E"] if 12 <= x <= 18 else ITEM_PAL["C"]
    for y in range(7, 10):
        px[11, y] = ITEM_PAL["C"]
        px[20, y] = ITEM_PAL["C"]
    # Maleta arredondada com chanfro
    for y in range(9, 27):
        for x in range(5, 27):
            dx = max(0.0, abs(x - 15.5) - 7.5)
            dy = max(0.0, abs(y - 17.5) - 5.5)
            if math.hypot(dx, dy) <= 3.3:
                if y <= 11:
                    col = "5"
                elif y <= 20:
                    col = "4" if x > 22 else ("5" if x < 9 else "4")
                elif y <= 23:
                    col = "3"
                else:
                    col = "2"
                px[x, y] = ITEM_PAL[col]
    # Fechos laterais de latão
    for lx in (8, 22):
        for y in range(9, 13):
            px[lx, y] = ITEM_PAL["E" if y < 11 else "D"]
            px[lx + 1, y] = ITEM_PAL["D" if y < 11 else "C"]
    # Cruz médica em relevo orgânico
    for y in range(13, 23):
        for x in range(11, 21):
            in_v = 14 <= x <= 17 and 13 <= y <= 22
            in_h = 11 <= x <= 20 and 16 <= y <= 19
            if in_v or in_h:
                if y == 13 or (y == 16 and x < 14) or (x == 14 and y < 17):
                    px[x, y] = ITEM_PAL["B"]
                elif y == 22 or y == 19:
                    px[x, y] = ITEM_PAL["9"]
                else:
                    px[x, y] = ITEM_PAL["A"]
    return outline_pass(img, ITEM_PAL["0"])


def make_shield() -> Image.Image:
    """Escudo energético orgânico em gota/heráldica espacial com núcleo bioluminescente."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    for y in range(5, 28):
        t = (y - 5.0) / 22.0
        half_w = 10.5 * (1.0 - 0.15 * t) if t < 0.45 else 10.5 * (1.0 - ((t - 0.35) / 0.65) ** 1.35)
        for x in range(4, 28):
            dist = abs(x - 15.5)
            if dist <= half_w:
                edge = half_w - dist
                if edge < 1.8 or y <= 6 or y >= 26:
                    col = "4" if (x < 16 and y < 15) else ("3" if y < 20 else "2")
                else:
                    # Núcleo ciano curvo
                    r_core = math.hypot((x - 14.2) / 5.5, (y - 13.5) / 6.5)
                    if r_core < 0.45:
                        col = "5"
                    elif r_core < 0.85:
                        col = "8"
                    elif r_core < 1.35:
                        col = "7"
                    else:
                        col = "6"
                px[x, y] = ITEM_PAL[col]
    # Detalhe dourado no topo do escudo
    for (gx, gy, c) in [(15, 6, "F"), (16, 6, "E"), (15, 7, "E"), (16, 7, "D")]:
        px[gx, gy] = ITEM_PAL[c]
    return outline_pass(img, ITEM_PAL["0"])


def make_overdrive() -> Image.Image:
    """Célula de Overdrive: raio/núcleo de plasma encapsulado em anéis curvos."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 15.5, 15.5
    # Aura circular suave
    for y in range(5, 27):
        for x in range(5, 27):
            r = math.hypot(x - cx, y - cy)
            if 7.6 <= r <= 10.2:
                px[x, y] = ITEM_PAL["E" if y < 14 else ("D" if y < 20 else "C")]
            elif r < 7.6:
                px[x, y] = ITEM_PAL["1" if r > 5.8 else "9"]
    # Raio orgânico diagonal rasgando o centro
    bolt = [
        (17, 6), (16, 7), (15, 8), (14, 9), (13, 10), (12, 11), (11, 12), (11, 13), (12, 14),
        (13, 14), (14, 14), (15, 14), (16, 14), (17, 14), (18, 14), (19, 14), (19, 15),
        (18, 16), (17, 17), (16, 18), (15, 19), (14, 20), (13, 21), (12, 22), (12, 23), (13, 24),
    ]
    for bx, by in bolt:
        for dx, dy in ((0, 0), (1, 0), (0, 1)):
            nx, ny = bx + dx, by + dy
            if 0 <= nx < 32 and 0 <= ny < 32:
                px[nx, ny] = ITEM_PAL["F" if (dx == 0 and dy == 0) else ("E" if ny < 18 else "B")]
    return outline_pass(img, ITEM_PAL["0"])


def make_mine() -> Image.Image:
    """Mina orbital orgânica: disco blindado com 4 aletas curvas e sensor pulsante vermelho/ouro."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 15.5, 17.0
    # 4 aletas / garras orgânicas nas diagonais
    for sx in (-1, 1):
        for sy in (-1, 1):
            for step in range(4, 10):
                ax = int(round(cx + sx * step * 1.05))
                ay = int(round(cy + sy * step * 0.72))
                for ox, oy in ((0, 0), (1, 0), (0, 1)):
                    px[ax + ox, ay + oy] = ITEM_PAL["3" if sy < 0 else "2"]
    # Disco principal elíptico 2.5D
    for y in range(10, 25):
        for x in range(6, 26):
            e = math.hypot((x - cx) / 8.8, (y - cy) / 6.2)
            if e <= 1.0:
                if y > cy + 2.5:
                    col = "1"
                elif e > 0.72:
                    col = "3" if y < cy else "2"
                else:
                    col = "4" if (x < cx and y < cy) else "3"
                px[x, y] = ITEM_PAL[col]
    # Cúpula do detonador no topo
    for y in range(11, 18):
        for x in range(12, 20):
            r = math.hypot(x - cx, y - 14.5)
            if r <= 3.6:
                rl = math.hypot(x - (cx - 1.2), y - 13.3)
                px[x, y] = ITEM_PAL["F" if rl < 1.3 else ("B" if rl < 2.4 else ("A" if r < 2.9 else "9"))]
    return outline_pass(img, ITEM_PAL["0"])


def make_turret() -> Image.Image:
    """Torreta autônoma orgânica em tripé arredondado, cúpula de vidro ciano e cano duplo."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Base em tripé curvo
    for y in range(21, 28):
        t = (y - 21.0) / 6.0
        hw = 5.0 + t * 5.2
        for x in range(5, 27):
            if abs(x - 14.5) <= hw:
                px[x, y] = ITEM_PAL["D" if (y < 23 and x < 15) else ("C" if abs(x - 14.5) > hw - 2.2 else "2")]
    # Cabeça esférica blindada
    for y in range(9, 22):
        for x in range(7, 21):
            r = math.hypot((x - 13.5) / 6.6, (y - 15.0) / 5.8)
            if r <= 1.0:
                px[x, y] = ITEM_PAL["4" if y < 12 else ("3" if y < 17 else ("2" if y < 20 else "1"))]
    # Visor ótico bioluminescente
    for y in range(12, 17):
        for x in range(10, 16):
            r = math.hypot(x - 12.5, y - 14.0)
            if r <= 2.4:
                px[x, y] = ITEM_PAL["5" if r < 1.0 else ("8" if r < 1.8 else "7")]
    # Cano duplo arredondado à direita
    for y in range(12, 18):
        for x in range(19, 28):
            if y == 15:
                px[x, y] = ITEM_PAL["1"]
            else:
                px[x, y] = ITEM_PAL["4" if y in (12, 16) else ("3" if x < 26 else "E")]
    return outline_pass(img, ITEM_PAL["0"])


def make_beacon() -> Image.Image:
    """Baliza de contenção orgânica: pedestal curvo + cristal flutuante emitindo ondas."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Base orgânica arredondada
    for y in range(21, 28):
        for x in range(7, 25):
            e = math.hypot((x - 15.5) / 8.2, (y - 24.0) / 3.4)
            if e <= 1.0:
                px[x, y] = ITEM_PAL["4" if y < 23 else ("3" if y < 25 else ("2" if y < 27 else "1"))]
    # Haste central de bronze
    for y in range(15, 23):
        for x in range(14, 18):
            px[x, y] = ITEM_PAL["E" if x == 14 else ("D" if x <= 16 else "C")]
    # Cristal emissor no topo
    for y in range(6, 17):
        for x in range(10, 22):
            d = abs(x - 15.5) / 4.8 + abs(y - 11.0) / 5.2
            if d <= 1.0:
                px[x, y] = ITEM_PAL["5" if (d < 0.35 and x < 16) else ("8" if d < 0.65 else ("7" if x < 17 else "6"))]
    # Arcos de pulso de contenção dos lados
    for sx in (-1, 1):
        for dy in (-3, -2, -1, 0, 1, 2, 3):
            ox = int(round(15.5 + sx * (7.5 - abs(dy) * 0.45)))
            px[ox, 11 + dy] = ITEM_PAL["8" if abs(dy) <= 1 else "7"]
    return outline_pass(img, ITEM_PAL["0"])


# === 2. SPRITES 32x32 ORGÂNICOS DE TORNADOS E TEMPESTADES ===

def make_tornado_frame(pal: dict[str, tuple[int, int, int, int]], frame: int, electric: bool = False) -> Image.Image:
    """Funil de tornado 32x32 agressivo e sinuoso em 4 quadros animados (paleta <= 16 cores)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    phase = frame * (math.pi * 0.5)

    # Sombra/poeira turbulenta na base do tornado (y=26..30)
    for y in range(25, 31):
        for x in range(4, 28):
            e = math.hypot((x - 15.5) / 10.5, (y - 28.0) / 2.6)
            if e <= 1.0:
                if e < 0.55:
                    px[x, y] = pal["1"]
                elif (x + y + frame) % 2 == 0:
                    px[x, y] = pal["F"]

    # Funil em espiral sinuosa (topo largo y=2..10, cintura torcida y=11..22, ponta rasgando o chão y=23..28)
    for y in range(2, 29):
        t = (y - 2.0) / 26.0  # 0 no topo, 1 na ponta
        # Eixo sinuoso balançando entre os 4 frames
        sway = math.sin(t * 4.4 + phase) * (3.2 * (1.0 - 0.35 * t)) + math.cos(phase) * 1.2 * t
        cx = 15.5 + sway
        # Largura do funil: nuvem densa no topo -> afunilamento agressivo -> cone fino na ponta
        if t < 0.28:
            hw = 12.2 - t * 14.0 + math.sin(t * 16.0 + phase) * 1.4
        else:
            hw = max(2.2, 8.6 * ((1.0 - t) / 0.72) ** 0.72 + math.sin(t * 18.0 - phase * 2.0) * 1.2)

        for x in range(1, 31):
            dx = x - cx
            if abs(dx) > hw:
                continue
            # Faixas diagonais de rotação do vento dando sensação real de giro violento
            nx = dx / max(1.0, hw)
            swirl = math.sin(nx * 2.8 + y * 0.62 - phase * 2.0)
            ridge = swirl - nx * 0.45  # luz vinda da esquerda + faixas girando
            if abs(dx) > hw - 1.2:
                col = "0" if nx > 0.2 else "2"
            elif ridge > 0.85:
                col = "7" if t < 0.5 else "6"
            elif ridge > 0.35:
                col = "5"
            elif ridge > -0.15:
                col = "4"
            elif ridge > -0.55:
                col = "3"
            else:
                col = "2" if nx < 0.55 else "1"
            px[x, y] = pal[col]

    # Nuvens de detritos e fragmentos girando fora do funil (quebrando qualquer rigidez!)
    debris = [
        (0.18, -1.25, "6"), (0.26, 1.20, "5"), (0.48, -1.35, "4"),
        (0.55, 1.32, "6"), (0.76, -1.55, "5"), (0.84, 1.48, "7"),
        (0.92, -1.75, "4"), (0.94, 1.70, "5"),
    ]
    for i, (dt, side, col) in enumerate(debris):
        ang = phase + i * 1.15
        y = int(round(3 + dt * 25 + math.sin(ang) * 1.4))
        hw_here = max(3.0, 11.0 * (1.0 - dt * 0.65))
        x = int(round(15.5 + math.cos(ang) * hw_here * abs(side)))
        if 1 <= x < 31 and 1 <= y < 31:
            px[x, y] = pal[col]
            if i % 2 == 0 and x + 1 < 31:
                px[x + 1, y] = pal["3"]

    # Raios / faíscas elétricas rasgando o ciclone (Júpiter e Fenda)
    if electric:
        bx = 12 + (frame * 3) % 7
        for step in range(8):
            by = 6 + step * 3
            bx += (-2 if (step + frame) % 2 == 0 else 2)
            bx = max(4, min(27, bx))
            px[bx, by] = pal["C" if "C" in pal else "B"]
            if by + 1 < 31:
                px[bx, by + 1] = pal["B" if "B" in pal else "D"]
            if bx + 1 < 31:
                px[bx + 1, by] = pal["D" if "D" in pal else "A"]

    return img


def make_lightning_bolt() -> Image.Image:
    """Raio orgânico ramificado 32x32 para tempestades elétricas."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    trunk = [
        (18, 1), (17, 3), (16, 5), (14, 7), (13, 9), (15, 11), (17, 13), (19, 14),
        (17, 16), (15, 18), (13, 20), (12, 22), (14, 24), (16, 26), (15, 28), (14, 30),
    ]
    branch = [(14, 10), (11, 12), (9, 14), (8, 16)]
    branch2 = [(18, 14), (21, 16), (23, 18), (24, 20)]

    def draw_seg(pts: list[tuple[int, int]], thick: bool) -> None:
        for i in range(len(pts) - 1):
            x0, y0 = pts[i]
            x1, y1 = pts[i + 1]
            steps = max(abs(x1 - x0), abs(y1 - y0), 1)
            for s in range(steps + 1):
                x = int(round(x0 + (x1 - x0) * s / steps))
                y = int(round(y0 + (y1 - y0) * s / steps))
                for ox in range(-2, 3):
                    for oy in range(-1, 2):
                        nx, ny = x + ox, y + oy
                        if 0 <= nx < 32 and 0 <= ny < 32:
                            dist = abs(ox) + abs(oy)
                            if dist == 0:
                                px[nx, ny] = JUPITER_PAL["C"]
                            elif dist == 1 and (thick or px[nx, ny][3] == 0):
                                px[nx, ny] = JUPITER_PAL["B"]
                            elif dist == 2 and thick and px[nx, ny][3] == 0:
                                px[nx, ny] = JUPITER_PAL["9"]
    draw_seg(trunk, True)
    draw_seg(branch, False)
    draw_seg(branch2, False)
    return img


def make_ice_shard_storm() -> Image.Image:
    """Estilhaço glacial orgânico 32x32 caindo na tempestade de gelo."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    for y in range(3, 30):
        t = (y - 3.0) / 26.0
        hw = 2.0 + t * 5.2 if t < 0.35 else max(0.8, 7.2 * (1.0 - (t - 0.35) / 0.65))
        cx = 16.0 - t * 2.0
        for x in range(5, 27):
            dx = x - cx
            if abs(dx) <= hw:
                if dx < -hw * 0.25:
                    col = "B" if t < 0.55 else "A"
                elif dx < hw * 0.25:
                    col = "A" if t < 0.45 else "9"
                else:
                    col = "8" if abs(dx) < hw - 1.2 else "7"
                px[x, y] = RIFT_PAL[col]
    # Cristais menores soltos acompanhando a queda
    for (fx, fy, c) in [(9, 9, "A"), (10, 8, "B"), (23, 13, "9"), (22, 12, "A"), (11, 22, "A")]:
        px[fx, fy] = RIFT_PAL[c]
    return outline_pass(img, RIFT_PAL["0"])


def make_meteor_storm() -> Image.Image:
    """Meteoro incandescente orgânico 32x32 com núcleo rochoso e cauda de fogo."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = img.load()
    # Cauda flamejante diagonal (canto superior direito -> núcleo inferior esquerdo)
    for y in range(2, 24):
        for x in range(8, 30):
            # Projeção ao longo do eixo diagonal (26,4) -> (12,20)
            u = ((x - 12.0) * 0.65 - (y - 20.0) * 0.76)
            v = abs((x - 12.0) * 0.76 + (y - 20.0) * 0.65)
            if 0.0 <= u <= 20.0:
                w = max(1.0, (7.5 - u * 0.34) + math.sin(u * 0.9) * 1.1)
                if v <= w:
                    if v < w * 0.35 and u < 10.0:
                        col = "8"
                    elif v < w * 0.65:
                        col = "B" if u < 12.0 else "A"
                    else:
                        col = "A" if u < 13.0 else "9"
                    px[x, y] = SAND_PAL[col]
    # Núcleo rochoso irregular (crateras)
    cx, cy = 12.0, 20.5
    for y in range(13, 29):
        for x in range(4, 20):
            ang = math.atan2(y - cy, x - cx)
            rad = 6.8 + math.sin(ang * 3.0) * 0.8 + math.cos(ang * 5.0) * 0.5
            r = math.hypot(x - cx, y - cy)
            if r <= rad:
                if r > rad - 1.2:
                    col = "0"
                elif y < cy - 1.5 and x > cx - 2.0:
                    col = "B"
                elif ((x // 2) + (y // 2)) % 4 == 0:
                    col = "C"
                elif r < 4.0:
                    col = "E"
                else:
                    col = "D"
                px[x, y] = SAND_PAL[col]
    return img


def main() -> None:
    os.makedirs(ITEMS_DIR, exist_ok=True)
    os.makedirs(STORMS_DIR, exist_ok=True)

    item_sprites = {
        "bomb_32x32.png": make_bomb(),
        "medkit_32x32.png": make_medkit(),
        "shield_32x32.png": make_shield(),
        "overdrive_32x32.png": make_overdrive(),
        "mine_32x32.png": make_mine(),
        "turret_32x32.png": make_turret(),
        "beacon_32x32.png": make_beacon(),
    }
    for fname, img in item_sprites.items():
        verify_sprite(img, ITEM_PAL, fname)
        img.save(os.path.join(ITEMS_DIR, fname), "PNG")

    storm_specs = []
    for f in range(4):
        storm_specs.append((f"tornado_sand_32x32_{f}.png", make_tornado_frame(SAND_PAL, f, False), SAND_PAL))
        storm_specs.append((f"tornado_jupiter_32x32_{f}.png", make_tornado_frame(JUPITER_PAL, f, True), JUPITER_PAL))
        storm_specs.append((f"tornado_rift_32x32_{f}.png", make_tornado_frame(RIFT_PAL, f, True), RIFT_PAL))
    storm_specs.append(("lightning_bolt_32x32.png", make_lightning_bolt(), JUPITER_PAL))
    storm_specs.append(("ice_shard_storm_32x32.png", make_ice_shard_storm(), RIFT_PAL))
    storm_specs.append(("meteor_storm_32x32.png", make_meteor_storm(), SAND_PAL))

    for fname, img, pal in storm_specs:
        verify_sprite(img, pal, fname)
        img.save(os.path.join(STORMS_DIR, fname), "PNG")

    # Folha de contato 4x em tmp/ apenas para inspeção visual
    all_imgs = list(item_sprites.values()) + [s[1] for s in storm_specs]
    cols = 7
    rows = math.ceil(len(all_imgs) / cols)
    sheet = Image.new("RGBA", (cols * 40, rows * 40), (14, 16, 28, 255))
    for i, im in enumerate(all_imgs):
        sheet.alpha_composite(im, ((i % cols) * 40 + 4, (i // cols) * 40 + 4))
    preview = os.path.join(ROOT, "tmp", "sprites_and_storms_4x.png")
    os.makedirs(os.path.dirname(preview), exist_ok=True)
    sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST).save(preview, "PNG")
    print("Preview 4x salvo em:", os.path.relpath(preview, ROOT))


if __name__ == "__main__":
    main()
