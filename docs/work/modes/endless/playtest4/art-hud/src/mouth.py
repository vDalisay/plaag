"""The gorging mouth: gums with their teeth, ropes of blood, rats at the sides.
Units are 720p pixels. A gum piece lies against its edge of the page; light comes
from the upper left whichever way it lies, blood hangs down.
  python mouth.py <out.jpg>   preview (mouth_export.py writes scripts/vfx/gorge_cuts.gd)"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../picker/src'))
from kit import *
from shapely.geometry import box as Box

LIGHT = np.array([-.62, -.78])
DOWN = np.array([0., 1.])


def rnd(a, b):
    return (math.sin(a * 12.9898 + b * 78.233) * 43758.5453) % 1.0


def unit(v):
    v = np.asarray(v, float)
    return v / max(1e-6, np.linalg.norm(v))


def tup(L):
    return [tuple(p) for p in L]


def ribbon(line, widths):
    """A strip along `line`, its two sides returned apart: left, right."""
    d = np.gradient(line, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    n = np.stack([d[:, 1], -d[:, 0]], axis=1)
    return line + n * widths[:, None], line - n * widths[:, None]


class Tooth:
    """One tooth: `p` where it leaves the gum, `way` it points, width, length."""

    def __init__(self, p, way, wide, long, bend=0.0, kind='fang', seed=1):
        self.seed, self.kind, self.wide, self.long = seed, kind, wide, long
        p, way = np.array(p, float), unit(way)
        side = np.array([-way[1], way[0]])
        root = p - way * wide * .55
        tip = p + way * long + side * bend
        mid = p + way * long * .48 - side * bend * .10
        L = np.array(spline([tuple(root), tuple(p), tuple(mid), tuple(tip)], closed=False, n=12))
        t = np.linspace(0, 1, len(L))
        if kind == 'chisel':
            w = wide * .5 * (1.0 - .16 * t + .07 * np.sin(t * 7 + seed)) * np.where(t > .95, .90, 1)
        else:
            # Swells out of the gum, then a long taper to a tip that is not a needle.
            w = wide * .5 * (np.clip(1 - t ** 1.75, 0, 1) * .96 + .04) * (1 + .12 * np.sin(np.pi * np.clip(t * 2.4, 0, 1))) + wide * .035
            w = w * (1 + .035 * np.sin(t * 11 + seed * 2.1))
        a, b = ribbon(L, w)
        if np.dot(a[10] - b[10], LIGHT) < 0:
            a, b = b, a
        end = L[-1] - L[-3]
        end = unit(end)
        if kind == 'chisel':
            # Worn to a slant, with a nick.
            s = unit(a[-1] - b[-1]) * np.linalg.norm(a[-1] - b[-1])
            cap = [a[-1] - end * wide * .10, a[-1] - s * .2 + end * wide * .06, a[-1] - s * .46 + end * wide * .16, a[-1] - s * .53 + end * wide * .07, a[-1] - s * .60 + end * wide * .16, a[-1] - s * .86 + end * wide * .20]
        elif kind == 'stump':
            n = int(len(L) * .62)
            a, b, L = a[:n], b[:n], L[:n]
            s = b[-1] - a[-1]
            cap = [a[-1] + s * .16 + end * wide * .22, a[-1] + s * .3 + end * wide * .02, a[-1] + s * .52 + end * wide * .26, a[-1] + s * .64 - end * wide * .10, a[-1] + s * .84 + end * wide * .13]
        else:
            cap = [L[-1] + end * wide * .05]
        self.a, self.b, self.L, self.end, self.tip = a, b, L, end, L[-1]
        self.shape = poly(tup(a) + tup(cap) + tup(b[::-1]))
        if kind == 'fang' and wide > 34 and rnd(seed, 3) < .6:
            # A chip out of the lit edge.
            q = a[int(len(a) * (.45 + .2 * rnd(seed, 4)))]
            inn = unit(b[12] - a[12])
            self.shape = self.shape.difference(P_(tuple(q - inn * 4 - end * wide * .14), tuple(q + inn * wide * .12 - end * wide * .03), tuple(q + inn * wide * .07 + end * wide * .04), tuple(q - inn * 4 + end * wide * .20)))
        self.shade_and_cuts()

    def at(self, u, v):
        """u along (0 root .. 1 tip), v across (0 lit side .. 1 dark side)."""
        i = u * (len(self.a) - 1)
        k = int(min(i, len(self.a) - 2))
        f = i - k
        p, q = self.a[k] * (1 - f) + self.a[k + 1] * f, self.b[k] * (1 - f) + self.b[k + 1] * f
        return p * (1 - v) + q * v

    def shade_and_cuts(self):
        s = self.seed
        # The dark side: one shape, its edge sawn by strokes that follow the round of the tooth.
        e = []
        steps = np.cumsum([.4 + 1.5 * rnd(i, s + 2) ** 1.6 for i in range(max(3, int(self.long / 17)))])
        steps = np.r_[0, steps] / steps[-1]
        for i, (a0, a1) in enumerate(zip(steps, steps[1:])):
            u0, u1 = .10 + .84 * a0, .10 + .84 * a1
            r = rnd(i, s)
            e.append(tuple(self.at(u0, .80 - .10 * r)))
            e.append(tuple(self.at(u0 + (u1 - u0) * (.5 + .4 * r), .80 - (.10 + .34 * rnd(i, s + 5)) * min(1.0, (u1 - u0) * 5))))
            e.append(tuple(self.at(u1 - (u1 - u0) * .06, .70 + .10 * r)))
        self.shade = poly([tuple(self.at(0, .70))] + e + [tuple(self.at(.97, .9)), tuple(self.at(1, 1.3)), tuple(self.at(.7, 1.3)), tuple(self.at(.4, 1.3)), tuple(self.at(0, 1.3))]).intersection(self.shape)
        cuts = []
        # Long cuts down from the gum, fat at the root; a crack in the big ones.
        for k, (v, l) in enumerate([(.16 + .06 * rnd(s, 7), .30 + .16 * rnd(s, 8)), (.36 + .06 * rnd(s, 9), .46 + .22 * rnd(s, 10)), (.56, .26 + .2 * rnd(s, 12))][:3 if self.wide > 34 else (2 if self.wide > 20 else 1)]):
            w = self.wide * (.060 if k == 1 else .042)
            cuts.append(taper([tuple(self.at(.10, v)), tuple(self.at(.10 + l * .5, v + .02)), tuple(self.at(.10 + l, v + .10 * (rnd(s, k) - .3)))], w, .4))
        if self.kind == 'chisel' or (self.wide > 44 and rnd(s, 14) < .7):
            cuts.append(taper([tuple(self.at(.98, .40)), tuple(self.at(.86, .44)), tuple(self.at(.80, .36)), tuple(self.at(.66, .42)), tuple(self.at(.56, .37))], self.wide * .05, .3))
        self.cuts = U(*cuts).intersection(self.shape)


def teardrop(p, long, r, lean=0.0, neck=.26):
    """Blood that hangs: a neck, a fat end, a point of light. Straight down from p."""
    x, y = p
    b = y + long
    c = x + lean
    g = poly(spline([(x - r * 1.5, y - r * .8), (x - r * .75, y + r * .5), (x + lean * .4 - r * neck * 1.15, y + (long - r) * .55), (c - r * .62, b - r * 1.75), (c - r, b - r * .72), (c - r * .58, b - r * .06), (c + r * .18, b + r * .10), (c + r * .86, b - r * .34), (c + r * .92, b - r * 1.1), (c + r * .48, b - r * 1.95), (x + lean * .4 + r * neck, y + (long - r) * .50), (x + r * .8, y + r * .3), (x + r * 1.5, y - r * .8)], n=6))
    wet = gouge((c - r * .55, b - r * 1.35), (c - r * .42, b - r * .35), r * .42, r * .16)
    return g, wet


def runs(tooth, up, seed):
    """Blood down a tooth: from the gum if it hangs, off the tip back to the root if it stands."""
    out, wet = [], []
    s = seed
    if up:
        for v, l, w in [(.30 + .3 * rnd(s, 1), .34 + .3 * rnd(s, 2), .15), (.70, .22 + .14 * rnd(s, 3), .11)][:2 if tooth.wide > 30 else 1]:
            q = [tooth.at(.04, v), tooth.at(.10 + l * .4, v + .03), tooth.at(.10 + l * .8, v + .02), tooth.at(.10 + l, v + .02)]
            out.append(taper(tup(q[:3]), tooth.wide * w * 1.7, tooth.wide * w * .42))
            e, r = q[3], tooth.wide * w * .55
            out.append(ell(e[0], e[1] - r * .3, r * .88, r * 1.3, math.degrees(math.atan2(*(unit(q[3] - q[2])[::-1]))) + 90))
        return U(*out).intersection(tooth.shape.buffer(.5))
    # Standing in blood from the last bite: the tip is red, and it has run.
    cap = [tuple(tooth.at(1, -.5)), tuple(tooth.at(1.0, 1.5)), tuple(tooth.at(.80, 1.2)), tuple(tooth.at(.70, .84)), tuple(tooth.at(.52, .74)), tuple(tooth.at(.66, .62)), tuple(tooth.at(.72, .50)), tuple(tooth.at(.40, .40)), tuple(tooth.at(.36, .31)), tuple(tooth.at(.64, .28)), tuple(tooth.at(.76, .12)), tuple(tooth.at(.70, -.3))]
    return poly(spline(cap, n=4)).intersection(tooth.shape)


def gum(edge, off, teeth, seed, up):
    """The gum along `edge` (control points), filled out to `off` (points off the page)."""
    L = np.array(spline(edge, closed=False, n=14))
    d = np.gradient(L, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    c = np.mean(np.array(off), axis=0)
    inward = np.stack([-d[:, 1], d[:, 0]], axis=1)
    if np.dot(inward[len(L) // 2], L[len(L) // 2] - c) < 0:
        inward = -inward
    line = LineString(tup(L))
    tot = line.length
    r = random.Random(seed)
    # Roots push the gum up over them; between two teeth it hangs in a torn tag.
    where = sorted([(line.project(Point(tuple(t.p0))), t) for t in teeth], key=lambda q: q[0])
    prof = np.zeros(len(L))
    s = np.linspace(0, tot, len(L))
    for q, t in where:
        prof = np.maximum(prof, 0) if False else prof
        prof += np.exp(-((s - q) / (t.wide * .42)) ** 2) * -t.wide * .16
    for (q0, t0), (q1, t1) in zip(where, where[1:]):
        m = (q0 + t0.wide * .5 + q1 - t1.wide * .5) / 2
        prof += np.exp(-((s - m) / (7 + 5 * r.random())) ** 2) * r.uniform(5, 13)
    prof += 2.6 * np.sin(s / 23 + seed) + 1.6 * np.sin(s / 9.1 + seed * 2)
    body = poly(tup(L + inward * prof[:, None]) + [tuple(o) for o in off])
    tags, cuts, red, bone, anchors = [], [], [], [], []
    # Torn tags: flesh hanging off the edge, each its own.
    for k in range(int(tot / 78)):
        q = (k + .2 + .6 * r.random()) * 78
        if any(abs(q - w) < t.wide * .55 for w, t in where):
            continue
        i = int(q / tot * (len(L) - 1))
        p, n = L[i] + inward[i] * prof[i], inward[i]
        fall = unit(n * .8 + DOWN * (.9 if up else -.1) + d[i] * r.uniform(-.5, .5))
        l, w = r.uniform(12, 30), r.uniform(9, 18)
        tags.append(taper([tuple(p - n * 8), tuple(p + fall * l * .4 + d[i] * 2), tuple(p + fall * l)], w, 2.4, mid=w * .5))
        anchors.append(p + n * 2)
    body = U(body, *tags)
    # Wet flesh along the edge: red, broken where it is bitten through, its outer side sawn.
    k = 0.0
    while k < tot - 10:
        ln = r.uniform(40, 120)
        i0, i1 = int(k / tot * (len(L) - 1)), int(min(tot, k + ln) / tot * (len(L) - 1))
        if i1 - i0 > 3:
            idx = np.arange(i0, i1 + 1)
            u = (idx - i0) / (i1 - i0)
            dep = np.sin(np.pi * u) ** .55 * r.uniform(9, 17)
            saw = np.where(idx % 4 < 2, 1.0, .62) * (1 + .25 * np.sin(idx * 2.3))
            e0 = L[idx] + inward[idx] * (prof[idx][:, None] - 4.2)
            e1 = L[idx] + inward[idx] * (prof[idx][:, None] - 4.2 - (dep * saw)[:, None])
            red.append(poly(tup(e0) + tup(e1[::-1])))
            # Light on it.
            if ln > 60 and np.dot(inward[i0], LIGHT) < .5:
                j = int(i0 + (i1 - i0) * .22)
                j2 = int(i0 + (i1 - i0) * r.uniform(.45, .62))
                if j2 - j > 2:
                    bone.append(taper(tup([L[j] + inward[j] * (prof[j] - 7), L[(j + j2) // 2] + inward[(j + j2) // 2] * (prof[(j + j2) // 2] - 8.5), L[j2] + inward[j2] * (prof[j2] - 7)]), .6, .6, mid=3.0))
        k += ln + r.uniform(5, 22)
    # Ridges of the gum: long cuts from over each root back into the black, red.
    for q, t in where:
        i = int(q / tot * (len(L) - 1))
        for v in (-.34, 0, .36):
            if r.random() < .62 and t.wide > 24:
                a = L[i] + d[i] * t.wide * v * 1.1 - inward[i] * (t.wide * .16 + 8)
                l = t.wide * r.uniform(.45, 1.25)
                b = a - inward[i] * l + d[i] * l * v * .8
                m = (a + b) / 2 + d[i] * r.uniform(-5, 5)
                cuts.append(taper([tuple(a), tuple(m), tuple(b)], t.wide * r.uniform(.12, .22), .5))
    return body, U(*red).intersection(body.buffer(-1.6)), U(*cuts).intersection(body.buffer(-2)), U(*bone).intersection(body.buffer(-1.6)), anchors


def piece(edge, off, specs, seed, up, f=lambda p: p):
    """specs: (share along the edge, width, length, bend, kind, lean)."""
    edge = [f(p) for p in edge]
    off = [f(p) for p in off]
    L = np.array(spline(edge, closed=False, n=30))
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]
    d = np.gradient(L, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    c = np.mean(np.array(off, float), axis=0)
    teeth = []
    for k, (u, wide, long, bend, kind, lean) in enumerate(specs):
        i = int(np.searchsorted(s, u * s[-1]))
        i = min(i, len(L) - 1)
        n = np.array([-d[i][1], d[i][0]])
        if np.dot(n, L[i] - c) < 0:
            n = -n
        if kind == 'chisel':
            n = np.array([0., 1. if up else -1.])
        t = Tooth(L[i], n + d[i] * lean, wide, long, bend, kind, seed * 3 + k)
        t.p0 = L[i]
        teeth.append(t)
    body, red, ridges, bone, anchors = gum(edge, off, teeth, seed, up)
    layers = []
    behind = [t for k, t in enumerate(teeth) if k % 2]
    front = [t for k, t in enumerate(teeth) if not k % 2]
    for t in behind + front:
        layers += [('k', t.shape.buffer(4.6, join_style=1)), ('b', t.shape), ('k', U(t.shade, t.cuts))]
        if t.kind == 'stump' or rnd(t.seed, 21) < .62:
            g = runs(t, up, t.seed)
            layers += [('r', g)]
    # The gum over the roots.
    layers += [('k', body), ('r', U(red, ridges)), ('b', bone)]
    for t in teeth:
        # A thick cuff of gum, and blood out of it.
        pass
    anch = [tuple(a) for a in anchors]
    tips = [tuple(t.tip) for t in teeth if t.wide > 26]
    return layers, anch, tips


def corner(seed, fx, fy):
    def f(p):
        return (p[0] * fx, p[1] * fy)
    if seed % 2:
        edge = [(-30, 262), (24, 240), (70, 204), (140, 182), (214, 152), (286, 106), (350, 70), (410, 42), (470, 22), (520, 10)]
        specs = [(.10, 50, 92, -10, 'fang', .10), (.225, 66, 156, 26, 'fang', -.06), (.36, 36, 58, 4, 'stump', .0), (.47, 54, 108, -14, 'fang', .16), (.60, 42, 72, 10, 'fang', -.10), (.715, 30, 58, -6, 'fang', .2), (.80, 24, 34, 3, 'fang', 0), (.89, 28, 46, 6, 'fang', .1)]
    else:
        edge = [(-30, 206), (30, 190), (78, 146), (140, 128), (196, 90), (270, 72), (352, 42), (430, 30), (520, 10)]
        specs = [(.09, 40, 66, 8, 'fang', -.1), (.20, 58, 120, -18, 'fang', .12), (.315, 62, 138, 16, 'fang', .04), (.46, 34, 48, 0, 'stump', .1), (.56, 46, 88, -12, 'fang', .2), (.68, 34, 64, 8, 'fang', -.08), (.79, 26, 40, 4, 'fang', .1), (.90, 22, 30, 0, 'fang', 0)]
    return piece(edge, [(540, -60), (-70, -60), (-70, 260)], specs, seed, fy > 0, f)


def lip(seed, fy):
    '''A plain length of torn gum, where nothing else lies.'''
    def f(p):
        return (p[0], p[1] * fy)
    edge = [(-330, 8), (-250, 16), (-180, 11), (-110, 22), (-40, 14), (30, 24), (100, 13), (170, 20), (240, 10), (330, 8)]
    specs = [(.10, 22, 26, 3, 'fang', 0), (.21, 28, 44, -5, 'fang', .15), (.33, 20, 20, 0, 'stump', 0), (.45, 30, 52, 5, 'fang', -.12), (.56, 24, 34, 0, 'fang', .1), (.66, 28, 30, 0, 'stump', 0), (.78, 26, 46, -6, 'fang', .1), (.90, 20, 24, 2, 'fang', 0)]
    if seed % 2:
        specs = [(1 - a, w, l * .9, -b, k, -n) for a, w, l, b, k, n in specs][::-1]
    return piece(edge, [(340, -60), (-340, -60)], specs, seed, fy > 0, f)


def middle(seed, fy):
    def f(p):
        return (p[0], p[1] * fy)
    if fy > 0:
        edge = [(-230, 4), (-170, 14), (-110, 22), (-62, 44), (-20, 52), (8, 46), (40, 56), (84, 38), (130, 26), (186, 16), (230, 4)]
        specs = [(.10, 22, 26, 4, 'fang', .1), (.235, 30, 50, -6, 'fang', .1), (.335, 24, 26, 0, 'stump', 0), (.450, 50, 124, 12, 'chisel', .05), (.556, 44, 108, -9, 'chisel', -.02), (.70, 30, 56, 7, 'fang', -.1), (.80, 24, 40, -4, 'fang', .1), (.90, 20, 26, 2, 'fang', 0)]
    else:
        edge = [(-230, 4), (-164, 12), (-100, 20), (-50, 34), (-8, 44), (34, 36), (80, 40), (120, 24), (180, 12), (230, 4)]
        specs = [(.12, 24, 36, -4, 'fang', 0), (.24, 28, 34, 2, 'stump', .1), (.40, 36, 112, -10, 'chisel', -.06), (.49, 38, 126, 8, 'chisel', -.02), (.63, 26, 46, 4, 'fang', 0), (.75, 32, 60, -6, 'fang', -.1), (.87, 20, 28, 3, 'fang', 0)]
    return piece(edge, [(240, -60), (-240, -60)], specs, seed, fy > 0, f)


# --------------------------------------------------------------------- strands
def strand(k):
    """Blood that hangs, from a bead to the thread that tears."""
    P = [(16, 10, .7), (38, 12, .42), (74, 13.5, .30), (112, 14, .20)]
    if k < 4:
        long, r, neck = P[k]
        g, w = teardrop((0, 0), long, r, [0, 2, -3, 4][k], neck)
        # The root is a torn collar.
        g = U(g, P_((-22, -9), (22, -9), (13, 0), (6, 5 + k), (-5, 6 + k), (-14, 1)))
        return g, w
    if k == 4:
        stump = poly(spline([(-21, -9), (21, -9), (11, 2), (4.5, 16), (2.4, 34), (.4, 46, 'c'), (-2.2, 30), (-4.6, 14), (-12, 2)], n=5))
        d, w = teardrop((4, 74), 72, 14.5, 0, .1)
        d = poly(spline([(4, 62, 'c'), (8, 86), (14, 106), (19.5, 124), (17, 138), (7, 145), (-5, 142), (-11, 130), (-8, 112), (-1, 88)], n=6))
        return U(stump, d), gouge((-5, 118), (-4, 134), 5.0, 1.6)
    stump = poly(spline([(-21, -9), (21, -9), (10, 3), (5, 13), (0, 20), (-6, 12), (-12, 2)], n=5))
    d = poly(spline([(6, 150, 'c'), (11, 168), (18, 186), (16, 202), (5, 208), (-7, 204), (-10, 190), (0, 170)], n=6))
    return U(stump, d, ell(-9, 138, 3.2, 4.6)), gouge((-4, 182), (-3, 198), 4.6, 1.4)


def bridge(k):
    """A rope from a tooth to the next: taut, sagging, hanging thin, torn."""
    A, B = np.array([0., -16.]), np.array([190., -16.])
    sag = [40, 66, 100, 0][k]
    if k < 3:
        pts = [A, A * .72 + B * .28 + DOWN * sag * .8, A * .48 + B * .52 + DOWN * sag, A * .24 + B * .76 + DOWN * sag * .74, B]
        L = np.array(spline(tup(pts), closed=False, n=12))
        t = np.linspace(0, 1, len(L))
        thin = [4.4, 3.2, 2.0][k]
        w = thin + [9, 10, 11][k] * (np.abs(t - .5) * 2) ** 2.2
        for c, a, s in ([(.5, 3.0, .10)], [(.46, 8.0, .08), (.74, 2.6, .05)], [(.47, 10.0, .06), (.22, 3.0, .04), (.72, 2.4, .05)])[k]:
            w = w + a * np.exp(-((t - c) / s) ** 2)
        a, b = ribbon(L, w)
        g = poly(tup(a) + tup(b[::-1]))
        m = L[int(len(L) * .47)]
        wet = U(gouge(tuple(m + [-9, -3]), tuple(m + [-1, 3]), 4, 1), gouge(tuple(L[5] + [-5, 2]), tuple(L[12] + [-4, 2]), 3.4, 0))
        if k == 2:
            d, dw = teardrop(tuple(m), 34, 9, 1, .5)
            g, wet = U(g, d), U(wet, dw)
        return g, wet.intersection(g.buffer(-.8))
    a = taper([(0, -8), (3, 24), (12, 62), (10, 84)], 24, 3.4, mid=8)
    b = taper([(190, -10), (187, 36), (177, 74), (180, 104)], 22, 3.0, mid=7)
    d, dw = teardrop((178, 98), 24, 8, 2, .5)
    return U(a, b, d, ell(88, 128, 7, 10, 12), ell(101, 106, 3.4, 5)), U(dw, gouge((85, 121), (84, 131), 3, .6))


# ------------------------------------------------------------------------ rats
def rat(gape, seed=1):
    """A rat's head pushed in from the left, its neck off the page. gape: 0 shut .. 1 wide."""
    reseed(70 + seed)
    j = gape * 24
    # The skull and the upper jaw, then the lower jaw on its hinge at (96, 108).
    top = [(-150, 4), (-90, -4), (-30, 2), (20, 4), (60, 18), (104, 34), (146, 56), (182, 76), (204, 84), (213, 94), (211, 104), (203, 112, 'c'), (186, 113), (164, 112), (140, 112), (118, 112), (100, 116), (80, 140), (30, 160), (-40, 168), (-150, 172)]
    skull = furred(spline(top, n=8), 9, 10, .9, [(.0, .18), (.60, .92)])
    h = (92, 112)
    low = affinity.rotate(poly(spline([(70, 104), (96, 112), (124, 122), (152, 126), (176, 124), (190, 120), (193, 128), (182, 138), (154, 146), (120, 148), (84, 146), (40, 160), (30, 130)], n=8)), j, origin=h)
    lowf = furred(list(low.exterior.coords)[:-1], 7, 9, -.8, [(.45, .95)])
    mouth = affinity.rotate(P_((96, 112), (190, 122), (176, 130), (120, 128)), j, origin=h).union(P_((92, 110), (200, 110), (190, 120), (100, 124)))
    wedge = P_((92, 112), (202, 108), tuple(affinity.rotate(Point(188, 122), j, origin=h).coords[0]), (150, 120 + j * .9))
    ear = S((26, 24, 'c'), (2, 10), (-18, -16), (-16, -38), (0, -48, 'c'), (6, -30, 'c'), (16, -50, 'c'), (36, -38), (52, -8), (56, 22, 'c'))
    inner = S((30, 20, 'c'), (10, 8), (-8, -14), (-8, -30), (-2, -34, 'c'), (8, -14, 'c'), (18, -38, 'c'), (32, -26), (42, 0))
    ear2 = S((68, 24, 'c'), (60, 2), (66, -22), (84, -36, 'c'), (90, -26, 'c'), (94, -12), (94, 12), (90, 32, 'c'))
    # Teeth: two long ones above, two below.
    up = [Tooth((194, 108), (-.16, 1), 15, 30 + 6 * gape, -5, 'chisel', 4), Tooth((180, 110), (-.14, 1), 13, 27 + 6 * gape, -4, 'chisel', 6)]
    dn0 = affinity.rotate(LineString([(184, 124), (176, 92)]), j, origin=h).coords
    dn = [Tooth(dn0[0], np.array(dn0[1]) - np.array(dn0[0]), 12, 30, 5, 'chisel', 8)]
    back = [Tooth((150, 110), (-.1, 1), 12, 11, 0, 'fang', 9), Tooth((134, 110), (-.1, 1), 13, 13, 0, 'fang', 10), Tooth((118, 112), (-.1, 1), 12, 10, 0, 'fang', 11)]
    tongue = affinity.rotate(S((104, 118), (132, 112), (160, 112), (172, 118), (160, 126), (128, 126)), j * .72, origin=h)
    whisk = G((178, 92, 262, 58, 3.4, 10), (180, 96, 276, 88, 3.4, 8), (178, 100, 262, 116, 3.2, -6), (172, 90, 238, 40, 2.6, 8))
    eye = S((94, 44, 'c'), (112, 46), (128, 53), (140, 64, 'c'), (124, 66), (106, 60))
    brow = G((84, 34, 132, 47, 6.5, -2), (92, 70, 124, 76, 3.4, 4))
    fl = lambda x, y: 12 + 14 * math.sin(x / 60) + (y - 70) * .14
    light = lambda x, y: max(0.0, min(1.0, (58 - y + x * .16) / 74)) if x < 168 else 0.0
    f = fur(skull.difference(U(eye.buffer(9), ear.buffer(4), Box(150, 40, 260, 130))), fl, light, 12, 22, 4.6, 5, seed)
    f2 = G((-60, 150, -24, 140, 4.0, 2), (-10, 148, 22, 134, 3.6, 2), (34, 138, 62, 122, 4.0, 2), (-100, 146, -70, 138, 4, 2), (-40, 124, -8, 116, 3, 2), (20, 116, 44, 106, 3, 2))
    muzzle = G((120, 70, 152, 70, 3.6, -4), (126, 80, 158, 80, 3.2, -4), (128, 90, 150, 92, 2.6, -3), (154, 64, 186, 80, 4.4, -2), (170, 88, 196, 92, 3, -2))
    nose = S((200, 86), (212, 90), (214, 100), (206, 106), (199, 100))
    L = [('k', U(skull, lowf, ear, ear2, whisk)), ('k', wedge)]
    if gape > .25:
        L += [('r', tongue)]
    for t in back + dn + up:
        L += [('k', t.shape.buffer(2.6)), ('b', t.shape), ('k', U(t.shade, t.cuts))]
    L += [('b', U(inner, f, f2, muzzle)), 
          ('k', U(gouge((22, 8), (14, -28), 5, 2), gouge((36, 10), (30, -22), 4, -1))),
          ('b', U(eye, brow)), ('k', ell(121, 57, 5.6, 6.4)), ('r', ell(121, 57, 2.2, 2.6)), ('b', S((74, 16), (70, -4), (80, -22), (86, -8), (84, 12)).buffer(-1)), ('b', gouge((200, 88), (209, 92), 3, 1)),
          # Blood on the muzzle.
          ('r', U(S((160, 112, 'c'), (172, 98), (190, 96), (204, 100), (206, 112, 'c'), (196, 109), (192, 118), (188, 109), (176, 110), (172, 124), (167, 111)), affinity.rotate(U(teardrop((170, 134), 26, 6)[0], teardrop((148, 140), 15, 5)[0]), 0)).difference(U(*[t.shape for t in up])))]
    # Over the red, the upper teeth once more.
    for t in up:
        L += [('b', t.shape), ('k', U(t.shade, t.cuts)), ('r', runs(t, True, t.seed).buffer(.4))]
    return L


