"""The title and the ESC menu, cut with the picker's kit (picker/src/kit.py).

    python -B menus.py            writes scripts/ui/menus/menu_cuts.gd
    python -B look.py ...         previews (see look.py)

A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry) in
order. Roles: k ink, b bone, r red, y the crown's yellow, d the second black, g grey.
Small rats get a bone ground rim 'h' under them, as the picker's stamps do."""
import os, re, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '..', 'picker', 'src'))
from kit import *
import kit
import rats as picker_rats
import head as health
import lead
import swarm

ART = {}


def piece(box, rimmed=False):
    def wrap(f):
        ART[f.__name__] = (box, f, rimmed)
        return f
    return wrap


def recolour(layers, old, new, pick):
    """The layers with those `pick` says yes to given role `new` instead of `old`."""
    return [((new if r == old and pick(i, g) else r), g) for i, (r, g) in enumerate(layers)]


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


# ------------------------------------------------------------------ the pile
def paw(x, y, s=1.0, rot=0, n=4):
    return picker_rats.paw(x, y, s, rot, n)


LEGS = [
    # reach: hind thrown back, fore thrown forward (the picker's own running rat)
    [([(26, 58), (18, 70), (9, 80), (2, 82)], 14, 3.4, (2, 82, .8, 165)),
     ([(38, 62), (30, 74), (24, 82)], 9, 3, (23, 82, .7, 160)),
     ([(72, 60), (80, 72), (90, 76)], 8, 3, (90, 76, .8, 8)),
     ([(64, 62), (66, 76), (72, 82)], 7, 3, (73, 83, .7, 25))],
    # land: fore planted, hind swinging in
    [([(26, 58), (24, 70), (22, 80)], 13, 3.4, (22, 81, .8, 175)),
     ([(38, 62), (40, 74), (44, 81)], 9, 3, (45, 82, .7, 15)),
     ([(70, 60), (72, 72), (70, 82)], 8, 3, (71, 83, .8, 10)),
     ([(62, 62), (60, 74), (56, 82)], 7, 3, (57, 83, .7, 170))],
    # gather: all four under the belly, the back up
    [([(28, 58), (38, 70), (50, 78)], 13, 3.4, (51, 79, .8, 10)),
     ([(38, 62), (46, 72), (58, 78)], 9, 3, (58, 79, .7, 5)),
     ([(70, 60), (62, 72), (54, 78)], 8, 3, (54, 79, .8, 175)),
     ([(62, 62), (56, 72), (48, 76)], 7, 3, (48, 77, .7, 170))],
    # push: hind driving, fore tucked up to the chest
    [([(26, 58), (16, 68), (6, 74), (0, 74)], 14, 3.4, (0, 74, .8, 175)),
     ([(38, 62), (28, 72), (20, 76)], 9, 3, (19, 76, .7, 170)),
     ([(72, 60), (80, 64), (86, 70)], 8, 3, (86, 71, .8, 55)),
     ([(64, 62), (70, 70), (76, 74)], 7, 3, (77, 75, .7, 40))],
]
ARCH = [0.0, -1.5, -5.0, -2.0]
TAIL = [[(18, 50), (7, 47), (-1, 54), (-6, 66), (2, 74)],
        [(18, 50), (6, 50), (-2, 58), (-4, 70), (6, 76)],
        [(18, 50), (8, 54), (2, 64), (4, 76), (14, 80)],
        [(18, 50), (6, 44), (-4, 46), (-12, 54), (-10, 64)]]


def climber(phase):
    """A rat scrambling up the heap, facing +x: one of four drawings of a gallop."""
    reseed(11)
    a = ARCH[phase]
    top = lambda x, y: (x, y + a * clip((55 - y) / 25) * (1 - abs(x - 50) / 50))
    pts = spline([top(94, 56) + ('c',), top(87, 49), top(80, 45), top(71, 40), top(60, 33), top(45, 28), top(29, 31), top(17, 42), (13, 54), (17, 64), (30, 69), (46, 70), (60, 69), (72, 67), (82, 64), (90, 61)])
    body = furred(pts, 3.0, 3.4, .9, [(.2, .56)])
    ey = a * 0.6
    ear = S((76, 47 + ey), (70, 42 + ey), (68, 35 + ey), (72, 30 + ey), (78, 33 + ey), (81, 40 + ey), (80, 46 + ey))
    tail = taper(TAIL[phase], 5.2, .6)
    legs = [U(taper(l[0], l[1], l[2]), paw(*l[3])) for l in LEGS[phase]]
    ink = U(body, tail, *legs)
    lt = lambda x, y: clip((54 + a - y) / 20) * (1 if x < 74 else 0)
    cuts = fur(body, lambda x, y: 168 + (50 - x) * .5 - (y - 48) * .6, lt, 5.0, 9.5, 1.8, 2.4, 4 + phase)
    cuts = cuts.difference(ear.buffer(1.6))
    haunch = gouge((34, 44 + a * .5), (27, 66), 2.2, 6)
    eye = ell(86, 52.2, 1.7, 1.5)
    b = U(cuts.difference(G((34, 44, 27, 66, 6, 6))), haunch, eye, G((94.5, 57.5, 89, 59.5, 1.2)))
    er = ear.buffer(-2.4)
    wh = G((90, 58, 99, 50, .9, 1), (90, 59, 101, 57, .9, .8), (89, 60, 99, 64, .9, -1))
    return [('k', ink), ('b', b), ('k', ear), ('b', er.difference(G((77, 46 + ey, 73.5, 34 + ey, 2.6, -1)))), ('k', wh)]


for _i in range(4):
    def _make(i=_i):
        return climber(i)
    _make.__name__ = 'climb%d' % _i
    piece([-15, -15, 130, 130], True)(_make)


@piece([-15, -15, 130, 130], True)
def peer():
    """Up on its haunches to look: the picker's rearing rat, its eye opened red."""
    L = picker_rats.rat_rear(True)
    L = L[:-1] + [('k', ell(68.5, 13.5, 3.4)), ('r', ell(68.5, 13.5, 2.6, 2.2, -20)), ('k', ell(69.2, 13.4, .7, 1.6))]
    return L


@piece([-15, -15, 130, 130], True)
def snarl():
    """A head turned to the page, mouth open, its eye red."""
    L = picker_rats.rat_head()
    out = []
    for r, g in L:
        out.append((r, g))
    # The last two layers are the eye's white and its pupil.
    out[-2] = ('r', out[-2][1])
    out[-1] = ('k', ell(57.8, 45.2, 1.3, 2.6, 10))
    return out


@piece([-15, -15, 130, 130], True)
def glare():
    """Face on, both eyes open and red."""
    L = picker_rats.rat_face()
    out = list(L)
    for i, (r, g) in enumerate(out):
        if i == 6:      # the eyes
            out[i] = ('r', g)
        if i == 7:      # their pupils: slits
            out[i] = ('k', U(ell(66.5, 45.4, 1.1, 3.0, 20), flip(ell(66.5, 45.4, 1.1, 3.0, 20))))
    return out


def eyes(open_):
    reseed(70)
    out = []
    lids = []
    for cx, flipx in [(38, False), (62, True)]:
        if open_:
            e = S((cx - 8, 51, 'c'), (cx - 3, 46.5), (cx + 4, 46), (cx + 8, 49.5, 'c'), (cx + 3, 53.5), (cx - 3, 54))
        else:
            e = S((cx - 8, 51.5, 'c'), (cx - 2, 49.6), (cx + 5, 49.4), (cx + 8, 50.5, 'c'), (cx + 2, 52.2), (cx - 3, 52.6))
        if flipx:
            e = flip(e, cx)
        lids.append(e)
    eye = U(*lids)
    pupil = U(ell(36.8, 50.2, .9, 2.6 if open_ else 1.0), ell(63.2, 50.2, .9, 2.6 if open_ else 1.0))
    brow = G((26, 44, 37, 42.5, 1.6, -1), (74, 44, 63, 42.5, 1.6, 1), (46, 58, 50, 64, 1.2), (54, 58, 50, 64, 1.2))
    face = U(ell(50, 52, 24, 13), eye.buffer(3.2))
    return [('k', face), ('d', brow), ('k', eye.buffer(1.4)), ('r', eye), ('k', pupil)]


@piece([-15, -15, 130, 130])
def eyes_open():
    return eyes(True)


@piece([-15, -15, 130, 130])
def eyes_half():
    return eyes(False)


