"""The loading screen (scripts/ui/loading.gd, decision 12 of docs/plan/feel-and-telling.md):
a ring of lean rats running nose to tail round the Starstone, and under it a groove that
the knife cuts open left to right as the street loads. Cut with the picker's kit
(picker/src/kit.py), the title's lean rat (playtest4/menus/src/lead.py) and the HUD
health mark's head (head.py), so the runners are the title's rat in another pose.

    python -B loading.py          writes scripts/ui/menus/loading_cuts.gd
    python -B look.py ...         previews (see look.py)

The ring's units are page units (720 to the screen's height). A runner is cut at the top
of the ring, its middle at (0, 0), running clockwise (to the right) with its feet toward
the stone; loading.gd turns a piece about (0, 0) to stand it anywhere round the ring, so
the bend and the light are baked once. The stone is the only light: what faces it is
lifted in bone, the backs die into the black page.

A piece is (box, layers) as in menus.py: box [x, y, w, h] in its own units, layers
(role, geometry). Roles: k ink, b bone, r red, d the second black, g grey, h bone rim."""
import os, sys, math, random
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'playtest4', 'menus', 'src'))
sys.path.insert(0, os.path.join(ROOT, 'docs', 'work', 'modes', 'endless', 'picker', 'src'))
from shapely.geometry import Polygon, Point, LineString
from shapely.ops import unary_union, transform as shp_transform
from shapely import affinity
from kit import *
import head as health
from lead import knobbed, NECK_H
from title_cuts import sliver
from rats import paw

ART = {}


def piece(box, rimmed=False):
    def wrap(f):
        ART[f.__name__] = (box, f, rimmed)
        return f
    return wrap


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


# ------------------------------------------------------------------ the ring
# The runner is cut in the lean rat's own units (lead.py: facing +x, the ground at y = 120)
# and laid on the ring: K of its units to a page unit, the line y = Y0 of it on a circle
# RING_R about the stone, its x = XC at the top. N of them fill the ring nose to tail.
N = 7
K = 0.55
RING_R = 158.0
Y0 = 72.0
XC = 52.0
RUN_BOX = [-110, -212, 188, 100]


def theta(x):
    """The angle round the ring (radians, clockwise on the page from +x) of the runner's x."""
    return -math.pi / 2 + (x - XC) * K / RING_R


def bend_pt(x, y):
    """A point of the runner on the ring: x along it, y in toward the stone."""
    t = theta(x)
    r = RING_R - (y - Y0) * K
    return (r * math.cos(t), r * math.sin(t))


def bend(g):
    """The runner's geometry bent round the ring (the torso, the tail, their cuts)."""
    if g.is_empty:
        return g
    g = g.segmentize(2.0)
    return shp_transform(lambda xs, ys, zs=None: tuple(np.array(v) for v in zip(*[bend_pt(x, y) for x, y in zip(xs, ys)])), g)


def rigid(g, anchor):
    """A part that keeps its shape (a leg, the head): laid on the ring by the frame of the
    point it hangs from, scaled K and turned with the ring there."""
    if g.is_empty:
        return g
    ax, ay = anchor
    bx, by = bend_pt(ax, ay)
    turn = math.degrees(theta(ax) + math.pi / 2)
    g = affinity.translate(g, -ax, -ay)
    g = affinity.scale(g, K, K, origin=(0, 0))
    g = affinity.rotate(g, turn, origin=(0, 0))
    return affinity.translate(g, bx, by)


# ------------------------------------------------------------------ the runner
# A gallop in four drawings (12 a second), each the whole rat. Joints in the lean rat's
# units, before the body's own lift and pitch:
#   stretch, arch: the torso drawn out along x, the loins humped (+) or let down (-);
#   lift: the whole rat up (-) off the line or down (+); pitch: nose down (+), degrees;
#   hind: knee, hock, toe from the hip; fore: elbow, wrist, toe from the shoulder; the far
#   pair is the near pair a beat behind (far_hind, far_fore);
#   tail: its line from the root; head: the health mark's pose and its tilt.
HIP = (26.0, 64.0)
SHOULDER = (86.0, 62.0)
ROOT_T = (2.0, 44.0)
NECK = (94.0, 50.0)

