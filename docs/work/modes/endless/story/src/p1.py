"""Plate 1. A star fell.

The night is a bank of black left uncut but for a few knife flecks; low over the land
the dusk is cleared with the U-gouge, its chatter standing in it. In the black lies a
vast heavy-lidded eye cut in fine lines: lids, lashes, the iris ring, the pupil dark.
The world is a strip of dark land at its foot, a shepherd on a hill under a dead tree,
a castle far off by a river. The star falls across it all on the long diagonal, red,
its trail gouged out of the night. As it passes, the pupil reddens."""
from common import *

EYE = (560.0, 168.0)   # the middle of the shut eye's slit
EYE_R = 330.0          # half its width
EYE_A = 40.0           # how far the slit dips at its middle
STAR_FROM = (1090.0, 22.0)
STAR_TO = (505.0, 372.0)
FALL = 5.4             # seconds from top to bottom


def dip(x):
    u = (x - EYE[0]) / EYE_R
    return EYE_A * max(0.0, 1 - u * u) ** 1.3 if abs(u) < 1 else 0.0


def slit(x):
    return EYE[1] + dip(x)


def lid(x):
    """How tall the shut upper lid stands over the slit: nothing at the corners."""
    u = (x - EYE[0] + 30) / (EYE_R * 0.96)
    return 46 * max(0.0, 1 - u * u) ** 0.75 if abs(u) < 1 else 0.0


def crease(x):
    """The fold of the upper lid, above the slit."""
    return slit(x) - lid(x)


def horizon(x):
    return 458 + 9 * math.sin(x * 0.006 + 1.0) + 6 * math.sin(x * 0.019 + 0.3) - 14 * math.exp(-((x - 905) / 70.0) ** 2)


def hill(x):
    return 600 - max(0.0, 290 - 0.52 * x) - 8 * math.sin(x * 0.03) * (1 - smooth(200, 520, x))


RIVER = [(1110, 612, 52), (1050, 572, 36), (1095, 535, 22), (1010, 508, 13), (930, 490, 8), (870, 476, 4.5), (835, 466, 2)]
_rv = catmull([(p[0], p[1]) for p in RIVER], 20)
_rw = np.interp(np.linspace(0, 1, len(_rv)), np.linspace(0, 1, len(RIVER)), [p[2] for p in RIVER])


def river(t):
    """The river's middle and half-width, t 0 at the near edge, 1 at the horizon."""
    i = min(len(_rv) - 1, int(t * (len(_rv) - 1)))
    return _rv[i][0], _rv[i][1], _rw[i]


def dead_tree(b, root, s, seed, lit):
    """The dead oak on the hill: a heavy trunk leaning off the wind, three great limbs
    clawing at the sky, the small boughs broken short."""
    x, y = root
    P = lambda dx, dy: (x + dx * s, y + dy * s)
    trunk = [P(0, 0), P(3, -50), P(-6, -100), P(4, -150), P(14, -178)]
    rb = ribbon(trunk, 36 * s, lambda t: 1.0 - 0.55 * t, wob=1.2, seed=seed)
    # roots splayed into the hill
    for k, (dx, dy) in enumerate([(-38, 10), (34, 8), (-18, 14), (12, 16)]):
        b.poly(ribbon([P(0, -12), P(dx * 0.5, dy * 0.2 - 4), P(dx, dy)], 14 * s, lambda t: 1 - t * 0.9, seed=seed + 60 + k), INK)
    b.poly(rb, INK)
    b.polys(rim(rb, lit, 3.4 * s, 1.6 * s, seed=seed + 1, run=(16, 50), gap=(3, 12)), BONE)
    limbs = [(P(10, -172), -0.45, 125, 15, 3), (P(2, -152), -1.85, 110, 13, 2), (P(-4, -98), -2.6, 92, 11, 2), (P(5, -124), -1.05, 70, 8, 2)]
    for k, (st, a, l, w, dp) in enumerate(limbs):
        gnarl(b, st, a, l * s, w * s, seed * 10 + k, lit=lit, depth=dp, spread=0.55, twist=0.2)
    # bark: long cuts up the lit side, a knot hole
    r = random.Random(seed)
    for k in range(9):
        t0 = r.uniform(0.0, 0.75)
        dx = -6 + 14 * (1 - t0) * r.uniform(-0.6, 0.2)
        b.poly(ribbon(bend(P(dx, -t0 * 170), P(dx + r.uniform(-3, 3), -(t0 + r.uniform(0.08, 0.22)) * 170), r.uniform(-3, 3), 8),
                      r.uniform(1.4, 2.6) * s, knife, seed=seed + 80 + k), BONE)
    b.poly(poly_pts(P(-2, -62), 4 * s, 6 * s, 9, 0.2, seed + 99, 0.2), BONE)
    b.poly(poly_pts(P(-2, -61), 2.6 * s, 4.4 * s, 9, 0.2, seed + 98, 0.2), INK)


