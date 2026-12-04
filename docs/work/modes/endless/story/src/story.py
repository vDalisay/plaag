"""The telling: five woodcut plates shown on the first Play, cut with the picker's kit
(picker/src/kit.py) and the title's pieces (playtest4/menus/src/menus.py).

    python -B story.py            writes scripts/ui/menus/story_cuts.gd
    python -B look.py ...         previews (see look.py)

Page units as the title's: 720 to the screen's height, x = 0 at its middle. A plate's
back is cut in a box from x -720 to 720, so 16:9 crops 80 units a side and 21:9 shows
black beyond it: every plate is an island of light that dies into black before 640.
A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry)
in order. Roles: k ink, b bone, r red, d the second black, g grey; h the bone rim."""
import os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'picker', 'src'))
from kit import *
import kit
import menus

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


def crown_layers(x, y, s, rot, stone=True, seed=33, bone=True):
    """The crown in black with its top caught in bone and the Starstone red in front.
    Its base's middle at (x, y), points up. s 1: 30 units wide."""
    reseed(seed)
    sh = P_((0, 24), (-2.4, 4.4), (7, 11), (14, -1), (16, -1), (23, 11), (32.4, 4.4), (30, 24))
    sh = U(sh, S((0, 24), (15, 28.6), (30, 24), (15, 22)))
    for px, py in [(-2.4, 4.4), (15, -1), (32.4, 4.4)]:
        sh = U(sh, ell(px, py - 1.2, 2.2, 2.0))
    cuts = U(G((2.6, 20.8, 27.4, 20.6, 1.5, -1.4)), G((-1.2, 6.8, 5.2, 11.8, 1.3, -.6), (13.6, 1.8, 9.6, 8.4, 1.2, .5), (31.0, 7.2, 25.4, 12.2, 1.2, .6)),
             ell(-2.9, 2.6, .8, .7), ell(14.6, -2.6, .8, .7))
    socket = P_((13, 16.6), (15, 13.6), (17.2, 16.4), (15, 19.6))
    m = lambda g: affinity.translate(affinity.rotate(affinity.scale(g, s, s, origin=(15, 24)), rot, origin=(15, 24)), x - 15, y - 24)
    L = [('k', m(sh.buffer(1.4, join_style=2)))]
    if bone:
        L.append(('b', m(cuts.intersection(sh.buffer(-.4)))))
    L.append(('b', m(socket.buffer(.9))))
    L.append(('k', m(socket)))
    if stone:
        L.append(('r', m(socket.buffer(-.15))))
        L.append(('b', m(G((14.2, 15.0, 15.4, 17.8, .5)))))
    return L


# ------------------------------------------------------------------ 1. the star falls
STAR_FROM = (300, 92)     # the head's page point at the plate's start ...
STAR_TO = (180, 162)      # ... and at its end
STAR_DIR = (-0.86, 0.51)  # the way it falls


