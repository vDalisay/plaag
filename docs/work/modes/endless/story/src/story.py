"""The Telling: eight woodcut plates shown on the first Play, cut with the picker's kit
(picker/src/kit.py) and the title's pieces (playtest4/menus/src/menus.py).

The third cut. The first cut's plates (git e410c30) are kept and mended: 1 the star,
2 the crown, 5 the hanged king, and 7 is built from its crown falling and its rat. Four
are new in their manner: 3 the kings kneel, 4 the circlet in the ash, 6 the crows take
his eyes, 8 the rat rises. One emblem on the black page, held in a hatched disc or a
burst of cut rays, flat cut shapes with bone edges, red in one or two spots.

    python -B story.py            writes scripts/ui/menus/story_cuts.gd
    python -B look.py ...         previews (see look.py)

Page units as the title's: 720 to the screen's height, x = 0 at its middle. A plate's
back is cut in a box from x -720 to 720, so 16:9 crops 80 units a side and 21:9 shows
black beyond it: every plate is an island of light that dies into black before 640.
A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry)
in order. Roles: k ink, b bone, r red, d the second black, g grey, c the Church's ink
(menu_art.gd prints it in EnemyInk.bright()); h the bone rim."""
import os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'picker', 'src'))
from kit import *
import kit
import menus
from rats import paw
import crows as picker_crows

ART = {}
BACK = [-720, -10, 1440, 740]


def piece(box, rimmed=False):
    def wrap(f):
        ART[f.__name__] = (box, f, rimmed)
        return f
    return wrap


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def smooth(a, b, v):
    t = clip((v - a) / (b - a))
    return t * t * (3 - 2 * t)


def ink_of(layers):
    return U(*[g for r, g in layers if r == 'k'])


def turn_pt(p, deg, o=(0, 0)):
    """p turned `deg` degrees about o, clockwise on the page (shapely's sense)."""
    a = math.radians(deg)
    x, y = p[0] - o[0], p[1] - o[1]
    return (o[0] + x * math.cos(a) - y * math.sin(a), o[1] + x * math.sin(a) + y * math.cos(a))


def moved(layers, s=1.0, rot=0.0, dx=0.0, dy=0.0, flipx=False):
    """Layers flipped in x about the origin, scaled and turned there, then moved."""
    out = []
    for r, g in layers:
        if g.is_empty:
            continue
        if flipx:
            g = affinity.scale(g, -1, 1, origin=(0, 0))
        if s != 1:
            g = affinity.scale(g, s, s, origin=(0, 0))
        if rot:
            g = affinity.rotate(g, rot, origin=(0, 0))
        out.append((r, affinity.translate(g, dx, dy)))
    return out


# ------------------------------------------------------------------ the knife's tones
def knife_lines(region, width, y0, y1, spacing=6.1, seed=1, step=4.0, least=0.35, breaks=True, jitter=0.6):
    """Horizontal knife lines across `region` from y0 to y1, `width(x, y)` wide; where
    the width falls under `least` the line stops, so every run tapers out by itself.
    The moon's and the low sky's way of making a tone."""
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
        y += spacing + r.uniform(-.6, .6)
        k += 1
    return U(*lines).intersection(region) if lines else Polygon()


def glory(c, r0, reach, n, seed, a0=0.0, a1=2 * math.pi, w=(5, 12), skip=()):
    """Light cut away round something dark: rays of unequal length and spacing,
    torn at the root. reach(a) -> the far end's radius."""
    r = random.Random(seed)
    out = []
    a = a0
    for k in range(n):
        a += (a1 - a0) / n * (0.62 + 0.76 * r.random())
        if k in skip:
            continue
        rr = reach(a) * r.uniform(.72, 1.0) * (1.25 if k % 3 == 1 else 1.0)
        ww = r.uniform(*w)
        d = np.array([math.cos(a), math.sin(a)])
        nr = np.array([-d[1], d[0]])
        p0 = np.array(c) + d * (r0 + r.uniform(0, 8))
        p1 = np.array(c) + d * rr
        mid = p0 + (p1 - p0) * .3
        out.append(P_(tuple(p0 + nr * ww * .18), tuple(mid + nr * ww * .5), tuple(p1), tuple(mid - nr * ww * .5), tuple(p0 - nr * ww * .18)))
    return U(*out)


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


def lit_rim(shape, light, w, seed, min_dot=0.3, run=(24, 80), gap=(4, 12), step=2.0):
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
                    line = [tuple(pts[q] - nrms[min(q, n - 1)] * w * .55) for q in range(k, e + 1)]
                    out.append(taper(line, .3, .3, n=2, mid=w * r.uniform(.8, 1.1)))
                k = e + max(1, int(r.uniform(*gap) / step))
            i = j
    g = U(*out) if out else Polygon()
    return g.intersection(shape.buffer(-.5))


def disc_ring(cx, cy, R, seed, n=120):
    """A disc whose edge the knife followed by hand: never a true circle."""
    r = random.Random(seed)
    ring = []
    for i in range(n):
        a = 2 * math.pi * (i + r.uniform(-.3, .3)) / n
        rr = R * (1 + r.uniform(-.006, .006))
        ring.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return poly(ring)


def halo(cx, cy, R, seed, n=72):
    """A little light lifted round a disc's limb on the dark, as round the title's moon."""
    r = random.Random(seed)
    out = []
    for i in range(n):
        a = 2 * math.pi * (i + r.uniform(-.35, .35)) / n
        r0 = R + 7 + r.uniform(0, 3)
        r1 = r0 + r.uniform(8, 26) * (1 if i % 3 else 1.6)
        out.append(gouge((cx + r0 * math.cos(a), cy + r0 * math.sin(a)), (cx + r1 * math.cos(a), cy + r1 * math.sin(a)), r.uniform(1.4, 2.6), r.uniform(-1, 1)))
    return U(*out)


def quiet_marks(cx, cy, R, seed, marks):
    """A few knife marks on a plain disc, never a stripe: each (angle in degrees, its
    span, how far in from the limb as a share of R, width) a sliver bowed along the
    limb, tapering to nothing at both ends."""
    r = random.Random(seed)
    out = []
    for a, span, inset, w in marks:
        rr = R * (1 - inset)
        pts = []
        for k in range(7):
            t = math.radians(a + span * (k / 6 - .5))
            q = rr * (1 + r.uniform(-.004, .004))
            pts.append((cx + q * math.cos(t), cy + q * math.sin(t)))
        out.append(taper(pts, .3, .3, n=6, mid=w))
    return U(*out)


# PLATES4: the moon is a plain bone disc. The title's moon (menus.moon) is cut in knife
# lines across its whole face; the user found the plates' moons striped. Here the same
# disc and the same ring of cut light round it, and on its face only a few quiet marks:
# slivers hugging the limb, most on the shaded left, none out on the face (a short mark
# alone on the bright face reads as a bird).
MOON_MARKS = [(140, 30, .04, 3.0), (178, 14, .045, 2.2), (208, 10, .05, 1.8), (64, 12, .035, 1.8)]


def plain_moon():
    """The title's moon without its knife lines: its disc and its rays (the same seeds,
    so the edge and the rays are the title's), and the quiet marks. A 400 box."""
    reseed(191)
    C = (200, 200)
    ring = []
    n = 110
    for i in range(n):
        a = 2 * math.pi * (i + R.uniform(-.3, .3)) / n
        rr = menus.MOON_R * (1 + R.uniform(-.006, .006))
        ring.append((C[0] + rr * math.cos(a), C[1] + rr * math.sin(a)))
    disc = poly(ring)
    marks = quiet_marks(C[0], C[1], menus.MOON_R, 197, MOON_MARKS).intersection(disc.buffer(-2.0))
    reseed(195)
    rays_ = []
    for i in range(64):
        a = 2 * math.pi * (i + R.uniform(-.35, .35)) / 64
        r0 = menus.MOON_R + 7 + R.uniform(0, 3)
        r1 = r0 + R.uniform(8, 24) * (1 if i % 3 else 1.6)
        rays_.append(gouge((C[0] + r0 * math.cos(a), C[1] + r0 * math.sin(a)), (C[0] + r1 * math.cos(a), C[1] + r1 * math.sin(a)), R.uniform(1.4, 2.6), R.uniform(-1, 1)))
    return [('b', U(*rays_)), ('b', disc), ('k', marks)]


def moon_at(cx, cy, s):
    return [(r, affinity.translate(affinity.scale(g, s, s, origin=(200, 200)), cx - 200, cy - 200)) for r, g in plain_moon()]


# ------------------------------------------------------------------ the King's crown
# An old crown: three points sharp as thorns, their flanks bowed in, no beads on them
# (the first cut's beads made it a toy).
CROWN_PTS = [(0, 24), (-.4, 16), (-1.6, 8.4), (-3.6, .2), (.8, 6.6), (4.0, 10.6), (7.4, 12.8), (10.9, 8.8), (13.3, 2.8), (15.0, -6.8),
             (16.8, 2.6), (19.1, 8.6), (22.6, 12.8), (26.2, 10.4), (29.4, 6.4), (33.6, .2), (31.6, 8.6), (30.4, 16), (30, 24)]


def crown_layers(x, y, s, rot, stone=True, seed=33, bone=True):
    """The crown in black with its top caught in bone and the Starstone red in front.
    Its base's middle at (x, y), points up. s 1: 30 units wide."""
    reseed(seed)
    sh = U(P_(*CROWN_PTS), S((0, 24), (15, 28.6), (30, 24), (15, 22)))
    cuts = U(G((2.6, 20.8, 27.4, 20.6, 1.5, -1.4)), G((-1.6, 5.4, 4.2, 11.0, 1.25, -.6), (14.0, .4, 10.9, 9.0, 1.15, .5), (32.0, 5.2, 26.8, 11.6, 1.15, .6)))
    socket = P_((13, 16.6), (15, 13.6), (17.2, 16.4), (15, 19.6))
    m = lambda g: affinity.translate(affinity.rotate(affinity.scale(g, s, s, origin=(15, 24)), rot, origin=(15, 24)), x - 15, y - 24)
    L = [('k', m(sh.buffer(1.4, join_style=2, mitre_limit=2.2)))]
    if bone:
        L.append(('b', m(cuts.intersection(sh.buffer(-.4)))))
    L.append(('b', m(socket.buffer(.9))))
    L.append(('k', m(socket)))
    if stone:
        L.append(('r', m(socket.buffer(-.15))))
        L.append(('b', m(G((14.2, 15.0, 15.4, 17.8, .5)))))
    return L


def crown_socket(x, y, s, rot):
    """Where the stone sits in crown_layers(x, y, s, rot), on the page."""
    return turn_pt((x, y + (16.6 - 24) * s), rot, (x, y))


# ------------------------------------------------------------------ 1. the star falls
STAR_FROM = (300, 92)     # the head's page point at the plate's start ...
STAR_TO = (180, 162)      # ... and at its end
STAR_DIR = (-0.86, 0.51)  # the way it falls


def ground1(x):
    return 560 + 22 * math.sin(x * .0061 + 1.1) + 12 * math.sin(x * .017 + .4) - 46 * math.exp(-((x - 360) / 150) ** 2) - 20 * math.exp(-((x + 420) / 220) ** 2)


def pine(x, gy, h, seed):
    """A fir, black: tiers that hang and lift, uneven, a spire on top."""
    r = random.Random(seed)
    pts = [(x - h * .2, gy)]
    tiers = 5
    for j in range(tiers):
        f = j / tiers
        pts += [(x - h * (.24 - .17 * f) - r.uniform(1, 4), gy - h * (f + .1)), (x - h * .05, gy - h * (f + .16))]
    pts += [(x, gy - h * 1.1)]
    for j in range(tiers)[::-1]:
        f = j / tiers
        pts += [(x + h * .05, gy - h * (f + .16)), (x + h * (.24 - .17 * f) + r.uniform(1, 4), gy - h * (f + .1))]
    pts += [(x + h * .2, gy)]
    return P_(*pts)


