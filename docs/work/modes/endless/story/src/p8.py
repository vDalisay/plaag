"""Plate 8. And the rat rose.

Night, from the ground. A bone moon cut in rings fills the sky at the left; across it
the crows go, the stone's eyes. Before it the rat that ate the stone rises onto its
haunches, black against the moon, uncrowned, its eye red, its mouth open on red gums and
its teeth. Down the hill at the right the rats pour toward it: the near ones each a
running rat black on the moonlit slope, ears, starved backs, tails; behind them more,
smaller, crowding; behind those only a heaving dark full of red eyes. The eye opens,
the horde boils, the rat rises."""
from common import *
from shapely.geometry import Point
from shapely.ops import unary_union

MOON = (470.0, 236.0)
MOON_R = 190.0
GROUND = 566.0
RAT_AT = (330.0, 574.0)       # the Lead Rat's hip on the ground
RAT_S = 1.0


def hill_y(x):
    """The hill's crest: high at the right, down to the ground at the left."""
    u = clamp((x - 640) / 560.0)
    return GROUND - 330 * u ** 0.9 + 10 * math.sin(x * 0.03) + 6 * math.sin(x * 0.011)


def moon_r(a):
    return MOON_R * (1 + 0.012 * math.sin(a * 7 + 1) + 0.008 * math.sin(a * 13))


def sky_light(x, y):
    d = math.hypot(x - MOON[0], y - MOON[1])
    a = math.atan2(y - MOON[1], x - MOON[0])
    R = moon_r(a)
    if d < R:
        # the bone face: pale, a little darker toward the limb and in two seas
        u = d / R
        sea = 0.0
        for (sx, sy, sr) in ((-50, -40, 62), (44, 46, 52), (-20, 70, 30)):
            sea = max(sea, clamp(1.15 - math.hypot(x - MOON[0] - sx, y - MOON[1] - sy) / sr))
        return 0.9 - 0.16 * u ** 3 - 0.2 * sea
    # night: rings of cut light round the moon, dying out
    return 0.06 + 0.34 * math.exp(-(d - R) / 150.0)


