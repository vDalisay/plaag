"""The Blight tail's loop: the Lead Rat's own tail, out from behind the health mark's head,
up round the back of its skull and behind its ears, to where the growing tail runs on
along the top of the page. Cut ring by ring as the run's parts are (playtest4/hud2/src/
tail.py), and printed by meter.gd with the same rim, which is red now.

Units: the HUD's page (720 to the screen's height). The head stands at HEAD_AT, as
hud_marks.gd places it.

  python -B loop.py preview <corner.jpg> <out.jpg>   over a filmed 1080 corner (1.5 px a unit)
  python -B loop.py --export                         writes scripts/modes/endless/meter_loop.gd
"""
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '../../picker/src'))
sys.path.insert(0, os.path.join(HERE, '../../playtest4/art-hud/src'))
from kit import *
import look

ROOT = os.path.abspath(os.path.join(HERE, '../../../../../..'))
OUT = os.path.join(ROOT, 'scripts/modes/endless/meter_loop.gd')
PARTS = os.path.join(ROOT, 'scripts/ui/health_parts.gd')

HEAD_AT = (32.0, 20.0)      # hud_marks.gd: mark.position
HEAD_S = 0.70               # health_jaw.gd size_of at the smallest tier
HEAD_ORIGIN = (-16.0, -18.0)
T = 20.0                    # the run's parts are 20 thick at their back end
LENGTHS = [24.0, 30.0, 21.0, 34.0]
ROW = [2, 0, 3, 1, 0, 2, 1, 3, 0, 1, 2, 0, 3, 1, 0]
LAP = 3.0
T0 = 17.0                   # at the root, behind the head
T1 = 14.0                   # where the run takes over (meter.gd THICK)
# The tail's middle: from under the ruff, up the back of the head, over behind the ears.
SPINE = [(66, 118), (46, 134), (29, 127), (23, 103), (23, 77), (28, 53), (41, 34), (63, 24), (93, 21), (123, 22), (146, 22)]
END = (146.0, 22.0)
# One cut a ring, from the lit (outer) edge, as the run's four parts have them:
# [where along, depth, width, lean, from the inner edge]
CUTS = [(.62, .80, 2.8, 4.4, False), (.66, .45, 2.4, 2.6, False), None, (.42, .60, 2.6, -3.4, True)]


def head_shape():
    """The skull and ears as the health mark prints them at rest, in page units, rim and all."""
    src = open(PARTS, encoding='utf8').read()
    shapes = []
    for name in ('head', 'ear', 'ear_far'):
        m = re.search(r'\t"%s": \[Rect2\([^)]*\), (?:true|false), \[(.*?)\]\],\n' % name, src)
        for d in re.findall(r'\["[kbr]", "([^"]+)"\]', m.group(1)):
            for sub in d.split('M')[1:]:
                v = [float(x) for x in re.findall(r'-?\d+(?:\.\d+)?', sub)]
                pts = [(HEAD_AT[0] + (v[i] - HEAD_ORIGIN[0]) * HEAD_S, HEAD_AT[1] + (v[i + 1] - HEAD_ORIGIN[1]) * HEAD_S) for i in range(0, len(v) - 1, 2)]
                if len(pts) > 2:
                    shapes.append(Polygon(pts).buffer(0))
    return unary_union(shapes).buffer(2.7 * HEAD_S)


def resample(pts, step=0.5):
    """The spine as points `step` apart, with the distance along it."""
    L = np.array(spline(pts, closed=False, n=24))
    seg = np.linalg.norm(np.diff(L, axis=0), axis=1)
    acc = np.concatenate([[0.0], np.cumsum(seg)])
    s = np.arange(0.0, acc[-1], step)
    x = np.interp(s, acc, L[:, 0])
    y = np.interp(s, acc, L[:, 1])
    return np.stack([x, y], axis=1), acc[-1]


def at(P, total, s):
    """Point and outward normal (away from the head) at distance s."""
    n = len(P) - 1
    f = max(0.0, min(n - 1e-6, s / total * n))
    i = int(f)
    p = P[i] + (P[i + 1] - P[i]) * (f - i)
    d = P[min(n, i + 1)] - P[max(0, i - 1)] if 0 < i < n else P[min(n, i + 1)] - P[i]
    d = d / max(1e-6, np.linalg.norm(d))
    return p, np.array([d[1], -d[0]]), d


def thick(s, total):
    return T0 + (T1 - T0) * (s / total)


def ring(P, total, s0, length, k, bow):
    """One ring from s0: thick at its back, 4 % thinner at its front, bowed on the lit side."""
    out, inn = [], []
    for i in range(13):
        u = i / 12
        s = min(total, s0 + (length + LAP * k) * u)
        p, nrm, _ = at(P, total, s)
        t = thick(s0, total) * (1 - .04 * u)
        b = bow * math.sin(math.pi * u) * k
        out.append(tuple(p + nrm * (t / 2 + b)))
        inn.append(tuple(p - nrm * (t / 2 + b * .4)))
    return poly(out + inn[::-1])


