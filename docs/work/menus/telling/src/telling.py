"""The Telling, fourth cut (decisions 15-17 of docs/plan/feel-and-telling.md): follow the
stone. One camera locked on the Starstone, which holds one place on the screen (STONE_AT,
a little above the middle) at one size, while the world changes round it in match cuts.
Every figure is cut as a period woodcut on the black page: heavy black masses, the light
lifted out of them in families of cuts that follow the form (engrave), fattest where the
light strikes and dying into the black; no outline round anything.

    python -B telling.py          writes scripts/ui/menus/story_cuts.gd (the Telling) and
                                  scripts/ui/menus/lean_cuts.gd (the title's Lead Rat)
    python -B look.py ...         previews without the engine (see look.py)

Beats, in story order (story.gd tells them; Run keeps which earned ones are reached):
  star (cold)  the star falls, burning; the land comes up under it
  crown        the stone held in tongs and set in the crown
  kneel        the King kneels with the kings to the Church's light
  daughter     the King looks on her burning land
  rope         the King hanged
  crows        the crows at his eyes
  mud (cold)   the crown lands in the mud and the stone is knocked out of it
  bite (cold)  a lean rat bites down on the stone and its eyes take the red

Units: page units, 720 to the screen's height, x = 0 at its middle. Every piece is cut
with the stone's middle at (0, 0) where it touches the stone, and every drawing of a beat
places pieces relative to the stone; story.gd adds STONE_AT. A 21:9 screen shows x from
-860 to 860, a 16:9 one -640 to 640, so every world is cut to 960 and more.

A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry) in
order. Roles: k ink, b bone, r red, d the second black, g grey, c the Church's ink
(menu_art.gd prints it in EnemyInk.bright()), y the Lead Rat's crown."""
import os, sys, math, random
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'menus', 'loading', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'picker', 'src'))
from shapely.geometry import Polygon, Point, LineString, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity
from kit import *
import kit
from title_cuts import sliver

ART = {}          # name -> (box, function returning layers, which file)
BEATS = {}        # beat -> dict(len, hold, frames)
ORDER = ['star', 'crown', 'kneel', 'daughter', 'rope', 'crows', 'mud', 'bite']
COLD = ['star', 'mud', 'bite']
STONE_AT = (0.0, 300.0)
STEP = 1.0 / 12.0


def piece(name, box, dest='story'):
    def wrap(f):
        ART[name] = (box, f, dest)
        return f
    return wrap


def register(name, box, f, dest='story'):
    ART[name] = (box, f, dest)


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def smooth(a, b, v):
    t = clip((v - a) / (b - a))
    return t * t * (3 - 2 * t)


def turn_pt(p, deg, o=(0, 0)):
    """p turned `deg` degrees about o, clockwise on the page (shapely's sense)."""
    a = math.radians(deg)
    x, y = p[0] - o[0], p[1] - o[1]
    return (o[0] + x * math.cos(a) - y * math.sin(a), o[1] + x * math.sin(a) + y * math.cos(a))


def moved(layers, s=1.0, rot=0.0, dx=0.0, dy=0.0, flipx=False, o=(0, 0)):
    """Layers flipped in x about o, scaled and turned there, then moved."""
    out = []
    for r, g in layers:
        if g.is_empty:
            continue
        if flipx:
            g = affinity.scale(g, -1, 1, origin=o)
        if s != 1:
            g = affinity.scale(g, s, s, origin=o)
        if rot:
            g = affinity.rotate(g, rot, origin=o)
        out.append((r, affinity.translate(g, dx, dy)))
    return out


def ink_of(layers):
    return U(*[g for r, g in layers if r in 'kd'])


def sl(pts, w, prof=.55, n=6):
    """A cut along a spline through pts, w at its fattest, tapering to nothing at both ends."""
    return sliver(np.array(spline(pts, closed=False, n=n)), w, prof)


# ------------------------------------------------------------------ the knife's tones
def knife_lines(region, width, y0, y1, spacing=6.1, seed=1, step=4.0, least=0.35, breaks=True, jitter=0.6, vary=(.8, 1.45)):
    """Horizontal knife lines across `region` from y0 to y1, `width(x, y)` wide; where the
    width falls under `least` the line stops, so every run tapers out by itself. The gap
    between lines varies by `vary` (1 : 2 at most), never a comb."""
    r = random.Random(seed)
    lines = []
    y = y0 + r.uniform(0, spacing * .5)
    k = 0
    bx0, by0, bx1, by1 = region.bounds
    while y < y1:
        yy = y + r.uniform(-jitter, jitter)
        bow = math.sin(k * 1.7) * .4
        seg = LineString([(bx0 - 4, yy), (bx1 + 4, yy)]).intersection(region)
        for g in getattr(seg, 'geoms', [seg]):
            if g.is_empty or g.length < 4:
                continue
            xa, xb = sorted([g.coords[0][0], g.coords[-1][0]])
            cuts = sorted(r.uniform(xa + 20, xb - 20) for _ in range(r.randint(0, 2))) if (breaks and xb - xa > 80) else []
            bounds = [xa] + [c for c in cuts for _ in (0, 1)] + [xb]
            for j in range(0, len(bounds), 2):
                a, b = bounds[j] + (r.uniform(3, 9) if j else 0), bounds[j + 1]
                if b - a < 4:
                    continue
                xs = np.linspace(a, b, max(4, int((b - a) / step)))
                run_t, run_b = [], []
                for x in xs:
                    w = width(x, yy)
                    if w < least:
                        if len(run_t) >= 2:
                            lines.append(poly(run_t + [(x, yy + bow)] + run_b[::-1]))
                        run_t, run_b = [], []
                        continue
                    run_t.append((x, yy - w / 2 + bow))
                    run_b.append((x, yy + w / 2 + bow))
                if len(run_t) >= 2:
                    lines.append(poly(run_t + run_b[::-1]))
        y += spacing * r.uniform(*vary)
        k += 1
    return U(*lines).intersection(region) if lines else Polygon()


def tone(region, angle, width, spacing=6.0, seed=1, least=0.35, step=4.0, breaks=True, vary=(.8, 1.45)):
    """knife_lines laid at `angle` degrees (clockwise from +x on the page)."""
    if region.is_empty:
        return Polygon()
    rot = affinity.rotate(region, -angle, origin=(0, 0))
    a = math.radians(angle)
    ca, sa = math.cos(a), math.sin(a)
    w = lambda x, y: width(x * ca - y * sa, x * sa + y * ca)
    x0, y0, x1, y1 = rot.bounds
    g = knife_lines(rot, w, y0, y1, spacing, seed, step, least, breaks, .5, vary)
    return affinity.rotate(g, angle, origin=(0, 0)) if not g.is_empty else g


def lit_rim(shape, light, w, seed, min_dot=0.3, run=(24, 80), gap=(4, 12), step=2.0, inset=.55):
    """Bone slivers inside `shape` along the edges that face `light` (the way to the
    light, a direction), broken into runs that taper to nothing at both ends."""
    r = random.Random(seed)
    L = np.array(light, float)
    L /= np.linalg.norm(L)
    out = []
    for p in polys(shape):
        ring = p.exterior
        ln = ring.length
        n = max(12, int(ln / step))
        pts = np.array([ring.interpolate(ln * i / n).coords[0] for i in range(n + 1)])
        ok, nrms = [], []
        for i in range(n):
            a, b = pts[i], pts[i + 1]
            d = b - a
            l = np.linalg.norm(d)
            if l < 1e-6:
                ok.append(False)
                nrms.append(np.zeros(2))
                continue
            nr = np.array([d[1], -d[0]]) / l
            if p.contains(Point(*((a + b) / 2 + nr * 0.7))):
                nr = -nr
            nrms.append(nr)
            ok.append(float(nr @ L) > min_dot)
        i = 0
        while i < n:
            if not ok[i]:
                i += 1
                continue
            j = i
            while j < n and ok[j]:
                j += 1
            k = i
            while k < j:
                e = min(j, k + max(3, int(r.uniform(*run) / step)))
                if e - k >= 3:
                    line = [tuple(pts[q] - nrms[min(q, n - 1)] * w * inset) for q in range(k, e + 1)]
                    out.append(taper(line, .3, .3, n=2, mid=w * r.uniform(.75, 1.1)))
                k = e + max(1, int(r.uniform(*gap) / step))
            i = j
    g = U(*out) if out else Polygon()
    return g.intersection(shape.buffer(-.4))


def engrave(shape, light, w, seed, rows=3, gap=2.1, fall=.7, min_dot=.25, rise=.17, run=(20, 64), skip=(6, 18)):
    """The light lifted out of a black mass the way a knife does it: a broken sliver along
    every edge that faces the light, and inside it rows of shorter, thinner ones following
    the same edge, each row only where the light falls more squarely. One family of cuts
    that follows the form, fattest at the lit edge and dying into the black."""
    out = []
    smooth_ = shape.buffer(1.0).buffer(-1.0)
    for i in range(rows):
        inner = smooth_.buffer(-i * w * gap) if i else smooth_
        if inner.is_empty:
            break
        k = fall ** i
        out.append(lit_rim(inner, light, w * k, seed + 31 * i, min_dot + rise * i,
                           run=(run[0] * (1 - .18 * i), run[1] * (1 - .25 * i)), gap=(skip[0] * (1 + .3 * i), skip[1] * (1 + .5 * i))))
    return U(*out).intersection(shape.buffer(-.5))


def lambert(c, radii, light, z=.55, cylinder=False):
    """A light function over a form taken as an ellipsoid (or an upright cylinder) about c
    with radii (rx, ry), lit from `light` (a page direction, z toward us)."""
    L = np.array([light[0], light[1], z], float)
    L /= np.linalg.norm(L)
    cx, cy = c
    rx, ry = radii

    def f(x, y):
        nx = (x - cx) / rx
        ny = 0.0 if cylinder else (y - cy) / ry
        d = nx * nx + ny * ny
        nz = math.sqrt(1 - d) if d < 1 else 0.0
        n = np.array([nx, ny, nz])
        n /= max(1e-6, np.linalg.norm(n))
        return max(0.0, float(n @ L))
    return f


def model(region, lit, angle, spacing, wmax, seed, thr=.45, gamma=1.3, least=.5, breaks=True, vary=(.8, 1.4)):
    """A form modelled the way an engraver does it: lines across `region` at `angle`,
    fat where `lit(x, y)` is high, thinning to nothing past `thr`, so the lit side of the
    form is a plane of cuts and its shadow side stays black."""
    def width(x, y):
        k = (lit(x, y) - thr) / (1 - thr)
        return wmax * clip(k) ** gamma if k > 0 else 0.0
    return tone(region, angle, width, spacing, seed, least, 3.0, breaks, vary)


def lens(cx, cy, ang, L, w, bow=0.0):
    """One gouge: a lens of a cut L long and w wide at its middle, pointed at both ends,
    laid at `ang` radians, bowed sideways by `bow` of its length."""
    ca, sa = math.cos(ang), math.sin(ang)
    top, bot = [], []
    for t in (-1.0, -.55, 0.0, .55, 1.0):
        hw = w * .5 * max(0.0, 1 - t * t) ** .6
        b = bow * L * (1 - t * t)
        x, y = cx + ca * t * L * .5 - sa * b, cy + sa * t * L * .5 + ca * b
        top.append((x - sa * hw, y + ca * hw))
        bot.append((x + sa * hw, y - ca * hw))
    return Polygon(top + bot[::-1][1:-1])


def gouges(region, width, seed, angle=0.0, spacing=7.0, length=(12.0, 40.0), gap=(2.0, 10.0), least=.5, wobble=4.0, bow=.05, turn=None, scale=None, dither=.6):
    """A worked tone: short gouges in staggered rows across `region`, laid at `angle`
    degrees (clockwise from +x) or at `turn(x, y)` degrees where given, each `width(x, y)`
    wide at its middle and left out where that falls under `least`; `scale(x, y)` grows
    the rows' spacing and the cuts' length (the near ground is cut coarser than the far).
    Thin where it is dark, fat and running together where the light is, to the edges;
    each cut's threshold is shaken by dither so a tone thins out with no hard edge."""
    if region.is_empty:
        return Polygon()
    from shapely.prepared import prep
    a = math.radians(angle)
    ca, sa = math.cos(a), math.sin(a)
    rot = affinity.rotate(region, -angle, origin=(0, 0))
    inside = prep(rot.buffer(4))
    x0, y0, x1, y1 = rot.bounds
    r = random.Random(seed)
    out = []
    y = y0 + r.uniform(0, spacing)
    while y < y1:
        k = 1.0
        x = x0 - r.uniform(0, length[1])
        while x < x1:
            px0, py0 = x * ca - y * sa, x * sa + y * ca
            k = scale(px0, py0) if scale else 1.0
            L = r.uniform(*length) * k
            cxr, cyr = x + L * .5, y + r.uniform(-.2, .2) * spacing * k
            px, py = cxr * ca - cyr * sa, cxr * sa + cyr * ca
            w = width(px, py)
            if w >= least * (1 + dither * (2 * r.random() - 1)) and inside.contains(Point(cxr, cyr)):
                t = (turn(px, py) if turn else angle) + r.uniform(-wobble, wobble)
                out.append(lens(px, py, math.radians(t), L, w * r.uniform(.8, 1.15), bow * r.uniform(-1, 1)))
            x += L + r.uniform(*gap) * k
        y += spacing * r.uniform(.85, 1.2) * (scale(x0 * ca - y * sa, x0 * sa + y * ca) if scale else 1.0)
    return U(*out).intersection(region) if out else Polygon()


def night(region, glow, seed, spacing=6.5, wmax=2.6, base=.25, cross=True, angle=0.0):
    """A night sky worked to its edges: gouges across it, fat in the light `glow(x, y)`
    (0..1) and thinning to nothing in the black; where the light is strongest a second
    cut crosses the first."""
    first = gouges(region, lambda x, y: base + wmax * glow(x, y) ** 1.3, seed, angle, spacing, (14, 46), (3, 12), least=.45, wobble=3.0)
    if not cross:
        return first
    second = gouges(region, lambda x, y: 1.6 * clip((glow(x, y) - .55) / .45), seed + 1, angle - 24, spacing * 1.3, (10, 26), (6, 18), least=.5, wobble=5.0)
    return U(first, second)


def nick_star(x, y, s, seed):
    """A star cut with four uneven strokes, never a cross of equal arms."""
    r = random.Random(seed)
    arms = []
    a0 = r.uniform(0, math.pi / 2)
    for k in range(4):
        a = a0 + k * math.pi / 2 + r.uniform(-.25, .25)
        l = s * r.uniform(.55, 1.5) * (1.6 if k == 0 else 1.0)
        arms.append(gouge((x, y), (x + math.cos(a) * l, y + math.sin(a) * l), max(.9, s * .32), r.uniform(-.3, .3)))
    return U(ell(x, y, max(.8, s * .22)), *arms)


def flame(x, y, h, w, lean, seed, rim=2.4):
    """A tongue of fire standing on (x, y), h high: red with a bone heart and a black rim.
    Returns (rim, red, bone)."""
    r = random.Random(seed)
    tip = (x + lean * h, y - h)
    left = [(x - w * .5, y), (x - w * .55 + lean * h * .2 + r.uniform(-2, 2), y - h * .3), (x - w * .28 + lean * h * .55, y - h * .62), tip]
    right = [tip, (x + w * .22 + lean * h * .6 + r.uniform(-2, 2), y - h * .55), (x + w * .5 + lean * h * .25, y - h * .26), (x + w * .5, y)]
    body = poly(spline(left + right[1:], closed=False, n=6) + [(x, y + w * .15)])
    heart = sl([(x + r.uniform(-1, 1) * w * .1, y - h * .08), (x + lean * h * .3, y - h * .4), (x + lean * h * .55, y - h * .62)], w * .32, .4)
    return body.buffer(rim), body, heart.intersection(body.buffer(-1.0))


def tongue(x, y, h, w, lean, curl, phase, seed):
    """A tongue of fire standing on (x, y), h high: a body that sways as it climbs and
    thins to a point, a smaller tongue torn off its side. Returns the body."""
    r = random.Random(seed)
    line = [(x + lean * h * t + curl * w * math.sin(t * math.pi * 1.4 + phase), y - h * t) for t in np.linspace(0, 1, 8)]
    body = taper(line, w, .4, n=6)
    t0 = r.uniform(.3, .5)
    bx, by = x + lean * h * t0 + curl * w * math.sin(t0 * math.pi * 1.4 + phase), y - h * t0
    side = 1 if r.random() < .5 else -1
    twig = taper([(bx, by), (bx + side * w * .5, by - h * .18), (bx + side * w * .7 + lean * h * .2, by - h * .42)], w * .38, .3, n=5)
    return U(body, twig, ell(x, y, w * .55, w * .2))


def fur_edge(line, length, seed, lean=.8, every=(5, 9), w=4.0):
    """Hackles stood up along an open line (the body on its right going along it): uneven
    tufts, each a wedge laid back."""
    r = random.Random(seed)
    L = LineString(line)
    out = []
    s = r.uniform(0, every[0])
    while s < L.length:
        p = np.array(L.interpolate(s).coords[0])
        q = np.array(L.interpolate(min(L.length, s + 1)).coords[0])
        t = q - p
        t /= max(1e-6, np.linalg.norm(t))
        nr = np.array([t[1], -t[0]])
        l = length * r.uniform(.55, 1.3)
        tip = p + nr * l + t * l * lean
        out.append(taper([tuple(p - nr * 1.5), tuple(p + nr * l * .5 + t * l * lean * .3), tuple(tip)], w * r.uniform(.8, 1.2), .3, n=3))
        s += r.uniform(*every)
    return U(*out)


