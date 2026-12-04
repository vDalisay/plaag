"""Plate 4. His daughter would not.

Her land, burnt. A black ceiling of smoke drives off the keep across the whole sky,
gouged in long diagonals; under it a band of fire-lit sky, cut with the wind, where the keep stands broken
on its crag with fire in its windows. Near us the ground is black ash in ridges; her
banner lies in it on its broken staff. In a little light in the ash lies her circlet,
half sunk and broken: a slim beaded band, two small uneven points, a little setting
with its stone in the Church's ink, the same circlet the Archangel wears. She is not shown."""
from common import *

KEEP = (880.0, 300.0)        # the crag's top, under the keep
HOR = 318.0                  # the far edge of the fields
CIRC = (372.0, 536.0)        # the circlet's middle, in the ash
CS = 1.15                    # its size
DRIFT = math.radians(188)    # the smoke goes this way: left and a little up


def smoke_edge(x):
    """The smoke's underside: it leaves the great tower's broken top and sags as it
    spreads away left."""
    u = clamp((858 - x) / 858.0)
    return 66 + 150 * u ** 0.6 + 14 * math.sin(x * 0.011 + 1.0) * u + 7 * math.sin(x * 0.031) * u


def smoke_poly():
    top = [(-12, -12), (1215, -12), (1215, 0), (1060, -6), (960, 10), (900, 30), (872, 52)]
    under = []
    for x in range(860, -16, -4):
        # billows: little bellies hanging off the underside
        u = clamp((858 - x) / 858.0)
        b = (16 * max(0, math.sin(x * 0.019 + 0.6)) ** 1.5 + 9 * max(0, math.sin(x * 0.047 + 2.0)) ** 2 + 4 * math.sin(x * 0.13)) * u ** 0.7
        under.append((x, smoke_edge(x) + b))
    return top + under