def ground1(x):
    return 560 + 22 * math.sin(x * .0061 + 1.1) + 12 * math.sin(x * .017 + .4) - 46 * math.exp(-((x - 360) / 150) ** 2) - 20 * math.exp(-((x + 420) / 220) ** 2)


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
    # pines on the left ridge, black against the low light
    pines = []
    r = random.Random(1113)
    x = -640
    while x < -120:
        h = r.uniform(30, 74) * (1.2 if x < -380 else .8)
        gy = ground1(x) + 6
        pts = [(x - h * .22, gy)]
        for j in range(5):
            f = j / 5
            pts += [(x - h * (.22 - .16 * f) - r.uniform(2, 6), gy - h * (f + .12)), (x - h * .05, gy - h * (f + .1))]
        pts += [(x, gy - h * 1.08)]
        for j in range(5)[::-1]:
            f = j / 5
            pts += [(x + h * .05, gy - h * (f + .1)), (x + h * (.22 - .16 * f) + r.uniform(2, 6), gy - h * (f + .12))]
        pts += [(x + h * .22, gy)]
        pines.append(P_(*pts))
        x += r.uniform(12, 34)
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
    # The near ridge, lower and blacker, its edge caught in a few places.
    near = lambda x: 640 + 16 * math.sin(x * .0083 + 2.0) + 9 * math.sin(x * .023)
    near_land = poly([(x, near(x)) for x in xs] + [(760, 760), (-760, 760)])
    # Between the ridges a little light lies in the valley: short lines, far apart.
    def vale_w(x, y):
        g = ground1(x)
        return 1.4 * clip((y - g - 26) / 30) * clip((near(x) - y - 14) / 20) * clip(1.0 - abs(x - L[0]) / 460) * smooth(620, 480, abs(x))
    vale = knife_lines(land.difference(near_land.buffer(2)).difference(dark_things.buffer(3)), vale_w, 480, 680, 9.0, 1119, least=.5)
    # The ridges' edges caught: long slivers along them where the light is strong.
    rim_cuts = []
    r = random.Random(1123)
    for f, off, strength in [(ground1, 3.5, 1.0)]:
        x = -600
        while x < 600:
            l = r.uniform(30, 120)
            far = abs(x - L[0]) / 600
            if far < .95 and r.random() < .75:
                a, b = (x, f(x) + off), (x + l, f(x + l) + off)
                rim_cuts.append(gouge(a, b, 4.2 * (1.05 - far) * strength, r.uniform(-1.5, 1.5)))
            x += l + r.uniform(8, 50)
    rims = U(*rim_cuts).difference(dark_things.buffer(2))
    lit_land = vale
    # the castle's left faces caught by the star
    keep_lit = G((hx - 43, hy - 66, hx - 43, hy - 8, 2.6, -.5), (hx - 29, hy - 42, hx - 29, hy - 6, 2.2), (hx + 21, hy - 80, hx + 21, hy - 50, 2.0),
                 (hx - 46, hy - 72, hx - 35, hy - 92, 1.6), (hx + 17, hy - 86, hx + 28, hy - 112, 1.5)).intersection(keep.buffer(.2))
    windows = U(*[P_((hx + 26 + dx, hy - 70 + dy), (hx + 30 + dx, hy - 70 + dy), (hx + 30 + dx, hy - 62 + dy), (hx + 26 + dx, hy - 62 + dy)) for dx, dy in [(0, 0), (1, 30)]])
    return [('d', sleeper), ('b', sky), ('b', low_sky), ('b', lit_land), ('b', rims), ('b', keep_lit), ('r', windows)]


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
    core = P_(P(-12, 2), P(-6, 8), P(2, 9), P(7, 3), P(3, -2), P(-4, -6), P(-9, -3))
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
    return [('b', light), ('k', stone.buffer(3.4)), ('r', stone), ('k', G((P(-6, -4)[0], P(-6, -4)[1], P(6, 6)[0], P(6, 6)[1], 1.6))),
            ('b', core.buffer(-3.2) if not core.buffer(-3.2).is_empty else Polygon()), ('r', U(*reds) if reds else Polygon())]


for _k in range(3):
    def _mk(k=_k):
        return star_layers(k)
    _mk.__name__ = 'p1_star%d' % _k
    piece([-200, -480, 820, 680])(_mk)


# ------------------------------------------------------------------ 2. the crown is made
STONE2 = (26, 300)        # where the tongs hold the stone over its socket


