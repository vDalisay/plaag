from kit import *
from rats import paw, MOTIFS as RATS
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


# ------------------------------------------------------------------ the dead
@motif
def skull():
    reseed(21)
    cran = S((20, 40), (24, 20), (40, 8), (60, 8), (77, 20), (81, 40), (78, 54), (74, 60), (74, 68), (68, 72), (66, 78), (34, 78), (32, 72), (26, 68), (26, 60), (21, 54))
    jaw = S((33, 76), (34, 92), (44, 98), (56, 98), (66, 92), (67, 76), (58, 82), (42, 82))
    e = S((30, 46), (36, 38), (45, 41), (46, 51), (40, 58), (32, 56))
    nose = S((50, 56), (55, 66), (51, 69), (50, 67), (49, 69), (45, 66))
    teeth = U(*[P_((36 + i * 4.8, 72), (36.4 + i * 4.8, 82 + (1.6 if 0 < i < 5 else 0)), (37.6 + i * 4.8, 82), (37.4 + i * 4.8, 72)) for i in range(6)])
    shade = lambda x, y: 1 if x > 62 + (y - 40) * .05 else 0
    L = flesh(U(cran, jaw), 2.8, shade, 1.7, 3.4, 35, U(e, flip(e), nose, teeth, G((34, 77.5, 66, 77.5, 1.8, 2), (28, 34, 44, 33, 2, -2), (56, 33, 72, 34, 2, -2), (27, 60, 38, 66, 2, -1), (73, 60, 62, 66, 2, 1), (54, 10, 58, 22, 1.2, 2), (58, 22, 55, 28, 1.1))))
    return L + [('b', U(ell(37, 49, 1.8), ell(61, 49, 1.8)))]


@motif
def bone():
    reseed(22)
    sh = U(taper([(22, 22), (50, 50), (78, 78)], 13, 13, mid=9), ell(14, 22, 9.5), ell(24, 13, 9), ell(86, 79, 9.5), ell(77, 88, 9))
    shade = lambda x, y: 1 if y > x + 1 else 0
    return flesh(sh, 2.8, shade, 1.5, 3.6, 20, G((12, 18, 20, 20, 1.2), (80, 80, 88, 84, 1.2)))


@motif
def ribs():
    reseed(23)
    g = [taper([(50, 8), (49, 40), (51, 70), (50, 96)], 9, 6)]
    for i in range(6):
        y = 18 + i * 10.5
        w = [26, 33, 37, 37, 33, 25][i]
        g.append(taper([(52, y), (50 + w * .62, y - 5), (50 + w, y + 6), (50 + w * .84, y + 17), (50 + w * .46, y + 18)], 6.4, 2.6))
    r = U(*g)
    r = U(r, flip(r))
    v = U(*[G((46, 14 + i * 9, 54, 14 + i * 9, 1.4)) for i in range(9)])
    return [('k', r.buffer(1.2)), ('b', r.buffer(-.9)), ('k', U(v, hatch(r.buffer(-.9), 50, 3.4, 1.3, 0, lambda x, y: 1 if x > 64 else 0)))]


@motif
def corpse():
    """A shrouded body on its back, feet to the right."""
    reseed(24)
    sh = S((4, 58), (4, 47), (12, 41), (21, 43), (28, 50), (40, 44), (56, 45), (72, 51), (84, 49), (88, 41, 'c'), (92, 38), (96, 42), (97, 60), (92, 66), (70, 69), (40, 70), (18, 68))
    lin = G((24, 52, 22, 64, 2), (36, 48, 34, 68, 2, -1.5), (50, 46, 50, 69, 2, -1.5), (64, 49, 66, 69, 2, -1), (78, 52, 80, 67, 2, -1), (8, 52, 18, 50, 1.6, -1.4), (9, 58, 17, 58, 1.4))
    face = G((8, 49.5, 12, 49.5, 1.6, 1), (14, 49, 17.5, 48.5, 1.4, 1), (9, 56, 15, 56, 1.6, -1.2))
    shade = lambda x, y: 1 if y > 58 else 0
    L = flesh(sh, 2.6, shade, 1.5, 3.2, 24, U(lin, face))
    bubo = U(ell(44, 54, 3.2), ell(59, 56, 2.6), ell(26, 57, 2.2))
    return L + [('r', bubo)]


@motif
def coffin():
    reseed(25)
    sh = P_((34, 4), (66, 4), (80, 30), (68, 97), (32, 97), (20, 30))
    cross = U(P_((46, 18), (54, 18), (54, 74), (46, 74)), P_((32, 32), (68, 32), (68, 40), (32, 40)))
    nails = U(*[ell(x, y, 1.6) for x, y in [(37, 9), (63, 9), (25, 30), (75, 30), (36, 92), (64, 92)]])
    cuts = hatch(sh.buffer(-5).difference(cross.buffer(3.4)), 88, 7.2, 1.7, 0, None, .6, .92)
    return [('k', sh), ('b', U(cross, nails, cuts))]


@motif
def cross():
    reseed(26)
    sh = U(P_((44, 4), (56, 5), (55, 92), (45, 92)), P_((20, 26), (80, 24), (80, 36), (20, 38)))
    mound = S((8, 96), (20, 84), (40, 78), (60, 78), (82, 85), (94, 97))
    cuts = U(G((47.5, 8, 47, 24, 1.8), (47, 40, 47.4, 60, 1.8), (48, 64, 48, 78, 1.6), (24, 30, 42, 29, 1.8), (58, 28.4, 76, 28, 1.6)), hatch(mound.buffer(-3), 8, 4, 1.5, 0, lambda x, y: 1 if y < 93 else 0, 1.5))
    return [('k', U(sh, mound)), ('b', cuts)]


@motif
def skeleton():
    """A dancing skeleton, one knee up, arm raised."""
    reseed(27)
    s = []
    w = 3.4
    s += [taper([(50, 34), (49, 46), (50, 58)], 4, 4)]
    for i in range(4):
        y = 37 + i * 4.6
        r = taper([(50, y), (57, y - 1.5), (60 - i * .6, y + 3)], 2.6, 1.6)
        s += [r, flip(r)]
    s += [S((42, 58), (50, 56), (58, 58), (57, 64), (50, 67), (43, 64))]
    s += [taper([(42, 35), (32, 28), (26, 20)], w, w), taper([(26, 20), (28, 10), (33, 3)], w, w - .6), taper([(58, 35), (68, 42), (74, 36)], w, w), taper([(74, 36), (82, 44), (88, 42)], w, w - .6)]
    s += [taper([(45, 63), (36, 72), (40, 80)], w + .6, w), taper([(40, 80), (38, 90), (36, 97)], w, w - .4), taper([(56, 63), (70, 66), (74, 72)], w + .6, w), taper([(74, 72), (68, 80), (70, 88)], w, w - .4)]
    s += [ell(26, 20, 2.8), ell(74, 36, 2.8), ell(39, 79, 3), ell(74, 71, 3), taper([(36, 97), (44, 98)], 3.4, 1.6), taper([(70, 88), (78, 87)], 3.4, 1.6), taper([(36, 33.5), (64, 33.5)], 2.6, 2.6)]
    for dx, dy in [(-2, -4), (1, -5), (4, -3)]:
        s += [taper([(33, 3), (33 + dx, 3 + dy)], 1.6, .5), taper([(88, 42), (88 + 4, 42 + dx)], 1.6, .5)]
    sk = ML(skull(), .24, .24, 0, 0, -31, (50, 50))
    b = U(*s)
    return [('k', b.buffer(1.5)), ('b', b)] + [('k', rim(sk, 1.1))] + sk


