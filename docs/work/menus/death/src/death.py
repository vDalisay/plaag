"""The Lead Rat's death and the Results (decisions 13 and 14 of
docs/plan/feel-and-telling.md; scripts/modes/endless/death_plate.gd and
scripts/ui/results_panel.gd), cut the way the Perk cards are cut: black masses with
fur gouged along every edge, teeth, claws, red only on blood, eyes, mouths and the stone.

Pieces:
  death_run{kin}_{k}   the horde: three kin (lean, heavy, old) in the four drawings of a
                       gallop (loading.py's joints), each snarling, its mouth open red
  death_carry{k}       kin 0 with its jaws shut on the Starstone
  death_rear{k}        a rat reared on its haunches to fight over the stone
  death_feed{k}        a rat at a carcass: bite, tug, chew
  death_maw{k}         the giant head that passes close to the camera, jaws gaping
  death_torn           the Lead Rat struck, flung and torn open (the blow prints it
                       turned round, bone on black)
  death_body{k}        the Lead Rat dead on his back, opened; k 1 a leg kicks
  death_gnawed         the same with the horde at him: ribs bare, flesh in tatters
  death_bones          his skeleton picked clean
  death_spat{k}        a spatter of blood, struck as a Results number lands
  death_stone(_lit)    the loose stone; death_mark_colony the Results' Colony mark

    python -B death.py                writes scripts/ui/menus/death_cuts.gd
    python -B death.py sheet out.png [names]   pieces on black and on grey
    python -B death.py look out.png px name... pieces at px pixels a unit, on grey

Units: the lean rat's own (lead.py; the ground at y = 120) for the horde, moved so that
the middle (52, 72) is at (0, 0). The Lead Rat's corpse is cut in the same units, larger
(the title's Rat King is the same animal). death_plate.gd scales all of them to the page.
A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry).
Roles: k ink, b bone, r red."""
import os, sys, math, random
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'menus', 'loading', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'picker', 'src'))
from shapely.geometry import Polygon, Point, LineString, MultiPolygon
from shapely.ops import unary_union
from shapely import affinity
from kit import *
import lead
import loading
import head as health
from loading import POSES, HIP, SHOULDER, ROOT_T, NECK, posed, posed_g, leg
from lead import knobbed, NECK_H
from title_cuts import sliver
from menus import evenodd

ART = {}


def piece(box):
    def wrap(f):
        ART[f.__name__] = (box, f)
        return f
    return wrap


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


MID = (52.0, 72.0)
RUN_BOX = [-190, -100, 330, 170]
# The stone in the carrier's teeth, against the Telling's held stone.
STONE_K = 1.7
HEAD_K = 0.33


def flat(g):
    """Geometry moved so that the runner's middle is at the origin."""
    return affinity.translate(g, -MID[0], -MID[1]) if not g.is_empty else g


def sl(pts, w, prof=.55, n=6):
    """A cut along a spline through pts, w at its fattest, tapering to nothing at both ends."""
    return sliver(np.array(spline(pts, closed=False, n=n)), w, prof)


# ------------------------------------------------------------------ the knife's helpers
def fur_edge(shape, keep, L=4.0, step=3.6, lean=0.8, seed=1, jitter=.5, out=True):
    """Tufts of fur cut along a silhouette's edge where keep(point, outward normal) holds:
    each a sharp triangle standing out of the edge, laid back by `lean` along the edge
    (the way the fur runs), lengths and spacing uneven. `out` False cuts them in instead
    (bites of black out of a bone edge)."""
    r = random.Random(seed)
    teeth = []
    for p in polys(shape):
        ring = p.exterior
        ccw = ring.is_ccw
        tot = ring.length
        s = r.uniform(0, step)
        while s < tot:
            st = step * (1 + r.uniform(-jitter, jitter))
            a = np.array(ring.interpolate(s).coords[0])
            b = np.array(ring.interpolate(min(tot, s + st * .9)).coords[0])
            t = b - a
            ln = np.linalg.norm(t)
            if ln < 1e-6:
                s += st
                continue
            t /= ln
            n = np.array([t[1], -t[0]]) if ccw else np.array([-t[1], t[0]])
            if keep(a, n):
                l = L * (1 + r.uniform(-jitter, jitter))
                m = (a + b) / 2
                tip = m + n * l + t * l * lean * (1 if out else -1)
                if out:
                    teeth.append(P_(tuple(a - n * .8), tuple(tip), tuple(b - n * .8)))
                else:
                    teeth.append(P_(tuple(a + n * .8), tuple(m - n * l + t * l * lean), tuple(b + n * .8)))
            s += st
    return U(*teeth) if teeth else Polygon()


def top_of(shape, n=160):
    """The shape's top edge as a function of x (its least y there)."""
    x0, y0, x1, y1 = shape.bounds
    xs = np.linspace(x0, x1, n)
    ys = []
    for x in xs:
        seg = LineString([(x, y0 - 1), (x, y1 + 1)]).intersection(shape)
        ys.append(seg.bounds[1] if not seg.is_empty else y1)
    ys = np.array(ys)
    return lambda x: float(np.interp(x, xs, ys))


def bot_of(shape, n=160):
    x0, y0, x1, y1 = shape.bounds
    xs = np.linspace(x0, x1, n)
    ys = []
    for x in xs:
        seg = LineString([(x, y0 - 1), (x, y1 + 1)]).intersection(shape)
        ys.append(seg.bounds[3] if not seg.is_empty else y0)
    ys = np.array(ys)
    return lambda x: float(np.interp(x, xs, ys))


def halo_of(ink, w, seed, breaks=7):
    """The cards' thin bone rim under a black figure, so it stands off the black: broken
    here and there by a nick, never an even ring all round."""
    hull = ink.buffer(.3).buffer(-.3)
    rim = hull.buffer(w, join_style=1)
    r = random.Random(seed)
    ring = U(*[LineString(p.exterior.coords) for p in polys(hull)])
    cuts = []
    for _ in range(breaks):
        p = ring.interpolate(r.uniform(0, ring.length))
        a = r.uniform(0, math.pi)
        l = w * r.uniform(2.5, 4.5)
        cuts.append(gouge((p.x - math.cos(a) * l, p.y - math.sin(a) * l), (p.x + math.cos(a) * l, p.y + math.sin(a) * l), w * 2.6))
    return rim.difference(U(*cuts).difference(hull)) if cuts else rim


def body_fur(body, flow, lit, spacing, length, w, seed, inset=1.4, bow=.5):
    """The cards' fur: rows of short gouges inside a mass, laid along `flow` (degrees),
    fat where `lit` is high and gone into the black where it is low."""
    return fur(body, flow, lit, spacing, length, w, inset, seed, bow)


# ------------------------------------------------------------------ the horde
# Three kin: the lean runner of the loading ring; a heavy one, deep in the belly, its
# neck thick, its haunch round; an old one, thin, its back ridged, its ear torn low, its
# teeth worn, scarred. Every one snarls as it runs, its jaw dropped and its mouth red.
KIN = [
    dict(girth=1.0, belly=0.0, hump=0.0, head=1.0, eye='eye_wild', ear='ear', whisk='whisk1', worn=None, scars=0, tail=1.0, gape=(30, 54, 66, 44)),
    dict(girth=1.1, belly=4.0, hump=4.0, head=1.08, eye='eye_narrow', ear='ear', whisk='whisk0', worn=None, scars=1, tail=.9, gape=(48, 62, 40, 58)),
    dict(girth=.9, belly=-4.0, hump=-2.0, head=.96, eye='eye_slit', ear='ear_low', whisk='whisk0', worn={'un': 3, 'lf': 2}, scars=3, tail=.7, gape=(62, 36, 52, 66)),
]


def torso_of(pose, kin):
    """The torso under the pose: the loading ring's lean back and belly, deepened for the
    heavy kin and drawn in for the old."""
    K = KIN[kin]
    back = spline([(96, 45), (87, 36), (77, 31 - K['hump'] * .5), (66, 35 - K['hump']), (55, 38 - K['hump']), (44, 33 - K['hump'] * 1.2), (32, 27 - K['hump']),
                   (20, 27 - K['hump'] * .6), (9, 33), (2, 43)], closed=False, n=8)
    back, knobs, _ = knobbed(back, 9, 2.6 if kin != 2 else 3.6, 86 + kin)
    b = K['belly']
    g = K['girth']
    under = [(1, 52), (2, 64), (10, 74 + b * .4), (22, 80 + b * .7), (34, 78 + b), (44, 72 + b * 1.2), (54, 80 + b * 1.2), (66, 90 + b), (82, 96 + b * .6), (96, 94 + b * .3), (105, 82), (104, 66)]
    under = [(x, 60 + (y - 60) * g) for x, y in under]
    under = spline(under, closed=False, n=8)
    return posed_g(pose, poly(back + under)), knobs


