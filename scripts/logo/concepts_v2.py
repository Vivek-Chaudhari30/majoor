"""Three fresh Majoor icon concepts: Aurora, Eclipse, Ripple."""
import math, os, sys
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)

def squircle(x, y, size, n=5.0, steps=200):
    a = size / 2; cx = x + a; cy = y + a; pts = []
    for i in range(steps):
        t = 2 * math.pi * i / steps; c, s = math.cos(t), math.sin(t)
        pts.append(f"{cx + a * math.copysign(abs(c) ** (2 / n), c):.1f} {cy + a * math.copysign(abs(s) ** (2 / n), s):.1f}")
    return "M" + " L".join(pts) + "Z"

BODY = squircle(100, 100, 824)

def frame(defs, art, base="#000"):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
<defs>
  <clipPath id="body"><path d="{BODY}"/></clipPath>
  <filter id="shadow" x="-10%" y="-10%" width="120%" height="125%"><feDropShadow dx="0" dy="12" stdDeviation="14" flood-color="#0b1030" flood-opacity=".30"/></filter>
  {defs}
</defs>
<path d="{BODY}" fill="{base}" filter="url(#shadow)"/>
<g clip-path="url(#body)">{art}</g>
<path d="{BODY}" fill="none" stroke="#fff" stroke-opacity=".14" stroke-width="3" clip-path="url(#body)"/>
</svg>
'''

# ---------------------------------------------------------------- A: Aurora
def aurora():
    px, py, pw, ph = 207, 397, 610, 230
    pill = f'<rect x="{px}" y="{py}" width="{pw}" height="{ph}" rx="{ph/2}"/>'
    blobs = '''
      <rect x="150" y="350" width="760" height="330" fill="#2433B8"/>
      <ellipse cx="300" cy="470" rx="190" ry="140" fill="#35E4FF"/>
      <ellipse cx="500" cy="560" rx="220" ry="110" fill="#3C6BFF"/>
      <ellipse cx="690" cy="440" rx="190" ry="130" fill="#A05BFF"/>
      <ellipse cx="760" cy="600" rx="130" ry="90" fill="#FF6FB8"/>
      <ellipse cx="440" cy="420" rx="120" ry="60" fill="#B9F6FF"/>'''
    defs = f'''
  <radialGradient id="a-bg" cx=".5" cy=".42" r=".75"><stop offset="0" stop-color="#1A2052"/><stop offset=".55" stop-color="#0B0F2A"/><stop offset="1" stop-color="#05060F"/></radialGradient>
  <filter id="a-soft" x="-30%" y="-60%" width="160%" height="220%"><feGaussianBlur stdDeviation="46"/></filter>
  <filter id="a-bloom" x="-40%" y="-80%" width="180%" height="260%"><feGaussianBlur stdDeviation="70"/></filter>
  <clipPath id="a-pill">{pill}</clipPath>
  <linearGradient id="a-glass" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".42"/><stop offset=".7" stop-color="#fff" stop-opacity=".04"/><stop offset=".71" stop-color="#fff" stop-opacity="0"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></linearGradient>
  <linearGradient id="a-rim" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".85"/><stop offset=".5" stop-color="#fff" stop-opacity=".15"/><stop offset="1" stop-color="#fff" stop-opacity=".5"/></linearGradient>
  <radialGradient id="a-floor" cx=".5" cy="0" r=".6"><stop offset="0" stop-color="#5A7CFF" stop-opacity=".35"/><stop offset="1" stop-color="#5A7CFF" stop-opacity="0"/></radialGradient>'''
    art = f'''
  <rect width="1024" height="1024" fill="url(#a-bg)"/>
  <g filter="url(#a-bloom)" opacity=".75">{blobs}</g>
  <g clip-path="url(#a-pill)"><g filter="url(#a-soft)">{blobs}</g></g>
  <rect x="{px+18}" y="{py+12}" width="{pw-36}" height="{ph*0.5}" rx="{ph*0.25}" fill="url(#a-glass)"/>
  <rect x="{px}" y="{py}" width="{pw}" height="{ph}" rx="{ph/2}" fill="none" stroke="url(#a-rim)" stroke-width="4"/>
  <g fill="#fff" opacity=".92">{''.join(f'<rect x="{512 + dx - 9}" y="{512 - h/2}" width="18" height="{h}" rx="9"/>' for dx, h in [(-64, 44), (-32, 84), (0, 120), (32, 76), (64, 40)])}</g>'''
    return frame(defs, art, "#05060F")

# ---------------------------------------------------------------- B: Eclipse
def eclipse():
    px, py, pw, ph = 232, 402, 560, 210
    defs = f'''
  <linearGradient id="e-bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0E1230"/><stop offset=".6" stop-color="#090A1C"/><stop offset="1" stop-color="#05050C"/></linearGradient>
  <linearGradient id="e-corona" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#38E1FF"/><stop offset=".5" stop-color="#3D6BFF"/><stop offset="1" stop-color="#A65CFF"/></linearGradient>
  <filter id="e-b1" x="-50%" y="-100%" width="200%" height="300%"><feGaussianBlur stdDeviation="22"/></filter>
  <filter id="e-b2" x="-60%" y="-120%" width="220%" height="340%"><feGaussianBlur stdDeviation="70"/></filter>
  <filter id="e-b3" x="-100%" y="-100%" width="300%" height="300%"><feGaussianBlur stdDeviation="10"/></filter>
  <radialGradient id="e-flare" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#fff"/><stop offset=".25" stop-color="#E9FBFF" stop-opacity=".9"/><stop offset="1" stop-color="#9BE9FF" stop-opacity="0"/></radialGradient>
  <linearGradient id="e-rim" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8FF0FF"/><stop offset=".55" stop-color="#9DB4FF"/><stop offset="1" stop-color="#D3B3FF"/></linearGradient>'''
    r = ph / 2
    art = f'''
  <rect width="1024" height="1024" fill="url(#e-bg)"/>
  <rect x="{px-90}" y="{py-70}" width="{pw+180}" height="{ph+140}" rx="{r+70}" fill="url(#e-corona)" opacity=".7" filter="url(#e-b2)"/>
  <rect x="{px-26}" y="{py-20}" width="{pw+52}" height="{ph+40}" rx="{r+20}" fill="url(#e-corona)" opacity=".95" filter="url(#e-b1)"/>
  <rect x="{px}" y="{py}" width="{pw}" height="{ph}" rx="{r}" fill="#020207"/>
  <rect x="{px}" y="{py}" width="{pw}" height="{ph}" rx="{r}" fill="none" stroke="url(#e-rim)" stroke-width="3.5" opacity=".9"/>
  <circle cx="{px+pw-70}" cy="{py+ph-16}" r="56" fill="url(#e-flare)"/>
  <circle cx="{px+pw-70}" cy="{py+ph-16}" r="11" fill="#fff" filter="url(#e-b3)"/>
'''
    return frame(defs, art, "#05050C")

