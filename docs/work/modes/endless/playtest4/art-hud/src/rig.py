"""Marks as puppets: cut parts, placed by poses. A part is layers [(role, geometry)] in
the mark's units at rest; a pose places parts: (name, pivot, move, turn, scale)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../picker/src'))
from kit import *
import look

RIM = 2.7


def place(g, pivot=(0, 0), move=(0, 0), turn=0.0, sx=1.0, sy=None):
    sy = sx if sy is None else sy
    if sx != 1 or sy != 1:
        g = affinity.scale(g, sx, sy, origin=pivot)
    if turn:
        g = affinity.rotate(g, turn, origin=pivot)
    return affinity.translate(g, *move) if move[0] or move[1] else g


def compose(parts, pose):
    """Every part's rim, then every part."""
    out = []
    rims = []
    for p in pose:
        name, kw = p[0], (p[1] if len(p) > 1 else {})
        for role, g in parts[name]:
            if not g.is_empty:
                g = place(g, **kw)
                out.append((role, g))
                if not name.startswith('_'):
                    rims.append(g)
    return [('b', unary_union([g.simplify(.15) for g in rims]).buffer(RIM, join_style=1))] + out


def swap(layers):
    """The red print: ink and red change places."""
    return [({'k': 'r', 'r': 'k', 'b': 'b'}[r], g) for r, g in layers]


def sheet(items, cols, size, out, sc, pad=14, number_at=None, one=1.9, under=False):
    """items: (layers, "6/8", low)."""
    from PIL import Image
    w, h = int((size[0] + 2 * pad) * sc), int((size[1] + 2 * pad) * sc)
    rows = (len(items) + cols - 1) // cols
    im = Image.new('RGB', (cols * w, rows * h), (214, 198, 165))
    street = os.environ.get('STREET', '')
    if os.path.exists(street):
        s = Image.open(street).convert('RGB')
        for x in range(0, im.size[0], s.size[0]):
            for y in range(0, im.size[1], s.size[1]):
                im.paste(s, (x, y))
    for i, it in enumerate(items):
        L, text = it[0], it[1]
        box = ((i % cols) * w, (i // cols) * h, (i % cols) * w + w, (i // cols) * h + h)
        c = im.crop(box)
        if text and number_at:
            low = len(it) > 2 and it[2]
            cur, most = text.split('/')
            g1, x = look.number(cur, number_at[0], number_at[1], one)
            g2, _ = look.number('/' + most, x + 5, number_at[1] + 30 * (one - .92), .92)
            g = U(g1, g2)
            L = L + [('b', g.buffer(2.6)), ('r' if low else 'k', g)]
        look.paint(c, L, (pad * sc, pad * sc), sc, 2)
        im.paste(c, box[:2])
    im.save(out, quality=92)


# ------------------------------------------------------------------------- teeth
def along(center, t):
    L = np.array(spline(center, closed=False, n=14))
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(L, axis=0), axis=1))]
    c = t * s[-1]
    f = lambda v: np.array([np.interp(v, s, L[:, 0]), np.interp(v, s, L[:, 1])])
    k = min(max(c, 0.0), s[-1])
    d = f(min(s[-1], k + .5)) - f(max(0.0, k - .5))
    d = d / np.linalg.norm(d)
    p = f(k) + d * (c - k)
    return p, d, np.array([-d[1], d[0]]), s[-1]