# ------------------------------------------------------------------ the stone
# The Starstone as the loading ring and the death cut it (loading.STONE): a lump of red,
# a black rim, a bone heart along its upper face. One size and one place in every beat;
# story.gd draws it at STONE_AT between the world and whatever closes on it.
STONE = [(-17, 3), (-9, 9), (-2, 15), (9, 10), (15, 2), (11, -5), (4, -13), (-7, -10), (-12, -4)]
ST_K = 0.86


def stone_shape():
    return affinity.scale(P_(*STONE), ST_K, ST_K, origin=(0, 0))


@piece('t_stone', [-24, -24, 48, 48])
def t_stone():
    st = stone_shape()
    heart = affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), ST_K, ST_K, origin=(0, 0))
    return [('k', st.buffer(3.0)), ('r', st), ('b', heart.intersection(st.buffer(-1.3)))]


def glints(seed, r0=26, n=9, scale=1.0):
    """A star of bone glints knifed round the stone (the loading ring's)."""
    r = random.Random(seed)
    out = []
    a = r.uniform(0, math.pi * 2)
    for j in range(n):
        a += math.pi * 2 / n * r.uniform(.6, 1.4)
        if r.random() < .25:
            continue
        rr = (r0 + r.uniform(0, 4)) * scale
        l = r.uniform(5, 13) * (1.5 if j % 4 == 1 else 1.0) * scale
        out.append(gouge((math.cos(a) * rr, math.sin(a) * rr), (math.cos(a) * (rr + l), math.sin(a) * (rr + l)), r.uniform(1.4, 2.2) * scale, r.uniform(-1, 1)))
    return U(*out)


for _k in range(3):
    register('t_glint%d' % _k, [-60, -60, 120, 120], (lambda k=_k: [('b', glints(400 + k))]))


# ================================================================== 1. the star falls
# The stone falls down and to the left, burning; the camera falls with it, so the sky
# drifts up and to the right and the land comes up from under the page.
FALL = np.array([-0.86, 0.51])
STAR_LEN = 3.8
STAR_SPEED = 52.0          # page units a second the land moves past
STAR_SKY = 0.35            # the sky's share of it
LAND0 = (-160.0, 300.0)    # the land piece's origin (its horizon's middle) at the start


def ground1(x):
    return 22 * math.sin(x * .0061 + 1.1) + 12 * math.sin(x * .017 + .4) - 52 * math.exp(-((x - 420) / 170) ** 2) - 70 * math.exp(-((x + 560) / 120) ** 2)


def fir(x, gy, h, seed):
    """A fir, black: tiers that hang and lift, uneven, a spire on top."""
    r = random.Random(seed)
    pts = [(x - h * .2, gy)]
    for j in range(5):
        f = j / 5
        pts += [(x - h * (.24 - .17 * f) - r.uniform(1, 4), gy - h * (f + .1)), (x - h * .05, gy - h * (f + .16))]
    pts += [(x, gy - h * 1.1)]
    for j in range(5)[::-1]:
        f = j / 5
        pts += [(x + h * .05, gy - h * (f + .16)), (x + h * (.24 - .17 * f) + r.uniform(1, 4), gy - h * (f + .1))]
    pts += [(x + h * .2, gy)]
    return P_(*pts)


def gibbet(x, gy, s, seed):
    """A gibbet on its hill: a post, an arm, a cage hanging with what is left in it, a
    crow on the arm. Black; returns (ink, light)."""
    post = U(taper([(x, gy + 4), (x + 1, gy - 92 * s)], 6 * s, 4.4 * s, n=3),
             taper([(x - 3 * s, gy - 88 * s), (x + 46 * s, gy - 92 * s)], 4.6 * s, 3.6 * s, n=3),
             taper([(x + 2, gy - 64 * s), (x + 22 * s, gy - 88 * s)], 3 * s, 2.4 * s, n=3))
    cx = x + 38 * s
    chain = taper([(cx, gy - 90 * s), (cx + 1, gy - 74 * s)], 1.6 * s, 1.4 * s, n=3)
    cage = S((cx - 9 * s, gy - 72 * s), (cx, gy - 76 * s), (cx + 9 * s, gy - 70 * s), (cx + 8 * s, gy - 40 * s), (cx + 1, gy - 34 * s), (cx - 8 * s, gy - 42 * s))
    legs = U(taper([(cx - 3 * s, gy - 40 * s), (cx - 5 * s, gy - 22 * s)], 2.6 * s, 1.6 * s, n=3), taper([(cx + 2 * s, gy - 40 * s), (cx + 3 * s, gy - 24 * s)], 2.4 * s, 1.4 * s, n=3))
    crow = U(S((x + 6 * s, gy - 95 * s), (x + 12 * s, gy - 101 * s), (x + 18 * s, gy - 99 * s), (x + 16 * s, gy - 94 * s)),
             P_((x + 18 * s, gy - 100 * s), (x + 24 * s, gy - 99 * s), (x + 18 * s, gy - 97 * s)), P_((x + 7 * s, gy - 96 * s), (x - 2 * s, gy - 92 * s), (x + 6 * s, gy - 94 * s)))
    bars = U(*[gouge((cx - 7 * s + j * 4.6 * s, gy - 70 * s), (cx - 6 * s + j * 4.2 * s, gy - 43 * s), 1.4 * s, .3) for j in range(4)])
    return U(post, chain, cage, legs, crow), bars.intersection(cage.buffer(-1.0))


@piece('t_star_land', [-1260, -200, 2420, 560])
def t_star_land():
    """The land the star falls toward, in its own units: the horizon's middle at (0, 0).
    Black hills; a gibbet on the left hill, a walled town with its church on the right,
    firs; the low sky over them lit by the star in knife lines that close up toward the
    land, and the ridges' edges caught."""
    reseed(2101)
    xs = np.linspace(-1260, 1160, 300)
    land = poly([(x, ground1(x)) for x in xs] + [(1160, 560), (-1260, 560)])
    # the town on the right hill: roofs crowded under the church and its spire
    hx = 430.0
    hy = ground1(hx)
    town, roofs = [], []
    r = random.Random(2103)
    x = hx - 250
    while x < hx + 250:
        w = r.uniform(26, 46)
        h = r.uniform(26, 52) * (1.25 - abs(x - hx) / 400)
        gy = ground1(x + w / 2) + 8
        ridge = x + w * .5 + r.uniform(-4, 4)
        town.append(P_((x, gy), (x, gy - h), (ridge, gy - h - w * .7), (x + w, gy - h), (x + w, gy)))
        roofs.append(P_((x - 2, gy - h + 2), (ridge, gy - h - w * .7), (x + w + 2, gy - h + 2)))
        x += w * r.uniform(.6, .9)
    church = U(P_((hx - 30, hy + 4), (hx - 30, hy - 104), (hx + 40, hy - 104), (hx + 40, hy + 4)),
               P_((hx - 38, hy - 98), (hx + 5, hy - 142), (hx + 48, hy - 98)),
               P_((hx - 70, hy + 4), (hx - 70, hy - 180), (hx - 34, hy - 180), (hx - 34, hy + 4)),
               P_((hx - 75, hy - 176), (hx - 52, hy - 322), (hx - 29, hy - 176)),
               taper([(hx - 52, hy - 318), (hx - 52, hy - 352)], 3.2, 2.2, n=3),
               taper([(hx - 62, hy - 341), (hx - 42, hy - 341)], 2.6, 2.2, n=3))
    for k in range(3):
        church = church.difference(P_((hx - 62 + k * 9, hy - 150), (hx - 57 + k * 9, hy - 150), (hx - 57 + k * 9, hy - 132), (hx - 62 + k * 9, hy - 132)))
    gx = -520.0
    gib, bars = gibbet(gx, ground1(gx) + 4, 2.1, 2105)
    firs = [fir(x, ground1(x) + 8, h, 2110 + i) for i, (x, h) in enumerate([(-330, 96), (-298, 138), (-262, 84), (-60, 70), (150, 112), (186, 76), (820, 100), (858, 140)])]
    dark = U(*town, church, gib, *firs)
    windows = U(*[P_((hx + dx, hy + dy), (hx + dx + 6, hy + dy), (hx + dx + 6, hy + dy + 12), (hx + dx, hy + dy + 12)) for dx, dy in [(-12, -70), (14, -70), (-56, -150)]])
    # the low sky lit by the star: lines that close up toward the land and die upward
    # and outward, strongest under where the star will come down
    L0 = (-200.0, 0.0)

    def sky_w(x, y):
        g = ground1(x)
        up = clip((g - y) / 110)
        far = abs(x - L0[0]) / 760
        return (0.25 + 5.2 * (1 - up) ** 2.8) * clip(1.1 - far) ** 1.2 * clip((y + 160) / 40)
    low = P_((-1260, -200), (1160, -200), (1160, 200), (-1260, 200)).difference(land.buffer(1.5)).difference(dark.buffer(3.0))
    low_sky = night(low, lambda x, y: clip(sky_w(x, y) / 5.4), 2117, spacing=5.4, wmax=3.0, base=.12)
    # the land worked along its slopes: the ridges caught, fields in furrows, the near
    # ground going into the black
    slope = lambda x, y: math.degrees(math.atan((ground1(x + 4) - ground1(x - 4)) / 8))

    def land_w(x, y):
        d = y - ground1(x)
        far = abs(x - L0[0]) / 800
        q = .5 + d / 200
        field = clip(.5 * math.sin(x / q * .02 + 2 * math.sin(d * .02)) + .5 * math.sin(d * .09 + x * .004) + .1)
        return (2.4 * clip(1 - d / 70) ** 1.6 * clip(1.1 - far) + 1.3 * field ** 1.4 * clip(1 - d / 300) * clip(1.15 - far)) * clip(d / 5)
    fields = gouges(land.difference(dark.buffer(3)), land_w, 2118, 0.0, 4.6, (8, 30), (2, 8), least=.5, wobble=4, turn=slope,
                    scale=lambda x, y: .6 + clip((y - ground1(x)) / 260))
    roof = U(*roofs).intersection(U(*town))
    walls = U(gouges(U(*town, church).buffer(-2.2).difference(roof.buffer(1.5)), lambda x, y: .6 + .9 * clip((hx + 60 - x) / 260), 2119, 90.0, 3.4, (4, 12), (2, 6), least=.5, wobble=3),
              gouges(roof.buffer(-1.5), lambda x, y: .9, 2120, 32.0, 3.0, (5, 12), (3, 7), least=.5, wobble=6))
    rim_cuts = []
    r = random.Random(2123)
    x = -1200
    while x < 1100:
        l = r.uniform(30, 130)
        far = abs(x - L0[0]) / 800
        if far < .95 and r.random() < .7:
            rim_cuts.append(gouge((x, ground1(x) + 3.5), (x + l, ground1(x + l) + 3.5), 4.4 * (1.05 - far), r.uniform(-1.5, 1.5)))
        x += l + r.uniform(8, 60)
    rims = U(*rim_cuts).difference(dark.buffer(2))
    lit = U(engrave(church, (-1, -.5), 3.0, 2131, rows=2), engrave(gib, (-1, -.6), 2.6, 2133, rows=1), engrave(U(*town), (-1, -.8), 2.4, 2135, rows=1))
    return [('k', U(land, dark)), ('b', low_sky), ('b', fields), ('b', walls.difference(windows.buffer(2))), ('b', rims), ('b', lit), ('b', bars), ('b', windows)]


@piece('t_star_sky', [-1100, -420, 2200, 760])
def t_star_sky():
    """The night the star falls through: few stars, uneven, none along its way; banks of
    storm cloud in the second black whose bellies the star catches, cut in rows that follow
    them and die into the dark."""
    reseed(2201)
    stars = []
    r = random.Random(2203)
    tries = 0
    while len(stars) < 46 and tries < 3000:
        tries += 1
        x, y = r.uniform(-1080, 1080), r.uniform(-400, 300)
        if any(math.hypot(x - a, y - b) < 70 for a, b, _ in stars):
            continue
        along = -(x * FALL[0] + y * FALL[1])
        side = abs(x * FALL[1] - y * FALL[0])
        if along > -40 and side < 110:
            continue
        stars.append((x, y, r.uniform(2.0, 4.6) * (1.8 if r.random() < .1 else 1.0)))
    sky = U(*[nick_star(x, y, s, 2210 + i) for i, (x, y, s) in enumerate(stars)])
    # long torn banks of cloud lying along the wind, their bellies caught by the star,
    # worked to the page's edges in gouges that follow them and die into the black
    banks = [(-600, -250, 760, 44, -4), (560, -160, 820, 50, 3), (-420, 110, 620, 36, -2), (760, 200, 480, 30, 2)]

    def glow(x, y):
        g = .12 * clip(1 - (300 - y) / 500)
        for cx, cy, wd, ht, tilt in banks:
            yy = y - cy - (x - cx) * math.tan(math.radians(tilt)) + 7 * math.sin(x * .017 + cy)
            g += clip(1 - abs(yy) / ht) ** .8 * clip(1.25 - abs(x - cx) / (wd * .5)) * (.7 + .3 * math.sin(x * .011 + cy * .1))
        return clip(g)
    whole = P_((-1100, -420), (1100, -420), (1100, 340), (-1100, 340))
    sky = U(*[nick_star(x, y, s, 2210 + i) for i, (x, y, s) in enumerate(stars) if glow(x, y) < .15])
    worked = night(whole.difference(sky.buffer(6)), glow, 2230, spacing=6.2, wmax=2.8, base=.12)
    return [('b', U(sky, worked))]


def star_fire(k):
    """The stone burning as it falls, at (0, 0): a blaze of bone torn round it, flames
    streaming back up its way, the trail in tapering slivers that break up behind, sparks.
    Three drawings of its boil."""
    r = random.Random(2300 + k)
    u = -FALL                          # back along the trail
    nrm = np.array([-u[1], u[0]])
    P = lambda a, s: tuple(u * a + nrm * s)
    blaze = S(P(-22, 0), P(-16, 13), P(0, 20), P(36, 18), P(96, 8 + k), P(150, 1), P(96, -8 - k), P(36, -19), P(-2, -21), P(-16, -12))
    rays = []
    for j in range(25):
        a = 2 * math.pi * (j + r.uniform(-.35, .35)) / 25
        d = np.array([math.cos(a), math.sin(a)])
        ahead = -(d @ u)
        if ahead < -.5:
            continue
        r0 = 28 + r.uniform(0, 6)
        r1 = r0 + r.uniform(16, 60) * (0.7 + 0.9 * clip(ahead + .3)) * (1.5 if j % 4 == 1 else 1.0)
        rays.append(gouge(tuple(d * r0), tuple(d * r1), r.uniform(2.2, 4.4), r.uniform(-2, 2)))
    trail = []
    for j in range(17):
        side = r.uniform(-1, 1)
        start = 50 + abs(side) * 80 + r.uniform(0, 50)
        length = r.uniform(220, 820) * (1.2 - .6 * abs(side))
        off = side * (9 + 0.05 * start)
        spread = side * 0.08
        a = start
        n = 0
        while a < start + length:
            seg = r.uniform(70, 240) * (1.4 if n == 0 else 1)
            b = min(start + length, a + seg)
            w = (12 - 8 * abs(side)) * (1 - (a - 50) / 1000) * r.uniform(.7, 1.1)
            if w > 1.2:
                trail.append(gouge(P(a, off + spread * (a - start)), P(b, off + spread * (b - start)), w, r.uniform(-2, 2)))
            a = b + r.uniform(10, 60) * (1 + n * .5)
            n += 1
    # flames streaming back off it: red tongues with bone hearts, black rimmed
    rims, reds, hearts = [], [], []
    for j in range(5):
        side = (j - 2) * 6 + r.uniform(-3, 3)
        a0 = 16 + r.uniform(0, 10)
        h = r.uniform(46, 96) * (1.3 if j == 2 else 1.0)
        base = np.array(P(a0, side))
        rim_, red, bone = flame(0, 0, h, r.uniform(11, 17), r.uniform(-.12, .12), 2310 + 10 * k + j, 2.2)
        ang = math.degrees(math.atan2(u[1], u[0])) + 90
        f = lambda g: affinity.translate(affinity.rotate(g, ang, origin=(0, 0)), *base)
        rims.append(f(rim_))
        reds.append(f(red))
        hearts.append(f(bone))
    sparks, embers = [], []
    for j in range(14):
        a = r.uniform(30, 340)
        s = r.uniform(16, 70) * (1 if j % 2 else -1)
        p = np.array(P(a, s))
        d = FALL * r.uniform(.2, .5) + np.array([0, 1]) * r.uniform(.3, .8)
        l = r.uniform(7, 20)
        g = gouge(tuple(p), tuple(p + d * l), r.uniform(1.6, 3.0), r.uniform(-1, 1))
        (embers if j % 4 == 2 else sparks).append(g)
    light = U(blaze, *rays, *trail, *sparks)
    return [('b', light), ('k', U(*rims)), ('r', U(*reds)), ('b', U(*hearts)), ('r', U(*embers)), ('k', stone_shape().buffer(6.0))]


