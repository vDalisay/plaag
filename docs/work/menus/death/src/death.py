"""The Lead Rat's death and the Results (decisions 13 and 14 of
docs/plan/feel-and-telling.md; scripts/modes/endless/death_plate.gd and
scripts/ui/results_panel.gd): the scurry of lean rats that runs across the street, takes
the Starstone off in its teeth and wipes in the Results, and the Results' Colony mark.

The runners are the loading ring's (loading.py): the title's lean rat with the health
mark's head, in the same four drawings of a gallop and two kin, but laid straight and cut,
not outlined. The light comes from above and a little ahead: a broken bone sliver inside
the silhouette along its back and head (lead.lit_rim, as the title's rat is lit), the ribs,
the spine's knobs, the shoulder blade, the haunch's crest and the sinews. No rim runs round
the outside, so on the street a runner is one black mass and in the black of the scurry
only its cuts show. The carrier is kin 0 with its jaws shut on the stone (lead.head_layers
stone=True, the Telling's held stone, cut larger).

    python -B death.py                writes scripts/ui/menus/death_cuts.gd
    python -B death.py sheet out.png  every piece, large, on black and on grey

Units: the lean rat's own (lead.py; the ground at y = 120), moved so that its middle
(52, 72) is at (0, 0). death_plate.gd scales them to the page. The mark is in the marks'
units (menus.py mark_toll: about 30 across).

A piece is (box, layers) as in menus.py: box [x, y, w, h] in its own units, layers
(role, geometry). Roles: k ink, b bone, r red."""
import os, sys, math, random
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'menus', 'loading', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'picker', 'src'))
from shapely.geometry import Polygon, Point
from shapely import affinity
from kit import *
import lead
import loading
from loading import POSES, KIN, HIP, SHOULDER, ROOT_T, NECK, posed, posed_g, leg
from lead import knobbed, NECK_H, lit_rim
from title_cuts import sliver
from menus import evenodd

ART = {}


def piece(box):
    def wrap(f):
        ART[f.__name__] = (box, f)
        return f
    return wrap


MID = (52.0, 72.0)
RUN_BOX = [-176, -86, 302, 148]
# The way the light comes from: above, and a little the way they run.
LIGHT = (0.32, -1.0)
# The stone in the carrier's teeth, against the Telling's held stone.
STONE_K = 1.7
HEAD_K = 0.33


def flat(g):
    """A runner's geometry moved so that its middle is at the origin."""
    return affinity.translate(g, -MID[0], -MID[1]) if not g.is_empty else g


def head_on(pose, kin, carry):
    """The head's layers on the neck of `pose`, in the runner's units, and where they sit."""
    spec = dict(pose['head'])
    spec.update({key: v for key, v in KIN[kin].items()})
    if carry:
        spec['open_'] = 22.0 + 3.0 * (pose['head']['open_'] - 4.0) / 8.0
        spec['tongue'] = 'tongue_flat'
        H = lead.head_layers(spec, stone=False)
        H = H + held_stone(spec)
    else:
        H = lead.head_layers(spec)
    neck = posed(pose, *NECK)
    ang = pose['tilt'] + pose['pitch']
    to = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, HEAD_K, HEAD_K, origin=NECK_H), neck[0] - NECK_H[0], neck[1] - NECK_H[1]), ang, origin=neck)
    return [(r, to(g)) for r, g in H if not g.is_empty], neck


def held_stone(spec):
    """The Starstone held between the incisors where lead.head_layers holds it, cut as the
    loading ring cut it (loading.stone: a lump of red, a black rim, a bone heart along its
    upper face), turned a little with the bite, in the head's units."""
    nod = spec.get('nod', 0.0)
    skull = lambda g: lead.health.hinge(g, lead.health.NOD_PIVOT, nod) if nod else g
    lo = skull(lead.health.hinge(Point(173, 109), lead.health.HINGE, spec.get('open_', 52.0)))
    up = skull(Point(201, 112))
    c = ((up.x + lo.x) / 2 + 9, (up.y + lo.y) / 2 + 3)
    k = STONE_K
    st = affinity.rotate(affinity.scale(P_(*loading.STONE), k, k, origin=(0, 0)), -24, origin=(0, 0))
    heart = affinity.rotate(affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), k, k, origin=(0, 0)), -24, origin=(0, 0))
    st = affinity.translate(st, *c)
    heart = affinity.translate(heart, *c)
    return [('k', st.buffer(6.0)), ('r', st), ('b', heart.intersection(st.buffer(-2.4)))]


