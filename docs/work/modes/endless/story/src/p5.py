"""Plate 5. The king hanged himself.

Seen from low under him. A dead oak's great limb climbs the sky on a long diagonal out
of its trunk at the left, bowed where the rope bites it; from it the king hangs near
and huge, black against a low pale dawn, swung off the plumb on the taut rope: his head
broken over to one side in the noose under the crown, the stone red in it; his hands
bone and slack, his shoes pointing down, his robe hanging dead. The sky is a dark dawn
cleared with the U-gouge, the clearings opening behind him, chatter left standing in
them. Far under him on the black land two villages burn, their roofs and a steeple
against the dawn, the flames leaning away on the wind. He sways a little, in
steps; at the end a crow comes down onto the limb."""
from common import *

HOR = 574.0
KNOT = (760.0, 50.0)         # where the rope leaves the limb: the king turns about it
GLOW = (760.0, 520.0)


def limb_y(x):
    """The great limb's middle line: up out of the trunk on a long diagonal, levelling
    high at the right, bowed down where the rope hangs from it."""
    u = clamp((x - 150) / 700.0)
    return 196 - 178 * (1 - (1 - u) ** 1.7) + 9 * math.exp(-((x - KNOT[0]) / 90.0) ** 2) + 3 * math.sin(x * 0.02)


def limb_half(x):
    return 28 * (1 - 0.62 * clamp((x - 120) / 1110) ** 0.8)


VILLAGES = [(196.0, 320.0, 260.0, 26.0), (960.0, 1100.0, 1040.0, 32.0)]   # x0, x1, steeple x, flames' height


def sky_light(x, y):
    d = math.hypot((x - GLOW[0]) * 0.5, (y - GLOW[1]) * 1.15)
    head = clamp(1.3 - math.hypot(x - KNOT[0] - 30, (y - KNOT[1] - 110) * 1.3) / 110.0)
    return min(1.0, 0.56 + 0.4 * clamp(1.25 - d / 470.0) ** 1.1 + 0.04 * smooth(300, 560, y) + 0.6 * head)


def village(b, x0, x1, spire_x, smoke_h, hill, seed):
    """A far village burning: a huddle of roofs, some fallen in, a steeple; flames
    going up out of them, leaning away on the wind."""
    r = random.Random(seed)

    # the roofs: gables of uneven size, some broken in; the steeple
    x = x0
    while x < x1:
        w = r.uniform(12, 22)
        h = r.uniform(6, 11)
        g = hill(x + w / 2) + 2
        if r.random() < 0.35:
            house = [(x, g + 4), (x, g - h), (x + w * 0.3, g - h - w * 0.2), (x + w * 0.42, g - h - 2), (x + w * 0.62, g - h - w * 0.3), (x + w, g - h), (x + w, g + 4)]
        else:
            house = [(x, g + 4), (x, g - h), (x + w / 2, g - h - w * 0.5), (x + w, g - h), (x + w, g + 4)]
        b.poly(house, INK)
        x += w * r.uniform(0.6, 0.95)
    g = hill(spire_x) + 2
    b.poly([(spire_x - 5, g + 4), (spire_x - 5, g - 26), (spire_x - 6, g - 26), (spire_x, g - 52), (spire_x + 6, g - 26), (spire_x + 5, g - 26), (spire_x + 5, g + 4)], INK)
    b.poly([(spire_x - 1.4, g - 20), (spire_x - 1.4, g - 14), (spire_x + 1.4, g - 14), (spire_x + 1.4, g - 20)], RED)
    fire(b, x0 + 4, x1 - 6, hill((x0 + x1) / 2) - 4, smoke_h, seed + 3, n=7, lean=-0.45, w=(5, 10))


