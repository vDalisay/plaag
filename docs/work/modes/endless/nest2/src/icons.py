"""The Nest's eighteen icons, one a stat boost, and its tunnel rats. Cut bold for the
zoomed Nest: one black mass, a few long bone slivers that follow its form, red in
one or two places, bone things rimmed in ink. Each reads by its outline alone.

A chamber prints its icon two ways (nest_art.gd): bought, black on the bone hollow
(the bone cuts open onto the hollow); waiting, in the dark hollow, where only the
bone and the bone rim nest2.py lays round the whole show. So the black mass is the
picture on bone and its rim is the picture in the dark.

Icons sit in the 100-unit window (x, y in 0..100, y down) of a [-10, -10, 120, 120]
box. The tunnel rat is cut in profile, rump at x = 0 and nose at x = 100.

    python -B icons.py OUT.png     a contact sheet: every icon in its four states,
                                   at the Nest's size on 1920x1080 and 3440x1440
"""
import math
import os
import sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'picker', 'src'))
from kit import *
from shapely.geometry import Polygon, LineString, Point
from shapely import affinity


# ------------------------------------------------------------------ the knife
def sliver(a, b, w, bow=0.0, n=12):
    """A cut that goes in fat at `a` and runs out to nothing at `b`."""
    a = np.array(a, float)
    b = np.array(b, float)
    d = b - a
    l = max(1e-6, float(np.linalg.norm(d)))
    nr = np.array([-d[1], d[0]]) / l
    t = np.linspace(0, 1, n)
    prof = np.sin(np.pi * (0.12 + 0.86 * t)) * (1.15 - 0.5 * t)
    prof = prof / prof.max()
    base = a + np.outer(t, d) + np.outer(np.sin(np.pi * t) * bow, nr)
    up = base + np.outer(prof * w * .5, nr)
    dn = base - np.outer(prof * w * .5, nr)
    return poly([tuple(p) for p in up] + [tuple(p) for p in dn[::-1]])


def cuts(*specs):
    """Many slivers: (x0, y0, x1, y1, w[, bow])."""
    return U(*[sliver((s[0], s[1]), (s[2], s[3]), s[4], s[5] if len(s) > 5 else 0) for s in specs])


def boned(g, w=1.9):
    """A bone thing: ink rim under, bone on top."""
    return [('k', g.buffer(w, join_style=1)), ('b', g)]


def arc_cut(cx, cy, r, a0, a1, w, ry=None):
    """A cut along an arc of a circle, fat in its middle, pointed at both ends."""
    ry = r if ry is None else ry
    n = max(6, int(abs(a1 - a0) / 6))
    up, dn = [], []
    for i in range(n + 1):
        t = i / n
        a = math.radians(a0 + (a1 - a0) * t)
        ww = w * .5 * math.sin(math.pi * t) ** .7
        c, s = math.cos(a), math.sin(a)
        up.append((cx + c * (r + ww), cy + s * (ry + ww)))
        dn.append((cx + c * (r - ww), cy + s * (ry - ww)))
    return poly(up + dn[::-1])


def flame(cx, base, h, w, lean=0.0, seed=0, heart=True):
    """A candle's fire: one tongue, red, its heart bone, its rim black (the skill's fire)."""
    reseed(seed)
    tip = (cx + lean, base - h)
    outer = S((cx - w * .42, base + 1, 'c'), (cx - w * .55, base - h * .22), (cx - w * .34 + lean * .3, base - h * .5),
              (cx - w * .1 + lean * .7, base - h * .78), tip + ('c',), (cx + w * .16 + lean * .55, base - h * .62),
              (cx + w * .36 + lean * .25, base - h * .4), (cx + w * .52, base - h * .18), (cx + w * .38, base + 1, 'c'))
    out = [('k', outer.buffer(1.9, join_style=1)), ('r', outer)]
    if heart:
        core = S((cx - w * .14, base - 1, 'c'), (cx - w * .2, base - h * .2), (cx - w * .06 + lean * .4, base - h * .42, 'c'),
                 (cx + w * .1 + lean * .3, base - h * .24), (cx + w * .14, base - 1, 'c'))
        out.append(('b', core))
    return out


def fire(cx, base, h, w, lean=0.0, seed=0, heart=True):
    """A blaze: tongues of three heights licking up and curling, on one body."""
    reseed(seed)
    parts = [ell(cx, base - h * .1, w * .5, h * .16, 0, 18)]
    for k, (dx, hh, ww, sway) in enumerate(((0.0, 1.0, .42, .18), (-.32, .62, .3, -.22), (.3, .78, .32, .26), (-.1, .42, .26, .3))):
        x0 = cx + dx * w
        pts = [(x0, base), (x0 + sway * w * .5 + lean * .3 * hh, base - h * hh * .45), (x0 - sway * w * .4 + lean * .7 * hh, base - h * hh * .78),
               (x0 + sway * w * .3 + lean * hh, base - h * hh)]
        parts.append(taper(pts, w * ww, .6, n=8))
    outer = U(*parts).buffer(.6).buffer(-.6)
    out = [('k', outer.buffer(1.9, join_style=1)), ('r', outer)]
    if heart:
        core = taper([(cx, base - h * .06), (cx - w * .05 + lean * .15, base - h * .26), (cx + w * .03 + lean * .3, base - h * .44)], w * .13, .5, n=6)
        out.append(('b', core.intersection(outer.buffer(-1.4))))
    return out


def leaf(x, y, w=44, h=62, rot=0, seed=3, window=True, mark=True):
    """A Perk leaf as the picker deals it: a black card, a bone window toothed top
    and bottom, a red mark in it. (x, y) its middle."""
    reseed(seed)
    pts = []
    for i in range(7):
        pts.append((x - w / 2 + w * i / 6 + R.uniform(-.8, .8), y - h / 2 + R.uniform(-1.2, 1.2)))
    for i in range(1, 9):
        pts.append((x + w / 2 + R.uniform(-1.2, 1.2), y - h / 2 + h * i / 8))
    for i in range(1, 7):
        pts.append((x + w / 2 - w * i / 6 + R.uniform(-.8, .8), y + h / 2 + R.uniform(-1.2, 1.2)))
    for i in range(1, 8):
        pts.append((x - w / 2 + R.uniform(-1.2, 1.2), y + h / 2 - h * i / 8))
    card = poly(pts)
    out = [('k', card)]
    if window:
        wx0, wx1 = x - w / 2 + 5, x + w / 2 - 5
        wy0, wy1 = y - h / 2 + 5, y - h / 2 + h * .6
        win = P_((wx0, wy0), (wx1, wy0), (wx1, wy1), (wx0, wy1))
        teeth = []
        k = 5
        for i in range(k):
            a = wx0 + (wx1 - wx0) * i / k
            b = wx0 + (wx1 - wx0) * (i + 1) / k
            m = (a + b) / 2 + R.uniform(-1, 1)
            teeth.append(P_((a, wy0 - .5), (b, wy0 - .5), (m, wy0 + R.uniform(5, 8))))
            teeth.append(P_((a, wy1 + .5), (b, wy1 + .5), (m + R.uniform(-1, 1), wy1 - R.uniform(5, 8))))
        out.append(('b', win.difference(U(*teeth))))
        if mark:
            mx, my = x + R.uniform(-2, 2), (wy0 + wy1) / 2
            out.append(('r', cuts((mx - 6, my - 7, mx - 2, my + 7, 3.2, .5), (mx, my - 8, mx + 4, my + 7, 3.4, .5), (mx + 5, my - 6, mx + 8, my + 5, 2.8, .4))))
        # the words under the window, as two bone cuts
        out.append(('b', cuts((x - w * .3, y + h * .2, x + w * .28, y + h * .2, 2.4), (x - w * .22, y + h * .32, x + w * .2, y + h * .32, 1.9))))
    if rot:
        out = [(r, affinity.rotate(g, -rot, origin=(x, y))) for r, g in out]
    return out


