"""The Nest: the rats' warren under the city in section, cut with the picker's kit.

    python -B nest.py             writes scripts/ui/nest/nest_cuts.gd
    python -B look.py ...         previews (see look.py)

The section is one piece in frame units (FW x 720, the page's height). It is laid
against the right edge of the page with a torn left edge; the words stand on the
black to its left. The earth is the cut wood, hatched grey by the knife; the
hollows are black, their roofs caught with bone. Everything that lives in them is
a piece of its own, placed by SLOTS: an upgrade's ranks are its occupants, dark
shapes waiting until bought.

A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry).
Roles: k ink, b bone, r red, y crown, d the second black, g grey, h a bone ground rim."""
import os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'picker', 'src'))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'menus', 'src'))
from kit import *
import kit
import rats as R_
import things as T_
import deep as D_
import menus as MN

ART = {}


def piece(box, rimmed=False):
    def wrap(f):
        ART[f.__name__] = (box, f, rimmed)
        return f
    return wrap


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def lerp(a, b, t):
    return a + (b - a) * t


# ------------------------------------------------------------------ the section
FW, FH = 960.0, 720.0
STREET = 34.0


def bumpy(pts, seed, amp=3.0, step=14.0):
    """A closed outline through pts with small knife bumps along it."""
    reseed(seed)
    sp = spline(pts, n=8)
    line = LineString(sp + [sp[0]])
    out = []
    s = 0.0
    while s < line.length:
        p = np.array(line.interpolate(s).coords[0])
        q = np.array(line.interpolate(min(line.length, s + .5)).coords[0])
        t = q - p
        t /= max(1e-6, np.linalg.norm(t))
        n = np.array([t[1], -t[0]])
        out.append(tuple(p + n * R.uniform(-amp, amp) * .5))
        s += step * R.uniform(.5, 1.2)
    return poly(out)


# The chambers, drawn by hand.
CHAMBERS = {
    # a vault: the drain comes down into its crown; a mound for the throne on its floor
    'throne': bumpy([(362, 392, 'c'), (360, 336), (370, 282), (392, 236), (424, 200), (460, 178), (484, 172, 'c'), (508, 178), (546, 200), (576, 236), (598, 282),
                     (608, 336), (606, 392, 'c'), (570, 398), (530, 396), (484, 390), (438, 396), (398, 398)], 501),
    # the nursery: a low bowl
    'brood': bumpy([(58, 352), (64, 310), (86, 274), (126, 250), (172, 242), (218, 250), (252, 274), (268, 310), (266, 352, 'c'), (232, 368), (164, 374), (100, 370), (66, 364, 'c')], 502),
    # the larder: tall, its floor running down to the left
    'larder': bumpy([(722, 346, 'c'), (720, 290), (728, 236), (752, 196), (794, 176), (846, 174), (890, 190), (914, 226), (920, 276), (918, 326, 'c'), (874, 332), (800, 340), (750, 344)], 503),
    # the bone heap: a wide low cave
    'heap': bumpy([(64, 682, 'c'), (60, 628), (74, 574), (112, 526), (170, 498), (240, 490), (306, 498), (360, 526), (392, 572), (398, 626), (394, 682, 'c'), (310, 690), (226, 692), (140, 690)], 504),
    # the ossuary: wide, its roof cut into niches
    'ossuary': bumpy([(540, 686, 'c'), (538, 628), (548, 576), (578, 536), (630, 512), (700, 504), (772, 506), (838, 518), (886, 548), (912, 596), (916, 640), (912, 686, 'c'), (820, 692), (720, 694), (624, 692)], 505),
}

# Niches cut up into the ossuary's roof and walls: (x, y top, w, h)
OSS_NICHES = [(580, 508, 46, 58), (644, 468, 50, 66), (712, 458, 52, 70), (782, 466, 50, 64), (848, 496, 46, 58)]
# Hooks and shelves of the larder: pockets in its walls
LARDER_POCKETS = [(726, 234, 30, 44), (888, 240, 30, 42)]

# Tunnels: spline, width.
TUNNELS = [
    ([(488, -20), (486, 40), (485, 120), (484, 180)], 24),          # the drain down from the street
    ([(262, 330), (300, 342), (366, 350)], 26),                   # brood - throne
    ([(600, 270), (660, 262), (726, 256)], 24),                   # throne - larder
    ([(390, 384), (360, 420), (330, 466), (314, 500)], 26),       # throne - heap
    ([(580, 386), (606, 420), (640, 468), (650, 512)], 26),       # throne - ossuary
    ([(392, 636), (460, 646), (544, 638)], 24),                   # heap - ossuary
    # the long gallery over the chambers where the runners race
    ([(98, 290), (110, 200), (170, 128), (280, 96), (420, 90), (560, 92), (700, 100), (790, 128), (830, 178)], 22),
]


def arch(x, y, w, h):
    """A niche: an arched hole w wide, h tall, its top at y."""
    return S((x, y + h, 'c'), (x - 1, y + h * .45), (x + w * .14, y + h * .14), (x + w * .5, y), (x + w * .86, y + h * .14), (x + w + 1, y + h * .45), (x + w, y + h, 'c'))