def runner(k, kin=0, carry=False, gape=None, pose=None, tongue='tongue_up', seed=0):
    """Drawing k of the gallop of kin `kin`; with the stone shut in its teeth when `carry`.
    Returns the layers, rim first."""
    pose = POSES[k] if pose is None else pose
    K = KIN[kin]
    reseed(500 + 10 * kin + k + (40 if carry else 0) + seed)
    rr = random.Random(510 + 10 * kin + k + seed)
    torso, knobs = torso_of(pose, kin)
    hip = posed(pose, *HIP)
    sho = posed(pose, *SHOULDER)
    root = posed(pose, *ROOT_T)
    neck = posed(pose, *NECK)
    g = K['girth']
    # the heavy kin's legs are longer by as much as its belly hangs lower, so its feet
    # still come out from under it
    drop = max(0.0, K['belly']) * .8
    hk = [(hip[0] + j[0] - HIP[0], hip[1] + j[1] - HIP[1] + drop * (i + 1) / 3) for i, j in enumerate(pose['hind'])]
    fk = [(sho[0] + j[0] - SHOULDER[0], sho[1] + j[1] - SHOULDER[1] + drop * (i + 1) / 3) for i, j in enumerate(pose['fore'])]
    hk2 = [(hip[0] + j[0] - HIP[0] + 3, hip[1] + j[1] - HIP[1] - 2 + drop * (i + 1) / 3) for i, j in enumerate(pose['far_hind'])]
    fk2 = [(sho[0] + j[0] - SHOULDER[0] - 3, sho[1] + j[1] - SHOULDER[1] - 2 + drop * (i + 1) / 3) for i, j in enumerate(pose['far_fore'])]
    if 'ground' in pose:
        # paws on the ground: each standing leg bent down or up by as much as the pose's
        # pitch lifted its root, its last joint set on the ground line
        G = pose['ground']
        def plant(ks, far=0.0):
            dy = G + far - ks[-1][1]
            return [(x, y + dy * (i + 1) / len(ks)) for i, (x, y) in enumerate(ks)]
        hk, hk2 = plant(hk), plant(hk2, -2.0)
        if not pose.get('rear'):
            fk, fk2 = plant(fk), plant(fk2, -2.0)
    hind, _ = leg(hip, hk, [13 * g, 9.6, 6.0, 4.4], 520 + k)
    fore, _ = leg(sho, fk, [13 * g, 8.6, 5.6, 4.0], 530 + k)
    hind2, _ = leg((hip[0] + 4, hip[1] - 2), hk2, [10 * g, 7.4, 5.0, 3.8], 540 + k)
    fore2, _ = leg((sho[0] - 2, sho[1] - 2), fk2, [10 * g, 7.0, 4.8, 3.6], 550 + k)
    knee = hk[0]
    d = np.array(knee) - np.array(hip)
    thigh_ang = math.degrees(math.atan2(d[1], d[0]))
    thigh = ell(hip[0] + d[0] * .32, hip[1] + d[1] * .32 - 3, 22 * g, 15 * g, thigh_ang)
    upper_arm = ell(sho[0] + (fk[0][0] - sho[0]) * .3, sho[1] + (fk[0][1] - sho[1]) * .3, 12 * g, 9 * g,
                    math.degrees(math.atan2(fk[0][1] - sho[1], fk[0][0] - sho[0])))
    tail_pts = [root] + [(root[0] + (x - ROOT_T[0]) * (K['tail'] if i > 2 else 1.0), root[1] + y - ROOT_T[1]) for i, (x, y) in enumerate(pose['tail'])]
    if 'ground' in pose:
        # the tail lies along the ground once it reaches it
        tail_pts = [(x, min(y, pose['ground'] - 2.0)) for x, y in tail_pts]
    if K['tail'] < 1.0:
        tail_pts = tail_pts[:4]
    tail = taper(tail_pts, 7.0 * g, .6 if K['tail'] >= 1.0 else 3.2, n=8)
    nape = (neck[0] - 8, neck[1] - 5)
    throat = (neck[0] + 10, neck[1] + 6)
    neck_m = poly(spline([(neck[0] - 18, neck[1] + 15 * g), nape, (neck[0] + 2, neck[1] - 8), throat, (neck[0] + 12, neck[1] + 22 * g), (neck[0] - 2, neck[1] + 27 * g)]))
    legs = U(hind, fore, hind2, fore2)
    mass = U(torso, thigh, upper_arm, neck_m)
    # ---- the head on its neck: the health mark's snarl, the mouth open red
    spec = dict(open_=K['gape'][k] if gape is None else gape, nod=pose['head']['nod'], eye=K['eye'], ear=K['ear'], whisk=K['whisk'], scars=K['scars'],
                tongue=pose['head'].get('tongue', tongue) if 'ground' in pose else tongue)
    if K['worn']:
        spec['worn'] = K['worn']
    if carry:
        spec['open_'] = 22.0 + 3.0 * (pose['head']['open_'] - 4.0) / 8.0
        spec['tongue'] = 'tongue_flat'
    H, _ = health.pose_layers(**spec)
    if carry:
        H = H + held_stone(spec)
    hk_ = HEAD_K * K['head']
    ang = pose['tilt'] + pose['pitch'] - (6 if not carry else 0)
    to = lambda gg: affinity.rotate(affinity.translate(affinity.scale(gg, hk_, hk_, origin=NECK_H), neck[0] - NECK_H[0], neck[1] - NECK_H[1]), ang, origin=neck)
    H = [(r, to(gg)) for r, gg in H if not gg.is_empty]
    head_ink = U(*[gg for r, gg in H if r == 'k'])
    head_all = U(*[gg for r, gg in H])
    # ---- the fur along the edges: hackles up the nape and the back, shag on the belly,
    # tufts at the haunch; the far legs and the tail are bare
    body = mass.buffer(.6).buffer(-.6)
    cx = (body.bounds[0] + body.bounds[2]) / 2
    back_fur = fur_edge(body, lambda p, n: n[1] < -.35 and p[0] > root[0] + 4, L=5.6 * (1.15 if kin == 1 else 1.0), step=4.2, lean=-.9, seed=560 + k + 7 * kin)
    belly_fur = fur_edge(body, lambda p, n: n[1] > .45 and sho[0] - 6 > p[0] > hip[0] - 4, L=4.4, step=4.6, lean=-.6, seed=570 + k + 7 * kin)
    leg_fur = U(fur_edge(thigh.buffer(.2), lambda p, n: n[0] < -.3 and n[1] > -.2, L=3.6, step=4.0, lean=.5, seed=575 + k),
                fur_edge(upper_arm.buffer(.2), lambda p, n: n[0] < -.2, L=3.0, step=4.0, lean=.5, seed=576 + k))
    ink = U(body, back_fur, belly_fur, leg_fur, legs, tail)
    # ---- the cuts: rows of fur laid back along the body, fat along the lit back and dying
    # into the black of the belly; a sweep round the haunch; the blade; sinews; the tail's rings
    top = top_of(body)
    bot = bot_of(body)

    wave = random.Random(585 + k + 7 * kin)
    ph = wave.uniform(0, 6.3)

    def lit(x, y):
        t, b_ = top(x), bot(x)
        depth = max(6.0, b_ - t)
        # the lit band along the back swells and thins along the body, so the rows stop
        reach = .40 + .12 * math.sin(x * .09 + ph) + .06 * math.sin(x * .23 + ph * 2)
        v = 1.0 - (y - t) / (depth * reach)
        return clip(v) ** .8

    def flow(x, y):
        # back along the body, following the line of the back
        dx = 3.0
        slope = math.degrees(math.atan2(top(x + dx) - top(x - dx), 2 * dx))
        return 180 + slope + 10 + 14 * clip((y - top(x)) / 20)
    cuts = body_fur(body.difference(neck_m.buffer(-2)), flow, lit, 4.6, 8.4, 1.8, 580 + k + 7 * kin)
    # the haunch: one swept crest over it, and a second shorter under
    crest = sliver(np.array(spline([(hip[0] - 18, hip[1] - 10), (hip[0] - 6, hip[1] - 16), (hip[0] + 8, hip[1] - 12), (hip[0] + 14, hip[1] + 2)], closed=False, n=6)), 3.4, .5)
    crest = U(crest, sliver(np.array(spline([(hip[0] - 10, hip[1] + 2), (hip[0] - 2, hip[1] - 4), (hip[0] + 8, hip[1] + 2)], closed=False, n=5)), 2.2, .5))
    crest = affinity.rotate(crest, thigh_ang - 60, origin=hip)
    haunch = thigh.buffer(-2.5)
    hfur = Polygon()
    blade = sl([posed(pose, 80, 37), posed(pose, 84, 48), posed(pose, 87, 60)], 3.0)
    sinews = U(sliver(np.array([hk[0], hk[1]]), 2.0, .6), sliver(np.array([fk[0], fk[1]]), 1.8, .6))
    spine = U(*[sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 1.8, 1.0) for x, y in [posed(pose, *kn) for kn in knobs]]) if kin == 2 else Polygon()
    scars = U(sl([posed(pose, 60, 46), posed(pose, 52, 56), posed(pose, 46, 68)], 2.2), sl([posed(pose, 70, 50), posed(pose, 64, 58)], 1.6)) if kin == 2 else Polygon()
    rings = U(*[gouge(tail_pts[j], (tail_pts[j][0] + 1.5, tail_pts[j][1] + 6.0), 1.3 - .1 * j) for j in range(1, min(5, len(tail_pts)))])
    light = U(cuts.difference(crest.buffer(1.4)), crest, blade, sinews, spine, scars).intersection(body.buffer(-.7)).difference(head_all.buffer(.6))
    leg_l = U(limb_light([hip] + hk, [13 * g, 9.6, 6.0, 4.4], 590 + k + 7 * kin).intersection(hind.buffer(-.8)),
              limb_light([sho] + fk, [13 * g, 8.6, 5.6, 4.0], 595 + k + 7 * kin).intersection(fore.buffer(-.8))).difference(body.buffer(.8))
    light = U(light, rings.intersection(tail.buffer(-.4)), leg_l.difference(head_all.buffer(.6)))
    whole = U(ink, head_all)
    # one black mass: the neck run up under the head so no light shows between them
    fill = U(ink, head_ink).buffer(2.0).buffer(-2.0)
    out = [('b', flat(halo_of(whole, 1.25, 600 + k + 7 * kin))), ('k', flat(U(ink, fill))), ('b', flat(light))]
    out += [(r, flat(gg)) for r, gg in H]
    return out


