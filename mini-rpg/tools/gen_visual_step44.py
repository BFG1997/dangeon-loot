#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Шаг 44 — второй проход визуальной чистки атласов подземелья.

Запускается ПОВЕРХ результата шага 43 (gen_visual_step43.py уже применён
к файлам). Идемпотентность НЕ гарантируется: повторный запуск сгладит
ещё раз. Поэтому перед запуском атласы должны быть в состоянии «после 43».

ПОЛ (dungeon_tiles_iso_floor.png, тайлы 32x16):
  - контраст точек/пятен режется ещё примерно в 2 раза: тексели, заметно
    отклоняющиеся от среднего тайла, подтягиваются к нему (outlier-pull),
    затем лёгкое соседнее усреднение. Лестницы/кровь/glow — деликатно.

СТЕНЫ (dungeon_tiles_iso_wall.png, тайлы 32x80: ромб-верх 16 px + фасад):
  - убирается зеленовато-жёлтый оттенок: каналы R/G/B подтягиваются
    к яркости (сильная десатурация) + лёгкий холодный сдвиг (b+, r-);
  - горизонтальные полосы кладки и «лесенки»: вертикальное сглаживание
    фасада (усреднение по столбцу внутри тайла) + подтягивание к среднему;
  - ромб-верх и окна (ряды 26..41) — мягко, свечение стекла сохраняется.

CUTAWAY-РЯДЫ: в конец атласа стен дописывается ВТОРАЯ копия всех рядов
(0..ORIG_ROWS-1 -> ORIG_ROWS..2*ORIG_ROWS-1), где верх фасада и ромб-верх
прозрачны, а нижняя кромка стены (CUT_KEEP px) сохранена вместе с тонкой
светлой линией «среза». Игра ставит эти координаты на верхней ступени
ghost-лестницы: стена «срезается», герой виден целиком, низ стены читается.

