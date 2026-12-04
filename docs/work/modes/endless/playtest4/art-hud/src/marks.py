"""The Lead Rat's health marks: a gaping rat, a heart in thorns, a ribcage.
Units are the HUD's 1080p pixels. export.py writes scripts/ui/health_cuts.gd."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../picker/src'))
from kit import *
from shapely.geometry import box as Box


# ---------------------------------------------------------------- the gaping rat
# Gum lines, from the front of the mouth to its corner.
UPPER = [(184, 37), (172, 43), (150, 45), (126, 49), (104, 57), (84, 70), (70, 88)]
LOWER = [(166, 167), (150, 161), (130, 157), (110, 150), (92, 138), (78, 122), (69, 103)]


def curve(pts, n=160):
    L = np.array(spline(pts, closed=False, n=40))
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]
    return L, s


def jaw_head():
    reseed(61)
    out = [(10, 66, 'c'), (20, 52), (38, 40), (58, 36), (80, 33), (104, 26), (126, 14), (150, 6), (172, 2), (188, 4), (197, 13), (196, 23), (190, 31), (186, 38, 'c'),
           (172, 62), (162, 88), (159, 114), (162, 140), (169, 164, 'c'), (170, 174), (160, 181), (144, 179), (124, 175), (102, 169), (82, 163), (66, 160), (50, 162), (34, 160, 'c'), (26, 142), (16, 124), (20, 104), (12, 88)]
    pts = spline(out)
    head = furred(pts, 6.4, 6.6, .95, [(.0, .16), (.66, .80), (.84, 1)])
    ear = P_((58, 44), (44, 42), (28, 34), (14, 20), (6, 4), (22, 4), (34, 9), (40, 6), (54, 14), (64, 26), (68, 38))
    ear = poly(spline([(62, 45), (44, 43), (24, 36), (10, 22), (7, 6), (18, -2), (30, 0, 'c'), (31, 9, 'c'), (40, 1, 'c'), (56, 9), (66, 24), (72, 40)]))
    er = poly(spline([(58, 39), (44, 37), (27, 30), (16, 19), (14, 9), (21, 4), (27, 5, 'c'), (30, 17, 'c'), (41, 7, 'c'), (53, 15), (61, 29)]))
    gullet = S((184, 40, 'c'), *UPPER[1:], (66, 96), *LOWER[::-1][:-1], (168, 163, 'c'), (161, 140), (158, 114), (161, 88), (170, 64))
    # Light along the top of the skull: long cuts, dying into the black. The cheek stays dark.
    cuts = G((72, 37, 98, 31, 4.0, 1), (100, 30, 126, 17, 4.4, 1.4), (130, 15, 160, 7, 4.2, 1.2), (84, 41, 104, 34, 2.6, 1.0), (116, 28, 142, 17, 3.4, 1.2), (148, 15, 172, 9, 3.0, 1),
             (140, 25, 160, 18, 2.6, 1), (128, 33, 144, 28, 2.2, 1), (152, 30, 172, 24, 2.6, .8), (166, 33, 178, 29, 2.0, .6),
             (16, 64, 38, 50, 4.6, -2), (30, 64, 56, 50, 3.4, -2), (18, 84, 32, 66, 4.2, -2.4), (24, 106, 30, 88, 3.4, -2), (20, 126, 30, 108, 3.8, -2.6), (30, 150, 38, 128, 4.2, -2.6), (44, 157, 52, 142, 2.8, -1.4),
             (38, 78, 46, 68, 2.0, -1))
    eye = poly(spline([(94, 46, 'c'), (104, 41), (124, 33, 'c'), (124, 40), (117, 46), (106, 48)]))
    under = G((48, 157, 80, 160, 3.0, -1), (88, 163, 112, 169, 2.4, 1), (118, 172, 152, 178, 3.6, 1))
    cuts = cuts.difference(U(eye.buffer(2.6), ear.buffer(2.6), gullet.buffer(3.4), ell(188, 14, 13, 13)))
    nose = G((195, 12, 182, 7, 3.0, 1.6), (192, 24, 182, 26, 2.2, .6))
    wh = G((164, 24, 214, -6, 2.6, 7), (167, 28, 222, 10, 2.6, 6), (164, 33, 216, 36, 2.6, 5))
    L = [('k', U(head, wh, ear)), ('b', U(cuts.difference(U(nose.buffer(2))), nose, under)), ('b', er),
         ('k', U(G((62, 42, 30, 16, 6, 3), (52, 38, 24, 14, 2.4, 2), (62, 36, 48, 18, 2.6, -1.6)))), ('b', eye.buffer(.6)), ('k', ell(114, 41.5, 4.6, 4.9, 0)), ('b', G((111, 41, 114.5, 38.6, 2.0, -.4)))]
    return L, gullet.buffer(.5)


def rnd(a, b):
    return (math.sin(a * 12.9898 + b * 78.233) * 43758.5453) % 1.0


def drop(p, way, t, size, long):
    """Blood hanging where a tooth was: a neck, a fat round end."""
    s = t * size
    m = p + way * (long - size)
    return poly(spline([tuple(v) for v in (p - s * 1.15 - way * 3.0, p - s * .55 + way * size * .3, p - s * .34 + way * (long - size * 2.2), m - s * .92, m - s * .55 + way * size * .85, m + s * .25 + way * size, m + s * .95 + way * size * .2, p + s * .28 + way * (long - size * 2.3), p + s * .62 + way * size * .2, p + s * 1.1 - way * 3.0)], n=5))


def teeth(n, left, stub=0.0):
    """n teeth, `left` of them standing; the next one back by `stub`."""
    ink, bone, shade, red = [], [], [], []
    for row, count in ((0, (n + 1) // 2), (1, n // 2)):
        L, s = curve(UPPER if row == 0 else LOWER)
        reach = s[-1] - 4
        # The front one is longest; behind it they crowd and shrink.
        w = [(1.7 if i == 0 else 1.0) * (.78 + .44 * rnd(i, 3 + row)) * (1 - .38 * i / max(1, count)) for i in range(count)]
        k = min(38.0 if count < 2 else 33.0 if count < 4 else 27.0, reach / max(.01, sum(w)))
        at = 2.0
        for i in range(count):
            wide = w[i] * k
            order = i * 2 + row
            c = at + wide / 2
            at += wide
            p = np.array([np.interp(c, s, L[:, 0]), np.interp(c, s, L[:, 1])])
            q = np.array([np.interp(c + 1, s, L[:, 0]), np.interp(c + 1, s, L[:, 1])])
            t = (q - p) / np.linalg.norm(q - p)
            nr = np.array([t[1], -t[0]]) * (1 if row else -1)
            if (nr[1] < 0) == (row == 0):
                nr = -nr
            # They point into the mouth and a little towards its corner.
            nr = nr + t * (.10 + .22 * rnd(i, 9 + row))
            nr /= np.linalg.norm(nr)
            f = 1.0 if order < left else (stub if order == left else 0.0)
            hw = wide * .47
            if f <= 0:
                size = min(max(2.6, hw * .58), 6.5)
                red.append(drop(p, nr, t, size, size * (2.9 + 2.2 * rnd(i, 21 + row)) * (.55 if row else 1.0)))
                continue
            long = wide * (1.25 + .6 * rnd(i, 5 + row)) * (1.5 if i == 0 else 1.0)
            long = min(max(long, 9), 52 if i == 0 else 34 - 12 * i / max(1, count)) * f
            lean = (rnd(i, 7 + row) - .4) * .34 * wide
            root = p - nr * 4
            tip = p + nr * long + t * lean
            blunt = .40 if i == 0 else .13
            e = [root - t * hw * .92, p - t * hw * 1.02 + nr * long * .22, p - t * hw * .78 + t * lean * .4 + nr * long * .66, tip - t * hw * blunt - nr * long * .02, tip + t * hw * blunt - nr * long * .08,
                 p + t * hw * .70 + t * lean * .4 + nr * long * .60, p + t * hw * 1.06 + nr * long * .18, root + t * hw * .95]
            g = P_(*[tuple(v) for v in e])
            ink.append(g.buffer(2.0, join_style=1))
            bone.append(g)
            # The side away from the light, sawn by the knife.
            sh = [e[7], e[6], e[5], e[4], p + t * hw * .30 + t * lean * .4 + nr * long * .58, p + t * hw * .56 + nr * long * .44, p + t * hw * .20 + nr * long * .28, p + t * hw * .50 + nr * long * .10]
            shade.append(P_(*[tuple(v) for v in sh]).buffer(.5))
            if i == 0 and wide > 12:
                # Two teeth in front, and the cut between them.
                shade.append(G((*(p - t * hw * .12 - nr * 3), *(tip - t * hw * .10 + nr * 2), wide * .13, .6)))
            elif wide > 10:
                shade.append(G((*(p - t * hw * .42 - nr * 2), *(p - t * hw * .25 + nr * long * (.3 + .3 * rnd(i, 11))), wide * .11)))
    return [('k', U(*ink) if ink else Polygon()), ('b', U(*bone) if bone else Polygon()), ('k', U(*shade) if shade else Polygon()), ('r', U(*red) if red else Polygon())]


def jaw(n, left, stub=0.0):
    head, gullet = jaw_head()
    last = left <= 1
    reseed(62)
    gum = U(taper(UPPER, 6, 3, mid=8), taper(LOWER, 6, 3, mid=8))
    L = head + ([('r', gullet)] if last else [('k', gullet)])
    L += [('k', gum)]
    tt = teeth(n, left, stub)
    return L + tt


# ---------------------------------------------------------------- a heart in thorns
TOP, BOTTOM = 40.0, 168.0


def heart_shapes():
    body = S((104, 170, 'c'), (84, 160), (58, 138), (36, 110), (26, 82), (30, 58), (46, 42), (66, 40), (80, 50), (92, 42), (112, 36), (134, 42), (150, 60), (152, 86), (144, 112), (128, 144))
    tubes = U(taper([(72, 56), (64, 34), (70, 14), (86, 4)], 24, 15, mid=20), taper([(96, 52), (100, 30), (116, 16), (136, 14)], 25, 17, mid=21), taper([(98, 36), (104, 18), (106, 2)], 11, 8), taper([(130, 52), (142, 38), (160, 34)], 14, 10), taper([(44, 54), (30, 44), (20, 44)], 12, 9))
    mouths = U(ell(87, 3.4, 3.0, 6.4, 22), ell(137, 13.8, 3.2, 7.2, -8), ell(161, 34, 2.2, 4.4, -14))
    return body, tubes, mouths


def cane(pts, w0, w1, thorns, seed):
    """A bramble: a cane and the thorns on it, every one another size."""
    L, s = curve(pts)
    g = [taper(pts, w0, w1)]
    for i, (u, side, long) in enumerate(thorns):
        c = u * s[-1]
        p = np.array([np.interp(c, s, L[:, 0]), np.interp(c, s, L[:, 1])])
        q = np.array([np.interp(c + 1, s, L[:, 0]), np.interp(c + 1, s, L[:, 1])])
        t = (q - p) / np.linalg.norm(q - p)
        n = np.array([-t[1], t[0]]) * side
        w = w0 + (w1 - w0) * u
        b = w * .8 + long * .16
        g.append(poly(spline([tuple(v) for v in (p - t * b + n * w * .2, p - t * b * .15 + n * (w * .4 + long * .42))], closed=False, n=4) + [tuple(p + t * long * .42 + n * (w * .4 + long))] + spline([tuple(v) for v in (p + t * b * .55 + n * (w * .4 + long * .36), p + t * b * 1.1 + n * w * .2)], closed=False, n=4)))
    return U(*g)


def level(left, n):
    return BOTTOM - 8 - (BOTTOM - 10 - TOP) * left / n


def heart_parts():
    reseed(71)
    body, tubes, mouths = heart_shapes()
    inner = body.buffer(-4.2)
    P = {'black': U(body, tubes).buffer(1.5), 'inner': inner}
    # The far side sawn dark; the near edge catching light where it is wet.
    dark = []
    for i in range(17):
        y = 50 + i * 6.9 + 2.2 * rnd(i, 1)
        x1 = 151 - .006 * (y - 70) ** 2 - (max(0, y - 104) * .62)
        x0 = x1 - (16 + 30 * rnd(i, 2)) * (1 if y < 130 else .7)
        dark.append(gouge((x1 + 8, y - 9), (x0, y + 9 + 4 * rnd(i, 3)), 3.2 + 2.6 * rnd(i, 4), 2))
    P['dark'] = U(*dark).intersection(inner.buffer(.6))
    P['wet'] = G((36, 66, 41, 106, 6.6, 8), (47, 114, 72, 145, 4.4, 5), (50, 58, 51, 78, 3.2, 3), (80, 152, 94, 162, 2.6, 1.4), (64, 92, 71, 112, 2.0, 2))
    P['dry'] = G((36, 60, 36, 92, 3.4, 5), (46, 52, 62, 48, 2.8, -2), (46, 100, 62, 126, 2.8, 2), (110, 46, 136, 53, 2.6, -3), (72, 64, 73, 86, 1.8, 2), (126, 68, 127, 88, 1.8, -2), (70, 136, 86, 153, 2.2, 1.5))
    P['tubes'] = U(G((66, 22, 64, 42, 3.4, -3), (74, 14, 82, 8, 2.4, -1), (100, 30, 118, 18, 3.2, -3), (104, 40, 108, 32, 2.2, 0), (134, 46, 148, 38, 2.0, -1), (24, 44, 36, 50, 2.0, -1), (78, 30, 79, 46, 1.8, -1), (122, 21, 132, 19, 1.8)), mouths.buffer(-.4))
    P['mouths'] = mouths.buffer(-2.2)
    a = [(2, 138), (24, 130), (52, 112), (82, 92), (116, 78), (146, 74), (172, 62), (182, 46)]
    b = [(14, 92), (34, 96), (62, 108), (92, 122), (122, 128), (146, 124), (168, 132)]
    P['cane_a'] = cane(a, 8.5, 5.0, [(.05, 1, 12), (.15, -1, 17), (.28, 1, 13), (.36, -1, 22), (.48, 1, 18), (.57, -1, 13), (.68, 1, 24), (.77, -1, 15), (.86, 1, 10), (.93, -1, 9)], 1)
    P['cane_b'] = cane(b, 6.0, 7.5, [(.04, -1, 10), (.16, 1, 12), (.30, -1, 12), (.44, 1, 20), (.60, 1, 12), (.70, -1, 16), (.84, 1, 16), (.94, -1, 11)], 2)
    P['cut_a'] = G((10, 134, 30, 126, 2.2, 0), (54, 109.5, 78, 93, 2.4, 0), (92, 86, 116, 76, 2.4, 1), (128, 74.5, 146, 72, 2.0, 0), (156, 69, 172, 60, 1.8, 1))
    P['cut_b'] = G((22, 92.5, 44, 99, 2, 1), (66, 108, 92, 120, 2.2, -1), (102, 123, 124, 126, 2, 0))
    P['drips'] = U(drop(np.array([97., 99.]), np.array([.05, 1]), np.array([1., 0]), 3.8, 17), drop(np.array([62., 121.]), np.array([0, 1.]), np.array([1., 0]), 3.2, 13))
    return P


def heart(n, left, stub=0.0):
    P = heart_parts()
    y = level(left, n)
    lvl = P_((0, 200), (0, y + 2), (34, y + 3), (52, y - 2), (74, y + 2.4), (96, y - 1.6), (118, y + 3), (140, y - 1), (190, y + 2), (190, 200))
    full = P['inner'].intersection(lvl)
    L = [('k', P['black']), ('r', full), ('k', P['dark'].intersection(full)), ('b', P['wet'].intersection(full)), ('b', P['dry'].intersection(P['inner'].difference(lvl.buffer(3))))]
    if left < n:
        L.append(('b', U(taper([(30, y + 1), (52, y - 1.2), (74, y + 2.2), (96, y - .6), (112, y + 2.2)], 1.2, .6, mid=3.6), taper([(118, y + 2), (136, y + .4), (150, y + 1.4)], 2.4, .5)).intersection(P['inner'])))
    L += [('b', P['tubes']), ('k', P['mouths'])]
    for c in 'ba':
        L += [('b', P['cane_' + c].buffer(2.0)), ('k', P['cane_' + c]), ('b', P['cut_' + c])]
    return L + ([('r', P['drips'])] if left < n else [])


# ---------------------------------------------------------------- the ribcage
MOST_RIBS = 16


def rib_plan(n):
    """How many ribs stand for n points, and how far apart the pairs are."""
    each = -(-n // MOST_RIBS)
    count = -(-n // each)
    pairs = (count + 1) // 2
    return each, count, pairs, min(25.0, 96.0 / pairs)


def ribs_parts(pairs):
    reseed(81)
    step = min(25.0, 96.0 / pairs)
    thick = min(11.5, 3.4 + step * .36)
    y0 = 62.0
    tall = step * pairs
    cx = lambda y: 92 + 7 * math.sin((y - 30) * .022) - (y - 30) * .05
    def wide(i, side):
        u = (i + .5) / pairs
        w = 30 + 31 * math.sin(math.pi * (.12 + .70 * u)) if pairs > 2 else 56
        return w * (1.06 if side > 0 else .82)
    left_edge, right_edge = [], []
    for i in range(pairs):
        y = y0 + step * (i + .35)
        left_edge.append((cx(y) - wide(i, -1) * .95, y + 8))
        right_edge.append((cx(y) + wide(i, 1) * .95, y + 8))
    yb = y0 + tall
    hollow = poly(spline([(cx(y0) - 20, y0 - 8), (cx(y0) + 24, y0 - 8)] + right_edge + [(cx(yb) + 30, yb + 12), (cx(yb) + 3, yb + 2), (cx(yb) - 24, yb + 13)] + left_edge[::-1]))
    spine = taper([(cx(y0) + 2, y0 - 16), (cx(y0) - 3, y0 - 16), (cx(y0), y0), (cx(yb), yb)], 12, 5)
    # The hide it is torn open out of, two paws and the tail.
    X, Y, Z = cx(y0), y0, cx(yb)
    flank = hollow.buffer(8.5).simplify(.8)
    rump = poly(spline([(Z - 42, yb - 4), (Z - 30, yb + 16), (Z - 8, yb + 25), (Z + 14, yb + 25), (Z + 36, yb + 14), (Z + 46, yb - 6)]))
    body = U(flank, rump)
    hide = furred(list(body.exterior.coords)[:-1], 5.6, 8.6, .5, [(.02, .16), (.22, .30), (.40, .62), (.70, .78), (.86, .97)], jitter=.62)
    neck = furred(spline([(X - 32, Y + 8), (X - 27, Y - 10), (X - 17, Y - 22), (X + 18, Y - 23), (X + 29, Y - 10), (X + 34, Y + 8)]), 3, 8, .4)
    # The head fallen back: the underside of the jaw, two teeth at its end.
    hd = [(X - 17, Y - 10), (X - 21, Y - 24), (X - 19, Y - 34), (X - 13, Y - 48), (X - 7, Y - 60), (X + 1, Y - 66), (X + 8, Y - 60), (X + 13, Y - 48), (X + 20, Y - 34), (X + 22, Y - 24), (X + 18, Y - 10)]
    head = furred(spline(hd), 3.4, 5.6, -.6, [(.04, .24), (.74, .95)])
    ears = U(S((X - 17, Y - 22), (X - 30, Y - 34), (X - 39, Y - 32), (X - 40, Y - 22), (X - 32, Y - 15), (X - 20, Y - 14)), S((X + 18, Y - 24), (X + 30, Y - 36), (X + 38, Y - 33), (X + 38, Y - 22), (X + 30, Y - 15), (X + 20, Y - 15)))
    inner = U(S((X - 24, Y - 23), (X - 32, Y - 29), (X - 36, Y - 25), (X - 30, Y - 19)), S((X + 27, Y - 23), (X + 33, Y - 30), (X + 35, Y - 25), (X + 30, Y - 18)))
    wh = G((X - 9, Y - 54, X - 34, Y - 60, 2.2, 3), (X - 9, Y - 50, X - 32, Y - 47, 2.0, 2), (X + 10, Y - 54, X + 34, Y - 64, 2.2, -3), (X + 11, Y - 50, X + 34, Y - 51, 2.0, -2))
    incs = U(P_((X - 5.4, Y - 45), (X - 4.6, Y - 59), (X + .2, Y - 62), (X + .4, Y - 45)), P_((X + 1.6, Y - 45), (X + 1.8, Y - 61.5), (X + 6.2, Y - 58), (X + 7, Y - 45)))
    chin = G((X - 13, Y - 18, X - 9, Y - 40, 2.8, -2), (X - 6, Y - 14, X - 3, Y - 36, 2.2, -1), (X + 12, Y - 18, X + 12, Y - 38, 2.2, 2), (X + 2, Y - 12, X + 4, Y - 26, 1.8, 0))
    turn = lambda g: M(g, rot=15, o=(X, Y - 8))
    def arm(side, pts, s, lean):
        g = [taper([(X + side * p[0], Y + p[1]) for p in pts], 16, 6)]
        ex, ey = X + side * pts[-1][0], Y + pts[-1][1]
        for q, l in ((-46, 10), (-16, 14), (14, 14), (44, 10)):
            an = math.radians(180 + lean + q)
            dx, dy = math.sin(an) * l * s, -math.cos(an) * l * s
            g.append(taper([(ex, ey), (ex + dx * .6, ey + dy * .55), (ex + dx * .95, ey + dy * 1.05)], 4.4 * s, .5))
        return U(*g)
    arms = U(arm(1, [(26, 4), (46, -8), (64, -14), (78, -6), (82, 4)], 1.0, -10), arm(-1, [(24, 6), (44, 2), (60, -10), (72, -6)], .92, 24))
    tail = taper([(Z + 2, yb + 14), (Z + 10, yb + 29), (Z + 34, yb + 36), (Z + 60, yb + 28), (Z + 82, yb + 33), (Z + 100, yb + 24)], 15, 2.2)
    rings = U(*[G((Z + 16 + 11 * q, yb + 25 + 2.4 * math.sin(q * 1.1), Z + 13 + 11 * q, yb + 37 + 2.0 * math.sin(q * 1.1), 1.8, 1)) for q in range(5)])
    tufts = G((X + 34, Y - 4, X + 60, Y - 14, 3.0, -2), (X - 32, Y + 2, X - 54, Y - 6, 2.6, 2), (Z - 30, yb + 12, Z - 10, yb + 20, 2.6, 2), (Z + 30, yb + 10, Z + 16, yb + 19, 2.2, -2))
    breast = poly(spline([(cx(y0) - 8, y0 - 10), (cx(y0) + 8, y0 - 11), (cx(y0) + 6, y0 + 6), (cx(y0 + tall * .4) + 4.6, y0 + tall * .4), (cx(y0 + tall * .7) + 5, y0 + tall * .72), (cx(y0 + tall * .8) + .5, y0 + tall * .93), (cx(y0 + tall * .7) - 5, y0 + tall * .72), (cx(y0 + tall * .4) - 4.4, y0 + tall * .4), (cx(y0) - 6, y0 + 6)]))
    turned = lambda g: M(g, rot=-7, o=(92, 90), dy=4)
    parts = []
    for i in range(pairs * 2):
        side = 1 if i % 2 == 0 else -1
        row = i // 2
        y = y0 + step * (row + .35)
        w = wide(row, side)
        x = cx(y)
        dip = step * .5 + 3
        pts = [(x + side * 3, y + 1), (x + side * w * .42, y - dip * .55), (x + side * w * .84, y - dip * .30), (x + side * w * 1.0, y + dip * .50), (x + side * w * .99, y + dip * .95)]
        th = thick * (.9 + .2 * rnd(i, 3)) * (1.0 if side > 0 else .9)
        full = taper(pts, th * .72, th * .42, mid=th)
        shade = taper([(p[0] - side * 1.2, p[1] + th * .46) for p in pts[1:]], th * .06, th * .34, mid=th * .30).intersection(full)
        stubs = []
        for o in (0.0, .5):
            L, s = curve(pts)
            at = (.16 + .22 * rnd(i, 5) + .45 * o) * s[-1]
            k = int(np.searchsorted(s, at))
            stub = [tuple(L[0]), tuple(L[k // 2]), tuple(L[k])]
            piece = taper(stub, th * .72, th * .86, mid=th * .8)
            p = L[k]
            d = L[min(len(L) - 1, k + 2)] - L[max(0, k - 2)]
            d = d / np.linalg.norm(d)
            m = np.array([-d[1], d[0]])
            h = th * .5
            spl = P_(*[tuple(v) for v in (p - d * h - m * h, p + d * h * .4 - m * h, p + d * h * (1.3 + .8 * rnd(i, 7)) - m * h * .5, p + d * h * .5 - m * h * .05, p + d * h * 1.3 + m * h * .4, p + d * h * .3 + m * h * .8, p + d * h * .9 + m * h * 1.05, p - d * h + m * h)])
            piece = U(piece, spl)
            red = U(spl.intersection(piece), Point(p).buffer(h * .75)).intersection(piece.buffer(.2)).difference(Point(p - d * h * 1.3).buffer(h * 1.05))
            stubs.append((turned(piece), turned(red)))
        mid = M(Point(x + side * w * .7, y), rot=-7, o=(92, 90), dy=4)
        parts.append({'full': turned(full), 'shade': turned(shade), 'stubs': stubs, 'at': (mid.x, mid.y)})
    hx, hy = cx(y0 + tall * .5) - 20, y0 + tall * .56
    hs = min(1.0, tall / 80)
    hrt = M(S((104, 170, 'c'), (84, 160), (58, 138), (36, 110), (26, 82), (30, 58), (46, 42), (66, 40), (80, 50), (92, 42), (112, 36), (134, 42), (150, 60), (152, 86), (144, 112), (128, 144)), .26 * hs, .26 * hs, 14, hx - 90, hy - 100, (90, 100))
    HL = [('r', hrt), ('b', M(G((36, 66, 44, 104, 9, 8)), .26 * hs, .26 * hs, 14, hx - 90, hy - 100, (90, 100)))]
    L = [('k', U(hollow.buffer(1), spine.buffer(1.4), hide, rump, neck, arms, tail, turn(U(head, ears, wh)))), ('b', U(tufts, rings.intersection(tail.buffer(-1)), turn(U(chin, inner)))), ('k', turn(incs.buffer(1.6))), ('b', turn(incs))] + HL
    over = [('k', breast.buffer(1.8)), ('b', breast), ('k', G((cx(y0), y0 + 2, cx(y0 + tall * .4) + 1, y0 + tall * .4, 1.8), (cx(y0) + 3, y0 + tall * .5, cx(y0 + tall * .7) + 2, y0 + tall * .8, 2.0)))]
    return [(r, turned(g)) for r, g in L], parts, [(r, turned(g)) for r, g in over]


def ribs(n, left):
    each, count, pairs, step = rib_plan(n)
    L, parts, over = ribs_parts(pairs)
    L = list(L)
    reds = []
    for i in range(count):
        o = max(0.0, min(1.0, (left - i * each) / each))
        p = parts[i]
        if o >= 1:
            L += [('k', p['full'].buffer(1.7)), ('b', p['full']), ('k', p['shade'])]
        else:
            g, red = p['stubs'][1 if o >= .5 else 0]
            L += [('k', g.buffer(1.7)), ('b', g), ('r', red)]
    return L + over


if __name__ == '__main__':
    import look
    which = sys.argv[2]
    f = {'jaw': jaw, 'heart': heart, 'ribs': ribs}[which]
    states = ((8, 8, 0), (8, 5, .5), (8, 1, 0), (4, 4, 0), (4, 2, 0), (1, 1, 0), (16, 11, 0), (24, 15, .5), (42, 30, 0))
    if which == 'ribs':
        look.sheet([('', f(a, b), '%d/%d' % (b, a)) for a, b, s in states], 3, (310, 186), sys.argv[1], at=(186, 62), sc=1.6)
    else:
        look.sheet([('', f(a, b, s), '%d/%d' % (b, a)) for a, b, s in states], 3, (310, 186), sys.argv[1], at=(176, 62), sc=1.6)