def held_stone(spec):
    """The Starstone held between the incisors (the health head's units), cut as the
    loading ring cut it: a lump of red, a black rim, a bone heart along its upper face."""
    nod = spec.get('nod', 0.0)
    skull = lambda g: health.hinge(g, health.NOD_PIVOT, nod) if nod else g
    lo = skull(health.hinge(Point(173, 109), health.HINGE, spec.get('open_', 52.0)))
    up = skull(Point(201, 112))
    c = ((up.x + lo.x) / 2 + 9, (up.y + lo.y) / 2 + 3)
    k = STONE_K
    st = affinity.rotate(affinity.scale(P_(*loading.STONE), k, k, origin=(0, 0)), -24, origin=(0, 0))
    heart = affinity.rotate(affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), k, k, origin=(0, 0)), -24, origin=(0, 0))
    st = affinity.translate(st, *c)
    heart = affinity.translate(heart, *c)
    return [('k', st.buffer(6.0)), ('r', st), ('b', heart.intersection(st.buffer(-2.4)))]


for _kin in range(3):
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
# The great one near the glass: the heavy kin's gallop with its jaw thrown wide, shown so
# big that only its head and shoulders pass across the screen.
for _k, _g in enumerate((76.0, 60.0, 82.0)):
    def _mm(k=_k + 1, g=_g):
        return runner(k, 1, gape=g, seed=90)
    _mm.__name__ = 'death_maw%d' % _k
    piece(RUN_BOX)(_mm)


# A feeder stands over its meat, four paws on the ground, its back hunched, its head down
# in the bones: it bites, tugs back with the meat in its teeth, chews, bites again.
GROUND = 104.0


def stand(**kw):
    p = dict(stretch=1.0, arch=.55, lift=-7.0, pitch=16.0, ground=GROUND,
             hind=[(42, 80), (26, 94), (46, 104)], far_hind=[(48, 80), (33, 94), (53, 104)],
             fore=[(82, 80), (90, 94), (102, 104)], far_fore=[(88, 80), (97, 94), (109, 104)],
             tail=[(-10, 62), (-20, 84), (-36, 104), (-60, 118), (-90, 124), (-120, 122)],
             head=dict(open_=40.0, nod=8.0, tongue='tongue_up'), tilt=44.0)
    for k_, v in kw.items():
        if k_ == 'head':
            p['head'] = dict(p['head'], **v)
        else:
            p[k_] = v
    return p


FEED = [stand(pitch=19.0, tilt=52.0, head=dict(open_=60.0)),
        stand(pitch=6.0, tilt=24.0, stretch=.96, arch=.4, head=dict(open_=20.0, tongue='tongue_flat'),
              fore=[(80, 80), (84, 94), (96, 104)], far_fore=[(86, 80), (91, 94), (103, 104)]),
        stand(pitch=13.0, tilt=38.0, head=dict(open_=36.0)),
        stand(pitch=21.0, tilt=58.0, arch=.7, head=dict(open_=70.0),
              hind=[(44, 80), (30, 94), (50, 104)], fore=[(84, 80), (94, 94), (106, 104)])]
FEED_KIN = (2, 1)
for _i, _kin in enumerate(FEED_KIN):
    for _k, _p in enumerate(FEED):
        def _mf(k=_k, kin=_kin, p=_p, i=_i):
            return runner(k, kin, gape=p['head']['open_'], pose=p, seed=60 + 7 * i)
        _mf.__name__ = 'death_feed%d_%d' % (_i, _k)
        piece(RUN_BOX)(_mf)


# A fighter reared on its hind legs over the stone: its forepaws up, its claws out, its
# jaw wide; it slashes down; it is thrown back.
REAR_BOX = [-170, -150, 330, 220]
REAR = [stand(pitch=-50.0, tilt=34.0, arch=.3, stretch=1.04, rear=True, hind=[(40, 74), (22, 84), (42, 88)], far_hind=[(46, 74), (30, 84), (50, 88)],
              fore=[(100, 84), (118, 86), (134, 76)], far_fore=[(96, 82), (112, 80), (126, 70)],
              tail=[(-14, 58), (-36, 62), (-60, 64), (-84, 62), (-104, 58)], head=dict(open_=72.0, tongue='tongue_up')),
        stand(pitch=-40.0, tilt=36.0, arch=.35, stretch=1.06, rear=True, hind=[(40, 76), (24, 86), (44, 90)], far_hind=[(46, 76), (32, 86), (52, 90)],
              fore=[(104, 86), (124, 96), (132, 112)], far_fore=[(100, 84), (118, 90), (128, 104)],
              tail=[(-14, 58), (-38, 60), (-62, 66), (-86, 66), (-108, 62)], head=dict(open_=80.0, tongue='tongue_up')),
        stand(pitch=-58.0, tilt=22.0, arch=.2, stretch=1.02, rear=True, hind=[(38, 74), (20, 82), (40, 86)], far_hind=[(44, 74), (28, 82), (48, 86)],
              fore=[(98, 82), (114, 74), (124, 60)], far_fore=[(94, 80), (106, 70), (112, 56)],
              tail=[(-14, 58), (-34, 64), (-58, 66), (-80, 60), (-100, 52)], head=dict(open_=58.0, tongue='tongue_up'))]
for _k, _p in enumerate(REAR):
    def _mr(k=_k, p=_p):
        return runner(k, k % 3, gape=p['head']['open_'], pose=p, seed=70)
    _mr.__name__ = 'death_rear%d' % _k
    piece(REAR_BOX)(_mr)


