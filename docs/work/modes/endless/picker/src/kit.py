"""A small woodcut kit: splines, tapered gouges, fur and hatching as polygons.

Everything is in a 100x100 box (y down). A motif is an ordered list of
(role, geometry); roles are k (ink), b (bone), r (red)."""
import math, random
import numpy as np
from shapely.geometry import Polygon, Point, LineString
from shapely.ops import unary_union
from shapely import affinity

R = random.Random(7)


def reseed(n):
    R.seed(n)


def spline(pts, closed=True, n=10):
    """Catmull-Rom through pts; a third item 'c' makes a hard corner."""
    P = [(p[0], p[1]) for p in pts]
    C = [len(p) > 2 for p in pts]
    N = len(P)
    out = []
    rng = range(N) if closed else range(N - 1)
    for i in rng:
        j = (i + 1) % N
        p1 = np.array(P[i], float)
        p2 = np.array(P[j], float)
        p0 = np.array(P[i - 1], float) if (closed or i > 0) else p1
        p3 = np.array(P[(i + 2) % N], float) if (closed or i + 2 < N) else p2
        t1 = (p2 - p1) * 0.35 if C[i] else (p2 - p0) * 0.5
        t2 = (p2 - p1) * 0.35 if C[j] else (p3 - p1) * 0.5
        for k in range(n):
            t = k / n
            out.append(tuple((2*t**3 - 3*t*t + 1) * p1 + (t**3 - 2*t*t + t) * t1 + (-2*t**3 + 3*t*t) * p2 + (t**3 - t*t) * t2))
    if not closed:
        out.append(P[-1])
    return out


def poly(pts):
    g = Polygon(pts)
    return g if g.is_valid else g.buffer(0)


def S(*pts):
    return poly(spline(list(pts)))


def P_(*pts):
    return poly(list(pts))


def ell(x, y, rx, ry=None, rot=0, n=40):
    ry = rx if ry is None else ry
    g = Polygon([(x + rx * math.cos(a), y + ry * math.sin(a)) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)])
    return affinity.rotate(g, rot, origin=(x, y)) if rot else g


