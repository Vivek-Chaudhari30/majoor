"""Generate the Majoor logo set (app icon, wordmark, glyph, lockup) as SVG."""
import math, os, sys

OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)

INK = "#1F1E1C"; PAPER = "#ECEBE8"; CORAL = "#E2664B"

def squircle(x, y, size, n=5.0, steps=180):
    a = size / 2; cx = x + a; cy = y + a; pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps
        c, s = math.cos(t), math.sin(t)
        px = cx + a * math.copysign(abs(c) ** (2 / n), c)
        py = cy + a * math.copysign(abs(s) ** (2 / n), s)
        pts.append(f"{px:.2f} {py:.2f}")
    return "M" + " L".join(pts) + "Z"

# --- Notch M, in body-local units (body = 824 x 824) -------------------------
def notch_path(ox=0.0, oy=0.0, k=1.0):
    def P(x, y): return f"{ox + x * k:.2f} {oy + y * k:.2f}"
    r = 58 * k  # leg bottoms are full semicircles
    return " ".join([
        "M", P(140, -2), "H", f"{ox + 684 * k:.2f}",
        "C", P(632, -2), P(602, 26), P(602, 80),     # right flare
        "V", f"{oy + 406 * k:.2f}",
        "A", f"{r:.2f} {r:.2f} 0 0 1", P(486, 406),  # right leg bottom
        "V", f"{oy + 168 * k:.2f}",
        "L", P(428, 304), "Q", P(412, 332), P(396, 304),  # M valley
        "L", P(338, 168),
        "V", f"{oy + 406 * k:.2f}",
        "A", f"{r:.2f} {r:.2f} 0 0 1", P(222, 406),  # left leg bottom
        "V", f"{oy + 80 * k:.2f}",
        "C", P(222, 26), P(192, -2), P(140, -2), "Z",
    ])

def icon_svg(full_bleed=False):
    if full_bleed:
        size, ox, k = 1024, 0, 1024 / 824
        body = squircle(0, 0, 1024)
        shadow = ""
    else:
        size, ox, k = 1024, 100, 1.0
        body = squircle(100, 100, 824)
        shadow = 'filter="url(#shadow)"'
    oy = ox
    dot_cx, dot_cy, dot_r = ox + 412 * k, oy + 610 * k, 40 * k
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#6A665F"/><stop offset=".45" stop-color="#34322E"/><stop offset="1" stop-color="#171614"/>
    </linearGradient>
    <radialGradient id="sheen" cx=".5" cy="0" r=".9">
      <stop offset="0" stop-color="#fff" stop-opacity=".16"/><stop offset=".6" stop-color="#fff" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="notch" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#000"/><stop offset="1" stop-color="#0B0B0B"/>
    </linearGradient>
    <radialGradient id="glow" cx=".5" cy=".5" r=".5">
      <stop offset="0" stop-color="{CORAL}" stop-opacity=".38"/><stop offset=".45" stop-color="{CORAL}" stop-opacity=".1"/><stop offset="1" stop-color="{CORAL}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="dot" cx=".38" cy=".32" r=".75">
      <stop offset="0" stop-color="#F59A82"/><stop offset=".6" stop-color="{CORAL}"/><stop offset="1" stop-color="#C9523A"/>
    </radialGradient>
    <clipPath id="body"><path d="{body}"/></clipPath>
    <clipPath id="notchclip"><path d="{notch_path(ox, oy, k)}"/></clipPath>
    <filter id="shadow" x="-10%" y="-10%" width="120%" height="125%">
      <feDropShadow dx="0" dy="12" stdDeviation="14" flood-color="#000" flood-opacity=".32"/>
    </filter>
  </defs>
  <path d="{body}" fill="#171614" {shadow}/>
  <g clip-path="url(#body)">
    <rect width="1024" height="1024" fill="url(#bg)"/>
    <rect width="1024" height="1024" fill="url(#sheen)"/>
    <circle cx="{dot_cx:.1f}" cy="{dot_cy:.1f}" r="{dot_r * 4.2:.1f}" fill="url(#glow)"/>
    <path d="{notch_path(ox, oy, k)}" fill="url(#notch)"/>
    <path d="{notch_path(ox, oy, k)}" fill="none" stroke="#fff" stroke-opacity=".10" stroke-width="{5 * k:.1f}" clip-path="url(#notchclip)"/>
    <circle cx="{dot_cx:.1f}" cy="{dot_cy:.1f}" r="{dot_r:.1f}" fill="url(#dot)"/>
  </g>
  <path d="{body}" fill="none" stroke="#fff" stroke-opacity=".08" stroke-width="2" clip-path="url(#body)"/>
