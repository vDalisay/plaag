"""The sworn Abominations' own cuts (ADR 0016): the Bone Wyrm and the Pale Rider.
Opus, 2026-12-13."""
from kit import *
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


@motif
def wyrm_skull():
    """A dragon's skull in profile, horned, its jaw dropped wide on the fire in its throat."""
    reseed(301)
    cran = S((10, 46), (13, 33), (24, 24), (40, 22), (56, 27), (72, 33), (86, 37, 'c'), (91, 42), (86, 47, 'c'), (70, 48), (54, 50), (40, 56), (26, 60), (14, 57))
    jaw = S((22, 60), (36, 61), (54, 66), (72, 77), (86, 89, 'c'), (78, 90), (60, 83), (42, 76), (26, 70), (18, 66))
    horn = U(taper([(20, 30), (9, 20), (3, 8), (8, -2)], 10, 1.2), taper([(30, 25), (24, 13), (25, 2), (32, -5)], 7, 1))
    eye = S((30, 34), (38, 30), (46, 34), (45, 42), (37, 45), (30, 41))
    nostril = S((80, 38), (86, 39), (83, 42))
    cheek = S((44, 46), (58, 44), (54, 50), (44, 54))
    up_teeth = U(*[P_((48 + i * 6.2, 48.5 - i * 0.2), (51.5 + i * 6.2, 48 - i * 0.2), (50 + i * 6.2, 56 - (2 if i % 2 else 0))) for i in range(6)])
    low_teeth = U(*[P_((40 + i * 7, 63.5 + i * 2.7), (44 + i * 7, 65 + i * 2.7), (43.5 + i * 7, 56 + i * 2.7 + (2 if i % 2 else 0))) for i in range(6)])
    neck = taper([(16, 58), (8, 68), (2, 80), (-2, 96)], 13, 5)
    notches = G((4, 70, 14, 64, 2.2), (0, 79, 10, 75, 2), (-2, 88, 7, 86, 1.8))
    shade = lambda x, y: 1 if y > 36 + (x - 20) * .12 else 0
    body = U(cran, jaw)
    eye = eye.buffer(1.4)
    L = flesh(body, 3.2, shade, 1.7, 2.9, 30, U(eye, nostril, cheek, G((60, 30, 78, 36, 2.2, -1), (16, 44, 26, 50, 2.4, 1), (30, 64, 54, 70, 2, -1))))
    L = [('k', U(body, horn, neck))] + L[1:] + [('b', U(G((14, 26, 6, 12, 2, .6), (28, 20, 27, 6, 1.6, .4)).intersection(horn), notches.intersection(neck)))]
    # The fire in the throat, out between the jaws in three tongues.
    fire = U(taper([(46, 58), (66, 62), (86, 64), (104, 60)], 13, 1.6, mid=12),
             taper([(52, 60), (70, 70), (88, 80), (102, 82)], 8, 1),
             taper([(54, 56), (72, 54), (90, 50), (100, 44)], 6, 1))
    heart = taper([(52, 59), (68, 62), (84, 63)], 4, .6)
    return [L[0], ('r', fire.buffer(1.4).difference(body)), ('k', fire.buffer(1.4).intersection(body.buffer(1.2)).difference(fire))] + L[1:] + \
        [('k', U(up_teeth, low_teeth).buffer(1.0)), ('b', U(up_teeth, low_teeth)), ('r', fire.difference(U(up_teeth, low_teeth).buffer(1.0))), ('b', heart),
         ('r', ell(39, 38, 2.6))]


