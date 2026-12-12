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
import title_cuts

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
# TITLE2: the title's drawings are the lean body (lead.lean_figure), long and low, set on
# the peak at lead.LEAN_FEET (title_page.gd LEAD_FEET). LEAD_NECK and LEAD_FEET stay the
# old body's: the Telling (story.py) places its rat by them.
crown_at = lead.crown_at
LEAD_NECK = lead.NECK     # where the neck lies on the body
LEAD_FEET = lead.FEET
# The head's turn toward each menu word (title_page.gd's HEAD_TURNS, drawn mirrored).
LEAD_TURNS = [-6.0, -11.0, -16.0, -21.0]
LEAD_REST = dict(open_=52.0)
LEAD_HISS = dict(open_=66.0, nod=-4.0, eye='eye_narrow', whisk='whisk1')
LEAD_BOX = [-154, -24, 328, 182]


def lead_drawing(turn, breath=0.0, hiss=False):
    """TITLE2: the lean rat (lead.lean_figure), crouched to spring."""
    return lead.lean_figure(breath, LEAD_HISS if hiss else LEAD_REST, -turn, crown=True, hiss=hiss)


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
    """A rising moon. Its bitten edge and seas are lit from the upper left."""
    reseed(191)
    def arc(radius, start, end, width, x=200, y=200, stretch=1):
        a = np.radians(np.linspace(start,end,24))
        return title_cuts.sliver(np.stack([x + radius*np.cos(a),y + stretch*radius*np.sin(a)],axis=1),width)
    disc = poly([(200 + math.cos(a)*r,200 + math.sin(a)*r) for a,r in
                 [(i*math.tau/164,188+R.uniform(-1.3,1.3)) for i in range(164)]])
    edge = U(*[arc(*it) for it in [(182,77,124,3),(184,133,170,5),(178,128,154,2.4),
                 (184,183,226,2),(181,233,269,3),(183,269,327,1.8),(180,318,372,5),
                 (172,-27,34,2),(184,19,64,7),(176,10,53,4)]])
    seas = []
    # Shadowed crater floors with a bright lip on the opposite side. The
    # ellipses flatten and roll as the surface curves away from the viewer.
    for x,y,r,t,rot in [(54,149,24,.56,-63),(68,111,8,.64,-52),(84,144,6,.79,-45),
                        (124,60,21,.47,-23),(153,62,7,.55,-12),(161,50,5,.65,-10),
                        (218,55,12,.62,8),(247,59,20,.61,21),(37,215,14,.48,92),
                        (69,254,10,.68,66),(57,232,4,.6,77),(257,186,22,.86,84),
                        (275,211,8,.82,67),(233,204,6,.78,56),(353,122,13,.44,64),
                        (153,184,15,.9,-18),(166,202,5,.9,12),(147,207,3,.8,-5),
                        (197,218,6,.83,-29),(208,211,3,.8,16)]:
        floor = ell(x,y,r*.89,r*t*.88)
        crescent = floor.difference(ell(x-r*.11,y+r*t*.27,r*.78,r*t*.76))
        lips = U(arc(r*1.1,7,179,r*.12,x,y,t),arc(r*1.28,30,138,r*.09,x,y,t),
                 arc(r,199,292,r*.105,x,y,t),arc(r*.65,219,315,r*.1,x,y,t))
        seas.append(M(U(lips,crescent),rot=rot,o=(x,y)))
    # A last strip of cloud hangs on the far limb.
    upper = S((379,144,'c'),(352,142),(303,142,'c'),(331,137),(326,135,'c'),
              (356,132),(370,134))
    return [('b',disc),('k',U(edge,*seas,upper).intersection(disc))]


# ------------------------------------------------------------------ the tree, the Hanged King, the crows
# TITLE2: the gallows oak and its ravens are cut in title_cuts.py. The tree's foot is its
# origin, in page units (the title draws it at 1:1); title_page.gd's TREE_ROPE and
# PERCHES come from title_cuts.TREE_ROPE and title_cuts.perches().
TREE_ROPE = title_cuts.TREE_ROPE


def twig(pts, w0, seed, forks=2):
    """A branch that tapers to a ragged point, with a fork or two off it (the first
    title tree's; the Telling's plate 5 still cuts its bough with it)."""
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


@piece(title_cuts.TREE_BOX)
def tree():
    """A dead oak on the hill, black against the moon: a squat twisted trunk on gripping
    roots, the gallows limb thrown out level to the left for the King's rope, the crown
    clawing up, a crooked arm out on the night. The moon's light only where it stands on
    the dark."""
    return title_cuts.tree_layers()