def back():
    b = Block()
    r = random.Random(80)
    # ---- the sky: rings round the moon, the moon a bone disc cut by its own rings
    N = 900
    rings = []
    rad = MOON_R - 12
    while rad < 1000:
        rings.append([(MOON[0] + rad * math.cos(2 * math.pi * i / N + 0.3), MOON[1] + rad * math.sin(2 * math.pi * i / N + 0.3)) for i in range(N + 1)])
        rad += 5.6
    disc = rough([(MOON[0] + moon_r(a) * math.cos(a), MOON[1] + moon_r(a) * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 160, endpoint=False)], 0.8, 79, 3, nicks=3)
    outside = b.mask_of([[(-10, -10), (1210, -10), (1210, 610), (-10, 610)]], holes=[disc])
    tone_rows(b, rings, sky_light, seed=81, breaks=0.3, vary=0.14, region=outside)
    # the moon's face: rows bowed across it like a ball's, cut by its seas
    inside = b.mask_of([disc])
    xs = list(np.arange(MOON[0] - MOON_R - 8, MOON[0] + MOON_R + 9, 4.0))
    face = []
    for k in range(-44, 45):
        y0 = MOON[1] + k * 4.6
        face.append([(x, y0 + 18 * (1 - ((x - MOON[0]) / (MOON_R + 8)) ** 2)) for x in xs])
    tone_rows(b, face, sky_light, seed=78, breaks=0.25, vary=0.12, region=inside)
    # a few stars nicked out of the dark, away from the moon
    for k in range(26):
        x, y = r.uniform(20, 1180), r.uniform(20, 300)
        if math.hypot(x - MOON[0], y - MOON[1]) > MOON_R + 160 and y < hill_y(x) - 30:
            star_nick(b, x, y, r.uniform(1.2, 2.4), seed=82 + k)
    # ---- the hill at the right, its face toward the moon lit in rows down the slope
    crest = [(x, hill_y(x)) for x in range(560, 1215, 4)]
    hill = rough([(560, GROUND + 4)] + crest + [(1215, 620), (560, 620)], 0.8, 83, 3)
    b.poly(hill, INK)
    hm = b.mask_of([hill])
    rows_ = []
    for k in range(60):
        off = 6 + k * 6.0
        rows_.append([(x, hill_y(x) + off + 2 * math.sin(x * 0.02 + k)) for x in range(560, 1215, 4)])
    # lit on its face toward the moon, brightest low at its foot where the first rats run
    hl = lambda x, y: (clamp(0.84 - (x - 600) / 1100.0 - 0.25 * smooth(GROUND - 10, GROUND + 30, y)) * smooth(0, 40, y - hill_y(x))
                       * (0.62 + 0.38 * Noise(84, 40)(x, y)))
    tone_rows(b, rows_, hl, seed=85, breaks=0.5, region=hm)
    # crest grass and stubble against the sky
    for k in range(70):
        x = r.uniform(620, 1210)
        h = r.uniform(5, 16)
        base = (x, hill_y(x) + 2)
        q = ribbon(bend(base, (x + r.uniform(-4, 6), base[1] - h), r.uniform(-2, 2), 5), r.uniform(1.4, 2.6), lambda t: 1 - 0.95 * t, seed=86 + k)
        if q:
            b.poly(q, INK)
    # ---- the near ground: black, a mound the rat rises on, grass at its lip
    gr = [(-5, GROUND - 6)] + [(x, GROUND - 22 * math.exp(-((x - 330) / 170.0) ** 2) + 4 * math.sin(x * 0.03)) for x in range(-5, 1215, 5)] + [(1215, 612), (-5, 612)]
    gp = rough(gr, 0.7, 87, 3)
    b.poly(gp, INK)
    b.polys(rim(gp, (0.6, 1), 3.0, 1.0, seed=88, run=(30, 90), gap=(10, 40)), BONE)
    for k in range(120):
        x = r.uniform(-5, 1210)
        y0 = GROUND - 22 * math.exp(-((x - 330) / 170.0) ** 2) + 4 * math.sin(x * 0.03) + 3
        h = r.uniform(8, 26)
        q = ribbon(bend((x, y0), (x + r.uniform(-8, 8), y0 - h), r.uniform(-3, 3), 6), r.uniform(1.6, 3.0), lambda t: 1 - 0.95 * t, seed=90 + k)
        if q:
            b.poly(q, INK)
    for k in range(4):
        y = GROUND + 16 + k * 9
        pts = [(x, y + 2 * math.sin(x * 0.012 + k)) for x in range(0, 1200, 3)]
        lt = lambda x, y, k=k: (0.34 - 0.05 * k) * clamp(1 - abs(x - 520) / 520.0)
        b.polys(family([pts], lt, 2.6, least=0.12, breaks=2.4, seed=95 + k, tip=12), BONE)
    border(b, 8)
    return b