# ------------------------------------------------------------------ the Lead Rat
# One print a drawing (lead.py): the HUD health mark's head on his body, joined through
# the neck, crowned, one rim round the whole. The title draws one of these at his feet.
crown_at = lead.crown_at
LEAD_NECK = lead.NECK     # where the neck lies on the body
LEAD_FEET = lead.FEET
# The head's turn toward each menu word (title_page.gd's HEAD_TURNS, drawn mirrored).
LEAD_TURNS = [-6.0, -11.0, -16.0, -21.0]
LEAD_REST = dict(open_=52.0)
LEAD_HISS = dict(open_=66.0, nod=-4.0, eye='eye_narrow', whisk='whisk1')
LEAD_BOX = [-96, -40, 242, 182]


def lead_drawing(turn, breath=0.0, hiss=False):
    return lead.figure(breath, 0.0, LEAD_HISS if hiss else LEAD_REST, -turn, crown=True)


for _t, _turn in enumerate(LEAD_TURNS):
    for _sfx, _b, _h in [('', 0.0, False), ('b', 1.0, False), ('h', 0.0, True)]:
        def _mkl(tt=_turn, bb=_b, hh=_h):
            return lead_drawing(tt, bb, hh)
        _mkl.__name__ = 'lead_%d%s' % (_t, _sfx)
        piece(LEAD_BOX, True)(_mkl)


# The Nest (playtest4/nest/src/nest.py) still borrows the first title rat, a head pinned
# on a body: kept here for it, not printed into menu_cuts.gd.
BORROWED = {}


def nest_head_layers(mouth):
    """The first title head (playtest 4): the Nest's."""
    reseed(81)
    jaw = 10.0 * mouth
    up = [(-6, 44), (4, 34), (18, 27), (34, 25), (48, 28), (62, 35), (76, 43), (88, 49), (95, 53, 'c'), (92, 58), (84, 60), (74, 60), (64, 61)]
    low = [(56, 66 + jaw * .4), (66, 70 + jaw), (76, 73 + jaw * 1.5), (82, 76 + jaw * 1.9, 'c'), (74, 80 + jaw * 1.6), (60, 80 + jaw), (44, 84), (28, 90), (10, 94), (-6, 90)]
    head = furred(spline(up + low), 3.4, 3.6, .9, [(.0, .14), (.74, 1)])
    ear = S((26, 34), (16, 24), (15, 11), (24, 3), (36, 5), (42, 16), (40, 28), (33, 34))
    ear = ear.difference(ell(15, 15, 3.6, 2.6))
    er = S((26, 29), (20, 22), (20, 13), (26, 8), (34, 10), (36, 19), (33, 27)).difference(ell(15, 15, 5, 4))
    eye = S((48, 42, 'c'), (53, 37.5), (59, 38.5), (62, 42, 'c'), (55, 44))
    inc = P_((87, 58.5), (84.6, 71 + jaw * .3), (81.4, 69.5 + jaw * .3), (80.6, 59))
    inc2 = P_((79, 79 + jaw * 1.7), (82.5, 70 + jaw * 1.6), (79.6, 69 + jaw * 1.6), (73, 77 + jaw * 1.7))
    lt = lambda x, y: clip((48 - y) / 22) * (1 if x < 80 else .3)
    cuts = fur(head, lambda x, y: 186 + (36 - y) * .6, lt, 5.0, 10, 1.8, 2.6, 8)
    keep = U(eye.buffer(3), ear.buffer(1.8), ell(86, 54, 9, 6))
    cuts = cuts.difference(keep)
    brow = G((44, 36, 60, 34, 2.0, -1.6), (60, 47, 70, 50, 1.4, .6))
    lips = G((92, 52, 86, 55, 1.4), (80, 47, 70, 49, 1.3, .8))
    wh = G((84, 54, 112, 42, 1.2, 2), (84, 55, 116, 54, 1.2, 1), (83, 56, 110, 66, 1.2, -2), (80, 54, 104, 32, 1.1, 2))
    L = [('k', U(head, wh)), ('b', U(cuts, brow, lips))]
    if mouth > 0.05:
        gape = S((60, 62.5), (74, 61.5), (85, 61, 'c'), (81, 70 + jaw * 1.1, 'c'), (66, 70 + jaw * .7), (58, 66))
        L.append(('r', gape))
        L.append(('k', G((62, 66 + jaw * .5, 76, 66 + jaw * .8, 1.5, .5))))
    else:
        L.append(('k', G((60, 63, 84, 62, 1.6, -.6))))
    teeth = U(inc, inc2) if mouth > 0.05 else inc
    L += [('k', teeth.buffer(1.4, join_style=2)), ('b', teeth), ('k', ear), ('b', er),
          ('k', hatch(er, 70, 3.2, 1.6, 0, lambda x, y: 1 if x > 26 else 0)),
          ('k', eye.buffer(1.3)), ('r', eye), ('k', ell(55.2, 41.3, 1.0, 2.6, 8))]
    L += crown_at(50, 30, 1.3, -12)
    return L


def lead_body_layers(breath, rear=0.0):
    """The first title body, up on his haunches like the picker's rearing rat, facing +x,
    feet on y = 120, the head pinned at LEAD_NECK: the Nest's. rear 1: flung up and forward."""
    reseed(82)
    b = breath * 1.6
    hip = (36, 100)
    def Rt(g):
        return affinity.rotate(g, 16 * rear, origin=hip) if rear else g
    pts = spline([(58, 16, 'c'), (42, 22 - b * .4), (26, 34), (12, 52), (5, 72), (5, 90), (13, 104), (28, 113), (50, 114), (66, 108), (78, 96), (84, 80 - b * .5),
                  (85, 60 - b * .6), (81, 42 - b * .6), (75, 28), (67, 20)])
    body = furred(pts, 3.2, 3.6, .8, [(.02, .5), (.56, .8)])
    if rear:
        arm = U(taper([(78, 50), (92, 36), (106, 20)], 11, 4.6), paw(107, 19, 1.15, -50))
        arm2 = U(taper([(78, 62), (96, 54), (112, 46)], 10, 4.2), paw(113, 45, 1.1, -22))
    else:
        arm = U(taper([(78, 50), (92, 58), (100, 50)], 10.5, 4.4), paw(101, 49, 1.05, -46))
        arm2 = U(taper([(78, 64), (94, 74), (104, 70)], 9.5, 4.0), paw(105, 69, 1.0, -20))
    thigh = ell(30, 94, 22, 19, -20)
    foot = U(taper([(40, 108), (60, 118), (80, 119)], 12, 5), paw(81, 119, 1.1, 2))
    foot2 = U(taper([(22, 110), (32, 118), (46, 120)], 9, 4), paw(47, 120, .9, 4))
    tail = taper([(14, 104), (0, 110), (-12, 120), (-28, 130), (-52, 134), (-76, 128), (-90, 118)], 9.5, .8)
    ink = U(Rt(U(body, arm, arm2)), thigh, foot, foot2, tail)
    edge = body.exterior
    lt = lambda x, y: clip(1.15 - edge.distance(Point(x, y)) / 9) * (1 if x < 60 or y < 34 else .35)
    cuts = fur(body, lambda x, y: 112 + (y - 50) * -.4 if y < 92 else 50, lt, 4.4, 9.0, 1.7, 2.2, 3)
    cuts = cuts.difference(thigh.buffer(1.0))
    thigh_cut = U(gouge((14, 82), (12, 104), 2.6, -5), gouge((22, 80), (42, 84), 1.6, -2))
    rim = G((56, 19, 38, 27, 1.8, -1.5), (24, 37, 10, 58, 2.0, -2), (8, 68, 8, 90, 1.8, -1))
    arms_cut = G((82, 50, 94, 52, 1.3, -1), (82, 64, 96, 70, 1.2, -1))
    belly = G((78, 74, 76, 96, 1.6, 2))
    tail_cut = G((6, 108, -22, 127, 1.3, 3), (-30, 131, -60, 132, 1.1, -1), (-66, 130, -84, 120, .9, -1))
    claws = G((62, 119, 76, 120, 1.0))
    bone = U(Rt(U(cuts, rim, arms_cut, belly)), thigh_cut, tail_cut, claws)
    return [('k', ink), ('b', bone)]


BORROWED['lead_body'] = ([-96, -6, 210, 136], lambda: lead_body_layers(0), True)
BORROWED['lead_body2'] = ([-96, -6, 210, 136], lambda: lead_body_layers(1), True)
BORROWED['lead_head'] = ([-24, -28, 150, 140], lambda: nest_head_layers(0.0), True)
BORROWED['lead_head_open'] = ([-24, -28, 150, 140], lambda: nest_head_layers(1.0), True)


# ------------------------------------------------------------------ the moon
MOON_R = 188.0
SKULL_DY = -36.0
MOON_SCALE = 1.3          # the moon is cut in a 400 box and shown this much larger
MOON_Y = 256.0            # page y of its middle


