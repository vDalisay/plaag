"""The rat king: rats bound by their tails round the number. Every rat is a share."""
from rig import *

MID = (128, 128)
SIZE = (256, 256)
RING = 44.0


def leg(pts, w0, w1, toes=3, s=1.0, spread=26):
    g = [taper(pts, w0, w1)]
    (ax, ay), (bx, by) = pts[-2], pts[-1]
    an = math.atan2(by - ay, bx - ax)
    for i in range(toes):
        q = an + math.radians((i - (toes - 1) / 2) * spread)
        l = (8 if i != 1 else 10) * s
        g.append(taper([(bx - math.cos(an) * 1.5, by - math.sin(an) * 1.5), (bx + math.cos(q) * l * .6, by + math.sin(q) * l * .6), (bx + math.cos(q + .2) * l, by + math.sin(q + .2) * l)], w1 * .9, .5))
    return U(*g)


def body(kind, beat):
    """Local: the rump at 0,0, the head toward +x, the belly toward +y."""
    if kind == 'a':     # stretched out, scrabbling
        k = 3 * beat
        pts = [(-3, 1), (2, -11), (14, -21), (32, -24), (50, -19), (62 + k, -17), (74 + k, -20), (86 + k, -13), (97 + k, -5), (99 + k, -1, 'c'), (92 + k, 1), (84 + k, 1, 'c'), (90 + k, 6, 'c'), (82 + k, 9), (72 + k, 6), (64, 9), (50, 11), (34, 9), (18, 13), (4, 10)]
        mouth = P_((83 + k, 1.4), (96 + k, 0.8), (89 + k, 5.6))
        eye = (80 + k, -10)
        ear = [(70 + k, -16), (61 + k, -20), (58 + k, -29), (65 + k, -34), (73 + k, -30), (76 + k, -21)]
        legs = [leg([(60, 4), (72, 14 - k), (84, 12 - k * 2)], 9, 3.2), leg([(54, 6), (60, 18), (71 + k, 23 + k)], 8, 3), leg([(16, 6), (14, 20), (0 - k, 24 + k), (-9, 18 + k)], 13, 3.2)]
        wh = G((94 + k, -4, 108 + k, -14, 1.8, 3), (94 + k, -2, 110 + k, -4, 1.8, 2))
        inc = P_((91 + k, 0), (95 + k, -.6), (93 + k, 7))
        cuts = G((10, -17, 30, -22.5, 3.6, -2), (28, -18, 50, -17, 3.2, -2), (44, -11, 60, -13, 2.6, -1), (74 + k, -17, 90 + k, -8, 2.8, -1.4), (7, -6, 14, 6, 3.4, 5), (22, 7, 18, -6, 2.0, 3), (52, 5, 58, -5, 2.2, 2))
        ribs = [((36, -8), (33, 5)), ((43, -8), (41, 6)), ((50, -8), (49, 7))]
    else:               # head thrown back, squealing
        k = 3 * beat
        pts = [(-3, 2), (0, -10), (10, -21), (26, -26), (42, -22), (54, -20), (62, -27 - k), (69, -38 - k), (80, -47 - k), (88, -53 - k), (92, -51 - k, 'c'), (89, -43 - k), (80, -36 - k, 'c'), (90, -36 - k, 'c'), (86, -29 - k), (78, -23), (72, -11), (62, 1), (48, 8), (32, 8), (16, 13), (4, 11)]
        mouth = P_((80, -36 - k), (90, -43 - k), (93, -37 - k), (88, -34 - k))
        eye = (77, -39 - k)
        ear = [(64, -30 - k), (54, -30 - k), (46, -38 - k), (49, -46 - k), (58, -47 - k), (66, -39 - k)]
        legs = [leg([(66, -6), (78, -2 - k), (89, -10 - k)], 9, 3.2), leg([(58, 2), (68, 12 + k), (80, 12 + k)], 8, 3), leg([(16, 6), (18, 20), (6, 27 + k), (-4, 24 + k)], 13, 3.2)]
        wh = G((86, -50 - k, 92, -66 - k, 1.8, 3), (88, -49 - k, 101, -60 - k, 1.8, 2))
        inc = P_((85.5, -44 - k), (89, -47 - k), (91.5, -39 - k))
        cuts = G((7, -17, 24, -24.5, 3.6, -2), (22, -20, 42, -19, 3.2, -2), (38, -13, 54, -16, 2.6, -1), (66, -33 - k, 80, -46 - k, 2.8, -2), (6, -6, 14, 6, 3.4, 5), (21, 6, 18, -6, 2.0, 3), (50, 3, 58, -8, 2.2, 2))
        ribs = [((34, -9), (31, 4)), ((41, -9), (40, 5)), ((48, -10), (49, 3))]
    b = furred(spline(pts), 3.6, 4.2, .9, [(.08, .26)], jitter=.6)
    e = poly(spline(ear))
    return {'ink': U(b, *legs, e).difference(mouth), 'wh': wh, 'cuts': cuts, 'mouth': mouth, 'inc': inc, 'eye': eye, 'ear': e.buffer(-2.8), 'ribs': ribs, 'body': b}