@piece(BACK)
def p1_sky():
    """Night. Far behind the stars a lid as wide as the sky, shut, cut in the second
    black: whatever the star broke from, dreaming. A ridge of land under it, a castle on
    the right hill, the land and the low sky lit by the falling star."""
    reseed(1101)
    # the sleeper: a shut eye across the sky, its lid's edge sagging between two corners,
    # lashes hanging from it, the lid's fold over it and the brow's creases above
    lid_at = lambda t: (-610 + 1220 * t, 218 + 120 * math.sin(math.pi * t) ** 1.2 - 10 * t)
    lid = taper([lid_at(t) for t in (0, .12, .3, .5, .7, .88, 1)], 2, 2, n=14, mid=17)
    fold = taper([(-560, 206), (-330, 150), (-40, 132), (260, 142), (470, 170), (590, 204)], 2, 2, n=14, mid=9)
    folds = U(fold, taper([(-470, 128), (-200, 64), (110, 50), (400, 88), (540, 132)], 1.6, 1.6, n=12, mid=6),
              taper([(-300, 50), (-20, 8), (300, 22)], 1.2, 1.2, n=10, mid=4))
    lashes = []
    r = random.Random(1103)
    for i in range(19):
        t = clip((i + .5 + r.uniform(-.3, .3)) / 19, .03, .97)
        x, y = lid_at(t)
        l = r.uniform(24, 52) * (0.45 + math.sin(math.pi * t))
        lean = (t - .5) * 90
        lashes.append(taper([(x, y + 4), (x + lean * .35, y + l * .6), (x + lean, y + l)], 6, .6, n=6))
    corner = U(ell(-612, 218, 7, 4, -10), ell(608, 208, 6, 4, 10))
    sleeper = U(lid, folds, corner, *lashes)
    # stars: few, uneven, none on the lit low sky
    stars = []
    r = random.Random(1107)
    tries = 0
    while len(stars) < 34 and tries < 2000:
        tries += 1
        x, y = r.uniform(-640, 640), r.uniform(10, 400)
        if any(math.hypot(x - a, y - b) < 60 for a, b, _ in stars):
            continue
        # not along the star's way
        d = np.array([x - STAR_TO[0], y - STAR_TO[1]])
        along = d @ np.array(STAR_DIR)
        side = abs(d[0] * STAR_DIR[1] - d[1] * STAR_DIR[0])
        if along < 60 and side < 70:
            continue
        stars.append((x, y, r.uniform(2.2, 5.2) * (1.8 if r.random() < .12 else 1.0)))
    sky = U(*[nick_star(x, y, s, 1110 + i) for i, (x, y, s) in enumerate(stars)])
    # where it lights the land: a point low on the left, under its way
    L = np.array([40.0, 560.0])
    xs = np.linspace(-760, 760, 220)
    ridge = [(x, ground1(x)) for x in xs]
    land = poly(ridge + [(760, 760), (-760, 760)])
    # the castle on the right hill
    hx = 360
    hy = ground1(hx)
    keep = U(P_((hx - 30, hy + 4), (hx - 29, hy - 44), (hx + 34, hy - 46), (hx + 35, hy + 4)),
             P_((hx - 44, hy + 2), (hx - 42, hy - 70), (hx - 24, hy - 71), (hx - 23, hy + 2)),
             P_((hx - 47, hy - 70), (hx - 33, hy - 96), (hx - 19, hy - 70)),
             P_((hx + 20, hy + 2), (hx + 21, hy - 84), (hx + 38, hy - 85), (hx + 39, hy + 2)),
             P_((hx + 16, hy - 84), (hx + 30, hy - 118), (hx + 43, hy - 84)),
             taper([(hx + 30, hy - 116), (hx + 30, hy - 138)], 2, 1.4, n=3),
             P_((hx + 26, hy - 136), (hx + 42, hy - 132), (hx + 30, hy - 128)))
    for k in range(6):
        cx_ = hx - 26 + k * 10.5
        keep = keep.difference(P_((cx_, hy - 47), (cx_ + 4.4, hy - 47), (cx_ + 4.2, hy - 39), (cx_ + .2, hy - 39)))
    # Mended: three firs on the near side of the left ridge, where the low sky is strong
    # enough to stand them black (the first cut's far ones dissolved into broken lines).
    pines = [pine(x, ground1(x) + 6, h, 1113 + i) for i, (x, h) in enumerate([(-150, 70), (-124, 98), (-98, 62)])]
    dark_things = U(keep, *pines)
    # The low sky lit by it: lines that close up toward the land and die upward and
    # outward, so the land, the pines and the castle stand black on them.
    def sky_w(x, y):
        g = ground1(x)
        up = clip((g - y) / 190)
        far = abs(x - L[0]) / 700
        return (0.25 + 5.6 * (1 - up) ** 2.4) * clip(1.2 - far) ** .8 * smooth(690, 560, abs(x)) * clip((y - 350) / 50)
    low = P_((-720, 340), (720, 340), (720, 700), (-720, 700)).difference(land.buffer(1.5)).difference(dark_things.buffer(2.5))
    low_sky = knife_lines(low, sky_w, 350, 640, 6.6, 1117)
    # The ridges' edges caught: long slivers along them where the light is strong.
    rim_cuts = []
    r = random.Random(1123)
    x = -600
    while x < 600:
        l = r.uniform(30, 120)
        far = abs(x - L[0]) / 600
        if far < .95 and r.random() < .75:
            a, b = (x, ground1(x) + 3.5), (x + l, ground1(x + l) + 3.5)
            rim_cuts.append(gouge(a, b, 4.2 * (1.05 - far), r.uniform(-1.5, 1.5)))
        x += l + r.uniform(8, 50)
    rims = U(*rim_cuts).difference(dark_things.buffer(2))
    # the castle's left faces caught by the star
    keep_lit = G((hx - 43, hy - 66, hx - 43, hy - 8, 2.6, -.5), (hx - 29, hy - 42, hx - 29, hy - 6, 2.2), (hx + 21, hy - 80, hx + 21, hy - 50, 2.0),
                 (hx - 46, hy - 72, hx - 35, hy - 92, 1.6), (hx + 17, hy - 86, hx + 28, hy - 112, 1.5)).intersection(keep.buffer(.2))
    windows = U(*[P_((hx + 26 + dx, hy - 70 + dy), (hx + 30 + dx, hy - 70 + dy), (hx + 30 + dx, hy - 62 + dy), (hx + 26 + dx, hy - 62 + dy)) for dx, dy in [(0, 0), (1, 30)]])
    # Mended: the vale's stray lines between the ridges are gone; the land is one black.
    return [('d', sleeper), ('b', sky), ('b', low_sky), ('b', rims), ('b', keep_lit), ('r', windows)]


def star_layers(k):
    """The Starstone falling, head at (0, 0), the trail up behind it: a stone of red with
    a bone blaze and a black rim, light torn round it, the trail in tapering slivers that
    break up behind. Three drawings of its boil."""
    reseed(1200 + k)
    u = np.array([-STAR_DIR[0], -STAR_DIR[1]])     # back along the trail
    nrm = np.array([-u[1], u[0]])
    P = lambda a, s: tuple(u * a + nrm * s)
    # the blaze: a teardrop pulled back along the trail
    blaze = S(P(-30, 0), P(-22, 15), P(-2, 24), P(40, 20), P(110, 9 + k), P(170, 1), P(110, -9 - k), P(40, -21), P(-4, -24), P(-22, -14))
    stone = P_(P(-17, 3), P(-9, 9), P(-2, 15), P(9, 10), P(15, 2), P(11, -5), P(4, -13), P(-7, -10), P(-12, -4))
    # rays torn round it, more and longer ahead and below
    r = random.Random(1210 + k)
    rays = []
    for j in range(23):
        a = 2 * math.pi * (j + r.uniform(-.35, .35)) / 23
        d = np.array([math.cos(a), math.sin(a)])
        ahead = -(d @ u)
        if ahead < -.55:
            continue
        r0 = 34 + r.uniform(0, 8)
        r1 = r0 + r.uniform(20, 70) * (0.7 + 0.9 * clip(ahead + .3)) * (1.5 if j % 4 == 1 else 1.0)
        rays.append(gouge(tuple(d * r0), tuple(d * r1), r.uniform(2.4, 4.8), r.uniform(-2, 2)))
    # the trail: slivers parallel to the way, a cone that widens back and breaks up
    trail = []
    r = random.Random(1220 + k)
    for j in range(15):
        side = r.uniform(-1, 1)
        start = 60 + abs(side) * 90 + r.uniform(0, 50)
        length = r.uniform(180, 600) * (1.2 - .6 * abs(side))
        off = side * (10 + 0.05 * start)
        spread = side * 0.07
        a = start
        piece_ = 0
        while a < start + length:
            seg = r.uniform(60, 220) * (1.4 if piece_ == 0 else 1)
            b = min(start + length, a + seg)
            w = (13 - 9 * abs(side)) * (1 - (a - 60) / 820) * r.uniform(.7, 1.1)
            if w > 1.2:
                trail.append(gouge(P(a, off + spread * (a - start)), P(b, off + spread * (b - start)), w, r.uniform(-2, 2)))
            a = b + r.uniform(10, 50) * (1 + piece_ * .5)
            piece_ += 1
    # sparks peeling off below it
    sparks = []
    reds = []
    r = random.Random(1230 + k)
    for j in range(11):
        a = r.uniform(40, 300)
        s = r.uniform(18, 60) * (1 if j % 2 else -1)
        p = np.array(P(a, s))
        d = np.array(STAR_DIR) * r.uniform(.2, .5) + np.array([0, 1]) * r.uniform(.3, .8)
        l = r.uniform(8, 22)
        g = gouge(tuple(p), tuple(p + d * l), r.uniform(1.6, 3.2), r.uniform(-1, 1))
        (reds if j % 5 == 2 else sparks).append(g)
    light = U(blaze, *rays, *trail, *sparks)
    # Mended: the stone's heart is a sliver of light along its upper face, not a box.
    heart = gouge(P(-10, -6), P(6, 6), 3.2, -1.6)
    return [('b', light), ('k', stone.buffer(3.4)), ('r', stone), ('b', heart.intersection(stone.buffer(-1.6))), ('r', U(*reds) if reds else Polygon())]


for _k in range(3):
    def _mk(k=_k):
        return star_layers(k)
    _mk.__name__ = 'p1_star%d' % _k
    piece([-200, -480, 820, 680])(_mk)


# ------------------------------------------------------------------ 2. the crown is made
STONE2 = (26, 300)        # where the tongs hold the stone over its socket


def spike(x, y, W, H, lean):
    """A crown's point: a thorn, its flanks bowed in, from a base W wide at y to a tip H up."""
    L = [(-.5, 0), (-.34, .22), (-.17, .5), (-.06, .8)]
    pts = [(x + W * a + lean * f, y + 3 - (H + 3) * f) for a, f in L] + [(x + lean, y - H)]
    pts += [(x - W * a + lean * f, y + 3 - (H + 3) * f) for a, f in L[::-1]]
    return P_(*pts)


def crown3(cx, cy, rx, ry, seed, band=54, socket=True, tall=1.0):
    """A crown seen a little from above, its front to us: the band a curved strip, the
    back rim seen over it, the inside black; five points on the front and four behind,
    each a thorn. One black mass. Returns (ink, cuts, socket hole or None)."""
    r = random.Random(seed)
    arc = lambda a0, a1, dy=0.0, n=40: [(cx + rx * math.cos(a), cy + ry * math.sin(a) + dy) for a in np.linspace(a0, a1, n)]
    body = poly(arc(0, math.pi) + arc(math.pi, 2 * math.pi) + [(cx + rx, cy)])          # the top opening, black inside
    strip = poly(arc(math.pi, 0) + arc(0, math.pi, band))                                 # the front band
    shapes = [body, strip]
    tines = []
    # front points rise from the band's top edge, back ones from the far rim
    for k, (a, h, w) in enumerate([(math.pi * .87, .66, .19), (math.pi * .71, .9, .22), (math.pi * .5, 1.22, .25), (math.pi * .29, .88, .22), (math.pi * .13, .64, .19),
                                     (math.pi * 1.18, .56, .16), (math.pi * 1.4, .7, .17), (math.pi * 1.62, .66, .17), (math.pi * 1.84, .54, .16)]):
        x = cx + rx * math.cos(a)
        y = cy + ry * math.sin(a)
        H = ry * 3.1 * h * tall * r.uniform(.94, 1.06) * 1.1
        W = rx * w * r.uniform(.92, 1.08)
        lean = -math.cos(a) * W * .35
        shapes.append(spike(x, y, W, H, lean))
        tines.append((x, y, W, H, lean, k < 5))
    # Mended: the outer points end with the band, no step out past it.
    ink = U(*shapes).intersection(P_((cx - rx, cy - 400), (cx + rx, cy - 400), (cx + rx, cy + 400), (cx - rx, cy + 400)))
    cuts = []
    # light from above: the band's top edge, the points' right flanks, the far rim
    cuts.append(taper(arc(math.pi * .9, math.pi * .1, 2.5, 14), 3.2, 2.4, n=4, mid=5.6))
    cuts.append(taper(arc(math.pi * 1.12, math.pi * 1.88, 3.0, 12), 1.6, 1.4, n=4, mid=3.4))
    cuts.append(taper(arc(math.pi * .78, math.pi * .3, band * .7, 10), 1.2, 1.0, n=4, mid=3.0))
    for x, y, W, H, lean, front in tines:
        cuts.append(gouge((x + W * .26, y - 4), (x + lean * .78 + W * .04, y - H * .78), W * (.17 if front else .1), -1.2))
    hole = None
    if socket:
        sx, sy = cx + rx * .02, cy + ry + band * .5
        s = band * .26
        hole = P_((sx - s, sy), (sx, sy - s * 1.1), (sx + s * 1.05, sy + 1), (sx + 1, sy + s * 1.15))
    return ink, U(*cuts).intersection(ink.buffer(-1.0)), hole