POSES = [
    # 0 reach: flown out long, the forepaws thrown far ahead, the hind legs far behind
    dict(stretch=1.10, arch=-0.35, lift=-7.0, pitch=1.5,
         hind=[(12, 88), (-8, 98), (-30, 100)], far_hind=[(16, 86), (-2, 100), (-22, 106)],
         fore=[(104, 84), (126, 94), (142, 96)], far_fore=[(100, 86), (118, 100), (132, 106)],
         tail=[(-18, 44), (-42, 46), (-68, 52), (-94, 58), (-116, 60)], head=dict(open_=8.0, nod=3.0, tongue='tongue_flat'), tilt=8.0),
    # 1 land: the forepaws struck down under the chest, the hind legs swinging in under the belly
    dict(stretch=1.0, arch=0.35, lift=1.0, pitch=4.5,
         hind=[(38, 88), (24, 102), (40, 110)], far_hind=[(32, 90), (16, 104), (30, 114)],
         fore=[(92, 90), (94, 112), (108, 120)], far_fore=[(84, 88), (78, 108), (88, 118)],
         tail=[(-16, 50), (-38, 60), (-62, 66), (-88, 68), (-110, 64)], head=dict(open_=4.0, nod=5.0, tongue='tongue_flat'), tilt=14.0),
    # 2 gather: the back bowed high, all four feet bunched under it, the hind ahead of the fore
    dict(stretch=0.88, arch=0.7, lift=-3.0, pitch=-3.0,
         hind=[(46, 82), (31, 98), (55, 110)], far_hind=[(41, 84), (26, 101), (48, 114)],
         fore=[(88, 86), (88, 103), (75, 114)], far_fore=[(92, 84), (95, 100), (84, 111)],
         tail=[(-14, 38), (-36, 40), (-58, 50), (-80, 62), (-100, 70)], head=dict(open_=12.0, nod=-2.0, tongue='tongue_flat'), tilt=2.0),
    # 3 push: the hind legs driving back off the line, the forepaws folded up to the chest
    dict(stretch=1.04, arch=0.15, lift=3.0, pitch=-5.0,
         hind=[(16, 90), (0, 106), (-18, 120)], far_hind=[(22, 90), (8, 108), (-8, 120)],
         fore=[(98, 80), (112, 88), (116, 100)], far_fore=[(94, 84), (106, 94), (106, 106)],
         tail=[(-18, 48), (-42, 56), (-66, 58), (-90, 54), (-112, 48)], head=dict(open_=6.0, nod=2.0, tongue='tongue_flat'), tilt=10.0),
]
# Two kin, as the ESC swarm has: the second slit-eyed, its ear low, its teeth worn, scarred.
KIN = [dict(eye='eye_narrow', whisk='whisk1'), dict(eye='eye_slit', ear='ear_low', worn={'un': 3, 'lf': 2}, scars=2, whisk='whisk0')]


def posed(pose, x, y):
    """A torso point under the pose's stretch, arch, pitch and lift."""
    cx = 52.0
    x2 = cx + (x - cx) * pose['stretch']
    hump = 10.0 * math.exp(-((x - 30.0) / 26.0) ** 2) + 3.5 * math.exp(-((x - 76.0) / 14.0) ** 2)
    y2 = y - pose['arch'] * hump
    a = math.radians(pose['pitch'])
    dx, dy = x2 - cx, y2 - 70.0
    return (cx + dx * math.cos(a) - dy * math.sin(a), 70.0 + dx * math.sin(a) + dy * math.cos(a) + pose['lift'])


def posed_g(pose, g):
    if g.is_empty:
        return g
    g = g.segmentize(2.0)
    return shp_transform(lambda xs, ys, zs=None: tuple(np.array(v) for v in zip(*[posed(pose, x, y) for x, y in zip(xs, ys)])), g)


def claws(at, ang, n, L0, w, seed):
    """Long hooked claws off a foot, toward ang (radians)."""
    r = random.Random(seed)
    out = []
    for j in range(n):
        o = j - (n - 1) / 2
        ca = ang + o * .26
        l = L0 * (1 - abs(o) * .14) * r.uniform(.9, 1.08)
        p0 = (at[0] + math.cos(ang) * -1.0, at[1] + math.sin(ang) * -1.0 + o * .8)
        p1 = (p0[0] + math.cos(ca) * l * .6, p0[1] + math.sin(ca) * l * .6)
        bend_ = ca + 0.5
        p2 = (p1[0] + math.cos(bend_) * l * .45, p1[1] + math.sin(bend_) * l * .45)
        out.append(taper([p0, p1, p2], w, .3, n=5))
    return U(*out)


