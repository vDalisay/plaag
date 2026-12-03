"""Preview: marks over a street, at 1440p size and large."""
import os, re
from PIL import Image, ImageDraw
from kit import *
COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31)}
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = open(os.path.join(HERE, '../../../../../../../scripts/ui/woodcut.gd'), encoding='utf8').read()
GLYPHS = {m[0]: (float(m[1]), m[2]) for m in re.findall(r'"(.)": \[([\d.]+), "(M[^"]+)"\]', SRC)}


def flat(d):
    """SVG path (M L Q V-less) to rings."""
    tok = re.findall(r'[MLQZ]|-?\d*\.?\d+', d)
    rings, cur, cmd, i = [], [], 'M', 0
    while i < len(tok):
        if tok[i] in 'MLQZ':
            cmd = tok[i]
            i += 1
            if cmd == 'Z':
                rings.append(cur)
                cur = []
                continue
        if cmd == 'Q':
            x1, y1, x, y = map(float, tok[i:i + 4])
            i += 4
            p = cur[-1]
            for k in range(1, 9):
                t = k / 8
                cur.append(((1-t)**2*p[0] + 2*t*(1-t)*x1 + t*t*x, (1-t)**2*p[1] + 2*t*(1-t)*y1 + t*t*y))
        else:
            x, y = float(tok[i]), float(tok[i + 1])
            i += 2
            if cmd == 'M' and cur:
                rings.append(cur)
                cur = []
            cur.append((x, y))
    if cur:
        rings.append(cur)
    return [r for r in rings if len(r) > 2]


def glyph(ch):
    if ch == '/':
        return 13.0, P_((9, -1), (13, -2), (4, 31), (0, 32))
    adv, d = GLYPHS[ch]
    g = None
    for r in flat(d):
        p = poly(r)
        g = p if g is None else g.symmetric_difference(p)
    return adv, g


def number(text, x, y, s):
    out, at = [], x
    for ch in text:
        adv, g = glyph(ch)
        out.append(affinity.translate(affinity.scale(g, s, s, origin=(0, 0)), at, y))
        at += (adv + 4.1) * s
    return unary_union(out), at - 4.1 * s


def width(text, s):
    return sum(glyph(c)[0] + 4.1 for c in text) * s - 4.1 * s


def paint(im, layers, at, sc, ss=3):
    W, H = im.size
    for role, g in layers:
        m = Image.new('L', (W * ss, H * ss), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x * sc + at[0]) * ss, (y * sc + at[1]) * ss) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x * sc + at[0]) * ss, (y * sc + at[1]) * ss) for x, y in h.coords], fill=0)
        im.paste(COL[role], (0, 0), m.resize((W, H), Image.LANCZOS))


def whole(layers, rw=2.6):
    return [('b', unary_union([g for _, g in layers if not g.is_empty]).buffer(rw, join_style=1))] + layers


def sheet(items, cols, size, out, at=(0, 0), inside=False, sc=2.0, bg=None):
    w, h = int((size[0] + 24) * sc), int((size[1] + 24) * sc)
    rows = (len(items) + cols - 1) // cols
    im = Image.new('RGB', (cols * w, rows * h), (214, 198, 165))
    street = os.path.join(HERE, 'street.jpg')
    if os.path.exists(street):
        s = Image.open(street).convert('RGB')
        for x in range(0, im.size[0], s.size[0]):
            for y in range(0, im.size[1], s.size[1]):
                im.paste(s, (x, y))
    for i, it in enumerate(items):
        name, layers, text = it[:3]
        c = Image.new('RGB', (w, h))
        c.paste(im.crop(((i % cols) * w, (i // cols) * h, (i % cols) * w + w, (i // cols) * h + h)))
        L = whole(layers)
        if text:
            ns = it[3] if len(it) > 3 else 1.0
            cur, most = text.split('/')
            g1, x = number(cur, at[0], at[1], 1.9)
            g2, _ = number('/' + most, x + 5, at[1] + 57 - 27, .9)
            g = U(g1, g2)
            L = L + [('b', g.buffer(2.6)), ('r' if cur == '1' else 'k', g)]
        paint(c, L, (12 * sc, 14 * sc), sc)
        im.paste(c, ((i % cols) * w, (i // cols) * h))
    im.save(out, quality=92)
