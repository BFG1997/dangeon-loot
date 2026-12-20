# -*- coding: utf-8 -*-
"""Этап 63 (задача 5, продолжение — «варьирование тайлов»): варианты
тайлов мира в рядах 3-4 атласа assets/tilesets/world_tiles.png.

Существующие ряды 0-2 НЕ перерисовываются (проверка идентичности после
запуска обязательна): каждый новый тайл рисуется в пустую клетку.
Детерминизм — свой Random(seed) на тайл, глобальное состояние random
не используется.

Ряд 3 (обычные варианты):
  (0,3) светлый мрамор v2  — кладка со сдвигом (running bond)
  (1,3) тёмный мрамор v2   — кладка со сдвигом
  (2,3) ковёр v2           — ромб смещён, другие метки кромки
  (3,3) брусчатка v2       — крупные плиты, швы со сдвигом
  (4,3) земля v2           — галька
  (5,3) трава пучками      — вертикальные травинки, без цветов
  (6,3) трава с клевером   — светлые круглые пятна
  (7,3) цветущая v2        — синие/оранжевые цветы в других местах
Ряд 4 (редкие):
  (0,4) мрамор с трещиной (светлый)
  (3,4) брусчатка с мхом
  (5,4) высокая трава

Плюс текстура тумана космоса: assets/sprites/props/fog_wisp.png (96x48)
— мягкие фиолетово-синие полосы с градиентом альфы (для Sprite2D).
"""
import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from px import Cv, C, shade

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ATLAS = os.path.join(ROOT, "assets", "tilesets", "world_tiles.png")
FOG = os.path.join(ROOT, "assets", "sprites", "props", "fog_wisp.png")
T = 16


# ---------------------------------------------------------------- палитры
# из tools/gen_world_art.py (базовые тайлы) — варианты держат ту же гамму
MARBLE_L = C(178, 178, 194)
MARBLE_L_LINE = C(150, 150, 168)
MARBLE_D = C(128, 128, 148)
MARBLE_D_LINE = C(104, 104, 124)
PATH_BASE = C(96, 94, 110)
PATH_STONE = C(138, 134, 152)
PATH_HI = C(160, 156, 174)
PATH_LO = C(114, 110, 128)
DIRT_BASE = C(134, 108, 76)
DIRT_SPECK_D = C(114, 90, 62)
DIRT_SPECK_L = C(150, 124, 88)
DIRT_TOP = C(122, 98, 68)
GRASS = C(94, 146, 78)
GRASS_BLADE = C(74, 122, 62)
GRASS_LIGHT = C(116, 166, 96)
CLOVER = C(108, 158, 88)
CLOVER_RIM = C(84, 132, 70)
CARPET = C(172, 44, 58)
CARPET_HI = C(212, 92, 84)
CARPET_LO = C(128, 28, 40)
CARPET_GOLD = C(238, 196, 96)
FLOWER_BLUE = C(150, 190, 250)
FLOWER_ORANGE = C(240, 160, 90)
MOSS = C(88, 130, 74)
MOSS_DARK = C(70, 108, 60)


def fill(c, col):
    c.R(0, 0, 15, 15, col)


# ---------------------------------------------------------------- варианты
def v_marble_bond(c, light=True):
    """Мрамор «кладка со сдвигом»: горизонтальные швы на y=0/8,
    вертикальные — x=0 в верхней половине и x=8 в нижней."""
    base = MARBLE_L if light else MARBLE_D
    line = MARBLE_L_LINE if light else MARBLE_D_LINE
    fill(c, base)
    # горизонтальные швы
    c.HLINE(0, 0, 15, line)
    c.HLINE(8, 0, 15, line)
    # вертикальные швы со сдвигом
    c.VLINE(0, 0, 7, line)
    c.VLINE(8, 8, 15, line)
    # кромка тайла — как у базового мрамора (право/низ чуть темнее)
    c.HLINE(15, 0, 15, shade(base, -0.08))
    c.VLINE(15, 0, 15, shade(base, -0.08))
    rnd = random.Random(6301 if light else 6302)
    for _ in range(4):
        x, y = rnd.randrange(1, 15), rnd.randrange(1, 15)
        c.P(x, y, shade(base, 0.12 if rnd.random() > 0.5 else -0.12))


