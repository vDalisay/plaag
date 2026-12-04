"""What the Telling's plates share: the block's border, stars, banks of rows, the
gnarled tree, the crown, the crow."""
import math, random
import numpy as np
from lino import *

S = 4


def border(b, seed=1, inset=9.0, w=2.6):
    """The block's edge: a bone line cut round the plate inside its rim, wobbling,
    lifted in a few places, the corners run past; outside it the block is black."""
    r = random.Random(seed)
    x0, y0, x1, y1 = inset, inset, W - inset, H - inset
    sides = [((x0 - 3, y0), (x1 + 4, y0 + 0.8)), ((x1, y0 - 4), (x1 - 0.6, y1 + 3)),
             ((x1 + 3, y1), (x0 - 4, y1 - 0.7)), ((x0, y1 + 4), (x0 + 0.7, y0 - 3))]
    L = b.layer()
    L.poly([(-5, -5), (W + 5, -5), (W + 5, H + 5), (-5, H + 5)])
    L.poly(rough([(x0 + 1.5, y0 + 1.5), (x1 - 1.5, y0 + 1.5), (x1 - 1.5, y1 - 1.5), (x0 + 1.5, y1 - 1.5)], 0.5, seed, 4), 0)
    L.put(INK)
    for k, (a, c) in enumerate(sides):
        pts = bend(a, c, r.uniform(-1.2, 1.2), 30)
        cuts = sorted(r.uniform(0.1, 0.9) for _ in range(r.randint(1, 2)))
        ts = [0.0] + cuts + [1.0]
        P = resample(pts, 2.0)
        n = len(P)
        for j in range(len(ts) - 1):
            i0 = int(ts[j] * (n - 1)) + (int(r.uniform(2, 5)) if j else 0)
            i1 = int(ts[j + 1] * (n - 1))
            if i1 - i0 < 3:
                continue
            seg = [tuple(q) for q in P[i0:i1 + 1]]
            b.poly(ribbon(seg, w * r.uniform(0.85, 1.15), lambda t: 0.55 + 0.45 * v_cut(t, 0.5, 0.25), wob=0.5, seed=seed + k * 10 + j), BONE)
    for k in range(10):
        side = r.randint(0, 3)
        t = r.uniform(0.05, 0.95)
        if side == 0:
            x, y, a = lerp(x0, x1, t), r.uniform(2, inset - 3), r.uniform(-0.2, 0.2)
        elif side == 2:
            x, y, a = lerp(x0, x1, t), H - r.uniform(2, inset - 3), r.uniform(-0.2, 0.2)
        elif side == 1:
            x, y, a = W - r.uniform(2, inset - 3), lerp(y0, y1, t), math.pi / 2 + r.uniform(-0.2, 0.2)
        else:
            x, y, a = r.uniform(2, inset - 3), lerp(y0, y1, t), math.pi / 2 + r.uniform(-0.2, 0.2)
        l = r.uniform(4, 16)
        b.poly(ribbon([(x - math.cos(a) * l, y - math.sin(a) * l), (x + math.cos(a) * l, y + math.sin(a) * l)], r.uniform(0.8, 1.6), seed=k), BONE)


def star_nick(b, x, y, s, seed, c=BONE):
    """A star of four uneven cuts, one long."""
    r = random.Random(seed)
    a0 = r.uniform(0, math.pi / 2)
    for k in range(4):
        a = a0 + k * math.pi / 2 + r.uniform(-0.25, 0.25)
        l = s * r.uniform(0.6, 1.4) * (1.8 if k == 0 else 1.0)
        b.poly(ribbon([(x, y), (x + math.cos(a) * l, y + math.sin(a) * l)], s * 0.45, knife, seed=seed + k), c)


def rows(y0, y1, spacing, x0, x1, fn, seed, jit=0.25, step=4.0):
    """A bank of curves across x0..x1, one every `spacing` (varied) from y0 to y1;
    fn(x, v) -> y gives the curve of the row whose base is v."""
    r = random.Random(seed)
    out = []
    v = y0 + r.uniform(0, spacing * 0.5)
    while v < y1:
        xs = np.arange(x0, x1 + step, step)
        ph = r.uniform(0, 6.3)
        out.append([(x, fn(x, v) + math.sin(x * 0.011 + ph) * 0.6) for x in xs])
        v += spacing * r.uniform(1 - jit, 1 + jit)
    return out


