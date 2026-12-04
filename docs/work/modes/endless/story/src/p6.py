"""Plate 6. The crows took his eyes.

Close on the hanged king in profile against a pale sky: the head bowed and black, the
crown slipping forward off it with the stone red in it, the rope taut up out of the
plate from behind his jaw, the ermine over his shoulder. A great crow stands on his
brow and stoops down into the eye and tears it; the socket bleeds red down the cheek
into the beard. Another beats in close by; behind, the Murder wheels, every eye a red
point."""
from common import *

EAR = (660.0, 300.0)          # the head turns about here
BOW = math.radians(-20)       # the head bowed forward (to the left)
HS = 1.02                     # the head's scale


def H(p):
    ca, sa = math.cos(BOW), math.sin(BOW)
    x, y = p[0] * HS, p[1] * HS
    return (EAR[0] + x * ca - y * sa, EAR[1] + x * sa + y * ca)


EYE = H((-88, -28))           # the socket, under the brow, on the profile
CROWN_AT = H((46, -112))      # the crown, slipped back on his head
CROWN_TOP = (CROWN_AT[0] + 2, CROWN_AT[1] - 94)   # a crow stands on its points


def sky_light(x, y):
    d = math.hypot((x - 380) * 0.5, (y - 640) * 0.9)
    return min(0.88, 0.36 + 0.52 * clamp(1.3 - d / 560.0))


def back():
    b = Block()
    r = random.Random(60)
    sky = rows(-10, 610, 5.0, -10, 1215, lambda x, v: v + 4 * math.sin(x * 0.004 + v * 0.02), 61, 0.25)
    tone_rows(b, sky, sky_light, seed=62, breaks=0.35)
    # ---- the rope: taut from behind his jaw up out of the plate
    knot = H((24, 64))
    top = (930.0, -14.0)
    b.poly(ribbon([knot, top], 16, lambda t: 1.0, seed=63), INK)
    d = np.array(top) - np.array(knot)
    ln = float(np.hypot(*d))
    u = d / ln
    n = np.array([-u[1], u[0]])
    for j in range(int(ln / 10)):
        p = np.array(knot) + u * (j * 10 + 30)
        b.poly(ribbon([tuple(p - n * 6.5), tuple(p + n * 6.5 + u * 8)], 2.6, lambda t: v_cut(t, 0.35, 0.5), seed=64 + j), BONE)
    # ---- the body below: the robe black, the ermine over the shoulder, rimmed
    body = [(440, 612), (480, 566), (548, 534), (640, 520), (744, 522), (830, 544), (896, 586), (916, 612)]
    bd = rough(body, 1.0, 65, 4)
    b.poly(bd, INK)
    cap = [(470, 612), (500, 576), (560, 548), (640, 536), (740, 538), (820, 556), (870, 590), (884, 612)]
    cp = rough(cap, 0.8, 66, 3)
    b.poly(cp, BONE)
    hatch = []
    for j in range(20):
        y = 516 + j * 5.0
        row = [(x, y - 0.06 * (x - 650) + 0.0002 * (x - 650) ** 2 + 2 * math.sin(x * 0.05 + j)) for x in np.arange(340, 960, 3)]
        lt = lambda x, y: clamp(0.3 + 0.62 * smooth(820, 380, x) - 0.25 * smooth(470, 540, y))
        hatch += family([row], lambda x, y, lt=lt: 1 - lt(x, y), 3.4, least=0.1, breaks=0.6, seed=67 + j, tip=14, vary=0.25)
    L = b.layer()
    L.polys(hatch)
    L.put(INK, region=b.mask_of([cp]))
    for j in range(26):
        x, y = r.uniform(480, 880), r.uniform(540, 604)
        if not inside(cp, x, y):
            continue
        s = r.uniform(2.2, 3.0)
        b.poly([(x, y - 4 * s), (x + 1.6 * s, y + 0.8 * s), (x + 0.4 * s, y + 2.4 * s), (x - 0.6 * s, y + 0.4 * s), (x - 1.6 * s, y + 1.8 * s), (x - 1.3 * s, y - 0.6 * s)], INK)
    b.polys(rim(bd, (1, 0.3), 3.6, 1.0, seed=68, run=(30, 90), gap=(8, 24)), BONE)
    head(b)
    border(b, 6)
    return b