def back():
    b = Block()
    r = random.Random(50)
    # ---- the sky: a grey dawn, palest low behind him
    gouge_sky(b, None, sky_light, 51, box=(-10, -10, 1220, HOR + 4), row=8.0, width=(7, 13), length=(34, 120),
              angle=lambda x, y: -0.05 + 0.03 * math.sin(x * 0.004 + y * 0.01), chat=1.2)
    # far clouds: long black bars across the dawn
    for k, (x0, x1, y, h) in enumerate([(380, 600, 452, 6), (800, 1080, 470, 5), (900, 1160, 418, 4), (120, 330, 470, 5)]):
        pts = [(x, y - h * math.sin(math.pi * (x - x0) / (x1 - x0)) ** 0.6) for x in np.linspace(x0, x1, 30)]
        pts += [(x, y + h * 0.4 * math.sin(math.pi * (x - x0) / (x1 - x0))) for x in np.linspace(x1, x0, 30)]
        b.poly(rough(pts, 0.6, 53 + k, 3), INK)
    # ---- the burnt land, low: far hills, two smokes going up
    hill = lambda x: HOR - 5 + 7 * math.sin(x * 0.009 + 1) + 3 * math.sin(x * 0.04)
    far = [(-5, HOR + 10)] + [(x, hill(x)) for x in range(-5, 1210, 6)] + [(1210, HOR + 10), (1210, 610), (-5, 610)]
    b.poly(rough(far, 0.6, 54, 3), INK)
    for k, (x0, x1, sx, sh) in enumerate(VILLAGES):
        village(b, x0, x1, sx, sh, hill, 58 + k * 20)
    # the near ground: black, a few furrows catching the dawn
    for k in range(5):
        y = HOR + 12 + k * 8 + k * k * 1.2
        pts = [(x, y + 2 * math.sin(x * 0.012 + k)) for x in range(0, 1200, 3)]
        nz = Noise(60 + k, 50)
        lt = lambda x, y, k=k, nz=nz: (0.5 - 0.06 * k) * clamp(1.1 - abs(x - GLOW[0]) / 500.0) * (0.5 + 0.5 * nz(x, y))
        b.polys(family([pts], lt, 2.6 + k * 0.3, least=0.14, breaks=2.0, seed=60 + k, tip=10), BONE)
    # ---- the oak: its trunk up the left edge, its great limb across the sky
    trunk = [(-10, 612), (30, 600), (70, 566), (112, 476), (128, 380), (146, 280), (170, 206), (214, 160), (150, 136),
             (112, 152), (82, 110), (60, 40), (48, -12), (-10, -12)]
    tr = rough(trunk, 1.4, 61, 4)
    b.poly(tr, INK)
    for k, (x0, a, ln) in enumerate([(40, 0.25, 150), (100, -0.05, 100), (10, 0.6, 80)]):
        b.poly(ribbon(bend((x0, 592), (x0 + math.cos(a) * ln, 604 + math.sin(a) * ln * 0.2), 8, 10), 24, lambda t: 1 - 0.9 * t, seed=62 + k), INK)
    limb = [(x, limb_y(x)) for x in np.arange(120, 1230, 8)]
    b.poly(ribbon(limb, 56, lambda t: 1.0 - 0.62 * t ** 0.8, wob=2.4, seed=63), INK)
    # dead boughs off the limb, clawing up, and a few hanging
    for k, (x, a, ln, w) in enumerate([(300, -1.9, 170, 17), (480, -1.25, 130, 12), (880, -1.75, 150, 12), (1070, -1.2, 120, 9),
                                       (580, 1.35, 70, 8), (990, 1.8, 60, 7), (250, 2.3, 90, 10), (200, -2.4, 140, 14)]):
        gnarl(b, (x, limb_y(x)), a, ln, w, 70 + k, lit=(-0.3, -1), depth=3 if ln > 100 else 2, spread=0.7, twist=0.4)
    # its top edge cut clear of the dark sky: a broken line along it
    top = [(x, limb_y(x) - limb_half(x) - 2.5) for x in np.arange(190, 1220, 6)]
    b.polys(family([top], lambda x, y: 0.8, 2.6, least=0.3, breaks=1.0, seed=66, tip=20), BONE)
    # the limb's lit underside (the dawn is low): long broken slivers; its bark
    under = [(x, limb_y(x) + limb_half(x) - 3.5) for x in np.arange(150, 1220, 6)]
    b.polys(family([under], lambda x, y: 0.75 * clamp(1.3 - abs(x - GLOW[0]) / 700), 4.4, least=0.16, breaks=0.8, seed=64, tip=24), BONE)
    for k in range(16):
        x0 = r.uniform(190, 1150)
        ln = r.uniform(30, 90)
        off = r.uniform(0.0, 0.7) * limb_half(x0)
        pts = [(x, limb_y(x) + off + 1.5 * math.sin(x * 0.05 + k)) for x in np.arange(x0, x0 + ln, 4)]
        b.poly(ribbon(pts, r.uniform(1.0, 2.0), knife, seed=65 + k), BONE)
    # the trunk's lit side and its bark: long slivers up its right
    b.polys(rim(tr, (1, 0.3), 4.0, 1.2, seed=80, run=(40, 120), gap=(8, 30)), BONE)
    for k in range(12):
        y0 = r.uniform(60, 560)
        x0 = 60 + (y0 / 600) * 50 + r.uniform(0, 34)
        b.poly(ribbon(bend((x0, y0), (x0 + 6 + r.uniform(-4, 4), y0 - r.uniform(40, 110)), r.uniform(-5, 5), 10), r.uniform(1.2, 2.2), knife, seed=81 + k), BONE)
    # the rope round the limb: a few turns, lit
    lx, ly = KNOT[0], limb_y(KNOT[0])
    for j in range(3):
        x = lx - 6 + j * 5
        b.poly(ribbon([(x - 2, ly - limb_half(x) - 3), (x + 3, ly + limb_half(x) + 1)], 3.6, lambda t: 1.0), INK)
        b.poly(ribbon([(x - 1, ly - limb_half(x)), (x + 2, ly + limb_half(x) - 2)], 1.2, lambda t: v_cut(t, 0.6, 0.5)), BONE)
    border(b, 5)
    return b


