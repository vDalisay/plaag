"""Plate 2. Its stone was set in a crown.

The forge's mouth, an arch of black stones, blazes behind the anvil; its light is cut
in rays out of the dark. On the anvil the iron crown stands black against the blaze.
From the lower left the smith's great fist brings the red stone down in his tongs and
sets it in the crown's claws. At the right, half out of the plate, a mitred man in a
cope stands lit at the edge by the fire, his hand raised over it in blessing; a ring
in the Church's ink on that hand. Nothing says whose man he is."""
from common import *

C = (612.0, 386.0)       # the crown's band
CS = 3.3                 # its scale
GLOW = (612.0, 470.0)    # the fire's heart, behind the anvil
TOP = 422.0              # the anvil's face
ARCH = [(338, 600), (334, 300), (360, 200), (420, 120), (520, 72), (612, 60), (704, 72), (804, 120), (864, 200), (890, 300), (886, 600)]
GRIP = (196.0, 548.0)    # where the tongs turn in the fist
JAWS = (612.0, 386.0)    # where the tongs' jaws hold the stone when it is set


def glow_light(x, y):
    d = math.hypot(x - GLOW[0], (y - GLOW[1]) * 1.15)
    if not inside(ARCH, x, y):
        return clamp(0.3 - d / 1800.0) * 0.6
    return clamp(1.95 - d / 290.0) ** 1.2


def back():
    b = Block()
    # the rays of the blaze, out of the forge's mouth and faintly up the walls
    rays = []
    r = random.Random(3)
    angs = []
    a = -math.pi - 0.05
    while a < 0.05:
        angs.append(a)
        a += math.pi / 104 * r.uniform(0.75, 1.25)
    rad = np.arange(14, 760, 3.0)
    for a in angs:
        rays.append([(GLOW[0] + math.cos(a) * d, GLOW[1] + math.sin(a) * d / 1.15) for d in rad])
    tone_rows(b, rays, glow_light, seed=4, breaks=0.25, vary=0.22, tip=10)
    # the arch: a ring of black stones round the mouth, their faces cut where the fire catches
    outer = [(250, 600), (246, 290), (280, 160), (360, 60), (480, 2), (612, -12), (744, 2), (864, 60), (944, 160), (978, 290), (974, 600)]
    ring = b.layer()
    ring.poly(rough(outer, 1.0, 10, 3))
    ring.poly(rough(ARCH, 0.8, 11, 3), 0)
    ring.put(INK)
    for k in range(17):
        t = (k + 0.5) / 17
        i = t * (len(ARCH) - 1)
        j = int(i)
        p = np.array(ARCH[j]) + (np.array(ARCH[min(j + 1, len(ARCH) - 1)]) - np.array(ARCH[j])) * (i - j)
        q = np.array(outer[j]) + (np.array(outer[min(j + 1, len(outer) - 1)]) - np.array(outer[j])) * (i - j)
        b.poly(ribbon([tuple(p + (q - p) * 0.06), tuple(p + (q - p) * 0.9)], 2.6, lambda t: v_cut(t, 0.25, 0.5), seed=20 + k), BONE)
    b.polys(rim(ARCH, (0, -1), 4.0, -3.0, seed=12, run=(30, 80), gap=(5, 16), least=0.0, power=0.0), BONE)
    for k in range(60):
        t = r.uniform(0.02, 0.98)
        i = t * (len(ARCH) - 1)
        j = int(i)
        p = np.array(ARCH[j]) + (np.array(ARCH[min(j + 1, len(ARCH) - 1)]) - np.array(ARCH[j])) * (i - j)
        q = np.array(outer[j]) + (np.array(outer[min(j + 1, len(outer) - 1)]) - np.array(outer[j])) * (i - j)
        u0 = r.uniform(0.08, 0.3)
        tang = np.array([-(q - p)[1], (q - p)[0]]) / (np.hypot(*(q - p)) + 1e-9)
        c0 = p + (q - p) * u0
        b.poly(ribbon([tuple(c0 - tang * r.uniform(3, 9)), tuple(c0 + tang * r.uniform(3, 9))], r.uniform(1.2, 2.4) * (1 - u0), v_cut, seed=30 + k), BONE)
    for k, (x, y0, y1) in enumerate([(120, 80, 420), (160, 140, 560), (70, 220, 590), (1120, 300, 560)]):
        b.poly(ribbon(bend((x, y0), (x + r.uniform(-8, 8), y1), r.uniform(-6, 6), 10), r.uniform(1.6, 2.8), lambda t: v_cut(t, 0.5, 0.6), seed=50 + k), BONE)
    border(b, 2)
    return b


