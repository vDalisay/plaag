"""The plague flea: its belly is a clear bag, the blood in it the health."""
from rig import *

SIZE = (236, 214)
FRONT = (150, 96)      # where the belly joins the chest
# Swollen to shrivelled: back, depth above and below, how far the plates lie apart.
SWELL = [(140, 78, 74), (134, 72, 68), (124, 62, 60), (112, 50, 50), (98, 37, 40), (86, 25, 30)]


def belly_line(k):
    back, up, dn = SWELL[k]
    x, y = FRONT
    e = x - back
    pts = [(x + 4, y - 24), (x - back * .18, y - up * .76), (x - back * .42, y - up * 1.0), (x - back * .70, y - up * .88), (x - back * .92, y - up * .46), (e, y + dn * .12),
           (x - back * .93, y + dn * .56), (x - back * .70, y + dn * .94), (x - back * .40, y + dn * 1.02), (x - back * .14, y + dn * .70), (x + 8, y + 24)]
    if k >= 4:          # dry: it falls in between its rings
        r = random.Random(k)
        pts = [(a + r.uniform(-3, 3) * (0 < i < 10), b + (4.5 if i % 2 else -2.5) * (0 < i < 10) * (1 if b < y else -1)) for i, (a, b) in enumerate(pts)]
    return pts


def bristle(p, d, l, w=2.2):
    p = np.array(p, float)
    d = np.array(d, float) / np.linalg.norm(d)
    n = np.array([-d[1], d[0]])
    return poly([tuple(p + n * w * .5), tuple(p + d * l * .6 + n * l * .06), tuple(p + d * l + n * l * .16), tuple(p + d * l * .6 - n * .3), tuple(p - n * w * .5)])


def rnd(a, b):
    return (math.sin(a * 12.9898 + b * 78.233) * 43758.5453) % 1.0