Запуск: python tools/gen_visual_step44.py  (из корня игры)
"""
import os
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
FLOOR = os.path.join(ROOT, "assets", "tilesets", "dungeon_tiles_iso_floor.png")
WALL = os.path.join(ROOT, "assets", "tilesets", "dungeon_tiles_iso_wall.png")

GLOW_TILES = {(5, 2), (6, 2), (7, 2), (0, 3), (6, 4), (7, 4), (0, 5), (1, 5),
              (4, 6), (0, 7), (4, 7), (2, 5), (4, 8), (0, 9), (4, 9), (7, 5)}
BLOOD_TILE = (4, 2)
STAIRS_TILES = {(0, 2), (1, 2), (2, 2)}
WINDOW_ROW0, WINDOW_ROW1 = 26, 41

TILE_W, FLOOR_H, WALL_H = 32, 16, 80
TOP_DIAMOND = 16          # ромб-верх в тайле стены
CUT_KEEP = 22             # сколько px низа фасада сохраняет cutaway-ряд
CUT_EDGE = 2              # толщина светлой линии «среза»


def lerp(a, b, t):
    return a + (b - a) * t


def tile_mean(px, x0, y0, tw, th):
    opaque = [px[x, y] for y in range(y0, y0 + th) for x in range(x0, x0 + tw)
              if px[x, y][3] > 100]
    if not opaque:
        return None
    n = len(opaque)
    return (sum(c[0] for c in opaque) / n,
            sum(c[1] for c in opaque) / n,
            sum(c[2] for c in opaque) / n)


def outlier_pull(img, x0, y0, tw, th, thresh=26.0, pull=0.6):
    """Точки/пятна: тексели дальше thresh от среднего тянем к среднему."""
    px = img.load()
    mean = tile_mean(px, x0, y0, tw, th)
    if mean is None:
        return
    mr, mg, mb = mean
    for y in range(y0, y0 + th):
        for x in range(x0, x0 + tw):
            c = px[x, y]
            if c[3] <= 100:
                continue
            d = max(abs(c[0] - mr), abs(c[1] - mg), abs(c[2] - mb))
            if d > thresh:
                t = pull * min(1.0, (d - thresh) / thresh + 0.35)
                r = lerp(c[0], mr, t)
                g = lerp(c[1], mg, t)
                b = lerp(c[2], mb, t)
                px[x, y] = (int(round(r)), int(round(g)), int(round(b)), c[3])


def neighbor_soft(img, x0, y0, tw, th, mix=0.25):
    px = img.load()
    new = {}
    for y in range(y0, y0 + th):
        for x in range(x0, x0 + tw):
            c = px[x, y]
            if c[3] <= 100:
                continue
            ns = []
            for (dx, dy) in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if x0 <= nx < x0 + tw and y0 <= ny < y0 + th:
                    nc = px[nx, ny]
                    if nc[3] > 100:
                        ns.append(nc)
            if not ns:
                continue
            nr = sum(n[0] for n in ns) / len(ns)
            ng = sum(n[1] for n in ns) / len(ns)
            nb = sum(n[2] for n in ns) / len(ns)
            new[(x, y)] = (int(round(lerp(c[0], nr, mix))),
                           int(round(lerp(c[1], ng, mix))),
                           int(round(lerp(c[2], nb, mix))), c[3])
    for k, v in new.items():
        px[k] = v


def desaturate_cool(img, x0, y0, tw, th, desat=0.72, cool=6.0, y_from=0):
    """Уводит зеленовато-жёлтый камень к холодному серому."""
    px = img.load()
    for y in range(y0 + y_from, y0 + th):
        for x in range(x0, x0 + tw):
            c = px[x, y]
            if c[3] <= 100:
                continue
            r, g, b = c[0], c[1], c[2]
            lum = 0.299 * r + 0.587 * g + 0.114 * b
            r = lerp(r, lum, desat)
            g = lerp(g, lum, desat)
            b = lerp(b, lum, desat)
            b = min(255.0, b + cool)
            r = max(0.0, r - cool * 0.4)
            px[x, y] = (int(round(r)), int(round(g)), int(round(b)), c[3])


def vsmooth_facade(img, x0, y0, tw=32, th=80, mix=0.4):
    """Вертикальное сглаживание фасада: убирает горизонтальные полосы
    кладки и шум-«лесенки», вертикальные швы читаемы."""
    px = img.load()
    new = {}
    for y in range(y0 + TOP_DIAMOND, y0 + th):
        for x in range(x0, x0 + tw):
            c = px[x, y]
            if c[3] <= 100:
                continue
            ns = []
            for dy in (-1, 1, -2, 2):
                ny = y + dy
                if y0 + TOP_DIAMOND <= ny < y0 + th:
                    nc = px[x, ny]
                    if nc[3] > 100:
                        ns.append(nc)
            if not ns:
                continue
            nr = sum(n[0] for n in ns) / len(ns)
            ng = sum(n[1] for n in ns) / len(ns)
            nb = sum(n[2] for n in ns) / len(ns)
            new[(x, y)] = (int(round(lerp(c[0], nr, mix))),
                           int(round(lerp(c[1], ng, mix))),
                           int(round(lerp(c[2], nb, mix))), c[3])
    for k, v in new.items():
        px[k] = v


def make_cut_rows(img, orig_rows):
    """Дописывает вниз атласа cutaway-копии всех рядов."""
    px = img.load()
    w, _h = img.size
    for row in range(orig_rows):
        for y in range(WALL_H):
            for x in range(w):
                px[x, (orig_rows + row) * WALL_H + y] = \
                    px[x, row * WALL_H + y]
    # срез: всё выше нижней кромки прозрачно; над кромкой — светлая линия
    keep_from = WALL_H - CUT_KEEP            # индекс y внутри тайла
    edge_from = keep_from - CUT_EDGE
    for row in range(orig_rows, orig_rows * 2):
        y0 = row * WALL_H
        for y in range(WALL_H):
            for x in range(w):
                c = px[x, y0 + y]
                if y < edge_from:
                    if c[3] > 0:
                        px[x, y0 + y] = (c[0], c[1], c[2], 0)
                elif y < keep_from:
                    # линия среза: светлее камня, но без неона
                    if c[3] > 100:
                        lum = 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
                        v = int(min(255.0, lum * 1.35 + 24.0))
                        px[x, y0 + y] = (v, v, min(255, v + 8), 210)
                    else:
                        px[x, y0 + y] = (c[0], c[1], c[2], 0)


def main():
    # ---------------- ПОЛ ----------------
    img = Image.open(FLOOR).convert("RGBA")
    w, h = img.size
    cols, rows = w // TILE_W, h // FLOOR_H
    for row in range(rows):
        for col in range(cols):
            x0, y0 = col * TILE_W, row * FLOOR_H
            if (col, row) in GLOW_TILES or (col, row) == BLOOD_TILE \
                    or (col, row) in STAIRS_TILES:
                outlier_pull(img, x0, y0, TILE_W, FLOOR_H, 30.0, 0.4)
            else:
                outlier_pull(img, x0, y0, TILE_W, FLOOR_H, 22.0, 0.65)
                outlier_pull(img, x0, y0, TILE_W, FLOOR_H, 22.0, 0.45)
                neighbor_soft(img, x0, y0, TILE_W, FLOOR_H, 0.18)
    img.save(FLOOR)
    print("floor atlas: spots calmed x2 ->", FLOOR)

    # ---------------- СТЕНЫ ----------------
    img = Image.open(WALL).convert("RGBA")
    w, h = img.size
    cols, rows = w // TILE_W, h // WALL_H
    orig_rows = rows
    # расширяем холст под cutaway-копии
    big = Image.new("RGBA", (w, h * 2), (0, 0, 0, 0))
    big.paste(img, (0, 0))
    img = big
    for row in range(rows):
        for col in range(cols):
            x0, y0 = col * TILE_W, row * WALL_H
            if WINDOW_ROW0 <= row <= WINDOW_ROW1:
                desaturate_cool(img, x0, y0, TILE_W, WALL_H, 0.45, 4.0)
            else:
                desaturate_cool(img, x0, y0, TILE_W, WALL_H, 0.72, 6.0)
                vsmooth_facade(img, x0, y0)
                outlier_pull(img, x0, y0, TILE_W, WALL_H, 24.0, 0.5)
    make_cut_rows(img, orig_rows)
    img.save(WALL)
    print("wall atlas: gray-cold, no bands, +%d cut rows -> %s"
          % (orig_rows, WALL))


if __name__ == "__main__":
    main()
