"""A little of GDScript's arithmetic and a translator for mesh files, so that meshes can be looked at without the engine."""
import math, re, random
import numpy as np

PI = math.pi
TAU = 2 * math.pi
INF = float('inf')


class V:
    __slots__ = ('x', 'y', 'z')

    def __init__(s, x=0.0, y=0.0, z=0.0): s.x = float(x); s.y = float(y); s.z = float(z)
    def __add__(a, b): return V(a.x + b.x, a.y + b.y, a.z + b.z)
    def __sub__(a, b): return V(a.x - b.x, a.y - b.y, a.z - b.z)
    def __mul__(a, k): return V(a.x * k.x, a.y * k.y, a.z * k.z) if isinstance(k, V) else V(a.x * k, a.y * k, a.z * k)
    __rmul__ = __mul__
    def __truediv__(a, k): return V(a.x / k, a.y / k, a.z / k) if not isinstance(k, V) else V(a.x / k.x, a.y / k.y, a.z / k.z)
    def __neg__(a): return V(-a.x, -a.y, -a.z)
    def dot(a, b): return a.x * b.x + a.y * b.y + a.z * b.z
    def cross(a, b): return V(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
    def length(a): return math.sqrt(a.dot(a))
    def length_squared(a): return a.dot(a)
    def normalized(a):
        l = a.length()
        return a / l if l > 1e-12 else V()
    def lerp(a, b, t): return a + (b - a) * t
    def distance_to(a, b): return (a - b).length()
    def rotated(a, axis, ang):
        c, s = math.cos(ang), math.sin(ang)
        return a * c + axis.cross(a) * s + axis * axis.dot(a) * (1 - c)
    def __repr__(a): return 'V(%.3f,%.3f,%.3f)' % (a.x, a.y, a.z)
    def __eq__(a, b): return isinstance(b, V) and a.x == b.x and a.y == b.y and a.z == b.z


class Vector3(V):
    pass


for n, t in dict(UP=(0, 1, 0), DOWN=(0, -1, 0), LEFT=(-1, 0, 0), RIGHT=(1, 0, 0), FORWARD=(0, 0, -1), BACK=(0, 0, 1), ZERO=(0, 0, 0), ONE=(1, 1, 1), INF=(INF, INF, INF)).items():
    setattr(Vector3, n, V(*t))


class Vector2:
    def __init__(s, x=0.0, y=0.0): s.x = x; s.y = y


class Basis:
    """columns x, y, z"""
    def __init__(s, a=None, b=None, c=None):
        if a is None: s.x, s.y, s.z = V(1, 0, 0), V(0, 1, 0), V(0, 0, 1)
        elif c is None:
            s.x, s.y, s.z = V(1, 0, 0).rotated(a, b), V(0, 1, 0).rotated(a, b), V(0, 0, 1).rotated(a, b)
        else: s.x, s.y, s.z = a, b, c
    def __mul__(s, o):
        if isinstance(o, V): return s.x * o.x + s.y * o.y + s.z * o.z
        return Basis(s * o.x, s * o.y, s * o.z)
    def scaled(s, v): return Basis(s.x * v, s.y * v, s.z * v)
    def scaled_local(s, v): return Basis(s.x * v.x, s.y * v.y, s.z * v.z)
    @staticmethod
    def from_euler(e):   # YXZ
        return Basis(V(0, 1, 0), e.y) * Basis(V(1, 0, 0), e.x) * Basis(V(0, 0, 1), e.z)
    @staticmethod
    def from_scale(v): return Basis(V(v.x, 0, 0), V(0, v.y, 0), V(0, 0, v.z))
    @staticmethod
    def looking_at(d, up=None):
        z = (-d).normalized(); x = (up or V(0, 1, 0)).cross(z).normalized(); return Basis(x, z.cross(x), z)


Basis.IDENTITY = Basis()


class Transform3D:
    def __init__(s, b=None, o=None): s.basis = b or Basis(); s.origin = o or V()
    def __mul__(s, o):
        if isinstance(o, V): return s.basis * o + s.origin
        return Transform3D(s.basis * o.basis, s.basis * o.origin + s.origin)


class Color(tuple):
    def __new__(cls, *a):
        if len(a) == 1 and isinstance(a[0], str):
            h = a[0].lstrip('#'); return tuple.__new__(cls, [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
        return tuple.__new__(cls, a[:3])


BONE, LINEN, GREY, FUR, INK = [Color(c) for c in ("f4e6c3", "d9c69c", "6b6157", "3a302a", "191512")]
RED = Color(0.80, 0.11, 0.07)


def lerpf(a, b, t): return a + (b - a) * t
def lerp(a, b, t): return a.lerp(b, t) if isinstance(a, V) else a + (b - a) * t
def clampf(x, a, b): return max(a, min(b, x))
clampi = clampf
def smoothstep(a, b, x):
    if a == b: return 0.0 if x < a else 1.0
    t = clampf((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def inverse_lerp(a, b, x): return (x - a) / (b - a)
def signf(x): return float((x > 0) - (x < 0))
def fposmod(a, b): return a % b
def posmod(a, b): return a % b
def fmod(a, b): return math.fmod(a, b)
def absf(x): return abs(x)
absi = absf
def minf(a, b): return min(a, b)
mini = minf
def maxf(a, b): return max(a, b)
maxi = maxf
def floori(x): return math.floor(x)
floorf = floori
def ceili(x): return math.ceil(x)
def roundi(x): return int(math.floor(x + .5))
roundf = roundi
def deg_to_rad(x): return math.radians(x)
def rad_to_deg(x): return math.degrees(x)
def idiv(a, b): return int(a / b) if isinstance(a, int) and isinstance(b, int) else a / b
sin, cos, sqrt, exp, atan2, asin = math.sin, math.cos, math.sqrt, math.exp, math.atan2, math.asin


class RandomNumberGenerator:
    def __init__(s): s.r = random.Random(0)
    @property
    def seed(s): return 0
    @seed.setter
    def seed(s, v): s.r = random.Random(v)
    def randf(s): return s.r.random()
    def randf_range(s, a, b): return s.r.uniform(a, b)
    def randi_range(s, a, b): return s.r.randint(a, b)


class Block:
    def __init__(s): s.points = []; s.colors = []; s._normals = []
    def tri(s, a, b, c, ink, heart):
        away = (c - a).cross(b - a).dot((a + b + c) / 3.0 - heart) >= 0.0
        s.points.extend([a, b, c] if away else [a, c, b]); s.colors.extend([ink] * 3)
    def quad(s, a, b, c, d, ink, heart): s.tri(a, b, c, ink, heart); s.tri(a, c, d, ink, heart)
    def tube(s, path, widths, ink, sides=5):
        last = []
        for i in range(len(path)):
            along = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            side = along.cross(V(0, 1, 0) if abs(along.y) < .9 else V(1, 0, 0)).normalized(); up = side.cross(along)
            ring = [path[i] + (side * cos(TAU * k / sides) + up * sin(TAU * k / sides)) * widths[i] for k in range(sides)]
            if i:
                for k in range(sides): s.quad(last[k], ring[k], ring[(k + 1) % sides], last[(k + 1) % sides], ink, (path[i] + path[i - 1]) * .5)
            last = ring
    def gem(s, at, out, size, ink):
        side = out.cross(V(0, 1, 0)).normalized(); up = side.cross(out)
        rim = [at + side * cos(TAU * k / 6) * size + up * sin(TAU * k / 6) * size * .8 for k in range(6)]
        for k in range(6): s.tri(at + out * size * .7, rim[k], rim[(k + 1) % 6], ink, at - out * size)
    def box(s, m, size, turn, ink):
        c = [m + turn * (V(1 if k & 1 else -1, 1 if k & 2 else -1, 1 if k & 4 else -1) * size * .5) for k in range(8)]
        for f in [[4, 5, 7, 6], [1, 0, 2, 3], [5, 1, 3, 7], [0, 4, 6, 2], [6, 7, 3, 2], [0, 1, 5, 4]]: s.quad(*[c[i] for i in f], ink, m)
    def prepare(s): pass


class Dict(dict):
    def __getattr__(s, k):
        try: return s[k]
        except KeyError: raise AttributeError(k)


def translate(src):
    """Enough of GDScript for the mesh files. One-line lambdas only."""
    out = []
    skip = False
    for line in src.split('\n'):
        s = line
        if re.match(r'^(extends|@|class_name)', s): continue
        if re.match(r'^const \w+ := preload', s): continue
        m = re.match(r'^const (BONE|LINEN|GREY|FUR|INK|RED|Block|OLD_BONE) :?=', s)
        if m:
            if m.group(1) == 'OLD_BONE': out.append('OLD_BONE = LINEN')
            continue
        # classes and whatever needs the engine are left out (Flesh is the previewer's own)
        if re.match(r'^(class |static func (names|skeleton|place_of|half_eaten|slurp|spot)\b)', s): skip = True; continue
        if skip and s and not s[0].isspace() and not s.startswith('#'): skip = False
        if skip: continue
        s = re.sub(r'^(\s*)static func', r'\1func', s)
        m = re.match(r'^(\t*)func (\w+)\((.*)\)(?: -> [\w\[\], \.]+)?:(.*)$', s)
        if m:
            args = re.sub(r'(\w+)\s*:\s*[A-Z\w\.\[\]]+(?=\s*[,=]|\s*$)', r'\1', m.group(3))
            args = re.sub(r'(\w+)\s*:\s*(?:float|int|bool)\b', r'\1', args)
            args = args.replace(':=', '=')
            s = '%sdef %s(%s):%s' % (m.group(1), m.group(2), args, m.group(4))
        s = re.sub(r'\bfunc\((\w+)(?:: \w+)?\)(?: -> \w+)?: return ', r'lambda \1: ', s)
        s = re.sub(r'^(\t*)(?:static var|var|const) (\w+)(?:\s*:\s*[\w\.]+(?:\[[^\]]*\])?)?\s*:?=', r'\1\2 =', s)
        m = re.match(r'^(\t*)(?:static var|var) (\w+)\s*:\s*\w+\s*$', s)
        if m: s = '%s%s = None' % m.groups()
        s = re.sub(r'^(\t+)for (\w+)(?:\s*:\s*[\w\.\[\]]+)? in (.*):\s*$', r'\1for \2 in rng_(\3):', s)
        s = re.sub(r'\bfor (\w+)\s*:\s*[\w\.]+(?:\[\w+\])? in ', r'for \1 in ', s)
        s = re.sub(r'([\w\.]+(?:\[[^\[\]]*\])?)\.size\(\)', r'len(\1)', s)
        s = re.sub(r' as [A-Z]\w+(?:\.\w+)?', '', s)
        s = re.sub(r' as (float|int)\b', '', s)
        s = s.replace('.append_array(', '.extend(').replace('!', ' not ').replace(' not =', '!=').replace('&&', ' and ')
        s = re.sub(r'\btrue\b', 'True', s); s = re.sub(r'\bfalse\b', 'False', s); s = re.sub(r'\bnull\b', 'None', s)
        s = s.replace('Shrouds.Block.new()', 'Block()').replace('Block.new()', 'Block()').replace('RandomNumberGenerator.new()', 'RandomNumberGenerator()')
        s = s.replace('Flesh.new()', 'Flesh()')
        s = re.sub(r'Shrouds\.', '', s)
        s = re.sub(r'\bfrom\b', 'from_', s)
        s = re.sub(r'^(\s*)elif', r'\1elif', s)
        out.append(s)
    return '\n'.join(out)


def rng_(x): return range(x) if isinstance(x, int) else x


def load(path, extra=None):
    ns = dict(globals())
    ns['rng_'] = rng_
    if extra: ns.update(extra)
    code = translate(open(path, encoding='utf-8').read())
    exec(compile(code, path + '.debug.py', 'exec'), ns)
    return ns


# ------------------------------------------------------------------ the raster
PITCH = math.radians(62)
PAPER = np.array([0xd9, 0xca, 0xa4], np.float32) / 255


class Page:
    def __init__(s, w, h, view, mid=(0, 0)):   # view: metres high
        s.w, s.h, s.k = w, h, h / view
        s.mid = mid
        s.z = np.full((h, w), -1e9, np.float32)
        s.c = np.tile(PAPER, (h, w, 1)).astype(np.float32)
        s.id = np.zeros((h, w), np.int32)

    def project(s, P):
        P = np.asarray(P, np.float32)
        sx = (P[..., 0] - s.mid[0]) * s.k + s.w / 2
        sy = s.h / 2 - ((P[..., 1]) * math.cos(PITCH) - (P[..., 2] - s.mid[1]) * math.sin(PITCH)) * s.k
        d = P[..., 1] * math.sin(PITCH) + P[..., 2] * math.cos(PITCH)
        return sx, sy, d

    def mesh(s, pts, cols, ident=1, cull=None, depth=0.0):
        """pts (n*3,3) array; cull 'front' draws back faces only"""
        sx, sy, d = s.project(pts)
        sx = sx.reshape(-1, 3); sy = sy.reshape(-1, 3); d = d.reshape(-1, 3) + depth
        area = (sx[:, 1] - sx[:, 0]) * (sy[:, 2] - sy[:, 0]) - (sx[:, 2] - sx[:, 0]) * (sy[:, 1] - sy[:, 0])
        cols = np.asarray(cols, np.float32).reshape(-1, 3, 3)[:, 0]
        for i in np.nonzero(np.abs(area) > 1e-4)[0]:
            # Godot: clockwise (screen, y down) faces front. (c-a)x(b-a) is the outward normal.
            if cull == 'front' and area[i] > 0: continue
            if cull == 'back' and area[i] < 0: continue
            x0 = max(0, int(math.floor(sx[i].min()))); x1 = min(s.w - 1, int(math.ceil(sx[i].max())))
            y0 = max(0, int(math.floor(sy[i].min()))); y1 = min(s.h - 1, int(math.ceil(sy[i].max())))
            if x1 < x0 or y1 < y0: continue
            X, Y = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
            a = area[i]
            w0 = ((sx[i, 1] - X) * (sy[i, 2] - Y) - (sx[i, 2] - X) * (sy[i, 1] - Y)) / a
            w1 = ((sx[i, 2] - X) * (sy[i, 0] - Y) - (sx[i, 0] - X) * (sy[i, 2] - Y)) / a
            w2 = 1 - w0 - w1
            inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
            if not inside.any(): continue
            D = w0 * d[i, 0] + w1 * d[i, 1] + w2 * d[i, 2]
            zz = s.z[y0:y1 + 1, x0:x1 + 1]
            hit = inside & (D > zz)
            zz[hit] = D[hit]
            s.c[y0:y1 + 1, x0:x1 + 1][hit] = cols[i]
            s.id[y0:y1 + 1, x0:x1 + 1][hit] = ident

    def block(s, b, rim=None, width=0.0, depth=0.0, xf=None, scale=1.0):
        pts = np.array([(p.x, p.y, p.z) for p in (b.points if xf is None else [xf * p for p in b.points])], np.float32).reshape(-1, 3)
        if not len(pts): return
        if rim is not None and width > 0:
            tri = pts.reshape(-1, 3, 3)
            n = np.cross(tri[:, 2] - tri[:, 0], tri[:, 1] - tri[:, 0])
            key = np.round(pts * 400 / scale).astype(np.int64)
            _, inv = np.unique(key, axis=0, return_inverse=True)
            inv = inv.ravel()
            acc = np.zeros((inv.max() + 1, 3), np.float64)
            np.add.at(acc, inv, np.repeat(n, 3, axis=0))
            nn = acc[inv]; nn /= np.maximum(np.linalg.norm(nn, axis=1, keepdims=True), 1e-12)
            s.mesh(pts + (nn * width).astype(np.float32), np.tile(np.array(rim, np.float32), (len(pts), 1)), 2, cull='front', depth=depth)
        s.mesh(pts, b.colors, 1, depth=depth)

    def finish(s, contour=True):
        c = s.c.copy()
        if contour:
            jump = np.zeros((s.h, s.w), bool)
            for ax in (0, 1):
                dz = np.abs(np.diff(s.z, axis=ax))
                t = dz > max(0.25, 9 / s.k)
                # ink the farther side
                if ax == 0: jump[:-1] |= t; jump[1:] |= t
                else: jump[:, :-1] |= t; jump[:, 1:] |= t
            c[jump] = np.array(INK)
        from PIL import Image
        return Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8))