def gash(a, b, w, bow):
    """A wound: bone lips, red in it."""
    return [('b', gouge(a, b, w + 3.4, bow)), ('r', gouge(a, b, w, bow))]


def living(kind, beat, stage):
    B = body(kind, beat)
    x, y = B['eye']
    L = [('k', U(B['ink'], B['wh'], B['mouth'].buffer(1.2))), ('r', B['mouth'].buffer(-.4)), ('b', B['inc']), ('b', B['cuts'].intersection(B['ink'])), ('b', B['ear'])]
    if stage == 0:
        L += [('b', ell(x, y, 3.0, 2.6)), ('k', ell(x + .8, y, 1.4))]
    elif stage == 1:
        L += [('b', ell(x, y, 3.0, 2.2)), ('k', ell(x + .8, y, 1.3))] + gash((28, -17), (40, -1), 4.6, 2)
    else:
        L += [('b', G((x - 4, y, x + 4, y + .6, 2.0, 1)))] + gash((26, -18), (38, 0), 5.2, 2) + gash((42, -15), (54, 2), 4.6, 2) + gash((12, -12), (21, 2), 4.2, 2) + [('r', U(hang((37, 4), 2.6, 12), hang((52, 4), 2.2, 9)))]
    return L


def dead(kind, stage):
    """On its back, legs to the sky; then gnawed, then bones."""
    f = 1 if kind == 'a' else -1
    sp = [(0, 0), (14, 8), (32, 11), (50, 8), (62, 2)]
    hx, hy = 68, -2
    skull = [(60, -1), (64, -9), (73, -11), (80, -8), (87, -3), (97, 1), (103, 5, 'c'), (99, 8), (88, 6, 'c'), (84, 9), (76, 6, 'c'), (70, 8), (62, 5)]
    legs = [leg([(54, -2), (58, -15), (52, -24)], 8, 2.8, 3, .8, 34), leg([(44, -4), (42, -18), (48, -26)], 7, 2.6, 3, .8, 34), leg([(16, -2), (20, -18), (10, -27)], 11, 3, 3, .9, 34), leg([(9, 0), (6, -14), (-3, -20)], 9, 2.8, 3, .9, 34)]
    pts = [(-3, 0), (3, -8), (18, -11), (36, -12), (52, -9), (62, -8), (74, -13), (86, -9), (97, 0), (99, 4, 'c'), (90, 5, 'c'), (84, 4, 'c'), (90, 10, 'c'), (80, 12), (68, 11), (56, 15), (40, 18), (20, 17), (4, 10)]
    b = furred(spline(pts), 3.4, 4.2, -.6, [(.62, .95)], jitter=.6)
    ear = poly(spline([(66, 8), (58, 14), (56, 22), (63, 26), (71, 22), (74, 13)]))
    ink = U(b, *legs, ear)
    if stage == 3:
        return [('k', U(ink, G((90, 2, 104, -4, 1.8, 2), (90, 4, 106, 4, 1.8, 1)))), ('b', G((8, 14, 26, 15, 3.0, 1), (26, 15, 46, 14, 2.8, 1), (14, -6, 24, -8, 2.0), (40, -8, 52, -6, 2.2))), ('b', ear.buffer(-2.8)), ('b', G((76, -4, 84, 1, 2.2), (83, -5, 77, 2, 2.2)))] + gash((28, -8), (36, 9), 5.6, 2) + [('r', U(taper([(86, 6), (94, 10), (99, 18)], 5, 4), hang((34, 14), 3, 13)))]
    # Bones: what is bare depends on how far it is gnawed.
    bones = []
    spine = U(*[ell(x, y, 3.6, 2.9, 20 * math.sin(i)) for i, (x, y) in enumerate([tuple(p) for p in np.array(spline(sp, closed=False, n=5))[::2]])])
    pelvis = U(taper([(3, 2), (9, -4), (18, -3)], 5, 3), ell(8, 4, 4, 3))
    rib = [taper([(26 + 7 * i, 9 - abs(i - 2) * .6), (23 + 7.4 * i, -2), (27 + 7 * i, -12 + abs(i - 2.2) * 2.2)], 3.6, 1.6) for i in range(5)]
    hl = U(taper([(12, 0), (21, -14)], 4, 3), ell(21, -14, 2.6), taper([(21, -14), (12, -25)], 3, 2.2), taper([(12, -25), (4, -28)], 2.4, .6))
    fl = U(taper([(56, 2), (60, -12)], 3.8, 2.8), ell(60, -12, 2.4), taper([(60, -12), (52, -22)], 2.8, 2), taper([(52, -22), (46, -25)], 2.2, .6))
    sk = poly(spline(skull))
    sock = U(ell(75, -3.4, 4.2, 3.4, 20), P_((93, 1), (99, 4), (94, 4)), P_((68, 1), (80, 3), (70, 4)))
    jawb = taper([(70, 9), (82, 13), (93, 10)], 4.4, 2.0)
    inc = U(P_((96, 6), (102, 6), (99, 15)), P_((89, 12), (94, 13), (95, 7)))
    cracks = G((66, -6, 72, -1, 1.4), (84, -6, 86, -1, 1.2))
    all_ = U(spine, pelvis, *rib, hl, fl, sk, jawb, inc)
    if stage == 6:
        return [('k', all_.buffer(2.5)), ('b', all_), ('k', U(sock, cracks)), ('k', U(*[G((x, 3, x + 2, 14, 1.0)) for x in (12, 22, 32, 42, 52)]).intersection(spine))]
    if stage == 4:
        hide = ink
        hole = poly(spline([(20, -9), (32, -13), (46, -11), (54, -4), (50, 8), (38, 12), (24, 10), (18, 2)]))
        raw = [('r', hole.buffer(1.8)), ('k', hole)]
        bare = U(*rib).intersection(hole.buffer(1))
        return [('k', hide), ('b', G((4, 12, 16, 15, 2.6, 1), (56, 12, 66, 9, 2.2, 1))), ('b', ear.buffer(-2.8)), ('b', G((76, -4, 84, 1, 2.2), (83, -5, 77, 2, 2.2)))] + raw + [('b', bare)] + [('r', U(taper([(86, 6), (94, 10), (99, 18)], 5, 4), hang((36, 14), 3, 10)))]
    # 5: the head and chest bare, the haunches still furred.
    edge = P_((-20, -40), (22, -40), (27, -26), (19, -14), (27, -6), (20, 4), (26, 12), (19, 30), (-20, 30))
    hide = U(b, legs[2], legs[3]).intersection(edge)
    bare = U(spine, *rib, fl, sk, jawb, inc).difference(edge.buffer(-3))
    return [('k', U(hide, bare.buffer(2.5))), ('b', bare), ('k', U(sock, cracks)), ('r', edge.buffer(2.2).difference(edge.buffer(-2)).intersection(hide)), ('b', G((4, 10, 14, 13, 2.4, 1)))]


