"""Previews of the loading screen's pieces without the engine (PIL, supersampled).

    python -B look.py sheet out.png [names...]      every piece, large, on black and on grey
    python -B look.py screen out.png W H [step] [fill] [reduced]
                                                    the screen as loading.gd lays it out
The engine's film decides; this is for cutting."""
import sys, math, random
from PIL import Image, ImageDraw
import loading
from loading import *

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
GROOVE = (61, 53, 45)
_cache = {}


def layers_of(name):
    if name not in _cache:
        _cache[name] = build(name)
    return _cache[name]


def paint(im, layers, to_px, ss):
    """Fills each layer's polygons on `im`; to_px maps a piece point to image pixels."""
    W, H = im.size
    for role, g in layers:
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([to_px(x, y) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([to_px(x, y) for x, y in h.coords], fill=0)
        im.paste(COL[role], (0, 0), m)


def sheet(out, names):
    names = names or list(ART)
    cells = []
    for n in names:
        box, layers = layers_of(n)
        size = 420
        px = size / max(box[2], box[3])
        ss = 3
        for bg in [COL['k'], (128, 118, 104)]:
            im = Image.new('RGB', (size * ss, size * ss), bg)
            paint(im, layers, lambda x, y: ((x - box[0]) * px * ss, (y - box[1]) * px * ss), ss)
            cells.append((n, im.resize((size, size), Image.LANCZOS)))
    cols = 4
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * 430, rows * 440), (90, 80, 66))
    d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate(cells):
        x, y = (i % cols) * 430 + 5, (i // cols) * 440 + 5
        im.paste(c, (x, y))
        d.text((x + 4, y + 4), n, fill=(255, 241, 207))
    im.save(out)


# ------------------------------------------------------------------ the screen, as loading.gd lays it out
RING_Y = 318.0
GROOVE_Y = 592.0
GROOVE_W = 420.0
SPIN = 7.0          # degrees a drawing
PHASES = [0, 2, 1, 3, 0, 3, 2]
KINS = [0, 1, 0, 0, 1, 0, 1]
SIZES = [1.0, .97, 1.02, .98, 1.01, .96, 1.0]


def groove_polys(fill, step, half):
    """The groove (bed and cut) as polygons in page units, as loading.gd draws them."""
    x0, x1 = -GROOVE_W / 2, GROOVE_W / 2
    bed_top, bed_low = [], []
    n = 40
    for i in range(n + 1):
        u = i / n
        x = x0 + (x1 - x0) * u
        wob = 0.8 * math.sin(u * 23.0 + 1.9) + 0.5 * math.sin(u * 61.0 + 0.4)
        end = min(1.0, u * 30.0, (1 - u) * 22.0)
        bed_top.append((x, GROOVE_Y - 3.0 * end + wob * .5))
        bed_low.append((x + .6, GROOVE_Y + 3.2 * end + wob * .4))
    bed = bed_top + bed_low[::-1]
    cut = []
    if fill > 0:
        xf = x0 + (x1 - x0) * fill
        top, low = [], []
        m = max(3, int(40 * fill))
        for i in range(m + 1):
            u = i / m
            x = x0 - 1 + (xf - x0 + 1) * u
            g = (x - x0) / (x1 - x0)
            head = clip((xf - x) / 18.0) ** .7
            w = (4.8 - 1.2 * g + .5 * math.sin(g * 37.0 + 2.1)) * head * min(1.0, (x - x0 + 3) / 6.0)
            top.append((x, GROOVE_Y - w * .58 + .4 * math.sin(g * 71.0)))
            low.append((x + .5, GROOVE_Y + w * .42 + .3 * math.sin(g * 53.0 + step % 3)))
        cut = top + low[::-1]
    return bed, cut


def screen(out, Wpx=1920, Hpx=1080, step=0, fill=0.45, reduced=False):
    ss = 2
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    im = Image.new('RGB', (Wpx * ss, Hpx * ss), COL['k'])
    P = lambda x, y: ((x + half) * zoom * ss, y * zoom * ss)
    spin = 0.0 if reduced else step * SPIN
    for i in range(N):
        k = 0 if reduced else (step + PHASES[i]) % 4
        name = 'loading_run%d_%d' % (KINS[i], k)
        box, layers = layers_of(name)
        a = spin + 360.0 / N * i
        s = SIZES[i]
        rl = [(r, affinity.rotate(affinity.scale(g, s, s, origin=(0, 0)), a, origin=(0, 0))) for r, g in layers]
        paint(im, rl, lambda x, y: P(x, y + RING_Y), ss)
    box, layers = layers_of('loading_stone%d' % (0 if reduced else (step // 3) % 3))
    paint(im, layers, lambda x, y: P(x, y + RING_Y), ss)
    bed, cut = groove_polys(fill, step, half)
    d = ImageDraw.Draw(im)
    d.polygon([P(x, y) for x, y in bed], fill=GROOVE)
    if cut:
        d.polygon([P(x, y) for x, y in cut], fill=COL['b'])
    im.resize((Wpx, Hpx), Image.LANCZOS).save(out)


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
    elif what == 'screen':
        a = sys.argv[3:]
        screen(sys.argv[2], int(a[0]) if a else 1920, int(a[1]) if len(a) > 1 else 1080, int(a[2]) if len(a) > 2 else 0,
               float(a[3]) if len(a) > 3 else .45, len(a) > 4 and a[4] == 'reduced')
