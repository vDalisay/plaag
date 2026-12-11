"""Filmstrips of the announcements without the engine: no queue, seconds.
    python preview.py <kind> [times|strip|still] [width] [out.png] [scale]
Translates scripts/modes/endless/announce/<kind>.gd (a small part of GDScript) and prints it
with the calls of cutter.gd written out again below; change them when cutter.gd changes."""
import math, os, re, sys
from math import sin, cos, pow, sqrt, pi as PI
TAU = 2 * PI
class V:
    __slots__ = ("x", "y")
    def __init__(s, x=0, y=0): s.x = float(x); s.y = float(y)
    def __add__(a, b): return V(a.x + b.x, a.y + b.y)
    def __sub__(a, b): return V(a.x - b.x, a.y - b.y)
    def __neg__(a): return V(-a.x, -a.y)
    def __mul__(a, b): return V(a.x * b.x, a.y * b.y) if isinstance(b, V) else V(a.x * b, a.y * b)
    __rmul__ = __mul__
    def __truediv__(a, b): return V(a.x / b, a.y / b)
    def length(a): return sqrt(a.x * a.x + a.y * a.y)
    def normalized(a):
        l = a.length(); return a / l if l > 1e-9 else V()
    def lerp(a, b, t): return a + (b - a) * t
    def orthogonal(a): return V(a.y, -a.x)
    def rotated(a, r): return V(a.x * cos(r) - a.y * sin(r), a.x * sin(r) + a.y * cos(r))
    def angle(a): return math.atan2(a.y, a.x)
    def distance_to(a, b): return (a - b).length()
    def dot(a, b): return a.x * b.x + a.y * b.y
    def cubic_interpolate(b, c, a, d, t):
        return ((b * 2.0) + (c - a) * t + (a * 2.0 - b * 5.0 + c * 4.0 - d) * (t * t) + (b * 3.0 - a - c * 3.0 + d) * (t * t * t)) * 0.5
    def bezier_interpolate(s, c1, c2, e, t):
        o = 1 - t; return s * (o * o * o) + c1 * (3 * o * o * t) + c2 * (3 * o * t * t) + e * (t * t * t)
