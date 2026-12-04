"""The six moves of the Lead Rat. One rat shape, cut once, in six plights."""
from kit import *
from rats import paw
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


def runner(seed=61, gathered=False, tailed=True):
    """A rat at full stretch, nose to the right; ink, cuts, eye."""
    reseed(seed)
    if gathered:
        pts = spline([(90, 52, 'c'), (83, 45), (74, 42), (66, 34), (54, 24), (40, 22), (28, 30), (21, 44), (22, 58), (32, 66), (48, 66), (62, 66), (74, 63), (84, 58)])
    else:
        pts = spline([(98, 50, 'c'), (90, 44), (82, 41), (72, 38), (58, 33), (42, 31), (27, 34), (16, 42), (12, 52), (20, 60), (36, 61), (54, 61), (70, 60), (84, 57), (93, 54)])
    body = furred(pts, 3.2, 3.8, .9, [(.14, .52)])
    ear = S((76, 43), (69, 39), (64, 31), (66, 26), (73, 28), (79, 36), (79, 42))
    if gathered:
        legs = U(taper([(66, 60), (70, 72), (80, 78)], 9, 3), paw(80, 78, .8, 15), taper([(32, 58), (38, 72), (30, 80), (40, 84)], 14, 3.6), paw(40, 84, .85, 5))
        tail = taper([(24, 52), (10, 46), (4, 32), (10, 20), (20, 22)], 6, 1.2)
    else:
        legs = U(taper([(74, 56), (86, 64), (98, 65)], 9, 3), paw(98, 65, .85, 4), taper([(66, 58), (76, 70), (88, 74)], 7, 3), paw(88, 74, .75, 12),
                 taper([(24, 54), (12, 64), (-2, 68)], 14, 4), paw(-2, 68, .9, 172), taper([(34, 58), (22, 70), (10, 76)], 9, 3), paw(10, 76, .75, 162))
        tail = taper([(14, 48), (0, 42), (-12, 44), (-24, 38)], 6, 1.0)
    ink = U(body, legs, tail) if tailed else U(body, legs)
    lt = lambda x, y: max(0, min(1, (50 - y) / 18)) * (1 if x < 72 else 0)
    cuts = fur(body, lambda x, y: 176 + (50 - x) * .35, lt, 5.4, 11, 2.0, 2.6, 4).difference(ear.buffer(1.6))
    if gathered:
        eye, lip = ell(80, 48.5, 2.0, 1.7), G((90, 54, 82, 57, 1.5))
        teeth = P_((88, 53), (90, 60), (86.5, 60), (84.5, 55))
    else:
        eye, lip = ell(86.5, 46.6, 2.1, 1.7), G((97, 52, 88, 55, 1.5))
        teeth = P_((96, 51), (98.5, 59), (95, 59.5), (91.5, 53.5))
    haunch = G((30, 38, 26, 56, 2.6, 5))
    er = ear.buffer(-2.2)
    return [('k', U(ink, ear)), ('b', U(cuts, haunch, lip)), ('b', er), ('k', teeth.buffer(1.3, join_style=2)), ('b', teeth), ('r', eye)]


def bars(x, y, n, l, w, gap, rot=0, o=(50, 50)):
    """Wedges of ground torn up behind something fast."""
    g = U(*[P_((x - l * (1 - .18 * (i % 2)), y + i * gap + R.uniform(-1, 1)), (x, y + i * gap - w / 2), (x + 4, y + i * gap), (x, y + i * gap + w / 2)) for i in range(n)])
    return M(g, rot=rot, o=o)


@motif
def move_scurry():
    """Flat out between their feet."""
    L = ML(runner(62), .90, .90, 0, 6, 2)
    reseed(62)
    legs = []
    for x, d in ((30, -1), (70, 1)):
        legs.append(S((x - 9, -4, 'c'), (x + 8, -4, 'c'), (x + 7, 12), (x + 6 + 2 * d, 22), (x + 13, 27), (x + 12, 31), (x - 6, 31, 'c'), (x - 7, 18)))
    legs = U(*legs)
    lc = G((26, 2, 26, 22, 2.2), (66, 2, 66.5, 20, 2.6), (34, 27, 41, 28.6, 1.6), (75, 27, 81, 28.6, 1.6))
    sp = bars(10, 62, 4, 30, 7.5, 9.5)
    return [('k', legs), ('b', lc)] + [('k', U(sp, G((0, 98, 60, 96, 4), (44, 99, 100, 97, 3.4)))), ('b', U(G((-12, 71.5, 6, 71.5, 1.4), (-8, 90.5, 6, 90.5, 1.4)))),] + L + [('r', G((66, 92, 88, 86, 3.4, 2), (62, 88, 80, 82, 2.4, 2)))]


