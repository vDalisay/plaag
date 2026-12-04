"""Plate 6. The crows took his eyes.

Close on the hanged king in profile, the sky cut in rays out from behind his head: the
head bowed and black but carved in its planes, the temple and the cheek sunk under the
cheekbone, the jaw fallen slack, the beard matted in hanks; the noose biting into the
neck, the flesh creased over it, the cords of the neck standing under it; the crown
slipping with the stone red in it, the rope taut up out of the plate from behind his
jaw, the ermine over his shoulder. A crow stands on the crown; another tears at the
eye from the air, the red string from its beak to the socket, which bleeds down the
cheek into the beard. Another beats in close by; behind, the Murder wheels."""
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


HALO = H((10, -30))           # the rays go out from behind his head


def sky_light(x, y):
    d = math.hypot(x - HALO[0], (y - HALO[1]) * 1.1)
    return min(0.9, 0.3 + 0.6 * clamp(1.25 - d / 620.0) ** 1.2)


def back():
    b = Block()
    r = random.Random(60)
    radiate(b, None, HALO, sky_light, 61, n=300, r0=60, r1=1400, breaks=0.4)
    # the light itself behind his head, cleared out whole, its edge splintering into the rays
    rr = random.Random(59)
    disc = []
    for j in range(150):
        a = 2 * math.pi * j / 150
        rad = 150 + (rr.uniform(10, 34) if j % 2 else rr.uniform(-4, 4))
        disc.append((HALO[0] + math.cos(a) * rad, HALO[1] + math.sin(a) * rad * 0.95))
    b.poly(disc, BONE)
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
    (-110, 43), (-101, 48), (-90, 50), (-86, 57),                                                        # moustache, the mouth fallen open
    (-96, 66), (-104, 70), (-102, 79),                                                                   # the lower lip, the jaw dropped
    (-109, 92), (-114, 116), (-112, 150), (-104, 188), (-96, 228), (-88, 198), (-80, 222), (-74, 188),   # the beard, hanging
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
    neck(b, r)
    # the profile lit: a broken line down the brow, the nose, the lip, the beard's front
    b.polys(rim(hp, (1, 0.25), 4.0, 1.0, seed=602, run=(20, 70), gap=(4, 14), power=0.8), BONE)
    b.polys(rim(hp, (-0.6, 1), 2.4, 1.0, seed=603, run=(20, 50), gap=(10, 30)), BONE)
    # the hair: long cuts sweeping back and down from the brow under the crown
    for j in range(8):
        y0 = -100 + j * 9
        pts = [H((-50 + j * 4 + 140 * t, y0 + 70 * t ** 1.4 + 6 * math.sin(t * 4 + j))) for t in np.linspace(0, 1, 12)]
        b.poly(ribbon(pts, r.uniform(1.6, 2.8), lambda t: v_cut(t, 0.35, 0.6), seed=604 + j), BONE)
    # the beard matted in hanks: each a few gouges drawn together to a point, the
    # longest at the front where it hangs, the hanks lit on the side toward the sky
    for j in range(9):
        x0 = -96 + j * 8.5 + r.uniform(-2, 2)
        y0 = 78 + j * 2.5 + r.uniform(-3, 3)
        ln = (150 - j * 10) * r.uniform(0.8, 1.05)
        tip = (x0 + r.uniform(-12, 2), y0 + ln)
        for q in range(3):
            off = (q - 1) * 3.6
            p0 = (x0 + off, y0 + abs(off) * 0.6)
            mid = (x0 + off * 0.6 + r.uniform(-3, 3), y0 + ln * 0.5)
            b.poly(ribbon([H(p0), H(mid), H(tip)], r.uniform(1.6, 2.6) * (1.2 - 0.25 * abs(q - 1)), lambda t: v_cut(t, 0.3, 0.7), seed=620 + j * 3 + q), BONE)
    # the face's planes: the brow ridge, the temple sunk behind it, the cheekbone hard
    # under the socket and the cheek hollow beneath it, cut in bowed gouges that
    # shorten into the dark; the ear, a bent sliver; the jaw's line under the beard
    b.poly(ribbon([H((-92, -46)), H((-74, -52)), H((-52, -50))], 3.2, lambda t: v_cut(t, 0.35, 0.6), seed=639), BONE)
    for j in range(4):
        b.poly(ribbon([H((-62 + j * 7, -40 + j * 4)), H((-46 + j * 6, -30 + j * 5)), H((-36 + j * 5, -14 + j * 5))], 2.2 - j * 0.35,
                      lambda t: v_cut(t, 0.5, 0.6), seed=643 + j), BONE)
    b.poly(ribbon([H((-74, -10)), H((-58, 2)), H((-36, 8)), H((-18, 6))], 4.4, lambda t: v_cut(t, 0.35, 0.6), seed=640), BONE)
    for j in range(5):
        y = 16 + j * 7
        b.poly(ribbon([H((-80 + j * 3, y)), H((-60 + j * 2, y + 8 - j)), H((-40 - j * 2, y + 6 - j))], 2.8 - j * 0.45,
                      lambda t: v_cut(t, 0.3, 0.6), seed=647 + j), BONE)
    b.poly(ribbon([H((-6, -24)), H((6, -30)), H((14, -16)), H((10, 4)), H((2, 14))], 3.0, lambda t: v_cut(t, 0.5, 0.5), seed=641), BONE)
    b.poly(ribbon([H((-56, 70)), H((-30, 74)), H((-8, 70)), H((14, 58))], 2.0, knife, seed=642), BONE)
    # the mouth fallen open: the moustache over it, the dark of it, the teeth, the lip
    b.poly(ribbon([H((-104, 46)), H((-92, 49)), H((-80, 50))], 2.2, lambda t: v_cut(t, 0.3, 0.6)), BONE)
    for j, tx in enumerate((-87, -82, -77.5)):
        b.poly([H((tx - 2, 52)), H((tx + 2, 52)), H((tx + 1.2, 58 - j)), H((tx - 1.2, 58.5 - j))], BONE)
    b.poly(ribbon([H((-96, 70)), H((-86, 69)), H((-76, 64))], 2.0, lambda t: v_cut(t, 0.4, 0.6)), BONE)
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