def belly(k):
    """[shell layers (behind the blood), inner ring, plates (over the blood)]."""
    reseed(100 + k)
    back, up, dn = SWELL[k]
    x, y = FRONT
    out = poly(spline(belly_line(k)))
    inner = out.buffer(-4.2)
    shell = [('k', out), ('b', inner)]
    plates, cuts, hairs, light = [], [], [], []
    tips = {}
    n = 6
    for i in range(n):
        u = (i + .15) / n
        u2 = (i + .88) / n
        for side in (-1, 1):
            h = up if side < 0 else dn
            reach = (.62 - .10 * abs(i - 2)) * (1.0 if side < 0 else .50) * (1 + .12 * math.sin(i * 2.3 + side))
            if k >= 4:
                reach *= 1.25
            x0, x1 = x + 2 - back * u, x + 2 - back * u2
            if k >= 3:
                x1 -= 4
            # A crescent plate from the edge toward the middle, its free edge to the rear.
            top0 = (x0 + 6, y + side * h * 1.25)
            top1 = (x1 + 1, y + side * h * 1.25)
            tip = (x1 + 7 + back * .03, y + side * h * (1.0 - reach))
            mid0 = (x0 - back * .010, y + side * h * .62)
            mid1 = (x1 - back * .022, y + side * h * .60)
            pl = poly(spline([top0, mid0, (x0 - back * .035, y + side * h * (1.06 - reach)), tip, mid1, top1], n=8)).intersection(out)
            plates.append(pl)
            tips[i, side] = tip
            L = np.array(spline([top1, mid1, tip], closed=False, n=8))
            cuts.append(gouge(tuple(L[4] + [3.2, side * 2]), tuple(L[-4] + [2.6, 0]), 2.6 if side < 0 else 2.0, -1.6 * side))
            cuts.append(gouge((x0 + 1, y + side * h * .90), (x0 - back * .02, y + side * h * (.60 + .1 * (i % 2))), 2.2, side * 1.2))
            for q in (6, 11, 15):
                if q < len(L) - 1 and (side < 0 or q != 11):
                    hairs.append(bristle(L[q], (-1.0, side * .35), (9 + 5 * R.random()) * (.9 if k < 4 else .8), 2.4))
            # Bristles outside the line of the back.
            edge = out.exterior.interpolate(out.exterior.project(Point(x1 + 2, y + side * h)))
            hairs.append(bristle((edge.x, edge.y), (-1.0, side * .5), 11 + 5 * R.random(), 3.0))
    tail = [bristle((x - back + 3, y + dn * (.12 + .12 * q)), (-1, -.6 + .5 * q), 15 - 2 * abs(q), 3.2) for q in (-2, -1, 0, 1, 2)]
    PL = U(*plates)
    seams = []
    for i in range(n - 1):
        a, b = np.array(tips[i, -1]), np.array(tips[i, 1])
        m = a + (b - a) * (.52 + .12 * math.sin(i * 1.7))
        seams.append(taper([tuple(a), tuple((a + m) / 2 + [-4.5, 0]), tuple(m + [-5, 0])], 3.4, .4))
        seams.append(taper([tuple(b), tuple(b + (m - b) * .42 + [-2.5, 0])], 3.0, .4))
    # The dark of the round: sawn in from the chest and along the bottom.
    dark = []
    for i in range(13):
        a0 = math.radians(-34 + i * 11.5)
        rx, ry = back * .52, dn * .98
        cx_, cy_ = x - back * .48, y + (dn - up) * .1
        ex, ey = cx_ + rx * math.cos(a0) * 1.02, cy_ + ry * math.sin(a0) * 1.04
        l = (.20 + .22 * rnd(i, 3)) * (1.0 if 2 < i < 11 else .7)
        dark.append(gouge((ex + 4 * math.cos(a0), ey + 4 * math.sin(a0)), (cx_ + rx * math.cos(a0 + .16) * (1 - l), cy_ + ry * math.sin(a0 + .16) * (1 - l)), 4.6 + 3 * rnd(i, 5), 2))
    dark = U(*dark).intersection(inner.buffer(.5)) if k < 5 else Polygon()
    # Through the clear skin: the gut, forked, and what ran down the wall.
    gut = Polygon()
    if k in (1, 2, 3, 4):
        gx, gy = x - back * .05, y - up * .30
        gut = U(taper([(gx, gy), (gx - back * .22, gy - up * .18), (gx - back * .46, gy - up * .02), (gx - back * .64, gy + up * .10)], 7, 1.2), taper([(gx - back * .22, gy - up * .17), (gx - back * .34, gy + up * .10), (gx - back * .36, gy + up * .34)], 4.4, 1), taper([(gx - back * .46, gy - up * .02), (gx - back * .60, gy - up * .16), (gx - back * .72, gy - up * .14)], 4, .8))
    shell.append(('r', U(hang((x - back * .80, y - up * .36), 2.6, up * .5, 1), hang((x - back * .62, y - up * .52), 2.0, up * .30), hang((x - back * .22, y - up * .50), 2.4, up * .42, -1)).intersection(inner)) if 0 < k < 5 else ('r', Polygon()))
    shell.append(('k', gut.intersection(inner)))
    shine = G((x - back * .78, y - up * .10, x - back * .70, y + dn * .40, 6.0, 5), (x - back * .60, y + dn * .10, x - back * .57, y + dn * .34, 3.0, 2), (x - back * .34, y - up * .06, x - back * .33, y + dn * .12, 2.6, 1)) if k < 4 else G((x - back * .7, y, x - back * .5, y + 4, 2.2, 1))
    over = [('k', U(PL, dark, U(*seams).intersection(inner), *hairs, *tail)), ('b', U(*cuts).intersection(PL.buffer(-.8)))]
    if k >= 4:
        over.append(('k', U(*[G((x - back * (.2 + .22 * q), y - 8, x - back * (.24 + .2 * q), y + 12, 2.4, 4 - 2 * q)) for q in range(4)])))
    return shell, inner, over, shine