@motif
def pale_horse():
    """The pale horse's head, starved to the bone and hung low, bridled, red in its eye."""
    reseed(302)
    head = S((8, 14, 'c'), (24, 4), (40, 12), (50, 26), (62, 44), (74, 62), (84, 78), (87, 88, 'c'), (80, 94), (70, 92), (62, 84), (52, 76), (40, 72), (30, 64), (24, 52), (14, 40), (2, 34, 'c'))
    ears = U(P_((32, 10), (24, -4), (40, 6)), P_((38, 14), (36, -2), (46, 12)))
    eye = S((44, 34), (52, 32), (56, 38), (51, 42), (45, 40))
    nostril = S((78, 80), (84, 82), (82, 86), (77, 85))
    mouth = G((66, 89, 81, 90, 2.4, -1))
    cheek = G((34, 52, 58, 70, 3.2, 3.5), (50, 46, 70, 66, 2, -1))
    neck_ribs = G((8, 22, 20, 44, 2.6, 2), (2, 30, 10, 48, 2.2, 1.5), (16, 18, 28, 36, 1.8, 1.4))
    bridle = U(taper([(46, 22), (58, 34), (58, 46)], 3.4, 3), taper([(58, 44), (66, 58), (74, 72)], 3, 2.6), taper([(40, 52), (56, 46)], 3, 3))
    reins = taper([(74, 72), (60, 82), (40, 92), (18, 98)], 2.4, 2)
    mane = U(*[taper([(10 + i * 7, 8 + i * 3.4), (2 + i * 7, 0 + i * 2), (-6 + i * 6, -4 + i * 1.6)], 10, .8) for i in range(5)])
    eye = S((41, 29), (53, 27), (59, 37), (53, 45), (43, 42)).buffer(1.0)
    hollow = S((34, 50), (46, 52), (60, 64), (66, 74), (54, 70), (40, 62))
    shade = lambda x, y: 1 if y > 8 + x * 0.98 or x < 22 else 0
    L = flesh(U(head, ears), 3.2, shade, 1.6, 2.9, 40, U(eye, nostril, mouth, hollow, neck_ribs))
    return L + [('k', U(bridle.buffer(.6), reins.buffer(.6), mane)), ('b', G((48, 25, 56, 33, 1, .4), (60, 48, 66, 58, .9, .3), (10, 8, 2, 2, 1.4), (24, 14, 16, 6, 1.4))), ('r', ell(51, 36, 3.0))]


@motif
def sickle():
    """Death's sickle: a broad crescent off a short haft, blood at its point."""
    reseed(303)
    haft = taper([(16, 98), (22, 86), (30, 72), (36, 62)], 8.6, 7)
    pts_o, pts_i = [], []
    cx, cy, r = 56, 44, 30
    for k in range(25):
        t = k / 24
        a = math.radians(215 - 205 * t)
        w = 18 * math.sin(math.pi * t ** .55) ** .9 + 1.5 * (1 - t)
        pts_o.append((cx + (r + w) * math.cos(a), cy - (r + w) * math.sin(a)))
        pts_i.append((cx + r * math.cos(a), cy - r * math.sin(a)))
    blade = poly(pts_o + pts_i[::-1])
    collar = S((30, 62), (40, 58), (42, 66), (34, 70))
    edge = taper(pts_i[2:21:2], 2.6, .6)
    cuts = G((24, 92, 32, 72, 1.8, .5), (40, 14, 66, 10, 2.2, -1.5), (76, 18, 88, 36, 1.8, -1))
    blood = taper(pts_i[17:25], 3.6, 1.2).intersection(blade.buffer(1.0))
    drop = S((73, 88), (77, 96), (73, 100), (69, 96))
    body = U(haft, blade, collar)
    return [('k', body), ('b', U(edge, cuts).intersection(body)), ('r', U(blood, drop))]




def _lick(o, d, L, w, wave, curl, k0=0.0, k1=1.0, n=7):
    """One tongue of fire from o along unit d, L long and w at its belly, waving and curling at its tip."""
    nx, ny = -d[1], d[0]
    pts = []
    for j in range(n):
        t = k0 + (k1 - k0) * j / (n - 1)
        side = wave * math.sin(math.pi * 1.6 * t) * t + curl * t ** 3
        pts.append((o[0] + d[0] * L * t + nx * side, o[1] + d[1] * L * t + ny * side))
    return taper(pts, w * .55, .5, mid=w)


@motif
def burning_ground():
    """The street burning where the gout has passed: tongues standing off scorched ground, bone at their roots."""
    reseed(304)
    up = (0.0, -1.0)
    spec = [(4, 40, 14, 3, -7), (17, 62, 17, -4, 9), (31, 44, 15, 4, -8), (45, 78, 20, -5, 10), (60, 52, 16, 4, -9), (73, 70, 18, -4, -10), (87, 46, 15, 3, 8), (98, 58, 14, -3, -7)]
    fl = U(*[_lick((x, 86), up, h, w, wv, c) for x, h, w, wv, c in spec], P_((-6, 70), (106, 70), (106, 90), (-6, 90)))
    hearts = U(*[_lick((x, 84), up, h * .42, w * .42, wv * .5, c * .2) for x, h, w, wv, c in spec if h > 50])
    ground = S((-6, 82), (20, 80), (44, 82), (70, 79), (106, 82), (106, 104), (-6, 104))
    cracks = G((4, 92, 30, 90, 1.8, .6), (38, 94, 66, 91, 2, -.6), (72, 92, 98, 93, 1.6, .5))
    sparks = U(*[ell(x, y, r) for x, y, r in [(26, 18, 1.8), (58, 10, 1.4), (36, 32, 1.3), (82, 20, 1.6), (92, 10, 1.2), (8, 30, 1.3)]])
    return [('k', U(fl.buffer(2.2), ground, sparks.buffer(1.1))), ('r', U(fl.difference(ground), sparks)), ('b', U(hearts.difference(ground.buffer(-3)), cracks.intersection(ground)))]


