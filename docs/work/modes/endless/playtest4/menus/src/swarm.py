"""The swarm at the ESC menu's torn edge (gnaw_menu.gd), for menus.py: the small rats that
gnaw between the five great heads and the eyes that look out of the black behind them.

The small rats are the HUD health mark's head (head.py, cut for cut, as the great heads
and the Lead Rat are) on a low body cut in the Lead Rat's hard hand (lead.py), joined
through a furred neck, one black mass a drawing. They face the street (+x). The street
is the light: a bone rim is lifted only along the edges that face it (up and to the
right) and runs out to nothing round the turn, so a rat on the paper is a black figure
and a rat half in the black shows only its lit edge, its slivers, its eye and its mouth.

The eyes are pairs of red knife cuts looking out of the dark; some have the lit edge of a
snout, a cheek and an ear beside them. Units are the body's: facing +x, the ground at
y = 62; an eye pair is cut about 24 units across."""
import math, random
from shapely.geometry import Point
from shapely import affinity
from kit import *
import head as health
from lead import lit_rim, turn_pt
from rats import paw

LIGHT = (0.78, -0.62)          # the way to the street's light, on the page
HEAD_K = 0.3                   # health mark units to body units
NECK_H = (30.0, 150.0)         # the health mark's point that sits on the neck


def lit_edge(shape, w=2.2, seed=1, breaks=5):
    """The bone rim on the lit side: the silhouette moved `w` toward the light, less the
    silhouette, so it is fattest where the edge faces the street and runs out to nothing
    round the turn; broken by a few nicks."""
    lx, ly = LIGHT
    moved = affinity.translate(shape, lx * w, ly * w)
    edge = moved.difference(shape.buffer(.25))
    r = random.Random(seed)
    x0, y0, x1, y1 = shape.bounds
    nicks = []
    for _ in range(breaks):
        cx, cy = r.uniform(x0, x1), r.uniform(y0, y1)
        a = r.uniform(0, math.pi)
        l = r.uniform(2.0, 4.5)
        nicks.append(gouge((cx - math.cos(a) * l, cy - math.sin(a) * l), (cx + math.cos(a) * l, cy + math.sin(a) * l), r.uniform(1.6, 2.6)))
    if nicks:
        edge = edge.difference(U(*nicks))
    return edge.simplify(.2)


# ------------------------------------------------------------------ the bodies
def body_bite(step=0):
    """Hunched low and stretched to the street, the rump high, the forepaws thrown out
    onto the paper, the hind legs bunched to drive. step 0/1: the forepaws planted, then
    dragged back with what they tore. Returns (ink, light, neck, turn)."""
    reseed(140 + step)
    pts = spline([(86, 34, 'c'), (74, 22), (58, 14), (40, 12), (24, 18), (12, 30), (6, 44), (10, 56), (24, 61), (42, 60), (58, 58), (72, 55), (84, 48)])
    smooth = poly(pts)
    body = furred(pts, 3.4, 4.8, .95, [(.04, .46)], jitter=.8)
    if step == 0:
        reach = [((80, 48), (94, 56), (108, 60), (109, 60, 1.05, -6)), ((74, 50), (86, 58), (97, 63), (98, 63, .9, 6))]
    else:
        reach = [((80, 48), (90, 57), (99, 63), (100, 63, 1.05, 12)), ((74, 50), (81, 59), (87, 65), (88, 65, .9, 24))]
    fore = [U(taper([a, b, c], 8.6, 3.6), paw(*p)) for a, b, c, p in reach]
    thigh = ell(22, 42, 18, 15, -26)
    hind = U(taper([(26, 52), (34, 60), (46, 63)], 10, 4.2), paw(47, 63, .95, 2))
    hind2 = U(taper([(10, 52), (12, 61), (22, 64)], 7.5, 3.4), paw(23, 64, .8, 6))
    tail = taper([(8, 44), (-6, 46), (-20, 40), (-34, 42), (-46, 52), (-50, 64), (-44, 72)], 7.5, .7)
    ink = U(body, thigh, hind, hind2, tail, *fore)
    rim_ = lit_rim(smooth, LIGHT, 3.2, 141 + step, .35, run=(22, 52), gap=(10, 22))
    back = G((34, 18, 20, 36, 2.6, -2.2), (56, 18, 50, 28, 1.7, -.8))
    thigh_cut = U(gouge((10, 32), (8, 50), 2.4, -4), gouge((20, 30), (36, 34), 1.5, -1.4))
    arm_cut = G((82, 50, 94, 56, 1.3, -.8))
    rings = G((-8, 43.5, -8, 49, 1.2), (-24, 38.5, -25, 44, 1.1), (-40, 44, -42, 49, 1.0))
    bone = U(rim_.difference(thigh.buffer(1.5)), back, thigh_cut, arm_cut)
    light = [('b', bone.intersection(ink.buffer(-.7))), ('b', rings.intersection(tail.buffer(-.3)))]
    return ink, light, (84, 40), 16.0