def runner(k, kin=0, carry=False):
    """Drawing k of the gallop, kin 0 or 1, laid straight; with the stone in its teeth
    when `carry`. Returns the layers, ink first."""
    pose = POSES[k]
    reseed(500 + 10 * kin + k + (40 if carry else 0))
    rr = random.Random(510 + 10 * kin + k)
    # ---- the torso, the legs, the tail, the hackles: loading.runner's, unbent
    back = spline([(96, 45), (87, 36), (77, 31), (66, 35), (55, 38), (44, 33), (32, 27), (20, 27), (9, 33), (2, 43)], closed=False, n=8)
    back, knobs, _ = knobbed(back, 9, 2.6, 86 + kin)
    under = spline([(1, 52), (2, 64), (10, 74), (22, 80), (34, 78), (44, 72), (54, 80), (66, 90), (82, 96), (96, 94), (105, 82), (104, 66)], closed=False, n=8)
    torso = posed_g(pose, poly(back + under))
    hip = posed(pose, *HIP)
    sho = posed(pose, *SHOULDER)
    root = posed(pose, *ROOT_T)
    neck = posed(pose, *NECK)
    hk = [(hip[0] + j[0] - HIP[0], hip[1] + j[1] - HIP[1]) for j in pose['hind']]
    fk = [(sho[0] + j[0] - SHOULDER[0], sho[1] + j[1] - SHOULDER[1]) for j in pose['fore']]
    hk2 = [(hip[0] + j[0] - HIP[0] + 3, hip[1] + j[1] - HIP[1] - 2) for j in pose['far_hind']]
    fk2 = [(sho[0] + j[0] - SHOULDER[0] - 3, sho[1] + j[1] - SHOULDER[1] - 2) for j in pose['far_fore']]
    hind, _ = leg(hip, hk, [13, 9.6, 6.0, 4.4], 520 + k)
    fore, _ = leg(sho, fk, [13, 8.6, 5.6, 4.0], 530 + k)
    hind2, _ = leg((hip[0] + 4, hip[1] - 2), hk2, [10, 7.4, 5.0, 3.8], 540 + k)
    fore2, _ = leg((sho[0] - 2, sho[1] - 2), fk2, [10, 7.0, 4.8, 3.6], 550 + k)
    knee = hk[0]
    d = np.array(knee) - np.array(hip)
    thigh_ang = math.degrees(math.atan2(d[1], d[0]))
    thigh = ell(hip[0] + d[0] * .32, hip[1] + d[1] * .32 - 3, 22, 15, thigh_ang)
    tail_pts = [root] + [(root[0] + x - ROOT_T[0], root[1] + y - ROOT_T[1]) for x, y in pose['tail']]
    tail = taper(tail_pts, 7.0, .6, n=8)
    tufts = []
    for j, (f, l) in enumerate([(0, 4.4), (.14, 7.6), (.3, 5.6), (.44, 8.4), (.62, 6.0), (.8, 4.0)]):
        x = 94 - 32 * f + rr.uniform(-1, 1)
        y = float(np.interp(x, [60, 66, 77, 86, 96], [37, 35, 31, 36, 45]))
        px, py = posed(pose, x, y)
        tufts.append(taper([(px + 2.4, py + 2.4), (px - 2.0, py - l * .5), (px - l * .7 - 2, py - l * .8)], 4.0, .3, n=3))
    nape = (neck[0] - 8, neck[1] - 5)
    throat = (neck[0] + 10, neck[1] + 6)
    neck_m = furred(spline([(neck[0] - 16, neck[1] + 14), nape, (neck[0] + 2, neck[1] - 8), throat, (neck[0] + 12, neck[1] + 22), (neck[0] - 2, neck[1] + 26)]),
                    3.4, 4.0, .9, [(.08, .4)], jitter=.6)
    legs = U(hind, fore, hind2, fore2)
    ink = U(torso, thigh, neck_m, tail, legs, *tufts)
    # ---- the light: what a knife lifts on the top of the forms
    ribs = []
    for j, (x0, y0, L, w, bow) in enumerate([(88, 49, 27, 3.0, 3.0), (79, 45, 37, 3.6, 3.6), (71, 48, 40, 3.2, 2.6), (61, 46, 32, 2.6, 3.4), (54, 47, 22, 2.0, 2.0)]):
        pts = [(x0, y0), (x0 + bow, y0 + L * .4), (x0 + bow * .3, y0 + L * .78), (x0 - 2.4, y0 + L)]
        ribs.append(sliver(np.array(spline(pts, closed=False, n=6)), w, .55))
    spine = [sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 2.0, 1.0) for x, y in knobs]
    blade = sliver(np.array(spline([(80, 37), (84, 48), (88, 60)], closed=False, n=5)), 3.6, .5)
    cuts = posed_g(pose, U(*ribs, *spine, blade))
    crest = sliver(np.array(spline([(hip[0] - 18, hip[1] - 10), (hip[0] - 6, hip[1] - 16), (hip[0] + 8, hip[1] - 12), (hip[0] + 14, hip[1] + 2)], closed=False, n=6)), 3.6, .5)
    crest = affinity.rotate(crest, thigh_ang - 60, origin=hip)
    sinews = U(sliver(np.array([hk[0], hk[1]]), 2.2, .6), sliver(np.array([fk[0], fk[1]]), 2.0, .6))
    rings = U(*[gouge(tail_pts[j], (tail_pts[j][0] + 1.5, tail_pts[j][1] + 6.0), 1.3 - .1 * j) for j in range(1, 5)])
    H, _ = head_on(pose, kin, carry)
    head_ink = U(*[g for r, g in H if r == 'k'])
    whole = U(ink, head_ink)
    # the lit edge: inside the silhouette along the back, the croup and the crown of the
    # head, broken into runs, never round the belly or the feet
    smooth = U(torso, thigh, neck_m).buffer(1.2).buffer(-1.2)
    lit = lit_rim(smooth, LIGHT, 3.0, 560 + k + 7 * kin, .35, run=(18, 46), gap=(6, 16))
    light = U(cuts, crest, sinews, lit).intersection(ink.buffer(-.6)).difference(head_ink.buffer(.4))
    rings = rings.intersection(tail.buffer(-.2))
    out = [('k', flat(ink)), ('b', flat(light)), ('b', flat(rings))]
    out += [(r, flat(g)) for r, g in H]
    return out