def moved(layers, dx=0, dy=0, rot=0, s=1.0, o=(50, 50)):
    return [(r, M(g, s, s, -rot, dx, dy, o)) for r, g in layers]


# ------------------------------------------------------------------ a rat in profile
# The Colony Adult's build seen from the side: a full loin, a narrow waist, a pointed
# snout, a round ear with a bone crescent and a slit, a red eye, a thin long tail,
# thin legs tucked under. Shares along the spine (rump 0, nose 1): back and belly.
_T = [0.0, .06, .16, .28, .40, .52, .62, .69, .75, .83, .91, .97, 1.0]
_UP = [.11, .17, .205, .2, .178, .152, .128, .118, .124, .1, .062, .028, .006]
_DN = [.08, .14, .165, .16, .146, .128, .108, .094, .086, .07, .046, .022, .004]


def _interp(t, ys):
    return float(np.interp(t, _T, ys))


class Rat:
    """One drawing of a rat: `pose` bends the spine (arch, head, stretch, turn) and
    places the legs (angles in degrees, world space) and the tail (points along it)."""

    def __init__(self, x0, y0, L, pose, seed=1, fat=1.22):
        self.L = L
        self.pose = pose
        self.fat = fat
        reseed(seed)
        arch = pose.get('arch', 0.0)
        head = pose.get('head', 0.0)
        stretch = pose.get('stretch', 1.0)
        turn = math.radians(pose.get('turn', 0.0))
        n = 40
        ts = np.linspace(0, 1, n)
        cs = []
        for t in ts:
            x = L * stretch * t
            y = -arch * L * math.sin(math.pi * min(1.0, t / .85)) + head * L * max(0.0, (t - .62) / .38) ** 1.6
            cs.append((x, y))
        cs = np.array(cs)
        c, s = math.cos(turn), math.sin(turn)
        rot = np.array([[c, -s], [s, c]])
        cs = cs @ rot.T + np.array([x0, y0])
        self.ts = ts
        self.cs = cs
        d = np.gradient(cs, axis=0)
        d /= np.linalg.norm(d, axis=1)[:, None]
        self.tan = d
        self.nrm = np.stack([d[:, 1], -d[:, 0]], axis=1)   # toward the back (up)

    def at(self, t, off=0.0):
        """The point at share t along the spine, `off` (shares of L) toward the back."""
        i = t * (len(self.ts) - 1)
        a = int(min(len(self.ts) - 2, math.floor(i)))
        f = i - a
        p = self.cs[a] * (1 - f) + self.cs[a + 1] * f
        nr = self.nrm[a] * (1 - f) + self.nrm[a + 1] * f
        return p + nr * off * self.L

    def up(self, t):
        # the girth is in the body; the head keeps its size
        return _interp(t, _UP) * (self.fat if t < .66 else 1.0 + (self.fat - 1.0) * max(0.0, (.8 - t) / .14))

    def dn(self, t):
        return _interp(t, _DN) * (self.fat if t < .66 else 1.0 + (self.fat - 1.0) * max(0.0, (.8 - t) / .14))

    def back(self, t, inset=0.0):
        return tuple(self.at(t, self.up(t) - inset))

    def belly(self, t, inset=0.0):
        return tuple(self.at(t, -self.dn(t) + inset))

    def body(self):
        L = self.L
        up = [tuple(self.at(t, self.up(t))) for t in self.ts]
        dn = [tuple(self.at(t, -self.dn(t))) for t in self.ts]
        # the rump rounded off behind
        r0 = self.at(0, 0)
        tb = -self.tan[0]
        cap = []
        u0, d0 = self.up(0), self.dn(0)
        for k in range(1, 8):
            a = math.pi * k / 8
            nr = self.nrm[0]
            v = nr * math.cos(a) * (u0 + d0) * .5 * L + tb * math.sin(a) * .08 * L
            mid = r0 + nr * (u0 - d0) * .5 * L
            cap.append(tuple(mid + v))
        return poly(up + dn[::-1] + cap)

    def ear(self, size=1.0):
        L = self.L
        root = self.at(.715, self.up(.715) - .01)
        nr = self.nrm[int(.715 * (len(self.ts) - 1))]
        tb = -self.tan[int(.715 * (len(self.ts) - 1))]
        r = .078 * L * size
        mid = root + nr * r * .82 + tb * r * .35
        ear = ell(mid[0], mid[1], r, r * .92, math.degrees(math.atan2(nr[1], nr[0])), 24)
        # a bone crescent along its far lip and a slit down to the root
        lip = arc_cut(mid[0], mid[1], r * .62, math.degrees(math.atan2(nr[1], nr[0])) - 100, math.degrees(math.atan2(nr[1], nr[0])) + 40, r * .5)
        slit = sliver(tuple(mid + nr * r * .1), tuple(root + nr * r * .2), r * .26)
        return ear, U(lip, slit).intersection(ear.buffer(-r * .1))

    def eye(self, size=1.0):
        p = self.at(.86, .03)
        r = .026 * self.L * size
        return ell(p[0], p[1], r * 1.25, r, math.degrees(math.atan2(self.tan[34][1], self.tan[34][0])) - 12, 14)

    def leg(self, t, down, angles, lengths, w0, w1, foot=1.0):
        """A leg from share t along the belly: `angles` in degrees (0 = +x, 90 = down)."""
        L = self.L
        root = np.array(self.at(t, -self.dn(t) * (1 - down)))
        pts = [tuple(root)]
        p = root
        for a, l in zip(angles, lengths):
            p = p + np.array([math.cos(math.radians(a)), math.sin(math.radians(a))]) * l * L
            pts.append(tuple(p))
        g = taper(pts, w0 * L, w1 * L, n=6)
        # the foot: a short wedge forward, toes along it
        fa = math.radians(angles[-1] - 90 if foot > 0 else angles[-1] + 90)
        fd = np.array([1.0, 0.0]) if foot > 0 else np.array([-1.0, 0.0])
        tip = p + fd * .075 * L * abs(foot)
        f = P_(tuple(p + np.array([0, -.018 * L])), tuple(tip + np.array([0, .004 * L])), tuple(p + np.array([-fd[0] * .02 * L, .016 * L])))
        return U(g, f)

    def tail(self, pts, w0=.064, w1=.008):
        L = self.L
        root = self.at(.02, .01)
        out = [tuple(root)]
        for (u, v) in pts:
            out.append((root[0] + u * L, root[1] + v * L))
        return taper(out, w0 * L, w1 * L, n=8)

    def whiskers(self):
        L = self.L
        p = np.array(self.at(.955, -.005))
        a = math.atan2(self.tan[38][1], self.tan[38][0])
        out = []
        for da, l, w in ((-.32, .17, .012), (.05, .2, .011), (.36, .15, .01)):
            q = p + np.array([math.cos(a + da), math.sin(a + da)]) * l * L
            out.append(sliver(tuple(p), tuple(q), w * L))
        return U(*out)

    def slivers(self, specs):
        """Bone slivers raked back along the hide: (from t, to t, inset at start, inset at end, width)."""
        out = []
        for t0, t1, i0, i1, w in specs:
            out.append(sliver(self.back(t0, i0), self.back(t1, i1), w * self.L, 0.0))
        return U(*out)


