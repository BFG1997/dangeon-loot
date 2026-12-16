#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ШАГ 54 — двери, пересчитанные ПО ГЕОМЕТРИИ ФАСАДА (работа над ошибками).

Прежние двери (шаг 51) «летали в воздухе»: полотно висело на оффсете
(+/-4, +17.5) от центра клетки — низ полотна на 31 px НИЖЕ нижней кромки
фасада. Кроме того, полотно шириной 16 мира.px лежало СРАЗУ на двух
плоскостях (южный фасад slope +0.5 и восточный -0.5) — половина двери
всегда была «не в стене».

Геометрия фасадов клетки (мир, центр клетки в (0,0); проверено зондом
probe_geom54: нижняя кромка блока стены = нижние рёбра базового ромба):
  южный фасад (Y+):     x in [-8, 0],  низ  y = +0.5*x + 4  (slope +0.5)
  восточный фасад (X+): x in [0, +8],  низ  y = -0.5*x + 4  (slope -0.5)

Новые двери: контент 12 мир.px шириной — свой сегмент фасада [8 px]
плюс 4 px на КОПЛАНАРНЫЙ фасад соседа, который рисуется РАНЬШЕ двери
(для ns — сосед ЗАПАДНЕЕ, для ew — сосед СЕВЕРНЕЕ). Низ полотна лежит
НА нижней кромке фасада, верх рамы — на 29 px выше (выше — кладка).
Холст 2x 32x76 (мир 16x38); посадка: центр холста = клетка + (±6, -13.5).

В холсте (мир.px от центра, X вправо, Y вниз):
  xc in [-6, +6];  низ фасада yb(xc) = 14.5 + slope*xc;
  рама: перекладина yb-29..yb-26, косяки 1.5 px, порог 2 px;
  полотно: 8 px между косяками, 4 доски, 2 железные полосы.

Запуск: python3 tools/gen_doors_step54.py
"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

A = "/home/z/my-project/work/rar42/assets/sprites/props"
SS = 4.0          # супер-сэмплинг (итог — LANCZOS-даунсемпл)

STONE_L = (176, 180, 188)
STONE_M = (132, 136, 146)
STONE_D = (92, 95, 104)
WOOD_L = (186, 134, 80)
WOOD_M = (150, 101, 55)
WOOD_D = (104, 66, 35)
WOOD_XD = (74, 46, 24)
IRON = (156, 158, 152)
IRON_D = (112, 114, 110)
GOLD = (238, 196, 96)
DARK = (22, 20, 28)
FLOOR_IN = (54, 50, 60)

W_CANVAS, H_CANVAS = 32, 76       # холст 2x -> мир 16x38
PANEL_TOP = 4.0                   # зазор перекладина->полотно
BEAM_H = 3.0                      # перекладина
SILL_H = 2.0                      # порог
POST_W = 1.5                      # косяк
LEAF_OVER = 0.5                   # полотно уже проёма с каждой стороны


def lerp(c1, c2, t):
    return tuple(int(round(a + (b - a) * t)) for a, b in zip(c1, c2))


def mul(c, k):
    return tuple(max(0, min(255, int(round(v * k)))) for v in c)


def P(x, y):
    """мир.px (от центра холста) -> суперсэмпл px."""
    return ((x + W_CANVAS / 2.0) * SS, (y + H_CANVAS / 2.0) * SS)


def para(d, x0, x1, ytop, h, slope, fill):
    """Параллелограмм в плоскости фасада: боковые рёбра вертикальны,
    верх/низ наклонены slope. ytop — высота ВЕРХНЕГО ребра у x0."""
    d.polygon([P(x0, ytop), P(x1, ytop + slope * (x1 - x0)),
               P(x1, ytop + slope * (x1 - x0) + h), P(x0, ytop + h)],
              fill=fill)


def vline(d, x, y0, y1, fill, w=0.5):
    d.line([P(x, y0), P(x, y1)], fill=fill, width=max(1, int(w * SS)))


def hline(d, y, x0, x1, slope, fill, w=0.5):
    d.line([P(x0, y + slope * (x0 - 0)), P(x1, y + slope * (x1 - 0))],
           fill=fill, width=max(1, int(w * SS)))


def circle(d, cx, cy, r, fill):
    d.ellipse([P(cx - r, cy - r), P(cx + r, cy + r)], fill=fill)


def dark_outline(img):
    """Тёмный контур силуэта — дверь читается на фоне кладки."""
    arr = np.asarray(img.convert("RGBA")).copy()
    a = arr[..., 3]
    dil = np.asarray(Image.fromarray(a).filter(ImageFilter.MaxFilter(3)))
    outline = (dil > 60) & (a <= 60)
    if outline.any():
        arr[..., 0][outline] = 12
        arr[..., 1][outline] = 12
        arr[..., 2][outline] = 16
        arr[..., 3][outline] = 160
    return Image.fromarray(arr)


