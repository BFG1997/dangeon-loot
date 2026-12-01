#!/usr/bin/env python3
# Шаг 35: перерисовка атласа подземелья (лучше и разнообразнее) +
# новые спрайты лестниц/портала. Атлас: 8 колонок x 26 рядов (16px):
#   ряды 0-9  — базовые тайлы (те же координаты, что и раньше),
#   ряды 10-25 — варианты стен/полов для 16 тем (по ряду на тему):
#       кол. 0-2 — варианты стены (w2/w3/w4), кол. 3-7 — варианты пола.
# Спрайты: assets/sprites/dungeon/stairs_up.png, stairs_down.png, portal.png
from PIL import Image
import random

TILE = 16
COLS = 8
ROWS = 26
W, H = COLS * TILE, ROWS * TILE
random.seed(3535)

img = Image.new("RGBA", (W, H), (8, 7, 10, 255))
PX = img.load()


def shift(c, d):
    return (max(0, min(255, c[0] + d)), max(0, min(255, c[1] + d)),
            max(0, min(255, c[2] + d)), 255)


def px(x, y, c):
    if 0 <= x < W and 0 <= y < H:
        PX[x, y] = c


def rect(x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(x, y, c)


# ---------------------------------------------------------------- палитры
# Каждая тема: стена (base/mortar/hi/lo + accent), пол (base/speck/moss),
# цвет свечения (трещины). Порядок = var_row 10..25.
PALS = [
    # D1
    dict(id="catacombs", wall=(52, 66, 48), wm=(30, 38, 28), wh=(78, 95, 68),
         wl=(36, 45, 34), acc=(74, 110, 58), floor=(38, 40, 34),
         fs=(66, 72, 55), moss=(64, 96, 52), glow=(110, 220, 120)),
    dict(id="void_halls", wall=(44, 44, 66), wm=(26, 26, 40), wh=(68, 68, 98),
         wl=(34, 34, 50), acc=(120, 130, 200), floor=(34, 34, 47),
         fs=(60, 60, 84), moss=(70, 66, 110), glow=(140, 120, 230)),
    dict(id="ossuary", wall=(62, 58, 52), wm=(36, 33, 29), wh=(90, 85, 76),
         wl=(46, 43, 38), acc=(140, 130, 112), floor=(41, 39, 35),
         fs=(68, 64, 57), moss=(60, 70, 48), glow=(230, 210, 160)),
    dict(id="crimson_lair", wall=(74, 37, 34), wm=(43, 22, 20), wh=(104, 52, 47),
         wl=(53, 26, 24), acc=(200, 90, 40), floor=(45, 31, 29),
         fs=(76, 50, 44), moss=(120, 44, 34), glow=(255, 110, 60)),
    # D2
    dict(id="cult_cells", wall=(45, 43, 68), wm=(26, 25, 41), wh=(68, 64, 98),
         wl=(35, 33, 52), acc=(90, 150, 200), floor=(35, 34, 46),
         fs=(58, 56, 76), moss=(52, 62, 84), glow=(90, 180, 230)),
    dict(id="light_halls", wall=(47, 49, 80), wm=(27, 28, 47), wh=(70, 74, 116),
         wl=(36, 38, 61), acc=(110, 140, 230), floor=(36, 38, 53),
         fs=(62, 66, 90), moss=(58, 66, 96), glow=(120, 160, 255)),
    dict(id="sacrificium", wall=(62, 33, 37), wm=(36, 19, 22), wh=(88, 47, 51),
         wl=(45, 24, 27), acc=(150, 40, 40), floor=(41, 29, 31),
         fs=(70, 49, 51), moss=(90, 36, 36), glow=(230, 90, 90)),
    dict(id="void_sanctum", wall=(43, 37, 66), wm=(25, 21, 39), wh=(64, 55, 95),
         wl=(33, 28, 50), acc=(170, 110, 255), floor=(33, 29, 47),
         fs=(56, 49, 77), moss=(62, 48, 88), glow=(170, 110, 255)),
    # D3
    dict(id="drowned_grottos", wall=(40, 57, 49), wm=(23, 33, 28),
         wh=(60, 83, 70), wl=(31, 43, 37), acc=(60, 110, 70),
         floor=(31, 41, 37), fs=(52, 69, 62), moss=(46, 84, 56),
         glow=(90, 230, 170)),
    dict(id="forbidden_library", wall=(68, 54, 41), wm=(39, 31, 24),
         wh=(97, 77, 60), wl=(48, 38, 29), acc=(150, 120, 70),
         floor=(41, 35, 29), fs=(69, 58, 47), moss=(58, 62, 40),
         glow=(110, 230, 110)),
    dict(id="tentacle_nest", wall=(59, 41, 64), wm=(34, 23, 38),
         wh=(85, 60, 92), wl=(42, 29, 46), acc=(110, 60, 110),
         floor=(39, 29, 41), fs=(67, 50, 70), moss=(80, 44, 76),
         glow=(255, 120, 200)),
    dict(id="rlyeh_throne", wall=(49, 45, 41), wm=(28, 26, 23),
         wh=(72, 66, 60), wl=(36, 33, 29), acc=(60, 95, 60),
         floor=(35, 35, 31), fs=(58, 58, 52), moss=(52, 76, 52),
         glow=(120, 255, 120)),
    # D4
    dict(id="blasphemous_grove", wall=(43, 55, 45), wm=(24, 31, 26),
         wh=(63, 81, 64), wl=(32, 41, 34), acc=(150, 220, 120),
         floor=(33, 41, 33), fs=(56, 69, 56), moss=(50, 78, 46),
         glow=(140, 255, 140)),
    dict(id="star_vaults", wall=(41, 45, 62), wm=(23, 26, 36),
         wh=(60, 66, 89), wl=(30, 33, 45), acc=(150, 180, 255),
         floor=(31, 34, 45), fs=(54, 59, 77), moss=(48, 54, 80),
         glow=(160, 200, 255)),
    dict(id="shub_garden", wall=(53, 45, 51), wm=(30, 26, 30),
         wh=(78, 66, 75), wl=(38, 32, 37), acc=(200, 220, 150),
         floor=(39, 33, 33), fs=(66, 55, 54), moss=(64, 62, 40),
         glow=(220, 255, 160)),
    dict(id="black_altar", wall=(53, 51, 59), wm=(30, 29, 35),
         wh=(78, 75, 87), wl=(37, 36, 43), acc=(95, 88, 105),
         floor=(35, 33, 39), fs=(58, 55, 63), moss=(52, 48, 60),
         glow=(200, 150, 255)),
]
VAR_ROW0 = 10   # PALS[0] -> ряд 10, PALS[15] -> ряд 25

# Нейтральный пол (0,1) общий для всех тем.
NEUTRAL = dict(floor=(38, 37, 42), fs=(58, 56, 64), moss=(52, 62, 44))


# ------------------------------------------------------- кирпичная стена
def draw_brick(ox, oy, pal, variant=0, seed=None):
    rnd = random.Random(seed)
    base, wm, wh, wl = pal["wall"], pal["wm"], pal["wh"], pal["wl"]
    acc = pal["acc"]
    rect(ox, oy, ox + 15, oy + 15, wm)
    rows = [(0, 2, 0), (4, 6, 1), (8, 10, 0), (12, 14, 1)]
    for (y0, y1, par) in rows:
        joints = (7, 15) if par == 0 else (3, 11)
        segs, prev = [], 0
        for j in joints:
            segs.append((prev, j - 1))
            prev = j + 1
        segs.append((prev, 15))
        for (xs, xe) in segs:
            sh = rnd.randint(-7, 7)
            for y in range(y0, y1 + 1):
                for x in range(xs, xe + 1):
                    c = shift(base, sh)
                    if y == y0:
                        c = shift(wh, sh)
                    elif y == y1:
                        c = shift(wl, sh)
                    px(ox + x, oy + y, c)
    # пятна/мох у нижней кромки кирпичей (у всех стен немного)
    for _ in range(rnd.randint(2, 4)):
        bx = rnd.randint(1, 14)
        by = rnd.choice([2, 6, 10, 14])
        if rnd.random() < 0.55:
            c = shift(pal["moss"], rnd.randint(-12, 12))
        else:
            c = shift(wl, -rnd.randint(4, 10))
        px(ox + bx, oy + by, c)
        if rnd.random() < 0.6:
            px(ox + min(15, bx + 1), oy + by, shift(c, -6))
    if variant == 1:      # сильно заросшая/запятнанная стена
        for _ in range(3):
            bx, by = rnd.randint(1, 12), rnd.randint(1, 13)
            c = shift(pal["moss"], rnd.randint(-14, 14))
            for dy in range(2):
                for dx in range(2):
                    if rnd.random() < 0.8:
                        px(ox + bx + dx, oy + by + dy, c)
    elif variant == 2:    # трещина в кладке
        cx, cy = rnd.randint(3, 12), 0
        while cy < 15:
            px(ox + cx, oy + cy, shift(wm, -6))
            if rnd.random() < 0.5:
                px(ox + max(0, cx - 1), oy + cy, shift(wl, -8))
            cy += 1
            cx = max(1, min(14, cx + rnd.choice([-1, 0, 0, 1])))
    elif variant == 3:    # метки темы: отдельные «руны»/звёзды на кладке
        for _ in range(3):
            cx, cy = rnd.randint(2, 13), rnd.randint(2, 13)
            c = shift(acc, rnd.randint(-10, 26))
            px(ox + cx, oy + cy, c)
            if rnd.random() < 0.5:
                px(ox + cx + 1, oy + cy, shift(c, -14))
            if rnd.random() < 0.4:
                px(ox + cx, oy + cy + 1, shift(c, -20))
        # один кирпич заметно темнее (ремонт кладки)
        dy = rnd.choice([1, 5, 9, 13])
        for xx in range(4, 12):
            px(ox + xx, oy + dy, shift(wl, -8))
            px(ox + xx, oy + dy + 1, shift(wl, -4))


# --------------------------------------------------------------- пол/плиты
def draw_floor(ox, oy, pal, variant=0, seed=None, water=False):
    rnd = random.Random(seed)
    base, fs = pal["floor"], pal["fs"]
    for y in range(16):
        for x in range(16):
            px(ox + x, oy + y, shift(base, rnd.randint(-6, 6)))
    # швы каменных плит: рваные, без сплошных линий (не «кирпич»)
    gap = shift(base, -11)
    for (gy, x0, x1) in ((5, 0, 6), (5, 9, 15), (11, 2, 8), (11, 11, 15)):
        for x in range(x0, x1 + 1):
            if rnd.random() < 0.88:
                px(ox + x, oy + gy, gap)
    for (band, jx) in ((0, 7), (6, 3), (12, 12)):
        for y in range(band, min(16, band + 5)):
            if y == 5 or y == 11:
                continue
            if rnd.random() < 0.85:
                px(ox + jx, oy + y, gap)
    # мелкая крошка + редкие светлые песчинки
    for _ in range(6):
        sx, sy = rnd.randint(0, 15), rnd.randint(0, 15)
        if rnd.random() < 0.55:
            px(ox + sx, oy + sy, shift(fs, rnd.randint(-8, 10)))
        else:
            px(ox + sx, oy + sy, shift(base, rnd.randint(8, 14)))
    if variant == 1:      # трещины
        for _ in range(2):
            cx, cy = rnd.randint(1, 14), rnd.randint(0, 6)
            ln = rnd.randint(5, 10)
            for i in range(ln):
                px(ox + cx, oy + cy, shift(base, -16))
                if rnd.random() < 0.4:
                    px(ox + max(0, cx - 1), oy + cy, shift(base, -10))
                cy += 1
                if cy > 15:
                    break
                cx = max(0, min(15, cx + rnd.choice([-1, 0, 1])))
    elif variant == 2:    # галька/булыжники
        for _ in range(rnd.randint(5, 7)):
            sx, sy = rnd.randint(1, 14), rnd.randint(1, 14)
            c = shift(fs, rnd.randint(6, 18))
            px(ox + sx, oy + sy, c)
            px(ox + sx + 1, oy + sy, shift(c, -8))
    elif variant == 3:    # мох/кровь/споры (акцент темы)
        for _ in range(rnd.randint(2, 3)):
            sx, sy = rnd.randint(1, 12), rnd.randint(1, 12)
            c = shift(pal["moss"], rnd.randint(-10, 16))
            for dy in range(3):
                for dx in range(3):
                    if (dx == 1 or dy == 1) and rnd.random() < 0.75:
                        px(ox + sx + dx, oy + sy + dy, shift(c, rnd.randint(-6, 6)))
    elif variant == 4:    # щебень (плотная крошка)
        for _ in range(22):
            sx, sy = rnd.randint(0, 15), rnd.randint(0, 15)
            px(ox + sx, oy + sy, shift(fs, rnd.randint(-12, 16)))
    elif variant == 5:    # крупная плита с отколотыми углами
        rect(ox, oy, ox + 15, oy + 15, shift(base, 3))
        for xx in range(16):
            px(ox + xx, oy, shift(base, 12))
            px(ox + xx, oy + 15, shift(base, -14))
        for yy in range(16):
            px(ox, oy + yy, shift(base, 6))
            px(ox + 15, oy + yy, shift(base, -10))
        for (cx, cy) in ((0, 0), (15, 15), (15, 0)):
            px(ox + cx, oy + cy, gap)
        px(ox + 6, oy + 7, shift(base, -16))
        px(ox + 7, oy + 8, shift(base, -14))
    if water:             # «мокрый» пол: блики воды (гроты)
        for _ in range(4):
            sx, sy = rnd.randint(1, 13), rnd.randint(1, 14)
            c = (44, 82, 86, 255)
            px(ox + sx, oy + sy, c)
            px(ox + sx + 1, oy + sy, shift(c, 12))


def glow_floor(ox, oy, pal, seed=None, style="crack"):
    rnd = random.Random(seed)
    draw_floor(ox, oy, pal, variant=0, seed=seed)
    g = pal["glow"]
    if style == "crack":
        cx = 8
        for y in range(2, 14):
            wdt = 1 if y % 3 else 2
            for i in range(wdt):
                px(ox + max(0, min(15, cx + i)), oy + y, shift(g, -20))
            px(ox + max(0, min(15, cx)), oy + y, g)
            if y % 2 == 0:
                px(ox + max(0, min(15, cx - 1)), oy + y, shift(g, -45))
            if rnd.random() < 0.6:
                cx += rnd.choice([-1, 0, 1])
                cx = max(3, min(12, cx))
    elif style == "eyes":
        rect(ox, oy, ox + 15, oy + 15, (12, 11, 16, 255))
        for (ex, ey) in ((4, 6), (11, 9)):
            for dx in (-1, 0, 1):
                px(ox + ex + dx, oy + ey, pal["glow"])
                px(ox + ex + dx, oy + ey + 1, shift(pal["glow"], -50))
            px(ox + ex, oy + ey, (10, 10, 10, 255))
    elif style == "candle":
        rect(ox, oy, ox + 15, oy + 15, (14, 12, 18, 255))
        rect(ox + 7, oy + 6, ox + 8, oy + 13, (150, 140, 200, 255))
        px(ox + 7, oy + 5, (200, 200, 230, 255))
        px(ox + 7, oy + 3, (250, 220, 120, 255))
        px(ox + 8, oy + 4, (240, 180, 80, 255))
        px(ox + 6, oy + 4, (240, 190, 90, 255))
        rect(ox + 6, oy + 14, ox + 9, oy + 14, (90, 84, 100, 255))


# ---------------------------------------------------- спец-тайлы атласа
def tile_bones(ox, oy, seed=None):
    rnd = random.Random(seed)
    draw_floor(ox, oy, NEUTRAL, variant=2, seed=seed)
    bone = (150, 142, 120)
    # череп
    for dy in range(4):
        for dx in range(5):
            if (dx == 0 or dx == 4) and (dy == 0 or dy == 3):
                continue
            px(ox + 5 + dx, oy + 6 + dy, shift(bone, rnd.randint(-8, 8)))
    px(ox + 6, oy + 7, (30, 28, 26, 255))
    px(ox + 8, oy + 7, (30, 28, 26, 255))
    # кости
    for (bx, by, horiz) in ((2, 11, True), (10, 12, False), (11, 3, False)):
        for i in range(4):
            x = bx + (i if horiz else 0)
            y = by + (0 if horiz else i)
            px(ox + x, oy + y, shift(bone, rnd.randint(-10, 10)))
        px(ox + bx, oy + by, shift(bone, 14))
    px(ox + 12, oy + 5, shift(bone, -6))


def tile_web(ox, oy, seed=None):
    import math
    rnd = random.Random(seed)
    draw_floor(ox, oy, NEUTRAL, variant=1, seed=seed)
    w = (190, 195, 205, 150)
    wd = (150, 155, 165, 110)
    cx, cy = 8, 8
    # радиальные нити: 8 направлений
    for (dx, dy) in ((-1, -1), (1, -1), (-1, 1), (1, 1), (0, -1), (0, 1),
                     (-1, 0), (1, 0)):
        n = math.sqrt(dx * dx + dy * dy)
        for i in range(1, 8):
            x = cx + int(round(dx * i / n))
            y = cy + int(round(dy * i / n))
            px(ox + x, oy + y, wd if i % 2 else w)
    # дуги-кольца (рваные)
    for r in (3, 6):
        for a in range(0, 360, 6):
            seg = (a // 45) % 2
            if seg == 0 and a % 18 >= 12:
                continue
            ang = a * math.pi / 180.0
            x = cx + int(round(r * math.cos(ang)))
            y = cy + int(round(r * math.sin(ang)))
            if 0 <= x < 16 and 0 <= y < 16:
                px(ox + x, oy + y, w if a % 12 < 6 else wd)


def tile_blood(ox, oy, seed=None):
    rnd = random.Random(seed)
    draw_floor(ox, oy, NEUTRAL, variant=0, seed=seed)
    red = (108, 22, 24)
    dark = (74, 14, 16)
    for (bx, by, r) in ((7, 7, 3), (4, 10, 2), (11, 5, 2), (10, 11, 1)):
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r + 1 and rnd.random() < 0.85:
                    px(ox + bx + dx, oy + by + dy,
                       shift(red if rnd.random() < 0.7 else dark, rnd.randint(-8, 8)))
    for _ in range(5):
        px(ox + rnd.randint(0, 15), oy + rnd.randint(0, 15), dark)


def tile_carpet(ox, oy):
    rect(ox, oy, ox + 15, oy + 15, (88, 26, 28, 255))
    rnd = random.Random(31)
    for y in range(16):
        for x in range(16):
            if rnd.random() < 0.12:
                px(ox + x, oy + y, (100, 32, 33, 255))
    gold = (188, 148, 62)
    for x in range(16):
        px(ox + x, oy, gold)
        px(ox + x, oy + 15, gold)
    for y in range(16):
        px(ox, oy + y, gold)
        px(ox + 15, oy + y, gold)
    for (dx, dy) in ((4, 4), (11, 4), (4, 11), (11, 11), (7, 7), (8, 7),
                     (7, 8), (8, 8)):
        px(ox + dx, oy + dy, gold)


def tile_mosaic(ox, oy):
    a = (186, 156, 72)
    b = (136, 106, 44)
    rnd = random.Random(77)
    for y in range(16):
        for x in range(16):
            c = a if ((x // 2 + y // 2) % 2 == 0) else b
            px(ox + x, oy + y, shift(c, rnd.randint(-8, 8)))
    for k in range(0, 16, 4):
        for i in range(16):
            px(ox + i, oy + k, shift(b, -18))
            px(ox + k, oy + i, shift(b, -18))


def tile_column(ox, oy):
    draw_floor(ox, oy, NEUTRAL, variant=0, seed=909)
    stone = (76, 74, 68)
    for y in range(16):
        for x in range(4, 12):
            c = stone
            if x <= 5:
                c = shift(stone, 16)
            elif x >= 10:
                c = shift(stone, -18)
            if y in (0, 1, 14, 15):
                c = shift(c, 8)
            px(ox + x, oy + y, c)
    # капитель и база шире
    for y in (0, 15):
        for x in range(3, 13):
            px(ox + x, oy + y, shift(stone, y == 0 and 22 or -10))
    px(ox + 7, oy + 6, shift(stone, -22))
    px(ox + 8, oy + 7, shift(stone, -22))
    px(ox + 7, oy + 10, shift(stone, -14))


def tile_landing(ox, oy, up: bool, seed=None):
    rnd = random.Random(seed)
    stone = (56, 54, 60) if up else (38, 36, 43)
    for y in range(16):
        for x in range(16):
            c = shift(stone, rnd.randint(-5, 5))
            px(ox + x, oy + y, c)
    # каменная окантовка площадки
    edge = shift(stone, 22)
    dked = shift(stone, -22)
    for i in range(16):
        px(ox + i, oy, edge)
        px(ox + i, oy + 15, dked)
        px(ox, oy + i, edge)
        px(ox + 15, oy + i, dked)
    # ступени: вверх — светлее к верху; вниз — темнее к низу
    for band in range(3):
        y0 = 3 + band * 4
        t = shift(stone, (16 - band * 9) if up else (-4 - band * 8))
        for y in range(y0, y0 + 3):
            for x in range(3, 13):
                px(ox + x, oy + y, shift(t, rnd.randint(-3, 3)))
        for x in range(3, 13):
            px(ox + x, oy + y0 + 3, dked)


def tile_exit(ox, oy):
    draw_floor(ox, oy, NEUTRAL, variant=0, seed=606)
    frame = (124, 74, 186)
    inner = (196, 148, 255)
    for i in range(16):
        px(ox + i, oy, frame)
        px(ox + i, oy + 15, frame)
        px(ox, oy + i, frame)
        px(ox + 15, oy + i, frame)
    for (cx, cy) in ((7, 7), (8, 7), (7, 8), (8, 8), (5, 9), (10, 6), (6, 4),
                     (9, 10)):
        px(ox + cx, oy + cy, inner)


# ------------------------------------------------------------- сборка атласа
def O(cx, cy):
    return (cx * TILE, cy * TILE)


# --- ряд 0: стены данжей 1-2 + колонна + старая стена
x, y = O(0, 0)
draw_brick(x, y, dict(wall=(48, 48, 56), wm=(28, 28, 34), wh=(72, 72, 82),
                      wl=(36, 36, 42), acc=(60, 60, 70), floor=NEUTRAL["floor"],
                      fs=NEUTRAL["fs"], moss=(52, 62, 44), glow=(0, 0, 0)), 0, 101)
x, y = O(1, 0)
tile_column(x, y)
for i, pal in enumerate(PALS[0:8]):
    cx = (2, 3, 4, 5, 6, 7, 0, 1)[i]
    cy = 0 if i < 6 else 4
    x, y = O(cx, cy)
    draw_brick(x, y, pal, 0, 200 + i)

# --- ряд 1: полы (нейтральные + данж 1) и кости
x, y = O(0, 1)
draw_floor(x, y, NEUTRAL, 0, 301)
x, y = O(1, 1)
draw_floor(x, y, NEUTRAL, 1, 302)
x, y = O(2, 1)
draw_floor(x, y, NEUTRAL, 3, 303)
x, y = O(3, 1)
tile_bones(x, y)
for i, idx in enumerate([0, 1, 2, 3]):   # катакомбы/пустота/кости/багр.
    pal = PALS[idx]
    x, y = O(4 + i, 1)
    draw_floor(x, y, pal, {0: 0, 1: 4, 2: 2, 3: 0}[i], 310 + i,
               water=(i == 0))

# --- ряд 2: лестничные площадки, выход, паутина, кровь, свечения D1
x, y = O(0, 2)
tile_landing(x, y, True, 401)
x, y = O(1, 2)
tile_landing(x, y, False, 402)
x, y = O(2, 2)
tile_exit(x, y)
x, y = O(3, 2)
tile_web(x, y)
x, y = O(4, 2)
tile_blood(x, y)
for i, pal in enumerate(PALS[0:4]):
    x, y = O(5 + i, 2)
    glow_floor(x, y, pal, 420 + i)

# --- ряд 3: свечение D1-4, ковёр, мозаика
x, y = O(0, 3)
glow_floor(x, y, PALS[3], 430)
x, y = O(1, 3)
tile_carpet(x, y)
x, y = O(2, 3)
tile_mosaic(x, y)

# --- ряды 4-5: данж 2 (стены уже нарисованы), полы, свечения, глаза, свеча
for i, pal in enumerate(PALS[4:8]):
    x, y = O(2 + i, 4)
    draw_floor(x, y, pal, i % 2, 440 + i)
for i, pal in enumerate(PALS[4:8]):
    x, y = O(6 + i if i < 2 else (i - 2), 4 if i < 2 else 5)
    glow_floor(x, y, pal, 450 + i,
               style="eyes" if pal["id"] == "rlyeh_throne" else "crack")
x, y = O(7, 5)
glow_floor(x, y, PALS[15], 460, style="candle")

# --- ряды 6-7: данж 3
for i, pal in enumerate(PALS[8:12]):
    floors = {8: ((2, 6), (3, 6)), 9: ((6, 6), (7, 6)),
              10: ((2, 7), (3, 7)), 11: ((6, 7), (7, 7))}
    for k, (cx, cy) in enumerate(floors[i + 8]):
        x, y = O(cx, cy)
        draw_floor(x, y, pal, k, 470 + i * 2 + k, water=(i == 8))
# стены данжа 3: (0,6),(5,6),(1,7),(5,7)
for i, (cx, cy) in enumerate(((0, 6), (5, 6), (1, 7), (5, 7))):
    x, y = O(cx, cy)
    draw_brick(x, y, PALS[8 + i], 0, 480 + i)
# свечения данжа 3: (4,6),(0,7),(4,7),(2,5)
for i, (cx, cy) in enumerate(((4, 6), (0, 7), (4, 7))):
    x, y = O(cx, cy)
    glow_floor(x, y, PALS[8 + i], 490 + i)
# (2,5) уже занят глазами — выше (style eyes ставится для rlyeh_throne)
# поправка: (2,5) должен быть глазами rlyeh_throne
x, y = O(2, 5)
glow_floor(x, y, PALS[11], 493, style="eyes")

# --- ряды 8-9: данж 4
for i, (cx, cy) in enumerate(((0, 8), (5, 8), (1, 9), (5, 9))):
    x, y = O(cx, cy)
    draw_brick(x, y, PALS[12 + i], 0, 500 + i)
floors4 = {12: ((2, 8), (3, 8)), 13: ((6, 8), (7, 8)),
           14: ((2, 9), (3, 9)), 15: ((6, 9), (7, 9))}
for i, pal_idx in enumerate(floors4):
    for k, (cx, cy) in enumerate(floors4[pal_idx]):
        x, y = O(cx, cy)
        draw_floor(x, y, PALS[pal_idx], k + (i % 2), 510 + i * 2 + k)
for i, (cx, cy) in enumerate(((4, 8), (0, 9), (4, 9))):
    x, y = O(cx, cy)
    glow_floor(x, y, PALS[12 + i], 520 + i)

# --- ряды 10-25: варианты тем (кол. 0-2 стены, кол. 3-7 полы)
for ti, pal in enumerate(PALS):
    ry = VAR_ROW0 + ti
    for v in range(3):
        x, y = O(v, ry)
        draw_brick(x, y, pal, v + 1, 600 + ti * 10 + v)
    for v in range(5):
        x, y = O(3 + v, ry)
        draw_floor(x, y, pal, v + 1, 650 + ti * 10 + v,
                   water=(pal["id"] == "drowned_grottos" and v % 2 == 0))


# ------------------------------------------------- спрайты лестниц/портала
def sprite_stairs(up: bool):
    w, h = 24, 28
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = im.load()
    rnd = random.Random(55 if up else 66)
    stone = (86, 82, 74) if up else (72, 68, 76)
    dark = shift(stone, -26)
    lite = shift(stone, 20)
    for y in range(h):
        for x in range(w):
            d[x, y] = (0, 0, 0, 0)
    # боковые стены проёма
    for y in range(h):
        for x in range(w):
            if x <= 2 or x >= w - 3:
                c = shift(stone, rnd.randint(-8, 8))
                if x == 2 or x == w - 3:
                    c = dark
                if y in (0, 1, 2, h - 1):
                    c = shift(stone, 10)
                d[x, y] = c
    # верхняя балка
    for y in range(3):
        for x in range(w):
            if 2 < x < w - 3:
                d[x, y] = shift(stone, 14 - y * 6 + rnd.randint(-4, 4))
    # ступени: вверх — светлее к верху, вниз — темнее ко дну
    steps = 6
    top, bot = 3, h - 1
    band_h = (bot - top) // steps
    for s in range(steps):
        y0 = top + s * band_h
        frac = s / (steps - 1)
        if up:
            tread = shift(stone, int(-6 + 52 * frac))
            riser = shift(stone, int(-30 + 34 * frac))
        else:
            tread = shift(stone, int(26 - 44 * frac))
            riser = shift(stone, int(4 - 40 * frac))
        inset = 3 + int(1 * (1 - frac)) if up else 3 + int(1 * frac)
        for y in range(y0, min(bot + 1, y0 + band_h)):
            c = riser if y >= y0 + band_h - 1 else tread
            for x in range(inset, w - inset):
                d[x, y] = shift(c, rnd.randint(-4, 4))
    if up:
        # свет сверху: тёплое пятно на верхней площадке
        for y in range(top, top + band_h):
            for x in range(6, w - 6):
                old = d[x, y]
                d[x, y] = (min(255, old[0] + 70), min(255, old[1] + 62),
                           min(255, old[2] + 30), 255)
    else:
        # темнота снизу
        for y in range(bot - band_h, bot + 1):
            for x in range(3, w - 3):
                k = (y - (bot - band_h)) / band_h
                old = d[x, y]
                d[x, y] = (int(old[0] * (1 - 0.85 * k)),
                           int(old[1] * (1 - 0.85 * k)),
                           int(old[2] * (1 - 0.85 * k)), 255)
    return im


def sprite_portal():
    import math
    w, h = 26, 30
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = im.load()
    rnd = random.Random(707)
    cx, cy = w / 2.0, h / 2.0
    rx, ry = 11.0, 13.0
    for y in range(h):
        for x in range(w):
            dx = (x - cx) / rx
            dy = (y - cy) / ry
            r = math.sqrt(dx * dx + dy * dy)
            if r > 1.0:
                continue
            if r > 0.86:
                d[x, y] = (222, 182, 82, 255)      # золотое кольцо
            elif r > 0.72:
                d[x, y] = (150, 92, 220, 255)      # фиолет. обод
            elif r > 0.18:
                ang = math.atan2(dy, dx)
                sw = math.sin(ang * 3.0 + r * 9.0)
                if sw > 0.55:
                    d[x, y] = (150, 110, 235, 255)
                elif sw > -0.1:
                    d[x, y] = (86, 52, 150, 255)
                else:
                    d[x, y] = (40, 22, 76, 255)
            else:
                d[x, y] = (18, 10, 34, 255)
    for _ in range(10):
        ang = rnd.uniform(0, 6.283)
        rr = rnd.uniform(0.25, 0.85)
        x = int(cx + rx * rr * math.cos(ang))
        y = int(cy + ry * rr * math.sin(ang))
        if 0 <= x < w and 0 <= y < h:
            d[x, y] = (230, 220, 255, 255)
    return im


img.save("/home/z/my-project/game/mini-rpg/assets/tilesets/dungeon_tiles.png")
sprite_stairs(True).save(
    "/home/z/my-project/game/mini-rpg/assets/sprites/dungeon/stairs_up.png")
sprite_stairs(False).save(
    "/home/z/my-project/game/mini-rpg/assets/sprites/dungeon/stairs_down.png")
sprite_portal().save(
    "/home/z/my-project/game/mini-rpg/assets/sprites/dungeon/portal.png")
print("atlas:", img.size, "-> rows 0-9 redrawn, variant rows 10-25 added")
print("sprites: stairs_up/stairs_down/portal saved")