def bishop(o):
    """The mitred man at the right edge, in profile to the left, lit along his front by
    the forge; his right hand raised in blessing against the blaze."""
    r = random.Random(170)
    o = Moved(o, -118, 30)
    fig = [(1300, 610), (860, 610), (872, 520), (884, 420), (896, 330), (904, 290), (918, 268),     # the cope's front, down
           (928, 258), (920, 248), (912, 232), (906, 214), (898, 206), (893, 198), (899, 194),     # beard, mouth
           (892, 186), (884, 182), (892, 172), (898, 162), (902, 146),                             # nose, brow
           (906, 134), (916, 96), (934, 62), (950, 44), (968, 64), (984, 100), (992, 136),           # the mitre
           (1004, 150), (1012, 176), (1030, 210), (1080, 232), (1140, 240), (1300, 240)]
    o.poly(rough(fig, 0.4, 171, 2.0), INK)
    # the fire's light down his front: the mitre's edge, brow, nose, beard, the cope's edge
    o.polys(rim(fig, (1, 0.12), 5.0, 1.0, seed=172, run=(30, 90), gap=(2, 6), power=0.8), BONE)
    # the mitre's band and its lappet, the face's planes
    o.poly(ribbon([(906, 134), (950, 128), (992, 136)], 3.2, lambda t: v_cut(t, 0.3, 0.4), seed=173), BONE)
    o.poly(ribbon([(948, 58), (946, 96), (950, 128)], 2.2, knife, seed=174), BONE)
    o.poly(ribbon([(904, 166), (918, 170)], 2.2, v_cut, seed=175), BONE)
    o.poly(ribbon([(900, 204), (912, 236), (922, 252)], 1.6, knife, seed=176), BONE)
    for j in range(4):
        o.poly(ribbon([(906 + j * 4, 212 + j * 6), (916 + j * 5, 244 + j * 4)], 1.2, knife, seed=177 + j), BONE)
    # the orphrey down the cope: a bone band with black lozenges cut in it
    band = [(930, 300), (950, 300), (934, 610), (906, 610)]
    o.poly(band, BONE)
    for j in range(9):
        y = 316 + j * 34
        x = 940 - (y - 300) * 0.07
        o.poly([(x - 7, y), (x, y - 12), (x + 7, y), (x, y + 12)], INK)
    for j in range(5):
        x = 990 + j * 40
        o.poly(ribbon(bend((x, 260), (x - 20, 600), 14, 10), 2.0, knife, seed=180 + j), BONE if j == 0 else DARK)
    # the arm raised in its wide sleeve
    sleeve = [(908, 330), (884, 300), (850, 270), (826, 252), (810, 244), (804, 262), (826, 292), (858, 334), (880, 370), (900, 380)]
    o.poly(rough(sleeve, 0.5, 181, 2.0), INK)
    o.polys(rim(sleeve, (1, 0.2), 2.6, 1.0, seed=182, run=(14, 40), gap=(3, 9)), BONE)
    # the hand, palm out: two fingers up, thumb out, two folded; black against the blaze
    hand = [(806, 254), (800, 238), (794, 222), (790, 206), (789, 184), (786, 160), (792, 156), (797, 178), (800, 196),
            (802, 182), (800, 152), (802, 140), (809, 142), (811, 164), (812, 190), (816, 198), (826, 192), (830, 200),
            (822, 212), (820, 228), (816, 246)]
    h = Moved(o, 0, 0, 1.5, (812, 262))
    h.poly(rough(hand, 0.15, 183, 1.0), INK)
    for (a, c) in [((788, 164), (790, 200)), ((801, 148), (803, 186)), ((827, 196), (818, 208))]:
        h.poly(ribbon([a, c], 1.4, knife, seed=184), BONE)
    h.poly([(799, 214), (806, 211), (808, 218), (801, 221)], CHURCH)