def spatter(seed, ang, spread, reach, n_t=6, blob=20.0):
    """Blood thrown by the blow (effects.md): one lump where it hit, tongues flung out of it
    in the direction of the throw, each running thin and ending in a round drop, a few loose
    drops beyond. Flat red, no rim."""
    rr = random.Random(seed)
    pts = []
    for i in range(36):
        a = i / 36 * math.tau
        pts.append((math.cos(a) * blob * 1.5 * (1 + rr.uniform(-.14, .14)), math.sin(a) * blob * .7 * (1 + rr.uniform(-.18, .18))))
    # the lump where it hit, stretched along the throw
    parts = [affinity.translate(affinity.rotate(poly(spline(pts, n=3)), ang, origin=(0, 0)), math.cos(math.radians(ang)) * blob * .5, math.sin(math.radians(ang)) * blob * .5)]
    # the loose drops flung on past the tongues, thinning out
    for _ in range(rr.randint(7, 11)):
        a = math.radians(ang + rr.uniform(-spread * 1.3, spread * 1.3))
        d_ = reach * rr.uniform(.6, 1.25)
        r_ = rr.uniform(1.4, 4.2) * (1.3 - d_ / reach * .5)
        parts.append(ell(math.cos(a) * d_, math.sin(a) * d_, r_ * 1.3, r_, math.degrees(a)))
    for j in range(n_t):
        a = math.radians(ang + rr.uniform(-spread, spread))
        L = reach * rr.uniform(.35, 1.0)
        w = rr.uniform(9.0, 17.0) * (1.25 - L / reach * .45)
        bend = rr.uniform(-.25, .25)
        line = [(math.cos(a + bend * t * t) * L * t, math.sin(a + bend * t * t) * L * t) for t in np.linspace(0, 1, 7)]
        parts.append(taper(line, w * 1.5, w * .3, n=6))
        end = line[-1]
        parts.append(ell(end[0], end[1], w * .42 + 1.2, w * .36 + 1.0, math.degrees(a)))
        for _ in range(rr.randint(1, 3)):
            t = rr.uniform(1.1, 1.5)
            r_ = rr.uniform(1.2, 3.4)
            parts.append(ell(math.cos(a) * L * t + rr.uniform(-4, 4), math.sin(a) * L * t + rr.uniform(-4, 4), r_, r_ * .85))
    out = U(*parts).buffer(.6).buffer(-.6)
    # centred on its box, the throw along its axis
    x0, y0, x1, y1 = out.bounds
    return [('r', affinity.translate(out, -(x0 + x1) / 2, -(y0 + y1) / 2))]


for _k, (_a, _s, _r) in enumerate([(-10, 26, 112), (200, 22, 104), (75, 30, 96)]):
    def _ms(k=_k, a=_a, s=_s, r=_r):
        return spatter(880 + k, a, s, r)
    _ms.__name__ = 'death_spat%d' % _k
    piece([-84, -80, 168, 160])(_ms)


def eyes(open_, seed):
    """A pair of eyes opening in the dark: a black furred brow over them, its fur lit along
    the top, the eyes red almonds with a black slit, a bone lid cut over each."""
    rr = random.Random(seed)
    brow = poly(spline([(-34, 6), (-30, -8), (-14, -16), (0, -14), (14, -16), (30, -8), (34, 6), (20, 14), (0, 10), (-20, 14)], n=6))
    ink = U(brow, fur_edge(brow, lambda p, n: n[1] < .2, L=6.0, step=3.6, lean=rr.uniform(-.5, .5), seed=seed, jitter=.8))
    out = [('k', ink)]
    lids, reds, slits = [], [], []
    for sx in (-1, 1):
        cx, cy = sx * 14 + rr.uniform(-1, 1), -1 + rr.uniform(-1, 1)
        h = 6.5 * open_ + .8
        eye = Point(cx, cy - 10 + h).buffer(12).intersection(Point(cx, cy + 10 - h).buffer(12)) if open_ < 1 else ell(cx, cy, 10.5, 6.4, sx * -12)
        eye = affinity.rotate(eye, sx * -12, origin=(cx, cy))
        reds.append(eye)
        slits.append(ell(cx + sx * .8, cy, 1.4, max(.6, h * .8)))
        lids.append(sliver(np.array([(cx - sx * 10, cy - h - 1), (cx, cy - h - 3.4), (cx + sx * 10, cy - h - 1.4)]), 2.4, .6))
    fur_ = body_fur(brow, lambda x, y: 180 + x * .8, lambda x, y: clip(1 - (y + 14) / 9), 3.4, 6.0, 1.5, seed + 1)
    out.append(('b', U(fur_.difference(U(*reds).buffer(3)), *lids).intersection(brow.buffer(-.6))))
    out.append(('r', U(*reds)))
    out.append(('k', U(*slits).intersection(U(*reds))))
    return out


for _k, _o in enumerate((.12, .5, 1.0)):
    def _me(o=_o, k=_k):
        return eyes(o, 890 + k)
    _me.__name__ = 'death_eyes%d' % _k
    piece([-48, -36, 96, 62])(_me)


# ------------------------------------------------------------------ the Lead Rat dead
# The Lead Rat is the title's lean Rat King. Struck, he is flung open; he comes down on
# his back, legs crooked up, his own HUD head (the health mark's last drawing: the eye
# put out, the jaw dropped, the tongue out) lolled at the end of his neck; the horde tears
# into him; and what it leaves is his bones. Cut on his back, head to the right, the
# ground at y = 0 under his spine. Light from above: the lit side is his belly, now up.
CORPSE_BOX = [-150, -150, 345, 200]
C_HEAD_K = 0.27


def long_bone(a, b, w, knob=1.0, bow=0.0):
    """A long bone from a to b: a shaft narrow in the middle, swelling to a knuckle of
    two lobes at each end."""
    a, b = np.array(a, float), np.array(b, float)
    d = b - a
    L = np.linalg.norm(d)
    u = d / max(1e-6, L)
    n = np.array([-u[1], u[0]])
    pts = []
    for t in np.linspace(0, 1, 12):
        c = a + d * t + n * math.sin(math.pi * t) * bow
        half = w * .5 * (0.62 + 0.38 * (abs(t - .5) * 2) ** 2.4)
        pts.append((c, half))
    top = [tuple(c + n * h) for c, h in pts]
    low = [tuple(c - n * h) for c, h in pts[::-1]]
    shaft = poly(top + low)
    ends = []
    for p, s in [(a, -1), (b, 1)]:
        ends.append(ell(*(p + n * w * .28 + u * s * w * .1), w * .42 * knob, w * .36 * knob))
        ends.append(ell(*(p - n * w * .26 + u * s * w * .16), w * .38 * knob, w * .34 * knob))
    return U(shaft, *ends)


def boned(shapes, rim, seed, shade=(0.0, 1.0), holes=None):
    """Bones as the cards cut a light object on any ground: a black contour, the bone,
    shading cut into its underside in short ink strokes, and black holes (sockets)."""
    g = U(*shapes) if isinstance(shapes, (list, tuple)) else shapes
    r = random.Random(seed)
    cuts = []
    for p in polys(g):
        x0, y0, x1, y1 = p.bounds
        # a few ink strokes along the shadowed (lower) side of each bone
        inner = p.buffer(-rim * .4)
        if inner.is_empty:
            continue
        low = p.buffer(-rim * .2).difference(affinity.translate(p, shade[0] * rim * 1.6, -shade[1] * rim * 1.6))
        if not low.is_empty:
            cuts.append(low)
    out = [('k', g.buffer(rim, join_style=1)), ('b', g)]
    if cuts:
        out.append(('k', U(*cuts).intersection(g)))
    if holes is not None and not holes.is_empty:
        out.append(('k', holes))
    return out


