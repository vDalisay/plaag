# Generator for docs/work/hud/design_3.html  ("Ink of the Chronicler")
# Emits a static, self-contained HTML page (CSS + inline SVG only).
import math, random

OUT = r"C:/Users/Home/Documents/plaag/docs/work/hud/design_3.html"
INK = "#1c130d"
RED = "#6f2117"
R = random.Random(1347)

def f(v):
    return f"{v:.1f}".rstrip("0").rstrip(".")

# ---------------------------------------------------------------- geometry
def catmull(pts, per=10):
    if len(pts) < 3:
        (x0, y0), (x1, y1) = pts
        n = max(2, int(math.hypot(x1 - x0, y1 - y0) / 3))
        return [(x0 + (x1 - x0) * i / (n - 1), y0 + (y1 - y0) * i / (n - 1)) for i in range(n)]
    P = [pts[0]] + pts + [pts[-1]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        seg = math.hypot(p2[0] - p1[0], p2[1] - p1[1])
        k = max(3, int(seg / 3))
        for j in range(k):
            t = j / k
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    out.append(pts[-1])
    return out

def noise_fn(amp=1.0):
    ph = [R.uniform(0, 6.28) for _ in range(3)]
    fr = [R.uniform(2, 4), R.uniform(6, 9), R.uniform(13, 19)]
    return lambda t: amp * (0.6 * math.sin(fr[0] * t + ph[0]) + 0.3 * math.sin(fr[1] * t + ph[1]) + 0.15 * math.sin(fr[2] * t + ph[2]))

def stroke(pts, w, taper=(0.15, 0.25), wob=0.18, minw=0.18, smooth=True, closed=False):
    """Tapered brush stroke along a polyline -> filled path d."""
    S = catmull(pts) if smooth else pts
    n = len(S)
    nz = noise_fn(wob)
    L, Rr = [], []
    for i, (x, y) in enumerate(S):
        t = i / (n - 1)
        a = 1.0
        if taper[0] > 0:
            a *= min(1.0, t / taper[0]) ** 0.55
        if taper[1] > 0:
            a *= min(1.0, (1 - t) / taper[1]) ** 0.55
        ww = w * max(minw, a) * (1 + nz(t * 6.28))
        i0, i1 = max(0, i - 1), min(n - 1, i + 1)
        dx, dy = S[i1][0] - S[i0][0], S[i1][1] - S[i0][1]
        d = math.hypot(dx, dy) or 1
        nx, ny = -dy / d, dx / d
        L.append((x + nx * ww / 2, y + ny * ww / 2))
        Rr.append((x - nx * ww / 2, y - ny * ww / 2))
    pts2 = L + Rr[::-1]
    return "M" + " L".join(f"{f(x)},{f(y)}" for x, y in pts2) + "Z"

def path(d, fill=INK, extra=""):
    return f'<path d="{d}" fill="{fill}" {extra}/>'

def line(x0, y0, x1, y1, w, taper=(0.15, 0.25), wob=0.18, fill=INK, bend=0.0, extra=""):
    mx, my = (x0 + x1) / 2, (y0 + y1) / 2
    dx, dy = x1 - x0, y1 - y0
    d = math.hypot(dx, dy) or 1
    mx += -dy / d * bend
    my += dx / d * bend
    return path(stroke([(x0, y0), (mx, my), (x1, y1)], w, taper, wob), fill, extra)

# ---------------------------------------------------------------- pieces
def brush_bar(x, y, w, h, frac, cells=0, hatch_empty=True):
    o = []
    fx = x + 2 + (w - 4) * frac
    # red fill, dry-brush ragged leading edge
    top = [(x + 1, y + 2 + R.uniform(-.4, .4))]
    for i in range(1, 12):
        top.append((x + 1 + (fx - x - 1) * i / 11, y + 2 + R.uniform(-.6, .6)))
    edge = []
    k = 7
    for i in range(k + 1):
        yy = y + 2 + (h - 4) * i / k
        edge.append((fx + R.uniform(-3.5, 3.5) + (2 if i % 2 else -1), yy))
    bot = []
    for i in range(11, 0, -1):
        bot.append((x + 1 + (fx - x - 1) * i / 11, y + h - 2 + R.uniform(-.6, .6)))
    bot.append((x + 1, y + h - 2))
    poly = top + edge + bot
    if frac > 0:
        o.append(f'<path d="M{" L".join(f"{f(a)},{f(b)}" for a, b in poly)}Z" fill="{RED}" filter="url(#dry)"/>')
        # a few dry-brush streaks overshooting the edge
        for i in range(3):
            yy = y + 4 + (h - 8) * (i + .5) / 3 + R.uniform(-1, 1)
            o.append(line(fx - 6, yy, fx + R.uniform(5, 10), yy + R.uniform(-.8, .8), 1.6, (0.0, 0.7), 0.2, RED, extra='opacity=".85"'))
    # empty cells: faint diagonal hatching (the lost part of the bar)
    if hatch_empty and frac < 1:
        hx = fx + 6
        while hx < x + w - 2:
            o.append(line(hx, y + h - 3, min(hx + h * .55, x + w - 2), y + 3, 1.1, (.2, .2), .2, INK, extra='opacity=".32"'))
            hx += 7
    # frame: overshooting brush lines, ragged ends
    o.append(line(x - 9, y + R.uniform(-.6, .6), x + w + 11, y + R.uniform(-.8, .8), 3.4, (.06, .1), .22, bend=R.uniform(-1, 1)))
    o.append(line(x - 6, y + h + R.uniform(-.6, .6), x + w + 8, y + h + R.uniform(-.8, .8), 4.0, (.05, .12), .22, bend=R.uniform(-1, 1)))
    o.append(line(x + R.uniform(-.5, .5), y - 5, x + R.uniform(0, 1.5), y + h + 6, 3.2, (.2, .3), .2))
    o.append(line(x + w + R.uniform(-.5, .5), y - 6, x + w + R.uniform(-1.5, .5), y + h + 5, 3.4, (.25, .2), .2))
    # bristle flicks at the right end of the frame lines
    for yy in (y - 1.5, y + 1.6, y + h + 1.8):
        o.append(line(x + w + 4, yy, x + w + R.uniform(14, 22), yy + R.uniform(-1.2, 1.2), 1.0, (0, .8), .1))
    for yy in (y + 1.2, y + h - 1.6):
        o.append(line(x - 2, yy, x - R.uniform(11, 16), yy + R.uniform(-1, 1), 0.9, (0, .8), .1))
    if cells:
        cw = w / cells
        for i in range(1, cells):
            cx = x + cw * i + R.uniform(-.6, .6)
            o.append(line(cx, y + 1, cx + R.uniform(-.8, .8), y + h - 1, 2.2, (.1, .1), .2))
    return "\n".join(o)

def ring(cx, cy, r, frac=1.0, w=3.6, start=-90, extra=""):
    pts = []
    span = 360 * frac + (14 if frac >= 1 else 0)
    n = max(8, int(span / 8))
    for i in range(n + 1):
        a = math.radians(start + span * i / n)
        rr = r + R.uniform(-.5, .5)
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return path(stroke(pts, w, (.08, .22), .35), INK, extra)

def tallies(x, y, h, filled, total, gap=9, group_gap=15):
    o = []
    cx = x
    marks = []
    for i in range(total):
        pos_in_group = i % 5
        if pos_in_group == 4:
            # diagonal strike over the previous four
            gx0 = marks[-4][0] - 5
            gx1 = marks[-1][0] + 5
            on = i < filled
            o.append(line(gx0, y + h * .78, gx1, y + h * .2, 2.6 if on else 1.5, (.1, .2), .2,
                          extra='' if on else 'opacity=".4"'))
            cx += group_gap
            continue
        on = i < filled
        sl = R.uniform(-1.5, 1.5)
        o.append(line(cx + sl, y + R.uniform(-1, 1), cx - sl * .5, y + h + R.uniform(-1, 1), 3.0 if on else 1.5,
                      (.15, .3), .2, extra='' if on else 'opacity=".4"'))
        marks.append((cx, on))
        cx += gap
    return "\n".join(o), cx

# ------------------------------------------------------------------ icons
def rat_icon(x, y, s=1.0, fill=INK):
    # side-on rat facing right, ~44x22 at s=1
    t = f'transform="translate({f(x)},{f(y)}) scale({s})"'
    body = ("M4,15 C5,9 11,5.5 18.5,5.2 C24,5 28.5,6.6 31.5,9.4 C33.5,10.6 36.5,11.9 39.5,13.1 "
            "C40.6,13.6 40.3,14.6 39.2,14.9 L33.5,16.2 C31,18.8 25,20.4 18,20.4 C12,20.4 6.5,19.2 4,15Z")
    o = [f'<g {t}>',
         path(body, fill),
         f'<circle cx="28.3" cy="7.6" r="3.1" fill="{fill}"/>',
         f'<circle cx="34.2" cy="12" r="1.05" fill="#cdb48c"/>',
         path(stroke([(5, 15.5), (-1, 16.5), (-7, 14.5), (-11, 10.5)], 2.6, (0, .9), .1), fill),
         path(stroke([(12, 19), (10.5, 23.5)], 2.2, (0, .5), .1), fill),
         path(stroke([(26, 19), (27.5, 23.5)], 2.2, (0, .5), .1), fill),
         '</g>']
    return "\n".join(o)

def drop_icon(x, y, s=1.0):
    t = f'transform="translate({f(x)},{f(y)}) scale({s})"'
    d = "M11,0.5 C12.6,7 20.5,12.5 20.5,20 C20.5,26 16.2,30 11,30 C5.8,30 1.5,26 1.5,20 C1.5,12.5 9.4,7 11,0.5Z"
    o = [f'<g {t}>', path(d, INK),
         path(stroke([(6.2, 17), (5.4, 21.5), (7.2, 25.5)], 1.7, (.2, .3), .1), "#cdb48c", 'opacity=".9"'),
         '</g>']
    return "\n".join(o)

def bone(x0, y0, x1, y1, w=3.6):
    o = [line(x0, y0, x1, y1, w, (0, 0), .12)]
    dx, dy = x1 - x0, y1 - y0
    d = math.hypot(dx, dy)
    nx, ny = -dy / d, dx / d
    for (px, py) in ((x0, y0), (x1, y1)):
        for sgn in (1, -1):
            o.append(f'<circle cx="{f(px + nx * 2.4 * sgn)}" cy="{f(py + ny * 2.4 * sgn)}" r="2.9" fill="{INK}"/>')
    return "\n".join(o)

def bones_icon(x, y, s=1.0):
    t = f'transform="translate({f(x)},{f(y)}) scale({s})"'
    return f'<g {t}>' + bone(4, 4, 24, 26) + bone(24, 4, 4, 26) + '</g>'

def candle_icon(x, y, frac, s=1.0):
    # stub of wax; full candle would be 56 tall, burnt to frac
    t = f'transform="translate({f(x)},{f(y)}) scale({s})"'
    full = 52
    hh = max(10, full * frac)
    top = 62 - hh
    o = [f'<g {t}>']
    # wax body outline (ink) with hatched shade on the right
    o.append(line(4, top + 1, 4.5, 63, 2.6, (.05, .05), .15))
    o.append(line(20, top + 2, 19.6, 63, 2.8, (.05, .05), .15))
    o.append(line(3.5, top + 1, 20.5, top + 2.5, 2.2, (.1, .1), .2, bend=-1.5))
    for i in range(4):
        yy = top + 6 + i * (hh - 10) / 3.2
        o.append(line(15.5, yy, 18.5, yy - 3, 1.0, (.2, .2), .2, extra='opacity=".6"'))
    # drips
    o.append(path(stroke([(7.5, top + 2), (7.2, top + 9), (7.8, top + 12)], 2.6, (0, .5), .2)))
    o.append(path(stroke([(13, top + 2.5), (13.2, top + 6)], 2.2, (0, .5), .2)))
    # dish
    o.append(line(-4, 63.5, 28, 63.5, 3.2, (.1, .1), .2, bend=1.5))
    o.append(path(stroke([(28, 63), (32, 60.5), (34.5, 62.5), (31.5, 65)], 1.6, (.1, .3), .1)))
    # wick + flame (outline only, no glow)
    o.append(line(12, top + 2, 12.5, top - 4, 1.6, (0, 0), .1))
    flame = f"M12.5,{f(top - 21)} C15,{f(top - 14)} 17.5,{f(top - 10)} 16,{f(top - 6)} C15,{f(top - 3.5)} 10,{f(top - 3.5)} 9,{f(top - 6)} C8,{f(top - 10)} 11,{f(top - 14)} 12.5,{f(top - 21)}Z"
    o.append(f'<path d="{flame}" fill="none" stroke="{INK}" stroke-width="1.6" stroke-linejoin="round"/>')
    o.append(f'<path d="M12.4,{f(top - 12)} C13.6,{f(top - 9)} 13.8,{f(top - 7)} 12.4,{f(top - 6)}" fill="none" stroke="{INK}" stroke-width="1.1" opacity=".7"/>')
    o.append('</g>')
    return "\n".join(o)

def surge_icon(cx, cy):
    o = []
    for i, (dx, sz, wv) in enumerate(((-14, 9, 3.2), (-3, 12, 3.8), (9, 15, 4.4))):
        x = cx + dx
        o.append(path(stroke([(x - sz * .55, cy - sz), (x + sz * .45, cy + R.uniform(-.5, .5)), (x - sz * .55, cy + sz)], wv, (.1, .25), .2, smooth=False)))
    return "\n".join(o)

def raid_icon(cx, cy, op=1.0):
    o = []
    for i in range(3):
        dx = (i - 1) * 8.5
        o.append(line(cx + dx - 7, cy + 14, cx + dx + 7, cy - 14, 3.6 - abs(i - 1) * .4, (.1, .55), .25, bend=2.5,
                      extra=f'opacity="{op}"'))
    return "\n".join(o)

def hide_icon(cx, cy):
    o = [path(stroke([(cx - 17, cy - 3), (cx - 8, cy + 5), (cx + 8, cy + 5), (cx + 17, cy - 3)], 3.6, (.12, .12), .2))]
    for dx, ddx in ((-11, -3.5), (-4, -1.2), (4, 1.2), (11, 3.5)):
        o.append(line(cx + dx, cy + 4 + (1 if abs(dx) < 5 else -1), cx + dx + ddx, cy + 12, 1.9, (.0, .5), .1))
    o.append(path(stroke([(cx - 14, cy - 9), (cx, cy - 13), (cx + 14, cy - 9)], 1.6, (.25, .25), .15), INK, 'opacity=".55"'))
    return "\n".join(o)

def house_fallen_icon(x, y):
    o = [f'<g transform="translate({x},{y})">']
    o.append(line(2, 30, 34, 30, 2.8, (.05, .05), .2))
    o.append(line(5, 30, 5.5, 15, 2.6, (.1, .1), .2))
    o.append(line(30, 30, 29.5, 17, 2.6, (.1, .1), .2))
    # roof broken: one side intact, the other collapsed
    o.append(line(2, 16, 17, 4, 2.8, (.1, .1), .2))
    o.append(line(17, 4, 25, 12, 2.6, (.1, .4), .2))
    o.append(line(22, 22, 34, 15, 2.4, (.1, .2), .2))
    o.append(line(9, 29, 26, 18, 1.4, (.1, .1), .2, extra='opacity=".7"'))
    o.append(line(11, 18, 24, 29, 1.4, (.1, .1), .2, extra='opacity=".7"'))
    o.append('</g>')
    return "\n".join(o)

def mouse_glyph(x, y):
    o = [f'<g transform="translate({x},{y})">',
         f'<path d="M6,0.8 C10.2,0.8 11.4,4 11.4,8 L11.4,12.5 C11.4,16.5 9.4,19.2 6,19.2 C2.6,19.2 0.6,16.5 0.6,12.5 L0.6,8 C0.6,4 1.8,0.8 6,0.8Z" fill="none" stroke="{INK}" stroke-width="1.5"/>',
         f'<path d="M6,0.8 C2.2,0.8 0.6,3.6 0.6,7.6 L6,7.6Z" fill="{INK}"/>',
         line(6, 1, 6, 7.6, 1.1, (0, 0), 0),
         line(0.6, 7.8, 11.4, 7.8, 1.1, (0, 0), 0),
         '</g>']
    return "\n".join(o)

def key_glyph(x, y, ch):
    # a hand-drawn keycap: four strokes, not a box
    o = [f'<g transform="translate({x},{y})">',
         line(-1, 0, 23, 0.5, 1.5, (.1, .1), .2),
         line(-0.5, 22.5, 23.5, 22, 1.9, (.1, .1), .2),
         line(0, -1, 0.5, 23.5, 1.5, (.1, .1), .2),
         line(22.5, -0.5, 22, 23.5, 1.9, (.1, .1), .2),
         f'<text x="11.3" y="17" class="key">{ch}</text>',
         '</g>']
    return "\n".join(o)

def underline(x0, x1, y, w=2.6):
    return line(x0, y, x1, y + R.uniform(-1, 1), w, (.06, .35), .25, bend=R.uniform(-1, 1))

# ------------------------------------------------------------------ layout
svg = []

# ---- Top-left: the Lead Rat and what it carries
TLX, TLY = 46, 40
svg.append('<g id="lead-rat" class="ink">')
svg.append(f'<text x="{TLX}" y="{TLY + 22}" class="label">Lead Rat</text>')
svg.append(f'<text x="{TLX + 326}" y="{TLY + 22}" class="label dim" text-anchor="end">6 of 8</text>')
svg.append(brush_bar(TLX + 2, TLY + 34, 320, 24, 6 / 8, cells=8))
# Colony
cy = TLY + 88
svg.append(rat_icon(TLX + 12, cy + 6, 1.18))
svg.append(f'<text x="{TLX + 72}" y="{cy + 34}" class="num big">511</text>')
svg.append(f'<text x="{TLX + 152}" y="{cy + 15}" class="label">Colony</text>')
svg.append(f'<text x="{TLX + 152}" y="{cy + 35}" class="note">+4 Pups</text>')
# Currencies
ky = cy + 62
svg.append(drop_icon(TLX + 16, ky - 2, 0.95))
svg.append(f'<text x="{TLX + 46}" y="{ky + 24}" class="num mid">11</text>')
svg.append(f'<text x="{TLX + 82}" y="{ky + 23}" class="label sm">Pestilence</text>')
svg.append(bones_icon(TLX + 196, ky - 1, 0.95))
svg.append(f'<text x="{TLX + 230}" y="{ky + 24}" class="num mid">13</text>')
svg.append(f'<text x="{TLX + 266}" y="{ky + 23}" class="label sm">Bones</text>')
svg.append('</g>')

# ---- Top-right: the chronicle entry for this Round
RX = 1874
svg.append('<g id="round" class="ink">')
svg.append(f'<text x="{RX}" y="74" class="title" text-anchor="end">The Market Square</text>')
svg.append(f'<text x="{RX}" y="100" class="note" text-anchor="end">in the Year 1347</text>')
svg.append(underline(RX - 250, RX + 6, 112, 2.4))
# Candle
svg.append(f'<text x="{RX}" y="166" class="num timer" text-anchor="end">0:53</text>')
svg.append(f'<text x="{RX - 112}" y="164" class="label sm" text-anchor="end">Candle</text>')
svg.append(candle_icon(RX - 226, 100, 53 / 120, 1.08))
# Outcry
oy = 196
tal, endx = tallies(RX - 196, oy, 24, 9, 12)
svg.append(f'<text x="{RX - 214}" y="{oy + 20}" class="label" text-anchor="end">Outcry</text>')
svg.append(tal)
svg.append(f'<text x="{RX}" y="{oy + 21}" class="num sm" text-anchor="end">9 / 12</text>')
# Vigilance
vy = 262
svg.append(f'<text x="{RX - 346}" y="{vy}" class="label" text-anchor="end">Vigilance</text>')
words = [("Calm", 0), ("Wary", 1), ("Alarmed", 0), ("Hunting", 0)]
svg.append(f'<text x="{RX}" y="{vy}" class="vig" text-anchor="end">'
           '<tspan class="faded">Calm</tspan>'
           '<tspan dx="14" class="on">Wary</tspan>'
           '<tspan dx="14" class="faded">Alarmed</tspan>'
           '<tspan dx="14" class="faded">Hunting</tspan></text>')
svg.append('</g>')

# ---- Right margin: transient notice
svg.append('<g id="notice" class="ink">')
svg.append(house_fallen_icon(RX - 212, 330))
svg.append(f'<text x="{RX}" y="356" class="notice" text-anchor="end">A house has fallen</text>')
svg.append(f'<g opacity=".8">{line(RX - 214, 372, RX + 4, 369, 1.7, (.5, .1), .2)}</g>')
svg.append('</g>')

# ---- Bottom-centre: the Exterminator
BX, BY, BW = 670, 828, 580
svg.append('<g id="exterminator" class="ink">')
svg.append(f'<text x="{BX}" y="{BY - 34}" class="label sm">Exterminator</text>')
svg.append(f'<text x="{BX}" y="{BY - 10}" class="boss">The Rat-catcher</text>')
svg.append(f'<text x="{BX + BW}" y="{BY - 10}" class="label" text-anchor="end">Infection <tspan class="numi">23%</tspan></text>')
svg.append(brush_bar(BX, BY, BW, 18, 0.23, cells=0))
svg.append('</g>')

# ---- Bottom-left: abilities
AY = 984
svg.append('<g id="abilities" class="ink">')
for i, (name, state) in enumerate((("Surge", "ready"), ("Raid", "cool"), ("Hide", "ready"))):
    cx = 92 + i * 118
    svg.append(f'<text x="{cx}" y="{AY - 50}" class="label sm" text-anchor="middle"{" opacity=.7" if state == "cool" else ""}>{name}</text>')
    if state == "cool":
        svg.append(ring(cx, AY, 36, 1.0, 1.6, extra='opacity=".3"'))
        svg.append(ring(cx, AY, 36, 0.40, 4.2))
        svg.append(raid_icon(cx, AY, .38))
    else:
        svg.append(ring(cx, AY, 36, 1.0, 3.8, start=R.uniform(-120, -60)))
        svg.append(surge_icon(cx + 2, AY) if name == "Surge" else hide_icon(cx, AY + 2))
    if name == "Surge":
        svg.append(f'<text x="{cx - 9}" y="{AY + 64}" class="prompt" text-anchor="end">hold</text>')
        svg.append(mouse_glyph(cx - 3, AY + 48))
    else:
        svg.append(key_glyph(cx - 11, AY + 47, "E"))
svg.append('</g>')

BODY = "\n".join(svg)

HTML = f'''<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<title>Plaag HUD 3 - Ink of the Chronicler</title>
<style>
  html, body {{ margin:0; padding:0; }}
  body {{ width:1920px; height:1080px; overflow:hidden; background:#bda07a url(frame_nohud.png) no-repeat 0 0; }}
  svg {{ position:absolute; left:0; top:0; }}
  svg.inklayer {{ mix-blend-mode:multiply; }}
  text {{ fill:{INK}; font-family:"Palatino Linotype", Palatino, Georgia, serif; filter:url(#inktext); }}
  .label {{ font-size:19px; font-variant:small-caps; letter-spacing:.07em; font-weight:700; }}
  .label.sm {{ font-size:17px; }}
  .dim {{ opacity:.78; font-weight:400; }}
  .note {{ font-size:19px; font-style:italic; }}
  .num {{ font-family:"Sitka Banner","Palatino Linotype",serif; font-weight:600; }}
  .big {{ font-size:46px; }}
  .mid {{ font-size:30px; }}
  .num.sm {{ font-size:24px; font-family:"Palatino Linotype",serif; font-weight:700; }}
  .numi {{ font-variant:normal; font-family:"Palatino Linotype",serif; font-size:21px; letter-spacing:0; }}
  .timer {{ font-size:58px; }}
  .title {{ font-family:"Sitka Banner","Palatino Linotype",serif; font-size:36px; font-weight:600; letter-spacing:.01em; }}
  .boss {{ font-family:"Sitka Banner","Palatino Linotype",serif; font-size:31px; font-weight:600; }}
  .vig {{ font-size:20px; font-variant:small-caps; letter-spacing:.06em; }}
  .vig .faded {{ opacity:.5; }}
  .vig .on {{ font-weight:700; text-decoration:underline; text-decoration-thickness:2px; text-underline-offset:5px; }}
  .notice {{ font-size:22px; font-style:italic; }}
  .prompt {{ font-size:17px; font-style:italic; }}
  .key {{ font-size:17px; font-weight:700; text-anchor:middle; filter:none; }}
</style></head>
<body>
<svg width="1920" height="1080" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <!-- inked edges: strokes wobble a little, never vector-clean -->
    <filter id="ink" x="-3%" y="-10%" width="106%" height="120%">
      <feTurbulence type="fractalNoise" baseFrequency="0.09" numOctaves="2" seed="7" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="2.0" xChannelSelector="R" yChannelSelector="G"/>
    </filter>
    <filter id="inktext" x="-2%" y="-10%" width="104%" height="120%">
      <feTurbulence type="fractalNoise" baseFrequency="0.7" numOctaves="1" seed="3" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="0.7" xChannelSelector="R" yChannelSelector="G"/>
    </filter>
    <!-- dry brush: streaky gaps in the red, dragged along the stroke -->
    <filter id="dry" x="-2%" y="-20%" width="104%" height="140%">
      <feTurbulence type="fractalNoise" baseFrequency="0.015 0.55" numOctaves="2" seed="11" result="t"/>
      <feColorMatrix in="t" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  4 0 0 0 -0.8" result="m"/>
      <feComposite in="SourceGraphic" in2="m" operator="in" result="c"/>
      <feTurbulence type="fractalNoise" baseFrequency="0.08" numOctaves="2" seed="5" result="n"/>
      <feDisplacementMap in="c" in2="n" scale="2.5" xChannelSelector="R" yChannelSelector="G"/>
    </filter>
    <filter id="halo" x="-5%" y="-5%" width="110%" height="110%">
      <feMorphology in="SourceAlpha" operator="dilate" radius="2" result="d"/>
      <feGaussianBlur in="d" stdDeviation="2.2" result="b"/>
      <feFlood flood-color="#cdb084" flood-opacity=".7"/>
      <feComposite in2="b" operator="in"/>
    </filter>
    <!-- the margin, scraped clean: lifts the dark vignette where the scribe writes -->
    <filter id="scrape" x="-30%" y="-30%" width="160%" height="160%">
      <feTurbulence type="fractalNoise" baseFrequency="0.011" numOctaves="3" seed="2" result="n"/>
      <feDisplacementMap in="SourceGraphic" in2="n" scale="70" xChannelSelector="R" yChannelSelector="G"/>
      <feGaussianBlur stdDeviation="22"/>
    </filter>
  </defs>
</svg>
<svg width="1920" height="1080" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg">
  <g id="scraped-margins" filter="url(#scrape)" fill="#d6b98c" opacity=".38">
    <ellipse cx="190" cy="140" rx="230" ry="150"/>
    <ellipse cx="1720" cy="170" rx="250" ry="160"/>
  </g>
  <g filter="url(#scrape)" fill="#d2b486" opacity=".52">
    <ellipse cx="205" cy="992" rx="245" ry="108"/>
  </g>
  <!-- knock-out: the page behind each ink mark is lifted a little so it reads over roofs and crowds -->
  <g filter="url(#halo)">
{BODY}
  </g>
</svg>
<svg class="inklayer" width="1920" height="1080" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg">
  <g filter="url(#ink)">
{BODY}
  </g>
</svg>
</body></html>
'''

with open(OUT, "w", encoding="utf-8") as fh:
    fh.write(HTML)
print("wrote", OUT, len(HTML))