@motif
def shroudman():
    """A townsperson struck down: arms thrown up, head back."""
    reseed(28)
    sh = S((40, 98, 'c'), (36, 78), (34, 60), (30, 46), (22, 34), (14, 18), (18, 14), (28, 28), (38, 38), (44, 38), (42, 32), (40, 24), (45, 14), (55, 13), (61, 22), (58, 34), (58, 38), (64, 36), (74, 24), (82, 12), (87, 15), (80, 32), (70, 48), (66, 62), (66, 80), (70, 98, 'c'))
    cuts = G((40, 48, 46, 94, 2.2, 2), (48, 46, 50, 94, 2.2, 1), (58, 50, 56, 92, 1.8, -1), (36, 62, 41, 92, 1.8), (45, 20, 55, 20, 1.4, -1), (20, 22, 30, 36, 1.6), (44, 26, 49, 25, 1.8, .6), (52, 25, 56, 25, 1.6, .6), (49, 30, 53, 30, 2.4))
    return [('k', sh), ('b', cuts)]


# ------------------------------------------------------------------ contagion
@motif
def flea():
    reseed(31)
    body = S((18, 48), (24, 34), (40, 24), (58, 24), (74, 34), (82, 50), (78, 64), (62, 72), (44, 70), (28, 62))
    head = S((22, 46), (12, 44), (6, 52), (8, 62), (16, 64), (26, 60))
    beak = taper([(10, 60), (10, 72), (14, 80)], 3.4, .6)
    legs = U(taper([(32, 64), (22, 76), (30, 88), (22, 96)], 5, 1.4), taper([(46, 68), (42, 82), (52, 88), (48, 98)], 5, 1.4),
             taper([(60, 66), (78, 70), (92, 50), (94, 36)], 10, 4), taper([(94, 36), (99, 56), (96, 80), (104, 88)], 4.4, 1.4))
    hairs = G((52, 25, 62, 14, 1.4, -1), (64, 28, 75, 18, 1.4, -1), (74, 35, 86, 28, 1.4, -1), (40, 25, 46, 14, 1.4, -1))
    cuts = []
    for i in range(6):
        x = 31 + i * 8.4
        cuts.append((x, 30 + abs(i - 2) * .6, x - 4 + i * 1.4, 60 + (2 if i in (2, 3) else 0), 2.6 - i * .15, 5.5))
    return [('k', U(body, head, beak, legs, hairs)), ('b', U(G(*cuts).intersection(body.buffer(-2.4)), ell(13, 53, 2), G((70, 67, 86, 56, 2, 2), (95, 42, 98, 60, 1.3))))]


@motif
def bubo():
    """A swollen lump, split and running."""
    reseed(32)
    lump = S((10, 72), (14, 48), (28, 28), (50, 20), (72, 28), (87, 48), (90, 72), (78, 86), (50, 91), (22, 86))
    core = S((32, 56), (38, 44), (50, 40), (62, 44), (68, 56), (62, 66), (50, 69), (38, 66))
    run = U(S((44, 60), (56, 60), (55, 78), (57, 88), (51, 94), (45, 88), (47, 78)), S((60, 58), (66, 60), (65, 72), (67, 78), (63, 82), (59, 78), (61, 70)))
    ring = []
    for i in range(26):
        a = 2 * math.pi * i / 26 + R.uniform(-.06, .06)
        c, s = math.cos(a), math.sin(a) * .82
        ring.append((50 + c * 22, 56 + s * 19, 50 + c * 35 * R.uniform(.9, 1.04), 55 + s * 36 * R.uniform(.9, 1.0), 2.5))
    spl = U(*[S((50 + 46 * math.cos(a), 52 + 46 * math.sin(a) * .9), (50 + 40 * math.cos(a + .06), 52 + 40 * math.sin(a + .06) * .9), (50 + 52 * math.cos(a + .03), 50 + 52 * math.sin(a + .03) * .92)) for a in (-2.5, -1.95, -1.4, -.8, -.35)])
    return [('k', U(lump, spl)), ('b', G(*ring).intersection(lump.buffer(-2))), ('b', core.buffer(2.2)), ('r', U(core, run)), ('k', run.buffer(1.2).difference(run).difference(core)), ('b', G((40, 50, 48, 44.5, 2.4, -1.5), (46.5, 66, 47.5, 82, 1.5)))]


@motif
def cloud():
    """A rolling bank of bad air."""
    reseed(33)
    sh = U(ell(24, 58, 19), ell(44, 42, 23), ell(68, 48, 21), ell(80, 64, 16), ell(52, 66, 24, 16), ell(30, 70, 18, 11), ell(66, 72, 18, 10))
    cur = []
    for cx, cy, r, a0 in [(44, 44, 16, -2.9), (70, 50, 13, -2.6), (24, 60, 12, -2.8), (80, 66, 9, -2.4), (52, 68, 11, -2.8)]:
        for k in (1.0, .66, .34):
            rr = r * k
            pts = [(cx + rr * math.cos(a0 + t), cy + rr * math.sin(a0 + t)) for t in np.linspace(0, 2.9 - (1 - k), 9)]
            cur.append(taper(pts, 2.6 * (.5 + k * .5), .5, 4, 2.8))
    return [('k', sh), ('b', U(*cur).intersection(sh.buffer(-2.2)))]


@motif
def wisp():
    """A curl of breath."""
    reseed(34)
    a = taper([(4, 62), (26, 58), (52, 66), (76, 58), (90, 42), (84, 26), (68, 26), (64, 38), (74, 44)], 4, 1.4, 10, 9)
    b = taper([(8, 80), (34, 76), (60, 82), (82, 76)], 2, .6, 10, 6)
    c = taper([(2, 44), (22, 40), (40, 44), (54, 34), (50, 20), (36, 20), (34, 30), (42, 34)], 3, 1.2, 10, 7)
    g = U(a, b, c)
    return [('k', g), ('b', U(taper([(16, 61), (40, 62), (64, 62)], .6, .5, 10, 2), taper([(76, 57), (87, 42), (82, 30)], .5, .5, 10, 2), taper([(18, 41.5), (36, 43)], .5, .5, 8, 1.6)))]


