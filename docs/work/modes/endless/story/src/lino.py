"""A lino block cut in code: the knife, the gouge and the press for the Telling's plates.

A block is an index canvas (PIL 'L'): every pixel is one ink, never a mix. Shapes are
given in plate units (a plate is 1200 x 600) and cut at S pixels a unit, then printed
at S/2 (two pixels a unit, so 1440 lines of screen show it one to one) by averaging
2x2, which is the only softening a pixel ever gets: the edge of a cut.

Inks (indices): INK the block, BONE the paper the knife lays bare, RED the second
block (stone, blood, fire, an eye), DARK a second black for parts of one mass, GREY
for old stone and iron, CHURCH the enemy's ink (printed white here and tinted in the
engine with EnemyInk.bright()), CLEAR nothing (overlays only).

The marks:
  ribbon()   a cut along a path, its width a profile of the way along it: a V-cut
             tapers at both ends, a knife sliver from a root to a point
  family()   a bank of cuts along a family of curves, each one as wide as the light
             wants there (white line: tone is the width of the cut), broken where the
             light fails, never two neighbours alike
  rim()      slivers cut along the lit side of a shape, inside it, in broken runs
  comb()     short cuts off an edge into a mass: fur, feathers, grass, flame
  chatter()  the ridges a gouge leaves standing in a cleared field
  rough()    an outline cut by hand: straight knife runs, a wobble, nicks
"""
import math, random
import numpy as np
from PIL import Image, ImageDraw

INK, BONE, RED, DARK, GREY, CHURCH, YELLOW = 0, 1, 2, 3, 4, 5, 6
CLEAR = 255
RGB = {
    INK: (25, 21, 18),
    BONE: (255, 241, 207),
    RED: (152, 41, 31),
    DARK: (43, 36, 30),
    GREY: (107, 97, 87),
    CHURCH: (255, 255, 255),
    YELLOW: (224, 169, 44),
}
# how the preview shows the Church's ink (verdigris on black, EnemyInk.bright())
CHURCH_PREVIEW = (41, 168, 153)

W, H = 1200, 600


def clamp(v, a=0.0, b=1.0):
    return a if v < a else b if v > b else v


def smooth(a, b, v):
    t = clamp((v - a) / (b - a)) if b != a else (1.0 if v >= a else 0.0)
    return t * t * (3 - 2 * t)


def lerp(a, b, t):
    return a + (b - a) * t


# ------------------------------------------------------------------------ noise
class Noise:
    """Value noise in plate units: smooth bumps `scale` units across, -1..1."""

    def __init__(self, seed, scale, w=W, h=H, sy=None):
        r = np.random.RandomState(seed)
        self.scale = scale
        self.sy = sy or scale
        gw, gh = int(w / scale) + 4, int(h / self.sy) + 4
        self.g = r.uniform(-1, 1, (gh, gw))

    def __call__(self, x, y):
        fx, fy = x / self.scale + 1, y / self.sy + 1
        ix, iy = int(math.floor(fx)), int(math.floor(fy))
        tx, ty = fx - ix, fy - iy
        tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
        gh, gw = self.g.shape
        ix, iy = max(0, min(gw - 2, ix)), max(0, min(gh - 2, iy))
        a, b = self.g[iy, ix], self.g[iy, ix + 1]
        c, d = self.g[iy + 1, ix], self.g[iy + 1, ix + 1]
        return lerp(lerp(a, b, tx), lerp(c, d, tx), ty)


def noise_field(seed, scale, shape, px):
    """The same kind of noise as an array the size of a canvas (px pixels a unit)."""
    r = np.random.RandomState(seed)
    h, w = shape
    gw, gh = max(2, int(w / (scale * px)) + 2), max(2, int(h / (scale * px)) + 2)
    g = (r.uniform(0, 255, (gh, gw))).astype(np.uint8)
    im = Image.fromarray(g, 'L').resize((w + int(scale * px * 2), h + int(scale * px * 2)), Image.BICUBIC)
    a = np.asarray(im, dtype=np.float32)[:h, :w]
    return a / 127.5 - 1.0