def rat_layers(r, cut_specs, legs, tail, ear=1.0, eye=1.0, whisk=True, red_eye=True):
    body = r.body()
    ink = U(body, *legs, tail)
    if whisk:
        ink = U(ink, r.whiskers())
    e, crescent = r.ear(ear)
    bone = r.slivers(cut_specs).intersection(body.buffer(-.012 * r.L))
    out = [('k', ink), ('b', bone), ('k', e.buffer(.014 * r.L)), ('k', e), ('b', crescent)]
    if eye:
        out.append(('r' if red_eye else 'b', r.eye(eye)))
    return out


ADULT_CUTS = [(.66, .40, .035, .07, .05), (.56, .30, .075, .1, .045), (.47, .24, .12, .13, .038), (.34, .14, .05, .11, .04)]


# ------------------------------------------------------------------ the icons
def might():
    """A rat's jaw from the front, its two incisors long and bloodied at the tips."""
    reseed(101)
    head = S((14, 24), (22, 12), (36, 8), (52, 6), (68, 9), (82, 16), (90, 28), (86, 40), (76, 50), (64, 57, 'c'),
             (50, 60), (37, 57, 'c'), (24, 48), (15, 37))
    ears = U(ell(19, 13, 11.5, 10.5, -20, 24), ell(83, 11, 11, 10, 25, 24))
    tufts = U(P_((14, 30), (4, 34), (15, 37)), P_((17, 40), (8, 47), (21, 45)), P_((88, 32), (98, 34), (87, 38)), P_((84, 42), (93, 48), (80, 46)))
    jaw = S((34, 54), (50, 58), (66, 54), (62, 70), (50, 76), (38, 70))
    whisk = cuts((30, 50, 4, 52, 2.6, -2), (31, 53, 6, 62, 2.2, -2), (70, 49, 97, 46, 2.6, 2), (69, 52, 95, 60, 2.2, 2))
    inc_l = P_((40.5, 52), (49.2, 53), (48.6, 90), (39.2, 93.5))
    inc_r = P_((51, 53), (59.8, 52), (61.2, 95), (51.6, 91.5))
    teeth = U(inc_l, inc_r)
    blood = U(P_((38, 81), (42, 79.5), (46, 82.5), (50, 80.4), (55, 83), (60, 80), (64, 82), (64, 100), (36, 100)).intersection(teeth),
              S((56.6, 96, 'c'), (59.4, 100.5), (58.2, 104), (55.4, 104.2), (54.6, 100.5)))
    ink = U(head, ears, tufts, jaw, whisk)
    bone = cuts((30, 12, 16, 28, 4.2, 1.5), (72, 12, 86, 26, 4.2, -1.5), (25, 27, 42, 31, 3.6, -1), (77, 25, 61, 29, 3.4, 1),
                (46, 12, 44, 26, 3.0), (57, 11, 58, 22, 2.6))
    ear_cut = U(arc_cut(19, 13, 7, 160, 300, 3.4), arc_cut(83, 11, 6.6, 240, 380, 3.2))
    eyes = U(S((31, 34, 'c'), (37, 31), (43, 34, 'c'), (37, 36.5)), S((59, 33, 'c'), (65, 30), (71, 32, 'c'), (65, 35.5)))
    nose = U(ell(46, 49, 2.6, 1.8, 20), ell(55, 49, 2.6, 1.8, -20))
    out = [('k', ink), ('b', bone.intersection(head.buffer(-2))), ('b', ear_cut), ('r', eyes), ('b', nose)]
    out += [('k', teeth.buffer(2.2, join_style=2)), ('b', teeth), ('k', cuts((44.5, 56, 43.6, 76, 2.2), (56, 56, 56.6, 80, 2.0))), ('r', blood)]
    return moved(out, rot=-5)


def area():
    """Plague spreading from one rat in rings cut open, the newest red."""
    reseed(102)
    rat = Rat(31, 60, 42, {'arch': .03, 'turn': -20, 'head': .02}, 3, 1.3)
    legs = [rat.leg(.22, .25, (100, 70), (.12, .1), .085, .04), rat.leg(.64, .25, (80, 105), (.1, .09), .06, .03)]
    tail = rat.tail([(-.3, .1), (-.5, .3), (-.46, .52), (-.24, .62)], .075, .014)
    body = rat_layers(rat, [(.62, .36, .04, .08, .07), (.48, .2, .1, .13, .065), (.3, .12, .06, .12, .06)], legs, tail, 1.25, 1.5, False)
    ring = []
    for a0, a1 in ((-70, -4), (8, 96), (110, 170), (182, 268), (280, 284)):
        ring.append(arc_cut(50, 54, 34, a0, a1, 4.6, 31))
    red = []
    for a0, a1 in ((-96, -50), (-36, 30), (46, 92), (130, 178), (196, 236)):
        red.append(arc_cut(50, 54, 46, a0, a1, 4.2, 43))
    return body + [('k', U(*ring)), ('k', U(*red).buffer(1.5, join_style=1)), ('r', U(*red))]


def duration():
    """A tallow stub burning long: its flame tall, its wax pooled about it."""
    reseed(103)
    pool = S((10, 90), (20, 84), (36, 81), (56, 82), (74, 83), (90, 88), (84, 93.5), (62, 95.5), (38, 95.5), (18, 94))
    stub = P_((35, 60), (39, 56.5), (44, 58.5), (49, 56), (55, 58), (60, 56), (64, 60), (65, 87), (34, 87))
    drips = U(taper([(37, 60), (35.5, 70), (36, 76)], 5.0, 2.4), taper([(62, 61), (64, 72), (63, 81)], 5.4, 2.6), taper([(50, 58), (51, 64)], 4.0, 2.4))
    wick = taper([(49, 58), (49.6, 52), (48.4, 47)], 2.6, 1.6)
    ink = U(pool, stub, drips, wick)
    bone = cuts((39.5, 62, 39, 84, 3.8, .4), (45, 63, 44.6, 78, 2.8), (55, 61, 55.6, 70, 2.4),
                (22, 87.4, 36, 85, 2.6, -.4), (64, 86, 80, 88.6, 2.6, .4))
    return [('k', ink), ('b', bone.intersection(ink.buffer(-1.2)))] + flame(48.6, 47, 42, 19, -2.5, 7)