def taper(w0, w1):
    return lambda t: 1 - t * (1 - w1 / w0)


def gnarl(b, root, angle, length, width, seed, lit=(-0.8, 0.5), depth=4, spread=0.75, twist=0.35, bark=True, out=None, c=INK):
    """A gnarled limb and its boughs, cut black: each limb bends at a few knots, throws
    off smaller boughs, tapers; the lit side gets slivers and the bark long cuts.
    angle in radians (0 right, -pi/2 up). Returns the limbs' paths in `out`."""
    r = random.Random(seed)
    segs = 3 + (1 if depth > 2 else 0)
    pts = [np.array(root, float)]
    a = angle
    for i in range(segs):
        a += r.uniform(-twist, twist)
        l = length / segs * r.uniform(0.8, 1.2)
        pts.append(pts[-1] + np.array([math.cos(a), math.sin(a)]) * l)
    path = catmull([tuple(p) for p in pts], 6)
    w_end = width * 0.42 if depth > 1 else 0.6
    rb = ribbon(path, width, lambda t: (1 - t) + t * (w_end / width) if t < 0.92 else ((1 - t) / 0.08) * (w_end / width) + 0.02, wob=width * 0.06, seed=seed)
    if rb is None:
        return
    b.poly(rb, c)
    if out is not None:
        out.append((path, width))
    if depth > 1:
        nk = 2 if depth > 2 else r.randint(1, 3)
        for k in range(nk):
            j = r.randint(1, segs - 1) if k else segs - 1
            base = pts[j]
            side = 1 if (k + seed) % 2 else -1
            na = a + side * spread * r.uniform(0.6, 1.2) if k else a + r.uniform(-0.3, 0.3)
            gnarl(b, tuple(base), na, length * r.uniform(0.5, 0.72), width * r.uniform(0.45, 0.62), seed * 7 + k + 1, lit, depth - 1, spread, twist, bark, out, c)
    if width > 2.2:
        b.polys(rim(rb, lit, min(3.2, width * 0.28), max(0.5, width * 0.08), seed=seed + 300, run=(6, 30), gap=(2, 9), step=0.7), BONE)
    if bark and width > 7:
        P = resample(path, 2.0)
        n = len(P)
        L = np.asarray(lit, float)
        for k in range(int(n / 9) + 1):
            i = r.randint(0, max(0, n - 6))
            j = min(n - 1, i + r.randint(4, 14))
            d = P[j] - P[i]
            nr = np.array([-d[1], d[0]]) / (np.hypot(*d) + 1e-9)
            if nr @ L > 0:
                nr = -nr
            wloc = width * (1 - i / n * 0.55)
            off = nr * wloc * r.uniform(0.05, 0.35)
            b.poly(ribbon([tuple(P[i] + off), tuple((P[i] + P[j]) / 2 + off * 1.1), tuple(P[j] + off)], r.uniform(0.9, 1.8), knife, seed=seed + 500 + k), BONE)


# ------------------------------------------------------------------------ fire
def flame(b, base, h, w, lean=0.0, seed=0, rimmed=True, heart=True):
    """A tongue of fire: red with a bone heart and a black rim, licking up along a
    bent path to a point. base (x, y), h tall, w wide at the root."""
    r = random.Random(seed)
    x, y = base
    wig = r.uniform(-0.18, 0.18) * h
    path = [(x, y), (x + lean * 0.25 * h + wig * 0.6, y - 0.3 * h), (x + lean * 0.6 * h - wig, y - 0.62 * h), (x + lean * h + wig * 0.5, y - h)]
    prof = lambda t: (1 - t) ** 0.85 * (1 if t > 0.08 else 0.75 + 3 * t)
    if rimmed:
        b.poly(ribbon(path, w * 1.45, prof, seed=seed), INK)
    b.poly(ribbon(path, w, prof, seed=seed), RED)
    if heart:
        hp = [path[0], ((path[0][0] + path[1][0]) / 2, (path[0][1] + path[1][1]) / 2), path[1], ((path[1][0] + path[2][0]) / 2, (path[1][1] + path[2][1]) / 2)]
        b.poly(ribbon(hp, w * 0.42, lambda t: (1 - t) ** 0.7 * (1 if t > 0.1 else 0.5 + 5 * t), seed=seed + 1), BONE)