def body_climb(step=0):
    """Reared up the side of something toward the light, the back bowed, the forepaws
    hooked over the top, the hind legs shoving apart, the tail hanging in an S. step 0/1:
    which forepaw reaches. Returns (ink, light, neck, turn)."""
    reseed(150 + step)
    pts = spline([(72, 10, 'c'), (60, 4), (44, 8), (28, 18), (16, 32), (10, 48), (14, 62), (26, 66), (38, 58), (50, 46), (62, 34), (74, 22)])
    smooth = poly(pts)
    body = furred(pts, 3.4, 4.6, .95, [(.03, .46)], jitter=.8)
    up = (82, -6) if step == 0 else (78, 0)
    up2 = (90, 6) if step == 0 else (94, -2)
    fore = U(taper([(68, 22), (77, 9), up], 8.2, 3.6), paw(up[0] + 1, up[1], 1.0, -66 if step == 0 else -50))
    fore2 = U(taper([(72, 30), (83, 20), up2], 7.2, 3.2), paw(up2[0] + 1, up2[1], .9, -30 if step == 0 else -52))
    thigh = ell(22, 50, 16, 14, -52)
    hind = U(taper([(24, 60), (34, 70), (46, 74)], 9.5, 4.0), paw(47, 74, .95, 6 if step == 0 else -8))
    hind2 = U(taper([(12, 58), (4, 68), (6, 80)], 7.4, 3.2), paw(7, 81, .85, 60))
    tail = taper([(12, 60), (2, 66), (-6, 78), (-2, 92), (8, 100), (10, 112)], 7.2, .7)
    ink = U(body, fore, fore2, thigh, hind, hind2, tail)
    rim_ = lit_rim(smooth, LIGHT, 3.1, 151 + step, .35, run=(22, 52), gap=(10, 22))
    back = G((40, 14, 26, 32, 2.4, -2), (58, 10, 50, 20, 1.6, -.8))
    thigh_cut = gouge((12, 42), (14, 60), 2.2, -3)
    rings = G((-1, 69, 3, 72, 1.1), (-5, 86, -1, 87, 1.0), (4, 98, 6, 102, .9))
    bone = U(rim_.difference(thigh.buffer(1.5)), back, thigh_cut)
    light = [('b', bone.intersection(ink.buffer(-.7))), ('b', rings.intersection(tail.buffer(-.3)))]
    return ink, light, (71, 22), -22.0


BODIES = {'bite': body_bite, 'climb': body_climb}


def figure(body='bite', step=0, jaw=None, kin=None, scrap=False, seed=0):
    """A whole small rat in one print: the body, the health mark's head on its neck, the
    lit rim. Returns [(role, geometry), ...] with the rim ('h') first."""
    ink, light, nk, turn = BODIES[body](step)
    spec = dict(jaw or {})
    spec.update(kin or {})
    turn += spec.pop('turn', 0.0)
    reseed(170 + seed)
    H, _ = health.pose_layers(**spec)
    k = HEAD_K
    to = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, k, k, origin=NECK_H), nk[0] - NECK_H[0], nk[1] - NECK_H[1]), turn, origin=nk)
    H = [(r, to(g)) for r, g in H if not g.is_empty]
    if scrap:
        # a scrap of the street torn off, in the front teeth
        c = to(Point(214, 136)).coords[0]
        bit = affinity.translate(affinity.scale(P_((-10, -5), (4, -9), (13, -3), (9, 6), (-4, 8), (-11, 3)), .55, .55, origin=(0, 0)), *c)
        H += [('k', bit.buffer(1.2)), ('b', bit)]
    head_ink = U(*[g for r, g in H if r == 'k'])
    nape = turn_pt((nk[0] - 8, nk[1] - 5), turn, nk)
    throat = turn_pt((nk[0] + 10, nk[1] + 2), turn, nk)
    neck = furred(spline([(nk[0] - 18, nk[1] + 14), nape, (nk[0] + 2, nk[1] - 8), throat, (nk[0] + 12, nk[1] + 14), (nk[0] - 2, nk[1] + 18)]),
                  3.6, 3.8, .9, [(.08, .5)], jitter=.6)
    neck_cut = gouge(turn_pt((nk[0] - 2, nk[1] - 5), turn, nk), (nk[0] - 11, nk[1] + 8), 1.9, -1)
    mass = U(ink, neck)
    out = [('k', mass)]
    out += [(r, g.difference(head_ink.buffer(.4))) for r, g in light]
    out.append(('b', neck_cut.intersection(mass.buffer(-.7)).difference(head_ink.buffer(.4))))
    out += H
    whole = U(mass, *[g for r, g in H])
    out = [('h', lit_edge(whole.buffer(.6).buffer(-.6), 2.4, 160 + step + 7 * seed))] + out
    # printed at most 1.3 px a unit: no point finer than a quarter of a unit is kept
    return [(r, g.simplify(.25)) for r, g in out]