def limb(pts, ws):
    """Segments: thigh, shin, foot; spines on the shin, a claw."""
    g = []
    for i in range(len(pts) - 1):
        g.append(taper([pts[i], ((pts[i][0] + pts[i + 1][0]) / 2 + (pts[i + 1][1] - pts[i][1]) * .06, (pts[i][1] + pts[i + 1][1]) / 2 - (pts[i + 1][0] - pts[i][0]) * .06), pts[i + 1]], ws[i][0], ws[i][1], mid=ws[i][2] if len(ws[i]) > 2 else None))
    a, b = np.array(pts[1], float), np.array(pts[2], float)
    d = (b - a) / np.linalg.norm(b - a)
    n = np.array([-d[1], d[0]])
    for t in (.3, .55, .8, .97):
        for sd in (-1, 1):
            g.append(bristle(tuple(a + (b - a) * t + n * sd * 1.2), d + n * sd * .9, 11 if sd > 0 else 8, 3.2))
    e, f = np.array(pts[-2], float), np.array(pts[-1], float)
    d = (f - e) / np.linalg.norm(f - e)
    n = np.array([-d[1], d[0]])
    g.append(bristle(tuple(f - d), d + n * .7, 9, 2.6))
    g.append(bristle(tuple(f - d), d - n * .6, 8, 2.6))
    return U(*g)


def legs(pose):
    """hind, middle, fore; the cuts of light on the thighs."""
    if pose == 'curl':
        H = [(138, 114), (112, 138), (140, 152), (126, 168)]
        M_ = [(150, 116), (148, 140), (164, 146), (156, 160)]
        F = [(168, 112), (176, 132), (186, 130), (182, 144)]
    else:
        k = {'a': 0, 'b': 1, 'kick': 4}[pose]
        H = [(142, 112), (92 - k, 136 - k), (128 + k * 2, 176), (96 + k * 6, 208 - k)]
        M_ = [(152, 118), (158, 152 - k), (184 + k * 2, 168), (190, 192 - k * 2)]
        F = [(170, 112), (184 + k, 138), (206, 146 - k * 2), (218 + k, 168 - k * 3)]
    ink = [limb(H, [(20, 13, 36), (12, 8), (7.5, 4.6)]), limb(M_, [(15, 10, 19), (9, 6), (6, 3.6)]), limb(F, [(14, 9, 16), (8, 5.6), (5.4, 3.4)])]
    cut = []
    for pts, w in ((H, 6.4), (M_, 3.6), (F, 3.0)):
        a, b = np.array(pts[0], float), np.array(pts[1], float)
        d = (b - a) / np.linalg.norm(b - a)
        n = np.array([-d[1], d[0]])
        cut.append(gouge(tuple(a + (b - a) * .28 - n * w * .9), tuple(a + (b - a) * .86 - n * w * .7), w, w * .5))
        a, b = np.array(pts[1], float), np.array(pts[2], float)
        cut.append(gouge(tuple(a + (b - a) * .1), tuple(a + (b - a) * .7), w * .5))
    return [[('k', ink[i]), ('b', U(cut[2 * i], cut[2 * i + 1]).intersection(ink[i]))] for i in range(3)]