def skull_parts():
    """A rat's skull, side on, looking to -x, in the moon's 400 box."""
    reseed(90)
    cran = S((64, 197, 'c'), (78, 184), (108, 170), (148, 156), (184, 143), (220, 134), (256, 131), (286, 137), (312, 150), (329, 168), (335, 190), (327, 208),
             (312, 215), (298, 224), (280, 227), (262, 220), (240, 214), (210, 217), (180, 219), (158, 215), (132, 207), (106, 205), (88, 209, 'c'), (72, 206))
    jaw = S((100, 264, 'c'), (122, 253), (160, 247), (198, 247), (228, 238), (240, 222), (246, 206, 'c'), (256, 226), (272, 230), (284, 240), (276, 256), (294, 276, 'c'),
            (262, 281), (222, 278), (172, 279), (132, 281), (106, 276))
    up_inc = taper([(86, 202), (80, 220), (84, 238), (96, 251)], 13, 6)
    low_inc = taper([(110, 268), (96, 260), (88, 248), (90, 234)], 11, 5)
    return cran, jaw, up_inc, low_inc


def moon_skull():
    """The playtest 4 moon with the rat's skull in it (kept for the record; not exported)."""
    reseed(91)
    C = (200, 200)
    ring = []
    n = 96
    for i in range(n):
        a = 2 * math.pi * (i + R.uniform(-.3, .3)) / n
        r = MOON_R * (1 + R.uniform(-.006, .006))
        ring.append((C[0] + r * math.cos(a), C[1] + r * math.sin(a)))
    disc = poly(ring)
    cran, jaw, up_inc, low_inc = skull_parts()
    skull = affinity.translate(U(cran, jaw, up_inc, low_inc), 0, SKULL_DY)
    halo = skull.buffer(7)
    # The face of the moon: knife lines across it, fat at the limb, thin in the middle.
    lines = []
    y = C[1] - MOON_R + 5
    k = 0
    while y < C[1] + MOON_R - 3:
        yy = y + R.uniform(-.8, .8)
        half = math.sqrt(max(0, MOON_R ** 2 - (yy - C[1]) ** 2))
        seg = LineString([(C[0] - half - 2, yy), (C[0] + half + 2, yy)]).difference(halo)
        for g in getattr(seg, 'geoms', [seg]):
            if g.is_empty or g.length < 3:
                continue
            xs = np.linspace(g.coords[0][0], g.coords[-1][0], max(6, int(g.length / 4)))
            top, bot = [], []
            for x in xs:
                d = math.hypot(x - C[0], yy - C[1]) / MOON_R
                w = 0.5 + 3.4 * d ** 3.2
                if (x - C[0]) < -0.25 * MOON_R:
                    w += 0.9 * clip(((C[0] - x) / MOON_R - .25) * 2)
                bow = math.sin(k * 1.7) * .4
                top.append((x, yy - w / 2 + bow))
                bot.append((x, yy + w / 2 + bow))
            lines.append(poly(top + bot[::-1]))
        y += 6.3 + R.uniform(-.6, .6)
        k += 1
    hatch_ = U(*lines).intersection(disc.buffer(-1.5))
    # The skull: bone, a black rim heavier below, its hollows and teeth.
    skull = U(cran, jaw, up_inc, low_inc)
    rim_ = U(skull.buffer(3.2, join_style=1), affinity.translate(skull, 1.5, 3).buffer(3.0))
    orbit = S((158, 182, 'c'), (170, 166), (192, 160), (214, 166), (222, 180), (212, 192), (190, 196), (170, 192))
    fossa = S((226, 170), (246, 164), (266, 168), (272, 184), (262, 198), (240, 200), (228, 192))
    arch = taper([(150, 200), (190, 201), (226, 200), (256, 206)], 10, 8)
    nasal = S((66, 194), (72, 186), (80, 188), (78, 198), (70, 200))
    foramen = S((112, 200), (124, 197), (142, 199), (132, 203), (116, 204))
    gap = S((150, 222), (200, 224), (236, 220), (244, 230), (230, 242), (196, 246), (158, 246), (128, 252), (120, 246))
    molars = U(*[P_((170 + i * 17, 216), (184 + i * 17, 217), (183 + i * 17, 229), (171 + i * 17, 228)) for i in range(4)])
    sut = G((222, 135, 216, 160, 2.0, 3), (216, 160, 224, 172, 1.6, -2), (300, 145, 314, 176, 2.0, -3), (256, 132, 262, 154, 1.4, 2))
    shade = lambda x, y: 1 if y > 196 + (x - 200) * -.05 or x > 300 else 0
    under = hatch(cran.buffer(-3.5), 32, 4.2, 1.8, 0, shade, .3, 1.0, 5)
    jaw_shade = hatch(jaw.buffer(-3.5), 32, 4.2, 1.8, 0, lambda x, y: 1 if y > 262 else 0, .3, 1.0, 6)
    cracks = G((300, 186, 322, 194, 1.6, 2), (276, 216, 290, 208, 1.4, 1), (190, 270, 230, 268, 1.8, -2), (140, 172, 170, 160, 1.4, -2))
    teeth = U(up_inc, low_inc)
    tooth_cut = G((84, 214, 90, 238, 2.0, 3), (98, 262, 94, 246, 1.8, -2))
    # A little light lifted round the limb on the dark.
    reseed(95)
    rays_ = []
    for i in range(70):
        a = 2 * math.pi * (i + R.uniform(-.35, .35)) / 70
        r0 = MOON_R + 7 + R.uniform(0, 3)
        r1 = r0 + R.uniform(8, 26) * (1 if i % 3 else 1.6)
        rays_.append(gouge((C[0] + r0 * math.cos(a), C[1] + r0 * math.sin(a)), (C[0] + r1 * math.cos(a), C[1] + r1 * math.sin(a)), R.uniform(1.4, 2.6), R.uniform(-1, 1)))
    T = lambda g: affinity.translate(g, 0, SKULL_DY)
    return [('b', U(*rays_)), ('b', disc), ('k', hatch_)] + [(r, T(g)) for r, g in [('k', rim_), ('b', U(cran, jaw)),
            ('k', U(orbit, fossa, nasal, foramen, sut, cracks, under, jaw_shade)), ('b', arch), ('k', gap.difference(arch)),
            ('b', molars), ('k', G((186, 216, 186, 229, 1.2), (203, 216, 203, 229, 1.2), (220, 216, 220, 229, 1.2))),
            ('k', teeth.buffer(2.4, join_style=2)), ('b', teeth), ('k', tooth_cut)]]


@piece([0, 0, 400, 400])
def moon():
    """A plain bone moon (NEST2: the skull left it). Knife lines across its face, fat
    at the limb and thin in the middle; three seas where the lines thicken; a little
    light lifted round the limb on the dark."""
    reseed(191)
    C = (200, 200)
    ring = []
    n = 110
    for i in range(n):
        a = 2 * math.pi * (i + R.uniform(-.3, .3)) / n
        r = MOON_R * (1 + R.uniform(-.006, .006))
        ring.append((C[0] + r * math.cos(a), C[1] + r * math.sin(a)))
    disc = poly(ring)
    seas = [(150, 132, 52, 34, -18), (236, 176, 40, 58, 30), (176, 262, 62, 30, 10), (282, 268, 26, 22, 0)]

    def sea(x, y):
        k = 0.0
        for sx, sy, rx, ry, rot in seas:
            c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
            dx, dy = x - sx, y - sy
            u, v = (dx * c + dy * s) / rx, (-dx * s + dy * c) / ry
            k = max(k, clip(1.25 - math.hypot(u, v)))
        return k
    lines = []
    y = C[1] - MOON_R + 5
    k = 0
    while y < C[1] + MOON_R - 3:
        yy = y + R.uniform(-.8, .8)
        half_ = math.sqrt(max(0, MOON_R ** 2 - (yy - C[1]) ** 2))
        x0, x1 = C[0] - half_ - 2, C[0] + half_ + 2
        # each line broken once or twice, never ruled across
        cuts = sorted(R.uniform(x0 + 20, x1 - 20) for _ in range(R.randint(0, 2))) if half_ > 60 else []
        bounds = [x0] + [c for c in cuts for _ in (0, 1)] + [x1]
        for j in range(0, len(bounds), 2):
            a, b = bounds[j] + (R.uniform(3, 9) if j else 0), bounds[j + 1]
            if b - a < 4:
                continue
            xs = np.linspace(a, b, max(6, int((b - a) / 4)))
            top, bot = [], []
            for x in xs:
                d = math.hypot(x - C[0], yy - C[1]) / MOON_R
                w = 0.45 + 3.2 * d ** 3.4 + 2.6 * sea(x, yy)
                if (x - C[0]) < -0.25 * MOON_R:
                    w += 0.8 * clip(((C[0] - x) / MOON_R - .25) * 2)
                bow = math.sin(k * 1.7) * .4
                top.append((x, yy - w / 2 + bow))
                bot.append((x, yy + w / 2 + bow))
            lines.append(poly(top + bot[::-1]))
        y += 6.1 + R.uniform(-.6, .6)
        k += 1
    hatch_ = U(*lines).intersection(disc.buffer(-1.5))
    # a crack of light along the lit limb, cut back into the dark lines
    limb = G((330, 120, 368, 198, 3.0, -6), (372, 214, 362, 280, 2.4, -4), (300, 352, 250, 380, 2.2, -3))
    hatch_ = hatch_.difference(limb.buffer(1.0))
    reseed(195)
    rays_ = []
    for i in range(64):
        a = 2 * math.pi * (i + R.uniform(-.35, .35)) / 64
        r0 = MOON_R + 7 + R.uniform(0, 3)
        r1 = r0 + R.uniform(8, 24) * (1 if i % 3 else 1.6)
        rays_.append(gouge((C[0] + r0 * math.cos(a), C[1] + r0 * math.sin(a)), (C[0] + r1 * math.cos(a), C[1] + r1 * math.sin(a)), R.uniform(1.4, 2.6), R.uniform(-1, 1)))
    return [('b', U(*rays_)), ('b', disc), ('k', hatch_)]