for _kin in range(2):
    for _k in range(len(POSES)):
        def _mk(k=_k, kin=_kin):
            return runner(k, kin)
        _mk.__name__ = 'death_run%d_%d' % (_kin, _k)
        piece(RUN_BOX)(_mk)
for _k in range(len(POSES)):
    def _mc(k=_k):
        return runner(k, 0, True)
    _mc.__name__ = 'death_carry%d' % _k
    piece(RUN_BOX)(_mc)


# ------------------------------------------------------------------ the loose stone
def loose_stone(lit):
    """The stone knocked out of the crown, in the runners' units, so that it lies at the size
    the carrier holds it: held_stone's lump, rim and bone heart, upright; `lit` with the
    loading stone's star of bone glints round it, struck as it lands."""
    k = STONE_K
    st = affinity.rotate(affinity.scale(P_(*loading.STONE), k, k, origin=(0, 0)), -24, origin=(0, 0))
    heart = affinity.rotate(affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), k, k, origin=(0, 0)), -24, origin=(0, 0))
    out = [('k', st.buffer(6.0)), ('r', st), ('b', heart.intersection(st.buffer(-2.4)))]
    if lit:
        glints = loading.stone(1)[0][1]
        out.insert(0, ('b', affinity.scale(glints, k / loading.STONE_S * 1.15, k / loading.STONE_S * 1.15, origin=(0, 0))))
    return [(r, affinity.scale(g, HEAD_K, HEAD_K, origin=(0, 0))) for r, g in out]


