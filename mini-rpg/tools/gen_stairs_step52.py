#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ШАГ 52 — качественные изометрические лестницы (вверх и вниз).

Лестница ВВЕРХ (stairs_up_iso.png): цельная изо-лестница, поднимающаяся
вдоль сетевой оси (0,-1) — на экране вправо-вверх, наклон рёбер 2:1
(26.57°) как у фасадов стен. Каждая ступень — ромб-плита с ПОДСТУПЕНЬКОМ
(фасад Y+) и боковым профилем (фасад X+); верхняя площадка с холодным
свечением. Прежний спрайт был «стопкой плавающих плит» с подъёмом строго
вверх по экрану — против изооси.

Лестница ВНИЗ (stairs_down_iso.png): колодец-провал точно по ромбу клетки:
рваная каменная кромка (кративая overhang 1 тексель), внутри — тёмный
шахтный градиент, намёк на спускающиеся ступени (полоски-плиты в северной
половине, каждая дальше — темнее) и фиолетовое свечение бездны внизу.
Базовая темнота — тайл «дыры» в атласе полов (TILE_HOLE), спрайт ложится
ПОВЕРХ него (z по y-sort).

Холсты 2x: мир = холст * 0.5. Запуск: python3 gen_stairs_step52.py
"""
from PIL import Image, ImageDraw, ImageFilter

A = "/home/z/my-project/work/rar42/assets/sprites/props"

STONE_L = (172, 176, 184)
STONE_M = (126, 130, 138)
STONE_D = (88, 92, 100)
STONE_XD = (56, 58, 66)
GLOW = (128, 160, 255)
GLOW_WARM = (255, 196, 120)


def lerp(c1, c2, t):
    return tuple(int(round(a + (b - a) * t)) for a, b in zip(c1, c2))


def diamond(d, cx, cy, hw, hh, fill, outline=None, ow=1):
    pts = [(cx, cy - hh), (cx + hw, cy), (cx, cy + hh), (cx - hw, cy)]
    if fill is not None:
        d.polygon(pts, fill=fill)
    if outline is not None:
        d.line(pts + [pts[0]], fill=outline, width=ow)
    return pts


# ================================================================ ВВЕРХ
def draw_stairs_up(path):
    """Цельная лестница вверх: 4 ступени + площадка, подъём по оси (0,-1)
    (экранно вправо-вверх). Базовая ступень центром в (76, 86) холста
    152x116; шаг ступени (+14, -7-8): полшага по оси + подъём 8 текселей."""
    W, H = 152, 116
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))

    # мягкая тень под лестницей (отдельным слоем, блюр)
    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([44, 82, 112, 100], fill=(0, 0, 0, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(4))

    # свечение над площадкой (за лестницей)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([112, 2, 152, 34], fill=(115, 155, 255, 95))
    glow = glow.filter(ImageFilter.GaussianBlur(5))

    img = Image.alpha_composite(glow, img)
    img = Image.alpha_composite(shadow, img)
    d = ImageDraw.Draw(img)

    hw, hh = 14.0, 7.0        # полудиагонали ступени (тексели)
    rise = 8                  # подступенок (высота ступени, тексели)
    adv_x, adv_y = 14, -7     # полшага по оси (0,-1): экранно (+14,-8)~(+14,-7)
    bx, by = 76, 86           # центр базовой ступени
    n = 4                     # ступеней; площадка — уровень n

    # рисуем СВЕРХУ ВНИЗ (дальние ступени первыми — ближние их перекрывают)
    for i in range(n, -1, -1):
        cx = bx + adv_x * i
        cy = by + (adv_y - rise) * i
        is_plat = i == n
        phw, phh = (hw + 4, hh + 2) if is_plat else (hw, hh)
        # --- боковой профиль (фасад X+): от S-вершины к E-вершине вниз
        sx, sy = cx, cy + phh
        ex, ey = cx + phw, cy
        d.polygon([(sx, sy), (ex, ey), (ex, ey + rise),
                   (sx, sy + rise)],
                  fill=lerp(STONE_XD, STONE_D, 0.25 + 0.12 * i))
        # --- подступенок (фасад Y+): от W-вершины к S-вершине вниз
        wx, wy = cx - phw, cy
        front = lerp(STONE_D, STONE_M, 0.18 + 0.14 * i)
        if i <= 1:
            front = lerp(front, GLOW_WARM, 0.16)   # тёплый свет факелов внизу
        d.polygon([(wx, wy), (sx, sy), (sx, sy + rise), (wx, wy + rise)],
                  fill=front)
        d.line([(sx, sy + rise - 1), (wx, wy + rise - 1)],
               fill=STONE_XD, width=1)
        # --- ступень-ромб (верхняя грань)
        if is_plat:
            top = lerp(STONE_L, GLOW, 0.38)
        else:
            top = lerp(STONE_M, STONE_L, 0.2 + 0.16 * i)
        diamond(d, cx, cy, phw, phh, top, STONE_XD, 1)
        # светлая северная кромка ступени
        d.line([(cx - phw, cy), (cx, cy - phh)], fill=STONE_L, width=1)
        d.line([(cx, cy - phh), (cx + phw, cy)],
               fill=lerp(STONE_L, (255, 255, 255), 0.25), width=1)

    # площадка: внутренний «проём света» (вход на поверхность)
    pcx = bx + adv_x * n
    pcy = by + (adv_y - rise) * n
    diamond(d, pcx, pcy, hw - 1, hh - 1,
            lerp(GLOW, (70, 105, 200), 0.55))
    diamond(d, pcx, pcy, hw - 6, hh - 4, (18, 30, 66))
    d.ellipse([pcx - 4, pcy - 3, pcx + 4, pcy + 3], fill=(190, 214, 255, 200))

    img.save(path)
    print("stairs_up ->", path, img.size)


# ================================================================ ВНИЗ
def draw_stairs_down(path):
    """Колодец вниз: кромка-камни по ромбу клетки (центр (28,22), полуоси
    (17, 8.5)), шахтный градиент, ступени-намёк в северной половине,
    фиолетовое свечение бездны у южной кромки."""
    W, H = 56, 44
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx, cy, hw, hh = 28.0, 22.0, 17.0, 8.5

    # ---- шахта: радиальный тёмный градиент внутри ромба
    for yy in range(int(cy - hh), int(cy + hh) + 1):
        for xx in range(int(cx - hw), int(cx + hw) + 1):
            dx = abs(xx - cx) / hw
            dy = abs(yy - cy) / hh
            dd = dx + dy
            if dd > 1.0:
                continue
            edge = max(0.0, dd - 0.72) / 0.28          # тьма до самой кромки
            depth = 1.0 - dd                            # 1 центр
            base = lerp((5, 4, 9), (22, 20, 32), edge)
            south = 1.0 if yy > cy else 0.0
            violet = (34, 20, 66)
            col = lerp(base, violet, 0.55 * south * depth)
            img.putpixel((xx, yy), tuple(col) + (255,))

    # ---- намёк на ступени: плиты-полоски в северной половине шахты
    # (верхние ступени спуска видны у северной кромки, глубже — темнота)
    for sy, sw_, col in [(13.0, 11.0, (62, 58, 80)),
                         (16.5, 8.5, (46, 42, 62)),
                         (19.5, 6.0, (33, 30, 46))]:
        diamond(d, cx, sy, sw_, sw_ / 4.0, col,
                lerp(col, (0, 0, 0), 0.55), 1)
        # светлая северная кромка плиты
        d.line([(cx - sw_, sy), (cx, sy - sw_ / 4.0)],
               fill=lerp(col, (255, 255, 255), 0.3), width=1)

    # ---- свечение бездны (фиолет, у дна)
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    gd.ellipse([cx - 12, cy - 1, cx + 12, cy + 12], fill=(124, 70, 220, 175))
    glow = glow.filter(ImageFilter.GaussianBlur(3))
    img = Image.alpha_composite(glow, img)
    d = ImageDraw.Draw(img)

    # ---- каменная кромка: 4 грани ромба, аккуратные камни по 2 текселя
    import random
    rnd = random.Random(52252)
    edges = [
        ((cx - hw, cy), (cx, cy - hh)),   # NW
        ((cx, cy - hh), (cx + hw, cy)),   # NE
        ((cx + hw, cy), (cx, cy + hh)),   # SE
        ((cx, cy + hh), (cx - hw, cy)),   # SW
    ]
    for (ax, ay), (bx2, by2) in edges:
        nx = (bx2 - ax)
        ny = (by2 - ay)
        seg = max(4, int(round(max(abs(nx), abs(ny)) / 2.0)))
        lit = ay < cy - 1 or (ax < cx and ay <= cy)  # N/W — светлее
        for s in range(seg):
            t0 = s / seg
            t1 = (s + 1) / seg
            if rnd.random() < 0.12:
                continue                      # редкая выемка — скол
            x0 = ax + (bx2 - ax) * t0
            y0 = ay + (by2 - ay) * t0
            x1 = ax + (bx2 - ax) * t1
            y1 = ay + (by2 - ay) * t1
            # нормаль грани (внутрь ромба)
            nxn, nyn = ny, -nx
            ln = max(0.01, (nxn * nxn + nyn * nyn) ** 0.5)
            nxn /= ln
            nyn /= ln
            if (cx - (x0 + x1) / 2) * nxn + (cy - (y0 + y1) / 2) * nyn < 0:
                nxn, nyn = -nxn, -nyn
            depth = 1.6 + rnd.random() * 0.9   # толщина камня (внутрь)
            col = lerp(STONE_M, STONE_D, 0.25) if lit else lerp(STONE_D,
                STONE_XD, 0.35)
            col = lerp(col, STONE_XD, rnd.random() * 0.3)
            d.polygon([(x0, y0), (x1, y1),
                       (x1 - nxn * depth, y1 - nyn * depth),
                       (x0 - nxn * depth, y0 - nyn * depth)], fill=col)
            # светлый верх камня на северных гранях
            if lit:
                d.line([(x0, y0), (x1, y1)],
                       fill=lerp(col, (210, 214, 230), 0.16), width=1)
            else:
                # южные камни отбрасывают тёмную губу наружу (тень рта)
                d.line([(x0, y0), (x1, y1)],
                       fill=lerp(col, (0, 0, 0), 0.5), width=1)

    img.save(path)
    print("stairs_down ->", path, img.size)


draw_stairs_up(A + "/stairs_up_iso.png")
draw_stairs_down(A + "/stairs_down_iso.png")
print("done")