# ------------------------------------------------------------------ the Lead Rat
def lead_rat(b, rise, eye='red', gape=0.0, seed=800):
    """The rat that ate the stone, in a local frame (ground y=0, hip x=0, facing right),
    rising: 0 crouched low, 1 reared on its haunches with its fore paws up. Drawn through
    a Moved proxy."""
    r = random.Random(seed)
    # the spine from the hip up to the neck
    a1 = math.radians(lerp(16, 64, rise))     # the lower back's angle above level
    a2 = math.radians(lerp(6, 80, rise))      # the upper back's
    hip = (0.0, -78.0 + 8 * rise)
    mid = (hip[0] + 150 * math.cos(a1), hip[1] - 150 * math.sin(a1))
    nk = (mid[0] + 150 * math.cos(a2), mid[1] - 150 * math.sin(a2))
    spine = [hip, ((hip[0] + mid[0]) / 2, (hip[1] + mid[1]) / 2 - 8), mid, ((mid[0] + nk[0]) / 2, (mid[1] + nk[1]) / 2), nk]
    path = resample(catmull(spine, 8), 4.0)
    widths = lambda t: 70 - 34 * t - 14 * math.sin(math.pi * clamp(t / 0.6)) + 22 * math.sin(math.pi * clamp((t - 0.45) / 0.45)) - 18 * max(0, t - 0.88) / 0.12
    n = len(path)
    blobs = [Point(*path[i]).buffer(widths(i / (n - 1)), 16) for i in range(n)]
    # the haunch: big, round, the thigh folded under
    blobs.append(Point(hip[0] - 8, hip[1] + 4).buffer(84, 24))
    body = unary_union(blobs)
    bp = rough(list(body.exterior.coords)[:-1], 0.9, seed + 1, 2.5, nicks=4)
    # ---- the tail first, off along the ground behind it, a curl at its end
    tail = [(hip[0] - 54, -20), (-130, -8), (-220, -2), (-300, -10), (-350, -34), (-366, -60)]
    b.poly(ribbon(tail, 20, lambda t: (1 - t) ** 0.85 * 0.92 + 0.08, seed=seed + 2), INK)
    for k in range(16):
        t = 0.06 + k * 0.055
        i = int(t * (len(tail) - 1))
        f = t * (len(tail) - 1) - i
        x, y = lerp(tail[i][0], tail[i + 1][0], f), lerp(tail[i][1], tail[i + 1][1], f)
        w = 9 * (1 - t)
        b.poly(ribbon([(x + 1.5, y - w * 0.95), (x - 1.5, y - w * 0.2)], 1.8 * (1 - t * 0.6), v_cut), BONE)
    b.poly(bp, INK)
    # ---- the hind foot flat on the ground, long, its claws
    b.poly(rough([(-30, -18), (-6, -10), (40, -4), (96, -3), (104, 3), (40, 4), (-30, 3)], 0.4, seed + 3, 2), INK)
    for k, x in enumerate((92, 100, 106)):
        b.poly(ribbon([(x - 3, -2), (x + 5, 1), (x + 9, 6)], 2.0, knife, seed=seed + 4 + k), BONE)
    # ---- the head on the neck: raised as it rises, the mouth opening
    ha = math.radians(lerp(14, -38, rise))
    ca, sa = math.cos(ha), math.sin(ha)
    N0 = (nk[0] + 6, nk[1] + 4)
    H = lambda p: (N0[0] + p[0] * ca - p[1] * sa, N0[1] + p[0] * sa + p[1] * ca)
    ja = gape * 0.7
    cj, sj = math.cos(ja), math.sin(ja)
    J = lambda p: H((44 + (p[0] - 44) * cj - (p[1] - 20) * sj, 20 + (p[0] - 44) * sj + (p[1] - 20) * cj))
    skull = [(-20, -36), (10, -46), (44, -44), (78, -34), (108, -20), (132, -6), (148, 6), (154, 12), (151, 18)]
    upper = [(138, 21), (116, 22), (88, 22), (60, 21)]
    jaw = [(112, 28), (86, 33), (58, 36), (38, 40)]
    throat = [(14, 48), (-16, 54), (-30, 20)]
    if gape > 0:
        hd = [H(p) for p in skull + upper] + [J(p) for p in [(66, 25), (96, 25), (122, 24), (124, 30)] + jaw] + [H(p) for p in throat]
    else:
        hd = [H(p) for p in skull + [(138, 21)]] + [J(p) for p in jaw] + [H(p) for p in throat]
    hp = rough(hd, 0.6, seed + 5, 2.0)
    b.poly(hp, INK)
    if gape > 0:
        # the mouth's inside: the gums red along both jaws, a row of teeth out of each,
        # the throat black between
        b.poly([H(p) for p in [(136, 22), (112, 23), (88, 23), (60, 22)]] + [J(p) for p in [(64, 27), (90, 28), (110, 28), (122, 27)]], INK)
        b.poly(ribbon([H(p) for p in [(132, 24), (116, 25.5), (98, 26), (80, 25.5), (66, 24.5)]], 7.0, lambda t: 1 - 0.5 * t), RED)
        b.poly(ribbon([J(p) for p in [(120, 24), (106, 25), (90, 25.5), (74, 25)]], 6.0, lambda t: 1 - 0.5 * t), RED)
        for j, x in enumerate((84, 93, 102, 111, 120)):
            hgt = 6.5 + (j % 2) * 2.0
            b.poly([H((x - 3, 27)), H((x + 3, 27)), H((x + 0.4, 27 + hgt))], BONE)
        for j, x in enumerate((82, 91, 100, 109)):
            hgt = 6.0 + (j % 2) * 1.5
            b.poly([J((x - 2.8, 23.5)), J((x + 2.8, 23.5)), J((x + 0.6, 23.5 - hgt))], BONE)
    # ---- the fore legs: down to the ground crouched, raised and clawing as it rears
    sh = (lerp(mid[0], nk[0], 0.62) + 20, lerp(mid[1], nk[1], 0.62) + 10)
    for j, (dx, dy, w) in enumerate(((0, 0, 26), (-18, 16, 20))):
        s0 = (sh[0] + dx, sh[1] + dy)
        paw = (lerp(sh[0] + 60 + dx, sh[0] + 92 + dx * 2, rise), lerp(-2, sh[1] - 40 + dy * 3, rise))
        elbow = (lerp(s0[0] + 10, s0[0] + 70, rise), lerp((s0[1] + paw[1]) / 2, s0[1] + 54, rise))
        leg = ribbon([s0, elbow, paw], w, lambda t: 1 - 0.5 * t, seed=seed + 10 + j)
        b.poly(leg, INK)
        if j == 0:
            b.polys(rim(leg, (-0.4, 1), 2.8, 0.9, seed=seed + 12, run=(16, 50), gap=(6, 14)), BONE)
        # the paw: four long fingers splayed, bone claws
        up = rise > 0.5
        for f in range(4):
            fa = math.radians((-50 + f * 26) if up else (-8 + f * 10))
            ln = 26 + 4 * (f % 2)
            tip = (paw[0] + math.cos(fa) * ln, paw[1] + math.sin(fa) * ln * (1 if up else 0.4))
            b.poly(ribbon([paw, tip], 6 if j == 0 else 5, lambda t: 1 - 0.6 * t, seed=seed + 14 + f), INK)
            cl = (tip[0] + math.cos(fa + 0.6) * 9, tip[1] + math.sin(fa + 0.6) * 9)
            b.poly(ribbon([tip, cl], 2.4, knife, seed=seed + 18 + f), BONE)
    # ---- the moon behind it: a rim all round the top, broken by the fur
    b.polys(rim(bp, (0.2, 1), 4.4, 1.2, seed=seed + 20, run=(40, 140), gap=(6, 20), power=0.7), BONE)
    b.polys(rim(hp, (0.2, 1), 3.8, 1.0, seed=seed + 21, run=(30, 80), gap=(5, 12), power=0.7), BONE)
    # fur standing off the back, in clumps
    ext = list(body.exterior.coords)
    back_edge = [p for p in ext if p[0] < (hip[0] + nk[0]) / 2 + 20 and p[1] < hip[1] - 20]
    back_edge.sort(key=lambda p: p[1], reverse=True)
    if len(back_edge) > 6:
        for k in range(5):
            a, c = int(len(back_edge) * k / 5), int(len(back_edge) * (k + 1) / 5)
            seg = back_edge[a:c]
            if len(seg) > 2:
                b.polys(comb(seg, r.uniform(16, 26), 6.0, r.randint(5, 8), seed=seed + 30 + k, into=-1, angle=-0.6, jitter=0.5, spread=(0.3, 1.2)), INK)
    # the fur's cuts: long slivers following the spine, on the moon side
    curves = []
    for k, d in enumerate((-30, -48, -66)):
        nrm = []
        for i in range(1, len(path)):
            dx, dy = path[i][0] - path[i - 1][0], path[i][1] - path[i - 1][1]
            l = math.hypot(dx, dy) + 1e-9
            nrm.append((path[i][0] - dy / l * d, path[i][1] + dx / l * d))
        curves.append(nrm[::2])
    lt = lambda x, y: clamp(0.9 - math.hypot(x - hip[0] + 20, y - nk[1]) / 520.0)
    b.polys(family(curves, lt, 3.6, least=0.32, breaks=3.0, seed=seed + 40, tip=12, wob=0.4), BONE)
    # the haunch's sliver and three starved ribs
    arc = [(hip[0] + 10 + 64 * math.cos(a), hip[1] + 6 + 64 * math.sin(a)) for a in np.linspace(-2.6, -0.5, 12)]
    b.poly(ribbon(arc, 4.0, lambda t: v_cut(t, 0.3, 0.7), seed=seed + 50), BONE)
    for k in range(3):
        t = 0.5 + k * 0.09
        i = int(t * (n - 1))
        p, q = path[i], path[min(n - 1, i + 3)]
        dx, dy = q[0] - p[0], q[1] - p[1]
        l = math.hypot(dx, dy) + 1e-9
        a0 = (p[0] + dy / l * 40, p[1] - dx / l * 40)
        a1 = (p[0] - dy / l * 6 + dx / l * 18, p[1] + dx / l * 6 + dy / l * 18)
        b.poly(ribbon(bend(a0, a1, -6, 8), 3.0, lambda t: v_cut(t, 0.25, 0.8), seed=seed + 55 + k), BONE)
    # ---- the head's cuts
    ear = [H(p) for p in poly_pts((6, -58), 18, 24, 14, seed=seed + 60, jag=0.08, rot=-0.4)]
    b.poly(ear, INK)
    b.polys(rim(ear, (0.2, 1), 3.0, 0.8, seed=seed + 61, run=(16, 44), gap=(4, 10)), BONE)
    b.poly(ribbon([H((8, -74)), H((16, -62)), H((14, -48))], 3.2, lambda t: v_cut(t, 0.4, 0.6), seed=seed + 62), BONE)
    b.poly(ribbon([H((58, -2)), H((86, 10)), H((112, 16))], 2.6, lambda t: v_cut(t, 0.35, 0.6), seed=seed + 63), BONE)
    b.poly(ribbon([H((70, -28)), H((106, -14)), H((132, 0))], 2.2, lambda t: v_cut(t, 0.5, 0.6), seed=seed + 64), BONE)
    b.poly(ribbon([H((147, 8)), H((152, 14))], 2.6, lambda t: v_cut(t, 0.5, 0.5)), BONE)
    b.poly([H(p) for p in [(134, 19), (145, 19), (144, 36), (139, 44), (133, 33)]], BONE)
    b.poly(ribbon([H((139, 20)), H((139, 40))], 1.0, lambda t: 1.0), INK)
    if gape > 0:
        # the lower incisors, long and yellowed, up out of the dropped jaw
        b.poly([J(p) for p in [(116, 27), (126, 25), (129, 13), (126, 6), (121, 9), (119, 18)]], BONE)
        b.poly(ribbon([J((122, 24)), J((125, 10))], 0.9, lambda t: 1.0), INK)
        b.poly(ribbon([H((132, 23.5)), H((123, 24.5))], 2.0, lambda t: 1.0), RED)
    for j in range(9):
        a = math.radians(-40 + j * 10 + r.uniform(-4, 4))
        ln = r.uniform(80, 130)
        root = (130 - j * 1.5, 4 + j * 1.2)
        tip = (root[0] + math.cos(a) * ln, root[1] + math.sin(a) * ln * 0.8)
        mid_ = ((root[0] + tip[0]) / 2, (root[1] + tip[1]) / 2 + 5)
        b.poly(ribbon([H(root), H(mid_), H(tip)], 1.8, lambda t: (1 - t) ** 0.7), INK)
    for j in range(3):
        b.poly(ribbon([H((124, 2 + j * 3)), H((88, -6 + j * 6))], 1.2, lambda t: (1 - t) ** 0.8), BONE)
    ec = (78, -16)
    rim_eye = [H(p) for p in poly_pts(ec, 12, 9, 12, seed=seed + 70, jag=0.08, rot=-0.2)]
    b.poly(rim_eye, INK)
    b.polys(rim(rim_eye, (0.2, 1), 2.2, 0.5, seed=seed + 71, run=(8, 20), gap=(2, 5)), BONE)
    if eye == 'red':
        b.poly([H(p) for p in poly_pts(ec, 8, 6.4, 12, seed=seed + 72, jag=0.05, rot=-0.2)], RED)
        b.poly(ribbon([H((73, -20)), H((79, -22))], 1.6, knife), BONE)
    else:
        # shut: one bone lid line
        b.poly(ribbon([H((68, -14)), H((78, -12)), H((88, -15))], 1.8, lambda t: v_cut(t, 0.5, 0.6)), BONE)
    return b