@motif
def ring():
    """A shock running outward."""
    reseed(35)
    g = []
    for r, w, n in [(20, 4.6, 9), (33, 5.2, 13), (46, 4.2, 18)]:
        for i in range(n):
            a = 2 * math.pi * (i + (r % 7) * .1) / n
            sp = 2 * math.pi / n * .82
            pts = [(50 + r * math.cos(a + t), 50 + r * math.sin(a + t)) for t in np.linspace(0, sp, 6)]
            g.append(taper(pts, .8, .8, 4, w * R.uniform(.8, 1.1)))
    return [('k', U(*g))]


@motif
def burst():
    reseed(36)
    return [('k', rays(50, 50, 22, 14, 50, 7, .35))]


@motif
def drop():
    sh = S((50, 2, 'c'), (58, 26), (74, 48), (82, 68), (74, 88), (50, 97), (26, 88), (18, 68), (27, 48), (43, 26))
    return [('r', sh), ('b', G((34, 56, 36, 82, 6, -5)))]


@motif
def house():
    """A gabled house, its door open and dark."""
    reseed(37)
    roof = P_((4, 48), (30, 14), (74, 12), (97, 46), (90, 50), (12, 52))
    wall = P_((13, 50), (89, 48), (88, 95), (13, 96))
    ch = P_((70, 2), (81, 2), (82, 26), (70, 24))
    rows = []
    for j, y in enumerate((21, 29, 37, 44)):
        for i in range(12):
            x = 8 + i * 8 + (j % 2) * 4
            rows.append((x, y, x + 5.6, y + .6, 1.9))
    tiles = G(*rows).intersection(roof.buffer(-3))
    win = U(P_((22, 60), (36, 59), (36, 74), (22, 74)), P_((66, 58), (79, 58), (79, 73), (66, 73)))
    bars = U(G((29, 58, 29, 75, 2), (21, 67, 37, 67, 2), (72.5, 57, 72.5, 74, 2), (65, 66, 80, 66, 2)))
    door = S((43, 95, 'c'), (43, 68), (51, 61), (59, 68), (59, 95, 'c'))
    timb = G((16, 54, 16, 93, 2.2), (40, 54, 40, 94, 2), (62, 53, 62, 94, 2), (85, 53, 85, 92, 2), (18, 80, 38, 80, 2), (64, 80, 84, 79, 2), (18, 92, 38, 82, 1.6), (64, 81, 84, 92, 1.6))
    wb = wall.buffer(-2.6)
    return [('k', U(roof, wall, ch)), ('b', tiles), ('b', wb), ('k', U(win, door.buffer(0), timb.buffer(.5))), ('b', win.buffer(-1.6).difference(bars)), ('r', door.buffer(-1.2)), ('b', G((73, 6, 73, 20, 1.8)))]


@motif
def lungs():
    """A blackened pair of lungs."""
    reseed(38)
    lobe = S((54, 34), (62, 26), (74, 28), (86, 44), (93, 66), (92, 86), (82, 92), (68, 88), (58, 80), (56, 62))
    pipe = U(taper([(50, 4), (50, 20), (50, 36)], 9, 8), taper([(50, 34), (58, 42), (66, 48)], 7, 3), taper([(50, 34), (42, 42), (34, 48)], 7, 3))
    br = U(taper([(60, 40), (72, 54), (76, 76)], 3, .8), taper([(70, 51), (82, 60)], 2.2, .6), taper([(74, 62), (66, 72)], 2, .6), taper([(75, 66), (84, 78)], 2, .6))
    cut = U(br, G((64, 32, 74, 32, 1.6, -1), (84, 48, 88, 62, 1.6, -1.4), (62, 80, 72, 86, 1.6, 1)))
    rings_ = G(*[(46, 8 + i * 5, 54, 8 + i * 5, 1.5, -.6) for i in range(5)])
    return [('k', U(lobe, flip(lobe), pipe)), ('b', U(cut, flip(cut), rings_)), ('r', U(ell(86, 70, 3.2), ell(66, 62, 2.6), ell(22, 76, 3.4), ell(32, 60, 2.4), ell(18, 60, 2.2)))]


@motif
def footprints():
    reseed(39)
    g = []
    for i, (x, y) in enumerate([(14, 88), (34, 78), (30, 58), (52, 50), (50, 30), (72, 20)]):
        g.append(M(paw(x, y, 1.25), rot=-52, o=(x, y)))
    ooze = [S((8, 94), (20, 80), (40, 74), (38, 60), (56, 52), (56, 34), (74, 24), (86, 8), (92, 14), (84, 30), (68, 38), (68, 54), (50, 64), (50, 80), (30, 88), (20, 99))]
    return [('r', ooze[0]), ('k', U(*g))]


# ------------------------------------------------------------------ teeth
@motif
def incisors():
    """A rat's two great front teeth under a torn gum."""
    reseed(41)
    gum = S((8, 8, 'c'), (30, 4), (70, 4), (92, 8, 'c'), (90, 26), (80, 33), (68, 29), (60, 36), (50, 30), (40, 36), (32, 29), (20, 33), (10, 26))
    t = P_((22, 24), (20, 48), (24, 76), (33, 96), (46, 93), (48.6, 70), (48.4, 24))
    t = poly(spline([(22, 22, 'c'), (20, 48), (24, 76), (32, 96, 'c'), (46, 92, 'c'), (48.6, 66), (48.4, 22, 'c')]))
    tt = U(t, flip(t))
    L = flesh(tt, 2.8, lambda x, y: 1 if (x > 68 or 40 < x < 50) else 0, 1.6, 4, 88, G((28, 38, 29, 72, 1.6, 1), (35, 36, 36, 60, 1.3)))
    return L + [('k', gum), ('r', gum.buffer(-2.6)), ('b', G((18, 12, 40, 9, 2.2, -1), (48, 9, 64, 9, 1.8, -1), (16, 22, 26, 23, 1.6)))]


@motif
def fang():
    """One long curved fang, its point dripping."""
    sh = S((20, 8, 'c'), (44, 2), (74, 8, 'c'), (76, 30), (70, 54), (56, 78), (38, 96, 'c'), (44, 74), (42, 50), (32, 28))
    L = flesh(sh, 3, lambda x, y: 1 if x > 58 - (y - 30) * .35 else 0, 1.8, 4, 70, G((34, 14, 46, 44, 1.6, 2)))
    d = M(drop()[0][1], .17, .17, 0, -13, 44)
    return L + [('r', d)]


