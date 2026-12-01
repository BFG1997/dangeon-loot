# -*- coding: utf-8 -*-
"""Шаг 39 — НАСТОЯЩИЕ ЛЕСТНИЦЫ (взамен пирамидальных заглушек шага 38).

Что делает скрипт:
1) assets/sprites/dungeon/stairs_up.png и stairs_down.png — холст прежний
   56x68 (2x HD, как у шага 38; STAIRS_SCALE 0.75 и STAIRS_ISO_OFF -21 в
   dungeon.gd не меняются — коллизий нет, зона клика Area2D 24x24 в центре
   ромба клетки та же). Геометрия рисуется в 1x (28x34) чистыми пиксельными
   формами и апскейлится 2x — ступени читаются чётко.

   ЛЕСТНИЦА ВНИЗ — открытый проём в полу: каменная окантовка ромба,
   пять СВЕТЛЫХ проступей и ТЁМНЫХ подступёнков уходят ВНИЗ и гаснут
   в чёрном зеве; справа — перила (столбики и поручень), слева — устой.
   ЛЕСТНИЦА ВВЕРХ — марш из шести ступеней, ПОДНИМАЮЩИЙСЯ от тёмной
   плиты-основания к светлой арке наверху; справа — перила, слева — устой.

2) assets/tilesets/dungeon_tiles_iso_floor.png — тайлы-«лестницы»
   (клетки (0,2) TILE_UP и (1,2) TILE_DOWN) заменяются на нейтральную
   тёмную площадку: лестницу теперь рисует спрайт, а тайл не спорит с
   ним ярким узором (раньше под спрайтом лежала «пирамида» из атласа).

Запуск: python3 tools/gen_stairs_step39.py  (из корня проекта)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from PIL import Image, ImageDraw

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SPRITES = os.path.join(ROOT, "assets", "sprites", "dungeon")
ATLAS = os.path.join(ROOT, "assets", "tilesets", "dungeon_tiles_iso_floor.png")

LW, LH = 28, 34              # 1x логика; холст 2x = 56x68


def shift(c, k):
    if len(c) == 3:
        r, g, b = c
        a = 255
    else:
        r, g, b, a = c
    if k >= 0:
        return (min(255, int(r + (255 - r) * k)), min(255, int(g + (255 - g) * k)),
                min(255, int(b + (255 - b) * k)), a)
    return (max(0, int(r * (1 + k))), max(0, int(g * (1 + k))),
            max(0, int(b * (1 + k))), a)


class Px:
    """Пиксельный холст 1x с изо-примитивами."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.d.point((x, y), c)

    def poly(self, pts, c):
        self.d.polygon(pts, fill=c)

    def line(self, x0, y0, x1, y1, c):
        self.d.line([x0, y0, x1, y1], fill=c)

    def hline(self, y, x0, x1, c):
        self.d.line([x0, y, x1, y], fill=c)


def dia(cx, cy, hw, hh):
    """Ромб 2:1: центр, полуширина, полувысота."""
    return [(cx, cy - hh), (cx + hw, cy), (cx, cy + hh), (cx - hw, cy)]