RAT_POSES = {  # name: (rise, eye, gape)
    'lr0': (0.0, 'shut', 0.0),
    'lr1': (0.0, 'red', 0.0),
    'lr2': (0.45, 'red', 0.0),
    'lr3': (0.85, 'red', 0.2),
    'lr4': (1.0, 'red', 0.4),
}


def lead_drawing(name):
    rise, eye, gape = RAT_POSES[name]
    o = Block((0, 0, 820, 612), S, CLEAR)
    lead_rat(Moved(o, RAT_AT[0], RAT_AT[1], RAT_S), rise, eye, gape)
    return o


# ------------------------------------------------------------------ the horde
def small_rat(b, at, s, seed, eye=True):
    """A rat running down the slope to the left: a black hump, a snout, an ear up, a
    tail, a red eye."""
    r = random.Random(seed)
    T = lambda p: (at[0] + p[0] * s, at[1] + p[1] * s)
    hump = r.uniform(-0.1, 0.15)
    body = [(-22, 0), (-28, -8), (-20, -16 - hump * 20), (-6, -20 - hump * 30), (10, -19), (22, -12), (28, -4), (30, 2), (12, 4), (-10, 4)]
    body = [(-x, y) for (x, y) in body]   # facing left
    b.poly([T(p) for p in rough(body, 0.15, seed, 1.0)], INK)
    b.poly([T(p) for p in [(-26, -6), (-40, 0), (-38, 3), (-24, 2)]], INK)
    b.poly(ribbon([T((24, -2)), T((40, 0)), T((52, -6 + r.uniform(-4, 4)))], 2.6 * s, lambda t: 1 - 0.8 * t), INK)
    b.poly([T(p) for p in [(-18, -14), (-21, -26), (-14, -24), (-12, -16)]], INK)
    b.poly(ribbon([T((-6, -19)), T((10, -18)), T((20, -11))], 1.5 * s, lambda t: v_cut(t, 0.4, 0.6), seed=seed + 2), BONE)
    if eye:
        b.dot(*T((-27, -6)), max(1.1, 1.9 * s), RED)