def tunnel(pts, w, seed):
    reseed(seed)
    t = taper(pts, w, w * .9, n=14, mid=w * 1.1)
    return bumpy(list(t.exterior.coords)[:-1][::3], seed, 2.4, 9.0) if not t.is_empty else t


def hollow_parts():
    caves = U(*CHAMBERS.values(), *[arch(*n) for n in OSS_NICHES], *[arch(*n) for n in LARDER_POCKETS])
    tubes = U(*[tunnel(p, w, 300 + i) for i, (p, w) in enumerate(TUNNELS)])
    return caves, tubes


def torn_edge(x0, seed):
    """The block's left edge, bitten and torn: everything right of it."""
    reseed(seed)
    pts = [(x0, -40)]
    y = -40
    while y < FH + 40:
        y += R.uniform(8, 30)
        if R.random() < .3:
            d = R.uniform(9, 24)
            pts.append((x0 + R.uniform(-2, 3), y - R.uniform(4, 8)))
            pts.append((x0 + d * .6, y - R.uniform(0, 3)))
            pts.append((x0 + d, y + R.uniform(1, 4)))
            pts.append((x0 + R.uniform(-3, 2), y + R.uniform(5, 10)))
            y += 8
        else:
            pts.append((x0 + R.uniform(-6, 5), y))
    pts += [(FW + 40, FH + 40), (FW + 40, -40)]
    return poly(pts)


def noise(x, y, k=0):
    return .5 + .25 * math.sin(x * .031 + y * .017 + k) + .25 * math.sin(x * .011 - y * .043 + 2.1 * k)


def strata(earth, hollow, seed):
    """The earth is the uncut wood: knife lines laid across it, gently bowed and
    dipping, close packed under the street and opening lower down. They stop short
    of every hollow so each lies in a black of its own."""
    reseed(seed)
    out = []
    y = STREET + 10.0
    k = 0
    while y < FH + 10:
        x = -20 + R.uniform(0, 30)
        gap = 4.0 + (y / FH) * 2.2
        while x < FW + 10:
            l = R.uniform(26, 150)
            dip = math.sin(x * .006 + k * .7) * 3.5 + math.sin(x * .021 + k) * 1.2
            n = noise(x, y)
            w = (1.25 + 1.2 * n) * R.uniform(.85, 1.15)
            if R.random() < .9:
                out.append(gouge((x, y + dip), (x + l, y + dip + R.uniform(-2.2, 2.2)), w, R.uniform(-1.6, 1.6)))
            x += l + R.uniform(3, 12)
        y += gap * R.uniform(.8, 1.2)
        k += 1
    lines = U(*out)
    # a black halo round the hollows, ragged
    halo = [hollow.buffer(3.2)]
    reseed(seed + 1)
    for p in polys(hollow):
        ring = p.exterior
        s = 0.0
        while s < ring.length:
            a = ring.interpolate(s)
            if R.random() < .45:
                halo.append(ell(a.x, a.y, R.uniform(4, 8), R.uniform(2.5, 5), R.uniform(-20, 20), 10))
            s += R.uniform(10, 26)
    return lines.intersection(earth).difference(U(*halo))


def stones(earth, seed, n=46):
    """Stones in the soil: black lumps with a bone lid, the hatching parted round them."""
    reseed(seed)
    ink, lids = [], []
    tries = 0
    while len(ink) < n and tries < 2000:
        tries += 1
        x, y = R.uniform(14, FW - 10), R.uniform(70, FH - 10)
        r = R.uniform(3.5, 9.5) * (1.35 if y > 470 else 1)
        st = bumpy([(x - r * 1.5, y), (x - r, y - r * .9), (x + r * .4, y - r), (x + r * 1.5, y - r * .3), (x + r * 1.2, y + r * .7), (x - r * .4, y + r)], int(x * 7 + y), 1.0, 4)
        if not earth.buffer(-6).contains(st) or any(st.distance(o) < 10 for o in ink):
            continue
        ink.append(st)
        lids.append(gouge((x - r * 1.0, y - r * .5), (x + r * 1.1, y - r * .45), r * .34, -r * .25).intersection(st.buffer(-1.2)))
    return U(*ink), U(*lids)


def buried(earth, hollow):
    """Old bones lying in the soil: a skull, long bones, a rib cage. Grey: they are old."""
    out = []
    for name, x, y, s, rot in [('skull', 30, 430, .22, -20), ('bone', 300, 418, .28, 30), ('bone', 690, 404, .24, -50), ('ribs', 470, 430, .26, 80),
                               ('bone', 140, 150, .22, 70), ('skull', 940, 400, .2, 15), ('bone', 470, 712, .26, 10), ('skull', 640, 112, .17, -35)]:
        f = {'skull': T_.skull, 'bone': T_.bone, 'ribs': T_.ribs}[name]
        L = ML(f(), s, s, rot, x - 50, y - 50)
        out.append(L)
    return out