@piece(BACK)
def p2_forge():
    """The stone held over its socket in tongs; its light bursts out of the black round
    it, and against that light the crown on the anvil, the tongs and the gloved hand."""
    reseed(2101)
    S_ = np.array(STONE2)
    # the light: a heart of knife lines round the stone and torn rays beyond it, upward
    heart_r = 138
    heart = ell(S_[0], S_[1], heart_r, heart_r * .94, n=90)
    def heart_w(x, y):
        d = math.hypot(x - S_[0], y - S_[1]) / heart_r
        return 0.4 + 4.6 * d ** 3.0
    heart_lines = knife_lines(heart.buffer(-1.5), heart_w, S_[1] - heart_r, S_[1] + heart_r, 6.0, 2103)
    reach = lambda a: 300 + 240 * abs(math.sin(a)) ** .5
    rays = glory(STONE2, heart_r + 6, reach, 31, 2105, a0=math.pi * .9, a1=math.pi * 2.1, w=(8, 24))
    rays = rays.intersection(P_((-620, -10), (620, -10), (620, 470), (-620, 470)))
    # the crown, pale in the stone's light, and the anvil it stands on
    ccx, ccy, crx, cry = 8, 452, 150, 30
    crown_ink, crown_cuts, hole = crown3(ccx, ccy, crx, cry, 2107, band=52)
    inside = ell(ccx, ccy + 1, crx * .93, cry * .74, n=60)
    def crown_shade(x, y):
        low = clip((y - (ccy + cry * .4)) / 46)
        left = clip(1.0 - (x - ccx + crx) / (2 * crx))
        tine = clip((ccy - y) / 60) * clip(.55 - (x - ccx) / (2 * crx) * .4 + .25 * math.sin(x * .09))
        return clip(.32 + 1.1 * low * (.5 + .7 * left) + .9 * tine)
    crown_hatch = hatch(crown_ink.buffer(-2.0), 58, 4.2, 2.4, 0, crown_shade, .4, 1.0, 2111)
    crown_creases = U(gouge((ccx - crx * .86, ccy + cry * .62 + 4), (ccx + crx * .84, ccy + cry * .58 + 4), 3.0, -cry * .28),
                      gouge((ccx - crx * .7, ccy + cry + 40), (ccx + crx * .4, ccy + cry + 42), 2.2, -4)).intersection(crown_ink.buffer(-1.5))
    anvil = U(S((-150, 548, 'c'), (-240, 542), (-330, 536), (-420, 524, 'c'), (-350, 560), (-250, 576), (-150, 584, 'c')),
              P_((-160, 544), (176, 542), (180, 584), (-160, 586)),
              P_((172, 544), (236, 546), (242, 568), (180, 582)),
              S((-110, 584, 'c'), (-74, 610), (-80, 660, 'c'), (-150, 704), (170, 704), (96, 660, 'c'), (90, 610), (124, 584, 'c')),
              P_((-210, 700), (220, 700), (240, 760), (-230, 760)))
    anvil_top = lambda x: 544 - 20 * clip((-150 - x) / 270) if x < -150 else 544
    def anvil_w(x, y):
        depth = (y - anvil_top(x)) / 34
        return 4.2 * clip(1 - depth) ** 1.3 * clip(1.1 - abs(x - 20) / 420)
    anvil_lines = knife_lines(anvil.buffer(-2).intersection(P_((-430, 500), (250, 500), (250, 600), (-430, 600))), anvil_w, 530, 600, 5.6, 2113)
    anvil_lit = U(gouge((-414, 526), (-160, 547), 6, 2), gouge((-150, 545), (170, 544), 5.4, -1.5), gouge((180, 547), (234, 549), 3.4, -.5),
                  anvil_lines)
    # the tongs: two jaws from the upper right meeting at the stone, a fist in a black glove
    jaw1 = taper([(S_[0] + 12, S_[1] - 18), (90, 236), (160, 180), (226, 132)], 10, 15, n=12)
    jaw2 = taper([(S_[0] + 20, S_[1] - 2), (104, 254), (176, 204), (246, 160)], 10, 15, n=12)
    bit1 = taper([(S_[0] - 6, S_[1] - 20), (S_[0] + 14, S_[1] - 18)], 9, 11, n=3)
    bit2 = taper([(S_[0] + 14, S_[1] + 16), (S_[0] + 22, S_[1] - 2)], 9, 11, n=3)
    pin = ell(124, 236, 10, 10)
    fist = S((206, 124), (240, 100), (290, 100), (326, 126), (330, 170), (304, 196), (260, 198), (224, 180), (204, 154))
    KNUCKLES = [(218 + k * 17, 120 - k * 6 + (k % 2) * 3) for k in range(4)]
    knuckles = U(*[ell(x, y, 14, 12) for x, y in KNUCKLES])
    # Mended: the fingers curl round the handles, each its own lump, their backs to the stone.
    FINGERS = [(208, 150, 15, 12, -40), (222, 172, 15.5, 12.5, -32), (244, 188, 15.5, 12.5, -20), (270, 196, 14.5, 12, -10)]
    fingers = U(*[ell(x, y, a, b, rot) for x, y, a, b, rot in FINGERS])
    thumb = taper([(236, 184), (214, 198), (196, 192)], 16, 9, n=4)
    sleeve = S((286, 108, 'c'), (356, 24), (466, -10), (620, -20, 'c'), (640, 220, 'c'), (500, 224), (386, 208), (316, 192, 'c'))
    hand = U(fist, knuckles, fingers, thumb)
    tongs = U(jaw1, jaw2, bit1, bit2, pin, hand, sleeve)
    # Mended: the hand and the tongs keep the stone's light, so they read off the dark.
    # Each finger's curl and each knuckle catches a crescent on its side toward the stone;
    # the jaws, the thumb and the sleeve keep a broken rim where they leave the heart of
    # the light; the glove's cuff is cut across the wrist.
    crescents = []
    for x, y, a, b, rot in FINGERS:
        f = ell(x, y, a, b, rot)
        crescents.append(f.difference(affinity.translate(f, 4.6, -3.8)).intersection(f.buffer(-1.0)))
    for x, y in KNUCKLES:
        kn = ell(x, y, 14, 12)
        crescents.append(kn.difference(affinity.translate(kn, 3.4, 3.2)).intersection(kn.buffer(-1.0)).intersection(P_((x - 20, y - 30), (x + 4, y - 30), (x - 6, y + 2), (x - 20, y + 2))))
    jaw_rim = lit_rim(U(jaw1, jaw2, pin), (-.45, .89), 3.0, 2117, .3, run=(30, 90), gap=(6, 14)).difference(heart.buffer(6))
    thumb_rim = lit_rim(thumb, (-.78, .62), 3.4, 2119, .25)
    sleeve_rim = lit_rim(sleeve, (-.3, .95), 3.6, 2121, .45, run=(40, 120), gap=(8, 22))
    cuff = U(gouge((300, 96), (334, 188), 4.4, 9), gouge((310, 92), (350, 70), 2.0, -2))
    folds = gouge((350, 176), (440, 190), 2.0, 3)
    tongs_lit = U(*crescents, jaw_rim, thumb_rim, sleeve_rim, cuff, folds, gouge((116, 228), (130, 222), 2.4)).intersection(tongs.buffer(-1.0))
    stone = P_((S_[0] - 13, S_[1] - 4), (S_[0] - 6, S_[1] - 14), (S_[0] + 8, S_[1] - 12), (S_[0] + 14, S_[1] + 1), (S_[0] + 6, S_[1] + 13), (S_[0] - 9, S_[1] + 10))
    dark = U(anvil, tongs)
    light = U(heart.difference(heart_lines), rays).difference(dark.buffer(2.5)).difference(crown_ink.buffer(3.0))
    L = [('b', light), ('k', dark), ('b', anvil_lit.intersection(anvil.buffer(-1))), ('b', tongs_lit),
         ('k', crown_ink.buffer(3.2)), ('b', crown_ink), ('k', U(inside, crown_hatch, crown_creases))]
    if hole is not None:
        L += [('k', hole.buffer(2.0)), ('d', hole)]
    L += [('k', stone.buffer(3.6)), ('r', stone), ('b', gouge((S_[0] - 7, S_[1] - 6), (S_[0] + 5, S_[1] - 8), 2.6, -1))]
    return L


def sparks2(k):
    """Sparks off the stone as it goes in: bone slivers flung out, two red."""
    r = random.Random(2200 + k)
    out, reds = [], []
    for j in range(16):
        a = r.uniform(-math.pi, math.pi)
        if 0.5 < a < 2.4:      # none down into the crown
            continue
        r0 = r.uniform(26, 70)
        l = r.uniform(10, 34) * (1.4 if j % 5 == 0 else 1)
        p = (math.cos(a) * r0, math.sin(a) * r0)
        q = (math.cos(a) * (r0 + l), math.sin(a) * (r0 + l) + l * .2)
        g = gouge(p, q, r.uniform(2.0, 3.6), r.uniform(-1.5, 1.5))
        (reds if j % 6 == 3 else out).append(g)
    L = [('b', U(*out))]
    if reds:
        L.append(('r', U(*reds)))
    return L


for _k in range(3):
    def _mks(k=_k):
        return sparks2(k)
    _mks.__name__ = 'p2_sparks%d' % _k
    piece([-120, -120, 240, 240])(_mks)


# ------------------------------------------------------------------ 3. the kings kneel to the light
MON3 = (0, 196)           # the lunette's middle: the Church's tamed light in its monstrance
LUNETTE3 = (44, 60)       # the lunette's light, and the ring's outer edge
FLOOR3 = 478              # where the monstrance's foot meets the floor
# the kings: [the front foot's page point, scale, flipped (facing -x)]
KINGS3 = [((-262, 590), 1.5, False), ((-150, 548), 1.02, False), ((236, 572), 1.26, True)]


def kneeling_king(bow=0.0, stone=False, seed=3150):
    """A king kneeling on one knee in profile, facing +x, the front foot's toe on (0, 0):
    the front knee up, the back knee down under the cloak, light between the two legs;
    hands joined and raised, head bowed under his crown, the cloak trailing on the floor
    behind him. bow 1: head and hands lower."""
    reseed(seed)
    hip = (10, -42)
    up = lambda p: turn_pt(p, 14 * bow, hip)
    body = poly(spline([(48, 0), (44, -6), (41, -24), (40, -34, 'c'), (35, -40, 'c'), (20, -40), (14, -46, 'c'),
                        up((17, -50)), up((21, -52)), up((30, -60)), up((37, -64)), up((39, -75, 'c')) + ('c',), up((34, -76)), up((24, -64)), up((17, -62)),
                        up((19, -70)), up((24, -74)), up((22, -81)), up((14, -90)), up((5, -86)), up((4, -76)), up((-5, -71)),
                        (-14, -60), (-24, -42), (-36, -22), (-50, -6), (-68, 1, 'c'), (-30, 2), (2, 1, 'c'), (9, -14), (15, -29, 'c'), (26, -31, 'c'),
                        (31, -22), (33, -5, 'c'), (31, 0, 'c')], n=6))
    ct = up((13, -88))
    crown = crown_layers(ct[0], ct[1], .56, 16 + 14 * bow, stone, seed + 1)
    cuts = U(gouge(up((-4, -68)), (-34, -14), 2.2, -4), gouge(up((4, -66)), (-12, -10), 1.6, -3), gouge((-60, -2), (-24, -1), 1.4, 1),
             gouge(up((20, -56)), up((33, -63)), 1.4, -.6), gouge((22, -38), (37, -37), 1.4, -.5)).intersection(body.buffer(-1.2))
    return [('k', body), ('b', cuts)] + crown


for _b in range(2):
    def _mkk(b=_b):
        return kneeling_king(b, True)
    _mkk.__name__ = 'p3_king%d' % _b
    piece([-80, -116, 130, 124], True)(_mkk)


@piece([-80, -116, 130, 124], True)
def p3_king_far():
    return kneeling_king(.7, False, 3160)


@piece([-80, -116, 130, 124], True)
def p3_king_right():
    return kneeling_king(.35, False, 3170)


def shard_of(cx, cy):
    """The shard kept in the lunette: a splinter of crystal drawn in black lines."""
    shard = P_((cx - 4, cy - 26), (cx + 12, cy - 8), (cx + 6, cy + 24), (cx - 10, cy + 12), (cx - 13, cy - 6))
    return U(shard.exterior.buffer(1.5), gouge((cx - 4, cy - 24), (cx + 1, cy + 18), 1.2), gouge((cx - 12, cy - 5), (cx + 10, cy - 7), 1.0))


@piece(BACK)
def p3_glory():
    """The Church's light kept in a monstrance: its lunette of light in a ring of bone
    metal, a sunburst cut round it in the Church's ink (long straight rays and short flame
    rays by turns), a cross over it; its stem, knops and foot in bone, shaded with the
    knife. The floor before it lit in a pool of the same ink that dies into the dark; the
    kings kneel in the pool (pieces of their own)."""
    reseed(3101)
    cx, cy = MON3
    rin, rout = LUNETTE3
    r = random.Random(3103)
    c = np.array([cx, cy])
    rays = []
    n = 30
    for k in range(n):
        a = -math.pi / 2 + 2 * math.pi * (k + r.uniform(-.1, .1)) / n
        d = np.array([math.cos(a), math.sin(a)])
        nr = np.array([-d[1], d[0]])
        r0 = rout + 8 + r.uniform(0, 4)
        if k % 2 == 0:
            r1 = r0 + r.uniform(150, 196) * (1.14 if k % 4 == 0 else .92)
            w = r.uniform(10, 14)
            p0, p1 = c + d * r0, c + d * r1
            m = p0 + (p1 - p0) * .25
            rays.append(P_(tuple(p0 + nr * w * .3), tuple(m + nr * w * .5), tuple(p1), tuple(m - nr * w * .5), tuple(p0 - nr * w * .3)))
        else:
            r1 = r0 + r.uniform(80, 112)
            pts = []
            for j in range(7):
                t = j / 6
                s = math.sin(t * math.pi * 2.2 + k) * 5.0 * (1 - t * .5)
                pts.append(tuple(c + d * (r0 + (r1 - r0) * t) + nr * s))
            rays.append(taper(pts, 8, .8, n=6, mid=9))
    for k in range(40):
        a = 2 * math.pi * (k + r.uniform(-.35, .35)) / 40
        d = np.array([math.cos(a), math.sin(a)])
        r0 = 262 + r.uniform(0, 26)
        rays.append(gouge(tuple(c + d * r0), tuple(c + d * (r0 + r.uniform(10, 30))), r.uniform(2.0, 3.4), r.uniform(-1, 1)))
    rays = U(*rays)
    # the monstrance in bone: the ring round the lunette, a cross over it, the stem with
    # two knops, a broad foot standing on the floor
    ring = ell(cx, cy, rout, rout * .98, n=72).difference(ell(cx, cy, rin, rin * .98, n=60))
    top = cy - rout
    cross = U(taper([(cx, top + 4), (cx, top - 60)], 12, 9, n=4), taper([(cx - 24, top - 38), (cx + 24, top - 39)], 9, 9, n=3),
              P_((cx - 10, top - 58), (cx, top - 76), (cx + 10, top - 58)))
    bot = cy + rout
    foot_y = FLOOR3
    stem = U(taper([(cx, bot - 4), (cx + 1, bot + 40), (cx, foot_y - 56)], 17, 14, n=6, mid=12),
             ell(cx, bot + 26, 19, 11), ell(cx + 1, bot + 78, 14, 9),
             P_((cx - 13, foot_y - 60), (cx - 32, foot_y - 30), (cx - 80, foot_y - 4), (cx - 82, foot_y + 2), (cx + 84, foot_y + 2), (cx + 82, foot_y - 4), (cx + 34, foot_y - 30), (cx + 13, foot_y - 60)))
    metal = U(ring, cross, stem)
    # the knife's shade on the metal: its right side and underside away from the lunette
    def shade(x, y):
        right = clip((x - cx) / 40 + .3)
        if y > bot:
            return clip(.2 + .9 * right)
        a = math.atan2(y - cy, x - cx)
        return clip(.15 + .8 * clip(math.cos(a - .6)))
    metal_hatch = hatch(metal.buffer(-2.2), 62, 3.6, 2.0, 0, shade, .35, 1.0, 3105)
    grooves = U(ell(cx, cy, (rin + rout) / 2 + .8, ((rin + rout) / 2 + .8) * .98, n=72).exterior.buffer(1.0),
                gouge((cx - 18, bot + 26), (cx + 18, bot + 26), 1.8, 1.5), gouge((cx - 13, bot + 78), (cx + 13, bot + 78), 1.5, 1.2),
                gouge((cx - 70, foot_y - 6), (cx + 72, foot_y - 6), 1.8, 1.5), gouge((cx - 22, foot_y - 34), (cx + 24, foot_y - 34), 1.4, .8))
    # the floor: a pool of the light round the foot, in knife lines that are broad at the
    # foot and thin away to nothing
    floor_ = P_((-700, foot_y + 2), (700, foot_y + 2), (700, 640), (-700, 640))
    def floor_w(x, y):
        d = math.hypot((x - cx) / 380, (y - (foot_y + 10)) / 150)
        return 4.6 * clip(1 - d) ** 1.3 * clip((y - foot_y - 2) / 6)
    pool = knife_lines(floor_, floor_w, foot_y + 2, 640, 6.4, 3107, least=.45)
    rays = rays.difference(floor_.buffer(4)).difference(metal.buffer(4)).difference(ell(cx, cy, rout + 4, rout + 4))
    return [('c', rays), ('k', metal.buffer(3.0)), ('b', metal), ('k', U(metal_hatch, grooves).intersection(metal.buffer(-.6))), ('c', pool.difference(metal.buffer(3)))]