def front():
    """What stands in front of the fire: the anvil, the crown, the man at the right."""
    o = Block((0, 0, W, H), S, CLEAR)
    av = [(262, TOP + 14), (360, TOP + 8), (452, TOP + 5), (470, TOP), (880, TOP - 3), (902, TOP + 1), (898, TOP + 30), (850, TOP + 40),
          (790, TOP + 52), (762, 500), (770, 540), (836, 572), (862, 600), (452, 600), (474, 572), (540, 540), (548, 500),
          (520, TOP + 56), (470, TOP + 46), (400, TOP + 32), (330, TOP + 22)]
    o.poly(rough(av, 0.6, 61, 2.5), INK)
    # the anvil's face seen from a little above: a strip of bone hammered with black
    face = [(470, TOP), (880, TOP - 3), (902, TOP + 1), (890, TOP + 13), (478, TOP + 14)]
    o.poly(face, BONE)
    rr = random.Random(68)
    for j in range(40):
        x = rr.uniform(482, 885)
        o.poly(ribbon([(x, TOP + rr.uniform(1, 6)), (x + rr.uniform(4, 14), TOP + rr.uniform(6, 12))], rr.uniform(1.0, 2.0), v_cut, seed=69 + j), INK)
    o.poly(ribbon([(266, TOP + 13), (360, TOP + 7), (450, TOP + 4)], 3.4, lambda t: 0.3 + 0.7 * t, seed=62), BONE)
    o.poly(ribbon([(480, TOP + 38), (700, TOP + 36), (850, TOP + 38)], 2.6, lambda t: v_cut(t, 0.6, 0.6), seed=63), BONE)
    o.poly(ribbon([(300, TOP + 18), (400, TOP + 26), (470, TOP + 38)], 1.8, knife, seed=69), BONE)
    waist = [[(x, TOP + 60), (x + (x - 655) * 0.05, 520), (x + (x - 655) * 0.35, 596)] for x in np.arange(556, 760, 8)]
    o.polys(family(waist, lambda x, y: 0.55 * smooth(540, 640, x) * (1 - smooth(680, 770, x)) + 0.05, 5.0, least=0.12, breaks=1.0, seed=64, tip=14), BONE)
    # the crown, its setting empty, black against the blaze
    crown(o, C, CS, 0.0, seed=33, stone=False)
    bishop(o)
    return o


def tongs_drawing(k):
    """The smith's fist and his tongs, the stone in their jaws, drawn at the setting
    pose; story.gd turns it about the grip. k 1: the jaws open, empty."""
    box = (0, 290, 700, 320)
    o = Block(box, S, CLEAR)
    g = np.array(GRIP)
    j = np.array(JAWS)
    d = (j - g) / np.hypot(*(j - g))
    n = np.array([-d[1], d[0]])
    L = np.hypot(*(j - g))
    P = lambda u, v: tuple(g + d * u + n * v)
    # two long arms crossing at the rivet, the reins down into the fist
    gap = 0 if k == 0 else 3
    o.poly(ribbon([P(-40, 10), P(L * 0.55, 2), P(L - 8, -6 - gap), P(L + 2, -2 - gap)], 8.0, lambda t: 1.0 - 0.3 * t, seed=301), INK)
    o.poly(ribbon([P(-40, -10), P(L * 0.55, -2), P(L - 8, 6 + gap), P(L + 2, 2 + gap)], 8.0, lambda t: 1.0 - 0.3 * t, seed=302), INK)
    o.dot(*P(L * 0.55, 0), 6.5, INK)
    o.dot(*P(L * 0.55, 0), 2.0, BONE)
    o.poly(ribbon([P(20, -6), P(L * 0.5, -6), P(L - 12, -8)], 2.0, knife, seed=303), BONE)
    if k == 0:
        T = lambda x, y: (j[0] + x * CS, j[1] + y * CS)
        o.poly([T(-6, 0.5), T(-2, -6), T(3, -6.5), T(6.4, -0.8), T(3, 6), T(-2.6, 6)], RED)
        o.poly(ribbon([T(-3.6, -1.5), T(-0.6, -4.6), T(2.4, -4.6)], 1.3 * CS, knife), BONE)
        o.poly([T(6.4, -0.8), T(3, 6), T(-2.6, 6), T(0.5, 2.5)], INK)
    # the fist round the reins, the forearm out of the plate's foot
    arm = [P(-84, -34), P(-230, -60), P(-250, 70), P(-96, 34)]
    o.poly(rough(arm, 0.8, 303, 3.0), INK)
    fist = [P(-96, -32), P(-70, -44), P(-50, -50), P(-28, -54), P(-6, -50), P(12, -42), P(24, -26), P(30, -6), P(26, 14), P(14, 30),
            P(-6, 38), P(-30, 40), P(-56, 36), P(-80, 32), P(-98, 30)]
    o.poly(rough(fist, 0.5, 304, 1.8), INK)
    # the thumb laid over the front, its top lit
    o.poly(ribbon([P(-40, -40), P(-12, -44), P(14, -36), P(30, -24)], 15.0, lambda t: 1.0 - 0.35 * t, seed=305), INK)
    o.poly(ribbon([P(-38, -48), P(-12, -52), P(14, -44), P(30, -31)], 3.0, lambda t: v_cut(t, 0.55, 0.5), seed=306), BONE)
    o.poly(ribbon([P(28, -30), P(34, -22)], 2.4, v_cut, seed=307), BONE)
    # the knuckles: four lit ridges, uneven, and the curled fingers' joints down the front
    for i in range(4):
        u = -78 + i * 17 + (i % 2) * 2
        o.poly(ribbon([P(u - 7, -38 - i * 2.5), P(u + 2, -45 - i * 2.8), P(u + 9, -39 - i * 2.2)], 3.6, lambda t: v_cut(t, 0.5, 0.6), seed=308 + i), BONE)
    for i in range(4):
        v = -14 + i * 12
        o.poly(ribbon([P(10 - i * 2, v), P(26 - i * 4, v + 3)], 2.2 - i * 0.2, knife, seed=312 + i), BONE)
    for i, (a, c) in enumerate([((-90, -36), (-200, -58)), ((-96, -20), (-180, -36)), ((-70, -30), (-96, -14))]):
        o.poly(ribbon(bend(P(*a), P(*c), 4, 8), 2.6 - i * 0.5, knife, seed=316 + i), BONE)
    return o