@motif
def maw():
    """An open jaw seen from the front, ringed with teeth."""
    reseed(43)
    out = S((6, 50), (14, 24), (34, 8), (50, 12), (66, 8), (86, 24), (94, 50), (86, 76), (66, 93), (50, 90), (34, 93), (14, 76))
    inn = S((16, 50), (22, 32), (38, 20), (50, 22), (62, 20), (78, 32), (84, 50), (78, 68), (62, 81), (50, 79), (38, 81), (22, 68))
    teeth = []
    line = LineString(list(inn.exterior.coords))
    n = 18
    for i in range(n):
        s = line.length * (i + .5) / n
        p = np.array(line.interpolate(s).coords[0])
        q = np.array(line.interpolate((s + .5) % line.length).coords[0])
        t = (q - p) / np.linalg.norm(q - p)
        c = np.array([50, 50]) - p
        c /= np.linalg.norm(c)
        big = 1.45 if abs(p[0] - 50) < 18 else .95
        l = 13 * big * R.uniform(.9, 1.15)
        teeth.append(P_(tuple(p - t * 5.2 - c * 2), tuple(p + c * l * .55 - t * 4.0), tuple(p + c * l), tuple(p + c * l * .55 + t * 3.6), tuple(p + t * 5.2 - c * 2)))
    T = U(*teeth)
    body = furred(list(out.exterior.coords)[:-1], 4.2, 5, .2)
    throat = ell(50, 50, 15, 11)
    cuts = G(*[(50 + 38 * math.cos(a), 50 + 38 * math.sin(a), 50 + 42.5 * math.cos(a), 50 + 42.5 * math.sin(a), 1.8) for a in np.linspace(0, 6.28, 34)])
    return [('k', body), ('b', cuts), ('r', inn), ('k', throat), ('k', T.buffer(1.4)), ('b', T)]


@motif
def claw_marks():
    reseed(44)
    g = []
    for i in range(4):
        x = 20 + i * 19
        g.append(gouge((x + 12, 4 + (i % 2) * 5), (x - 8, 97 - (i % 2) * 6), 10.5, 4))
    return [('k', U(*g).buffer(1.6)), ('r', U(*g))]


@motif
def wave_tide():
    """A breaking wave of rats."""
    reseed(45)
    body = S((0, 99, 'c'), (2, 66), (10, 42), (26, 22), (48, 12), (68, 16), (82, 28), (88, 42), (84, 50), (74, 44), (64, 40), (54, 44), (49, 56), (54, 72), (70, 86), (100, 92, 'c'), (100, 99, 'c'))
    body = furred(list(body.exterior.coords)[:-1], 4, 5, 1.0, [(.0, .5)])
    cuts = [taper([(8, 94), (9, 68), (20, 44), (38, 28), (58, 22), (74, 30)], 1, .6, 8, 3.4), taper([(18, 95), (18, 72), (28, 52), (42, 38), (58, 32)], 1, .6, 8, 3),
            taper([(30, 96), (29, 78), (36, 60), (45, 48)], 1, .6, 8, 3), taper([(42, 96), (42, 82), (44, 70)], 1, .6, 8, 2.6), taper([(54, 96), (60, 92), (72, 92)], .8, .6, 8, 2.2)]
    L = [('k', body), ('b', U(*cuts).intersection(body.buffer(-1.5)))]
    head = [('k', None)]
    for x, y, s, rot in [(84, 46, .34, 48), (66, 40, .3, 70), (96, 84, .26, 20)]:
        h = ML(RATS['rat_head'](), s, s, rot, x - 50, y - 50, (50, 50))
        L += [('b', rim(h, 1.3).intersection(U(body.buffer(2), rim(h, 1.3))))] + h
    return L


# ------------------------------------------------------------------ the Lead Rat and the street
@motif
def heart():
    reseed(51)
    sh = S((50, 96, 'c'), (28, 76), (10, 52), (12, 30), (28, 20), (43, 24), (50, 34), (58, 24), (73, 20), (88, 31), (89, 52), (72, 76))
    art = U(taper([(44, 30), (40, 16), (46, 4)], 10, 7), taper([(56, 28), (62, 14), (74, 8)], 9, 6), taper([(50, 28), (52, 12)], 7, 5))
    cuts = G((20, 36, 24, 58, 4.6, 5), (32, 30, 34, 46, 2.4, 3), (30, 66, 46, 84, 2.2, 1))
    shade = hatch(sh.buffer(-4), 120, 4, 1.9, 0, lambda x, y: 1 if x > 62 else 0)
    return [('k', U(sh, art)), ('r', sh.buffer(-3.2)), ('k', shade), ('b', U(cuts, G((42, 9, 43, 22, 1.8), (64, 14, 71, 10, 1.6))))]


@motif
def crown():
    reseed(52)
    sh = P_((8, 78), (4, 26), (24, 50), (34, 14), (50, 46), (66, 14), (76, 50), (96, 26), (92, 78))
    base = P_((8, 76), (92, 76), (91, 92), (9, 92))
    tips = U(ell(4, 23, 4.5), ell(34, 10, 5), ell(66, 10, 5), ell(96, 23, 4.5))
    cuts = U(G((13, 46, 16, 72, 2.4), (34, 28, 32, 70, 2.8), (66, 28, 64, 70, 2.2), (50, 56, 50, 72, 2.4), (24, 58, 25, 72, 2), (76, 58, 75, 72, 2)), G((14, 84, 30, 84, 2), (70, 84, 86, 84, 2)))
    gem = P_((50, 78), (56, 84), (50, 90), (44, 84))
    return [('k', U(sh, base, tips)), ('b', cuts), ('b', G((11, 76.5, 89, 76.5, 1.6))), ('b', gem.buffer(1.6)), ('r', U(gem, ell(34, 10, 2.6), ell(66, 10, 2.6)))]


@motif
def eye():
    reseed(53)
    sh = S((2, 52, 'c'), (22, 30), (50, 20), (78, 30), (98, 52, 'c'), (78, 72), (50, 80), (22, 72))
    iris = ell(50, 50, 19, 21)
    lash = G(*[(50 + 44 * math.cos(a), 50 + 30 * math.sin(a), 50 + 58 * math.cos(a), 50 + 46 * math.sin(a), 4) for a in np.linspace(-2.7, -.44, 9)])
    cuts = G(*[(50 + 10 * math.cos(a), 50 + 11 * math.sin(a), 50 + 17 * math.cos(a), 50 + 19 * math.sin(a), 2) for a in np.linspace(0, 6.1, 17)])
    return [('k', U(sh, lash)), ('b', sh.buffer(-5)), ('k', iris), ('r', U(iris.buffer(-2))), ('k', cuts), ('k', ell(50, 50, 7, 13)), ('b', ell(44, 42, 3))]


