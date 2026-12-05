#!/usr/bin/env python3
"""Generate wide two-leaf isometric doors using only the Python standard library."""
from pathlib import Path

OUT = Path("assets/sprites/props")
W, H = 72, 152
OPENING_H = 68.0
STONE_L = "#b0b4bc"
STONE_M = "#848892"
STONE_D = "#5c5f68"
WOOD_L = "#ba8650"
WOOD_M = "#966537"
WOOD_D = "#684223"
WOOD_XD = "#4a2e18"
IRON = "#9c9e98"
IRON_D = "#70726e"
GOLD = "#eec460"
DARK = "#16141c"
FLOOR_IN = "#36323c"


def point(x, y):
    return f"{x + W / 2:.2f},{y + H / 2:.2f}"


def para(x0, x1, ytop, height, slope, fill, stroke="#101018"):
    pts = [(x0, ytop), (x1, ytop + slope * (x1 - x0)),
           (x1, ytop + slope * (x1 - x0) + height), (x0, ytop + height)]
    coords = " ".join(point(x, y) for x, y in pts)
    return f'<polygon points="{coords}" fill="{fill}" stroke="{stroke}" stroke-width="0.45"/>'


def line(x0, y0, x1, y1, color, width=0.6):
    return (f'<line x1="{x0 + W / 2}" y1="{y0 + H / 2}" '
            f'x2="{x1 + W / 2}" y2="{y1 + H / 2}" '
            f'stroke="{color}" stroke-width="{width}"/>')


def circle(x, y, radius, fill, stroke="#101018"):
    return (f'<circle cx="{x + W / 2}" cy="{y + H / 2}" r="{radius}" '
            f'fill="{fill}" stroke="{stroke}" stroke-width="0.35"/>')


def door_svg(slope, locked, opened):
    x0, x1 = -20.0, 20.0
    yb = lambda x: 14.5 + slope * x
    yt = yb(x0) - OPENING_H
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">']
    out.append(para(x0, x1, yt, 3.0, slope, STONE_M))
    out.append(line(x0, yt + 0.4, x1, yt + 0.4 + slope * (x1 - x0), STONE_L, 0.8))
    out.append(para(x0, x0 + 2.0, yt + 3.0, yb(x0) - yt - 3.0, slope, STONE_M))
    out.append(para(x1 - 2.0, x1, yt + 3.0, yb(x1 - 2.0) - yt - 3.0, slope, STONE_D))
    out.append(para(x0 + 2.0, x1 - 2.0, yt + 3.0, yb(x0 + 2.0) - yt - 3.0, slope, DARK))
    lx0, lx1 = x0 + 2.5, x1 - 2.5
    yl0 = yt + 23.0
    pl_h = yb(lx0) - yl0 - 1.0
    if not opened:
        boards = 8
        for i in range(boards):
            a = lx0 + (lx1 - lx0) * i / boards
            b = lx0 + (lx1 - lx0) * (i + 1) / boards
            out.append(para(a, b, yl0 + slope * (a - lx0), pl_h, slope,
                            WOOD_M if i % 2 == 0 else WOOD_L))
            if i > 0:
                out.append(line(a, yl0 + slope * (a - lx0) + 1,
                                a, yl0 + slope * (a - lx0) + pl_h - 1, WOOD_D))
        out.append(line((lx0 + lx1) / 2, yl0 + slope * ((lx0 + lx1) / 2 - lx0),
                        (lx0 + lx1) / 2, yl0 + slope * ((lx0 + lx1) / 2 - lx0) + pl_h,
                        WOOD_XD, 1.2))
        for off in (1.0, pl_h - 4.0):
            out.append(para(lx0, lx1, yl0 + off, 2.6, slope, WOOD_XD))
        for off in (7.5, pl_h - 12.0):
            out.append(para(lx0, lx1, yl0 + off, 3.0, slope, IRON_D))
            out.append(para(lx0, lx1, yl0 + off, 1.0, slope, IRON))
            for i in range(8):
                x = lx0 + (lx1 - lx0) * (i + 0.5) / 8
                out.append(circle(x, yl0 + slope * (x - lx0) + off + 1.5, 0.65, GOLD))
        for hx in (lx0 + 3.0, lx1 - 3.0):
            hy = yl0 + slope * (hx - lx0) + pl_h * 0.55
            out.append(circle(hx, hy, 1.4, IRON))
            out.append(circle(hx, hy, 0.75, IRON_D))
            if locked:
                out.append(circle(hx, hy + 3.4, 1.2, GOLD))
                out.append(circle(hx, hy + 3.4, 0.45, DARK))
        if locked:
            out.append(para(lx0 + 1.0, lx1 - 1.0, yl0 + pl_h * 0.30, 1.7, slope, GOLD))
    else:
        out.append(para(lx0, lx1, yl0, yb(lx0) - yl0 - 1.0, slope, DARK))
        out.append(para(lx0 + 1.0, lx1 - 1.0, yb(lx0) - 4.2, 2.4, slope, FLOOR_IN))
        for lx in (lx0, lx1 - 3.2):
            leaf_h = yb(lx) - yl0 - 1.0
            out.append(para(lx, lx + 3.2, yl0, leaf_h, slope, WOOD_M))
            out.append(line(lx + 1.6, yl0 + 2, lx + 1.6, yl0 + leaf_h - 2, WOOD_D))
            out.append(circle(lx + 1.6, yl0 + leaf_h * 0.55, 0.8, IRON))
    out.append(para(x0, x1, yb(x0) - 2.0, 2.0, slope, STONE_D))
    out.append(line(x0, yb(x0) - 1.7, x1, yb(x1) - 1.7, STONE_L, 0.7))
    out.append("</svg>")
    return "\n".join(out)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for orient, slope in (("ns", 0.5), ("ew", -0.5)):
        for state in ("closed", "locked", "open"):
            path = OUT / f"door_{orient}_{state}.svg"
            path.write_text(door_svg(slope, state == "locked", state == "open"), encoding="utf-8")
            print(path)
