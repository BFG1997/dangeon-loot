# -*- coding: utf-8 -*-
"""Шаг 39 — старые СУНДУКИ 16x16 для хаба и главного меню.

Исходный генератор сундуков (шаг 14) жил в песочнице и в проект не попал;
формат известен из DESIGN.md/дампов: два спрайта 16x16 (chest_closed и
chest_open) в общем стиле проекта (тёмно-фиолетовая обводка INK, дерево,
золотые накладки). Спрайты воссозданы по этому формату и стилю — холст и
имена прежние, меню снова показывает компактный 2D-сундук, как до
HD-перерисовки шага 38 (сундуки данжа с шага 39 живут в
chest_closed_hd.png / chest_open_hd.png — dungeon.gd).

Запуск: python3 tools/gen_chests_step39.py  (из корня проекта)
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from PIL import Image, ImageDraw

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
OUT = os.path.join(ROOT, "assets", "sprites")

INK = (20, 16, 28, 255)          # общая обводка проекта
WOOD = (150, 102, 54)
WOOD_D = (106, 70, 38)
WOOD_L = (188, 138, 82)
GOLD = (212, 168, 84)
GOLD_D = (150, 110, 44)
STEEL = (140, 140, 148)
DARK_IN = (36, 26, 20, 255)


def shade(c, k):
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


class Cv:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def P(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.d.point((x, y), c)

    def R(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.P(x, y, c)

    def HLINE(self, y, x0, x1, c):
        self.R(x0, y, x1, y, c)

    def VLINE(self, x, y0, y1, c):
        self.R(x, y0, x, y1, c)


def _body(c: Cv, rnd: random.Random) -> None:
    """Корпус сундука (общее): 16x16, крышка занимает верх."""
    # корпус: дерево с дощечками
    for y in range(7, 15):
        for x in range(2, 14):
            k = rnd.randint(-4, 4)
            c.P(x, y, shade(WOOD, k / 100.0))
    # горизонтальные полосы дощечек
    for y in (10, 13):
        c.HLINE(y, 2, 13, WOOD_D)
    # светлая грань слева, тёмная справа
    for y in range(7, 15):
        c.P(2, y, shade(WOOD, 0.22))
        c.P(13, y, shade(WOOD_D, -0.18))
    # золотые накладки-углы на корпусе
    c.R(2, 7, 3, 8, GOLD)
    c.R(12, 7, 13, 8, GOLD)
    c.R(2, 14, 3, 14, GOLD_D)
    c.R(12, 14, 13, 14, GOLD_D)
    # обводка корпуса
    c.HLINE(15, 1, 14, INK)
    c.VLINE(1, 6, 15, INK)
    c.VLINE(14, 6, 15, INK)


def chest_closed() -> Image.Image:
    rnd = random.Random(1403)
    c = Cv(16, 16)
    # крышка: скруглённый верх
    c.R(2, 3, 13, 6, WOOD)
    c.P(3, 2, WOOD)
    c.P(12, 2, WOOD)
    c.HLINE(4, 3, 12, shade(WOOD, 0.18))
    c.HLINE(2, 3, 13, shade(WOOD_D, -0.10))
    # золотая полоса по стыку крышки
    c.HLINE(6, 2, 13, GOLD)
    # замочная скважина
    c.P(7, 9, DARK_IN)
    c.P(8, 9, DARK_IN)
    c.P(7, 10, DARK_IN)
    c.P(8, 10, DARK_IN)
    c.P(7, 11, GOLD_D)
    c.P(8, 11, GOLD_D)
    c.P(7, 8, GOLD)
    c.P(8, 8, GOLD)
    # обводка крышки
    c.HLINE(2, 3, 12, INK)
    c.P(2, 3, INK)
    c.P(13, 3, INK)
    c.VLINE(2, 3, 6, INK)
    c.VLINE(13, 3, 6, INK)
    _body(c, rnd)
    # блик на крышке
    c.P(4, 4, shade(WOOD_L, 0.1))
    c.P(5, 4, shade(WOOD_L, 0.1))
    c.P(4, 5, shade(WOOD_L, 0.05))
    return c.img


def chest_open() -> Image.Image:
    rnd = random.Random(1404)
    c = Cv(16, 16)
    # открытая крышка поднята вверх (видна изнутри — тёмная)
    c.R(3, 1, 12, 5, shade(WOOD, 0.06))
    c.R(4, 2, 11, 4, DARK_IN)          # тёмный зев открытого сундука
    # обводка крышки
    c.HLINE(0, 3, 12, INK)
    c.VLINE(2, 1, 5, INK)
    c.VLINE(13, 1, 5, INK)
    c.HLINE(6, 3, 12, INK)
    # золотые петли по бокам крышки
    c.P(3, 5, GOLD)
    c.P(12, 5, GOLD)
    # корпус (нижняя часть) + свет изнутри
    _body(c, rnd)
    # внутри корпуса — тёмный проём с золотыми бликами сокровищ
    c.R(4, 7, 11, 10, DARK_IN)
    c.P(5, 8, GOLD)
    c.P(9, 9, GOLD)
    c.P(7, 8, shade(GOLD, 0.2))
    c.P(10, 10, GOLD_D)
    c.P(6, 10, GOLD_D)
    return c.img


if __name__ == "__main__":
    chest_closed().save(os.path.join(OUT, "chest_closed.png"))
    chest_open().save(os.path.join(OUT, "chest_open.png"))
    print("chests: старый формат 16x16 восстановлен (chest_closed/chest_open)")