@motif
def fire_fan():
    """A gout swept wide: tongues fanning out from one point, bone at the root where it is hottest."""
    reseed(305)
    o = (2, 56)
    spec = [(-40, 84, 15, 4, 8), (-25, 98, 18, -5, -9), (-10, 92, 19, 5, 9), (5, 104, 20, -5, -10), (19, 94, 19, 5, 9), (33, 100, 17, -4, -9), (46, 80, 14, 4, 7)]
    dirs = [(math.cos(math.radians(a)), math.sin(math.radians(a))) for a, *_ in spec]
    fl = U(*[_lick(o, d, L, w, wv, c) for d, (_, L, w, wv, c) in zip(dirs, spec)], ell(o[0] + 10, o[1], 14, 18))
    heart = U(*[_lick(o, d, L * .5, w * .44, wv * .4, c * .1, 0.04) for d, (_, L, w, wv, c) in zip(dirs, spec) if L > 90], ell(o[0] + 8, o[1], 7, 9))
    return [('k', fl.buffer(2.2)), ('r', fl), ('b', heart.intersection(fl.buffer(-2.4)))]


@motif
def snapped_chain():
    """An oath broken: a chain torn apart, its two ends flung up, red at the break."""
    reseed(306)
    L = []
    dark = []
    for side in (-1, 1):
        for j in range(4):
            x = 50 + side * (14 + j * 13.5)
            y = 38 + j * 12.5
            rot = side * (-42) + (0 if j % 2 else side * 90 * 0.0)
            o = ell(x, y, 12.5, 7.6 if j % 2 == 0 else 4.4, -side * 42).difference(ell(x, y, 7.6, 3.0 if j % 2 == 0 else 0.1, -side * 42))
            if j == 0:
                # The burst link, torn open where it held the other half.
                o = o.difference(P_((x - side * 2, y - 14), (x - side * 16, y - 12), (x - side * 16, y + 4), (x - side * 4, y + 2)))
            dark.append(o)
    k = U(*dark)
    cuts = G(*[(50 + sd * (8 + j * 13.5), 33 + j * 12.5, 50 + sd * (17 + j * 13.5), 29 + j * 12.5, 1.8, -sd * .8) for sd in (-1, 1) for j in range(0, 4, 2)])
    sparks = U(P_((47, 14), (52, 2), (51, 16)), P_((54, 18), (64, 10), (57, 21)), P_((40, 20), (34, 8), (44, 18)), P_((50, 24), (49, 30), (53, 26)))
    ends = U(ell(38, 31, 2.6), ell(62, 31, 2.6))
    return [('b', k.buffer(1.6)), ('k', k), ('b', cuts.intersection(k.buffer(.6))), ('k', sparks.buffer(1.1)), ('r', U(sparks, ends))]