Vector2 = V
V.ZERO = V(); V.ONE = V(1, 1); V.UP = V(0, -1); V.DOWN = V(0, 1); V.LEFT = V(-1, 0); V.RIGHT = V(1, 0)
V.from_angle = staticmethod(lambda a: V(cos(a), sin(a)))
absf = abs; minf = min; maxf = max; mini = min; maxi = max; deg_to_rad = math.radians; floori = math.floor; floorf = math.floor
absi = abs; ceili = math.ceil; roundi = round; atan2 = math.atan2
lerpf = lambda a, b, t: a + (b - a) * t
clampf = clampi = lambda v, a, b: max(a, min(b, v))
signf = lambda v: (v > 0) - (v < 0)
fposmod = posmod = lambda a, b: a % b
def smoothstep(a, b, v):
    t = clampf((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def R(v): return range(int(v)) if isinstance(v, (int, float)) else v
PackedVector2Array = lambda a=(): list(a)
from PIL import Image, ImageDraw, ImageFont
from shapely.geometry import Polygon
class Transform2D:
    def __init__(s, turn=0.0, size=None, skew=0.0, at=None):
        if size is None: size = V(1, 1)
        if isinstance(size, V) and at is None and skew == 0.0 and False: pass
        at = at or V()
        s.m = (cos(turn) * size.x, -sin(turn) * size.y, at.x, sin(turn) * size.x, cos(turn) * size.y, at.y)
    def __mul__(s, o):
        a = s.m
        if isinstance(o, V): return V(a[0] * o.x + a[1] * o.y + a[2], a[3] * o.x + a[4] * o.y + a[5])
        b = o.m; r = Transform2D()
        r.m = (a[0]*b[0]+a[1]*b[3], a[0]*b[1]+a[1]*b[4], a[0]*b[2]+a[1]*b[5]+a[2], a[3]*b[0]+a[4]*b[3], a[3]*b[1]+a[4]*b[4], a[3]*b[2]+a[4]*b[5]+a[5])
        return r
Transform2D.IDENTITY = Transform2D()
INK, WHITE, FOE, GREY, DARK, RED = range(6)
INKS = [(25, 21, 18), (250, 246, 234), (41, 168, 153), (107, 97, 87), (43, 36, 30), (152, 41, 31)]
PATHS = {}
class K:
    INK, WHITE, FOE, GREY, DARK, RED = range(6)
    def __init__(s, half, sc): s.half = half; s.sc = sc; s.out = []; s._at = Transform2D(); s._st = []; s.word = []; s.n = 0
    def push(s, at, turn=0.0, size=V(1, 1)): s._st.append(s._at); s._at = s._at * Transform2D(turn, size, 0.0, at)
    def pop(s): s._at = s._st.pop()
    go = staticmethod(lambda t, a, b: clampf((t - a) / (b - a), 0.0, 1.0))
    pose = staticmethod(lambda t, f, d: d[int(clampi(math.floor((t - f) * 12.0 + 0.01), 0, len(d) - 1))])
    roll = staticmethod(lambda k, sd: (sin(k * 127.1 + sd * 311.7) * 43758.5453) % 1.0)
    def name_at(s, m, tall, turn=0.0): s.word = [s._at * m, tall, turn]
    @staticmethod
    def through(line, steps=8):
        out = []
        for i in range(len(line) - 1):
            a = line[max(i - 1, 0)]; b = line[i]; c = line[i + 1]; d = line[min(i + 2, len(line) - 1)]
            for q in range(steps): out.append(b.cubic_interpolate(c, a, d, q / steps))
        out.append(line[-1]); return out
    @staticmethod
    def along(line, u):
        long = sum((line[i + 1] - line[i]).length() for i in range(len(line) - 1)); left = clampf(u, 0, 1) * long
        for i in range(len(line) - 1):
            st = (line[i + 1] - line[i]).length()
            if left <= st and st > 0: return line[i].lerp(line[i + 1], left / st)
            left -= st
        return line[-1]
    @staticmethod
    def way(line, u):
        d = K.along(line, u + .01) - K.along(line, u - .01); return d.normalized() if d.length() > 1e-4 else V(1, 0)
    def _put(s, ring, ink):
        s.n += 1
        if len(ring) > 2: s.out.append(([((p.x + s.half) * s.sc, p.y * s.sc) for p in (s._at * q for q in ring)], ink))
    _fan = _put
    def mass(s, ring, ink, rim=0.0, rim_ink=1):
        if rim > 0:
            P = Polygon([(p.x, p.y) for p in ring])
            if not P.is_valid: P = P.buffer(0)
            B = P.buffer(rim, join_style=2, mitre_limit=2.0)
            for g in (B.geoms if hasattr(B, "geoms") else [B]): s._put([V(*c) for c in g.exterior.coords], rim_ink)
        if not getattr(s, "quiet", False) and not Polygon([(p.x, p.y) for p in ring]).is_valid: BAD.add(str([(round(p.x), round(p.y)) for p in ring[:4]]))
        s._put(ring, ink)
    def path(s, d, ink, rim=0.0, rim_ink=1):
        L = loops(d)
        if rim > 0:
            for r in L: s.mass(r, rim_ink, rim, rim_ink)
        for r in L: s.mass(r, ink)
    def cut(s, a, b, width, ink=1, bend=0.0):
        if (b - a).length() < .01: return
        side = (b - a).orthogonal().normalized(); A = []; B = []
        for i in range(9):
            u = i / 8.0; m = a.lerp(b, u) + side * (bend * 4 * u * (1 - u)); w = width * .5 * pow(max(0.0, sin(PI * pow(u, .68))), .85)
            A.append(m + side * w); B.append(m - side * w)
        s._put(A + B[::-1], ink)
    def wedge(s, a, b, width, ink=1):
        side = (b - a).orthogonal().normalized() * (width * .5); s._put([a - side, b, a + side], ink)
    def band(s, line, widths, ink, rim=0.0, rim_ink=1):
        if rim > 0: s._strip(line, widths, rim, rim_ink)
        s._strip(line, widths, 0.0, ink)
    def _strip(s, line, widths, grow, ink):
        n = len(line); A = []; B = []
        for i in range(n):
            d = (line[min(i + 1, n - 1)] - line[max(i - 1, 0)]).normalized(); at = line[i]
            if i == 0: at = at - d * grow
            elif i == n - 1: at = at + d * grow
            f = i / (n - 1) * (len(widths) - 1); j = min(math.floor(f), len(widths) - 2)
            w = lerpf(widths[j], widths[j + 1], f - j) * .5 + grow; sd = d.orthogonal() * w
            A.append(at + sd); B.append(at - sd)
        for i in range(n - 1): s._put([A[i], B[i], B[i + 1], A[i + 1]], ink)
    def round(s, at, r, ink, rim=0.0, rim_ink=1, seed_value=1.0, squash=1.0, n=22):
        for q in range(2):
            if q == 0 and rim <= 0: continue
            ring = []
            for i in range(n):
                a = TAU * (i + .5 * K.roll(i, seed_value)) / n; far = r * (.955 + .075 * K.roll(i + 30, seed_value)) + (rim if q == 0 else 0)
                ring.append(at + V(cos(a) * far, sin(a) * far * squash))
            s._put(ring, rim_ink if q == 0 else ink)
    def comb(s, line, long, wide, n, seed_value, ink=1, lean=0.0, from_=0.0, to=1.0):
        for i in range(n):
            u = lerpf(from_, to, (i + .15 + .7 * K.roll(i, seed_value)) / n); at = K.along(line, u); d = K.way(line, u)
            off = (d.orthogonal() * signf(long) + d * lean).normalized(); l = abs(long) * lerpf(.35, 1, pow(K.roll(i + 50, seed_value), .8))
            s.cut(at - off * l * .06, at + off * l, wide * lerpf(.6, 1, K.roll(i + 90, seed_value)) * lerpf(.4, 1, l / abs(long)), ink, l * .04 * (K.roll(i + 7, seed_value) - .5))
    def flow(s, a, b, n, wide, wide_b, dash, gap, seed_value, ink=1, from_=0.0, to=1.0):
        for i in range(n):
            v = (i + .5 + .5 * (K.roll(i, seed_value) - .5)) / n
            line = K.through([a[j].lerp(b[j], v) for j in range(len(a))], 6); w = lerpf(wide, wide_b, v)
            long = sum((line[j + 1] - line[j]).length() for j in range(len(line) - 1))
            if long <= 0: continue
            st = lerpf(from_, from_ + (to - from_) * .25, K.roll(i + 20, seed_value)); end = lerpf(from_ + (to - from_) * .6, to, K.roll(i + 40, seed_value)); q = 0
            while st < end:
                e = min(st + dash / long * lerpf(.5, 1.5, K.roll(q * 7 + i, seed_value + 3)), end)
                bit = [K.along(line, lerpf(st, e, m / 4)) for m in range(5)]
                ww = w * lerpf(.6, 1, K.roll(q * 3 + i, seed_value + 5))
                s.band(bit, [0.0, ww, ww * .8, 0.0], ink)
                st = e + gap / long * lerpf(.4, 1.6, K.roll(q * 5 + i, seed_value + 7)); q += 1
    def rays(s, c, inner, outer, n, seed_value, ink=1, from_=0.0, to=TAU, broad=1.0):
        for i in range(n):
            a = lerpf(from_, to, (i + .15 + .7 * K.roll(i, seed_value)) / n); d = V(cos(a), sin(a))
            long = outer * lerpf(.45, 1, pow(K.roll(i + 40, seed_value), .8)); root = inner * (1 + .18 * K.roll(i + 80, seed_value))
            if long < root * 1.1: continue
            gap = (to - from_) / n; w = min(gap * root * .9, gap * long * .30) * lerpf(.45, 1, K.roll(i + 11, seed_value)) * broad
            sd = d.orthogonal(); mid = lerpf(root, long, .42)
            s._put([c + d * root - sd * w * .45, c + d * mid - sd * w * .8, c + d * long, c + d * mid + sd * w * .72, c + d * root * 1.03 + sd * w * .5], ink)
    def chatter(s, c, inner, outer, n, seed_value, ink=3, turn=0.0, long=46.0, wide=3.0):
        for i in range(n):
            a = TAU * K.roll(i, seed_value); r = lerpf(inner, outer, sqrt(K.roll(i + 300, seed_value))); d = V(cos(a), sin(a)); at = c + d * r
            if abs(at.x) > s.half + 30 or at.y < -30 or at.y > 750: continue
            run = d.rotated(turn) * long * lerpf(.3, 1, K.roll(i + 600, seed_value))
            s.cut(at - run * .5, at + run * .5, wide * lerpf(.5, 1, K.roll(i + 900, seed_value)), ink, run.length() * .05 * (K.roll(i + 70, seed_value) - .5))
    def sheet(s, ink): s._put([V(-s.half - 40, -40), V(s.half + 40, -40), V(s.half + 40, 760), V(-s.half - 40, 760)], ink)
def loops(d):
    if d in PATHS: return PATHS[d]
    tok = re.findall(r"[MLHVCQZmlhvcqz]|-?\d*\.?\d+", d); out = []; ring = []; at = V(); op = ""; i = 0
    while i < len(tok):
        if tok[i].isalpha():
            op = tok[i]; i += 1
            if op in "Zz":
                if len(ring) > 2: out.append(ring)
                if ring: at = ring[0]
                ring = []
            continue
        fr = at if op in "mlhvcq" else V(); u = op.upper(); g = lambda j: float(tok[i + j])
        if u in "ML":
            at = fr + V(g(0), g(1)); i += 2
            if op in "Mm":
                if len(ring) > 2: out.append(ring)
                ring = []; op = "L" if op == "M" else "l"
            ring.append(at)
        elif u == "H": at = V(fr.x + g(0), at.y); i += 1; ring.append(at)
        elif u == "V": at = V(at.x, fr.y + g(0)); i += 1; ring.append(at)
        elif u == "Q":
            c = fr + V(g(0), g(1)); e = fr + V(g(2), g(3)); ring += [at.lerp(c, q / 8).lerp(c.lerp(e, q / 8), q / 8) for q in range(1, 9)]; at = e; i += 4
        else:
            c = fr + V(g(0), g(1)); f = fr + V(g(2), g(3)); e = fr + V(g(4), g(5)); ring += [at.bezier_interpolate(c, f, e, q / 10) for q in range(1, 11)]; at = e; i += 6
    if len(ring) > 2: out.append(ring)
    PATHS[d] = out; return out
from math import exp
BAD = set()
class _F:
    def __getitem__(s, v): return v if isinstance(v, tuple) else (v,)
FMT = _F()
def conv(src):
    out = []
    for l in src.split("\n"):
        s = l.split("#")[0] if l.count('"') % 2 == 0 and not re.search(r'"[^"]*#', l) else l
        if re.match(r"^(extends|class_name|signal|enum|@)", s): continue
        if s.startswith("const ") and "preload" in s:
            m = re.match(r'const (\w+) := preload\(".*/(\w+)\.gd"\)', s)
            if m and m.group(2) != "cutter": out.append('%s = load("%s")' % (m.group(1), m.group(2)))
            elif m: out.append("%s = K" % m.group(1))
            continue
        out.append(s)
    s = "\n".join(out)
    def types(a):
        a = re.sub(r"(\w+)\s*:=", r"\1=", a); a = re.sub(r"(\w+)\s*:\s*[\w\.\[\]]+\s*=", r"\1=", a); a = re.sub(r"(\w+)\s*:\s*[\w\.\[\]]+", r"\1", a); return a
    s = re.sub(r"^static func (\w+)\((.*)\)(?: -> [\w\.\[\]]+)?:$", lambda m: "def %s(%s):" % (m.group(1), types(m.group(2))), s, flags=re.M)
    s = re.sub(r"(?m)^(\s*)(?:var|const) (\w+)\s*:\s*[\w\.\[\]]+\s*=", r"\1\2 =", s)
    s = re.sub(r"(?m)^(\s*)(?:var|const) (\w+) :=", r"\1\2 =", s)
    s = re.sub(r"(?m)^(\s*)(?:var|const) (\w+) =", r"\1\2 =", s)
    s = re.sub(r"(?m)^(\s*)for (\w+)(?:: [\w\[\]]+)? in (.*):$", r"\1for \2 in R(\3):", s)
    s = re.sub(r"\btrue\b", "True", s); s = re.sub(r"\bfalse\b", "False", s); s = re.sub(r"\bnull\b", "None", s)
    s = re.sub(r"(\w+)\.size\(\)", r"len(\1)", s); s = re.sub(r" as (?:float|int|Vector2|Array|bool)\b", "", s)
    s = s.replace('" % [', '" % FMT['); s = re.sub(r"\b([fib]) / (\d+)\b(?!\.)", r"\1 // \2", s)
    s = s.replace(".duplicate()", ".copy()").replace(".pop_back()", ".pop()").replace(".append_array(", ".extend("); s = re.sub(r"\.slice\((\w+), (\w+)\)", r"[\1:\2]", s)
    s = s.replace("&&", "and").replace("||", "or"); s = re.sub(r"!(?!=)", "not ", s)
    s = re.sub(r"(?<![\w\.])from(?!\w)", "from_", s)
    s = re.sub(r"->\s*[\w\.\[\]]+:", ":", s)
    s = re.sub(r"func\((.*?)\)\s*:\s*return ", lambda m: "lambda %s: " % types(m.group(1)), s)
    return s
HERE = os.path.dirname(os.path.abspath(__file__))
B = os.path.join(HERE, "..", "..", "..", "..", "..", "..", "..", "scripts", "modes", "endless", "announce", "")
MODS = {}
class Mod:
    def __init__(s, g): s.__dict__ = g
    def __call__(s): return s
def load(kind):
    if kind not in MODS:
        g = dict(globals()); exec(compile(conv(open(B + kind + ".gd", encoding="utf8").read()), kind, "exec"), g); MODS[kind] = Mod(g)
    return MODS[kind]
TITLES = dict(catcher="The Rat-catcher", doctor="The Plague Doctor", executioner="The Executioner", piper="The Piper", reliquary="The Reliquary", inquisitor="The Inquisitor", bell="The Bell of Saint Roch", archangel="The Archangel",
              bone_burner="The Bone-Burner")
def font(px): return ImageFont.truetype("C:/Windows/Fonts/palab.ttf", max(4, int(px)))
def drawing(kind, t, half, sc, ss=2):
    m = load(kind); k = K(half, sc * ss)
    m.draw(k, t, int(math.floor(t * 12 + .01)))
    img = Image.new("RGB", (int(half * 2 * sc * ss), int(720 * sc * ss)), (196, 182, 148)); d = ImageDraw.Draw(img)
    for ring, ink in k.out: d.polygon(ring, fill=INKS[ink])
    if k.word:
        at, tall, turn = k.word; f = font(tall * sc * ss); text = TITLES[kind]; bb = f.getbbox(text)
        fit = min(1.0, half * 2 * sc * ss * .9 / (bb[2] - bb[0])); f = font(tall * sc * ss * fit); bb = f.getbbox(text)
        pad = int(tall * .3 * sc * ss); L = Image.new("RGBA", (bb[2] - bb[0] + pad * 2, bb[3] - bb[1] + pad * 2)); D = ImageDraw.Draw(L)
        D.text((pad - bb[0], pad - bb[1]), text, font=f, fill=INKS[1] + (255,), stroke_width=int(tall * .11 * sc * ss), stroke_fill=INKS[0] + (255,)); D.text((pad - bb[0], pad - bb[1]), text, font=f, fill=INKS[1] + (255,))
        L = L.rotate(-math.degrees(turn), expand=True, resample=Image.BICUBIC)
        img.paste(L, (int((at.x + half) * sc * ss - L.width / 2), int(at.y * sc * ss - L.height / 2)), L)
    return img.resize((int(half * 2 * sc), int(720 * sc)), Image.LANCZOS), len(k.out)
if __name__ == "__main__":
    kind = sys.argv[1]; what = sys.argv[2] if len(sys.argv) > 2 else "strip"; half = float(sys.argv[3]) / 2 if len(sys.argv) > 3 else 640.0
    out = sys.argv[4] if len(sys.argv) > 4 else "pv_%s.png" % kind; m = load(kind)
    if what == "still": times = [m.STILL]
    elif what == "strip": times = [i / 12 + .01 for i in range(0, int(m.END * 12), 1)]
    else: times = [float(x) for x in what.split(",")]
    sc = float(sys.argv[5]) if len(sys.argv) > 5 else (1.0 if len(times) < 3 else .375 if len(times) > 12 else .5)
    ims = [drawing(kind, t, half, sc) for t in times]; w, h = ims[0][0].size; cols = min(len(ims), max(1, 1960 // w)); rows = -(-len(ims) // cols)
    sheet = Image.new("RGB", (cols * (w + 4), rows * (h + 4)), (120, 120, 120))
    for i, (im, n) in enumerate(ims):
        ImageDraw.Draw(im).text((4, 4), "%.2f  %d" % (times[i], n), fill=(255, 255, 0)); sheet.paste(im, ((i % cols) * (w + 4), (i // cols) * (h + 4)))
    sheet.save(out); print(sheet.size, "max shapes", max(n for _, n in ims), "BAD", len(BAD), list(BAD)[:6])