def back():
    b = Block()
    r = random.Random(40)
    # ---- the sky under the smoke: lit from below by the fire, palest by the keep
    def sky_light(x, y):
        d = math.hypot((x - KEEP[0]) * 0.55, (y - (HOR - 10)) * 1.4)
        return min(0.86, 0.18 + 0.5 * smooth(60, HOR - 30, y) + 0.42 * clamp(1.15 - d / 330.0))

    # cut with the wind: long gouges streaming off the keep to the left, billowing
    nz = Noise(41, 130, sy=46)
    F = lambda x, y: y - 0.13 * x - 26 * nz(x, y)
    wind_sky(b, None, sky_light, field_flow(F, base=math.pi), 42, spacing=6.0, length=(80, 240), box=(-10, 40, 1220, HOR - 24))
    # ---- the smoke: one black ceiling, its gouges running with the wind
    sm = rough(smoke_poly(), 1.6, 43, 3)
    b.poly(sm, INK)
    d = np.array([math.cos(DRIFT), math.sin(DRIFT)])
    n = np.array([-d[1], d[0]])
    src = np.array([868.0, 60.0])
    curves = []
    for k in range(64):
        v = -110 + k * 3.6 + r.uniform(-1.0, 1.0)
        pts = []
        for u in np.arange(-40, 1100, 6):
            spread = 1 + u / 700.0                         # the smoke widens as it goes
            p = src + d * u + n * (v * spread + 9 * math.sin(u * 0.012 + k * 0.7) + 4 * math.sin(u * 0.041 + k)) + np.array([0, 0.00003 * u * u])
            pts.append(tuple(p))
        curves.append(pts)
    smask = Image.new('L', b.size, 0)
    ImageDraw.Draw(smask).polygon(b.P(sm), fill=255)
    under = smoke_edge
    streaks = Noise(44, 70, sy=9)

    def smoke_light(x, y):
        # lit along its underside, most by the keep, and in long torn streaks above
        below = clamp(1 - (under(x) - y) / 60.0)
        near = clamp(1.2 - math.hypot(x - KEEP[0], (y - 100) * 1.3) / 640.0)
        st = streaks(x * 0.3 + y * 1.2, y - x * 0.28)
        return clamp(0.04 + 0.6 * below * (0.35 + 0.65 * near) + 0.3 * (0.75 + near) * smooth(0.55, 0.85, st))

    cuts = family(curves, smoke_light, 3.2, least=0.14, breaks=0.8, seed=45, tip=18, vary=0.3, wob=0.3, min_len=14)
    L = b.layer()
    L.polys(cuts)
    a = np.array(b.img)
    a[(np.asarray(L.m) > 127) & (np.asarray(smask) > 127)] = BONE
    b.img = Image.fromarray(a, 'L')
    b.d = ImageDraw.Draw(b.img)
    # the underside caught by the fire: a broken lit edge, strongest by the keep
    edge = [p for p in sm if p[1] > 20 and p[0] < 866]
    edge.sort(key=lambda p: -p[0])
    b.polys(rim(edge, (0.25, 1), 3.4, 0.6, seed=470, run=(30, 110), gap=(8, 40), closed=False, power=1.0), BONE)
    # ---- the far land: low and black, small fires along it
    far = [(-5, HOR + 8)] + [(x, HOR - 4 + 6 * math.sin(x * 0.013) + 3 * math.sin(x * 0.05)) for x in range(-5, 1210, 6)] + [(1210, HOR + 8), (1210, 610), (-5, 610)]
    b.poly(rough(far, 0.6, 46, 3), INK)
    for k, x in enumerate([70, 190, 420, 560, 640, 1130]):
        fire(b, x - 5, x + 5, HOR - 2 + 6 * math.sin(x * 0.013), r.uniform(7, 13), 460 + k, n=2, w=(3, 6))
    # ---- the crag and the keep, broken, black against the lit sky
    crag = [(700, HOR + 6), (752, 304), (800, 292), (840, 282), (900, 280), (960, 284), (1010, 296), (1060, 306), (1110, HOR + 6)]
    b.poly(rough(crag, 1.0, 47, 3), INK)
    keep = [(790, 292),
            # the round tower, its top broken
            (794, 210), (789, 205), (791, 194), (796, 190), (800, 197), (806, 185), (812, 193), (818, 187), (823, 202), (826, 206),
            # a stretch of curtain, crenelled
            (826, 236), (830, 236), (830, 229), (836, 229), (836, 236), (843, 236),
            # the great tower, its top broken off ragged
            (845, 96), (838, 92), (840, 78), (850, 80), (854, 64), (862, 70), (866, 57), (874, 72), (882, 66), (889, 86), (885, 95),
            # the wall again, breached
            (888, 240), (896, 240), (896, 233), (902, 233), (902, 240), (910, 240), (918, 263), (927, 246),
            # the hall's gable, its roof gone
            (934, 246), (936, 204), (955, 168), (961, 175), (966, 167), (988, 200), (990, 246),
            # the small tower
            (996, 246), (998, 191), (993, 187), (995, 176), (1003, 176), (1003, 182), (1009, 182), (1009, 176), (1018, 176),
            (1019, 187), (1014, 191), (1018, 293)]
    b.poly(rough(keep, 0.5, 48, 2.5), INK)
    b.polys(rim(keep, (1, 0.2), 2.0, 0.8, seed=49, run=(10, 26), gap=(6, 18)), BONE)
    # the hall's rafters, bare, black against the light
    for j, (x0, x1, y1) in enumerate([(940, 932, 180), (950, 946, 160), (972, 980, 158), (982, 992, 176)]):
        b.poly(ribbon([(x0, 204), (x1, y1)], 2.0, lambda t: 1 - 0.6 * t, seed=50 + j), INK)
    # windows: slits in the towers, fire behind them (the overlay boils over them)
    for (x, y, h) in [(864, 118, 16), (867, 180, 12), (808, 224, 10), (953, 214, 13), (970, 214, 13), (1007, 210, 10)]:
        b.poly([(x - 2.4, y + h), (x - 2.6, y + 2), (x, y - 1.5), (x + 2.6, y + 2), (x + 2.4, y + h)], RED)
    # the broken banner pole on the great tower, its rag
    b.poly(ribbon([(866, 60), (865, 30), (871, 22)], 2.2, lambda t: 1.0 - 0.4 * t, seed=51), INK)
    b.poly([(871, 24), (848, 28), (838, 26), (852, 34), (844, 42), (867, 36)], INK)
    # ---- the burnt fields between: black, stubble catching the light in rows, stakes
    for k in range(10):
        y = HOR + 8 + k * 6.5 + k * k * 0.75
        pts = [(x, y + 3 * math.sin(x * 0.01 + k)) for x in range(0, 1200, 3)]
        nz = Noise(60 + k, 40)
        lt = lambda x, y, k=k, nz=nz: (0.55 - 0.035 * k) * clamp(1.15 - abs(x - KEEP[0]) / 900.0) * (0.55 + 0.45 * nz(x, y))
        b.polys(family([pts], lt, 2.4 + k * 0.12, least=0.14, breaks=2.5, seed=60 + k, tip=10), BONE)
    for k in range(16):
        x = r.uniform(460, 1180)
        y = r.uniform(HOR + 14, 400)
        hgt = 7 + (y - HOR) * 0.35
        b.poly(ribbon([(x, y), (x + r.uniform(-3, 3), y - hgt)], 1.6 + (y - HOR) * 0.03, lambda t: 1.0 - 0.6 * t, seed=70 + k), INK)
    # ---- the near ash: black, in long ridges the light catches; a little light round her circlet
    def ash_light(x, y):
        pool = 0.5 * clamp(1.2 - math.hypot((x - CIRC[0]) / 3.0, (y - CIRC[1] - 4) * 1.3) / 80.0)
        fire_side = clamp(0.4 - (1200 - x) / 2400.0) * smooth(420, 600, y)
        return clamp(0.12 + 0.86 * pool ** 1.1 + fire_side + 0.1 * smooth(410, 440, y) * (1 - smooth(440, 600, y)))

    ash_top = lambda x: 412 + 10 * math.sin(x * 0.009 + 0.5) - 0.025 * (600 - x)
    ridges = rows(400, 610, 6.0, -10, 1215, lambda x, v: v + 6 * math.sin(x * 0.007 + v * 0.07) + (v - 400) * 0.0006 * (x - 600), 101, 0.3)
    ash = b.mask_of([[(x, ash_top(x)) for x in range(-10, 1215, 5)] + [(1215, 610), (-10, 610)]])
    tone_rows(b, ridges, ash_light, seed=102, breaks=0.9, vary=0.3, tip=14, region=ash)
    b.polys(chatter([(CIRC[0] - 190, CIRC[1] - 50), (CIRC[0] + 190, CIRC[1] - 50), (CIRC[0] + 190, CIRC[1] + 60), (CIRC[0] - 190, CIRC[1] + 60)],
                    0.02, 70, (2, 6), (0.7, 1.4), 104, test=lambda x, y: ash_light(x, y) > 0.6), INK)
    # ---- her banner on its broken staff, fallen across the ash
    banner(b)
    # ---- the circlet
    circlet(b, CIRC, CS)
    border(b, 4)
    return b