# ============================================================ ЛЕСТНИЦА ВНИЗ
def stairs_down_1x():
    im = Px(LW, LH)
    cx = 14
    frame = (128, 120, 110)      # тёплый камень
    frame_hi = shift(frame, 0.40)
    frame_d = shift(frame, -0.40)
    tread_c = (168, 162, 150)    # проступь — светлая
    riser_c = (44, 40, 38)       # подступёнок — тёмный
    portal = (26, 16, 40)        # тёмный проём (вниз — холодная тьма)

    # 1) МАРШ, ОПУСКАЮЩИЙСЯ ВНИЗ: семь ступеней от плиты-площадки
    # (уровень пола этажа, верх холста) вниз к тёмному проёму; каждая
    # ступень НИЖЕ и темнее, фронт — боковая грань справа. Визуальный
    # язык тот же, что у лестницы наверх — только марш уходит ВНИЗ.
    n = 7
    top_y = 7                 # проступь верхней ступени (уровень пола)
    drop = 3                  # спуск ступени
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.6 * frac)
        hh = int(4 - 0.4 * frac)
        cy = top_y + i * drop
        # тёмный подступёнок (фронт)
        im.poly([(cx - hw, cy), (cx + hw, cy), (cx + hw, cy + drop),
                 (cx - hw, cy + drop)], shift(riser_c, -0.06 * frac))
        # боковая грань справа — объём
        im.poly([(cx + hw - 1, cy - hh), (cx + hw, cy), (cx + hw, cy + drop),
                 (cx + hw - 1, cy + drop - hh)], shift(riser_c, -0.24))
        im.poly(dia(cx, cy, hw, hh), shift(tread_c, -0.28 * frac))
        im.hline(cy, cx - hw, cx + hw, shift(tread_c, 0.28 - 0.14 * frac))
        im.hline(cy + 1, cx - hw, cx + hw, shift(tread_c, -0.48))
    # плита-площадка уровня пола наверху (светлая: пол освещён)
    im.poly([(cx - 9, 4), (cx + 9, 4), (cx + 9, 6), (cx - 9, 6)],
            shift(frame_d, 0.04))
    im.hline(4, cx - 9, cx + 9, shift(frame, 0.16))

    # 2) ТЁМНЫЙ ПРОЁМ ВНИЗУ: каменная арка, изнутри — холодная тьма.
    # Марш уходит в провал — свет этажа остаётся наверху
    aw = 5
    ptop, pbot = 27, 33
    im.poly([(cx - aw + 1, ptop), (cx + aw - 1, ptop),
             (cx + aw - 1, pbot - 1), (cx - aw + 1, pbot - 1)], portal)
    # холодное фиолетовое свечение из глубины (у дна арки сильнее)
    for y in range(ptop, pbot):
        for x in range(cx - aw + 2, cx + aw - 1):
            k = (y - ptop) / float(pbot - ptop)
            im.put(x, y, (int(26 + 26 * k), int(16 + 16 * k), int(40 + 56 * k)))
    # каменная арка: стойки и дуга
    for y in range(ptop, pbot):
        im.put(cx - aw, y, shift(frame, 0.08))
        im.put(cx - aw + 1, y, frame_d)
        im.put(cx + aw, y, shift(frame, 0.08))
        im.put(cx + aw - 1, y, frame_d)
    for t in range(-aw, aw + 1):
        yy = pbot - int((1.0 - (float(t) / aw) ** 2) * 3)
        im.put(cx + t, yy, shift(frame, 0.10))
    for x in range(cx - aw, cx + aw + 1):
        im.put(x, pbot - 1, shift(frame, 0.14))

    # 3) перила справа: столбик на КАЖДОЙ ступени (2 px) + поручень
    rail = (144, 110, 66)
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.6 * frac)
        cy = top_y + i * drop
        bx = cx + hw + 2
        top_y_r = cy - int(4 - 2 * frac)
        for y in range(top_y_r, cy + 1):
            im.put(bx, y, shift(rail, -0.08))
            im.put(bx + 1, y, shift(rail, -0.30))
            im.put(bx + 2, y, shift(rail, -0.42))
        im.put(bx, top_y_r, shift(rail, 0.28))
    for i in range(n - 1):
        f0, f1 = i / float(n - 1), (i + 1) / float(n - 1)
        hw0, hw1 = int(8 - 0.6 * f0), int(8 - 0.6 * f1)
        x0 = cx + hw0 + 2
        y0 = top_y + i * drop - int(4 - 2 * f0)
        x1 = cx + hw1 + 2
        y1 = top_y + (i + 1) * drop - int(4 - 2 * f1)
        im.line(x0, y0, x1, y1, shift(rail, 0.18))
        im.line(x0 + 1, y0, x1 + 1, y1, shift(rail, -0.02))

    # 4) левая ТЕТИВА: каменный бортик вдоль марша + устой наверху
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.6 * frac)
        cy = top_y + i * drop
        bx = cx - hw - 2
        for y in range(cy - 2, cy + drop):
            im.put(bx, y, shift(frame_d, 0.04))
            im.put(bx + 1, y, shift(frame_d, -0.14))
    for x in range(0, 3):
        for y in range(4, 11):
            im.put(x, y, shift(frame_d, 0.02))
    for x in range(0, 3):
        im.put(x, 4, shift(frame, 0.20))
    return im.img