# ------------------------------------------------------------------ the tree, the Hanged King, the crows
# The tree's foot is its origin; page units (the title draws it at 1:1).
TREE_ROPE = (-292, -326)          # where the King's rope is tied
TREE_PERCHES = [(-150, -306, 0.92), (64, -238, 1.0), (158, -289, 0.86), (-16, -398, 0.8), (-352, -340, 0.78)]


def twig(pts, w0, seed, forks=2):
    """A branch that tapers to a ragged point, with a fork or two off it."""
    reseed(seed)
    out = [taper(pts, w0, max(1.2, w0 * .18), n=10)]
    line = LineString(spline(pts, closed=False, n=10))
    for k in range(forks):
        t = R.uniform(.35, .8)
        p = line.interpolate(t * line.length)
        q = line.interpolate(min(line.length, t * line.length + 3))
        a = math.atan2(q.y - p.y, q.x - p.x) + R.choice([-1, 1]) * R.uniform(.5, .95)
        l = R.uniform(.2, .38) * line.length
        b = (p.x + math.cos(a) * l, p.y + math.sin(a) * l)
        m = ((p.x + b[0]) / 2 + R.uniform(-4, 4), (p.y + b[1]) / 2 + R.uniform(-4, 4))
        out.append(taper([(p.x, p.y), m, b], w0 * (1 - t) * .7 + 1.2, 1.0, n=6))
    return U(*out)


@piece([-420, -480, 670, 530], True)
def tree():
    """A bare tree on the hill, black against the moon: a leaning trunk, one long arm
    out to the left where the King hangs, the rest clawing up into the dark."""
    trunk = taper([(4, 30), (-4, -40), (2, -120), (-14, -200), (-30, -258)], 38, 15, n=14, mid=24)
    roots = U(taper([(0, 20), (-34, 34), (-70, 42)], 13, 2, n=6), taper([(8, 22), (40, 30), (74, 46)], 12, 2, n=6),
              taper([(-4, 26), (-12, 46)], 10, 2, n=4))
    arm = twig([(-24, -248), (-90, -290), (-170, -312), (-250, -322), (-320, -330), (-372, -352), (-396, -380)], 18, 601, 2)
    up = twig([(-30, -256), (-26, -330), (-10, -400), (12, -462)], 13, 602, 2)
    right = twig([(-6, -170), (48, -226), (110, -262), (172, -296), (222, -344)], 13, 603, 3)
    low = twig([(-6, -118), (-58, -146), (-104, -150), (-132, -168)], 9, 604, 1)
    mid = twig([(-22, -228), (30, -296), (64, -350), (84, -414)], 9, 605, 2)
    stub = taper([(4, -70), (28, -84), (40, -82)], 8, 3, n=4)
    ink = U(trunk, roots, arm, up, right, low, mid, stub)
    # bark: long cuts down the trunk's left, a knot, the arm's top caught
    bark = G((-14, -206, -8, -132, 2.6, -2), (-8, -110, -14, -34, 2.2, 1.5), (-2, -20, -6, 18, 1.8, 1), (6, -160, 8, -96, 1.4, -1),
             (-60, -282, -150, -307, 1.6, -1), (-190, -314, -270, -322, 1.2, -.6), (24, -214, 70, -244, 1.2, -1))
    knot = ell(-4, -150, 4.2, 6, 10)
    return [('k', ink), ('b', bark.intersection(ink.buffer(-1.2))), ('k', knot)]


@piece([-60, -10, 120, 300], True)
def king():
    """The Hanged King: a man hanging from his rope, head fallen to one side, long
    hair, his robe torn at the hem, bare feet. No crown: a rat has it. Rope top at (0, 0)."""
    reseed(620)
    rope = taper([(0, 0), (1, 34), (2, 66)], 3.4, 3.0, n=6)
    knot = S((-3, 62), (7, 60), (10, 70), (2, 76), (-5, 72))
    head = affinity.rotate(S((-14, 74), (-6, 66), (6, 68), (12, 80), (10, 94), (0, 102), (-12, 98), (-17, 86)), -24, origin=(0, 84))
    hair = U(taper([(-12, 80), (-20, 96), (-22, 116)], 7, 1.6, n=5), taper([(-6, 96), (-10, 112), (-8, 126)], 6, 1.4, n=5),
             taper([(-16, 74), (-26, 88), (-30, 104)], 5, 1.2, n=5))
    hem = []
    x = -30.0
    while x < 30:
        w = R.uniform(5, 9)
        hem += [(x, 236 + R.uniform(-3, 4)), (x + w * .5, 252 + R.uniform(-4, 10)), (x + w, 238 + R.uniform(-3, 3))]
        x += w
    robe = poly([(-10, 102), (-22, 108), (-27, 124), (-26, 164), (-24, 204), (-31, 236)] + hem + [(31, 236), (25, 204), (24, 160), (22, 122), (16, 106), (6, 100)])
    arms = U(taper([(-21, 112), (-27, 150), (-29, 190)], 10, 6, n=6), taper([(17, 112), (23, 150), (24, 188)], 10, 6, n=6),
             S((-34, 186), (-25, 184), (-24, 198), (-29, 206), (-34, 200)), S((20, 184), (28, 183), (30, 197), (26, 204), (21, 198)))
    feet = U(taper([(-7, 244), (-9, 262), (-8, 280)], 8, 2.0, n=5), taper([(6, 244), (8, 260), (10, 276)], 8, 2.0, n=5))
    ink = U(rope, knot, head, hair, robe, arms, feet)
    folds = G((-12, 130, -16, 226, 2.4, 2), (2, 126, 4, 232, 1.6, -1), (14, 140, 18, 220, 2.0, -2), (-20, 120, -10, 110, 1.6, 1))
    face = G((4, 76, 9, 92, 1.6, -1.2))
    return [('k', ink), ('b', U(folds, face).intersection(ink.buffer(-1.4)))]


def crow_perched(caw=False):
    """A crow on a branch facing -x, hunched on the diagonal, its feet on y = 26."""
    head = [(-41, -24), (-26, -33, 'c'), (-17, -38), (-7, -34)]
    if caw:
        head = [(-40, -36), (-25, -38, 'c'), (-15, -41), (-5, -34)]
    pts = head + [(5, -24), (15, -10), (21, 4), (26, 15), (40, 28), (44, 34, 'c'), (37, 37, 'c'), (24, 26), (12, 20), (0, 17), (-11, 9), (-19, -4), (-24, -16)]
    if caw:
        pts += [(-27, -27), (-39, -26, 'c'), (-27, -31)]
    else:
        pts += [(-26, -25), (-40, -22, 'c')]
    body = furred(spline(pts), 2.6, 3.0, .7, [(.16, .34), (.72, .92)])
    legs = U(taper([(-4, 15), (-6, 26)], 3.4, 2.2, n=3), taper([(4, 17), (5, 26)], 3.4, 2.2, n=3),
             taper([(-14, 27), (2, 26)], 2.6, 1.6, n=3), taper([(-2, 27), (14, 26.5)], 2.6, 1.6, n=3))
    ink = U(body, legs)
    eye = (-21, -32) if not caw else (-19, -35)
    wing_edge = G((-6, -20, 24, 20, 2.0, 4), (-2, -10, 18, 14, 1.3, 3), (-30, -30, -22, -35, 1.1, -.5) if not caw else (-28, -36, -20, -39, 1.1, -.5))
    return [('k', ink), ('b', wing_edge.intersection(ink.buffer(-1.2))), ('k', ell(eye[0], eye[1], 2.6)), ('r', ell(eye[0], eye[1], 1.8, 1.6))]


