"""Previews of the title without the engine (TITLE2). PIL, supersampled; the constants
are read from scripts/ui/menus/title_page.gd so the layout is the game's.

    python -B look_title2.py title out.png [W H] [turn] [hiss]   the title as laid out
    python -B look_title2.py pieces out.png px name...           pieces on the moon and on the black
The engine's film decides; this is for cutting."""
import os, re, sys, math, random
from PIL import Image, ImageDraw, ImageFont
import numpy as np
import menus
from collections import namedtuple
from menus import *

HERE = os.path.dirname(os.path.abspath(__file__))
PAGE_GD = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'menus', 'title_page.gd'))
COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
DIMS = [(255, 241, 207), (168, 151, 122), (74, 62, 51), (43, 36, 31)]
_cache = {}


def consts():
    """title_page.gd's constants, evaluated (Vector2 as tuples)."""
    src = open(PAGE_GD, encoding='utf-8').read().split('\n')
    env = {'Vector2': namedtuple('Vector2', 'x y'), 'true': True, 'false': False}
    out = {}
    i = 0
    while i < len(src):
        m = re.match(r'^const (\w+)\s*:?=\s*(.*)$', src[i])
        if m:
            name, expr = m.groups()
            while expr.count('[') > expr.count(']') or expr.count('(') > expr.count(')'):
                i += 1
                expr += ' ' + src[i].strip()
            expr = re.sub(r'#.*$', '', expr)
            if not expr.startswith('preload'):
                try:
                    out[name] = eval(expr, env, out)
                except Exception:
                    pass
        i += 1
    return out


def render(name, px, dim=0, ss=3):
    if name not in _cache:
        _cache[name] = build(name)
    box, layers = _cache[name]
    W, H = max(1, int(box[2] * px * ss)), max(1, int(box[3] * px * ss))
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    sc = px * ss
    for role, g in layers:
        col = COL[role]
        if dim and role in ('b', 'h', 'g'):
            col = DIMS[dim]
        if dim >= 2 and role == 'r':
            col = COL['k']
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
        im.paste(col + (255,), (0, 0), m)
    return im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)


class Page:
    def __init__(self, Wpx, Hpx):
        self.zoom = Hpx / 720.0
        self.half = 360.0 * Wpx / Hpx
        self.im = Image.new('RGB', (Wpx, Hpx), COL['k'])

    def P(self, x, y):
        return ((x + self.half) * self.zoom, y * self.zoom)

    def put(self, name, at, rot=0.0, sx=1.0, sy=1.0, off=(0.0, 0.0), dim=0):
        """As draw_set_transform(at, rot, (sx, sy)) then draw_texture_rect(box moved by off):
        the piece's point (0, 0) + off lands on `at`, turned by rot (radians)."""
        box = ART[name][0]
        im = render(name, self.zoom * abs(sx), dim)
        if sx < 0:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        # where the piece's origin sits in the image
        ox = (0 - box[0] + off[0]) * self.zoom * abs(sx)
        if sx < 0:
            ox = im.width - ox
        oy = (0 - box[1] + off[1]) * self.zoom * abs(sy)
        if rot:
            w0, h0 = im.size
            im = im.rotate(-math.degrees(rot), resample=Image.BICUBIC, expand=True, center=(ox, oy))
            c = math.radians(-math.degrees(rot))
            dx, dy = ox - w0 / 2, oy - h0 / 2
            nx = dx * math.cos(c) + dy * math.sin(c)
            ny = -dx * math.sin(c) + dy * math.cos(c)
            ox, oy = im.width / 2 + nx, im.height / 2 + ny
        px, py = self.P(*at)
        self.im.paste(im, (int(round(px - ox)), int(round(py - oy))), im)

    def poly(self, pts, col):
        ImageDraw.Draw(self.im).polygon([self.P(x, y) for x, y in pts], fill=col)


