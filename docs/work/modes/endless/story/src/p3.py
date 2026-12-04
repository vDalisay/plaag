"""Plate 3. Kings knelt to the light.

A vast church seen from low down. On a stair at the right the reliquary stands on its
altar, a gilt house of spires with the other shards in its windows, and their light
(the tamed light: bone, and the Church's own ink close in) is cut in rays out of the
dark across the floor. Four kings kneel up the stair toward it in a line, crowned,
heads bowed, their trains spread behind them; the nearest is huge and black at the
left, the furthest small at the altar's foot. Piers go up out of the plate."""
from common import *

REL = (842.0, 206.0)      # the light's heart, in the reliquary
FLOOR = 520.0


def rel_light(x, y):
    d = math.hypot((x - REL[0]) * 0.62, y - REL[1])
    return clamp(1.45 - d / 300.0) ** 1.3


def kneeler(b, at, h, seed, lit=(-1, 0.25), bow=0.0, crowned=True, train=1.0):
    """A king kneeling to the right, h tall from the floor to his crown's top, his train
    spread out behind him on the floor; lit from the right."""
    r = random.Random(seed)
    s = h / 100.0
    ang = bow * 0.42
    ca, sa = math.cos(ang), math.sin(ang)

    def hb(x, y):
        """The head and crown bow forward about the neck."""
        if y >= -70 or x > 20:
            return x, y
        dx, dy = x - 4, y + 70
        return 4 + dx * ca - dy * sa, -70 + dx * sa + dy * ca

    def X(x, y):
        x, y = hb(x, y)
        return at[0] + x * s, at[1] + y * s
    tl = 56 * train
    cloak = [(-34 - tl, 0), (-36, -3), (-34, -22), (-31, -44), (-24, -62), (-12, -71), (4, -72), (14, -68), (17, -58), (15, -46),
             (19, -34), (26, -22), (31, -9), (33, 0)]
    pts = [X(*p) for p in cloak]
    b.poly(rough(pts, 0.25 * s, seed, 1.4 * s), INK)
    # the arms forward and the hands joined, pointing up toward the light
    b.poly(ribbon([X(10, -56), X(22, -56), X(32, -60)], 8.5 * s, lambda t: 1.0 - 0.3 * t, seed=seed + 2), INK)
    hands = [X(30, -56), X(36, -63), X(42, -74), X(44, -72), X(40, -60), X(36, -54)]
    b.poly(hands, INK)
    # the head, a little forward, and the crown on it
    head = [X(-6, -71), X(-8, -80), X(-4, -88), X(5, -89), X(10, -84), X(12, -77), X(9, -71)]
    b.poly(head, INK)
    if crowned:
        cb = [(-9, -85), (-11, -101), (-5, -93), (-1, -104), (2, -93), (6, -103), (9, -92), (13, -99), (11, -84)]
        b.poly([X(*p) for p in cb], INK)
        b.poly(ribbon([X(-8, -88), X(1, -89), X(10, -87)], 1.8 * s, lambda t: v_cut(t, 0.6, 0.5), seed=seed + 3), BONE)
    # ermine: a capelet of bone on the shoulders and a hem along the train, spotted black
    # the capelet's lower edge is fur: a ragged run of tufts; its shadowed side hatched
    edge = [(16, -56)]
    for j in range(9):
        u = (j + 1) / 10
        edge.append((lerp(16, -26, u) + r.uniform(-1, 1), lerp(-55, -52, u) + (2.6 if j % 2 else -0.4) + r.uniform(-0.8, 0.8)))
    cape = [(-24, -61), (-14, -70), (2, -71), (13, -66)] + edge
    b.poly([X(*p) for p in cape], BONE)
    for j in range(6):
        y = -68 + j * 2.6
        b.poly(ribbon([X(-26, y + 1), X(-4 - j * 2.5, y)], 1.0 * s, lambda t: (1 - t) ** 0.7), INK)
    hem = [X(-34 - tl, 0), X(-34, -3), X(-33, -9)] + [X(-34 - tl * u + r.uniform(-1, 1), -6 + (1.6 if k % 2 else 0)) for k, u in enumerate(np.linspace(0.1, 0.98, 9))]
    b.poly(hem, BONE)
    # the ermine's black tails, uneven, never a row
    for j in range(7):
        x, y = r.uniform(-20, 12), r.uniform(-68, -57)
        if x < -14 and y < -64:
            continue
        b.poly([X(x, y - 2.8), X(x + 1.0, y + 1.0), X(x + 0.2, y + 0.4), X(x - 1.1, y + 1.2)], INK)
    for j in range(int(6 * train) + 2):
        x = -36 - r.uniform(0.05, 0.95) * tl
        b.poly([X(x, -6.0 + r.uniform(0, 1)), X(x + 1.0, -2.2), X(x - 1.0, -2.0)], INK)
    # the light down his front: face, hands, knee; and along the train's folds
    b.polys(rim(pts, lit, 3.0 * s ** 0.5, 0.7 * s ** 0.5, seed=seed + 1, run=(8 * s, 30 * s), gap=(2, 5 * s), power=1.2, step=1.0), BONE)
    b.polys(rim(hands + [X(36, -54)], lit, 2.0 * s ** 0.5, 0.4 * s ** 0.5, seed=seed + 4, run=(6 * s, 20 * s), gap=(1, 3), power=1.0, step=0.8), BONE)
    b.polys(rim(head, lit, 2.4 * s ** 0.5, 0.5 * s ** 0.5, seed=seed + 5, run=(6 * s, 20 * s), gap=(1, 3), power=1.0, step=0.8), BONE)
    for j in range(3):
        b.poly(ribbon(bend(X(-26 + j * 7, -48 + j * 2), X(-34 + j * 9 - tl * 0.3 * (2 - j) / 2, -10), 3, 8), 1.3 * s ** 0.6, knife, seed=seed + 20 + j), BONE if j == 2 else DARK)