@motif
def snout():
    """A rat's nose and whiskers, sniffing, facing right."""
    reseed(54)
    head = S((-2, 20, 'c'), (20, 16), (44, 24), (66, 34), (82, 42), (90, 50), (86, 60), (76, 64), (60, 68), (46, 78), (28, 88), (-2, 92, 'c'))
    nose = S((80, 41), (88, 42), (95, 49), (93, 57), (86, 58), (80, 52))
    lt = lambda x, y: max(0, min(1, (58 - y) / 30)) * (1 if x < 70 else 0)
    cuts = fur(head, lambda x, y: 190 + (x - 40) * .5, lt, 6.4, 12, 2.2, 3, 2)
    e = S((24, 40, 'c'), (31, 34), (40, 37), (43, 42, 'c'), (34, 44))
    wh = U(*[taper([(72, 54 + i * 2), (88 + i * 3, 62 + i * 6), (104, 60 + i * 12)], 1.8, .5) for i in range(4)], *[taper([(72, 48), (84, 34 - i * 9), (98, 22 - i * 12)], 1.8, .5) for i in range(3)])
    return [('k', U(head, wh)), ('b', U(cuts.difference(e.buffer(3)), G((58, 64, 80, 60, 1.8, 2)))), ('r', nose), ('k', nose.buffer(1.4).difference(nose)), ('k', S((88, 48), (92, 47), (92, 52))), ('b', U(e, G((83, 44, 88, 45, 1.6)))), ('k', ell(36, 39.6, 2.4))]


@motif
def pawhand():
    """A rat's forepaw reaching up, claws spread."""
    reseed(55)
    g = [taper([(50, 104), (49, 84), (50, 66)], 26, 24), S((34, 72), (34, 56), (42, 48), (58, 48), (66, 56), (66, 72), (50, 80))]
    cl = []
    for pts, tip in [([(37, 58), (22, 42), (14, 26)], (8, 10)), ([(44, 52), (38, 30), (34, 18)], (30, 0)), ([(55, 52), (60, 30), (64, 18)], (68, 0)), ([(63, 58), (78, 42), (86, 26)], (92, 10))]:
        g.append(taper(pts, 11, 7))
        g.append(ell(pts[-1][0], pts[-1][1], 5))
        cl.append(taper([pts[-1], ((pts[-1][0] + tip[0]) / 2 + (1 if tip[0] > 50 else -1), (pts[-1][1] + tip[1]) / 2), tip], 5.4, .4))
    ink = U(*g, *cl)
    cuts = G((44, 96, 45, 72, 2.2), (52, 98, 52, 80, 2), (40, 64, 48, 60, 2.2, -2), (22, 42, 33, 54, 2, 1), (37, 28, 42, 46, 2), (20, 34, 14, 25, 1.4), (61, 28, 58, 44, 1.8))
    pads = U(ell(43, 69, 4, 3), ell(57, 69, 4, 3), ell(50, 60, 4.4, 3.2))
    return [('k', ink), ('b', U(cuts, *[c.buffer(-1.1) for c in cl])), ('r', pads)]


@motif
def pelt():
    """A hide stretched on nails."""
    reseed(56)
    half = [(50, 10), (57, 6), (62, 14), (74, 14), (92, 6), (88, 22), (74, 32), (71, 50), (76, 68), (92, 84), (84, 92), (66, 82), (56, 84), (54, 98), (50, 90)]
    sh = furred(spline(half + [(100 - x, y) for x, y in half[::-1][1:-1]]), 2.4, 3.6, .3)
    lt = lambda x, y: .9 if abs(x - 50) > 5 else .2
    cuts = fur(sh, lambda x, y: 90 - (x - 50) * 1.3, lambda x, y: lt(x, y) * (1 if x < 58 else .35), 6, 10, 2, 3, 8)
    nails = U(*[ell(x, y, 2.4) for x, y in [(86, 12), (14, 12), (84, 86), (16, 86)]])
    st = G((50, 18, 50, 82, 1.6))
    return [('k', sh), ('b', U(cuts.difference(nails.buffer(3)), st)), ('b', nails.buffer(.6)), ('r', nails)]


@motif
def shield():
    """The pelt as iron: a riveted heater shield with a rat's skull cut."""
    reseed(57)
    sh = S((10, 8, 'c'), (50, 14), (90, 8, 'c'), (90, 44), (78, 74), (50, 98, 'c'), (22, 74), (10, 44))
    inn = sh.buffer(-9)
    riv = U(*[ell(x, y, 2) for x, y in [(18, 17), (50, 20), (82, 17), (84, 46), (16, 46), (26, 72), (74, 72), (50, 90)]])
    cuts = hatch(inn, 60, 5.2, 2.2, 0, lambda x, y: 1 if x > 52 else 0)
    return [('k', sh), ('b', sh.buffer(-2.6).difference(sh.buffer(-5))), ('b', cuts), ('b', riv)]


@motif
def hand4():
    """A dealt hand of four leaves."""
    reseed(58)
    L = []
    for i, a in enumerate((-33, -11, 11, 33)):
        c = P_((34, 14), (66, 13), (67, 62), (33, 62))
        c = M(c, rot=a, o=(50, 106))
        mk = M(G((50, 24, 50, 52, 6)), rot=a, o=(50, 106))
        L += [('b', c.buffer(1.6)), ('k', c), ('r' if i == 3 else 'b', mk)]
    h = ML(RATS['rat_face'](), .42, .42, 0, 0, 36)
    L += [('b', rim(h, 1.8))] + h
    return L


@motif
def bell():
    reseed(59)
    sh = S((8, 78, 'c'), (18, 68), (22, 46), (28, 26), (40, 16), (50, 14), (60, 16), (72, 26), (78, 46), (82, 68), (93, 78, 'c'), (88, 86), (50, 90), (12, 86))
    yoke = U(ell(50, 9, 8, 8).difference(ell(50, 9, 3.6)), P_((22, 2), (78, 2), (80, 8), (20, 8)))
    cl = U(ell(50, 93, 8, 7))
    cuts = G((28, 64, 34, 30, 4.4, 4), (38, 66, 41, 34, 2.4, 2), (16, 79.5, 84, 79.5, 2, -2.4), (72, 62, 69, 40, 1.6, 1), (64, 66, 62, 46, 1.4, 1))
    band = G((26, 70, 74, 70, 1.8, -2.4))
    cr = P_((50, 38), (53.5, 52), (50, 60), (48, 52))
    return [('k', U(sh, yoke, cl)), ('b', U(cuts, band, G((44, 92, 48, 97, 1.6)))), ('r', cr)]


@motif
def candle():
    reseed(60)
    sh = S((30, 98, 'c'), (28, 70), (30, 44), (36, 40), (44, 44), (56, 42), (66, 40), (71, 46), (70, 72), (72, 98, 'c'))
    pool = S((10, 98), (22, 91), (50, 94), (80, 91), (92, 98), (50, 103))
    fl = S((50, 40, 'c'), (42, 30), (46, 16), (54, 2, 'c'), (58, 16), (60, 28))
    return [('k', U(sh, pool, taper([(50, 46), (50, 36)], 2, 2))), ('b', G((36, 52, 35, 74, 3), (36, 78, 35, 92, 2.6), (44, 56, 44, 80, 2), (64, 54, 64, 86, 1.8))), ('k', fl.buffer(2)), ('r', fl), ('b', G((50, 34, 53, 14, 3.4, 1)))]