def taper(pts, w0, w1, n=10, mid=None):
    """A stroke along a spline, w0 wide at the start and w1 at the end."""
    L = np.array(spline(pts, closed=False, n=n))
    d = np.gradient(L, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    nrm = np.stack([-d[:, 1], d[:, 0]], axis=1)
    t = np.linspace(0, 1, len(L))
    if mid is None:
        w = w0 + (w1 - w0) * t
    else:
        w = np.where(t < .5, w0 + (mid - w0) * t * 2, mid + (w1 - mid) * (t * 2 - 1))
    a = L + nrm * w[:, None] / 2
    b = L - nrm * w[:, None] / 2
    qs = []
    for i in range(len(L) - 1):
        q = Polygon([a[i], a[i + 1], b[i + 1], b[i]])
        qs.append(q if q.is_valid else q.buffer(0))
        qs.append(Point(L[i]).buffer(max(.05, w[i] / 2), 6))
    return unary_union(qs).buffer(.05)


def gouge(a, b, w, bow=0.0, n=8):
    """A tapered cut from a to b, w wide, bowing sideways by `bow`."""
    a = np.array(a, float)
    b = np.array(b, float)
    d = b - a
    l = max(1e-6, np.linalg.norm(d))
    nr = np.array([-d[1], d[0]]) / l
    t = np.linspace(0, 1, n)
    prof = np.sin(np.pi * t) ** 0.8
    base = a + np.outer(t, d) + np.outer(np.sin(np.pi * t) * bow, nr)
    up = base + np.outer(prof * w * .5, nr)
    dn = base - np.outer(prof * w * .5, nr)
    return poly([tuple(p) for p in up] + [tuple(p) for p in dn[::-1][1:-1]])


def G(*gs):
    """Many gouges: (x0,y0,x1,y1,w[,bow])."""
    return unary_union([gouge((g[0], g[1]), (g[2], g[3]), g[4], g[5] if len(g) > 5 else 0) for g in gs])


def furred(pts, L=3.0, step=3.2, lean=0.8, rng=None, jitter=0.5):
    """Adds tufts along an outline. rng: (from, to) shares of it that grow fur."""
    pts = list(pts)
    line = LineString(pts + [pts[0]])
    tot = line.length
    ccw = Polygon(pts).exterior.is_ccw
    out = []
    s = 0.0
    while s < tot:
        u = s / tot
        p = np.array(line.interpolate(s).coords[0])
        q = np.array(line.interpolate(min(tot, s + .4)).coords[0])
        t = q - p
        t /= max(1e-6, np.linalg.norm(t))
        nr = np.array([t[1], -t[0]])
        if not ccw:
            nr = -nr
        on = rng is None or any(a <= u <= b for a, b in rng)
        out.append(tuple(p))
        if on:
            st = step * (1 + R.uniform(-jitter, jitter))
            l = L * (1 + R.uniform(-jitter, jitter))
            m = np.array(line.interpolate(min(tot, s + st * .55)).coords[0])
            out.append(tuple(m + nr * l + t * l * lean))
            s += st
        else:
            s += 1.2
    return poly(out)


def fur(shape, flow, light, spacing=4.0, length=7.0, w=1.5, inset=1.6, seed=1, bow=0.6):
    """Fur cuts inside a shape. flow(x,y) -> degrees; light(x,y) -> 0..1."""
    r = random.Random(seed)
    inner = shape.buffer(-inset)
    if inner.is_empty:
        return inner
    x0, y0, x1, y1 = inner.bounds
    out = []
    y = y0
    row = 0
    while y < y1:
        x = x0 + (row % 2) * spacing * .5
        while x < x1:
            px = x + r.uniform(-.3, .3) * spacing
            py = y + r.uniform(-.3, .3) * spacing * .6
            k = light(px, py)
            if k > .06 and inner.contains(Point(px, py)):
                a = math.radians(flow(px, py)) + r.uniform(-.14, .14)
                l = length * (.55 + .6 * k) * r.uniform(.75, 1.2)
                ww = w * (.45 + .75 * k) * r.uniform(.8, 1.15)
                dx, dy = math.cos(a) * l / 2, math.sin(a) * l / 2
                out.append(gouge((px - dx, py - dy), (px + dx, py + dy), ww, r.uniform(-bow, bow), 6))
            x += spacing
        y += spacing * .62
        row += 1
    return unary_union(out).intersection(inner) if out else Polygon()


def hatch(shape, angle, spacing=3.0, w=1.2, inset=0.0, light=None, bow=0.0, taperlen=1.0, seed=3):
    """Parallel tapered cuts across a shape. light(x,y) scales their width."""
    r = random.Random(seed)
    inner = shape.buffer(-inset) if inset else shape
    if inner.is_empty:
        return inner
    cx, cy = inner.centroid.x, inner.centroid.y
    rad = 90
    a = math.radians(angle)
    d = np.array([math.cos(a), math.sin(a)])
    nr = np.array([-d[1], d[0]])
    out = []
    k = -rad
    while k < rad:
        o = np.array([cx, cy]) + nr * (k + r.uniform(-.12, .12) * spacing)
        seg = LineString([tuple(o - d * rad), tuple(o + d * rad)]).intersection(inner)
        for g in getattr(seg, 'geoms', [seg]):
            if g.is_empty or g.length < 1.6:
                continue
            p, q = np.array(g.coords[0]), np.array(g.coords[-1])
            m = (p + q) / 2
            lk = 1.0
            if light:
                # Keep the part of the line that lies in the wanted tone.
                ts = np.linspace(0, 1, 24)
                keep = [t for t in ts if light(*(p + (q - p) * t)) > .3]
                if len(keep) < 2:
                    continue
                p, q = p + (q - p) * keep[0], p + (q - p) * keep[-1]
                m = (p + q) / 2
                lk = min(1.0, light(m[0], m[1]))
            l = taperlen * (1 + r.uniform(-.08, .05))
            out.append(gouge(tuple(m + (p - m) * l), tuple(m + (q - m) * l), w * (.55 + .45 * lk), bow))
        k += spacing
    return unary_union(out).intersection(inner) if out else Polygon()


def polys(g):
    if g.is_empty:
        return []
    if g.geom_type == 'Polygon':
        return [g]
    return [x for y in getattr(g, 'geoms', []) for x in polys(y)]


def knife(g, amp=0.16, tol=0.12):
    """The knife's hand: facets and a tiny wobble on every edge."""
    g = g.simplify(tol)

    def rr(coords):
        return [(x + R.uniform(-amp, amp), y + R.uniform(-amp, amp)) for x, y in list(coords)[:-1]]
    out = []
    for p in polys(g):
        q = Polygon(rr(p.exterior.coords), [rr(h.coords) for h in p.interiors if len(h.coords) > 4])
        out.append(q if q.is_valid else q.buffer(0))
    return unary_union(out) if out else g


def M(g, sx=1, sy=1, rot=0, dx=0, dy=0, o=(50, 50)):
    if sx != 1 or sy != 1:
        g = affinity.scale(g, sx, sy, origin=o)
    if rot:
        g = affinity.rotate(g, rot, origin=o)
    return affinity.translate(g, dx, dy) if dx or dy else g


def ML(layers, *a, **k):
    return [(role, M(g, *a, **k)) for role, g in layers]


def flip(g, x=50):
    return affinity.scale(g, -1, 1, origin=(x, 50))


def U(*gs):
    return unary_union([g for g in gs if not g.is_empty])


def flesh(shape, outline=2.4, shade=None, w=1.3, spacing=2.8, angle=60, extra=None, seed=3):
    """A light object: thick ink contour, bone body, ink hatch where shade > 0."""
    inner = shape.buffer(-outline, join_style=2)
    layers = [('k', shape), ('b', inner)]
    if shade:
        layers.append(('k', hatch(inner, angle, spacing, w, 0, shade, .4, 1.0, seed)))
    if extra is not None:
        layers.append(('k', extra))
    return layers


def rays(cx, cy, n, r0, r1, w, jitter=.15, a0=0.0):
    out = []
    for i in range(n):
        a = a0 + 2 * math.pi * i / n + R.uniform(-.03, .03)
        rr = r1 * (1 - R.uniform(0, jitter))
        c, s = math.cos(a), math.sin(a)
        nx, ny = -s * w / 2, c * w / 2
        out.append(P_((cx + c*r0 + nx*.5, cy + s*r0 + ny*.5), (cx + c*rr*.75 + nx, cy + s*rr*.75 + ny), (cx + c*rr, cy + s*rr), (cx + c*rr*.75 - nx, cy + s*rr*.75 - ny), (cx + c*r0 - nx*.5, cy + s*r0 - ny*.5)))
    return unary_union(out)


def rim(layers, w):
    return unary_union([g for _, g in layers]).buffer(w, join_style=1)


def path(g, d=1):
    s = []

    def f(v):
        t = '%.*f' % (d, v)
        t = t[:-2] if t.endswith('.0') else t
        return '0' if t in ('-0', '') else t
    for p in polys(g):
        if p.area < .1:
            continue
        for ring in [p.exterior] + list(p.interiors):
            c = list(ring.coords)[:-1]
            if len(c) >= 3:
                s.append('M' + ' '.join(f(x) + ' ' + f(y) for x, y in c) + 'Z')
    return ''.join(s)
