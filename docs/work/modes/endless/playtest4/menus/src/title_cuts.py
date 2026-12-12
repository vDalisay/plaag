"""The title's gallows oak, its crows and the bell (TITLE2, after the user's
playtest: "the tree and crows look goofy. The bells also look bad").

menus.py registers the pieces; this file only cuts them. Units are page units (720 to
the screen's height) for the tree, whose foot is its origin; the crows and the bells have
their own boxes, as before, so title_page.gd places them as it did.

How it is cut (the woodcut-art skill): one black mass first, the light lifted with a knife
where the moon behind catches an edge, longest at the turn and dying into the black; bark
in families that follow the grain; no even outline; no red but in a crow's open gape."""
import math, random
import numpy as np
from shapely.geometry import Polygon, Point, LineString, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity
from kit import *

# ------------------------------------------------------------------ shared knife work
# The moon as the tree sees it: its middle from the tree's foot, and its radius (menus.py
# MOON_R * MOON_SCALE). The foot stands 14 under the ridge, which differs a little with the
# page's width; this is the middle of the two sizes the game is played at.
MOON_C = (-176.0, -202.0)
MOON_RR = 188.0 * 1.3


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def sliver(line, w, prof=0.8):
    """A cut along an open polyline (array n x 2), w at its fattest, tapering to nothing
    at both ends (fat a third of the way in when prof < 1)."""
    line = np.asarray(line, float)
    if len(line) < 2:
        return Polygon()
    d = np.gradient(line, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    nr = np.stack([-d[:, 1], d[:, 0]], 1)
    u = np.linspace(0, 1, len(line))
    k = np.sin(np.pi * np.power(u, prof)) ** 0.8 * w * .5
    a = line + nr * k[:, None]
    b = line - nr * k[:, None]
    return poly([tuple(p) for p in a] + [tuple(p) for p in b[::-1]])


class Bough:
    """A limb along a spline through `pts`, `w` wide at each of them. Its two edges wobble
    apart (gnarl), a knot swells one side, and its end is a point or a break."""

    def __init__(self, pts, w, seed, end='point', knots=(), gnarl=0.07, n=12):
        r = random.Random(seed)
        self.r = r
        line = np.array(spline(pts, closed=False, n=n))
        seg = np.linalg.norm(np.diff(line, axis=0), axis=1)
        s = np.concatenate([[0], np.cumsum(seg)])
        self.length = s[-1]
        t = s / self.length
        st = np.array([s[min(i * n, len(s) - 1)] for i in range(len(pts))]) / self.length
        wid = np.interp(t, st, w)
        d = np.gradient(line, axis=0)
        d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
        nr = np.stack([-d[:, 1], d[:, 0]], 1)

        def edge():
            k1, k2 = r.uniform(0, 6.3), r.uniform(0, 6.3)
            return gnarl * (np.sin(s / r.uniform(14, 22) + k1) * .6 + np.sin(s / r.uniform(5.5, 8.5) + k2) * .4)
        el, er = 1 + edge(), 1 + edge()
        for tk, side, a, sk in knots:
            bump = a * np.exp(-((t - tk) / sk) ** 2)
            if side > 0:
                el = el + bump
            else:
                er = er + bump
        self.line, self.t, self.wid, self.nr, self.d = line, t, wid, nr, d
        self.left = line + nr * (wid * .5 * el)[:, None]
        self.right = line - nr * (wid * .5 * er)[:, None]
        cap = []
        if end == 'broken':
            # torn off: a jagged end, splinters longer on one side
            a, b = self.left[-1], self.right[-1]
            dd = d[-1]
            for j, f in enumerate([.22, .45, .63, .84]):
                p = a + (b - a) * f + dd * wid[-1] * (r.uniform(.15, .6) if j % 2 == 0 else r.uniform(-.35, -.05))
                cap.append(tuple(p))
        pts_ = [tuple(p) for p in self.left] + cap + [tuple(p) for p in self.right[::-1]]
        self.shape = poly(pts_)

    def at(self, t):
        """The middle line's point and width at t (0..1)."""
        i = int(np.clip(np.searchsorted(self.t, t), 0, len(self.t) - 1))
        return self.line[i], self.wid[i], self.nr[i], self.d[i]

    def run(self, t0, t1, o):
        """The middle line from t0 to t1, moved across by o (-1 right edge .. 1 left edge)."""
        m = (self.t >= t0) & (self.t <= t1)
        idx = np.nonzero(m)[0]
        if len(idx) < 3:
            return None
        return self.line[idx] + self.nr[idx] * (self.wid[idx] * .5 * o)[:, None]

    def lit_side(self, light):
        """+1 when the left edge (along the normal) faces `light` (a point) at the middle."""
        p, w, nr, d = self.at(.5)
        return 1.0 if float(np.dot(nr, np.array(light) - p)) > 0 else -1.0

    def bark(self, count, side, wmin, wmax, lmin, lmax, t0=.04, t1=.96, dark=.25, seed=0):
        """A family of bark cuts along the grain: dense and long at the lit edge (side),
        fewer and shorter toward the dark one, none past `dark` across it."""
        r = random.Random(seed or self.r.random())
        out = []
        for _ in range(count):
            # across: mostly near the lit edge
            o = side * (1 - r.random() ** .55 * (1 + dark))
            o = max(-.86, min(.86, o))
            k = clip((o * side + dark) / (1 + dark))     # 1 at the lit edge, 0 at the dark limit
            l = r.uniform(lmin, lmax) * (.45 + .55 * k)
            a = r.uniform(t0, t1 - l / self.length)
            seg = self.run(a, min(t1, a + l / self.length), o)
            if seg is None:
                continue
            seg = seg + r.uniform(-.5, .5)
            out.append(sliver(seg, r.uniform(wmin, wmax) * (.55 + .45 * k), r.uniform(.6, 1.0)))
        return U(*out) if out else Polygon()


def claw(base, ang, length, w0, curl, seed=0, n=7):
    """A hooked twig: out from `base` at `ang` (radians, page), bending by `curl` along its
    length so its tip hooks, tapering to a point."""
    r = random.Random(seed)
    pts = [base]
    a = ang
    step = length / n
    p = np.array(base, float)
    for i in range(n):
        a += curl / n * (.6 + .8 * i / n) + r.uniform(-.06, .06)
        p = p + step * np.array([math.cos(a), math.sin(a)])
        pts.append(tuple(p))
    return taper(pts, w0, .5, n=4)


def moon_rim(shape, w, seed, min_dot=.25, run=(18, 60), gap=(5, 16), step=2.0, centre=None, radius=None, outside=True):
    """Bone slivers inside `shape` along the edges that face the moon's middle, broken
    into runs that taper at both ends; only where the shape stands on the night (outside
    the disc), since on the moon itself the black needs no light."""
    centre = np.array(centre if centre is not None else MOON_C, float)
    radius = radius if radius is not None else MOON_RR
    r = random.Random(seed)
    out = []
    for p in polys(shape):
        ring = p.exterior
        ln = ring.length
        n = max(12, int(ln / step))
        pts = np.array([ring.interpolate(ln * i / n).coords[0] for i in range(n + 1)])
        ok, nrms = [], []
        for i in range(n):
            a, b = pts[i], pts[i + 1]
            dd = b - a
            l = np.linalg.norm(dd)
            if l < 1e-6:
                ok.append(False)
                nrms.append(np.zeros(2))
                continue
            nr = np.array([dd[1], -dd[0]]) / l
            mid = (a + b) / 2
            if p.contains(Point(*(mid + nr * 0.7))):
                nr = -nr
            nrms.append(nr)
            L = centre - mid
            dist = np.linalg.norm(L)
            L /= max(1e-6, dist)
            off = dist > radius + 3 if outside else True
            ok.append(float(nr @ L) > min_dot and off)
        i = 0
        while i < n:
            if not ok[i]:
                i += 1
                continue
            j = i
            while j < n and ok[j]:
                j += 1
            k = i
            while k < j:
                e = min(j, k + max(3, int(r.uniform(*run) / step)))
                if e - k >= 3:
                    line = np.array([pts[q] - nrms[min(q, n - 1)] * w * .6 for q in range(k, e + 1)])
                    out.append(sliver(line, w * r.uniform(.8, 1.15), r.uniform(.6, 1.0)))
                k = e + max(1, int(r.uniform(*gap) / step))
            i = j
    g = U(*out) if out else Polygon()
    return g.intersection(shape.buffer(-.4))


# ------------------------------------------------------------------ the gallows oak
# Where title_page.gd ties the King's rope (TREE_ROPE) and seats the perched crows
# (PERCHES: x, y, scale, drawing), from the tree's foot.
TREE_ROPE = (-292, -326)
TREE_BOX = [-470, -500, 720, 560]


def oak_parts():
    """The boughs of the oak, by name: a squat, twisted trunk on buttress roots that dive
    into the hill; the gallows limb thrown out to the left in angular elbows, level over
    the rope; the crown clawing up into the moon; a crooked arm out to the right on the
    night; dead stubs. Corners ('c') are the oak's elbows."""
    B = {}
    B['trunk'] = Bough([(4, 30), (-7, -14), (-23, -60), (1, -112), (-6, -166), (-38, -211), (-34, -244)],
                       [126, 112, 80, 72, 61, 64, 51], 701, knots=[(.3, -1, .16, .07), (.6, 1, .12, .06), (.86, -1, .14, .05)], gnarl=.08)
    B['root_l'] = Bough([(-14, -62), (-40, -50), (-62, -36, 'c'), (-82, -24)], [32, 22, 13, 5], 702, gnarl=.1)
    B['root_r'] = Bough([(22, -48), (46, -32), (64, -16, 'c'), (86, -2)], [30, 19, 10, 4], 704, gnarl=.1)
    B['root_r2'] = Bough([(10, -24), (30, -10), (42, 6)], [24, 13, 4], 705, gnarl=.1)
    B['gallows'] = Bough([(-22, -206), (-72, -259), (-135, -270), (-200, -313), (-250, -307), (-292, -339), (-344, -350, 'c'), (-392, -373), (-424, -396)],
                         [69, 54, 43, 35, 31, 26, 19, 13, 8], 706, end='broken', knots=[(.2, 1, .2, .05), (.46, -1, .12, .04), (.72, 1, .1, .04)], gnarl=.07)
    B['g_up'] = Bough([(-136, -284), (-150, -322, 'c'), (-136, -358), (-148, -388)], [18, 13, 9, 4], 713, gnarl=.08)
    B['leader'] = Bough([(-34, -236), (-46, -282, 'c'), (-30, -322), (-42, -362)], [44, 36, 30, 24], 707, knots=[(.55, 1, .16, .06)])
    B['crown_l'] = Bough([(-42, -352), (-76, -380, 'c'), (-92, -420), (-124, -440, 'c'), (-140, -468)], [25, 18, 13, 9, 4], 708, gnarl=.08)
    B['crown_m'] = Bough([(-90, -414), (-70, -446, 'c'), (-80, -474)], [11, 7, 3], 714, gnarl=.08)
    B['crown_r'] = Bough([(-38, -356), (-22, -396, 'c'), (-34, -430), (-14, -464)], [21, 14, 9, 4], 709, gnarl=.08)
    B['arm_r'] = Bough([(-2, -150), (38, -180, 'c'), (60, -226), (100, -244, 'c'), (128, -282), (142, -318)], [36, 28, 22, 16, 11, 7], 710, end='broken',
                       knots=[(.4, 1, .14, .05)], gnarl=.08)
    B['arm_up'] = Bough([(58, -224), (72, -268, 'c'), (58, -304), (68, -332)], [15, 10, 7, 3], 715, gnarl=.08)
    B['stub_l'] = Bough([(-16, -112), (-46, -124), (-70, -120)], [28, 20, 17], 711, end='broken', gnarl=.08)
    B['stub_r'] = Bough([(20, -80), (42, -91)], [20, 15], 712, end='broken', gnarl=.08)
    return B


def twig_hand(base, ang, length, w0, seed, n=3):
    """Crooked twigs out of a bough's end like the fingers of a hand: each bent once at a
    knuckle, uneven in length, tapering to a point."""
    r = random.Random(seed)
    out = []
    for k in range(n):
        a = ang + (k - (n - 1) / 2) * .5 + r.uniform(-.12, .12)
        l = length * r.uniform(.7, 1.1) * (1.0 if k != 1 else 1.15)
        knuckle = (base[0] + math.cos(a) * l * .45, base[1] + math.sin(a) * l * .45)
        a2 = a + r.choice([-1, 1]) * r.uniform(.3, .55)
        tip = (knuckle[0] + math.cos(a2) * l * .55, knuckle[1] + math.sin(a2) * l * .55)
        out.append(taper([base, knuckle + ('c',), tip], w0 * r.uniform(.85, 1.05), .5, n=4))
    return U(*out)


def oak_claws():
    """The boughs' ends: hands of crooked twigs, and a few bent twigs off the limbs."""
    return [
        twig_hand((-398, -377), -2.0, 44, 7, 1),
        twig_hand((-148, -386), -1.8, 40, 6, 2),
        twig_hand((-139, -466), -2.0, 34, 5, 3),
        twig_hand((-79, -472), -1.6, 30, 4.4, 4, 2),
        twig_hand((-15, -462), -1.2, 34, 5, 5),
        twig_hand((67, -330), -1.4, 34, 5, 6),
        twig_hand((-246, -326), -1.9, 34, 6, 7, 2),
        twig_hand((126, -280), -.7, 30, 6, 8, 2),
        twig_hand((-60, -122), 2.6, 22, 6, 9, 1),
    ]

def tree_layers():
    B = oak_parts()
    claws = oak_claws()
    # The right crown reaches over the black. Leave slits of sky between the
    # smaller returning limbs, and open the fork of the trunk to a long hollow.
    crooked = [
        ([(10,-163),(62,-190),(117,-184),(150,-206),(183,-205),(225,-224)],23),
        ([(109,-185),(148,-165),(183,-170),(216,-156)],11),
        ([(153,-206),(168,-243),(188,-256),(195,-294)],10),
        ([(168,-244),(158,-268),(165,-285)],5),
        ([(6,-180),(11,-106),(55,-70),(91,-50),(87,-34)],25),
        ([(34,-94),(62,-110),(92,-104),(123,-124)],10),
        ([(57,-109),(70,-132),(92,-149)],5),
        ([(-42,-301),(-20,-338),(21,-345),(46,-385),(95,-406)],23),
        ([(17,-345),(37,-335),(88,-360),(108,-398),(134,-410)],11),
        ([(44,-379),(38,-414),(51,-450)],8),
        ([(86,-360),(145,-361),(181,-390)],6),
        ([(-147,-318),(-184,-350),(-203,-390),(-247,-409),(-265,-446)],12),
        ([(-200,-386),(-173,-408),(-177,-443)],6),
        ([(-243,-408),(-282,-410),(-309,-397)],5),
        ([(-321,-344),(-347,-374),(-341,-402),(-376,-431)],9),
        ([(-352,-353),(-384,-350),(-401,-331),(-428,-345)],8),
        ([(-282,-337),(-303,-365),(-331,-375)],6),
        ([(-52,-239),(-117,-244),(-167,-267),(-200,-262)],14),
        ([(-189,-302),(-240,-292),(-257,-271)],8)]
    for j,(points,width) in enumerate(crooked):
        claws.append(taper(points,width,.4,mid=width*.47))
        if width >= 8:
            x,y = points[-2]
            dx,dy = np.subtract(points[-1],points[-2])
            claws.append(twig_hand((x,y),math.atan2(dy,dx)+(.68 if j%2 else -.65),31,4,63+j,2))
    ink = U(*[b.shape for b in B.values()], *claws)
    moon = MOON_C
    cuts = []
    # The trunk's bark: long ridges up its moon side, fissured by the grain, dying toward
    # the right; a second, sparser family on the right flank where the night is.
    tr = B['trunk']
    side = tr.lit_side(moon)
    cuts.append(tr.bark(26, side, 3.0, 4.6, 26, 70, .06, .97, .2, 31))
    cuts.append(tr.bark(9, -side, 2.2, 3.2, 14, 34, .1, .9, -.5, 32))
    # The boughs: a run or two along the top, the light catching their lit side.
    for name, (cnt, w0, w1, l0, l1) in {'gallows': (16, 2.6, 4.0, 20, 58), 'leader': (9, 2.6, 3.8, 18, 44), 'crown_l': (6, 2.2, 3.2, 16, 36),
                                         'crown_r': (5, 2.2, 3.0, 14, 30), 'arm_r': (8, 2.4, 3.4, 16, 40), 'stub_l': (4, 2.2, 3.2, 12, 26),
                                         'root_l': (4, 2.4, 3.4, 12, 26), 'root_r': (4, 2.2, 3.2, 12, 26), 'g_up': (3, 2.0, 2.8, 12, 24),
                                         'arm_up': (3, 2.0, 2.6, 12, 22)}.items():
        b = B[name]
        cuts.append(b.bark(cnt, b.lit_side(moon), w0, w1, l0, l1, .05, .95, .1, 40 + len(name) * 7))
    # A knot on the trunk: a split lens of black, its lips caught by the light, the grain
    # parting round it.
    kc = (-14, -146)
    knot = S((kc[0] - 3, kc[1] - 14, 'c'), (kc[0] + 2.4, kc[1] - 4), (kc[0] + 2.6, kc[1] + 6), (kc[0] - 1, kc[1] + 15, 'c'), (kc[0] - 5.4, kc[1] + 5), (kc[0] - 6, kc[1] - 5))
    ring = U(sliver(np.array([(kc[0] - 6, kc[1] - 18), (kc[0] - 10, kc[1] - 6), (kc[0] - 10, kc[1] + 6), (kc[0] - 5, kc[1] + 19)]), 3.4, .6),
             sliver(np.array([(kc[0] + 4, kc[1] - 9), (kc[0] + 6.4, kc[1]), (kc[0] + 5, kc[1] + 9)]), 2.2, .7))
    # The torn ends' raw wood: splinters of light in the break.
    torn = G((-432, -396, -424, -382, 2.6, .6), (148, -326, 140, -314, 2.2, -.4), (-86, -132, -80, -121, 2.4, .5), (57, -90, 54, -82, 1.8, .3))
    # The rope round the gallows limb: three turns cut across it, the knot under.
    rope = G((-300, -350, -292, -327, 2.6, -1.2), (-293, -351, -285, -328, 2.4, -1.0), (-286, -350, -279, -330, 2.2, -.8))
    # A split down the trunk where it forks: a black slit between two lips of light.
    split = U(G((-28, -232, -14, -176, 2.8, 2.0)), G((-21, -236, -6, -180, 2.0, 2.2)))
    bark = U(*cuts).difference(knot.buffer(5.4)).difference(rope.buffer(2.0))
    bark = U(bark, ring, torn, rope, split).intersection(ink.buffer(-1.6))
    bark = bark.difference(knot)
    # The moon's light on the edges that stand on the night.
    rim_ = moon_rim(ink, 3.0, 61, .2, run=(16, 54), gap=(6, 18))
    # Fine tips need daylight on both sides over the dark field.
    night = ink.buffer(1.65).difference(Point(*moon).buffer(MOON_RR-2))
    grain = G((2,-171,-17,-56,6,-14),(-21,-98,-29,-32,4,9),(-14,-116,-35,-42,2.7,8),
              (21,-163,68,-185,4,-4),(60,-185,131,-192,3,3),(-29,-317,21,-344,3,-3),
              (-198,-312,-249,-314,3.5,-9),(-198,-319,-232,-317,2,-4))
    return [('b',night),('k',ink),('b',U(bark,rim_,grain.intersection(ink.buffer(-1.5))))]


def perch_on(name, x, B=None):
    """The top of bough `name` at x: where a crow's feet go."""
    B = B or oak_parts()
    g = B[name].shape
    cut = g.intersection(LineString([(x, -600), (x, 200)]))
    ys = [c[1] for gg in getattr(cut, 'geoms', [cut]) for c in getattr(gg, 'coords', [])]
    return (x, min(ys) + 1.5) if ys else None


# The perched crows: bough, x, scale, drawing (0 hunched, 2 mantled), facing +x (1) or -x.
PERCH_PLAN = [('gallows', -223, .95, 0, 0), ('gallows', -101, .8, 0, 1), ('arm_r', 94, .94, 0, 0)]


def perches():
    """title_page.gd's PERCHES: [x, y, scale, drawing, flipped] from the tree's foot."""
    B = oak_parts()
    out = []
    for name, x, s, d, f in PERCH_PLAN:
        p = perch_on(name, x, B)
        out.append([p[0], round(p[1], 1), s, d, f])
    return out


# ------------------------------------------------------------------ the crows
# A crow is a raven of the gallows: a heavy beak as long as the head, a shaggy throat,
# the head sunk in the shoulders, ragged fingers to the wings, a long wedge of a tail.
# Perched ones face -x with their feet on y = 26 (title_page.gd lifts them by 26 onto
# the perch); flying ones are seen from below, flying toward -x.
CROW_BOX = [-72, -78, 144, 140]


def beak(gape=0.0):
    """The upper and lower beak in the head's frame (facing -x, root at x = -8): deep at
    the root, the ridge bowed down to a hooked point. gape opens it, degrees."""
    up = S((-7, -8.4), (-17, -7.2), (-27, -4.6), (-34.5, -0.6, 'c'), (-28, -1.6), (-17, -2.0), (-7, -1.0))
    lo = S((-7, -0.4), (-18, 0.0), (-30, 0.2, 'c'), (-19, 2.8), (-8, 4.8))
    if gape:
        up = affinity.rotate(up, gape * .3, origin=(-7, -1))
        lo = affinity.rotate(lo, -gape, origin=(-7, -1))
    return up, lo


def crow_head(gape=0.0, seed=1):
    """The head facing -x round (0, 0): a flat crown, the brow over the eye, the bristles
    over the beak's root, the throat's pointed hackles; and its cuts and red."""
    r = random.Random(seed)
    skull = S((-8, -8.6), (0, -10.6), (8, -9.2), (12.5, -3), (11, 5), (4, 9.6), (-5, 9.6), (-9, 4))
    up, lo = beak(gape)
    bristle = U(*[taper([(-5, -9 + i * 2.1), (-11 - i, -8.6 + i * 1.9), (-17 - i * 1.4, -7.2 + i * 1.5)], 2.8, .4, n=3) for i in range(3)])
    hack = []
    for i in range(5):
        x0 = -7 + i * 3.6
        hack.append(taper([(x0, 6 + i * .5), (x0 - 2.4, 11 + i), (x0 - 3.6 + r.uniform(-1, 1), 16.5 + i * 1.3 + r.uniform(-1.5, 2))], 4.6, .3, n=3))
    if gape:
        hack = [affinity.rotate(h, -gape * .5, origin=(-4, 6)) for h in hack]
    ink = U(skull, up, lo, bristle, *hack)
    # the beak's ridge caught by the moon, the eye a sliver under the brow, the nape
    ridge = affinity.rotate(sliver(np.array([(-8, -9.2), (-16, -8.2), (-24, -5.8), (-31, -2.4)]), 2.2, .45), gape * .3 if gape else 0, origin=(-7, -1))
    eye = sliver(np.array([(-3.6, -3.0), (-1, -4.6), (1.8, -3.4)]), 2.0, .7)
    nape = sliver(np.array([(1, -10.2), (7, -8.6), (11.4, -3.6), (12, 1)]), 2.4, .6)
    cuts = [ridge, eye, nape]
    if not gape:
        cuts.append(sliver(np.array([(-9, -0.4), (-17, -0.2), (-25, 0.2)]), 1.2, .5))
    red = Polygon()
    if gape:
        tip_u = affinity.rotate(Point(-27, -1.8), gape * .3, origin=(-7, -1))
        tip_l = affinity.rotate(Point(-27, 0.6), -gape, origin=(-7, -1))
        red = P_((-8, -1.2), (tip_u.x, tip_u.y), (tip_l.x, tip_l.y)).difference(up.buffer(.3)).difference(lo.buffer(.3))
    return ink, U(*cuts), red


def place(g, at, deg):
    return affinity.translate(affinity.rotate(g, deg, origin=(0, 0)), at[0], at[1])


def crow_feet(lx):
    """Two scaled legs and feet gripping the perch at y = 26, three talons forward."""
    legs = U(taper([(lx, 12), (lx - 1.6, 26)], 5.6, 3.6, n=3), taper([(lx + 8.4, 13), (lx + 7.6, 26)], 5.0, 3.4, n=3))
    toes = []
    for k, fx in enumerate((lx - 1.6, lx + 7.6)):
        for j, (dx, dy, cl) in enumerate([(-15, 1.6, .9), (-12, 4.4, 1.2), (-8, 6.0, 1.1)]):
            toes.append(claw((fx, 25.6), math.atan2(dy, dx), math.hypot(dx, dy) + 1.5, 3.2, -cl, 70 + j + k * 5))
        toes.append(claw((fx, 25.6), math.atan2(3.4, 8), 9.5, 3.0, .9, 80 + k))
    scales = G((lx - .6, 15, lx - 1.2, 21, 1.3), (lx + 8.2, 16, lx + 7.8, 22, 1.2))
    return U(legs, *toes), scales


def folded_wing(sh, tip, r):
    """The folded wing over the body from the shoulder to its point past the rump, its
    primaries crossing in ragged fingers; and its cuts: the edge, the coverts, the shafts."""
    sh, tip = np.array(sh, float), np.array(tip, float)
    d = tip - sh
    l = np.linalg.norm(d)
    d /= l
    n = np.array([-d[1], d[0]])
    P = lambda u, v, *c: tuple(sh + d * u * l + n * v) + c
    wing = S(P(0, 0), P(.12, -9), P(.4, -12), P(.66, -9.5), P(.86, -4.5), P(1.0, 0, 'c'), P(.86, 3), P(.6, 6.5), P(.3, 8.5), P(.08, 6))
    fingers = []
    for k in range(4):
        u0, u1 = .62 + k * .03, 1.0 + k * .045 + r.uniform(-.02, .02)
        v = -6 + k * 3.2
        fingers.append(taper([P(u0, v), P((u0 + u1) / 2, v * .8 + 1.2), P(u1, v * .4 + 2 + r.uniform(-1, 1))], 5.6, .5, n=3))
    ink = U(wing, *fingers)
    cuts = [sliver(np.array([P(.06, -6.4), P(.3, -9.6), P(.56, -9.4), P(.8, -5.4)]), 2.8, .55),      # the wing's edge
            sliver(np.array([P(.2, -1), P(.36, -2.6), P(.5, -2.2)]), 1.8, .6),                       # the coverts' row
            sliver(np.array([P(.52, 1.2), P(.7, -0.4), P(.92, 1.0)]), 2.2, .5),                      # a primary's shaft
            sliver(np.array([P(.66, 4.4), P(.84, 3.6), P(1.04, 4.4)]), 1.6, .5)]
    return ink, U(*cuts)


def crow_layers(pose):
    """A perched crow: 'sit' hunched and watching, 'caw' thrown forward with the beak wide,
    'mantle' bowed over the perch with its wings half raised, peering down."""
    r = random.Random({'sit': 630, 'caw': 631, 'mantle': 632}[pose])
    cuts, red = [], Polygon()
    if pose == 'sit':
        body = S((-28, -14), (-20, -25), (-6, -30), (8, -27), (18, -16), (25, -1), (30, 14, 'c'), (18, 20), (4, 22), (-12, 19), (-24, 9), (-30, -2))
        tail = poly([(18, 8), (34, 26), (46, 44), (40, 45), (45, 53), (31, 47), (19, 30), (12, 17)])
        hink, hcut, _ = crow_head(0, 1)
        at, deg = (-20, -25), -4
        wink, wcut = folded_wing((-8, -22), (44, 34), r)
        feet, fcut = crow_feet(-6)
        cuts += [G((-22, -6, -16, 12, 2.6, 1.8), (-26, -2, -24, 8, 1.4, .6))]        # the breast's light
    elif pose == 'caw':
        body = S((-30, -16), (-20, -28), (-4, -31), (10, -24), (19, -10), (25, 4), (30, 16, 'c'), (18, 21), (4, 22), (-12, 18), (-24, 8), (-31, -4))
        tail = poly([(18, 10), (36, 24), (50, 40), (44, 41), (50, 49), (34, 45), (20, 30), (12, 18)])
        hink, hcut, red = crow_head(22, 2)
        at, deg = (-30, -27), 22
        wink, wcut = folded_wing((-8, -24), (44, 30), r)
        feet, fcut = crow_feet(-6)
        cuts += [G((-24, -10, -18, 8, 2.4, 1.6))]
    else:
        body = S((-26, -6), (-16, -14), (0, -14), (14, -8), (28, 4), (38, 16), (42, 24, 'c'), (30, 22), (14, 21), (-2, 19), (-16, 12), (-26, 4))
        tail = poly([(30, 12), (48, 22), (62, 30), (58, 34), (64, 40), (50, 38), (38, 30), (28, 22)])
        hink, hcut, red = crow_head(0, 3)
        at, deg = (-32, -4), -30
        feet, fcut = crow_feet(-4)
        # the wings mantled: arched up off the shoulders like a cloak and falling behind,
        # the primaries hanging down past the tail in splayed, ragged fingers; the far
        # wing's arch shows over the near one
        wings, wcuts = [], []
        for side, (dx, dy, k) in enumerate([(0, 0, 1.0), (7, -9, .86)]):
            T = lambda x, y, *c: (dx + x * k, dy + y * k) + c
            arch = S(T(-8, -10), T(-6, -26), T(4, -40), T(20, -46), T(34, -42), T(44, -32), T(46, -20, 'c'), T(36, -14), T(26, -12), T(14, -8), T(2, -2))
            fan, fcuts = [], []
            for j in range(5):
                f = j / 4.0
                root = np.array(T(46 - 12 * f, -24 + 8 * f))
                fa = math.radians(64 + 26 * f + r.uniform(-4, 4))
                fl = (26 - 5 * f) * k * r.uniform(.9, 1.08) * [0.85, 1.0, 1.04, .96, .84][j]
                q = root + np.array([math.cos(fa), math.sin(fa)]) * fl
                m = (root + q) / 2 + np.array([1.4, -.6])
                fan.append(taper([tuple(root), tuple(m), tuple(q)], 6.2 * k, .6, n=4))
                if j in (1, 3) and side == 0:
                    fcuts.append(sliver(np.array([root + (q - root) * .1, m, root + (q - root) * .78]), 1.6, .5))
            wings.append(U(arch, *fan))
            if side == 0:
                edge = sliver(np.array([T(-4, -24), T(4, -37), T(19, -43), T(33, -39), T(42, -29)]), 2.8, .55)
                coverts = sliver(np.array([T(6, -26), T(18, -30), T(30, -27)]), 1.8, .6)
                wcuts.append(U(edge, coverts, *fcuts))
            else:
                wcuts.append(sliver(np.array([T(8, -40), T(20, -45), T(32, -41)]), 2.2, .6))
        wink, wcut = U(*wings), U(*wcuts)
        cuts += [G((-14, -6, 6, 6, 2.0, 1.2))]
    head = place(hink, at, deg)
    hc = place(hcut, at, deg)
    ink = U(body, tail, wink, feet, head)
    cuts += [hc, wcut, fcut, G((28, 22, 42, 40, 2.0, .8)) if pose != 'mantle' else G((40, 24, 58, 34, 2.0, .6))]
    bone = U(*cuts).intersection(ink.buffer(-.8))
    L = [('k', ink), ('b', bone)]
    if not red.is_empty:
        L.append(('r', place(red, at, deg).buffer(-.2)))
    return L


# flying, seen from below toward -x: span, sweep (+ back), chord, finger spread for each beat
FLAPS = [(60, 4, 30, .9), (40, 30, 24, .55), (50, -8, 30, .7), (56, 16, 28, 1.0)]
FLY_BOX = [-80, -80, 160, 160]


def wing_from_below(side, span, sweep, chord, spread, seed):
    """One wing seen from below: a broad arm straight out to the wrist, the hand swept
    back by `sweep`, its five primaries splayed as long ragged fingers with gaps between
    (the outermost short), the secondaries' trailing edge notched back to the body."""
    r = random.Random(seed)
    s = side
    sh = np.array([-12.0, s * 5.0])
    wrist = np.array([-14.0 + sweep * .3, s * span * .52])
    sw = math.radians(sweep * .9)
    # the hand's base, from its leading corner to its trailing one, turned back by sweep
    h0 = wrist + np.array([-1.0, s * 2.0])
    h1 = wrist + np.array([chord * .62 * math.cos(sw), s * chord * .62 * math.sin(sw) * .4 + s * 4])
    fingers, cuts = [], []
    for k in range(5):
        f = k / 4.0
        root = h0 + (h1 - h0) * f
        a = (-.34 + .78 * f) * spread + sw          # 0: straight out; + swept back
        d = np.array([math.sin(a), s * math.cos(a)])
        fl = span * .44 * [.72, .98, 1.06, .96, .8][k] * r.uniform(.94, 1.06)
        tip = root + d * fl
        mid = root + d * fl * .5 + np.array([1.2, 0])
        fingers.append(taper([tuple(root - d * 3), tuple(mid), tuple(tip)], chord * .24, 1.1, n=4))
        if k in (1, 3):
            cuts.append(sliver(np.array([root + d * fl * .12, root + d * fl * .45, root + d * fl * .7]), 1.5, .5))
    trail = [tuple(h1)]
    for k in range(1, 7):
        f = k / 6.0
        p = h1 * (1 - f) + np.array([14.0, s * 7.0]) * f + np.array([chord * .34 * math.sin(math.pi * (.15 + .85 * f)), 0])
        trail.append(tuple(p + np.array([2.8 if k % 2 else 0, 0]) + np.array([r.uniform(-.8, .8), 0])))
    arm = poly([tuple(sh), (-16 + sweep * .1, s * span * .26), tuple(wrist), tuple(h0)] + trail)
    edge = sliver(np.array([sh + np.array([2.6, s * 2]), (-13.4 + sweep * .1, s * span * .26), wrist + np.array([2.6, 0]), h0 + np.array([2.4, s * 1])]), 2.8, .6)
    return U(arm, *fingers), U(edge, *cuts)

def crow_fly_layers(k):
    span, sweep, chord, spread = FLAPS[k]
    body = S((-30, 0, 'c'), (-24, -6), (-14, -8.4), (0, -9), (12, -7), (16, -4), (16, 4), (12, 7), (0, 9), (-14, 8.4), (-24, 6))
    head = U(S((-31, -5.4), (-25, -7.4), (-20, -4), (-20, 4), (-25, 7.4), (-31, 5.4)), P_((-30, -4.8), (-45, -1.8), (-49, .3), (-45, 2.2), (-30, 4.8)))
    # the wedge tail, fanned a little, its feathers' ends ragged
    tail = poly([(12, -6), (26, -10.4), (35, -11), (38, -7.4), (43, -6.2), (45, -2.4), (48, 0.2), (45, 2.8), (43, 6.6), (38, 7.8), (35, 11.4), (26, 10.8), (12, 6)])
    w1, c1 = wing_from_below(-1, span, sweep, chord, spread, 660 + k)
    w2, c2 = wing_from_below(1, span * .95, sweep + 4, chord * .97, spread * .92, 670 + k)
    ink = U(body, head, tail, w1, w2)
    keel = sliver(np.array([(-24, -1.4), (-8, -2.4), (8, -1.6), (24, -0.8)]), 2.2, .5)
    ridge = sliver(np.array([(-46, -.8), (-38, -1.6), (-31, -2)]), 1.4, .5)
    tailcut = sliver(np.array([(18, 2), (30, 3), (41, 2)]), 1.8, .5)
    bone = U(c1, c2, keel, ridge, tailcut).intersection(ink.buffer(-.8))
    return [('k', ink), ('b', bone)]


def title_flight(frame):
    """Side-on raven, facing left. Open primaries on the drive, swept back on recovery."""
    reseed(911+frame)
    body = S((-56,-4,'c'),(-46,-10),(-37,-10),(-29,-15),(-17,-13),(-9,-7),
             (17,-4),(30,1),(57,1,'c'),(52,6,'c'),(57,9,'c'),(48,11,'c'),(52,15,'c'),
             (24,10),(5,13),(-10,14),(-25,10),(-33,4,'c'),(-34,7,'c'),(-40,-4,'c'))
    # The wrist flexes ahead of the primaries. The far wing leads the near one.
    def wing(pose):
        rest = S((-17,4),(-20,-24),(-15,-46),(-4,-58),(13,-52),(25,-37),
                 (18,-21),(11,1))
        quills = []
        for i,(x,y) in enumerate([(6,-76),(21,-73),(34,-64),(44,-52),(47,-40),(45,-29),(38,-20)]):
            a=(-7+i*3,-41+i*3)
            quills.append(taper([a,(.45*a[0]+x*.55,.66*y+.34*a[1]),(x,y)],14,.35,n=5,mid=8))
        coverts = G((-15,-8,-11,-46,3.8,-3),(-7,-12,1,-41,3,-2),
                    (-2,-10,11,-35,2.7,-2),(6,-12,18,-28,2.2,-1),
                    (7,-47,19,-63,2.2,1),(13,-42,30,-54,2.1,1))
        w=U(rest,*quills)
        sy,angle,dx=[(.91,4,0),(.46,29,0),(-.32,-32,0),(-.78,-9,0),
                     (-.46,-34,3),(.46,38,5)][pose]
        return ML([('k',w),('b',coverts)],1,sy,angle,dx,0,o=(0,0))
    near=wing(frame)
    far=ML(wing((frame+1)%6),.83,.77,-17,-15,-4,o=(0,0))
    neck=G((-34,-7,-24,-10,2,-1),(-51,-6,-37,-7,1.8),(-32,-2,-18,8,2.8,2),
           (-23,4,-6,11,2.4,1),(16,6,47,10,2.6,-1),(25,4,46,5,1.7,-1))
    return [*far,('k',body),('b',neck),*near]


# ------------------------------------------------------------------ the bells
# Seen along the axle, so they swing in the picture. The pivot (0, 0) is the gudgeon on
# the frame head (belfry_layers); the headstock is a squared timber block on the crown,
# strapped with iron, its lever reaching out on the moon side (+x) where the rope is tied
# (title_page.gd BELL_TIE). A bronze bell: a flat crown, a round shoulder, a long waist
# flaring into the thick sound bow and a turned-out lip; the clapper's flight hangs in the
# mouth. Struck (Play): the flight thrown against the bow, the bow's band lit, the bell
# shivering.
BELL_BOX = [-42, -14, 84, 96]
BELL_TIE = (30.0, -3.0)


def bell_layers(struck=False):
    r = random.Random(930)
    right = [(0, 9.4), (5, 9.6), (9.4, 10.4), (13.2, 12.0), (15.6, 15.6), (16.4, 21), (16.6, 28), (17.0, 35), (17.8, 41.4), (19.4, 47.2), (22.2, 52.6), (26.0, 57.4),
             (29.0, 60.6, 'c'), (29.6, 63.8, 'c')]
    lip = [(22, 66.2), (11, 67.5), (0, 67.9), (-11, 67.4), (-22, 66.0)]
    left = [(-x + r.uniform(-.35, .35), y + r.uniform(-.25, .25)) + tuple(p[2:]) for p in right[1:] for x, y in [p[:2]]][::-1]
    bell = poly(spline(right + lip + left, closed=True, n=8))
    # the canons under the headstock, and the headstock: a beam of oak wider than the
    # shoulder, a lever out to the rope's side, iron straps down onto the crown
    canons = P_((-7.2, 4.0), (6.8, 3.6), (7.8, 10.8), (-7.6, 11.0))
    stock = P_((-19.4, -5.4), (18.4, -6.4), (19.4, 4.8), (-18.8, 5.6))
    lever = U(taper([(17, -2.8), (24, -3.6), (31, -3.4)], 5.6, 4.0, n=4), ell(31.2, -3.4, 2.8, 3.2))
    straps = U(taper([(-5.6, 3.0), (-8.6, 7.6), (-11.4, 12.6)], 3.2, 2.4, n=3), taper([(5.4, 2.8), (8.4, 7.4), (11.2, 12.4)], 3.2, 2.4, n=3))
    if struck:
        flight = U(taper([(1, 58), (12, 61.6), (20.4, 63.6)], 2.4, 3.0, n=4), S((18.8, 62.2), (22.8, 61.0), (26.4, 63.6), (25.6, 68.4), (21.6, 69.4), (18.4, 66.6)))
    else:
        flight = U(taper([(.4, 58), (.6, 66.4)], 2.6, 2.8, n=3), S((-3.0, 68.6), (-.4, 66.0), (3.2, 66.4), (4.2, 69.8), (2.2, 73.4), (-1.8, 73.0), (-3.6, 70.6)))
    ink = U(bell, canons, stock, lever, straps, flight)
    # The moon's light down the bow's flank: long slivers from the shoulder that die toward
    # the lip, one short on the dark side; a bead under the shoulder and the sound bow's
    # band, both broken; the near lip lit where it turns out to the moon.
    flank = U(sliver(np.array(spline([(13.2, 15.4), (14.0, 22), (14.6, 32), (15.6, 41), (18.2, 50.4)], closed=False, n=5)), 3.4, .45),
              sliver(np.array(spline([(9.6, 19.4), (10.6, 28), (11.4, 38), (12.6, 46)], closed=False, n=5)), 2.3, .5),
              sliver(np.array([(5.8, 26.6), (6.6, 33), (7.2, 40.4)]), 1.6, .6),
              sliver(np.array([(-13.2, 27.4), (-13.8, 34), (-14.8, 41.6)]), 1.6, .6))
    bead = sliver(np.array([(2, 17.4), (7.6, 17.2), (12.4, 18.0)]), 1.6, .8)
    bow = U(sliver(np.array(spline([(-24.4, 57.6), (-16, 55.8), (-8, 55.4)], closed=False, n=4)), 1.7, .8),
            sliver(np.array(spline([(-3, 55.2), (8, 55.0), (17, 55.6), (25.4, 57.4)], closed=False, n=5)), 2.6, .7))
    lipc = sliver(np.array(spline([(6, 66.2), (16, 65.2), (24, 63.4), (28.6, 61.4)], closed=False, n=5)), 2.4, .6)
    grain = U(sliver(np.array([(-15, -2.6), (-5, -3.4), (6, -3.8), (14, -4.2)]), 1.9, .6), sliver(np.array([(-12, 2.2), (-4, 1.8), (3, 1.6)]), 1.2, .7),
              sliver(np.array([(19, -5.0), (25, -5.6), (29.6, -5.4)]), 1.5, .7))
    strap_lit = sliver(np.array([(7.6, 5.4), (9.4, 8.4), (10.8, 11.4)]), 1.1, .8)
    # the gudgeon, end on: a broken ring of light round the pin
    gud = U(sliver(np.array([(-2.6, -1.8), (-.4, -3.2), (2.4, -2.4), (3.2, .2)]), 1.2, .9), sliver(np.array([(1.6, 2.6), (-.8, 3.1), (-2.8, 1.4)]), .9, .9))
    cuts = [flank, bead, bow, lipc, grain, strap_lit, gud]
    if struck:
        # the bow struck: its band lit right round, and a crack of light where the flight hits
        cuts.append(sliver(np.array([(-26, 59.6), (-20, 57.4), (-12, 56.6)]), 2.0, .8))
        cuts.append(sliver(np.array([(20.6, 57.6), (23.8, 60.0), (25.6, 62.0)]), 2.4, .7))
        cuts.append(sliver(np.array([(16.4, 47.6), (19.6, 52.4), (22.4, 56.2)]), 1.6, .6))
    bone = U(*cuts).intersection(ink.buffer(-.7))
    return [('k', ink), ('b', bone)]

def belfry_layers(openings):
    """Stone and timber for the belfries, in the city strip's units. openings: (x, half
    width, y of the arch's point, of its springing, of the sill, the moon's side +-1).
    Returns (frame, frame_light, stone): the frame head the gudgeons rest on, across each
    opening just under the springing, its ends let into the jambs; the voussoirs' joints
    round the arch, the keystone's two, a broken line along the moon side's extrados; the
    jambs' quoins; the sill's lit edge."""
    r = random.Random(950)
    frame, flight, stone = [], [], []
    for x, hw, top, spring, sill, s in openings:
        ha = spring - top
        R_ = (hw * hw + ha * ha) / (2 * hw)
        by = spring + 5.2
        frame.append(P_((x - hw - 7, by - 2.0 + r.uniform(-.3, .3)), (x + hw + 7, by - 2.2 + r.uniform(-.3, .3)), (x + hw + 7, by + 2.2), (x - hw - 7, by + 1.9)))
        flight.append(sliver(np.array([(x + s * (hw + 4), by - 1.1), (x + s * hw * .55, by - 1.3), (x + s * hw * .2, by - 1.2)]), 1.5, .5))
        flight.append(sliver(np.array([(x - s * hw * .45, by - 1.2), (x - s * hw * .9, by - 1.0)]), 1.1, .5))
        for side in (-1, 1):
            c = np.array([x - side * (R_ - hw), spring])
            a0 = -math.pi if side < 0 else 0.0
            a1 = math.atan2(-ha, (hw - R_)) if side < 0 else math.atan2(-ha, -(hw - R_))
            lit = side == s
            us = [.08, .27, .45, .62, .8, .94] if lit else [.2, .5, .78, .94]
            for u in us:
                u += r.uniform(-.04, .04) if u < .9 else 0
                a = a0 + (a1 - a0) * min(u, .985)
                d = np.array([math.cos(a), math.sin(a)])
                l = 8.8 if lit else 8.0
                p0 = c + d * (R_ + .6)
                stone.append(taper([tuple(p0), tuple(p0 + d * l * .5), tuple(p0 + d * l)], (2.6 if lit else 1.8) * r.uniform(.9, 1.1), 1.0, n=2))
            # the extrados, broken: the ring of the arch's stones
            for u0, u1, w in ([(.04, .5, 2.2), (.56, .98, 1.8)] if lit else [(.16, .44, 1.3), (.6, .9, 1.2)]):
                arc = [c + np.array([math.cos(a0 + (a1 - a0) * u), math.sin(a0 + (a1 - a0) * u)]) * (R_ + 9.6) for u in np.linspace(u0, u1, 8)]
                stone.append(sliver(np.array(arc), w, .6))
            # the jamb's quoins, long and short by turns
            jx = x + side * hw
            y = spring + r.uniform(9, 13)
            k = 0
            while y < sill - 6:
                l = (9.0 if k % 2 == 0 else 5.4) * (1.0 if lit else .7) * r.uniform(.9, 1.1)
                stone.append(sliver(np.array([(jx + side * .6, y), (jx + side * l * .5, y + r.uniform(-.3, .3)), (jx + side * l, y + r.uniform(-.4, .4))]), 2.0 if lit else 1.5, .3))
                y += r.uniform(11, 16)
                k += 1
        # the sill: a slab under the opening, its top edge lit, broken
        stone.append(sliver(np.array([(x - hw - 4, sill + 1.8), (x - hw * .2, sill + 1.5)]), 2.0, .6))
        stone.append(sliver(np.array([(x + hw * .05, sill + 1.5), (x + hw + 5, sill + 1.2)]), 2.4, .6))
    return U(*frame), U(*flight), U(*stone)