def leg(top, joints, widths, seed, toes=3):
    """A leg from `top` through its joints, each stroke tapering, the last a foot with claws.
    Returns (ink, foot end, the foot's heading)."""
    pts = [top] + list(joints)
    segs = []
    for i in range(len(pts) - 1):
        segs.append(taper([pts[i], pts[i + 1]], widths[i], widths[i + 1], n=4))
    a, b = np.array(pts[-2]), np.array(pts[-1])
    ang = math.atan2(b[1] - a[1], b[0] - a[0])
    foot = U(*segs, claws(tuple(b), ang, toes, 9.0, 1.8, seed))
    return foot, ang


def runner(k, kin=0):
    """Drawing k of the gallop, kin 0 or 1. Returns layers on the ring, rim first."""
    pose = POSES[k]
    reseed(300 + 10 * kin + k)
    rr = random.Random(310 + 10 * kin + k)
    # ---- the torso, in the lean rat's hand (lead.lean_body_layers), its haunch left to the
    # thigh so it can swing with the leg
    back = spline([(96, 45), (87, 36), (77, 31), (66, 35), (55, 38), (44, 33), (32, 27), (20, 27), (9, 33), (2, 43)], closed=False, n=8)
    back, knobs, _ = knobbed(back, 9, 2.6, 86 + kin)
    under = spline([(1, 52), (2, 64), (10, 74), (22, 80), (34, 78), (44, 72), (54, 80), (66, 90), (82, 96), (96, 94), (105, 82), (104, 66)], closed=False, n=8)
    torso = posed_g(pose, poly(back + under))
    hip = posed(pose, *HIP)
    sho = posed(pose, *SHOULDER)
    root = posed(pose, *ROOT_T)
    neck = posed(pose, *NECK)
    # ---- the legs: the far pair first (one black with the near), then the near
    hk = [(hip[0] + j[0] - HIP[0], hip[1] + j[1] - HIP[1] + pose['lift'] * 0) for j in pose['hind']]
    fk = [(sho[0] + j[0] - SHOULDER[0], sho[1] + j[1] - SHOULDER[1]) for j in pose['fore']]
    hk2 = [(hip[0] + j[0] - HIP[0] + 3, hip[1] + j[1] - HIP[1] - 2) for j in pose['far_hind']]
    fk2 = [(sho[0] + j[0] - SHOULDER[0] - 3, sho[1] + j[1] - SHOULDER[1] - 2) for j in pose['far_fore']]
    hind, _ = leg(hip, hk, [13, 9.6, 6.0, 4.4], 320 + k)
    fore, _ = leg(sho, fk, [13, 8.6, 5.6, 4.0], 330 + k)
    hind2, _ = leg((hip[0] + 4, hip[1] - 2), hk2, [10, 7.4, 5.0, 3.8], 340 + k)
    fore2, _ = leg((sho[0] - 2, sho[1] - 2), fk2, [10, 7.0, 4.8, 3.6], 350 + k)
    # the thigh: a hard haunch from the croup down to the knee, swung with the leg
    knee = hk[0]
    d = np.array(knee) - np.array(hip)
    thigh_ang = math.degrees(math.atan2(d[1], d[0]))
    thigh = ell(hip[0] + d[0] * .32, hip[1] + d[1] * .32 - 3, 22, 15, thigh_ang)
    # the tail: a whip from the root, bent round the ring with the body
    tail_pts = [root] + [(root[0] + x - ROOT_T[0], root[1] + y - ROOT_T[1]) for x, y in pose['tail']]
    tail = taper(tail_pts, 7.0, .6, n=8)
    # hackles along the nape and the withers, laid back by the run
    tufts = []
    for j, (f, l) in enumerate([(0, 4.4), (.14, 7.6), (.3, 5.6), (.44, 8.4), (.62, 6.0), (.8, 4.0)]):
        x = 94 - 32 * f + rr.uniform(-1, 1)
        y = float(np.interp(x, [60, 66, 77, 86, 96], [37, 35, 31, 36, 45]))
        px, py = posed(pose, x, y)
        tufts.append(taper([(px + 2.4, py + 2.4), (px - 2.0, py - l * .5), (px - l * .7 - 2, py - l * .8)], 4.0, .3, n=3))
    body_ink = U(torso, thigh, *tufts)
    # ---- the light: what the stone lifts. The ribs fat at the spine and curving back and
    # down the flank, the last dying into the black; a nick on each knob of the spine; the
    # shoulder blade; the haunch's crest; the sinews down the legs.
    ribs = []
    for j, (x0, y0, L, w, bow) in enumerate([(88, 49, 27, 2.8, 3.0), (79, 45, 37, 3.4, 3.6), (71, 48, 40, 3.0, 2.6), (61, 46, 32, 2.4, 3.4), (54, 47, 22, 1.9, 2.0)]):
        pts = [(x0, y0), (x0 + bow, y0 + L * .4), (x0 + bow * .3, y0 + L * .78), (x0 - 2.4, y0 + L)]
        ribs.append(sliver(np.array(spline(pts, closed=False, n=6)), w, .55))
    spine = [sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 2.0, 1.0) for x, y in knobs]
    blade = sliver(np.array(spline([(80, 37), (84, 48), (88, 60)], closed=False, n=5)), 3.4, .5)
    cuts = posed_g(pose, U(*ribs, *spine, blade))
    crest = sliver(np.array(spline([(hip[0] - 18, hip[1] - 10), (hip[0] - 6, hip[1] - 16), (hip[0] + 8, hip[1] - 12), (hip[0] + 14, hip[1] + 2)], closed=False, n=6)), 3.4, .5)
    crest = affinity.rotate(crest, thigh_ang - 60, origin=hip)
    sinews = U(sliver(np.array([hk[0], hk[1]]), 2.0, .6), sliver(np.array([fk[0], fk[1]]), 1.8, .6))
    rings = U(*[gouge(tail_pts[j], (tail_pts[j][0] + 1.5, tail_pts[j][1] + 6.0), 1.2 - .1 * j) for j in range(1, 5)])
    # ---- the head on its neck, the health mark's, a little open on the run
    spec = dict(pose['head'])
    spec.update({key: v for key, v in KIN[kin].items()})
    H, _ = health.pose_layers(**spec)
    ang = pose['tilt'] + pose['pitch']
    to = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, 0.33, 0.33, origin=NECK_H), neck[0] - NECK_H[0], neck[1] - NECK_H[1]), ang, origin=neck)
    H = [(r, to(g)) for r, g in H if not g.is_empty]
    head_ink = U(*[g for r, g in H if r == 'k'])
    nape = (neck[0] - 8, neck[1] - 5)
    throat = (neck[0] + 10, neck[1] + 6)
    neck_m = furred(spline([(neck[0] - 16, neck[1] + 14), nape, (neck[0] + 2, neck[1] - 8), throat, (neck[0] + 12, neck[1] + 22), (neck[0] - 2, neck[1] + 26)]),
                    3.4, 4.0, .9, [(.08, .4)], jitter=.6)
    # ---- laid on the ring: the torso, the tail, their cuts bent with it; the legs and the
    # head kept whole, each turned by the ring where it hangs
    ink = U(bend(U(body_ink, neck_m, tail)), rigid(hind, hip), rigid(fore, sho), rigid(hind2, hip), rigid(fore2, sho))
    light = U(bend(cuts), rigid(crest, hip), rigid(sinews, hip)).intersection(ink.buffer(-.4))
    rings = bend(rings).intersection(bend(tail).buffer(-.2))
    Hr = [(r, rigid(g, neck)) for r, g in H]
    head_ink_r = U(*[g for r, g in Hr if r == 'k'])
    whole = U(ink, head_ink_r)
    out = [('k', ink), ('b', light.difference(head_ink_r.buffer(.3))), ('b', rings)]
    out += Hr
    # the rim: lifted on the side that faces the stone (down the piece), running out to
    # nothing round the turn, broken by a few nicks
    lit = lit_toward(whole, 2.4, 360 + k + 7 * kin)
    hull = whole.buffer(.4).buffer(-.4)
    thin = hull.buffer(1.1, join_style=1).difference(hull.buffer(.1)).difference(nicks(hull, 370 + k + 7 * kin, 9))
    return [('h', U(lit, thin).simplify(.15))] + out