def tail_rings(pts, w0, w1, n):
    out = []
    for i in range(n):
        p, d, nn, l = along(pts, .10 + .8 * i / n)
        w = w0 + (w1 - w0) * (.10 + .8 * i / n)
        out.append(gouge(tuple(p + nn * w * .46 - d), tuple(p - nn * w * .30 + d), 1.5, .8))
    return U(*out)


def knot_ring():
    """Three tails plaited round the middle."""
    cx, cy = MID
    segs = []
    n = 5
    for s in range(3):
        ph = s * 2 * math.pi / 3
        pts = []
        for a in np.linspace(0, 2 * math.pi, 181):
            w = 3 * a + .9 * math.sin(2 * a + .4) + ph
            r = RING + 7 + (4.5 + 8.5 * abs(math.sin(1.5 * a + .5)) ** 1.5) * math.sin(w) + 2.2 * math.sin(2 * a + s)
            pts.append((cx + r * math.cos(a), cy + r * math.sin(a), math.cos(w)))
        segs.append(pts)
    # Split into short arcs, drawn from under to over.
    arcs = []
    for s, pts in enumerate(segs):
        for i in range(0, 180, 12):
            q = pts[max(0, i - 1):i + 14]
            arcs.append((sum(p[2] for p in q) / len(q), s, [(p[0], p[1]) for p in q]))
    arcs.sort()
    layers = []
    for z, s, q in arcs:
        g = LineString(q).buffer([7.4, 5.2, 6.2][s], cap_style=2)
        layers.append((g, q, s))
    ink = U(*[g for g, _, _ in layers])
    out = [('k', ink.buffer(1.4))]
    cut = Polygon()
    for g, q, s in layers[::-1]:
        L = LineString(q)
        m = []
        for t in (.2, .5, .8):
            p = np.array(L.interpolate(t, normalized=True).coords[0])
            p2 = np.array(L.interpolate(min(1, t + .03), normalized=True).coords[0])
            d = (p2 - p) / max(1e-6, np.linalg.norm(p2 - p))
            nn = np.array([-d[1], d[0]])
            w = [7.4, 5.2, 6.2][s]
            m.append(gouge(tuple(p - nn * w * .95 - d), tuple(p + nn * w * .25 + d), 1.7, .8))
        edge = g.buffer(.2).exterior if g.geom_type == 'Polygon' else None
        lines = U(*m)
        side = LineString(q).parallel_offset([7.4, 5.2, 6.2][s] - .2, 'left')
        lines = U(lines, LineString(q).buffer([7.4, 5.2, 6.2][s] + .9, cap_style=2).difference(LineString(q).buffer([7.4, 5.2, 6.2][s] - .5, cap_style=2)).difference(Point(*MID).buffer(RING - 4)))
        out.append(('b', lines.difference(cut).intersection(ink)))
        cut = U(cut, g.buffer(.9))
    return out