def roots(seed):
    """Roots hanging from the street into the soil and into the hollows."""
    reseed(seed)
    out = []
    for x0 in [56, 118, 196, 262, 380, 420, 560, 600, 690, 760, 870, 930]:
        x = x0 + R.uniform(-10, 10)
        pts = [(x, STREET - 6)]
        y = STREET - 6
        for k in range(R.randint(3, 7)):
            y += R.uniform(16, 32)
            x += R.uniform(-13, 13)
            pts.append((x, y))
        out.append(taper(pts, R.uniform(4.0, 7.0), .5, n=8))
        for j in range(R.randint(1, 3)):
            a = pts[R.randint(1, len(pts) - 2)]
            b = (a[0] + R.uniform(-30, 30), a[1] + R.uniform(14, 40))
            out.append(taper([a, ((a[0] + b[0]) / 2 + R.uniform(-6, 6), (a[1] + b[1]) / 2), b], 2.8, .3, n=6))
    return U(*out)


def cobbles(seed):
    """The street over everything: a course of setts in section, on rubble."""
    reseed(seed)
    stones_, lids = [], []
    x = -30
    while x < FW + 30:
        w = R.uniform(28, 50)
        h = R.uniform(18, 25)
        y0 = 3 + R.uniform(-2, 2)
        st = S((x + 3, y0 + 2, 'c'), (x + w * .5, y0 - 1.5), (x + w - 3, y0 + 1, 'c'), (x + w - 1, y0 + h * .6), (x + w - 4, y0 + h, 'c'), (x + w * .5, y0 + h + 1.5), (x + 4, y0 + h - .5, 'c'), (x + 1, y0 + h * .5))
        stones_.append(st)
        # light on the crown of some, never the same twice
        if R.random() < .7:
            a = R.uniform(.08, .4)
            b = min(.92, a + R.uniform(.25, .6))
            lids.append(gouge((x + w * a, y0 + 3.4 + R.uniform(-.6, .8)), (x + w * b, y0 + 2.6 + R.uniform(-.6, .8)), R.uniform(1.6, 3.4), -1.1))
        if R.random() < .35:
            lids.append(gouge((x + 4, y0 + 6), (x + 5, y0 + h * R.uniform(.45, .8)), R.uniform(1.2, 2.0), -.8))
        x += w + R.uniform(3, 6)
    reseed(seed + 1)
    rub = []
    for i in range(110):
        x, y = R.uniform(-20, FW + 20), R.uniform(28, 40)
        rub.append(ell(x, y, R.uniform(2, 5.5), R.uniform(1.4, 3.0), R.uniform(-40, 40), 7))
    return U(*stones_), U(*lids), U(*rub)


def lip_cuts(hollow, seed):
    """Light caught on the lips of the hollows: long slivers along the roofs that
    taper to nothing, a few on the walls, chips on the floors. Lengths 1:3, gaps 1:4."""
    reseed(seed)
    roofs, chips = [], []
    for p in polys(hollow):
        ring = p.exterior
        L = ring.length
        s = R.uniform(0, 20)
        while s < L:
            l = R.uniform(14, 46)
            a = np.array(ring.interpolate(s).coords[0])
            b = np.array(ring.interpolate(min(L, s + l)).coords[0])
            mid = np.array(ring.interpolate(min(L, s + l * .5)).coords[0])
            d = b - a
            n = np.array([-d[1], d[0]]) / max(1e-6, np.linalg.norm(d))
            if not p.contains(Point(*(mid + n * 3))):
                n = -n
            roof = n[1] > .3
            floor = n[1] < -.5
            if roof and R.random() < .8:
                w = R.uniform(2.2, 4.4) if l > 26 else R.uniform(1.6, 2.6)
                roofs.append(gouge(tuple(a + n * 2.0), tuple(b + n * 2.6), w, R.uniform(-1.2, 1.2) * (1 if n[0] > 0 else -1)))
            elif not floor and R.random() < .35:
                roofs.append(gouge(tuple(a + n * 2.0), tuple(b + n * 2.0), R.uniform(1.2, 2.2), R.uniform(-.8, .8)))
            elif floor and R.random() < .6:
                for k in range(R.randint(2, 5)):
                    t = R.uniform(0, 1)
                    c = a + d * t + n * R.uniform(2, 6)
                    chips.append(gouge(tuple(c), tuple(c + np.array([R.uniform(-7, 7), R.uniform(-2.5, .5)])), R.uniform(1.2, 2.2)))
            s += l + R.uniform(6, 30)
    return U(*roofs).intersection(hollow), U(*chips).intersection(hollow)