@motif
def move_burrow():
    """Going under: the hind half, the tail, and the street in the air."""
    reseed(63)
    hole = ell(50, 78, 42, 16)
    lip = U(*[P_((50 + 42 * math.cos(a) - 8, 78 + 16 * math.sin(a) - 3 + (i % 3)), (50 + 42 * math.cos(a) + 7, 78 + 16 * math.sin(a) - 6), (50 + 45 * math.cos(a) + 8, 78 + 18 * math.sin(a) + 5), (50 + 46 * math.cos(a) - 7, 78 + 18 * math.sin(a) + 7)) for i, a in enumerate(np.linspace(.15, math.pi * 2 + .15, 15, endpoint=False))])
    body = furred(spline([(38, 84), (33, 70), (30, 54), (34, 38), (44, 27), (56, 24), (68, 32), (73, 46), (72, 62), (68, 76), (64, 86)]), 3.6, 4, -.7, [(.05, .85)])
    tail = taper([(54, 28), (50, 16), (60, 6), (72, 8), (76, 18), (70, 24)], 7.5, 1.4)
    rings = U(*[G((x - 4, y - 1.4, x + 4, y + 1.4, 1.4)) for x, y in ((51, 18), (54, 11), (61, 7), (68, 7))])
    legs = U(taper([(42, 44), (26, 40), (14, 48), (20, 58)], 20, 5, mid=14), taper([(20, 56), (10, 58), (0, 52)], 5, 4), paw(0, 52, 1.1, 200), taper([(64, 46), (80, 38), (90, 46), (86, 56)], 20, 5, mid=14), taper([(86, 55), (94, 60), (103, 56)], 5, 4), paw(103, 56, 1.1, 340))
    lt = lambda x, y: max(0, min(1, (56 - x) / 22)) * (1 if y < 70 else .4)
    cuts = fur(body, lambda x, y: 92 + (x - 50) * .9, lt, 5.6, 11, 2.0, 2.6, 5)
    st = U(P_((4, 60), (14, 54), (18, 63), (9, 68)), P_((84, 64), (95, 60), (98, 69), (88, 73)), P_((26, 12), (36, 8), (39, 17), (30, 21)), P_((82, 10), (92, 12), (90, 21), (80, 19)))
    stc = G((8, 60, 14, 58, 1.8), (88, 66, 94, 63, 1.8), (29, 14, 35, 11, 1.6), (84, 13, 90, 15, 1.6))
    lipc = U(*[G((50 + 42 * math.cos(a) - 4, 78 + 16 * math.sin(a) - 1, 50 + 42 * math.cos(a) + 4, 78 + 16 * math.sin(a) - 2, 1.9)) for i, a in enumerate(np.linspace(.15, math.pi * 2 + .15, 15, endpoint=False)) if i % 3])
    front = U(*[P_((50 + 42 * math.cos(a) - 8, 78 + 16 * math.sin(a) - 4), (50 + 42 * math.cos(a) + 7, 78 + 16 * math.sin(a) - 6), (50 + 45 * math.cos(a) + 8, 80 + 18 * math.sin(a) + 5), (50 + 46 * math.cos(a) - 7, 80 + 18 * math.sin(a) + 7)) for a in (.5, .95, 1.5, 2.0, 2.55)])
    frc = G((80, 88, 88, 86, 2), (64, 94, 74, 92, 2), (44, 96, 54, 96, 2), (22, 92, 34, 94, 2), (10, 86, 18, 88, 2))
    return [('k', U(hole, lip, st)), ('b', U(lipc, stc)), ('k', U(body, legs, tail)), ('b', U(cuts, rings, G((62, 44, 64, 70, 2.4, -3)))),
            ('k', U(front).buffer(.5)), ('b', frc), ('r', G((36, 78, 62, 80, 4.2, -2)))]


@motif
def move_rooftop():
    """Along the ridge, with the town under it."""
    reseed(64)
    moon = ell(60, 30, 30)
    roof = P_((-6, 92), (2, 70), (14, 62), (100, 58), (108, 72), (106, 100), (-6, 100))
    chim = U(P_((4, 66), (4, 38), (1, 38), (1, 31), (22, 30), (22, 37), (19, 37), (19, 64)), P_((6, 30), (8, 23), (13, 23), (14, 30)))
    tiles = U(*[G((x, y, x + 8, y - .6, 2.0, 2)) for y, off in ((70, 4), (79, 0), (88, 6)) for x in np.arange(2 + off, 98, 14)])
    cc = G((6, 46, 14, 46, 1.6), (9, 54, 17, 54, 1.6), (5, 34, 18, 33.4, 1.6), (6, 60, 12, 60, 1.4))
    L = ML(runner(65), .74, .74, -5, 10, -8)
    loose = U(P_((6, 84 - 70), (14, 10), (18, 16), (9, 20)), P_((24, 70 - 18), (30, 46), (34, 52), (27, 56)))
    return [('b', moon), ('k', moon.buffer(0).difference(moon.buffer(-2))), ('k', U(chim, roof)), ('b', U(tiles, cc)), ('b', U(*[ell(x, y, 1.1) for x, y in ((90, 12), (96, 30))]))] + [('k', loose), ('b', G((9, 15, 14, 13, 1.4), (27, 51, 31, 49, 1.4)))] + L