def build():
    P = {}
    for kind in 'ab':
        for beat in (0, 1):
            reseed(31 + ord(kind))
            for st in range(3):
                P['%s%d_%d' % (kind, beat, st)] = living(kind, beat, st)
        for st in range(3, 7):
            reseed(41 + ord(kind))
            P['%s0_%d' % (kind, st)] = dead(kind, st)
    for st in (3, 4, 5, 6):
        P['b0_%d' % st] = [(r, affinity.scale(g, 1, 1, origin=(0, 0))) for r, g in P['b0_%d' % st]]
    t = [(6, 2), (-6, 3), (-16, -3), (-25, 4), (-33, 14)]
    P['tail'] = [('k', taper(t, 8.5, 5.5)), ('b', tail_rings(t, 8.5, 5.5, 6))]
    tip = [(0, 0), (10, 4), (20, -2), (30, 2), (38, -4)]
    P['tip0'] = [('k', taper(tip, 6, 1.2)), ('b', tail_rings(tip, 6, 1.2, 5))]
    tip1 = [(0, 0), (10, 2), (20, 6), (29, 2), (36, 8)]
    P['tip1'] = [('k', taper(tip1, 6, 1.2)), ('b', tail_rings(tip1, 6, 1.2, 5))]
    reseed(5)
    disc = poly([(MID[0] + (RING + 1.5 * math.sin(a * 5) + R.uniform(-.6, .6)) * math.cos(a), MID[1] + (RING + 1.5 * math.sin(a * 5)) * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 60, endpoint=False)])
    P['disc'] = [('k', disc)]
    P['ring'] = knot_ring()
    return P