def paw(at, ang, s, curl, seed, toes=4):
    """A rat's paw at `at`, pointing `ang` radians: a palm and toes that bend `curl` degrees
    (a dead paw curls them in), each ending in a hooked claw."""
    r = random.Random(seed)
    at = np.array(at, float)
    u = np.array([math.cos(ang), math.sin(ang)])
    n = np.array([-u[1], u[0]])
    palm = ell(*(at + u * 2.0 * s), 4.6 * s, 3.2 * s, math.degrees(ang))
    out = [palm]
    for j in range(toes):
        o = (j - (toes - 1) / 2) / ((toes - 1) / 2)
        a0 = ang + o * .5
        base = at + u * 4.4 * s + n * o * 2.6 * s
        L1 = (4.6 + 1.4 * (1 - abs(o))) * s * r.uniform(.9, 1.1)
        p1 = base + np.array([math.cos(a0), math.sin(a0)]) * L1
        a1 = a0 + math.radians(curl) * r.uniform(.8, 1.2)
        p2 = p1 + np.array([math.cos(a1), math.sin(a1)]) * L1 * .8
        a2 = a1 + math.radians(curl) * .6
        p3 = p2 + np.array([math.cos(a2), math.sin(a2)]) * L1 * .55
        out.append(taper([tuple(base), tuple(p1), tuple(p2)], 2.4 * s, 1.5 * s, n=4))
        out.append(taper([tuple(p2), tuple(p3)], 1.4 * s, .15, n=3))
    return U(*out)


def toe_bones(hock, toe, spread, s, curl, seed):
    """The bones of one toe from the hock: a long metatarsal, then three phalanges that
    curl `curl` degrees each way, the last a hooked claw."""
    r = random.Random(seed)
    a = np.array(hock, float)
    d = np.array(toe, float) - a
    ang = math.atan2(d[1], d[0])
    n = np.array([-math.sin(ang), math.cos(ang)])
    root = a + n * spread * .4
    end = np.array(toe, float) + n * spread
    out = [long_bone(tuple(root), tuple(end), 2.6 * s, .9)]
    p = end
    L = 4.6 * s * r.uniform(.85, 1.1)
    for j in range(3):
        ang += math.radians(curl) * (.4 + .3 * j)
        q = p + np.array([math.cos(ang), math.sin(ang)]) * L
        out.append(long_bone(tuple(p), tuple(q), (2.2 - .5 * j) * s, .9) if j < 2 else taper([tuple(p), tuple(q)], 1.8 * s, .2, n=3))
        p = q
        L *= .78
    return U(*out)


def limb(pts, widths, seed, curl=40.0, paw_s=1.2):
    """A leg through its joints [top, knee, hock, toe]: the thigh's or the arm's muscle
    swelling out of the body, each stroke tapering, the joints knuckled, a paw at the end."""
    pts = [np.array(p, float) for p in pts]
    segs = []
    for i in range(len(pts) - 1):
        segs.append(taper([tuple(pts[i]), tuple(pts[i + 1])], widths[i], widths[i + 1], n=4))
        if 0 < i:
            segs.append(ell(*pts[i], widths[i] * .58, widths[i] * .5))
    a_, b_ = pts[0], pts[1]
    m_ = a_ + (b_ - a_) * .36
    muscle = ell(m_[0], m_[1], np.linalg.norm(b_ - a_) * .52, widths[0] * .82, math.degrees(math.atan2(*(b_ - a_)[::-1])))
    d = pts[-1] - pts[-2]
    p = paw(tuple(pts[-1] - d / np.linalg.norm(d) * 2.0), math.atan2(d[1], d[0]), paw_s, curl, seed)
    return U(muscle, *segs, p)


def limb_light(pts, widths, seed):
    """The knife's light on a limb: slivers down each bone of it on the side the light
    comes from, longest on the thigh, uneven, stopped short of the joints; a few short fur
    cuts across the top of the thigh. Clip it to the limb yourself."""
    rr = random.Random(seed)
    pts = [np.array(p, float) for p in pts]
    cuts = []
    for i in range(len(pts) - 1):
        a_, b_ = pts[i], pts[i + 1]
        d = b_ - a_
        L = np.linalg.norm(d)
        if L < 4:
            continue
        u = d / L
        n_ = np.array([-u[1], u[0]])
        if n_[1] > .15 or (abs(n_[1]) <= .15 and n_[0] > 0):
            n_ = -n_
        w = widths[i]
        for k in range(3 if i == 0 else 2 if i == 1 else 1):
            t0 = rr.uniform(.08, .3) + k * .12
            t1 = min(.92, t0 + rr.uniform(.3, .62))
            off = w * (.3 - k * .14) + rr.uniform(-.4, .4)
            mid = (t0 + t1) / 2 + rr.uniform(-.05, .05)
            line = [a_ + d * t0 + n_ * off * .7, a_ + d * mid + n_ * (off + w * .06), a_ + d * t1 + n_ * off * .5]
            cuts.append(sliver(np.array(line), max(1.2, w * (.24 - k * .06)), .5))
    # the fur down the limb, as the cards lay it: rows of gouges following each bone toward
    # the paw, fat along the lit edge and gone into the black past the middle
    segs = [(pts[i], pts[i + 1], widths[i], widths[i + 1]) for i in range(len(pts) - 1) if np.linalg.norm(pts[i + 1] - pts[i]) > 3]

    def near(x, y):
        q = np.array([x, y])
        best = None
        for a_, b_, w0, w1 in segs:
            d = b_ - a_
            t = clip(float(np.dot(q - a_, d) / np.dot(d, d)))
            dist = np.linalg.norm(q - (a_ + d * t))
            if best is None or dist < best[0]:
                u = d / np.linalg.norm(d)
                n_ = np.array([-u[1], u[0]])
                if n_[1] > .15 or (abs(n_[1]) <= .15 and n_[0] > 0):
                    n_ = -n_
                best = (dist, u, float(np.dot(q - (a_ + d * t), n_)), (w0 + (w1 - w0) * t) * .5)
        return best

    def flow(x, y):
        _, u, s, hw = near(x, y)
        return math.degrees(math.atan2(u[1], u[0])) - 14 * clip(s / max(hw, 1), -1, 1)

    def lit(x, y):
        _, u, s, hw = near(x, y)
        return clip((s / max(hw, 1) + .15) / .95) ** .9
    shape = U(*[taper([tuple(a_), tuple(b_)], w0, w1, n=3) for a_, b_, w0, w1 in segs])
    fur_ = body_fur(shape, flow, lit, 3.3, 5.8, 1.5, seed + 50, inset=1.0)
    return U(*cuts, fur_)


def blood_pool(cx, cy, rx, ry, seed, drops=(), n=48):
    """A pool of blood lying flat (effects.md): one mass with round heads and narrow bays
    bitten out of its rim, off-centre, with drops thrown off it."""
    r = random.Random(seed)
    ph = [r.uniform(0, 6.3) for _ in range(4)]
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        rad = 1 + .13 * math.sin(3 * a + ph[0]) + .09 * math.sin(5 * a + ph[1]) + .05 * math.sin(9 * a + ph[2]) + .04 * math.sin(13 * a + ph[3])
        pts.append((cx + math.cos(a) * rx * rad, cy + math.sin(a) * ry * rad))
    g = poly(spline(pts, n=3))
    bays = []
    for j in range(4):
        a = r.uniform(0, 2 * math.pi)
        bays.append(ell(cx + math.cos(a) * rx * 1.02, cy + math.sin(a) * ry * 1.02, rx * r.uniform(.06, .11), ry * r.uniform(.25, .4)))
    g = g.difference(U(*bays))
    for x, y, s in drops:
        g = g.union(ell(x, y, s, s * .5))
    return g


def dead_head(gape=62.0, k=C_HEAD_K, at=(112.0, -16.0), turn=168.0, flip=True):
    """The Lead Rat's own mark in its last drawing, lolled at the end of his neck:
    upside down (`flip`) as he lies on his back, its jaw dropped open upward."""
    H, _ = health.pose_layers(open_=gape, eye='eye_dead', tongue='tongue_loll', last=True, worn={'un': 2})
    out = []
    for r, g in H:
        if g.is_empty:
            continue
        if flip:
            g = affinity.scale(g, 1, -1, origin=NECK_H)
        g = affinity.scale(g, k, k, origin=NECK_H)
        g = affinity.translate(g, at[0] - NECK_H[0], at[1] - NECK_H[1])
        g = affinity.rotate(g, turn, origin=at)
        out.append((r, g))
    return out