@piece([0, 0, FW, FH])
def section():
    caves, tubes = hollow_parts()
    block = torn_edge(0, 400).intersection(P_((-60, -10), (FW + 10, -10), (FW + 10, FH + 10), (-60, FH + 10)))
    hollow = U(caves, tubes).intersection(block.buffer(-10))
    earth = block.difference(hollow)
    st_ink, st_lids = stones(earth.difference(hollow.buffer(12)), 402)
    soil = earth.difference(P_((-60, -10), (FW + 10, -10), (FW + 10, STREET + 6), (-60, STREET + 6)))
    lines = strata(soil.difference(st_ink.buffer(2.5)), hollow, 401)
    bones_ = [L for L in buried(earth, hollow) if not U(*[g for _, g in L]).intersects(hollow.buffer(8))]
    keep_off = U(*[U(*[g for _, g in L]).buffer(2.4) for L in bones_])
    lines = lines.difference(keep_off)
    rts = roots(403).intersection(block).difference(P_((-60, -10), (FW + 10, -10), (FW + 10, STREET - 4), (-60, STREET - 4)))
    lines = lines.difference(rts.buffer(1.8))
    sett, sett_lids, rubble = cobbles(404)
    roofs, chips = lip_cuts(hollow, 405)
    root_cuts = hatch(rts.buffer(-.9), 84, 7, 1.0, 0, None, 0, .6, 408)
    # the bone lip of the tear, broken
    reseed(409)
    lip = []
    ring = block.exterior
    s = 0.0
    while s < ring.length:
        l = R.uniform(10, 34)
        a = np.array(ring.interpolate(s).coords[0])
        b = np.array(ring.interpolate(min(ring.length, s + l)).coords[0])
        if a[0] < 40 and b[0] < 40 and STREET < a[1] < FH and R.random() < .7:
            lip.append(gouge(tuple(a + np.array([2.6, 0])), tuple(b + np.array([2.6, 0])), R.uniform(1.6, 3.0), R.uniform(-.6, .6)))
        s += l + R.uniform(4, 22)
    lip = U(*lip).intersection(block)
    out = [('k', block), ('g', lines), ('g', st_lids)]
    for L in bones_:
        # old bone: grey where it was bone, cut in ink
        out += [('k', U(*[g for _, g in L]).buffer(1.2))] + [('g' if r == 'b' else r, g) for r, g in L if r != 'r']
    out += [('k', rts), ('g', root_cuts),
            ('g', rubble.intersection(block).difference(sett.buffer(1))), ('k', sett.intersection(block)), ('b', sett_lids.intersection(block)),
            ('k', hollow), ('b', roofs), ('g', chips), ('b', lip)]
    return out


# ------------------------------------------------------------------ what lives in it
# Pieces are drawn round (50, 50); SLOTS places that point.
MOT = {}
for _m in (R_, T_, D_):
    MOT.update(_m.MOTIFS)


def mot(name, x=50, y=50, s=1.0, rot=0, fl=False):
    L = MOT[name]()
    if fl:
        L = [(r, flip(g)) for r, g in L]
    return ML(L, s, s, rot, x - 50, y - 50)


def string(x, y0, y1, w=1.4):
    return [('k', taper([(x, y0), (x + .6, (y0 + y1) / 2), (x, y1)], w, w * .8, n=4))]


# borrowed from the title: the Lead Rat, the gallop, the gnawing heads
for _n in ['lead_body', 'lead_body2', 'lead_head', 'lead_head_open', 'climb0', 'climb1', 'climb2', 'climb3']:
    ART[_n] = MN.ART[_n] if _n in MN.ART else MN.BORROWED[_n]

BOX = [-30, -30, 160, 160]


@piece(BOX)
def throne():
    """A seat of skulls and long bones, its back a fence of bones on the left."""
    reseed(910)
    mound = S((0, 100, 'c'), (4, 80), (14, 66), (30, 58), (54, 56), (76, 60), (92, 72), (100, 100, 'c'))
    staves = [(10, -4, 0), (22, -2, 10), (34, 0, 4)]
    back = U(*[taper([(x, 62), (x + d, 30 - h), (x + d * 1.6, 8 - h)], 9, 6) for x, d, h in staves])
    out = [('k', U(mound, back))]
    out += [('b', U(*[gouge((x, 60), (x + d * 1.5, 12 - h), 2.2, 1) for x, d, h in staves]))]
    for nm, x, y, s, rot in [('bone', 64, 66, .42, 10), ('bone', 26, 76, .4, -30), ('skull', 18, 84, .28, -14), ('skull', 46, 86, .3, 4),
                             ('skull', 76, 84, .28, 12), ('skull', 60, 70, .24, 0), ('bone', 50, 96, .5, 80), ('skull', 22, 4, .3, -8)]:
        out += mot(nm, x, y, s, rot)
    return out


def sleeper_layers(breath):
    reseed(901)
    b = breath * 2.0
    pts = spline([(92, 72, 'c'), (86, 62), (78, 55 - b * .3), (64, 47 - b * .7), (48, 43 - b), (32, 45 - b * .8), (18, 53 - b * .4), (10, 65), (12, 77), (24, 83), (44, 85), (64, 84), (82, 81)])
    body = furred(pts, 3.0, 3.4, .8, [(.22, .78)])
    ear = S((68, 56), (61, 48), (62, 40), (70, 38), (77, 44), (76, 52))
    tail = taper([(14, 76), (16, 88), (36, 94), (62, 94), (84, 88), (96, 80)], 6.0, .8)
    pw = R_.paw(84, 84, .7, 10)
    ink = U(body, tail, pw)
    lt = lambda x, y: clip((64 - y) / 18) * (1 if x < 80 else .3)
    cuts = fur(body, lambda x, y: 172 + (y - 60) * .5, lt, 5.0, 9, 1.8, 2.4, 7)
    cuts = cuts.difference(ear.buffer(1.8)).difference(ell(86, 66, 8, 6))
    eye = gouge((79, 61.5), (85, 62.5), 1.3, .8)
    tc = U(*[gouge((20 + 9 * i, 90.5), (24 + 9 * i, 91.5), .9) for i in range(7)])
    nose = G((90, 70, 94, 73, 1.2))
    return [('k', ink), ('b', U(cuts, eye, tc, nose)), ('k', ear), ('b', ear.buffer(-2.2).difference(G((68, 54, 64, 44, 2.4, 1))))]