def draw_door(path, slope, locked, opened):
    img = Image.new("RGBA", (int(W_CANVAS * SS), int(H_CANVAS * SS)), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    x0, x1 = -6.0, 6.0                    # контент: 12 мир.px

    def yb(xc):                           # низ кромки фасада (мир.px холста)
        return 14.5 + slope * xc

    yt = yb(x0) - 29.0                    # верх перекладины (у левого края)
    # ---- РАМА
    para(d, x0, x1, yt, BEAM_H, slope, STONE_M)
    hline(d, yt + 0.4, x0, x1, slope, STONE_L, 0.8)         # светлая кромка
    para(d, x0, x0 + POST_W, yt + BEAM_H, yb(x0) - yt - BEAM_H,
         slope, STONE_M)
    para(d, x1 - POST_W, x1, yt + BEAM_H,
         yb(x1 - POST_W) - yt - BEAM_H, slope, STONE_D)
    vline(d, x0 + POST_W, yt + BEAM_H + 2, yb(x0) - 1, STONE_L, 0.5)
    vline(d, x1 - POST_W, yt + BEAM_H + 2, yb(x1 - POST_W) - 1, STONE_L, 0.5)
    # ---- проём (тьма помещения за дверью)
    para(d, x0 + POST_W, x1 - POST_W, yt + BEAM_H,
         yb(x0 + POST_W) - yt - BEAM_H, slope, DARK)
    # ---- ПОЛОТНО
    lx0 = x0 + POST_W + LEAF_OVER
    lx1 = x1 - POST_W - LEAF_OVER
    yl0 = yt + BEAM_H + PANEL_TOP         # верх полотна у lx0
    pl_h = yb(lx0) - yl0 - SILL_H + 1.0
    if not opened:
        n = 4                              # вертикальные доски
        for i in range(n):
            a = lx0 + (lx1 - lx0) * i / n
            b = lx0 + (lx1 - lx0) * (i + 1) / n
            base = WOOD_M if i % 2 == 0 else WOOD_L
            para(d, a, b, yl0 + slope * (a - lx0), pl_h, slope, base)
            if i > 0:
                vline(d, a, yl0 + slope * (a - lx0) + 2,
                      yl0 + slope * (a - lx0) + pl_h - 2, WOOD_D, 0.6)
        # обвязка полотна (верх/низ)
        for off in (0.8, pl_h - 3.6):
            para(d, lx0, lx1, yl0 + off, 2.6, slope, WOOD_XD)
        # железные полосы с золотыми заклёпками
        for off in (7.5, pl_h - 12.0):
            para(d, lx0, lx1, yl0 + off, 3.0, slope, IRON_D)
            para(d, lx0, lx1, yl0 + off, 1.2, slope, IRON)
            k = 0.16
            while k < 0.95:
                xa = lx0 + (lx1 - lx0) * k
                circle(d, xa, yl0 + slope * (xa - lx0) + off + 1.6, 0.7, GOLD)
                k += 0.24
        # ручка у «дальнего» края (справа для ns, слева для ew)
        hx = lx1 - 1.7 if slope > 0 else lx0 + 1.7
        hy = yl0 + slope * (hx - lx0) + pl_h * 0.55
        circle(d, hx, hy, 1.5, IRON)
        circle(d, hx, hy, 0.8, IRON_D)
        if locked:
            # скважина + золотой засов
            circle(d, hx, hy + 3.6, 1.3, GOLD)
            circle(d, hx, hy + 3.6, 0.55, DARK)
            para(d, lx0 + 0.8, lx1 - 0.8, yl0 + pl_h * 0.30, 1.7, slope, GOLD)
            para(d, lx0 + 0.8, lx1 - 3.2, yl0 + pl_h * 0.30 + 1.7, 1.0,
                 slope, lerp(GOLD, (255, 228, 140), 0.5))
    else:
        # ОТКРЫТАЯ: тёмный проём, пол комнаты внизу, створка у петли
        para(d, lx0, lx1, yl0, yb(lx0) - yl0 - SILL_H + 1.0, slope, DARK)
        para(d, lx0 + 0.6, lx1 - 0.6, yb(lx0) - 4.2, 2.4, slope, FLOOR_IN)
        lw = 2.8
        lx = lx0 if slope > 0 else lx1 - lw
        leaf_h = yb(lx) - yl0 - SILL_H + 1.0
        para(d, lx, lx + lw, yl0, leaf_h, slope, WOOD_M)
        vline(d, lx + lw * 0.5, yl0 + 2, yl0 + leaf_h - 3, WOOD_D, 0.5)
        circle(d, lx + lw * 0.5, yl0 + leaf_h * 0.55, 0.9, IRON)
    # ---- ПОРОГ (каменный, во всю ширину контента)
    para(d, x0, x1, yb(x0) - SILL_H, SILL_H, slope, STONE_D)
    hline(d, yb(x0) - SILL_H + 0.3, x0, x1, slope, STONE_L, 0.7)

    img = img.resize((W_CANVAS, H_CANVAS), Image.LANCZOS)
    img = dark_outline(img)
    img.save(path)
    print("door ->", path, img.size)


if __name__ == "__main__":
    for orient, slope in (("ns", 0.5), ("ew", -0.5)):
        for state in ("closed", "locked", "open"):
            draw_door(f"{A}/door_{orient}_{state}.png", slope,
                      locked=(state == "locked"), opened=(state == "open"))
    print("done")