def lunette_boil(k):
    """The lunette's light, three drawings: its knife lines lift and settle round the shard."""
    rin = LUNETTE3[0]
    lun = ell(0, 0, rin + 1, (rin + 1) * .98, n=60)
    lines = knife_lines(lun, lambda x, y: 0.5 + 3.0 * (math.hypot(x, y) / rin) ** 3 + .45 * (1 + math.sin(y * .3 + k * 2.1)), -rin - 1, rin + 1, 5.6, 3110 + k)
    sh = shard_of(0, 0)
    return [('c', lun.difference(lines).difference(sh)), ('k', sh)]


for _k in range(3):
    def _mkl(k=_k):
        return lunette_boil(k)
    _mkl.__name__ = 'p3_light%d' % _k
    piece([-50, -50, 100, 100])(_mkl)


# ------------------------------------------------------------------ 4. his daughter would not
SUN4 = (40, 290, 232)     # the smoke-dimmed disc behind her land
HOR4 = 456                # the far land's line
KEEP4 = 122               # the burnt keep's middle on it
CIRC4 = (14, 584, 112, 27)  # the circlet: its middle, its half widths, lying in the ash
POLE4 = [(-112, 462), (-98, 298)]   # the snapped banner's pole, on the far land against the disc


def hor4(x):
    return HOR4 + 5 * math.sin(x * .012 + .7) + 3 * math.sin(x * .031)


def circlet_layers(cx, cy, rx, ry, h=14.0, tilt=-3.0):
    """The daughter's circlet lying in the ash, its brow to us: a slim band seen from
    above at a slant, the inside black, the far rim caught in one thin line; two small
    uneven points and the little setting on the brow holding a stone in the Church's ink
    (the Archangel wears it now)."""
    arc = lambda a0, a1, dy=0.0, n=70: [(cx + rx * math.cos(a), cy + ry * math.sin(a) + dy) for a in np.linspace(a0, a1, n)]
    front = poly(arc(0, math.pi, 0) + arc(math.pi, 0, -h))
    inside = poly(arc(0, 2 * math.pi, -h))
    top = lambda a: (cx + rx * math.cos(a), cy + ry * math.sin(a) - h)
    pts = []
    for a, H, W in [(math.pi / 2 + .42, 36, 15), (math.pi / 2 - .36, 27, 13)]:
        x, y = top(a)
        pts.append(P_((x - W * .5, y + 3), (x - W * .16, y - H * .55), (x + .8, y - H), (x + W * .2, y - H * .5), (x + W * .5, y + 3)))
    sx, sy = top(math.pi / 2)
    setting = P_((sx, sy - 44), (sx + 10, sy - 18), (sx, sy + 5), (sx - 10, sy - 18))
    stone = P_((sx, sy - 35), (sx + 5.4, sy - 18), (sx, sy - 3), (sx - 5.4, sy - 18))
    metal = U(front, *pts, setting)
    far_rim = taper(arc(math.pi * 1.08, math.pi * 1.92, -h + 2.2, 24), .4, .4, n=4, mid=3.0)
    # the knife's shade on the band: darker to its ends, where it turns away
    def shade(x, y):
        return clip(abs(x - cx) / rx * 1.3 - .45)
    band_hatch = hatch(front.buffer(-1.4), 76, 3.4, 1.8, 0, shade, 0, 1.0, 4113)
    nicks = U(gouge((cx - rx * .5, cy + ry * .86 - 2), (cx - rx * .46, cy + ry * .86 - h + 2), 1.4),
              gouge((cx + rx * .36, cy + ry * .93 - 2), (cx + rx * .39, cy + ry * .93 - h + 2), 1.3),
              gouge((sx - 3.6, sy - 32), (sx - 7.4, sy - 18), 1.2, -.4))
    L = [('k', U(inside, metal).buffer(3.0)), ('k', inside), ('b', far_rim.intersection(inside.buffer(-.4))), ('b', metal), ('k', U(band_hatch, nicks).intersection(metal.buffer(-.6))),
         ('k', setting.difference(setting.buffer(-2.2))), ('c', stone)]
    return [(r_, affinity.rotate(g, tilt, origin=(cx, cy))) for r_, g in L]


def smoke_density(x, y, puffs):
    """How thick the smoke is at (x, y): 1 in a billow's heart, 0 outside them all."""
    return max(clip(1.25 - math.hypot(x - px, y - py) / pr) for px, py, pr in puffs)


@piece(BACK)
def p4_ash():
    """Her land burnt: a disc of light dimmed by smoke, the burnt keep small on its crag
    at the disc's foot with fire in its windows, its smoke going up across the disc in
    one black column of billows; her banner's pole snapped on the far land,
    its cloth hanging; and near, in the ash lit by the glow, her circlet. She is never shown."""
    reseed(4101)
    cx, cy, R = SUN4
    disc = disc_ring(cx, cy, R, 4102)
    kx = KEEP4
    by = HOR4 - 32
    # the smoke: billows off the keep's broken top, growing and leaning left as they rise
    puffs = []
    r = random.Random(4104)
    for j in range(13):
        t = j / 12
        puffs.append((kx - 2 - 250 * t ** 1.4 + r.uniform(-8, 8), by - 100 - 290 * t + r.uniform(-6, 6), 14 + 44 * t + r.uniform(-4, 4)))
    # PLATES4: the disc is plain bone, no knife lines across it; the smoke that the lines
    # closing up used to make is cut as billows of its own, black, a few of the larger
    # caught in one curl of light.
    # The column is laid denser than the old puffs (a puff every half step, drifting in a
    # slow S) so the billows run together into one rising body, narrow off the keep and
    # loosening at the top, and do not stand in a row like beads.
    r = random.Random(4106)
    billows, curls = [], []
    steps = 22
    for j in range(steps + 1):
        t = j / steps
        px = kx - 2 - 250 * t ** 1.4 + 16 * math.sin(t * 5.2) + r.uniform(-5, 5)
        py = by - 98 - 292 * t + r.uniform(-4, 4)
        rr = (8 + 31 * t) * (1 + r.uniform(-.14, .14))
        n_ = 9 + int(5 * r.random())
        ring_ = [(px + rr * (1 + r.uniform(-.12, .1)) * math.cos(a), py + rr * (1 + r.uniform(-.12, .1)) * .8 * math.sin(a))
                 for a in np.linspace(0, 2 * math.pi, n_, endpoint=False) + r.uniform(0, 1)]
        billows.append(poly(ring_).buffer(rr * .18, join_style=1).buffer(-rr * .1))
        if j >= 6 and j % 4 == 2:
            a0, a1 = math.radians(150 + r.uniform(-10, 10)), math.radians(240 + r.uniform(-10, 10))
            arc = [(px + rr * .86 * math.cos(a), py + rr * .86 * .8 * math.sin(a)) for a in np.linspace(a0, a1, 7)]
            curls.append(taper(arc, .4, .4, n=5, mid=max(2.6, rr * .11)))
    smoke = U(*billows)
    curls = U(*curls).intersection(smoke.buffer(-2.0))
    marks4 = quiet_marks(cx, cy, R, 4108, [(28, 20, .04, 2.8), (58, 10, .045, 2.0), (-22, 8, .05, 1.8)])
    # the far land, the crag and the keep on it, broken at the top, burnt hollow
    land = poly([(x, hor4(x)) for x in np.linspace(-760, 760, 120)] + [(760, 760), (-760, 760)])
    crag = S((kx - 84, HOR4 + 4, 'c'), (kx - 52, HOR4 - 14), (kx - 30, HOR4 - 30), (kx + 10, HOR4 - 36), (kx + 44, HOR4 - 26), (kx + 74, HOR4 - 8), (kx + 96, HOR4 + 4, 'c'))
    tower = P_((kx - 26, by + 6), (kx - 24, by - 82), (kx - 18, by - 90), (kx - 13, by - 80), (kx - 7, by - 96), (kx, by - 86), (kx + 7, by - 100), (kx + 12, by - 88),
               (kx + 18, by - 92), (kx + 24, by - 78), (kx + 26, by + 6))
    side = P_((kx + 24, by + 6), (kx + 25, by - 40), (kx + 30, by - 47), (kx + 35, by - 38), (kx + 41, by - 52), (kx + 47, by - 40), (kx + 50, by + 6))
    wall = P_((kx - 66, by + 14), (kx - 64, by - 16), (kx - 58, by - 12), (kx - 52, by - 22), (kx - 44, by - 14), (kx - 36, by - 18), (kx - 26, by - 12), (kx - 26, by + 14))
    keep = U(crag, tower, side, wall)
    holes = U(P_((kx - 10, by - 62), (kx - 4, by - 63), (kx - 4, by - 50), (kx - 10, by - 50)), P_((kx + 6, by - 36), (kx + 12, by - 37), (kx + 12, by - 25), (kx + 6, by - 24)),
              P_((kx + 33, by - 24), (kx + 38, by - 25), (kx + 38, by - 15), (kx + 33, by - 15)))
    flames = U(P_((kx - 6, by - 84), (kx - 3, by - 98), (kx + 1, by - 92), (kx + 4, by - 108), (kx + 8, by - 92), (kx + 10, by - 86)),
               P_((kx + 34, by - 44), (kx + 37, by - 56), (kx + 40, by - 50), (kx + 43, by - 46)))
    hearts = U(P_((kx - 1, by - 86), (kx + 3, by - 99), (kx + 6, by - 88)), P_((kx + 36, by - 45), (kx + 38, by - 52), (kx + 41, by - 46)))
    keep_lit = G((kx - 25, by - 76, kx - 25, by - 4, 1.8, -.4), (kx - 63, by - 12, kx - 63, by + 10, 1.4)).intersection(keep.buffer(-.2))
    # her banner: the pole planted on the far land, snapped, its top hanging by a splinter
    (px0, py0), (px1, py1) = POLE4
    pole = taper([(px0, py0), (px1, py1)], 7.5, 6, n=3)
    hang = taper([(px1, py1), (px1 + 16, py1 + 30), (px1 + 26, py1 + 70)], 6, 4.6, n=5)
    splinters = P_((px1 - 3, py1 + 2), (px1 - 1, py1 - 14), (px1 + 2, py1 - 2), (px1 + 4, py1 - 12), (px1 + 5, py1 + 3))
    cloth = P_((px1 + 12, py1 + 20), (px1 + 30, py1 + 26), (px1 + 46, py1 + 40), (px1 + 52, py1 + 72), (px1 + 45, py1 + 96), (px1 + 40, py1 + 78),
               (px1 + 33, py1 + 104), (px1 + 27, py1 + 84), (px1 + 19, py1 + 96), (px1 + 20, py1 + 60))
    banner = U(pole, hang, splinters, cloth)
    cloth_cuts = G((px1 + 24, py1 + 34, px1 + 28, py1 + 82, 1.6, 2), (px1 + 36, py1 + 40, px1 + 41, py1 + 74, 1.3, 1.5)).intersection(cloth.buffer(-1.2))
    # near: the ash, its crust lit by the glow in knife lines that die off downward and
    # away; a black halo round the circlet so it lies clean in it
    ccx, ccy, crx, cry = CIRC4
    ash = P_((-700, 500), (700, 500), (700, 640), (-700, 640))
    crust = lambda x: 512 + 18 * math.sin(x * .011 + 1.6) + 9 * math.sin(x * .029)
    def ash_w(x, y):
        dy = (y - crust(x)) / 66
        far = abs(x - ccx) / 400
        return 3.4 * clip(1 - dy) ** 1.4 * clip(1.15 - far) ** .8 * clip((y - crust(x)) / 4)
    circ = circlet_layers(ccx, ccy, crx, cry)
    circ_ink = ink_of(circ)
    ash_lines = knife_lines(ash, ash_w, 505, 600, 6.0, 4109, least=.5).difference(circ_ink.buffer(10))
    dark = U(land, keep, banner)
    light = disc.difference(dark.buffer(1.5)).difference(smoke).difference(marks4)
    curls = curls.intersection(disc.buffer(-3))
    return ([('b', light), ('b', curls), ('k', keep), ('b', keep_lit), ('k', flames.buffer(1.6)), ('r', U(flames, holes)), ('b', hearts),
             ('k', banner), ('b', cloth_cuts), ('b', ash_lines)] + circ)


