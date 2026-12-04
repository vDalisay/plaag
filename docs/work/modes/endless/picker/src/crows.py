"""The Murder and the Great Crow (the crow build): four Perks and the plate.

A crow is one black mass with a heavy hooked beak, fingered wings that end
blunt, and a ragged tail. The light is a few long cuts along the leading
edge and the beak. Red is the Starstone's speck in the eye, and what the
beak brings away."""
from kit import *
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


def V(x, y):
    return np.array([x, y], float)


def unit(deg):
    a = math.radians(deg)
    return np.array([math.cos(a), math.sin(a)])


def T(p):
    return tuple(float(v) for v in p)


def wing(sh, wr, back, fan, lens, w=6.0, hang=(10, 16), secs=6, bend=0.0):
    """One wing: the arm from shoulder `sh` to wrist `wr`, its trailing edge
    hanging towards `back` (degrees) in `secs` blunt secondaries, and the hand:
    fingers fanned from fan[0] to fan[1] degrees, `lens` long (negative: torn).
    Returns (ink, cuts)."""
    sh, wr = V(*sh), V(*wr)
    b = unit(back)
    n = len(lens)
    parts, cuts = [], []
    span = wr - sh
    side = np.array([-span[1], span[0]]) / max(1e-6, np.linalg.norm(span))
    if side.dot(b) < 0:
        side = -side
    mid = (sh + wr) / 2 - side * bend
    tw = wr + b * (n * w * .34)
    ts = sh + b * hang[0]
    parts.append(poly(spline([T(sh), T(mid), T(wr), T(tw), T((tw + ts) / 2 + b * 2), T(ts)], closed=True, n=6)))
    parts.append(taper([T(sh), T(mid), T(wr)], 7.5, 4.2))
    for i, L in enumerate(lens):
        deg = fan[0] + (fan[1] - fan[0]) * i / max(1, n - 1)
        d = unit(deg)
        root = wr + b * (i * w * .34) - d * 3
        bow = np.array([-d[1], d[0]]) * (abs(L) * .05)
        tip = root + d * abs(L)
        parts.append(taper([T(root), T(root + d * abs(L) * .55 + bow), T(tip)], w * 1.05, w * (.70 if L < 0 else .46)))
        if i in (1, 3) and abs(L) > 12:
            cuts.append(gouge(T(root + d * abs(L) * .22 + bow * .4), T(root + d * abs(L) * .80 + bow), 1.9, .4))
    for j in range(secs):
        t = (j + .5) / secs
        base = tw * (1 - t) + ts * t
        l = hang[1] * [0.62, 0.95, 0.55, 0.88, 1.0, 0.70, 0.82, 0.60][j % 8]
        d = b * .85 + (wr - sh) / max(1e-6, np.linalg.norm(wr - sh)) * (-.25)
        parts.append(taper([T(base - b * 3), T(base + d * l)], w * 1.0, w * .62))
    # The light along the leading edge, longest at the wrist, and the covert row.
    cuts.append(gouge(T(sh * .82 + wr * .18 + side * 1.2), T(sh * .10 + wr * .90 + side * 1.0), 2.6, -bend * .25))
    cuts.append(gouge(T(sh * .55 + wr * .45 + side * 4.6), T(sh * .12 + wr * .88 + side * 3.8), 1.8, -bend * .2))
    for t, l in ((.30, 5.5), (.52, 4.0), (.72, 5.0)):
        p = sh * (1 - t) + wr * t + side * 7.2
        cuts.append(gouge(T(p), T(p + b * l), 1.7))
    return U(*parts), U(*cuts)


def head(at, deg, s=1.0, gape=0.0):
    """A crow's head facing `deg`, the beak heavy and hooked. (ink, cuts, red)."""
    o = V(*at)
    f = unit(deg)
    up = np.array([f[1], -f[0]])
    if up[1] > 0:
        up = -up

    def P(a, b):
        return T(o + (f * a + up * b) * s)
    skull = poly(spline([P(-9, 1), P(-6, 7), P(2, 8.5), P(7, 5), P(9, -2), P(4, -7), P(-4, -7), P(-9, -4)], n=8))
    beak = poly(spline([P(5, 6.5, ), P(14, 5.0), P(22, 2.2), P(27, -1.8, ), P(28, -5.5) + ('c',), P(24, -2.6), P(16, -1.0 - gape * 4), P(7, -3.0, )], n=8))
    jaw = poly(spline([P(6, -2.6), P(16, -2.4 - gape * 5), P(23, -4.0 - gape * 8, ), P(15, -5.0 - gape * 5), P(6, -6)], n=6)) if gape else Polygon()
    cuts = U(gouge(P(8, 4.6), P(23, 1.0), 2.2 * s, .3 * s), gouge(P(-3, 6.2), P(4.5, 6.4), 1.6 * s, .6 * s))
    eye = ell(*P(1.4, 2.4), 1.9 * s)
    red = U(eye, poly([P(8, -1.4), P(17, -1.8 - gape * 3.4), P(15, -3.6 - gape * 4.4), P(8, -3.2)]) if gape else Polygon())
    return U(skull, beak, jaw), cuts, red


