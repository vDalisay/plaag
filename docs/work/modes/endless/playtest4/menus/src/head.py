"""The HUD health mark's head (scripts/ui/health_parts.gd, JAW) composed in one pose, as
the menus' cuts: the snarling plague rat that is the Lead Rat's own mark. The parts are
read from the generated GDScript, so the menus' head is the HUD's head, cut for cut.

pose_layers() places the parts the way health_jaw.gd's _pose() does (skull nodding about
(60, 110), the jaw hinged at (78, 116), throat and cheek stretched with the gape) and
returns ([(role, geometry), ...], rim): the parts in drawing order, and the union of the
rimmed parts that the bone rim is cut from."""
import os, re, math
from shapely.geometry import Polygon
from shapely.ops import unary_union
from shapely import affinity

HERE = os.path.dirname(os.path.abspath(__file__))
PARTS_GD = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'health_parts.gd'))

HINGE = (78.0, 116.0)
NOD_PIVOT = (60.0, 110.0)
ROOTS = {'un': (187, 98), 'uf': (201, 96), 'ub': (124, 100), 'ln': (164, 111), 'lf': (173, 109), 'lb': (124, 114)}
RIM = 2.7

_parts = None


def _rings(d):
    """'M x y x y ... Z M ...' (straight segments only) to rings of points."""
    out = []
    for chunk in d.split('M')[1:]:
        nums = [float(v) for v in re.findall(r'-?\d+(?:\.\d+)?', chunk.replace('Z', ' '))]
        pts = list(zip(nums[0::2], nums[1::2]))
        if len(pts) >= 3:
            out.append(pts)
    return out


def _evenodd(d):
    """A path filled even-odd, as the HUD prints it."""
    g = Polygon()
    for ring in _rings(d):
        p = Polygon(ring)
        if not p.is_valid:
            p = p.buffer(0)
        g = g.symmetric_difference(p)
    return g


def parts():
    """name -> (has a rim, [(role, geometry), ...]) for the JAW mark."""
    global _parts
    if _parts is None:
        src = open(PARTS_GD, encoding='utf-8').read()
        start = src.index('const JAW := {')
        body = src[start:src.index('\n}', start)]
        _parts = {}
        for m in re.finditer(r'^\t"(\w+)": \[Rect2\([^)]*\), (true|false), \[(.*)\]\],?$', body, re.M):
            name, rim, layers = m.groups()
            _parts[name] = (rim == 'true', [(r, _evenodd(d)) for r, d in re.findall(r'\["(\w)", "([^"]*)"\]', layers)])
    return _parts


def hinge(g, pivot, deg=0.0, sx=1.0, sy=1.0, move=(0.0, 0.0)):
    """Godot's hinge(): grown about pivot, turned about it, then moved."""
    if sx != 1.0 or sy != 1.0:
        g = affinity.scale(g, sx, sy, origin=pivot)
    if deg:
        g = affinity.rotate(g, deg, origin=pivot)
    if move != (0.0, 0.0):
        g = affinity.translate(g, move[0], move[1])
    return g


def pose_layers(open_=52.0, nod=0.0, eye='eye_wild', tongue='tongue_up', ear='ear', whisk='whisk0',
                fang=0.86, worn=None, scars=0, last=False, ear_far=True):
    """The head in one drawing. open_: the jaw's gape in degrees (52 the sound snarl,
    66 a bite, 6 shut on something). worn: tooth -> 0..7 drawings of wear."""
    P = parts()
    worn = worn or {}
    placed = []                      # (name, function geometry -> geometry)

    def skull(g):
        return hinge(g, NOD_PIVOT, nod) if nod else g

    jaw_move = (-9.0, 10.0) if last else (0.0, 0.0)
    jaw_deg = open_ + (4.0 if last else 0.0)

    def jaw(g):
        return skull(hinge(g, HINGE, jaw_deg, move=jaw_move))

    half = open_ * 0.5 - 2.0
    wide = 0.12 + open_ / 46.0

    def stretched(g):
        return skull(hinge(g, HINGE, half, 1.0, wide))

    def tooth(k, on):
        w = worn.get(k, 0)
        s = fang if w < 7 else 1.0
        placed.append(('%s%d' % (k, w), lambda g, on=on, k=k, s=s: on(affinity.scale(g, s, s, origin=ROOTS[k]))))

    if ear_far and not last:
        placed.append(('ear_far', skull))
    placed.append(('throat', stretched))
    tooth('uf', skull)
    tooth('lf', jaw)
    placed.append((tongue, jaw))
    tooth('ub', skull)
    tooth('un', skull)
    placed.append(('gum_up', skull))
    tooth('lb', jaw)
    tooth('ln', jaw)
    placed.append(('gum_low', jaw))
    placed.append(('cheek', stretched))
    placed.append(('low', jaw))
    placed.append(('head', skull))
    placed.append((ear, skull))
    placed.append((eye, skull))
    for i in range(min(4, scars)):
        placed.append(('scar%d' % i, skull))
    placed.append((whisk, skull))

    layers = []
    rimmed = []
    for name, f in placed:
        has_rim, ls = P[name]
        for r, g in ls:
            gg = f(g)
            layers.append((r, gg))
            if has_rim:
                rimmed.append(gg)
    return layers, unary_union(rimmed)


def transform(layers, k, dx, dy, flip_x=False):
    """Scaled by k about the origin and moved; mirrored first when flip_x."""
    out = []
    for r, g in layers:
        if flip_x:
            g = affinity.scale(g, -1, 1, origin=(0, 0))
        out.append((r, affinity.translate(affinity.scale(g, k, k, origin=(0, 0)), dx, dy)))
    return out


def mass(layers):
    """Everything the head covers."""
    return unary_union([g for _, g in layers if not g.is_empty])
