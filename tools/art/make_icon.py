"""Draws the original DropSense icon (64x64 TGA) with plain Python: a gold drop with a sparkle on a dark
rounded tile, matching the BuffTap/EmberLedger option palette. No external art is used.

    python -m tools.art.make_icon addon/DropSense/Media/DropSenseIcon.tga
"""
from __future__ import annotations

import math
import struct
import sys
from pathlib import Path

SIZE = 64
SS = 4  # supersampling per axis

BG = (0.034, 0.040, 0.050)
BG2 = (0.090, 0.100, 0.122)
RING = (0.91, 0.71, 0.36)
GOLD_TOP = (1.00, 0.86, 0.52)
GOLD_BOT = (0.80, 0.52, 0.18)
WHITE = (1.0, 0.97, 0.90)


def rounded_rect(x, y, inset, r):
    lo, hi = inset, SIZE - inset
    cx = min(max(x, lo + r), hi - r)
    cy = min(max(y, lo + r), hi - r)
    return math.hypot(x - cx, y - cy) <= r and lo <= x <= hi and lo <= y <= hi


def in_drop(x, y):
    # drop: circle at bottom plus a tapering point to the top
    cx, cy, r = 32.0, 38.0, 14.0
    if math.hypot(x - cx, y - cy) <= r:
        return True
    tip_y = 9.0
    if tip_y <= y <= cy:
        t = (y - tip_y) / (cy - tip_y)          # 0 at tip, 1 at circle centre
        half = r * math.sin(t * math.pi / 2) ** 1.25
        return abs(x - cx) <= half
    return False


def in_sparkle(x, y, cx=47.5, cy=16.5, s=7.5):
    dx, dy = abs(x - cx), abs(y - cy)
    return (dx / s) ** 0.5 + (dy / s) ** 0.5 <= 1.0


def pixel(px, py):
    acc = [0.0, 0.0, 0.0, 0.0]
    for sy in range(SS):
        for sx in range(SS):
            x = px + (sx + 0.5) / SS
            y = py + (sy + 0.5) / SS
            a = 0.0
            col = (0, 0, 0)
            if rounded_rect(x, y, 2, 11):
                a = 1.0
                t = y / SIZE
                col = tuple(BG2[i] * (1 - t) + BG[i] * t for i in range(3))
                if not rounded_rect(x, y, 3.2, 10):
                    col = (RING[0] * .55, RING[1] * .55, RING[2] * .55)
                if in_drop(x, y):
                    t = (y - 9) / 43
                    col = tuple(GOLD_TOP[i] * (1 - t) + GOLD_BOT[i] * t for i in range(3))
                    # inner highlight
                    if math.hypot(x - 26.5, y - 34.0) <= 4.2:
                        col = tuple(c * 0.35 + WHITE[i] * 0.65 for i, c in enumerate(col))
                    # rim shade
                    if math.hypot(x - 32, y - 38) >= 12.6 and y > 30:
                        col = tuple(c * 0.75 for c in col)
                if in_sparkle(x, y):
                    col = WHITE
            acc[0] += col[0] * a
            acc[1] += col[1] * a
            acc[2] += col[2] * a
            acc[3] += a
    n = SS * SS
    a = acc[3] / n
    if a <= 0:
        return (0, 0, 0, 0)
    return tuple(int(round(min(1, acc[i] / acc[3]) * 255)) for i in range(3)) + (int(round(a * 255)),)


def tga(path: Path):
    rows = []
    for py in range(SIZE - 1, -1, -1):  # TGA default origin is bottom-left
        for px in range(SIZE):
            r, g, b, a = pixel(px, py)
            rows.append(bytes((b, g, r, a)))
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, SIZE, SIZE, 32, 8)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(header + b"".join(rows))


if __name__ == "__main__":
    tga(Path(sys.argv[1] if len(sys.argv) > 1 else "addon/DropSense/Media/DropSenseIcon.tga"))
