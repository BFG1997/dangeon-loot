#!/usr/bin/env python3
# Шаг 42: атлас изо-стен под вдвое более высокие стены.
# Прежний атлас: 256 x 2016, тайлы 32x48 (ромб-верх 16px + фасад 32px,
# фасад = 16 мировых px при масштабе слоя 0.5). Новый: 256 x 3360,
# тайлы 32x80: тот же ромб-верх, фасад 64px (= 32 мировых px, ISO_WALL_H=32).
#
# Фасад достраивается ПОВТОРОМ кирпичных рядов (курс 8px) с сохранением
# горизонтальных швов, нижняя кромка (контакт с полом, мох) — одна, как
# раньше. Окна (ряды 26..41, кол. 0..2) рисуются ОДИН раз в середине
# нового фасада; заполнение — из парного тайла-варианта стены той же
# темы (ряд N-16, тот же столбец), чтобы кладка совпадала.
from PIL import Image

SRC = "/home/z/my-project/game/mini-rpg/assets/tilesets/dungeon_tiles_iso_wall.png"

OLD_RH = 48    # высота старого тайла
NEW_RH = 80    # высота нового тайла (16 ромб + 64 фасад)
COLS = 8
ROWS = 42

src = Image.open(SRC).convert("RGBA")
dst = Image.new("RGBA", (COLS * 32, ROWS * NEW_RH), (0, 0, 0, 0))

def band(img, x0, y0, y1):
    """полоса тайла [y0..y1) шириной 32"""
    return img.crop((x0, y0, x0 + 32, y1))

def is_empty(tile):
    # полностью прозрачный тайл: MAX альфы == 0 (углы ромба всегда пустые)
    return tile.getextrema()[3][1] == 0

WIN_ROW0 = 26   # первый ряд оконных тайлов (vr=10)
WIN_ROW1 = 41   # последний (vr=25)

def rebuild_plain(tile, ox, ny):
    """обычная стена: ромб + фасад 64px из повторов курсов + нижняя кромка"""
    dst.paste(band(tile, 0, 0, 16), (ox, ny))          # ромб-верх
    segA = band(tile, 0, 16, 40)                       # 3 курса (24px)
    segB = band(tile, 0, 16, 24)                       # 1 курс (8px)
    segE = band(tile, 0, 40, 48)                       # кромка+мох (8px)
    y = ny + 16
    dst.paste(segA, (ox, y)); y += 24                  # 24
    dst.paste(segA, (ox, y)); y += 24                  # 48
    dst.paste(segB, (ox, y)); y += 8                   # 56
    dst.paste(segE, (ox, y)); y += 8                   # 64 -> полный фасад

def rebuild_window(tile, filler, ox, ny):
    """оконная стена: кладка из парного варианта, окно ОДИН раз в середине"""
    dst.paste(band(tile, 0, 0, 16), (ox, ny))          # ромб-верх (с окном нет)
    fA = band(filler, 0, 16, 40)                       # кладка 24px
    fB = band(filler, 0, 16, 24)                       # курс 8px
    fE = band(filler, 0, 40, 48)                       # кромка+мох 8px
    winband = band(tile, 0, 16, 40)                    # окно с кладкой 24px
    y = ny + 16
    dst.paste(fA, (ox, y)); y += 24                    # 24
    dst.paste(winband, (ox, y)); y += 24               # 48 — окно в середине
    dst.paste(fB, (ox, y)); y += 8                     # 56
    dst.paste(fE, (ox, y)); y += 8                     # 64 -> полный фасад

for r in range(ROWS):
    for c in range(COLS):
        ox = c * 32
        oy_old = r * OLD_RH
        tile = src.crop((ox, oy_old, ox + 32, oy_old + OLD_RH))
        if is_empty(tile):
            continue
        ny = r * NEW_RH
        if WIN_ROW0 <= r <= WIN_ROW1 and c <= 2:
            fy = (r - 16) * OLD_RH
            filler = src.crop((ox, fy, ox + 32, fy + OLD_RH))
            rebuild_window(tile, filler, ox, ny)
        else:
            rebuild_plain(tile, ox, ny)

dst.save(SRC)
print("wall atlas:", dst.size, "->", SRC)