@piece(BOX, True)
def sleep0():
    return sleeper_layers(0)


@piece(BOX, True)
def sleep1():
    return sleeper_layers(1)


@piece(BOX, True)
def pelt():
    return mot('pelt') + [('k', ell(50, 6, 4)), ('b', ell(49, 5, 1.4))]


@piece(BOX, True)
def guard():
    return mot('rat_rear')


def gnawer(t):
    return mot('rat_rear') + mot('bone', 84, 34 + 2 * t, .34, -30 + 14 * t)


@piece(BOX, True)
def chew0():
    return gnawer(0)


@piece(BOX, True)
def chew1():
    return gnawer(1)


@piece(BOX, True)
def young():
    return mot('rat_run')


@piece(BOX, True)
def pups():
    return mot('pup', 30, 62, .62, -6) + mot('pup', 70, 60, .66, 8, True) + mot('pup', 50, 72, .7, 0)


@piece(BOX, True)
def scarred():
    L = mot('rat_rear')
    return L + [('k', G((34, 40, 52, 56, 2.6, 1.2), (44, 68, 58, 74, 2.2, -1))), ('b', G((34, 40, 52, 56, 1.2, 1.2), (44, 68, 58, 74, 1.0, -1)))]


@piece(BOX, True)
def feeder():
    return mot('rat_run', rot=-22)


@piece(BOX, True)
def carcass():
    return mot('corpse', s=1.0)


@piece(BOX, True)
def body():
    return mot('bundle', rot=90, s=.9)


@piece(BOX, True)
def hung_scrap():
    return string(50, -20, 38) + mot('scrap', 50, 60, .7, -8)


@piece(BOX, True)
def bubo():
    return mot('bubo')


@piece(BOX, True)
def charm():
    return string(50, -30, 22) + mot('pilgrim', 50, 56, .66)


@piece(BOX, True)
def stake():
    return [('k', taper([(50, 120), (50, 60)], 6, 4.4))] + [('b', G((49, 116, 49, 70, 1.4)))] + mot('skull', 50, 44, .5)


@piece(BOX, True)
def flybone():
    """A bone in flight from the heap, and the mark beside the Bones held."""
    return mot('bone')


def leaf_layers(seed, torn=0.0, burn=-1):
    reseed(seed)
    w, h = 44, 66
    pts = []
    for i in range(9):
        pts.append((28 + w * i / 8 + R.uniform(-1, 1), 17 + R.uniform(-1.6, 1.6)))
    for i in range(1, 13):
        pts.append((28 + w + R.uniform(-1.6, 1.6), 17 + h * i / 12))
    for i in range(1, 9):
        pts.append((28 + w - w * i / 8 + R.uniform(-1, 1), 17 + h + R.uniform(-1.6, 1.6)))
    for i in range(1, 12):
        pts.append((28 + R.uniform(-1.6, 1.6), 17 + h - h * i / 12))
    card = poly(pts)
    win = card.buffer(-6, join_style=2)
    marks = G((40, 40, 48, 64, 2.2, 1), (47, 38, 55, 62, 2.4, 1), (54, 38, 62, 60, 2.2, 1))
    L = [('k', card.buffer(1.4)), ('b', card), ('k', win), ('r', marks)]
    if torn:
        cut = poly([(0, 0), (100, 0), (100, 44), (76, 48), (66, 42), (56, 52), (46, 46), (36, 54), (24, 50), (0, 52)])
        top = [(r, M(g.intersection(cut), rot=-torn * 14, o=(30, 50), dx=-torn * 4, dy=-torn * 6)) for r, g in L]
        bot = [(r, M(g.difference(cut), rot=torn * 10, o=(70, 50), dx=torn * 3, dy=torn * 4)) for r, g in L]
        L = top + bot
    if burn >= 0:
        reseed(seed + 7 + burn)
        line = 58 + R.uniform(-2, 2)
        char = poly([(x, line + R.uniform(-5, 5)) for x in range(20, 84, 6)] + [(84, 110), (20, 110)])
        L = [(r, g.difference(char)) for r, g in L]
        flames = []
        for x in range(30, 74, 8):
            hh = R.uniform(10, 22)
            flames.append(S((x - 4, line + 4, 'c'), (x - 3, line - hh * .5), (x + R.uniform(-2, 2), line - hh, 'c'), (x + 3, line - hh * .4), (x + 4, line + 4, 'c')))
        L += [('k', U(*flames).buffer(1.4)), ('r', U(*flames))]
    return L


@piece(BOX, True)
def leaf():
    return leaf_layers(930)


@piece(BOX, True)
def leaf_torn():
    return leaf_layers(930, 1.0) + [('k', ell(30, 22, 3)), ('b', ell(29.5, 21.5, 1))]


@piece(BOX, True)
def burn0():
    return leaf_layers(931, 0, 0)


@piece(BOX, True)
def burn1():
    return leaf_layers(931, 0, 1)


@piece(BOX, True)
def candle0():
    return mot('candle')


