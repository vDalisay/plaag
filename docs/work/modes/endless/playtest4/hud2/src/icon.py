"""The Lead Rat's health as an icon: a rat's head in a few bold black shapes, a bone rim,
one red (the mouth). Six teeth, each worn down through seven drawings and then gone.
Units: the head is about 210 across; the HUD draws it at about half a pixel a unit.

  python icon.py sheet.jpg      a sheet of states over a street
  python icon.py --export       writes scripts/ui/health_parts.gd
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '../../art-hud/src'))
import rig, look
from rig import *

OUT = os.path.abspath(os.path.join(HERE, '../../../../../../..', 'scripts/ui/health_parts.gd'))
HINGE = (98.0, 100.0)
STEPS = 7
# Teeth: centre line root to tip, width at root and tip, a chisel or a blunt grinder.
TEETH = {
    'u1': ([(190, 82), (191, 100), (185, 122)], 14.0, 10.0, True),
    'u2': ([(154, 90), (154, 99), (152, 109)], 12.0, 9.0, False),
    'um': ([(130, 93), (130, 100), (129, 107)], 11.0, 8.5, False),
    'l1': ([(162, 113), (166, 98), (172, 80)], 14.0, 10.0, True),
    'l2': ([(140, 112), (141, 104), (142, 96)], 12.0, 9.0, False),
    'lm': ([(120, 112), (121, 105), (122, 98)], 11.0, 8.5, False),
}
FRACTION = [1.0, .86, .72, .58, .44, .30, .16]


def head():
    pts = [(196, 69), (206, 78, 'c'), (199, 88), (184, 92), (160, 95), (128, 98), (100, 101, 'c'),
           (95, 112), (84, 126), (60, 142), (32, 150, 'c'), (24, 139), (13, 147, 'c'), (10, 131),
           (0, 135, 'c'), (4, 117), (-3, 110, 'c'), (6, 94), (12, 66), (36, 40), (78, 28), (118, 34),
           (150, 46), (178, 58)]
    g = poly(spline(pts, n=8))
    inner = g.buffer(-3.5)
    cuts = U(gouge((116, 39), (190, 69), 6.5, -3.0, 12),
             gouge((112, 76), (140, 80), 4.4, 3.0, 8),
             gouge((16, 98), (42, 115), 5.0, -1.5),
             gouge((22, 124), (46, 133), 4.0, -1.0)).intersection(inner)
    return [('k', g), ('b', cuts)]


def ear():
    g = ell(52, 24, 27, 24, -12, 48)
    g = g.difference(P_((60, -6), (73, 2), (64, 9)))
    g = U(g, P_((34, 36), (76, 34), (82, 52), (30, 52)))
    cut = gouge((36, 32), (46, 6), 5.0, -4.0, 10).intersection(g.buffer(-3))
    return [('k', g), ('b', cut)]


def eye(kind):
    if kind == 'shut':
        return [('b', gouge((119, 49), (148, 57), 4.2, 2.5, 10))]
    tall = {'open': 1.0, 'narrow': .55}[kind]
    c = 52.5
    g = poly(spline([(118, c - 2), (130, c - 7 * tall), (142, c - 5 * tall), (149, c + 4, 'c'), (137, c + 4.5 * tall), (126, c + 3.5 * tall)], n=8))
    out = [('b', g)]
    if kind == 'open':
        out.append(('k', P_((136, c - 8), (152, c + 5), (135, c + 7)).intersection(g.buffer(-1.4))))
    return out


def jaw():
    g = poly(spline([(90, 102, 'c'), (110, 106), (140, 108), (164, 106), (174, 104, 'c'), (177, 114),
                     (170, 126, 'c'), (146, 130), (116, 129), (94, 120)], n=8))
    cut = gouge((114, 124), (162, 121), 4.6, 2.0, 10).intersection(g.buffer(-2.5))
    return [('k', g), ('b', cut)]


def throat():
    hx, hy = HINGE
    pts = [(hx - 4, hy - 4), (hx + 40, hy - 4 - 40 * .36), (hx + 80, hy - 4 - 80 * .36), (hx + 92, hy - 26),
           (hx + 94, hy - 8), (hx + 80, hy + 12), (hx + 64, hy + 2 + 64 * .28), (hx + 40, hy + 3 + 40 * .34), (hx - 4, hy + 4)]
    return [('r', poly(spline(pts, n=6)))]


def whiskers(up=0.0):
    a = taper([(195, 84), (215, 79), (240, 70)], 4.6, 1.0, 10)
    b = taper([(193, 89), (214, 92), (236, 101)], 4.2, 1.0, 10)
    g = U(a, b)
    return [('k', affinity.rotate(g, up, origin=(195, 86)) if up else g)]


def tooth(k, f):
    """Tooth k at length share f (1: whole, <1: snapped), its layers."""
    line, w0, w1, chisel = TEETH[k]
    L = np.array(spline(line, closed=False, n=12))
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]
    total = s[-1]

    def at(t):
        c = t * total
        p = np.array([np.interp(c, s, L[:, 0]), np.interp(c, s, L[:, 1])])
        q = np.array([np.interp(min(total, c + .6), s, L[:, 0]), np.interp(min(total, c + .6), s, L[:, 1])])
        o = np.array([np.interp(max(0, c - .6), s, L[:, 0]), np.interp(max(0, c - .6), s, L[:, 1])])
        d = (q - o) / max(1e-6, np.linalg.norm(q - o))
        return p, d, np.array([-d[1], d[0]])

    ts = np.linspace(-.12, f, 14)
    left, right = [], []
    for t in ts:
        p, d, n = at(max(0, t))
        if t < 0:
            p = p + d * t * total
        w = (w0 + (w1 - w0) * max(0, t)) / 2
        left.append(p + n * w)
        right.append(p - n * w)
    p, d, n = at(f)
    w = (w0 + (w1 - w0) * f) / 2
    if f >= 1.0:
        # The grinding face: one corner well past the other.
        end = [p + n * w * 1.0 - d * w * .9, p - n * w * .9 + d * w * .9] if chisel else [p + n * w * .7 + d * 2, p + d * 3.5, p - n * w * .7 + d * 2]
    else:
        # Snapped: a jagged break, its slant turning with each drawing.
        sl = 1 if int(f * 50) % 2 else -1
        end = [p + n * w + d * 2.5 * sl, p + n * w * .3 - d * 2.0 * sl, p - n * w * .25 + d * 1.6 * sl, p - n * w - d * 2.4 * sl]
    g = poly([tuple(v) for v in left] + [tuple(v) for v in end] + [tuple(v) for v in right[::-1]])
    # One shadow down the side away from the light.
    side = 1 if k[0] == 'u' else -1
    a, _, _ = at(.12)
    b, _, nb = at(max(.2, f * .8))
    shade = gouge(tuple(a - n * 0 + at(.12)[2] * side * w0 * .22), tuple(b + nb * side * w1 * .22), max(2.6, w0 * .3), 0.0, 8).intersection(g.buffer(-1.0))
    return [('k', g.buffer(2.4, join_style=1)), ('b', g)]


def gone(k):
    """Torn out: a stub in the gum and a bead of blood."""
    line = TEETH[k][0]
    p = np.array(line[0], float)
    q = np.array(line[1], float)
    d = (q - p) / np.linalg.norm(q - p)
    g = tooth(k, .10)
    bead = poly(spline([tuple(p + d * 9 + np.array([-3.2, 0])), tuple(p + d * 14), tuple(p + d * 9 + np.array([3.2, 0]))], n=6)).buffer(1.6)
    return g + [('r', bead)]


def pieces():
    chip = P_((-6, -3), (-1, -7), (6, -4), (5, 3), (-2, 6), (-7, 2))
    root = P_((-4, -11), (4, -11), (5, 4), (2, 11), (-3, 10), (-5, 3))
    drop = poly(spline([(0, -12, 'c'), (5, -1), (4, 6), (0, 9), (-4, 6), (-5, -1)], n=8))
    return {
        'chip': [('k', chip.buffer(2.4, join_style=1)), ('b', chip)],
        'root': [('k', root.buffer(2.4, join_style=1)), ('b', root), ('r', P_((-4, 4), (5, 3), (3, 11), (-3, 10)))],
        'drop': [('r', drop)],
    }


def scars():
    return {
        'scar0': [('b', gouge((38, 10), (58, 36), 4.6, 2.0))],
        'scar1': [('b', gouge((121, 38), (133, 66), 4.4, -2.0))],
        'scar2': [('b', gouge((36, 122), (60, 106), 4.4, 1.5))],
        'scar3': [('b', gouge((160, 55), (168, 78), 4.0, 1.5))],
    }


def build():
    P = {'head': head(), 'ear': ear(), 'jaw': jaw(), 'throat': throat(), 'whisk0': whiskers(), 'whisk1': whiskers(-7.0)}
    for e in ('open', 'narrow', 'shut'):
        P['eye_' + e] = eye(e)
    for k in TEETH:
        for i in range(STEPS):
            P['%s%d' % (k, i)] = tooth(k, FRACTION[i])
        P['%s%d' % (k, STEPS)] = gone(k)
    P.update(scars())
    P.update(pieces())
    return P


# ------------------------------------------------------------------- preview
ORDER = ['um', 'lm', 'l2', 'u2', 'l1', 'u1']


def pose(P, share, low=False, open_=None):
    lost = round((1 - share) * STEPS * 6)
    if share < .999 and lost == 0:
        lost = 1
    worn = {k: min(STEPS, max(0, lost - ORDER.index(k) * STEPS)) for k in ORDER}
    mood = 0 if share > .66 else (1 if share > .34 else 2)
    if open_ is None:
        open_ = 40.0 if low else [30.0, 24.0, 18.0][mood]
    eye = 'eye_shut' if low else ['eye_open', 'eye_narrow', 'eye_narrow'][mood]
    jawk = dict(pivot=HINGE, turn=open_)
    half = open_ * .5 - 2
    th = dict(pivot=HINGE, turn=half, sx=1.0, sy=.12 + open_ / 46)
    seq = [('throat', th)]
    for k in ('u2', 'um', 'u1'):
        seq.append(('%s%d' % (k, worn[k]), {}))
    for k in ('l2', 'lm', 'l1'):
        seq.append(('%s%d' % (k, worn[k]), jawk))
    seq += [('jaw', jawk), ('head', {}), ('ear', {} if mood < 2 and not low else dict(pivot=(56, 46), turn=-24, move=(-4, 6))), (eye, {}), ('whisk0', {})]
    return rig.compose(P, seq)


if __name__ == '__main__':
    P = build()
    if '--export' in sys.argv:
        FLAT = ('eye', 'scar')
        out = ["## Generated by docs/work/modes/endless/playtest4/hud2/src/icon.py: the parts of the",
               "## Lead Rat's health icon. name: [box, has a rim, [[role, path], ...]]; k ink, b bone, r red.", "extends RefCounted", ""]
        reseed(900)
        out.append('const JAW := {')
        for n, layers in P.items():
            ls = [(r, knife(g, .12, .13)) for r, g in layers if not g.is_empty and g.area > .2]
            b = unary_union([g for _, g in ls]).bounds
            out.append('\t"%s": [Rect2(%.1f, %.1f, %.1f, %.1f), %s, [%s]],' % (n, b[0], b[1], b[2] - b[0], b[3] - b[1], 'false' if n.startswith(FLAT) else 'true',
                                                                            ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in ls)))
        out.append('}')
        out.append('const JAW_HINGE := Vector2(%.1f, %.1f)' % HINGE)
        out.append('const JAW_ROOTS := {%s}' % ', '.join('"%s": Vector2(%.1f, %.1f)' % (k, v[0][0][0], v[0][0][1]) for k, v in TEETH.items()))
        open(OUT, 'w', newline='\n', encoding='utf8').write('\n'.join(out) + '\n')
        print(OUT, os.path.getsize(OUT), len(P))
    else:
        items = []
        for most, now in ((8, 8), (8, 7), (8, 5), (8, 3), (8, 2), (8, 1), (6, 6), (6, 4), (42, 31)):
            L = pose(P, now / most, now == 1)
            if now == 1:
                L = swap(L)
            items.append((L, '%d/%d' % (now, most), now == 1))
        name = sys.argv[1] if len(sys.argv) > 1 else 'sheet.jpg'
        rig.sheet(items, 3, (260, 170), name, 2.0, number_at=(214, 108), one=1.5)
        rig.sheet(items, 9, (260, 170), name.replace('.jpg', '_small.jpg'), 0.75, number_at=(214, 108), one=1.5)