def cooldown():
    """A bone hourglass, the sand nearly through and the last of it falling red."""
    reseed(104)
    top = P_((21, 8), (79, 5.5), (81, 15.5), (19, 16.5))
    bot = P_((19, 85.5), (81, 84), (80, 94.5), (21, 95.5))
    posts = U(taper([(25, 16), (24, 50), (25.5, 86)], 4.6, 4.2), taper([(75.5, 15), (76.5, 50), (75, 85)], 4.6, 4.2))
    frame = U(top, bot, posts)
    glass = U(S((33, 17, 'c'), (67, 17, 'c'), (66, 30), (57, 42), (51, 49.5, 'c'), (49, 49.5, 'c'), (43, 42), (34, 30)),
              S((49, 50.5, 'c'), (51, 50.5, 'c'), (57, 57), (66, 69), (68, 85, 'c'), (32, 85, 'c'), (34, 69), (43, 57)))
    sand = S((33.5, 84.6, 'c'), (36, 76), (43, 68.5), (50, 65.5), (57, 68.5), (64, 76), (66.5, 84.6, 'c'))
    left = P_((44, 42), (56, 42), (50.5, 48.4))
    stream = taper([(50.3, 48.5), (50, 57), (50.1, 66)], 2.4, 1.6)
    glints = cuts((37, 21, 42.5, 34, 3.4, -.6), (36.5, 70, 37.5, 79, 2.8, -.4), (60, 21, 58, 27, 2.2))
    out = [('k', glass.buffer(1.4)), ('k', glass), ('b', sand), ('b', left), ('b', glints.intersection(glass.buffer(-1.2)).difference(sand.buffer(1.2)))]
    out += boned(frame, 1.9) + [('k', cuts((26, 12, 74, 9.5, 2.0), (26, 90.5, 74, 89, 2.0)))]
    out += [('k', stream.buffer(1.0)), ('r', stream), ('r', ell(51.5, 70.5, 1.6, 1.2))]
    return out


def amount():
    """Two rats where one stood: the second struck again, its edge cut red."""
    reseed(105)
    pose = {'arch': .1, 'turn': -58, 'head': .1}

    def sitting(x, y, L, seed):
        """Up on its haunches, the fore paws held at the chest."""
        r = Rat(x, y, L, pose, seed, 1.32)
        legs = [r.leg(.14, .1, (20, 5), (.16, .12), .12, .06), r.leg(.62, .3, (10, 70), (.1, .09), .055, .028, foot=.6)]
        tail = r.tail([(.1, .16), (.36, .2), (.6, .17), (.78, .1)], .075, .012)
        return r, legs, tail

    rb, lb, tb = sitting(26, 90, 50, 5)
    back = rat_layers(rb, ADULT_CUTS[:3], lb, tb, 1.2, 1.4, False)
    back = moved(back, -6, -12, 0, .92, (30, 90))
    rf, lf, tf = sitting(44, 96, 54, 6)
    front = rat_layers(rf, ADULT_CUTS[:3], lf, tf, 1.2, 1.4, False)
    sil_b = U(*[g for r, g in back if r == 'k'])
    sil_f = U(*[g for r, g in front if r == 'k'])
    return [('r', sil_b.buffer(3.0, join_style=1))] + back + [('b', sil_f.buffer(2.6, join_style=1))] + front


def max_health():
    """A ribcage, one rib more than it had, that one red."""
    reseed(106)
    chest = S((50, 7), (66, 11), (78, 22), (85, 40), (83, 60), (75, 78), (61, 91), (50, 94), (39, 91.5), (25, 79), (17, 61), (15.5, 41), (21, 23), (34, 11.5))
    spine = []
    y = 13.0
    for i in range(7):
        h = 8.6 - i * .3
        spine.append(S((46.4, y, 'c'), (53.4, y - .4, 'c'), (54.2, y + h * .5), (53.2, y + h, 'c'), (46.8, y + h + .3, 'c'), (45.8, y + h * .5)))
        y += h + 2.6
    ribs = []
    red = None
    for i, (y0, reach, w) in enumerate(((18, 30, 6.0), (31, 31, 5.6), (44, 30, 5.2), (57, 27, 4.8), (69, 22, 4.2))):
        for side in (-1, 1):
            if i == 4 and side < 0:
                continue
            k = reach * (1.0 if side > 0 else .94)
            pts = [(50 + side * 5, y0), (50 + side * k * .55, y0 - 3.5 + i * .4), (50 + side * k, y0 + 3 + i * .8), (50 + side * k * .9, y0 + 12 + i)]
            g = taper(pts, w, 1.0, n=8)
            if i == 4:
                red = g
            else:
                ribs.append(g)
    bone = U(*ribs, *spine).intersection(chest.buffer(-1.5))
    return [('k', chest), ('b', bone), ('k', red.buffer(1.4)), ('r', red)]


def armour():
    """Bone-lipped plates laid like scales; a claw glances off them."""
    reseed(107)
    shield = S((10, 12, 'c'), (30, 15), (50, 11), (70, 14), (88, 10, 'c'), (88, 42), (80, 64), (66, 82), (49, 97, 'c'), (32, 82), (18, 64), (11, 42))
    field = shield.buffer(-6.5, join_style=2)
    band = shield.difference(field)
    rows = [((28, 24), (50, 22), (72, 24)), ((38, 42), (61, 41)), ((24, 43),), ((80, 42),), ((49, 60),), ((32, 61),), ((67, 60),), ((49, 78),)]
    scales = []
    for row in rows:
        for (x, y) in row:
            w = 13.0
            g = S((x - w, y - 8, 'c'), (x + w, y - 8.5, 'c'), (x + w * .92, y + 3), (x + w * .55, y + 11), (x, y + 14.5), (x - w * .55, y + 11), (x - w * .92, y + 3))
            scales.append(g)
    layers = [('k', shield)]
    for g in reversed(scales):
        g = g.intersection(field)
        if g.is_empty:
            continue
        layers.append(('b', g.buffer(1.5, join_style=1).intersection(field)))
        layers.append(('k', g))
        c = g.centroid
        b = g.bounds
        layers.append(('b', arc_cut(c.x, b[3] - 8.5, 8.0, 35, 150, 3.0, 6).intersection(g.buffer(-1.4))))
    layers.append(('b', U(sliver((14, 18), (14, 52), 3.6), sliver((22, 70), (44, 90), 3.2), sliver((84, 16), (84, 40), 3.0), sliver((52, 14), (80, 14), 2.6)).intersection(band.buffer(-.8))))
    # three claw scores raked across it, going in at the rim and dying on the plates
    scores = cuts((90, 18, 56, 50, 4.6, 1.5), (94, 30, 64, 60, 4.2, 1.2), (93, 44, 70, 68, 3.6, 1))
    nick = cuts((89, 17, 80, 25, 3.8), (93, 29, 86, 36, 3.4))
    return layers + [('k', scores.buffer(1.6)), ('b', scores), ('r', nick.intersection(scores.buffer(.2)))]