# ---------------------------------------------------------------- C: Ripple
def ripple():
    cx, top = 512, 100
    pw, ph = 330, 128
    rings = []
    cols = ["#35D6F5", "#3E86FF", "#6A6BFF", "#A35DFF"]
    for i, col in enumerate(cols):
        g = 120 * (i + 1)
        w, h = pw + 2 * g, ph + g
        op = 0.95 - i * 0.18
        sw = 26 - i * 4
        rings.append(f'<rect x="{cx - w/2:.0f}" y="{top - h/2 - 20:.0f}" width="{w:.0f}" height="{h + h/2 + 20:.0f}" rx="{(h + 20)/2 + h/4:.0f}" fill="none" stroke="{col}" stroke-opacity="{op:.2f}" stroke-width="{sw}"/>')
    defs = '''
  <linearGradient id="r-bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#E7ECF8"/></linearGradient>
  <radialGradient id="r-glow" cx=".5" cy="0" r=".8"><stop offset="0" stop-color="#7FD8FF" stop-opacity=".55"/><stop offset="1" stop-color="#7FD8FF" stop-opacity="0"/></radialGradient>
  <filter id="r-soft" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="1.2"/></filter>'''
    art = f'''
  <rect width="1024" height="1024" fill="url(#r-bg)"/>
  <rect width="1024" height="700" fill="url(#r-glow)"/>
  <g filter="url(#r-soft)">{"".join(rings)}</g>
  <path d="M{cx-pw/2-40} {top}C{cx-pw/2-10} {top} {cx-pw/2} {top+14} {cx-pw/2} {top+40}V{top+ph-56}A56 56 0 0 0 {cx-pw/2+56} {top+ph}H{cx+pw/2-56}A56 56 0 0 0 {cx+pw/2} {top+ph-56}V{top+40}C{cx+pw/2} {top+14} {cx+pw/2+10} {top} {cx+pw/2+40} {top}Z" fill="#0A0A0F"/>
  <circle cx="{cx+pw/2-52}" cy="{top+ph/2+6}" r="11" fill="#38E1FF"/>'''
    return frame(defs, art, "#E7ECF8")

