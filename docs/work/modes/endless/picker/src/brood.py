"""The Black Mother and her Dark Young: black heaps on goat legs, all mouths and ropes."""
from kit import *
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


def along(pts, n=14):
    L = np.array(spline(pts, closed=False, n=n))
    d = np.gradient(L, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    return L, d, np.stack([-d[:, 1], d[:, 0]], axis=1)


def skin(L, nr, w):
    qs = []
    a, b = L + nr * w[:, None] / 2, L - nr * w[:, None] / 2
    for i in range(len(L) - 1):
        qs.append(poly([a[i], a[i + 1], b[i + 1], b[i]]))
        qs.append(Point(L[i]).buffer(max(.1, w[i] / 2), 8))
    return unary_union(qs)


def sliver(L, nr, w, lo, hi, deep=.32, edge=.40):
    """One cut along the lit edge of a rope, from share lo to hi of it, fattest in the middle."""
    i0, i1 = int(lo * (len(L) - 1)), int(hi * (len(L) - 1))
    if i1 - i0 < 3:
        return Polygon()
    idx = list(range(i0, i1 + 1))
    s = np.sin(np.pi * np.linspace(0, 1, len(idx))) ** .7
    out = [L[i] + nr[i] * w[i] * edge for i in idx]
    inn = [L[i] + nr[i] * w[i] * (edge - deep * k) for i, k in zip(idx, s)]
    return poly([tuple(p) for p in out] + [tuple(p) for p in inn[::-1]])


def rope(pts, w0, w1, side=1, cuts=((.10, .60),), deep=.32, bend=.8):
    """A rope: black, tapering to nothing, one sliver of bone on its lit edge."""
    L, d, nr = along(pts)
    nr = nr * side
    t = np.linspace(0, 1, len(L))
    w = w1 + (w0 - w1) * (1 - t) ** bend
    return skin(L, nr, w), U(Polygon(), *[sliver(L, nr, w, a, b, deep) for a, b in cuts])


def leg(pts, ws, toe=1):
    """A goat's leg, haunch to fetlock with the hock bent back, on a black cloven hoof cut in bone at the toe."""
    L, d, nr = along(pts, 10)
    w = np.interp(np.linspace(0, len(pts) - 1, len(L)), range(len(pts)), ws)
    fx, fy = pts[-1]
    h = ws[-1]
    hoof = P_((fx - h * .7 * toe, fy - h * .4), (fx + h * .8 * toe, fy - h * .5), (fx + h * 2.1 * toe, fy + h * 1.7), (fx + h * .9 * toe, fy + h * 1.9), (fx - h * .9 * toe, fy + h * 1.6))
    lit = taper([(fx + h * .55 * toe, fy - h * .1), (fx + h * 1.3 * toe, fy + h * .8), (fx + h * 1.8 * toe, fy + h * 1.55)], .2, .2, 8, h * .55)
    split = gouge((fx + h * .35 * toe, fy + h * 2.0), (fx + h * .15 * toe, fy + h * .7), h * .5)
    return U(skin(L, nr, w), hoof), lit, split


def maw(cx, cy, length, high, rot, teeth, seed=1, swell=.8, gullet=(.78, .64)):
    """A mouth split in the black: red gums, a black throat, bone teeth from both lips."""
    r = random.Random(seed)
    n = 30
    t = np.linspace(0, 1, n)
    prof = np.sin(np.pi * t) ** .8 * (1 - swell / 2 + swell * t)
    x = (t - .5) * length
    rag = lambda: [1 + r.uniform(-.10, .10) for _ in t]
    up = [(a, -b * high / 2 * j) for a, b, j in zip(x, prof, rag())]
    dn = [(a, b * high / 2 * j) for a, b, j in zip(x, prof, rag())]
    lips = poly(up + dn[::-1][1:-1])
    throat = affinity.scale(lips, gullet[0], gullet[1], origin=(length * .06, 0))
    fangs = []
    for k, (u, size, top) in enumerate(teeth):
        i = int(u * (n - 1))
        p = np.sin(np.pi * u) ** .8 * (1 - swell / 2 + swell * u) * high / 2
        base = x[i]
        wide = length * .055 * size
        long = p * (.50 + .40 * size) * r.uniform(.9, 1.1)
        s = -1 if top else 1
        lean = r.uniform(-.3, .3) * wide
        fangs.append(P_((base - wide, s * p * 1.05), (base + wide, s * p * 1.05), (base + lean, s * (p - long))))
    place = lambda g: affinity.translate(affinity.rotate(g, rot, origin=(0, 0)), cx, cy)
    return place(lips), place(throat), place(U(*fangs).intersection(lips.buffer(.2)))


@motif
def young():
    """One of the Black Mother's Dark Young, lunging right: a trunk of twisted black rope on two goat legs, split by a fanged mouth, its ropes rising out of it like a dead tree's and thrown forward."""
    reseed(901)
    heap = S((31, 78), (25, 68), (25, 56), (29, 44), (35, 35), (43, 29), (54, 27), (64, 31), (70, 41), (72, 53), (70, 65), (64, 74), (52, 80), (40, 81))
    ropes = [rope([(36, 70), (29, 56), (31, 40), (39, 26), (41, 12), (35, 2), (25, -2), (17, 4), (18, 11)], 18, .8, 1, ((.18, .50), (.55, .70))),
             rope([(48, 74), (42, 58), (46, 42), (54, 28), (62, 15), (72, 7), (84, 7), (92, 15), (90, 24), (84, 23)], 18, .8, -1, ((.30, .58), (.63, .76))),
             rope([(60, 70), (62, 56), (66, 43), (72, 32), (83, 27), (94, 31), (101, 41), (104, 52)], 15, .6, -1, ((.42, .74),)),
             rope([(45, 42), (51, 27), (52, 13), (47, 3), (53, -7)], 10, .5, -1, ((.22, .62),)),
             rope([(30, 75), (19, 80), (10, 85), (3, 82), (-1, 75), (3, 70)], 7, .5, -1, ())]
    legs = [leg([(38, 74), (34, 83), (25, 89), (23, 97)], [17, 9, 4.6, 3.4], 1),
            leg([(56, 74), (66, 82), (60, 90), (65, 97)], [16, 9, 4.6, 3.4], 1)]
    body = U(heap, *[s for s, _ in ropes], *[s for s, _, _ in legs])
    lips, throat, fangs = maw(52, 55, 32, 19, 30, [(.14, .8, 1), (.34, 1.3, 1), (.58, .8, 1), (.80, 1.1, 1), (.24, .7, 0), (.46, 1.2, 0), (.68, .9, 0), (.88, .6, 0)], 7)
    cuts = U(*[c for _, c in ropes], *[l for _, l, _ in legs])
    return [('k', U(body, lips.buffer(1.2))), ('b', cuts.difference(lips.buffer(1.6))), ('k', U(*[s for _, _, s in legs])),
            ('r', lips), ('k', throat), ('b', fangs)]


@motif
def mother():
    """The Black Mother: a hill of twisted black rope on two goat legs and the ropes she stands in, a forest of ropes rising out of her, split by one great fanged mouth."""
    reseed(902)
    heap = S((26, 80), (16, 72), (12, 60), (15, 47), (22, 36), (32, 27), (45, 22), (58, 22), (70, 27), (80, 36), (86, 48), (87, 61), (82, 72), (70, 80), (50, 83))
    ropes = [rope([(26, 74), (17, 60), (17, 44), (24, 30), (22, 16), (12, 8), (2, 10), (-3, 19), (2, 25)], 20, .8, 1, ((.20, .52), (.58, .74))),
             rope([(40, 78), (30, 62), (32, 44), (40, 30), (38, 14), (30, 2), (32, -8), (42, -12)], 20, .8, 1, ((.26, .56), (.62, .74))),
             rope([(54, 80), (50, 62), (54, 44), (60, 28), (60, 14), (66, 2), (76, -3), (82, 3)], 18, .8, -1, ((.34, .60), (.65, .76))),
             rope([(66, 78), (70, 60), (74, 44), (80, 32), (90, 22), (101, 20), (108, 28), (106, 37)], 18, .7, -1, ((.38, .66),)),
             rope([(76, 72), (84, 58), (90, 48), (100, 46), (108, 54), (110, 66)], 13, .6, -1, ((.44, .76),)),
             rope([(48, 40), (46, 26), (48, 12), (54, 2), (50, -8)], 11, .5, 1, ((.22, .62),)),
             rope([(20, 76), (8, 80), (0, 86), (-6, 82), (-8, 74)], 8, .5, -1, ()),
             rope([(44, 80), (42, 90), (35, 97), (28, 96), (26, 91)], 7, .5, -1, ()),
             rope([(55, 81), (56, 91), (62, 98), (68, 98)], 6, .5, 1, ())]
    legs = [leg([(30, 75), (20, 85), (12, 91), (10, 101)], [22, 12, 6, 4.6], -1),
            leg([(68, 76), (79, 86), (72, 94), (77, 103)], [22, 12, 6, 4.6], 1)]
    body = U(heap, *[s for s, _ in ropes], *[s for s, _, _ in legs])
    lips, throat, fangs = maw(52, 56, 46, 27, 26, [(.10, .7, 1), (.26, 1.3, 1), (.44, .7, 1), (.60, 1.1, 1), (.80, .9, 1),
                                                    (.18, .6, 0), (.36, 1.2, 0), (.52, .7, 0), (.70, 1.3, 0), (.88, .7, 0)], 11)
    cuts = U(*[c for _, c in ropes], *[l for _, l, _ in legs])
    return [('k', U(body, lips.buffer(1.3))), ('b', cuts.difference(lips.buffer(1.6))), ('k', U(*[s for _, _, s in legs])),
            ('r', lips), ('k', throat), ('b', fangs)]


@motif
def caul():
    """A caul of the Black Mother's, hurled: a long black birth sac swollen with her young, torn red along its back where one of them is through head first, two tails out of its far end and her bitten cord trailing."""
    reseed(903)
    sac = S((20, 63), (22, 53), (30, 45), (41, 40), (50, 39), (57, 35), (68, 32), (80, 31), (88, 36), (90, 45), (85, 53), (74, 58), (63, 61), (55, 66), (43, 71), (31, 73), (23, 70))
    cord, cord_cut = rope([(22, 62), (12, 64), (5, 73), (7, 83), (15, 86), (21, 81)], 10, .6, -1, ((.10, .46),))
    tails = [rope([(87, 38), (95, 31), (98, 22), (94, 15)], 4.6, .4, 1, ()),
             rope([(89, 46), (98, 49), (104, 57)], 4.0, .4, -1, ())]
    # One of her young through the tear, head first, up and out of the sac's back.
    head = P_((52, 41), (55, 33), (61, 25), (67, 20), (71, 20), (69, 25), (66, 33), (62, 38))
    ears = U(P_((55, 36), (50, 31), (57, 33)), P_((57, 33), (55, 27), (60, 31)))
    paw = taper([(64, 36), (70, 33), (75, 34)], 3.0, .6, 8)
    body = U(sac, cord, head, ears, paw, *[s for s, _ in tails])
    tear = taper([(43, 41), (50, 41), (54, 38), (62, 38), (66, 35), (72, 34)], 3.6, 1.4, 18)
    cuts = U(gouge((25, 57), (38, 45), 3.6, -1.4), gouge((28, 66), (45, 66), 2.6, 1.0), gouge((74, 36), (86, 39), 2.4, -.8),
             gouge((62, 52), (78, 49), 2.0, .8), gouge((57, 33), (64, 26), 1.6, -.5), cord_cut)
    return [('k', body), ('b', cuts.difference(tear.buffer(1.4))), ('r', tear.difference(head.buffer(.6))), ('k', U(head, ears))]

@motif
def grave_young():
    """A grave broken open, and one of the Black Mother's young clawing up out of it: a black heap with a fanged red mouth, its ropes reaching out over the edge."""
    reseed(904)
    earth = furred([(-6, 92), (4, 76), (20, 68), (50, 65), (80, 68), (96, 76), (106, 92), (92, 102), (66, 106), (34, 106), (8, 102)], 5, 7, .1)
    hole = S((16, 86), (24, 76, 'c'), (34, 78), (42, 73, 'c'), (52, 76), (60, 72, 'c'), (70, 78), (80, 76, 'c'), (84, 87), (70, 95, 'c'), (58, 92), (46, 97, 'c'), (34, 92), (22, 95, 'c'))
    lip = hole.buffer(3.0, join_style=2)
    stone = U(P_((84, 22), (92, 20), (90, 68), (80, 68)), P_((72, 33), (104, 28), (104, 37), (73, 42)))
    heap = S((33, 88), (27, 74), (26, 60), (30, 49), (39, 42), (50, 41), (59, 46), (64, 57), (67, 72), (64, 88))
    ropes = [rope([(32, 58), (22, 46), (13, 38), (5, 36), (1, 43)], 11, .6, 1, ((.18, .52),)),
             rope([(44, 44), (44, 30), (50, 18), (60, 12), (70, 14), (74, 22)], 11, .6, -1, ((.22, .56),)),
             rope([(56, 50), (66, 40), (76, 36), (86, 38), (90, 46)], 9, .6, -1, ((.30, .62),)),
             rope([(31, 74), (20, 73), (12, 67)], 7, .5, 1, ()),
             rope([(64, 70), (76, 70), (85, 63)], 6.5, .5, -1, ())]
    above = P_((-20, -30), (130, -30), (130, 84), (70, 88), (56, 85), (44, 89), (30, 85), (-20, 86))
    body = U(heap, *[s for s, _ in ropes]).intersection(above)
    lips, throat, fangs = maw(47, 66, 23, 13, -32, [(.14, .8, 1), (.36, 1.3, 1), (.60, .9, 1), (.84, .7, 1), (.24, .7, 0), (.48, 1.2, 0), (.74, .8, 0)], 5)
    cuts = hatch(earth.buffer(-3).difference(lip.buffer(2)), 22, 5.2, 2, 0, None, .6, .7)
    light = U(*[c for _, c in ropes]).difference(lips.buffer(1.6))
    return [('k', U(earth, stone)), ('b', U(cuts, G((87, 26, 85, 62, 2), (75, 37.4, 101, 32.4, 1.8)))), ('b', lip.difference(hole)), ('r', hole), ('k', hole.buffer(-2.6)),
            ('b', body.buffer(2.2)), ('k', U(body, lips.buffer(1.0))), ('b', light), ('r', lips), ('k', throat), ('b', fangs)]