def lerp_p(a, c, t):
    return (lerp(a[0], c[0], t), lerp(a[1], c[1], t))


def banner(b):
    """Her banner: its pole driven slant into the ash at the near left and snapped near
    the top, the top hanging; the cloth limp from it, burnt into tongues."""
    r = random.Random(110)
    b = Moved(b, 40, 0)
    foot, brk, hang = (118.0, 614.0), (238.0, 258.0), (276.0, 318.0)
    # the cloth, hung from the pole and the hanging top, burnt into long tongues
    cloth = [(240, 262), (256, 284), (272, 312), (280, 340), (276, 372), (268, 398), (262, 380), (257, 432), (248, 400), (240, 416),
             (234, 386), (226, 404), (220, 372), (214, 360), (222, 320), (230, 290)]
    cl = rough(cloth, 1.0, 112, 2.5, nicks=4, nick_d=2.5)
    b.poly(cl, INK)
    # its folds, long slivers down the hang, and a burnt hole
    for j, (p0, p1, sag) in enumerate([((246, 276), (240, 390), 3), ((258, 296), (256, 420), -3), ((268, 318), (270, 380), 2)]):
        b.poly(ribbon(bend(p0, p1, sag, 10), r.uniform(2.0, 2.8), lambda t: v_cut(t, 0.3, 0.6), seed=113 + j), BONE)
    hole = poly_pts((236, 352), 5, 8, 12, seed=119, jag=0.25)
    b.poly(hole, BONE)
    # its device, a little bone tower of three steps, a fold across it
    dev = [(244, 346), (244, 334), (248, 334), (248, 328), (253, 328), (253, 322), (260, 322), (260, 328), (265, 328), (265, 334),
           (269, 334), (269, 346)]
    b.poly(rough(dev, 0.4, 120, 1.5), BONE)
    b.poly(ribbon([(250, 318), (262, 352)], 3.0, lambda t: 1.0, seed=121), INK)
    b.polys(rim(cl, (1, 0.1), 2.0, 0.7, seed=123, run=(14, 40), gap=(6, 14)), BONE)
    # the pole, lit along its right side; the snapped top hanging by its splinters
    b.poly(ribbon(bend(foot, brk, 6, 12), 13, lambda t: 1.0 - 0.35 * t, seed=110), INK)
    b.poly(ribbon(bend((foot[0] + 4, foot[1] - 8), (brk[0] + 2, brk[1] + 10), 6, 12), 3.0, lambda t: v_cut(t, 0.45, 0.5), seed=111), BONE)
    b.poly(ribbon(bend((foot[0] - 6, foot[1] - 30), (brk[0] - 3, brk[1] + 120), 5, 12), 1.4, lambda t: v_cut(t, 0.6, 0.6), seed=118), BONE)
    b.poly(ribbon([brk, hang], 5.0, lambda t: 1.0 - 0.15 * t, seed=127), INK)
    for j, (dx, dy) in enumerate([(-6, -12), (2, -14), (-10, -6), (6, -10)]):
        b.poly([(brk[0] - 3, brk[1] + 3), (brk[0] + dx, brk[1] + dy), (brk[0] + 3, brk[1] + 2)], INK)
    # the pole's iron head, hanging point down
    b.poly([(hang[0] - 4, hang[1] - 2), (hang[0] + 14, hang[1] + 26), (hang[0] + 3, hang[1] + 2)], INK)
    b.poly(ribbon([(hang[0] + 1, hang[1] + 2), (hang[0] + 11, hang[1] + 20)], 1.1, knife, seed=126), BONE)