PROFILE = [  # the head in profile facing left, about the ear; y down
    (96, -20), (98, -60), (84, -96), (56, -118), (20, -128), (-20, -126), (-54, -114), (-76, -94),      # the skull
    (-88, -72), (-94, -52), (-102, -42), (-100, -34),                                                    # forehead, brow
    (-90, -28),                                                                                          # the socket's notch
    (-97, -20), (-107, -4), (-119, 14), (-128, 27), (-121, 33), (-111, 32), (-106, 37),                  # the nose
    (-110, 43), (-101, 48), (-92, 50), (-96, 55),                                                        # moustache, the mouth slack
    (-105, 59), (-103, 67),                                                                              # the lower lip
    (-109, 82), (-114, 112), (-112, 150), (-104, 188), (-96, 228), (-88, 198), (-80, 222), (-74, 188),   # the beard, hanging
    (-62, 160), (-44, 130), (-24, 110),
    (0, 96), (30, 100), (62, 92), (88, 60), (98, 22)]                                                    # the jaw, the nape


def head(b):
    """The dead king's head in profile, black, rimmed along the face by the sky: the
    hair and beard in long cuts, the cheekbone, the ear; the socket red, bleeding."""
    r = random.Random(600)
    hp = [H(p) for p in rough(PROFILE, 0.8, 601, 2.5)]
    b.poly(hp, INK)
    # his long hair down the nape onto the shoulder, its ends ragged
    hair = [(96, -30), (110, 30), (116, 90), (112, 150), (120, 196), (104, 184), (100, 214), (86, 190), (74, 210), (66, 176), (48, 140), (30, 100)]
    hh = [H(p) for p in rough(hair, 0.8, 606, 2.5)]
    b.poly(hh, INK)
    b.polys(rim(hh, (-1, 0.1), 3.0, 0.9, seed=607, run=(20, 60), gap=(8, 20)), BONE)
    for j in range(5):
        x0 = 70 + j * 9
        b.poly(ribbon([H((x0, 20 + j * 6)), H((x0 + 6, 110 + j * 8)), H((x0 + 2, 170 + j * 6))], 1.8, lambda t: v_cut(t, 0.4, 0.6), seed=608 + j), BONE)
    # the neck going down into the robe
    b.poly([H((-36, 120)), H((40, 100)), H((90, 140)), (790, 548), (604, 540)], INK)
    # the profile lit: a broken line down the brow, the nose, the lip, the beard's front
    b.polys(rim(hp, (1, 0.25), 4.0, 1.0, seed=602, run=(20, 70), gap=(4, 14), power=0.8), BONE)
    b.polys(rim(hp, (-0.6, 1), 2.4, 1.0, seed=603, run=(20, 50), gap=(10, 30)), BONE)
    # the hair: long cuts sweeping back and down from the brow under the crown
    for j in range(8):
        y0 = -100 + j * 9
        pts = [H((-50 + j * 4 + 140 * t, y0 + 70 * t ** 1.4 + 6 * math.sin(t * 4 + j))) for t in np.linspace(0, 1, 12)]
        b.poly(ribbon(pts, r.uniform(1.6, 2.8), lambda t: v_cut(t, 0.35, 0.6), seed=604 + j), BONE)
    # the beard: strands from the cheek to its points
    for j in range(10):
        x0, y0 = r.uniform(-86, -30), r.uniform(70, 96)
        x1, y1 = x0 + r.uniform(-14, 6), y0 + r.uniform(50, 100)
        b.poly(ribbon([H((x0, y0)), H(((x0 + x1) / 2 + r.uniform(-4, 4), (y0 + y1) / 2)), H((x1, y1))], r.uniform(1.4, 2.4), lambda t: v_cut(t, 0.25, 0.6), seed=620 + j), BONE)
    # the cheekbone, under the socket; the ear, a bent sliver; the jaw's hollow
    b.poly(ribbon([H((-70, -10)), H((-56, 4)), H((-40, 10))], 4.0, lambda t: v_cut(t, 0.4, 0.6), seed=640), BONE)
    b.poly(ribbon([H((-6, -24)), H((6, -30)), H((14, -16)), H((10, 4)), H((2, 14))], 3.0, lambda t: v_cut(t, 0.5, 0.5), seed=641), BONE)
    b.poly(ribbon([H((-50, 34)), H((-30, 50)), H((-12, 54))], 2.2, knife, seed=642), BONE)
    # the mouth: a black gap, a tooth
    b.poly([H((-94, 46)), H((-80, 44)), H((-76, 52)), H((-92, 54))], INK)
    b.poly([H((-90, 45.5)), H((-86, 45.5)), H((-87, 51))], BONE)
    # the socket: red, torn, in the notch under the brow; the blood down the cheek
    sock = [H(p) for p in poly_pts((-86, -26), 12, 9, 14, seed=650, jag=0.3)]
    b.poly(sock, RED)
    b.poly([H(p) for p in poly_pts((-83, -25), 4.5, 3.5, 10, seed=651, jag=0.3)], INK)
    for j, (x0, ln, w) in enumerate([(-80, 110, 4.4), (-70, 150, 3.4), (-88, 64, 2.6)]):
        pts = [H((x0 + 4 * math.sin(t * 4 + j) + 6 * t, -18 + ln * t)) for t in np.linspace(0, 1, 14)]
        b.poly(ribbon(pts, w, lambda t: (1 - t) ** 0.5 * (0.6 + 0.4 * math.sin(t * 9 + j) ** 2), seed=652 + j), RED)
    b.dot(*H((-64, 150)), 3.2, RED)
    b.dot(*H((-60, 172)), 2.2, RED)
    # the crown slipping forward over the brow, the stone red
    crown(b, CROWN_AT, 1.6, BOW + 0.45, seed=660)