def lit_toward(shape, w, seed, breaks=6):
    """The bone rim on the side the stone lights: every point of the silhouette moved w
    toward the ring's middle, less the silhouette, so it is fattest where the edge faces
    the stone and runs out to nothing round the turn."""
    shape = shape.buffer(.4).buffer(-.4)
    moved = shp_transform(lambda xs, ys, zs=None: _toward(xs, ys, w), shape.segmentize(1.5))
    edge = moved.difference(shape.buffer(.12))
    r = random.Random(seed)
    x0, y0, x1, y1 = shape.bounds
    nicks = []
    for _ in range(breaks):
        cx, cy = r.uniform(x0, x1), r.uniform(y0, y1)
        a = r.uniform(0, math.pi)
        l = r.uniform(2.0, 5.0)
        nicks.append(gouge((cx - math.cos(a) * l, cy - math.sin(a) * l), (cx + math.cos(a) * l, cy + math.sin(a) * l), r.uniform(1.4, 2.4)))
    if nicks:
        edge = edge.difference(U(*nicks))
    return edge.simplify(.15)


def nicks(shape, seed, n):
    """Short knife nicks across a silhouette's edge, to break its rim."""
    r = random.Random(seed)
    ring = U(*[LineString(p.exterior.coords) for p in polys(shape)])
    out = []
    for _ in range(n):
        p = ring.interpolate(r.uniform(0, ring.length))
        a = r.uniform(0, math.pi)
        l = r.uniform(2.0, 4.0)
        out.append(gouge((p.x - math.cos(a) * l, p.y - math.sin(a) * l), (p.x + math.cos(a) * l, p.y + math.sin(a) * l), r.uniform(1.6, 2.6)))
    return U(*out)