@piece([-60, -10, 120, 300], True)
def king():
    """Head fallen towards the left shoulder, empty sleeves and a split, ermine-lined mantle."""
    reseed(620)
    line = taper([(0,-5),(.7,21),(-.8,53),(2,76)],3.8,3)
    knot = S((-5,61),(3,56),(8,62),(5,74),(-1,82),(-8,77))
    # A folded sack pulled over the whole head, gathered below the jaw.
    sack = S((-40,50,'c'),(-29,55),(-12,51),(-3,53),(10,48,'c'),(5,68),
             (8,78),(5,89,'c'),(14,101,'c'),(1,100,'c'),(-9,108,'c'),
             (-20,103,'c'),(-34,105,'c'),(-26,91,'c'),(-39,83),(-39,68))
    sack = affinity.rotate(sack,-17,origin=(-9,90))
    band = S((-26,94),(-8,88),(5,83),(8,89),(-23,100))
    cloak = S((-15,94),(-24,109),(-21,141),(-17,161),(-23,188),(-41,216,'c'),
              (-30,212,'c'),(-50,233,'c'),(-29,226,'c'),(-33,245,'c'),(-17,224,'c'),
              (-12,237,'c'),(-3,221,'c'),(7,228,'c'),(13,203,'c'),(19,241,'c'),
              (25,229,'c'),(36,250,'c'),(30,214,'c'),(46,233,'c'),(35,202),
              (22,166),(19,133),(27,108),(18,94),(5,86))
    sleeve = S((16,96),(29,102),(33,123),(32,139,'c'),(40,162,'c'),(34,159,'c'),
               (41,173,'c'),(27,169),(19,142))
    far = S((-17,103),(-28,113),(-32,137),(-30,155),(-37,174,'c'),(-23,167),(-15,135))
    hand = P_((30,164),(32,183),(29,193),(34,190),(36,202),(38,192),(41,199),
              (40,189),(45,193),(38,183),(35,166))
    legs = U(S((-17,205),(-6,199),(-6,226),(-14,252),(-9,266,'c'),(-10,272),
               (-22,264),(-26,257),(-22,252),(-22,231)),
             S((2,202),(13,206),(13,228),(6,257),(6,271),(1,280),(-4,274),(-4,260),(0,230)))
    ink = U(line,knot,sack,band,cloak,sleeve,far,hand,flip(hand,x=2),legs)
    light = G((-45,64,-15,54,3.8,-1),(-42,68,-31,88,4,2),(-35,70,-20,90,3.6,2),
              (-24,62,-10,86,2.4,1),(-11,58,-4,82,3.6,-2),(-41,70,-33,66,2),(-38,75,-31,71,2),(-35,79,-28,75,2),(-31,83,-25,79,2),(-27,88,-22,83,1.8),
              (-25,96,6,85,3.2,1.2),(-25,100,5,89,2.1,1.5),(-15,97,-15,105,2.3),
              (-4,92,3,99,2.1),(1,61,6,60,2,1),(1,67,6,64,2,1),(1,71,5,69,1.8),
              (-15,100,21,99,4,11),(-11,106,14,109,2,5),(21,102,31,135,3,-3),
              (29,116,31,128,1.9),(23,132,34,162,3,3),(30,148,34,155,1.5),
              (-25,119,-28,152,2.4,1),(-17,123,-13,162,3,-1),(10,114,10,153,4,5),
              (-19,156,18,151,3,6),(-16,161,13,158,1.7,3),(-12,168,-29,213,5,-4),
              (-5,169,-17,220,3.5,-2),(10,161,28,227,4,4),(18,167,35,209,2.6,2),
              (4,170,3,211,2.7,-1),(-17,229,-20,256,2,1),(6,232,1,266,2,-1),
              (30,175,35,187,1.7),(1,8,2,26,1.1))
    return [('k',ink),('b',light.intersection(ink.buffer(-.8)))]


@piece(title_cuts.CROW_BOX, True)
def crow_perch0():
    """Hunched on the bough, watching."""
    return title_cuts.crow_layers('sit')


@piece(title_cuts.CROW_BOX, True)
def crow_perch1():
    """Thrown forward, the beak wide: a caw, the gape red."""
    return title_cuts.crow_layers('caw')


@piece(title_cuts.CROW_BOX, True)
def crow_perch2():
    """Bowed over the bough, wings half raised, peering down at the King."""
    return title_cuts.crow_layers('mantle')


for _i in range(4):
    def _mkc(i=_i):
        return title_cuts.crow_fly_layers(i)
    _mkc.__name__ = 'crow_fly%d' % _i
    piece(title_cuts.FLY_BOX, True)(_mkc)


# Separate from the transition's overhead flight prints.
for _i in range(6):
    def _mkflight(i=_i):
        return title_cuts.title_flight(i)
    _mkflight.__name__ = 'raven%d' % _i
    piece(title_cuts.FLY_BOX, True)(_mkflight)


# ------------------------------------------------------------------ the city
# A compact strip centred on the sole church. The page places it behind the tree.
CITY_CX = 572
CITY_Y = 28
BELL_X = CITY_CX - 302
BELL_Y = 246


