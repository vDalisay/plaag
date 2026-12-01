"""Draw the Rotting Marginalia manuscript in the margins of the supplied frame.

Writes design_6.html and src/design_6_boxes.json (the text and gauge boxes the
contrast audit measures). Every random choice is seeded, so a rerun is stable.
"""
import json
import math
import random
import numpy as np
from PIL import Image, ImageFont
from pathlib import Path

root = Path(__file__).resolve().parents[1]
rng = random.Random(1347)
ink, rust, gold, green, paper = '#30251c', '#743b31', '#b48f50', '#586047', '#d6bd91'
VELLUM = '#e4cca1'
# Four inks only. Labels are a brown gloss hand, names a darker book hand,
# live values the blackest ink, and carmine is spent on Infection alone.
LABEL, NAME, LIVE, CARMINE = '#4c3a2b', '#433328', '#15110d', '#5a0f0c'
svg = []
boxes = []

# ---------------------------------------------------------------- type
FONTS = 'C:/Windows/Fonts/'
_font_cache = {}

def _font(cls, size):
    key = (cls, size)
    if key not in _font_cache:
        if cls in ('lab', 'inf'):
            f = ImageFont.truetype(FONTS + 'palai.ttf', size)
        elif cls == 'val' or cls == 'infval':
            f = ImageFont.truetype(FONTS + 'SitkaVF.ttf', size)
            f.set_variation_by_axes([min(27, size), 600])
        else:
            f = ImageFont.truetype(FONTS + 'pala.ttf', size)
        _font_cache[key] = f
    return _font_cache[key]

SPACING = {'rub': 2.2}
PIGMENT = {'lab': LABEL, 'tier': LABEL, 'unit': LABEL, 'key': LABEL, 'rub': LABEL,
           'name': NAME, 'val': LIVE, 'inf': CARMINE, 'infval': CARMINE}

def cap_height(cls, size, value):
    # Values are set with lining figures in Chrome, so digits stand at cap height.
    if not (value[:1].isupper() or any(c.isdigit() for c in value)):
        return None
    return round(-_font(cls, size).getbbox('H', anchor='ls')[1], 1)

def text(x, y, value, size, cls, anchor='start', audit=None, live=False):
    """Set one run of type and register its box for the contrast audit."""
    f = _font(cls, size)
    width = f.getlength(value) + SPACING.get(cls, 0) * len(value)
    left = x - width if anchor == 'end' else x - width / 2 if anchor == 'middle' else x
    l, t, r, b = f.getbbox(value, anchor='ls')
    if audit is not False:
        boxes.append({'name': audit or value, 'rect': [round(left - 3), round(y + t - 4), round(left + width + 3), round(y + b + 4)],
                      'pigment': PIGMENT[cls], 'target': 4.5, 'live': live, 'cap': cap_height(cls, size, value)})
    return f'<text x="{x}" y="{y}" font-size="{size}" class="{cls}" text-anchor="{anchor}">{value}</text>'

def gauge_box(name, rect, pigment, target=3):
    boxes.append({'name': name, 'rect': list(rect), 'pigment': pigment, 'target': target, 'live': False, 'cap': None})

# ---------------------------------------------------------------- helpers
def path(d, fill='none', stroke='none', width=1, attrs=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" {attrs}/>'

def circle(x, y, r, fill, attrs=''):
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r:.2f}" fill="{fill}" {attrs}/>'

def at(x, y, content, transform=''):
    return f'<g transform="translate({x} {y}) {transform}">{content}</g>'

def glyph(name, x, y, transform=''):
    return at(x, y, f'<use href="#{name}"/>', transform)

def blob(x, y, r, stretch=1, n=24, lo=.72, hi=1.18, gen=None):
    gen = gen or rng
    pts = []
    for i in range(n):
        a = i * math.tau / n
        k = r * gen.uniform(lo, hi)
        pts.append(f'{x + stretch * k * math.cos(a):.1f},{y + k * math.sin(a):.1f}')
    return 'M' + ' '.join(pts) + 'Z'