def stone_set():
    o = Block((C[0] - 40, C[1] - 40, 80, 80), S, CLEAR)
    T = lambda x, y: (C[0] + x * CS, C[1] + y * CS)
    o.poly([T(-6, 0.5), T(-2, -6), T(3, -6.5), T(6.4, -0.8), T(3, 6), T(-2.6, 6)], RED)
    o.poly(ribbon([T(-3.6, -1.5), T(-0.6, -4.6), T(2.4, -4.6)], 1.3 * CS, knife), BONE)
    o.poly([T(6.4, -0.8), T(3, 6), T(-2.6, 6), T(0.5, 2.5)], INK)
    for p in [(-7, -5.5), (7.5, -6.5), (7, 6), (-6.5, 6.5)]:
        o.poly([T(p[0] - 1.6, p[1]), T(p[0], p[1] - 2.4), T(p[0] + 1.6, p[1]), T(p[0], p[1] + 2.4)], INK)
    return o


def flash_drawing(k):
    """The claws close: short bone cuts thrown out round the setting, two drawings."""
    box = (C[0] - 120, C[1] - 120, 240, 240)
    o = Block(box, S, CLEAR)
    r = random.Random(150 + k)
    for j in range(16):
        a = 2 * math.pi * j / 16 + r.uniform(-0.15, 0.15)
        if math.sin(a) > 0.6:
            continue
        d0 = 30 + k * 16 + r.uniform(0, 6)
        ln = r.uniform(14, 34) * (1.4 if j % 3 == 0 else 1) * (1 - 0.3 * k)
        o.poly(ribbon([(C[0] + math.cos(a) * d0, C[1] + math.sin(a) * d0), (C[0] + math.cos(a) * (d0 + ln), C[1] + math.sin(a) * (d0 + ln))],
                      r.uniform(2.4, 4.0), knife, seed=160 + j), INK if 0.0 < math.sin(a) else BONE)
    return o


def fire_drawing(k):
    o = Block((330, 180, 560, 260), S, CLEAR)
    fire(o, 352, 872, TOP + 8, 175, 200 + k * 7, n=20, w=(18, 32))
    return o


def overlays():
    out = {}
    for k in range(3):
        out['p2_fire%d' % k] = (fire_drawing(k), None)
    out['p2_front'] = (front(), None)
    out['p2_tongs0'] = (tongs_drawing(0), GRIP)
    out['p2_tongs1'] = (tongs_drawing(1), GRIP)
    out['p2_stone'] = (stone_set(), None)
    for k in range(2):
        out['p2_flash%d' % k] = (flash_drawing(k), None)
    return out


# the tongs come down in steps (turns about the grip, degrees), set the stone, lift off
DOWN = [(0.0, -13), (1.3, -11.5), (1.6, -8.5), (1.85, -5), (2.05, -2.2), (2.2, -0.6), (2.33, 0)]
SET = 2.33
LIFT = [(3.2, -1.5), (3.35, -4), (3.5, -7), (3.65, -9)]


def scene(t, reduced=False):
    st = int(t * 12) / 12.0
    L = [('p2_fire%d' % (0 if reduced else int(st * 6) % 3), 0, 0, 0), ('p2_front', 0, 0, 0)]
    if reduced:
        L.append(('p2_stone', 0, 0, 0))
        L.append(('p2_tongs1', GRIP[0], GRIP[1], -7))
        return L
    if st < SET:
        a = DOWN[0][1]
        for at, v in DOWN:
            if st >= at:
                a = v
        L.append(('p2_tongs0', GRIP[0], GRIP[1], a))
        return L
    L.append(('p2_stone', 0, 0, 0))
    a = 0
    for at, v in LIFT:
        if st >= at:
            a = v
    L.append(('p2_tongs1', GRIP[0], GRIP[1], a))
    if st < SET + 2 / 12.0:
        L.append(('p2_flash%d' % int((st - SET) * 12), 0, 0, 0))
    return L