def runner(b, at, s, seed, k):
    """One of the first rats, running down the slope to the left, black on the moonlit
    ground: the pointed head and its ear up, the starved arched back, the legs reaching
    and thrusting (k, the step, swaps them), the long tail; moonlight down its spine, its
    ribs, its eye red."""
    r = random.Random(seed)
    T = lambda p: (at[0] + p[0] * s, at[1] + p[1] * s)
    arch = r.uniform(-2, 3)
    body = [(-62, -6), (-58, -2), (-44, 1), (-30, 3), (-14, 5), (2, 4), (16, 3), (26, -1), (31, -9), (24, -21 - arch * 0.5),
            (8, -28 - arch), (-8, -27 - arch), (-20, -22), (-30, -18), (-42, -14), (-54, -10)]
    b.poly([T(p) for p in rough(body, 0.2, seed, 1.0)], INK)
    b.poly([T(p) for p in [(-29, -16), (-37, -35), (-25, -33), (-19, -20)]], INK)
    b.poly(ribbon([T((-28, -20)), T((-32, -31))], 2.0 * s, lambda t: v_cut(t, 0.5, 0.6)), BONE)
    # the legs: two reaching forward, two thrusting back, swapped each step
    gait = [((-22, 2), (-40, 12), (-46, 16)), ((-12, 3), (-2, 12), (6, 15)), ((16, 1), (30, 10), (40, 12)), ((22, 0), (10, 11), (4, 15))]
    if (k + seed) % 2:
        gait = [gait[1], gait[0], gait[3], gait[2]]
    for j, (a, m, e) in enumerate(gait):
        b.poly(ribbon([T(a), T(m), T(e)], (6.4 if j < 2 else 7.6) * s, lambda t: 1 - 0.55 * t), INK)
    # the tail, long, swinging
    sw = (-1) ** (k + seed) * 6
    b.poly(ribbon([T((28, -8)), T((56, -14 + sw * 0.4)), T((84, -6 - sw)), T((112, -12 + sw))], 5.0 * s, lambda t: (1 - t) ** 0.7 * 0.9 + 0.1), INK)
    # moonlight down the spine and over the head, two starved ribs, the eye
    b.poly(ribbon([T((-48, -12)), T((-30, -19)), T((-12, -26 - arch)), T((8, -28 - arch)), T((22, -22))], 2.0 * s, lambda t: v_cut(t, 0.3, 0.6), seed=seed + 1), BONE)
    for j in range(2):
        x0 = -4 + j * 10
        b.poly(ribbon(bend(T((x0, -18 - arch * 0.6)), T((x0 + 4, -7)), -2 * s, 6), 0.9 * s, lambda t: v_cut(t, 0.3, 0.7)), BONE)
    b.dot(*T((-43, -9)), max(1.2, 1.9 * s), RED)
    for j in range(3):
        b.poly(ribbon([T((-58, -5 + j)), T((-78, -10 + j * 5))], 0.9 * s, lambda t: (1 - t) ** 0.7), INK)