def _toward(xs, ys, w):
    xs = np.array(xs, float)
    ys = np.array(ys, float)
    d = np.hypot(xs, ys)
    return xs - xs / d * w, ys - ys / d * w


for _kin in range(2):
    for _k in range(len(POSES)):
        def _mk(k=_k, kin=_kin):
            return runner(k, kin)
        _mk.__name__ = 'loading_run%d_%d' % (_kin, _k)
        piece(RUN_BOX)(_mk)


# ------------------------------------------------------------------ the stone
# The Starstone as the Telling cut it (story.py star_layers, p7_stone): a lump of red with
# a black rim and a bone heart along its upper face, a few glints of light knifed out
# round it. Three drawings of its boil: the glints change, the stone does not.
STONE = [(-17, 3), (-9, 9), (-2, 15), (9, 10), (15, 2), (11, -5), (4, -13), (-7, -10), (-12, -4)]
STONE_S = 1.9
STONE_BOX = [-80, -80, 160, 160]


def stone(k):
    st = affinity.scale(P_(*STONE), STONE_S, STONE_S, origin=(0, 0))
    heart = affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), STONE_S, STONE_S, origin=(0, 0))
    r = random.Random(400 + k)
    glints = []
    a = r.uniform(0, math.pi * 2)
    for j in range(9):
        a += math.pi * 2 / 9 * r.uniform(.6, 1.4)
        if r.random() < .25:
            continue
        r0 = 38 + r.uniform(0, 6)
        l = r.uniform(7, 18) * (1.5 if j % 4 == 1 else 1.0)
        glints.append(gouge((math.cos(a) * r0, math.sin(a) * r0), (math.cos(a) * (r0 + l), math.sin(a) * (r0 + l)), r.uniform(1.6, 2.6), r.uniform(-1, 1)))
    return [('b', U(*glints)), ('k', st.buffer(3.4)), ('r', st), ('b', heart.intersection(st.buffer(-1.6)))]


for _k in range(3):
    def _ms(k=_k):
        return stone(k)
    _ms.__name__ = 'loading_stone%d' % _k
    piece(STONE_BOX)(_ms)


# ------------------------------------------------------------------ export
def build(name):
    box, f, rimmed = ART[name]
    layers = f()
    out = []
    for r, g in layers:
        out.append((r, knife(g, .1, .14) if r != 'h' else g))
    return box, out


def export():
    dest = os.path.join(ROOT, 'scripts', 'ui', 'menus', 'loading_cuts.gd')
    L = ['## Generated by docs/work/menus/loading/src/loading.py: the loading screen\'s cut',
         '## pieces as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, d dark, g grey, h the bone rim the stone lifts.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


if __name__ == '__main__':
    export()