def circlet(b, c, s):
    """Her circlet half sunk in the ash, tipped toward us: a slim beaded band, its back
    under the ash, snapped at the right where it was trodden and the end bent up; the two
    small uneven points up from its front, the little lozenge between them with its
    stone in the Church's ink, a bone leaf either side of it."""
    r = random.Random(130)
    cx, cy = c
    rx, ry, tilt = 58 * s, 22 * s, -0.14
    ca, sa = math.cos(tilt), math.sin(tilt)

    def E(a, d=0.0, up=0.0):
        x, y = (rx + d) * math.cos(a), (ry + d * 0.4) * math.sin(a)
        return (cx + x * ca - y * sa, cy + x * sa + y * ca - up)

    front = [E(a) for a in np.linspace(0.16, 2.62, 70)]
    # the band: bright metal in the dark ash, edged black, a shadow under it, its beads
    b.poly(ribbon([(x + 1.0 * s, y + 3.0 * s) for x, y in front], 4.4 * s, lambda t: v_cut(t, 0.5, 0.3)), INK)
    b.poly(ribbon(front, 4.6 * s, lambda t: min(1.0, t / 0.03, (1 - t) / 0.03) ** 0.5), INK)
    b.poly(ribbon(front[2:-2], 2.4 * s, lambda t: min(1.0, t / 0.05, (1 - t) / 0.05) ** 0.6), BONE)
    for a in np.linspace(0.3, 2.5, 17):
        if abs(a - math.pi / 2) < 0.2:
            continue
        x, y = E(a, up=0.1 * s)
        b.dot(x, y, 0.75 * s, INK)
    # the back, out of the ash a little at the left, then under it
    back_ = [E(a) for a in np.linspace(3.34, 4.5, 36)]
    b.poly(ribbon(back_, 3.6 * s, lambda t: v_cut(t, 0.5, 0.25)), INK)
    b.poly(ribbon(back_[3:-3], 1.6 * s, lambda t: v_cut(t, 0.5, 0.4)), BONE)
    # the break: the front's right end snapped and bent up out of the ash
    e0, e1 = E(0.16), E(0.04)
    spur = (e1[0] + 7 * s, e1[1] - 15 * s)
    b.poly(ribbon([E(0.24), e0, (e1[0] + 2 * s, e1[1] - 4 * s), spur], 4.2 * s, lambda t: 1 - 0.4 * t), INK)
    b.poly(ribbon([E(0.22), (e0[0] + 0.5 * s, e0[1] - 1 * s), (e1[0] + 2 * s, e1[1] - 5 * s), (spur[0] - 0.4 * s, spur[1] + 2.5 * s)], 1.8 * s, lambda t: 1 - 0.6 * t), BONE)
    # the ash heaped black where it goes under, its crest catching the light
    for k, a in enumerate((2.62, 3.34, 4.5, 0.02)):
        x, y = E(a)
        m = poly_pts((x, y + 1 * s), 9 * s, 4.2 * s, 14, seed=140 + k, jag=0.25)
        b.poly(m, INK)
        b.poly(ribbon([(x - 7 * s, y - 1 * s), (x, y - 3.4 * s), (x + 7 * s, y - 1.2 * s)], 1.0 * s, lambda t: v_cut(t, 0.5, 0.6)), BONE)
    # the two small points, uneven, slim, curling a little outward
    for side, hgt, lean in ((-1, 24, -0.18), (1, 17, 0.22)):
        bx, by = E(math.pi / 2 - side * 0.36)
        tip = (bx + lean * hgt * s, by - hgt * s)
        pt = [(bx - 4.6 * s, by + 1.0 * s), (bx - 2.6 * s + lean * hgt * 0.45 * s, by - hgt * 0.45 * s), tip,
              (bx + 2.4 * s + lean * hgt * 0.5 * s, by - hgt * 0.4 * s), (bx + 4.4 * s, by + 1.0 * s)]
        b.poly(pt, INK)
        b.poly(ribbon([(bx - 0.4 * s, by - 1.0 * s), (tip[0] - 0.1 * s, tip[1] + 3 * s)], 2.2 * s, lambda t: v_cut(t, 0.3, 0.7)), BONE)
    # the setting and its stone, in the Church's ink; a bone leaf either side
    sx, sy = E(math.pi / 2, up=1.5 * s)
    for side in (-1, 1):
        lf = [(sx + side * 3 * s, sy), (sx + side * 8 * s, sy - 3.5 * s), (sx + side * 12 * s, sy - 0.5 * s), (sx + side * 7 * s, sy + 1.5 * s)]
        b.poly(lf, INK)
        b.poly(ribbon([(sx + side * 4.5 * s, sy - 0.5 * s), (sx + side * 10 * s, sy - 1 * s)], 0.8 * s, v_cut), BONE)
    b.poly([(sx - 5.5 * s, sy), (sx, sy - 8.5 * s), (sx + 5.5 * s, sy), (sx, sy + 6.5 * s)], INK)
    b.poly([(sx - 3.4 * s, sy - 0.2 * s), (sx, sy - 5.6 * s), (sx + 3.4 * s, sy - 0.2 * s), (sx, sy + 3.8 * s)], CHURCH)
    b.poly(ribbon([(sx - 1.8 * s, sy - 1.0 * s), (sx - 0.3 * s, sy - 4.0 * s)], 0.7 * s, knife), INK)