def horde_places(seed=870):
    """The first ranks: runners down the foot of the slope, big and apart; then the
    next ranks up it, smaller, crowding."""
    r = random.Random(seed)
    out = []
    for k, (x, y, s) in enumerate(((800, 532, 1.35), (912, 506, 1.3), (1012, 468, 1.18), (1104, 522, 1.25), (1162, 424, 1.0))):
        out.append((x + r.uniform(-8, 8), y, s, 870 + k, 'run'))
    for k in range(26):
        u = r.random()
        x = lerp(700, 1180, u ** 0.9)
        y = hill_y(x) + r.uniform(30, 140) * (0.5 + 0.5 * u)
        if y > GROUND - 20:
            continue
        out.append((x, y, lerp(0.95, 0.6, u) * r.uniform(0.9, 1.1), 900 + k, 'small'))
    return out


def horde_drawing(k):
    """The horde at step k: every rat a little further down the slope, so three steps
    make them pour; behind them the dark of the rest, only eyes."""
    o = Block((540, 180, 670, 432), S, CLEAR)
    r = random.Random(860 + k)
    # the dark of the rest, high on the slope and over the crest: humped backs run
    # together, moonlight nicked along a few, the eyes in pairs
    for j in range(140):
        u = r.random()
        x = lerp(760, 1200, u ** 0.7) - k * 5
        y = hill_y(x) + r.uniform(2, 34 + 60 * u)
        s = lerp(0.5, 0.36, u)
        o.poly(poly_pts((x, y), 26 * s, 13 * s, 12, seed=1000 + j, jag=0.15), INK)
        if r.random() < 0.4:
            o.poly(ribbon([(x - 14 * s, y - 9 * s), (x, y - 13 * s), (x + 12 * s, y - 10 * s)], 1.4, lambda t: v_cut(t, 0.5, 0.6)), BONE)
        if r.random() < 0.8:
            o.dot(x - 22 * s, y - 3 * s, max(1.1, 2.2 * s), RED)
            o.dot(x - 19 * s, y - 4.5 * s, max(1.0, 1.8 * s), RED)
    for (x, y, s, sd, kind) in sorted(horde_places(), key=lambda p: p[1]):
        step = 9.0 * s * k
        x2, y2 = x - step * 0.85, y + step * 0.5
        if y2 < hill_y(x2) + 4 * s:
            y2 = hill_y(x2) + 4 * s
        if y2 > GROUND + 40 or x2 < 560:
            continue
        if kind == 'run':
            runner(o, (x2, y2), s, sd, k)
        else:
            small_rat(o, (x2, y2), s, sd)
    # the crest: rats coming over it, black against the sky
    for j in range(9):
        x = 760 + j * 48 + r.uniform(-10, 10)
        small_rat(o, (x, hill_y(x) + 2), lerp(0.7, 0.45, (x - 760) / 430.0), 890 + j)
    return o