def tail(root, deg, long, wide, reach=(1.0, .78, 1.10, .62, .96), s=1.0):
    """One wedge, its end ragged and one feather gone: (ink, cut)."""
    o = V(*root)
    f = unit(deg)
    n = np.array([-f[1], f[0]])
    pts = [T(o - n * 3.2 * s)]
    k = len(reach)
    for i, r in enumerate(reach):
        u = (i / (k - 1) - .5) * 2
        tip = o + f * long * r * s + n * u * wide * s
        pts.append(T(tip - n * wide * s * .20))
        pts.append(T(tip + n * wide * s * .20))
        if i < k - 1:
            u2 = ((i + .5) / (k - 1) - .5) * 2
            pts.append(T(o + f * long * min(r, reach[i + 1]) * .88 * s + n * u2 * wide * s))
    pts.append(T(o + n * 3.2 * s))
    g = P_(*pts)
    cut = gouge(T(o + f * 3 * s + n * 1.2 * s), T(o + f * long * .80 * s + n * wide * .30 * s), 1.8 * s, .3)
    return g, cut


def crow_side(pose='up', seed=1):
    """A crow in flight from the side, facing right, about 90 units long."""
    reseed(seed)
    body = furred(spline([(78, 34), (68, 31), (58, 35), (46, 40), (34, 44), (28, 46, 'c'), (29, 56, 'c'), (40, 59), (54, 59), (66, 56), (75, 49)]), 2.2, 3.2, .7, [(.70, .98)])
    hd, hcut, hred = head((76, 41), -6, 1.0)
    tl, tc = tail((32, 51), 184, 24, 5.0, (1.0, .92, 1.04, .84, .94))
    if pose == 'up':
        far = wing((54, 40), (44, 12), 180, (-118, -168), [22, 26, -16, 22, 17], 5.4, (8, 12), 5, 2)
        near = wing((60, 42), (56, 8), 182, (-104, -160), [26, 31, -19, 27, 21], 6.4, (12, 15), 6, 3)
    elif pose == 'down':
        far = wing((54, 44), (50, 70), 182, (112, 152), [22, 26, 20, -14, 17], 5.4, (8, 12), 5, -2)
        near = wing((60, 46), (60, 80), 184, (106, 156), [26, 30, 24, -16, 20], 6.4, (12, 15), 6, -3)
    else:  # 'stoop': the wings thrown back and open in a V behind it
        far = wing((56, 40), (40, 18), 170, (-150, -186), [30, 34, -22, 28, 22], 5.6, (8, 12), 5, 2)
        near = wing((58, 48), (38, 62), 176, (170, 200), [32, 37, 28, -22, 24], 6.4, (10, 13), 6, -2)
    mass = U(body, hd, tl)
    bcut = G((70, 36.5, 52, 41, 2.4, -1.4), (56, 44, 40, 48, 1.8, -1))
    return [('k', far[0]), ('b', far[1]), ('b', mass.buffer(1.5)), ('k', mass), ('b', U(hcut, tc, bcut)), ('r', hred),
            ('b', near[0].buffer(1.5)), ('k', near[0]), ('b', near[1])]


@motif
def crow_up():
    return crow_side('up', 401)


@motif
def crow_down():
    return crow_side('down', 402)