def keep_fire(k):
    """The keep's fire: tongues out of its broken tops and its windows, leaning with the wind."""
    o = Block((780, 0, 280, 270), S, CLEAR)
    r = random.Random(500 + k)
    for (x0, x1, base, h, w) in [(842, 888, 84, 64, (7, 12)), (938, 988, 206, 60, (7, 12)), (794, 822, 198, 30, (5, 8)),
                                 (910, 926, 256, 22, (4, 7)), (998, 1016, 184, 22, (4, 6)), (861, 867, 120, 16, (3, 5))]:
        fire(o, x0, x1, base, h * r.uniform(0.8, 1.15), 510 + k * 11 + int(x0), n=max(2, int((x1 - x0) / 9)), lean=-0.45, w=w)
    return o


def embers(k):
    """Sparks going up and away left on the wind, under the smoke: three drawings."""
    o = Block((480, 60, 500, 200), S, CLEAR)
    r = random.Random(600)
    for j in range(46):
        x0, y0 = r.uniform(820, 960), r.uniform(90, 230)
        v = r.uniform(0.6, 1.4)
        ph = (k * 24 + j * 37) % 72
        x = x0 - ph * v * 4.0
        y = y0 - ph * v * 0.8 + 10 * math.sin(j)
        if x < 490 or y < 70 or (y > smoke_edge(x) + 40 and x < 820):
            continue
        a = math.radians(196) + r.uniform(-0.3, 0.3)
        ln = r.uniform(3, 8)
        o.poly(ribbon([(x, y), (x + math.cos(a) * ln, y + math.sin(a) * ln)], r.uniform(1.4, 2.6), knife, seed=610 + j + k * 50), RED if j % 3 == 0 else BONE)
    return o


def overlays():
    out = {}
    for k in range(3):
        out['p4_fire%d' % k] = (keep_fire(k), None)
        out['p4_embers%d' % k] = (embers(k), None)
    return out


def scene(t, reduced=False):
    st = int(t * 12)
    k = 0 if reduced else (st // 2) % 3
    e = 0 if reduced else (st // 3) % 3
    return [('p4_fire%d' % k, 0, 0, 0), ('p4_embers%d' % e, 0, 0, 0)]
