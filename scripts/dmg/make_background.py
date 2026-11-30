"""Draw the DMG window background (design/dmg/background.tiff).

    python3 -I scripts/dmg/make_background.py

Layout matches scripts/dmg/make_dmg.sh: 640x400 window, 128pt icons with
Majoor.app centred at (170, 190) and Applications at (470, 190).
Colours come from the Majoor palette set (Paper, Graphite, Coral, Sky).
Writes a 1x + 2x PNG pair and combines them into a HiDPI TIFF.
"""
import math
import os
import subprocess
from PIL import Image, ImageDraw, ImageFilter, ImageFont

W, H = 640, 400
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "design", "dmg")
HAND = "/System/Library/Fonts/Supplemental/Bradley Hand Bold.ttf"

PAPER = (243, 241, 236)
DOT = (217, 215, 210)
INK = (31, 30, 28)          # graphite-900
INK_SOFT = (109, 108, 103)  # graphite-600
GRAPHITE = (84, 82, 78)     # graphite-700 (reads on paper)
CORAL = (226, 102, 75)
SKY = (76, 147, 201)
SKY_LIGHT = (142, 196, 241)


def draw(scale: int) -> Image.Image:
    s = scale
    img = Image.new("RGB", (W * s, H * s), PAPER)
    d = ImageDraw.Draw(img)

    # Dot grid.
    for y in range(12, H, 20):
        for x in range(10, W, 20):
            r = 0.9 * s
            d.ellipse((x * s - r, y * s - r, x * s + r, y * s + r), fill=DOT)

    # Little notch pill hanging from the top edge, with a voice waveform.
    pw, ph = 132, 24
    px = (W - pw) / 2
    d.rounded_rectangle((px * s, -12 * s, (px + pw) * s, ph * s), radius=12 * s, fill=INK)
    bars = [5, 9, 13, 9, 5]
    bx = W / 2 - (len(bars) * 3 + (len(bars) - 1) * 2.5) / 2
    for i, h in enumerate(bars):
        x0 = bx + i * 5.5
        y0 = 12 - h / 2
        col = SKY_LIGHT if i % 2 == 0 else SKY
        d.rounded_rectangle((x0 * s, y0 * s, (x0 + 3) * s, (y0 + h) * s), radius=1.5 * s, fill=col)

    # Hand-drawn arrow from the app to Applications (quadratic bezier).
    p0, c, p1 = (250, 172), (322, 112), (388, 168)
    pts = []
    for i in range(61):
        t = i / 60
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t ** 2 * p1[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t ** 2 * p1[1]
        # A tiny wobble so it looks drawn, not plotted.
        y += 0.8 * math.sin(t * 9)
        pts.append((x * s, y * s))
    d.line(pts, fill=INK, width=int(3.2 * s), joint="curve")
    # Arrowhead along the final tangent.
    tx, ty = p1[0] - c[0], p1[1] - c[1]
    ang = math.atan2(ty, tx)
    for da in (math.radians(150), math.radians(-150)):
        hx = p1[0] + 15 * math.cos(ang + da)
        hy = p1[1] + 15 * math.sin(ang + da)
        d.line([(p1[0] * s, p1[1] * s), (hx * s, hy * s)], fill=INK, width=int(3.2 * s))
    for p in (p0, p1):
        r = 1.6 * s
        d.ellipse((p[0] * s - r, p[1] * s - r, p[0] * s + r, p[1] * s + r), fill=INK)

    hand = ImageFont.truetype(HAND, int(19 * s))
    d.text((322 * s, 100 * s), "drag me in", font=hand, fill=INK, anchor="ms")

    # Theme-colour cursor marks (the three notch themes).
    img = cursor(img, (82, 98), 200, GRAPHITE, s)
    img = cursor(img, (262, 254), 20, CORAL, s)
    img = cursor(img, (566, 96), 290, SKY, s)

    d = ImageDraw.Draw(img)
    foot = ImageFont.truetype(HAND, int(17 * s))
    d.text((W / 2 * s, 362 * s), "thanks for trying Majoor!  — Vivek",
           font=foot, fill=INK_SOFT, anchor="ms")
    return img


def cursor(img, at, rotation, color, s):
    """A macOS-style pointer triangle with a white rim and soft shadow."""
    shape = [(0, 0), (0, 22), (6, 16.5), (16, 16)]
    ang = math.radians(rotation)

    def place(dx=0.0, dy=0.0):
        out = []
        for x, y in shape:
            x -= 5
            y -= 11
            rx = x * math.cos(ang) - y * math.sin(ang)
            ry = x * math.sin(ang) + y * math.cos(ang)
            out.append(((at[0] + rx + dx) * s, (at[1] + ry + dy) * s))
        return out

    shadow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).polygon(place(1.5, 2.5), fill=(0, 0, 0, 70))
    shadow = shadow.filter(ImageFilter.GaussianBlur(2.2 * s))
    base = img.convert("RGBA")
    base.alpha_composite(shadow)
    d = ImageDraw.Draw(base)
    d.polygon(place(), fill=color, outline=(255, 255, 255), width=int(2 * s))
    return base.convert("RGB")


def main():
    os.makedirs(OUT, exist_ok=True)
    p1 = os.path.join(OUT, "background.png")
    p2 = os.path.join(OUT, "background@2x.png")
    draw(1).save(p1)
    big = draw(2)
    big.save(p2)
    # 144 dpi marks the 2x image so tiffutil pairs them correctly.
    Image.open(p2).save(p2, dpi=(144, 144))
    tiff = os.path.join(OUT, "background.tiff")
    subprocess.run(["tiffutil", "-cathidpicheck", p1, p2, "-out", tiff], check=True)
    print(tiff)


if __name__ == "__main__":
    main()