def tooth(center, width, tip, chisel=True, dark=1):
    """[whole, hairline, chipped, cracked through, third gone, snapped, stump].
    width(t) is the whole width; dark: the side (+1/-1) away from the light."""
    ts = np.linspace(0, 1, 18)
    L, R_ = [], []
    for t in ts:
        p, d, n, l = along(center, t)
        w = width(t) / 2
        L.append(p + n * w)
        R_.append(p - n * w)
    if chisel:
        # The grinding face: one corner longer than the other.
        p, d, n, l = along(center, 1.0)
        end = [p + n * tip * .5 * -1 + d * l * .075, p + n * tip * .1 + d * l * .01]
        body = poly([tuple(v) for v in L] + [tuple(p + n * tip * .30)] + [tuple(p - n * tip * .5 + d * l * .07)] + [tuple(v) for v in R_[::-1]])
    else:
        p, d, n, l = along(center, 1.0)
        body = poly([tuple(v) for v in L] + [tuple(p + d * l * .05)] + [tuple(v) for v in R_[::-1]])

    def at(t, u):
        p, d, n, l = along(center, t)
        return tuple(p + n * width(t) * .5 * u)

    def upto(zig):
        """The tooth as far as a broken edge; zig: (t, u) from u=-1.6 to 1.6."""
        pts = [at(0, 1.8)] + [at(t, 1.8) for t in (.2, .4, .6, .8) if t < zig[-1][0]] + [at(t, u) for t, u in zig[::-1]] + [at(t, -1.8) for t in (.8, .6, .4, .2) if t < zig[0][0]] + [at(0, -1.8)]
        p, d, n, l = along(center, 0)
        pts = [tuple(p - d * 9 + n * 30)] + pts + [tuple(p - d * 9 - n * 30)]
        return body.intersection(poly(pts))

    def layers(g, cuts=(), red=()):
        sh = []
        k = 7
        for i in range(k):
            t0 = .03 + .88 * i / k
            t1 = t0 + .88 / k * 1.1
            dep = [.10, .34, .2, .42, .26, .36, .16][i]
            sh += [at(t0, dark * (1 - dep * .5)), at((t0 + t1) / 2, dark * (1 - dep * 2.0))]
        shade = poly([at(0, dark * 1.4)] + sh + [at(.97, dark * .9), at(1.1, dark * 1.5)] + [at(t, dark * 1.5) for t in (.8, .6, .4, .2)])
        groove = U(gouge(at(-.02, -dark * .28), at(.52, -dark * .18), 2.0, 1), gouge(at(.05, -dark * .62), at(.34, -dark * .56), 1.3, .6))
        out = [('k', g.buffer(2.8, join_style=1)), ('b', g), ('k', U(shade, groove).intersection(g))]
        if cuts:
            out.append(('k', U(*cuts).intersection(g.buffer(1.0))))
        for r in red:
            out.append(('r', r))
        return out

    def line(pts, w):
        # A crack: a broken line that thins.
        g = []
        for i in range(len(pts) - 1):
            a, b = at(*pts[i]), at(*pts[i + 1])
            g.append(taper([a, b], w * (1 - .55 * i / max(1, len(pts) - 1)), w * (1 - .55 * (i + 1) / max(1, len(pts) - 1)), n=3))
        return U(*g)

    def lip(g, zig, w):
        """Raw red along a broken edge."""
        ln = LineString([at(t, u) for t, u in zig])
        return ln.buffer(w).intersection(g)

    hair = line([(.62, dark * -1.1), (.52, dark * -.35), (.58, dark * .12), (.44, dark * .5)], 2.0)
    chip = [(1.02, -1.7), (.90, -.5 * dark - .5), (.83, .0), (.93, .35), (.80, .9), (.76, 1.7)]
    if dark > 0:
        chip = [(.74, -1.7), (.79, -.95), (.92, -.4), (.84, .05), (.97, .5), (1.12, 1.7)]
    split = line([(.88, dark * -.2), (.70, dark * -.05), (.60, dark * -.45), (.42, dark * -.2), (.30, dark * .25), (.14, dark * .05)], 3.0)
    third = [(.70, -1.7), (.66, -1), (.74, -.45), (.58, -.1), (.67, .4), (.55, 1.0), (.57, 1.7)]
    half = [(.38, -1.7), (.40, -1), (.30, -.5), (.46, -.05), (.33, .45), (.43, 1.0), (.42, 1.7)]
    stub = [(.15, -1.7), (.13, -1), (.21, -.5), (.10, 0), (.18, .5), (.09, 1.0), (.10, 1.7)]
    g2, g4, g5, g6 = upto(chip), upto(third), upto(half), upto(stub)
    return [layers(body), layers(body, (hair,)), layers(g2, (hair,)), layers(g2, (hair, split)),
            layers(g4, (line([(.66, -.1), (.46, .2), (.36, -.2), (.18, .1)], 2.8), hair), (lip(g4, third, 2.2),)),
            layers(g5, (line([(.40, -.05), (.22, .25), (.1, 0)], 2.6),), (lip(g5, half, 4.0),)), layers(g6, (), (lip(g6, stub, 5.0),))]


def hang(p, size, long, sway=0.0, way=(0, 1)):
    """Blood hanging: a neck, a fat round end."""
    p = np.array(p, float)
    way = np.array(way, float)
    t = np.array([way[1], -way[0]])
    s = t * size
    m = p + way * (long - size) + t * sway
    return poly(spline([tuple(v) for v in (p - s * 1.3 - way * 3, p - s * .6 + way * size * .3, p - s * .30 + way * (long - size * 2.2) + t * sway * .6, m - s * .92, m - s * .55 + way * size * .85, m + s * .25 + way * size, m + s * .95 + way * size * .2,
                                            p + s * .26 + way * (long - size * 2.3) + t * sway * .6, p + s * .62 + way * size * .2, p + s * 1.25 - way * 3)], n=6))