# ------------------------------------------------------------------ the crows across the moon
CROWS = [((660, 84), 1.6, 1, 0.12), ((318, 104), 1.25, 3, -0.1), ((506, 66), 0.95, 0, 0.2), ((700, 236), 0.8, 2, 0.05),
         ((250, 250), 0.7, 1, -0.15)]


def crows_drawing(k):
    o = Block((160, 10, 840, 290), S, CLEAR)
    for j, (at, s, ph, turn) in enumerate(CROWS):
        drift = k * 5
        crow_spread(o, (at[0] + drift, at[1] - drift * 0.3), s, [1, 2, 1, 3][(ph + k) % 4], seed=840 + j, turn=turn)
    return o


def overlays():
    out = {}
    for name in RAT_POSES:
        out['p8_' + name] = (lead_drawing(name), None)
    for k in range(3):
        out['p8_horde%d' % k] = (horde_drawing(k), None)
    for k in range(4):
        out['p8_crows%d' % k] = (crows_drawing(k), None)
    return out


RISE = [(0.0, 'lr0'), (0.7, 'lr1'), (1.6, 'lr2'), (2.0, 'lr3'), (2.4, 'lr4')]


def scene(t, reduced=False):
    if reduced:
        return [('p8_crows0', 0, 0, 0), ('p8_horde0', 0, 0, 0), ('p8_lr4', 0, 0, 0)]
    st = int(t * 12)
    out = [('p8_crows%d' % ((st // 3) % 4), 0, 0, 0), ('p8_horde%d' % ((st // 2) % 3), 0, 0, 0)]
    pose = 'lr0'
    for at, name in RISE:
        if t >= at:
            pose = name
    out.append(('p8_' + pose, 0, 0, 0))
    return out