def crown3(cx, cy, rx, ry, seed, band=54, socket=True, tall=1.0):
    """A crown seen a little from above, its front to us: the band a curved strip, the
    back rim seen over it, the inside black; five tines on the front and four behind,
    each with a bead. One black mass. Returns (ink, cuts, socket hole or None)."""
    r = random.Random(seed)
    arc = lambda a0, a1, dy=0.0, n=40: [(cx + rx * math.cos(a), cy + ry * math.sin(a) + dy) for a in np.linspace(a0, a1, n)]
    body = poly(arc(0, math.pi) + arc(math.pi, 2 * math.pi) + [(cx + rx, cy)])          # the top opening, black inside
    strip = poly(arc(math.pi, 0) + arc(0, math.pi, band))                                 # the front band
    shapes = [body, strip]
    tines = []
    # front tines rise from the band's top edge, back ones from the far rim
    for k, (a, h, w) in enumerate([(math.pi * .92, .62, .20), (math.pi * .72, .86, .22), (math.pi * .5, 1.12, .25), (math.pi * .28, .84, .22), (math.pi * .08, .6, .2),
                                     (math.pi * 1.18, .5, .16), (math.pi * 1.4, .62, .17), (math.pi * 1.62, .6, .17), (math.pi * 1.84, .48, .16)]):
        x = cx + rx * math.cos(a)
        y = cy + ry * math.sin(a)
        H = ry * 3.1 * h * tall * r.uniform(.94, 1.06)
        W = rx * w * r.uniform(.92, 1.08)
        lean = -math.cos(a) * W * .35
        top = (x + lean, y - H)
        shapes.append(P_((x - W * .5, y + 3), (x - W * .2, y - H * .5), top, (x + W * .2, y - H * .52), (x + W * .5, y + 3)))
        bead = W * .2 + 2
        shapes.append(ell(top[0], top[1] - bead * .7, bead, bead * .95))
        tines.append((x, y, top, W, k < 5))
    ink = U(*shapes)
    cuts = []
    # light from above: the band's top edge, the tines' right edges, the far rim
    cuts.append(taper(arc(math.pi * .9, math.pi * .1, 2.5, 14), 3.2, 2.4, n=4, mid=5.6))
    cuts.append(taper(arc(math.pi * 1.12, math.pi * 1.88, 3.0, 12), 1.6, 1.4, n=4, mid=3.4))
    cuts.append(taper(arc(math.pi * .78, math.pi * .3, band * .7, 10), 1.2, 1.0, n=4, mid=3.0))
    for x, y, top, W, front in tines:
        cuts.append(gouge((x + W * .3, y - 4), (top[0] + W * .06, top[1] + W * .45), W * (.2 if front else .12), -1.5))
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
    knuckles = U(*[ell(218 + k * 17, 120 - k * 6 + (k % 2) * 3, 14, 12) for k in range(4)])
    thumb = taper([(236, 184), (214, 198), (196, 192)], 16, 9, n=4)
    sleeve = S((286, 108, 'c'), (356, 24), (466, -10), (620, -20, 'c'), (640, 220, 'c'), (500, 224), (386, 208), (316, 192, 'c'))
    tongs = U(jaw1, jaw2, bit1, bit2, pin, fist, knuckles, thumb, sleeve)
    tongs_lit = U(gouge((56, 268), (150, 198), 3.4, -3), gouge((160, 190), (222, 140), 2.8, -2), gouge((116, 228), (130, 222), 2.4),
                  gouge((208, 112), (272, 88), 2.6, -2), gouge((222, 130), (238, 162), 2.2, 1), gouge((252, 124), (268, 156), 2.0, 1), gouge((198, 188), (228, 182), 2.2, -1),
                  gouge((300, 196), (470, 222), 3.2, 4), gouge((306, 96), (400, 20), 2.6, -3), gouge((330, 146), (470, 160), 2.0, 2), gouge((350, 176), (440, 188), 1.6, 1))
    tongs_lit = U(tongs_lit, gouge((204, 150), (230, 186), 4.6, 3), gouge((236, 196), (300, 198), 4.2, 3), gouge((196, 196), (232, 188), 3.4, 2),
                  gouge((288, 210), (420, 226), 4.4, 5))
    tongs_lit = tongs_lit.intersection(tongs.buffer(-1.0))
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