</svg>
'''

# --- Wordmark: custom geometric lowercase, stroke 24, the "oo" is the notch ---
W = 24
WORD_VIEW = "0 22 716 260"

def wordmark_body(ink, dot=CORAL, live=False, pill="#000"):
    stroke = f'fill="none" stroke="{ink}" stroke-width="{W}" stroke-linecap="round" stroke-linejoin="round"'
    pill_inner = ""
    if live:
        bars = [(450, 30), (474, 58), (498, 40), (522, 70), (546, 34)]
        pill_inner = f'<rect x="382" y="88" width="216" height="124" rx="62" fill="{pill}"/>' + "".join(
            f'<rect x="{x - 6}" y="{150 - h / 2}" width="12" height="{h}" rx="6" fill="{CORAL}"/>' for x, h in bars)
    return f'''<g {stroke}>
    <path d="M12 200V130A30 30 0 0 1 72 130V200M72 130A30 30 0 0 1 132 130V200"/>
    <circle cx="236" cy="150" r="50"/>
    <path d="M286 100V200"/>
    <path d="M340 100V228A34 34 0 0 1 306 262"/>
    <circle cx="444" cy="150" r="50"/>
    <circle cx="536" cy="150" r="50"/>
    <path d="M640 200V145A45 45 0 0 1 685 100H692"/>
  </g>
  <circle cx="340" cy="52" r="17" fill="{dot}"/>
  {pill_inner}'''

def wordmark_svg(ink, dot=CORAL, live=False, bg=None, pill="#000"):
    bgrect = f'<rect x="0" y="22" width="716" height="260" fill="{bg}"/>' if bg else ""
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="716" height="260" viewBox="{WORD_VIEW}">
  {bgrect}{wordmark_body(ink, dot, live, pill)}
</svg>
'''

# --- Notch glyph: the icon's silhouette as a single line ----------------------
GLYPH = ("M4 12H40C52 12 58 18 58 30V70A15 15 0 0 0 88 70V54L100 66L112 54V70"
         "A15 15 0 0 0 142 70V30C142 18 148 12 160 12H196")

def glyph_svg(ink):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100" viewBox="0 0 200 100">
  <path d="{GLYPH}" fill="none" stroke="{ink}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
'''

# --- Lockup: icon + wordmark + tagline ----------------------------------------
def lockup_svg(ink, sub, bg):
    icon = icon_svg(full_bleed=False)
    inner = icon.split(">", 1)[1].rsplit("</svg>", 1)[0]
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="600" viewBox="0 0 1600 600">
  <rect width="1600" height="600" fill="{bg}"/>
  <svg x="80" y="110" width="380" height="360" viewBox="0 0 1024 1024">{inner}</svg>
  <svg x="520" y="96" width="960" height="349" viewBox="{WORD_VIEW}">{wordmark_body(ink)}</svg>
  <text x="534" y="540" font-family="Geist, 'SF Pro Text', 'Helvetica Neue', Helvetica, sans-serif" font-size="40" fill="{sub}" letter-spacing=".5">the super notch for your Mac</text>
</svg>
'''

files = {
    "icon.svg": icon_svg(False),
    "icon-full-bleed.svg": icon_svg(True),
    "wordmark-dark-ink.svg": wordmark_svg(INK),
    "wordmark-light-ink.svg": wordmark_svg(PAPER),
    "wordmark-mono-black.svg": wordmark_svg("#000000", dot="#000000"),
    "wordmark-live.svg": wordmark_svg(INK, live=True),
    "wordmark-live-on-notch.svg": wordmark_svg(PAPER, live=True, pill="#2A2926"),
    "glyph-dark.svg": glyph_svg(INK),
    "glyph-light.svg": glyph_svg(PAPER),
    "lockup-light.svg": lockup_svg(INK, "#6A6864", "#F3F3F1"),
    "lockup-dark.svg": lockup_svg(PAPER, "#9B9995", "#121211"),
}
for name, body in files.items():
    with open(os.path.join(OUT, name), "w") as f:
        f.write(body)
print("\n".join(files))
