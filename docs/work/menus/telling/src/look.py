"""Previews of the Telling's beats and the title's Lead Rat without the engine (PIL,
supersampled). The engine's film decides; this is for cutting.

    python -B look.py beat NAME out.png [W H [drawing]]   one drawing of a beat (default its hold)
    python -B look.py strip NAME out.png [W H [count]]     a beat at evenly spaced drawings
    python -B look.py cut A B out.png [W H]                the last drawing of A beside the first of B
    python -B look.py sheet out.png [names...]             pieces on a grey ground"""
import sys, math
from PIL import Image, ImageDraw
import telling as T
from kit import polys

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87),
       'h': (255, 241, 207), 'c': (41, 168, 153)}
_cache = {}
_img = {}


def layers_of(name):
    if name not in _cache:
        _cache[name] = T.build(name)
    return _cache[name]


def render(name, px, ss=2):
    key = (name, round(px, 4))
    if key in _img:
        return _img[key]
    box, layers = layers_of(name)
    W, H = max(1, int(box[2] * px * ss)), max(1, int(box[3] * px * ss))
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    sc = px * ss
    for role, g in layers:
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
        im.paste(COL[role] + (255,), (0, 0), m)
    out = im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)
    _img[key] = out
    return out


def frame(items, Wpx, Hpx, page=None, ox=0.0, oy=0.0):
    """Draws a list of [piece, x, y, s, rot, flip] laid out from the stone."""
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    page = page or Image.new('RGB', (Wpx, Hpx), COL['k'])
    for e in items:
        name, x, y = e[0], e[1], e[2]
        s = e[3] if len(e) > 3 else 1.0
        rot = e[4] if len(e) > 4 else 0.0
        flip = e[5] if len(e) > 5 else False
        box = T.ART[name][0]
        im = render(name, zoom * s)
        px0, py0 = -box[0] * zoom * s, -box[1] * zoom * s
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
            px0 = im.width - px0
        if rot:
            w0, h0 = im.size
            im = im.rotate(-rot, resample=Image.BICUBIC, expand=True, center=(px0, py0))
            c = math.radians(-rot)
            dx, dy = px0 - w0 / 2, py0 - h0 / 2
            nx = dx * math.cos(c) + dy * math.sin(c)
            ny = -dx * math.sin(c) + dy * math.cos(c)
            px0, py0 = im.width / 2 + nx, im.height / 2 + ny
        X = (half + T.STONE_AT[0] + x + ox) * zoom
        Y = (T.STONE_AT[1] + y + oy) * zoom
        page.paste(im, (int(round(X - px0)), int(round(Y - py0))), im)
    return page


def beat(name, out, Wpx=1920, Hpx=1080, k=None, save=True):
    b = T.BEATS[name]
    k = b['hold'] if k is None else int(k)
    k = max(0, min(len(b['frames']) - 1, k))
    page = frame(b['frames'][k], Wpx, Hpx)
    if save:
        page.save(out)
    return page


def strip(name, out, Wpx=960, Hpx=540, count=6):
    b = T.BEATS[name]
    n = len(b['frames'])
    ks = [round(i * (n - 1) / (count - 1)) for i in range(count)]
    cols = 3
    rows = (count + cols - 1) // cols
    im = Image.new('RGB', (Wpx * cols + 8 * (cols - 1), Hpx * rows + 8 * (rows - 1)), (90, 80, 66))
    d = ImageDraw.Draw(im)
    for i, k in enumerate(ks):
        x, y = (i % cols) * (Wpx + 8), (i // cols) * (Hpx + 8)
        im.paste(beat(name, None, Wpx, Hpx, k, False), (x, y))
        d.text((x + 6, y + 4), '%s %d' % (name, k), fill=(200, 190, 168))
    im.save(out)


def cut(a, b, out, Wpx=960, Hpx=540):
    A = beat(a, None, Wpx, Hpx, len(T.BEATS[a]['frames']) - 1, False)
    B = beat(b, None, Wpx, Hpx, 0, False)
    im = Image.new('RGB', (Wpx * 2 + 8, Hpx), (90, 80, 66))
    im.paste(A, (0, 0))
    im.paste(B, (Wpx + 8, 0))
    im.save(out)


def sheet(out, names):
    names = names or list(T.ART)
    cells = []
    for n in names:
        box = T.ART[n][0]
        px = 380.0 / max(box[2], box[3])
        cells.append((n, render(n, px)))
    cols = 4
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * 390, rows * 410), (90, 80, 66))
    d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate(cells):
        x, y = (i % cols) * 390 + 5, (i // cols) * 410 + 5
        im.paste(c, (x, y), c)
        d.text((x, y + 390), n, fill=(255, 241, 207))
    im.save(out)


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'beat':
        a = sys.argv[4:]
        beat(sys.argv[2], sys.argv[3], *(int(v) for v in a[:2]), *(a[2:3]))
    elif what == 'strip':
        strip(sys.argv[2], sys.argv[3], *(int(v) for v in sys.argv[4:7]))
    elif what == 'cut':
        cut(sys.argv[2], sys.argv[3], sys.argv[4], *(int(v) for v in sys.argv[5:7]))
    elif what == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