def fire(b, x0, x1, base, hmax, seed, n=None, lean=0.0, w=(10, 22)):
    """A row of flames from x0 to x1, the tallest in the middle, uneven."""
    r = random.Random(seed)
    n = n or max(3, int((x1 - x0) / 16))
    tongues = []
    for j in range(n):
        x = lerp(x0, x1, (j + r.uniform(0.2, 0.8)) / n)
        mid = 1 - abs((x - (x0 + x1) / 2) / ((x1 - x0) / 2 + 1e-6)) ** 1.6
        h = hmax * (0.3 + 0.7 * mid) * r.uniform(0.55, 1.1)
        tongues.append((h, x))
    # tall ones first so the short ones' rims cut into them
    for h, x in sorted(tongues, reverse=True):
        flame(b, (x, base + r.uniform(-3, 3)), h, r.uniform(*w) * (0.6 + 0.4 * h / hmax), lean + r.uniform(-0.25, 0.25), seed=seed * 31 + int(x))


# ------------------------------------------------------------------------ the crown
# The King's crown: black iron, five uneven points (the middle one tallest, one bent),
# a heavy band with rivets, the Starstone set in front. Drawn about its band's middle
# (0, 0), 1 = 60 units wide.
CROWN_BAND = [(-30, 6), (-31, -7), (31, -8), (30, 5)]
CROWN_PTS = [(-30, -7), (-33, -30), (-22, -12), (-14, -36), (-6, -12), (0, -46), (7, -12), (15, -34), (21, -11), (32, -26), (31, -8)]


def crown(b, at, s=1.0, turn=0.0, seed=33, stone=True, lit=(0.7, 0.6), socket=True, broken=False):
    """The crown printed at `at` (its band's middle), scale s, turned (radians)."""
    r = random.Random(seed)
    ca, sa = math.cos(turn), math.sin(turn)
    T = lambda p: (at[0] + (p[0] * ca - p[1] * sa) * s, at[1] + (p[0] * sa + p[1] * ca) * s)
    # five iron spikes, uneven, the third tallest, the fourth bent back
    spikes = [(-31, -8, -36, -31), (-17, -11, -16, -37), (-2, -12, 1, -50), (13, -11, 19, -35), (27, -9, 35, -25)]
    body = [(-31, 8), (-32, -8)]
    for k, (rx, ry, tx, ty) in enumerate(spikes):
        if broken and k == 3:
            body += [(rx - 5, ry), (rx - 1, ry - 7), (rx + 3, ry - 4), (rx + 5, ry)]
            continue
        body += [(rx - 5.5, ry), (lerp(rx, tx, 0.55) - 2.2, lerp(ry, ty, 0.55)), (tx, ty), (lerp(rx, tx, 0.5) + 2.6, lerp(ry, ty, 0.5)), (rx + 5.5, ry - 0.5)]
    body += [(31, -9), (32, 6), (20, 10), (4, 9), (-12, 11)]
    b.poly([T(p) for p in rough(body, 0.3, seed, 1.6)], INK)
    # the band's top edge and its lower lip catch the light: two long broken cuts
    for y0, w in ((-6.5, 1.7), (6.0, 1.3)):
        b.poly(ribbon([T((-28, y0 + 0.5)), T((-9, y0 - 0.5)), T((-5, y0 - 0.2))], w * s, lambda t: v_cut(t, 0.3, 0.5), seed=seed + int(y0)), BONE)
        b.poly(ribbon([T((6, y0 - 0.2)), T((18, y0 + 0.3)), T((28, y0 - 0.6))], w * s, lambda t: v_cut(t, 0.6, 0.5), seed=seed + 3 + int(y0)), BONE)
    # each spike: a sliver up its lit side, from the root to near the point
    for k, (rx, ry, tx, ty) in enumerate(spikes):
        if broken and k == 3:
            continue
        b.poly(ribbon([T((rx + 2.4, ry - 1)), T((lerp(rx, tx, 0.5) + 1.6, lerp(ry, ty, 0.5))), T((lerp(rx, tx, 0.86) + 0.4, lerp(ry, ty, 0.86)))],
                      1.8 * s, lambda t: knife(1 - t) * 0.9 + 0.1, seed=seed + 40 + k), BONE)
    # hammer nicks on the band
    for k, x in enumerate((-23, -15, 14, 24)):
        x += r.uniform(-1.5, 1.5)
        b.poly(ribbon([T((x - 1.6, 1.5)), T((x + 1.4, -1))], 1.3 * s, v_cut, seed=seed + 60 + k), BONE)
    # the setting: four black claws round the stone, the stone a red chip with a glint
    b.poly([T(p) for p in [(-10.5, 1), (-3, -11), (4, -12), (10.5, -1), (5, 11), (-4, 11)]], INK)
    b.poly(ribbon([T((-9.5, 2)), T((-6, -5)), T((-2.5, -9.5)), T((3.5, -10.5))], 1.7 * s, lambda t: v_cut(t, 0.4, 0.5), seed=seed + 70), BONE)
    b.poly(ribbon([T((9.5, 0)), T((7, 5.5)), T((4, 9.5))], 1.3 * s, lambda t: v_cut(t, 0.5, 0.6), seed=seed + 71), BONE)
    if stone:
        b.poly([T(p) for p in [(-6, 0.5), (-2, -6), (3, -6.5), (6.4, -0.8), (3, 6), (-2.6, 6)]], RED)
        b.poly(ribbon([T((-3.6, -1.5)), T((-0.6, -4.6)), T((2.4, -4.6))], 1.3 * s, knife), BONE)
        b.poly([T(p) for p in [(6.4, -0.8), (3, 6), (-2.6, 6), (0.5, 2.5)]], INK)
    if stone:
        for p in [(-7, -5.5), (7.5, -6.5), (7, 6), (-6.5, 6.5)]:
            b.poly([T((p[0] - 1.6, p[1])), T((p[0], p[1] - 2.4)), T((p[0] + 1.6, p[1])), T((p[0], p[1] + 2.4))], INK)