def back():
    b = Block()
    r = random.Random(30)
    # ---- the light: rays out of the reliquary over everything
    rays = []
    a = -math.pi
    while a < math.pi:
        rays.append([(REL[0] + math.cos(a) * d / 0.85, REL[1] + math.sin(a) * d) for d in np.arange(20, 1100, 3.0)])
        a += math.pi / 110 * r.uniform(0.75, 1.25)
    sky = b.mask_of([[(-10, -10), (1210, -10), (1210, FLOOR + 4), (-10, FLOOR + 4)]])
    tone_rows(b, rays, rel_light, seed=31, breaks=0.25, vary=0.2, tip=10, region=sky)
    # ---- the piers and arches, black, their faces to the light cut in long slivers
    piers = [(0, 120), (300, 46), (520, 30), (1060, 40), (1150, 60)]
    for k, (x, w) in enumerate(piers):
        p = [(x - w / 2, -10), (x + w / 2, -10), (x + w / 2 + 2, FLOOR + 40), (x - w / 2 - 2, FLOOR + 40)]
        b.poly(rough(p, 0.5, 40 + k, 3), INK)
        side = 1 if x < REL[0] else -1
        for j in range(3 if w > 40 else 2):
            xx = x + side * (w / 2 - 3 - j * 5)
            b.poly(ribbon([(xx, 0), (xx, FLOOR + 30)], (3.4 - j) * (0.6 + 0.6 * rel_light(xx, 300)), lambda t: v_cut(t, 0.5, 0.25), seed=50 + k * 5 + j), BONE)
    # pointed arches between them, high up, their soffits catching the light
    for k, (x0, x1, top) in enumerate([(300, 520, 30), (520, 1060, -60), (1060, 1150, 40)]):
        cx = (x0 + x1) / 2
        span = (x1 - x0) / 2
        for side in (-1, 1):
            pts = []
            for t in np.linspace(0, 1, 20):
                ang = t * 1.05
                pts.append((cx + side * (span - span * (1 - math.cos(ang)) / (1 - math.cos(1.05))), 300 - (300 - top) * math.sin(ang) / math.sin(1.05)))
            rb = ribbon(pts, 22, lambda t: 1.0, seed=60 + k)
            b.poly(rb, INK)
            b.poly(ribbon([(p[0] - side * 8, p[1] + 6) for p in pts], 2.6, lambda t: v_cut(t, 0.5, 0.4), seed=62 + k + side), BONE)
    # the nearest pier at the left, huge, rimmed
    near = [(-10, -10), (118, -10), (122, 640), (-10, 640)]
    b.poly(near, INK)
    b.polys(rim(near, (-1, 0.2), 4.0, 2.0, seed=70, run=(60, 140), gap=(6, 18)), BONE)
    for j in range(5):
        y = 120 + j * 96 + r.uniform(-10, 10)
        b.poly(ribbon([(70, y), (118, y + 2)], 2.0, knife, seed=71 + j), BONE)
    # ---- the floor: flags in long receding cuts, lit toward the stair
    for k in range(7):
        y = FLOOR + 10 + k * k * 1.6 + k * 5
        pts = [(x, y + (x - 600) * 0.01) for x in range(120, 1200, 4)]
        b.polys(family([pts], lambda x, y: 0.35 + 0.5 * rel_light(x, y * 0.7), 3.0, least=0.2, breaks=1.5, seed=80 + k, tip=20), BONE)
    for k in range(9):
        x = 160 + k * 118 + r.uniform(-20, 20)
        b.poly(ribbon([(x + (x - REL[0]) * 0.02, FLOOR + 10), (x + (x - REL[0]) * 0.4, 600)], 1.4, knife, seed=90 + k), BONE)
    # ---- the stair and the altar, black, their nosings lit
    for k, (x0, y0) in enumerate([(560, 470), (610, 444), (660, 418), (700, 392)]):
        st = [(x0, y0), (1200, y0 - 8), (1200, y0 + 40), (x0 - 10, y0 + 40)]
        b.poly(st, INK)
        b.poly(ribbon([(x0 + 2, y0 + 1), (900, y0 - 3), (1180, y0 - 7)], 3.0, lambda t: 0.4 + 0.6 * v_cut(t, 0.2, 0.4), seed=100 + k), BONE)
    altar = [(730, 392), (725, 300), (960, 296), (962, 390)]
    b.poly(altar, INK)
    b.poly(ribbon([(722, 300), (842, 296), (964, 295)], 4.0, lambda t: 1.0, seed=110), BONE)
    # its frontal hangs in folds, a cross nowhere
    for j in range(7):
        x = 742 + j * 30
        b.poly(ribbon([(x, 306), (x + 2, 384)], 1.8, lambda t: v_cut(t, 0.3, 0.6), seed=111 + j), BONE)
    # ---- the reliquary: a gilt house of spires, its windows full of the shards' light
    reliquary(b)
    # ---- the kings, far to near
    kneeler(b, (712, 391), 58, 120, train=0.6)
    kneeler(b, (640, 443), 82, 121, train=0.7, bow=0.3)
    kneeler(b, (480, 520), 118, 122, train=0.9)
    border(b, 3)
    return b