@motif
def cradle():
    reseed(61)
    sh = S((6, 34, 'c'), (20, 40), (50, 44), (80, 40), (94, 34, 'c'), (88, 58), (80, 74), (50, 78), (20, 74), (12, 58))
    hood = S((60, 42, 'c'), (64, 18), (80, 8), (94, 18), (95, 38, 'c'))
    rock = taper([(4, 82), (26, 92), (50, 95), (74, 92), (96, 82)], 3, 3, 8, 8)
    legs = U(P_((26, 72), (32, 72), (31, 92), (25, 91)), P_((68, 72), (74, 72), (75, 91), (69, 92)))
    cuts = U(G((16, 46, 20, 70, 2.4), (28, 48, 31, 73, 2.4), (41, 50, 42, 74, 2.4), (54, 50, 54, 74, 2.2), (67, 48, 66, 73, 2), (80, 46, 77, 70, 1.8)), G((68, 34, 72, 18, 2.6, -2), (80, 34, 82, 14, 2, -1)))
    return [('k', U(sh, hood, rock, legs)), ('b', U(cuts, G((20, 88.4, 46, 92.6, 1.6, -.8))))]


@motif
def weight():
    """A lead weight with its iron ring."""
    sh = S((18, 96, 'c'), (24, 46), (34, 34, 'c'), (66, 34, 'c'), (76, 46), (82, 96, 'c'))
    r = ell(50, 22, 16, 16).difference(ell(50, 22, 9, 9))
    return [('k', U(sh, r)), ('b', G((30, 84, 34, 48, 4, 1.5), (40, 86, 42, 50, 2, .6), (72, 84, 69, 58, 1.6), (38, 16, 44, 10, 2, -1.5)))]


@motif
def milk():
    """A teat dripping."""
    reseed(63)
    bel = S((-2, -2, 'c'), (102, -2, 'c'), (98, 26), (80, 44), (64, 50), (58, 64), (50, 70), (42, 64), (36, 50), (20, 44), (2, 26))
    body = furred(list(bel.exterior.coords)[:-1], 2.6, 4.4, .4, [(.25, .42), (.58, .8)])
    d = [M(drop()[0][1], .22, .22, 0, 0, 36)]
    lt = lambda x, y: max(0, min(1, (44 - y) / 30))
    cuts = fur(body, lambda x, y: 90 - (x - 50) * .9, lt, 7, 12, 2.2, 3, 2)
    teat = S((42, 56), (50, 52), (58, 56), (56, 64), (50, 68), (44, 64))
    return [('k', body), ('b', cuts), ('r', teat), ('b', d[0].buffer(0)), ('k', d[0].buffer(2.2).difference(d[0]))]


@motif
def scrap():
    """A scrap: cheese rind, crust and fishbone."""
    reseed(64)
    ch = P_((8, 62), (60, 30), (92, 48), (92, 72), (12, 86))
    top = P_((8, 62), (60, 30), (92, 48), (14, 66))
    holes = U(ell(40, 74, 6, 4.4), ell(66, 66, 5, 4), ell(82, 60, 3, 2.6), ell(24, 78, 3, 2.4))
    bite = U(ell(94, 46, 9), ell(99, 60, 8))
    sh = ch.difference(bite)
    return [('k', sh), ('b', sh.buffer(-2.8)), ('k', U(G((12, 65, 90, 51, 2.6)), holes.buffer(.6).intersection(sh), hatch(top.difference(bite).buffer(-3), -20, 4, 1.4, 0))), ('r', holes.buffer(-1.6))]


@motif
def lure():
    """Bones drawn through the air to a paw."""
    reseed(65)
    L = ML(pawhand(), .62, .62, -58, -18, 14)
    for x, y, r, s in [(84, 16, 20, .34), (88, 56, 70, .3), (54, 4, -30, .26)]:
        L += ML(bone(), s, s, r, x - 50, y - 50)
    st = G((70, 28, 52, 42, 2.6, 2), (72, 56, 54, 54, 2.6, -1.5), (48, 18, 42, 34, 2.4, 1))
    return [('k', st)] + L


@motif
def speed():
    return [('k', G((0, 30, 62, 28, 4.4, -2), (10, 48, 50, 47, 4, -1), (-4, 64, 56, 66, 4.8, 2), (14, 80, 48, 81, 3.6, 1)))]


@motif
def burrow():
    """The mouth of a burrow, roots hanging."""
    reseed(66)
    earth = S((0, 98, 'c'), (2, 54), (16, 22), (50, 8), (84, 22), (98, 54), (100, 98, 'c'))
    hole = S((24, 98, 'c'), (24, 66), (36, 44), (50, 38), (64, 44), (76, 66), (76, 98, 'c'))
    cuts = []
    for i in range(25):
        a = math.pi + math.pi * (i + .5) / 25
        c, s = math.cos(a), math.sin(a)
        cuts.append((50 + c * 33, 70 + s * 38, 50 + c * R.uniform(40, 46), 70 + s * R.uniform(48, 57), 2.6))
    roots = U(taper([(38, 42), (36, 54), (39, 64)], 3, .5), taper([(58, 40), (61, 50), (57, 58)], 2.6, .4))
    return [('k', earth), ('b', U(G(*cuts).intersection(earth.buffer(-2)))), ('b', hole.buffer(1.8).difference(hole)), ('b', roots.difference(hole.buffer(-99)))]


@motif
def chain():
    reseed(67)
    g = []
    for i in range(4):
        x, y = 18 + i * 21, 18 + i * 21
        o = ell(x, y, 20, 11, 45)
        g.append(o.difference(ell(x, y, 12.4, 4.2, 45)))
    L = []
    for i, o in enumerate(g):
        L += [('b', o.buffer(1.5)), ('k', o), ('b', G((4 + i * 21, 10 + i * 21, 18 + i * 21, 8 + i * 21, 1.8, -2.4)))]
    return L


@motif
def scythe():
    reseed(68)
    sh = taper([(22, 100), (44, 60), (62, 20), (66, 6)], 6, 5)
    bl = S((64, 4, 'c'), (44, 2), (20, 12), (2, 36, 'c'), (22, 24), (44, 18), (66, 18, 'c'))
    gr = taper([(40, 62), (54, 66)], 5, 4)
    return [('k', U(sh, bl, gr)), ('b', G((10, 25, 58, 8, 3.4, -7), (28, 88, 46, 50, 1.6)))]


@motif
def fork():
    """A forked bite: one jaw line splitting in two."""
    a = taper([(2, 50), (30, 50), (48, 40), (70, 22), (92, 12)], 12, 2.4)
    b = taper([(30, 50), (50, 60), (72, 78), (94, 88)], 10, 2.4)
    t = []
    for x, y in [(50, 37), (62, 27), (75, 18)]:
        t += [P_((x - 4, y + 2), (x + 4, y - 3), (x + 4, y + 11))]
    for x, y in [(50, 62), (62, 71), (75, 81)]:
        t += [P_((x - 4, y - 2), (x + 4, y + 3), (x + 4, y - 11))]
    T = U(*t)
    tips = U(ell(92, 12, 4), ell(94, 88, 4))
    return [('k', U(a, b, T.buffer(1.2), tips)), ('b', T.buffer(-.4)), ('b', G((8, 49, 34, 47, 2.4, -1), (52, 36, 78, 17, 1.4))), ('r', tips)]