# ------------------------------------------------------------------------ the crow
CROW_WINGS = [  # (elevation of each wing in radians, its length): up, level, down, beat-back
    (0.62, 0.95), (0.1, 1.0), (-0.5, 0.9), (0.3, 0.86)]


def crow_spread(b, at, s, k, seed=0, eye=True, turn=0.0, flip=False):
    """A crow in the sky as it is seen from under it: head forward, wings spread with
    the fingered tips that tell a crow, the wedge tail. 1 = about 70 units span.
    k: 0 wings up, 1 level, 2 down, 3 half beat."""
    r = random.Random(seed)
    fx = -1 if flip else 1
    ca, sa = math.cos(turn), math.sin(turn)
    T = lambda p: (at[0] + (p[0] * fx * ca - p[1] * sa) * s, at[1] + (p[0] * fx * sa + p[1] * ca) * s)
    e, L = CROW_WINGS[k]
    L *= 42
    for side in (-1, 1):
        ee = e * (1.0 if side > 0 else 0.92)
        ll = L * (1.0 if side > 0 else 0.9)
        sh = (side * 3.5, -3)
        d = (side * math.cos(ee), -math.sin(ee))
        nrm = (-d[1] * side, d[0] * side)   # toward the tail side of the wing
        P = lambda u, v: (sh[0] + d[0] * u * ll + nrm[0] * v, sh[1] + d[1] * u * ll + nrm[1] * v)
        lead = [P(0, -2), P(0.38, -4.5), P(0.62, -2.5), P(0.86, -1.0), P(1.0, 1.2)]
        fingers = []
        for j in range(5):
            u0 = 0.98 - j * 0.075
            fingers += [P(u0 + 0.04, 1.0 + j * 1.5), P(u0 - 0.05, 4.0 + j * 1.1)]
        trail = [P(0.6, 9.5), P(0.36, 11.5), P(0.1, 11)]
        wing = lead + fingers + trail
        b.poly([T(p) for p in wing], INK)
        # the coverts lit along the leading edge
        b.poly(ribbon([T(P(0.08, -1.2)), T(P(0.38, -3.0)), T(P(0.6, -1.4))], 1.5 * s, lambda t: v_cut(t, 0.4, 0.6), seed=seed + side), BONE)
        for j in range(2):
            b.poly(ribbon([T(P(0.3 + j * 0.14, 2.0)), T(P(0.42 + j * 0.16, 8.0 + j))], 1.1 * s, knife, seed=seed + 5 + j * side), BONE)
    body = [(0, -15), (2.6, -11), (4.2, -4), (4.0, 6), (2.4, 12), (-2.4, 12), (-4.0, 6), (-4.2, -4), (-2.6, -11)]
    beak = [(-1.4, -14), (0, -20), (1.4, -14)]
    tail = [(-2.6, 10), (-6.5, 21), (-1.5, 23.5), (1.5, 23.5), (6.5, 21), (2.6, 10)]
    for p in (tail, body, beak):
        b.poly([T(q) for q in p], INK)
    b.poly(ribbon([T((-1.5, -12)), T((-2.6, -4)), T((-2.2, 4))], 1.2 * s, knife, seed=seed + 9), BONE)
    if eye:
        b.dot(*T((1.8, -11.5)), 0.9 * s, RED)