@piece([-60, -60, 120, 100], True)
def crow_perch0():
    reseed(630)
    return crow_perched(False)


@piece([-60, -60, 120, 100], True)
def crow_perch1():
    """Head thrown up: a caw, the mouth a red wedge."""
    reseed(630)
    L = crow_perched(False)
    cut = P_((-60, -60), (-6, -60), (-10, -24), (-60, -10))
    up = lambda g: affinity.rotate(g, 13, origin=(-7, -24))
    out = []
    for r, g in L:
        out.append((r, U(g.difference(cut), up(g.intersection(cut)))))
    out.append(('r', up(P_((-40, -23.4), (-26, -27.4), (-27, -25)))))
    return out


def wing_below(side, span, sweep, chord, seed):
    """A crow's wing seen from below, off the body at x -8..8 out to y = side * span:
    the arm, then five primaries fanned back from the hand."""
    reseed(seed)
    s = side
    wrist = (-6 + sweep * .4, s * span * .52)
    tip = (-2 + sweep, s * span)
    arm = S((-12, s * 2, 'c'), (-10 + sweep * .2, s * span * .3), wrist, (tip[0] - 2, s * span * .88, 'c'), (tip[0] + chord * .62, s * span * .8, 'c'),
            (chord * .6 + sweep * .3, s * span * .45), (chord * .45, s * span * .2), (14, s * 6, 'c'))
    fingers = []
    for i in range(5):
        t = i / 4.0
        a = (tip[0] - 1 + chord * .55 * t, s * span * (.9 - .1 * t))
        ang = math.radians(-18 + 34 * t + sweep * .8) if s > 0 else -math.radians(-18 + 34 * t + sweep * .8)
        l = span * (.36 - .08 * t) * R.uniform(.9, 1.08)
        b = (a[0] + math.sin(ang) * l * .6, a[1] + s * math.cos(ang) * l)
        fingers.append(taper([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), b], chord * .2, 1.2, n=5))
    return U(arm, *fingers)


# span, sweep (+ back), chord, for each beat of the wings: spread, raised, down, spread
FLAPS = [(54, 6, 30), (34, 24, 26), (46, -10, 30), (50, 12, 28)]


def crow_fly(k):
    """A crow in the sky seen from below, flying toward -x: four beats of the wings."""
    span, sweep, chord = FLAPS[k]
    body = S((-36, 0, 'c'), (-28, -5), (-18, -7), (-2, -8), (12, -6), (16, -4), (16, 4), (12, 6), (-2, 8), (-18, 7), (-28, 5))
    tail = poly([(12, -5), (30, -10), (38, -6), (40, 0), (38, 6), (30, 10), (12, 5)])
    ink = U(body, tail, wing_below(-1, span, sweep, chord, 640 + k), wing_below(1, span * .94, sweep + 3, chord, 650 + k))
    cut = G((-12, -2, 24, -1, 1.8, -1), (-4, -10, -2 + sweep * .4, -span * .45, 1.4, -1), (4, 3, 30, 2, 1.0, .5))
    return [('k', ink), ('b', cut.intersection(ink.buffer(-1.2))), ('r', ell(-27, -3, 1.6, 1.3)), ('r', ell(-27, 3, 1.6, 1.3))]


for _i in range(4):
    def _mkc(i=_i):
        return crow_fly(i)
    _mkc.__name__ = 'crow_fly%d' % _i
    piece([-80, -80, 160, 160], True)(_mkc)

# ------------------------------------------------------------------ the city
CITY_W = 2400.0
CITY_CX = 1300.0          # where the moon's middle stands in the strip
CITY_Y = 200.0            # page y of the strip's top
CITY_H = 380.0
# belfries: middle x in the strip, width, page y of the body's top, of the belfry's top, of the spire's tip, lean,
# the belfry's width (it stands out over the body). title_page.gd's BELLS hang in their openings.
TOWERS = [(CITY_CX - 312, 54, 398, 250, 118, -1.5, 100), (CITY_CX + 312, 48, 414, 270, 148, 1.0, 94)]
# The opening of a belfry: half its width against the belfry's, how far under the belfry's top its point
# stands, and the pointed arch's height against its half width. The bell's headstock rests where the
# arch springs (bell_pivots()).
OPENING = (0.40, 12.0, 1.4)


def opening(cx_, bt, bel, bw):
    """The belfry's opening: [half width, page y of the point, of the springing, of the sill]."""
    hw = bw * OPENING[0]
    top = bel + OPENING[1]
    return hw, top, top + hw * OPENING[2], bt - 4


def bell_pivots():
    """Where title_page.gd hangs each bell: x in the strip, page y."""
    return [(t[0], opening(t[0], t[2], t[3], t[6])[2]) for t in TOWERS]