def embers4(k):
    """Embers in the ash round the circlet, three drawings: a few red flecks and a spark
    or two, one going out and another taking."""
    r = random.Random(4200 + k)
    reds, bones = [], []
    spots = [(-250, 548), (-186, 600), (-150, 526), (176, 530), (214, 596), (262, 558), (-224, 620), (150, 614)]
    for i, (x, y) in enumerate(spots):
        if (i + k) % 3 == 0:
            continue
        l = r.uniform(3, 7)
        a = r.uniform(-.6, .6) - math.pi / 2
        reds.append(gouge((x, y), (x + math.cos(a) * l, y + math.sin(a) * l), r.uniform(2.0, 3.2), r.uniform(-.6, .6)))
        if r.random() < .35:
            p = (x + r.uniform(-6, 6), y - r.uniform(14, 40))
            bones.append(gouge(p, (p[0] + r.uniform(-3, 3), p[1] - r.uniform(5, 9)), 1.6))
    return [('k', U(*reds).buffer(1.2)), ('r', U(*reds))] + ([('b', U(*bones))] if bones else [])


for _k in range(3):
    def _mke(k=_k):
        return embers4(k)
    _mke.__name__ = 'p4_embers%d' % _k
    piece([-300, 480, 600, 160])(_mke)


# ------------------------------------------------------------------ 5. the king hangs
MOON5 = (70, 290, 1.42)   # the moon's middle and its scale (menus.moon is cut in a 400 box)
ROPE5 = (128, 126)        # where the King's rope is tied on the arm of the tree
KING5 = 1.45
PERCH5 = [(-14, 100, 1.05, False), (262, 100, .92, True)]
CROW5_S = 0.72            # the crows' scale on their perches (times each perch's own)


@piece(BACK)
def p5_moon():
    """A great bone moon. The tree reaches across it from the left; on the horizon under
    it far fires, the ground about each caught by it."""
    reseed(3101)
    cx, cy, s = MOON5
    L = moon_at(cx, cy, s)
    # the tree: its trunk on the left in the dark, one long arm out across the moon
    trunk = U(taper([(-176, 760), (-160, 600), (-136, 440), (-126, 300), (-110, 170), (-96, 60), (-80, -20)], 66, 28, n=14, mid=46),
              taper([(-170, 600), (-230, 620), (-300, 616)], 24, 3, n=6), taper([(-150, 610), (-96, 632), (-40, 630)], 20, 3, n=6))
    arm = taper([(-120, 170), (-60, 128), (0, 108), (60, 114), (170, 122), (280, 108), (380, 78), (440, 44)], 32, 5, n=16, mid=20)
    up = taper([(-94, 40), (-150, -20)], 22, 10, n=4)
    low = menus.twig([(-136, 360), (-210, 320), (-290, 318), (-360, 290)], 15, 3105, 1)
    twig2 = taper([(-150, 98), (-120, 56), (-84, 30), (-76, -10)], 11, 2, n=6)
    twig3 = taper([(236, 114), (282, 146), (324, 156), (370, 186)], 9, 1.5, n=6)
    twig4 = taper([(-12, 104), (20, 70), (30, 36)], 8, 1.5, n=5)
    twig5 = taper([(330, 92), (380, 108), (420, 140)], 6, 1.2, n=5)
    tree = U(trunk, arm, up, low, twig2, twig3, twig4, twig5)
    bark = G((-142, 560, -128, 420, 3.0, -3), (-130, 380, -122, 250, 2.6, -2), (-118, 220, -98, 100, 2.2, -2),
             (-90, 140, -20, 112, 2.4, -1), (0, 104, 60, 108, 2.0, -1), (60, 112, 150, 118, 1.6, -.5))
    # the land, the fires on its far edge
    hor = lambda x: 590 + 6 * math.sin(x * .013 + .5) + 4 * math.sin(x * .041)
    land = poly([(x, hor(x)) for x in np.linspace(-760, 760, 120)] + [(760, 760), (-760, 760)])
    fires, hearts, glow = [], [], []
    r = random.Random(3111)
    # Mended: the two far fires that floated alone in the dark are gone, and the ground
    # either side of each fire left is caught by it, so they stand on the horizon.
    for fx, size in [(-96, 1.0), (214, .8), (40, .4)]:
        fy = hor(fx) + 1
        w = 11 * size
        flame = P_((fx - w, fy), (fx - w * .5, fy - 10 * size), (fx - w * .2, fy - 22 * size), (fx + w * .1, fy - 12 * size), (fx + w * .45, fy - 26 * size), (fx + w * .7, fy - 9 * size), (fx + w, fy))
        fires.append(flame)
        hearts.append(P_((fx - w * .4, fy), (fx - w * .1, fy - 9 * size), (fx + w * .3, fy - 12 * size), (fx + w * .45, fy)))
        for side in (-1, 1):
            for j in range(2):
                x0 = fx + side * (w + 3 + j * r.uniform(5, 12) * size)
                l = r.uniform(18, 44) * size * (1 - .4 * j)
                x1 = x0 + side * l
                glow.append(gouge((x0, hor(x0) + 3 + j * 5), (x1, hor(x1) + 3 + j * 5), (2.6 - .9 * j) * max(.7, size), r.uniform(-.6, .6)))
    fires = U(*fires)
    dark = U(tree, land)
    out = []
    for r_, g in L:
        out.append((r_, g.difference(dark.buffer(.8)) if r_ != 'k' else g))
    out += [('k', dark), ('b', bark.intersection(tree.buffer(-1.5))), ('b', U(*glow).intersection(land.buffer(-1.0))),
            ('k', fires.buffer(2.0)), ('r', fires), ('b', U(*hearts).intersection(fires.buffer(-1.4)))]
    return out


def crowned_king():
    """The title's Hanged King, the crown still on his fallen head, the stone in it.
    Mended: his hair hangs as one mass with the head, so no sliver of light parts them
    into a beak, and the crown is the old crown with sharp points."""
    reseed(620)
    L = menus.king()
    head = affinity.rotate(S((-14, 74), (-6, 66), (6, 68), (12, 80), (10, 94), (0, 102), (-12, 98), (-17, 86)), -24, origin=(0, 84))
    hair = U(taper([(-12, 80), (-20, 96), (-22, 116)], 7, 1.6, n=5), taper([(-6, 96), (-10, 112), (-8, 126)], 6, 1.4, n=5),
             taper([(-16, 74), (-26, 88), (-30, 104)], 5, 1.2, n=5))
    mass = U(head, hair).convex_hull.intersection(P_((-40, 60), (4, 60), (6, 104), (-6, 130), (-40, 130)))
    strands = G((-18, 88, -24, 108, 1.1, -1), (-9, 100, -11, 118, 1.0, .5)).intersection(mass.buffer(-1.2))
    top = min(head.exterior.coords, key=lambda p: p[1] + .4 * p[0])
    return [L[0], ('k', mass), ('b', strands)] + L[1:] + crown_layers(top[0] - 1, top[1] + 6, .62, -30, True, 3121)


@piece([-70, -10, 140, 310], True)
def p5_king():
    return crowned_king()


# ------------------------------------------------------------------ the crows (PLATES4)
# The plates' crows in the Murder's manner (picker/src/crows.py, the title's flying
# crows): one black mass, a heavy beak as long as the head and arched, a ragged wedge
# tail with a feather gone, the folded wing's primaries splayed past the rump like
# fingers, and one hard glint in the eye. The light is a few long cuts along the beak,
# the wing's leading edge and the back. Replaces the title's perched crow on plates 5
# and 6 (thin beak, stick tail, soft fur), which read as any small bird.
CROW_NECK = (-8.0, -25.0)       # the head turns about this
CROW_TIP = (-47.2, -26.0)       # the beak's tip with the head unturned
CROW_BALL = (-45.2, -24.2)      # an eye held in the beak: its middle
CROW_FINGERS = [((15, -4), 11, 19), ((17, -1), 20, 19), ((19, 2), 29, 16)]


def crow_layers(caw=0.0, turn=0.0, wing=0, held=False, seed=650):
    """A crow perched in profile facing -x, its feet on y = 26. caw 0..1 opens the beak;
    turn lifts the head (degrees, about CROW_NECK); wing 1 lifts the near wing half open;
    held: an eye in its beak."""
    reseed(seed)
    hd = lambda g: affinity.rotate(g, turn, origin=CROW_NECK) if turn else g
    # the head: a flat-crowned skull, the beak heavy at the root, arched, its tip hooked
    skull = S((-26, -30), (-24, -38), (-16, -42.5), (-6, -40.5), (-1.5, -33), (-5, -25.5), (-13, -22), (-22, -23.5))
    upper = poly(spline([(-21, -37.8), (-29, -38.4), (-37, -36.6), (-43.6, -32.8), (-47.4, -28.4, 'c'), (-47.0, -25.0, 'c'), (-45.0, -27.2), (-37, -28.6),
                         (-28, -29.2), (-21, -28.6)], n=8))
    gape = (-22.0, -27.4)
    jaw0 = poly(spline([(-22, -29), (-32, -28.8), (-40.5, -27.8), (-45.0, -26.4, 'c'), (-39, -24.4), (-30, -24.6), (-22, -25.4)], n=6))
    jaw = affinity.rotate(jaw0, -26 * caw, origin=gape) if caw else jaw0
    # the shaggy throat
    hackles = P_((-22, -26), (-27.5, -20.5), (-23.4, -21.6), (-26.4, -15.4), (-21.2, -17.6), (-22.6, -10.6), (-17.6, -14.6), (-12, -18), (-13, -24))
    head = U(skull, upper, jaw, hackles)
    # the body hunched on the diagonal, the breast a little ragged
    neck = ell(-9, -28, 9, 8)
    body = furred(spline([(-7, -37), (1, -33), (8, -25), (15, -12), (22, 0), (25, 6, 'c'), (19, 13), (9, 19), (-2, 20), (-11, 15), (-17, 4), (-20, -6),
                          (-21, -14), (-18, -22), (-12, -30)]), 2.4, 3.6, .5, [(.62, .9)], jitter=.6)
    tail, tail_cut = picker_crows.tail((20, 8), 46, 30, 7.2, (1.0, .84, 1.06, .72, .94))
    # the folded wing's primaries, splayed past the rump, blunt
    fingers, finger_cuts = [], []
    for i, (root, deg, l) in enumerate(CROW_FINGERS):
        d = np.array([math.cos(math.radians(deg)), math.sin(math.radians(deg))])
        o = np.array(root, float)
        bow = np.array([-d[1], d[0]]) * l * .05
        fingers.append(taper([tuple(o), tuple(o + d * l * .55 + bow), tuple(o + d * l)], 6.2, 3.4, n=5))
        if i in (0, 2):
            finger_cuts.append(gouge(tuple(o + d * l * .3 + bow * .4), tuple(o + d * l * .82 + bow), 1.6, .3))
    legs = U(taper([(-5, 17), (-7, 26)], 3.8, 2.6, n=3), taper([(3, 18), (4, 26)], 3.8, 2.6, n=3))
    toes = G((-7, 26, -16, 27, 2.4, .3), (-7, 26, -12.4, 28.6, 2.0), (-7, 26, -1, 27.2, 2.0), (4, 26, -5, 27.4, 2.4, .3), (4, 26, .6, 28.6, 2.0), (4, 26, 10, 26.8, 2.0))
    parts = [body, neck, tail, legs, toes] + fingers
    wing_cuts = []
    if wing:
        w_ink, w_cut = picker_crows.wing((0, -24), (12, -50), 12, (-64, -14), [24, 28, -18, 25, 20], 5.8, (10, 14), 6, -3)
        parts.append(w_ink)
        wing_cuts.append(w_cut)
    ink = U(hd(head), *parts)
    # the light: along the beak, the crown, the wing's leading edge and its coverts, the back
    head_cuts = U(gouge((-23, -37.0), (-36, -35.6), 1.5, -.4), gouge((-19.4, -38.8), (-9, -39.8), 1.6, -.6))
    if caw:
        head_cuts = head_cuts.difference(jaw.buffer(.2))
    cuts = U(gouge((-12, -24), (3, -7), 2.6, -2.4), gouge((5, -4), (17, 5), 2.0, -1), gouge((-4, -36), (9, -23), 2.0, -1.2),
             gouge((-6, -15), (-1, -12.4), 1.7), gouge((-2, -9), (3, -6.2), 1.6), gouge((-19.4, -11), (-15, 5), 1.8, -1.5),
             tail_cut, *finger_cuts, *wing_cuts)
    L = [('k', ink), ('b', U(hd(head_cuts), cuts).intersection(ink.buffer(-1.0)))]
    if caw:
        mouth = U(upper, jaw).convex_hull.difference(U(upper, jaw).buffer(.3)).intersection(P_((-50, -40), (-22.4, -40), (-22.4, -18), (-50, -18)))
        L.append(('r', hd(mouth)))
    # one hard glint in the eye, a splinter of bone, never a round cartoon eye
    L.append(('b', hd(P_((-16.8, -33.2), (-14.4, -35.2), (-12.4, -33.4), (-14.6, -32.2)))))
    if held:
        c = CROW_BALL
        ball = ell(c[0], c[1], 5.2, 5.0)
        iris = ell(c[0] - 1.4, c[1] + .6, 2.7, 2.8)
        tip = upper.intersection(P_((-60, -40), (-41, -40), (-41, -20), (-60, -20)))
        L += [('k', hd(ball.buffer(1.5))), ('b', hd(ball)), ('k', hd(iris)), ('b', hd(ell(c[0] - 2.2, c[1] - .4, .9))),
              ('k', hd(tip.buffer(.6))), ('b', hd(gouge((-41.5, -32.0), (-45.6, -29.6), 1.3, -.3)))]
    return L


@piece([-60, -60, 120, 100], True)
def p5_crow0():
    """Plate 5's crow on the tree's arm, at rest."""
    return crow_layers()