# legs: [hip or shoulder, knee or elbow, hock or wrist, toe], near pair first
LEGS = {
    'curl': [[(14, -32), (30, -66), (14, -84), (2, -82)], [(24, -40), (42, -72), (34, -94), (24, -98)],
             [(96, -34), (110, -60), (102, -78), (92, -82)], [(86, -40), (94, -70), (84, -88), (76, -90)]],
    'kick': [[(14, -32), (8, -70), (-12, -88), (-26, -90)], [(24, -40), (42, -72), (34, -94), (24, -98)],
             [(96, -34), (110, -60), (102, -78), (92, -82)], [(86, -40), (98, -66), (90, -86), (80, -90)]],
    'flung': [[(14, -32), (-2, -56), (-22, -60), (-36, -52)], [(24, -40), (20, -70), (6, -88), (-4, -94)],
              [(96, -34), (118, -48), (132, -40), (144, -46)], [(86, -40), (98, -68), (112, -78), (124, -74)]],
}
TAILS = {
    'limp': [(-2, -10), (-20, -4), (-44, -2), (-70, -6), (-94, -3), (-114, -7), (-126, -14), (-128, -22)],
    'whip': [(-2, -12), (-22, -18), (-42, -19), (-58, -10), (-74, -3), (-92, -7), (-108, -17), (-118, -26)],
}


def tear(cx, cy, rx, ry, seed, bays=2, n=56):
    """A wound torn in a body: a lumpy mouth, never an oval; wider where it ripped, with
    a bay or two bitten into its lip and a tongue of skin hanging into it."""
    rr = random.Random(seed)
    ph = [rr.uniform(0, 6.3) for _ in range(4)]
    bay_at = [rr.uniform(0, 6.3) for _ in range(bays)]
    pts = []
    for i in range(n):
        a = i / n * math.tau
        r = 1 + .13 * math.sin(3 * a + ph[0]) + .07 * math.sin(5 * a + ph[1]) + .05 * math.sin(9 * a + ph[2]) + rr.uniform(-.04, .04)
        for b in bay_at:
            dd = (a - b + math.pi) % math.tau - math.pi
            r -= .28 * math.exp(-(dd / .16) ** 2)
        sk = 1 + .18 * math.cos(a + ph[3])
        pts.append((cx + math.cos(a) * rx * r * sk, cy + math.sin(a) * ry * r))
    return poly(spline(pts, n=2))


def corpse(state):
    """The Lead Rat's body: 'torn' flung open in the air, 'body0' on his back, 'body1' the
    same as a hind leg kicks, 'gnawed' with the horde at him. Returns the layers."""
    torn = state == 'torn'
    gnawed = state == 'gnawed'
    legs = LEGS['flung' if torn else 'kick' if state == 'body1' else 'curl']
    reseed(700 + len(state))
    rr = random.Random(701)
    back = [(-2, -6), (10, -2), (30, 0), (55, 1), (80, 0), (98, -3), (110, -9)]
    belly = [(116, -24), (104, -36), (88, -45), (70, -50), (54, -52), (38, -49), (24, -46), (12, -40), (2, -30), (-5, -18)]
    torso = poly(spline(back + belly, n=8))
    haunch = ell(15, -30, 19, 15, -30)
    shoulder = ell(98, -30, 15, 12, 20)
    neck = poly(spline([(104, -6), (112, -10), (122, -18), (124, -30), (114, -36), (104, -32)], n=6))
    body = U(torso, haunch, shoulder, neck).buffer(.5).buffer(-.5)
    # the legs, crooked up and stiff, the paws curled; the near ones over the far
    leg_ink = []
    sinews = []
    bare = []
    for i, L_ in enumerate(legs):
        widths = [16, 10.5, 6.6, 4.8] if i in (0, 2) else [13, 8.6, 5.6, 4.2]
        if gnawed and i == 0:
            bare.append(L_)
            continue
        g = limb(L_, widths, 720 + i, curl=(-1 if i < 2 else 1) * (25 if torn else 70), paw_s=1.5 if i in (0, 2) else 1.25)
        leg_ink.append(g)
        sinews.append(limb_light(L_, widths, 725 + i).intersection(g.buffer(-.9)))
    tail_pts = TAILS['whip' if torn else 'limp']
    tail = taper(tail_pts, 7.4, .6, n=8)
    # the belly torn open: a ragged mouth in it, red inside, its skin edges cut into teeth
    if gnawed:
        gash = tear(61, -43, 44, 20, 711, bays=3)
    elif torn:
        gash = tear(62, -48, 33, 16, 712, bays=2)
    else:
        gash = tear(61, -47, 29, 12, 713, bays=2)
    # bites out of him where the horde has been: hollows in his outline, sawn
    bites = Polygon()
    if gnawed:
        bites = U(ell(8, -44, 13, 9, -20), ell(118, -30, 9, 7))
        body = body.difference(bites)
    ink_mass = U(body, tail, *leg_ink).difference(gash.buffer(.4) if gnawed else Polygon())
    # fur: tufts along the belly (now up) and over the haunch, shag where the skin tore
    fe = fur_edge(body.difference(gash.buffer(3)), lambda p, n: n[1] < -.3 and p[0] < 112, L=5.0, step=4.0, lean=-.7, seed=730)
    fe2 = fur_edge(haunch.buffer(.3), lambda p, n: n[0] < -.2, L=4.0, step=4.0, lean=.6, seed=731)
    rag = fur_edge(gash.buffer(2.6), lambda p, n: True, L=5.4, step=3.4, lean=.3, seed=732, jitter=.6)
    ink_mass = U(ink_mass, fe, fe2, rag.difference(gash.buffer(.2)))
    # the fur cut along him: lit along the belly and the haunch, dying into the black of
    # his flank and the ground under him
    top = top_of(body)
    bot = bot_of(body)

    def lit(x, y):
        t, b_ = top(x), bot(x)
        depth = max(6.0, b_ - t)
        return clip(1.0 - (y - t) / (depth * (.45 + .1 * math.sin(x * .11)))) ** .8

    def flow(x, y):
        dx = 3.0
        slope = math.degrees(math.atan2(top(x + dx) - top(x - dx), 2 * dx))
        return 180 + slope + 12
    fur_cuts = body_fur(body.difference(gash.buffer(4)).difference(neck.buffer(-1)), flow, lit, 4.4, 8.4, 1.8, 740)
    # the flank under the wound: its fur lit from the wound's lip, dying toward the ground
    gb = bot_of(gash)
    gx0, gx1 = gash.bounds[0], gash.bounds[2]

    def lit2(x, y):
        if x < gx0 - 6 or x > gx1 + 6:
            return 0.0
        return clip(1.0 - (y - gb(x) - 4) / 15.0) * clip(min(x - gx0 + 6, gx1 + 6 - x) / 10)
    flank = body_fur(body.difference(gash.buffer(3.5)).difference(neck.buffer(-1)), lambda x, y: 192 + (y - gb(x)) * .6, lit2, 4.0, 7.6, 1.6, 741)
    fur_cuts = U(fur_cuts, flank)
    crest = U(sl([(0, -36), (8, -44), (20, -46), (30, -40)], 3.2), sl([(4, -28), (12, -34), (22, -34)], 2.0))
    light = U(U(fur_cuts.difference(crest.buffer(1.2)), crest).intersection(body.buffer(-.8)), U(*sinews).difference(body.buffer(1.5)))
    # inside him: the red, the ribs standing up out of it, a loop of gut over his side
    inside = gash
    ribs = []
    # [root x, lean toward the head, height, width]: uneven, as a cage pulled open
    rib_at = [(40, -3, 15, 2.8), (48, 14, 27, 3.8), (57, 4, 32, 4.2), (65, 21, 22, 3.4), (76, -5, 24, 3.6), (85, 10, 12, 2.6)]
    if gnawed:
        rib_at = [(29, -4, 17, 3.0), (37, 14, 29, 3.8), (48, 3, 34, 4.4), (56, 17, 26, 3.8), (67, 4, 36, 4.2), (76, 16, 22, 3.6), (86, 1, 25, 3.4), (94, 12, 12, 2.6)]
    for j, (x, lean_, h, w) in enumerate(rib_at):
        y0 = (-30 if gnawed else -37) + rr.uniform(-1.5, 1.5)
        tipx = x + lean_ + rr.uniform(-1.5, 1.5)
        pts = [(x, y0), (x + lean_ * .12, y0 - h * .5), (x + lean_ * .55, y0 - h * .9), (tipx, y0 - h * .96)]
        rib = taper(pts, w, w * .7, n=5)
        # a broken end on two of them, a splinter left standing
        if j in (1, 4):
            cut_y = y0 - h * .78
            rib = rib.difference(P_((x - 12, cut_y + 1), (x + lean_ + 12, cut_y - 4), (x + lean_ + 12, y0 - h - 12), (x - 12, y0 - h - 12)))
            rib = U(rib, taper([(x + lean_ * .5, cut_y + 1), (x + lean_ * .62, cut_y - 4.5)], w * .5, .2, n=3))
        # its root goes down into him: cut off under the lip of the wound
        rib = rib.intersection(P_((x - 20, y0 - 2.5), (x + 30, y0 - 2.5), (x + 30, y0 - 80), (x - 20, y0 - 80)))
        ribs.append(rib)
    gut = Polygon()
    spine_knobs = U(*[ell(x + rr.uniform(-1.5, 1.5), -27 + rr.uniform(-1, 1), 3.6 * s_, 2.6 * s_) for x, s_ in [(33, .8), (47, .7), (58, .85), (73, .65), (88, .75)]]) if gnawed else Polygon()
    # strips of flesh hanging off the ribs and the rim
    tatters = []
    for x, y, L in ([(46, -58, 9), (66, -63, 7), (84, -56, 8)] if gnawed else [(52, -57, 6), (74, -56, 5)]):
        tatters.append(taper([(x, y), (x + 2, y + L * .5), (x - 1, y + L)], 3.4, .4, n=4))
    layers = []
    pool = Polygon()
    if not torn:
        pool = blood_pool(56, 4, 96, 15, 790, drops=[(158, 2, 4.4), (-58, 7, 3.6), (172, -1, 2.4), (-74, 4, 2.0)])
        layers.append(('r', pool))
    whole = U(ink_mass, gut.buffer(1.4))
    H = dead_head(70 if torn else 62, at=(122, -16) if not torn else (120, -20), turn=24 if not torn else -30, flip=False)
    head_all = U(*[g for _, g in H])
    layers.append(('b', halo_of(U(whole, head_all), 1.3, 760)))
    if bare:
        L_ = bare[0]
        bones = [long_bone(L_[0], L_[1], 9.0, 1.1, 1.4), long_bone(L_[1], L_[2], 7.0, 1.0, -1.0)]
        toes = [toe_bones(L_[2], L_[3], d, 1.3, 70, 771 + j) for j, d in enumerate((-4.5, -1.5, 1.5, 4.5))]
        layers += boned(bones + toes, 1.2, 770)
        layers.append(('r', U(ell(L_[1][0], L_[1][1], 4, 3), ell(*L_[0], 5, 4))))
    layers.append(('k', ink_mass))
    layers.append(('b', light))
    layers.append(('r', inside))
    layers.append(('k', fur_edge(inside, lambda p, n: True, L=5.6, step=3.2, lean=.2, seed=780, jitter=.95, out=False).intersection(inside.buffer(-.2))))
    if gnawed:
        layers.append(('k', inside.buffer(-5).intersection(P_((20, -30), (110, -30), (110, -20), (20, -20)))))
        layers += boned([spine_knobs], 1.0, 781)
    layers += boned(ribs, 1.1, 782)
    if not gut.is_empty:
        layers.append(('k', gut.buffer(1.4)))
        layers.append(('r', gut))
        layers.append(('b', sl([(62, -38), (69, -32), (72, -22)], 1.8).intersection(gut.buffer(-.6))))
    layers.append(('r', U(*tatters)))
    if gnawed:
        layers.append(('r', U(*[taper([(x, y), (x + 1, y + 6)], 3.0, .3, n=3) for x, y in [(4, -50), (122, -36), (60, -2)]])))
    layers += H
    return layers