def ermine_tail(o, x, y, s=1.0):
    o.poly([(x, y - 3.8 * s), (x + 1.5 * s, y + 0.8 * s), (x + 0.4 * s, y + 2.2 * s), (x - 0.6 * s, y + 0.4 * s), (x - 1.5 * s, y + 1.6 * s), (x - 1.2 * s, y - 0.6 * s)], INK)


def king():
    """The hanged king, about the rope's top (KNOT), facing us. Black against the dawn,
    rimmed both sides: the rope taut to the knot under his right ear, the head fallen
    hard to his left under the crown, the right shoulder hauled up; the ermine capelet;
    sleeves hanging wide, bone hands slack out of them; the robe belted, flaring to an
    uneven hem; the shoes pointing down."""
    ob = Block((650, 34, 230, 546), S, CLEAR)
    o = Moved(ob, 0, 0, 0.86, KNOT)
    r = random.Random(500)
    kx, ky = KNOT
    knot = (kx - 12, ky + 116)
    # the head: big, fallen to his left (our right) about the neck
    hc = (kx + 16, ky + 124)
    ang = math.radians(50)
    ca, sa = math.cos(ang), math.sin(ang)
    HS = 1.35
    H = lambda p: (hc[0] + HS * (p[0] * ca - p[1] * sa), hc[1] + HS * (p[0] * sa + p[1] * ca))
    # the neck, stretched, then the body hung from it
    nx, ny = kx + 2, ky + 168
    # ---- the robe: his right shoulder hauled up by the rope, the left fallen; narrow at
    # the waist, flaring heavy to a hem that swings in deep folds
    robe = [(nx - 12, ny - 12), (nx - 30, ny - 10), (nx - 42, ny + 2), (nx - 46, ny + 30), (nx - 36, ny + 100), (nx - 32, ny + 122),
            (nx - 40, ny + 160), (nx - 54, ny + 240), (nx - 66, ny + 310), (nx - 76, ny + 356), (nx - 62, ny + 352), (nx - 54, ny + 366),
            (nx - 38, ny + 356), (nx - 26, ny + 370), (nx - 10, ny + 358), (nx + 4, ny + 372), (nx + 20, ny + 360), (nx + 34, ny + 370),
            (nx + 48, ny + 356), (nx + 60, ny + 364), (nx + 72, ny + 348), (nx + 62, ny + 300), (nx + 50, ny + 230), (nx + 38, ny + 158),
            (nx + 30, ny + 122), (nx + 34, ny + 100), (nx + 46, ny + 44), (nx + 44, ny + 24), (nx + 34, ny + 10), (nx + 14, ny - 2)]
    rb = rough(robe, 0.7, 512, 3)
    o.poly(rb, INK)
    # the sleeves: long bells hanging from the shoulders a little off the body
    sleeves = []
    for side in (-1, 1):
        sh = (nx + side * 40, ny + (2 if side < 0 else 18))
        cuff = (nx + side * 60, ny + 196)
        sl = [(sh[0] - side * 12, sh[1] - 4), (sh[0] + side * 8, sh[1] + 2), (sh[0] + side * 12, sh[1] + 70), (cuff[0] + side * 18, cuff[1] - 6),
              (cuff[0] + side * 14, cuff[1] + 8), (cuff[0] + side * 2, cuff[1] + 2), (cuff[0] - side * 12, cuff[1] + 10), (cuff[0] - side * 16, cuff[1] - 30),
              (sh[0] - side * 14, sh[1] + 80)]
        sl = rough(sl, 0.6, 513 + side, 3)
        o.poly(sl, INK)
        sleeves.append((sl, cuff, side))
    # ---- the rims: the dawn behind him, both sides, broken
    o.polys(rim(rb, (1, -0.15), 3.0, 0.9, seed=520, run=(24, 70), gap=(8, 26)), BONE)
    o.polys(rim(rb, (-1, -0.15), 2.6, 0.9, seed=521, run=(24, 70), gap=(8, 26)), BONE)
    for sl, cuff, side in sleeves:
        o.polys(rim(sl, (-side, -0.1), 2.8, 0.8, seed=522 + side, run=(20, 60), gap=(6, 18)), BONE)
    # the folds: long slivers fanning down the skirt from the belt, lit low, dying upward
    for j, (x0, x1, w) in enumerate([(-26, -66, 3.0), (-16, -40, 2.2), (-6, -14, 1.4), (6, 14, 1.4), (16, 40, 2.2), (26, 62, 3.0)]):
        top = ny + 132 + r.uniform(0, 50)
        o.poly(ribbon(bend((nx + x0, top), (nx + x1, ny + 350), r.uniform(-4, 4), 12), w, lambda t: t ** 1.1 * 1.7 * (1 - t) ** 0.1, seed=530 + j), BONE)
    # the belt: a lit band, its end hanging, a buckle
    o.poly(ribbon([(nx - 32, ny + 120), (nx, ny + 124), (nx + 30, ny + 120)], 2.2, lambda t: v_cut(t, 0.5, 0.4), seed=536), BONE)
    o.poly(ribbon([(nx + 8, ny + 124), (nx + 14, ny + 190)], 4.0, lambda t: 1 - 0.3 * t, seed=537), INK)
    o.poly(ribbon([(nx + 7, ny + 128), (nx + 12, ny + 184)], 1.0, knife, seed=538), BONE)
    o.poly(poly_pts((nx + 6, ny + 123), 4.5, 4.0, 10, seed=539, jag=0.1), INK)
    o.poly(poly_pts((nx + 6, ny + 123), 2.4, 2.0, 8, seed=540, jag=0.1), BONE)
    # the ermine hem, bone, following the folds, its tails
    hem_bot = robe[9:21]
    hem_top = [(x + (nx - x) * 0.03, y - 15 - (4 if k % 2 else 0)) for k, (x, y) in enumerate(hem_bot)][::-1]
    o.poly(rough(hem_bot + hem_top, 0.5, 545, 2), BONE)
    for j in range(9):
        ermine_tail(o, nx - 60 + j * 15 + r.uniform(-3, 3), ny + 350 + r.uniform(-2, 3), 1.3)
    # cuffs and hands: the hands black, slack out of the cuffs, long, a sliver on each knuckle
    for sl, (cx, cy), side in sleeves:
        cf = [(cx - 17, cy - 8), (cx + 17, cy - 10), (cx + 15, cy + 6), (cx + 2, cy + 1), (cx - 13, cy + 9)]
        o.poly(cf, BONE)
        ermine_tail(o, cx - 5, cy - 2, 1.1)
        ermine_tail(o, cx + 7, cy - 3, 1.1)
        hx, hy = cx - side * 3, cy + 4
        hand = [(hx - 6, hy), (hx + 6, hy), (hx + 7.5, hy + 12), (hx + 6.5, hy + 30), (hx + 4, hy + 38), (hx + 2, hy + 29), (hx + 0.5, hy + 40),
                (hx - 1.5, hy + 30), (hx - 3.5, hy + 37), (hx - 5, hy + 28), (hx - 9, hy + 24), (hx - 8, hy + 10)]
        o.poly(rough(hand, 0.3, 541 + side, 1.2), INK)
        o.poly(ribbon([(hx - side * 5, hy + 3), (hx - side * 6, hy + 22)], 1.6, knife), BONE)
        for j, fx in enumerate((-3.5, 0.5, 3.5)):
            o.poly(ribbon([(hx + fx, hy + 15), (hx + fx + 0.4, hy + 24 + j % 2 * 3)], 1.0, knife), BONE)
    # ---- the neck stretched, the capelet over the shoulders
    o.poly([H((-9, 20)), H((7, 22)), (nx + 10, ny - 2), (nx - 12, ny - 2)], INK)
    cap = [(nx - 46, ny + 18), (nx - 34, ny - 4), (nx - 14, ny - 10), (nx + 14, ny - 6), (nx + 32, ny + 6), (nx + 44, ny + 24)]
    edge = []
    for j in range(13):
        u = j / 12
        edge.append((lerp(nx + 46, nx - 48, u), ny + 36 + 7 * math.sin(u * math.pi) - 5 * u + (3.5 if j % 2 else -1) + r.uniform(-1, 1)))
    cp = rough(cap + edge, 0.5, 521, 2)
    o.poly(cp, BONE)
    # its tone: hatched across the shoulders, open on his right (the light), shut on his
    # left under the fallen head; then the tails, only where the fur is still pale
    hatch = []
    for j in range(10):
        y = ny - 10 + j * 4.6
        row = [(x, y + 0.004 * (x - nx) ** 2 * 0.6 + 2 * math.sin(x * 0.2 + j)) for x in np.arange(nx - 56, nx + 58, 2)]
        hatch.append(ribbon(row, 3.6, lambda t: 0.12 + 0.88 * t ** 1.6, seed=560 + j))
    L = o.layer()
    L.polys([h for h in hatch if h])
    L.put(INK, region=ob.mask_of([[o.T(p) for p in cp]]))
    for j in range(9):
        x, y = nx - 40 + r.uniform(0, 48), ny + r.uniform(2, 30)
        ermine_tail(o, x, y, 1.2)
    # ---- the head in profile, broken over: the face turned down and away to our right,
    # the brow, the long nose, the mouth fallen open, a black outline against the dawn
    head = [(-17, -2), (-19, -16), (-13, -29), (0, -34), (12, -31), (18, -22), (20, -12), (22.5, -8), (20.5, -4.5), (23, 0),
            (33, 8.5), (24.5, 9), (23.5, 11), (19.5, 12.5), (22, 14.5), (21, 20), (15, 25), (4, 26), (-8, 20), (-14, 10)]
    hp = [H(p) for p in head]
    o.poly(rough(hp, 0.25, 501, 1.2), INK)
    # the beard hanging straight down off the fallen jaw, heavy, in black hanks, a
    # sliver down each
    jaw = [H(p) for p in ((22, 15), (21, 20), (15, 25), (4, 26), (-3, 24))]
    low = max(p[1] for p in jaw) + 26
    beard = jaw + [(jaw[-1][0] + 2, jaw[-1][1] + 14), (jaw[-1][0] + 6, low - 6), (jaw[-1][0] + 9, low + 2), (jaw[-1][0] + 13, low - 4),
                   (jaw[2][0] + 2, low + 6), (jaw[1][0], low - 2), (jaw[0][0] + 1, low - 10), (jaw[0][0] + 3, jaw[0][1] + 12)]
    o.poly(rough(beard, 0.4, 502, 1.5), INK)
    for j in range(6):
        u = (j + 0.5) / 6
        x0 = lerp(jaw[-1][0] + 2, jaw[0][0] + 1, u)
        y0 = lerp(jaw[-1][1], jaw[0][1], u) + 5
        o.poly(ribbon(bend((x0, y0), (x0 + r.uniform(-1.5, 1.5), low - r.uniform(2, 9)), r.uniform(-1.5, 1.5), 6), 1.0, knife, seed=520 + j), BONE)
    # cut into the black: the hair swept back over the skull, the shut eye under the
    # brow, the cheekbone, the ear, the slack lip
    for j in range(5):
        a0 = -2.6 + j * 0.28
        o.poly(ribbon([H((math.cos(a0) * 14, math.sin(a0) * 14 - 8)), H((math.cos(a0) * 22 - 6, math.sin(a0) * 20 - 6))], 1.1, knife, seed=503 + j), BONE)
    o.poly(ribbon([H((11, -6)), H((15, -4.5)), H((18.5, -6))], 1.3, lambda t: v_cut(t, 0.5, 0.6)), BONE)
    o.poly(ribbon([H((10, 3)), H((15, 5)), H((19, 4))], 1.2, lambda t: v_cut(t, 0.4, 0.6)), BONE)
    o.poly(ribbon([H((-1, -8)), H((-5, -4)), H((-4, 3)), H((0, 5))], 1.3, lambda t: v_cut(t, 0.5, 0.6)), BONE)
    o.poly(ribbon([H((16, 13.5)), H((20, 13))], 1.0, knife), BONE)
    o.polys(rim(hp, (1, -0.3), 2.0, 0.6, seed=511, run=(10, 30), gap=(3, 8)), BONE)
    # the crown slipping off the fallen head, the stone red
    crown(o, H((-4, -32)), 0.62 * HS, ang + 0.22, seed=510)
    # ---- the rope: taut from the limb to the knot under his right ear, round his neck
    o.poly(ribbon([(kx, ky - 4), (knot[0] + 2, knot[1] - 10)], 6.4, lambda t: 1.0), INK)
    for j in range(16):
        t = (j + 0.5) / 16
        p = (lerp(kx, knot[0] + 2, t), lerp(ky, knot[1] - 10, t))
        o.poly(ribbon([(p[0] - 1.6, p[1] - 1), (p[0] + 1.4, p[1] + 3)], 1.1, knife), BONE)
    o.poly(ribbon([knot, H((-12, 22)), H((-2, 27)), H((9, 25)), H((14, 18))], 5.6, lambda t: 1.0), INK)
    o.poly(ribbon([H((-11, 20)), H((-2, 25)), H((9, 23))], 1.2, lambda t: v_cut(t, 0.5, 0.5)), BONE)
    o.poly(poly_pts(knot, 9, 11, 12, seed=512, jag=0.2), INK)
    for j in range(3):
        o.poly(ribbon([(knot[0] - 5, knot[1] - 5 + j * 4), (knot[0] + 4, knot[1] - 3 + j * 4)], 1.1, knife), BONE)
    o.poly(ribbon([(knot[0] - 2, knot[1] + 6), (knot[0] - 5, knot[1] + 24)], 3.0, lambda t: 1 - 0.7 * t), INK)
    # ---- the shoes below the hem, pointing down, one turned
    for j, (fx, tw) in enumerate(((-14, -0.12), (12, 0.2))):
        x, y = nx + fx, ny + 356
        T = lambda p: (x + p[0] * math.cos(tw) - p[1] * math.sin(tw), y + p[0] * math.sin(tw) + p[1] * math.cos(tw))
        shoe = [(-7, 0), (7, 0), (6, 16), (2, 36), (-1, 37), (-6, 18)]
        o.poly([T(p) for p in rough(shoe, 0.3, 550 + j, 1.5)], INK)
        o.poly(ribbon([T((-4, 4)), T((-1.6, 30))], 1.4, knife, seed=552 + j), BONE)
    return ob