@motif
def fiddle():
    reseed(70)
    b = S((50, 98), (32, 92), (28, 78), (37, 68), (36, 60), (32, 50), (40, 40), (50, 38), (60, 40), (68, 50), (64, 60), (63, 68), (72, 78), (68, 92))
    neck = P_((46, 4), (54, 4), (54, 42), (46, 42))
    scroll = ell(50, 5, 7)
    pegs = G((38, 10, 62, 9, 3), (39, 16, 61, 15, 3))
    cuts = G((41, 50, 40, 60, 2, -1.5), (37, 74, 39, 90, 2.6, -2), (48.2, 12, 48.2, 78, 1.2), (51.8, 12, 51.8, 78, 1.2), (44, 62, 43, 72, 1.6, 1), (57, 62, 58, 72, 1.6, -1), (43, 80, 57, 80, 2))
    bow = taper([(88, 10), (84, 50), (86, 96)], 3.2, 3.2)
    bow = U(bow, taper([(88, 10), (94, 52), (86, 96)], 1.2, 1.2))
    M1 = U(b, neck, scroll, pegs)
    return [('k', U(M(M1, rot=22, dx=-8), bow)), ('b', M(cuts, rot=22, dx=-8))]


@motif
def sling():
    """A trebuchet, arm thrown up."""
    reseed(71)
    fr = U(taper([(18, 96), (46, 46)], 6.5, 6), taper([(76, 96), (46, 46)], 6.5, 6), P_((8, 92), (90, 92), (90, 99), (8, 99)), taper([(28, 76), (64, 76)], 4.6, 4.6))
    arm = taper([(22, 66), (46, 46), (86, 12)], 9, 4.6)
    box_ = P_((4, 58), (26, 56), (30, 78), (8, 82))
    rope = taper([(86, 12), (96, 4), (98, -4)], 2, 1.4)
    cuts = G((24, 84, 42, 54, 1.8), (70, 88, 50, 54, 1.6), (30, 58, 78, 18, 1.8, -.6), (9, 62, 23, 60, 2), (10, 69, 25, 67, 2), (14, 95.4, 84, 95.4, 1.6))
    return [('k', U(fr, arm, box_, rope, ell(46, 46, 5))), ('b', U(cuts, ell(46, 46, 2)))]


@motif
def powder():
    """A lit fuse, coiling to a spark."""
    reseed(72)
    f = taper([(26, 96), (8, 78), (22, 58), (52, 60), (66, 46), (54, 32), (60, 20)], 7.5, 5)
    L = LineString(spline([(26, 96), (8, 78), (22, 58), (52, 60), (66, 46), (54, 32), (60, 20)], False))
    tw = U(*[G((L.interpolate(s).x - 2.4, L.interpolate(s).y - 2, L.interpolate(s).x + 2.4, L.interpolate(s).y + 2, 1.5)) for s in np.arange(4, L.length - 4, 6)])
    sp = rays(62, 16, 15, 5, 30, 1.7, .55)
    return [('k', f), ('b', tw), ('k', sp.buffer(.9)), ('r', U(sp, ell(62, 16, 6))), ('b', ell(62, 16, 3))]


@motif
def cracked():
    """A porcelain tooth, cracked through."""
    reseed(73)
    sh = S((14, 30), (20, 10), (36, 8), (50, 15), (64, 8), (80, 10), (87, 30), (80, 54), (74, 92), (64, 96), (57, 70), (50, 62), (43, 70), (36, 96), (26, 92), (20, 54))
    cr = P_((54, 12), (46, 28), (57, 36), (42, 52), (54, 60), (48, 64), (60, 60), (50, 51), (64, 36), (53, 28), (57, 13))
    L = flesh(sh, 3, lambda x, y: 1 if x > 70 else 0, 1.7, 4, 60, G((24, 22, 26, 44, 3, 3), (34, 14, 42, 14, 1.8, -1)))
    ch = P_((84, 8), (96, 2), (94, 16))
    return L + [('k', cr.buffer(.6)), ('r', cr.buffer(-.8)), ('k', ch), ('b', ch.buffer(-2))]


@motif
def wheel():
    reseed(74)
    o = ell(50, 50, 46).difference(ell(50, 50, 37))
    sp = U(*[taper([(50, 50), (50 + 40 * math.cos(a), 50 + 40 * math.sin(a))], 6, 4.4) for a in np.arange(0, 6.2, math.pi / 4)])
    hub = ell(50, 50, 10)
    cuts = G(*[(50 + 41.5 * math.cos(a), 50 + 41.5 * math.sin(a), 50 + 41.5 * math.cos(a + .5), 50 + 41.5 * math.sin(a + .5), 2.2, 1.2) for a in np.arange(2.2, 5, .62)])
    return [('k', U(o, sp, hub)), ('b', U(cuts, ell(50, 50, 4)))]


@motif
def flail():
    """Rats braided by their tails."""
    reseed(75)
    rope = taper([(6, 90), (22, 74), (36, 66), (52, 54)], 8, 6)
    L = LineString(spline([(6, 90), (22, 74), (36, 66), (52, 54)], False))
    tw = U(*[G((L.interpolate(s).x - 1, L.interpolate(s).y - 3.6, L.interpolate(s).x + 1.6, L.interpolate(s).y + 3.4, 1.8)) for s in np.arange(3, L.length - 2, 5)])
    out = [('k', rope), ('b', tw)]
    for rot, dx, dy in [(82, 14, 4), (14, 4, -26), (46, 22, -20)]:
        r = ML(RATS['rat_top'](), .56, .56, rot, dx, dy)
        out += [('b', rim(r, 1.2))] + r
    return out


@motif
def sinew():
    """A bow drawn with sinew."""
    reseed(76)
    b = taper([(40, 2), (60, 14), (70, 34), (64, 50), (70, 66), (60, 86), (40, 98)], 3, 3, 10, 9)
    st = U(taper([(40, 3), (14, 50)], 2.2, 2.2), taper([(14, 50), (40, 97)], 2.2, 2.2))
    ar = taper([(14, 50), (90, 50)], 3, 3)
    t = P_((86, 42), (100, 50), (86, 58), (90, 50))
    fl = G((16, 50, 28, 43, 2.4), (16, 50, 28, 57, 2.4), (22, 50, 34, 43, 2.4), (22, 50, 34, 57, 2.4))
    return [('k', U(b, st, ar, t, fl)), ('b', G((62, 20, 67, 34, 2), (67, 66, 62, 80, 1.8)))]


