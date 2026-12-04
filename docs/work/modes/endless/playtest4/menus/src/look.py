"""Previews of the menus' pieces without the engine (PIL, supersampled).

    python -B look.py sheet out.png [names...]     every piece on a grey ground
    python -B look.py title out.png [W H]          the title laid out as the game lays it out
The engine's film decides; this is for cutting."""
import sys, math, random
from PIL import Image, ImageDraw
import menus
from menus import *

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
DIMS = [(255, 241, 207), (168, 151, 122), (74, 62, 51), (43, 36, 31)]
HEAD_TURN = -10
_cache = {}


def layers_of(name):
    if name not in _cache:
        _cache[name] = build(name)
    return _cache[name]


def render(name, px, dim=0, ss=3):
    """The piece as RGBA, px pixels per unit."""
    box, layers = layers_of(name)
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


def sheet(out, names):
    names = names or list(ART)
    cells = []
    for n in names:
        box = ART[n][0]
        px = 230.0 / max(box[2], box[3])
        cells.append((n, render(n, px)))
    cols = 5
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * 240, rows * 262), (90, 80, 66))
    d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate(cells):
        x, y = (i % cols) * 240 + 5, (i // cols) * 262 + 5
        im.paste(c, (x, y), c)
        d.text((x, y + 240), n, fill=(255, 241, 207))
    im.save(out)


# ------------------------------------------------------------------ the title, as title.gd lays it out
PEAK_DX = 44.0
PEAK_Y = 404.0
LEAD_S = 1.7
HEAD_S = 0.78


def FRONT(half):
    """The great ones in front: name, x, y, scale, rotation, dim. They look at the menu."""
    return [('snarl', -half * .22, 706, 1.05, -8, 2), ('glare', half * .30, 712, 1.0, 4, 3), ('peer', half * .74, 700, 1.15, -4, 2)]


def ridge_points(half, cx):
    left = [(0, 676), (.1, 660), (.28, 632), (.42, 600), (.56, 558), (.68, 514), (.78, 476), (.87, 442), (.95, 416), (1.0, PEAK_Y)]
    right = [(0, PEAK_Y), (.06, 409), (.18, 424), (.34, 444), (.55, 464), (.8, 484), (1.0, 494)]
    px = cx + PEAK_DX
    pts = [(-half - 60 + (px + half + 60) * u, y) for u, y in left]
    pts += [(px + (half + 60 - px) * u, y) for u, y in right[1:]]
    return pts


def ridge_y(pts, x):
    for i in range(len(pts) - 1):
        if pts[i][0] <= x <= pts[i + 1][0]:
            t = (x - pts[i][0]) / (pts[i + 1][0] - pts[i][0])
            return pts[i][1] + (pts[i + 1][1] - pts[i][1]) * (0.5 - 0.5 * math.cos(math.pi * t))
    return pts[-1][1]


def title(out, Wpx=1920, Hpx=1080):
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    cx = 170 + (half - 640) * 0.55
    page = Image.new('RGB', (Wpx, Hpx), COL['k'])
    P = lambda x, y: (int(round((x + half) * zoom)), int(round(y * zoom)))

    def put(name, x, y, s=1.0, rot=0.0, flipx=False, dim=0, anchor=None):
        box = ART[name][0]
        im = render(name, zoom * s, dim)
        if flipx:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        ax, ay = anchor if anchor else (box[0], box[1])
        # (ax, ay) in piece units lands on page (x, y)
        ox = (ax - box[0]) * zoom * s
        if flipx:
            ox = im.width - ox
        oy = (ay - box[1]) * zoom * s
        if rot:
            w0, h0 = im.size
            im = im.rotate(-rot, resample=Image.BICUBIC, expand=True, center=(ox, oy))
            # expand moves the centre; recompute where the anchor went
            c = math.radians(-rot)
            dx, dy = ox - w0 / 2, oy - h0 / 2
            nx = dx * math.cos(c) + dy * math.sin(c)
            ny = -dx * math.sin(c) + dy * math.cos(c)
            ox, oy = im.width / 2 + nx, im.height / 2 + ny
        px, py = P(x, y)
        page.paste(im, (int(px - ox), int(py - oy)), im)

    put('moon', cx, MOON_Y, MOON_SCALE, anchor=(200, 200))
    put('city', cx - CITY_CX, CITY_Y, anchor=(0, 0))
    for (tx, w, bt, bel, tip, lean), rot in zip(TOWERS, [18, -10]):
        put('bell', cx + tx - CITY_CX, bel + 12, 0.95, rot, anchor=(0, 0))
    pts = ridge_points(half, cx)
    dr = ImageDraw.Draw(page)
    poly_ = [P(x, ridge_y(pts, x) + 6) for x in np.linspace(-half - 60, half + 60, 200)] + [P(half + 60, 760), P(-half - 60, 760)]
    dr.polygon(poly_, fill=COL['k'])
    rng = random.Random(4)
    rats = []
    tries = 0
    peak = (cx + PEAK_DX, PEAK_Y)
    while len(rats) < 2600 and tries < 80000:
        tries += 1
        x = rng.uniform(-half - 30, half + 30)
        top = ridge_y(pts, x)
        y = rng.uniform(top - 4, 770)
        t = clip((y - PEAK_Y) / (770 - PEAK_Y))
        s = 0.13 + 0.42 * t ** 1.5
        if any(abs(r[0] - x) < 15 * (s + r[2]) and abs(r[1] - y) < 7 * (s + r[2]) for r in rats[-400:]):
            continue
        rats.append((x, y, s))
    rats.sort(key=lambda r: r[1])
    names = ['climb0', 'climb1', 'climb2', 'climb3', 'climb0', 'climb2', 'peer', 'climb1']
    for i, (x, y, s) in enumerate(rats):
        under = y - ridge_y(pts, x)
        dim = 3 if rng.random() < .8 else 2
        if under < 12:
            dim = 1 if abs(x - peak[0]) > MOON_R * MOON_SCALE * .8 else 2
        elif y > 700 and rng.random() < .25:
            dim = 2
        slope = math.degrees(math.atan2(ridge_y(pts, x + 10) - ridge_y(pts, x - 10), 20))
        facing_right = x < peak[0]
        n = names[rng.randrange(len(names))]
        rot = slope * 0.8 + rng.uniform(-14, 14) - (12 if facing_right else -12)
        put(n, x, y, s, rot, not facing_right, dim, anchor=(50, 50))
        if dim == 3 and rng.random() < .07:
            put('eyes_open', x + rng.uniform(-6, 6), y + rng.uniform(-3, 3), s * 0.8, 0, False, 0, anchor=(50, 50))
    # a few great ones in front, looking at the menu
    for n, x, y, s, rot, dim in FRONT(half):
        put(n, x, y, s, rot, True, dim, anchor=(50, 50))
    # the Lead Rat on the top, looking at the menu
    ls = LEAD_S
    fx, fy = peak[0], peak[1] + 4
    put('lead_body', fx, fy, ls, 0, True, 0, anchor=LEAD_FEET)
    nx = fx - (LEAD_NECK[0] - LEAD_FEET[0]) * ls
    ny = fy - (LEAD_FEET[1] - LEAD_NECK[1]) * ls
    put('lead_head', nx, ny, ls * HEAD_S, HEAD_TURN, True, 0, anchor=(10, 62))
    font = None
    try:
        from PIL import ImageFont
        font = ImageFont.truetype('georgia.ttf', int(30 * zoom))
        big = ImageFont.truetype('georgia.ttf', int(58 * zoom))
    except Exception:
        pass
    x0 = -half + 84
    dr = ImageDraw.Draw(page)
    dr.text(P(x0, 236), 'Plaag', fill=COL['b'], font=big, anchor='ls')
    for i, t in enumerate(['Play', 'The Nest', 'Settings', 'Quit']):
        dr.text(P(x0, 336 + i * 50), t, fill=COL['b'] if i == 0 else COL['g'], font=font, anchor='ls')
    page.save(out)
    print('rats', len(rats))


if __name__ == '__main__':
    what = sys.argv[1]
    if what == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
    elif what == 'title':
        title(sys.argv[2], *(int(v) for v in sys.argv[3:5]))