def title(out, Wpx=1920, Hpx=1080, turn=0, hiss=False, rats=900):
    C = consts()
    pg = Page(Wpx, Hpx)
    half = pg.half
    cx = 184 + (half - 640) * (.55 if half >= 640 else -.5)
    peak = (cx + C['PEAK_DX'], C['PEAK_Y'])
    px_ = peak[0]
    ridge = [(-half - 60 + (px_ + half + 60) * u, y) for u, y in C['LEFT']] + [(px_ + (half + 60 - px_) * u, y) for u, y in C['RIGHT']]

    def ridge_y(x):
        for i in range(len(ridge) - 1):
            a, b = ridge[i], ridge[i + 1]
            if a[0] <= x <= b[0]:
                t = (x - a[0]) / max(.001, b[0] - a[0])
                return a[1] + (b[1] - a[1]) * (0.5 - 0.5 * math.cos(math.pi * t))
        return ridge[-1][1] if x > 0 else ridge[0][1]
    pg.put('moon', (cx - 200 * C['MOON_SCALE'], C['MOON_Y'] - 200 * C['MOON_SCALE']), sx=C['MOON_SCALE'], sy=C['MOON_SCALE'])
    sx = C['CITY_S']
    pg.put('city', (cx + C['STEEPLE'].x - (C['CITY_CX']-302)*sx, C['STEEPLE'].y), sx=sx, sy=sx, dim=1)
    # bells, at rest (no swing, no rope)
    for bx, by, ph, face in C['BELLS']:
        pivot = (cx + bx, by)
        pg.put('bell', pivot, 0.0, C['BELL_S'] * face, C['BELL_S'])
    foot = (cx + C['TREE_DX'], ridge_y(cx + C['TREE_DX']) + 14)
    pg.put('tree', foot)
    rope = (foot[0] + C['TREE_ROPE'][0], foot[1] + C['TREE_ROPE'][1])
    pg.put('king', rope, 0.0, C['KING_S'], C['KING_S'])
    for i, p in enumerate(C['PERCHES']):
        at = (foot[0] + p[0], foot[1] + p[1])
        s = p[2] * C['CROW_S']
        flip = (p[4] if len(p) > 4 else i % 3 == 1)
        piece_ = 'crow_perch%d' % (int(p[3]) if len(p) > 3 else 0)
        pg.put(piece_, at, 0.0, -s if flip else s, s, off=(0, 26))
    for c in C['CIRCLING']:
        a = math.tau * (0 + int(c[5] * 40)) / c[4]
        at = (cx + c[0] + math.cos(a) * c[2], c[1] + math.sin(a) * c[3])
        a2 = math.tau * (2 + int(c[5] * 40)) / c[4]
        ah = (cx + c[0] + math.cos(a2) * c[2], c[1] + math.sin(a2) * c[3])
        heading = math.atan2(ah[1] - at[1], ah[0] - at[0])
        pg.put('raven0', at, 0, -c[6] if ah[0] > at[0] else c[6], c[6])
    # the hill
    pts = [(x, ridge_y(x) + 6) for x in np.arange(-half - 60, half + 64, 24)] + [(half + 64, 900), (-half - 60, 900)]
    pg.poly(pts, COL['k'])
    rng = random.Random(4)
    placed = []
    tries = 0
    while len(placed) < rats and tries < rats * 30:
        tries += 1
        x = rng.uniform(-half - 30, half + 30)
        top = ridge_y(x)
        y = rng.uniform(top - 4, 560)
        t = clip((y - C['PEAK_Y']) / (770 - C['PEAK_Y']))
        s = 0.13 + 0.42 * t ** 1.5
        if any(abs(r[0] - x) < 12 * (s + r[2]) and abs(r[1] - y) < 5.6 * (s + r[2]) for r in placed[-300:]):
            continue
        placed.append((x, y, s))
    placed.sort(key=lambda r: r[1])
    for x, y, s in placed:
        under = y - ridge_y(x)
        d = 3 if rng.random() < .8 else 2
        if under < 12:
            d = 1 if abs(x - peak[0]) > 188 * 1.3 * .8 else 2
        right = x < peak[0]
        slope = math.atan2(ridge_y(x + 10) - ridge_y(x - 10), 20)
        rot = slope * .8 + math.radians(rng.uniform(-14, 14) - (12 if right else -12))
        pg.put('climb%d' % rng.randrange(4), (x, y), rot, s if right else -s, s, off=(50, 50), dim=d)
    # the Lead Rat
    sys.path.insert(0,os.path.join(HERE,'../../../../../menus/telling/src'))
    import telling
    for part, (box, f, dest) in telling.ART.items():
        if dest == 'lean':
            ART[part] = (box,f,False)
    lead = 'lean_%d%s' % (turn, 'h' if hiss else '')
    feet = (peak[0], max(ridge_y(peak[0]-41), ridge_y(peak[0]+55)) + C["SEAT"])
    LF = C['LEAD_FEET']
    # draw_texture_rect(Rect2(bb.position - LEAD_FEET, bb.size)): the piece's LEAD_FEET at feet
    pg.put('lean_tail0', feet, 0.0, -C['LEAD_S'], C['LEAD_S'], off=(LF[0], LF[1]))
    pg.put(lead, feet, 0.0, -C['LEAD_S'], C['LEAD_S'], off=(LF[0], LF[1]))
    try:
        font = ImageFont.truetype('georgia.ttf', int(30 * pg.zoom))
        big = ImageFont.truetype('georgia.ttf', int(58 * pg.zoom))
        dr = ImageDraw.Draw(pg.im)
        x0 = -half + 84
        dr.text(pg.P(x0, 227), 'Black Death', fill=COL['b'], font=big, anchor='ls')
        dr.text(pg.P(x0, 260), 'Rise of the Rat King', fill=COL['b'], font=font, anchor='ls')
        for i, t in enumerate(['Play', 'Settings', 'Quit']):
            dr.text(pg.P(x0, 336 + i * 50), t, fill=COL['b'] if i == turn else COL['g'], font=font, anchor='ls')
    except Exception:
        pass
    pg.im.save(out)


def pieces(out, px, names):
    cells = []
    for n in names:
        im = render(n, px)
        for bg in [(238, 228, 205), COL['k']]:
            c = Image.new('RGB', (im.width + 20, im.height + 20), bg)
            c.paste(im, (10, 10), im)
            cells.append(c)
    W = sum(c.width for c in cells[:2])
    rows = [cells[i:i + 2] for i in range(0, len(cells), 2)]
    H = sum(max(c.height for c in r) for r in rows)
    sheet = Image.new('RGB', (max(sum(c.width for c in r) for r in rows), H), (90, 80, 66))
    y = 0
    for r in rows:
        x = 0
        for c in r:
            sheet.paste(c, (x, y))
            x += c.width
        y += max(c.height for c in r)
    sheet.save(out)


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'title':
        a = sys.argv[3:]
        title(sys.argv[2], int(a[0]) if a else 1920, int(a[1]) if len(a) > 1 else 1080, int(a[2]) if len(a) > 2 else 0, len(a) > 3 and a[3] == 'h')
    elif what == 'pieces':
        pieces(sys.argv[2], float(sys.argv[3]), sys.argv[4:])
