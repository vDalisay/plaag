"""What Is in the Well, the Drowned God and the calamities."""
from kit import *
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


def limb(pts, w0, w1, side=1, cups=15, seed=1, start=.06, end=.93):
    """A tentacle along pts: black, cut on the lit edge, cups in bone on the other."""
    L = np.array(spline(pts, closed=False, n=14))
    d = np.gradient(L, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    nr = np.stack([-d[:, 1], d[:, 0]], axis=1) * side
    t = np.linspace(0, 1, len(L))
    w = w1 + (w0 - w1) * (1 - t) ** .85
    skin = taper(pts, w0, w1, n=14)
    qs = []
    a, b = L + nr * w[:, None] / 2, L - nr * w[:, None] / 2
    for i in range(len(L) - 1):
        qs.append(poly([a[i], a[i + 1], b[i + 1], b[i]]))
        qs.append(Point(L[i]).buffer(max(.1, w[i] / 2), 8))
    skin = unary_union(qs)
    r = random.Random(seed)
    rings, holes, cuts = [], [], []
    u = start
    while u < end:
        i = int(u * (len(L) - 1))
        big = w[i] * .25
        c = L[i] + nr[i] * w[i] * .42
        ang = math.degrees(math.atan2(d[i][1], d[i][0]))
        rings.append(ell(c[0], c[1], big * 1.05, big * .86, ang, 18))
        holes.append(ell(c[0] + nr[i][0] * big * .1, c[1] + nr[i][1] * big * .1, big * .56, big * .44, ang, 14))
        u += max(.012, big * 2.25 / max(1e-6, np.linalg.norm(np.diff(L, axis=0), axis=1).sum()))
    u = .03
    while u < .97:
        i = int(u * (len(L) - 1))
        p = L[i] - nr[i] * w[i] * .46
        q = L[i] - nr[i] * w[i] * (.46 - r.uniform(.36, .56)) - d[i] * w[i] * .16
        cuts.append(gouge(tuple(p), tuple(q), max(.7, w[i] * .085), w[i] * .05 * side))
        u += max(.011, w[i] * .17 / np.linalg.norm(np.diff(L, axis=0), axis=1).sum())
    rr = U(*rings)
    return skin, rr, U(*holes), U(*cuts).intersection(skin.buffer(-.5))


def limb_layers(*a, **k):
    skin, rr, hh, cc = limb(*a, **k)
    return [('k', U(skin, rr.buffer(.9))), ('b', U(rr, cc)), ('k', hh)]


@motif
def tentacle():
    """One limb, standing up and curling over."""
    reseed(201)
    return limb_layers([(44, 112), (36, 88), (34, 64), (46, 42), (68, 34), (80, 48), (72, 64), (58, 62), (58, 52), (65, 52)], 27, 2.2, 1, seed=4)


@motif
def greatlimb():
    """One of the great ones, up out of the water and over."""
    reseed(211)
    return limb_layers([(58, 122), (40, 104), (18, 78), (14, 44), (34, 16), (62, 8), (80, 22), (82, 42)], 34, 2.4, 1, cups=18, seed=9, start=.10)


@motif
def blackwater():
    """Where it all comes up: a tongue of black water, cut across."""
    reseed(212)
    edge = S((-34, 60, 'c'), (-14, 52), (10, 55), (34, 48), (50, 51), (68, 47), (92, 55), (114, 51), (134, 60, 'c'), (118, 66), (106, 76, 'c'), (84, 74), (62, 84, 'c'), (44, 76), (22, 82, 'c'), (4, 70), (-18, 70))
    cuts = G((-16, 58, 8, 59, 2.0, 1), (18, 56, 40, 54, 2.0, -1), (56, 56, 84, 58, 2.2, 1), (92, 60, 116, 58, 2.0, -1), (-6, 65, 22, 66, 1.8, 1), (34, 64, 64, 65, 2.2, -1), (76, 66, 102, 65, 1.8, 1), (24, 72, 42, 71, 1.6, 1), (56, 73, 74, 72, 1.6, -1))
    return [('k', edge), ('b', cuts.intersection(edge.buffer(-1.5)))]


@motif
def wellhead():
    """The mouth of a well, from a little above: black water in a ring of stones."""
    reseed(202)
    out = ell(50, 40, 46, 22)
    wall = U(out, P_((4, 40), (96, 40), (92, 84), (8, 84)), ell(50, 84, 42, 16))
    mouth = ell(50, 40, 35, 14.5)
    joints = [G((8, 56, 92, 56, 2.0, 12), (9, 70, 91, 70, 2.0, 13), (11, 83, 89, 83, 2.0, 13))]
    for row, y in enumerate((50, 63, 77)):
        for i in range(5):
            x = 14 + i * 18 + (9 if row % 2 else 0)
            dip = 12 * (1 - ((x - 50) / 44) ** 2)
            if x < 92:
                joints.append(G((x, y + dip - 5, x + .6, y + dip + 8, 2.0)))
    cap = []
    for i in range(16):
        a = 2 * math.pi * i / 16
        cap.append(G((50 + 34 * math.cos(a), 40 + 14.6 * math.sin(a), 50 + 46 * math.cos(a), 40 + 22 * math.sin(a), 1.9)))
    L = flesh(wall, 2.6, lambda x, y: 1 if x > 64 and y > 46 else 0, 1.6, 3.4, 60, U(mouth, mouth.buffer(1.4), out.difference(out.buffer(-1.6)), *joints, *cap))
    return L + [('b', U(gouge((26, 42), (48, 45), 1.8, 2), gouge((50, 36), (74, 38), 1.6, -1), gouge((40, 50), (64, 50), 1.5, 1)))]


@motif
def godeye():
    """The eye in the black water, with the folds of the thing round it."""
    reseed(203)
    ball = S((6, 52, 'c'), (20, 38), (36, 31), (52, 29), (68, 33), (84, 43), (94, 54, 'c'), (82, 66), (66, 72), (48, 73), (30, 69), (16, 61))
    skin = S((-12, 50, 'c'), (4, 30), (24, 14), (50, 8), (76, 14), (97, 32), (112, 54, 'c'), (96, 76), (74, 90), (48, 93), (22, 87), (2, 72))
    folds = []
    for k in range(5):
        s = 1.10 + k * .115
        g = affinity.scale(ball, s, s * (1.0 + k * .09), origin=(50, 51))
        ring = g.buffer(1.5 - k * .12).difference(g.buffer(-.1))
        gaps = U(*[G((50 + 70 * math.cos(a), 51 + 60 * math.sin(a), 50 + 22 * math.cos(a), 51 + 18 * math.sin(a), 3.2)) for a in [R.uniform(0, 6.28) for _ in range(3 + k)]])
        folds.append(ring.difference(gaps))
    iris = ell(51, 50, 18.5)
    spokes = G(*[(51 + 10 * math.cos(a), 50 + 10 * math.sin(a), 51 + 17.4 * math.cos(a), 50 + 17.4 * math.sin(a), 1.5) for a in np.linspace(0, 6.1, 26)])
    pupil = S((36, 50), (40, 44), (51, 47), (62, 44), (66, 50), (62, 56), (51, 53), (40, 56))
    veins = G((9, 53, 26, 47, 1.2, 2), (12, 56, 28, 57, 1.1, -2), (90, 55, 76, 49, 1.2, -2), (86, 60, 74, 60, 1.0, 2), (22, 62, 32, 58, .9, -1), (80, 44, 72, 44, .9, 1))
    lid = hatch(ball.buffer(-2.4), 72, 2.5, 1.2, 0, lambda x, y: 1 if y < 38 - abs(x - 50) * -.14 else 0)
    return [('k', skin), ('b', U(*folds).intersection(skin.buffer(-1.2))), ('k', ball.buffer(2)), ('b', ball.buffer(-1.6)), ('k', lid), ('r', veins.intersection(ball.buffer(-2))), ('k', iris.buffer(1.8).intersection(ball)),
            ('r', iris.intersection(ball.buffer(-1.6))), ('k', spokes.intersection(ball.buffer(-1.6))), ('k', pupil), ('b', gouge((41, 40), (47, 37), 3.2, 1))]


@motif
def cultist():
    """Kneeling, arms thrown up, hood on the ground behind."""
    reseed(204)
    robe = S((6, 98, 'c'), (10, 84), (24, 68), (30, 52), (38, 42), (50, 40), (60, 46), (66, 60), (76, 78), (94, 88), (100, 98, 'c'))
    hood = S((36, 46), (30, 30), (36, 14), (48, 6), (60, 10), (66, 24), (62, 38), (54, 48))
    peak = taper([(40, 12), (28, 8), (18, 14), (10, 10)], 10, 1)
    arms = U(taper([(38, 50), (22, 40), (12, 22), (14, 4)], 12, 6), taper([(60, 50), (76, 38), (84, 20), (82, 2)], 12, 6))
    hands = U(G((14, 8, 8, -6, 3), (14, 8, 14, -8, 3), (14, 8, 21, -5, 3), (82, 6, 76, -7, 3), (82, 6, 82, -10, 3), (82, 6, 89, -6, 3)), ell(14, 5, 4), ell(82, 3, 4))
    face = S((44, 22), (54, 17), (62, 24), (60, 36), (52, 42), (45, 34))
    cuts = G((36, 52, 18, 94, 2.4, 4), (42, 56, 34, 96, 2.2, 2), (50, 58, 50, 97, 2.4), (58, 58, 66, 96, 2.2, -2), (64, 66, 82, 94, 2.4, -3), (20, 36, 15, 16, 2, -1), (78, 34, 82, 14, 2, 1), (38, 18, 46, 11, 1.8, -1), (33, 32, 37, 20, 1.6, -1))
    return [('k', U(robe, hood, peak, arms, hands)), ('b', U(face.buffer(2.6).difference(face), cuts)), ('r', U(ell(50, 28, 2), ell(57, 27, 2)))]


@motif
def comet():
    """The star with its hair on fire, coming down to the left."""
    reseed(205)
    hair, licks = [], []
    for k in range(9):
        u = k / 8 * 2 - 1
        c = np.array([34, 66]) + np.array([.707, .707]) * u * 12
        l = (1 - .42 * abs(u)) * (84 + 10 * (k % 2))
        e = c + np.array([.707, -.707]) * l + np.array([.707, .707]) * u * 16
        m = (c + e) / 2 + np.array([.707, .707]) * (5 if k % 2 else -5)
        m2 = c * .25 + e * .75 + np.array([.707, .707]) * (-4 if k % 2 else 4)
        hair.append(taper([tuple(c), tuple(m), tuple(m2), tuple(e)], 14, .6))
        licks.append((k, taper([tuple(c + (np.array([.707, -.707]) * 16)), tuple(m + (np.array([.707, -.707]) * 3)), tuple(m2)], 5.2 if k % 2 else 3.4, .4)))
    star = []
    for k in range(16):
        a = 2 * math.pi * k / 16 + .1
        r = 31 if k % 2 == 0 else 22
        n = np.array([math.cos(a), math.sin(a)])
        s = np.array([-n[1], n[0]])
        c = np.array([34, 66])
        star.append(P_(tuple(c + n * 8 + s * 4.2), tuple(c + n * r), tuple(c + n * 8 - s * 4.2)))
    st = U(*star, ell(34, 66, 13.5))
    face = G((28, 62, 32, 61, 2.6), (37, 61, 41, 62, 2.6), (34.5, 63, 33.4, 69, 1.6, 1), (29, 74.5, 40, 74.5, 2.2, -2.4))
    return [('k', U(*hair)), ('r', U(*[g for k, g in licks if k % 2])), ('b', U(*[g for k, g in licks if not k % 2])), ('k', st.buffer(2.2)), ('b', U(*star)), ('k', ell(34, 66, 14.6)), ('r', ell(34, 66, 12.4)), ('k', face)]


@motif
def locust():
    """From above and a little behind, wings half open."""
    reseed(206)
    body = S((50, 4), (58, 10), (60, 22), (59, 40), (56, 64), (52, 92, 'c'), (48, 92, 'c'), (44, 64), (41, 40), (40, 22), (42, 10))
    wing = S((56, 26, 'c'), (74, 30), (92, 44), (98, 60), (88, 78), (74, 84), (66, 70), (58, 46))
    wings = U(wing, flip(wing))
    fore = S((57, 24, 'c'), (64, 34), (70, 60), (66, 88), (60, 94), (56, 66))
    fores = U(fore, flip(fore))
    leg = U(taper([(58, 44), (78, 24), (88, 14)], 7, 3.6), taper([(88, 14), (96, 44), (104, 70)], 3.4, 1.4), G((90, 22, 96, 20, 1.6), (92, 32, 98, 30, 1.6), (95, 44, 101, 42, 1.6)), taper([(57, 20), (70, 12), (74, 2)], 3.4, 1.2))
    legs = U(leg, flip(leg))
    feel = U(taper([(53, 6), (60, -6), (72, -12)], 2, .6), taper([(47, 6), (40, -6), (28, -12)], 2, .6))
    veins = G(*[(58, 28 + k * 2, 70 + k * 5, 78 - k * 4, 1.3, 2) for k in range(6)])
    veins = U(veins, flip(veins))
    bands = G(*[(44 + k * .2, 46 + k * 8, 56 - k * .2, 46 + k * 8, 2, 1.4) for k in range(5)])
    head = U(G((45, 18, 55, 18, 1.6, -1.6)), ell(45, 10, 2.2), ell(55, 10, 2.2))
    return [('k', U(legs, feel)), ('k', wings), ('b', wings.buffer(-2.2)), ('k', veins.intersection(wings)), ('k', fores.buffer(1.2)), ('b', G((60, 40, 64, 82, 2, -1), (40, 40, 36, 82, 2, 1)).intersection(fores)), ('k', body.buffer(1.4)), ('b', U(bands, head)), ('r', U(ell(45, 10, 1.2), ell(55, 10, 1.2)))]


@motif
def dancers():
    """Three who cannot stop, hand in hand."""
    reseed(207)
    def one(x, y, s, lean, kick):
        head = ell(x + 6 * lean, y - 34 * s, 7.4 * s, 8.4 * s)
        body = S((x - 8 * s, y - 24 * s), (x + 3 * s + 4 * lean, y - 27 * s), (x + 11 * s, y - 20 * s), (x + 10 * s, y - 2 * s), (x + 17 * s, y + 14 * s, 'c'), (x + 2 * s, y + 10 * s), (x - 15 * s, y + 15 * s, 'c'), (x - 10 * s, y - 4 * s))
        legs = U(taper([(x - 5 * s, y + 8 * s), (x - 7 * s - 8 * kick, y + 22 * s), (x - 2 * s - 14 * kick, y + 36 * s)], 8 * s, 4 * s), taper([(x + 6 * s, y + 8 * s), (x + 16 * s + 6 * kick, y + 14 * s), (x + 10 * s + 18 * kick, y + 28 * s)], 8 * s, 4 * s))
        return head, body, legs
    parts = [one(18, 52, .92, -.9, .6), one(50, 48, 1.05, .3, -.7), one(83, 53, .9, .9, .5)]
    arms = U(taper([(12, 32), (2, 22), (-6, 8)], 6, 3), taper([(24, 33), (32, 18), (38, 26)], 6, 4), taper([(42, 26), (36, 16), (32, 18)], 6, 4), taper([(58, 26), (66, 14), (70, 22)], 6, 4), taper([(76, 33), (70, 20), (67, 18)], 6, 4), taper([(90, 33), (100, 22), (106, 8)], 6, 3))
    k = U(arms, *[g for p in parts for g in p])
    cuts, sores = [], []
    for (x, y, s) in [(18, 52, .92), (50, 48, 1.05), (83, 53, .9)]:
        cuts.append(G((x - 6 * s, y - 20 * s, x - 10 * s, y + 10 * s, 2, 1), (x + 1, y - 18 * s, x, y + 8 * s, 2), (x + 7 * s, y - 16 * s, x + 11 * s, y + 10 * s, 2, -1)))
    masks = [ell(13 + .5, 21, 4.6, 5.4), ell(52, 12.6, 5.4, 6.2), ell(88.4, 22.6, 4.6, 5.4)]
    eyes = U(*[U(ell(x - 1.8, y - 1, 1), ell(x + 1.8, y - 1, 1), ell(x, y + 2.4, 1.5, 1.1)) for x, y in [(13.5, 21), (52, 12.6), (88.4, 22.6)]])
    return [('k', k), ('b', U(*cuts, *masks)), ('k', eyes), ('r', U(ell(50, 44, 2.4), ell(17, 48, 2), ell(84, 50, 2)))]


@motif
def hound():
    """A hound of the Hunt at full stretch, running out of rags."""
    reseed(208)
    body = S((10, 44), (18, 36), (34, 36), (48, 40), (60, 36), (72, 34), (78, 42), (74, 56), (62, 60), (48, 52), (34, 50), (22, 54), (12, 54))
    head = S((70, 36), (78, 28), (86, 22), (96, 22), (108, 28, 'c'), (108, 32, 'c'), (97, 33), (106, 40, 'c'), (103, 43), (92, 40), (84, 44), (76, 48))
    ear = S((85, 24), (76, 14), (66, 12, 'c'), (70, 22), (80, 30))
    legs = U(taper([(18, 48), (6, 60), (-8, 66), (-14, 74)], 12, 3), taper([(24, 50), (16, 68), (4, 78), (2, 86)], 11, 3), taper([(68, 54), (82, 62), (96, 64), (104, 72)], 9, 2.6), taper([(62, 56), (70, 72), (84, 78), (88, 86)], 9, 2.6))
    tail = taper([(12, 44), (-2, 34), (-14, 34), (-20, 24)], 6, .8)
    a = U(body, head, ear, legs, tail)
    rags = U(*[taper([(6 - k * 5, 40 + k * 8), (-10 - k * 3, 42 + k * 9 + (3 if k % 2 else -3)), (-24 - k * 2, 40 + k * 10)], 3.4, .4) for k in range(4)])
    L = flesh(a, 2.3, lambda x, y: 1 if y > 50 and 14 < x < 80 else 0, 1.5, 3.0, 64, U(G((30, 38, 34, 48, 1.8, 1), (40, 40, 42, 50, 1.6, 1), (52, 42, 56, 54, 1.6, 1), (62, 40, 66, 54, 1.8, 1), (97, 34, 104, 33, 1.6), (72, 16, 82, 26, 1.6))))
    return [('k', rags)] + L + [('r', U(ell(91, 27, 2.3), S((98, 34, 'c'), (105, 38), (103, 41), (96, 38))))]


@motif
def huntsman():
    """The horned one, hooded, blowing his horn."""
    reseed(209)
    cloak = S((6, 102, 'c'), (10, 80), (24, 64), (34, 54), (30, 40), (34, 26), (46, 18), (58, 20), (66, 30), (66, 44), (62, 54), (78, 64), (92, 82), (96, 102, 'c'))
    ant = U(taper([(40, 24), (32, 8), (36, -8), (30, -20)], 5.4, 1.2), taper([(34, 10), (24, 4), (18, -8)], 4.2, .8), taper([(35, -4), (44, -8), (48, -18)], 4, .8))
    ant2 = U(taper([(56, 22), (66, 8), (62, -8), (70, -20)], 5.4, 1.2), taper([(64, 10), (76, 6), (84, -6)], 4.2, .8), taper([(63, -2), (56, -8), (54, -18)], 4, .8))
    face = S((46, 30), (56, 28), (64, 36), (60, 48), (52, 52), (46, 42))
    horn = U(taper([(58, 48), (72, 50), (86, 42), (92, 26)], 4, 17))
    bell = ell(92, 24, 9.4, 4.6, 14)
    arm = taper([(44, 70), (60, 72), (74, 54)], 15, 7)
    cuts = G((30, 62, 18, 98, 2.6, 4), (40, 66, 32, 100, 2.4, 2), (52, 80, 52, 102, 2.2), (64, 76, 74, 100, 2.4, -2), (76, 70, 88, 98, 2.4, -3), (36, 28, 34, 44, 2, -2), (46, 22, 56, 23, 1.6, -1), (50, 66, 64, 64, 1.8, 2))
    return [('k', U(ant, ant2).buffer(1.6)), ('b', U(ant, ant2)), ('k', cloak), ('b', U(face.buffer(2.4).difference(face), cuts)), ('r', U(ell(52, 36, 2), ell(59, 37, 2))), ('k', arm.buffer(1.6)), ('b', arm.difference(arm.buffer(-1.4))), ('k', U(horn, bell).buffer(1.8)), ('b', U(horn, bell)), ('k', U(bell.buffer(-1.6), G((66, 46, 69, 54, 1.8), (76, 43, 80, 52, 1.8), (68, 52, 84, 42, 1.4, -1))))]