# ------------------------------------------------------------------ 3. the king hangs
MOON3 = (70, 290, 1.42)   # the moon's middle and its scale (menus.moon is cut in a 400 box)
ROPE3 = (128, 126)        # where the King's rope is tied on the arm of the tree
PERCH3 = [(-14, 100, 1.05, False), (262, 100, .92, True)]


def moon_at(cx, cy, s):
    return [(r, affinity.translate(affinity.scale(g, s, s, origin=(200, 200)), cx - 200, cy - 200)) for r, g in menus.moon()]


@piece(BACK)
def p3_moon():
    """A great bone moon. The tree reaches across it from the left; on the horizon under
    it far fires, and their smoke goes up across the moon's foot."""
    reseed(3101)
    cx, cy, s = MOON3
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
    # the land, the fires on its far edge and their smoke
    hor = lambda x: 590 + 6 * math.sin(x * .013 + .5) + 4 * math.sin(x * .041)
    land = poly([(x, hor(x)) for x in np.linspace(-760, 760, 120)] + [(760, 760), (-760, 760)])
    fires, hearts, smoke = [], [], []
    r = random.Random(3111)
    for fx, size, tall in [(-96, 1.0, 1.0), (214, .8, .85), (-330, .55, .5), (420, .5, .45), (40, .4, .3)]:
        fy = hor(fx) + 1
        w = 11 * size
        flame = P_((fx - w, fy), (fx - w * .5, fy - 10 * size), (fx - w * .2, fy - 22 * size), (fx + w * .1, fy - 12 * size), (fx + w * .45, fy - 26 * size), (fx + w * .7, fy - 9 * size), (fx + w, fy))
        fires.append(flame)
        hearts.append(P_((fx - w * .4, fy), (fx - w * .1, fy - 9 * size), (fx + w * .3, fy - 12 * size), (fx + w * .45, fy)))
        if False:
            # smoke: a few wisps that rise, lean with the wind and thin out
            for j in range(3):
                pts = []
                x, y = fx + r.uniform(-4, 4), fy - 12
                for k in range(8):
                    t = k / 7
                    pts.append((x + 70 * t * t * size + 10 * math.sin(t * 5 + j * 2) + j * 8 * t, y - t * r.uniform(200, 280) * tall))
                smoke.append(taper(pts, (16 - 4 * j) * size, 1.5, n=8, mid=(20 - 5 * j) * size))
    smoke = U(*smoke)
    # the moon catches each billow's upper left
    smoke_lit = []
    for p in polys(smoke):
        bx0, by0, bx1, by1 = p.bounds
    r2 = random.Random(3117)
    for sx, sy, sr in []:
        pass
    smoke_lit = Polygon()
    fires = U(*fires)
    dark = U(tree, land, smoke)
    out = []
    for r_, g in L:
        out.append((r_, g.difference(dark.buffer(.8)) if r_ != 'k' else g))
    out += [('k', dark), ('b', bark.intersection(tree.buffer(-1.5))), ('b', smoke_lit.intersection(smoke.buffer(-2))),
            ('k', fires.buffer(2.0)), ('r', fires), ('b', U(*hearts).intersection(fires.buffer(-1.4)))]
    return out


def crowned_king():
    """The title's Hanged King, the crown still on his fallen head, the stone in it."""
    reseed(620)
    L = menus.king()
    head = affinity.rotate(S((-14, 74), (-6, 66), (6, 68), (12, 80), (10, 94), (0, 102), (-12, 98), (-17, 86)), -24, origin=(0, 84))
    top = min(head.exterior.coords, key=lambda p: p[1] + .4 * p[0])
    return L + crown_layers(top[0] - 1, top[1] + 6, .62, -30, True, 3121)


@piece([-70, -10, 140, 310], True)
def p3_king():
    return crowned_king()