def crow(b, at, s=1.0, pose='perch', flip=False, seed=0, eye=True, turn=0.0):
    """A crow cut black, its head and back lit by slivers, its eye a red point (the
    Starstone's eye). 1 = about 60 units from beak to tail. Poses: perch, peck, tug,
    fly0..fly3, caw."""
    r = random.Random(seed)
    fx = -1 if flip else 1
    ca, sa = math.cos(turn), math.sin(turn)
    T = lambda p: (at[0] + (p[0] * fx * ca - p[1] * sa) * s, at[1] + (p[0] * fx * sa + p[1] * ca) * s)
    if pose.startswith('fly'):
        crow_spread(b, at, s, int(pose[3]), seed, eye, turn, flip)
        return
    if pose.startswith('side'):
        k = int(pose[4])
        # wings: up, level, down, swept
        wy = [-34, -8, 22, 6][k]
        wx = [6, 2, 0, -6][k]
        body = [(-30, 2), (-20, -3), (-6, -6), (8, -7), (16, -9), (22, -8), (30, -5), (22, -3), (16, 0), (6, 4), (-8, 5), (-20, 5)]
        tail = [(-18, 0), (-34, -5), (-38, 1), (-36, 7), (-18, 5)]
        wing1 = [(-6, -4), (wx - 2, wy - 2), (wx + 6, wy - 4), (wx + 14, wy * 0.9 - 2), (wx + 18, wy * 0.6), (10, -3)]
        wing2 = [(-4, -2), (wx - 14, wy * 0.8), (wx - 8, wy * 0.85 + 3), (wx - 2, wy * 0.6 + 4), (6, -1)]
        for p in (wing2, tail, body, wing1):
            b.poly([T(q) for q in p], INK)
        # feather cuts on the near wing
        for j in range(4):
            t = 0.25 + j * 0.18
            a0 = (lerp(-6, 10, t), lerp(-4, -3, t))
            a1 = (lerp(wx - 2, wx + 18, t), lerp(wy - 2, wy * 0.6, t))
            if abs(wy) > 4:
                b.poly(ribbon([T(a0), T((lerp(a0[0], a1[0], 0.8), lerp(a0[1], a1[1], 0.8)))], 1.3 * s, knife, seed=seed + j), BONE)
        b.poly(ribbon([T((20, -8)), T((4, -7)), T((-14, -3))], 1.3 * s, knife, seed=seed + 9), BONE)
        if eye:
            b.dot(*T((21, -6.5)), 1.0 * s, RED)
        return
    # standing poses
    if pose == 'perch':
        head = [(10, -30), (16, -36), (24, -37), (30, -33), (42, -31), (31, -27), (26, -24)]
        beak_open = False
    elif pose == 'caw':
        head = [(10, -30), (15, -38), (23, -41), (29, -38), (41, -44), (31, -35), (42, -30), (28, -28), (24, -24)]
        beak_open = True
    elif pose == 'peck':
        head = [(14, -20), (22, -18), (28, -12), (32, -4), (40, 8), (30, 0), (24, -4), (18, -8)]
        beak_open = False
    else:  # tug: head thrown back, pulling
        head = [(6, -28), (8, -38), (15, -42), (22, -39), (34, -46), (24, -34), (20, -27)]
        beak_open = False
    body = [(-36, 6), (-20, -10), (-4, -22), (10, -30)] + head + [(26, -16), (22, -2), (12, 8), (-2, 12), (-18, 12)]
    b.poly([T(p) for p in rough(body, 0.3, seed, 1.5)], INK)
    # the tail and the legs
    b.poly([T(p) for p in [(-20, 2), (-48, 18), (-50, 24), (-44, 22), (-16, 10)]], INK)
    b.poly(ribbon([T((4, 10)), T((2, 20)), T((4, 24))], 2.0 * s, lambda t: 1.0), INK)
    b.poly(ribbon([T((12, 8)), T((12, 20)), T((15, 24))], 2.0 * s, lambda t: 1.0), INK)
    for x in (4, 15):
        b.poly(ribbon([T((x - 4, 24)), T((x + 5, 24.5))], 1.6 * s, lambda t: 1.0), INK)
    # slivers: the crown of the head, the back, three wing feathers, the hackles
    hd = head
    b.poly(ribbon([T(hd[1]), T(hd[2]), T(hd[3])], 1.5 * s, lambda t: v_cut(t, 0.4, 0.6), seed=seed + 1), BONE)
    b.poly(ribbon([T((-28, 2)), T((-12, -10)), T((4, -20))], 1.8 * s, knife if True else None, seed=seed + 2), BONE)
    for j in range(3):
        y0 = -6 + j * 5
        b.poly(ribbon([T((10 - j * 3, y0)), T((-6 - j * 4, y0 + 6)), T((-20 - j * 5, y0 + 11))], 1.3 * s, knife, seed=seed + 3 + j), BONE)
    for j in range(3):
        b.poly(ribbon([T((20 + j * 1.5, -24 + j * 4)), T((15 + j, -16 + j * 4))], 0.9 * s, knife, seed=seed + 8 + j), BONE)
    if eye:
        e = {'perch': (24, -32), 'caw': (24, -36), 'peck': (24, -10), 'tug': (17, -36)}[pose]
        b.dot(*T(e), 1.3 * s, RED)