def nick(P, total, s0, length, k, c):
    where, depth, w, lean, under = c
    p, nrm, d = at(P, total, s0 + length * where)
    t = thick(s0, total)
    side = -1 if under else 1
    a = p + nrm * side * (t / 2 + 2) - d * lean * k * side
    b = p + nrm * side * (t / 2 - depth * t) + d * lean * .3 * k * side
    return gouge(tuple(a), tuple(b), w * k, -.6 * side * k, 8)


def build():
    P, total = resample(SPINE)
    body, cuts = [], []
    s = 0.0
    j = 0
    # The root end, under the head: a stump of tail, never seen whole.
    p, nrm, d = at(P, total, 0.0)
    body.append(ell(p[0], p[1], T0 * .5, T0 * .5))
    while s < total - 2.0:
        v = ROW[j % len(ROW)]
        k = thick(s, total) / T
        length = min(LENGTHS[v] * k, total - s)
        g = ring(P, total, s, length, k, [.6, .3, .8, .4][v])
        body.append(g)
        if CUTS[v] and s > 8.0:
            cuts.append(nick(P, total, s, length, k, CUTS[v]).intersection(g.buffer(-1.0)))
        s += length
        j += 1
    whole = unary_union(body)
    return [('k', whole), ('b', unary_union(cuts).intersection(whole.buffer(-.8)))]


def stamp(layers):
    col = {'k': 'INK', 'b': 'BONE', 'r': 'RED'}
    ls = [(r, knife(g, .08, .08)) for r, g in layers if not g.is_empty and g.area > .1]
    whole = unary_union([g for _, g in ls])
    return whole.bounds, path(whole.buffer(.01)), [(path(g), col[r]) for r, g in ls]


def export():
    reseed(905)
    b, outline, ls = stamp(build())
    o = ["## Generated by docs/work/modes/endless/hud/src/loop.py: the Blight tail's loop, the",
         "## Lead Rat's own tail from behind the health mark's head to where the run goes on.",
         "## [box, outline under the rim, [[path, colour], ...]] in the HUD's page units.",
         "extends RefCounted", "",
         "const INK := Woodcut.INK", "const BONE := Woodcut.BONE", "const RED := Woodcut.RED",
         "## Where the head stands for this loop (hud_marks.gd), and where the run takes over.",
         "const HEAD_AT := Vector2(%.1f, %.1f)" % HEAD_AT,
         "const END := Vector2(%.1f, %.1f)" % END,
         "const THICK := %.1f" % T1,
         "const LOOP := [Rect2(%.1f, %.1f, %.1f, %.1f), \"%s\", [%s]]" % (b[0], b[1], b[2] - b[0], b[3] - b[1], outline, ', '.join('["%s", %s]' % l for l in ls))]
    open(OUT, 'w', newline='\n', encoding='utf8').write('\n'.join(o) + '\n')
    print(OUT, os.path.getsize(OUT))


RED = (152, 41, 31)


def preview(src, out, sc=1.5, filmed_at=(16.0, 14.0)):
    """`filmed_at`: where the head stood in the film; the film is moved to HEAD_AT."""
    from PIL import Image
    frame = Image.open(src).convert('RGB')
    W, H = 720, 420
    dx, dy = int((HEAD_AT[0] - filmed_at[0]) * sc), int((HEAD_AT[1] - filmed_at[1]) * sc)
    im = Image.new('RGB', (W, H), frame.getpixel((300, 300)))
    im.paste(frame.crop((0, 0, W - dx, H - dy)), (dx, dy))
    base = im.copy()
    reseed(905)
    layers = build()
    whole = unary_union([g for _, g in layers])
    look.COL['r'] = RED
    look.paint(im, [('r', whole.buffer(1.8, join_style=1))] + layers, (0, 0), sc)
    # The head stands in front: its pixels back over the tail.
    from PIL import ImageDraw
    m = Image.new('L', (W * 3, H * 3), 0)
    dr = ImageDraw.Draw(m)
    for p in polys(head_shape()):
        dr.polygon([(x * sc * 3, y * sc * 3) for x, y in p.exterior.coords], fill=255)
    m = m.resize((W, H), Image.LANCZOS)
    im.paste(base, (0, 0), m)
    im = im.resize((W * 2, H * 2), Image.LANCZOS)
    im.save(out, quality=92)


if __name__ == '__main__':
    if '--export' in sys.argv:
        export()
    elif sys.argv[1] == 'preview':
        preview(sys.argv[2], sys.argv[3])