def upper(x):
    u = (x - EYE[0]) / EYE_R
    return EYE[1] - 46 * max(0.0, 1 - u * u) ** 0.9 if abs(u) < 1 else EYE[1]


def lower(x):
    u = (x - EYE[0] - 20) / (EYE_R * 0.95)
    return EYE[1] + 30 * max(0.0, 1 - u * u) ** 1.2 if abs(u) < 1 else EYE[1]


def in_eye(x, y, pad=0):
    return abs(x - EYE[0]) < EYE_R + pad and upper(x) - 70 - pad < y < lower(x) + 40 + pad


IRIS = (EYE[0] + 16, EYE[1] + 6)
IRIS_R = 60.0


def almond():
    xs = np.arange(EYE[0] - EYE_R, EYE[0] + EYE_R + 1, 4)
    return [(x, upper(x)) for x in xs] + [(x, lower(x)) for x in xs[::-1]]


def eye(b):
    """The eye, huge and faint, cut in fine lines in the black: the upper lid heavy over
    it with its crease and its fold, the lower lid, the lashes, the iris ring and its
    fibres between the lids, the pupil left dark."""
    r = random.Random(7)
    xs = np.arange(EYE[0] - EYE_R * 0.98, EYE[0] + EYE_R * 0.98, 3)
    edge = [(x, upper(x)) for x in xs]
    b.poly(ribbon(edge, 3.4, lambda t: v_cut(t, 0.5, 0.6), seed=8), BONE)
    lo = [(x, lower(x) + 1) for x in np.arange(EYE[0] - EYE_R * 0.9, EYE[0] + EYE_R * 0.96, 3)]
    b.polys(family([lo], lambda x, y: 1.0, 2.4, least=0.3, breaks=0.8, seed=9, tip=30), BONE)
    # the lid's crease and the fold of the lid, cut along its form, fainter away from the middle
    for k, (dy, w) in enumerate(((34, 2.2), (22, 1.3), (12, 1.0), (50, 1.4))):
        u0 = 0.86 - k * 0.08
        cv = [(x, upper(x) - dy * max(0.0, 1 - ((x - EYE[0] + 20) / (EYE_R * u0)) ** 2) ** 0.7 - 2) for x in xs if abs(x - EYE[0] + 20) < EYE_R * u0]
        lt = lambda x, y: clamp(1.1 - abs(x - EYE[0]) / (EYE_R * 0.9))
        b.polys(family([cv], lt, w, least=0.2, breaks=1.0, seed=10 + k, tip=30), BONE)
    for k, (dy, w) in enumerate(((14, 1.2), (26, 1.0))):
        cv = [(x, lower(x) + dy * max(0.0, 1 - ((x - EYE[0] - 30) / (EYE_R * 0.7)) ** 2) ** 0.8) for x in xs if abs(x - EYE[0] - 30) < EYE_R * 0.7]
        b.polys(family([cv], lambda x, y: 0.8, w, least=0.2, breaks=1.4, seed=20 + k, tip=30), BONE)
    # the iris between the lids: two broken rings, fibres from the pupil, the pupil dark
    L = b.layer()
    for k, (rr, w) in enumerate(((IRIS_R, 2.6), (IRIS_R - 7, 1.2))):
        ring = [(IRIS[0] + math.cos(a) * rr, IRIS[1] + math.sin(a) * rr) for a in np.linspace(0, 2 * math.pi, 140)]
        L.polys(family([ring], lambda x, y: 1.0, w, least=0.3, breaks=1.5, seed=30 + k, tip=10))
    for j in range(64):
        a = 2 * math.pi * j / 64 + r.uniform(-0.03, 0.03)
        r0, r1 = 22 + r.uniform(0, 4), IRIS_R - 10 - r.uniform(0, 10)
        L.poly(ribbon([(IRIS[0] + math.cos(a) * r0, IRIS[1] + math.sin(a) * r0), (IRIS[0] + math.cos(a) * r1, IRIS[1] + math.sin(a) * r1)],
                      r.uniform(0.8, 1.4), lambda t: v_cut(t, 0.3, 0.7), seed=40 + j))
    # the white of the eye: a few faint cuts bowed round the ball
    for k in range(3):
        for side in (-1, 1):
            x0 = IRIS[0] + side * (IRIS_R + 20 + k * 70)
            x1 = x0 + side * 60
            cv = [(x, EYE[1] + 4 + 6 * k - 0.00002 * (x - EYE[0]) ** 2 * 40) for x in np.linspace(min(x0, x1), max(x0, x1), 20)]
            L.poly(ribbon(cv, 1.1, lambda t: v_cut(t, 0.5, 0.6), seed=50 + k * 2 + side))
    am = b.mask_of([almond()])
    L.put(BONE, am)
    # the lashes: hanging from the upper lid, outward, bone in the black, longest mid-lid
    for k in range(34):
        x = EYE[0] + EYE_R * 0.9 * (k / 33 * 2 - 1) + r.uniform(-6, 6)
        y = upper(x) + 1
        u = (x - EYE[0]) / EYE_R
        ln = (16 + 26 * (1 - abs(u)) ** 0.7) * r.uniform(0.7, 1.15)
        a = math.pi / 2 + u * 0.95 + r.uniform(-0.08, 0.08)
        tip = (x + math.cos(a) * ln, y + math.sin(a) * ln * 0.8)
        b.poly(ribbon(bend((x, y), tip, u * 5, 8), r.uniform(1.8, 2.6), knife, seed=60 + k), BONE)