def crow_drawing(pose):
    o = Block((0, 0, 120, 100), S, CLEAR)
    crow(o, (60, 60), 0.75, pose, flip=True, seed=540)
    return o


def overlays():
    out = {'p5_king': (king(), KNOT)}
    for pose in ('fly0', 'fly1', 'fly2', 'fly3', 'perch', 'caw'):
        out['p5_crow_' + pose] = (crow_drawing(pose), (60, 60))
    return out


LEAN = 6.0                    # degrees off the plumb: caught swinging
SWAY = [-1.4, -0.9, -0.2, 0.5, 1.1, 1.4, 1.0, 0.3, -0.4, -1.0]   # degrees, a step every three frames
CROW_IN = 2.2                 # the crow comes in
CROW_LAND = 3.3               # and is down on the limb
PERCH_X = 560.0               # where it stands on the limb


def perch():
    return PERCH_X, limb_y(PERCH_X) - limb_half(PERCH_X) - 0.75 * 24 + 1


def scene(t, reduced=False):
    st = int(t * 12)
    turn = LEAN + (0.0 if reduced else SWAY[(st // 3) % len(SWAY)])
    out = [('p5_king', KNOT[0], KNOT[1], turn)]
    px, py = perch()
    if reduced:
        out.append(('p5_crow_perch', px, py, 0))
        return out
    if CROW_IN <= t < CROW_LAND:
        u = (t - CROW_IN) / (CROW_LAND - CROW_IN)
        x = lerp(1180, px + 10, u)
        y = lerp(-20, py - 18, smooth(0, 1, u) ** 0.8)
        k = (st // 2) % 4 if u < 0.75 else 0
        out.append(('p5_crow_fly%d' % k, x, y, 0))
    elif t >= CROW_LAND:
        pose = 'caw' if (t - CROW_LAND) > 0.5 and int((t - CROW_LAND) * 12) % 18 < 7 else 'perch'
        out.append(('p5_crow_' + pose, px, py, 0))
    return out