def recovery():
    """A wound drawn shut: stitches across a red lip in a black hide."""
    reseed(108)
    # a hide pegged out to dry: four legs pulled to four bone pegs, the edges sagging between
    hide = S((14, 16, 'c'), (34, 22), (50, 19), (66, 23), (84, 12, 'c'), (78, 34), (80, 52), (77, 70), (88, 90, 'c'), (66, 82), (48, 85),
             (30, 81), (10, 92, 'c'), (20, 70), (17, 50), (21, 32))
    pegs = U(*[taper([p, q], 5.4, 2.6) for p, q in (((6, 8), (14, 17)), ((92, 4), (84, 13)), ((96, 98), (88, 89)), ((2, 100), (10, 91)))])
    cords = cuts((9, 11, 16, 19, 2.0), (89, 7, 82, 15, 2.0), (93, 95, 86, 87, 2.0), (5, 97, 12, 89, 2.0))
    hide = U(hide, cords.buffer(.4))
    a, b = np.array([24.0, 72.0]), np.array([70.0, 28.0])

    def lip(side, wide):
        out = []
        for t in np.linspace(0, 1, 14):
            p = a + (b - a) * t
            d = (b - a) / np.linalg.norm(b - a)
            nr = np.array([-d[1], d[0]])
            out.append(tuple(p + nr * side * wide * math.sin(math.pi * t) ** .8 + nr * 2.0 * math.sin(t * 9)))
        return out
    wound = poly(lip(1, 4.4) + lip(-1, 3.6)[::-1])
    sts = []
    for k, (t, l) in enumerate(((.2, 15), (.4, 18), (.6, 17), (.8, 13))):
        c = a + (b - a) * t
        ang = math.radians(32 + (k % 2) * 9 - k * 2)
        dv = np.array([math.cos(ang), math.sin(ang)]) * l / 2
        sts.append(taper([tuple(c - dv), tuple(c + dv * .1), tuple(c + dv)], 3.8, 3.2))
    # the thread out of the last stitch, hanging
    thread = taper([(71, 27), (74, 34), (72, 42), (75, 50)], 2.6, 2.0)
    fur_cuts = cuts((26, 26, 40, 28, 3.4, -1), (60, 27, 46, 25, 3.0, -1), (73, 50, 72, 66, 3.0, 1), (28, 78, 46, 80, 3.0, -1), (22, 40, 22, 56, 2.8))
    st = U(*sts, thread)
    return [('k', hide), ('b', fur_cuts.intersection(hide.buffer(-1.6))), ('r', wound),
            ('k', st.buffer(1.6, join_style=1)), ('b', st)] + boned(pegs, 1.6)


GALLOP = [
    # reach: hind thrown back, fore thrown forward
    {'stretch': 1.08, 'arch': .0, 'head': .02, 'legs': [(.2, (150, 168), (.2, .18)), (.27, (140, 160), (.18, .15)), (.66, (35, 15), (.16, .14)), (.62, (52, 30), (.14, .13))],
     'tail': [(-.28, -.02), (-.56, -.05), (-.8, .02), (-.98, -.04)]},
    # land: fore planted under the chest, hind swinging in
    {'stretch': 1.0, 'arch': .03, 'head': .04, 'legs': [(.2, (120, 100), (.19, .17)), (.27, (100, 80), (.17, .15)), (.66, (85, 100), (.16, .14)), (.62, (100, 125), (.14, .13))],
     'tail': [(-.28, .04), (-.55, .08), (-.78, .04), (-.96, .1)]},
    # gather: all four under the belly, the back up
    {'stretch': .9, 'arch': .085, 'head': .07, 'legs': [(.2, (55, 75), (.2, .17)), (.27, (65, 85), (.17, .15)), (.66, (115, 135), (.16, .14)), (.62, (125, 150), (.14, .13))],
     'tail': [(-.27, .08), (-.52, .16), (-.74, .14), (-.92, .22)]},
    # push: hind driving back, fore tucked to the chest
    {'stretch': 1.02, 'arch': .02, 'head': -.01, 'legs': [(.2, (160, 175), (.2, .18)), (.27, (150, 170), (.18, .15)), (.66, (40, 110), (.12, .1)), (.62, (30, 100), (.11, .1))],
     'tail': [(-.28, -.04), (-.56, -.1), (-.8, -.08), (-.98, -.16)]},
]
DIG = [
    # the head down at the face, the fore paws thrown out ahead
    {'stretch': .96, 'arch': .07, 'head': .2, 'turn': 6, 'legs': [(.2, (90, 100), (.2, .17)), (.27, (75, 95), (.17, .15)), (.68, (40, 20), (.16, .14)), (.64, (55, 35), (.15, .13))],
     'tail': [(-.27, -.06), (-.52, -.1), (-.76, -.04), (-.94, -.1)]},
    # the paws hauled back under, the earth thrown behind
    {'stretch': .92, 'arch': .1, 'head': .16, 'turn': 4, 'legs': [(.2, (95, 110), (.2, .17)), (.27, (80, 100), (.17, .15)), (.68, (100, 140), (.16, .14)), (.64, (110, 150), (.15, .13))],
     'tail': [(-.27, -.02), (-.52, -.04), (-.76, .04), (-.94, .0)]},
]


def runner(pose, L=100, x0=0.0, y0=0.0, seed=21, cut_specs=None, whisk=True, eye=1.5, ear=1.2, fat=1.22):
    r = Rat(x0, y0, L, pose, seed, fat)
    widths = [(.075, .032), (.062, .028), (.058, .026), (.05, .024)]
    legs = []
    for k, (t, angs, lens) in enumerate(pose['legs']):
        w0, w1 = widths[k]
        legs.append(r.leg(t, .25, angs, lens, w0, w1, foot=1.0 if k >= 2 else .8))
    tail = r.tail(pose['tail'], .06, .008)
    return rat_layers(r, cut_specs if cut_specs is not None else ADULT_CUTS, legs, tail, ear, eye, whisk)


def move_speed():
    """A rat at full stretch, low and long, the air cut behind it."""
    reseed(109)
    pose = dict(GALLOP[0])
    pose['tail'] = [(-.22, -.04), (-.42, -.1), (-.56, -.06), (-.66, -.13)]
    pose['legs'] = [(.2, (150, 170), (.15, .13)), (.27, (140, 162), (.13, .11)), (.66, (35, 12), (.12, .11)), (.62, (50, 28), (.11, .1))]
    body = runner(pose, 70, 24, 52, 31, fat=1.4)
    lines = cuts((22, 38, 0, 36, 4.6, .5), (18, 49, 6, 49.5, 3.8), (22, 60, -2, 62, 4.4, -.5), (34, 70, 14, 72, 3.4))
    return [('k', lines)] + body