def city_layers():
    """Roofs, spires and two belfries under the moon, as one black edge with the moon behind it."""
    reseed(97)
    base = CITY_H + 20
    shapes = []
    x = 0.0
    def pg(y):
        return y - CITY_Y
    # houses from left to right; lower at the far left, under the menu
    while x < CITY_W:
        w = R.uniform(34, 78)
        if x < CITY_CX - 560 or abs(x + w * .5 - CITY_CX) < MOON_R * MOON_SCALE - 30:
            x += w
            continue
        wall = pg(R.uniform(430, 470))
        if x > CITY_CX + 250:
            wall = pg(R.uniform(392, 440))
        roof = R.uniform(18, 44)
        hx = x + R.uniform(-6, 4)
        kind = R.random()
        if kind < .22:
            # a stepped gable
            pts = [(hx, base), (hx, wall)]
            steps = 3
            for i in range(steps):
                f = i / steps
                pts += [(hx + w * f * .5, wall - roof * f), (hx + w * (f * .5), wall - roof * (f + 1 / steps)), (hx + w * ((f + 1 / steps) * .5), wall - roof * (f + 1 / steps))]
            pts += [(hx + w - w * (1 - 1 / steps) * .5, wall - roof), (hx + w - w * (1 - 1 / steps) * .5, wall - roof * (1 - 1 / steps)), (hx + w, wall), (hx + w, base)]
            shapes.append(P_(*pts))
        else:
            pts = [(hx, base), (hx - 2, wall), (hx + w * R.uniform(.42, .58), wall - roof), (hx + w + 2, wall), (hx + w, base)]
            shapes.append(P_(*pts))
        if R.random() < .45:
            cx_ = hx + w * R.uniform(.2, .8)
            ch = R.uniform(8, 18)
            shapes.append(P_((cx_ - 3.5, wall - roof * .3), (cx_ - 3, wall - roof * .5 - ch), (cx_ + 4, wall - roof * .5 - ch - 1), (cx_ + 4, wall - roof * .3)))
        x += w * R.uniform(.62, .95)
    def tower(cx_, w, body_top, bel, tip, lean, bw):
        t = []
        t.append(P_((cx_ - w / 2 - 1, base), (cx_ - w / 2, pg(body_top)), (cx_ + w / 2, pg(body_top) - 1), (cx_ + w / 2 + 1, base)))
        # the belfry, out over the body on a corbelled ledge
        t.append(P_((cx_ - w / 2 - 1, pg(body_top) + 14), (cx_ - bw / 2 - 2, pg(body_top) + 3), (cx_ - bw / 2 - 1, pg(bel)), (cx_ + bw / 2 + 1, pg(bel) - 1), (cx_ + bw / 2 + 2, pg(body_top) + 2), (cx_ + w / 2 + 1, pg(body_top) + 14)))
        t.append(P_((cx_ - bw / 2 - 5, pg(body_top) + 4), (cx_ - bw / 2 - 6, pg(body_top) - 1), (cx_ + bw / 2 + 6, pg(body_top) - 2), (cx_ + bw / 2 + 5, pg(body_top) + 3)))
        # the roof: broad eaves, then the spire
        eave = bw / 2 + 9
        t.append(P_((cx_ - eave, pg(bel) + 2), (cx_ - bw * .26, pg(bel) - 15), (cx_ + lean, pg(tip)), (cx_ + bw * .26, pg(bel) - 15), (cx_ + eave, pg(bel) + 1)))
        t.append(taper([(cx_ + lean, pg(tip) + 4), (cx_ + lean, pg(tip) - 16)], 2.6, 2))
        t.append(taper([(cx_ + lean - 7, pg(tip) - 9), (cx_ + lean + 7, pg(tip) - 9)], 2.4, 2.4))
        return U(*t)
    towers = TOWERS
    for cx_, w, bt, bel, tip, lean, bw in towers:
        shapes.append(tower(cx_, w, bt, bel, tip, lean, bw))
    # the cathedral beyond, its spire against the dark
    cc = CITY_CX - 380
    shapes.append(P_((cc - 120, base), (cc - 118, pg(430)), (cc - 60, pg(388)), (cc + 40, pg(386)), (cc + 70, pg(420)), (cc + 72, base)))
    shapes.append(P_((cc - 22, base), (cc - 20, pg(352)), (cc + 20, pg(352)), (cc + 22, base)))
    shapes.append(P_((cc - 27, pg(356)), (cc + 1, pg(214)), (cc + 27, pg(356))))
    shapes.append(taper([(cc + 1, pg(218)), (cc + 1, pg(196))], 2.4, 1.8))
    shapes.append(taper([(cc - 7, pg(206)), (cc + 8, pg(206))], 2.2, 2.2))
    city = U(*shapes)
    # Openings of the belfries, pointed: the night's light seen through them, cut across in
    # rows as the moon is, closer toward the sill. The bells hang in them (title_page.gd).
    holes = []
    hole_rows = []
    reseed(96)
    for cx_, w, bt, bel, tip, lean, bw in towers:
        hw, top, spring, sill = opening(cx_, bt, bel, bw)
        top, spring, sill = pg(top), pg(spring), pg(sill)
        ha = spring - top
        r = (hw * hw + ha * ha) / (2 * hw)
        a1 = math.atan2(-ha, hw - r)
        arc = [(cx_ - hw + r + r * math.cos(a), spring + r * math.sin(a)) for a in np.linspace(-math.pi, a1, 14)]
        pts = [(cx_ - hw, sill)] + arc + [(2 * cx_ - x, y) for x, y in arc[::-1]] + [(cx_ + hw, sill)]
        hole = poly(pts)
        holes.append(hole)
        # Rows across it as across the moon: hairlines at the point, heavier toward the sill.
        y = top + 7
        while y < sill - 1:
            f = (y - top) / (sill - top)
            line = gouge((cx_ - hw - 3, y), (cx_ + hw + 3, y + R.uniform(-.5, .5)), .5 + 2.6 * f ** 1.4, R.uniform(-.4, .4), 16)
            for _ in range(R.choice([0, 1, 1, 2])):
                gx = cx_ + R.uniform(-hw, hw)
                line = line.difference(P_((gx, y - 4), (gx + R.uniform(4, 11), y - 4), (gx + R.uniform(4, 11), y + 4), (gx, y + 4)))
            hole_rows.append(line)
            y += 6.2 - 1.6 * f + R.uniform(-.5, .5)
    holes = U(*holes)
    hole_rows = U(*hole_rows).intersection(holes.buffer(-1.0))
    # The moon catches each belfry's near side: a broken line of light down the spire, the
    # eave, the belfry's corner and the ledge, so the tower stands out of the night.
    edge = []
    for cx_, w, bt, bel, tip, lean, bw in towers:
        s = 1 if cx_ < CITY_CX else -1
        eave = bw / 2 + 9
        near = [((cx_ + lean, pg(tip) + 10), (cx_ + s * bw * .26, pg(bel) - 15)),
                ((cx_ + s * bw * .26, pg(bel) - 15), (cx_ + s * eave, pg(bel) + 1)),
                ((cx_ + s * (bw / 2 + 1), pg(bel) + 6), (cx_ + s * (bw / 2 + 2), pg(bt) - 2)),
                ((cx_ + s * (bw / 2 + 5), pg(bt) + 3), (cx_ + s * (w / 2 + 1), pg(bt) + 14))]
        for a, b in near:
            a, b = np.array(a), np.array(b)
            d = b - a
            n = np.array([-d[1], d[0]]) / np.linalg.norm(d)
            if n[0] * s < 0:
                n = -n
            t = 0.04
            while t < .96:
                l = R.uniform(.18, .42)
                p, q = a + d * t - n * 2.0, a + d * min(.97, t + l) - n * 2.0
                edge.append(gouge(tuple(p), tuple(q), R.uniform(1.4, 2.4), R.uniform(-.3, .3)))
                t += l + R.uniform(.05, .14)
    tower_light = U(*edge).intersection(city.buffer(-.6))
    # The moon's light along the roofs.
    rimcuts = []
    ext = [c for g in polys(city) for c in list(g.exterior.coords)]
    for i in range(len(ext) - 1):
        p, q = np.array(ext[i]), np.array(ext[i + 1])
        d = q - p
        l = np.linalg.norm(d)
        if l < 5 or p[1] > pg(400) or q[1] > pg(400):
            continue
        n = np.array([d[1], -d[0]]) / l
        if city.contains(Point(*((p + q) / 2 + n * 2.5))):
            n = -n
        if n[1] > -0.25:
            continue
        if R.random() < .3:
            continue
        a = p + d * R.uniform(.02, .18) - n * 1.7
        b = q - d * R.uniform(.02, .18) - n * 1.7
        rimcuts.append(gouge(tuple(a), tuple(b), R.uniform(1.3, 2.4), R.uniform(-.4, .4)))
    rims = U(*rimcuts).intersection(city)
    windows = []
    reseed(98)
    for g in polys(city):
        bx0, by0, bx1, by1 = g.bounds
        for _ in range(3):
            if R.random() < .5:
                continue
            wx = R.uniform(bx0 + 6, bx1 - 6)
            wy = R.uniform(by0 + 30, min(by1, base) - 8)
            if wy > pg(560) or not g.buffer(-4).contains(Point(wx, wy)):
                continue
            windows.append(P_((wx - 1.8, wy - 3), (wx + 2, wy - 3.2), (wx + 2.2, wy + 2.6), (wx - 2, wy + 3)))
    windows = U(*windows) if windows else Polygon()
    # Night drawn in: a few long cuts low in the sky, none behind the moon or the menu.
    reseed(99)
    # The low sky is cut in rows that close up toward the roofs, so the city stands black on them;
    # none behind the moon, none on the menu's side.
    moon = Point(CITY_CX, pg(MOON_Y)).buffer(MOON_R * MOON_SCALE + 18)
    streaks = []
    y = pg(300)
    while y < pg(560):
        f = clip((y - pg(300)) / (pg(520) - pg(300)))
        x = CITY_CX - 640 + R.uniform(0, 60)
        while x < CITY_W:
            l = R.uniform(40, 220) * (0.6 + f)
            if x > CITY_CX - 600 or y > pg(470):
                streaks.append(gouge((x, y), (x + l, y + R.uniform(-1.2, 1.2)), .5 + 1.5 * f * R.uniform(.7, 1.1), R.uniform(-1, 1)))
            x += l + R.uniform(6, 40) * (1.4 - f)
        y += 15 - 10 * f + R.uniform(-1, 1)
    streaks = U(*streaks).difference(moon).difference(city.buffer(1.2))
    # a ragged start on the menu's side, not a ruler's edge
    streaks = streaks.difference(P_((0, 0), (CITY_CX - 470, 0), (CITY_CX - 430, pg(380)), (CITY_CX - 470, pg(470)), (CITY_CX - 440, pg(560)), (CITY_CX - 470, pg(600)), (0, pg(600))))
    return [('g', streaks), ('k', city), ('b', holes), ('k', hole_rows), ('b', U(rims, tower_light)), ('b', windows)]


@piece([0, 0, CITY_W, CITY_H + 30])
def city():
    return city_layers()