# ------------------------------------------------------------------ the eyes
def almond(cx, cy, w, h, inner=1, drop=0.3, lid=1.0, tilt=0.0):
    """One eye: a knife-cut almond, its inner corner (toward the nose: +x for inner = 1)
    dropped by `drop` of its height so the brow falls toward the nose. lid < 1 shuts it
    from above: the top cut straight across."""
    # two arcs meeting in points at the corners: the upper one high toward the outer
    # corner (the brow), the lower one shallow; a lid flattens the upper arc to a line
    yo, yi = -0.1 * h, drop * h
    up = 0.62 * h * (2.0 * lid - 1.0)
    down = 0.40 * h * (0.45 + 0.55 * lid)
    n = 7
    top = []
    bot = []
    for k in range(n + 1):
        t = k / n
        x = (t - 0.5) * w
        y = yo + (yi - yo) * t
        top.append((x, y - up * math.sin(math.pi * t ** 0.8) ** 0.85))
        bot.append((x, y + down * math.sin(math.pi * t ** 1.15)))
    g = P_(*(top + bot[::-1][1:-1]))
    if inner < 0:
        g = affinity.scale(g, -1, 1, origin=(0, 0))
    if tilt:
        g = affinity.rotate(g, tilt, origin=(0, 0))
    return affinity.translate(g, cx, cy)


# Pairs: (left eye x, y, w, h, tilt), (right eye ...), the slit pupils' height share.
PAIRS = {
    'front': ((-6.6, 0.0, 7.2, 3.9, -4), (6.9, 0.5, 7.8, 4.2, 5), 0.8),
    'wide': ((-8.6, 0.4, 8.0, 4.0, -7), (8.4, -0.3, 8.4, 4.4, 3), 0.8),
    'turn': ((-5.2, -0.6, 8.4, 4.6, -2), (5.6, -1.2, 5.6, 3.2, 8), 0.75),
}


def eye_pair(kind, lid=1.0, pupils=True):
    """Two eyes looking out of the dark, as (red, ink) geometry."""
    a, b, ph = PAIRS[kind]
    red = U(almond(a[0], a[1], a[2], a[3], 1, lid=lid, tilt=a[4]), almond(b[0], b[1], b[2], b[3], -1, lid=lid, tilt=b[4]))
    pupil = Polygon()
    if pupils and lid >= 1.0:
        pupil = U(ell(a[0] + .3, a[1] + .2, .55, a[3] * ph * .5, a[4]), ell(b[0] - .3, b[1] + .2, .55, b[3] * ph * .5, b[4]))
    return red, pupil.intersection(red)


def glint(kind):
    """The lit edge round a pair: what of a face catches the street's light at the edge
    of the dark. The right ear's rim, the cheek, the snout's ridge and the nose."""
    if kind == 'front':
        # facing out: the right ear's outer rim, the cheek under the right eye, the nose's tip
        ear = taper(spline([(11.0, -13.4), (14.6, -12.0), (16.0, -8.4), (14.6, -5.2)], closed=False, n=5), .3, .3, mid=1.9)
        cheek = gouge((12.8, 2.6), (10.4, 7.0), 1.5, -.7)
        nose = gouge((1.0, 9.6), (4.2, 8.4), 1.4, .3)
        return U(ear, cheek, nose)
    if kind == 'wide':
        ear = taper(spline([(13.2, -14.0), (17.4, -12.6), (19.0, -8.4), (17.2, -4.8)], closed=False, n=5), .3, .3, mid=2.1)
        cheek = gouge((15.2, 2.8), (12.2, 8.2), 1.6, -.8)
        nose = gouge((1.0, 10.8), (4.6, 9.4), 1.5, .3)
        return U(ear, cheek, nose)
    # turned to the street: the snout runs out to the right and its ridge takes the light
    ear = taper(spline([(-9.6, -13.6), (-5.4, -12.4), (-3.6, -8.6), (-4.8, -5.4)], closed=False, n=5), .3, .3, mid=1.8)
    ridge = taper(spline([(2.0, -3.6), (8.4, -2.6), (13.6, .2), (16.4, 2.8)], closed=False, n=5), .3, .3, mid=1.7)
    nose = gouge((16.6, 3.8), (18.6, 5.6), 1.4, .2)
    return U(ear, ridge, nose)


def eyes_layers(kind, lid=1.0, lit=False):
    red, pupil = eye_pair(kind, lid, pupils=lit)
    out = [('r', red), ('k', pupil)]
    if lit:
        out = [('b', glint(kind))] + out
    return out
