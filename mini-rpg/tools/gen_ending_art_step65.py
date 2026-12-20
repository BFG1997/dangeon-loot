# -*- coding: utf-8 -*-
"""Этап 65: арт экрана концовки — assets/backgrounds/ending_art.png
(480x270, пиксельная стилистика; при логическом 960x540 растягивается
NEAREST x2 без размытия).

Сцена: парящий замок на фоне гигантской луны и звёздной Пустоты —
эпилог «Замок плывёт дальше — теперь уже просто по небу».
Запуск: python3 tools/gen_ending_art_step65.py
"""
import os
import random

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "backgrounds", "ending_art.png")

W, H = 480, 270
rnd = random.Random(6501)

img = Image.new("RGBA", (W, H), (0, 0, 0, 255))
P = img.load()


def px(x, y, c):
    if 0 <= x < W and 0 <= y < H:
        P[x, y] = c


def rect(x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(x, y, c)


def lerp(c0, c1, t):
    return tuple(int(c0[i] + (c1[i] - c0[i]) * t) for i in range(3)) + (255,)


# ---------------------------------------------------------------- небо
TOP = (8, 6, 22)
MID = (26, 18, 48)
HOR = (58, 36, 76)
for y in range(H):
    t = y / (H - 1)
    if t < 0.62:
        c = lerp(TOP, MID, t / 0.62)
    else:
        c = lerp(MID, HOR, (t - 0.62) / 0.38)
    for x in range(W):
        px(x, y, c)

# туманная полоса горизонта
for x in range(W):
    for y in range(176, 200):
        a = 1.0 - abs(y - 188) / 14.0
        if a > 0:
            base = P[x, y][:3]
            px(x, y, lerp(base, (74, 48, 88), a * 0.5))

# ---------------------------------------------------------------- звёзды
for _ in range(150):
    x, y = rnd.randrange(W), rnd.randrange(0, 190)
    b = rnd.choice([90, 110, 140, 170, 200, 225])
    c = (min(255, b), min(255, b + 6), min(255, b + 24), 255)
    px(x, y, c)
    if b > 180 and rnd.random() > 0.5:
        px(x + 1, y, (b // 2, b // 2, b // 2 + 16, 255))
        px(x - 1, y, (b // 2, b // 2, b // 2 + 16, 255))
        px(x, y + 1, (b // 2, b // 2, b // 2 + 16, 255))
        px(x, y - 1, (b // 2, b // 2, b // 2 + 16, 255))
# пара созвездий
for (x, y) in ((60, 40), (78, 58), (100, 50), (124, 70)):
    px(x, y, (235, 240, 255, 255))

# ---------------------------------------------------------------- луна
MCX, MCY, MR = 356, 78, 46
for y in range(MCY - MR - 14, MCY + MR + 14):
    for x in range(MCX - MR - 14, MCX + MR + 14):
        d = ((x - MCX) ** 2 + (y - MCY) ** 2) ** 0.5
        if d < MR:
            px(x, y, (238, 224, 198, 255))
        elif d < MR + 14:
            a = 1.0 - (d - MR) / 14.0
            base = P[x, y][:3]
            px(x, y, lerp(base, (170, 150, 130), a * 0.45))
# кратеры
for (cx, cy, cr) in ((MCX - 14, MCY - 10, 7), (MCX + 12, MCY + 16, 9),
                     (MCX + 4, MCY - 20, 5), (MCX - 22, MCY + 18, 5)):
    for y in range(cy - cr, cy + cr + 1):
        for x in range(cx - cr, cx + cr + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= cr * cr:
                px(x, y, (214, 198, 172, 255))
# терминатор
for y in range(MCY - MR, MCY + MR):
    for x in range(MCX - MR, MCX + MR):
        if (x - MCX) ** 2 + (y - MCY) ** 2 <= MR * MR:
            t = min(1.0, max(0.0, (x - (MCX - 30)) / 60.0))
            base = P[x, y][:3]
            px(x, y, lerp(base, (150, 140, 128), t * 0.35))

# ---------------------------------------------------------------- замок
CX = 150          # центр замка
WALL = (34, 26, 46)
WALL_HI = (52, 40, 66)
ROOF = (58, 36, 60)
WIN = (255, 196, 96)
WIN_D = (214, 140, 60)


def tower(x, w, top, body_top, roof_h=18):
    """Башня: тело от body_top до линии земли ground_y, острая крыша."""
    rect(x, body_top, x + w - 1, GROUND, WALL)
    # левая освещённая кромка (луна справа)
    rect(x, body_top, x, GROUND, WALL_HI)
    # зубцы
    for bx in range(x, x + w, 6):
        rect(bx, body_top - 4, bx + 3, body_top - 1, WALL)
    # острая крыша
    for i in range(roof_h):
        x0 = x - 2 + int(i * (w + 4) / roof_h / 2)
        x1 = x + w + 1 - int(i * (w + 4) / roof_h / 2)
        if x1 > x0:
            rect(x0, top + roof_h - 1 - i, x1, top + roof_h - 1 - i, ROOF)


GROUND = 208
# замок — в ПРАВОЙ трети кадра (панель текста закрывает центр):
# силуэт на фоне луны — темнее на светлом
DX = 240
# фасад
rect(128 + DX, 170, 224 + DX, GROUND, WALL)
rect(128 + DX, 170, 224 + DX, 170, WALL_HI)
for bx in range(128 + DX, 225 + DX, 8):
    rect(bx, 165, bx + 3, 169, WALL)
# башни (ниже — тела, выше — крыши)
tower(120 + DX, 16, 128, 152)
tower(144 + DX, 20, 112, 138, 24)     # центральная — самая высокая
tower(176 + DX, 14, 134, 158)
tower(204 + DX, 16, 146, 170)
# флаг на центральной
rect(153 + DX, 96, 154 + DX, 112, (70, 54, 84))
rect(155 + DX, 97, 168 + DX, 103, (170, 60, 80))
px(153 + DX, 96, (220, 180, 120))
# окна
for (wx, wy) in ((150, 180), (162, 178), (176, 182), (190, 176),
                 (210, 180), (146, 190), (200, 190), (166, 196)):
    px(wx + DX, wy, WIN)
    px(wx + DX + 1, wy, WIN)
    px(wx + DX, wy + 1, WIN_D)
    px(wx + DX + 1, wy + 1, WIN_D)
for (wx, wy) in ((149, 146), (158, 144), (150, 158), (181, 166),
                 (210, 178), (126, 178), (128, 162)):
    px(wx + DX, wy, WIN)
    px(wx + DX + 1, wy, WIN_D)

# остров под замком: скала зубцами вниз
rock = (44, 30, 52)
rock_d = (30, 20, 38)
rect(116 + DX, GROUND, 236 + DX, GROUND + 10, rock)
for x in range(116 + DX, 237 + DX, 4):
    depth = 10 + int(14 * abs(((x - 116 - DX) % 36) - 18) / 18.0)
    if ((x - DX) // 4) % 2 == 0:
        rect(x, GROUND + 10, x + 3, GROUND + depth, rock_d)
# парящие обломки
for (kx, ky, kw) in ((96, 232, 14), (238, 226, 10), (66, 218, 8),
                     (262, 240, 12), (132, 246, 9)):
    rect(kx, ky, kx + kw, ky + 3, rock)
    rect(kx, ky + 4, kx + kw - 2, ky + 5, rock_d)

# мягкое свечение-ореол вокруг замка (луна позади)
for y in range(120, 246):
    for x in range(100, 252, 2):
        d = ((x - 176) ** 2 + (y - 185) ** 2) ** 0.5
        if d < 70 and P[x, y][:3] != (44, 30, 52):
            pass  # скалу не трогаем

# ---------------------------------------------------------------- низ
# тёмная мгла под островом
for y in range(238, H):
    t = (y - 238) / (H - 238)
    for x in range(W):
        base = P[x, y][:3]
        px(x, y, lerp(base, (12, 8, 22), t * 0.85))

os.makedirs(os.path.dirname(OUT), exist_ok=True)
img.save(OUT)
print("saved", OUT, img.size)

# контроль: непустые зоны (небо/луна/замок/низ) и палитра
sky = P[30, 30]
moon = P[MCX, MCY]
castle = P[176 + DX, 190]
assert sky[2] > sky[0], "небо должно быть синеватым"
assert moon[0] > 200 and moon[2] < 220, "луна должна быть тёплой"
assert castle[0] < 60, "замок должен быть тёмным силуэтом"
warm_wins = sum(1 for y in range(140, 210) for x in range(356, 480)
                if P[x, y][0] > 200 and P[x, y][1] > 140 and P[x, y][2] < 130)
assert warm_wins >= 10, "окна замка должны быть тёплыми на правом плане"
print("controls OK, окон:", warm_wins)