@piece(BOX, True)
def candle1():
    return mot('candle', fl=True)


def hauler(i):
    return MN.climber(i) + mot('bone', 100, 60, .3, -6)


for _i in range(4):
    def _mk(i=_i):
        return hauler(i)
    _mk.__name__ = 'haul%d' % _i
    piece(BOX, True)(_mk)


# The emblems of what the Ossuary opens, as the picker cuts them.
EMBLEMS = {
    'trail': [('footprints', 50, 50, .96)],
    'milk': [('pup', 50, 34, .74), ('incisors', 50, 76, .42)],
    'chain': [('fork', 50, 50, .98)],
    'cloud': [('house', 50, 62, .74), ('cloud', 50, 24, .8)],
    'choice': [('hand4', 50, 50, .86)],
    'magnet': [('lure', 48, 50, .96)],
    'pox': [('sores', 50, 50, .9)],
    'deep': [('tentacle', 52, 36, .86), ('tentacle', 22, 48, .46, -14, True), ('wellhead', 50, 78, .62)],
    'press': [('speed', 22, 30, .5), ('rat_run', 46, 22, .5), ('rat_run', 58, 50, .62), ('rat_run', 46, 80, .5)],
    'foundry': [('bell', 50, 46, 1.0), ('bundle', 8, 92, .4, 140), ('bundle', 50, 94, .42, 90), ('bundle', 92, 92, .4, 40)],
    'clock': [('ring', 50, 50, 1.24), ('bone', 50, 32, .52, -45), ('bone', 64, 58, .44, 75), ('shroud', 50, 1, .28), ('shroud', 103, 50, .28), ('shroud', 50, 98, .28), ('shroud', -3, 50, .28)],
    'ship': [('ship', 50, 54, .94), ('rat_top', -6, 96, .3, 80), ('rat_top', 106, 96, .3, -80), ('bundle', 10, 12, .28, -40), ('bundle', 92, 12, .28, 30)],
    'gift': [('tithe', 50, 50, 1.0)],
}


def emblem(key):
    out = []
    for e in EMBLEMS[key]:
        n, x, y, s = e[:4]
        rot = e[4] if len(e) > 4 else 0
        fl = e[5] if len(e) > 5 else False
        out += mot(n, x, y, s, -rot, fl)
    return out


for _k in EMBLEMS:
    def _mk(k=_k):
        return emblem(k)
    _mk.__name__ = 'e_' + _k
    piece(BOX, True)(_mk)


# The wallet: a heap of bones that grows with the Bones held. Its foot's middle at (50, 100).
HEAP_STAGES = [0, 1, 8, 25, 60, 150, 400, 1000, 2500]
HEAP_FRAC = [0, .04, .1, .2, .32, .46, .62, .8, 1.0]
HEAP_W, HEAP_H = 290.0, 140.0


def heap_items():
    reseed(950)
    items = []
    for i in range(260):
        u = R.uniform(-1, 1) * R.uniform(.55, 1)
        top = (1 - u * u) ** .8
        v = R.uniform(0, 1) ** .7
        x = 50 + u * HEAP_W * .5
        y = 100 - v * top * HEAP_H
        lev = math.hypot(u, 1.25 * (100 - y) / HEAP_H)   # the heap grows as a dome
        nm = 'skull' if R.random() < .14 else ('ribs' if R.random() < .06 else 'bone')
        s = R.uniform(.18, .3) if nm == 'bone' else R.uniform(.16, .22)
        items.append((lev, nm, x, y, s, R.uniform(0, 180) if nm == 'bone' else R.uniform(-30, 30)))
    items.sort(key=lambda t: t[0])
    return items


def heap_layers(stage, body_only=False):
    """body_only: the heap's black body at this stage. Otherwise the bones and skulls
    this stage adds to the last: the page lays body<i>, then heap1 .. heap<i>."""
    items = heap_items()
    n0 = int(len(items) * HEAP_FRAC[stage - 1])
    n1 = int(len(items) * HEAP_FRAC[stage])
    keep = items[:n1] if body_only else items[n0:n1]
    keep.sort(key=lambda t: t[3])     # back to front: high first
    things_ = []
    for _, nm, x, y, s, rot in keep:
        things_ += mot(nm, x, y, s, rot)
    if not body_only:
        return things_
    # the heap's body: everything in it, closed up, on a foot as wide as it
    allg = U(*[g for _, g in things_])
    x0, y0, x1, y1 = allg.bounds
    foot = S((x0 - 4, 102, 'c'), (x0 + (x1 - x0) * .2, y0 + (100 - y0) * .45), (50, y0 + 6), (x1 - (x1 - x0) * .2, y0 + (100 - y0) * .45), (x1 + 4, 102, 'c'))
    return [('k', U(allg.buffer(5).buffer(-3), foot.intersection(allg.buffer(14))))]


for _i in range(1, 9):
    def _mk(i=_i):
        return heap_layers(i)
    _mk.__name__ = 'heap%d' % _i
    piece([-110, -60, 320, 170])(_mk)

    def _mb(i=_i):
        return heap_layers(i, True)
    _mb.__name__ = 'body%d' % _i
    piece([-110, -60, 320, 170], True)(_mb)