def back():
    b = Block()
    # ---- the night: black, flecked; the dusk low over the land cleared with the U-gouge
    dusk = lambda x, y: clamp(smooth(236, 462, y) ** 1.3 * 0.92 + 0.12 * smooth(330, 460, y) * Noise(3, 90)(x, y))
    gouge_sky(b, None, dusk, 11, box=(-10, 220, 1220, 260), row=7.0, width=(5, 10), length=(40, 170),
              angle=lambda x, y: 0.03 * math.sin(x * 0.004), chat=1.4)
    flecks(b, None, 12, 160, box=(10, 10, 1180, 280), test=lambda x, y: not in_eye(x, y, 30))
    r = random.Random(5)
    for k in range(26):
        x, y = r.uniform(20, 1180), r.uniform(18, 250)
        if in_eye(x, y, 40):
            continue
        star_nick(b, x, y, r.uniform(1.6, 4.4), 100 + k)
    eye(b)
    # ---- the far land, lit along its ridges
    far = [(-5, 600)] + [(x, horizon(x)) for x in range(-5, 1210, 5)] + [(1210, 600)]
    b.poly(rough(far, 0.6, 31, 3), INK)
    ridge = [(x, horizon(x) + 1.6) for x in range(0, 1200, 3)]
    b.polys(family([ridge], lambda x, y: 0.75, 2.6, least=0.45, breaks=1.0, seed=32, tip=10), BONE)
    for k, (y0, x0, x1) in enumerate([(474, 560, 1000), (486, 420, 820), (497, 900, 1190), (506, 520, 740), (520, 980, 1190)]):
        ln = [(x, y0 + 5 * math.sin(x * 0.02 + k) + (x - x0) * 0.012) for x in range(x0, x1, 3)]
        b.polys(family([ln], lambda x, y: 0.45, 2.2, least=0.2, breaks=1.4, seed=33 + k, tip=20), BONE)
    # the river, catching the sky, cut across with dark ripples
    ts = np.linspace(0, 1, 120)
    left = [(river(t)[0] - river(t)[2], river(t)[1]) for t in ts]
    right = [(river(t)[0] + river(t)[2], river(t)[1]) for t in ts]
    rv = rough(left + right[::-1], 0.8, 34, 3)
    b.poly(rv, BONE)
    rip = []
    for k in range(60):
        t = (k + 0.5) / 60 * 0.95
        x, y, hw = river(t)
        rr = random.Random(k)
        a, c = x - hw * rr.uniform(0.2, 1.1), x + hw * rr.uniform(0.2, 1.1)
        rip.append(ribbon([(a, y + rr.uniform(-1, 1)), ((a + c) / 2, y + rr.uniform(-0.6, 0.6)), (c, y)], lerp(3.4, 0.8, t) * rr.uniform(0.6, 1.2), v_cut, seed=k))
    b.polys([p for p in rip if p], INK)
    # the castle on its rise, far: black, cut on its left by the sky
    cx, cy = 905, horizon(905) + 2
    keep = [(cx - 40, cy + 3), (cx - 38, cy - 22), (cx - 42, cy - 23), (cx - 41, cy - 30), (cx - 36, cy - 29), (cx - 35, cy - 25), (cx - 30, cy - 25),
            (cx - 30, cy - 30), (cx - 25, cy - 29), (cx - 25, cy - 24), (cx - 15, cy - 25), (cx - 16, cy - 50), (cx - 19, cy - 51), (cx - 18, cy - 58),
            (cx - 14, cy - 57), (cx - 13, cy - 53), (cx - 9, cy - 53), (cx - 9, cy - 58), (cx - 4, cy - 57), (cx - 5, cy - 50), (cx - 7, cy - 50),
            (cx - 6, cy - 34), (cx + 9, cy - 35), (cx + 10, cy - 44), (cx + 14, cy - 66), (cx + 17, cy - 44), (cx + 17, cy - 30), (cx + 33, cy - 29),
            (cx + 33, cy - 22), (cx + 44, cy - 20), (cx + 48, cy + 3)]
    b.poly(keep, INK)
    b.polys(rim(keep, (1, 0.35), 1.6, 0.6, seed=41, run=(5, 16), gap=(2, 7), step=0.7), BONE)
    for wx, wy in [(-11, -44), (5, -26), (-31, -17), (24, -18)]:
        b.poly(ribbon([(cx + wx, cy + wy), (cx + wx + 0.3, cy + wy + 4.5)], 1.6, lambda t: 1.0), BONE)
    # ---- the near hill, the dead tree, the shepherd
    hl = [(-5, 600)] + [(x, hill(x)) for x in range(-5, 545, 4)] + [(545, 600)]
    b.poly(rough(hl, 0.8, 51, 3), INK)
    edge = [(x, hill(x) + 1) for x in range(0, 535, 2)]
    b.polys(comb(edge, 10, 1.6, 140, 52, into=-1, angle=0.15, jitter=0.5, spread=(0.3, 1.5)), BONE)
    slope = [[(x, hill(x) + d + 0.05 * (x - 200)) for x in range(int(10 + d * 0.7), int(470 - d * 0.9), 3)] for d in (16, 27, 44, 66, 95)]
    b.polys(family(slope, lambda x, y: 0.5 * (1 - smooth(420, 600, y)), 3.2, least=0.15, breaks=1.2, seed=54, tip=18), BONE)
    dead_tree(b, (118, hill(118) + 12), 1.05, 58, lit=(-0.85, 0.5))
    sx = 262
    sy = hill(sx) + 2
    man = [(sx - 6, sy + 1), (sx - 5, sy - 18), (sx - 8, sy - 22), (sx - 6, sy - 31), (sx - 2.5, sy - 37), (sx + 2.0, sy - 38.5), (sx + 6.0, sy - 36),
           (sx + 5.0, sy - 31), (sx + 7.5, sy - 22), (sx + 6.0, sy - 9), (sx + 8.0, sy + 1)]
    b.poly(man, INK)
    b.poly(ribbon([(sx + 10, sy + 2), (sx + 13, sy - 44)], 1.8, lambda t: 1.0 - 0.3 * t), INK)
    b.polys(rim(man, (-0.9, 0.5), 1.4, 0.5, seed=56, run=(5, 14), gap=(1, 4), step=0.5), BONE)
    border(b, 1)
    return b