# ============================================================ ЛЕСТНИЦА ВВЕРХ
def stairs_up_1x():
    im = Px(LW, LH)
    cx = 14
    frame = (124, 118, 112)
    frame_hi = shift(frame, 0.32)
    frame_d = shift(frame, -0.40)
    tread_c = (160, 154, 146)
    riser_c = (52, 48, 44)

    # 1) МАРШ: 7 ступеней ПОДНИМАЮТСЯ от плиты-основания к арке;
    # марш УЖЕ (hw 8) и у каждой проступи ТЁМНАЯ боковая грань справа
    n = 7
    base_y = 28               # проступь нижней ступени
    rise = 3
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.8 * frac)
        hh = int(4 - 0.5 * frac)
        cy = base_y - i * rise
        im.poly([(cx - hw, cy), (cx + hw, cy), (cx + hw, cy + rise),
                 (cx - hw, cy + rise)], shift(riser_c, -0.06 * frac))
        # боковая грань справа — объём ступени
        im.poly([(cx + hw - 1, cy - hh), (cx + hw, cy), (cx + hw, cy + rise),
                 (cx + hw - 1, cy + rise - hh)],
                shift(riser_c, -0.24))
        im.poly(dia(cx, cy, hw, hh), shift(tread_c, -0.20 * frac))
        im.hline(cy, cx - hw, cx + hw, shift(tread_c, 0.30 - 0.10 * frac))
        im.hline(cy + 1, cx - hw, cx + hw, shift(tread_c, -0.46))
    # плита-основание на полу (тёмный фундамент марша)
    im.poly([(cx - 9, 31), (cx + 9, 31), (cx + 9, 33), (cx - 9, 33)],
            shift(frame_d, 0.04))
    im.hline(31, cx - 9, cx + 9, shift(frame, 0.14))

    # 2) ТЁМНЫЙ ПРОЁМ наверху: каменная арка, изнутри — тёплый свет.
    # верх марша упирается не в плиту, а в дверной проём со светом
    aw = 6
    top, bot = 1, 12
    # тёмная внутренность проёма
    im.poly([(cx - aw + 1, top + 1), (cx + aw - 1, top + 1),
             (cx + aw - 1, bot - 1), (cx - aw + 1, bot - 1)], (30, 24, 34))
    # тёплое свечение из глубины проёма (наверху ярче — светлый выход)
    for y in range(top + 1, bot):
        for x in range(cx - aw + 2, cx + aw - 1):
            k = 1.0 - (y - top) / float(bot - top)
            im.put(x, y, (min(255, int(206 + 48 * k)),
                          min(255, int(168 + 62 * k)),
                          min(255, int(106 + 50 * k))))
    # каменная арка: стойки и дуга
    for y in range(top, bot):
        im.put(cx - aw, y, shift(frame, 0.10))
        im.put(cx - aw + 1, y, frame_d)
        im.put(cx + aw, y, shift(frame, 0.10))
        im.put(cx + aw - 1, y, frame_d)
    for t in range(-aw, aw + 1):
        yy = bot - int((1.0 - (float(t) / aw) ** 2) * 5)
        im.put(cx + t, yy, shift(frame, 0.14))
    for x in range(cx - aw, cx + aw + 1):
        im.put(x, top, shift(frame, 0.24))
    # свет из арки ложится на верхние ступени (шире и ярче)
    for y in range(bot, 18):
        k = max(0.0, 1.0 - (y - bot) / 8.0)
        for x in range(cx - 7, cx + 7):
            a = im.img.getpixel((x, y))
            if a[3] > 0:
                im.put(x, y, (min(255, int(a[0] + 110 * k)),
                              min(255, int(a[1] + 94 * k)),
                              min(255, int(a[2] + 44 * k)), a[3]))

    # 3) перила справа: столбик на КАЖДОЙ ступени (2 px) + наклонный
    # поручень из тёплого дуба — направление марша читается
    rail = (140, 106, 62)
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.8 * frac)
        cy = base_y - i * rise
        bx = cx + hw + 2
        top_y = cy - int(4 - 2 * frac)
        for y in range(top_y, cy + 1):
            im.put(bx, y, shift(rail, -0.08))
            im.put(bx + 1, y, shift(rail, -0.30))
        im.put(bx, top_y, shift(rail, 0.28))
    for i in range(n - 1):
        f0, f1 = i / float(n - 1), (i + 1) / float(n - 1)
        hw0, hw1 = int(8 - 0.8 * f0), int(8 - 0.8 * f1)
        x0 = cx + hw0 + 2
        y0 = base_y - i * rise - int(4 - 2 * f0)
        x1 = cx + hw1 + 2
        y1 = base_y - (i + 1) * rise - int(4 - 2 * f1)
        im.line(x0, y0, x1, y1, shift(rail, 0.18))
        im.line(x0 + 1, y0, x1 + 1, y1, shift(rail, -0.02))

    # 4) левая ТЕТИВА: каменный бортик вдоль ВСЕГО марша слева + устой
    for i in range(n):
        frac = i / float(n - 1)
        hw = int(8 - 0.8 * frac)
        cy = base_y - i * rise
        bx = cx - hw - 2
        for y in range(cy - 2, cy + rise):
            im.put(bx, y, shift(frame_d, 0.04))
            im.put(bx + 1, y, shift(frame_d, -0.14))
    for x in range(0, 3):
        for y in range(25, 32):
            im.put(x, y, shift(frame_d, 0.02))
    for x in range(0, 3):
        im.put(x, 25, shift(frame, 0.20))
    return im.img


