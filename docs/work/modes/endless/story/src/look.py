"""Previews of the telling's plates without the engine (PIL, supersampled).

    python -B look.py plate N out.png [W H]     plate N (1-5) as story.gd lays it out at rest
    python -B look.py sheet out.png [names...]  pieces on a grey ground
The engine's film decides; this is for cutting."""
import sys, math
from PIL import Image, ImageDraw, ImageFont
import story
from story import *

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
_cache = {}


def layers_of(name):
    if name not in _cache:
        if name in story.ART:
            _cache[name] = story.build(name)
        else:
            _cache[name] = menus.build(name)
    return _cache[name]


def box_of(name):
    return (story.ART[name] if name in story.ART else menus.ART[name])[0]


def render(name, px, ss=2):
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
    return im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)


def plate(n, out, Wpx=1920, Hpx=1080, phase=None):
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    page = Image.new('RGB', (Wpx, Hpx), COL['k'])

    def put(name, x, y, s=1.0, rot=0.0, flipx=False):
        """The piece's origin lands on page (x, y); rot in degrees, clockwise on the page."""
        box = box_of(name)
        im = render(name, zoom * s)
        ox, oy = -box[0] * zoom * s, -box[1] * zoom * s
        if flipx:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
            ox = im.width - ox
        if rot:
            w0, h0 = im.size
            im = im.rotate(-rot, resample=Image.BICUBIC, expand=True, center=(ox, oy))
            c = math.radians(-rot)
            dx, dy = ox - w0 / 2, oy - h0 / 2
            nx = dx * math.cos(c) + dy * math.sin(c)
            ny = -dx * math.sin(c) + dy * math.cos(c)
            ox, oy = im.width / 2 + nx, im.height / 2 + ny
        px, py = (x + half) * zoom, y * zoom
        page.paste(im, (int(round(px - ox)), int(round(py - oy))), im)

    rest = story.REST[n]
    if phase:
        rest = [p for p in rest if not p[0].startswith('p5_head')] + story.PHASES5[phase]
    for p in rest:
        put(*p)
    try:
        font = ImageFont.truetype('georgia.ttf', int(story.LINE_SIZE * zoom))
        d = ImageDraw.Draw(page)
        d.text(((0 + half) * zoom, story.LINE_Y * zoom), story.LINES[n - 1], fill=COL['b'], font=font, anchor='ms')
    except Exception as e:
        print(e)
    page.save(out)


def sheet(out, names):
    names = names or list(story.ART)
    cells = []
    for n in names:
        box = box_of(n)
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
    if what == 'plate':
        plate(int(sys.argv[2]), sys.argv[3], *(int(v) for v in sys.argv[4:6]), *sys.argv[6:7])
    elif what == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