# ------------------------------------------------------------------ where they live
# A frame set: the drawings an occupant steps through at 12 fps, held this many steps each.
FRAMES = {
    'lead': (['lead_body', 'lead_body2'], 9),
    'sleep': (['sleep0', 'sleep1'], 10),
    'chew': (['chew0', 'chew1'], 2),
    'run': (['climb0', 'climb1', 'climb2', 'climb3'], 1),
    'haul': (['haul0', 'haul1', 'haul2', 'haul3'], 2),
    'candle': (['candle0', 'candle1'], 3),
    'burn': (['burn0', 'burn1'], 2),
}
# Paths runners follow, in frame units.
PATHS = {
    'gallery': [(98, 290), (110, 200), (170, 128), (280, 96), (420, 90), (560, 92), (700, 100), (790, 128), (830, 178)],
    'drain': [(484, 176), (485, 120), (486, 40), (488, -30)],
    'heapL': [(96, 680), (150, 640), (206, 598)],
    'heapR': [(364, 680), (310, 636), (258, 600)],
}

_bounds = {}


def lowest(name):
    """How far below its middle a piece reaches, unscaled."""
    if name not in _bounds:
        box, f, _ = ART[name]
        _bounds[name] = unary_union([g for _, g in f()]).bounds
    return _bounds[name][3] - 50


def floor_at(ch, x):
    p = CHAMBERS[ch]
    seg = LineString([(x, -100), (x, FH + 100)]).intersection(p)
    return seg.bounds[3] if not seg.is_empty else FH


def sit(name, ch, x, s, rot=0, fl=False, sink=2.0, lift=0.0):
    frame = FRAMES[name][0][0] if name in FRAMES else name
    return [name, x, floor_at(ch, x) + sink - lowest(frame) * s - lift, s, rot, fl]


def at(name, x, y, s, rot=0, fl=False):
    return [name, x, y, s, rot, fl]


def along(path, t):
    """The point and heading t of the way along a path."""
    line = LineString(spline(PATHS[path], closed=False, n=12))
    p = line.interpolate(t * line.length)
    q = line.interpolate(min(line.length, t * line.length + 2))
    return p.x, p.y, math.degrees(math.atan2(q.y - p.y, q.x - p.x))


def runner(path, t, s, rank):
    x, y, a = along(path, t)
    fl = abs(a) > 90
    return ['run', x, y, s, a - 180 if fl else a, fl, rank, path, t]


def _lead():
    s = .8
    th = sit('throne', 'throne', 470, 1.4)
    seat = (th[1] + 6 * 1.4, th[2] + 6 * 1.4)
    body = at('lead', seat[0] - 2 * s, seat[1] - 70 * s, s)
    neck = (body[1] + 12 * s, body[2] - 24 * s)
    hs = s * .82
    head = at('lead_head', neck[0] + 40 * hs, neck[1] - 12 * hs, hs)
    return th, body, head


_th, _lb, _lh = _lead()

