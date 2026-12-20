# -*- coding: utf-8 -*-
"""Этап 64 (задача 5, продолжение — «портреты 128x128»): ключевые NPC
и боссы получают НАТИВНЫЕ портреты 128x128 — базовый арт удваивается
(NEAREST, 2x) и поверх дорисовывается детализация на полном разрешении
(блики глаз, пряди, рога/щупальца, камни, звёзды).

Затрагиваются 6 лиц: lira, demon, boss_cthulhu, boss_shub, queen_night,
cultist_overlord. Прочие портреты (герои, обычные NPC) остаются 64x64 —
в диалоге они масштабируются так же, как раньше.

Генераторы-первоисточники НЕ правятся: их функции вызываются из
модулей, save() подменяется на захват (px.OUT в проекте указывает на
старый песочничный путь — сюда пишем сами, через PIL).

Запуск: python3 tools/gen_portraits128_step64.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import px
from px import C, shade
from PIL import Image

import gen_portraits
import gen_demon
import gen_dungeon4
import gen_dungeon
import gen_cthulhu_step21

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "portraits")


# ---------------------------------------------------------------- захват
def capture_save(img, rel):
    """Подмена px.save: ничего не пишем на диск, только запоминаем."""
    CAPTURED[rel] = img
    print("  captured:", rel, img.size)


CAPTURED = {}


def base64_lira():
    return gen_portraits.p_lira()


def base64_demon():
    gen_demon.save = capture_save
    gen_demon.gen_portrait()
    return CAPTURED["sprites/portraits/demon.png"]


def base64_cthulhu():
    gen_cthulhu_step21.save = capture_save
    sheet = gen_cthulhu_step21.gen_sheet()
    return gen_cthulhu_step21.gen_portrait(sheet)


def base64_shub():
    gen_dungeon4.save = capture_save
    gen_dungeon4.gen_shub_portrait()
    return CAPTURED["sprites/portraits/boss_shub.png"]


def base64_queen():
    gen_dungeon4.save = capture_save
    gen_dungeon4.gen_queen_portrait()
    return CAPTURED["sprites/portraits/queen_night.png"]


def base64_cultist():
    gen_dungeon.save = capture_save
    gen_dungeon.gen_boss_cultist_portrait()
    return CAPTURED["sprites/portraits/cultist_overlord.png"]


# ---------------------------------------------------------------- оверлей
class Overlay:
    """Рисование поверх существующего PIL-изображения."""

    def __init__(self, img):
        self.img = img
        self.p = img.load()

    def P(self, x, y, c):
        if 0 <= x < self.img.width and 0 <= y < self.img.height:
            self.p[x, y] = c

    def R(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.P(x, y, c)

    def H(self, y, x0, x1, c):
        self.R(x0, y, x1, y, c)

    def V(self, x, y0, y1, c):
        self.R(x, y0, x, y1, c)


def up2(img64):
    """База 64 -> 128 (NEAREST), готовая к детализации."""
    return img64.resize((128, 128), Image.NEAREST).convert("RGBA")


# ---------------------------------------------------------------- Лира
def detail_lira(o):
    hr_d = C(192, 146, 66)
    hr_hi = C(252, 224, 148)
    iris = C(110, 150, 210)
    iris_d = C(76, 112, 170)
    lips = C(206, 74, 82)
    gold = C(240, 198, 94)
    skin_sh = C(212, 158, 120)
    # глаза (база: lx 23/36, y 21): радужка с каймой, зрачок 2x2, два блика
    for lx in (46, 72):
        o.R(lx + 2, 44, lx + 7, 47, iris)               # радужка крупнее
        o.V(lx + 2, 44, 47, iris_d)                     # кайма
        o.V(lx + 7, 44, 47, iris_d)
        o.H(44, lx + 2, lx + 7, iris_d)
        o.R(lx + 4, 45, lx + 5, 46, C(16, 14, 22, 255))  # зрачок
        o.P(lx + 2, 44, C(255, 255, 255, 255))          # верхний блик
        o.P(lx + 3, 44, C(230, 240, 255, 255))
        o.P(lx + 6, 46, C(210, 228, 250, 255))          # нижний отсвет
    # ресницы чуть длиннее у виска
    o.P(45, 49, C(18, 14, 26, 255)); o.P(44, 49, C(18, 14, 26, 255))
    o.P(81, 49, C(18, 14, 26, 255)); o.P(82, 49, C(18, 14, 26, 255))
    # пряди волос: тёмные жилки и светлый блик
    for x in (38, 40, 84, 86):
        for y in range(10, 34, 2):
            o.P(x, y, hr_d)
    o.V(42, 8, 26, hr_hi)
    o.V(82, 10, 30, hr_hi)
    for y in (14, 22, 30):                              # чёлка зубчиками
        o.P(30, y, hr_d); o.P(94, y, hr_d)
    # серьги: добавили подвески-капли
    o.P(34, 62, C(255, 226, 120)); o.P(92, 62, C(255, 226, 120))
    o.P(34, 63, C(220, 180, 70)); o.P(92, 63, C(220, 180, 70))
    # губы: блик по кайме и тёмный шов
    o.H(70, 58, 66, shade(lips, 0.3))
    o.P(56, 68, C(255, 214, 214, 255))                   # точка блеска
    o.H(72, 58, 72, shade(lips, -0.25))
    # платье: вторая золотая нить и тканый узор
    o.H(96, 48, 80, shade(gold, -0.18))
    for x in range(36, 96, 8):
        for y in range(104, 126, 6):
            o.P(x, y, C(178, 40, 56, 255))
    # подвеска: цепочка звеньями
    for y in (100, 102, 104):
        o.H(y, 62, 66, gold)
    o.P(64, 108, C(222, 250, 255, 255))                 # блик камня
    # румянец мягче: полупрозрачные точки
    o.P(48, 63, C(238, 152, 142, 255)); o.P(79, 63, C(238, 152, 142, 255))
    # фон: пара звёздочек-крестиков
    for (sx, sy) in ((16, 16), (108, 24), (12, 96)):
        o.P(sx, sy, C(255, 230, 240, 255))
        o.P(sx - 1, sy, C(232, 190, 210, 255))
        o.P(sx + 1, sy, C(232, 190, 210, 255))
        o.P(sx, sy - 1, C(232, 190, 210, 255))
        o.P(sx, sy + 1, C(232, 190, 210, 255))


# ---------------------------------------------------------------- Демон
def detail_demon(o):
    d = gen_demon
    body_dk = d.BODY_DK
    body_sh = d.BODY_SH
    eye_core = d.EYE_CORE
    aura = d.AURA
    fang = d.FANG
    horn_sh = d.HORN_SH
    wing_hi = d.WING_HI
    # глаза: вертикальная щель ярче + ореол
    for cx in (40, 92):
        o.V(cx, 58, 66, eye_core)
        o.V(cx + 1, 60, 64, eye_core)
        for (dx, dy) in ((-3, -2), (3, -2), (-3, 3), (3, 3)):
            o.P(cx + dx * 2, 56 + dy * 2, aura)
    # брови-рогалки: тень под ними
    o.H(52, 32, 50, body_dk); o.H(52, 84, 102, body_dk)
    # ноздри
    o.P(60, 78, body_dk); o.P(62, 78, body_dk)
    o.P(66, 78, body_dk); o.P(68, 78, body_dk)
    # дополнительные мелкие клыки между большими (42/52/72/82)
    for fx in (62, 92):
        o.R(fx, 84, fx + 1, 87, fang)
    # язык
    o.R(58, 90, 70, 92, C(150, 46, 52, 255))
    # трещины кожи на лбу
    for (x, y) in ((52, 34), (53, 35), (54, 36), (76, 32), (77, 33), (78, 34)):
        o.P(x, y, body_dk)
    o.P(64, 30, body_dk); o.P(65, 31, body_dk)
    # рога: кольца-утолщения
    o.H(10, 34, 38, horn_sh); o.H(14, 86, 92, horn_sh)
    o.H(8, 30, 34, horn_sh); o.H(8, 94, 98, horn_sh)
    # воротник: тканые нити плаща
    for y in (110, 116, 122):
        for x in range(8, 122, 6):
            o.P(x, y, wing_hi)
    # подбородок: тень
    o.H(94, 36, 92, body_sh)


# ---------------------------------------------------------------- Ктулху
def detail_cthulhu(o):
    d = gen_cthulhu_step21
    skin_hi = d.P["skin_hi"] if "skin_hi" in d.P else None
    ember = d.P["ember"]
    ember_hi = d.P["ember_hi"]
    sucker = C(150, 210, 190, 255)
    # глаз (в координатах кропа центр ~(46,29) -> 128: (92,58))
    o.P(92, 58, C(30, 12, 8, 255))                      # вертикальный зрачок
    o.P(92, 57, C(30, 12, 8, 255))
    o.P(92, 59, C(30, 12, 8, 255))
    o.P(89, 56, ember_hi); o.P(95, 60, ember_hi)        # угольки по краям
    o.P(88, 55, ember); o.P(96, 61, ember)
    if skin_hi is not None:
        o.P(84, 44, skin_hi); o.P(86, 42, skin_hi)      # блик на голове
        o.P(88, 40, skin_hi)
    # присоски на бороде щупалец (нижние углы)
    for (sx, sy) in ((70, 96), (80, 88), (60, 104), (90, 100), (52, 110),
                     (96, 84)):
        o.P(sx, sy, sucker)
        o.P(sx + 1, sy, shade(sucker, -0.2))
    # мрак пасти под глазом
    o.H(78, 78, 96, C(24, 16, 20, 255))
    # мшастая кожа: точки
    for (x, y) in ((74, 52), (80, 48), (100, 50), (104, 58), (76, 64),
                   (98, 68), (86, 72)):
        o.P(x, y, shade(C(60, 92, 78, 255), 0.12))


# ---------------------------------------------------------------- Шуб-Ниггурат
def detail_shub(o):
    pal = gen_dungeon4.SHUB_PAL
    eye = pal["eye"]
    glint = C(255, 250, 210, 255)
    dark = C(8, 14, 8, 255)
    # три глаза: зрачки-щели и двойные блики (центры (52,40),(76,40),(64,52))
    for (ex, ey) in ((52, 40), (76, 40), (64, 52)):
        o.P(ex, ey, dark)
        o.P(ex, ey - 1, dark)
        o.P(ex, ey + 1, dark)
        o.P(ex - 2, ey - 2, glint)
        o.P(ex + 2, ey + 1, glint)
    # рога: кольца
    for (hx, hy) in ((40, 24), (36, 18), (88, 24), (92, 18)):
        o.P(hx, hy, C(50, 42, 60, 255))
        o.P(hx + 1, hy + 2, C(50, 42, 60, 255))
    # масса: тёмные пятна и светлые наросты
    for (x, y) in ((48, 84), (58, 92), (72, 88), (80, 96), (44, 100),
                   (76, 104), (60, 112)):
        o.P(x, y, shade(pal["mass"], -0.18))
    for (x, y) in ((56, 80), (70, 94), (50, 96), (82, 86)):
        o.P(x, y, shade(pal["mass"], 0.14))
    # ноздри на морде
    o.P(60, 66, dark); o.P(68, 66, dark)
    # споры: парящие с ореолом
    for (sx, sy) in ((20, 28), (106, 40), (30, 108), (98, 112), (14, 66)):
        o.P(sx, sy, pal["spore"])
        o.P(sx + 1, sy, shade(pal["spore"], -0.25))
        o.P(sx, sy - 1, shade(pal["spore"], -0.25))
    o.P(18, 62, eye); o.P(110, 74, eye)                 # отсветы глаз


# ---------------------------------------------------------------- Королева
def detail_queen(o):
    star = C(230, 250, 255, 255)
    star_dim = C(170, 220, 235, 255)
    violet = C(120, 100, 200)
    face_sh = C(180, 172, 186)
    # глаза-звёзды: крест из лучей (центры (54,48),(74,48))
    for cx in (54, 74):
        o.P(cx, 48, star)
        o.P(cx - 1, 48, star_dim); o.P(cx + 1, 48, star_dim)
        o.P(cx, 47, star_dim); o.P(cx, 49, star_dim)
        o.P(cx - 2, 48, C(120, 180, 200, 255))
        o.P(cx + 2, 48, C(120, 180, 200, 255))
    # корона: камни на шипах ярче + мерцающая точка
    for x in (44, 56, 72, 84):
        o.P(x, 8, C(190, 170, 255, 255))
        o.P(x, 12, violet)
    o.P(64, 10, C(230, 220, 255, 255))                  # самоцвет на пике
    o.P(63, 10, violet); o.P(65, 10, violet)
    # звёзды на платье: крестики вместо точек
    for (sx, sy) in ((32, 112), (60, 120), (88, 112), (44, 124)):
        o.P(sx, sy, C(200, 190, 255, 255))
        o.P(sx - 1, sy, C(140, 130, 200, 255))
        o.P(sx + 1, sy, C(140, 130, 200, 255))
        o.P(sx, sy - 1, C(140, 130, 200, 255))
        o.P(sx, sy + 1, C(140, 130, 200, 255))
    # лицо: тень скулы и подбородок
    o.V(84, 30, 48, face_sh)
    o.H(58, 56, 72, face_sh)
    o.P(64, 62, face_sh)
    # улыбка: клычки
    o.P(56, 64, C(240, 240, 250, 255)); o.P(57, 64, C(240, 240, 250, 255))
    o.P(71, 64, C(240, 240, 250, 255)); o.P(72, 64, C(240, 240, 250, 255))
    # волосы-тени: полосы глубже
    for y in range(48, 104, 6):
        o.P(24, y, C(34, 26, 54, 255)); o.P(104, y + 3, C(34, 26, 54, 255))


# ---------------------------------------------------------------- Культист
def detail_cultist(o):
    pal = gen_dungeon.OVERLORD_PAL
    gold = pal["armor_hi"]
    eye = pal["eye"]
    # глаза Пустоты: ореол вокруг
    for cx in (54, 74):
        for (dx, dy) in ((-2, -2), (2, -2), (-2, 2), (2, 2), (-3, 0), (3, 0)):
            o.P(cx + dx, 66 + dy, shade(eye, -0.4))
    # кайма капюшона: вторая нить + самоцвет на пике
    for (x, y) in ((16, 30), (20, 22), (28, 14), (64, 10), (100, 14),
                   (108, 22), (112, 30)):
        o.P(x, y, gold)
    o.P(64, 12, gold); o.P(63, 12, shade(gold, -0.2)); o.P(65, 12, shade(gold, -0.2))
    o.P(64, 11, C(255, 244, 255, 255))
    # орб посоха: ядро и лучи
    o.P(110, 36, C(255, 255, 255, 255))
    o.P(110, 34, pal["orb_hi"]); o.P(110, 38, pal["orb_hi"])
    o.P(108, 36, pal["orb_hi"]); o.P(112, 36, pal["orb_hi"])
    # посох: обмотка
    for y in range(44, 118, 4):
        o.P(110, y, shade(pal["staff"], 0.2))
    # присоски на щупальцах
    for (sx, sy) in ((18, 106), (34, 118), (52, 120), (74, 116), (94, 104),
                     (106, 96)):
        o.P(sx, sy, C(150, 120, 190, 255))
    # глубина фона: ещё пара звёзд Пустоты
    for (sx, sy) in ((20, 44), (104, 52), (40, 16)):
        o.P(sx, sy, C(140, 120, 180, 255))


# ---------------------------------------------------------------- сборка
def build():
    jobs = [
        ("lira", base64_lira, detail_lira),
        ("demon", base64_demon, detail_demon),
        ("boss_cthulhu", base64_cthulhu, detail_cthulhu),
        ("boss_shub", base64_shub, detail_shub),
        ("queen_night", base64_queen, detail_queen),
        ("cultist_overlord", base64_cultist, detail_cultist),
    ]
    os.makedirs(OUT_DIR, exist_ok=True)
    for cid, base_fn, detail_fn in jobs:
        img128 = up2(base_fn())
        plain = img128.copy()
        o = Overlay(img128)
        detail_fn(o)
        # контроль: детализация реально что-то изменила
        diff = sum(1 for y in range(128) for x in range(128)
                   if img128.getpixel((x, y)) != plain.getpixel((x, y)))
        assert diff >= 20, f"{cid}: детализация изменила слишком мало ({diff})"
        path = os.path.join(OUT_DIR, cid + ".png")
        img128.save(path)
        print(f"  {cid}: 128x128, детальных пикселей {diff} -> {path}")


if __name__ == "__main__":
    build()
    print("OK")
