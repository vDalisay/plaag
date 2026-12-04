"""Plate 7. The crown fell. A rat ate the stone.

Down on the ground under the oak, as low as a rat. The king's shoes hang into the top
of the plate against the pale dawn. The crown falls past them, turning, and strikes the
ground; the stone jumps out of its setting, red, into the grass. Out of the oak's roots
at the left a starved rat comes, its back arched against the dawn, sniffing; it takes
the stone in its teeth; its eye goes red."""
from common import *

GROUND = 524.0
CROWN_REST = (944.0, 516.0)   # where the crown lies
CROWN_S = 1.5
STONE_AT = (700.0, 528.0)     # where the stone comes to rest
FEET_X = 952.0
ROOTS = [((170, 540), (330, 590), 22), ((110, 566), (250, 620), 26)]


def sky_light(x, y):
    d = math.hypot((x - 760) * 0.5, (y - 520) * 1.1)
    return min(0.88, 0.4 + 0.5 * clamp(1.25 - d / 560.0))


def ground_y(x):
    return GROUND + 4 * math.sin(x * 0.013) + 3 * math.sin(x * 0.041)


def back():
    b = Block()
    r = random.Random(70)
    sky = rows(-10, GROUND + 6, 5.0, -10, 1215, lambda x, v: v + 3 * math.sin(x * 0.005 + v * 0.02), 71, 0.25)
    tone_rows(b, sky, sky_light, seed=72, breaks=0.35)
    # far land: a low black line with a burnt tree or two on it
    far = [(-5, 500)] + [(x, 488 + 5 * math.sin(x * 0.011) + 3 * math.sin(x * 0.05)) for x in range(-5, 1210, 6)] + [(1210, 530), (-5, 530)]
    b.poly(rough(far, 0.5, 73, 3), INK)
    for k, (x, h) in enumerate([(880, 46), (1010, 30), (300, 36)]):
        gnarl(b, (x, 490), -math.pi / 2 + r.uniform(-0.2, 0.2), h, 4.0, 74 + k, lit=(-1, 0), depth=2, spread=0.8, bark=False)
    # the ground: black, its top edge thick with grass against the sky
    gr = [(-5, ground_y(-5))] + [(x, ground_y(x)) for x in range(0, 1210, 5)] + [(1210, 612), (-5, 612)]
    b.poly(rough(gr, 0.6, 75, 3), INK)
    blades = []
    for k in range(260):
        x = r.uniform(-5, 1210)
        h = r.uniform(8, 30) * (1.6 if r.random() < 0.15 else 1)
        lean = r.uniform(-0.5, 0.5) + 0.15
        base = (x, ground_y(x) + 3)
        tip = (x + lean * h, base[1] - h)
        blades.append(ribbon(bend(base, tip, r.uniform(-3, 3), 6), r.uniform(1.6, 3.2), lambda t: 1 - 0.95 * t, seed=76 + k))
    b.polys([q for q in blades if q], INK)
    # the ground's face: a few long cuts where the dawn rakes it, pebbles
    for k in range(5):
        y = GROUND + 14 + k * 11 + k * k * 1.0
        pts = [(x, y + 3 * math.sin(x * 0.01 + k)) for x in range(0, 1200, 3)]
        nz = Noise(80 + k, 50)
        lt = lambda x, y, k=k, nz=nz: (0.45 - 0.035 * k) * smooth(200, 1000, x) * (0.4 + 0.6 * nz(x, y))
        b.polys(family([pts], lt, 2.8 + k * 0.2, least=0.14, breaks=2.0, seed=90 + k, tip=12), BONE)
    for k in range(12):
        x, y = r.uniform(300, 1180), r.uniform(GROUND + 16, 594)
        p = poly_pts((x, y), r.uniform(4, 9), r.uniform(3, 6), 10, seed=100 + k, jag=0.15)
        b.poly(p, INK)
        b.polys(rim(p, (-1, 0.6), 1.6, 0.4, seed=110 + k, run=(4, 10), gap=(2, 6)), BONE)
    # tall dead grass at the near right, black against the dawn
    for k in range(34):
        x = 860 + k * 10 + r.uniform(-6, 6)
        h = r.uniform(50, 150) * (1 - abs(k - 17) / 40)
        lean = r.uniform(-0.35, 0.25)
        base = (x, 612)
        tip = (x + lean * h, 612 - h - 40)
        q = ribbon(bend(base, tip, r.uniform(-8, 8), 10), r.uniform(2.4, 4.0), lambda t: 1 - 0.95 * t, seed=150 + k)
        if q:
            b.poly(q, INK)
        if k % 4 == 0:
            b.poly(ribbon(bend((tip[0] - lean * 20, tip[1] + 30), (tip[0] + 14 * (1 if k % 8 else -1), tip[1] + 6), 3, 6), 1.8, lambda t: 1 - 0.9 * t, seed=190 + k), INK)
    # ---- the oak's foot at the left: roots over the hole the rat comes out of
    trunk = [(-10, -12), (110, -12), (126, 140), (150, 300), (190, 420), (250, 500), (300, 534), (230, 530), (176, 548), (140, 590),
             (100, 576), (50, 600), (-10, 600)]
    tr = rough(trunk, 1.2, 120, 4)
    b.poly(tr, INK)
    b.polys(rim(tr, (-1, 0.3), 4.2, 1.2, seed=121, run=(40, 120), gap=(8, 30)), BONE)
    for k in range(10):
        y0 = r.uniform(20, 440)
        x0 = 90 + y0 * 0.22 + r.uniform(-30, 10)
        b.poly(ribbon(bend((x0, y0), (x0 + 10, y0 + r.uniform(50, 120)), r.uniform(-5, 5), 10), r.uniform(1.2, 2.4), knife, seed=122 + k), BONE)
    # roots arching over the ground, and the hole's black mouth under them
    for k, (a, c, w) in enumerate(ROOTS):
        rp = bend(a, c, -18, 12)
        b.poly(ribbon(rp, w, lambda t: 1 - 0.7 * t, seed=130 + k), INK)
        b.poly(ribbon([(p[0], p[1] - w * 0.28) for p in rp], w * 0.14, lambda t: v_cut(t, 0.4, 0.5), seed=133 + k), BONE)
    # ---- the king's shoes hanging into the top, the ermine hem over them
    for j, (fx, tw) in enumerate(((-20, 0.10), (16, -0.06))):
        x, y = FEET_X + fx, 30
        T = lambda p: (x + p[0] * math.cos(tw) - p[1] * math.sin(tw), y + p[0] * math.sin(tw) + p[1] * math.cos(tw))
        leg = [(-9, -40), (9, -40), (8, 40), (10, 62), (-8, 64), (-8, 30)]
        shoe = [(-9, 52), (8, 50), (14, 64), (22, 84), (30, 104), (34, 118), (28, 112), (14, 98), (-2, 84), (-10, 70)]
        sp = [T(p) for p in rough(leg, 0.4, 140 + j, 2)]
        b.poly(sp, INK)
        hp_ = [T(p) for p in rough(shoe, 0.4, 143 + j, 2)]
        b.poly(hp_, INK)
        b.poly(ribbon([T((5, -10)), T((5, 30)), T((4, 52))], 2.4, knife, seed=142 + j), BONE)
        b.poly(ribbon([T((9, 58)), T((18, 78)), T((29, 108))], 2.0, knife, seed=144 + j), BONE)
        b.poly(ribbon([T((-6, 60)), T((6, 54))], 1.6, v_cut, seed=146 + j), BONE)
    hem = [(FEET_X - 80, -12), (FEET_X + 80, -12), (FEET_X + 84, 34), (FEET_X + 58, 44), (FEET_X + 34, 34), (FEET_X + 8, 46), (FEET_X - 20, 34),
           (FEET_X - 48, 44), (FEET_X - 82, 32)]
    hp = rough(hem, 0.6, 145, 3)
    b.poly(hp, INK)
    b.poly([(FEET_X - 80, 18), (FEET_X + 80, 18), (FEET_X + 84, 34), (FEET_X + 58, 44), (FEET_X + 34, 34), (FEET_X + 8, 46), (FEET_X - 20, 34),
            (FEET_X - 48, 44), (FEET_X - 82, 32)], BONE)
    for j in range(7):
        x = FEET_X - 66 + j * 22 + r.uniform(-3, 3)
        y = 30 + r.uniform(-2, 3)
        b.poly([(x, y - 5), (x + 2.2, y + 1.2), (x + 0.6, y + 3.4), (x - 0.8, y + 0.6), (x - 2.2, y + 2.4), (x - 1.8, y - 0.8)], INK)
    b.polys(rim(hp, (-1, 0.2), 2.6, 0.8, seed=146, run=(10, 30), gap=(4, 10)), BONE)
    border(b, 7)
    return b