for _k in range(3):
    register('t_star_fire%d' % _k, [-160, -620, 1140, 760], (lambda k=_k: star_fire(k)))


def beat_star():
    frames = []
    n = int(round(STAR_LEN * 12))
    up = -FALL
    for i in range(n):
        t = i * STEP
        d = up * STAR_SPEED * t
        f = [('t_star_sky', d[0] * STAR_SKY, d[1] * STAR_SKY), ('t_star_land', LAND0[0] + d[0], LAND0[1] + d[1]),
             ('t_star_fire%d' % ((i // 2) % 3), 0, 0), ('t_stone', 0, 0)]
        frames.append(f)
    BEATS['star'] = dict(len=STAR_LEN, hold=int(n * .55), frames=frames)


beat_star()


# ================================================================== the crown
# An old iron crown seen a little from above, its front to us: a band that sags at the
# front, five thorns on it, the Starstone in a collet in the middle of the band. The
# stone's middle is (0, 0). The collet is round so the crown can tip about the stone and
# the (unturned) stone still sits in it.
CRX = 58.0


def _band_y(x, c, ry):
    return c + ry * math.sqrt(max(0.0, 1 - (x / CRX) ** 2))


def thorn(x, y, W, H, lean, seed):
    """A crown's point: a thorn, its flanks bowed in, from a base W wide at y to a tip H up."""
    r = random.Random(seed)
    L = [(-.5, 0), (-.33, .2), (-.17, .48), (-.07, .78)]
    pts = [(x + W * a + lean * f, y + 4 - (H + 4) * f) for a, f in L] + [(x + lean + r.uniform(-.6, .6), y - H)]
    pts += [(x - W * a * r.uniform(.9, 1.1) + lean * f, y + 4 - (H + 4) * f) for a, f in L[::-1]]
    return P_(*pts)


def crown_layers(empty=False, inside=False, light=(-.6, -1.0), seed=3300, bone=1.0):
    """The crown, stone's middle at (0, 0). inside: the back of the band and the black
    inside it show (off a head). empty: the collet stands empty, its stone knocked out.
    Returns layers: ink, the light on it, the collet."""
    r = random.Random(seed)
    xs = np.linspace(-CRX, CRX, 40)
    top = [(x, _band_y(x, -22, 9)) for x in xs]
    bot = [(x, _band_y(x, 6, 9)) for x in xs[::-1]]
    band = poly(top + bot)
    pts_x = [(-55, 24, 12, -3), (-31, 36, 16, -1.5), (0, 50, 20, 0), (31, 36, 16, 1.5), (55, 24, 12, 3)]
    thorns = [thorn(x, _band_y(x, -22, 9) + 2, w, h, lean, seed + 5 + i) for i, (x, h, w, lean) in enumerate(pts_x)]
    ink = [band] + thorns
    back = Polygon()
    if inside:
        bxs = np.linspace(-CRX, CRX, 40)
        back = poly([(x, _band_y(x, -22, -9) - 9) for x in bxs] + [(x, _band_y(x, -22, -9) + 3) for x in bxs[::-1]])
        bthorns = [thorn(x, _band_y(x, -22, -9) - 6, w * .8, h * .62, -lean * .5, seed + 15 + i) for i, (x, h, w, lean) in enumerate([(-40, 24, 14, 0), (-13, 30, 16, 0), (14, 28, 15, 0), (41, 22, 13, 0)])]
        hollow = poly([(x, _band_y(x, -22, -9)) for x in bxs] + [(x, _band_y(x, -22, 9)) for x in bxs[::-1]])
        back = U(back, *bthorns, hollow)
    mass = U(*ink, back).buffer(1.2, join_style=2, mitre_limit=2.2)
    # the light: the band's upper edge, the thorns' lit flanks, a few studs, the lower edge
    # where it turns toward us; no even rim
    lit = engrave(U(band, *thorns), light, 3.0 * bone, seed + 30, rows=2, gap=1.9, min_dot=.2, run=(14, 40), skip=(4, 10))
    studs = []
    for x in [-44, -22, 22, 44]:
        y = (_band_y(x, -22, 9) + _band_y(x, 6, 9)) / 2 + r.uniform(-1, 1)
        s = r.uniform(2.6, 3.6)
        studs.append(P_((x - s, y), (x, y - s * 1.2), (x + s * .9, y), (x, y + s * 1.1)))
    lower = sl([(-50, _band_y(-50, 6, 9) - 3), (-24, _band_y(-24, 6, 9) - 3.5), (8, _band_y(8, 6, 9) - 3.5)], 2.4 * bone, .5)
    seam = sl([(-30, _band_y(-30, -22, 9) + 6), (-6, _band_y(-6, -22, 9) + 6.5)], 1.8 * bone, .5)
    light_ = U(lit, *studs, lower, seam).difference(ell(0, 0, 22, 20))
    if inside:
        light_ = U(light_, sl([(-40, _band_y(-40, -22, -9) - 6), (-10, _band_y(-10, -22, -9) - 7), (24, _band_y(24, -22, -9) - 6)], 2.0 * bone, .5))
    collet = ell(0, 0, 19, 17)
    prongs = U(*[gouge((math.cos(a) * 12, math.sin(a) * 11), (math.cos(a) * 20.5, math.sin(a) * 18.5), 3.2, .4) for a in [math.radians(d) for d in (-128, -52, 40, 142)]])
    out = [('k', U(mass, collet.buffer(1.5))), ('b', light_), ('b', prongs.difference(ell(0, 0, 14.5, 13)) if not empty else prongs)]
    if empty:
        out += [('d', ell(0, .5, 13, 11.5)), ('b', sl([(-11, -3), (-6, -9), (2, -11)], 2.2, .5)), ('k', P_((6, -12), (11, -9), (8, -6)))]
    return out


# ================================================================== the King
# The last king to wear the stone: long and gaunt, the crown on a brow sunk in shadow, lank
# hair to the shoulders, a long forked beard, a mantle with an ermine collar (bone, tailed
# in black) over a black robe to the ground. His face is left in the dark: a brow, the
# ridge of the nose and a cheekbone caught, two eyes that are only glints or nothing.
# Heads are cut with the stone at (0, 0); `lean` turns the head and crown about the stone.
def king_head(light, eyes='glint', mouth=0.0, seed=3400, beard=1.0, hair=1.0):
    """The head under the crown (no crown), stone's middle at (0, 0), the face turned a
    little to the left. eyes: 'glint', 'shut', 'holes', 'red' (taken: red threads).
    Returns (ink, bone, extra layers)."""
    r = random.Random(seed)
    face = S((-40, 4), (-44, 34), (-39, 64), (-29, 92), (-11, 114), (7, 110), (25, 90), (35, 62), (39, 30), (37, 4), (0, 10))

    def strands(root, tips, w0, seed_):
        rr = random.Random(seed_)
        out = []
        for (tx, ty) in tips:
            mx = (root[0] + tx) / 2 + rr.uniform(-4, 4)
            my = (root[1] + ty) / 2
            out.append(taper([root, (mx, my), (tx, ty)], w0 * rr.uniform(.85, 1.15), 1.2, n=6))
        return U(*out)
    hair_l = U(strands((-36, 4), [(-58, 118 * hair), (-66, 150 * hair), (-54, 164 * hair), (-46, 132 * hair)], 22, seed + 4),
               S((-36, -2), (-52, 20), (-58, 60), (-44, 70), (-38, 30)))
    hair_r = U(strands((34, 4), [(54, 112 * hair), (60, 146 * hair), (48, 156 * hair), (44, 124 * hair)], 20, seed + 5),
               S((34, -2), (48, 20), (54, 60), (42, 70), (36, 30)))
    bt = 186 * beard
    beard_ = U(strands((-2, 86), [(-30, bt - 50), (-22, bt - 10), (-12, bt + 8), (-4, bt - 18), (6, bt + 2), (16, bt - 30), (26, bt - 64)], 22, seed + 6),
               S((-34, 70), (-36, 100), (-20, 120), (14, 118), (30, 98), (30, 70), (0, 86)))
    ink = U(face, hair_l, hair_r, beard_)
    # the dark of the face: deep sockets, the shadow under the nose and the brow
    sockets = U(ell(-21, 40, 12, 8, -6), ell(18, 40, 11, 7.5, 6))
    under_nose = S((-14, 66), (-4, 62), (6, 68), (-4, 74))
    mouth_dark = S((-18, 84), (-4, 80), (12, 84), (2, 88 + mouth), (-10, 88 + mouth * .8))
    cuts = []
    face_lit = lambert((-1, 58), (42, 60), light, .9)
    cuts.append(model(face.difference(U(sockets, under_nose, mouth_dark).buffer(2.5)), face_lit, -14, 4.2, 3.0, seed + 1, thr=.5))
    # the brow's ridge and the nose's, caught
    L = np.array(light, float)
    L /= np.linalg.norm(L)
    sx = 1 if L[0] < 0 else -1
    cuts.append(sl([(-34 * sx, 28), (-22 * sx, 26), (-8 * sx, 30)], 3.4, .5))
    cuts.append(sl([(-3, 32), (-6, 48), (-9, 63)], 3.4, .45))
    # beard and hair in strands: lines down them, fat on the lit side
    beard_lit = lambert((0, 120), (44, 90), light, .6, cylinder=True)
    cuts.append(model(beard_.difference(mouth_dark.buffer(2)), beard_lit, 88, 5.0, 3.4, seed + 2, thr=.35, gamma=1.0))
    for h_, c_ in [(hair_l, (-60, 80)), (hair_r, (56, 80))]:
        cuts.append(model(h_, lambert(c_, (14, 90), light, .4, cylinder=True), 84, 5.2, 3.0, seed + 3, thr=.4, gamma=1.0))
    eye = []
    extra = []
    for ex, ey in [(-21, 41), (18, 41)]:
        if eyes == 'glint':
            eye.append(gouge((ex - 3, ey + 1.5), (ex + 3.5, ey + 1), 2.2, .3))
        elif eyes == 'red':
            extra.append(('r', sl([(ex - 4, ey + 2), (ex - 1, ey + 18), (ex + 2, ey + 34)], 2.6, .3)))
    rim_ = lit_rim(ink, light, 3.0, seed + 9, .35, run=(18, 50), gap=(6, 16))
    bone = U(*cuts, *eye, rim_).intersection(ink.buffer(-.6))
    return ink, bone, extra


def king_crowned(light, lean=0.0, eyes='glint', mouth=0.0, empty=False, seed=3400, crown_off=(0.0, 0.0, 0.0)):
    """Head and crown as layers, turned `lean` degrees about the stone. crown_off: the crown
    slipped (dx, dy, degrees) off the brow, the head left where it was."""
    ink, bone, extra = king_head(light, eyes, mouth, seed)
    C = crown_layers(empty=empty, light=light, seed=seed + 50)
    if crown_off != (0.0, 0.0, 0.0):
        C = moved(C, 1.0, crown_off[2], crown_off[0], crown_off[1])
    crown_ink = ink_of(C)
    out = [('k', ink), ('b', bone.difference(crown_ink.buffer(1.0)))]
    out += [(r_, g.difference(crown_ink.buffer(.5))) for r_, g in extra]
    out += C
    return moved(out, 1.0, lean) if lean else out


def ermine(y0, half, deep, seed, slope=0.0):
    """The ermine collar over the shoulders: a bone band sagging at the front and falling
    with the shoulders (`slope`), its edge torn, black tails set in it in staggered rows.
    Returns (bone band, black tails)."""
    r = random.Random(seed)
    xs = np.linspace(-half, half, 30)
    up = [(x, y0 + slope * abs(x) + deep * (1 - (x / half) ** 2) * .55 + r.uniform(-1.5, 1.5)) for x in xs]
    dn = [(x, y0 + slope * abs(x) + 34 + deep * (1 - (x / half) ** 2) + r.uniform(-3, 3) * (1 if abs(x) < half * .9 else 0)) for x in xs[::-1]]
    band = poly(up + dn)
    tails = []
    for row in range(2):
        for j in range(9):
            x = -half * .85 + j * half * .21 + (row * half * .1) + r.uniform(-3, 3)
            if abs(x) > half * .92:
                continue
            y = y0 + slope * abs(x) + deep * (1 - (x / half) ** 2) * (.6 + .3 * row) + 10 + row * 12
            tails.append(P_((x - 2.2, y), (x + 2.2, y), (x + 1, y + 7), (x, y + 10), (x - 1, y + 7)))
    return band, U(*tails).intersection(band.buffer(-1.5))


# ================================================================== the King's body
def king_body(kind, light, seed=3600):
    """The King below the head, stone's middle at (0, 0): shoulders under an ermine
    collar, a black mantle in long folds, cut with lines that follow it, fat where the
    light comes. kind: 'kneel' (the hands joined at the breast, the robe spread on the
    floor), 'stand' (the mantle falling straight past the foot of the screen), 'hang'
    (the shoulders dropped, the arms hanging, the hands open at the sides)."""
    r = random.Random(seed)
    if kind == 'kneel':
        mantle = S((-60, 112), (-128, 160), (-160, 220), (-190, 300), (-230, 370), (-310, 440), (310, 440), (230, 370), (190, 300), (160, 220), (128, 160), (60, 112), (0, 106))
        y0, half = 100.0, 132.0
    elif kind == 'stand':
        mantle = S((-60, 112), (-130, 162), (-160, 240), (-172, 340), (-180, 450), (180, 450), (172, 340), (160, 240), (130, 162), (60, 112), (0, 106))
        y0, half = 100.0, 134.0
    else:
        mantle = S((-50, 116), (-108, 170), (-118, 250), (-112, 350), (-120, 430), (-96, 476), (-70, 452), (-40, 480), (-6, 456), (30, 484), (62, 454), (96, 480),
                   (116, 430), (110, 350), (116, 250), (106, 170), (50, 116), (0, 110))
        y0, half = 104.0, 112.0
    band, tails = ermine(y0, half, 24, seed + 1, slope=.42)
    band = band.intersection(mantle.buffer(4))
    if kind == 'hang':
        band, tails = Polygon(), Polygon()
    lit0 = lambert((0, 280), (170, 220), light, .5, cylinder=True)
    # standing, the mantle goes dark toward the foot of the page, where the words are cut
    lit = (lambda x, y: lit0(x, y) * clip((330 - y) / 70)) if kind == 'stand' else lit0
    body = mantle.difference(band.buffer(1.5))
    cuts = [model(body.buffer(-2), lit, 88, 7.2, 3.4, seed + 2, thr=.5, gamma=1.2)]
    for x0, x1, l in [(-120, -150, .9), (-70, -84, .75), (-16, -20, .8), (40, 52, .7), (96, 118, .85)]:
        if kind == 'hang':
            x0, x1 = x0 * .75, x1 * .75
        end = 150 + 300 * l if kind != 'stand' or abs(x1) > 150 else min(150 + 300 * l, 310)
        cuts.append(sl([(x0, 150 + r.uniform(0, 30)), ((x0 + x1) / 2 + r.uniform(-6, 6), (150 + end) / 2), (x1, end)], r.uniform(3.4, 5.2), .45))
    hands = Polygon()
    arms = []
    if kind == 'kneel':
        for sx in (-1, 1):
            arms.append(taper([(sx * 104, 176), (sx * 88, 230), (sx * 34, 268)], 40, 30, n=6))
        hands = S((-15, 286), (-18, 254), (-9, 214), (0, 204), (9, 214), (18, 254), (15, 286))
    elif kind == 'hang':
        for sx in (-1, 1):
            arms.append(taper([(sx * 88, 172), (sx * 104, 240), (sx * 106, 320)], 32, 26, n=6))
        hands = U(*[S((sx * 108 - 12, 318), (sx * 108 + 12, 318), (sx * 112 + 10, 352), (sx * 106, 372), (sx * 100 - 6, 350)) for sx in (-1, 1)])
    arm_lit = [engrave(a, light, 3.2, seed + 10 + i, rows=2, gap=2.2, run=(20, 60)) for i, a in enumerate(arms)]
    ink = U(mantle, *arms)
    hand_dark = tone(hands, 80, lambda x, y: 1.0 + 2.6 * clip(.5 + .5 * (x * -light[0]) / 18), 3.6, seed + 20) if not hands.is_empty else Polygon()
    fingers = U(*[gouge((x, 222 + abs(x) * 2), (x * 1.2, 282), 1.4, .2) for x in (-5, 5)]) if kind == 'kneel' else Polygon()
    rim_ = lit_rim(ink, light, 3.2, seed + 30, .35, run=(30, 90), gap=(10, 30))
    bone = U(*cuts, *arm_lit, rim_).intersection(ink.buffer(-.8)).difference(band.buffer(2))
    # the fur in short black flicks falling down the band, thick on the shadow side
    fr = random.Random(seed + 40)
    flicks = []
    if not band.is_empty:
        bx0, by0, bx1, by1 = band.bounds
        for _ in range(int((bx1 - bx0) * 1.1)):
            x, y = fr.uniform(bx0, bx1), fr.uniform(by0, by1)
            shade = clip(.5 - .5 * (x * light[0]) / half)
            if fr.random() > .25 + .6 * shade:
                continue
            ln = fr.uniform(4, 8)
            flicks.append(gouge((x, y), (x + fr.uniform(-1.5, 1.5) + x * .02, y + ln), 1.1 + .9 * shade, .3))
    fur_lines = U(*flicks).intersection(band.buffer(-1.0)) if flicks else Polygon()
    out = [('k', U(ink, band.buffer(2))), ('b', bone), ('b', band.difference(fur_lines)), ('k', tails)]
    if not hands.is_empty:
        out += [('b', hands.difference(U(hand_dark, fingers)))]
    return out


def king_figure(kind, light, lean=0.0, eyes='glint', mouth=0.0, seed=3400, body_off=(0.0, 0.0)):
    """Head, crown and body as one print, the body laid `body_off` from the head's place."""
    body = king_body(kind, light, seed + 200)
    if body_off != (0.0, 0.0):
        body = moved(body, 1.0, 0.0, body_off[0], body_off[1])
    head = king_crowned(light, lean, eyes, mouth, seed=seed)
    head_ink = U(*[g for r_, g in head if r_ == 'k'])
    return [(r_, g.difference(head_ink.buffer(.6))) for r_, g in body] + head


# ================================================================== crows
def crow(pose, seed=7000):
    """A carrion crow facing -x, its feet's grip at (0, 0): a heavy beak, the throat's
    shag, a wedge of a tail; black, the feathers' edges lifted in short cuts. pose:
    'perch' hunched; 'peck' leaning down and forward, the beak driven in; 'pull' drawing
    back with its head up; 'land' its wings flung up over it, the feet reaching."""
    r = random.Random(seed)
    lean = {'perch': 0.0, 'peck': 34.0, 'pull': -14.0, 'land': -8.0, 'reach': -28.0, 'tear': -40.0}[pose]
    body = S((-30, -34), (-12, -46), (14, -44), (34, -30), (56, -18), (70, -10), (62, -6), (36, -12), (12, -6), (-10, -10), (-26, -20))
    tail = P_((40, -20), (84, -8), (88, -2), (78, 0), (36, -10))
    head_c = {'peck': (-46, -26), 'reach': (-40, -56), 'tear': (-30, -58)}.get(pose, (-34, -50))
    hx, hy = head_c
    head = U(ell(hx, hy, 12, 10), S((hx + 4, hy - 8), (hx + 14, hy + 4), (hx + 2, hy + 12), (hx - 6, hy + 6)))
    bdir = {'perch': (-1, .2), 'peck': (-.55, .85), 'pull': (-1, -.25), 'land': (-1, .1), 'reach': (-1, -.3), 'tear': (-1, .5)}[pose]
    bd = np.array(bdir) / np.linalg.norm(bdir)
    bn = np.array([-bd[1], bd[0]])
    tip = np.array([hx, hy]) + bd * 28
    beak = P_(tuple(np.array([hx, hy]) + bd * 4 + bn * 7.5), tuple(tip + bn * 1.4 + bd * -3), tuple(tip), tuple(tip - bn * 1.2), tuple(np.array([hx, hy]) + bd * 4 - bn * 6.5))
    neck = S((hx + 6, hy - 6), (-14, -46), (-6, -30), (hx + 6, hy + 10))
    legs = U(taper([(2, -10), (0, -2), (-2, 2)], 3.4, 2.4, n=3), taper([(12, -10), (10, -2), (8, 2)], 3.2, 2.2, n=3),
             *[gouge((x, 1.5), (x + d, 2.5), 1.6, .3) for x, d in [(-2, -9), (-2, 6), (8, -8), (8, 6)]])
    parts = [body, tail, head, beak, neck, legs]
    wing_cuts = []
    if pose == 'land':
        for sx, sy, a in [(-6, -40, -118), (18, -40, -64)]:
            ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
            wing = S((sx, sy), (sx + ca * 40 - 14, sy + sa * 40), (sx + ca * 86, sy + sa * 86), (sx + ca * 60 + 12, sy + sa * 54 + 10), (sx + 10, sy + 6))
            parts.append(wing)
            for k in range(5):
                f = .45 + k * .11
                p0 = (sx + ca * 86 * f, sy + sa * 86 * f)
                wing_cuts.append(gouge(p0, (p0[0] + 10, p0[1] + 14), 2.0, .4))
    ink = affinity.rotate(U(*parts), lean, origin=(4, -10))
    feathers = []
    for row in range(5):
        for k in range(7):
            x = -20 + k * 10 + row * 5 + r.uniform(-2, 2)
            y = -44 + row * 7 + (x + 16) * .42 + r.uniform(-1.5, 1.5)
            if not body.buffer(-2).contains(Point(x, y)) and not tail.contains(Point(x, y)):
                continue
            feathers.append(gouge((x, y), (x + r.uniform(9, 14), y + r.uniform(2, 4)), r.uniform(2.0, 3.0) * (1 - row * .15), .8))
    feathers += [gouge((hx + 6 + j * 3, hy + 8 + j * 2), (hx + 2 + j * 3, hy + 16 + j * 3), 1.8, .3) for j in range(3)]
    feathers = affinity.rotate(U(*feathers, *wing_cuts), lean, origin=(4, -10))
    eye = affinity.rotate(gouge((hx - 4, hy - 2), (hx + 1, hy - 3), 1.8, .2), lean, origin=(4, -10))
    beak_lit = affinity.rotate(sl([tuple(np.array([hx, hy]) + bd * 8 + bn * 3.4), tuple(tip + bn * .3)], 1.8, .5), lean, origin=(4, -10))
    rim_ = U(lit_rim(ink, (.3, -1), 3.4, seed + 3, .15, run=(14, 44), gap=(3, 8)), lit_rim(ink, (-.2, 1), 2.0, seed + 4, -.3, run=(8, 26), gap=(4, 10)))
    return [('k', ink), ('b', U(feathers, eye, beak_lit, rim_).intersection(ink.buffer(-.5)))]


for _p in ['perch', 'reach', 'tear', 'land']:
    register('cw_crow_%s' % _p, [-70, -170, 180, 180], (lambda p=_p: crow(p)))


# ================================================================== the forge
# The stone held in tongs over the anvil, where an iron crown waits: the world comes up
# under it (the camera goes down with the stone), the collet meets it, sparks; a hammer
# closes the prongs; the tongs open and go.
MOUTH = S((280, 210), (300, 110), (440, 84), (580, 112), (600, 210))


@piece('cr_world', [-1000, -300, 2000, 760])
def cr_world():
    reseed(8101)
    r = random.Random(8102)
    floor_y = 300.0
    wall = P_((-1000, -300), (1000, -300), (1000, floor_y), (-1000, floor_y))
    hood = P_((180, -300), (640, -300), (640, -60), (720, 40), (160, 40), (220, -60))
    hearth = P_((170, 40), (710, 40), (710, 260), (170, 260))
    mouth = MOUTH
    stones = []
    for row in range(11):
        y = -290 + row * 52
        x = -1000 + (row % 2) * 60 + r.uniform(-20, 0)
        while x < 1000:
            w = r.uniform(90, 150)
            stones.append(P_((x + 4, y + 4), (x + w - 4, y + 4 + r.uniform(-2, 2)), (x + w - 5, y + 48), (x + 5, y + 47)))
            x += w
    near_fire = lambda x, y: clip(1.25 - math.hypot((x - 440) / 520, (y - 150) / 420))
    stone_lit = []
    for i, s in enumerate(stones):
        c = s.centroid
        k = near_fire(c.x, c.y)
        if k > .08:
            stone_lit.append(engrave(s, (.9 if c.x < 440 else -.9, .2), 2.4 * (.4 + k), 8110 + i, rows=1 if k < .5 else 2, min_dot=.3, run=(20, 60)))
    faces = U(*stones).buffer(-3)
    stone_lit.append(gouges(faces, lambda x, y: .2 + .4 * clip(1 - abs(x + 60) / 420) + 2.0 * near_fire(x, y) ** 1.2, 8111, 0.0, 4.2, (6, 22), (2, 8), least=.5, wobble=8))
    stone_lit.append(gouges(faces, lambda x, y: 1.6 * clip((near_fire(x, y) - .5) / .5), 8112, -35.0, 5.0, (5, 14), (4, 10), least=.5, wobble=6))
    anvil = U(P_((-150, 40), (150, 40), (150, 74), (96, 84), (70, 150), (130, 210), (150, 300), (-150, 300), (-130, 210), (-70, 150), (-96, 84), (-150, 74)),
              S((-150, 42), (-240, 50), (-300, 62), (-232, 70), (-150, 74)))
    anvil = affinity.scale(anvil, ANVIL_S, ANVIL_S, origin=(0, 40))
    anvil_lit = U(affinity.scale(sl([(-286, 60), (-200, 46), (-60, 41.5), (90, 42)], 4.4, .4), ANVIL_S, ANVIL_S, origin=(0, 40)),
                  engrave(anvil, (.8, -.4), 3.0, 8120, rows=2, run=(20, 70)),
                  gouges(anvil.buffer(-3), lambda x, y: 2.2 * clip((x + 60) / 300) ** 1.2, 8121, 90.0, 4.0, (6, 20), (3, 8), least=.5, wobble=3))
    floor = P_((-1000, floor_y), (1000, floor_y), (1000, 480), (-1000, 480))
    flags = gouges(floor.difference(anvil.buffer(3)), lambda x, y: .3 + 2.6 * near_fire(x, y) ** 1.3, 8130, 0.0, 5.0, (10, 36), (2, 9), least=.5, wobble=3,
                   scale=lambda x, y: .6 + (y - floor_y) / 180)
    tools = []
    for x, kind in [(-560, 'tongs'), (-480, 'hammer'), (-420, 'hammer'), (-660, 'rasp')]:
        if kind == 'tongs':
            tools.append(U(taper([(x, -120), (x - 10, 40)], 5, 3, n=3), taper([(x, -120), (x + 12, 40)], 5, 3, n=3), ell(x, -126, 7)))
        elif kind == 'hammer':
            tools.append(U(taper([(x, -100), (x, 20)], 5.4, 4.2, n=3), P_((x - 18, 20), (x + 18, 20), (x + 16, 44), (x - 16, 44))))
        else:
            tools.append(taper([(x, -110), (x + 4, 30)], 9, 6, n=3))
    pegs = U(*[ell(x, -128, 4) for x in (-560, -480, -420, -660)])
    tools_lit = engrave(U(*tools), (1, -.2), 2.2, 8140, rows=1, run=(16, 50))
    dark = U(hood, hearth)
    near = [s for s in stones if near_fire(s.centroid.x, s.centroid.y) > .12]
    return [('k', wall), ('b', U(*stone_lit).difference(dark.buffer(4)).difference(anvil.buffer(3))),
            ('k', U(dark, anvil, *tools, pegs)), ('b', flags), ('b', U(anvil_lit, tools_lit))]


def forge_fire(k):
    """The fire in the forge's mouth, three drawings of its boil: tongues of red with
    bone hearts, black rimmed, coals, sparks going up the hood."""
    rims, reds, hearts = [], [], []
    r = random.Random(8200 + k)
    for j in range(7):
        x = 310 + j * 44 + r.uniform(-10, 10)
        h = r.uniform(70, 150) * (1.25 - abs(j - 3) / 6)
        body = tongue(x, 214, h, r.uniform(26, 40), r.uniform(-.25, .25), r.uniform(.4, .9), k * 2.1 + j, 8210 + k * 20 + j)
        rims.append(body.buffer(2.6))
        reds.append(body)
    coals = U(*[ell(290 + j * 26 + r.uniform(-6, 6), 214 + r.uniform(-4, 4), r.uniform(9, 15), r.uniform(5, 8)) for j in range(13)])
    sparks_ = U(*[gouge((x, y), (x + r.uniform(-4, 4), y - r.uniform(6, 14)), 1.8, .3) for x, y in [(r.uniform(300, 580), r.uniform(-20, 90)) for _ in range(16)]])
    body = U(*reds, *hearts)
    licks = gouges(body.buffer(-3), lambda x, y: 2.4 * clip((212 - y) / 70) ** .7, 8230 + k, -90.0, 6.0, (10, 30), (6, 16), least=.6, wobble=14, bow=.15)
    cracks = U(*[gouge((290 + j * 26 - 6, 214 + (j % 3) - 2), (290 + j * 26 + 5, 212 - (j % 2) * 2), 1.6, .3) for j in range(13)])
    glow = gouges(MOUTH, lambda x, y: .4 + 2.4 * clip((y - 60) / 150) ** 1.2, 8240, 0.0, 4.4, (8, 24), (3, 8), least=.5, wobble=5)
    return [('b', glow.difference(U(*rims).buffer(2))), ('k', U(*rims)), ('b', body.difference(licks)), ('k', coals), ('b', coals.buffer(-2.2).difference(cracks)), ('b', sparks_)]


for _k in range(3):
    register('cr_fire%d' % _k, [260, -40, 380, 280], (lambda k=_k: forge_fire(k)))


@piece('cr_crown', [-80, -100, 160, 140])
def cr_crown():
    return crown_layers(inside=True, light=(.8, -.6), seed=8300, bone=1.5)


def tongs(open_):
    """Smith's tongs from the upper right: the jaws round the stone, the reins crossing
    at a rivet and running up out of the screen."""
    a = 9.0 if open_ else 0.0
    out_ink, out_lit = [], []
    for sx in (-1, 1):
        jaw = S((sx * 18, -14), (sx * 25, -2), (sx * 23, 12), (sx * 17, 18), (sx * 14, 8), (sx * 17, -4))
        rein = taper([(sx * 20, -10), (sx * 34 + 30, -60), (60 + sx * 6, -110), (250 + sx * 26, -360), (460 + sx * 40, -620)], 13, 19, n=6)
        g = affinity.rotate(U(jaw, rein), a * sx, origin=(60, -110))
        out_ink.append(g)
        out_lit.append(engrave(g, (.6, -.8) if sx < 0 else (.9, .3), 2.4, 8400 + sx, rows=1, run=(20, 70)))
    rivet = ell(60, -110, 9)
    ink = U(*out_ink, rivet)
    return [('k', ink.difference(stone_shape().buffer(2.0))), ('b', U(*out_lit, gouge((56, -114), (64, -112), 2.0)).intersection(ink.buffer(-.4)))]


register('cr_tongs0', [-60, -640, 560, 680], lambda: tongs(False))
register('cr_tongs1', [-60, -640, 560, 680], lambda: tongs(True))


@piece('cr_hammer', [-120, -300, 200, 340])
def cr_hammer():
    """A smith's hammer, its face at (0, 0) striking left to right, the haft up and back."""
    head = P_((-70, -16), (0, -20), (2, 18), (-70, 16), (-78, 0))
    haft = taper([(-36, -14), (-60, -120), (-90, -290)], 12, 15, n=4)
    ink = U(head, haft)
    lit = U(sl([(-72, -12), (-36, -17), (-2, -17)], 3.4, .45), engrave(haft, (-.9, -.3), 2.4, 8500, rows=1, run=(30, 80)), gouge((-2, -14), (-2, 14), 2.2))
    return [('k', ink), ('b', lit.intersection(ink.buffer(-.4)))]


def sparks(k):
    """Sparks thrown off where iron meets: bone slivers flying out and falling, red ones."""
    r = random.Random(8600)
    out, red = [], []
    for j in range(26):
        a = math.radians(r.uniform(-175, -5) if j % 3 else r.uniform(-40, 220))
        d0 = 20 + k * 34 * r.uniform(.7, 1.3)
        l = r.uniform(10, 26) * (1.2 - k * .25)
        p0 = (math.cos(a) * d0, math.sin(a) * d0 + 10 * k * k)
        p1 = (p0[0] + math.cos(a) * l, p0[1] + math.sin(a) * l + 4 * k)
        out.append(gouge(p0, p1, r.uniform(1.6, 3.0), r.uniform(-1, 1)))
    return [('b', U(*out).difference(ell(0, 0, 18, 16)))]


for _k in range(3):
    register('cr_spark%d' % _k, [-200, -200, 400, 300], (lambda k=_k: sparks(k)))


CROWN_ON_ANVIL = -25.0      # the anvil's face under the crown's foot, from the stone
ANVIL_S = 1.8               # the anvil cut up to take the crown at FORGE_S
FORGE_S = 1.8               # the crown, tongs, hammer and stone come up to this with the anvil


def beat_crown():
    frames = []
    n = 46
    for i in range(n):
        u = min(1.0, i / 13)
        oy = 200 * (1 - u) ** 2
        fire = 'cr_fire%d' % ((i // 2) % 3)
        sc = 1 + (FORGE_S - 1) * u * u
        wy = oy + (CROWN_ON_ANVIL + 40) * sc - 40
        f = [('cr_world', 0, wy), (fire, 0, wy), ('cr_crown', 0, oy, sc)]
        if i in (14, 15, 16):
            f.append(('cr_spark%d' % (i - 14), -40 * sc, 0, sc))
        hammer = {17: (-250, -150, -34), 18: (-240, -140, -34), 19: (-170, -80, -12), 20: (-66, -6, 6), 21: (-120, -50, -6), 22: (-220, -130, -28)}.get(i)
        if hammer:
            f.append(('cr_hammer', hammer[0] * sc, hammer[1] * sc, sc, hammer[2]))
        if i in (20, 21, 22):
            f.append(('cr_spark%d' % (i - 20), -62 * sc, -2 * sc, sc))
        if i < 26:
            f.append(('cr_tongs0', 0, 0, sc))
        elif i < 35:
            k = i - 26
            f.append(('cr_tongs1', 26 * k * sc, -34 * k * sc, sc))
        f.append(('t_stone', 0, 0, sc))
        frames.append(f)
    BEATS['crown'] = dict(len=n / 12.0, hold=14, frames=frames)


beat_crown()


# ================================================================== the kings kneel
# Under the Church's light the kings kneel, crowns bowed; the King nearest us with the
# stone in his crown, his eyes shut, his hands joined. The light comes down through a
# high window in shafts of the Church's ink; the far kings bow in their rows.
@piece('kn_king', [-320, -90, 640, 540])
def kn_king():
    return king_figure('kneel', (-.3, -1.0), eyes='shut', seed=3400)


def far_king(bow, seed):
    """A king kneeling far off, in profile facing -x: a black mass of mantle over his
    heels, the back bowed, the hands joined before the face, crowned; the window's light
    on his shoulders and down the mantle's folds, cut in gouges that follow its fall."""
    b = 1.0 if bow else 0.0
    hip = (8.0, -34.0)
    up = lambda p: turn_pt(p, -24 * b, hip)
    upper = [up(q) for q in [(-34, -40), (-26, -66), (-14, -80), (4, -82), (18, -70), (28, -48)]]
    mantle = S((-40, -2), (-46, -18), *upper, (34, -24), (52, -8), (72, 0), (10, 4))
    hc = up((-8, -94))
    head = ell(hc[0], hc[1], 10, 12, -24 * b)
    crown = P_((-11, -6), (-10, -18), (-6, -10), (-1, -21), (3, -10), (8, -18), (10, -6)).buffer(.8)
    crown = affinity.translate(affinity.rotate(crown, -24 * b, origin=(0, 0)), hc[0], hc[1] - 8)
    h0, h1 = up((-26, -60)), up((-40, -74))
    hands = taper([h0, h1], 7, 5, n=3)
    ink = U(mantle, head, crown, hands)
    lit = lambert((-6, -50), (44, 50), (-.6, -1), .5)
    folds = gouges(mantle.buffer(-1.5), lambda x, y: 2.0 * clip((lit(x, y) - .35) / .65) ** .9, seed, 0.0, 3.0, (6, 16), (1.5, 4),
                   least=.45, wobble=5, turn=lambda x, y: 96 + 18 * clip((x - 10) / 50), bow=.08)
    cut_ = U(folds, lit_rim(ink, (-.6, -1), 2.4, seed + 1, .25, run=(12, 40), gap=(3, 8)), crown.buffer(-1.0), hands.buffer(-1.4),
             gouge((hc[0] - 6, hc[1] - 2), (hc[0] - 2, hc[1] + 6), 1.6, .3))
    return [('k', ink), ('b', cut_.intersection(ink.buffer(-.4)))]


KN_FAR = [(-420, 250, .95, 8701), (-600, 196, .78, 8702), (-760, 160, .64, 8703), (430, 246, .92, 8704), (610, 192, .76, 8705), (770, 158, .62, 8706)]


def kn_far(bow):
    out = []
    for x, y, s, seed in KN_FAR:
        L = far_king(bow, seed)
        if x > 0:
            L = moved(L, 1.0, 0, 0, 0, flipx=True)
        out += moved(L, s * 1.6, 0, x, y)
    return [('k', U(*[g for r_, g in out if r_ == 'k'])), ('b', U(*[g for r_, g in out if r_ == 'b']))]


register('kn_far0', [-900, -40, 1800, 320], lambda: kn_far(False))
register('kn_far1', [-900, -40, 1800, 320], lambda: kn_far(True))


@piece('kn_nave', [-1000, -320, 2000, 780])
def kn_nave():
    """The nave: pillars going up into the dark in the second black, the floor's flags
    caught where the light falls."""
    reseed(8801)
    pillars = []
    lit = []
    for i, x in enumerate([-860, -560, 560, 860]):
        w = 80 if abs(x) < 700 else 110
        p = P_((x - w / 2, -320), (x + w / 2, -320), (x + w / 2, 300), (x - w / 2, 300))
        pillars.append(p)
        sg = 1 if x < -300 else -1
        lit.append(engrave(p, (-1, -.1) if x > 0 else (1, -.1), 3.0, 8810 + i, rows=2, run=(40, 120)))
        lit.append(gouges(p.buffer(-3), lambda X, Y, px=x, w=w, sg=sg: .35 + 1.9 * clip(1 - abs(X - (px + sg * w * .3)) / (w * .45)), 8815 + i, 90.0, 4.0,
                          (10, 34), (3, 9), least=.5, wobble=2))
    floor = P_((-1000, 220), (1000, 220), (1000, 460), (-1000, 460))
    pool = lambda x, y: clip(1.2 - math.hypot((x + 40) / 520, (y - 300) / 90))
    wall = P_((-1000, -320), (1000, -320), (1000, 220), (-1000, 220)).difference(U(*pillars).buffer(2))
    courses = gouges(wall, lambda x, y: .3 + 1.5 * clip(1.1 - math.hypot((x + 120) / 700, (y - 120) / 330)) ** 1.4, 8819, 0.0, 5.2, (10, 40), (2, 8), least=.5, wobble=2)
    flags = gouges(floor, lambda x, y: .3 + 2.8 * pool(x, y) ** 1.2, 8820, 0.0, 5.0, (12, 40), (2, 8), least=.5, wobble=3, scale=lambda x, y: .6 + (y - 220) / 200)
    joints = U(*[gouge((x0, 226), (x0 * 1.9, 460), 1.6 * clip(pool(x0, 300) + .2), .3) for x0 in range(-900, 901, 150)])
    return [('k', U(*pillars)), ('b', U(*lit, courses)), ('b', flags.difference(joints.buffer(1.5)))]


def kn_light(k):
    """The Church's light down from the high window: shafts in its ink, cut along their
    fall in broken lines that boil a little, three drawings."""
    r = random.Random(8900 + k)
    out = []
    src = np.array([-700.0, -420.0])
    for j in range(7):
        tgt = np.array([-260 + j * 90 + r.uniform(-20, 20), 420.0])
        d = tgt - src
        L = np.linalg.norm(d)
        d /= L
        n_ = np.array([-d[1], d[0]])
        for q in range(3):
            off = r.uniform(-16, 16)
            a = r.uniform(.15, .35)
            while a < .95:
                b_ = min(.98, a + r.uniform(.08, .2))
                p0 = src + d * L * a + n_ * off
                p1 = src + d * L * b_ + n_ * off
                out.append(gouge(tuple(p0), tuple(p1), r.uniform(1.6, 3.2) * (1.1 - a * .6), r.uniform(-1, 1)))
                a = b_ + r.uniform(.04, .12)
    return [('c', U(*out))]


for _k in range(3):
    register('kn_light%d' % _k, [-1000, -320, 2000, 780], (lambda k=_k: kn_light(k)))


def beat_kneel():
    frames = []
    n = 44
    for i in range(n):
        bow = 1 if i >= 14 else 0
        frames.append([('kn_nave', 0, 0), ('kn_far%d' % bow, 0, 0), ('kn_light%d' % ((i // 3) % 3), 0, 0), ('kn_king', 0, 0), ('t_stone', 0, 0)])
    BEATS['kneel'] = dict(len=n / 12.0, hold=20, frames=frames)


beat_kneel()


# ================================================================== the daughter
# The King stands and looks on: behind him her land burns, the keep on its crag with fire
# in its windows and at its head, smoke going over, ash and embers in the air. She is not
# seen.
@piece('dt_king', [-240, -90, 480, 560])
def dt_king():
    return king_figure('stand', (.7, -.5), eyes='holes', seed=3400)


@piece('dt_land', [-1000, -320, 2000, 780])
def dt_land():
    reseed(9101)
    r = random.Random(9102)
    hz = lambda x: 150 + 14 * math.sin(x * .006 + .4) + 8 * math.sin(x * .019)
    xs = np.linspace(-1000, 1000, 200)
    land = poly([(x, hz(x)) for x in xs] + [(1000, 460), (-1000, 460)])
    kx = 480.0
    crag = S((kx - 200, hz(kx - 200) + 4), (kx - 120, 80), (kx - 70, 30), (kx + 60, 24), (kx + 110, 60), (kx + 190, hz(kx + 190) + 4))
    keep = U(P_((kx - 50, 34), (kx - 50, -120), (kx + 40, -120), (kx + 40, 34)),
             *[P_((kx - 50 + j * 18, -120), (kx - 40 + j * 18, -120), (kx - 40 + j * 18, -134), (kx - 50 + j * 18, -134)) for j in range(5)],
             P_((kx + 40, 34), (kx + 40, -40), (kx + 110, -40), (kx + 110, 34)))
    broken = P_((kx + 70, -40), (kx + 84, -62), (kx + 96, -46), (kx + 110, -58), (kx + 110, -40))
    windows = U(*[P_((kx + dx, dy), (kx + dx + 8, dy), (kx + dx + 8, dy + 16), (kx + dx, dy + 16)) for dx, dy in [(-30, -90), (2, -90), (-14, -40), (66, -18)]])
    # the smoke: a long black river going over to the left, rolling, cut in long gouges
    # that swirl with it, its belly caught by the fire under it
    sx0 = kx - 10
    s_t = lambda x: clip((sx0 - x) / 1500)
    s_cy = lambda x: -160 - 230 * s_t(x) + 50 * math.sin(s_t(x) * 5)
    s_hw = lambda x: 40 + 120 * s_t(x) ** .8
    spts = [(sx0 - 1500 * t, s_cy(sx0 - 1500 * t)) for t in np.linspace(0, 1, 16)]
    smoke = taper(spts, 70, 280, n=6).union(ell(sx0, -150, 40, 30)).buffer(14).buffer(-14)

    def s_turn(x, y):
        t = s_t(x)
        dy = (s_cy(x - 6) - s_cy(x + 6)) / 12
        return 180 + math.degrees(math.atan(dy)) + 38 * math.sin(x * .016 + y * .028)

    def s_w(x, y):
        under = clip((y - s_cy(x)) / (2 * s_hw(x)) + .5)
        return (.3 + 2.6 * under ** 1.6) * clip(1.15 - s_t(x)) * (.8 + .2 * math.sin(x * .03))
    smoke_lit = gouges(smoke.buffer(-2), s_w, 9110, 180.0, 4.6, (18, 60), (3, 10), least=.45, wobble=6, turn=s_turn, bow=.2)
    trees = []
    for j, (x, h) in enumerate([(-700, 120), (-560, 90), (-330, 70), (240, 60), (800, 100)]):
        y = hz(x) + 4
        trunk = taper([(x, y), (x + 4, y - h)], 7, 2, n=3)
        limbs = U(*[taper([(x + 2, y - h * f), (x + 2 + sgn * h * .35, y - h * (f + .25))], 4, 1, n=3) for f, sgn in [(.5, -1), (.65, 1), (.8, -1)]])
        trees.append(U(trunk, limbs))
    py = hz(-200)
    pole = U(taper([(-200, py + 4), (-196, py - 84)], 5, 3.4, n=3), taper([(-196, py - 84), (-160, py - 60)], 3.4, 2.4, n=3))
    cloth = S((-196, py - 80), (-186, py - 40), (-178, py - 20), (-190, py - 10), (-200, py - 34))
    glow = lambda x, y: clip(1.25 - math.hypot((x - kx) / 900, (y - 140) / 260))
    fields = gouges(land, lambda x, y: (.3 + 2.4 * glow(x, y) ** 2.0 * clip(1 - (y - hz(x)) / 240)) * clip((y - hz(x)) / 8), 9120, 0.0, 4.4, (8, 30), (2, 8),
                    least=.5, wobble=4, scale=lambda x, y: .55 + clip((y - hz(x)) / 260))
    air = P_((-1000, -320), (1000, -320), (1000, 200), (-1000, 200)).difference(land.buffer(1.5)).difference(smoke.buffer(3))
    sky_glow = lambda x, y: clip(1.15 - math.hypot((x - kx) / 620, (y + 40) / 300)) ** 1.4 * .95 + .12 * clip((y + 120) / 300)
    sky = night(air, sky_glow, 9121, spacing=6.0, wmax=2.6, base=.12)
    rims = []
    x = -980
    while x < 980:
        l = r.uniform(40, 120)
        if r.random() < .7:
            rims.append(gouge((x, hz(x) + 3), (x + l, hz(x + l) + 3), 3.6 * glow(x, 150) + .6, r.uniform(-1, 1)))
        x += l + r.uniform(10, 60)
    keep_lit = engrave(U(keep, crag), (-1, .3), 2.8, 9130, rows=2, run=(16, 60))
    dark = U(crag, keep, *trees, pole, cloth)
    return [('b', sky.difference(dark.buffer(3))), ('k', smoke), ('b', smoke_lit), ('k', U(land, dark)), ('b', U(fields, *rims).difference(dark.buffer(2))),
            ('b', keep_lit.difference(broken.buffer(1))), ('k', broken), ('b', windows)]


def dt_fire(k):
    """Fire at the keep's head and in the breach, three drawings."""
    r = random.Random(9200 + k)
    kx = 480.0
    rims, reds, hearts = [], [], []
    for j in range(6):
        x = kx - 46 + j * 18 + r.uniform(-4, 4)
        body = tongue(x, -130, r.uniform(50, 110), r.uniform(18, 26), r.uniform(-.35, -.1), r.uniform(.4, .8), k * 2.1 + j, 9210 + k * 10 + j)
        rims.append(body.buffer(2.4))
        reds.append(body)
    for j in range(3):
        x = kx + 74 + j * 14
        body = tongue(x, -44, r.uniform(34, 56), 16, -.25, .6, k * 2.1 + j, 9250 + k * 10 + j)
        rims.append(body.buffer(2.2))
        reds.append(body)
    body = U(*reds)
    licks = gouges(body.buffer(-2.4), lambda x, y: 1.6, 9260 + k, -90.0, 5.0, (8, 22), (5, 12), least=.6, wobble=14, bow=.15)
    return [('k', U(*rims)), ('b', body.difference(licks))]


for _k in range(3):
    register('dt_fire%d' % _k, [360, -280, 260, 260], (lambda k=_k: dt_fire(k)))


@piece('dt_ash', [-1000, -360, 2000, 900])
def dt_ash():
    """Ash and embers coming down, scattered; drawn twice, one over the other, so it
    falls without a seam."""
    r = random.Random(9300)
    ash, emb = [], []
    for j in range(110):
        x, y = r.uniform(-990, 990), r.uniform(-350, 520)
        if abs(x) < 150 and -90 < y < 420:
            continue
        s = r.uniform(1.6, 3.6)
        a = r.uniform(0, math.pi)
        g = gouge((x, y), (x + math.cos(a) * s * 2, y + math.sin(a) * s), s * .8, .3)
        (emb if j % 6 == 0 else ash).append(g)
    return [('b', U(*ash, *emb))]


def beat_daughter():
    frames = []
    n = 44
    for i in range(n):
        fall = (i * 3.0) % 435
        frames.append([('dt_land', 0, 0), ('dt_fire%d' % ((i // 2) % 3), 0, 0), ('dt_ash', 0, fall - 435), ('dt_ash', 0, fall),
                       ('dt_king', 0, 0), ('t_stone', 0, 0)])
    BEATS['daughter'] = dict(len=n / 12.0, hold=12, frames=frames)


beat_daughter()


# ================================================================== the rope
# The King hanged from a bough, his head fallen to the side, the crown still on it; he
# turns a little on the rope. The camera holds the stone, so the bough and the night
# swing round him. ROPE_B is the rope's knot on the bough, from the stone.
ROPE_B = np.array([70.0, -250.0])
HANG_LEAN = -24.0
HANG_OFF = (40.0, 24.0)


@piece('rp_king', [-260, -300, 520, 780])
def rp_king():
    """The rope is lit bone with its lay cut black, so it reads on the night: it comes
    down behind the head to the hangman's coil at the side of the neck, the turns of the
    coil banded, and the noose's end goes under the beard."""
    fig = king_figure('hang', (-.5, -1.0), lean=HANG_LEAN, eyes='shut', mouth=4, seed=3400, body_off=HANG_OFF)
    fig_ink = U(*[g for r_, g in fig if r_ == 'k'])
    COIL0, COIL1 = np.array([60.0, 6.0]), np.array([66.0, 70.0])
    line = [tuple(COIL0), (64, -90), (68, -190), tuple(ROPE_B)]
    rope = taper(line, 10.0, 8.0, n=8)
    pts = np.array(spline(line, closed=False, n=8))
    seg = np.cumsum(np.r_[0, np.hypot(*np.diff(pts, axis=0).T)])
    lay = []
    for s_ in np.arange(6.0, seg[-1] - 4, 7.0):
        x, y = np.interp(s_, seg, pts[:, 0]), np.interp(s_, seg, pts[:, 1])
        lay.append(gouge((x - 5.5, y + 3.0), (x + 5.5, y - 3.5), 1.8, .25))
    rope_lit = rope.difference(U(*lay)).difference(fig_ink.buffer(1.2))
    # the coil: a barrel of turns at the side of the neck, over the head
    ax = (COIL1 - COIL0) / np.linalg.norm(COIL1 - COIL0)
    nx = np.array([ax[1], -ax[0]])
    coil = P_(*[tuple(p) for p in (COIL0 + nx * 10, COIL1 + nx * 11, COIL1 - nx * 11, COIL0 - nx * 10)]).buffer(2.5)
    turns = U(*[gouge(tuple(COIL0 + ax * t - nx * 12), tuple(COIL0 + ax * (t + 3.5) + nx * 12), 2.4, .5)
                for t in np.arange(7.0, 64.0, 7.5)])
    noose = taper([tuple(COIL1 - ax * 4), (40, 104), (6, 120), (-26, 108)], 8.0, 6.0, n=6)
    noose_lay = U(*[gouge((x - 4, y - 3), (x + 4, y + 3.5), 1.6, .2) for x, y in [(50, 92), (36, 107), (22, 114), (8, 118), (-8, 116)]])
    return ([('k', rope.buffer(1.5).difference(fig_ink)), ('b', rope_lit)] + fig +
            [('k', U(coil.buffer(1.5), noose.buffer(1.5))), ('b', coil.difference(turns)), ('b', noose.difference(noose_lay))])


@piece('rp_bough', [-1000, -420, 2000, 300])
def rp_bough():
    """The bough across the top, twigs off it, the rope's turns round it at ROPE_B."""
    reseed(9401)
    bx, by = ROPE_B
    bough = taper([(-1000, by - 70), (-500, by - 40), (bx, by - 8), (500, by - 40), (820, by - 110)], 46, 14, n=8)
    twigs = []
    r = random.Random(9402)
    for x in [-760, -520, -300, -140, 260, 420, 640]:
        y = by - 30 - 20 * math.cos(x / 600)
        twigs.append(taper([(x, y), (x + r.uniform(-60, 60), y - r.uniform(60, 140)), (x + r.uniform(-100, 100), y - r.uniform(120, 200))], 12, 2, n=4))
        if r.random() < .6:
            twigs.append(taper([(x, y + 6), (x + r.uniform(30, 70), y + r.uniform(30, 60))], 7, 1.5, n=3))
    turns = U(*[gouge((bx - 14 + j * 6, by - 30), (bx - 10 + j * 6, by + 6), 7, .4) for j in range(4)])
    ink = U(bough, *twigs)
    lit = U(engrave(ink, (-.4, -1), 3.0, 9410, rows=2, run=(30, 100)), *[gouge((bx - 13 + j * 6, by - 24), (bx - 11 + j * 6, by - 2), 2.0, .3) for j in range(4)])
    return [('k', U(ink, turns)), ('b', lit.intersection(U(ink, turns).buffer(-.5)))]


@piece('rp_sky', [-1100, -500, 2200, 1000])
def rp_sky():
    """The night behind him, no moon: knife lines across it, closer and finer low down
    where a little light is left, dying out above; a few stars."""
    reseed(9501)
    r = random.Random(9502)
    reg = P_((-1100, -500), (1100, -500), (1100, 500), (-1100, 500))
    stars = U(*[nick_star(r.uniform(-1080, 1080), r.uniform(-480, -40), r.uniform(1.8, 3.4), 9510 + j) for j in range(28)])
    glow = lambda x, y: clip((y + 60) / 520) ** 1.6 * clip(1.2 - abs(x) / 1100) * (.8 + .2 * math.sin(x * .01 + y * .02))
    worked = night(reg.difference(stars.buffer(6)), glow, 9503, spacing=6.0, wmax=2.6, base=.1)
    return [('b', U(worked, stars))]


@piece('rp_crows', [-1000, -460, 2000, 260])
def rp_crows():
    """Two crows waiting on the bough, hunched."""
    out = []
    bx, by = ROPE_B
    for x, s, flip in [(-380, 1.0, False), (330, .9, True)]:
        y = by - 30 - 20 * math.cos(x / 600) - 16
        L = crow('perch', 7100 + int(x))
        if flip:
            L = moved(L, 1.0, 0, 0, 0, flipx=True)
        out += moved(L, s, 0, x, y)
    return [('k', U(*[g for r_, g in out if r_ == 'k'])), ('b', U(*[g for r_, g in out if r_ == 'b']))]


def sway_at(t, amp=2.6, period=3.4):
    return amp * math.sin(2 * math.pi * t / period)


def world_off(theta):
    """Where the world (laid out from the stone at rest) goes when he has swung `theta`
    degrees about ROPE_B: the camera keeps the stone still."""
    a = math.radians(theta)
    R = np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
    d = R @ ROPE_B - ROPE_B
    return float(d[0]), float(d[1])


def beat_rope():
    frames = []
    n = 46
    for i in range(n):
        th = sway_at(i * STEP)
        wx, wy = world_off(th)
        frames.append([('rp_sky', wx * .4, wy * .4), ('rp_bough', wx, wy), ('rp_crows', wx, wy), ('rp_king', 0, 0, 1.0, th), ('t_stone', 0, 0)])
    BEATS['rope'] = dict(len=n / 12.0, hold=0, frames=frames)


beat_rope()


# ================================================================== the crows
# Dawn: the same bough and the same King, the sway nearly gone. A crow comes down onto
# the crown and drives its beak into his eye; it draws back with a red thread.
@piece('cw_sky', [-1100, -500, 2200, 1000])
def cw_sky():
    """Dawn: a low band of grey light under the night, cut in lines that close up toward
    the land, a dark land along the foot."""
    reseed(9601)
    reg = P_((-1100, -500), (1100, -500), (1100, 500), (-1100, 500))
    hz = lambda x: 300 + 10 * math.sin(x * .007)
    land = poly([(x, hz(x)) for x in np.linspace(-1100, 1100, 100)] + [(1100, 500), (-1100, 500)])
    band = P_((-1100, 230), (1100, 230), (1100, 320), (-1100, 320)).difference(land)
    glow = lambda x, y: clip((y + 140) / 440) ** 1.7 * (.85 + .15 * math.sin(x * .008))
    worked = night(reg.difference(land.buffer(2)), glow, 9603, spacing=5.6, wmax=2.8, base=.15)
    ground = gouges(land.buffer(-2), lambda x, y: .35 + 1.4 * clip(1 - (y - hz(x)) / 60) ** 1.5, 9604, 0.0, 4.0, (8, 26), (3, 9), least=.5, wobble=4)
    return [('k', land), ('b', U(worked, ground))]


@piece('cw_eyes', [-60, -20, 120, 140])
def cw_eyes():
    """His eye taken: red threads out of the sockets and down the cheek (the head lolled
    as on the rope)."""
    out = [sl([(ex - 4, ey + 2), (ex - 1, ey + 18), (ex + 2, ey + 36)], 2.8, .3) for ex, ey in [(-21, 41), (18, 41)]]
    return [('r', affinity.rotate(U(*out), HANG_LEAN, origin=(0, 0)))]


CROW_PERCH = (-104.0, 96.0)
CROW_S = 1.6


def beat_crows():
    frames = []
    n = 52
    for i in range(n):
        th = sway_at(i * STEP, amp=.9, period=4.0)
        wx, wy = world_off(th)
        f = [('cw_sky', wx * .4, wy * .4), ('rp_bough', wx, wy), ('rp_king', 0, 0, 1.0, th)]
        if i >= 30:
            f.append(('cw_eyes', 0, 0, 1.0, th))
        if i < 8:
            k = (8 - i) / 8
            c = ('cw_crow_land', CROW_PERCH[0] - 160 * k, CROW_PERCH[1] - 220 * k * k)
        elif i < 14:
            c = ('cw_crow_perch', CROW_PERCH[0], CROW_PERCH[1])
        elif i < 30:
            c = ('cw_crow_reach' if (i - 14) % 6 < 3 else 'cw_crow_perch', CROW_PERCH[0], CROW_PERCH[1])
        else:
            c = ('cw_crow_tear', CROW_PERCH[0], CROW_PERCH[1])
        p = turn_pt((c[1], c[2]), th)
        f.append((c[0], p[0], p[1], CROW_S, th, True))
        f.append(('t_stone', 0, 0))
        frames.append(f)
    BEATS['crows'] = dict(len=n / 12.0, hold=31, frames=frames)


beat_crows()


# ================================================================== the lean rat
# The Rat King: the title's lean rat, recut as a period woodcut. Long and low, crouched to
# spring, facing +x with its feet on y = 120 (the title's frame); a long wedge of a head
# held low, a torn ear laid back, a small eye under a heavy brow, chisel teeth. Every
# drawing of it is a whole figure. RAT_JAW is where the stone sits between its teeth.
RAT_NECK = (93.0, 50.0)
RAT_FEET = (74.0, 116.0)
RAT_HINGE = (102.0, 57.0)
RAT_JAW = (139.0, 61.5)
TAIL0 = [(4, 46), (-10, 55), (-22, 74), (-31, 98), (-44, 120), (-68, 133), (-96, 141), (-122, 147), (-140, 152), (-147, 150)]


def tail_pts(swing=0.0, wave=0.0, phase=0.0):
    """The tail's line, its tip lifted `swing` degrees (turned about the root, more
    toward the tip) and a ripple `wave` degrees running down it at `phase`."""
    root = TAIL0[0]
    L = np.array(TAIL0, float)
    seg = np.linalg.norm(np.diff(L, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)])
    s /= s[-1]
    out = [root]
    for i in range(1, len(TAIL0)):
        a = swing * s[i] ** 1.6 + wave * s[i] * math.sin(math.pi * 2 * (s[i] * .8 - phase))
        out.append(turn_pt(TAIL0[i], a, root))
    return out


def rat_body(breath=0.0, hiss=False, swing=0.0, wave=0.0, phase=0.0, light=(-.5, -1.0), with_tail=True, fur=False):
    """The lean body (after lead.lean_body_layers): a deep narrow chest, the belly drawn
    up, the shoulder blades and the pelvis standing out of a bowed back with the spine's
    knobs along it, hard haunches, sinewy forelegs, the far one lifted with the claws
    out; a whip of a tail. Returns (ink, light layers)."""
    import lead
    reseed(84)
    b = breath
    rr = random.Random(85)
    back = spline([(95, 44), (86, 35), (77, 30 - b * .4), (66, 34), (55, 37), (44, 32), (32, 25), (20, 25), (9, 32), (2, 42)], closed=False, n=8)
    back, knobs, _ = lead.knobbed(back, 9, 2.6, 86)
    under = spline([(1, 50), (-3, 60), (0, 72), (7, 84), (16, 93), (27, 96), (35, 88), (41, 76), (46, 72 - b * .4), (54, 82 + b * .8), (66, 94 + b * 1.6),
                    (82, 100 + b * 1.4), (97, 97), (105, 84), (103, 68)], closed=False, n=8)
    torso = poly(back + under)
    shin = taper([(30, 86), (20, 98), (7, 110)], 11, 6.4, n=6)
    hfoot = taper([(6, 110), (18, 117), (34, 119.4)], 7.4, 4.6, n=6)
    hfoot2 = taper([(30, 112), (42, 117), (54, 119.2)], 6, 4, n=5)
    arm = U(taper([(88, 64), (84, 80), (80, 94)], 16, 10, n=6), taper([(80, 94), (88, 106), (99, 115)], 9.4, 6.0, n=6),
            taper([(98, 115), (104, 119), (110, 119.6)], 6.6, 5, n=4))
    arm2 = U(taper([(98, 70), (100, 84), (101, 96)], 12, 8, n=6), taper([(101, 96), (110, 106), (122, 110)], 7.6, 5.0, n=6),
             taper([(121, 110), (127, 110.6), (132, 112)], 5.4, 4.2, n=4))
    tl = tail_pts(swing, wave, phase)
    tail = taper(tl, 7.4, .5, n=8)
    tufts = []
    hk = 1.6 if hiss else 1.0
    for k, (f, l) in enumerate([(0, 5.0), (.13, 8.6), (.3, 6.4), (.42, 9.8), (.6, 7.0), (.77, 4.4), (.92, 6.0)]):
        x = 94 - 34 * f + rr.uniform(-1, 1)
        y = np.interp(x, [60, 66, 77, 86, 95], [36, 34, 30, 35, 44])
        l *= hk * rr.uniform(.9, 1.1)
        tufts.append(taper([(x + 2.6, y + 2.4), (x - 1, y - l * .55), (x - l * .5 - 1, y - l)], 4.4, .3, n=3))
    belly = [taper([(x, y), (x - 1.6, y + 3.6), (x - 3.2, y + 5.6 + d)], 3.4, .3, n=3) for x, y, d in [(57, 86 + b, .8), (71, 97 + b * 1.4, -.6)]]
    claws = []
    for (x, y), a, n, spread, L0 in [((110, 119.4), 0.0, 3, .2, 13), ((132, 112), -.05, 4, .3, 14), ((34, 119.4), 0.05, 3, .22, 11), ((54, 119.2), 0.05, 2, .24, 10)]:
        for j in range(n):
            o = j - (n - 1) / 2
            ca = a + o * spread
            l = L0 * (1 - abs(o) * .14) * rr.uniform(.9, 1.08)
            p0 = (x - 2, y - 1.4 + j * .9)
            p1 = (p0[0] + math.cos(ca) * l * .6, p0[1] + math.sin(ca) * l * .6 - .8)
            p2 = (p0[0] + math.cos(ca) * l, p0[1] + math.sin(ca) * l + 3.4)
            claws.append(taper([p0, p1, p2], 2.1 if x > 100 else 1.7, .3, n=5))
    claws = U(*claws)
    ink = U(torso, shin, hfoot, hfoot2, arm, arm2, *tufts, *belly)
    if with_tail:
        ink = U(ink, tail)
    # the light: ribs fat at the spine dying down the flank, the knobs nicked, the blade,
    # the haunch's crest, the sinews; then the flank and the haunch hatched across the
    # form, fattest where the light strikes, so the body has weight and is not an outline
    ribs = []
    for k, (x0, y0, L, w, bow) in enumerate([(89, 48, 30, 3.0, 3.0), (80, 44, 41, 3.8, 3.8), (72.5, 47, 45, 3.3, 2.6), (62, 45, 37, 2.7, 3.6), (55.5, 46, 26, 2.2, 2.0),
                                             (47, 43, 15, 1.6, 2.4)]):
        x0 += -k * b * .7
        L += b * 1.6
        pts = [(x0, y0), (x0 + bow, y0 + L * .4), (x0 + bow * .3, y0 + L * .78), (x0 - 2.4, y0 + L)]
        ribs.append(sliver(np.array(spline(pts, closed=False, n=6)), w, .55))
    spine = [sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 2.0, 1.0) for x, y in knobs]
    blade = U(sliver(np.array(spline([(80, 36), (84, 48), (88, 62), (90, 70)], closed=False, n=5)), 3.4, .5),
              sliver(np.array([(73, 38), (76, 47), (80, 56)]), 2.2, .6))
    haunch = U(sliver(np.array(spline([(4, 44), (12, 37), (24, 37), (33, 46), (37, 60), (34, 76), (29, 87)], closed=False, n=6)), 3.6, .4),
               sliver(np.array([(22, 97), (14, 103), (8, 108)]), 2.0, .6))
    sinew = U(sliver(np.array([(84, 97), (91, 106), (97, 112)]), 2.0, .6), sliver(np.array([(86, 68), (84, 80), (82, 90)]), 2.4, .6),
              sliver(np.array([(103, 98), (111, 105), (119, 108)]), 1.8, .6))
    haunch_lit = lambert((20, 62), (22, 30), light, .6)
    hatch_h = model(ell(20, 64, 17, 24, -14).intersection(torso).buffer(-2), haunch_lit, 62, 3.4, 1.9, 87, thr=.5)
    flank_lit = lambert((64, 70), (30, 26), light, .4, cylinder=True)
    rib_zone = P_((48, 44), (92, 50), (98, 90), (60, 90), (44, 70))
    hatch_f = model(rib_zone.intersection(torso).buffer(-2.5).difference(U(*ribs).buffer(2.2)), flank_lit, 72, 4.6, 1.3, 88, thr=.72)
    rings = Polygon()
    for i in range(1, len(tl) - 2, 1):
        if i % 2:
            continue
        p, q = np.array(tl[i]), np.array(tl[i + 1])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nrm = np.array([-d[1], d[0]])
        c = p + (q - p) * .4
        rings = U(rings, gouge(tuple(c - nrm * 3), tuple(c + nrm * 3 + d * 1.5), 1.2 - i * .05))
    rim_ = lit_rim(ink, light, 2.6, 89, .4, run=(14, 40), gap=(6, 16))
    bone = U(*ribs, *spine, blade, haunch, sinew, hatch_h, hatch_f, rim_).intersection(ink.buffer(-.8))
    if fur:
        bone = U(rat_fur(torso, light), *spine, sinew, rim_).intersection(ink.buffer(-.8))
    if not with_tail:
        rings = Polygon()
    return U(ink, claws), [('b', bone), ('b', rings.intersection(tail.buffer(-.3))), ('b', claws)]


def rat_fur(torso, light, seed=91):
    """The body's fur in gouges that follow the form, fat where the light strikes and
    gone into the black where it does not: along the flank from the shoulder back, round
    the haunch, down over the belly; never a rib."""
    flank_lit = lambert((60, 62), (46, 30), light, .45)
    haunch_lit = lambert((20, 64), (20, 26), light, .6)
    hz = ell(20, 64, 21, 28, -14)

    def lit(x, y):
        return max(haunch_lit(x, y), flank_lit(x, y) * .9) if hz.contains(Point(x, y)) else flank_lit(x, y)

    def turn(x, y):
        if hz.contains(Point(x, y)):    # round the haunch
            return math.degrees(math.atan2(y - 64, x - 20)) + 90
        return 190 - 30 * clip((y - 58) / 34)   # back along the flank, falling at the belly
    w = lambda x, y: 1.6 * clip((lit(x, y) - .3) / .7) ** .8
    return gouges(torso.buffer(-1.2), w, seed, 0.0, 2.3, (3.5, 8.0), (1.0, 3.0), least=.32, wobble=7, turn=turn, bow=.12)


def rat_tail(swing=0.0, wave=0.0, phase=0.0, light=(-.5, -1.0)):
    """The tail alone, for the title's flicks: its root under the haunch."""
    tl = tail_pts(swing, wave, phase)
    tail = taper(tl, 7.4, .5, n=8)
    rings = Polygon()
    for i in range(2, len(tl) - 2, 2):
        p, q = np.array(tl[i]), np.array(tl[i + 1])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nrm = np.array([-d[1], d[0]])
        c = p + (q - p) * .4
        rings = U(rings, gouge(tuple(c - nrm * 3), tuple(c + nrm * 3 + d * 1.5), 1.2 - i * .05))
    rim_ = lit_rim(tail, light, 2.2, 90, .4, run=(14, 40), gap=(6, 16))
    return [('k', tail), ('b', U(rings, rim_).intersection(tail.buffer(-.3)))]


def rat_head(jaw=0.0, eye='bone', light=(-.5, -1.0), seed=5200, fur=False):
    """The head, facing +x, unturned: a long wedge of a skull, the masseter's bulge, a
    torn ear laid back, a small eye under the brow; the lower jaw dropped `jaw` degrees
    about the hinge; chisel teeth. eye: 'bone' a glint, 'red' taken by the stone, 'shut'.
    Returns (ink, light layers drawn over it, layers outside it: whiskers)."""
    r = random.Random(seed)
    skull = S((84, 42), (88, 31), (97, 26.5), (107, 28), (117, 33.5), (128, 40.5), (138, 47.5), (144, 52.5), (145.5, 56.5), (141, 59), (132, 59.5),
              (120, 60), (108, 61.5), (97, 61), (89, 55))
    J = lambda g: affinity.rotate(g, jaw, origin=RAT_HINGE)
    lowjaw = J(S((101, 56), (116, 59.5), (130, 60.5), (137, 61.2), (136.5, 65.5), (127, 67.5), (113, 67), (100, 63.5)))
    ear = S((89, 37), (82, 31), (75.5, 24), (74, 17.5), (79, 15), (86, 17.5), (93, 22.5), (98, 29)).difference(U(P_((73, 20.5), (80.5, 21.5), (75, 25.5)), P_((80, 13), (82.5, 18.5), (85.5, 14.5))))
    up_teeth = P_((136.6, 58.5), (140.6, 58.4), (139.8, 66.8), (137.3, 67.3))
    low_teeth = J(P_((131.4, 61.2), (134.6, 60.6), (136.4, 55.2), (133.8, 54.8)))
    ink = U(skull, lowjaw, ear)
    # the light: hatching down the wedge, fat where the light comes from, a heavy brow cut
    # over the eye, the cheek's bulge, nicks on the nose; the ear's thin skin caught
    lit = lambert((114, 40), (32, 15), light, .5)
    eye_c = (110.5, 38.2)
    socket = ell(eye_c[0], eye_c[1], 6.4, 4.6, -10)
    face = skull.difference(socket.buffer(1.5)).buffer(-1.2)
    cuts = [model(face, lit, -62, 3.1, 1.9, seed + 1, thr=.42) if not fur else
            gouges(face, lambda x, y: 1.5 * clip((lit(x, y) - .35) / .65) ** .9, seed + 1, 20.0, 2.0, (2.4, 5.0), (.8, 2.2), least=.3, wobble=8, turn=lambda x, y: 18 + 14 * clip((y - 44) / 14))]
    cuts.append(sl([(99, 31.5), (106, 32.2), (114, 34.4), (119, 37.4)], 2.8, .45))
    cuts.append(sl([(98, 50), (106, 53.5), (117, 55)], 2.2, .5))
    cuts.append(sl([(118, 44.5), (129, 48), (138, 52.4)], 1.9, .5))
    cuts.append(gouge((142.2, 54.2), (144.2, 55.6), 1.6, .2))
    cuts.append(J(sl([(108, 63.2), (120, 64.6), (131, 64)], 1.8, .5)))
    cuts.append(sl([(93, 29), (86, 23), (79.5, 19)], 1.9, .5).intersection(ear.buffer(-.5)))
    out_eye = []
    if eye == 'bone':
        cuts.append(gouge((eye_c[0] - 2.6, eye_c[1] + .4), (eye_c[0] + 2.6, eye_c[1] - .3), 2.3, .5))
    elif eye == 'red':
        out_eye.append(('r', P_((eye_c[0] - 3.4, eye_c[1] + .8), (eye_c[0] - .2, eye_c[1] - 1.9), (eye_c[0] + 3.4, eye_c[1] - .6), (eye_c[0] + .4, eye_c[1] + 2.1))))
    cuts.append(lit_rim(ink, light, 2.4, seed + 5, .35, run=(10, 30), gap=(5, 12)))
    bone = U(*cuts).intersection(ink.buffer(-.6))
    teeth = U(up_teeth, low_teeth.difference(skull)) if jaw > 4 else up_teeth
    whisk = []
    for (a, b_, c_), w in [(((140, 54.5), (150, 49), (163, 45.6)), 1.1), (((140.5, 56), (153, 56.6), (166, 58.5)), 1.0), (((139, 57), (148, 62.5), (157, 69)), .9),
                           (((136, 54), (142, 46), (150, 40)), .8)]:
        whisk.append(taper([a, b_, c_], w, .2, n=4))
    whisk = U(*whisk).difference(ink.buffer(1.0))
    return ink, [('b', bone)] + out_eye + [('b', teeth)], [('b', whisk)]


def rat(breath=0.0, turn=0.0, jaw=0.0, eye='bone', swing=0.0, wave=0.0, phase=0.0, crown=False, hiss=False, light=(-.5, -1.0), seed=5200, with_tail=True, fur=False):
    """The Rat King as one print, the head turned `turn` degrees about its neck."""
    body_ink, body_light = rat_body(breath, hiss, swing, wave, phase, light, with_tail, fur)
    hink, hlight, hout = rat_head(jaw, eye, light, seed, fur)
    T_ = lambda g: affinity.rotate(g, turn, origin=RAT_NECK) if turn else g
    hink = T_(hink)
    nk = RAT_NECK
    neck = furred(spline([(nk[0] - 16, nk[1] + 14), turn_pt((nk[0] - 8, nk[1] - 5), turn, nk), (nk[0] + 2, nk[1] - 8), turn_pt((nk[0] + 10, nk[1] + 6), turn, nk),
                          (nk[0] + 12, nk[1] + 22), (nk[0] - 2, nk[1] + 26)]), 3.6, 4.0, .9, [(.08, .4)], jitter=.6)
    out = [('k', U(body_ink, neck, hink))]
    out += [(r_, g.difference(hink.buffer(.4))) for r_, g in body_light]
    out += [(r_, T_(g)) for r_, g in hlight]
    out += [(r_, T_(g)) for r_, g in hout]
    if crown:
        import lead
        cx, cy = turn_pt((103.0, 30.5), turn, nk)
        out += lead.crown_at(cx, cy, .72, -12 + turn)
    return out


def rat_jaw(turn=0.0):
    """Where the stone sits between the teeth with the head turned `turn` degrees."""
    return turn_pt(RAT_JAW, turn, RAT_NECK)


# ================================================================== the mud
# Where the crown comes down: a field of mud under the night, ruts running away from us
# with water standing in them, a far bank in the second black; a skull half sunk on the
# left, ribs standing out of the mud on the right. The surface passes just under the
# stone (GROUND), so the stone lies in the mud where it is.
GROUND = 13.0


def _g(x):
    return 5 * math.sin(x * .021 + .3) + 3 * math.sin(x * .057 + 1.2) + 9 * math.exp(-((x + 520) / 90) ** 2) - 6 * math.exp(-((x - 330) / 120) ** 2)


def mud_y(x):
    return GROUND + _g(x) - _g(0)


def bank_y(x):
    return -46 + 9 * math.sin(x * .0071 + .6) + 5 * math.sin(x * .023 + 2.0) - 22 * math.exp(-((x - 600) / 200) ** 2)


@piece('md_ground', [-1000, -150, 2000, 610])
def md_ground():
    reseed(6101)
    r = random.Random(6102)
    xs = np.linspace(-1000, 1000, 260)
    mass = poly([(x, mud_y(x)) for x in xs] + [(1000, 460), (-1000, 460)])
    bank = poly([(x, bank_y(x)) for x in xs] + [(x, mud_y(x) + 2) for x in xs[::-1]])
    # dead grass along the bank's top, the odd stake leaning
    grass = []
    x = -990
    while x < 990:
        h = r.uniform(6, 22)
        lean = r.uniform(-6, 4)
        y = bank_y(x) + 2
        grass.append(taper([(x, y), (x + lean * .4, y - h * .6), (x + lean, y - h)], r.uniform(2.0, 3.4), .2, n=3))
        x += r.uniform(5, 16)
    stakes = U(*[taper([(x, bank_y(x) + 4), (x + l, bank_y(x) - h)], 5.0, 2.6, n=3) for x, h, l in [(-760, 58, -8), (-720, 44, 5), (410, 64, 10), (448, 40, -4), (880, 52, 6)]])
    low = P_((-1000, -150), (1000, -150), (1000, 40), (-1000, 40)).difference(bank.buffer(1.5)).difference(U(*grass, stakes).buffer(2.5))
    # the low sky over the bank, the last light lying along it, worked to the edges
    sky = night(low, lambda x, y: clip(1 - (bank_y(x) - y) / 110) ** 1.8 * clip(1.2 - abs(x + 120) / 1000), 6103, spacing=5.2, wmax=2.6, base=.1)
    # the mud, worked to the edges: furrows of gouges across it, fine far off and coarse
    # near, wet where the low light lies on it; two ruts running away into the dark with
    # water standing in them; puddles holding the light; hoof and boot prints trodden in;
    # churned where the crown comes down; the foreground in shadow where the words go
    ruts = []
    for x0, x1, w0, ph in [(-120, -700, 16, .3), (110, 560, 18, 1.9)]:
        pts = [(x0 + (x1 - x0) * f + 22 * math.sin(f * 6 + ph) * f, mud_y(x0) + 4 + 460 * f) for f in np.linspace(0, 1, 12)]
        ruts.append(taper(pts, w0 * .5, w0 * 5.0, n=6))
    rut = U(*ruts)
    pools = [(-470, 150, 150, 20, 2), (250, 70, 110, 10, -1), (-170, 250, 120, 18, 3), (620, 250, 170, 26, -2), (-820, 300, 150, 26, 1)]
    pool = U(*[ell(x, y, a, b, t) for x, y, a, b, t in pools])
    prints = []
    pr = random.Random(6120)
    for j in range(30):
        x, y = pr.uniform(-940, 940), pr.uniform(40, 330)
        if abs(x) < 260 and y < 110 or abs(x) < 320 and y > 300:
            continue
        s = .6 + y / 300
        if pr.random() < .55:   # a hoof: a horseshoe's crescent, open toward us
            c = ell(x, y, 13 * s, 7 * s, pr.uniform(-12, 12)).difference(ell(x, y + 4 * s, 7 * s, 4.4 * s))
        else:                   # a boot: sole and heel
            ang = pr.uniform(-30, 30)
            c = affinity.rotate(U(ell(x, y, 6 * s, 15 * s), ell(x, y + 20 * s, 5 * s, 7 * s)), ang, origin=(x, y))
        prints.append(c)
    prints = U(*prints).difference(rut.buffer(6)).difference(pool.buffer(6))
    hollow = U(rut, pool, prints)

    fine = lambda x, y: .45 + 1.6 * clip((y - mud_y(x)) / 420) ** .9

    def hush(x, y):
        """The foreground's shadow, where the words are cut."""
        return clip((math.hypot(x / 330, (y - 370) / 70) - .8) / .5)

    def wet(x, y):
        d = y - mud_y(x)
        sheen = clip(1 - d / 120) ** 1.6 * clip(1.25 - abs(x + 120) / 900)
        q = fine(x, y)
        lump = clip(.5 * math.sin(x / q * .04 + 1.7 * math.sin(y / q * .05)) + .5 * math.sin(y / q * .1 + x / q * .012 + .7) + .05)
        return (.2 + 2.2 * sheen + 1.7 * lump ** 1.6) * clip(d / 8) * clip(1.35 - d / 420) * hush(x, y)

    # the ridges the wheels threw up along each rut, cut along it, light on their crests
    ridges = []
    for i, (rp, ang) in enumerate(zip(ruts, (141.6, 45.6))):
        zone = rp.buffer(20).difference(rp.buffer(1.5)).intersection(mass).difference(pool.buffer(3))
        ridges.append(gouges(zone, lambda x, y: (.45 + 1.1 * clip(1 - (y - 13) / 300) ** 1.5) * hush(x, y), 6160 + i, ang, 4.4, (10, 34), (2, 7), least=.5, wobble=3,
                             scale=lambda x, y: .5 + 1.2 * clip((y - 13) / 420)))
    hollow = U(hollow, *[r_.buffer(20) for r_ in ruts])
    furrow = U(gouges(mass.difference(hollow.buffer(2.5)), wet, 6105, 0.0, 4.2, (8, 30), (2, 9), least=.5, wobble=5, scale=fine), *ridges)
    churn_zone = ell(-90, 40, 360, 70)
    churn = gouges(mass.intersection(churn_zone).difference(hollow.buffer(2.5)), lambda x, y: (1.4 + .8 * clip(1 - math.hypot((x + 90) / 360, (y - 40) / 70))) * hush(x, y),
                   6106, -28.0, 5.0, (6, 16), (4, 12), least=.6, wobble=30)
    # the water: the low light lying in long bars across the puddles and the ruts' floors
    water = gouges(pool.buffer(-2.5), lambda x, y: 3.6, 6107, 0.0, 4.4, (20, 70), (2, 6), least=.5, wobble=1.5, scale=fine)
    rut_water = gouges(rut.buffer(-3), lambda x, y: 2.6 * clip(1 - (y - 13) / 360), 6108, 0.0, 6.0, (6, 18), (6, 20), least=.6, wobble=2)
    lips = [lit_rim(p, (0, 1), 3.0, 6109 + i, .3, run=(16, 60), gap=(6, 20)) for i, p in enumerate(polys(U(rut, pool)))]
    heel = [lit_rim(p.buffer(2.2), (0, 1), 2.2, 6140 + i, .2, run=(8, 30), gap=(2, 6)).difference(p) for i, p in enumerate(polys(prints))]
    clods = []
    cr = random.Random(6150)
    for j in range(40):
        x, y = cr.uniform(-380, 200), cr.uniform(8, 70)
        if abs(x) < 40 and y < 30:
            continue
        s = cr.uniform(4, 10)
        c = affinity.rotate(S((x - s, y), (x - s * .3, y - s * .8), (x + s * .9, y - s * .4), (x + s * .6, y + s * .5), (x - s * .4, y + s * .6)), cr.uniform(0, 90), origin=(x, y))
        clods.append((c, gouge((x - s * .6, y - s * .45), (x + s * .5, y - s * .6), s * .35, .4)))
    clod_ink = U(*[c for c, _ in clods])
    clod_lit = U(*[l for _, l in clods]).intersection(clod_ink.buffer(-.4))
    rut_lit = [U(*lips), U(*heel), rut_water]
    hatch = U(furrow, churn.difference(clod_ink.buffer(1.5)), water).difference(clod_ink.buffer(1.5))
    rim = [clod_lit]
    x = -980
    while x < 980:
        l = r.uniform(30, 110)
        if r.random() < .65:
            rim.append(gouge((x, mud_y(x) + 3.2), (x + l, mud_y(x + l) + 3.2), r.uniform(2.6, 4.0) * clip(1.15 - abs(x) / 1000), r.uniform(-1, 1)))
        x += l + r.uniform(10, 50)
    straws = []
    for j in range(46):
        x = r.uniform(-980, 980)
        y = mud_y(x) + r.uniform(4, 300) ** 1.0
        if abs(x) < 60 and y < 60:
            continue
        a = r.uniform(-.5, .5)
        l = r.uniform(10, 26) * (0.6 + y / 300)
        straws.append(gouge((x, y), (x + math.cos(a) * l, y + math.sin(a) * l), r.uniform(1.4, 2.4), r.uniform(-1, 1)))
    # the skull, sunk to the cheek, its eye full of mud
    sx, sy = -520.0, mud_y(-520) + 16
    cran = affinity.scale(U(ell(sx, sy - 10, 36, 30, -8), S((sx + 18, sy - 2), (sx + 42, sy + 6), (sx + 40, sy + 22), (sx + 14, sy + 22))), .7, .7, origin=(sx, sy))
    skull = cran.difference(U(ell(sx + 11, sy - 4, 7, 6, 10), P_((sx + 31, sy + 7), (sx + 36, sy + 6), (sx + 34, sy + 15)),
                              *[P_((sx + 18 + k * 5, sy + 17), (sx + 20 + k * 5, sy + 17), (sx + 20 + k * 5, sy + 23), (sx + 18 + k * 5, sy + 23)) for k in range(4)]))
    skull = skull.difference(poly([(x, mud_y(x) + 8 + 6 * math.sin(x)) for x in np.linspace(sx - 60, sx + 60, 30)] + [(sx + 60, sy + 80), (sx - 60, sy + 80)]))
    skull_dark = tone(skull, -30, lambda x, y: 0.8 + 3.6 * clip((x - sx + 20) / 30), 4.2, 6109)
    skull = skull.difference(skull_dark)
    # ribs standing out of the mud
    ribs = []
    for k in range(5):
        x0 = 600 + k * 26
        y0 = mud_y(x0) + 60 + k * 5
        ribs.append(taper([(x0, y0), (x0 - 10 - k * 2, y0 - 30 - k * 3), (x0 - 2, y0 - 58 + k * 4)], 7.0 - k * .6, 1.0, n=5))
    ribs = U(*ribs).difference(rut.buffer(1))
    rib_dark = tone(ribs, 70, lambda x, y: 1.6, 5.0, 6111)
    light = U(hatch, *rut_lit, *rim, *straws).difference(cran.buffer(3)).intersection(mass)
    far = gouges(bank, lambda x, y: .5 + .5 * clip(1 - (y - bank_y(x)) / 40) * clip(1.2 - abs(x + 120) / 900), 6104, 0.0, 3.0, (5, 16), (3, 10), least=.5, wobble=3)
    return [('k', U(bank, *grass, stakes)), ('b', sky), ('b', far), ('k', mass), ('b', light), ('b', skull), ('b', ribs.difference(rib_dark))]


@piece('md_sky', [-1000, -520, 2000, 620])
def md_sky():
    """The night over the field, for the fall: torn banks of cloud in the second black,
    their bellies caught, a few stars."""
    reseed(6201)
    r = random.Random(6202)
    stars = []
    while len(stars) < 26:
        x, y = r.uniform(-980, 980), r.uniform(-500, 80)
        if any(math.hypot(x - a, y - b) < 90 for a, b in stars):
            continue
        stars.append((x, y))
    banks = [(-520, -380, 820, 46, -3), (480, -260, 760, 40, 2), (-260, -40, 700, 34, -2), (640, 40, 560, 30, 3)]

    def glow(x, y):
        g = .25 * clip(1 - (80 - y) / 420)
        for cx, cy, wd, ht, tilt in banks:
            yy = y - cy - (x - cx) * math.tan(math.radians(tilt)) + 6 * math.sin(x * .02)
            g += clip(1 - abs(yy) / ht) ** .8 * clip(1.2 - abs(x - cx) / (wd * .5)) * (.75 + .25 * math.sin(x * .013 + cy))
        return clip(g)
    whole = P_((-1000, -520), (1000, -520), (1000, 100), (-1000, 100))
    stars = [(x, y) for x, y in stars if glow(x, y) < .15]
    sky = U(*[nick_star(x, y, r.uniform(1.8, 3.8), 6210 + i) for i, (x, y) in enumerate(stars)])
    worked = night(whole.difference(sky.buffer(6)), glow, 6220, spacing=6.0, wmax=2.8, base=.15)
    return [('b', U(sky, worked))]


@piece('md_feather', [-40, -12, 80, 24])
def md_feather():
    """A crow's feather: a black vane, its shaft caught, the barbs parted in two places."""
    vane = S((-36, 1), (-20, -6), (6, -8), (30, -4), (37, 0), (28, 4), (4, 7), (-22, 5))
    vane = vane.difference(U(P_((-6, -9), (0, -9), (-4, -2)), P_((14, 8), (18, 8), (13, 2))))
    shaft = sl([(-38, 1.5), (-10, 0), (20, -1), (36, 0)], 1.8, .7)
    barbs = U(*[gouge((x, -.5), (x + 7, -5.5), 1.0, .3) for x in (-24, -14, 8, 22)])
    return [('k', vane.buffer(.6)), ('b', U(shaft, barbs.intersection(vane.buffer(-.8))))]


def splash(k):
    """The mud thrown up where the crown comes down: clods flung out in arcs, their tops
    caught, drops; drawing k of three, further out and falling."""
    r = random.Random(6300)
    clods, lit, drops = [], [], []
    for j in range(16):
        a = math.radians(r.uniform(-170, -10))
        sp = r.uniform(.6, 1.4)
        d = (28 + k * 46) * sp
        x = math.cos(a) * d * 1.5
        y = math.sin(a) * d + 30 * k * k * sp * .5
        s = r.uniform(4, 11) * (1 - k * .15)
        c = affinity.rotate(S((x - s, y), (x - s * .3, y - s * .8), (x + s * .9, y - s * .4), (x + s * .6, y + s * .6), (x - s * .4, y + s * .7)), r.uniform(0, 90), origin=(x, y))
        clods.append(c)
        lit.append(gouge((x - s * .6, y - s * .45), (x + s * .4, y - s * .6), s * .35, .4))
    for j in range(22):
        a = math.radians(r.uniform(-175, -5))
        d = (40 + k * 60) * r.uniform(.5, 1.5)
        x, y = math.cos(a) * d * 1.4, math.sin(a) * d + 26 * k * k
        drops.append(gouge((x, y), (x - math.cos(a) * 9, y - math.sin(a) * 9), r.uniform(1.4, 2.6), .3))
    ink = U(*clods).difference(ell(0, 0, 20, 18))
    lip = S((-60 - k * 14, 16), (-30, 4 - k * 2), (0, 10), (34, 3 - k * 2), (64 + k * 14, 16), (20, 22), (-24, 22))
    return [('k', U(ink, lip)), ('b', U(*lit).intersection(ink.buffer(-.4))), ('b', U(*drops).difference(ell(0, 0, 20, 18))),
            ('b', sl([(-50 - k * 12, 14), (-24, 6 - k * 2), (-4, 11)], 2.4, .5))]


for _k in range(3):
    register('md_splash%d' % _k, [-300, -260, 600, 300], (lambda k=_k: splash(k)))


@piece('md_lip', [-40, -6, 80, 30])
def md_lip():
    """The mud the stone lies in, lipped up round its foot."""
    lip = S((-30, 14), (-18, 6), (-6, 9), (8, 7), (22, 5), (32, 13), (12, 19), (-14, 19))
    return [('k', lip), ('b', U(sl([(-22, 9.5), (-12, 7.5), (-4, 10)], 2.0, .5), sl([(10, 9), (20, 7.5), (27, 11)], 1.8, .5)))]


@piece('md_crown', [-80, -84, 160, 120])
def md_crown():
    return crown_layers(seed=6400)


@piece('md_crown_empty', [-80, -84, 160, 120])
def md_crown_empty():
    return crown_layers(empty=True, seed=6400)


MUD_LEN = 3.8
MUD_HIT = 12
MUD_S = 1.6                 # the stone and the crown come down to this size with the ground
CROWN_REST = (-178.0, -20.0, -24.0)


def mud_feathers(i):
    out = []
    for x0, y0, sp, r0, rs in [(-190, -60, 26, 20, 23), (230, -150, 20, -40, -17)]:
        if i < MUD_HIT:
            u = (i + 1) / MUD_HIT
            y = y0 - 600 * (u * u) * .55 + 600 * .55
        else:
            y = y0 + (i - MUD_HIT) * sp * .25
        y = min(y, mud_y(x0) - 6)
        x = x0 + 14 * math.sin(i * .5)
        out.append(('md_feather', x, y, 1.0, r0 + rs * math.sin(i * .45)))
    return out


def beat_mud():
    frames = []
    n = int(round(MUD_LEN * 12))
    T = 9
    for i in range(n):
        if i < MUD_HIT:
            u = (i + 1) / MUD_HIT
            oy = 600 * (1 - u * u)
            sc = 1 + (MUD_S - 1) * u * u
            f = [('md_sky', 0, oy * .25), ('md_ground', 0, oy)] + mud_feathers(i) + [('md_crown', 0, 0, sc, 7 * math.sin(i * .8)), ('t_stone', 0, 0, sc)]
        else:
            k = i - MUD_HIT
            f = [('md_sky', 0, 0), ('md_ground', 0, 0)] + mud_feathers(i)
            if k <= T:
                v = k / T
                cx = CROWN_REST[0] * v
                cy = CROWN_REST[1] * v - 70 * 4 * v * (1 - v)
                rot = CROWN_REST[2] * v ** .8
                f.append(('md_crown_empty' if k else 'md_crown', cx, cy, MUD_S, rot))
            else:
                wob = {T + 1: 8, T + 2: -4, T + 3: 2}.get(k, 0)
                f.append(('md_crown_empty', CROWN_REST[0], CROWN_REST[1], MUD_S, CROWN_REST[2] + wob))
                f.append(('md_lip', CROWN_REST[0] - 20, mud_y(CROWN_REST[0]) - 6, 2.6))
            if k < 3:
                f.append(('md_splash%d' % k, 0, 0, MUD_S))
            f += [('t_stone', 0, 0, MUD_S), ('md_lip', 0, 0, MUD_S)]
        frames.append(f)
    BEATS['mud'] = dict(len=MUD_LEN, hold=MUD_HIT + T + 6, frames=frames)


beat_mud()


# ================================================================== the bite
# The same mud, later: the crown lies where it fell. The lean rat is there, crouched by
# the stone; it lifts its head, scents, lowers it, opens its jaws over the stone and bites
# down; its eye takes the red; its tail lashes. Facing left, cut at BITE_S of its units.
BITE_S = 2.7
BITE_TURN = 30.0
TAIL_DOWN = -22.0          # the tail laid down along the mud, inside a 16:9 page
BITE_POSES = {
    'bt_rat0': dict(turn=-14),
    'bt_rat1': dict(turn=-17, breath=.8, swing=3),
    'bt_rat2': dict(turn=4, breath=.3),
    'bt_rat3': dict(turn=22, jaw=26, breath=.5),
    'bt_rat4': dict(turn=BITE_TURN, jaw=8),
    'bt_rat5': dict(turn=BITE_TURN, jaw=8, eye='red'),
    'bt_rat6': dict(turn=BITE_TURN, jaw=8, eye='red', swing=10, wave=6, phase=.3, breath=.6),
    'bt_rat7': dict(turn=BITE_TURN, jaw=8, eye='red', swing=-4, wave=-5, phase=.6, breath=.2),
}
for _n, _kw in BITE_POSES.items():
    register(_n, [-160, 0, 340, 220], (lambda kw=_kw: rat(light=(.5, -1.0), fur=True, **dict(kw, swing=kw.get('swing', 0) + TAIL_DOWN))))


def bite_at():
    """Where the rat's origin goes (flipped, at BITE_S) so its jaw closes on the stone."""
    jx, jy = rat_jaw(BITE_TURN)
    return (jx * BITE_S, -jy * BITE_S)


BITE_LEN = 4.6


def beat_bite():
    frames = []
    n = int(round(BITE_LEN * 12))
    ox, oy = bite_at()
    seq = ['bt_rat0'] * 5 + ['bt_rat1'] * 3 + ['bt_rat0'] * 3 + ['bt_rat1'] * 3 + ['bt_rat2'] * 2 + ['bt_rat3'] * 4 + ['bt_rat4'] * 8 + ['bt_rat5'] * 6
    seq += ['bt_rat6', 'bt_rat6', 'bt_rat7', 'bt_rat7', 'bt_rat5', 'bt_rat5']
    while len(seq) < n:
        seq.append('bt_rat5')
    for i in range(n):
        f = [('md_sky', 0, 0), ('md_ground', 0, 0), ('md_crown_empty', CROWN_REST[0], CROWN_REST[1], MUD_S, CROWN_REST[2]),
             ('md_lip', CROWN_REST[0] - 20, mud_y(CROWN_REST[0]) - 6, 2.6), ('md_lip', 0, 0, MUD_S), (seq[i], ox, oy, BITE_S, 0.0, True), ('t_stone', 0, 0, MUD_S)]
        frames.append(f)
    BEATS['bite'] = dict(len=BITE_LEN, hold=seq.index('bt_rat5') + 2, frames=frames)


beat_bite()


# ================================================================== the title's Rat King
# The lean rat crowned on the title's peak (title_page.gd), its eye taken by the stone:
# its head turned toward each menu word (LEAN_TURNS), each at rest, breathing ('b') and
# hissing ('h'); the tail cut apart (lean_tail0..3) so it flicks by itself, under the
# body at the same origin. Lit from behind by the moon: the light comes from up-left.
LEAN_TURNS = [-4.0, -9.0, -14.0, -19.0]
LEAN_LIGHT = (-.6, -1.0)
for _k, _turn in enumerate(LEAN_TURNS):
    for _sfx, _kw in [('', {}), ('b', dict(breath=.9)), ('h', dict(jaw=24, hiss=True, breath=.5))]:
        register('lean_%d%s' % (_k, _sfx), [-12, 0, 190, 128],
                 (lambda turn=_turn, kw=_kw: rat(turn=turn, eye='red', crown=True, light=LEAN_LIGHT, with_tail=False, **kw)), 'lean')
for _k, _kw in enumerate([dict(), dict(swing=6, wave=4, phase=.2), dict(swing=12, wave=7, phase=.45), dict(swing=5, wave=-5, phase=.7)]):
    register('lean_tail%d' % _k, [-180, 34, 196, 128], (lambda kw=_kw: rat_tail(light=LEAN_LIGHT, **kw)), 'lean')


# ================================================================== export
def build(name):
    box, f, dest = ART[name]
    layers = f()
    return box, [(r, knife(g, .1, .14)) for r, g in layers if not g.is_empty]


def frame_pieces(beat):
    """Every piece a beat draws, with the largest scale it is drawn at."""
    out = {}
    for f in BEATS[beat]['frames']:
        for e in f:
            s = e[3] if len(e) > 3 else 1.0
            out[e[0]] = max(out.get(e[0], 0.0), s)
    return out


def gd_frames(beat):
    b = BEATS[beat]
    rows = []
    for f in b['frames']:
        items = []
        for e in f:
            name, x, y = e[0], e[1], e[2]
            s = e[3] if len(e) > 3 else 1.0
            rot = e[4] if len(e) > 4 else 0.0
            flip = e[5] if len(e) > 5 else False
            items.append('["%s", %g, %g, %g, %g, %s]' % (name, round(x, 1), round(y, 1), round(s, 3), round(rot, 2), 'true' if flip else 'false'))
        rows.append('[' + ', '.join(items) + ']')
    pieces = frame_pieces(beat)
    pl = ', '.join('["%s", %g]' % (k, round(v, 3)) for k, v in pieces.items())
    return '\t"%s": {"len": %g, "hold": %d, "pieces": [%s],\n\t\t"frames": [\n\t\t\t%s]},' % (beat, b['len'], b['hold'], pl, ',\n\t\t\t'.join(rows))


def export():
    for dest, fname, head in [('story', 'story_cuts.gd', 'the Telling\'s cut pieces and its beats'), ('lean', 'lean_cuts.gd', 'the title\'s Lead Rat')]:
        out = os.path.join(ROOT, 'scripts', 'ui', 'menus', fname)
        L = ['## Generated by docs/work/menus/telling/src/telling.py: %s.' % head,
             '## A piece is [box x, y, w, h, [[role, path], ...]]; roles k ink, b bone, r red,',
             '## d dark, g grey, c the Church\'s ink, y the Lead Rat\'s crown. Do not edit.',
             'extends RefCounted', '']
        if dest == 'story':
            L += ['## Where the stone stands on the page; every drawing is laid out from it.',
                  'const STONE_AT := Vector2(%g, %g)' % STONE_AT,
                  '## The beats in story order, and the cold open\'s.',
                  'const ORDER := %s' % ('[' + ', '.join('"%s"' % b for b in ORDER) + ']'),
                  'const COLD := %s' % ('[' + ', '.join('"%s"' % b for b in COLD) + ']'),
                  '## beat -> {len: seconds, hold: the drawing reduced motion holds, pieces: [[piece,',
                  '## largest scale drawn]], frames: one list a twelfth of a second of',
                  '## [piece, x, y from the stone, scale, degrees clockwise, flipped]}.',
                  'const BEATS := {']
            for b in ORDER:
                if b in BEATS:
                    L.append(gd_frames(b))
            L.append('}')
            L.append('')
        L.append('const ART := {')
        for name in ART:
            if ART[name][2] != dest:
                continue
            box, layers = build(name)
            d = '[%s, [' % ', '.join('%g' % v for v in box)
            d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
            L.append('\t"%s": %s]],' % (name, d))
            print(name, len(L[-1]))
        L.append('}')
        open(out, 'w', newline='\n').write('\n'.join(L) + '\n')
        print(out, os.path.getsize(out))


if __name__ == '__main__':
    export()