# ------------------------------------------------------------------------ skies
# Each plate cuts its light its own way: gouged cloud strokes that follow the wind
# (wind_sky), U-gouge clearings with the chatter left in them (gouge_sky), cuts
# radiating from the light (radiate), or a bank of night left black with knife flecks
# (flecks). Each lays bone where it cuts, inside `region` (a mask) if given.

def field_flow(F, base=0.0, eps=2.0):
    """The way along the contours of a field F(x, y), turned to run with `base`."""
    def flow(x, y):
        fx = (F(x + eps, y) - F(x - eps, y)) / (2 * eps)
        fy = (F(x, y + eps) - F(x, y - eps)) / (2 * eps)
        tx, ty = -fy, fx
        if tx * math.cos(base) + ty * math.sin(base) < 0:
            tx, ty = -tx, -ty
        return math.atan2(ty, tx)
    return flow


def wind_sky(b, region, light, flow, seed, spacing=7.0, length=(90, 260), box=(0, 0, W, H), step=3.0, breaks=0.5, wob=0.5):
    """Cloud cut with the wind: long gouges traced along flow(x, y) (radians), each as
    wide as light x the spacing, black standing between them."""
    r = random.Random(seed)
    x0, y0, w, h = box
    curves = []
    yy = y0 - spacing * 2
    while yy < y0 + h + spacing * 2:
        xx = x0 - 260 + r.uniform(0, spacing * 4)
        while xx < x0 + w + 60:
            px, py = xx + r.uniform(-spacing, spacing), yy + r.uniform(-spacing * 0.4, spacing * 0.4)
            ln = r.uniform(*length)
            pts = [(px, py)]
            a0 = None
            for _ in range(int(ln / step)):
                a = flow(px, py)
                if a0 is None:
                    a0 = a
                elif abs((a - a0 + math.pi) % (2 * math.pi) - math.pi) > 0.7:
                    break           # the gouge stops before it curls back on itself
                px += math.cos(a) * step
                py += math.sin(a) * step
                pts.append((px, py))
            if len(pts) > 4:
                curves.append(pts)
            xx += ln * r.uniform(0.5, 0.85)
        yy += spacing * r.uniform(0.8, 1.2)
    cuts = family(curves, lambda x, y: light(x, y) * spacing, 1.0, least=0.7, breaks=breaks, seed=seed + 1, tip=22, vary=0.25,
                  wob=wob, min_len=12, hi=99.0)
    L = b.layer()
    L.polys(cuts)
    L.put(BONE, region)