def rat_skull(gape=26.0, seed=800):
    """A rat's skull in profile facing +x, the condyle at (0, 0): the long braincase, the
    nasal bones running down to the snout, the great orbit open under the brow, the
    zygomatic arch slung under it, the chisel incisor curving out of the snout; the jaw
    hinged under the arch, dropped `gape` degrees, its own incisor standing up. Returns
    (bone shapes, holes, teeth)."""
    cran = poly(spline([(-2, 2), (-4, -6), (2, -14), (14, -19), (28, -19), (42, -15), (54, -10), (64, -5), (69, -1, 'c'), (66, 3), (58, 5),
                        (50, 6), (40, 7), (30, 8), (20, 9), (10, 8), (2, 6)], n=6))
    orbit = poly(spline([(16, -6), (22, -11), (31, -11), (38, -7), (39, -1), (32, 2), (22, 2), (16, -1)], n=5))
    nasal = ell(64, 0, 2.6, 1.6, -20)
    fossa = poly(spline([(4, -2), (8, -8), (12, -6), (10, 1)], n=4))
    arch = taper([(12, 6), (24, 4.5), (36, 4), (46, 5)], 4.4, 3.6, n=5)
    holes = U(orbit.difference(arch.buffer(.6)), nasal, fossa)
    inc_up = taper([(60, 3), (61, 8), (59, 13), (55, 17)], 4.2, 3.0, n=6)
    hinge = (12, 9)
    jaw = poly(spline([(4, 10), (8, 8), (14, 9), (26, 12), (40, 13), (50, 12), (53, 15), (46, 18), (34, 20), (22, 21), (12, 20), (6, 17), (2, 14)], n=5))
    jaw = jaw.difference(ell(18, 15, 4, 2.4))
    inc_low = taper([(50, 13), (55, 9), (58, 4), (58, -1)], 3.6, 2.6, n=5)
    J = lambda g: affinity.rotate(g, gape, origin=hinge)
    molars = U(*[ell(x, 8.6, 2.0, 1.4) for x in (30, 34.5, 39)])
    return [cran, arch, J(jaw)], holes, [inc_up, J(inc_low), molars]