def star_drawing(k):
    """The falling star at the origin: the red shard, its blaze and burst, the trail
    gouged far back up the sky. Drawing k of three (boil)."""
    box = (-50, -420, 600, 480)
    o = Block(box, S, CLEAR)
    r = random.Random(700 + k)
    d = np.array([STAR_TO[0] - STAR_FROM[0], STAR_TO[1] - STAR_FROM[1]])
    d /= np.hypot(*d)
    back_ = -d
    nrm = np.array([-d[1], d[0]])
    for j in range(15):
        off = r.uniform(-1, 1) ** 3 * 24
        core = abs(off) < 5
        ln = r.uniform(140, 520) * (1.0 if core else 0.55)
        start = nrm * off * 0.15 + back_ * r.uniform(4, 14)
        end = back_ * ln + nrm * off
        wd = r.uniform(3.0, 9.0) * (1.5 if core else 0.7)
        o.poly(ribbon(bend(tuple(start), tuple(end), r.uniform(-8, 8), 12), wd, lambda t: (1 - t) ** 1.1 if t > 0.02 else 0.75, wob=0.7, seed=k * 30 + j), BONE)
        if r.random() < 0.55:
            t0 = r.uniform(0.35, 0.85)
            q = back_ * ln * t0 + nrm * off * t0
            o.poly(ribbon([tuple(q - back_ * 3), tuple(q + back_ * r.uniform(3, 9))], wd * 1.8, lambda t: 1.0), CLEAR)
    for j in range(22):
        a = r.uniform(0, 2 * math.pi)
        if math.cos(a - math.atan2(back_[1], back_[0])) > 0.6:
            continue
        ln = r.uniform(12, 46) * (1.6 if j % 4 == 0 else 1)
        o.poly(ribbon([(math.cos(a) * 14, math.sin(a) * 14), (math.cos(a) * (14 + ln), math.sin(a) * (14 + ln))], r.uniform(2.0, 4.4), knife, seed=k * 50 + j), BONE)
    a0 = math.atan2(d[1], d[0])
    # the blaze: a ragged star of bone, its long rays thrown forward and aside
    blaze = []
    for j in range(17):
        aa = 2 * math.pi * j / 17 + r.uniform(-0.12, 0.12)
        fwd = math.cos(aa - a0)
        rr = (17 + 9 * max(0, fwd)) * (r.uniform(1.25, 1.7) if j % 2 == 0 else r.uniform(0.55, 0.75))
        blaze.append((math.cos(aa) * rr, math.sin(aa) * rr))
    o.poly(blaze, BONE)
    # the stone: a broken chip, red, its underside black, one bone glint
    a = a0 + 0.5 + (k - 1) * 0.12
    rot = lambda p: (p[0] * math.cos(a) - p[1] * math.sin(a), p[0] * math.sin(a) + p[1] * math.cos(a))
    chip = [(12, -2), (6, -9), (-3, -10), (-11, -4), (-10, 5), (-2, 9), (8, 6)]
    o.poly([rot(p) for p in chip], RED)
    o.poly([rot(p) for p in [(12, -2), (8, 6), (-2, 9), (-10, 5), (-3, 4.5), (5, 2)]], INK)
    o.poly(ribbon([rot((-7, -5)), rot((1, -7.5)), rot((7, -5))], 1.8, lambda t: v_cut(t, 0.4, 0.6)), BONE)
    return o