for name, fn in [("aurora", aurora), ("eclipse", eclipse), ("ripple", ripple)]:
    open(os.path.join(OUT, f"{name}.svg"), "w").write(fn())
print("ok")

# ---------------------------------------------------------------- B2: Eclipse, refined (no flare)
PALETTES = {
    "eclipse-v2":        ("#38E1FF", "#3D6BFF", "#A65CFF", "#BFF6FF", "#C9D4FF", "#E2CCFF"),
    "eclipse-v2-dawn":   ("#FFB36B", "#FF5E8A", "#8B5CFF", "#FFE2C2", "#FFC2D4", "#D9C8FF"),
    "eclipse-v2-ice":    ("#9FF3FF", "#5AB8FF", "#3D6BFF", "#E9FDFF", "#CDEBFF", "#BFD0FF"),
}
def eclipse2(c1, c2, c3, p1, p2, p3):
    px, py, pw, ph = 222, 407, 580, 210
    r = ph / 2
    def cap(pad, extra=""):
        return f'<rect x="{px-pad}" y="{py-pad}" width="{pw+2*pad}" height="{ph+2*pad}" rx="{r+pad}" {extra}/>'
    defs = f'''
  <linearGradient id="v-bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#11153A"/><stop offset=".55" stop-color="#080920"/><stop offset="1" stop-color="#03030A"/></linearGradient>
  <radialGradient id="v-vig" cx=".5" cy=".5" r=".7"><stop offset=".55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".45"/></radialGradient>
  <linearGradient id="v-cor" x1="0" y1=".2" x2="1" y2=".8"><stop offset="0" stop-color="{c1}"/><stop offset=".5" stop-color="{c2}"/><stop offset="1" stop-color="{c3}"/></linearGradient>
  <linearGradient id="v-rim" x1="0" y1=".2" x2="1" y2=".8"><stop offset="0" stop-color="{p1}"/><stop offset=".5" stop-color="{p2}"/><stop offset="1" stop-color="{p3}"/></linearGradient>
  <linearGradient id="v-pill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000"/><stop offset="1" stop-color="#070818"/></linearGradient>
  <filter id="v-b90" x="-60%" y="-150%" width="220%" height="400%"><feGaussianBlur stdDeviation="95"/></filter>
  <filter id="v-b30" x="-40%" y="-90%" width="180%" height="280%"><feGaussianBlur stdDeviation="30"/></filter>
  <filter id="v-b8" x="-20%" y="-40%" width="140%" height="180%"><feGaussianBlur stdDeviation="8"/></filter>
  <filter id="v-b40" x="-60%" y="-200%" width="220%" height="500%"><feGaussianBlur stdDeviation="40"/></filter>'''
    art = f'''
  <rect width="1024" height="1024" fill="url(#v-bg)"/>
  {cap(110, 'fill="url(#v-cor)" opacity=".55" filter="url(#v-b90)"')}
  {cap(34, 'fill="url(#v-cor)" opacity=".95" filter="url(#v-b30)"')}
  {cap(7, 'fill="url(#v-rim)" filter="url(#v-b8)"')}
  <ellipse cx="512" cy="{py+ph+150}" rx="250" ry="26" fill="url(#v-cor)" opacity=".28" filter="url(#v-b40)"/>
  {cap(0, 'fill="url(#v-pill)"')}
  {cap(0, 'fill="none" stroke="url(#v-rim)" stroke-width="3" opacity=".95"')}
  <rect width="1024" height="1024" fill="url(#v-vig)"/>'''
    return frame(defs, art, "#03030A")

for name, pal in PALETTES.items():
    open(os.path.join(OUT, f"{name}.svg"), "w").write(eclipse2(*pal))