@motif
def heelbone():
    """A skeletal foot mid-step."""
    reseed(77)
    leg = U(taper([(34, 2), (34, 30), (36, 56)], 9, 8), taper([(46, 2), (45, 30), (44, 54)], 5, 4.4))
    heel = S((26, 62), (34, 54), (46, 54), (54, 60), (52, 70), (40, 74), (30, 84), (18, 82), (18, 70))
    toes = U(*[taper([(50, 62 + i * 3.4), (68, 68 + i * 4), (88 - i * 2, 78 + i * 3.6)], 5, 3) for i in range(4)])
    s = U(leg, heel, toes)
    j = G(*[(64, 64 + i * 4, 66, 69 + i * 4, 1.4) for i in range(4)], *[(77, 69 + i * 4, 79, 75 + i * 4, 1.4) for i in range(4)])
    L = flesh(s.buffer(.8), 2.2, lambda x, y: 1 if (x < 30 and y > 56) else 0, 1.3, 3, 60, U(j, G((42, 58, 34, 66, 1.6, 1))))
    sp = G((4, 94, 30, 93, 3), (40, 96, 74, 95, 3))
    return L + [('k', sp)]


@motif
def pilgrim():
    """A pilgrim's shell, strung with teeth."""
    reseed(78)
    sh = S((50, 78, 'c'), (36, 76), (14, 60), (6, 40), (14, 22), (30, 10), (50, 6), (70, 10), (86, 22), (94, 40), (86, 60), (64, 76))
    base = P_((38, 72), (62, 72), (66, 86), (34, 86))
    cuts = G(*[(50 + 7 * math.cos(a), 72 + 8 * math.sin(a), 50 + 41 * math.cos(a), 68 + 57 * math.sin(a), 4.4) for a in np.linspace(-2.75, -.39, 8)])
    t = U(*[P_((34 + i * 11, 84), (42 + i * 11, 84), (38 + i * 11, 100)) for i in range(3)])
    return [('k', U(sh, base)), ('b', cuts.intersection(sh.buffer(-3))), ('k', t.buffer(1.4)), ('b', t)]


@motif
def shard():
    """A tooth broken into flying splinters."""
    reseed(79)
    L = []
    for pts in [[(8, 60), (30, 40), (42, 58), (22, 78)], [(40, 34), (62, 10), (66, 34), (50, 50)], [(52, 62), (88, 46), (78, 66), (56, 76)], [(40, 74), (56, 86), (44, 99)], [(76, 20), (96, 6), (90, 28)], [(86, 78), (98, 88), (84, 92)]]:
        g = P_(*pts)
        L += [('k', g.buffer(1.4, join_style=2)), ('b', g.buffer(-1.0))]
    tr = G((6, 92, 24, 80, 2.2), (2, 78, 12, 70, 2), (30, 98, 34, 84, 1.8))
    return [('k', tr)] + L


@motif
def tithe():
    """A bowl heaped with bones."""
    reseed(80)
    L = []
    for x, y, r, s in [(30, 42, 20, .42), (66, 40, 70, .42), (48, 30, -42, .44), (58, 46, 10, .38), (38, 50, 100, .38)]:
        b = ML(bone(), s, s, r, x - 50, y - 50)
        L += [('b', rim(b, .8))] + b
    bowl = S((4, 54, 'c'), (96, 54, 'c'), (88, 76), (70, 90), (50, 93), (30, 90), (12, 76))
    foot = P_((36, 90), (64, 90), (68, 99), (32, 99))
    L += [('b', bowl.buffer(1.5)), ('k', U(bowl, foot)), ('b', G((10, 59, 90, 59, 2, 0), (16, 66, 30, 84, 4, 2.4), (28, 66, 38, 86, 2.2, 1)))]
    c = P_((50, 64), (57, 72), (50, 82), (43, 72))
    return L + [('r', c)]


@motif
def overbite():
    """Two bite marks, one over the other."""
    reseed(81)
    L = []
    for dx, dy, role in [(-9, -8, 'k'), (9, 9, 'r')]:
        t = []
        for i in range(7):
            x = 22 + i * 9.4
            y = 26 - 12 * math.sin(math.pi * i / 6)
            h = 17 if i in (2, 3, 4) else 12
            t.append(P_((x - 4.4, y), (x + 4.4, y), (x + (3 - i) * .9, y + h)))
            y2 = 76 + 12 * math.sin(math.pi * i / 6)
            t.append(P_((x - 4.4, y2), (x + 4.4, y2), (x + (3 - i) * .9, y2 - h)))
        g = M(U(*t), dx=dx, dy=dy)
        L += [('b', g.buffer(1.6)), (role, g)]
    return L


@motif
def tail():
    """A long tail, ringed."""
    pts = [(96, 92), (70, 96), (40, 86), (26, 62), (40, 40), (66, 40), (72, 58), (56, 64), (50, 54)]
    g = taper(pts, 13, 1.6)
    L = LineString(spline(pts, False))
    cuts = []
    for s in np.arange(5, L.length * .9, 5.4):
        p, q = L.interpolate(s), L.interpolate(s + .5)
        d = np.array([q.x - p.x, q.y - p.y])
        d /= np.linalg.norm(d)
        w = 5 * (1 - s / L.length)
        cuts.append((p.x - d[1] * w, p.y + d[0] * w, p.x + d[1] * w * .2, p.y - d[0] * w * .2, 1.5))
    return [('k', g), ('b', G(*cuts))]


@motif
def moon():
    s = ell(50, 50, 44).difference(ell(66, 42, 38))
    return [('k', s), ('b', G((14, 40, 22, 78, 3, 6), (24, 34, 30, 74, 2, 6)).intersection(s.buffer(-2)))]


@motif
def person():
    """A hooded townsperson, half length."""
    reseed(83)
    sh = S((12, 99, 'c'), (16, 74), (30, 60), (36, 52), (30, 38), (32, 20), (44, 8), (58, 8), (70, 20), (71, 38), (65, 52), (70, 60), (85, 74), (90, 99, 'c'))
    face = S((40, 34), (44, 22), (56, 20), (63, 28), (62, 44), (54, 54), (44, 48))
    ft = G((43, 33, 49, 32, 2.2, 1), (54, 32, 60, 33, 2, 1), (52, 34, 50, 42, 1.6, -1), (47, 47, 55, 47, 2, -1.4))
    cuts = G((22, 72, 18, 96, 2.6, 1), (32, 66, 30, 97, 2.6), (44, 62, 42, 97, 2.4), (56, 62, 58, 97, 2), (68, 66, 72, 96, 1.8), (36, 18, 33, 36, 2.2, -2), (42, 13, 54, 11, 1.8, -1))
    return [('k', sh), ('b', U(face, cuts)), ('k', ft)]


@motif
def lash_sun():
    """Glory: long cut rays, for the Evolution."""
    reseed(84)
    return [('k', rays(50, 50, 40, 20, 52, 4.4, .3))]