def build():
    P = {}
    rings = []
    for k in range(len(SWELL)):
        shell, inner, over, shine = belly(k)
        P['shell%d' % k] = shell
        P['plates%d' % k] = over
        P['shine%d' % k] = [('b', shine)]
        rings.append(inner)
    P['_rings'] = rings
    for pose in ('a', 'b', 'kick', 'curl'):
        for i, l in enumerate(legs(pose)):
            P['leg%d_%s' % (i, pose)] = l
    reseed(7)
    # The chest: three plates, each lapping the one behind it.
    chest = poly(spline([(132, 62), (146, 54), (162, 54), (178, 60), (184, 78), (182, 102), (172, 118), (154, 124), (138, 120), (130, 100)]))
    seams = G((150, 58, 144, 116, 3.4, 8), (166, 58, 161, 116, 3.0, 7), (138, 66, 133, 84, 3.0, 2), (156, 64, 152, 84, 2.2, 2), (172, 66, 169, 82, 2.2, 2))
    comb = U(*[bristle((147 - i * .4, 54 + 5.6 * i), (-1, -.30 + .12 * i), 13 - i * .8, 4.4) for i in range(8)])
    P['chest'] = [('k', U(chest, comb)), ('b', seams.intersection(chest))]
    head = poly(spline([(170, 58), (182, 57), (194, 63), (206, 74), (215, 90), (220, 108), (219, 120, 'c'), (210, 114), (198, 118), (184, 118), (174, 110), (168, 90)]))
    cheek = U(*[bristle((203 - 5.4 * i, 114 + .6 * i), (-.36, 1), 16 - 1.4 * i, 4.6) for i in range(5)])
    hc = G((182, 62, 202, 74, 4.0, -2), (204, 77, 216, 100, 3.6, -2.4), (178, 72, 178, 102, 2.8, 3), (186, 110, 206, 106, 2.4, 1.6), (186, 72, 196, 79, 1.8, -1))
    P['head'] = [('k', U(head, cheek)), ('b', hc)]
    def eye(open_):
        e = poly(spline([(193, 93, 'c'), (198, 88), (204, 87), (207, 89, 'c'), (205, 94), (199, 96)]))
        brow = G((188, 90, 199, 82, 2.6, -2), (198, 82, 209, 86, 2.0, -1))
        if open_ <= 0:
            return [('b', G((192, 92, 207, 92, 2.4, 1.6)))]
        e = e.difference(P_((180, 70), (216, 70), (216, 80 + 10 * (1 - open_)), (186, 92 + 6 * (1 - open_) - 3)))
        return [('b', U(e, brow)), ('k', ell(201.6, 91.4, 1.6, 2.4, 14).intersection(e))]
    P['eye_wild'], P['eye_narrow'], P['eye_shut'] = eye(1), eye(.55), eye(0)
    P['eye_dead'] = [('b', G((191, 91, 207, 95, 2.4, 1), (194, 97, 206, 88, 2.2, -1)))]
    def mouth(dx, dy):
        sting = U(taper([(213, 112), (217 + dx * .6, 134 + dy), (212 + dx, 164 + dy)], 11, 1.2), taper([(206, 112), (206 + dx, 130 + dy), (208 + dx, 148 + dy)], 6, 1.2))
        palp = taper([(218, 108), (231, 114 + dy * .4), (236 + dx, 132 + dy)], 7, 2.0)
        return [('k', U(sting, palp)), ('b', G((215, 118, 215 + dx, 150 + dy, 2.2, -1.2), (224, 113, 231, 119, 1.8, -1)))]
    P['sting0'], P['sting1'] = mouth(0, 0), mouth(4, 3)
    P['sting2'] = mouth(0, 3) + [('r', U(taper([(216, 114), (218, 138), (212, 168)], 3, 3.6), hang((212, 162), 5.0, 18)))]
    P['feel0'] = [('k', U(bristle((190, 64), (-.5, -1), 26, 6), bristle((204, 74), (.4, -1), 20, 5)))]
    P['feel1'] = [('k', U(bristle((190, 64), (-.2, -1), 26, 6), bristle((204, 74), (.7, -1), 20, 5)))]
    # Horns come with growth: on the brow, down the neck, along the chest.
    P['horn0'] = [('k', U(bristle((206, 66), (.8, -1), 20, 8))), ('b', G((208, 62, 216, 52, 1.8)))]
    P['horn1'] = [('k', U(bristle((190, 60), (.3, -1), 30, 10), bristle((178, 62), (.0, -1), 18, 7))), ('b', G((191, 56, 195, 38, 2.2)))]
    P['horn2'] = [('k', U(bristle((164, 58), (-.2, -1), 34, 12), bristle((152, 60), (-.5, -1), 22, 8))), ('b', G((163, 52, 160, 34, 2.4)))]
    P['horn3'] = [('k', U(bristle((213, 74), (1, -.7), 30, 11), bristle((136, 66), (-.7, -1), 28, 9), bristle((218, 94), (1, -.1), 16, 7))), ('b', G((217, 70, 229, 60, 2.2)))]
    P['spurt0'] = [('k', S((0, -6), (14, -9), (30, -5), (38, 0), (28, 4), (12, 8), (0, 6)).buffer(2)), ('r', S((0, -6), (14, -9), (30, -5), (38, 0), (28, 4), (12, 8), (0, 6)))]
    s1 = U(taper([(0, 0), (20, -8), (40, -22), (52, -26)], 11, 3), taper([(0, 0), (24, 3), (48, 2), (64, 8)], 12, 3), taper([(0, 2), (16, 12), (30, 26)], 8, 3), ell(58, -28, 5, 4), ell(70, 10, 5.4, 4.2), ell(33, 32, 4, 4.6))
    P['spurt1'] = [('k', s1.buffer(2)), ('r', s1), ('b', G((10, -3, 26, -9, 1.8, 1)))]
    s2 = U(ell(50, -30, 6, 4.4, -30), ell(66, -36, 3.6, 2.8), ell(72, 10, 6, 4.4, 14), ell(88, 16, 3.4, 2.8), ell(38, 36, 4.6, 6), ell(34, -14, 4, 3), ell(48, 4, 4, 3))
    P['spurt2'] = [('k', s2.buffer(2)), ('r', s2)]
    return P