def magnet():
    """A rat's snout drawing the Blight in along bending lines."""
    reseed(110)
    # the fore half of a rat, nose up and out, sniffing
    pose = {'stretch': 1.0, 'arch': .02, 'head': -.06, 'turn': -18, 'legs': [], 'tail': []}
    r = Rat(-84, 112, 164, pose, 71, 1.25)
    # cut off round, inside the chamber's hollow, never square at the box's edge
    clip = ell(52, 50, 55, 54, 0, 40)
    body = r.body().intersection(clip)
    legs = [r.leg(.66, .25, (75, 100), (.1, .09), .05, .022, 1.0).intersection(clip)]
    e, crescent = r.ear(1.15)
    bone = r.slivers([(.86, .66, .03, .06, .03), (.78, .6, .06, .09, .026), (.66, .54, .1, .12, .024)]).intersection(body.buffer(-1.2))
    out = [('k', U(body, *legs, r.whiskers())), ('b', bone), ('k', e.buffer(1.4)), ('k', e), ('b', crescent), ('r', r.eye(1.4))]
    # Blight drops pulled in, each falling toward the nose, its wake cut behind it
    for (x, y, s, ang) in ((90, 14, .9, 128), (98, 46, 1.0, 168), (88, 80, .85, 214)):
        out += drop(x, y, s * 8.0, ang)
        a = math.radians(ang + 180)
        for k, (off, l, w) in enumerate(((0, 14, 3.0), (-4.5, 9, 2.2), (4.5, 7, 2.0))):
            p = np.array([x, y]) + np.array([math.cos(a), math.sin(a)]) * (s * 9 + 2) + np.array([-math.sin(a), math.cos(a)]) * off
            q = p + np.array([math.cos(a), math.sin(a)]) * l * s
            out.append(('k', sliver(tuple(p), tuple(q), w)))
    return out


def drop(x, y, r, ang=90.0):
    """A Blight drop as the picker marks it: red, its point trailing, a bone light."""
    g = S((0, -2.1, 'c'), (.55, -.9), (.95, .2), (.8, .85), (0, 1.15), (-.8, .85), (-.95, .2), (-.55, -.9))
    g = affinity.scale(g, r, r, origin=(0, 0))
    light = sliver((-.5 * r, .1 * r), (-.25 * r, -.8 * r), .34 * r)
    out = [('k', g.buffer(1.8, join_style=1)), ('r', g), ('b', light)]
    return [(rr, affinity.translate(affinity.rotate(gg, ang - 90, origin=(0, 0)), x, y)) for rr, gg in out]


def growth():
    """Blight swelling: a drop, a bigger, the biggest heavy and ringed with its growth."""
    reseed(111)
    out = []
    out += drop(18, 80, 6.0, 80)
    out += drop(38, 66, 9.5, 76)
    out += drop(66, 46, 21.0, 72)
    swell = U(arc_cut(66, 52, 30, 110, 170, 4.0, 28), arc_cut(66, 52, 30, 186, 236, 3.4, 28), arc_cut(66, 52, 30, -40, 24, 3.6, 28))
    rise = cuts((16, 94, 10, 104, 2.6), (34, 84, 26, 98, 3.0), (48, 76, 42, 92, 2.4))
    return [('k', swell), ('k', rise)] + out


def growth_tail():
    """The Blight's tail, ringed, its red stump below, grown long and curling."""
    reseed(111)
    pts = [(22, 92), (18, 76), (24, 60), (40, 50), (60, 46), (76, 38), (84, 24), (78, 12), (66, 10), (62, 18)]
    tail = taper(pts, 15.0, 2.0, n=10)
    stump = ell(22, 93, 8.2, 3.6, -8, 18)
    teeth = U(P_((15, 92), (18, 94.5), (16, 96.5)), P_((24, 89.8), (26, 92.6), (28.5, 90.6)), P_((19, 95.6), (22, 93.6), (24, 96.6)))
    line = LineString(spline(pts, closed=False, n=10))
    nicks = []
    s = 7.0
    k = 0
    while s < line.length - 6:
        p = np.array(line.interpolate(s).coords[0])
        q = np.array(line.interpolate(s + 1).coords[0])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nr = np.array([-d[1], d[0]])
        w = 15.0 * (1 - s / line.length) + 2
        a = p + nr * w * .32 + d * 1.2
        b = p - nr * w * .12 - d * 1.4
        nicks.append(sliver(tuple(a), tuple(b), max(1.8, w * .2)))
        s += 6.0 + 3.0 * ((k * 7) % 3) / 2
        k += 1
    bone = U(*nicks).intersection(tail.buffer(-.9))
    sprout = cuts((70, 20, 74, 12, 3.4), (60, 24, 66, 16, 3.0))
    return [('k', tail), ('b', bone), ('k', stump.buffer(1.6)), ('r', stump), ('k', teeth), ('b', sprout.intersection(tail.buffer(-.8)))]


def bone_shape(a, b, w, knob=1.0):
    """A long bone from a to b, its ends knuckled."""
    a = np.array(a, float)
    b = np.array(b, float)
    d = (b - a) / np.linalg.norm(b - a)
    nr = np.array([-d[1], d[0]])
    shaft = taper([tuple(a), tuple((a + b) / 2 + nr * .4), tuple(b)], w, w * .9, n=6)
    ends = []
    for p, s in ((a, -1), (b, 1)):
        for side in (-1, 1):
            c = p + nr * side * w * .55 * knob - d * s * w * .1
            ends.append(ell(c[0], c[1], w * .62 * knob, w * .58 * knob, 0, 14))
    return U(shaft, *ends)


def greed():
    """A hoard of Bones heaped high, the one on top gleaming."""
    reseed(112)
    heap = S((4, 96, 'c'), (14, 84), (30, 77), (50, 73), (70, 77), (86, 84), (96, 96, 'c'))
    bones = [bone_shape((10, 86), (46, 72), 6.4), bone_shape((52, 74), (90, 88), 6.2), bone_shape((22, 72), (60, 60), 6.6),
             bone_shape((44, 62), (80, 72), 6.0), bone_shape((34, 58), (64, 48), 6.2)]
    top = bone_shape((54, 12), (49, 50), 7.0)
    out = [('k', heap)]
    for g in bones + [top]:
        out += boned(g, 2.0)
        c = g.centroid
    shine = cuts((54, 2, 55, -6, 3.0), (64, 8, 72, 2, 3.2), (66, 18, 76, 18, 2.8), (44, 6, 38, -1, 2.8), (42, 17, 33, 16, 2.4))
    shade = cuts((47.5, 44, 51, 20, 1.9), (40, 70, 22, 77, 1.8), (66, 80, 82, 84, 1.8), (52, 59, 38, 64, 1.7))
    return out + [('k', shine), ('k', shade)]


def reroll():
    """A Perk leaf thrown back: one face down behind, one turning up in front."""
    reseed(113)
    # a hand of three leaves fanned from one corner, thrown back over the shoulder
    out = []
    for k, (rot, seed) in enumerate(((-30, 21), (-6, 22), (18, 23))):
        L = leaf(50, 52, 38, 54, 0, seed, mark=(k == 2))
        L = [(r, affinity.rotate(g, -rot, origin=(50, 86))) for r, g in L]
        L = [(r, affinity.translate(g, 6, -8)) for r, g in L]
        if out:
            out.append(('b', L[0][1].buffer(2.2, join_style=1)))
        out += L
    whirl = cuts((18, 30, 8, 48, 4.4, 4), (14, 54, 8, 72, 3.6, 3), (26, 14, 12, 26, 3.4, 3), (78, 92, 60, 99, 3.2, -2))
    return out + [('k', whirl)]


