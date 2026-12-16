#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Шаг 43 — визуальное успокоение атласов подземелья (этап «чистый кадр»).

ПОЛ (dungeon_tiles_iso_floor.png, 256x416, тайлы 32x16):
  - мелкий тексельный шум сглаживается (соседнее усреднение + подтягивание
    к среднему тайла): контраст пятен падает примерно в 2-3 раза;
  - цвет пола нейтрализуется (зелёно-жёлтый уклон уходит к яркости);
  - СВЕТЯЩИЕСЯ тайлы тем (16 «glow»-клеток) перестают быть неоновыми
    маркерами: насыщенные тексели приглушаются к среднему тайла;
  - кровавые пятна (4,2) темнее и спокойнее;
  - лестницы/выход (0..2,2) — только лёгкое сглаживание.

СТЕНЫ (dungeon_tiles_iso_wall.png, 256x3360, тайлы 32x80):
  - кладка спокойнее: контраст кирпичей/швов сглаживается (~2x),
    вертикальный «риф» соседних кирпичей мягче;
  - мох и пятна на фасадах мягче;
  - ромб-верх сохраняет чёткость (обработка мягче);
  - окна (ряды 26..41) — деликатная обработка, стекло светится как раньше.

Запуск: python3 tools/gen_visual_step43.py  (из корня игры)
"""
import os
import sys
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
FLOOR = os.path.join(ROOT, "assets", "tilesets", "dungeon_tiles_iso_floor.png")
WALL = os.path.join(ROOT, "assets", "tilesets", "dungeon_tiles_iso_wall.png")

# «glow»-тайлы из THEMES..THEMES_4 (dungeon_bestiary.gd)
GLOW_TILES = {(5, 2), (6, 2), (7, 2), (0, 3), (6, 4), (7, 4), (0, 5), (1, 5),
              (4, 6), (0, 7), (4, 7), (2, 5), (4, 8), (0, 9), (4, 9), (7, 5)}
BLOOD_TILE = (4, 2)
STAIRS_TILES = {(0, 2), (1, 2), (2, 2)}
WINDOW_ROW0, WINDOW_ROW1 = 26, 41     # ряды атласа стен


def lerp(a, b, t):
    return a + (b - a) * t


def process_tile(img, x0, y0, tw, th, mix_n=0.35, pull=0.35, neutral=0.2,
                 facade_only=False):
    """Сглаживание одного тайла: сосед-микс + подтягивание к среднему."""
    px = img.load()
    w, h = img.size
    opaque = []
    for y in range(y0, y0 + th):
        for x in range(x0, x0 + tw):
            if px[x, y][3] > 100:
                opaque.append((x, y, px[x, y]))
    if not opaque:
        return
    mr = sum(p[2][0] for p in opaque) / len(opaque)
    mg = sum(p[2][1] for p in opaque) / len(opaque)
    mb = sum(p[2][2] for p in opaque) / len(opaque)
    new = {}
    for (x, y, c) in opaque:
        if facade_only and y - y0 < 16:      # ромб-верх не трогаем сильно
            continue
        # соседнее усреднение (только непрозрачные соседи)
        ns = []
        for (dx, dy) in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = x + dx, y + dy
            if x0 <= nx < x0 + tw and y0 <= ny < y0 + th:
                nc = px[nx, ny]
                if nc[3] > 100:
                    ns.append(nc)
        r, g, b = c[0], c[1], c[2]
        if ns:
            nr = sum(n[0] for n in ns) / len(ns)
            ng = sum(n[1] for n in ns) / len(ns)
            nb = sum(n[2] for n in ns) / len(ns)
            r, g, b = lerp(r, nr, mix_n), lerp(g, ng, mix_n), lerp(b, nb, mix_n)
        # подтягивание к среднему тайла
        r, g, b = lerp(r, mr, pull), lerp(g, mg, pull), lerp(b, mb, pull)
        # нейтрализация цвета (к яркости)
        if neutral > 0:
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            r, g = lerp(r, lum, neutral * 0.8), lerp(g, lum, neutral)
        new[(x, y)] = (int(round(r)), int(round(g)), int(round(b)), c[3])
    for (x, y), c in new.items():
        px[x, y] = c


def calm_glow_tile(img, x0, y0, tw, th):
    """Свечение тем: насыщенные яркие тексели → приглушенные к среднему."""
    px = img.load()
    opaque = [(x, y, px[x, y]) for y in range(y0, y0 + th)
              for x in range(x0, x0 + tw) if px[x, y][3] > 100]
    if not opaque:
        return
    mr = sum(p[2][0] for p in opaque) / len(opaque)
    mg = sum(p[2][1] for p in opaque) / len(opaque)
    mb = sum(p[2][2] for p in opaque) / len(opaque)
    for (x, y, c) in opaque:
        r, g, b = c[0], c[1], c[2]
        sat = max(r, g, b) - min(r, g, b)
        if sat > 55 or max(r, g, b) > 150:
            t = 0.55
            r = lerp(r, mr, t)
            g = lerp(g, mg, t)
            b = lerp(b, mb, t)
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            r, g, b = lerp(r, lum, 0.3), lerp(g, lum, 0.3), b
            px[x, y] = (int(round(r)), int(round(g)), int(round(b)), c[3])


def dim_tile(img, x0, y0, tw, th, dim=0.75, desat=0.25):
    """Кровь: темнее и спокойнее."""
    px = img.load()
    for y in range(y0, y0 + th):
        for x in range(x0, x0 + tw):
            c = px[x, y]
            if c[3] <= 100:
                continue
            r, g, b = c[0] * dim, c[1] * dim, c[2] * dim
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            r, g, b = lerp(r, lum, desat), lerp(g, lum, desat), lerp(b, lum, desat)
            px[x, y] = (int(round(r)), int(round(g)), int(round(b)), c[3])


def main():
    # ---------------- ПОЛ ----------------
    img = Image.open(FLOOR).convert("RGBA")
    w, h = img.size
    cols, rows = w // 32, h // 16
    for row in range(rows):
        for col in range(cols):
            x0, y0 = col * 32, row * 16
            if (col, row) in GLOW_TILES:
                calm_glow_tile(img, x0, y0, 32, 16)
                process_tile(img, x0, y0, 32, 16, 0.30, 0.28, 0.15)
            elif (col, row) == BLOOD_TILE:
                dim_tile(img, x0, y0, 32, 16, 0.74, 0.30)
                process_tile(img, x0, y0, 32, 16, 0.25, 0.20, 0.15)
            elif (col, row) in STAIRS_TILES:
                process_tile(img, x0, y0, 32, 16, 0.18, 0.12, 0.05)
            else:
                process_tile(img, x0, y0, 32, 16, 0.35, 0.35, 0.22)
    img.save(FLOOR)
    print("floor atlas calmed:", FLOOR)

    # ---------------- СТЕНЫ ----------------
    img = Image.open(WALL).convert("RGBA")
    w, h = img.size
    cols, rows = w // 32, h // 80
    for row in range(rows):
        for col in range(cols):
            x0, y0 = col * 32, row * 80
            if WINDOW_ROW0 <= row <= WINDOW_ROW1:
                # окна: деликатно — стекло остаётся светящимся
                process_tile(img, x0, y0, 32, 80, 0.18, 0.10, 0.04)
            else:
                # фасад спокойнее; ромб-верх почти не трогаем
                process_tile(img, x0, y0, 32, 80, 0.30, 0.22, 0.08,
                             facade_only=True)
                process_tile(img, x0, y0, 32, 80, 0.12, 0.06, 0.04)
    img.save(WALL)
    print("wall atlas calmed:", WALL)


if __name__ == "__main__":
    main()