def blood(ring, share, tilt=0.0):
    x0, y0, x1, y1 = ring.bounds
    y = y1 - 2 - (y1 - y0 - 10) * share
    top = [(x0 - 9, y + tilt), (x0 + (x1 - x0) * .22, y + 2.4 + tilt * .4), (x0 + (x1 - x0) * .42, y - 1.8), (x0 + (x1 - x0) * .62, y + 2.0 - tilt * .3), (x0 + (x1 - x0) * .82, y - 1.2 - tilt * .7), (x1 + 9, y + 1 - tilt)]
    body_ = poly(top + [(x1 + 9, y1 + 9), (x0 - 9, y1 + 9)]).intersection(ring)
    line = LineString(top).buffer(1.5).intersection(ring)
    return body_, line


def draw(P, left, most, pose='a', tilt=0.0, sting='sting0', eye=None, feel='feel0', swell=None, spurt=None, low=None):
    share = left / most
    low = left <= 1 if low is None else low
    k = swell if swell is not None else min(5, int(round((1 - share) * 5)))
    if low and most > 1:
        k = 5
    tier = 0 if most <= 4 else 1 if most <= 8 else 2 if most <= 16 else 3 if most <= 30 else 4
    big = [.82, .90, .96, 1.02, 1.08][tier]
    pose = 'curl' if k >= 5 else pose
    eye = eye or ('eye_dead' if low else 'eye_wild' if share > .5 else 'eye_narrow')
    prints = []
    def put(name, **kw):
        for role, g in (P[name] if isinstance(name, str) else name):
            if not g.is_empty:
                prints.append((role, place(g, **kw)))
    B = dict(pivot=FRONT, sx=big)
    put('leg0_' + pose); put('leg1_' + pose); put('leg2_' + pose)
    prints2 = prints
    put('shell%d' % k, **B)
    ring = P['_rings'][k]
    b, line = blood(ring, share * .86 + .04 if k < 5 else .12, tilt)
    put([('r', b), ('k' if False else 'b', line)], **B)
    put('shine%d' % k, **B)
    put('plates%d' % k, **B)
    for i in range(tier):
        put('horn%d' % i)
    put('leg0_' + pose)
    put('chest')
    put('leg1_' + pose); put('leg2_' + pose)
    put(feel)
    put(sting)
    put('head')
    put(eye)
    if spurt is not None:
        put('spurt%d' % spurt, move=(70, 60), turn=-140)
    L = [('b', unary_union([g.simplify(.15) for _, g in prints]).buffer(RIM, join_style=1))] + prints
    return swap(L) if left <= 1 else L


if __name__ == '__main__':
    P = build()
    st = ((8, 8), (7, 8), (6, 8), (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (4, 4), (9, 16), (31, 42), (1, 1))
    sheet([(draw(P, a, b), '%d/%d' % (a, b), a <= 1) for a, b in st], 4, (330, 220), sys.argv[1], float(sys.argv[2]), number_at=(234, 70))