def reliquary(b):
    x0, x1, base = 790, 894, 296
    house = [(x0, base), (x0, 196), (x0 - 6, 190), (x0 + 6, 150), (x0 + 16, 190), (x0 + 22, 190), (x0 + 22, 150), (x0 + 34, 118),
             (x0 + 52, 60), (x0 + 70, 118), (x1 - 22, 150), (x1 - 22, 190), (x1 - 16, 190), (x1 - 6, 150), (x1 + 6, 190), (x1, 196), (x1, base)]
    b.poly(house, INK)
    b.polys(rim(house, (-0.5, 1), 2.0, 0.8, seed=130, run=(8, 26), gap=(2, 6), least=0.0, power=0.0), BONE)
    # finials and a cross-less knop on the spire
    b.dot(x0 + 52, 56, 4, INK)
    b.dot(x0 + 52, 56, 1.6, BONE)
    # windows: lancets with the shards in them, the Church's ink
    for k, (cx, w, top, bot) in enumerate([(x0 + 18, 10, 206, 282), (x0 + 52, 16, 130, 282), (x1 - 18, 10, 206, 282)]):
        win = [(cx - w / 2, bot), (cx - w / 2, top + w * 0.7), (cx, top), (cx + w / 2, top + w * 0.7), (cx + w / 2, bot)]
        b.poly(win, BONE)
        rr = random.Random(140 + k)
        for j in range(3 if w > 12 else 2):
            yy = lerp(top + 18, bot - 14, (j + 0.5) / (3 if w > 12 else 2))
            sh = [(cx + rr.uniform(-2, 2), yy - 12), (cx + w * 0.3, yy - 2), (cx + rr.uniform(-1, 2), yy + 12), (cx - w * 0.3, yy + 1)]
            b.poly(sh, CHURCH)
    # the gilt work: little bone cuts on the buttresses
    for j in range(8):
        y = 200 + j * 11
        b.poly(ribbon([(x0 + 1, y), (x0 + 6, y - 3)], 1.2, v_cut, seed=150 + j), BONE)
        b.poly(ribbon([(x1 - 1, y), (x1 - 6, y - 3)], 1.2, v_cut, seed=160 + j), BONE)
    # the tamed light round it: short cuts in the Church's ink, close in
    r = random.Random(170)
    for j in range(46):
        a = r.uniform(0, 2 * math.pi)
        d0 = r.uniform(70, 96)
        ln = r.uniform(10, 46) * (1.4 if j % 5 == 0 else 1)
        p0 = (REL[0] + math.cos(a) * d0 / 0.85, REL[1] + math.sin(a) * d0)
        p1 = (REL[0] + math.cos(a) * (d0 + ln) / 0.85, REL[1] + math.sin(a) * (d0 + ln))
        if inside(house, *p0) or p0[1] > base - 4:
            continue
        b.poly(ribbon([p0, p1], r.uniform(1.6, 3.0), knife, seed=180 + j), CHURCH)