# How many are bound, their way out, size, which and whether turned over.
KINGS = {
    3: [(-108, .94, 'b', 1, 14, .24), (20, 1.0, 'a', 1, 8, .22), (146, 1.0, 'a', -1, -14, .22)],
    4: [(-122, .95, 'b', 1, 18, .24), (-34, .96, 'a', 1, -8, .24), (58, .94, 'a', -1, 20, .26), (152, 1.0, 'b', -1, -6, .26)],
    5: [(-114, .97, 'b', 1, 14, .26), (-44, .86, 'a', 1, -10, .24), (24, .95, 'b', 1, 16, .26), (96, .86, 'a', -1, -14, .22), (168, .96, 'a', -1, 10, .24)],
    6: [(-118, .92, 'b', 1, 10, .24), (-62, .78, 'a', 1, 14, .22), (-6, .92, 'b', 1, 18, .24), (52, .80, 'a', 1, -10, .22), (112, .90, 'a', -1, -12, .24), (174, .84, 'b', -1, -8, .22)],
    7: [(-118, .90, 'b', 1, 12, .24), (-70, .72, 'a', 1, 12, .20), (-16, .92, 'b', 1, 16, .24), (36, .74, 'a', 1, -10, .20), (86, .84, 'a', -1, -14, .22), (140, .74, 'b', -1, -6, .20), (188, .88, 'a', -1, 8, .24)],
}
LOOSE = [(-82, 'tip0', 1, 1.0), (62, 'tip1', -1, 1.1), (132, 'tip0', -1, .9)]


def count(most):
    return 3 if most <= 3 else 4 if most <= 6 else 5 if most <= 12 else 6 if most <= 26 else 7


def draw(P, left, most, beat=0, kill=None):
    n = count(most)
    king = KINGS[n]
    steps = n * 6
    lost = round((1 - left / most) * steps)
    order = [(1 + 2 * i) % n for i in range(n)] if n % 2 else [i for i in range(n)]
    seen, o2 = set(), []
    for i in order + list(range(n)):
        if i not in seen:
            seen.add(i); o2.append(i)
    st = [0] * n
    for i in o2:
        st[i] = min(6, lost)
        lost -= st[i]
    items = []
    for i, (an, s, kind, f, lean, away) in enumerate(king):
        at = (MID[0] + (RING + 6 + 34 * away) * math.cos(math.radians(an)), MID[1] + (RING + 6 + 34 * away) * math.sin(math.radians(an)))
        items.append((i, at, an + lean, s, kind, f))
    prints = []
    def put(name, **kw):
        for role, g in P[name]:
            if not g.is_empty:
                prints.append((role, place(g, **kw)))
    for i, at, an, s, kind, f in items:
        put('tail', pivot=(0, 0), move=at, turn=an, sx=s, sy=s * f)
    for i, at, an, s, kind, f in items:
        b = (beat + i) % 2 if st[i] < 3 else 0
        put('%s%d_%d' % (kind, b, st[i]), pivot=(0, 0), move=at, turn=an, sx=s * .90, sy=s * 1.14 * f)
    for an, name, f, s in LOOSE:
        put(name, pivot=(0, 0), move=(MID[0] + (RING + 8) * math.cos(math.radians(an)), MID[1] + (RING + 8) * math.sin(math.radians(an))), turn=an, sx=s, sy=s * f)
    put('disc')
    put('ring')
    L = [('b', unary_union([g.simplify(.15) for _, g in prints]).buffer(RIM, join_style=1))] + prints
    cur, mst = str(left), '/%d' % most
    sc = 1.55
    w = look.width(cur, sc)
    g1, _ = look.number(cur, MID[0] - w / 2, MID[1] - 35, sc)
    w2 = look.width(mst, .85)
    g2, _ = look.number(mst, MID[0] - w2 / 2, MID[1] + 13, .85)
    L += [('k', U(g1, g2).buffer(3)), ('b', U(g1, g2))]
    return swap(L) if left <= 1 else L


if __name__ == '__main__':
    P = build()
    st = ((8, 8), (7, 8), (6, 8), (5, 8), (3, 8), (2, 8), (1, 8), (4, 4), (9, 16), (31, 42), (3, 3), (42, 42))
    sheet([(draw(P, a, b), '') for a, b in st], 4, SIZE, sys.argv[1], float(sys.argv[2]))