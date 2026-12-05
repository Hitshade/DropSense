"""Draws all DropSense artwork from code (no external art): the addon icon, the options banner, sidebar
icons and the small UI textures (pill, knob, rounded corners, chevron, close glyph).

    python -m tools.art.make_art            -> addon/DropSense/Media/*.tga and assets/icon-source/*.png

Needs Pillow and numpy (development only). Shapes are drawn 4x larger and downsampled for clean edges.
The banner wordmark uses Caladea Bold (Apache-2.0) when installed, else DejaVu Serif Bold; the text is
rendered into the image, so no font file ships for it.
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
MEDIA = ROOT / "addon" / "DropSense" / "Media"
PREVIEW = ROOT / "assets" / "icon-source"

GOLD_LIGHT = (255, 233, 160)
GOLD = (240, 186, 86)
GOLD_DARK = (150, 92, 28)
GOLD_DEEP = (92, 52, 14)
BLUE_GLOW = (120, 225, 255)
BLUE = (34, 140, 235)
BLUE_DARK = (8, 38, 96)
NAVY = (4, 16, 44)


def grid(n):
    y, x = np.mgrid[0:n, 0:n].astype(np.float32)
    return x, y


def radial(n, cx, cy, r, inner, outer, power=1.0):
    x, y = grid(n)
    t = np.clip(np.hypot(x - cx, y - cy) / r, 0, 1) ** power
    a, b = np.array(inner, np.float32), np.array(outer, np.float32)
    rgb = a[None, None, :] * (1 - t[..., None]) + b[None, None, :] * t[..., None]
    return Image.fromarray(np.dstack([rgb, np.full((n, n), 255, np.float32)]).astype(np.uint8), "RGBA")


def linear(n, angle_deg, stops):
    """stops: [(t, (r,g,b)), ...] along a direction through the image centre."""
    x, y = grid(n)
    a = math.radians(angle_deg)
    d = ((x - n / 2) * math.cos(a) + (y - n / 2) * math.sin(a)) / (n * 0.5 * (abs(math.cos(a)) + abs(math.sin(a)))) * 0.5 + 0.5
    d = np.clip(d, 0, 1)
    out = np.zeros((n, n, 3), np.float32)
    ts = [s[0] for s in stops]
    for c in range(3):
        out[..., c] = np.interp(d, ts, [s[1][c] for s in stops])
    return Image.fromarray(np.dstack([out, np.full((n, n), 255, np.float32)]).astype(np.uint8), "RGBA")


def paint(base, fill, mask):
    layer = fill.copy()
    layer.putalpha(ImageChops.multiply(fill.getchannel("A"), mask))
    base.alpha_composite(layer)


def circle_mask(n, cx, cy, r):
    m = Image.new("L", (n, n), 0)
    ImageDraw.Draw(m).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    return m


def ring_mask(n, cx, cy, r_out, r_in):
    return ImageChops.subtract(circle_mask(n, cx, cy, r_out), circle_mask(n, cx, cy, r_in))


def drop_points(cx, cy, r, tip, steps=160):
    """Teardrop pointing up: circle of radius r at (cx, cy) with tangents meeting at (cx, cy - tip)."""
    d = tip
    ang = math.asin(r / d)  # half angle at the tip
    # tangent points on the circle
    phi = math.pi / 2 - ang
    pts = [(cx, cy - d)]
    start = -math.pi / 2 + phi  # right tangent (measured from +x, y down)
    end = 3 * math.pi / 2 - phi
    for i in range(steps + 1):
        t = start + (end - start) * i / steps
        pts.append((cx + r * math.cos(t), cy + r * math.sin(t)))
    return pts


def poly_mask(n, pts):
    m = Image.new("L", (n, n), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    return m


def star_points(cx, cy, r_out, r_in, points=4, rot=-math.pi / 2):
    pts = []
    for i in range(points * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + i * math.pi / points
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def glow(n, mask, color, radius, strength=1.0):
    g = mask.filter(ImageFilter.GaussianBlur(radius))
    g = g.point(lambda v: min(255, int(v * strength)))
    layer = Image.new("RGBA", (n, n), color + (255,))
    layer.putalpha(g)
    return layer


# --------------------------------------------------------------------------------------------- icon
def icon(final=256):
    S = 1024
    c = S / 2
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # soft dark backdrop so the emblem reads on any minimap
    paint(img, Image.new("RGBA", (S, S), (0, 0, 0, 150)), circle_mask(S, c, c, 500).filter(ImageFilter.GaussianBlur(10)))

    # bezel: gold ring with light from the top-left
    bezel = linear(S, 45, [(0, GOLD_LIGHT), (0.35, GOLD), (0.7, GOLD_DARK), (1, GOLD_DEEP)])
    paint(img, bezel, ring_mask(S, c, c, 486, 392))
    # bevel lines
    paint(img, Image.new("RGBA", (S, S), GOLD_LIGHT + (255,)), ring_mask(S, c, c, 486, 474))
    paint(img, Image.new("RGBA", (S, S), GOLD_DEEP + (255,)), ring_mask(S, c, c, 404, 392))
    inner_bevel = linear(S, 225, [(0, GOLD_LIGHT), (0.5, GOLD), (1, GOLD_DARK)])
    paint(img, inner_bevel, ring_mask(S, c, c, 430, 404))
    # engraved notches on the bezel
    notch = Image.new("L", (S, S), 0)
    nd = ImageDraw.Draw(notch)
    for i in range(48):
        a = i * math.tau / 48
        nd.line([(c + 440 * math.cos(a), c + 440 * math.sin(a)), (c + 466 * math.cos(a), c + 466 * math.sin(a))], fill=120, width=5)
    paint(img, Image.new("RGBA", (S, S), GOLD_DEEP + (255,)), notch.filter(ImageFilter.GaussianBlur(1)))

    # inner disc: deep blue with a bright core
    disc = radial(S, c - 40, c - 60, 420, (70, 190, 255), NAVY, power=0.9)
    paint(img, disc, circle_mask(S, c, c, 392))
    # faint energy streaks and specks
    rnd = random.Random(7)
    streaks = Image.new("L", (S, S), 0)
    dr = ImageDraw.Draw(streaks)
    for _ in range(26):
        a = rnd.uniform(0, math.tau)
        r1, r2 = rnd.uniform(60, 180), rnd.uniform(260, 380)
        dr.line([(c + r1 * math.cos(a), c + r1 * math.sin(a)), (c + r2 * math.cos(a + 0.25), c + r2 * math.sin(a + 0.25))],
                fill=rnd.randint(40, 90), width=3)
    for _ in range(70):
        a, r = rnd.uniform(0, math.tau), rnd.uniform(40, 380)
        x, y = c + r * math.cos(a), c + r * math.sin(a)
        s = rnd.uniform(2, 6)
        dr.ellipse((x - s, y - s, x + s, y + s), fill=rnd.randint(90, 200))
    streaks = ImageChops.multiply(streaks.filter(ImageFilter.GaussianBlur(1.5)), circle_mask(S, c, c, 388))
    paint(img, Image.new("RGBA", (S, S), BLUE_GLOW + (255,)), streaks)
    # inner shadow at the rim
    rim = ImageChops.subtract(circle_mask(S, c, c, 392), circle_mask(S, c, c, 340)).filter(ImageFilter.GaussianBlur(24))
    paint(img, Image.new("RGBA", (S, S), (0, 0, 0, 255)), ImageChops.multiply(rim, circle_mask(S, c, c, 392)))

    # the drop: gold frame, glowing blue body, white gleam
    dcx, dcy, dr_, tip = c - 20, c + 70, 190, 420
    outer = poly_mask(S, drop_points(dcx, dcy, dr_ + 34, tip + 52))
    img.alpha_composite(glow(S, outer, (90, 210, 255), 40, 1.2))
    frame = linear(S, 60, [(0, GOLD_LIGHT), (0.45, GOLD), (1, GOLD_DARK)])
    paint(img, frame, outer)
    paint(img, Image.new("RGBA", (S, S), GOLD_DEEP + (255,)), poly_mask(S, drop_points(dcx, dcy, dr_ + 8, tip + 14)))
    body_mask = poly_mask(S, drop_points(dcx, dcy, dr_, tip))
    body = radial(S, dcx - 30, dcy - 30, 320, (235, 253, 255), (24, 140, 245), power=1.25)
    paint(img, body, body_mask)
    # bright inner rim, like light caught inside crystal
    rim_in = ImageChops.subtract(body_mask, poly_mask(S, drop_points(dcx, dcy, dr_ - 22, tip - 34))).filter(ImageFilter.GaussianBlur(8))
    paint(img, Image.new("RGBA", (S, S), (150, 235, 255, 255)), ImageChops.multiply(rim_in, body_mask))
    # inner facet shading on the right side
    facet = Image.new("L", (S, S), 0)
    ImageDraw.Draw(facet).ellipse((dcx + 20, dcy - 260, dcx + 420, dcy + 260), fill=110)
    paint(img, Image.new("RGBA", (S, S), BLUE_DARK + (255,)), ImageChops.multiply(facet.filter(ImageFilter.GaussianBlur(30)), body_mask))
    # gleam
    gleam = Image.new("L", (S, S), 0)
    ImageDraw.Draw(gleam).ellipse((dcx - 130, dcy - 150, dcx - 60, dcy + 10), fill=235)
    gleam = gleam.rotate(-18, center=(dcx - 95, dcy - 70)).filter(ImageFilter.GaussianBlur(6))
    paint(img, Image.new("RGBA", (S, S), (255, 255, 255, 255)), ImageChops.multiply(gleam, body_mask))
    paint(img, Image.new("RGBA", (S, S), (255, 255, 255, 255)), circle_mask(S, dcx - 70, dcy + 60, 18))

    # sparkle at the upper right of the drop
    sp = poly_mask(S, star_points(c + 190, c - 190, 92, 18))
    img.alpha_composite(glow(S, sp, (255, 240, 190), 18, 1.6))
    paint(img, Image.new("RGBA", (S, S), (255, 250, 230, 255)), sp)
    sp2 = poly_mask(S, star_points(c + 260, c - 70, 40, 9))
    paint(img, Image.new("RGBA", (S, S), (255, 240, 200, 255)), sp2)

    # coin badge at the lower right, overlapping the bezel
    bx, by, br = c + 300, c + 300, 118
    paint(img, Image.new("RGBA", (S, S), (0, 0, 0, 255)), circle_mask(S, bx + 6, by + 10, br + 8).filter(ImageFilter.GaussianBlur(12)))
    paint(img, linear(S, 45, [(0, GOLD_LIGHT), (0.5, GOLD), (1, GOLD_DEEP)]), circle_mask(S, bx, by, br))
    paint(img, radial(S, bx - 30, by - 30, br, (255, 226, 140), (190, 120, 40)), circle_mask(S, bx, by, br - 18))
    paint(img, Image.new("RGBA", (S, S), GOLD_DARK + (255,)), ring_mask(S, bx, by, br - 18, br - 26))
    coin_star = poly_mask(S, star_points(bx, by, 56, 22, points=5))
    paint(img, Image.new("RGBA", (S, S), (255, 246, 210, 255)), coin_star)
    paint(img, Image.new("RGBA", (S, S), GOLD_DEEP + (110,)), ImageChops.subtract(poly_mask(S, star_points(bx + 4, by + 5, 56, 22, points=5)), coin_star))

    return img.resize((final, final), Image.LANCZOS)


# --------------------------------------------------------------------------------------------- banner
def find_font(names, size):
    for n in names:
        for base in ("/usr/share/fonts/truetype/crosextra/", "/usr/share/fonts/truetype/dejavu/",
                     "/usr/share/fonts/opentype/inter/", "/usr/share/fonts/truetype/liberation/"):
            p = Path(base) / n
            if p.exists():
                return ImageFont.truetype(str(p), size)
    return ImageFont.load_default()


def banner(icon_img):
    """1024x256 texture: icon, gold wordmark, tagline, accent rule. Shown at 512x128 in game."""
    SC = 2
    Wd, Ht = 1024 * SC, 256 * SC
    img = Image.new("RGBA", (Wd, Ht), (0, 0, 0, 0))
    ic = icon_img.resize((208 * SC, 208 * SC), Image.LANCZOS)
    img.alpha_composite(ic, (12 * SC, 22 * SC))
    word = find_font(["Caladea-Bold.ttf", "DejaVuSerif-Bold.ttf", "LiberationSerif-Bold.ttf"], 132 * SC)
    small = find_font(["Inter-SemiBold.otf", "DejaVuSans-Bold.ttf"], 22 * SC)
    tag = find_font(["Caladea-Bold.ttf", "DejaVuSerif-Bold.ttf"], 38 * SC)
    x0 = 238 * SC
    d = ImageDraw.Draw(img)
    d.text((x0 + 4 * SC, 30 * SC), "W O W   F O R E V E R   •   L O O T   I N S I G H T", font=small, fill=(200, 204, 212, 255))
    # wordmark: "Drop" in gold gradient, "Sense" in pale gold-white, with a soft dark shadow
    wy = 46 * SC
    drop_w = d.textlength("Drop", font=word)
    sense_w = d.textlength("Sense", font=word)
    mask = Image.new("L", (Wd, Ht), 0)
    ImageDraw.Draw(mask).text((x0, wy), "Drop", font=word, fill=255)
    mask2 = Image.new("L", (Wd, Ht), 0)
    ImageDraw.Draw(mask2).text((x0 + drop_w + 4 * SC, wy), "Sense", font=word, fill=255)
    both = ImageChops.lighter(mask, mask2)
    shadow = Image.new("RGBA", (Wd, Ht), (0, 0, 0, 255))
    shadow.putalpha(both.filter(ImageFilter.GaussianBlur(5 * SC)).point(lambda v: int(v * 0.8)))
    img.alpha_composite(shadow, (3 * SC, 5 * SC))
    gold = Image.new("RGBA", (Wd, Ht))
    gy = np.linspace(0, 1, Ht, dtype=np.float32)[:, None]
    top, mid, bot = np.array(GOLD_LIGHT, np.float32), np.array(GOLD, np.float32), np.array(GOLD_DARK, np.float32)
    t1 = np.clip((gy - 0.25) / 0.3, 0, 1)
    t2 = np.clip((gy - 0.55) / 0.25, 0, 1)
    col = top * (1 - t1[..., None]) + mid * t1[..., None]
    col = col * (1 - t2[..., None]) + bot * t2[..., None]
    col = np.broadcast_to(col, (Ht, Wd, 3))
    gold = Image.fromarray(np.dstack([col, np.full((Ht, Wd), 255, np.float32)]).astype(np.uint8), "RGBA")
    paint(img, gold, mask)
    pale = Image.fromarray(np.dstack([np.broadcast_to(np.array((252, 244, 226), np.float32) * (1 - 0.25 * t2[..., None]), (Ht, Wd, 3)),
                                      np.full((Ht, Wd), 255, np.float32)]).astype(np.uint8), "RGBA")
    paint(img, pale, mask2)
    ImageDraw.Draw(img).text((x0 + 4 * SC, 186 * SC), "Know what every enemy is worth.", font=tag, fill=(246, 244, 238, 255))
    # accent rule: blue lead-in, then gold
    rule_y = 240 * SC
    d = ImageDraw.Draw(img)
    end_x = x0 + max(drop_w + sense_w, 700 * SC) + 20 * SC
    d.rectangle((30 * SC, rule_y, 90 * SC, rule_y + 3 * SC), fill=(70, 190, 255, 255))
    for i, x in enumerate(range(90 * SC, int(min(end_x, Wd - 10 * SC)), SC)):
        a = 255 if x < end_x - 120 * SC else int(255 * max(0, (end_x - x) / (120 * SC)))
        d.rectangle((x, rule_y, x + SC, rule_y + 3 * SC), fill=GOLD + (a,))
    return img.resize((1024, 256), Image.LANCZOS)


# --------------------------------------------------------------------------------------------- line icons
def line_icon(kind):
    S = 256
    img = Image.new("L", (S, S), 0)
    d = ImageDraw.Draw(img)
    w = 14
    if kind == "tooltip":       # tooltip box with lines and a pointer
        d.rounded_rectangle((34, 44, 222, 176), radius=24, outline=255, width=w)
        d.polygon([(70, 170), (70, 214), (112, 170)], fill=255)
        for y, x2 in ((86, 188), (118, 160), (150, 128)):
            d.line((68, y, x2, y), fill=255, width=w)
    elif kind == "categories":  # 2x2 tiles
        for x, y in ((40, 40), (140, 40), (40, 140), (140, 140)):
            d.rounded_rectangle((x, y, x + 76, y + 76), radius=16, outline=255, width=w)
    elif kind == "prices":      # coin stack
        for i, y in enumerate((172, 136, 100)):
            d.ellipse((46, y - 22, 210, y + 22), outline=255, width=w)
            if i < 2:
                d.rectangle((46, y - 22, 210, y), fill=0)
        d.ellipse((46, 56, 210, 100), outline=255, width=w)
        d.line((46, 78, 46, 172), fill=255, width=w)
        d.line((210, 78, 210, 172), fill=255, width=w)
        d.arc((46, 150, 210, 194), 0, 180, fill=255, width=w)
    elif kind == "wishlist":    # star outline
        pts = star_points(128, 136, 104, 44, points=5)
        d.line(pts + [pts[0]], fill=255, width=w, joint="curve")
    elif kind == "sources":     # database cylinder
        d.ellipse((50, 34, 206, 86), outline=255, width=w)
        d.line((50, 60, 50, 196), fill=255, width=w)
        d.line((206, 60, 206, 196), fill=255, width=w)
        d.arc((50, 170, 206, 222), 0, 180, fill=255, width=w)
        d.arc((50, 104, 206, 156), 0, 180, fill=255, width=w)
    elif kind == "chevron":
        d.line([(64, 100), (128, 164), (192, 100)], fill=255, width=22, joint="curve")
    elif kind == "close":
        d.line((70, 70, 186, 186), fill=255, width=20)
        d.line((186, 70, 70, 186), fill=255, width=20)
    elif kind == "sparkle":
        d.polygon(star_points(110, 140, 92, 20), fill=255)
        d.polygon(star_points(190, 66, 44, 10), fill=255)
    a = img.resize((64, 64), Image.LANCZOS)
    out = Image.new("RGBA", (64, 64), (255, 255, 255, 0))
    out.putalpha(a)
    return out


def ui_textures():
    out = {}
    # pill: 64x32 white capsule
    S = 4
    m = Image.new("L", (64 * S, 32 * S), 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, 64 * S - 1, 32 * S - 1), radius=16 * S, fill=255)
    p = Image.new("RGBA", (64, 32), (255, 255, 255, 0)); p.putalpha(m.resize((64, 32), Image.LANCZOS)); out["UIPill"] = p
    # knob: white disc with a faint lower shade (tinted in game)
    k = Image.new("RGBA", (64 * S, 64 * S), (0, 0, 0, 0))
    ImageDraw.Draw(k).ellipse((10 * S, 12 * S, 58 * S, 60 * S), fill=(0, 0, 0, 90))
    k = k.filter(ImageFilter.GaussianBlur(3 * S))
    ImageDraw.Draw(k).ellipse((6 * S, 6 * S, 58 * S, 58 * S), fill=(255, 255, 255, 255))
    out["UIKnob"] = k.resize((64, 64), Image.LANCZOS)
    # rounded-corner fill (full disc; quadrants are used) and 1 px rings for radius 6 and 8 at display size
    for name, r in (("UICornerFill", 0),):
        m = Image.new("L", (64 * S, 64 * S), 0)
        ImageDraw.Draw(m).ellipse((0, 0, 64 * S - 1, 64 * S - 1), fill=255)
        c = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); c.putalpha(m.resize((64, 64), Image.LANCZOS)); out[name] = c
    for radius in (6, 8):
        thick = 64 / (2 * radius)  # texture pixels per screen pixel
        m = Image.new("L", (64 * S, 64 * S), 0)
        ImageDraw.Draw(m).ellipse((0, 0, 64 * S - 1, 64 * S - 1), outline=255, width=max(1, int(round(thick * S))))
        c = Image.new("RGBA", (64, 64), (255, 255, 255, 0)); c.putalpha(m.resize((64, 64), Image.LANCZOS)); out[f"UIRing{radius}"] = c
    return out


def write_tga(img: Image.Image, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGBA").save(path, format="TGA", rle=False)


def main(argv=None) -> int:
    ic = icon(256)
    write_tga(ic, MEDIA / "DropSenseIcon.tga")
    ban = banner(icon(512))
    write_tga(ban, MEDIA / "DropSenseBanner.tga")
    for kind, name in (("tooltip", "NavTooltip"), ("categories", "NavCategories"), ("prices", "NavPrices"),
                       ("wishlist", "NavWishlist"), ("sources", "NavSources"), ("chevron", "UIChevron"),
                       ("close", "UIClose"), ("sparkle", "UISparkle")):
        write_tga(line_icon(kind), MEDIA / f"{name}.tga")
    for name, tex in ui_textures().items():
        write_tga(tex, MEDIA / f"{name}.tga")
    PREVIEW.mkdir(parents=True, exist_ok=True)
    bg = Image.new("RGBA", ic.size, (14, 16, 20, 255)); bg.alpha_composite(ic); bg.save(PREVIEW / "DropSenseIcon-preview.png")
    bg = Image.new("RGBA", ban.size, (12, 13, 16, 255)); bg.alpha_composite(ban); bg.save(PREVIEW / "DropSenseBanner-preview.png")
    print("artwork written to", MEDIA)
    return 0


if __name__ == "__main__":
    sys.exit(main())