def neck(b, r):
    """The neck under the jaw: the noose biting into it, the rope's lay cut across it;
    the flesh creased and bulging over it; the cords standing under it down to the
    collar; the collar's fold."""
    # the noose: a thick band round the neck under the jaw, up behind it to the knot
    band = [H((-40, 118)), H((-14, 110)), H((12, 96)), H((26, 78)), H((24, 64))]
    b.poly(ribbon(band, 15, lambda t: 1.0, seed=690), INK)
    for j in range(13):
        u = (j + 0.5) / 13
        p, q = lerp_pts(band, u)
        nx_, ny_ = -q[1], q[0]
        b.poly(ribbon([(p[0] - nx_ * 6 - q[0] * 2, p[1] - ny_ * 6 - q[1] * 2), (p[0] + nx_ * 6 + q[0] * 3, p[1] + ny_ * 6 + q[1] * 3)],
                      2.2, lambda t: v_cut(t, 0.4, 0.5), seed=691 + j), BONE)
    # the flesh pinched over it and under it: short bowed creases
    for j in range(5):
        u = 0.1 + j * 0.16
        p, q = lerp_pts(band, u)
        nx_, ny_ = -q[1], q[0]
        for side, d in ((-1, 12), (1, 12)):
            c = (p[0] + nx_ * d * side, p[1] + ny_ * d * side)
            b.poly(ribbon([(c[0] - q[0] * 9, c[1] - q[1] * 9), (c[0] + nx_ * 2 * side, c[1] + ny_ * 2 * side), (c[0] + q[0] * 9, c[1] + q[1] * 9)],
                          1.6, lambda t: v_cut(t, 0.5, 0.6), seed=710 + j * 2 + side), BONE)
    # the cords of the neck: long slivers from under the noose down to the collar
    for j, (p0, p1, w) in enumerate((((-10, 132), (-30, 236), 3.6), ((14, 120), (6, 240), 2.6), ((40, 116), (52, 230), 2.0), ((70, 140), (92, 220), 1.6))):
        b.poly(ribbon(bend(H(p0), H(p1), r.uniform(-4, 4), 10), w, lambda t: v_cut(t, 0.3, 0.6), seed=720 + j), BONE)
    # the throat's hollow and the collar's fold over the ermine
    b.poly(ribbon([(628, 528), (660, 512), (700, 508), (744, 516)], 2.4, lambda t: v_cut(t, 0.5, 0.6), seed=730), BONE)
    b.poly(ribbon([(612, 540), (650, 526), (704, 522), (770, 534)], 1.4, knife, seed=731), BONE)


def lerp_pts(pts, u):
    """The point a fraction u along a polyline, and the unit way along it there."""
    d = [math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]) for i in range(len(pts) - 1)]
    s = u * sum(d)
    for i, di in enumerate(d):
        if s <= di or i == len(d) - 1:
            t = s / di
            a, c = pts[i], pts[i + 1]
            return (lerp(a[0], c[0], t), lerp(a[1], c[1], t)), ((c[0] - a[0]) / di, (c[1] - a[1]) / di)
        s -= di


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