# ------------------------------------------------------------------ 4. the crows feed
ROPE4 = (40, 14)          # the King's rope on the arm, and his scale
KING4 = 2.05
CROWN4_FROM = (-96, 330)  # the crown as it tips off his head ...
CROWN4_TO = (-236, 600)   # ... and where it has fallen to at the plate's end
FLYERS4 = [(-300, 150, .78, 0), (250, 70, .66, 1), (330, 300, .72, 2), (-380, 380, .6, 3), (210, 480, .58, 1), (-140, 40, .5, 2)]


def king_at(p):
    """A point of the King's piece on plate 4's page."""
    return (ROPE4[0] + p[0] * KING4, ROPE4[1] + p[1] * KING4)


# where the crows perch on him, in his piece's units, and which way they face
PECKERS4 = [((-6, 70), 1.0, False), ((17, 107), .9, True), ((-27, 196), .85, False)]


@piece(BACK)
def p4_sky():
    """Grey dawn: a band of sky cut in knife lines, closing up at its top and foot and
    dying out to both sides, torn clouds across it; the arm of the tree over the top."""
    reseed(4101)
    band = P_((-700, -10), (700, -10), (700, 640), (-700, 640))
    def sky_w(x, y):
        v = abs(y - 300) / 300
        h = abs(x - 40) / 600
        return 1.3 + 3.4 * v ** 2.2 + 6.0 * h ** 2.6
    lines = knife_lines(band, sky_w, -10, 640, 6.4, 4103)
    lit = band.difference(lines)
    # the light is only where it is kept: cut back with a torn foot and torn sides
    r = random.Random(4105)
    edge = []
    for k in range(60):
        t = k / 59
        x = -560 + 1120 * t + r.uniform(-8, 8)
        edge.append((x, 590 + 30 * math.sin(t * 9) + r.uniform(-18, 18)))
    torn = poly([(-560, -20)] + edge + [(560, -20)])
    sides = U(*[gouge((s * (520 + r.uniform(-30, 30)), y), (s * (620 + r.uniform(0, 60)), y + r.uniform(-3, 3)), r.uniform(4, 9)) for s in (-1, 1) for y in np.arange(0, 600, 9)])
    lit = lit.intersection(torn)
    # clouds: long dark tapered streaks across the light
    clouds = []
    for cx_, cy_, l, w in [(-300, 90, 420, 14), (210, 140, 380, 10), (-60, 250, 300, 8), (330, 390, 300, 12), (-360, 430, 260, 9), (120, 540, 360, 11)]:
        clouds.append(taper([(cx_ - l / 2, cy_ + 4), (cx_ - l / 6, cy_ - 2), (cx_ + l / 4, cy_ + 1), (cx_ + l / 2, cy_ - 3)], 1.0, 1.0, n=10, mid=w))
    clouds = U(*clouds)
    arm = taper([(-700, 40), (-500, 24), (-300, 18), (-100, 14), (40, 14), (200, 4), (380, -16), (520, -30)], 36, 10, n=16, mid=26)
    twigs = U(taper([(-260, 18), (-230, -10), (-210, -30)], 10, 2, n=4), taper([(260, -2), (300, 30), (360, 44)], 8, 1.5, n=5),
              taper([(-420, 26), (-470, 60), (-520, 70)], 9, 1.5, n=5))
    tree = U(arm, twigs)
    bark = G((-500, 30, -300, 24, 2.6, 2), (-260, 22, -80, 20, 2.2, 1.5), (60, 20, 200, 12, 1.8, 1.5)).intersection(tree.buffer(-1.5))
    lit = U(*[p for p in polys(lit.difference(clouds).difference(tree.buffer(1))) if p.area > 60])
    return [('b', lit), ('k', tree), ('b', bark)]