leaf = path('M0 0Q-9 -1 -11 -14Q-6 -11 -5 -12L-7 -19Q2 -14 0 0Z', green, ink, 1) + path('M0 0Q-5 -8 -7 -12', stroke=gold)
flower = ''.join(at(0, 0, path('M0 0Q-6 -4 -3 -9Q0 -13 3 -9Q6 -4 0 0Z', '#746641', ink, .9), f'rotate({i*72})') for i in range(5)) + circle(0, 0, 3, gold) + circle(0, 0, 1.3, ink)
fly = path('M0 0Q-9 -12 -9 -5Q-9 -2 -1 1M1 0Q8 -10 8 -4Q7 0 1 1', paper, ink, 1) + path('M-3 -1L-5 0M3 -1L5 0M-2 2L-5 4M2 2L5 4', stroke=ink) + path('M0 -3C-4 -1 -2 6 0 7Q4 4 2 -1Z', ink) + circle(0, -3, 1.8, ink)
signs = [
    path('M-12 8Q0 3 8 -11L4 -1L11 -5Q7 6 -4 12L0 5Z', green, ink, 1.2) + path('M-12 2Q-4 -1 -1 -7M-9 -4L-3 -10', stroke=ink),
    path('M-11 -7Q-8 7 -4 10Q-4 0 -7 -8ZM-3 -9Q0 6 4 11Q3 -1 1 -11ZM5 -8Q9 4 12 6Q11 -3 9 -10Z', '#746641', ink, .9),
    path('M-13 0Q-5 -12 4 -8Q9 -5 13 0Q0 12 -13 0Z', paper, ink, 1.3) + path('M-12 0Q-1 5 12 0M-6 4L-8 8M0 5V9M6 4L8 7', stroke=ink, width=1.4)
]
husk = path('M0 0Q-7 -1 -10 -10L-6 -7L-7 -15L-3 -9L-2 -12Q2 -6 0 0Z', '#766a4f', ink, .9) + path('M0 0L-6 -9', stroke='#a69874', width=.7)

# Vellum fibre: an irregular tile large enough that its repeat never reads as a grid.
fibre_rng = random.Random(77)
fibre = ''
for _ in range(70):
    fx, fy = fibre_rng.uniform(0, 83), fibre_rng.uniform(0, 61)
    if fibre_rng.random() < .55:
        fibre += circle(fx, fy, fibre_rng.uniform(.3, .75), fibre_rng.choice(['#c9ad80', '#d3b98d', '#efdab2']))
    else:
        a = fibre_rng.uniform(-.5, .5)
        ln = fibre_rng.uniform(2, 6)
        fibre += path(f'M{fx:.1f} {fy:.1f}l{ln*math.cos(a):.1f} {ln*math.sin(a):.1f}', stroke=fibre_rng.choice(['#cfb385', '#edd8ae']), width=.6)

svg.append('<defs><g id="fly">' + fly + '</g><g id="leaf">' + leaf + '</g><g id="husk">' + husk + '</g><g id="flower">' + flower.replace(rust, '#ad9159') + '</g>'
           '<pattern id="grain" width="83" height="61" patternUnits="userSpaceOnUse">' + fibre + '</pattern></defs>')

# ---------------------------------------------------------------- border
# Each stretch is measured clockwise from the top left. Rot stops at 9/12.
edges = [(11, 11, 1898, 0), (1909, 11, 1058, 90), (1909, 1069, 1898, 180), (11, 1069, 1058, 270)]
outcry = 9