def eye_drawing(k):
    """The pupil reddening as the star passes: 1 a red crescent in it, 2 red through."""
    box = (IRIS[0] - 40, IRIS[1] - 40, 80, 80)
    o = Block(box, S, CLEAR)
    if k == 1:
        o.poly(ribbon([(IRIS[0] + math.cos(a) * 17, IRIS[1] + math.sin(a) * 17) for a in np.linspace(-2.6, -0.4, 14)], 4.0,
                      lambda t: v_cut(t, 0.5, 0.6)), RED)
    else:
        o.poly(poly_pts(IRIS, 18, 18, 18, seed=901, jag=0.08), RED)
        o.poly(ribbon([(IRIS[0] - 9, IRIS[1] - 8), (IRIS[0] - 2, IRIS[1] - 12)], 2.0, knife), BONE)
    # only between the lids
    a = np.array(o.img)
    m = np.asarray(o.mask_of([almond()])) < 128
    a[m] = CLEAR
    o.img = Image.fromarray(a, 'L')
    o.d = ImageDraw.Draw(o.img)
    return o


def overlays():
    out = {}
    for k in range(3):
        out['p1_star%d' % k] = (star_drawing(k), (0.0, 0.0))
    for k in (1, 2):
        out['p1_eye%d' % k] = (eye_drawing(k), None)
    return out


# when the eye opens (seconds into the plate) and how long each drawing holds
EYE_AT = [3.3, 4.1]


def scene(t, reduced=False):
    st = int(t * 12) / 12.0
    u = 0.42 if reduced else clamp(st / FALL)
    x = lerp(STAR_FROM[0], STAR_TO[0], u)
    y = lerp(STAR_FROM[1], STAR_TO[1], u)
    k = 0 if reduced else int(st * 6) % 3
    L = []
    if not reduced and st >= EYE_AT[0]:
        L.append(('p1_eye%d' % (1 if st < EYE_AT[1] else 2), 0, 0, 0))
    L.append(('p1_star%d' % k, x, y, 0))
    return L