@motif
def wyrm_egg():
    """A black egg on a heap of bones, the Wyrm's skull grown into its shell in profile, a red crack in its crown."""
    reseed(303)
    egg = ell(48, 50, 31, 39, -14, 60)
    heap = S((4, 92), (14, 84), (26, 83), (38, 87), (52, 85), (66, 87), (80, 83), (94, 87), (100, 95), (86, 99), (60, 98), (34, 99), (10, 99))
    bones = U(taper([(8, 91), (20, 86), (30, 88)], 3.4, 2.4), taper([(72, 90), (84, 85), (96, 91)], 3.0, 2.2), taper([(40, 95), (52, 92), (62, 94)], 2.6, 1.6),
              ell(7, 91, 2.6), ell(31, 88, 2.4), ell(96, 91, 2.4), ell(71, 91, 2.2))
    # The shell is lit down its left flank in long cuts that follow the curve.
    lit = lambda x, y: 1.0 if x < 34 - 0.22 * (y - 50) - 0.004 * (y - 50) ** 2 else 0.0
    shine = hatch(egg.buffer(-2.0), 74, 3.0, 1.7, 0, lit, -1.2, .95, 11)
    # The skull in profile, half sunk in the shell: brow, socket, snout, the jaw shut.
    k = lambda pts: [(24 + x * 0.64, 22 + y * 0.64) + tuple(rest) for x, y, *rest in pts]
    cran = S(*k([(10, 46), (13, 33), (24, 24), (40, 22), (56, 27), (72, 33), (86, 37, 'c'), (91, 42), (86, 47, 'c'), (70, 48), (54, 50), (40, 56), (26, 60), (14, 57)]))
    jaw = S(*k([(22, 60), (36, 61), (54, 62), (70, 60), (84, 52, 'c'), (80, 58), (62, 68), (44, 70), (28, 68), (18, 64)]))
    skull = U(cran, jaw).intersection(egg.buffer(-1.4))
    horn = taper([(36, 40), (27, 32), (22, 20), (26, 8)], 7.0, 1.0)
    socket = S(*k([(30, 34), (38, 30), (46, 34), (45, 42), (37, 45), (30, 41)]))
    nostril = S(*k([(80, 38), (86, 39), (83, 42)]))
    teeth = U(*[P_((54 + i * 4.0, 53.6 - i * 0.6), (56.8 + i * 4.0, 53.4 - i * 0.6), (55.8 + i * 4.0, 58.6 - i * 0.6 - (1.4 if i % 2 else 0))) for i in range(5)])
    shade = lambda x, y: 1 if y > 50 + (x - 40) * 0.1 else 0
    face = flesh(skull, 2.0, shade, 1.2, 2.5, 28, U(socket.buffer(1.0), nostril, G((40, 52, 50, 56, 1.4, .5), (60, 44, 72, 47, 1.2, -.3))))
    crack = taper([(52, 12), (48, 18), (53, 22), (49, 29), (52, 33)], 3.4, 1.0)
    branch = U(taper([(48, 18), (41, 20), (37, 17)], 2.0, .6), taper([(53, 22), (60, 21), (64, 25)], 1.8, .5))
    red = U(crack, branch).intersection(egg)
    return [('k', U(egg, heap)), ('b', bones.difference(egg)), ('b', shine.difference(skull.buffer(2.4)).difference(horn.buffer(1.6)))] + face + \
        [('b', horn.buffer(1.2)), ('k', horn), ('b', G((33, 36, 25, 20, 1.8, -.8))),
         ('k', teeth.buffer(.8)), ('b', teeth), ('k', red.buffer(1.2)), ('r', red), ('r', ell(48, 47.5, 1.9))]


@motif
def caffa_dead():
    """One of Caffa's plague dead in its linen shroud, coming down head first over the walls, bound with rope."""
    reseed(304)
    # Feet up at the left, the head down at the right: ankles, knees, hips, shoulders, the neck, the head.
    shroud = S((4, 16), (6, 6), (12, 2), (17, 10, 'c'), (24, 2), (31, 6), (36, 18), (48, 28), (62, 38), (72, 48), (78, 58), (80, 64), (86, 66), (94, 72), (98, 82), (94, 92, 'c'),
               (84, 96), (76, 90), (72, 82), (66, 76), (54, 70), (40, 58), (26, 44), (16, 32), (8, 24))
    shade = lambda x, y: 1 if (y - 0.86 * x) > 6 - 0.05 * x else 0
    L = flesh(shroud, 2.6, shade, 1.5, 2.9, 132, None, 9)
    # Rope at the ankles, knees, hips and chest, off true, its end loose.
    rope = U(*[taper([(x - 7, y + 9), (x, y + 1), (x + 8, y - 8)], 2.8, 2.4) for x, y in [(20, 20), (38, 36), (56, 52), (72, 64)]],
             taper([(72, 64), (80, 52), (88, 46), (86, 38)], 2.2, .7)).intersection(shroud.buffer(2.6))
    # The face pressed through the linen: brow, the dark of a mouth.
    face = U(G((84, 74, 93, 82, 2.6, .8), (80, 84, 88, 91, 2.2, -.5)), S((86, 84), (90, 82), (92, 87), (88, 89)))
    # A black hand out of the wrap, and the stains of the sores coming through.
    hand = U(taper([(50, 62), (44, 72), (41, 80)], 7.0, 5.0), P_((36, 77), (29, 84), (35, 83), (32, 91), (37, 86), (38, 94), (41, 86), (46, 90), (45, 79)))
    sores = U(ell(46, 42, 2.8, 2.2, 30), ell(62, 50, 2.0), ell(30, 30, 1.8), ell(70, 72, 2.2))
    streaks = G((-2, 22, 4, 34, 2.4, .5), (2, 0, 4, 2, 0), (8, 30, 12, 42, 2.0, .4), (28, 0, 36, 4, 1.6, .2), (-4, 2, 2, 8, 2.0, .3))
    flies = U(*[ell(x, y, 1.6) for x, y in [(56, 18), (66, 26), (98, 58), (58, 92), (24, 64)]])
    return [('k', U(streaks, flies))] + L + [('k', rope.buffer(.5)), ('k', face), ('k', hand.buffer(.5)), ('r', sores), ('r', G((36, 82, 40, 88, 1.2)))]