# ------------------------------------------------------------------ the crown, the stone
def crown_drawing(stone):
    o = Block((0, 0, 140, 120), S, CLEAR)
    crown(o, (70, 70), CROWN_S, 0.0, seed=700, stone=stone)
    return o


def stone_drawing():
    o = Block((0, 0, 40, 40), S, CLEAR)
    o.poly([(11, 21), (17, 12), (25, 11), (30, 19), (26, 28), (16, 29)], INK)
    o.poly([(13, 21), (18, 14), (24, 13.5), (28, 19), (25, 26), (17, 27)], RED)
    o.poly(ribbon([(16, 19), (19, 15.5), (23, 15.5)], 1.6, knife), BONE)
    o.poly([(28, 19), (25, 26), (17, 27), (21, 22)], INK)
    return o


# ------------------------------------------------------------------ the rat
NECK = (300.0, -120.0)


def rat(b, s=1.0, head=0.0, gape=0.0, eye='dark', stone=False, seed=720):
    """A starving rat in profile facing right, drawn in a local frame whose ground is
    y=0 and whose rump is x=0, through a Moved proxy `b`. The arched back stands against
    the sky; `head` turns the head about the neck (+ down); `gape` opens the jaw."""
    r = random.Random(seed)
    ca, sa = math.cos(head), math.sin(head)
    H = lambda p: (NECK[0] + p[0] * ca - p[1] * sa, NECK[1] + p[0] * sa + p[1] * ca)
    ja = gape * 0.6
    cj, sj = math.cos(ja), math.sin(ja)
    J = lambda p: H((40 + (p[0] - 40) * cj - (p[1] - 20) * sj, 20 + (p[0] - 40) * sj + (p[1] - 20) * cj))
    # ---- the tail, trailing back to the hole, laid first so the haunch covers its root
    tail = [(14, -52), (-40, -40), (-110, -18), (-190, -6), (-270, -2), (-340, 2)]
    tp = ribbon(tail, 17, lambda t: (1 - t) ** 0.8 * 0.9 + 0.1, seed=seed + 1)
    b.poly(tp, INK)
    for k in range(14):
        t = 0.08 + k * 0.06 + r.uniform(-0.01, 0.01)
        i = int(t * (len(tail) - 1))
        f = t * (len(tail) - 1) - i
        x = lerp(tail[i][0], tail[i + 1][0], f)
        y = lerp(tail[i][1], tail[i + 1][1], f)
        w = 7.5 * (1 - t)
        b.poly(ribbon([(x + 1, y - w * 0.9), (x - 1.5, y - w * 0.15)], 1.6 * (1 - t * 0.6), v_cut), BONE)
    # ---- the body: haunch, the arched back, shoulders, chest, a hollow belly
    body = [(4, -36), (8, -84), (26, -124), (58, -156), (100, -176), (150, -184), (198, -180), (240, -166), (274, -150), (306, -146),
            (318, -96), (304, -66), (286, -48), (258, -46), (226, -54), (190, -58), (150, -54), (118, -44), (96, -30), (66, -22), (34, -20), (12, -26)]
    bp = rough(body, 0.8, seed + 2, 2.5, nicks=3)
    b.poly(bp, INK)
    # ---- the head
    skull = [(0, -30), (22, -38), (48, -36), (78, -28), (104, -16), (126, -4), (140, 6), (147, 11), (145, 16)]
    upper = [(132, 19), (112, 20), (84, 20), (56, 20)]
    jaw = [(108, 26), (84, 30), (58, 32), (40, 34)]
    throat = [(18, 40), (-6, 44), (-12, 20), (-10, -10)]
    hd = [H(p) for p in skull + [(132, 19)]] + [J(p) for p in jaw] + [H(p) for p in throat]
    if gape > 0:
        hd = [H(p) for p in skull + upper] + [J(p) for p in [(64, 24), (92, 23), (116, 22), (118, 28)] + jaw] + [H(p) for p in throat]
    hp = rough(hd, 0.6, seed + 3, 2.0)
    b.poly(hp, INK)
    # ---- legs: the near hind foot long and flat, the near fore paw reaching
    hind = [(46, -30), (66, -12), (94, -5), (126, -3), (134, 2), (94, 3), (56, 2), (36, -10)]
    b.poly(rough(hind, 0.4, seed + 4, 2), INK)
    fore = ribbon([(262, -90), (286, -52), (300, -20), (306, -4)], 26, lambda t: 1 - 0.55 * t, seed=seed + 5)
    b.poly(fore, INK)
    b.poly(rough([(292, -12), (322, -6), (338, -1), (340, 3), (296, 4)], 0.3, seed + 6, 2), INK)
    far = ribbon([(232, -80), (250, -40), (262, -8), (270, 0)], 18, lambda t: 1 - 0.5 * t, seed=seed + 7)
    b.poly(far, INK)
    # claws: bone hooks off the toes, where they stand on the grass
    for k, (x, y) in enumerate([(326, 0), (334, 1), (341, 2), (128, 1), (134, 2)]):
        b.poly(ribbon([(x - 2, y - 2), (x + 4, y + 1), (x + 7, y + 5)], 1.6, knife, seed=seed + 10 + k), BONE)
    # ---- the light comes from the dawn at the right: rims on the back, the head, the leg
    out = hp + bp
    b.polys(rim(bp, (-1, 0.55), 4.2, 1.2, seed=seed + 20, run=(30, 110), gap=(6, 22), power=0.8), BONE)
    b.polys(rim(hp, (-1, 0.55), 3.6, 1.0, seed=seed + 21, run=(24, 70), gap=(5, 14), power=0.8), BONE)
    b.polys(rim(fore, (-1, 0.2), 2.8, 0.9, seed=seed + 22, run=(16, 40), gap=(5, 12)), BONE)
    # fur ragged along the spine against the sky: clumps, not a comb
    spine = body[2:10]
    for k in range(4):
        a, c = int(len(spine) * k / 4), int(len(spine) * (k + 1) / 4) + 1
        seg = resample_path(spine[a:c])
        if len(seg) > 1:
            b.polys(comb(seg, r.uniform(9, 15), 4.2, r.randint(5, 8), seed=seed + 30 + k, into=1, angle=-0.7, jitter=0.5, spread=(0.3, 1.2)), INK)

    # the fur: long cuts following the back's curve, inside it, dying down the flank
    lt = lambda x, y: clamp(-(y + 40) / 150.0 * (0.55 + 0.45 * x / 300.0))
    curves = []
    for k, d in enumerate((12, 25, 40)):
        c = [(x, y + d + r.uniform(-1, 1)) for (x, y) in [(30, -110), (60, -142), (100, -162), (150, -170), (198, -166), (240, -152), (280, -134)]]
        curves.append(c)
    b.polys(family(curves, lt, 3.4, least=0.3, breaks=3.4, seed=seed + 40, tip=10, wob=0.3), BONE)
    # the haunch: three slivers round the thigh, the ribs: four starved bows
    arc = [(70 + 58 * math.cos(a), -74 + 58 * math.sin(a)) for a in np.linspace(-2.2, -0.3, 12)]
    b.poly(ribbon(arc, 3.6, lambda t: v_cut(t, 0.3, 0.7), seed=seed + 50), BONE)
    for k, (x, ln) in enumerate(((176, 44), (204, 50), (232, 40))):
        rib = bend((x - 4, -136 + k * 3), (x + 10, -136 + k * 3 + ln), -7, 8)
        b.poly(ribbon(rib, 2.8, lambda t: v_cut(t, 0.25, 0.8), seed=seed + 55 + k), BONE)
    # the shoulder blade and the elbow
    b.poly(ribbon([(258, -134), (282, -118), (296, -100)], 3.0, lambda t: v_cut(t, 0.4, 0.6), seed=seed + 60), BONE)
    b.poly(ribbon([(282, -64), (292, -40), (298, -22)], 2.0, knife, seed=seed + 61), BONE)
    # ---- the head's cuts: the ear, the cheek, the nose, the teeth, the eye
    ear = [H(p) for p in poly_pts((16, -48), 15, 20, 14, seed=seed + 70, jag=0.08, rot=-0.35)]
    b.poly(ear, INK)
    b.polys(rim(ear, (-1, 0.6), 2.8, 0.8, seed=seed + 71, run=(14, 40), gap=(4, 10)), BONE)
    b.poly(ribbon([H((20, -62)), H((28, -52)), H((26, -40))], 3.0, lambda t: v_cut(t, 0.4, 0.6), seed=seed + 72), BONE)
    b.poly(ribbon([H((56, -2)), H((80, 8)), H((104, 14))], 2.4, lambda t: v_cut(t, 0.35, 0.6), seed=seed + 73), BONE)
    b.poly(ribbon([H((70, -24)), H((100, -12)), H((124, 0))], 2.0, lambda t: v_cut(t, 0.5, 0.6), seed=seed + 74), BONE)
    b.poly(ribbon([H((140, 7)), H((145, 12))], 2.4, lambda t: v_cut(t, 0.5, 0.5)), BONE)
    # incisors: long, yellowed bone, a pair above and, open, a pair below
    b.poly([H(p) for p in [(128, 17), (138, 17), (137, 32), (132, 40), (127, 30)]], BONE)
    b.poly(ribbon([H((133, 18)), H((133, 36))], 0.9, lambda t: 1.0), INK)
    if gape > 0:
        b.poly([J(p) for p in [(110, 26), (118, 24), (120, 16), (116, 10), (112, 18)]], BONE)
    # whiskers, black across the sky, a few bone where they cross the head
    for j in range(9):
        a = math.radians(-36 + j * 9 + r.uniform(-4, 4))
        ln = r.uniform(70, 120)
        root = (124 - j * 1.5, 4 + j * 1.2)
        tip = (root[0] + math.cos(a) * ln, root[1] + math.sin(a) * ln * 0.8)
        mid = ((root[0] + tip[0]) / 2, (root[1] + tip[1]) / 2 + 5)
        b.poly(ribbon([H(root), H(mid), H(tip)], 1.6, lambda t: (1 - t) ** 0.7), INK)
    for j in range(3):
        b.poly(ribbon([H((118, 2 + j * 3)), H((84, -6 + j * 6))], 1.1, lambda t: (1 - t) ** 0.8), BONE)
    ec = (74, -14)
    b.poly([H(p) for p in poly_pts(ec, 10, 8, 12, seed=seed + 80, jag=0.08, rot=-0.2)], INK)
    b.polys(rim([H(p) for p in poly_pts(ec, 10, 8, 12, seed=seed + 80, jag=0.08, rot=-0.2)], (-1, 0.7), 2.0, 0.5, seed=seed + 81, run=(8, 20), gap=(2, 5)), BONE)
    if eye == 'red':
        b.poly([H(p) for p in poly_pts(ec, 6.5, 5.2, 12, seed=seed + 82, jag=0.05, rot=-0.2)], RED)
        b.poly(ribbon([H((70, -17)), H((75, -19))], 1.4, knife), BONE)
    else:
        b.poly(ribbon([H((69, -16)), H((77, -19))], 1.8, knife), BONE)
    if stone:
        sx, sy = 136, 30
        b.poly([H(p) for p in [(sx - 8, sy), (sx - 3, sy - 7), (sx + 5, sy - 6), (sx + 9, sy + 1), (sx + 4, sy + 8), (sx - 4, sy + 7)]], RED)
        b.poly(ribbon([H((sx - 4, sy - 2)), H((sx + 2, sy - 4))], 1.4, knife), BONE)
        b.poly([H(p) for p in [(sx + 9, sy + 1), (sx + 4, sy + 8), (sx - 4, sy + 7), (sx + 1, sy + 3)]], INK)
    return b


