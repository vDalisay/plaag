"""The leaf blocks (264 x 430 units): an outer block and one window per archetype."""
from kit import *

W, H = 264, 430
CX, CY = 132, 136


def hand(pts, amp=1.2, step=9):
    """A knife-cut version of a straight-sided outline."""
    line = LineString(list(pts) + [pts[0]])
    out = []
    s = 0
    while s < line.length:
        p = line.interpolate(s)
        out.append((p.x + R.uniform(-amp, amp), p.y + R.uniform(-amp, amp)))
        s += step * R.uniform(.6, 1.4)
    for c in pts:
        pass
    return poly(out)


def block(seed):
    reseed(seed)
    return hand([(4, 8), (70, 4), (190, 6), (259, 3), (261, 120), (258, 300), (261, 424), (150, 427), (5, 425), (2, 300), (5, 150)], 1.1, 11)


def torn(seed):
    """The Cursed leaf: ripped along its sides, two bites out of it."""
    reseed(seed)
    pts = []
    line = LineString([(8, 12), (250, 2), (258, 200), (252, 425), (10, 428), (3, 220), (8, 12)])
    s = 0
    while s < line.length:
        p = line.interpolate(s)
        q = line.interpolate(min(line.length, s + 1))
        d = np.array([q.x - p.x, q.y - p.y])
        d /= max(1e-6, np.linalg.norm(d))
        o = R.uniform(-5.5, 3)
        pts.append((p.x - d[1] * -o, p.y + d[0] * -o))
        s += R.uniform(5, 13)
    g = poly(pts)
    for x, y, r in [(262, 24, 17), (268, 44, 15), (-3, 372, 16), (0, 392, 15), (250, 8, 11), (264, 250, 9)]:
        g = g.difference(ell(x, y, r, r, 0, 18))
    return g


def w_general():
    reseed(101)
    return hand([(20, 22), (130, 18), (245, 21), (247, 140), (244, 251), (130, 254), (19, 251), (17, 140)], .9, 10)


def w_brood():
    reseed(102)
    return S((18, 254, 'c'), (17, 160), (24, 92), (52, 42), (96, 20), (132, 16), (168, 20), (212, 42), (240, 92), (247, 160), (246, 254, 'c'), (190, 251), (132, 255), (70, 251))


def w_carrion():
    reseed(103)
    return hand([(66, 16), (198, 16), (248, 84), (222, 256), (42, 256), (16, 84)], .9, 9)


def w_contagion():
    reseed(104)
    g = [ell(132, 136, 96, 98)]
    for i in range(11):
        a = 2 * math.pi * i / 11 + .2
        g.append(ell(132 + 86 * math.cos(a), 136 + 90 * math.sin(a), R.uniform(25, 31), R.uniform(24, 30)))
    return U(*g).buffer(-.5)


def w_frenzy():
    reseed(105)
    base = P_((17, 30), (132, 14), (247, 30), (249, 136), (247, 242), (132, 258), (17, 242), (15, 136))
    t = []
    n = 11
    for i in range(n):
        x = 17 + 230 * (i + .5) / n
        k = 1 - abs(x - 132) / 132
        h = 25 if i in (5,) else 15 + 8 * k
        for y0, sg in [(10 + (1 - k) * 18, 1), (262 - (1 - k) * 18, -1)]:
            t.append(poly(spline([(x - 10.6, y0, 'c'), (x - 8, y0 + sg * h * .7), (x + R.uniform(-2, 2), y0 + sg * (h + 10), 'c'), (x + 8, y0 + sg * h * .7), (x + 10.6, y0, 'c')], n=5)))
    return base.difference(U(*t))


def carve(win, blk, kind):
    """Gouges radiating from the window into the block's field."""
    if kind in ('Frenzy', 'Contagion'):
        win = win.convex_hull
    line = LineString(list(win.buffer(5).simplify(1).exterior.coords))
    cut = []
    s = 0
    i = 0
    field = blk.buffer(-8).intersection(P_((0, 0), (W, 0), (W, 266), (0, 266)))
    while s < line.length:
        p = np.array(line.interpolate(s).coords[0])
        q = np.array(line.interpolate((s + .8) % line.length).coords[0])
        t = (q - p) / max(1e-6, np.linalg.norm(q - p))
        n = np.array([t[1], -t[0]])
        c = np.array([CX, CY])
        if np.dot(n, p - c) < 0:
            n = -n
        l = R.uniform(10, 17) if i % 2 else R.uniform(18, 30)
        cut.append(gouge(tuple(p), tuple(p + n * l), 2.6))
        s += 7.2
        i += 1
    return U(*cut).intersection(field)


WINDOWS = {'General': w_general, 'Brood': w_brood, 'Carrion': w_carrion, 'Contagion': w_contagion, 'Frenzy': w_frenzy}


def frames():
    out = {}
    for i, (n, f) in enumerate(WINDOWS.items()):
        w = f()
        blk = block(200 + i)
        out[n] = {'win': w, 'cut': carve(w, blk, n)}
    return out