@motif
def move_swing():
    """Let go of everything but the tail."""
    reseed(66)
    beam = P_((-6, 2), (72, -4), (74, 9), (-6, 15))
    post = P_((4, 10), (17, 9), (16, 60), (6, 60))
    brace = P_((16, 32), (36, 10), (44, 10), (16, 42))
    bc = G((0, 6, 40, 3, 2), (44, 6, 68, 3, 1.6), (9, 18, 9, 48, 1.8))
    tail = taper([(46, 13), (46, 22), (44, 32), (47, 42), (56, 52), (64, 58)], 5.0, 8.4)
    loop = U(*[taper([(x - 5, 17), (x + 1, 15), (x + 6, 4), (x + 9, -6), (x + 4, -8)], 5.6, 4.6) for x in (34, 43, 52)], taper([(60, -6), (70, -12), (78, -8), (78, -1)], 4.4, .8))
    rings = U(*[G((x - 4.6, y + .8, x + 4.6, y - .8, 1.7)) for x, y in ((46, 21), (45, 28), (45, 35), (48.5, 42.5), (55, 50))], *[G((x - 1, 13, x + 5, 12, 1.5), (x + 3, 3, x + 9, 2, 1.5)) for x in (34, 43, 52)])
    L = ML(runner(67, tailed=False), .72, .72, 38, 22, 24)
    # its own tail is the one on the beam
    sp = U(G((8, 96, 40, 92, 3.4, -5), (2, 84, 28, 84, 2.8, -4), (30, 102, 58, 96, 2.4, -3)))
    return [('k', U(beam, post, brace)), ('b', bc), ('k', U(tail, loop).buffer(.8)), ('b', rings), ('k', sp)] + L


@motif
def move_swap():
    """One black, one white, each where the other was."""
    reseed(68)
    def half(seed):
        reseed(seed)
        pts = spline([(84, 30, 'c'), (78, 22), (69, 16), (56, 10), (40, 10), (25, 17), (14, 30), (12, 44), (18, 54), (28, 52), (36, 44), (46, 40), (57, 41), (67, 43), (76, 40)])
        body = furred(pts, 3.2, 3.8, .9, [(.14, .5)])
        ear = S((66, 22), (59, 15), (58, 6), (63, 2), (69, 8), (72, 17))
        legs = U(taper([(62, 36), (68, 44), (78, 46)], 8, 3), paw(78, 46, .75, 5), taper([(26, 48), (32, 56), (42, 56)], 10, 3.4), paw(42, 56, .75, -5))
        tail = taper([(16, 46), (6, 56), (6, 72), (16, 84), (28, 86)], 6.4, 1.2)
        return U(body, legs, tail, ear), body, ear
    a, body, ear = half(68)
    lt = lambda x, y: max(0, min(1, (34 - y) / 16)) * (1 if x < 66 else 0)
    cuts = fur(body, lambda x, y: 165 + (46 - x) * 1.1, lt, 5.4, 10, 2.0, 2.6, 4).difference(ear.buffer(1.6))
    A = [('k', a), ('b', U(cuts, ear.buffer(-2.3), G((83, 31, 76, 34, 1.4)))), ('r', ell(75.5, 25.5, 2.2, 1.9)), ('k', P_((82, 31), (84, 39), (80, 39), (77, 33)).buffer(1.2)), ('b', P_((82, 31), (84, 39), (80, 39), (77, 33)))]
    b = M(a, rot=180)
    bb, eb = M(body, rot=180), M(ear, rot=180)
    inner = b.buffer(-2.0, join_style=2)
    sh = hatch(bb.buffer(-3), 20, 5.0, 1.8, 0, lambda x, y: 1 if y > 76 else 0)
    B = [('k', b.buffer(.6)), ('b', inner), ('k', U(sh, eb.buffer(-2.6))), ('r', ell(24.5, 74.5, 2.4, 2.0)), ('k', G((17, 69, 24, 66, 1.6), (70, 62, 74, 80, 2.2, -3)))]
    return A + B


@motif
def move_leap():
    """Over his hat, and not alone."""
    reseed(69)
    L = []
    man = U(S((36, 108), (38, 96), (45, 90), (52, 88), (60, 91), (67, 97), (68, 108)), S((45, 88), (43, 80), (46, 74), (53, 73), (59, 77), (59, 85), (55, 91), (49, 91)),
            taper([(42, 96), (30, 92), (25, 82), (29, 74)], 8, 4), paw(29, 74, .8, 280), taper([(64, 96), (76, 94), (82, 84), (79, 75)], 8, 4), paw(79, 75, .8, 260))
    mc = U(G((46, 98, 44, 106, 2), (57, 98, 60, 106, 1.8)), ell(48.5, 80, 1.6, 2), ell(55, 80, 1.6, 2), S((49, 87), (51, 84), (54, 84), (55, 88), (52, 90)))
    L += [('k', man), ('b', mc)]
    L += ML(runner(70, gathered=True), .42, .42, -30, -34, 22)
    L += ML(runner(71), .46, .46, 34, 34, 18)
    L += ML(runner(72), .80, .80, -14, 4, -18)
    arc = U(G((4, 62, 26, 40, 3.6, -4), (12, 76, 30, 58, 2.6, -3)))
    return [('k', arc)] + L