if __name__ == '__main__':
    from look import paint, COL
    from PIL import Image
    W, H = int(sys.argv[2]) if len(sys.argv) > 2 else 1280, 720
    sc = 1.3
    im = Image.new('RGB', (int(W * sc), int(H * sc)), (214, 198, 165))
    def put(layers, at, k=1.0, flip=False):
        if flip:
            layers = [(r, affinity.scale(g, -1, 1, origin=(0, 0))) for r, g in layers]
        paint(im, layers, (at[0] * sc, at[1] * sc), sc * k, 2)
    put(rat(.9, 1), (30, 226), .84)
    put(rat(.35, 2), (W - 20, 420), .84, True)
    for x in (W / 2 - 330, W / 2 + 330):
        for fy, y in ((1, 0), (-1, H)):
            put(lip(20 + int(x > W / 2), fy)[0], (x, y), .8)
    A = {}
    todo = []
    for name, fx, fy, seed, at in [('tl', 1, 1, 1, (0, 0)), ('tr', -1, 1, 2, (W, 0)), ('bl', 1, -1, 4, (0, H)), ('br', -1, -1, 5, (W, H))]:
        L, anc, tips = corner(seed, fx, fy)
        A[name] = (anc, tips, at)
        todo.append((L, at, .84))
    for n in ('tl', 'tr'):
        anc, tips, at = A[n]
        for i, p in enumerate(anc[:4]):
            g, w = strand([3, 1, 2, 4][i])
            put([('r', g), ('b', w)], (at[0] + p[0] * .84, at[1] + p[1] * .84 - 6), .8)
    for a in todo:
        put(*a)
    for fy, at in ((1, (W / 2, 0)), (-1, (W / 2, H))):
        L, anc, tips = middle(8 + fy, fy)
        put(L, at)
    for i in range(6):
        g, w = strand(i)
        put([('r', g), ('b', w)], (360 + i * 70, 260))
    for i in range(4):
        g, w = bridge(i)
        put([('r', g), ('b', w)], (330 + (i % 2) * 260, 430 + (i // 2) * 90))
    im.save(sys.argv[1], quality=92)