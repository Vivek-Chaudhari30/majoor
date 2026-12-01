"""Draws the 1200x630 social preview card (app/opengraph-image.png).

Warm paper background like the site, the real closed-notch screenshot at the
top where the notch sits, and the hero line with its highlighter mark. Uses
the system SF font, so run it on a Mac:

    python3 -I scripts/make_og_image.py
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "app" / "opengraph-image.png"
PILL = ROOT / "public" / "screens" / "pill.png"
ICON = ROOT / "app" / "icon.png"
FONT = "/System/Library/Fonts/SFNS.ttf"

W, H = 1200, 630
SCALE = 2  # draw at 2x, then downsample for smooth edges

BG = (251, 241, 228)  # --background
FG = (42, 37, 34)  # --foreground
MUTED = (42, 37, 34, 140)
MARK = (246, 184, 176)  # --mark
ACCENT = (232, 102, 79)  # --accent


def font(size: int, weight: str) -> ImageFont.FreeTypeFont:
    f = ImageFont.truetype(FONT, size * SCALE)
    f.set_variation_by_name(weight)
    return f


def main() -> None:
    w, h = W * SCALE, H * SCALE
    img = Image.new("RGBA", (w, h), BG + (255,))
    draw = ImageDraw.Draw(img)

    # The real closed notch (song + CPU/RAM), hanging from the top edge.
    pill = Image.open(PILL).convert("RGBA")
    pw = int(760 * SCALE)
    ph = round(pill.height * pw / pill.width)
    pill = pill.resize((pw, ph), Image.LANCZOS)
    img.alpha_composite(pill, ((w - pw) // 2, 0))

    # Headline: "The super notch / for your Mac." with the marker behind "super notch".
    title = font(92, "Bold")
    line1_a, line1_b = "The ", "super notch"
    line2 = "for your Mac."
    y1 = 190 * SCALE
    a_w = draw.textlength(line1_a, font=title)
    b_w = draw.textlength(line1_b, font=title)
    x1 = (w - (a_w + b_w)) / 2
    asc, desc = title.getmetrics()
    mark_top = y1 + asc * 0.42
    mark_bottom = y1 + asc + desc * 0.15
    draw.rounded_rectangle(
        (x1 + a_w - 8 * SCALE, mark_top, x1 + a_w + b_w + 8 * SCALE, mark_bottom),
        radius=10 * SCALE,
        fill=MARK,
    )
    draw.text((x1, y1), line1_a, font=title, fill=FG)
    draw.text((x1 + a_w, y1), line1_b, font=title, fill=FG)
    y2 = y1 + 100 * SCALE
    draw.text(((w - draw.textlength(line2, font=title)) / 2, y2), line2, font=title, fill=FG)

    # Subline: what it is, in plain words.
    sub = font(30, "Medium")
    sub_text = "Free MacBook notch app: music, timers, notes, teleprompter, voice."
    ys = y2 + 132 * SCALE
    overlay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(overlay).text(
        ((w - draw.textlength(sub_text, font=sub)) / 2, ys), sub_text, font=sub, fill=MUTED
    )
    img.alpha_composite(overlay)

    # Footer: app icon + wordmark, and the facts.
    icon_size = 56 * SCALE
    icon = Image.open(ICON).convert("RGBA").resize((icon_size, icon_size), Image.LANCZOS)
    brand = font(34, "Bold")
    facts = font(24, "Semibold")
    facts_text = "macOS 14+  ·  MIT licensed"
    fy = h - 108 * SCALE
    gap = 16 * SCALE
    brand_w = draw.textlength("Majoor", font=brand)
    gx = 72 * SCALE
    img.alpha_composite(icon, (gx, fy))
    draw.text((gx + icon_size + gap, fy + icon_size / 2), "Majoor", font=brand, fill=FG, anchor="lm")
    fx = w - 72 * SCALE - draw.textlength(facts_text, font=facts)
    draw.text((fx, fy + icon_size / 2), facts_text, font=facts, fill=ACCENT, anchor="lm")

    img = img.resize((W, H), Image.LANCZOS).convert("RGB")
    img.save(OUT, optimize=True)
    print(f"wrote {OUT} ({OUT.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