def resample_path(pts):
    return [tuple(p) for p in pts]


RAT_S = 1.0
RAT_POSES = {  # name: (rump x, head turn, gape, eye, stone)
    'rat0': (STONE_AT[0] - 405 - 150, 0.15, 0.0, 'dark', False),
    'rat1': (STONE_AT[0] - 405 - 60, -0.3, 0.0, 'dark', False),
    'rat2': (STONE_AT[0] - 405, 0.75, 0.5, 'dark', False),
    'rat3': (STONE_AT[0] - 405, -0.12, 0.0, 'dark', True),
    'rat4': (STONE_AT[0] - 405, -0.22, 0.0, 'red', True),
}


def rat_drawing(name):
    ax, head, gape, eye, stone = RAT_POSES[name]
    o = Block((0, 260, 1000, 360), S, CLEAR)
    rat(Moved(o, ax, GROUND + 4, RAT_S), RAT_S, head, gape, eye, stone)
    return o


def overlays():
    out = {'p7_crown': (crown_drawing(True), (70, 70)), 'p7_crown_bare': (crown_drawing(False), (70, 70)), 'p7_stone': (stone_drawing(), (20, 20))}
    for name in RAT_POSES:
        out['p7_' + name] = (rat_drawing(name), None)
    return out


FALL = 0.95          # the crown strikes the ground
POP = (1.25, 1.75)   # the stone jumps out and lands
RAT = [(1.95, 'rat0'), (2.3, 'rat1'), (2.7, 'rat2'), (3.1, 'rat3'), (3.5, 'rat4')]
TUMBLE = [0, 50, 105, 160, 215, 260, 300, 335]   # the crown's turn in steps as it falls, degrees
REST_TURN = 342.0