@piece([-60, -60, 120, 100], True)
def p5_crow1():
    """Its head thrown up in a caw, the beak open on red."""
    return crow_layers(1.0, 13.0)


# ------------------------------------------------------------------ 6. the crows take his eyes
DAWN6 = (-10, 300, 250)    # the dawn's disc: middle, radius
NECK6 = (60, 430)          # the hanged head's pivot on the page (where neck meets jaw)
BOW6 = -27                 # how far the head has fallen forward (degrees, the face going down)
HEAD6 = 1.42               # the head's units to the page's
CROW6_S = 2.1
CROW6_TURN = [22, 14, 4]   # the crow's head lifted, in each of its three drawings
CROW6_LEAN = [10, -12, -20] # the crow leaning in (+) or back (-) on its feet


def at6(x, y):
    """A point of the upright head (facing -x, its pivot at 0, 0) on the page."""
    return turn_pt((NECK6[0] + x * HEAD6, NECK6[1] + y * HEAD6), BOW6, NECK6)


EYE6 = at6(-45, -73)


def crow6_tip(k):
    """The crow's beak tip in its own units (facing -x, feet on y 26) in drawing k."""
    return turn_pt(CROW_TIP, CROW6_TURN[k], CROW_NECK)


def _crow6_at():
    """Where the crow's feet stand so that, leaning in, its beak is in his eye."""
    t = crow6_tip(0)
    q = turn_pt((-t[0] * CROW6_S, (t[1] - 26) * CROW6_S), CROW6_LEAN[0])
    return (EYE6[0] + 4 - q[0], EYE6[1] + 3 - q[1])


CROW6_AT = _crow6_at()


def crow6_lay(p, k):
    """A point of the crow (its own units) on the page in drawing k."""
    q = turn_pt((-p[0] * CROW6_S, (p[1] - 26) * CROW6_S), CROW6_LEAN[k])
    return (CROW6_AT[0] + q[0], CROW6_AT[1] + q[1])


def bust_parts():
    """The hanged king close, head and shoulders, in profile facing -x: the head fallen
    forward on the rope, a long nose, the mouth fallen open, hair and beard hanging
    straight down, the shoulders hunched under the crow."""
    nx, ny = NECK6
    ax, ay = CROW6_AT
    head = poly([at6(x, y) for x, y in spline([(6, -128), (-22, -122), (-40, -106), (-48, -90), (-53, -81, 'c'), (-42, -73, 'c'), (-49, -66), (-79, -45, 'c'), (-68, -38),
                                               (-55, -39, 'c'), (-56, -32), (-46, -28, 'c'), (-54, -22, 'c'), (-50, -16), (-36, -6), (-14, 2), (8, 4), (26, -4), (40, -22),
                                               (50, -50), (54, -80), (46, -106), (28, -122)], n=6)])
    neck = P_(at6(-14, 2), at6(8, 6), at6(28, -2), at6(40, -22), (nx + 46, ny + 40), (nx - 30, ny + 44))
    chin, jaw = at6(-50, -16), at6(-14, 2)
    beard = S((chin[0] + 6, chin[1] - 6, 'c'), (chin[0] - 6, chin[1] + 14), (chin[0] - 4, chin[1] + 46), (chin[0] + 3, chin[1] + 80, 'c'), (chin[0] + 10, chin[1] + 58),
              (chin[0] + 19, chin[1] + 76, 'c'), (chin[0] + 24, chin[1] + 44), (jaw[0] + 8, jaw[1] + 16), (jaw[0] + 10, jaw[1] - 6, 'c'))
    top, back, nape = at6(20, -126), at6(54, -76), at6(38, -20)
    hair = S((top[0] - 8, top[1] + 4, 'c'), (top[0] + 22, top[1] + 8), (back[0] + 16, back[1] + 4), (back[0] + 22, back[1] + 60), (back[0] + 18, back[1] + 128, 'c'),
             (back[0] + 6, back[1] + 104), (back[0] - 4, back[1] + 140, 'c'), (back[0] - 10, back[1] + 96), (nape[0] - 4, nape[1] + 10, 'c'))
    shoulders = S((-340, 760, 'c'), (-292, 640), (ax - 56, ay + 26), (ax - 14, ay + 4), (ax + 40, ay - 4), (nx - 44, ny + 30), (nx + 30, ny + 22), (nx + 110, ny + 34),
                  (250, 540), (316, 640), (346, 760, 'c'))
    kc = at6(30, -6)
    # the hangman's knot: a column of coils at the side of his neck, the rope up out of it
    knot = affinity.rotate(S((kc[0] - 11, kc[1] - 30), (kc[0] + 11, kc[1] - 32), (kc[0] + 13, kc[1] + 4), (kc[0] + 10, kc[1] + 30), (kc[0] - 9, kc[1] + 31), (kc[0] - 13, kc[1] + 2)), 8, origin=kc)
    rope = taper([(kc[0] + 3, kc[1] - 26), (kc[0] + 8, kc[1] - 140), (kc[0] + 16, -30)], 10, 8, n=6)
    noose = taper([at6(-12, 8), at6(10, 12), (kc[0] - 4, kc[1] + 10)], 9, 10, n=4)
    return head, neck, beard, hair, shoulders, knot, rope, noose, kc


@piece(BACK)
def p6_dawn():
    """Dawn: a disc of light low over the land, cut in knife lines fat at its edge and
    thin at its heart, a ring of short cut light round it, two clouds across it; and in
    it the hanged king, close, head and shoulders, his head fallen forward on the rope,
    the crown still on it. The crow on his shoulder is a piece of its own."""
    reseed(6101)
    cx, cy, R = DAWN6
    disc = disc_ring(cx, cy, R, 6102)
    # PLATES4: a plain disc, no knife lines across it; a few quiet marks at its limb
    lines = quiet_marks(cx, cy, R, 6103, [(148, 24, .04, 3.0), (194, 12, .045, 2.2), (232, 9, .05, 1.8), (-34, 10, .04, 1.8)])
    clouds = U(taper([(-300, 126), (-190, 118), (-80, 124), (30, 116)], 1.0, 1.0, n=10, mid=12),
               taper([(150, 168), (220, 162), (300, 168)], 1.0, 1.0, n=10, mid=8))
    head, neck, beard, hair, shoulders, knot, rope, noose, kc = bust_parts()
    crown = crown_layers(*at6(10, -125), 1.9, BOW6 + 10, True, 6107)
    bust = U(head, neck, beard, hair, shoulders)
    him = U(bust, knot, rope, noose)
    dark = U(him, ink_of(crown), clouds)
    # the light on him: few cuts. The brow, the cheek under the socket, the mouth, the
    # temple; hair and beard in long strands; the rope's twist and the knot's coils.
    face = U(gouge(at6(-40, -94), at6(-26, -108), 2.4, 1), gouge(at6(-38, -58), at6(-16, -52), 2.6, -1.5), gouge(at6(-36, -34), at6(-18, -28), 1.8, -1),
             gouge(at6(10, -70), at6(18, -52), 2.2, 2))
    chin = at6(-50, -16)
    strands = U(gouge((chin[0] + 3, chin[1] + 10), (chin[0] + 3, chin[1] + 68), 2.0, -2), gouge((chin[0] + 14, chin[1] + 12), (chin[0] + 17, chin[1] + 60), 1.6, 1.5))
    back = at6(54, -76)
    locks = U(gouge((back[0] + 10, back[1] + 12), (back[0] + 14, back[1] + 116), 2.2, 3), gouge((back[0] - 2, back[1] + 30), (back[0] - 5, back[1] + 120), 1.8, -2),
              gouge(at6(16, -110), at6(40, -84), 2.0, 2))
    nx, ny = NECK6
    ax, ay = CROW6_AT
    collar = U(taper([(ax + 50, ay + 4), (nx - 40, ny + 38)], .5, 1.0, n=6, mid=3.4), taper([(nx + 34, ny + 32), (nx + 104, ny + 44), (220, 528)], 1.0, .5, n=6, mid=3.2))
    twist = U(*[gouge((kc[0] - 1 + j * .55, kc[1] - 44 - j * 19), (kc[0] + 12 + j * .55, kc[1] - 56 - j * 19), 3.0, .6) for j in range(19)])
    coils = U(*[affinity.rotate(gouge((kc[0] - 12, kc[1] - 21 + j * 10.5), (kc[0] + 12, kc[1] - 23 + j * 10.5), 2.6, -2.4), 8, origin=kc) for j in range(5)])
    noose_lit = taper([at6(-14, 2), at6(8, 5), (kc[0] - 10, kc[1] + 2)], .5, .5, n=6, mid=2.6)
    cuts = U(face, strands, locks, collar, twist, coils, noose_lit).intersection(dark.buffer(-1.0)).intersection(disc.buffer(-2))
    # his rim: bone where he stands on the light; below the disc he goes into the black
    rim_ = him.buffer(1.8).difference(him).intersection(disc.buffer(3))
    light = disc.difference(lines).difference(dark.buffer(2.0))
    return [('b', halo(cx, cy, R, 6104)), ('b', light), ('b', rim_), ('k', dark), ('b', cuts)] + crown[1:]


def crow6(k):
    """The crow on his shoulder at his face (crow_layers, PLATES4). 0: leaning in, its
    beak in the socket. 1: pulled back, his eye held in its beak, a red thread drawn out
    from the socket to it. 2: further back, its near wing half up, the thread long. The
    crow's eye is a glint of bone: the thread is the plate's one red."""
    turn = CROW6_TURN[k]
    held = k > 0
    L = crow_layers(.3 if held else 0.0, turn, 1 if k == 2 else 0, held)
    L = [(r_, affinity.translate(g, 0, -26)) for r_, g in L]
    out = moved(L, CROW6_S, CROW6_LEAN[k], CROW6_AT[0], CROW6_AT[1], flipx=True)
    if held:
        b = crow6_lay(turn_pt(CROW_BALL, turn, CROW_NECK), k)
        e = (EYE6[0] + 1, EYE6[1] + 1)
        sag = ((b[0] + e[0]) / 2, (b[1] + e[1]) / 2 + 6 + 4 * k)
        out = [('r', U(taper([e, sag, b], 3.4, 1.6, n=8), ell(e[0], e[1], 3.4, 2.8)))] + out
    return out


for _k in range(3):
    def _mkc6(k=_k):
        return crow6(k)
    _mkc6.__name__ = 'p6_crow%d' % _k
    piece([round(CROW6_AT[0]) - 200, round(CROW6_AT[1]) - 250, 380, 280], True)(_mkc6)


# ------------------------------------------------------------------ 7. the crown falls, the rat eats the stone
MOON7 = (-50, 456, 1.3)
HOR7 = 556                 # the ground's line
RAT7 = (-170, 566, 1.5)    # the rat's feet and its scale (the title's Lead Rat's body)
CROWN7 = (84, 530)        # where the crown comes to lie
CROWN7_S = 3.0
CROWN7_ROT = 34
STONE7 = (-34, 546)        # the stone in the grass at the rat's feet


def hor7(x):
    return HOR7 + 8 * math.sin(x * .011 + .3) + 5 * math.sin(x * .037)


@piece(BACK)
def p7_ground():
    """Under the tree, at the height of the grass: the moon low behind, the roots
    coming down from the right. The crown falls into the grass (a piece of its own)."""
    reseed(5101)
    cx, cy, s = MOON7
    L = moon_at(cx, cy, s)
    xs = np.linspace(-760, 760, 160)
    land = poly([(x, hor7(x)) for x in xs] + [(760, 760), (-760, 760)])
    # grass: blades against the moon, leaning, uneven; a few seed heads
    r = random.Random(5103)
    blades = []
    x = -600
    while x < 600:
        h = r.uniform(10, 46) * (1.5 if r.random() < .15 else 1)
        lean = r.uniform(-14, 10)
        y = hor7(x) + 4
        blades.append(taper([(x, y), (x + lean * .4, y - h * .55), (x + lean, y - h)], r.uniform(3, 5.5), .5, n=5))
        if r.random() < .08:
            blades.append(ell(x + lean, y - h - 3, 2.2, 4.4, r.uniform(-20, 20)))
        x += r.uniform(3, 11)
    grass = U(*blades)
    tips = []
    for k in range(40):
        x = r.uniform(-560, 560)
        if abs(x - cx) < 210:
            continue
        y = hor7(x) + r.uniform(8, 60)
        tips.append(gouge((x, y), (x + r.uniform(-6, 6), y - r.uniform(6, 16)), r.uniform(1.4, 2.4)))
    tips = U(*tips)
    dark = U(land, grass)
    out = [(r_, g.difference(dark.buffer(.6)) if r_ != 'k' else g) for r_, g in L]
    out += [('k', dark), ('b', tips)]
    return out


@piece([30, -40, 180, 60])
def p7_near():
    """The near grass the fallen crown lies in, over its foot; drawn at the crown's
    resting height."""
    r = random.Random(5109)
    near = []
    x = 40
    while x < 200:
        h = r.uniform(12, 30)
        lean = r.uniform(-10, 8)
        y = 22
        near.append(taper([(x, y), (x + lean * .4, y - h * .55), (x + lean, y - h)], r.uniform(3, 5), .5, n=5))
        x += r.uniform(5, 12)
    return [('k', U(*near))]


@piece([-62, -86, 124, 120], True)
def p7_crown():
    """The crown in its fall, the stone still in it; its base's middle at (0, 0)."""
    return crown_layers(0, 0, CROWN7_S, 0, True, 4121)


@piece([-62, -86, 124, 120], True)
def p7_crown_bare():
    """The crown come to lie, empty: its socket open, the stone gone out of it."""
    return crown_layers(0, 0, CROWN7_S, 0, False, 4121)


@piece([-60, -30, 90, 60], True)
def p7_stone_fly():
    """The Starstone flying out on its own, the way it went cut behind it."""
    stone = P_((-8, -2), (-4, -8), (5, -7), (9, 1), (4, 8), (-6, 6))
    trail = U(gouge((-12, -4), (-46, -10), 3.2, 1), gouge((-12, 3), (-40, 8), 2.4, -1), gouge((-10, 0), (-54, 0), 2.0))
    return [('b', trail), ('k', stone.buffer(2.6)), ('r', stone), ('b', gouge((-4, -4), (4, -5), 1.6, -.5))]