def fed_king():
    """The King close, the crows' work on him: no crown, torn hem, the face pecked,
    blood dropped from his hands and feet."""
    reseed(620)
    L = menus.king()
    ink = U(*[g for r, g in L if r == 'k'])
    wounds = U(P_((4, 84), (9, 80), (10, 88), (5, 91)), ell(-28, 199, 2.4, 3), P_((-5, 132), (1, 128), (2, 136), (-3, 139)), ell(26, 196, 1.8, 2.4))
    folds = G((-20, 150, -22, 190, 1.4, -1), (8, 150, 10, 210, 1.2, 1), (-6, 220, -8, 246, 1.2), (20, 124, 23, 176, 1.4, -1),
              (-24, 116, -27, 146, 1.3, 1), (-14, 96, -18, 110, 1.0), (-19, 84, -23, 104, 1.1, -1))
    drops = U(P_((-29, 207), (-27.6, 207), (-28, 215), (-29.2, 215)), P_((-8, 282), (-6.6, 282), (-7, 291), (-8.4, 290)), P_((10, 278), (11.2, 278), (11, 286), (9.6, 285)))
    return L + [('b', folds.intersection(ink.buffer(-1.2))), ('r', wounds), ('r', drops)]


@piece([-70, -10, 140, 310], True)
def p4_king():
    return fed_king()


def crow_pecking(k):
    """A crow perched, facing -x, its head driven down to peck (k 1) or lifted with a
    red scrap in its beak (k 0)."""
    reseed(630)
    L = menus.crow_perched(False)
    cut = P_((-60, -60), (-6, -60), (-10, -24), (-60, -10))
    turn = -46 if k else 8
    down = lambda g: affinity.rotate(g, turn, origin=(-7, -22))
    out = []
    for r_, g in L:
        out.append((r_, U(g.difference(cut), down(g.intersection(cut)))))
    out.append(('r', down(P_((-42, -24), (-34, -26.5), (-35, -21)))))
    return out


for _k in range(2):
    def _mkp(k=_k):
        return crow_pecking(k)
    _mkp.__name__ = 'p4_peck%d' % _k
    piece([-70, -70, 130, 110], True)(_mkp)


@piece([-46, -56, 92, 80], True)
def p4_crown():
    """The crown in its fall, empty: its socket open, the stone gone out of it."""
    return crown_layers(0, 0, 1.75, 0, False, 4121)


@piece([-60, -30, 90, 60], True)
def p4_stone():
    """The Starstone flying out on its own, the way it went cut behind it."""
    stone = P_((-8, -2), (-4, -8), (5, -7), (9, 1), (4, 8), (-6, 6))
    trail = U(gouge((-12, -4), (-46, -10), 3.2, 1), gouge((-12, 3), (-40, 8), 2.4, -1), gouge((-10, 0), (-54, 0), 2.0))
    return [('b', trail), ('k', stone.buffer(2.6)), ('r', stone), ('b', gouge((-4, -4), (4, -5), 1.6, -.5))]


# ------------------------------------------------------------------ 5. the rat eats the stone
MOON5 = (-50, 456, 1.3)
HOR5 = 556                 # the ground's line
RAT5 = (-170, 566, 1.5)    # the rat's feet and its scale (the title's Lead Rat's body)
CROWN5 = (110, 528)


def hor5(x):
    return HOR5 + 8 * math.sin(x * .011 + .3) + 5 * math.sin(x * .037)