@piece([-28, -28, 56, 56])
def death_stone():
    return loose_stone(False)


@piece([-28, -28, 56, 56])
def death_stone_lit():
    return loose_stone(True)


# ------------------------------------------------------------------ the Results' Colony mark
def stamp_path(name):
    """A layer path of the HUD's woodcut stamps (scripts/ui/woodcut.gd STAMPS)."""
    import re
    src = open(os.path.join(ROOT, 'scripts', 'ui', 'woodcut.gd'), encoding='utf-8').read()
    start = src.index('\t"%s": [' % name)
    body = src[start:src.index(']]],', start)]
    return re.findall(r'\["([^"]+)", (?:INK|BONE|RED)', body)


@piece([-4, -4, 62, 34])
def death_mark_colony():
    """The Colony at its height: the HUD's Colony rat (woodcut.gd "rat") turned to the
    black page as mark_toll turned the toll's skull: the rat in bone, facing on, its cuts
    knifed out of it in ink, its eye red."""
    reseed(601)
    body_d, cuts_d = stamp_path('rat')
    body = evenodd(body_d)
    cuts = evenodd(cuts_d)
    # the stamp faces left: turn it to run the way the scurry runs
    body = affinity.scale(body, -1, 1, origin=(27, 13))
    cuts = affinity.scale(cuts, -1, 1, origin=(27, 13))
    # the stamp's eye cut, red; the ear's hollow cut smaller so it is not a cartoon's
    eye = U(*[p for p in polys(cuts) if p.buffer(.6).contains(Point(45.5, 14.0))])
    ear = U(*[p for p in polys(cuts) if p.buffer(.6).contains(Point(40.5, 7.5))])
    cuts = cuts.difference(eye.buffer(.05)).difference(ear.buffer(.05))
    ear = affinity.scale(ear, .62, .7, origin=(41.0, 8.6))
    return [('b', body), ('k', U(cuts, ear).intersection(body.buffer(-.5))), ('r', eye)]


# ------------------------------------------------------------------ export
def build(name):
    box, f = ART[name]
    layers = f()
    return box, [(r, knife(g, .1, .14)) for r, g in layers]


def export():
    dest = os.path.join(ROOT, 'scripts', 'ui', 'menus', 'death_cuts.gd')
    L = ['## Generated by docs/work/menus/death/src/death.py: the death\'s scurry and the',
         '## Results\' Colony mark as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        x0, y0, x1, y1 = unary_union([g for _, g in layers if not g.is_empty]).bounds
        print(name, len(L[-1]), 'bounds %.0f %.0f %.0f %.0f' % (x0, y0, x1, y1))
    L.append('}')
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}


def sheet(out, names):
    from PIL import Image, ImageDraw
    names = names or list(ART)
    cells = []
    for n in names:
        box, layers = build(n)
        size = 520
        px = size / max(box[2], box[3])
        ss = 3
        for bg in [COL['k'], (200, 190, 168)]:
            im = Image.new('RGB', (size * ss, int(box[3] * px) * ss), bg)
            for role, g in layers:
                m = Image.new('L', im.size, 0)
                d = ImageDraw.Draw(m)
                for p in polys(g):
                    d.polygon([((x - box[0]) * px * ss, (y - box[1]) * px * ss) for x, y in p.exterior.coords], fill=255)
                    for h in p.interiors:
                        d.polygon([((x - box[0]) * px * ss, (y - box[1]) * px * ss) for x, y in h.coords], fill=0)
                im.paste(COL[role], (0, 0), m)
            cells.append(im.resize((size, int(box[3] * px)), Image.LANCZOS))
    cols = 4
    ch = max(c.height for c in cells)
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * 530, rows * (ch + 10)), (90, 80, 66))
    for i, c in enumerate(cells):
        im.paste(c, ((i % cols) * 530 + 5, (i // cols) * (ch + 10) + 5))
    im.save(out)


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
    else:
        export()