def great_bell(open_):
    """The title's bell, cut as the HUD's bell mark is (woodcut.gd bell_0..3) but large: a
    black bell with a rolled lip and its clapper under it, the Vigilance eye on its waist,
    shut with its lashes at rest and open in red when the run begins. It hangs from its
    headstock, the pivot at (0, 0); the rope is tied at the headstock's right end. The moon
    lies to its right: the knife lifts the light on that flank. The right belfry's bell is
    this one mirrored."""
    reseed(100)
    sh = S((-27, 60, 'c'), (-23, 55), (-18.5, 46), (-15, 34), (-13, 22), (-10.5, 13), (-5, 8.6), (0, 7.8), (5.5, 8.4), (11, 12.6), (13.6, 21), (15.6, 33), (19, 45), (23.6, 54.5), (28, 59.4, 'c'),
           (26.4, 63.4), (14, 66), (0, 66.6), (-14, 65.6), (-26, 63.6))
    crown = U(S((-6, 9), (-6.6, 3.6), (-3, .6), (3, .6), (6.6, 3.4), (6, 9)), ell(-7.6, 5.2, 2.6, 3.2), ell(7.6, 5, 2.6, 3.2))
    stock = U(P_((-25, -6.4), (24, -7.2), (26.4, -3.6), (25, 1.6), (-24, 2.4), (-26.6, -1.4)), ell(-26, -2.4, 3.4, 3.4), ell(26, -2.8, 3.4, 3.4))
    straps = U(taper([(-9, -6), (-10, 8)], 3.2, 3.2), taper([(9, -6.6), (10, 8)], 3.2, 3.2))
    clap = U(taper([(1.2, 56), (1.6, 69)], 3.0, 2.6), ell(1.8, 71.6, 5.4, 5.0))
    ink = U(sh, crown, stock, straps, clap)
    # The light off the moon on its right flank: long slivers from the shoulder that die
    # toward the lip, one short on the dark side; the sound bow's band, broken.
    lit = G((13.4, 18, 21.6, 54, 3.4, -2.6), (9.6, 22, 15.8, 52, 2.2, -1.6), (6.4, 30, 9.4, 49, 1.5, -.8), (-11, 28, -14.8, 44, 1.4, .8))
    band = U(taper([(-21, 56.4), (-6, 58.4), (8, 58.2), (24, 55.6)], .6, 1.0, mid=2.6), taper([(-9, 15.2), (2, 14.2), (11.6, 15.6)], .4, .6, mid=1.8))
    lip = taper([(4, 64.2), (16, 63.2), (25.6, 60.4)], .6, .6, mid=2.2)
    grain = G((-20, -2.6, -4, -3.4, 1.5, -.3), (2, -3.6, 20, -4, 1.7, -.3), (-16, .2, -9, -.1, 1.0), (14, -.6, 21, -.8, 1.0))
    bone = U(lit, band, lip, grain).intersection(ink.buffer(-1.0))
    # The eye on the waist.
    if open_:
        white = S((-12, 37, 'c'), (-6, 30.6), (2, 29.4), (10, 31.6), (14, 36.6, 'c'), (8, 41.6), (0, 42.8), (-7, 41.6))
        pupil = S((-3.6, 31.6), (2.4, 30.6), (4.6, 36), (2.6, 41.6), (-2.8, 41.4), (-4.6, 36))
        lashes = G((-9, 32.6, -12, 28, 1.6, -.4), (-2, 30.2, -3, 25.6, 1.6, -.2), (5, 30.4, 6.4, 25.8, 1.6, .2), (11, 33.2, 14.6, 29, 1.6, .4))
        return [('k', ink), ('b', U(bone, white.difference(pupil), lashes)), ('r', pupil), ('k', ell(.6, 36.4, 1.4, 2.4))]
    lid = taper([(-12, 33.4), (-6, 37.4), (1, 38.6), (8, 37.2), (13.4, 33)], 1.0, 1.0, mid=2.8)
    lashes = G((-8.4, 37.4, -10.4, 42.6, 1.7, .5), (-2.6, 38.8, -3.4, 44.6, 1.8, .2), (3.6, 38.8, 4.4, 44.4, 1.8, -.2), (9, 37, 11.6, 42, 1.6, -.5))
    return [('k', ink), ('b', U(bone, lid, lashes))]


@piece([-36, -14, 72, 94], True)
def bell():
    return great_bell(False)


@piece([-36, -14, 72, 94], True)
def bell_open():
    return great_bell(True)


# ------------------------------------------------------------------ the ESC: heads at the torn edge
# The HUD health mark's head (head.py, cut for cut) gnawing the street away: facing +x,
# its point behind the ear (GNAW_RIDE_H) riding the black's edge at MOUTH (gnaw_menu.gd),
# its rim only on the street side. Two kin of three jaws each: shut on the street, wide,
# half open on a scrap of it. gnaw0-2 the first, gnaw3-5 the slit-eyed one with the
# worn teeth and the scars.
GNAW_K = 0.5
GNAW_RIDE_H = (45.0, 95.0)
GNAW_MOUTH = (26.0, 66.0)
GNAW_JAWS = [dict(open_=6.0, nod=5.0, eye='eye_narrow', tongue='tongue_flat', whisk='whisk1'),
             dict(open_=66.0, nod=-4.0),
             dict(open_=30.0, nod=1.0)]
GNAW_KIN = [dict(), dict(eye='eye_slit', ear='ear_low', worn={'un': 3, 'lf': 2}, scars=2)]
GNAW_BOX = [-10, 0, 146, 134]


def gnaw_head(jaw, kin):
    reseed(12 + 10 * kin + jaw)
    spec = dict(GNAW_JAWS[jaw])
    spec.update(GNAW_KIN[kin])
    L, rimmed = health.pose_layers(**spec)
    k = GNAW_K
    dx, dy = GNAW_MOUTH[0] - GNAW_RIDE_H[0] * k, GNAW_MOUTH[1] - GNAW_RIDE_H[1] * k
    to = lambda g: affinity.translate(affinity.scale(g, k, k, origin=(0, 0)), dx, dy)
    L = [(r, to(g)) for r, g in L]
    rim_of = to(rimmed)
    if jaw == 2:
        # a scrap of the street torn off, held in the front teeth
        c = to(Point(212, 138)).coords[0]
        bit = affinity.translate(affinity.scale(P_((-10, -5), (4, -9), (13, -3), (9, 6), (-4, 8), (-11, 3)), .85, .85, origin=(0, 0)), *c)
        L += [('k', bit.buffer(1.6)), ('b', bit),
              ('k', G((c[0] - 6, c[1] - 2, c[0] + 7, c[1] + 1, 1.3, .5), (c[0] - 3, c[1] + 3.4, c[0] + 6, c[1] + 5, 1.0)))]
        rim_of = U(rim_of, bit.buffer(1.6))
    # no rim where the head lies over the black: left of a ragged line through MOUTH
    mx = GNAW_MOUTH[0]
    dark = P_((-60, -60), (mx + 6, -60), (mx + 2, 20), (mx + 9, 60), (mx + 3, 110), (mx + 7, 240), (-60, 240))
    edge = rim_of.buffer(1.7, join_style=1).difference(dark)
    return [('h', edge.simplify(.3))] + L


for _kin in range(2):
    for _j in range(3):
        def _mkg(jj=_j, kk=_kin):
            return gnaw_head(jj, kk)
        _mkg.__name__ = 'gnaw%d' % (_j + 3 * _kin)
        piece(GNAW_BOX)(_mkg)


# ------------------------------------------------------------------ the marks on the black
# The run so far beside the ESC menu's words, and the Settings page's section marks: cut
# in bone on the black page with no rim (a rim would fill their counters), red in one
# spot. Figures beside them are the woodcut digits (woodcut.gd's GLYPHS).
def svg_rings(d, steps=8):
    """An absolute M/L/Q/Z path (chain_marks.gd's) to rings of points."""
    toks = re.findall(r'[MLQZ]|-?\d*\.?\d+', d)
    rings, cur, cmd, i = [], [], None, 0
    while i < len(toks):
        t = toks[i]
        if t in ('M', 'L', 'Q', 'Z'):
            cmd = t
            i += 1
            if t == 'Z':
                if len(cur) >= 3:
                    rings.append(cur)
                cur = []
            continue
        if cmd == 'M':
            if len(cur) >= 3:
                rings.append(cur)
            cur = [(float(toks[i]), float(toks[i + 1]))]
            i += 2
            cmd = 'L'
        elif cmd == 'L':
            cur.append((float(toks[i]), float(toks[i + 1])))
            i += 2
        elif cmd == 'Q':
            cx_, cy_, x, y = (float(v) for v in toks[i:i + 4])
            i += 4
            x0, y0 = cur[-1]
            for s in range(1, steps + 1):
                u = s / steps
                cur.append(((1 - u) ** 2 * x0 + 2 * (1 - u) * u * cx_ + u * u * x, (1 - u) ** 2 * y0 + 2 * (1 - u) * u * cy_ + u * u * y))
        else:
            i += 1
    if len(cur) >= 3:
        rings.append(cur)
    return rings


def chain_mark_path(name):
    """A path constant of the HUD's toll (scripts/modes/endless/chain_marks.gd)."""
    src = open(os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'modes', 'endless', 'chain_marks.gd'), encoding='utf-8').read()
    return re.search(r'^const %s := "([^"]+)"' % name, src, re.M).group(1)


def evenodd(d):
    g = Polygon()
    for ring in svg_rings(d):
        p = Polygon(ring)
        g = g.symmetric_difference(p if p.is_valid else p.buffer(0))
    return g