def skeleton():
    """The Lead Rat picked to his bones, lying as his body lay: the spine along the
    ground, the ribs sprung open off it, the pelvis, the four legs crooked up, the paws'
    bones curled, the skull lolled at the end of the neck with its jaw dropped, the
    tail's bones running out along the ground and scattered at its end. A few rags of red
    on the joints; the blood under him."""
    rr = random.Random(810)
    layers = [('r', blood_pool(56, 4, 96, 15, 790, drops=[(158, 2, 4.4), (-58, 7, 3.6), (172, -1, 2.4), (-74, 4, 2.0)]))]
    # the spine: gaps where the horde took a bone
    spine = []
    x = -4.0
    while x < 112:
        s_ = 3.4 if x < 40 else 2.9 if x < 96 else 2.4
        s_ *= rr.uniform(.85, 1.15)
        if rr.random() > .08:
            y = -4.5 - 2.0 * math.sin((x + 4) / 120 * math.pi) + rr.uniform(-.6, .6)
            v = U(ell(x, y, s_ * 1.05, s_ * .78, rr.uniform(-8, 8)), P_((x - s_ * .3, y), (x + s_ * .2, y - s_ * 1.7), (x + s_ * .6, y)))
            spine.append(v)
        x += s_ * 2.15 + rr.uniform(.0, 1.2)
    # the pelvis: the blade of the ilium off the sacrum, the socket, the hole under it
    pelvis = poly(spline([(-4, -8), (6, -12), (16, -22), (22, -32), (18, -36), (10, -30), (2, -22), (-6, -14)], n=5))
    pelvis = pelvis.union(ell(15, -30, 5.5, 4.6))
    pelvis_hole = ell(7, -19, 3.2, 2.2, -40)
    # the ribs, sprung open: off the thoracic spine, curving up and over toward the head
    ribs = []
    for j, (x0, lean_, h, w) in enumerate([(40, -14, 30, 3.2), (47, -9, 42, 3.8), (55, -5, 50, 4.0), (62, 1, 47, 3.8), (70, 4, 52, 4.0), (77, 9, 44, 3.6),
                                          (84, 14, 36, 3.2), (91, 17, 24, 2.8)]):
        if j == 5:
            continue                      # one torn out
        y0 = -7 + rr.uniform(-1, 1)
        bow_ = h * .2 + rr.uniform(-1.5, 1.5)
        back_ = h * .3 - lean_ * .4
        pts = [(x0, y0), (x0 + bow_ * .8, y0 - h * .3), (x0 + bow_ * .9, y0 - h * .62), (x0 + bow_ * .2 - back_ * .3, y0 - h * .9), (x0 - back_, y0 - h)]
        rib = taper(pts, w, w * .6, n=6)
        if j in (2, 6):
            cut_y = y0 - h * (.62 if j == 2 else .7)
            rib = rib.difference(P_((x0 - 12, cut_y + 1), (x0 + lean_ + 12, cut_y - 3), (x0 + lean_ + 12, y0 - h - 12), (x0 - 12, y0 - h - 12)))
            rib = U(rib, taper([(x0 + lean_ * .3, cut_y + 1), (x0 + lean_ * .4, cut_y - 4)], w * .5, .2, n=3))
        ribs.append(rib)
    # the one torn out lies on the ground before him
    ribs.append(affinity.translate(affinity.rotate(taper([(0, 0), (8, -4), (18, -5), (26, -2)], 3.2, 2.0, n=5), 8, origin=(0, 0)), 128, 8))
    # the legs: the far pair first, then the near
    legs = LEGS['curl']
    far, near = [], []
    for i, L_ in enumerate(legs):
        hind = i < 2
        w0, w1 = (7.4, 5.8) if hind else (6.4, 4.8)
        k = 1.0 if i in (0, 2) else .85
        bones = [long_bone(L_[0], L_[1], w0 * k, 1.1, 1.2 * (1 if hind else -1)), long_bone(L_[1], L_[2], w1 * k, 1.0, -1.0)]
        if not hind:
            # the forearm's two bones side by side
            a_, b_ = np.array(L_[1]), np.array(L_[2])
            n_ = np.array([-(b_ - a_)[1], (b_ - a_)[0]]) / np.linalg.norm(b_ - a_)
            bones.append(long_bone(tuple(a_ + n_ * 3.2), tuple(b_ + n_ * 2.4), w1 * k * .55, .9))
        toes = [toe_bones(L_[2], L_[3], d, 1.2 * k, 60 * (-1 if i < 2 else 1), 820 + 10 * i + j) for j, d in enumerate((-4.5, -1.5, 1.5, 4.5))]
        (near if i in (0, 2) else far).extend(bones + toes)
    # the shoulder blade
    blade = poly(spline([(84, -10), (98, -18), (104, -34), (96, -36), (86, -24)], n=4))
    blade_ridge = sl([(88, -16), (96, -24), (100, -32)], 1.8)
    # the skull at the end of the neck, lolled as the head lay
    sk, sk_holes, sk_teeth = rat_skull(28)
    place = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, .66, .66, origin=(0, 0)), 110, -8), 14, origin=(110, -8))
    sk = [place(g) for g in sk]
    sk_holes = place(sk_holes)
    sk_teeth = [place(g) for g in sk_teeth]
    # the tail's bones along the ground, smaller and further apart to its end, the last
    # few kicked loose
    tail = []
    line = LineString(spline(TAILS['limp'], closed=False, n=8))
    s = 4.0
    while s < line.length - 2:
        p = line.interpolate(s)
        q = line.interpolate(min(line.length, s + 1))
        ang = math.degrees(math.atan2(q.y - p.y, q.x - p.x))
        size = 3.2 * (1 - s / line.length * .72)
        dx, dy = (0, 0) if s < line.length * .82 else (rr.uniform(-4, 4), rr.uniform(2, 7))
        c = (p.x + dx, p.y + dy)
        tail.append(affinity.rotate(U(ell(c[0], c[1], size * 1.25, size * .7), ell(c[0] - size, c[1], size * .5, size * .55), ell(c[0] + size, c[1], size * .5, size * .55)),
                                    ang + rr.uniform(-10, 10), origin=c))
        s += size * 3.0 + rr.uniform(.2, 1.4)
    layers += boned(far, 1.2, 830)
    layers += boned(tail + spine + [pelvis, blade], 1.2, 831, holes=pelvis_hole)
    layers.append(('k', blade_ridge.buffer(.4)))
    layers += boned(ribs, 1.2, 832)
    layers += boned(near, 1.2, 833)
    layers += boned(sk, 1.2, 834, holes=sk_holes)
    layers += boned(sk_teeth, 1.0, 835)
    # rags of him still on the bones, and a tuft or two of fur
    rags = U(*[taper([(x, y), (x + dx, y + 4), (x + dx * .5, y + 9)], 3.6, .4, n=4) for x, y, dx in [(16, -30, 2), (62, -42, -1.5), (110, -60, 2), (30, -66, -2), (120, -18, 1.5)]])
    layers.append(('r', rags))
    spots = [(-20, -6), (140, 4), (70, 2)]
    tufts = U(*[U(ell(x, y, 4, 2.2), fur_edge(ell(x, y, 4, 2.2), lambda p, n: n[1] < 0, L=3.6, step=2.4, lean=-.4, seed=840 + i)) for i, (x, y) in enumerate(spots)])
    layers.append(('k', tufts))
    return layers


@piece(CORPSE_BOX)
def death_bones():
    return skeleton()


@piece(CORPSE_BOX)
def death_torn():
    return corpse('torn')


@piece(CORPSE_BOX)
def death_body0():
    return corpse('body0')


@piece(CORPSE_BOX)
def death_body1():
    return corpse('body1')


@piece(CORPSE_BOX)
def death_gnawed():
    return corpse('gnawed')


# ------------------------------------------------------------------ the loose stone
def loose_stone(lit):
    """The stone knocked out of the crown, in the runners' units, at the size the carrier
    holds it; `lit` with the loading stone's star of bone glints round it."""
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
    """The Colony at its height: the HUD's Colony rat turned to the black page, in bone,
    facing the way the horde runs, its cuts knifed out of it in ink, its eye red."""
    reseed(601)
    body_d, cuts_d = stamp_path('rat')
    body = evenodd(body_d)
    cuts = evenodd(cuts_d)
    body = affinity.scale(body, -1, 1, origin=(27, 13))
    cuts = affinity.scale(cuts, -1, 1, origin=(27, 13))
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
    L = ['## Generated by docs/work/menus/death/src/death.py: the death\'s horde, the Lead Rat\'s',
         '## body, the Results\' plate and marks as SVG paths. A piece is [box x, y, w, h,',
         '## [[role, path], ...]]. Roles: k ink, b bone, r red.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        x0, y0, x1, y1 = unary_union([g for _, g in layers if not g.is_empty]).bounds
        inside = x0 >= box[0] and y0 >= box[1] and x1 <= box[0] + box[2] and y1 <= box[1] + box[3]
        print(name, len(L[-1]), 'bounds %.0f %.0f %.0f %.0f' % (x0, y0, x1, y1), '' if inside else 'OUTSIDE ITS BOX')
    L.append('}')
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}


def render(name, px, bg, ss=2):
    from PIL import Image, ImageDraw
    box, layers = build(name)
    W, H = int(box[2] * px * ss), int(box[3] * px * ss)
    im = Image.new('RGB', (W, H), bg)
    for role, g in layers:
        m = Image.new('L', im.size, 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * px * ss, (y - box[1]) * px * ss) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * px * ss, (y - box[1]) * px * ss) for x, y in h.coords], fill=0)
        im.paste(COL[role], (0, 0), m)
    return im.resize((W // ss, H // ss), Image.LANCZOS)


def sheet(out, names, px=None, cols=4):
    from PIL import Image
    names = names or list(ART)
    cells = []
    for n in names:
        box = ART[n][0]
        p = px or 520 / max(box[2], box[3])
        for bg in [COL['k'], (200, 190, 168)]:
            cells.append(render(n, p, bg))
    cw = max(c.width for c in cells) + 10
    ch = max(c.height for c in cells) + 10
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * cw, rows * ch), (90, 80, 66))
    for i, c in enumerate(cells):
        im.paste(c, ((i % cols) * cw + 5, (i // cols) * ch + 5))
    im.save(out)


if __name__ == '__main__':
    if len(sys.argv) > 1 and sys.argv[1] == 'sheet':
        sheet(sys.argv[2], sys.argv[3:])
    elif len(sys.argv) > 1 and sys.argv[1] == 'look':
        sheet(sys.argv[2], sys.argv[4:], float(sys.argv[3]), 2)
    else:
        export()