@motif
def crow_stoop():
    """Carrion Call: the Murder falling on someone, beaks first."""
    big = ML(crow_side('stoop', 403), .86, .86, 38, -8, -12)
    small = ML(crow_side('stoop', 404), .34, .34, 44, 32, -38)
    # Who it falls on: hooded, turning away, an arm thrown up.
    reseed(406)
    cloak = S((60, 108), (62, 94), (68, 84), (80, 78), (94, 80), (102, 92), (106, 108))
    hood = S((74, 86), (72, 76), (77, 68), (86, 62, 'c'), (90, 70), (96, 82))
    arm = U(taper([(72, 90), (62, 80), (58, 70)], 7.0, 4.6), ell(58, 67, 3.6, 3.2))
    face = S((76, 76), (80, 73), (85, 76), (83, 82), (77, 82))
    cuts = G((66, 100, 72, 88, 2.0, -1), (76, 104, 80, 92, 1.8), (96, 90, 100, 104, 1.6, 1), (88, 66, 94, 78, 1.8, 1))
    person = U(cloak, hood, arm)
    return small + [('b', person.buffer(1.5)), ('k', person), ('b', U(cuts, face.buffer(1.6))), ('k', face), ('b', U(ell(78.6, 77.4, .9), ell(82.2, 77.8, .9)))] + big


@motif
def crow_roofs():
    """Black Wings: one on the ridge, one off it, plague going roof to roof."""
    reseed(407)
    roof = P_((-6, 104), (-6, 84), (30, 56), (66, 84), (66, 104))
    roof2 = P_((56, 104), (56, 92), (84, 70), (110, 92), (110, 104))
    tiles = U(G((30, 60, 0, 86, 2.2), (30, 60, 60, 84, 1.6), (12, 84, 12, 104, 1.6), (44, 84, 44, 104, 2.0), (84, 74, 62, 92, 1.4), (84, 74, 106, 92, 2.0), (76, 92, 76, 104, 1.6)),
              hatch(P_((-4, 88), (30, 62), (60, 86), (64, 104), (-4, 104)), 112, 4.6, 1.5, 2.0, lambda x, y: 1 if x < 30 else 0, .4, .9))
    # A crow on the ridge, standing: wings shut, beak to the sky.
    reseed(409)
    sit = U(S((26, 56), (20, 52), (16, 44), (20, 36), (30, 32), (38, 36), (40, 44), (36, 52)), tail((20, 50), 150, 18, 4.4, s=1.0)[0])
    hd, hcut, hred = head((34, 30), -40, .52)
    legs = U(taper([(28, 52), (29, 58)], 2.4, 1.6), taper([(32, 52), (33, 58)], 2.4, 1.6))
    sitc = G((34, 38, 22, 48, 2.0, -1), (24, 40, 18, 48, 1.4))
    flyer = ML(crow_side('up', 410), .58, .58, -8, 22, -26)
    drops = U(S((70, 44), (73, 49), (71, 53), (68, 49)), S((64, 56), (66, 60), (64, 63), (62, 60)), ell(58, 68, 1.6, 2.0))
    return [('k', U(roof, roof2)), ('b', tiles), ('b', U(sit, hd, legs).buffer(1.4)), ('k', U(sit, hd, legs)), ('b', U(sitc, hcut)), ('r', hred)] + flyer + [('r', drops)]


@motif
def crow_peck():
    """Eye-Pecker: the head, and on the point of its beak someone's eye."""
    reseed(411)
    neck = furred(spline([(-2, 106), (-4, 76), (4, 54), (18, 42), (34, 38), (46, 44), (50, 60), (46, 80), (40, 106)]), 3.4, 4.2, .8, [(.62, .98)])
    hd, hcut, hred = head((34, 40), 12, 2.05)
    nc = G((8, 70, 14, 96, 2.6, 1), (16, 62, 22, 84, 2.0, 1), (24, 54, 28, 70, 1.6, .5), (36, 50, 30, 62, 1.6, -.5))
    ball = ell(86, 60, 9)
    iris = ell(84, 59, 4.8)
    pupil = ell(83.5, 58.6, 2.3)
    string = taper([(84, 68), (81, 76), (85, 84), (82, 94)], 3.2, .8)
    drops = U(S((82, 97), (84, 101), (82, 104), (80, 101)), ell(90, 74, 1.4, 1.8))
    shine = gouge((80, 53), (85, 51.5), 1.6, .4)
    ink = U(neck, hd)
    return [('k', ball.buffer(2.2)), ('b', ball), ('k', iris), ('k', U(pupil, hatch(ball, 70, 2.6, 1.0, 0, lambda x, y: 1 if x > 89 or y > 64 else 0))), ('b', shine), ('r', U(string, drops)),
            ('b', ink.buffer(1.4)), ('k', ink), ('b', U(nc, hcut)), ('r', hred)]