# ------------------------------------------------------------------------ paths
def catmull(pts, n=8):
    """A smooth path through the points (Catmull-Rom), n samples a span."""
    pts = [np.asarray(p, float) for p in pts]
    if len(pts) < 3:
        a, b = pts[0], pts[-1]
        return [tuple(a + (b - a) * t) for t in np.linspace(0, 1, max(2, n))]
    P = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for t in np.linspace(0, 1, n, endpoint=False):
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)))
    out.append(tuple(pts[-1]))
    return out


def resample(pts, step):
    """Points every `step` units along the path."""
    pts = np.asarray(pts, float)
    if len(pts) < 2:
        return pts
    seg = np.hypot(*np.diff(pts, axis=0).T)
    L = np.concatenate([[0], np.cumsum(seg)])
    if L[-1] <= 1e-6:
        return pts[:1]
    n = max(2, int(L[-1] / step) + 1)
    s = np.linspace(0, L[-1], n)
    return np.stack([np.interp(s, L, pts[:, 0]), np.interp(s, L, pts[:, 1])], 1)


def bend(a, b, sag, n=12):
    """A path from a to b bowed sideways by `sag` (units, + to the left of a->b)."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = b - a
    nrm = np.array([-d[1], d[0]]) / (np.hypot(*d) + 1e-9)
    return [tuple(a + d * t + nrm * sag * 4 * t * (1 - t)) for t in np.linspace(0, 1, n)]


# ------------------------------------------------------------------------ widths
def v_cut(t, peak=0.45, p=0.8):
    """Both ends to a point, widest at `peak`."""
    if t <= peak:
        return (t / peak) ** p if peak > 0 else 1.0
    return ((1 - t) / (1 - peak)) ** p if peak < 1 else 1.0


def knife(t, root=0.08):
    """From a blunt root to a long point: a sliver."""
    if t < root:
        return 0.55 + 0.45 * t / root
    return ((1 - t) / (1 - root)) ** 0.9


def gouge_w(t):
    """A U-gouge: in quick, full, and out to a point."""
    if t < 0.12:
        return 0.35 + 0.65 * t / 0.12
    if t > 0.7:
        return ((1 - t) / 0.3) ** 0.75
    return 1.0


def ribbon(path, width, prof=v_cut, wob=0.0, seed=0, step=1.2, w_at=None):
    """The outline of a cut along `path`: `width` units at its fullest times `prof(t)`
    (and times w_at(x, y) if given); `wob` lets the knife wander sideways."""
    p = resample(catmull(path, 6) if len(path) > 2 else path, step)
    if len(p) < 2:
        return None
    d = np.gradient(p, axis=0)
    d /= (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    nrm = np.stack([-d[:, 1], d[:, 0]], 1)
    n = len(p)
    t = np.linspace(0, 1, n)
    w = np.array([max(0.0, prof(tt)) for tt in t]) * width
    if w_at is not None:
        w *= np.array([w_at(x, y) for x, y in p])
    if wob:
        r = random.Random(seed)
        ph, fr = r.uniform(0, 6.3), r.uniform(0.05, 0.12)
        off = np.array([math.sin(i * fr * step + ph) * wob + r.uniform(-wob, wob) * 0.35 for i in range(n)])
        p = p + nrm * off[:, None]
    # a little asymmetry: a knife leans
    lean = 0.5 + random.Random(seed + 7).uniform(-0.12, 0.12)
    L = p + nrm * (w * lean)[:, None]
    R = p - nrm * (w * (1 - lean))[:, None]
    return [tuple(q) for q in L] + [tuple(q) for q in R[::-1]]


# ------------------------------------------------------------------------ outlines
def rough(pts, amp=0.8, seed=0, step=3.0, nicks=0, nick_d=2.5, closed=True):
    """A hand-cut outline: resampled, each point pushed off by a little noise, and a few
    nicks (small V bites into the mass)."""
    r = random.Random(seed)
    P = list(pts) + ([pts[0]] if closed else [])
    p = resample(P, step)
    d = np.gradient(p, axis=0)
    d /= (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    nrm = np.stack([-d[:, 1], d[:, 0]], 1)
    nz = Noise(seed, 9.0, 4000, 40)
    out = []
    for i, q in enumerate(p):
        o = nz(i * step * 0.9 % 3990, 7) * amp + r.uniform(-amp, amp) * 0.25
        out.append(q + nrm[i] * o)
    out = np.array(out)
    if nicks:
        idx = sorted(r.sample(range(2, len(out) - 2), min(nicks, max(0, len(out) - 4))))
        res = []
        for i, q in enumerate(out):
            res.append(tuple(q))
            if i in idx:
                dep = nick_d * r.uniform(0.6, 1.4)
                res.append(tuple(q - nrm[i] * dep + d[i] * r.uniform(-0.6, 0.6)))
        return res
    return [tuple(q) for q in out]


def poly_pts(c, rx, ry, n=28, rot=0.0, seed=0, jag=0.04, start=0.0):
    """An uneven ellipse cut in n knife strokes."""
    r = random.Random(seed)
    out = []
    for k in range(n):
        a = start + 2 * math.pi * k / n + r.uniform(-0.3, 0.3) * 2 * math.pi / n
        f = 1 + r.uniform(-jag, jag)
        x, y = math.cos(a) * rx * f, math.sin(a) * ry * f
        cr, sr = math.cos(rot), math.sin(rot)
        out.append((c[0] + x * cr - y * sr, c[1] + x * sr + y * cr))
    return out


def inside(pts, x, y):
    """Point in polygon (even-odd)."""
    n = len(pts)
    ins = False
    j = n - 1
    for i in range(n):
        xi, yi = pts[i]
        xj, yj = pts[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-12) + xi:
            ins = not ins
        j = i
    return ins


# ------------------------------------------------------------------------ the block
class Block:
    """An index canvas in plate units. `box` (x, y, w, h) is the part of the plate it
    holds (an overlay holds a part); S pixels a unit."""

    def __init__(self, box=(0, 0, W, H), S=4, fill=INK):
        self.box = box
        self.S = S
        self.size = (int(round(box[2] * S)), int(round(box[3] * S)))
        self.img = Image.new('L', self.size, fill)
        self.d = ImageDraw.Draw(self.img)

    def P(self, pts):
        x0, y0, S = self.box[0], self.box[1], self.S
        return [((x - x0) * S, (y - y0) * S) for x, y in pts]

    def poly(self, pts, c):
        if pts and len(pts) >= 3:
            self.d.polygon(self.P(pts), fill=c)

    def polys(self, L, c):
        for p in L:
            self.poly(p, c)

    def line(self, pts, c, w):
        self.d.line(self.P(pts), fill=c, width=max(1, int(round(w * self.S))), joint='curve')

    def dot(self, x, y, r, c):
        S = self.S
        X, Y = (x - self.box[0]) * S, (y - self.box[1]) * S
        self.d.ellipse((X - r * S, Y - r * S, X + r * S, Y + r * S), fill=c)

    # ---- masks: a mask is an 'L' image the canvas's size, 255 inside
    def new_mask(self):
        return Image.new('L', self.size, 0)

    def mask_of(self, polys, holes=()):
        m = self.new_mask()
        d = ImageDraw.Draw(m)
        for p in polys:
            if len(p) >= 3:
                d.polygon(self.P(p), fill=255)
        for p in holes:
            if len(p) >= 3:
                d.polygon(self.P(p), fill=0)
        return m

    def index_mask(self, *inks):
        a = np.asarray(self.img)
        return Image.fromarray((np.isin(a, inks) * 255).astype(np.uint8), 'L')

    def paint(self, layer, c, region=None):
        """Lay ink `c` where the layer mask is set (and inside `region` if given)."""
        a = np.array(self.img)
        m = np.asarray(layer) > 127
        if region is not None:
            m &= np.asarray(region) > 127
        a[m] = c
        self.img = Image.fromarray(a, 'L')
        self.d = ImageDraw.Draw(self.img)

    def layer(self):
        """A blank mask with its own draw, for cuts that are to be clipped."""
        return Layer(self)

    # ---- printing
    def rgba(self, church=None, out_scale=2):
        a = np.asarray(self.img)
        h, w = a.shape
        rgba = np.zeros((h, w, 4), np.float32)
        for k, col in RGB.items():
            if k == CHURCH and church is not None:
                col = church
            m = a == k
            rgba[m, :3] = col
            rgba[m, 3] = 255
        f = self.S // out_scale
        if f > 1:
            h2, w2 = h // f, w // f
            rgba = rgba[:h2 * f, :w2 * f]
            al = rgba[..., 3:4] / 255.0
            pre = rgba[..., :3] * al
            pre = pre.reshape(h2, f, w2, f, 3).mean((1, 3))
            al2 = al.reshape(h2, f, w2, f, 1).mean((1, 3))
            col = np.where(al2 > 0, pre / np.maximum(al2, 1e-6), 0)
            rgba = np.concatenate([col, al2 * 255], -1)
        return Image.fromarray(np.clip(rgba + 0.5, 0, 255).astype(np.uint8), 'RGBA')


class Moved:
    """A block seen through a move: every shape drawn on it is scaled by s about `about`,
    turned by `turn` radians and shifted by (dx, dy) before it lands."""

    def __init__(self, b, dx=0.0, dy=0.0, s=1.0, about=(0.0, 0.0), turn=0.0, flip=False):
        self.b, self.dx, self.dy, self.s, self.about = b, dx, dy, s, about
        self.c, self.sn, self.flip = math.cos(turn), math.sin(turn), flip
        self.S = b.S
        self.box = b.box

    def T(self, p):
        x, y = (p[0] - self.about[0]) * self.s, (p[1] - self.about[1]) * self.s
        if self.flip:
            x = -x
        return (self.about[0] + x * self.c - y * self.sn + self.dx, self.about[1] + x * self.sn + y * self.c + self.dy)

    def poly(self, pts, c):
        if pts and len(pts) >= 3:
            self.b.poly([self.T(p) for p in pts], c)

    def polys(self, L, c):
        for p in L:
            self.poly(p, c)

    def dot(self, x, y, r, c):
        X, Y = self.T((x, y))
        self.b.dot(X, Y, r * self.s, c)

    def layer(self):
        return MovedLayer(self, self.b.layer())


class MovedLayer:
    def __init__(self, mv, L):
        self.mv, self.L = mv, L

    def poly(self, pts, v=255):
        if pts and len(pts) >= 3:
            self.L.poly([self.mv.T(p) for p in pts], v)

    def polys(self, L, v=255):
        for p in L:
            self.poly(p, v)

    def put(self, c, region=None):
        self.L.put(c, region)


class Layer:
    def __init__(self, block):
        self.b = block
        self.m = block.new_mask()
        self.d = ImageDraw.Draw(self.m)

    def poly(self, pts, v=255):
        if pts and len(pts) >= 3:
            self.d.polygon(self.b.P(pts), fill=v)

    def polys(self, L, v=255):
        for p in L:
            self.poly(p, v)

    def put(self, c, region=None):
        self.b.paint(self.m, c, region)


# ------------------------------------------------------------------------ the marks
def family(curves, light, wmax, prof=None, least=0.08, step=1.5, breaks=0.0, seed=0, min_len=3.0, wob=0.0, vary=0.22, tip=6.0, hi=1.0):
    """Cuts along each curve in `curves` (lists of points), each as wide as
    wmax * light(x, y): the white line. Where the light drops under `least` the cut
    stops and a new one starts after, so every run tapers out by itself. `breaks` is
    the chance per 100 units of a knife lift. Returns outlines."""
    r = random.Random(seed)
    out = []
    for ci, c in enumerate(curves):
        p = resample(c, step)
        if len(p) < 2:
            continue
        lv = np.array([light(x, y) for x, y in p])
        if vary:
            ph, fr = r.uniform(0, 6.3), r.uniform(0.004, 0.012)
            lv = lv * r.uniform(1 - vary, 1 + vary * 0.6) * (1 + vary * 0.6 * np.sin(np.arange(len(p)) * step * fr + ph))
        # knife lifts
        if breaks > 0:
            s = 0
            while s < len(p):
                s += int(r.expovariate(breaks / 100.0 * step) + 1)
                if s < len(p):
                    gap = int(r.uniform(2.0, 7.0) / step) + 1
                    lv[s:s + gap] = 0
                    s += gap
        run = []
        for i in range(len(p)):
            if lv[i] >= least:
                run.append(i)
            elif run:
                _emit(out, p, lv, run, wmax, step, min_len, prof, r, wob, tip, hi)
                run = []
        if run:
            _emit(out, p, lv, run, wmax, step, min_len, prof, r, wob, tip, hi)
    return out


def _emit(out, p, lv, run, wmax, step, min_len, prof, r, wob, tip_len=6.0, hi=1.0):
    if len(run) * step < min_len:
        return
    q = p[run[0]:run[-1] + 1]
    l = lv[run[0]:run[-1] + 1]
    n = len(q)
    t = np.linspace(0, 1, n)
    # ends taper to points over a few units whatever the light says
    tip = max(1, int(min(tip_len * r.uniform(0.6, 1.5), n * step * 0.35) / step))
    ends = np.minimum(1, np.minimum(np.arange(n) + 1, np.arange(n)[::-1] + 1) / tip) ** 0.7
    w = wmax * np.clip(l, 0, hi) * ends
    if prof is not None:
        w *= np.array([prof(tt) for tt in t])
    d = np.gradient(q, axis=0) if n > 1 else np.array([[1.0, 0.0]])
    d /= (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    nrm = np.stack([-d[:, 1], d[:, 0]], 1)
    if wob:
        ph = r.uniform(0, 6.3)
        q = q + nrm * (np.sin(np.arange(n) * step * 0.09 + ph) * wob)[:, None]
    lean = 0.5 + r.uniform(-0.15, 0.15)
    L = q + nrm * (w * lean)[:, None]
    R = q - nrm * (w * (1 - lean))[:, None]
    out.append([tuple(v) for v in L] + [tuple(v) for v in R[::-1]])


def tone_rows(b, curves, light, seed=0, breaks=0.4, vary=0.18, region=None, grid=2.0, tip=12.0, wob=0.2, step=1.5):
    """A tone cut as rows, the way an engraver does it: where the light is under half,
    bone cuts on black, each as wide as light x the local spacing; over half, the
    paper is cleared and black rows stand between the cuts, each as wide as
    (1 - light) x the spacing. The two meet at half, so a tone never makes beads.
    `curves` are the rows' middles, in order, each sampled at the same xs; region an
    optional mask image limiting the clearing."""
    r = random.Random(seed)
    C = [np.asarray(c, float) for c in curves]
    # the clearing: where the light is over half
    x0, y0 = b.box[0], b.box[1]
    gw, gh = int(b.box[2] / grid) + 2, int(b.box[3] / grid) + 2
    lit = np.zeros((gh, gw), np.uint8)
    for j in range(gh):
        y = y0 + j * grid
        for i in range(gw):
            if light(x0 + i * grid, y) >= 0.5:
                lit[j, i] = 255
    m = Image.fromarray(lit, 'L').resize((int(gw * grid * b.S), int(gh * grid * b.S)), Image.BILINEAR)
    m = m.point(lambda v: 255 if v >= 128 else 0).crop((0, 0, b.size[0], b.size[1]))
    # only between the first and the last row
    band = b.layer()
    ring = [tuple(p) for p in C[0]] + [tuple(c[-1]) for c in C[1:-1]] + [tuple(p) for p in C[-1][::-1]] + [tuple(c[0]) for c in C[-2:0:-1]]
    band.poly(ring)
    a = np.array(b.img)
    mm = (np.asarray(m) > 127) & (np.asarray(band.m) > 127)
    if region is not None:
        mm &= np.asarray(region) > 127
    a[mm] = BONE
    b.img = Image.fromarray(a, 'L')
    b.d = ImageDraw.Draw(b.img)
    bone_cuts, ink_cuts = [], []
    # bone cuts along each row, in the dark
    for k in range(len(C)):
        c = C[k]
        prev = C[k - 1] if k > 0 else None
        nxt = C[k + 1] if k + 1 < len(C) else None
        sp = []
        for i in range(len(c)):
            ds = []
            if prev is not None:
                ds.append(float(np.hypot(*(c[i] - prev[i]))))
            if nxt is not None:
                ds.append(float(np.hypot(*(nxt[i] - c[i]))))
            sp.append(min(ds) if ds else 6.0)
        spx = np.array(sp)
        fn = _spaced(c, spx, light, dark=False)
        bone_cuts += family([c], fn, 1.0, least=0.06, breaks=breaks, seed=r.randint(0, 99999), vary=vary, tip=tip, wob=wob, step=step, hi=99.0)
    # black rows between them, in the light
    for k in range(len(C) - 1):
        c = (C[k] + C[k + 1]) / 2
        spx = np.hypot(*(C[k + 1] - C[k]).T)
        fn = _spaced(c, spx, light, dark=True)
        ink_cuts += family([c], fn, 1.0, least=0.06, breaks=breaks * 1.3, seed=r.randint(0, 99999), vary=vary, tip=tip, wob=wob, step=step, hi=99.0)
    L1 = b.layer()
    L1.polys(bone_cuts)
    nb = np.asarray(m) <= 127
    a = np.array(b.img)
    sel = (np.asarray(L1.m) > 127) & nb
    if region is not None:
        sel &= np.asarray(region) > 127
    a[sel] = BONE
    L2 = b.layer()
    L2.polys(ink_cuts)
    sel = (np.asarray(L2.m) > 127) & ~nb
    if region is not None:
        sel &= np.asarray(region) > 127
    a[sel] = INK
    b.img = Image.fromarray(a, 'L')
    b.d = ImageDraw.Draw(b.img)


def _spaced(c, spx, light, dark):
    cx, cy = c[:, 0], c[:, 1]
    mono = bool(np.all(np.diff(cx) > 0))

    def fn(x, y):
        if mono:
            s = float(np.interp(x, cx, spx))
        else:
            s = float(spx[int(np.argmin((cx - x) ** 2 + (cy - y) ** 2))])
        l = light(x, y)
        if dark:
            return (1 - l) * s if l >= 0.5 else 0.5 * s
        return l * s if l < 0.5 else 0.5 * s
    return fn


def rim(pts, light_dir, wmax, inset=1.2, seed=0, run=(12, 40), gap=(3, 14), least=0.25, step=1.5, power=1.0, closed=True):
    """Slivers cut along the lit side of an outline, just inside it, in broken runs
    that taper at both ends. light_dir: the way the light travels (toward the shape).
    Assumes the outline runs counter-clockwise on screen (y down) or not: the inside is
    found by the polygon's sign."""
    r = random.Random(seed)
    P = list(pts) + ([pts[0]] if closed else [])
    p = resample(P, step)
    # orientation: area sign
    a = 0.0
    for i in range(len(P) - 1):
        a += P[i][0] * P[i + 1][1] - P[i + 1][0] * P[i][1]
    sgn = 1.0 if a > 0 else -1.0
    d = np.gradient(p, axis=0)
    d /= (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    # outward normal: for a positive (clockwise on screen, y down) ring it is (d.y, -d.x)
    out_n = np.stack([d[:, 1], -d[:, 0]], 1) * sgn
    L = np.asarray(light_dir, float)
    L = L / (np.hypot(*L) + 1e-9)
    facing = np.clip(-(out_n @ L), 0, 1) ** power
    cuts = []
    i = r.randint(0, int(gap[1] / step))
    while i < len(p):
        n = int(r.uniform(*run) / step)
        seg = list(range(i, min(len(p), i + n)))
        f = facing[seg]
        if len(seg) > 3 and f.mean() > least:
            q = p[seg] - out_n[seg] * inset
            ww = f * wmax * r.uniform(0.6, 1.0)
            m = len(seg)
            t = np.linspace(0, 1, m)
            pk = r.uniform(0.25, 0.6)
            ww = ww * np.array([v_cut(tt, pk, 0.7) for tt in t])
            Lp = q + out_n[seg] * (ww * 0.3)[:, None]
            Rp = q - out_n[seg] * (ww * 0.7)[:, None]
            cuts.append([tuple(v) for v in Lp] + [tuple(v) for v in Rp[::-1]])
        i += n + int(r.uniform(*gap) / step)
    return cuts


def comb(edge, depth, width, n, seed=0, into=1.0, angle=0.0, jitter=0.35, curl=0.0, prof=None, spread=(0.5, 1.3)):
    """Short cuts off an edge (a path) into a mass: fur, feather tips, grass, flame.
    `into` 1 cuts to the left of the path's way, -1 to the right."""
    r = random.Random(seed)
    p = resample(edge, 1.0)
    if len(p) < 2:
        return []
    d = np.gradient(p, axis=0)
    d /= (np.hypot(d[:, 0], d[:, 1])[:, None] + 1e-9)
    nrm = np.stack([-d[:, 1], d[:, 0]], 1) * into
    out = []
    L = len(p)
    for k in range(n):
        i = int((k + r.uniform(0.15, 0.85)) / n * (L - 1))
        a = angle + r.uniform(-jitter, jitter)
        ca, sa = math.cos(a), math.sin(a)
        nv = nrm[i] * ca + d[i] * sa
        dep = depth * r.uniform(*spread)
        base = p[i] - nv * 0.5
        mid = base + nv * dep * 0.5 + d[i] * curl * dep * 0.3
        tip = base + nv * dep + d[i] * curl * dep
        rb = ribbon([tuple(base), tuple(mid), tuple(tip)], width * r.uniform(0.7, 1.25), prof or knife, seed=seed + k)
        if rb:
            out.append(rb)
    return out


def chatter(region_pts, along, n, length=(3, 9), width=(0.5, 1.4), seed=0, test=None):
    """Ridges the gouge left standing in a field it cleared: short dark slivers along the
    gouge's way, few and uneven. region_pts: a polygon; along: angle in radians or a
    function (x, y) -> angle; test(x, y) may refuse a place."""
    r = random.Random(seed)
    xs = [q[0] for q in region_pts]
    ys = [q[1] for q in region_pts]
    out = []
    tries = 0
    while len(out) < n and tries < n * 30:
        tries += 1
        x, y = r.uniform(min(xs), max(xs)), r.uniform(min(ys), max(ys))
        if not inside(region_pts, x, y):
            continue
        if test is not None and not test(x, y):
            continue
        a = along(x, y) if callable(along) else along
        a += r.uniform(-0.12, 0.12)
        l = r.uniform(*length)
        c, s = math.cos(a) * l / 2, math.sin(a) * l / 2
        rb = ribbon([(x - c, y - s), (x + c, y + s)], r.uniform(*width), lambda t: v_cut(t, r.uniform(0.3, 0.7), 0.8), seed=tries)
        if rb:
            out.append(rb)
    return out


# ------------------------------------------------------------------------ the press
def press(img, seed=0, ink_mottle=True, paper=True):
    """Ink and paper unevenness on a printed RGBA image: thin ink lets a darker
    brown through in patches; the paper takes a faint second tone and a few specks.
    Hard edged, never a gradient."""
    a = np.array(img).astype(np.int16)
    h, w = a.shape[:2]
    rgb = a[..., :3]
    al = a[..., 3]
    ink = (np.abs(rgb - np.array(RGB[INK])).sum(-1) < 6) & (al > 250)
    bone = (np.abs(rgb - np.array(RGB[BONE])).sum(-1) < 6) & (al > 250)
    r = np.random.RandomState(seed)
    if ink_mottle:
        n1 = noise_field(seed, 60, (h, w), 2)
        n2 = noise_field(seed + 1, 7, (h, w), 2)
        spot = (n1 * 0.7 + n2 * 0.35 > 0.62) & (r.uniform(0, 1, (h, w)) < 0.45)
        m = ink & spot
        rgb[m] = (33, 28, 24)
        # a scatter of tiny paper specks where the ink starved
        sp = ink & (n1 > 0.5) & (r.uniform(0, 1, (h, w)) < 0.0016)
        rgb[sp] = (78, 68, 58)
    if paper:
        n3 = noise_field(seed + 2, 45, (h, w), 2)
        n4 = noise_field(seed + 3, 5, (h, w), 2)
        tone = (n3 * 0.75 + n4 * 0.3 > 0.72)
        rgb[bone & tone] = (248, 233, 198)
        dust = bone & (r.uniform(0, 1, (h, w)) < 0.0007)
        rgb[dust] = (120, 104, 88)
    a[..., :3] = rgb
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
