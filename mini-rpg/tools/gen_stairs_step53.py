#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ШАГ 53 (v2) — ПЕРЕРИСОВКА лестниц «вверх» и «вниз», высокое качество.

Приёмы:
  * супер-сэмплинг SS=3 (LANCZOS-даунсемпл -> АА-края);
  * процедурный камень: fbm-шум + кладка + трещины + AO;
  * ключевой свет с СЗ экрана; тёмный контур силуэта (читаемость на полу);
  * колодец: ТЁМНАЯ шахта (стены-намёк) + СВЕТЛЫЕ ступени в глубине
    (контраст — колодец читается сразу), яркая кромка из отдельных камней,
    фиолетовое свечение бездны;
  * лестница вверх: 5 ступеней + площадка с ярким холодным проёмом,
    порог-плита у основания (не «парит»), бордюры, контактная тень.

Координаты — в текселях итогового холста; хелперы умножают на SS сами.
Запуск: python3 tools/gen_stairs_step53.py
"""
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

A = "/home/z/my-project/work/rar42/assets/sprites/props"
SS = 3.0

STONE_L = (168, 172, 182)
STONE_M = (124, 128, 138)
STONE_D = (84, 87, 97)
STONE_XD = (54, 56, 66)
WARM = (190, 170, 142)      # приглушённое тёплое свечение факелов
COOL = (150, 178, 235)
VIOLET = (124, 70, 220)


def lerp(c1, c2, t):
    return tuple(int(round(a + (b - a) * t)) for a, b in zip(c1, c2))


def mul(c, k):
    return tuple(min(255, max(0, int(round(v * k)))) for v in c)


# ------------------------------------------------------- хелперы рисования
def sc(pts):
    return [(x * SS, y * SS) for x, y in pts]


def poly(d, pts, fill, outline=None, ow=1.0):
    p = sc(pts)
    if fill is not None:
        d.polygon(p, fill=fill)
    if outline is not None:
        d.line(p + [p[0]], fill=outline, width=max(1, int(ow * SS)))


def line(d, p0, p1, fill, width=1.0):
    d.line([(p0[0] * SS, p0[1] * SS), (p1[0] * SS, p1[1] * SS)],
           fill=fill, width=max(1, int(width * SS)))


def ellipse(d, box, fill=None, outline=None, width=1.0):
    b = [v * SS for v in box]
    d.ellipse(b, fill=fill, outline=outline,
              width=max(1, int(width * SS)))


def blur(img, r):
    return img.filter(ImageFilter.GaussianBlur(r * SS))


def v(x, y):
    return (float(x), float(y))


def hang(edge, z):
    p0, p1 = edge
    return [v(*p0), v(*p1), v(p1[0], p1[1] + z), v(p0[0], p0[1] + z)]


def edge_pts(c, hw, hh, which):
    N, E, S, W = (c[0], c[1] - hh), (c[0] + hw, c[1]), \
        (c[0], c[1] + hh), (c[0] - hw, c[1])
    return {"WN": [W, N], "NE": [N, E], "ES": [E, S], "SW": [S, W]}[which]


def pt_on(edge, t):
    p0, p1 = edge
    return (p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t)


def outward_normal(which):
    return {"WN": (-0.447, -0.894), "NE": (0.894, -0.447),
            "ES": (0.447, 0.894), "SW": (-0.894, 0.447)}[which]


# ---------------------------------------------------------------- fbm-шум
def fbm_field(w, h, seed, cell=9, octaves=3):
    rng = np.random.default_rng(seed)
    acc = np.zeros((h, w), dtype=np.float32)
    amp, total = 1.0, 0.0
    for o in range(octaves):
        cw = max(2, cell // (2 ** o))
        gw, gh = w // cw + 2, h // cw + 2
        grid = rng.random((gh, gw)).astype(np.float32)
        ys = np.linspace(0, gh - 1, h, dtype=np.float32)
        xs = np.linspace(0, gw - 1, w, dtype=np.float32)
        yi = np.clip(np.floor(ys).astype(int), 0, gh - 2)
        xi = np.clip(np.floor(xs).astype(int), 0, gw - 2)
        fy = (ys - yi)[:, None]
        fx = (xs - xi)[None, :]
        layer = (grid[np.ix_(yi, xi)] * (1 - fy) * (1 - fx)
                 + grid[np.ix_(yi, xi + 1)] * (1 - fy) * fx
                 + grid[np.ix_(yi + 1, xi)] * fy * (1 - fx)
                 + grid[np.ix_(yi + 1, xi + 1)] * fy * fx)
        acc += amp * layer
        total += amp
        amp *= 0.55
    return acc / total


def apply_noise(img, field, strength=0.14, tint=None):
    arr = np.asarray(img.convert("RGBA"), dtype=np.float32).copy()
    rgb, a = arr[..., :3], arr[..., 3:]
    f = (1.0 - strength / 2.0 + strength * field)[..., None]
    rgb = rgb * f
    if tint is not None:
        rgb = rgb * (0.9 + 0.2 * tint)
    out = np.concatenate([np.clip(rgb, 0, 255), a], axis=-1)
    return Image.fromarray(out.astype(np.uint8))


def dark_outline(img):
    """Тёмный контур силуэта (читаемость на фоне пола)."""
    arr = np.asarray(img.convert("RGBA")).copy()
    a = arr[..., 3]
    dil = np.asarray(Image.fromarray(a).filter(
        ImageFilter.MaxFilter(int(SS) * 2 + 1)))
    outline = (dil > 60) & (a <= 60)
    if outline.any():
        arr[..., 0][outline] = 10
        arr[..., 1][outline] = 10
        arr[..., 2][outline] = 14
        arr[..., 3][outline] = 150
    return Image.fromarray(arr)


# ================================================================ ВВЕРХ ====
def draw_stairs_up(path):
    W, H = 288, 248
    w, h = int(W * SS), int(H * SS)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    hw, hh = 30.0, 15.0
    rise = 18.0
    adv = (30.0, -15.0)
    n_steps = 5
    x0, y0 = 48.0, 196.0
    rnd = random.Random(53001)

    def step_center(i):
        return (x0 + adv[0] * i, y0 - (rise + 15.0) * i)

    # ------------------------------------------------ порог-плита (основание)
    plate = lerp(STONE_D, STONE_M, 0.35)
    poly(ImageDraw.Draw(img),
         [(x0 - 3, y0 - 16), (x0 + 38, y0 + 5),
          (x0 - 3, y0 + 26), (x0 - 44, y0 + 5)], plate)
    # тень-полоса вдоль нижней кромки порога (заземление)
    pl = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    pld = ImageDraw.Draw(pl, "RGBA")
    poly(pld, [(x0 - 44, y0 + 5), (x0 + 38, y0 + 5),
               (x0 + 38, y0 + 9), (x0 - 44, y0 + 9)], (0, 0, 0, 120))
    img = Image.alpha_composite(blur(pl, 1.2), img)

    # ------------------------------------------------ контактная тень
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh, "RGBA")
    ellipse(sd, [x0 - 46, y0 + 2, x0 + 52, y0 + 32], fill=(0, 0, 0, 130))
    img = Image.alpha_composite(blur(sh, 4.0), img)

    # ------------------------------------------------ свечение за площадкой
    gl = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gl, "RGBA")
    lc = step_center(n_steps)
    ellipse(gd, [lc[0] - 28, lc[1] - 20, lc[0] + 28, lc[1] + 10],
            fill=(150, 185, 255, 80))
    ellipse(gd, [lc[0] - 16, lc[1] - 12, lc[0] + 16, lc[1] + 6],
            fill=(170, 200, 255, 80))
    img = Image.alpha_composite(blur(gl, 5.0), img)
    d = ImageDraw.Draw(img)

    # -------------------------------- ступени СВЕРХУ ВНИЗ (площадка первой)
    for i in range(n_steps, -1, -1):
        c = step_center(i)
        is_land = i == n_steps
        phw, phh = (42.0, 21.0) if is_land else (hw, hh)

        # --- боковой профиль (фасад X+): под ребром ES
        es = edge_pts(c, phw, phh, "ES")
        side_col = mul(STONE_XD, 1.05 + 0.06 * i)
        poly(d, hang(es, rise + 2.0), side_col)
        # фаска-швы на боковом профиле (2 горизонтальных ряда кладки)
        for row in range(2):
            ry = (rise + 2.0) * (row + 1) / 3.0
            line(d, (es[0][0], es[0][1] + ry), (es[1][0], es[1][1] + ry),
                 fill=mul(side_col, 0.62), width=0.8)
        # --- подступенок (фасад Y+): под ребром SW
        sw = edge_pts(c, phw, phh, "SW")
        front = lerp(STONE_D, STONE_M, 0.28 + 0.10 * i)
        if i <= 1:
            front = lerp(front, WARM, 0.12)
        if i >= n_steps - 1:
            front = lerp(front, COOL, 0.20)
        poly(d, hang(sw, rise), front)
        # кладка подступенка: 2 ряда + швы
        for row in range(2):
            ry = rise * (row + 1) / 2.0
            line(d, (sw[0][0], sw[0][1] + ry), (sw[1][0], sw[1][1] + ry),
                 fill=mul(front, 0.62), width=0.9)
        k = 0.16
        while k < 0.9:
            q = pt_on(sw, k)
            line(d, (q[0], q[1] + 2), (q[0], q[1] + rise - 1),
                 fill=mul(front, 0.60), width=0.8)
            k += rnd.uniform(0.22, 0.34)
        # --- проступь (верхняя грань)
        tread = lerp(STONE_M, STONE_L, 0.18 + 0.08 * i)
        tread = lerp(tread, WARM, 0.08 * (1.0 - i / float(n_steps)))
        tread = lerp(tread, COOL, 0.12 * (i / float(n_steps)))
        pts = [(c[0], c[1] - phh), (c[0] + phw, c[1]),
               (c[0], c[1] + phh), (c[0] - phw, c[1])]
        poly(d, pts, tread)
        # шов проступи (две плиты)
        line(d, (c[0] - phw + 2, c[1]), (c[0] + phw - 2, c[1]),
             fill=mul(tread, 0.68), width=0.8)
        # трещины
        if rnd.random() < 0.4 and not is_land:
            q = (c[0] - phw * 0.3, c[1] - phh * 0.2)
            for _ in range(2):
                line(d, q, (q[0] + 5, q[1] + 3),
                     fill=mul(tread, 0.5), width=0.7)
                q = (q[0] + 6, q[1] + 4)
        # --- бордюрные камни вдоль рёбер WN и ES проступи
        curb = lerp(tread, (255, 255, 255), 0.22)
        for which in ("WN", "ES"):
            e = edge_pts(c, phw, phh, which)
            nx, ny = outward_normal(which)
            inn = (-nx, -ny) if which == "WN" else (nx, ny)
            strip = [e[0], e[1],
                     (e[1][0] + inn[0] * 3.2, e[1][1] + inn[1] * 3.2),
                     (e[0][0] + inn[0] * 3.2, e[0][1] + inn[1] * 3.2)]
            poly(d, strip, curb if which == "WN" else mul(curb, 0.86))
            line(d, strip[2], strip[3], fill=mul(tread, 0.55), width=0.8)
            if which == "WN":
                line(d, e[0], e[1],
                     fill=lerp(curb, (255, 255, 255), 0.5), width=1.1)
        # --- AO: тень верхней ступени вдоль ребра NE
        ne = edge_pts(c, phw, phh, "NE")
        ao = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        ad = ImageDraw.Draw(ao, "RGBA")
        nx, ny = outward_normal("NE")
        band = [ne[0], ne[1],
                (ne[1][0] - nx * 4.0, ne[1][1] - ny * 4.0),
                (ne[0][0] - nx * 4.0, ne[0][1] - ny * 4.0)]
        poly(ad, band, (0, 0, 0, 88))
        img = Image.alpha_composite(img, blur(ao, 1.6))
        d = ImageDraw.Draw(img)

    # ------------------------------------------------ площадка: проём света
    lc = step_center(n_steps)
    inner = [(lc[0], lc[1] - 12), (lc[0] + 24, lc[1]),
             (lc[0], lc[1] + 12), (lc[0] - 24, lc[1])]
    poly(d, inner, lerp(COOL, (255, 255, 255), 0.6))
    deeper = [(lc[0], lc[1] - 7), (lc[0] + 14, lc[1]),
              (lc[0], lc[1] + 7), (lc[0] - 14, lc[1])]
    poly(d, deeper, (238, 248, 255))
    # яркая кромка проёма
    line(d, inner[0], inner[1], fill=(255, 255, 255), width=1.2)
    line(d, inner[3], inner[0], fill=(255, 255, 255), width=1.2)
    op = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    od = ImageDraw.Draw(op, "RGBA")
    ellipse(od, [lc[0] - 24, lc[1] - 18, lc[0] + 24, lc[1] + 18],
            fill=(200, 228, 255, 110))
    ellipse(od, [lc[0] - 14, lc[1] - 10, lc[0] + 14, lc[1] + 10],
            fill=(215, 238, 255, 120))
    img = Image.alpha_composite(img, blur(op, 2.5))
    d = ImageDraw.Draw(img)

    # ------------------------------------------------ световой луч на ступени
    beam = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(beam, "RGBA")
    b0 = step_center(n_steps)
    b1 = step_center(1)
    beam_poly = [(b0[0] - 20, b0[1] - 6), (b0[0] + 26, b0[1] + 8),
                 (b1[0] + 30, b1[1] + 26), (b1[0] - 22, b1[1] - 4)]
    poly(bd, beam_poly, (215, 232, 255, 36))
    img = Image.alpha_composite(img, blur(beam, 3.0))

    # ------------------------------------------------ шум камня
    field = fbm_field(w, h, seed=53119, cell=13, octaves=3)
    ys = np.linspace(0.0, 1.0, h, dtype=np.float32)[:, None]
    tint = np.zeros((h, w, 3), dtype=np.float32)
    tint[..., 0] = ys * 0.6
    tint[..., 2] = (1.0 - ys) * 0.5
    img = apply_noise(img, field, 0.13, tint)
    img = img.resize((W, H), Image.LANCZOS)
    img = dark_outline(img)
    img.save(path)
    print("stairs_up ->", path, img.size)


# ================================================================ ВНИЗ ====
def draw_stairs_down(path):
    W, H = 168, 136
    w, h = int(W * SS), int(H * SS)
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    cx, cy, hw, hh = 84.0, 68.0, 52.0, 26.0
    z_wall = 40.0               # глубина шахты (дно ВИДИМО в устье)
    rnd = random.Random(53002)

    D = {q: edge_pts((cx, cy), hw, hh, q) for q in ("WN", "NE", "ES", "SW")}

    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).polygon(sc([(cx, cy - hh), (cx + hw, cy),
                                     (cx, cy + hh), (cx - hw, cy)]), fill=255)

    interior = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ind = ImageDraw.Draw(interior)

    # --- дно шахты (тёмный фиолетовый провал) — на ВИДИМОЙ глубине:
    # D_40 ∩ D0 = нижняя часть устья, у южного угла
    fz = cy + z_wall
    ind.polygon(sc([(cx, fz - hh), (cx + hw, fz), (cx, fz + hh),
                   (cx - hw, fz)]), fill=(10, 7, 18))
    # --- внутренние стены: тёмная шахта с ВИДИМОЙ кладкой (швы темнее)
    for which, lit in (("WN", True), ("NE", False)):
        e = D[which]
        base = (38, 40, 50) if lit else (28, 30, 39)
        poly(ind, hang(e, z_wall), base)
        for row in range(4):
            ry = z_wall * (row + 1) / 4.0
            line(ind, (e[0][0], e[0][1] + ry), (e[1][0], e[1][1] + ry),
                 fill=mul(base, 0.6), width=0.8)
        t = 0.15
        while t < 0.92:
            q = pt_on(e, t)
            line(ind, (q[0], q[1] + 2), (q[0], q[1] + z_wall - 1),
                 fill=mul(base, 0.55), width=0.7)
            t += rnd.uniform(0.2, 0.32)
        line(ind, e[0], e[1],
             fill=lerp(base, (130, 134, 146), 0.4), width=1.0)

    # --- градиент глубины на стенах: чем ниже — тем чернее
    dep = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dep, "RGBA")
    for gs in range(6):
        g0 = z_wall * gs / 6.0
        g1 = z_wall * (gs + 1) / 6.0
        alpha = int(12 + 24 * gs)
        for which in ("WN", "NE"):
            e = D[which]
            band = [(e[0][0], e[0][1] + g0), (e[1][0], e[1][1] + g0),
                    (e[1][0], e[1][1] + g1), (e[0][0], e[0][1] + g1)]
            poly(dd, band, (0, 0, 0, alpha))
    interior = Image.alpha_composite(interior, dep)
    ind = ImageDraw.Draw(interior)

    # --- СТУПЕНИ МАРША: цепочка «проступь + подступенок», идёт ВДОЛЬ
    # нижней грани устья — от восточного угла к южному, где свечение
    # бездны. Экранные центры подобраны ВНУТРИ ромба (маска не режет
    # проступи). Порядок: ГЛУБОКАЯ первой — верхняя перекрывает нижнюю.
    # Яркость каскадом: марш тонет во тьме и выходит на свечение.
    n_steps_pit = 5
    s_hw, s_hh = 12.0, 6.0
    for i in range(n_steps_pit - 1, -1, -1):
        sx, sy = 116.0 - 8.0 * i, 62.0 + 6.0 * i
        bright = [1.0, 0.85, 0.7, 0.55, 0.42][i]
        tread = mul(lerp(STONE_M, STONE_L, 0.72), bright)
        if i == 0:
            tread = lerp(tread, WARM, 0.08)    # тёплый отсвет факелов
        pts = [(sx, sy - s_hh), (sx + s_hw, sy),
               (sx, sy + s_hh), (sx - s_hw, sy)]
        # подступенок: свисает с нижне-левого ребра проступи
        sw_e = [pts[3], pts[2]]
        poly(ind, hang(sw_e, 6.5), mul(tread, 0.42))
        poly(ind, pts, tread)
        # верхняя светлая кромка каждой проступи — «шаг света»
        line(ind, pts[3], pts[0],
             fill=lerp(tread, (255, 255, 255), 0.45), width=1.1)
        line(ind, pts[0], pts[1],
             fill=lerp(tread, (255, 255, 255), 0.24), width=0.9)

    # --- фиолетовое свечение бездны у дна (ВНУТРИ видимой зоны устья)
    glow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow, "RGBA")
    ellipse(gd, [cx - 18, cy + 12, cx + 18, cy + 26],
            fill=(VIOLET[0], VIOLET[1], VIOLET[2], 175))
    ellipse(gd, [cx - 9, cy + 15, cx + 9, cy + 24],
            fill=(210, 158, 255, 185))
    # пылинки-светлячки над бездной
    for _ in range(5):
        mx = cx + rnd.uniform(-14, 14)
        my = cy + rnd.uniform(-2, 16)
        ellipse(gd, [mx - 1, my - 1, mx + 1, my + 1],
               fill=(215, 175, 255, 170))
    interior = Image.alpha_composite(interior, blur(glow, 2.6))

    # --- вырезаем интерьер по устью (маска ромба)
    interior.putalpha(Image.composite(interior.split()[3],
                                      Image.new("L", (w, h), 0), mask))
    # --- вогнутость: внутренняя тень вдоль нижних кромок устья
    vin = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    vd = ImageDraw.Draw(vin, "RGBA")
    for which in ("ES", "SW"):
        e = D[which]
        nx, ny = outward_normal(which)
        band = [e[0], e[1],
                (e[1][0] + nx * 7.0, e[1][1] + ny * 7.0),
                (e[0][0] + nx * 7.0, e[0][1] + ny * 7.0)]
        poly(vd, band, (0, 0, 0, 120))
    vin = blur(vin, 2.2)
    interior = Image.alpha_composite(interior, vin)
    interior.putalpha(Image.composite(interior.split()[3],
                                      Image.new("L", (w, h), 0), mask))
    img = Image.alpha_composite(img, interior)

    # ------------------------------------------------ кромка: камни по рёбрам
    rim_layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rim_layer)
    for which in ("WN", "NE", "ES", "SW"):
        e = D[which]
        nx, ny = outward_normal(which)
        lit = which in ("WN", "NE")
        t = 0.0
        while t < 0.98:
            t1 = min(0.99, t + rnd.uniform(0.18, 0.30))
            if rnd.random() < 0.08:
                t = t1
                continue
            out_d = rnd.uniform(3.0, 5.5)
            inn_d = rnd.uniform(2.0, 3.2)
            p0 = pt_on(e, t)
            p1 = pt_on(e, t1)
            a = (p0[0] - nx * out_d, p0[1] - ny * out_d)
            b = (p1[0] - nx * out_d, p1[1] - ny * out_d)
            c2 = (p1[0] + nx * inn_d, p1[1] + ny * inn_d)
            c3 = (p0[0] + nx * inn_d, p0[1] + ny * inn_d)
            stone = lerp(STONE_M, STONE_L, 0.52 if lit else 0.2)
            stone = lerp(stone, STONE_D, rnd.uniform(0.0, 0.22))
            poly(rd, [a, b, c2, c3], stone)
            lip = [(p1[0] + nx * inn_d, p1[1] + ny * inn_d),
                   (p0[0] + nx * inn_d, p0[1] + ny * inn_d),
                   (p0[0] + nx * inn_d, p0[1] + ny * inn_d + 3.6),
                   (p1[0] + nx * inn_d, p1[1] + ny * inn_d + 3.6)]
            poly(rd, lip, mul(stone, 0.34))
            if lit:
                line(rd, a, b, fill=lerp(stone, (240, 242, 250), 0.50),
                     width=1.2)
            else:
                line(rd, c3, c2, fill=mul(stone, 0.45), width=0.8)
            t = t1
    img = Image.alpha_composite(img, rim_layer)

    # ------------------------------------------------ AO-тень вокруг устья
    ao = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ad = ImageDraw.Draw(ao, "RGBA")
    ellipse(ad, [cx - hw - 8, cy - hh - 6, cx + hw + 8, cy + hh + 7],
            outline=(0, 0, 0, 80), width=3.0)
    img = Image.alpha_composite(img, blur(ao, 3.0))

    # ------------------------------------------------ шум камня
    field = fbm_field(w, h, seed=53241, cell=11, octaves=3)
    img = apply_noise(img, field, 0.15)
    img = img.resize((W, H), Image.LANCZOS)
    img = dark_outline(img)
    img.save(path)
    print("stairs_down ->", path, img.size)


draw_stairs_up(A + "/stairs_up_iso.png")
draw_stairs_down(A + "/stairs_down_iso.png")
print("done")
