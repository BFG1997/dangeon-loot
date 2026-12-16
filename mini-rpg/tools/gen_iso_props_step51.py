#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ШАГ 51 — изометрические спрайты дверей и лестницы «вверх» (v2).

РАБОТА НАД ОШИБКАМИ: двери/лестницы были 3D-моделями PropDoll (диорама,
наклон 45°) — проекция НЕ совпадает с изометрией стен данжа (2:1,
26.57°): дверь «смотрела на игрока», «не перпендикулярна стенам».
Шаг 51 — атласная изометрия (как стены/полы): спрайт нарисован в
строгой изо-геометрии, рёбра наклонены slope = ±0.5, боковые рёбра
вертикальны — дверь лежит В ПЛОСКОСТИ фасада стены.

Геометрия фасадов клетки (мир): ромб 16x8; фасад Y+ (к соседу y+1,
экранно влево-вниз) — рёбра slope +0.5; фасад X+ (к соседу x+1,
экранно вправо-вниз) — рёбра slope -0.5.
  дверь с проходом по Y (стена вдоль X) видна на фасаде Y+  -> door_ns;
  дверь с проходом по X (стена вдоль Y) видна на фасаде X+  -> door_ew.

Текстуры (2x-плотность): door_*_[closed|locked|open].png — холст 48x72
(мир 24x36); stairs_up_iso.png — изо-плиты-ступени, холст 56x96.
"""
from PIL import Image, ImageDraw, ImageFilter

A = "assets/sprites/props"

STONE_L = (172, 176, 184)
STONE_M = (126, 130, 138)
STONE_D = (88, 92, 100)
WOOD_L = (184, 132, 78)
WOOD_M = (148, 99, 54)
WOOD_D = (102, 64, 34)
IRON = (158, 156, 148)
GOLD = (238, 196, 96)
DARK = (24, 22, 30)
GLOW = (128, 160, 255)


def lerp(c1, c2, t):
    return tuple(int(round(a + (b - a) * t)) for a, b in zip(c1, c2))


def para(d, x0, x1, ytop, h, slope, fill):
    """Параллелограмм «в плоскости фасада»: боковые рёбра ВЕРТИКАЛЬНЫ
    (длиной h), верхнее/нижнее рёбра наклонены slope (dy/dx)."""
    d.polygon([(x0, ytop), (x1, ytop + slope * (x1 - x0)),
               (x1, ytop + slope * (x1 - x0) + h), (x0, ytop + h)],
              fill=fill)
    return [(x0, ytop), (x1, ytop + slope * (x1 - x0)),
            (x1, ytop + slope * (x1 - x0) + h), (x0, ytop + h)]


def draw_door(path, slope, locked, opened):
    W, Hc = 48, 72                     # холст 2x -> мир 24x36
    img = Image.new("RGBA", (W, Hc), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # ---- дверь в мировых: полотно 12 шириной (по экрану), высота 26;
    # порог на 2 выше низа фасада, верх на 28 (из 32)
    dw = 24                             # ширина полотна в px холста (12 мира)
    dh = 52                             # высота полотна (26 мира)
    x_c = W / 2.0
    y_bot = Hc - 5                      # низ полотна (порог фасада)
    y_top = y_bot - dh                  # верх полотна
    # ---- РАМА: перекладина + столбы. Перекладина чуть шире полотна.
    fw = 4                              # толщина рамы (px 2x)
    # перекладина: прижата к верху полотна, опирается на столбы
    para(d, x_c - dw / 2 - fw, x_c + dw / 2 + fw,
         y_top - 4, 5, slope, STONE_M)
    # светлая верхняя кромка перекладины (свет сверху)
    para(d, x_c - dw / 2 - fw, x_c + dw / 2 + fw,
         y_top - 4, 2, slope, STONE_L)
    # столбы: параллелограммы по бокам полотна (боковые рёбра вертикальны)
    for side in (-1, 1):
        xb = x_c + side * (dw / 2)      # внешний край столба
        para(d, xb - fw / 2 * (1 if side < 0 else -1) * 0 + xb * 0,
             0, 0, 0, 0, 0, None) if False else None
    # проще: столб как параллелограмм шириной fw вдоль полотна
    for side in (-1, 1):
        xin = x_c + side * (dw / 2)     # внутренний край (к полотну)
        xout = xin + side * fw          # внешний край
        yin_t = y_top + slope * (xin - x_c)
        yout_t = y_top + slope * (xout - x_c)
        # столб: от полотна наружу, верх/низ по slope фасада
        d.polygon([(xin, yin_t), (xout, yout_t),
                   (xout, yout_t + dh + 4), (xin, yin_t + dh + 4)],
                  fill=STONE_M if side < 0 else STONE_D)
        # светлая вертикальная грань у проёма
        d.line([(xin, yin_t + 2), (xin, yin_t + dh + 3)],
               fill=STONE_L, width=1)
    # ---- проём за полотном (тёмный)
    d.polygon([(x_c - dw / 2, y_top + slope * (-dw / 2)),
               (x_c + dw / 2, y_top + slope * (dw / 2)),
               (x_c + dw / 2, y_top + slope * (dw / 2) + dh + 4),
               (x_c - dw / 2, y_top + slope * (-dw / 2) + dh + 4)],
              fill=DARK)
    # ---- тёмный порожек (низ проёма, на 3 ниже полотна)
    para(d, x_c - dw / 2 - fw, x_c + dw / 2 + fw,
         y_bot - 2, 4, slope, STONE_D)
    # ---- полотно (внутри рамы)
    xin_l = x_c - dw / 2 + fw * 0.6
    xin_r = x_c + dw / 2 - fw * 0.6
    if not opened:
        # вертикальные доски (верх/низ подрезаны по slope)
        ytl = y_top + slope * (xin_l - x_c) + 3
        ytr = y_top + slope * (xin_r - x_c) + 3
        pl_h = dh - 4
        n_pl = 4
        for i in range(n_pl):
            t0 = i / n_pl
            t1 = (i + 1) / n_pl
            xa = xin_l + (xin_r - xin_l) * t0
            xb = xin_l + (xin_r - xin_l) * t1
            ya = ytl + (ytr - ytl) * t0
            yb = ytl + (ytr - ytl) * t1
            base = WOOD_M if i % 2 == 0 else WOOD_L
            d.polygon([(xa, ya), (xb, yb), (xb, yb + pl_h), (xa, ya + pl_h)],
                      fill=base)
            if i > 0:
                d.line([(xa, ya + 1), (xa, ya + pl_h - 1)], fill=WOOD_D, width=1)
        # верхняя/нижняя планки-брусья (наклон по slope)
        for band_off in (5, pl_h - 12):
            d.polygon([(xin_l, ytl + band_off),
                       (xin_r, ytr + band_off),
                       (xin_r, ytr + band_off + 6),
                       (xin_l, ytl + band_off + 6)], fill=WOOD_D)
            d.polygon([(xin_l, ytl + band_off),
                       (xin_r, ytr + band_off),
                       (xin_r, ytr + band_off + 2),
                       (xin_l, ytl + band_off + 2)],
                      fill=lerp(WOOD_D, WOOD_L, 0.45))
        # ручка у «дальнего» края (справа для NS, слева для EW)
        side_h = 1 if slope > 0 else -1
        hx = x_c + side_h * (dw / 2 - 9)
        hy = y_top + slope * (hx - x_c) + dh * 0.62
        d.ellipse([hx - 2, hy - 4, hx + 2, hy + 4], fill=IRON)
        if locked:
            # скважина под ручкой + засов
            d.ellipse([hx - 1, hy + 5, hx + 1, hy + 9], fill=GOLD)
            ya = ytl + 12
            yb = ytr + 12 - 6
            d.polygon([(xin_l + 2, ya), (xin_r - 4, yb),
                       (xin_r - 4, yb + 4), (xin_l + 2, ya + 4)], fill=GOLD)
            d.line([(xin_l + 3, ya + 2), (xin_r - 5, yb + 2)],
                   fill=(255, 228, 140), width=1)
    else:
        # ОТКРЫТАЯ: тёмный проём + створка, распахнутая вглубь (у косяка,
        # «повернута к нам ребром» — узкая вертикальная полоса)
        d.polygon([(xin_l, ytl := y_top + slope * (xin_l - x_c) + 3),
                   (xin_r, ytr := y_top + slope * (xin_r - x_c) + 3),
                   (xin_r, ytr + dh - 4), (xin_l, ytl + dh - 4)], fill=DARK)
        # полза дверью чуть виден (полоска светлее внизу проёма)
        d.polygon([(xin_l + 2, ytl + dh - 9), (xin_r - 2, ytr + dh - 9),
                   (xin_r - 2, ytr + dh - 4), (xin_l + 2, ytl + dh - 4)],
                  fill=(52, 46, 58))
        leaf_w = 8
        lx = xin_l + 1
        d.polygon([(lx, ytl + 2), (lx + leaf_w, ytl + 2),
                   (lx + leaf_w, ytl + dh - 7), (lx, ytl + dh - 7)],
                  fill=WOOD_M)
        for i in range(3):
            d.line([(lx + 2 + i * 2.6, ytl + 4),
                    (lx + 2 + i * 2.6, ytl + dh - 9)], fill=WOOD_D, width=1)
        d.ellipse([lx + leaf_w - 2, ytl + dh * 0.55,
                   lx + leaf_w, ytl + dh * 0.55 + 4], fill=IRON)
    img.save(path)
    print("door ->", path, img.size)


for orient, slope in (("ns", 0.5), ("ew", -0.5)):
    for state in ("closed", "locked", "open"):
        draw_door(f"{A}/door_{orient}_{state}.png", slope,
                  locked=(state == "locked"), opened=(state == "open"))


# ------------------------------------------------------- лестница ВВЕРХ

def draw_stairs_up(path):
    """Изо-лестница вверх: 5 ступеней-плит (ромб-верх 2:1 + фасадик Y+
    slope +0.5), поднимающихся уступами к северу (экранно вверх);
    верхняя площадка со свечением. Холст 2x 56x96 (мир 28x48)."""
    W, Hc = 56, 96
    img = Image.new("RGBA", (W, Hc), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    w = 36.0        # ширина верхней грани нижней ступени
    t = 9           # толщина плиты (фасад ступени)
    rise = 13       # экранный подъём на ступень
    n = 5
    cx = W / 2.0
    cy = Hc - 16    # центр ромба нижней ступени
    for i in range(n):
        wi = w - 2.4 * i
        cyi = cy - rise * i
        hw, hh = wi / 2.0, wi / 4.0
        # фасад ступени (Y+): параллелограмм от W-к-S-вершины вниз на t
        wx, wy = cx - hw, cyi
        sx, sy = cx, cyi + hh
        d.polygon([(wx, wy), (sx, sy), (sx, sy + t), (wx, wy + t)],
                  fill=lerp(STONE_D, STONE_M, 0.6))
        d.line([(wx, wy + t - 1), (sx, sy + t - 1)], fill=STONE_L, width=1)
        # тень под ступенью
        d.polygon([(wx, wy), (sx, sy), (sx, sy + 3), (wx, wy + 3)],
                  fill=(48, 46, 54))
        # ромб-верх (после фасада — грань сверху)
        top = [(cx, cyi - hh), (cx + hw, cyi), (cx, cyi + hh), (cx - hw, cyi)]
        d.polygon(top, fill=lerp(STONE_M, STONE_L, 1.0 - i / (n + 2.0)))
        d.line(top + [top[0]], fill=STONE_D, width=1)
    # верхняя площадка + свечение
    wi = w - 2.4 * n
    cyi = cy - rise * n
    hw, hh = wi / 2.0 + 3, wi / 4.0 + 2
    d.polygon([(cx, cyi - hh), (cx + hw, cyi), (cx, cyi + hh), (cx - hw, cyi)],
              fill=lerp(STONE_L, GLOW, 0.4))
    d.polygon([(cx, cyi - hh + 3), (cx + hw - 5, cyi - 1),
               (cx, cyi + hh - 2), (cx - hw + 5, cyi - 1)],
              fill=(100, 128, 200))
    glow = Image.new("RGBA", (W, Hc), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([cx - 17, cyi - 24, cx + 17, cyi - 6], fill=(115, 155, 255, 80))
    glow = glow.filter(ImageFilter.GaussianBlur(4))
    img = Image.alpha_composite(glow, img)
    img.save(path)
    print("stairs_up ->", path, img.size)


draw_stairs_up(f"{A}/stairs_up_iso.png")
print("done")