def v_marble_crack(c):
    """Редкий светлый мрамор с трещиной (диагональная, со сколотым бликом)."""
    v_marble_bond(c, True)
    rnd = random.Random(6303)
    x, y = 3 + rnd.randrange(2), 2 + rnd.randrange(2)
    steps = [(1, 1), (1, 1), (1, 0), (1, 1), (0, 1), (1, 1), (1, 0)]
    for dx, dy in steps:
        c.P(x, y, shade(MARBLE_L, -0.34))
        c.P(x + 1, y, shade(MARBLE_L, -0.24))
        x += dx
        y += dy


def v_carpet(c):
    """Ковёр v2: ромб смещён к центру-низу, метки по кромке другие."""
    fill(c, CARPET)
    c.HLINE(0, 0, 15, CARPET_HI)
    c.VLINE(0, 0, 15, CARPET_HI)
    c.HLINE(15, 0, 15, CARPET_LO)
    c.VLINE(15, 0, 15, CARPET_LO)
    # ромб ниже и правее базового
    c.P(10, 4, CARPET_GOLD); c.P(11, 4, CARPET_GOLD)
    c.P(9, 5, CARPET_GOLD);  c.P(12, 5, CARPET_GOLD)
    c.P(10, 6, CARPET_GOLD); c.P(11, 6, CARPET_GOLD)
    # метки кромки: пары у верхнего/нижнего края
    c.P(2, 2, C(198, 60, 72)); c.P(3, 2, C(198, 60, 72))
    c.P(12, 13, C(198, 60, 72)); c.P(13, 13, C(198, 60, 72))


def v_path(c):
    """Брусчатка v2: две крупные плиты со смещённым вертикальным швом."""
    fill(c, PATH_BASE)
    c.R(0, 0, 15, 7, PATH_STONE)
    c.R(0, 8, 15, 15, PATH_STONE)
    # швы: верхняя плита разрезана у x=11, нижняя — у x=3
    c.VLINE(11, 0, 7, PATH_LO)
    c.VLINE(3, 8, 15, PATH_LO)
    # блики верхних кромок
    c.HLINE(0, 0, 15, PATH_HI)
    c.HLINE(8, 8, 15, PATH_HI)
    # внешняя кромка тайла чуть темнее — как у базовой брусчатки
    c.HLINE(15, 0, 15, PATH_LO)
    c.VLINE(15, 0, 15, PATH_LO)
    rnd = random.Random(6304)
    for _ in range(3):
        x, y = rnd.randrange(1, 15), rnd.randrange(1, 15)
        c.P(x, y, shade(PATH_STONE, 0.1 if rnd.random() > 0.5 else -0.1))


def v_path_moss(c):
    """Редкая брусчатка с мхом в швах."""
    v_path(c)
    rnd = random.Random(6305)
    for _ in range(4):
        x = rnd.choice([2, 6, 10, 13])
        y = rnd.choice([3, 5, 9, 12])
        c.P(x, y, MOSS); c.P(x + 1, y, MOSS)
        c.P(x, y + 1, MOSS_DARK)


def v_dirt(c):
    """Земля v2: галька вместо крапа."""
    fill(c, DIRT_BASE)
    c.HLINE(0, 0, 15, DIRT_TOP)
    rnd = random.Random(6306)
    for _ in range(6):
        x, y = rnd.randrange(0, 14), rnd.randrange(1, 14)
        pebble = DIRT_SPECK_L if rnd.random() > 0.5 else DIRT_SPECK_D
        c.P(x, y, pebble); c.P(x + 1, y, pebble)
        c.P(x, y + 1, shade(pebble, -0.12))
    for _ in range(4):
        c.P(rnd.randrange(16), rnd.randrange(16),
            DIRT_SPECK_D if rnd.random() > 0.5 else DIRT_SPECK_L)


def v_grass_tufts(c):
    """Трава пучками: вертикальные травинки со светлыми кончиками."""
    fill(c, GRASS)
    rnd = random.Random(6307)
    for _ in range(9):
        x, y = rnd.randrange(1, 15), rnd.randrange(1, 13)
        c.VLINE(x, y, y + 2, GRASS_BLADE)
        c.P(x, y - 1, GRASS_LIGHT)