@piece(BACK)
def p5_ground():
    """Under the tree, at the height of the grass: the moon low behind, the roots
    coming down from the right, and the crown lying empty in the grass."""
    reseed(5101)
    cx, cy, s = MOON5
    L = moon_at(cx, cy, s)
    xs = np.linspace(-760, 760, 160)
    land = poly([(x, hor5(x)) for x in xs] + [(760, 760), (-760, 760)])
    # grass: blades against the moon, leaning, uneven; a few seed heads
    r = random.Random(5103)
    blades = []
    x = -600
    while x < 600:
        h = r.uniform(10, 46) * (1.5 if r.random() < .15 else 1)
        lean = r.uniform(-14, 10)
        y = hor5(x) + 4
        blades.append(taper([(x, y), (x + lean * .4, y - h * .55), (x + lean, y - h)], r.uniform(3, 5.5), .5, n=5))
        if r.random() < .08:
            blades.append(ell(x + lean, y - h - 3, 2.2, 4.4, r.uniform(-20, 20)))
        x += r.uniform(3, 11)
    grass = U(*blades)
    # roots of the tree from the right, into the ground
    roots = U(taper([(760, 330), (560, 400), (430, 470), (360, 540), (330, 600)], 90, 18, n=14, mid=60),
              taper([(520, 420), (470, 500), (470, 560), (500, 620)], 30, 8, n=8),
              taper([(400, 500), (330, 520), (280, 556), (250, 590)], 22, 4, n=8),
              taper([(640, 380), (620, 470), (660, 560)], 26, 8, n=6))
    root_lit = G((560, 396, 430, 462, 3.6, -4), (430, 470, 362, 532, 3.0, -3), (518, 424, 474, 494, 2.4, -2),
                 (396, 498, 330, 516, 2.2, -2), (700, 352, 600, 382, 2.6, -2))
    # the crown on its side in the grass, its socket empty
    crown = crown_layers(CROWN5[0], CROWN5[1], 3.0, 34, False, 5107)
    crown_ink = U(*[g for r_, g in crown if r_ == 'k'])
    # the near grass over the crown's foot, and tips of grass caught by the moon on the dark ground
    near = []
    x = 40
    while x < 200:
        h = r.uniform(12, 30)
        lean = r.uniform(-10, 8)
        y = CROWN5[1] + 22
        near.append(taper([(x, y), (x + lean * .4, y - h * .55), (x + lean, y - h)], r.uniform(3, 5), .5, n=5))
        x += r.uniform(5, 12)
    near = U(*near)
    tips = []
    for k in range(40):
        x = r.uniform(-560, 560)
        if abs(x - cx) < 210:
            continue
        y = hor5(x) + r.uniform(8, 60)
        tips.append(gouge((x, y), (x + r.uniform(-6, 6), y - r.uniform(6, 16)), r.uniform(1.4, 2.4)))
    tips = U(*tips)
    dark = U(land, grass)
    out = [(r_, g.difference(dark.buffer(.6)) if r_ != 'k' else g) for r_, g in L]
    out += [('k', dark), ('b', tips)]
    out += [(r_, g) for r_, g in crown]
    out += [('k', near.difference(crown_ink.buffer(-6)))]
    return out


def rat_head_layers(mouth, red, stone):
    """The title's Lead Rat's head without its crown: mouth 0 shut .. 1 wide, the eye
    red once it has eaten, the stone held in the teeth."""
    L = menus.lead_head_layers(mouth)[:-4]
    if not red:
        L = [(('b' if (r_ == 'r' and i == len(L) - 2) else r_), g) for i, (r_, g) in enumerate(L)]
    if stone:
        st = P_((80, 64 + mouth * 6), (86, 59 + mouth * 6), (94, 61 + mouth * 6), (97, 69 + mouth * 6), (91, 75 + mouth * 6), (82, 73 + mouth * 6))
        L += [('k', st.buffer(2.4)), ('r', st), ('b', gouge((85, 63 + mouth * 6), (92, 63 + mouth * 6), 1.4, -.4))]
    if red:
        # what it has eaten shows a little: a red seam down the throat
        L += [('r', G((14, 82, 24, 92, 1.6, 1), (8, 88, 14, 96, 1.2, .5)))]
    return L


@piece([-24, -28, 150, 140], True)
def p5_head_bite():
    return rat_head_layers(0.85, False, True)


@piece([-24, -28, 150, 140], True)
def p5_head_shut():
    return rat_head_layers(0.0, False, False)


@piece([-24, -28, 150, 140], True)
def p5_head_gulp():
    return rat_head_layers(0.0, True, False)