def banish():
    """A Perk leaf burning up from one corner, the flame red."""
    reseed(114)
    L = leaf(42, 50, 48, 68, -6, 31)
    char = poly([(100, 24), (100, 110), (30, 110), (36, 92), (44, 88), (50, 80), (58, 78), (62, 68), (68, 62), (70, 52), (76, 46), (78, 36)])
    L = [(r, g.difference(char)) for r, g in L]
    embers = cuts((37, 90, 45, 86, 2.8), (50, 80, 57, 76, 2.6), (62, 68, 67, 61, 2.6), (70, 52, 76, 44, 2.4))
    out = L + [('b', embers.intersection(L[0][1].buffer(1.5)))]
    out += fire(68, 94, 66, 30, 8, 41)
    return out


def skip():
    """A rat stepping long over a leaf that lies in its way."""
    reseed(115)
    # the leaf lies flat, seen low: a black slab, its window a bone strip, its mark red
    slab = P_((14, 86), (84, 82), (92, 92), (22, 97))
    win = P_((24, 86.4), (72, 83.8), (76, 88.6), (28, 91.4))
    lying = [('k', slab), ('b', win), ('r', cuts((46, 85, 52, 90, 2.6), (52, 84.6, 58, 89.6, 2.6)))]
    # the rat in the air above it, at full stretch: hind thrown back, fore reaching on
    pose = {'stretch': 1.1, 'arch': .06, 'head': .04, 'turn': -6,
            'legs': [(.2, (160, 172), (.16, .14)), (.27, (150, 168), (.14, .12)), (.66, (30, 10), (.13, .12)), (.62, (48, 26), (.12, .11))],
            'tail': [(-.26, .02), (-.48, .1), (-.66, .06), (-.8, .14)]}
    body = runner(pose, 62, 18, 46, 41, fat=1.4)
    leap = U(arc_cut(52, 92, 46, 196, 236, 3.6, 40), arc_cut(52, 92, 46, 304, 340, 3.2, 40))
    return lying + [('k', leap)] + body


def knucklebone(x, y, s=1.0, rot=0):
    g = S((x - 14 * s, y - 6 * s), (x - 9 * s, y - 11 * s), (x - 3 * s, y - 8 * s, 'c'), (x + 3 * s, y - 9 * s, 'c'), (x + 9 * s, y - 12 * s),
          (x + 15 * s, y - 6 * s), (x + 13 * s, y + 2 * s), (x + 15 * s, y + 8 * s), (x + 9 * s, y + 12 * s), (x + 2 * s, y + 8 * s, 'c'),
          (x - 3 * s, y + 9 * s, 'c'), (x - 9 * s, y + 12 * s), (x - 15 * s, y + 7 * s), (x - 12 * s, y))
    pit = S((x - 4 * s, y - 2 * s), (x + 1 * s, y - 4 * s), (x + 5 * s, y - 1 * s), (x + 1 * s, y + 3.5 * s), (x - 3 * s, y + 2.5 * s))
    seam = U(sliver((x - 12 * s, y - 2 * s), (x - 6 * s, y + 6 * s), 2.2 * s), sliver((x + 11 * s, y - 4 * s), (x + 7 * s, y + 5 * s), 2.0 * s))
    out = [('k', g.buffer(2.0, join_style=1)), ('b', g), ('k', pit), ('k', seam.intersection(g.buffer(-1)))]
    return [(r, affinity.rotate(gg, -rot, origin=(x, y))) for r, gg in out]


def die(cx, cy, s, rot=0.0, top=1, left=3, right=5, red_top=False):
    """A bone die from above and to one side: black, its edges cut light, its pips bone."""
    # B the far top corner; the top face spans ax (right and down) and ay (left and
    # down); the two near faces hang from its near edges by dz
    ax = np.array([math.cos(math.radians(26)), math.sin(math.radians(26))]) * s * .78
    ay = np.array([-math.cos(math.radians(30)), math.sin(math.radians(30))]) * s * .72
    dz = np.array([0.0, 1.0]) * s * .82
    B = np.array([cx, cy]) - (ax + ay + dz) * .5
    corners = [B, B + ax, B + ax + dz, B + ax + ay + dz, B + ay + dz, B + ay]
    body = poly([tuple(c) for c in corners]).buffer(-s * .07).buffer(s * .07)
    F = B + ax + ay
    faces = {'top': (B, ax, ay), 'left': (B + ay, ax, dz), 'right': (B + ax, ay, dz)}
    pipsets = {1: [(.5, .5)], 2: [(.28, .28), (.72, .72)], 3: [(.25, .25), (.5, .5), (.75, .75)], 4: [(.28, .28), (.72, .28), (.28, .72), (.72, .72)],
               5: [(.25, .25), (.75, .25), (.5, .5), (.25, .75), (.75, .75)], 6: [(.27, .22), (.27, .5), (.27, .78), (.73, .22), (.73, .5), (.73, .78)]}
    bone, red = [], []
    for name, n in (('top', top), ('left', left), ('right', right)):
        base, e1, e2 = faces[name]
        r = .11 if n > 1 else .17
        for (u, v) in pipsets[n]:
            c = base + e1 * u + e2 * v
            circ = Polygon([tuple(c + e1 * r * math.cos(a) + e2 * r * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 12, endpoint=False)])
            (red if (name == 'top' and red_top) else bone).append(circ)
    # the knife catches the two near edges of the top and the near upright
    edges = U(sliver(tuple(F - ay * .04), tuple(F - ay * .9), s * .1), sliver(tuple(F - ax * .04), tuple(F - ax * .86), s * .09),
              sliver(tuple(F + dz * .06), tuple(F + dz * .8), s * .08))
    out = [('k', body), ('b', edges.intersection(body.buffer(-s * .05))), ('b', U(*bone))]
    if red:
        out += [('k', U(*red).buffer(.8)), ('r', U(*red))]
    return [(rr, affinity.rotate(g, -rot, origin=(cx, cy))) for rr, g in out]


def luck():
    """Two bone dice: one tumbling, its one pip red; one fallen."""
    reseed(116)
    big = die(42, 40, 36, 18, 1, 3, 5, True)
    small = die(78, 80, 20, -12, 4, 2, 6)
    spin = cuts((8, 70, 16, 50, 4.0, 3), (4, 46, 8, 28, 3.4, 3), (68, 6, 84, 18, 3.4, -3), (88, 30, 92, 46, 3.0, -2))
    return big + small + [('k', spin)]