def candle(k, x, y):
    o = Block((x - 14, y - 46, 28, 60), S, CLEAR)
    o.poly([(x - 3.5, y), (x - 3, y - 22), (x + 3, y - 22), (x + 3.5, y)], BONE)
    o.poly(ribbon([(x + 1.5, y - 2), (x + 1.5, y - 20)], 1.2, knife), INK)
    r = random.Random(400 + k + int(x))
    flame(o, (x, y - 22), r.uniform(12, 18), 5.0, r.uniform(-0.25, 0.25), seed=k * 3 + int(x))
    return o


def king_drawing(k):
    """The nearest king, huge at the left foreground: k 0 upright, k 1 bowed lower."""
    o = Block((40, 240, 380, 380), S, CLEAR)
    kneeler(o, (318, 604), 292, 123, train=1.0, bow=[0.0, 1.0][k])
    return o


def overlays():
    out = {}
    for k in range(3):
        c = Block((700, 230, 280, 80), S, CLEAR)
        for x in (742, 942):
            cb = candle(k, x, 296)
            c.img.paste(cb.img, (int((cb.box[0] - c.box[0]) * S), int((cb.box[1] - c.box[1]) * S)), Image.fromarray(((np.asarray(cb.img) != CLEAR) * 255).astype(np.uint8)))
        out['p3_candles%d' % k] = (c, None)
    for k in range(2):
        out['p3_king%d' % k] = (king_drawing(k), None)
    return out


BOW = 2.6


def scene(t, reduced=False):
    st = int(t * 12) / 12.0
    L = [('p3_candles%d' % (0 if reduced else int(st * 6) % 3), 0, 0, 0)]
    L.append(('p3_king%d' % (1 if (not reduced and st >= BOW) else 0), 0, 0, 0))
    return L