@piece([-20, -20, 40, 40], True)
def p5_stone():
    """The stone in the grass, where it fell."""
    st = P_((-7, -1), (-3, -7), (5, -6), (8, 1), (3, 7), (-5, 5))
    glint = U(gouge((-6, -11), (-9, -17), 1.4), gouge((2, -11), (3, -18), 1.6), gouge((10, -6), (15, -10), 1.3))
    return [('b', glint), ('k', st.buffer(2.4)), ('r', st), ('b', gouge((-3, -3), (4, -4), 1.4, -.4))]


# ------------------------------------------------------------------ the plates at rest
# What look.py lays out for a plate (story.gd moves the same pieces): piece, x, y,
# scale, rotation in degrees, flipped. The piece's origin lands on (x, y).
LINES = ["A star fell.", "Its stone was set in a crown.", "The king hanged himself.", "The crows fed. The crown fell.", "A rat ate the stone."]
LINE_Y = 676
LINE_SIZE = 24
REST = {
    1: [('p1_sky', 0, 0), ('p1_star0', (STAR_FROM[0] + STAR_TO[0]) / 2, (STAR_FROM[1] + STAR_TO[1]) / 2)],
    2: [('p2_forge', 0, 0), ('p2_sparks0', STONE2[0], STONE2[1])],
    3: [('p3_moon', 0, 0), ('p3_king', ROPE3[0], ROPE3[1], 1.45)] + [('crow_perch0', x, y - 26 * s * .62, s * .62, 0, f) for x, y, s, f in PERCH3],
    4: [('p4_sky', 0, 0), ('p4_king', ROPE4[0], ROPE4[1], KING4)]
       + [('p4_peck%d' % (i % 2), king_at(p)[0], king_at(p)[1], s, 0, f) for i, (p, s, f) in enumerate(PECKERS4)]
       + [('crow_fly%d' % k, x, y, s, 200) for x, y, s, k in FLYERS4]
       + [('p4_crown', (CROWN4_FROM[0] + CROWN4_TO[0]) / 2, (CROWN4_FROM[1] + CROWN4_TO[1]) / 2, 1.0, 28), ('p4_stone', -112, 398, 1.0, 60)],
    5: [('p5_ground', 0, 0), ('lead_body', RAT5[0] - menus.LEAD_FEET[0] * RAT5[2], RAT5[1] - menus.LEAD_FEET[1] * RAT5[2], RAT5[2]),
        ('p5_head_gulp', RAT5[0] + (menus.LEAD_NECK[0] - menus.LEAD_FEET[0] - 10 * .82) * RAT5[2], RAT5[1] + (menus.LEAD_NECK[1] - menus.LEAD_FEET[1] - 62 * .82) * RAT5[2], RAT5[2] * .82)],
}


def rat5_head(piece, turn):
    """The head on the rat's neck turned 	urn degrees (nose down), as story.gd draws it."""
    fx, fy, s = RAT5
    nx, ny = fx + (menus.LEAD_NECK[0] - menus.LEAD_FEET[0]) * s, fy + (menus.LEAD_NECK[1] - menus.LEAD_FEET[1]) * s
    hs = s * .82
    a = math.radians(turn)
    px, py = -10 * hs, -62 * hs
    return (piece, nx + px * math.cos(a) - py * math.sin(a), ny + px * math.sin(a) + py * math.cos(a), hs, turn)


STONE5 = (-34, 546)   # the stone in the grass at the rat's feet
PHASES5 = {'look': [rat5_head('p5_head_shut', 14), ('p5_stone',) + STONE5],
           'bite': [rat5_head('p5_head_bite', 4)],
           'gulp': [rat5_head('p5_head_gulp', -6)]}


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
    L = ['## Generated by docs/work/modes/endless/story/src/story.py: the telling\'s five plates',
         '## as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, y crown, d dark, g grey, h the bone rim.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


if __name__ == '__main__':
    export()