@piece([-20, -20, 40, 40], True)
def p7_stone():
    """The stone in the grass, where it fell."""
    st = P_((-7, -1), (-3, -7), (5, -6), (8, 1), (3, 7), (-5, 5))
    glint = U(gouge((-6, -11), (-9, -17), 1.4), gouge((2, -11), (3, -18), 1.6), gouge((10, -6), (15, -10), 1.3))
    return [('b', glint), ('k', st.buffer(2.4)), ('r', st), ('b', gouge((-3, -3), (4, -4), 1.4, -.4))]


# ------------------------------------------------------------------ the Lead Rat (PLATES4)
# The plates' rat is the HUD's health mark (hud_health.gd, health_jaw.gd: the starved
# plague rat): a long black wedge of a head with the nose past the lip, a jagged ruff on
# the nape, cheek and throat, a torn leathery ear, a wild eye in a ring of bone, the
# mouth opening on red with chisel incisors in bone, light only in long slivers along
# the nose and brow. It keeps the title's Lead Rat's frame (head facing +x, its neck's
# pivot at (10, 62)) and its body's outline and poses, so it pins where the old one did;
# the title's soft fur hatching and round mouse ear are gone.
RAT_HINGE = (54.0, 65.0)
RAT_UP = [(-8, 56), (-7, 42), (2, 31), (16, 24), (32, 21), (46, 24), (60, 31), (74, 39), (86, 45.5), (95, 49.5), (101.5, 53, 'c'), (98.5, 58.4), (91, 59.6),
          (80, 60.4), (68, 61.6), (57, 63.4, 'c'), (51, 71), (42, 79), (28, 87), (12, 93), (-2, 93), (-9, 78)]


def outline_share(pts, p):
    """Where on the closed outline `pts` the point nearest p lies, as a share of it."""
    line = LineString(list(pts) + [pts[0]])
    return line.project(Point(p)) / line.length