def v_grass_clover(c):
    """Трава с клевером: три светлых пятна с тёмной кромкой."""
    fill(c, GRASS)
    rnd = random.Random(6308)
    for cx, cy in [(3, 3), (10, 6), (5, 11)]:
        for dx in range(-1, 2):
            for dy in range(-1, 2):
                if abs(dx) + abs(dy) <= 1:
                    c.P(cx + dx, cy + dy, CLOVER)
        c.P(cx - 1, cy + 1, CLOVER_RIM)
        c.P(cx + 1, cy - 1, CLOVER_RIM)
    for _ in range(4):
        c.P(rnd.randrange(16), rnd.randrange(16), GRASS_LIGHT)


def v_grass_tall(c):
    """Редкая высокая трава: основа темнее, травинки выше."""
    fill(c, shade(GRASS, -0.07))
    rnd = random.Random(6309)
    for _ in range(8):
        x, y = rnd.randrange(0, 15), rnd.randrange(0, 11)
        h = 3 if rnd.random() > 0.4 else 4
        c.VLINE(x, y, y + h, GRASS_BLADE)
        c.P(x, y - 1, GRASS_LIGHT)
    for _ in range(3):
        c.P(rnd.randrange(16), rnd.randrange(16), GRASS_LIGHT)


def v_flowers2(c):
    """Цветущая v2: синие и оранжевые цветы в других местах."""
    fill(c, GRASS)
    rnd = random.Random(6310)
    for _ in range(8):
        c.P(rnd.randrange(16), rnd.randrange(16), GRASS_BLADE)
    for (fx, fy, fc) in [(5, 3, FLOWER_BLUE), (12, 5, FLOWER_ORANGE),
                         (3, 11, FLOWER_BLUE), (10, 12, FLOWER_BLUE),
                         (7, 7, FLOWER_ORANGE)]:
        c.P(fx, fy, fc); c.P(fx + 1, fy, fc)
        c.P(fx, fy + 1, shade(fc, -0.25))


# ---------------------------------------------------------------- сборка
def main():
    sheet = Image.open(ATLAS).convert("RGBA")
    before = sheet.copy()
    grid = {
        (0, 3): lambda c: v_marble_bond(c, True),
        (1, 3): lambda c: v_marble_bond(c, False),
        (2, 3): v_carpet,
        (3, 3): v_path,
        (4, 3): v_dirt,
        (5, 3): v_grass_tufts,
        (6, 3): v_grass_clover,
        (7, 3): v_flowers2,
        (0, 4): v_marble_crack,
        (3, 4): v_path_moss,
        (5, 4): v_grass_tall,
    }
    for (cx, cy), fn in grid.items():
        c = Cv(T, T)
        fn(c)
        sheet.paste(c.img, (cx * T, cy * T))
        print("  tile", (cx, cy), "-> OK")
    # контроль: ряды 0-2 не тронуты
    region_before = before.crop((0, 0, 128, 48))
    region_after = sheet.crop((0, 0, 128, 48))
    assert region_before.tobytes() == region_after.tobytes(), \
        "ряды 0-2 изменились — отмена"
    sheet.save(ATLAS)
    print("atlas ->", ATLAS, sheet.size)

    # ---- туман космоса: 96x48, мягкие полосы
    fw, fh = 96, 48
    rnd = random.Random(6363)
    img = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
    px = img.load()
    blobs = [(30, 22, 24, 10), (58, 18, 22, 9), (74, 28, 18, 8)]
    for y in range(fh):
        for x in range(fw):
            a = 0.0
            for bx, by, rx, ry in blobs:
                dx = (x - bx) / float(rx)
                dy = (y - by) / float(ry)
                d = (dx * dx + dy * dy) ** 0.5
                if d < 1.0:
                    a = max(a, (1.0 - d) ** 2 * 0.55)
            if a <= 0.0:
                continue
            noise = 0.9 + 0.2 * rnd.random()
            a = min(0.6, a * noise)
            t = a / 0.6
            r = int(120 + 50 * t)
            g = int(110 + 45 * t)
            b = int(180 + 40 * t)
            px[x, y] = (r, g, b, int(a * 255))
    img.save(FOG)
    print("fog ->", FOG, img.size)


if __name__ == "__main__":
    main()