def crust(length, age_start, age_end):
    # Four scales of seeded noise break the skin of the page into fungal colonies.
    # Trace the hard pigment thresholds as horizontal runs for portable inline SVG.
    h = 74
    w = length + 12
    noise = np.zeros((h, w))
    for scale, weight in [(72, .49), (25, .28), (8, .16), (2, .13)]:
        tile = np.random.default_rng(rng.getrandbits(32)).integers(0, 256, (h // scale + 2, w // scale + 2), dtype=np.uint8)
        noise += np.asarray(Image.fromarray(tile).resize((w, h), Image.Resampling.BICUBIC)) / 255 * weight
    age = np.linspace(age_start, age_end, w)
    depth = np.arange(h)[:, None]
    field = noise - np.maximum(0, depth - 8) / (51 + 63 * age) + .17 * age
    pigments = np.digitize(field, [.27, .36, .44, .53, .60, .69, .78])
    layers = []
    for value, (colour, opacity) in enumerate([
            ('#65482d', .54), ('#55402d', .83), ('#392d22', .98), ('#303127', 1),
            ('#555845', 1), ('#7a8069', 1), ('#868d76', 1)], 1):
        runs = []
        for y, row in enumerate(pigments == value):
            spans = np.flatnonzero(np.diff(row.astype(int), prepend=0, append=0))
            runs.extend(f'M{l-11} {y-11}h{r-l}' for l, r in zip(spans[::2], spans[1::2]))
        layers.append(path(''.join(runs), stroke=colour, width=1.04, attrs=f'opacity="{opacity}"'))
    for _ in range(length // 4):
        x = rng.randrange(w)
        y = rng.randrange(8, 53)
        if pigments[y, x] >= 3:
            layers.append(circle(x - 11, y - 11, rng.uniform(.4, 1.35), rng.choice(['#2c3025', '#9a9d82', '#66533a'])))
    return ''.join(layers)

# Division positions along each stretch, fixed first so the rule's own holes keep clear of them.
place_rng = random.Random(5)
stations = [[round(length * (k + .5) / 3 + place_rng.uniform(-14, 14)) for k in range(3)] for _, _, length, _ in edges]

for n, (x, y, length, angle) in enumerate(edges):
    dead = 3 * n < outcry
    rule = path(f'M0 0H{length}M0 4H{length}', stroke=ink, width=.95) + path(f'M0 2H{length}', stroke='#96804d' if dead else gold, width=2)
    holes = ''
    tunnels = ''
    pos = 6
    while pos < length - 28:
        age = 1 - (n + pos / length) / 3
        span = rng.randint(30, 64)
        height = rng.randint(8, 19)
        rule += at(pos, 3, path(f'M0 0q12 -2 23 {height-4}t{span-23} {-height+4}', stroke='#514a34', width=1.5) + glyph('husk' if dead else 'leaf', 23, height - 2, 'rotate(127) scale(.8)'))
        if not dead:
            rule += glyph('flower', pos + 26, height + 1, 'scale(.44)')
        near = any(pos - 16 < d < pos + span + 12 for d in stations[n])
        if dead and rng.random() < .54 + .43 * age and not near:
            gap = span * rng.uniform(.36, .86)
            holes += path(f'M{pos} -10l3 9 -4 3 6 5 -7 8v22h{gap:.1f}V9l3 -4 -6 -3 4 -12Z', 'black')
            for _ in range(rng.randint(1, 4)):
                fx = pos + rng.uniform(1, gap)
                fy = rng.uniform(-2, 8)
                tunnels += path(f'M{fx:.1f} {fy:.1f}l-1 2 4 -1 1 -2Z', '#a18a55')
            cy = rng.uniform(-6, 20)
            for k in range(rng.randint(1, 4)):
                cx = pos + k * 6 + rng.uniform(-2, 2)
                cy += rng.uniform(-3, 3)
                radius = rng.uniform(2, 5.1)
                tunnels += path(blob(cx, cy, radius, rng.uniform(.85, 1.6)), '#28231d', '#a7906c', .95)
                if k == 0 and rng.random() < .30:
                    tunnels += at(cx, cy, path('M-3 -1Q2 -6 7 -4T14 -7L17 -6Q14 -1 9 -2T0 3Z', '#29251c', '#a7906c', .85))
                tunnels += path(blob(cx - .5, cy - .5, radius * .64, 1.25), '#171913')
        pos += span
    if n == 3:
        # The rat's teeth are already in the first clean stretch: a gnawed notch in the gilt.
        for gx, gr in [(84, 4.2), (90, 3.4), (79, 2.6), (95, 2.2)]:
            holes += circle(gx, 2, gr, 'black')
    scar = crust(length, 1 - n / 3, 1 - (n + 1) / 3) if dead else ''
    svg.append(at(x, y, f'<defs><mask id="decay{n}" maskUnits="userSpaceOnUse" x="-25" y="-35" width="{length+50}" height="95"><rect x="-25" y="-35" width="{length+50}" height="95" fill="white"/>{holes}</mask></defs>' + scar + f'<g mask="url(#decay{n})">{rule}</g>' + tunnels, f'rotate({angle})'))

# Twelve gilt bezants mark the Outcry. The clean three still shine with penwork;
# the nine eaten ones rot in sequence, freshest at the front, oldest a bare hole.
station_rng = random.Random(9)

def bezant(index):
    g = station_rng
    out = ''
    rot = g.uniform(-25, 25)
    r = g.uniform(6.2, 7.2)
    if index >= outcry:
        # Living gilt with a pen-flourish of hairline tendrils into the margin.
        for side in (-1, 1):
            out += path(f'M{side*r:.1f} 0q{side*5} {-6-g.uniform(0,3):.1f} {side*12} {-4+g.uniform(-2,2):.1f}', stroke=ink, width=.8)
            out += at(side * 12, -4, path('M0 0Q-3 -4 0 -7Q3 -4 0 0Z', green, ink, .7), f'rotate({side*55})')
        out += circle(0, 0, r, '#c69b46', 'stroke="#2a2017" stroke-width="1.3"')
        out += path(f'M{-r*.55:.1f} {-r*.35:.1f}Q{-r*.1:.1f} {-r*.75:.1f} {r*.45:.1f} {-r*.5:.1f}', stroke='#f1d48c', width=1.3)
        return at(0, 0, out, f'rotate({rot:.0f})')
    age = (outcry - 1 - index) / (outcry - 1)  # 0 at the rot front, 1 at the first division eaten
    if age < .3:
        # Freshly struck: tarnished gilt, one bite, mould pinheads on the gold.
        out += circle(0, 0, r, '#9c7f3e', 'stroke="#2a2017" stroke-width="1.3"')
        out += path(blob(r * .9, -r * .2, r * .62, 1, 12, .7, 1.2, g), '#1d1a14', '#c9b083', 2.2)
        for _ in range(5):
            a = g.uniform(0, math.tau)
            out += circle(math.cos(a) * r * .5, math.sin(a) * r * .5, g.uniform(.6, 1.2), g.choice(['#4c5240', '#8b9178']))
    elif age < .65:
        # Cracked and half eaten; what gilt survives is brown.
        out += path(blob(0, 0, r, 1, 14, .8, 1.1, g), '#6f5c31', '#2a2017', 1.3)
        out += path(f'M{-r:.1f} {g.uniform(-2,2):.1f}l{r*.6:.1f} 1 {r*.4:.1f} -2 {r*.5:.1f} 2', stroke='#2a2017', width=.9)
        out += path(blob(r * .35, r * .15, r * .85, g.uniform(1, 1.35), 11, .6, 1.3, g), '#171612', '#cdb488', 2.2)
        for _ in range(6):
            a = g.uniform(0, math.tau)
            out += circle(math.cos(a) * r * 1.05, math.sin(a) * r * 1.05, g.uniform(.7, 1.5), g.choice(['#555845', '#868d76', '#303127']))
    else:
        # Gone: a ragged cavity rimmed with raw torn fibre, a fleck of gold in the crumbs.
        # Older losses are larger and have run into neighbouring wormholes.
        size = r * (1 + .45 * age) * g.uniform(.85, 1.1)
        parts = [(0, 0, size)] + [(g.choice([-1, 1]) * size * g.uniform(.9, 1.4), g.uniform(-3, 3), size * g.uniform(.35, .6)) for _ in range(g.randint(1, 2))]
        for px, py, pr in parts:
            shape = blob(px, py, pr, g.uniform(1, 1.4), 13, .72, 1.18, g)
            out += path(shape, '#141310', '#cdb488', 2.1)
            # Loose fibres where the vellum tore.
            for _ in range(4):
                fa = g.uniform(0, math.tau)
                fx, fy = px + math.cos(fa) * pr * 1.1, py + math.sin(fa) * pr * 1.1
                out += path(f'M{fx:.1f} {fy:.1f}l{math.cos(fa)*2.6:.1f} {math.sin(fa)*2.6:.1f}', stroke='#cdb488', width=.9)
        for _ in range(4):
            # Crumbs of gilt and mould lie outside the hole, never inside it.
            ca = g.uniform(0, math.tau)
            out += circle(math.cos(ca) * size * 1.8, math.sin(ca) * size * 1.8, g.uniform(.6, 1.3), g.choice(['#9c7f3e', '#868d76', '#555845']))
    return at(0, 0, out, f'rotate({rot:.0f})')

for n, (x, y, length, angle) in enumerate(edges):
    for k in range(3):
        idx = n * 3 + k
        d = stations[n][k]
        svg.append(at(x, y, at(d, 2, bezant(idx)), f'rotate({angle})'))
        # Screen position of the division for the audit.
        rad = math.radians(angle)
        cx, cy = x + math.cos(rad) * d - math.sin(rad) * 2, y + math.sin(rad) * d + math.cos(rad) * 2
        gauge_box(f'Border division {idx+1}', (round(cx - 11), round(cy - 11), round(cx + 12), round(cy + 12)),
                  '#2a2017' if idx >= outcry else ['#1d1a14', '#171612', '#141310'][((outcry - 1 - idx) / (outcry - 1) >= .3) + ((outcry - 1 - idx) / (outcry - 1) >= .65)])

# ---------------------------------------------------------------- the rat at the rot front
# A rat braced in the corner forces its teeth into the base of the last clean vine.
rat = path('M28 34C4 48 -22 45 -33 32S-53 20 -63 26Q-49 14 -34 26C-16 45 4 41 22 30Z', '#957c5b', ink, 1.2)
rat += path('M15 34C9 26 15 12 27 7Q41 -3 56 4Q68 6 76 12L87 12L93 16L86 24L72 25L60 32L49 32L46 43L35 48L29 48L35 44L29 45L39 40L38 33Q30 42 17 39L10 47L-1 48L6 44L0 45L10 40Z', '#81775b', ink, 1.8)
rat += path('M34 14Q50 11 47 23Q44 32 37 34M61 14Q68 17 70 23L73 29L86 30L80 34L69 33L62 26M73 11Q70 2 78 4Q83 6 80 13', stroke=ink, width=1.7)
for i in range(80):
    u = rng.uniform(-1, 1); v = rng.uniform(-1, 1)
    if u * u + v * v < 1:
        rat += path(f'M{45+27*u:.1f} {21+11*v:.1f}l-5 2', stroke=rng.choice([ink, '#baa777']), width=.9)
rat += path('M80 10L85 6L87 12L96 8L92 16L102 18L92 20L94 26L84 23L79 28L82 19Z', ink) + path('M80 10L82 0L91 -2L87 5L98 1L96 8L88 14Z', paper, ink, 1.2)
rat += path('M18 29Q15 16 28 12Q42 8 40 22Q39 28 32 32M22 33Q30 36 36 29M76 13Q69 0 74 -1Q80 -4 82 8L81 13Z', '#96846c', ink, 1.3) + path('M76 3Q79 4 79 9', stroke=ink)
crumbs = ''.join(path(blob(rng.uniform(-6, 8), rng.uniform(-4, 22), rng.uniform(.9, 1.8), 1, 8), rng.choice(['#b48f50', '#586047', '#30251c'])) for _ in range(9))

for x, y, a in [(559, 29, 25), (570, 20, -42), (549, 17, 68), (580, 29, -22), (1905, 640, 100), (1172, 1062, 200)]:
    svg.append(glyph('fly', x, y, f'rotate({a}) scale(.68)'))

# A snail's empty, fractured whorl crumbles into the top margin.
shell = path('M-25 7Q-12 6 -10 1C-11 -18 13 -24 20 -8Q24 1 17 7L22 11Q12 15 3 12L-17 13L-28 11L-34 7L-29 8L-35 2Z', '#a99c77', ink, 1.5)
shell += path('M-8 3Q-9 -12 5 -14Q18 -15 18 -4Q18 6 8 6Q0 6 0 -2Q1 -10 9 -9Q15 -7 11 -2Q8 1 6 -3M-25 9L-17 10M13 -14L10 -10L13 -8L9 -4', stroke=ink, width=1.5)
loss = ''.join(path(blob(rng.uniform(1, 23), rng.uniform(-12, 15), rng.uniform(.8, 3.8)), 'black') for _ in range(68))
svg.append(at(611, 15, '<defs><mask id="shell" x="-40" y="-25" width="70" height="50" maskUnits="userSpaceOnUse"><rect x="-40" y="-25" width="70" height="50" fill="white"/>' + loss + '</mask></defs><g mask="url(#shell)">' + shell + '</g>', 'rotate(165) scale(.81)'))

# ---------------------------------------------------------------- glosses on rotting vellum
def torn(corners, gen, step=6, amp=1.3):
    """A torn outline through the given corners with a fibrous, wandering edge."""
    pts = []
    for (x0, y0), (x1, y1) in zip(corners, corners[1:] + corners[:1]):
        length = math.hypot(x1 - x0, y1 - y0)
        nx, ny = (y1 - y0) / length, -(x1 - x0) / length
        steps = max(2, int(length / step))
        walk = 0
        for i in range(steps):
            t = i / steps
            walk = walk * .6 + gen.uniform(-amp, amp)
            pts.append((x0 + (x1 - x0) * t + nx * walk, y0 + (y1 - y0) * t + ny * walk))
    return 'M' + ' '.join(f'{px:.1f},{py:.1f}' for px, py in pts) + 'Z'

def slip(uid, corners, seed, *, bites=(), holes=(), galleries=(), mould=(), foxing=40, tides=(), keep=()):
    """A torn vellum slip pasted into the margin, aged to match its stretch of border.

    bites: (x, y, r, n) scalloped rat bites; holes: (x, y, r) wormholes;
    galleries: lists of points for a bookworm's tunnel; mould: (x, y, spread, count)
    colonies creeping in from the rotten border; tides: (x, y, rx, ry) water stains;
    keep: rectangles that must stay clean because type sits there.
    """
    g = random.Random(seed)
    outline = torn(corners, g)
    xs = [c[0] for c in corners]; ys = [c[1] for c in corners]
    bx, by, bw, bh = min(xs) - 20, min(ys) - 20, max(xs) - min(xs) + 40, max(ys) - min(ys) + 40

    def clear(x, y, pad):
        return not any(l - pad < x < r + pad and t - pad < y < b + pad for l, t, r, b in keep)

    cut, rims = '', ''
    for x, y, r, n in bites:
        for i in range(n):
            a = g.uniform(0, math.tau)
            cx, cy, cr = x + math.cos(a) * r * .55, y + math.sin(a) * r * .55, r * g.uniform(.45, .7)
            cut += circle(cx, cy, cr, 'black')
            rims += circle(cx, cy, cr + .3, 'none', 'stroke="#5d4a32" stroke-width="2.4"')
    for x, y, r in holes:
        shape = blob(x, y, r, g.uniform(.9, 1.4), 12, .75, 1.2, g)
        cut += path(shape, 'black')
        rims += path(shape, 'none', '#6a5436', 2.2)
    for pts in galleries:
        d = 'M' + ' '.join(f'{px},{py}' for px, py in pts)
        rims += path(d, 'none', '#9c7f57', 5.4, 'stroke-linecap="round" stroke-linejoin="round"')
        cut += path(d, 'none', 'black', 2.4, 'stroke-linecap="round" stroke-linejoin="round"')
    stain = ''
    for x, y, rx, ry in tides:
        shape = blob(x, y, rx, ry / rx if False else 1, 20, .85, 1.12, g)
        stain += f'<g transform="translate({x} {y}) scale(1 {ry/rx:.2f}) translate({-x} {-y})">' + path(shape, '#d8bd8f', '#ad8d5f', 1, 'opacity=".75"') + '</g>'
    for _ in range(foxing):
        x, y = g.uniform(bx + 22, bx + bw - 22), g.uniform(by + 22, by + bh - 22)
        r = g.uniform(.6, 2.8)
        if r > 1.2 and not clear(x, y, 2):
            r = g.uniform(.5, .9)
        stain += circle(x, y, r * 1.8, '#d6b98a', 'opacity=".6"') + circle(x, y, r, g.choice(['#b99364', '#a8804f', '#c4a06e']), 'opacity=".8"')
    spores = ''
    for x, y, spread, count in mould:
        for _ in range(count):
            a = g.uniform(0, math.tau)
            d = abs(g.gauss(0, spread))
            px, py = x + math.cos(a) * d, y + math.sin(a) * d
            if not clear(px, py, 3):
                continue
            k = g.random()
            spores += circle(px, py, g.uniform(.8, 2.4) * (1.7 if d < spread * .5 else 1),
                             '#303127' if k < .3 else '#555845' if k < .65 else '#868d76')
    # Grime gathers along the torn edge: a hard-edged toned band, never a blur.
    body = (path(outline, VELLUM) + path(outline, 'url(#grain)') + path(outline, 'none', '#c9ab7b', 9, 'opacity=".5"') + stain + spores)
    clip = f'<clipPath id="c{uid}"><path d="{outline}"/></clipPath>'
    mask = (f'<mask id="m{uid}" maskUnits="userSpaceOnUse" x="{bx}" y="{by}" width="{bw}" height="{bh}">'
            f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" fill="white"/>{cut}</mask>')
    return (f'<defs>{clip}{mask}</defs><g mask="url(#m{uid})"><g clip-path="url(#c{uid})">{body}{rims}</g>'
            + path(outline, 'none', '#4b3e2e', 1.5) + '</g>')

# Top left: under the oldest rot. Bitten at both right corners, tunnelled, mouldering in from the top.
TL_KEEP = [(46, 40, 372, 100), (46, 108, 448, 136), (46, 148, 490, 180)]
svg.append(slip('tl', [(34, 32), (436, 28), (444, 140), (500, 138), (497, 196), (36, 199)], 61,
                bites=[(430, 36, 18, 7), (494, 191, 14, 5)],
                holes=[(463, 188, 3.4), (40, 113, 3.1), (394, 47, 3.6), (66, 191, 2.9), (230, 192, 2.6)],
                galleries=[[(170, 34), (176, 37), (185, 35), (192, 38), (203, 37), (209, 34)], [(474, 143), (479, 146), (486, 144)]],
                mould=[(250, 29, 13, 90), (330, 30, 9, 50), (120, 29, 8, 40), (440, 72, 8, 36), (37, 60, 7, 26)],
                foxing=70, tides=[(40, 196, 34, 26), (446, 32, 26, 18)], keep=TL_KEEP))
# Top right: under the third and fourth divisions. Bitten into its upper right corner, mould on two edges.
TR_KEEP = [(1532, 36, 1878, 76), (1532, 88, 1878, 118), (1532, 124, 1878, 152), (1532, 156, 1878, 184)]
svg.append(slip('tr', [(1514, 50), (1584, 46), (1590, 26), (1882, 22), (1886, 194), (1516, 192)], 62,
                bites=[(1878, 30, 17, 7), (1886, 150, 10, 3), (1519, 189, 11, 4)],
                holes=[(1527, 66, 3.3), (1882, 121, 3.2), (1600, 189, 2.9), (1700, 190, 2.4)],
                galleries=[[(1600, 31), (1608, 34), (1616, 31), (1628, 34)], [(1882, 58), (1884, 64), (1881, 70), (1884, 78)]],
                mould=[(1700, 22, 12, 70), (1886, 96, 9, 50), (1820, 23, 9, 40), (1592, 30, 6, 20)],
                foxing=60, tides=[(1884, 194, 30, 22)], keep=TR_KEEP))
# Bottom left: next to the clean vine. Only foxing and a single nick.
BL_KEEP = [(76, 962, 486, 1050)]
svg.append(slip('bl', [(58, 954), (494, 948), (498, 1052), (60, 1058)], 63,
                bites=[(497, 950, 6, 2)], holes=[], galleries=[], mould=[],
                foxing=26, tides=[], keep=BL_KEEP))

# The bitten initial: an illuminated versal set into the line "The Market Square".
bites = ''.join(circle(x, y, r, 'black') for x, y, r in [(50, 52, 6), (54, 44, 4), (45, 56, 4), (43, 47, 2), (4, 15, 2.4), (52, 33, 1.6)])
initial = path('M0 0H56V58H0Z', '#474e38', ink, 1.5) + path('M3 3H53V55H3Z', stroke=gold)
initial += path('M5 18Q15 16 11 7Q5 3 6 9Q8 13 11 8M37 52Q41 41 49 44M4 52L9 49', stroke=gold, width=1.4)
initial += '<text x="28" y="46" font-size="47" class="initial" text-anchor="middle">M</text>'
svg.append(at(92, 42, '<defs><mask id="initial"><rect width="58" height="60" fill="white"/>' + bites + '</mask></defs><g mask="url(#initial)">' + initial + '</g>'))
boxes.append({'name': 'Bitten M', 'rect': [102, 50, 140, 92], 'pigment': '#ffe9ba', 'target': 3, 'live': False, 'cap': 32.4})
svg.extend([
    text(50, 88, 'The', 23, 'lab'),
    text(152, 88, 'arket Square', 36, 'name', audit='Market Square lettering'),
    text(50, 128, 'Outcry', 23, 'lab'),
    text(132, 128, '9 / 12', 27, 'val', live=True),
    text(432, 128, 'YEAR 1347', 22, 'rub', 'end', audit='Year 1347'),
    text(50, 170, 'Vigilance', 23, 'lab'),
    text(150, 170, 'Calm', 23, 'tier'),
    text(218, 170, 'Wary', 25, 'val', live=True),
    text(290, 170, 'Alarmed', 23, 'tier'),
    text(394, 170, 'Hunting', 23, 'tier'),
    path('M217 177q28 2 57 -1', stroke='#2a2017', width=2),
])
gauge_box('Wary underline', (214, 173, 278, 182), '#2a2017')

wax = path('M-3 -10Q-9 -16 0 -25Q-1 -20 2 -17Q5 -12 0 -10Z', gold, ink, 1.1) + path('M-1 -7L0 -12', stroke=ink) + path('M-5 -7Q0 -10 5 -7V11H-5Z', paper, ink, 1.5) + path('M-4 -5Q-1 -7 -2 -1T2 0L3 -5M-10 12Q0 9 10 12Q6 17 0 17Q-7 16 -10 12Z', gold, ink, 1)
svg.append(at(1606, 58, wax))
svg.extend([
    text(1626, 66, 'Candle', 23, 'lab'),
    text(1800, 72, '0:53', 46, 'val', 'end', live=True),
    text(1874, 66, '/ 2:00', 23, 'unit', 'end'),
    text(1536, 111, 'Lead Rat', 23, 'lab'),
    text(1874, 111, '6 / 8', 26, 'val', 'end', live=True),
])
for i in range(8):
    cx = 1652 + i * 20
    if i < 6:
        diamond = path('M0 -8.5L8 0L0 8.5L-8 0Z', LIVE, LIVE, 1.2)
        gauge_box(f'Health point {i+1}', (cx - 10, 93, cx + 10, 114), LIVE)
    else:
        # A lost point is a bitten-out socket: the outline stays, the middle is gnawed away.
        diamond = path('M0 -8.5L8 0L0 8.5L-8 0Z', 'none', '#3a2d21', 1.6) + path('M-3 -2Q0 -6 3 -2Q6 2 2 4Q-2 6 -4 2Z', 'none', '#3a2d21', 1.1)
        gauge_box(f'Health point {i+1} (lost)', (cx - 10, 93, cx + 10, 114), '#3a2d21')
    svg.append(at(cx, 103, diamond))
svg.extend([
    text(1536, 147, 'Colony', 23, 'lab'),
    text(1628, 147, '511', 26, 'val', live=True),
    text(1666, 147, 'Adults', 23, 'unit'),
    text(1816, 147, '+4', 26, 'val', 'end', live=True),
    text(1874, 147, 'Pups', 23, 'unit', 'end'),
    text(1536, 179, 'Pestilence', 23, 'lab'),
    text(1642, 179, '11', 26, 'val', live=True),
    text(1752, 179, 'Bones', 23, 'lab'),
    text(1874, 179, '13', 26, 'val', 'end', live=True),
])

for x, i, name, prompt in [(76, 0, 'Surge', 'Hold Left Mouse'), (262, 1, 'Raid', 'E'), (382, 2, 'Hide', 'E')]:
    seal = path('M-16 0Q-16 -15 -3 -17Q13 -19 17 -4Q20 11 5 16Q-11 20 -16 5Z', paper, ink, 1.4) + path('M-13 0Q-13 -13 -1 -14Q11 -15 14 -5', stroke=gold) + at(0, 0, signs[i], 'scale(.84)')
    svg.append(at(x + 13, 982, seal))
    svg.append(text(x + 36, 991, name, 27, 'name'))
    if prompt == 'E':
        # A key, ruled by hand like a box in the margin of an account roll.
        svg.append(path(f'M{x-1} 1000l25 -.6 .5 25 -25.4 .4Z', '#ead6ae', LABEL, 1.3))
        svg.append(text(x + 11.5, 1020.5, 'E', 22, 'key', 'middle', audit=f'{name} prompt'))
    else:
        svg.append(text(x, 1020, prompt, 23, 'lab', audit=f'{name} prompt'))
    svg.append(text(x, 1046, '40%' if i == 1 else 'Ready', 25, 'val', audit=f'{name} state', live=True))
    if i == 1:
        svg.append(path(f'M{x+57} 1033h43v7h-43Z', VELLUM, ink, 1.8) + path(f'M{x+57} 1033h17.2v7h-17.2Z', ink))
        gauge_box('Raid fill', (x + 58, 1030, x + 73, 1043), ink)
        gauge_box('Raid track', (x + 75, 1030, x + 102, 1043), ink)

# The rat sits in front of the clean vine and the edge of the abilities slip.
svg.append(at(22, 992, crumbs))
svg.append(at(19, 1072, rat, 'rotate(-92) scale(.9)'))

# ---------------------------------------------------------------- the Exterminator's scroll
boss_g = random.Random(23)
boss = path('M9 29L-16 27L-8 47L-20 62L34 64L39 35Z', '#ae946e', ink, 1.3) + path('M9 29L34 39L31 57L10 48Z', '#79694e', ink, 1.3)
scroll = 'M9 9Q109 -3 222 7T420 7L417 68Q323 79 218 67T9 70Q14 39 9 9Z'
boss_cut = ''.join(circle(x, y, r, 'black') for x, y, r in [(418, 66, 6), (412, 71, 5), (421, 59, 4), (404, 73, 3.5)])
boss_cut += path(blob(118, 66, 2.2, 1.3, 12, .75, 1.2, boss_g), 'black')
boss_rims = ''.join(circle(x, y, r + .3, 'none', 'stroke="#5d4a32" stroke-width="2.4"') for x, y, r in [(418, 66, 6), (412, 71, 5), (421, 59, 4), (404, 73, 3.5)])
boss_spots = ''
for _ in range(44):
    x, y = boss_g.uniform(14, 412), boss_g.uniform(10, 68)
    r = boss_g.uniform(.5, 2.2)
    if 24 < x < 400 and 12 < y < 62:
        r = min(r, .8)
    boss_spots += circle(x, y, r * 1.7, '#d4b685', 'opacity=".55"') + circle(x, y, r, boss_g.choice(['#b99364', '#a8804f']), 'opacity=".8"')
for _ in range(26):
    a = boss_g.uniform(0, math.tau); d = abs(boss_g.gauss(0, 7))
    px, py = 300 + math.cos(a) * d * 2.2, 72 + math.sin(a) * d * .6
    boss_spots += circle(px, py, boss_g.uniform(.6, 1.8), boss_g.choice(['#303127', '#555845', '#868d76']))
boss += (f'<defs><clipPath id="cboss"><path d="{scroll}"/></clipPath><mask id="mboss" maskUnits="userSpaceOnUse" x="-30" y="-10" width="480" height="100">'
         f'<rect x="-30" y="-10" width="480" height="100" fill="white"/>{boss_cut}</mask></defs>'
         f'<g mask="url(#mboss)"><g clip-path="url(#cboss)">' + path(scroll, VELLUM) + path(scroll, 'url(#grain)') + boss_spots + boss_rims + '</g>'
         + path(scroll, 'none', ink, 1.6) + path('M16 14Q109 4 221 13T416 13M14 64Q106 53 220 62T414 63', stroke='#76623f', width=1) + '</g>')
svg.append(at(1457, 971, boss))
BX, BY = 1457, 971
svg.extend([
    text(BX + 28, BY + 30, 'Exterminator', 23, 'lab'),
    text(BX + 28, BY + 58, 'The Rat-catcher', 27, 'name'),
    text(BX + 312, BY + 38, 'Infection', 23, 'inf', 'end'),
    text(BX + 394, BY + 38, '23%', 27, 'infval', 'end', live=True),
    path(f'M{BX+241} {BY+47}h153v7H{BX+241}Z', '#ead6ae', ink, 1.8) + path(f'M{BX+241} {BY+47}h35.2v7H{BX+241}Z', CARMINE),
])
gauge_box('Infection fill', (BX + 242, BY + 44, BX + 274, BY + 57), CARMINE)
gauge_box('Infection track', (BX + 280, BY + 44, BX + 396, BY + 57), ink)

css = ("html,body{margin:0;width:1920px;height:1080px;overflow:hidden}"
       "#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat 0 0}#stress:target{transform:scaleY(-1)}"
       "svg{position:relative;display:block}"
       "text{font-family:'Palatino Linotype',Palatino,serif}"
       f".lab{{font-style:italic;fill:{LABEL}}}"
       f".tier,.unit,.key{{fill:{LABEL}}}"
       f".name{{fill:{NAME};stroke:{NAME};stroke-width:.45px}}"
       f".rub{{fill:{LABEL};letter-spacing:2.2px}}"
       f".val,.infval{{font-family:'Sitka Display','Palatino Linotype',serif;font-weight:600;font-variant-numeric:lining-nums;fill:{LIVE}}}"
       f".inf{{font-style:italic;fill:{CARMINE}}}.infval{{fill:{CARMINE}}}"
       ".initial{fill:#ffe9ba}")
(root / 'design_6.html').write_text('<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag - Rotting Marginalia</title><style>' + css + '</style><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="Rotting Marginalia, in-Round HUD">' + ''.join(svg) + '</svg></body></html>', encoding='utf-8')
(root / 'src' / 'design_6_boxes.json').write_text(json.dumps(boxes, indent=1), encoding='utf-8')