def gouge_sky(b, region, light, seed, box=(0, 0, W, H), row=9.0, width=(7, 13), length=(30, 110), angle=None, chat=1.0):
    """U-gouge clearings: short broad strokes with round ends, many and wide where the
    light is, few where it is not; the ridges the gouge left standing in them as chatter."""
    r = random.Random(seed)
    angle = angle or (lambda x, y: 0.0)
    x0, y0, w, h = box
    L = b.layer()
    y = y0 - row
    ends = lambda t: min(1.0, t / 0.07) ** 0.45 * min(1.0, (1 - t) / 0.45) ** 0.7
    while y < y0 + h + row:
        x = x0 - 80 + r.uniform(0, 50)
        while x < x0 + w + 60:
            ln = r.uniform(*length)
            lt = light(x + ln / 2, y)
            if r.random() < clamp(lt * 1.5 - 0.12):
                a = angle(x, y) + r.uniform(-0.1, 0.1)
                wd = r.uniform(*width) * clamp(0.3 + lt * 0.9)
                p1 = (x + math.cos(a) * ln, y + math.sin(a) * ln)
                q = ribbon(bend((x, y), p1, r.uniform(-3, 3), 10), wd, ends, seed=r.randint(0, 99999))
                if q:
                    L.poly(q)
            x += ln * r.uniform(0.7, 1.05)
        y += row * r.uniform(0.75, 1.15)
    L.put(BONE, region)
    if chat:
        n = int(w * h / 700.0 * chat)
        bone = b.index_mask(BONE)
        test = lambda x, y: 0.3 < light(x, y) < 0.97 and _at(bone, b, x, y)
        C = b.layer()
        C.polys(chatter([(x0, y0), (x0 + w, y0), (x0 + w, y0 + h), (x0, y0 + h)], lambda x, y: angle(x, y), n, (5, 14), (0.8, 1.9), seed + 7, test=test))
        C.put(INK, region)


def _at(mask, b, x, y):
    X, Y = int((x - b.box[0]) * b.S), int((y - b.box[1]) * b.S)
    if 0 <= X < mask.size[0] and 0 <= Y < mask.size[1]:
        return mask.getpixel((X, Y)) > 127
    return False


def radiate(b, region, c, light, seed, n=240, r0=18.0, r1=1500.0, breaks=0.35, step=5.0):
    """Cuts radiating from the light at c, each as wide as light x the gap between rays."""
    r = random.Random(seed)
    curves = []
    for k in range(n):
        a = 2 * math.pi * k / n + r.uniform(-0.35, 0.35) * math.pi / n
        st = r0 * (1 + (k % 4) * 0.7) * r.uniform(0.8, 1.3)
        curves.append([(c[0] + math.cos(a) * rr, c[1] + math.sin(a) * rr) for rr in np.arange(st, r1, step)])
    gap = lambda x, y: 2 * math.pi * math.hypot(x - c[0], y - c[1]) / n
    cuts = family(curves, lambda x, y: light(x, y) * gap(x, y), 1.0, least=0.6, breaks=breaks, seed=seed + 1, tip=24, vary=0.2, hi=99.0)
    L = b.layer()
    L.polys(cuts)
    L.put(BONE, region)


def flecks(b, region, seed, n, box=(0, 0, W, H), test=None):
    """Night left black: a few knife flecks and a star or two."""
    r = random.Random(seed)
    L = b.layer()
    x0, y0, w, h = box
    for k in range(n):
        x, y = r.uniform(x0, x0 + w), r.uniform(y0, y0 + h)
        if test and not test(x, y):
            continue
        a = r.uniform(-0.5, 0.5) + (math.pi / 2 if r.random() < 0.2 else 0)
        l = r.uniform(2, 9)
        L.poly(ribbon([(x - math.cos(a) * l, y - math.sin(a) * l), (x + math.cos(a) * l, y + math.sin(a) * l)], r.uniform(0.7, 1.6), v_cut, seed=k))
    L.put(BONE, region)