def curse():
    """A town door barred with the plague's red cross."""
    reseed(117)
    door = S((22, 94, 'c'), (21, 42), (26, 24), (38, 11), (50, 7), (62, 10), (73, 22), (79, 40), (80, 94, 'c'))
    step = P_((12, 92), (88, 91), (90, 99), (10, 99.5))
    seams = cuts((36.5, 18, 37.5, 90, 2.4), (51, 10, 51.2, 90, 2.4), (65, 17, 64.5, 90, 2.2))
    straps = U(taper([(23, 36), (44, 35), (62, 36.5)], 6.0, 2.6), taper([(23, 74), (46, 73), (64, 74.5)], 6.0, 2.6))
    nails = U(*[ell(x, y, 1.5, 1.4, 0, 8) for x, y in ((28, 35.5), (40, 35.2), (29, 73.8), (42, 73.4))])
    cross = U(taper([(29, 30), (50, 56), (72, 84)], 7.2, 4.0, n=8), taper([(73, 28), (52, 54), (30, 86)], 7.0, 3.6, n=8))
    drips = U(taper([(38, 44), (38.6, 54), (38, 60)], 3.8, 1.2), taper([(61, 70), (61.8, 80), (61, 85)], 3.6, 1.0), taper([(45, 74), (45.4, 82)], 3.0, 1.0))
    red = U(cross, drips).intersection(door.buffer(-1.5))
    return [('k', U(door, step)), ('b', seams.intersection(door.buffer(-2))), ('k', straps.buffer(1.5)), ('b', straps), ('k', nails), ('r', red),
            ('b', cuts((16, 95.5, 44, 94.6, 2.2), (58, 94.5, 84, 95.4, 2.0)))]


def revival():
    """A rat clawing up out of its grave, the earth breaking about it."""
    reseed(118)
    ground = S((-6, 102, 'c'), (-4, 84), (12, 80), (30, 83), (46, 79, 'c'), (64, 81), (82, 78), (98, 82), (106, 102, 'c'))
    # the grave's marker, a bone cross leaning
    cross = U(taper([(18, 82), (15, 40)], 5.0, 4.0), taper([(5, 54), (28, 51)], 4.6, 3.6))
    # the rat breaking up out of the ground at a slant, one paw planted, one clawing on
    pose = {'stretch': 1.0, 'arch': .05, 'head': -.06, 'turn': -42, 'legs': [], 'tail': []}
    r = Rat(14, 118, 100, pose, 61, 1.3)
    clip = P_((-10, -20), (110, -20), (110, 83), (-10, 83))
    body = r.body().intersection(clip)
    legs = [r.leg(.66, .25, (55, 88), (.14, .1), .07, .032, foot=1.0).intersection(clip.buffer(2)), r.leg(.6, .3, (-28, 6), (.15, .12), .064, .03, foot=1.0)]
    e, crescent = r.ear(1.25)
    ink = U(body, *legs, r.whiskers())
    bone = r.slivers([(.86, .66, .03, .06, .045), (.76, .56, .07, .1, .04), (.62, .46, .11, .12, .034)]).intersection(body.buffer(-1.0))
    rat = [('k', ink), ('b', bone), ('k', e.buffer(1.4)), ('k', e), ('b', crescent), ('r', r.eye(1.6))]
    # the lip of the broken ground, cut light, under the rat; clods thrown up
    lip = U(arc_cut(50, 96, 40, 200, 340, 4.2, 15), cuts((10, 84, 30, 86, 2.6), (74, 84, 96, 85, 2.6)))
    clods = U(P_((84, 22), (92, 20), (93, 28), (86, 29)), P_((98, 52), (105, 51), (103, 57)), P_((66, 12), (72, 10), (72, 16)),
              P_((36, 34), (42, 32), (42, 38), (37, 39)), P_((100, 34), (106, 33), (105, 39)))
    cracks = cuts((30, 88, 14, 98, 3.0, 2), (70, 88, 88, 98, 3.0, -2))
    return ([('k', ground), ('b', U(lip, cracks).intersection(ground.buffer(-1.4)))] + boned(cross, 1.6) + rat
            + [('k', clods), ('b', cuts((85, 21, 91, 21, 2.0), (37, 33, 41, 33, 1.8)))])


ICONS = {
    'might': might, 'area': area, 'duration': duration, 'cooldown': cooldown, 'amount': amount,
    'max_health': max_health, 'move_speed': move_speed, 'armour': armour, 'recovery': recovery,
    'magnet': magnet, 'growth': growth, 'greed': greed,
    'reroll': reroll, 'banish': banish, 'skip': skip, 'luck': luck,
    'curse': curse, 'revival': revival,
}


# ------------------------------------------------------------------ the tunnel rats
def tunnel_rat(pose, seed):
    """A tunnel rat in profile, rump at x = 0, nose at x = 100, its belly on y = 0."""
    cut = [(.66, .40, .035, .07, .06), (.54, .26, .085, .11, .055), (.32, .14, .05, .11, .05)]
    # the legs short and tucked, as the Adult's: a rat in a tunnel runs low
    p = dict(pose)
    p['legs'] = [(t, a, tuple(l * .7 for l in ls)) for t, a, ls in pose['legs']]
    L = runner(p, 100, 0, -14, seed, cut, whisk=True, eye=1.25, ear=1.3)
    return L


# ------------------------------------------------------------------ preview
if __name__ == '__main__':
    import sys, os
    HERE = os.path.dirname(os.path.abspath(__file__))
    sys.path.insert(0, HERE)
    from draw import render
    from PIL import Image, ImageDraw
    from shapely.ops import unary_union
    out = sys.argv[1] if len(sys.argv) > 1 else 'icons.png'

    def build(layers):
        res = [('h', unary_union([g for _, g in layers]).buffer(-.95).buffer(.95).buffer(1.9, join_style=1).simplify(.3))]
        for r, g in layers:
            res.append((r, knife(g, .12, .16)))
        return res

    BONE = (255, 241, 207)
    INK = (25, 21, 18)
    cell_big = 190
    names = list(ICONS)
    rows = []
    for n in names:
        L = build(ICONS[n]())
        row = []
        big = render([-10, -10, 120, 120], L, 1.5, 0)
        for dim, ground in ((0, BONE), (1, INK), (2, INK), (3, INK)):
            for px in (1.31, 1.75):
                row.append((dim, ground, render([-10, -10, 120, 120], L, px, dim)))
        rows.append((n, big, row))
    W = 10 + cell_big + 8 * 170
    H = len(rows) * (cell_big + 6) + 10
    im = Image.new('RGB', (W, H), (40, 34, 30))
    d = ImageDraw.Draw(im)
    for i, (n, big, row) in enumerate(rows):
        y = 5 + i * (cell_big + 6)
        bg = Image.new('RGB', (cell_big, cell_big), BONE)
        bg.paste(big, ((cell_big - big.width) // 2, (cell_big - big.height) // 2), big)
        im.paste(bg, (5, y))
        d.text((8, y + 2), n, fill=(150, 30, 30))
        x = 10 + cell_big
        for dim, ground, c in row:
            cell = Image.new('RGB', (165, cell_big), (40, 34, 30))
            dd = ImageDraw.Draw(cell)
            dd.ellipse((82 - 78, 95 - 72, 82 + 78, 95 + 72), fill=ground)
            if dim > 0:
                dd.ellipse((82 - 78, 95 - 72, 82 + 78, 95 + 72), outline=(168, 151, 122) if dim == 1 else (107, 97, 87), width=4)
            cell.paste(c, (82 - c.width // 2, 95 - c.height // 2), c)
            im.paste(cell, (x, y))
            x += 170
    im.save(out)
    print(out)
