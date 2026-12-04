"""Previews of the Nest without the engine (PIL, supersampled). The engine's film decides.

    python -B look.py sheet out.png [names...]       pieces on a grey ground
    python -B look.py page out.png W H [focus] [full] the page as the game lays it out"""
import sys, math, random, json
from PIL import Image, ImageDraw, ImageFont
import nest
from nest import *

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
DIMS = [(255, 241, 207), (168, 151, 122), (74, 62, 51), (43, 36, 31)]
_cache = {}


def layers_of(name):
    if name not in _cache:
        _cache[name] = build(name)
    return _cache[name]


def render(name, px, dim=0, ss=3):
    box, layers = layers_of(name)
    ss = 2 if box[2] * px > 900 else ss
    W, H = max(1, int(box[2] * px * ss)), max(1, int(box[3] * px * ss))
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    sc = px * ss
    for role, g in layers:
        col = COL[role]
        if dim and role in ('b', 'h', 'g'):
            col = DIMS[dim]
        if dim >= 2 and role in ('r', 'y'):
            col = COL['k'] if role == 'r' else DIMS[dim]
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
        im.paste(col + (255,), (0, 0), m)
    return im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)


def sheet(out, names):
    names = names or [n for n in ART if n != 'section']
    cells = []
    for n in names:
        box = ART[n][0]
        px = 200.0 / max(box[2], box[3])
        cells.append((n, render(n, px)))
    cols = 6
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * 210, rows * 228), (60, 52, 44))
    d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate(cells):
        x, y = (i % cols) * 210 + 5, (i // cols) * 228 + 5
        im.paste(c, (x, y), c)
        d.text((x, y + 208), n, fill=(255, 241, 207))
    im.save(out)


def paste(page, im, at, anchor, rot=0.0, flipx=False):
    if flipx:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
        anchor = (im.width - anchor[0], anchor[1])
    if rot:
        w0, h0 = im.size
        im2 = im.rotate(-rot, resample=Image.BICUBIC, expand=True)
        c = math.radians(rot)
        dx, dy = anchor[0] - w0 / 2, anchor[1] - h0 / 2
        nx = dx * math.cos(c) - dy * math.sin(c)
        ny = dx * math.sin(c) + dy * math.cos(c)
        anchor = (im2.width / 2 + nx, im2.height / 2 + ny)
        im = im2
    page.paste(im, (int(round(at[0] - anchor[0])), int(round(at[1] - anchor[1]))), im)


def page(out, Wpx=1920, Hpx=1080, focus=None, full=None):
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    pg = Image.new('RGB', (Wpx, Hpx), COL['k'])
    fx0 = half - FW            # frame's left edge on the page
    P = lambda x, y: ((x + half) * zoom, y * zoom)
    sec = render('section', zoom, 0, 2)
    paste(pg, sec, P(fx0, 0), (0, 0))
    ranks = {}
    if full == 'full':
        for s in SLOTS:
            ranks[s[0]] = 99
    elif full:
        ranks = json.loads(full)
    for s in SLOTS:
        uid, items = s[0], s[2]
        have = ranks.get(uid, 0)
        for it in items:
            name, x, y, sc, rot, fl, k = it[:7]
            if name in nest.FRAMES:
                name = nest.FRAMES[name][0][0]
            if uid == 'heap':
                st = 8 if full == 'full' else 4
                for nm in ['body%d' % st] + ['heap%d' % i for i in range(1, st + 1)]:
                    box = ART[nm][0]
                    im = render(nm, zoom * sc, 1)
                    paste(pg, im, P(fx0 + x, y), ((-box[0]) * zoom * sc + 50 * zoom * sc, (-box[1]) * zoom * sc + 50 * zoom * sc))
                continue
            dim = 1 if k < have else 3
            if uid == focus:
                dim = 0 if k < have else 2
            if k < 0:
                dim = 0 if uid in ('heap',) else 1
            box = ART[name][0]
            im = render(name, zoom * sc, dim)
            ax = (-box[0]) * zoom * sc + 50 * zoom * sc
            ay = (-box[1]) * zoom * sc + 50 * zoom * sc
            paste(pg, im, P(fx0 + x, y), (ax, ay), rot, fl)
    try:
        font = ImageFont.truetype('georgia.ttf', int(30 * zoom))
        small = ImageFont.truetype('georgia.ttf', int(18 * zoom))
    except Exception:
        font = small = None
    d = ImageDraw.Draw(pg)
    x0 = -half + 84
    d.text(P(x0, 120), '312', fill=COL['b'], font=font, anchor='ls')
    d.text(P(x0, 330), 'Starting Adults', fill=COL['b'], font=font, anchor='ls')
    d.text(P(x0, 362), 'One more Adult at the start', fill=COL['g'], font=small, anchor='ls')
    d.text(P(x0, 600), 'Play', fill=COL['g'], font=font, anchor='ls')
    d.text(P(x0, 650), 'Back', fill=COL['g'], font=font, anchor='ls')
    pg.save(out, quality=92)


SLOTS = getattr(nest, 'SLOTS', [])

if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
    elif what == 'page':
        a = sys.argv[3:]
        page(sys.argv[2], int(a[0]) if a else 1920, int(a[1]) if len(a) > 1 else 1080, a[2] if len(a) > 2 else None, a[3] if len(a) > 3 else None)