# ------------------------------------------------------------------ the crow with the eye
TUG = (452.0, 232.0)          # where the tearing crow hangs in the air before his face


def tugger(k):
    """A great crow beating in the air before his face, seen from under it, its head
    down toward him, the eye's red string from its beak to the socket: it backs off and
    comes in with each beat."""
    o = Block((230, 60, 380, 300), S, CLEAR)
    back_off = [0, 8, 14, 6][k]
    turn = math.radians(-128)
    at = (TUG[0] - back_off * 0.8, TUG[1] - back_off * 0.6)
    s = 2.4
    crow_spread(o, at, s, k, seed=671, turn=turn, flip=True)
    ca, sa = math.cos(turn), math.sin(turn)
    bx, by = 0, -20 * s
    beak = (at[0] + (-bx * ca - by * sa), at[1] + (-bx * sa + by * ca))
    sag = [10, 4, 0, 6][k]
    mid = ((beak[0] + EYE[0]) / 2, (beak[1] + EYE[1]) / 2 + sag)
    o.poly(ribbon([beak, mid, EYE], 2.6, lambda t: 0.55 + 0.45 * t), RED)
    o.dot(beak[0], beak[1], 3.2, RED)
    return o


def percher(pose):
    o = Block((580, 0, 180, 140), S, CLEAR)
    crow(o, CROWN_TOP, 1.15, pose, flip=True, seed=675)
    return o


# ------------------------------------------------------------------ the beating crow, the Murder
def beater(k):
    o = Block((820, 80, 260, 220), S, CLEAR)
    crow_spread(o, (950, 190), 1.7, k, seed=680, turn=-0.35, flip=True)
    return o


MURDER = [  # centre of its wheel, radius x, y, phase, scale
    (260, 110, 170, 40, 0.0, 0.7), (1040, 90, 120, 30, 1.7, 0.5), (300, 250, 140, 34, 3.1, 0.55), (1100, 330, 70, 24, 4.4, 0.42),
    (160, 70, 110, 22, 0.8, 0.42), (520, 60, 130, 20, 2.4, 0.5), (140, 380, 80, 20, 5.0, 0.42), (1120, 470, 50, 16, 3.7, 0.42),
    (700, 50, 100, 18, 1.2, 0.42), (420, 150, 90, 26, 4.0, 0.5)]


def flier(k, s):
    o = Block((0, 0, 100, 80), S, CLEAR)
    crow_spread(o, (50, 40), s, k, seed=690 + k)
    return o


def overlays():
    out = {}
    for k in range(4):
        out['p6_tug%d' % k] = (tugger(k), None)
        out['p6_beat%d' % k] = (beater(k), None)
        out['p6_fly%d_a' % k] = (flier(k, 0.7), (50, 40))
        out['p6_fly%d_b' % k] = (flier(k, 0.5), (50, 40))
    for pose in ('perch', 'caw'):
        out['p6_crown_' + pose] = (percher(pose), None)
    return out


def scene(t, reduced=False):
    st = int(t * 12)
    out = []
    for i, (cx, cy, rx, ry, ph, s) in enumerate(MURDER):
        a = ph + (0 if reduced else t * (0.3 + 0.05 * i) * (1 if i % 3 else -1))
        x, y = cx + math.cos(a) * rx, cy + math.sin(a) * ry
        k = 1 if reduced else (st // 2 + i) % 4
        out.append(('p6_fly%d_%s' % (k, 'a' if s > 0.6 else 'b'), x, y, 0))
    out.append(('p6_beat%d' % (1 if reduced else (st // 2 + 1) % 4), 0, 0, 0))
    out.append(('p6_crown_' + ('perch' if reduced or (st % 20) < 12 else 'caw'), 0, 0, 0))
    # the crow with the eye: beats, backs off, comes in
    out.append(('p6_tug%d' % (2 if reduced else (st // 2) % 4), 0, 0, 0))
    return out