@motif
def crow_tear():
    """Carrion Feast: standing on what it eats, pulling a strip off."""
    reseed(412)
    body = furred(spline([(70, 20), (78, 30), (80, 46), (72, 62), (58, 70), (42, 70), (30, 64), (26, 54), (34, 42), (48, 34), (60, 26)]), 2.6, 3.6, .8, [(.30, .70)])
    tl, tc = tail((76, 46), -36, 30, 7, (1.0, .74, 1.08, .66, .90))
    hd, hcut, hred = head((30, 52), 148, 1.12)
    legs = U(taper([(52, 68), (50, 80), (46, 86)], 4.4, 2.4), taper([(60, 68), (62, 80), (64, 86)], 4.4, 2.4))
    toes = G((46, 86, 38, 88, 2.4), (46, 86, 44, 92, 2.4), (64, 86, 72, 88, 2.4), (64, 86, 62, 92, 2.4), (46, 86, 50, 89, 2.0), (64, 86, 60, 89, 2.0))
    strip = taper([(8, 60), (6, 70), (12, 80), (10, 92)], 3.8, 5.4)
    # The folded wing told by its cuts only: the leading edge and the long primaries.
    cuts = G((72, 26, 56, 38, 2.6, 1), (64, 34, 44, 46, 2.2, 1.2), (74, 40, 90, 34, 1.8, -.6), (66, 46, 86, 42, 1.6, -.4), (58, 52, 70, 50, 1.4))
    ink = U(body, tl, hd, legs, toes)
    return [('b', ink.buffer(1.5)), ('k', ink), ('b', U(cuts, hcut, tc)), ('r', U(hred, strip))]


@motif
def great_crow():
    """The plate: a crow of crows over a tiny street, its wings past the page."""
    reseed(413)
    body = furred(spline([(50, 22), (59, 28), (62, 42), (60, 56), (55, 66), (45, 66), (40, 56), (38, 42), (42, 28)]), 2.8, 3.4, .9, [(.0, .22), (.78, 1.0)])
    hd, hcut, hred = head((50, 20), -34, 1.45)
    tl, tc = tail((50, 62), 92, 22, 15, (1.0, .92, 1.05, .80, .96), 1.0)
    right = wing((58, 34), (96, 14), 100, (-40, 24), [30, 38, -22, 33, 27], 7.8, (20, 22), 9, 6)
    left = wing((42, 36), (4, 18), 80, (220, 156), [28, 36, 31, -20, 25], 7.6, (19, 21), 9, -6)
    eye = ell(*hred.centroid.coords[0], 2.9)
    mass = U(body, hd, tl, right[0], left[0])
    bcut = G((54, 28, 58, 46, 2.8, -1), (56, 48, 54, 60, 2.0), (46, 32, 44, 42, 1.6, .5))
    # The street under it, tiny: a row of gables and lit doors, its shadow on them.
    houses, doors = [], []
    x = -26
    for k, (w, h, r) in enumerate([(11, 5, .5), (8, 7, .7), (12, 4.5, .45), (9, 6, .65), (11, 5, .5), (8, 7.5, .75), (12, 4.5, .5), (10, 6, .6), (11, 5.5, .55)] * 2):
        if x + w > 128:
            break
        g = 121 - h
        houses.append(P_((x, 126), (x, g), (x + w * .45, g - w * r), (x + w, g), (x + w, 126)))
        if k % 3 != 1:
            doors.append(P_((x + w * .30, 126), (x + w * .30, 122.6), (x + w * .44, 122.6), (x + w * .44, 126)))
        if k % 2:
            doors.append(P_((x + w * .60, g + 1.2), (x + w * .76, g + 1.2), (x + w * .76, g + 2.8), (x + w * .60, g + 2.8)))
        x += w + (1.8 if k % 2 else 0.8)
    street = U(*houses)
    lit = hatch(street.buffer(-1.4), 128, 3.0, 1.3, 0, lambda x, y: 1 if (x - 50) ** 2 > 2900 else 0)
    shade = hatch(P_((-30, 124), (-30, 100), (130, 100), (130, 124)), 128, 2.2, 1.4, 0, lambda x, y: 1 if (x - 50) ** 2 < 2600 else 0).difference(street.buffer(1))
    return [('k', U(street, shade)), ('b', U(*doors, lit)), ('b', mass.buffer(1.6)), ('k', mass),
            ('b', U(right[1], left[1], bcut, tc, hcut)), ('k', eye.buffer(1.4)), ('r', eye)]