@piece([0,0,625,550])
def city():
    """Stone belfry and nave silhouetted against the scalloped, moonlit edge of a bank."""
    reseed(97)
    def lancet(x,y,h,w):
        return S((x,y,'c'),(x+w,y+1.55*w),(x+w,y+h,'c'),(x-w,y+h,'c'),(x-w,y+1.55*w))
    def cross(x,y,s):
        return P_((x-2*s,y),(x+2*s,y),(x+2*s,y+8*s),(x+8*s,y+8*s),
                  (x+8*s,y+12*s),(x+2*s,y+12*s),(x+2*s,y+29*s),(x-2*s,y+29*s),
                  (x-2*s,y+12*s),(x-8*s,y+12*s),(x-8*s,y+8*s),(x-2*s,y+8*s))
    cloud = S((-150,446,'c'),(-128,396),(-139,386),(-120,363),(-119,325),(-92,299),
              (-105,274),(-85,243),(-91,207),(-64,181),(-59,136),(-29,134),
              (-4,118),(44,126),(71,152),(161,193),(213,308),(273,414),(231,526))
    clouds = U(cloud,ell(-83,303,36,32),ell(-55,194,41,38),ell(-11,155,48,35),
               ell(-99,374,34,28),ell(-56,282,50,53))
    # Keep the cloud on the left of the moon and out of the hanging figure.
    clouds = clouds.intersection(P_((-175,100),(115,100),(149,487),(-173,495)))
    clouds = clouds.intersection(S((-168,106),(55,120),(91,172),(85,211),
                       (107,232),(98,268),(118,318),(111,359),(144,395),
                       (125,498),(-192,509)))
    sky = G((-94,226,-14,214,3,-2),(-123,346,-36,337,5,-2),(-118,351,-81,347,2),
            (-145,402,-57,390,5),(-92,291,-11,284,2),(-82,295,-23,291,1.8))
    for x,y,r in [(-83,303,36),(-55,194,41),(-11,155,48),(-99,374,34)]:
        sky=U(sky,*[G((x-r+w,y+9,x+4,y-r*.74+w,2.5,-r*.28)) for w in (5,12)])
    tower = P_((-60,502),(-56,361),(-68,349),(-68,340),(-61,338),(-61,175),(-71,169),
               (-72,163),(-56,157),(-51,133),(-40,154),(-6,66),(-2,56),(40,153),
               (53,122),(57,157),(72,162),(69,172),(62,176),(62,338),(70,341),
               (68,351),(57,363),(64,501))
    nave = P_((-196,563),(-196,479),(-112,442),(-90,369),(-79,400),(-44,363),
              (0,334),(42,367),(96,406),(119,351),(147,437),(254,498),(256,548))
    belfry = U(tower,nave,cross(-3,35,1.3),cross(118,335,.9),cross(-91,352,.8))
    opening = lancet(0,177,154,46)
    beam = P_((-49,242),(47,241),(48,250),(-47,250))
    tracery = U(lancet(0,194,32,8),lancet(-16,213,17,5),lancet(16,213,17,5))
    # Six lancets below the sill, stone shafts and an eight-light rose.
    glass = [ell(0,408,6)]
    for i in range(8):
        glass.append(M(lancet(0,383,15,4.4),rot=45*i,o=(0,408)))
    for x in (-117,-97,-78,78,97,117):
        glass.append(lancet(x,440+abs(x)*.12,51,5.5))
    for x in (-37,-20,-6,8,24,39):
        glass.append(lancet(x,461+abs(x)*.28,62,4.8))
    glints = G((-6,67,-49,157,4,-3),(0,72,35,153,6,3),(3,98,22,157,3,-1),
               (-8,110,-6,155,2),(-69,162,69,163,3,-1),(-63,169,61,170,2),
               (-53,134,-52,154,3),(53,131,52,156,3),(-57,186,-56,308,3,1),
               (56,179,56,335,4,-1),(51,217,52,332,2.4),(44,345,69,343,3),
               (-67,345,-33,344,3),(-83,408,1,345,4,-2),(0,346,107,427,5,2),
               (5,357,95,428,2),(58,404,58,514,4),(-56,409,-54,499,3),
               (109,404,120,360,3),(122,367,143,437,4),(-146,464,-93,424,3),
               (145,446,210,485,3),(150,461,190,486,2),(-14,144,-2,111,2))
    stone = U(*[G((x,y,x+R.uniform(5,12),y+R.uniform(-1,1),R.uniform(1.6,2.8)))
                for x,y in [(-56,192),(-57,202),(45,190),(49,200),(-49,391),(-40,405),
                            (40,416),(35,423),(23,443),(-39,447),(-53,321),(47,325)]])
    light = U(*glass,glints,stone,opening.difference(U(beam,tracery)))
    ink = U(belfry,beam)
    sky = sky.intersection(clouds).difference(ink)
    layers = [('b',U(clouds,ink.buffer(1.8).intersection(P_((-143,24),(165,24),(164,449),(-152,458))))),('k',U(ink,sky.difference(Point(302,256).buffer(243)))),('b',ell(0,408,29).difference(ell(0,408,26))),('b',light.intersection(ink))]
    return ML(layers,dx=BELL_X,dy=-CITY_Y)


# TITLE2: the bells are bronze, hung by their headstocks from the frame head across the
# opening and swung on it (title_cuts.bell_layers); struck when Play is chosen. The eye
# that was on their waists is gone.
@piece(title_cuts.BELL_BOX, True)
def bell():
    return title_cuts.bell_layers(False)


@piece(title_cuts.BELL_BOX, True)
def bell_struck():
    return title_cuts.bell_layers(True)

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