# [upgrade id, chamber, items]; an item is [name, x, y, scale, rot, flip, rank (-1 always there), path, phase]
SLOTS = [
    ['base', 'throne', [_th + [-1], _lb + [-1], _lh + [-1]]],
    ['health', 'throne', [at('pelt', 392, 258, .4, -8) + [0], at('pelt', 578, 258, .4, 8) + [1], at('pelt', 386, 318, .36, -4) + [2]]],
    ['speed', 'throne', [runner('gallery', .28, .36, 0), runner('gallery', .5, .36, 1), runner('gallery', .72, .36, 2)]],
    ['bite', 'throne', [sit('chew', 'throne', 556, .46) + [0], sit('chew', 'throne', 400, .44, fl=True) + [1], sit('chew', 'throne', 590, .4) + [2]]],
    ['quiet', 'throne', [sit('sleep', 'throne', 378, .42) + [0], sit('sleep', 'throne', 524, .4, fl=True, sink=6) + [1], sit('sleep', 'throne', 440, .38, sink=8) + [2]]],
    ['move', 'throne', [runner('drain', .22, .36, 0), runner('drain', .52, .36, 1), runner('drain', .82, .36, 2)]],

    ['hide', 'brood', [sit('scarred', 'brood', 88, .62) + [0]]],
    ['start', 'brood', [sit('guard', 'brood', 132, .5) + [0], sit('guard', 'brood', 240, .5, fl=True) + [1], sit('guard', 'brood', 212, .46, fl=True, lift=4) + [2]]],
    ['litter', 'brood', [sit('pups', 'brood', 168, .46, sink=4) + [0], sit('pups', 'brood', 196, .42, fl=True, sink=6) + [1], sit('pups', 'brood', 180, .4, lift=16) + [2]]],
    ['growth', 'brood', [at('young', 294, 330, .38, 10) + [0], at('young', 336, 340, .36, 6) + [1], at('young', 254, 336, .36, 14) + [2]]],

    ['larder_base', 'larder', [sit('carcass', 'larder', 822, 1.2, sink=8) + [-1]]],
    ['feed', 'larder', [sit('feeder', 'larder', 764, .46, sink=4) + [0], sit('feeder', 'larder', 884, .46, fl=True, sink=4) + [1], sit('feeder', 'larder', 812, .42, lift=26) + [2]]],
    ['pups_feed', 'larder', [sit('pups', 'larder', 846, .38, sink=8) + [0]]],
    ['stores', 'larder', [at('body', 741, 258, .4) + [0], at('body', 903, 262, .4) + [1]]],
    ['reach', 'larder', [at('hung_scrap', 778, 208, .38) + [0], at('hung_scrap', 826, 200, .38, 6) + [1], at('hung_scrap', 872, 210, .38, -4) + [2]]],
    ['blight', 'larder', [at('bubo', 742, 306, .28) + [0], at('bubo', 904, 304, .28) + [1], at('bubo', 826, 252, .28) + [2]]],

    ['heap', 'heap', [sit('body8', 'heap', 228, .9) + [-1]]],
    ['bones', 'heap', [at('haul', 150, 640, .38, -24) + [0, 'heapL', .3], at('haul', 310, 636, .38, 24, True) + [1, 'heapR', .3], at('haul', 120, 662, .36, -24) + [2, 'heapL', .7]]],
    ['reroll', 'heap', [at('leaf_torn', 92, 566, .42, -8) + [0], at('leaf_torn', 118, 522, .38, 6) + [1], at('leaf_torn', 84, 618, .38, -2) + [2]]],
    ['banish', 'heap', [at('burn', 368, 566, .42, 6) + [0], at('burn', 340, 524, .38, -4) + [1], at('burn', 380, 616, .38, 3) + [2]]],
    ['luck', 'heap', [at('charm', 180, 528, .36) + [0], at('charm', 230, 516, .36) + [1], at('charm', 280, 528, .36) + [2]]],
    ['drop', 'heap', [sit('stake', 'heap', 82, .5) + [0], sit('stake', 'heap', 378, .5) + [1], sit('stake', 'heap', 354, .44) + [2]]],

    ['weapons', 'ossuary', [at('e_pox', 669, 506, .5) + [0], at('e_deep', 738, 500, .52) + [1], at('e_press', 807, 504, .5) + [2]]],
    ['forms', 'ossuary', [sit('e_foundry', 'ossuary', 620, .62) + [0], sit('e_clock', 'ossuary', 734, .56, lift=8) + [1], sit('e_ship', 'ossuary', 848, .62) + [2]]],
    ['unlock', 'ossuary', [at('e_trail', 570, 604, .36) + [0], at('e_milk', 892, 604, .36) + [0], at('e_chain', 574, 652, .36) + [1], at('e_cloud', 888, 652, .36) + [1],
                           at('e_choice', 603, 540, .34) + [2], at('e_magnet', 871, 530, .34) + [2]]],
    ['gift', 'ossuary', [sit('e_gift', 'ossuary', 790, .4, lift=64) + [0]]],
]


# ------------------------------------------------------------------ export
def build(name):
    box, f, rimmed = ART[name]
    layers = f()
    out = []
    if rimmed:
        out.append(('h', rim([(0, unary_union([g for _, g in layers]).buffer(-.95).buffer(.95))], 1.7).simplify(.3)))
    for r, g in layers:
        out.append((r, knife(g, .12, .16) if r != 'h' else g))
    return box, out


def export():
    dest = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'nest', 'nest_cuts.gd'))
    L = ['## Generated by docs/work/modes/endless/playtest4/nest/src/nest.py: the Nest\'s cut',
         '## pieces as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, y crown, d dark, g grey, h the bone rim under a small thing.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    L.append('')
    L.append('## The frame: %g x %g units, laid against the page\'s right edge.' % (FW, FH))
    L.append('const FW := %.1f' % FW)
    L.append('## Wallet stages: the heap drawing heap<i> once Bones reach HEAP_STAGES[i].')
    L.append('const HEAP_STAGES := [%s]' % ', '.join(str(v) for v in HEAP_STAGES))
    L.append('## Frame sets: [drawings, steps each is held at 12 fps].')
    L.append('const FRAMES := {')
    for k, (names, hold) in FRAMES.items():
        L.append('\t"%s": [[%s], %d],' % (k, ', '.join('"%s"' % n for n in names), hold))
    L.append('}')
    L.append('## Paths the runners follow, in frame units: x, y, x, y ...')
    L.append('const PATHS := {')
    for k, pts in PATHS.items():
        sp = spline(pts, closed=False, n=12)
        L.append('\t"%s": [%s],' % (k, ', '.join('%.1f, %.1f' % (x, y) for x, y in sp)))
    L.append('}')
    L.append('## [upgrade id or a base, chamber, items]; an item is [piece or frame set, x, y, scale,')
    L.append('## degrees, flipped, rank (-1: always there), path, phase].')
    L.append('const SLOTS := [')
    for uid, ch, items in SLOTS:
        its = []
        for it in items:
            it = list(it) + ['', 0.0][len(it) - 7:] if len(it) < 9 else list(it)
            its.append('["%s", %.1f, %.1f, %.3f, %.1f, %s, %d, "%s", %.2f]' % (it[0], it[1], it[2], it[3], it[4], 'true' if it[5] else 'false', it[6], it[7], it[8]))
        L.append('\t["%s", "%s", [%s]],' % (uid, ch, ', '.join(its)))
    L.append(']')
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


if __name__ == '__main__':
    export()