# ============================================== тайлы-площадки в атласе пола
def patch_floor_atlas():
    """Клетки (0,2) и (1,2) атласа пола -> нейтральная тёмная площадка.

    Спрайт лестницы рисует ступени сам; тайл под ним больше не спорит
    с ним ярким узором (раньше там была «пирамида» из атласа шага 38).
    """
    im = Image.open(ATLAS).convert("RGBA")
    stone = (52, 50, 56)
    hi = shift(stone, 0.30)
    lo = shift(stone, -0.35)
    for col in (0, 1):
        ox, oy = col * 32, 2 * 16
        # ромб 32x16 с каменной окантовкой и тёмной серединой
        for y in range(16):
            for x in range(32):
                dx = (x - 16) / 16.0
                dy = (y - 8) / 8.0
                if abs(dx) + abs(dy) > 1.0:
                    im.putpixel((ox + x, oy + y), (0, 0, 0, 0))
                    continue
                edge = abs(dx) + abs(dy)
                if edge > 0.86:
                    c = hi if dy < 0 else lo
                elif edge > 0.7:
                    c = shift(stone, 0.06)
                else:
                    c = shift(stone, -0.18)
                im.putpixel((ox + x, oy + y), c)
    im.save(ATLAS)
    print("atlas floor: TILE_UP/TILE_DOWN -> тёмные площадки (спрайт решает)")


def to_hd(img_1x):
    """Апскейл 1x -> 2x (nearest): чистые толстые пиксели."""
    return img_1x.resize((img_1x.width * 2, img_1x.height * 2),
                         Image.NEAREST).convert("RGBA")


if __name__ == "__main__":
    os.makedirs(SPRITES, exist_ok=True)
    to_hd(stairs_up_1x()).save(os.path.join(SPRITES, "stairs_up.png"))
    to_hd(stairs_down_1x()).save(os.path.join(SPRITES, "stairs_down.png"))
    print("stairs: марши 56x68 сохранены (вверх — к арке со светом,"
          " вниз — проём в пол, уходящий в темноту)")
    patch_floor_atlas()