@piece([-3, -3, 31, 38])
def mark_toll():
    """The Death Toll: the HUD toll's skull and jaw, in bone, its face cut out of it."""
    reseed(301)
    skull = evenodd(chain_mark_path('SKULL'))
    face = evenodd(chain_mark_path('SKULL_FACE'))
    jaw = affinity.translate(evenodd(chain_mark_path('JAW')), 0, 23.4)
    crack = G((15.4, 0.6, 13.2, 5.6, 1.3, .4), (13.2, 5.6, 14.6, 8.2, 1.0))
    return [('b', U(skull, jaw)), ('k', U(face, crack.intersection(skull.buffer(-.4))))]


@piece([-3, -3, 52, 30])
def mark_chain():
    """The Chain: three links, the last one red."""
    reseed(302)
    def ring(cx, cy, rot, rx=10.0, ry=6.6, w=3.0):
        out = ell(cx, cy, rx, ry, rot)
        return out.difference(ell(cx, cy, rx - w, ry - w * .95, rot))
    a = ring(10, 16, -18)
    bar = taper([(16.5, 15.2), (24, 12.2), (31.5, 9.4)], 4.6, 4.2)
    c = ring(37, 9, -18)
    cut_a = G((4.6, 14.2, 9, 10.6, 1.0, -.3))
    # the bar goes through the first link over its near side; the red one over the bar's end
    over = ell(14, 15, 5.4, 7)
    return [('b', a), ('k', a.intersection(cut_a)), ('k', bar.buffer(1.5).difference(a.difference(over))), ('b', bar.difference(a.difference(over).buffer(1.2))),
            ('k', c.buffer(1.5).intersection(bar.buffer(1.0)).intersection(ell(33, 12, 5, 5))), ('r', c)]


@piece([-3, -3, 28, 37])
def mark_glass():
    """The time: an hourglass in bone, the sand fallen most of the way."""
    reseed(303)
    top = P_((-0.6, 0.4), (21.4, -0.4), (22, 3.6), (0, 4.2))
    bot = P_((-0.8, 27), (21.2, 26.4), (22, 30.8), (-0.2, 31.2))
    posts = U(taper([(1.6, 3), (1.4, 28)], 2.4, 2.2), taper([(19.8, 3), (20.2, 27.4)], 2.4, 2.2))
    glass = P_((4.4, 3.6), (17.2, 3.6), (16.2, 8.6), (11.6, 15.2), (16.4, 22.2), (17.4, 27), (4.2, 27), (5.2, 22.2), (9.8, 15.2), (5.2, 8.4))
    hollow = glass.buffer(-2.0, join_style=2)
    top_sand = P_((7.0, 10.6), (14.6, 10.4), (11.8, 14.6), (10.0, 14.6))
    heap = P_((5.4, 26), (16.4, 26), (14.6, 23.4), (11.0, 19.8), (7.4, 23.2))
    stream = taper([(10.8, 13.6), (10.7, 17.4), (10.9, 21)], 1.6, 1.2)
    air = hollow.difference(U(top_sand, heap, stream))
    return [('b', U(top, bot, posts, glass)), ('k', air)]


def paw_mark(red):
    """A section mark: a rat's forepaw pointing, as a printer's hand; dipped in red for
    the Palette."""
    reseed(304)
    arm = taper([(-1, 15), (7, 13.4), (13, 12.2)], 7.0, 6.2)
    palm = S((10, 9), (16, 7.6), (21, 9.4), (21.4, 14.4), (16, 16.6), (10.4, 16.2))
    fingers = [taper([(19, 9.6), (26, 7.6), (32.6, 7.4)], 3.4, 1.4), taper([(20, 12.4), (27, 12.0), (31.0, 13.2)], 3.2, 1.3),
               taper([(18.6, 15.0), (23.4, 17.6), (25.6, 20.4)], 3.0, 1.2), taper([(15.6, 8.4), (19, 4.4), (22.4, 3.4)], 2.8, 1.1)]
    claws = [taper([(32.2, 7.4), (35.2, 8.4), (36.4, 10.2)], 1.4, .2), taper([(30.6, 13.1), (33.0, 14.6), (33.6, 16.4)], 1.3, .2),
             taper([(25.4, 20.2), (26.0, 22.6), (25.2, 24.0)], 1.2, .2), taper([(22.2, 3.4), (24.6, 3.6), (25.8, 5.2)], 1.1, .2)]
    hand = U(arm, palm, *fingers)
    cuts = G((1, 14.8, 8, 13.4, 1.1, -.2), (12.6, 11.6, 17.6, 10.6, 1.0, -.3))
    L = [('b', hand), ('k', cuts.intersection(hand.buffer(-.6)))]
    L.append(('r' if red else 'b', U(*claws)))
    if red:
        L.append(('r', U(*[f.intersection(ell(e[0], e[1], 3.4, 3.4)) for f, e in zip(fingers, [(32, 7.4), (30.6, 13.1), (25.4, 20), (22.2, 3.6)])])))
    return L


@piece([-3, -2, 42, 28])
def mark_paw():
    return paw_mark(False)


@piece([-3, -2, 42, 28])
def mark_paw_red():
    return paw_mark(True)


# ------------------------------------------------------------------ the ESC: the swarm at the edge
# swarm.py: the small rats that gnaw between the great heads (the HUD head on a low body,
# lit only from the street) and the eyes in the black behind them. gnaw_menu.gd prints
# them all into one atlas. swarm_bite0-2: shut on the street, wide, a scrap torn off;
# 3-5 the slit-eyed kin. swarm_climb0-1 reared up and reaching, 2-3 the kin. dark_*: a
# pair of eyes (front, wide-set, turned to the street), _h half shut, _lit with the
# lit rim of an ear, a cheek, a snout.
BITE_BOX = [-55, -13, 213, 89]
CLIMB_BOX = [-12, -34, 142, 150]
DARK_BOX = [-14, -5, 28, 10]
DARK_LIT_BOX = [-14, -17, 37, 31]
SWARM_KIN = [dict(), dict(eye='eye_slit', ear='ear_low', worn={'un': 3, 'lf': 2}, scars=2)]
SWARM_BITES = [(0, dict(open_=6.0, nod=5.0, eye='eye_narrow', tongue='tongue_flat', whisk='whisk1'), False),
               (1, dict(open_=62.0, nod=-4.0), False),
               (0, dict(open_=30.0, nod=1.0), True)]
SWARM_CLIMBS = [(0, dict(open_=44.0, nod=-2.0)), (1, dict(open_=22.0, nod=2.0, whisk='whisk1'))]

for _kin in range(2):
    for _j, (_st, _jaw, _scrap) in enumerate(SWARM_BITES):
        def _mks(st=_st, jaw=_jaw, scrap=_scrap, kin=_kin, j=_j):
            k = dict(SWARM_KIN[kin])
            if kin and 'eye' in jaw:
                k.pop('eye')
            return swarm.figure('bite', st, jaw, k, scrap, seed=j + 3 * kin)
        _mks.__name__ = 'swarm_bite%d' % (_j + 3 * _kin)
        piece(BITE_BOX)(_mks)
for _kin in range(2):
    for _j, (_st, _jaw) in enumerate(SWARM_CLIMBS):
        def _mkc(st=_st, jaw=_jaw, kin=_kin, j=_j):
            return swarm.figure('climb', st, jaw, SWARM_KIN[kin], seed=10 + j + 2 * kin)
        _mkc.__name__ = 'swarm_climb%d' % (_j + 2 * _kin)
        piece(CLIMB_BOX)(_mkc)
for _kind in ['front', 'wide', 'turn']:
    for _lit in [False, True]:
        for _lid, _sfx in [(1.0, ''), (0.45, '_h')]:
            def _mke(kind=_kind, lit=_lit, lid=_lid):
                reseed(200)
                return swarm.eyes_layers(kind, lid, lit)
            _mke.__name__ = 'dark_%s%s%s' % (_kind, '_lit' if _lit else '', _sfx)
            piece(DARK_LIT_BOX if _lit else DARK_BOX)(_mke)


# ------------------------------------------------------------------ export
ROLE = {'k': 'INK', 'b': 'BONE', 'r': 'RED', 'y': 'CROWN', 'd': 'DARK', 'g': 'GREY', 'h': 'RIM'}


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
    dest = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'menus', 'menu_cuts.gd'))
    L = ['## Generated by docs/work/modes/endless/playtest4/menus/src/menus.py: the title\'s and the',
         '## ESC menu\'s cut pieces as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, y crown, d dark, g grey, h the bone rim under a small rat.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


if __name__ == '__main__':
    export()