def chisel(pts, w0, w1, bevel=0.0):
    """A rat's incisor: a ribbon along a slight bend, w0 wide at the root and w1 at the
    tip, its end cut flat and bevelled (the tip's one corner drawn back by `bevel`)."""
    L = np.array(spline(pts, closed=False, n=6))
    d = np.gradient(L, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    nrm = np.stack([-d[:, 1], d[:, 0]], axis=1)
    w = np.linspace(w0, w1, len(L))[:, None] / 2
    a, b = L + nrm * w, L - nrm * w
    a[-1] = a[-1] - d[-1] * bevel
    return poly([tuple(p) for p in a] + [tuple(p) for p in b[::-1]])


def rat_head_layers(mouth, red, stone, gulp=False):
    """The Lead Rat's head, hard: mouth 0 shut .. 1 wide, the eye red once it has eaten,
    the stone held in the teeth. gulp: the stone going down, a lump in the throat, the
    eye screwed half shut over the red."""
    reseed(81)
    sp = spline(RAT_UP, n=8)
    a, b = outline_share(sp, (51, 71)), outline_share(sp, (16, 24))
    skull = furred(sp, 5.2, 4.8, 1.0, [(a, 1.0), (0.0, b)], jitter=.7)
    rot = lambda g: affinity.rotate(g, 30 * mouth, origin=RAT_HINGE) if mouth else g
    rp = lambda p: turn_pt(p, 30 * mouth, RAT_HINGE)
    jsp = spline([(55, 63.6), (66, 64.6), (78, 66.2), (87, 67.6, 'c'), (85, 72.4), (76, 76.4), (64, 78), (52, 76)], n=6)
    jaw = rot(furred(jsp, 2.6, 3.4, .8, [(.55, .9)], jitter=.6))
    # the ear laid back, leathery and torn once, black but for the light on its inner rim
    ear0 = S((30, 31), (33, 21), (30, 10), (23, 3), (19, 5, 'c'), (16, 0, 'c'), (10, 4), (6, 14), (8, 25), (14, 32))
    ear = affinity.rotate(affinity.scale(ear0, .82, .82, origin=(21, 31)), -30, origin=(21, 31))
    skin = ear.buffer(-2.4).difference(affinity.translate(ear, -4.2, 3.4)).difference(gouge((22, 27), (14, 12), 2.2, 1))
    whisk = G((90, 54, 126, 40, 1.3, 2), (90, 55.6, 130, 53, 1.3, 1), (89, 57, 124, 68, 1.2, -2), (86, 53, 114, 32, 1.1, 2))
    lump = S((4, 86), (14, 95), (28, 101), (38, 99), (42, 90), (30, 84), (16, 84)) if gulp else Polygon()
    ink = U(skull, jaw, whisk, lump)
    L = [('k', ink)]
    # the mouth: red between the jaws, the throat dark behind; incisors in bone, a pair
    # above hanging from under the nose, a pair below on the jaw's tip
    up_teeth = U(chisel([(90.2, 58.6), (89.8, 66.4), (87.8, 75.6)], 4.8, 3.2, 1.4), chisel([(85.8, 59.4), (85.2, 66.4), (83.4, 73.4)], 4.0, 2.8, 1.2))
    if mouth > .05:
        gape = P_(RAT_HINGE, (68, 61.6), (80, 60.4), (91, 59.6), rp((87, 67.6)), rp((78, 66.2)), rp((66, 64.6)))
        L += [('r', gape), ('k', gape.intersection(ell(RAT_HINGE[0] + 3, RAT_HINGE[1] + 1, 11, 7)))]
        low_teeth = rot(U(chisel([(86.4, 69.6), (87.6, 63.6), (89.6, 57.6)], 4.2, 3.0, -1.2), chisel([(82.6, 69.8), (83.6, 64.4), (85.2, 59.4)], 3.6, 2.6, -1.0)))
        teeth = U(up_teeth, low_teeth)
    else:
        L.append(('k', G((58, 63.6, 86, 62.6, 1.8, -.6))))
        teeth = up_teeth
    L += [('k', teeth.buffer(1.5, join_style=2)), ('b', teeth), ('k', G((86.8, 60, 85.6, 71.4, .9)))]
    # the light: long slivers along the nose bridge and brow, the sunk cheek's arch, the
    # crown, a few on the ruff; the nose's tip caught
    cuts = U(gouge((48, 27.6), (84, 43.4), 3.4, -1.4), gouge((84, 45.4), (97, 51), 2.2, -.4), gouge((38, 31.6), (58, 33.2), 2.6, -1.4),
             gouge((22, 58), (48, 51), 3.6, -3), gouge((4, 38), (20, 27), 3.0, -2), gouge((-4, 60), (-3, 46), 2.4, -1),
             gouge((18, 88), (40, 78.5), 3.2, 2), gouge((2, 90), (16, 86), 2.6, 1), gouge((95, 51), (100.5, 53.6), 1.6, .3),
             rot(gouge((60, 76.4), (78, 73.6), 2.0, -1)))
    if mouth > .05:
        cuts = U(cuts, gouge((84, 52), (78, 46.4), 1.8, 1.4), gouge((78, 54), (72, 47.6), 1.6, 1.2))
    if gulp:
        cuts = U(cuts, gouge((10, 98), (35, 102), 2.2, 3), gouge((14, 86), (27, 84.6), 1.2, -1))
    ball = S((43, 41, 'c'), (48.6, 35.8), (56, 34.6), (63, 38.2, 'c'), (56.4, 43.2), (48.6, 43.6))
    cuts = cuts.difference(U(ball.buffer(3.0), ear.buffer(2.0)))
    L.append(('b', cuts.intersection(ink.buffer(-1.0))))
    L += [('k', ear), ('b', skin)]
    # the eye: a wild ball of bone under a brow falling to the nose, its pupil black and
    # glinting, or once it has eaten, a red iris round a slit
    lid = P_((38, 30), (68, 30), (68, 39.6), (56, 36.6), (42, 37.2))
    if gulp:
        lid = P_((38, 30), (68, 30), (68, 41.4), (56, 40.2), (42, 40.6))
    eye_b = ball.difference(lid)
    L += [('k', ball.buffer(1.6)), ('b', eye_b)]
    if red:
        L += [('r', ell(54.4, 39.4, 3.6, 3.5).intersection(eye_b)), ('k', ell(54.6, 39.4, .9, 2.9).intersection(eye_b))]
    else:
        L += [('k', ell(54.4, 39.4, 2.8, 3.1).intersection(eye_b)), ('b', ell(53.4, 38.4, .9).intersection(eye_b))]
    if stone:
        ut, lt = (88.2, 73.0), rp((88.2, 58.6))
        c = ((ut[0] + lt[0]) / 2 + 1.5, (ut[1] + lt[1]) / 2)
        st = affinity.translate(P_((-8, -2), (-4, -8), (5, -7), (9, 1), (4, 8), (-6, 6)), *c)
        L += [('k', st.buffer(2.4)), ('r', st), ('b', gouge((c[0] - 4, c[1] - 4), (c[0] + 4, c[1] - 5), 1.4, -.4))]
    if gulp:
        L += [('r', G((16, 90, 26, 96, 1.6, 1)))]
    return L


def hard_body(breath, rear=0.0):
    """The Lead Rat's body as the title's (lead_body_layers: up on its haunches, facing
    +x, feet on y = 120, the head pinned at LEAD_NECK; rear 1 flung up and forward), cut
    hard: a jagged edge of fur along the back and a shaggy chest instead of soft tufts
    all round, and in place of the fur hatching a few long slivers of the moon's light
    along the back, the haunch and the arms. Its naked tail ringed."""
    reseed(82)
    b = breath * 1.6
    hip = (36, 100)
    Rt = lambda g: affinity.rotate(g, 16 * rear, origin=hip) if rear else g
    pts = spline([(58, 16, 'c'), (42, 22 - b * .4), (26, 34), (12, 52), (5, 72), (5, 90), (13, 104), (28, 113), (50, 114), (66, 108), (78, 96), (84, 80 - b * .5),
                  (85, 60 - b * .6), (81, 42 - b * .6), (75, 28), (67, 20)])
    smooth = poly(pts)
    body = furred(pts, 5.6, 5.2, .95, [(.02, .44), (.6, .8)], jitter=.7)
    if rear:
        arm = U(taper([(78, 50), (92, 36), (106, 20)], 11, 4.6), paw(107, 19, 1.15, -50))
        arm2 = U(taper([(78, 62), (96, 54), (112, 46)], 10, 4.2), paw(113, 45, 1.1, -22))
    else:
        arm = U(taper([(78, 50), (92, 58), (100, 50)], 10.5, 4.4), paw(101, 49, 1.05, -46))
        arm2 = U(taper([(78, 64), (94, 74), (104, 70)], 9.5, 4.0), paw(105, 69, 1.0, -20))
    thigh = ell(30, 94, 22, 19, -20)
    foot = U(taper([(40, 108), (60, 118), (80, 119)], 12, 5), paw(81, 119, 1.1, 2))
    foot2 = U(taper([(22, 110), (32, 118), (46, 120)], 9, 4), paw(47, 120, .9, 4))
    tail = taper([(14, 104), (0, 110), (-12, 120), (-28, 130), (-52, 134), (-76, 128), (-90, 118)], 9.5, .8)
    ink = U(Rt(U(body, arm, arm2)), thigh, foot, foot2, tail)
    rim_ = lit_rim(smooth, (.3, -1), 3.4, 83, .3, run=(24, 64), gap=(10, 24))
    back = G((26, 40, 12, 64, 2.8, -3), (40, 30, 31, 42, 2.2, -1.5), (10, 72, 9, 88, 2.0, -1))
    thigh_cut = U(gouge((14, 82), (12, 104), 2.8, -5), gouge((22, 80), (42, 84), 1.8, -2))
    arms_cut = G((82, 50, 94, 52, 1.4, -1), (82, 64, 96, 70, 1.3, -1))
    belly = G((78, 74, 76, 96, 1.8, 2))
    rings = G((-4, 108, -1, 115, 1.4), (-22, 123, -19, 130, 1.2), (-44, 130, -43, 137, 1.1), (-66, 127, -67, 133, 1.0))
    claws = G((62, 119, 76, 120, 1.0))
    bone = U(Rt(U(rim_.difference(thigh.buffer(2)), back, arms_cut, belly)), thigh_cut, claws)
    return [('k', ink), ('b', bone.intersection(ink.buffer(-.8))), ('b', rings.intersection(tail.buffer(-.4)))]


@piece([-96, -6, 210, 136], True)
def p7_body0():
    return hard_body(0)


@piece([-96, -6, 210, 136], True)
def p7_body1():
    return hard_body(1)


@piece([-24, -28, 150, 140], True)
def p7_head_bite():
    return rat_head_layers(0.85, False, True)


@piece([-24, -28, 150, 140], True)
def p7_head_shut():
    return rat_head_layers(0.0, False, False)


@piece([-24, -28, 150, 140], True)
def p7_head_gulp():
    return rat_head_layers(0.0, True, False, True)


# ------------------------------------------------------------------ 8. the rat rises
MOON8 = (20, 300, 1.42)
RIDGE8 = 500               # the ridge's line, where the rats come up
RAT8 = (-40, 512, 1.62)     # the rat's feet and its scale
# the rats behind: [x on the ridge, scale, flipped, the second it comes up]
RATS8 = [(-226, .62, False, 1.2), (-150, .78, False, 1.45), (150, .72, True, 1.3), (232, .6, True, 1.65), (78, .55, True, 1.85), (-300, .5, False, 2.0)]
HIP = (36, 100)


def ridge8(x):
    return RIDGE8 + 10 * math.sin(x * .009 + 2.2) + 6 * math.sin(x * .027 + .4)


@piece(BACK)
def p8_moon():
    """Night again: the bone moon, great and low."""
    reseed(8101)
    cx, cy, s = MOON8
    return moon_at(cx, cy, s)


@piece(BACK)
def p8_ridge():
    """The ridge over the moon's foot, grass along it, black, its edge caught; drawn over
    the rats that come up behind it."""
    reseed(8103)
    xs = np.linspace(-760, 760, 160)
    land = poly([(x, ridge8(x)) for x in xs] + [(760, 760), (-760, 760)])
    r = random.Random(8105)
    blades = []
    x = -560
    while x < 560:
        h = r.uniform(6, 22) * (1.6 if r.random() < .1 else 1)
        lean = r.uniform(-8, 8)
        y = ridge8(x) + 3
        blades.append(taper([(x, y), (x + lean * .4, y - h * .55), (x + lean, y - h)], r.uniform(2.6, 4.4), .5, n=5))
        x += r.uniform(4, 14)
    edge = lit_rim(land, (0, -1), 2.2, 8107, .7, run=(40, 140), gap=(20, 60)).intersection(P_((-300, 400), (330, 400), (330, 560), (-300, 560)))
    return [('k', U(land, *blades)), ('b', edge.difference(U(*blades).buffer(1.5)))]


def rise_body(rear):
    """The Lead Rat's body getting up off its haunches (hard_body, leaned back on its
    hip, its forepaws lifted): rear 0 sitting .. 1 risen."""
    return hard_body(0, -rear)


def neck_of(rear):
    """Where the head pins on rise_body(rear), in the body's units."""
    return turn_pt(menus.LEAD_NECK, -16 * rear, HIP) if rear else menus.LEAD_NECK


@piece([-96, -6, 210, 136], True)
def p8_sit():
    """The rat on its haunches before it rises (hard_body at rest)."""
    return hard_body(0)


for _i, _r in enumerate([.45, 1.0]):
    def _mkr(rr=_r):
        return rise_body(rr)
    _mkr.__name__ = 'p8_rise%d' % _i
    piece([-96, -20, 230, 150], True)(_mkr)


@piece([-15, -15, 130, 130], True)
def p8_kin():
    """One of the rats coming over the ridge, up on its haunches to look (the picker's
    rearing rat, the title's 'peer'), cut as the Lead Rat is: a jagged back, the long
    wedge of a snout with a chisel tooth, a torn ear laid back, an eye of bone (red is
    the Lead Rat's alone now), a few slivers of light. Facing +x, feet on (52, 96)."""
    reseed(14)
    pts = spline([(78, 7, 'c'), (73, 5), (66, 8), (57, 14), (48, 24), (39, 36), (30, 50), (24, 66), (24, 82), (32, 93), (48, 96), (60, 92), (66, 80), (66, 66),
                  (65, 52), (66, 40), (70, 30), (75, 22), (81, 12)])
    body = furred(pts, 4.6, 4.6, .95, [(.12, .5), (.66, .8)], jitter=.7)
    ear = affinity.rotate(affinity.scale(S((60, 22), (51, 22), (44, 17), (43, 9), (48, 3), (53, 5, 'c'), (56, 1, 'c'), (61, 6), (64, 15)), .8, .8, origin=(57, 21)), -26, origin=(57, 21))
    tail = taper([(30, 88), (16, 94), (4, 88), (-2, 74), (6, 64)], 6, .6)
    arm = U(taper([(64, 42), (74, 48), (84, 40)], 9, 3.6), paw(84, 40, .9, -42))
    arm2 = U(taper([(64, 50), (76, 60), (87, 55)], 8, 3.4), paw(87, 55, .85, -28))
    foot = U(taper([(46, 90), (62, 97), (74, 96)], 10, 4.5), paw(74, 96, .95, 0))
    tooth = P_((79.4, 12.6), (78.6, 19.4), (76.4, 18.8), (76.8, 13.2))
    wh = G((75, 14, 86, 22, 1.1, 1), (74, 15, 81, 28, 1.1, 1), (77, 13, 90, 15, 1.1, 1))
    ink = U(body, tail, arm, arm2, foot, wh)
    cuts = U(lit_rim(poly(pts), (.2, -1), 3.0, 15, .35, run=(18, 44), gap=(8, 18)), G((50, 62, 34, 84, 2.8, -9), (70, 46, 82, 41, 1.6, 2), (72, 58, 84, 55.5, 1.6, 2),
             (52, 92, 68, 96, 1.6), (64, 32, 60, 46, 1.8, 1), (62, 12, 72, 10, 1.8, -.6)))
    eye = S((64.6, 13.6, 'c'), (68, 11), (72, 11.6), (73.4, 14, 'c'), (69, 15.4))
    cuts = cuts.difference(U(ear.buffer(1.8), eye.buffer(2.0)))
    return [('k', ink), ('b', cuts.intersection(ink.buffer(-.8))), ('k', ear), ('b', ear.buffer(-1.8).difference(affinity.translate(ear, -3.2, 2.6))),
            ('k', U(tooth.buffer(1.3, join_style=2), eye.buffer(1.2))), ('b', U(tooth, eye)), ('k', ell(69.8, 13.4, 1.2, 1.5))]


@piece([-24, -28, 150, 140], True)
def p8_head():
    """The rat's head, red-eyed now, mouth shut."""
    return rat_head_layers(0.0, True, False)


@piece([-24, -28, 150, 140], True)
def p8_head_open():
    """Its mouth open on the dark, red-eyed."""
    return rat_head_layers(0.8, True, False)


# ------------------------------------------------------------------ the plates over time
# What story.gd draws at t seconds since a plate began to fade in, mirrored here for
# look.py: (piece, x, y, scale, turn in degrees clockwise, flipped, pivot). The piece's
# point `pivot` (in its own units) lands on (x, y).
LINES = ["A star fell.", "Its stone was set in a crown.", "Kings knelt to the light.", "His daughter would not.",
         "The king hanged himself.", "The crows took his eyes.", "The crown fell. A rat ate the stone.", "And the rat rose."]
LINE_Y = 676
LINE_SIZE = 24
FADE_IN = 0.8
FADE_OUT = 0.6
STAND = [3.0, 3.0, 3.0, 3.0, 3.0, 3.2, 4.2, 3.6]
SWAY = [0.0, 0.5, 0.9, 1.1, 0.9, 0.5, 0.0, -0.5, -0.9, -1.1, -0.9, -0.5]
LEAD_NECK = menus.LEAD_NECK
LEAD_FEET = menus.LEAD_FEET
HEAD_PIVOT = (10, 62)
HEAD_S = 0.82
CROWN7_FALL = (0.85, 0.6)  # starts (once the plate is up), lasts (seconds into the plate)
STONE7_FLY = 0.55          # seconds the stone flies
# the rat's head in plate 7: [from second, head, turn]
RAT7_POSES = [(0.0, 'p7_head_shut', -2.0), (2.05, 'p7_head_shut', 14.0), (2.9, 'p7_head_bite', 4.0), (3.65, 'p7_head_gulp', -12.0)]
# the rat in plate 8: [from second, body, head, turn]
RAT8_POSES = [(0.0, 'p8_sit', 'p8_head', 12.0), (1.0, 'p8_sit', 'p8_head', -6.0), (1.6, 'p8_rise0', 'p8_head', -16.0), (2.2, 'p8_rise1', 'p8_head_open', -26.0)]
RISE_REAR = {'p8_sit': 0.0, 'p8_rise0': .45, 'p8_rise1': 1.0}


def scene(n, t, reduced=False):
    step = int(t * 12)
    boil = lambda m: 0 if reduced else (step // 2) % m
    out = []
    if n == 1:
        u = .5 if reduced else clip(t / (FADE_IN + STAND[0] + FADE_OUT))
        out += [('p1_sky', 0, 0), ('p1_star%d' % boil(3), STAR_FROM[0] + (STAR_TO[0] - STAR_FROM[0]) * u, STAR_FROM[1] + (STAR_TO[1] - STAR_FROM[1]) * u)]
    elif n == 2:
        out += [('p2_forge', 0, 0), ('p2_sparks%d' % boil(3), STONE2[0], STONE2[1])]
    elif n == 3:
        out += [('p3_glory', 0, 0), ('p3_light%d' % boil(3), MON3[0], MON3[1])]
        bow = 1 if reduced or t >= 1.5 else 0
        names = ['p3_king%d' % bow, 'p3_king_far', 'p3_king_right']
        for name, (at, s, f) in zip(names, KINGS3):
            out.append((name, at[0], at[1], s, 0, f))
    elif n == 4:
        out += [('p4_ash', 0, 0), ('p4_embers%d' % boil(3), 0, 0)]
    elif n == 5:
        sway = 0 if reduced else SWAY[(step // 3) % len(SWAY)]
        out += [('p5_moon', 0, 0), ('p5_king', ROPE5[0], ROPE5[1], KING5, sway)]
        for i, (x, y, s, f) in enumerate(PERCH5):
            caw = not reduced and (step + i * 29) % 40 < 4
            out.append(('p5_crow1' if caw else 'p5_crow0', x, y, s * CROW5_S, 0, f, (0, 26)))
    elif n == 6:
        if reduced:
            k = 1
        else:
            c = step % 16
            k = 0 if c < 4 else (1 if c < 12 else 2)
        out += [('p6_dawn', 0, 0), ('p6_crow%d' % k, 0, 0)]
    elif n == 7:
        out += [('p7_ground', 0, 0)]
        sx, sy = crown_socket(CROWN7[0], CROWN7[1], CROWN7_S, CROWN7_ROT)
        e = 1.0 if reduced else clip((t - CROWN7_FALL[0]) / CROWN7_FALL[1])
        landed = 9.0 if reduced else t - (CROWN7_FALL[0] + CROWN7_FALL[1])
        stone = None
        if e < 1.0:
            x = 150 + (CROWN7[0] - 150) * e
            y = -70 + (CROWN7[1] + 70) * e * e
            out.append(('p7_crown', x, y, 1.0, -150 + (CROWN7_ROT + 150) * e))
        else:
            bounce = [10, 14, 8, 0][min(3, int(landed * 12))]
            out.append(('p7_crown_bare', CROWN7[0], CROWN7[1] - bounce, 1.0, CROWN7_ROT - bounce * .6))
            if landed < STONE7_FLY:
                g = 1500.0
                T = STONE7_FLY
                vx = (STONE7[0] - sx) / T
                vy = (STONE7[1] - sy - .5 * g * T * T) / T
                px, py = sx + vx * landed, sy + vy * landed + .5 * g * landed * landed
                stone = ('p7_stone_fly', px, py, 1.0, math.degrees(math.atan2(vy + g * landed, vx)) + 180)
        out.append(('p7_near', 0, CROWN7[1]))
        if stone:
            out.append(stone)
        body = 'p7_body1' if not reduced and (step // 7) % 2 == 1 else 'p7_body0'
        out.append((body, RAT7[0], RAT7[1], RAT7[2], 0, False, LEAD_FEET))
        pose = RAT7_POSES[0]
        for p in RAT7_POSES:
            if t >= p[0]:
                pose = p
        if reduced and t < RAT7_POSES[1][0]:
            pose = RAT7_POSES[1]
        neck = (RAT7[0] + (LEAD_NECK[0] - LEAD_FEET[0]) * RAT7[2], RAT7[1] + (LEAD_NECK[1] - LEAD_FEET[1]) * RAT7[2])
        turn = pose[2] + (0 if reduced else [0, 1, 0, -1][(step // 3) % 4])
        if pose[1] == 'p7_head_shut' and landed >= STONE7_FLY:
            out.append(('p7_stone', STONE7[0], STONE7[1], 1.4))
        out.append((pose[1], neck[0], neck[1], RAT7[2] * HEAD_S, turn, False, HEAD_PIVOT))
    elif n == 8:
        out += [('p8_moon', 0, 0)]
        for x, s, f, at in RATS8:
            since = 9.0 if reduced else t - at
            if since < 0:
                continue
            up = [30, 14, 4, 0][min(3, int(since * 6))]
            out.append(('p8_kin', x, ridge8(x) + up + 8, s, 0, f, (52, 96)))
        out.append(('p8_ridge', 0, 0))
        pose = RAT8_POSES[-1] if reduced else RAT8_POSES[0]
        for p in RAT8_POSES:
            if not reduced and t >= p[0]:
                pose = p
        fx, fy, s = RAT8
        nk = neck_of(RISE_REAR[pose[1]])
        neck = (fx + (nk[0] - LEAD_FEET[0]) * s, fy + (nk[1] - LEAD_FEET[1]) * s)
        out.append((pose[1], fx, fy, s, 0, False, LEAD_FEET))
        out.append((pose[2], neck[0], neck[1], s * HEAD_S, pose[3], False, HEAD_PIVOT))
    return out


# ------------------------------------------------------------------ export
def build(name):
    box, f, rimmed = ART[name]
    layers = f()
    out = []
    if rimmed:
        out.append(('h', rim([(0, unary_union([g for _, g in layers]).buffer(-.95).buffer(.95))], 1.7).simplify(.3)))
    for r, g in layers:
        if g.is_empty:
            continue
        out.append((r, knife(g, .12, .16) if r != 'h' else g))
    return box, out


def export():
    dest = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'menus', 'story_cuts.gd'))
    L = ['## Generated by docs/work/modes/endless/story/src/story.py: the Telling\'s eight plates',
         '## as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, d dark, g grey, c the Church\'s ink, h the bone rim.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    L += ['', '## Where the Lead Rat\'s head pins on each body plate 8 draws.', 'const NECK := {']
    for body, rear in RISE_REAR.items():
        nk = neck_of(rear)
        L.append('\t"%s": Vector2(%.3f, %.3f),' % (body, nk[0], nk[1]))
    L.append('}')
    sx, sy = crown_socket(CROWN7[0], CROWN7[1], CROWN7_S, CROWN7_ROT)
    L += ['', '## Where the stone leaves the fallen crown in plate 7.', 'const SOCKET7 := Vector2(%.3f, %.3f)' % (sx, sy)]
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


if __name__ == '__main__':
    export()