def scene(t, reduced=False):
    out = []
    if reduced:
        t = 4.0
    st = int(t * 12)
    # the crown
    if t < FALL:
        u = t / FALL
        y = lerp(-60, CROWN_REST[1], u * u)
        x = lerp(FEET_X - 10, CROWN_REST[0], u)
        turn = TUMBLE[min(len(TUMBLE) - 1, st // 2)]
        out.append(('p7_crown', x, y, turn))
    else:
        bounce = [0, -10, -6, 0][min(3, int((t - FALL) * 12) // 1)] if t < FALL + 0.34 else 0
        key = 'p7_crown' if t < POP[0] else 'p7_crown_bare'
        out.append((key, CROWN_REST[0], CROWN_REST[1] + bounce, REST_TURN))
    # the stone
    if POP[0] <= t < POP[1]:
        u = (t - POP[0]) / (POP[1] - POP[0])
        u = int(u * 6) / 6.0
        x = lerp(CROWN_REST[0] - 2, STONE_AT[0], u)
        y = lerp(CROWN_REST[1] - 4, STONE_AT[1], u) - 110 * math.sin(math.pi * u)
        out.append(('p7_stone', x, y, int(u * 4) * 60))
    elif POP[1] <= t < RAT[3][0]:
        out.append(('p7_stone', STONE_AT[0], STONE_AT[1], 0))
    # the rat
    pose = None
    for at, name in RAT:
        if t >= at:
            pose = name
    if pose:
        out.append(('p7_' + pose, 0, 0, 0))
    return out
