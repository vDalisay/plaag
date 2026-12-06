"""The Lead Rat in one print, for the title (menus.py) and the Telling (story.py): the
HUD health mark's head (head.py, cut for cut) on a body cut in the same hard hand, the
two joined through a furred neck, one black mass with one rim round the whole. Every
drawing of him (each turn of the head, each mouth, each breath) is a whole figure of
its own, so no head is ever laid over a body and nothing is drawn at another scale.

Units are the body's: facing +x, up on his haunches, feet on y = 120 (FEET), the neck
where the head sits at NECK. The head is the health mark at FIG_K of its units."""
import math, random
import numpy as np
from shapely.geometry import Polygon, Point
from shapely.ops import unary_union
from shapely import affinity
from kit import *
import head as health
from rats import paw
from title_cuts import sliver

FIG_K = 0.34                    # health mark units to body units
NECK = (62.0, 26.0)             # where the head sits on the body (the title's LEAD_NECK)
FEET = (52.0, 120.0)
HIP = (36.0, 100.0)
NECK_H = (30.0, 150.0)          # the health mark's point that sits on NECK
CROWN_H = (128.0, 34.0)         # the crown's foot on his brow, in health mark units


def turn_pt(p, deg, o=(0, 0)):
    """p turned `deg` degrees about o, clockwise on the page (shapely's sense)."""
    a = math.radians(deg)
    x, y = p[0] - o[0], p[1] - o[1]
    return (o[0] + x * math.cos(a) - y * math.sin(a), o[1] + x * math.sin(a) + y * math.cos(a))


def lit_rim(shape, light, w, seed, min_dot=0.3, run=(24, 80), gap=(4, 12), step=2.0):
    """Bone slivers inside `shape` along the edges that face `light` (the way to the
    light, a direction), broken into runs that taper to nothing at both ends."""
    r = random.Random(seed)
    L = np.array(light, float)
    L /= np.linalg.norm(L)
    out = []
    for p in polys(shape):
        ring = p.exterior
        ln = ring.length
        n = max(12, int(ln / step))
        pts = np.array([ring.interpolate(ln * i / n).coords[0] for i in range(n + 1)])
        ok, nrms = [], []
        for i in range(n):
            a, b = pts[i], pts[i + 1]
            d = b - a
            l = np.linalg.norm(d)
            if l < 1e-6:
                ok.append(False)
                nrms.append(np.zeros(2))
                continue
            nr = np.array([d[1], -d[0]]) / l
            if p.contains(Point(*((a + b) / 2 + nr * 0.7))):
                nr = -nr
            nrms.append(nr)
            ok.append(float(nr @ L) > min_dot)
        i = 0
        while i < n:
            if not ok[i]:
                i += 1
                continue
            j = i
            while j < n and ok[j]:
                j += 1
            k = i
            while k < j:
                e = min(j, k + max(3, int(r.uniform(*run) / step)))
                if e - k >= 3:
                    line = [tuple(pts[q] - nrms[min(q, n - 1)] * w * .55) for q in range(k, e + 1)]
                    out.append(taper(line, .3, .3, n=2, mid=w * r.uniform(.8, 1.1)))
                k = e + max(1, int(r.uniform(*gap) / step))
            i = j
    g = U(*out) if out else Polygon()
    return g.intersection(shape.buffer(-.5))


def crown_at(x, y, s, rot):
    """Our crown: the chain mark's (chain_marks.gd), as a block; its foot's middle at (x, y)."""
    sh = P_((0, 24), (-2.4, 4.4), (7, 11), (14, -1), (16, -1), (23, 11), (32.4, 4.4), (30, 24))
    sh = U(sh, S((0, 24), (15, 28.6), (30, 24), (15, 22)))
    face = P_((2.8, 21.6), (1.4, 9.4), (8, 14.8), (15, 4.2), (22, 14.8), (28.6, 9.4), (27.2, 21.6))
    cuts = U(G((4.6, 18.2, 25.6, 18.0, 1.3, -1.6)), P_((14, 9.6), (15, 7.4), (16, 9.6), (15, 13.4)), P_((6.6, 16), (9, 16.2), (7.6, 18)))
    gems = U(P_((13, 21), (15, 19.6), (17, 21), (15, 22.6)), ell(7, 11.8, 1.3), ell(23, 11.8, 1.3))
    m = lambda g: affinity.translate(affinity.rotate(affinity.scale(g, s, s, origin=(15, 24)), rot, origin=(15, 24)), x - 15, y - 24)
    return [('k', m(sh.buffer(1.8, join_style=2))), ('y', m(face)), ('k', m(cuts)), ('r', m(gems))]


# ------------------------------------------------------------------ the body
def body_layers(breath=0.0, rear=0.0):
    """Up on his haunches, facing +x, feet on y = 120; rear 1 flung up and forward, -1
    leaned back on the hip with the forepaws lifted (rising). Cut hard, as the health
    mark's head is: a jagged edge of fur along the back and a shaggy chest, long slivers
    of light along the back, the haunch and the arms, a ruff of slivers over the
    shoulders that the head's own runs on into. The naked tail ringed.
    Returns (ink, [(role, geometry), ...] of the light)."""
    reseed(82)
    b = breath * 1.6
    Rt = lambda g: affinity.rotate(g, 16 * rear, origin=HIP) if rear else g
    pts = spline([(58, 16, 'c'), (42, 22 - b * .4), (26, 34), (12, 52), (5, 72), (5, 90), (13, 104), (28, 113), (50, 114), (66, 108), (78, 96), (84, 80 - b * .5),
                  (85, 60 - b * .6), (81, 42 - b * .6), (75, 28), (67, 20)])
    smooth = poly(pts)
    body = furred(pts, 5.6, 5.2, .95, [(.02, .44), (.6, .8)], jitter=.7)
    if rear:
        arm = U(taper([(78, 50), (92, 36), (106, 20)], 11, 4.6), paw(107, 19, 1.15, -50))
        arm2 = U(taper([(78, 62), (96, 54), (112, 46)], 10, 4.2), paw(113, 45, 1.1, -22))
    else:
        arm = U(taper([(78, 50), (92, 58), (100, 50)], 10.5, 4.4), paw(101, 49, 1.05, -46))
        arm2 = U(taper([(78, 64), (94, 74), (104, 70)], 9.5, 4.0), paw(105, 69, 1.0, -20))
    thigh = ell(30, 94, 22, 19, -20)
    foot = U(taper([(40, 108), (60, 118), (80, 119)], 12, 5), paw(81, 119, 1.1, 2))
    foot2 = U(taper([(22, 110), (32, 118), (46, 120)], 9, 4), paw(47, 120, .9, 4))
    tail = taper([(14, 104), (0, 110), (-12, 120), (-28, 130), (-52, 134), (-76, 128), (-90, 118)], 9.5, .8)
    ink = U(Rt(U(body, arm, arm2)), thigh, foot, foot2, tail)
    rim_ = lit_rim(smooth, (.3, -1), 3.4, 83, .3, run=(24, 64), gap=(10, 24))
    back = G((26, 40, 12, 64, 2.8, -3), (40, 30, 31, 42, 2.2, -1.5), (10, 72, 9, 88, 2.0, -1))
    # the ruff over the shoulders: the head's slivers run on down the nape and the chest
    ruff = G((50, 24, 38, 36, 2.6, -1.2), (56, 30, 46, 44, 2.2, -1), (44, 22, 30, 30, 2.0, -.8), (72, 30, 80, 44, 2.0, 1.2),
             (66, 34, 72, 48, 1.6, .8), (34, 46, 22, 58, 1.8, -1.4))
    thigh_cut = U(gouge((14, 82), (12, 104), 2.8, -5), gouge((22, 80), (42, 84), 1.8, -2))
    arms_cut = G((82, 50, 94, 52, 1.4, -1), (82, 64, 96, 70, 1.3, -1))
    belly = G((78, 74, 76, 96, 1.8, 2))
    rings = G((-4, 108, -1, 115, 1.4), (-22, 123, -19, 130, 1.2), (-44, 130, -43, 137, 1.1), (-66, 127, -67, 133, 1.0))
    claws = G((62, 119, 76, 120, 1.0))
    bone = U(Rt(U(rim_.difference(thigh.buffer(2)), back, ruff, arms_cut, belly)), thigh_cut, claws)
    return ink, [('b', bone.intersection(ink.buffer(-.8))), ('b', rings.intersection(tail.buffer(-.4)))]


def neck_of(rear):
    """Where the head sits on body_layers(rear=rear), in the body's units."""
    return turn_pt(NECK, 16 * rear, HIP) if rear else NECK


# ------------------------------------------------------------------ the head
def head_layers(pose, red_eye=False, stone=False, gulp=False):
    """The health mark's head in one pose (head.pose_layers' arguments), in its own
    units, with what the Telling needs: an eye gone red round a slit once he has eaten,
    the Starstone held in the teeth, the lump of it going down the throat."""
    p = dict(pose)
    L, _ = health.pose_layers(**p)
    nod = p.get('nod', 0.0)
    skull = lambda g: health.hinge(g, health.NOD_PIVOT, nod) if nod else g
    if red_eye:
        eye = p.get('eye', 'eye_wild')
        white = skull(health.parts()[eye][1][1][1])
        L += [('r', ell(104.5, 62, 7.4, 7.0).intersection(white)), ('k', ell(105, 62, 1.9, 6.2, 8).intersection(white)),
              ('b', ell(102.4, 58.8, 1.3).intersection(white))]
    if stone:
        # between the upper incisors (from 201, 96) and the lower ones on the opened jaw
        lo = health.hinge(Point(173, 109), health.HINGE, p.get('open_', 52.0))
        lo = skull(lo)
        up = skull(Point(201, 112))
        c = ((up.x + lo.x) / 2 + 6, (up.y + lo.y) / 2)
        st = affinity.translate(affinity.scale(P_((-8, -2), (-4, -8), (5, -7), (9, 1), (4, 8), (-6, 6)), 2.2, 2.2, origin=(0, 0)), *c)
        L += [('k', st.buffer(5.4)), ('r', st), ('b', gouge((c[0] - 9, c[1] - 9), (c[0] + 9, c[1] - 11), 3.0, -.8))]
    if gulp:
        lump = skull(S((40, 150), (62, 168), (92, 176), (112, 170), (114, 154), (90, 146), (60, 144)))
        L = [('k', lump)] + L + [('b', skull(gouge((52, 168), (96, 178), 4.4, 4))), ('r', skull(gouge((66, 160), (88, 166), 3.2, 1.5)))]
    return L


# ------------------------------------------------------------------ the lean rat (TITLE2)
# The title's Lead Rat after the user's playtest ("looks fat instead of mean lean and
# strong"): the same HUD head and crown, on a long, low, hard body crouched to spring.
# Facing +x, feet on y = 120 as before; the head sits at LEAN_NECK, tilted LEAN_TILT
# degrees (snout up) before the turn toward the menu.
LEAN_NECK = (93.0, 50.0)
LEAN_FEET = (74.0, 116.0)         # under the belly: the point on the peak (title_page.gd LEAD_FEET)
LEAN_TILT = -10.0
LEAN_K = 0.33


def knobbed(line, knobs, h, seed):
    """`line` (points, the body on its right going along it) with `knobs` vertebrae
    raised out of it, uneven in height and spacing, each a low bump."""
    r = random.Random(seed)
    L = np.array(line, float)
    seg = np.linalg.norm(np.diff(L, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)])
    tot = s[-1]
    d = np.gradient(L, axis=0)
    d /= np.maximum(1e-6, np.linalg.norm(d, axis=1))[:, None]
    nr = np.stack([-d[:, 1], d[:, 0]], 1)        # out of the back (up, going nape to tail)
    off = np.zeros(len(L))
    at = []
    u = r.uniform(.04, .08)
    for k in range(knobs):
        c = u * tot
        wdt = r.uniform(3.0, 4.4)
        hh = h * r.uniform(.6, 1.15)
        off += hh * np.exp(-((s - c) / wdt) ** 2)
        at.append((c, hh))
        u += r.uniform(.07, .12)
        if u > .96:
            break
    out = L + nr * off[:, None]
    tops = [(float(np.interp(c, s, out[:, 0])), float(np.interp(c, s, out[:, 1]))) for c, _ in at]
    return [tuple(p) for p in out], tops, nr


def lean_body_layers(breath=0.0, hiss=False):
    """Long and low, crouched to spring, facing +x, feet on y = 120: a deep narrow chest
    and the belly drawn up under the loins; the shoulder blades and the pelvis standing
    out of a bowed back, the spine's knobs along it; hard haunches over long hind feet;
    sinewy forelegs, the far one lifted with its claws out; a whip of a tail.
    Returns (ink, [(role, geometry), ...] of the light)."""
    reseed(84)
    b = breath
    rr = random.Random(85)
    # the back, nape to the root of the tail: the withers, a dip, the loins, the pelvis
    back = spline([(95, 44), (86, 35), (77, 30 - b * .4), (66, 34), (55, 37), (44, 32), (32, 25), (20, 25), (9, 32), (2, 42)], closed=False, n=8)
    back, knobs, _ = knobbed(back, 9, 2.6, 86)
    under = spline([(1, 50), (-3, 60), (0, 72), (7, 84), (16, 93), (27, 96), (35, 88), (41, 76), (46, 72 - b * .4), (54, 82 + b * .8), (66, 94 + b * 1.6),
                    (82, 100 + b * 1.4), (97, 97), (105, 84), (103, 68)], closed=False, n=8)
    torso = poly(back + under)
    # legs: near hind (knee, shin back to the hock, the long foot forward on the ground)
    shin = taper([(30, 86), (20, 98), (7, 110)], 11, 6.4, n=6)
    hfoot = taper([(6, 110), (18, 117), (34, 119.4)], 7.4, 4.6, n=6)
    # far hind: only its foot shows, ahead of the near one
    hfoot2 = taper([(30, 112), (42, 117), (54, 119.2)], 6, 4, n=5)
    # near fore: shoulder to elbow (the elbow standing back), forearm down to the paw
    arm = U(taper([(88, 64), (84, 80), (80, 94)], 16, 10, n=6), taper([(80, 94), (88, 106), (99, 115)], 9.4, 6.0, n=6),
            taper([(98, 115), (104, 119), (110, 119.6)], 6.6, 5, n=4))
    # far fore: lifted, reaching, the claws out
    arm2 = U(taper([(98, 70), (100, 84), (101, 96)], 12, 8, n=6), taper([(101, 96), (110, 106), (122, 110)], 7.6, 5.0, n=6),
             taper([(121, 110), (127, 110.6), (132, 112)], 5.4, 4.2, n=4))
    # the tail, whip-thin, down the back of the hill and laid along it behind him
    tail = taper([(4, 46), (-10, 55), (-22, 74), (-31, 98), (-44, 120), (-68, 133), (-96, 141), (-122, 147), (-140, 152), (-147, 150)], 7.4, .5, n=8)
    # hackles: the fur stood up along the nape and the withers, longer when he hisses
    tufts = []
    hk = 1.5 if hiss else 1.0
    for k, (f, l) in enumerate([(0, 5.0), (.13, 8.6), (.3, 6.4), (.42, 9.8), (.6, 7.0), (.77, 4.4), (.92, 6.0)]):
        x = 94 - 34 * f + rr.uniform(-1, 1)
        y = np.interp(x, [60, 66, 77, 86, 95], [36, 34, 30, 35, 44])
        l *= hk * rr.uniform(.9, 1.1)
        tufts.append(taper([(x + 2.6, y + 2.4), (x - 1, y - l * .55), (x - l * .5 - 1, y - l)], 4.4, .3, n=3))
    # belly fur: two ragged tufts hang at the tuck
    belly = [taper([(x, y), (x - 1.6, y + 3.6), (x - 3.2, y + 5.6 + d)], 3.4, .3, n=3) for x, y, d in [(57, 86 + b, .8), (71, 97 + b * 1.4, -.6)]]
    # long hooked claws, three or four to a foot, the reaching paw's spread out
    claws = []
    for (x, y), a, n, spread, L0 in [((110, 119.4), 0.0, 3, .2, 13), ((132, 112), -.05, 4, .3, 14), ((34, 119.4), 0.05, 3, .22, 11), ((54, 119.2), 0.05, 2, .24, 10)]:
        for j in range(n):
            o = j - (n - 1) / 2
            ca = a + o * spread
            l = L0 * (1 - abs(o) * .14) * rr.uniform(.9, 1.08)
            p0 = (x - 2, y - 1.4 + j * .9)
            p1 = (p0[0] + math.cos(ca) * l * .6, p0[1] + math.sin(ca) * l * .6 - .8)
            p2 = (p0[0] + math.cos(ca) * l, p0[1] + math.sin(ca) * l + 3.4)
            claws.append(taper([p0, p1, p2], 2.1 if x > 100 else 1.7, .3, n=5))
    claws = U(*claws)
    ink = U(torso, shin, hfoot, hfoot2, arm, arm2, tail, *tufts, *belly)
    # ---- the light
    # ribs: six, uneven in length, spacing and width, fat near the spine and curving
    # back and down across the flank, the last two short and dying into the black; the
    # breath spreads them and drops their ends
    ribs = []
    for k, (x0, y0, L, w, bow) in enumerate([(89, 48, 30, 3.0, 3.0), (80, 44, 41, 3.8, 3.8), (72.5, 47, 45, 3.3, 2.6), (62, 45, 37, 2.7, 3.6), (55.5, 46, 26, 2.2, 2.0),
                                             (47, 43, 15, 1.6, 2.4)]):
        x0 += -k * b * .7
        L += b * 1.6
        pts = [(x0, y0), (x0 + bow, y0 + L * .4), (x0 + bow * .3, y0 + L * .78), (x0 - 2.4, y0 + L)]
        r_ = sliver(np.array(spline(pts, closed=False, n=6)), w, .55)
        if k == 3:
            r_ = r_.difference(ell(x0 + 2.8, y0 + L * .55, 4, 1.6, 12))
        ribs.append(r_)    # the spine: a nick of light on each knob
    spine = [sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 2.0, 1.0) for x, y in knobs]
    # the shoulder blade's edge and its spine; the haunch's crest and the muscle line
    blade = U(sliver(np.array(spline([(80, 36), (84, 48), (88, 62), (90, 70)], closed=False, n=5)), 3.8, .5),
              sliver(np.array([(73, 38), (76, 47), (80, 56)]), 2.4, .6))
    haunch = U(sliver(np.array(spline([(4, 44), (12, 37), (24, 37), (33, 46), (37, 60), (34, 76), (29, 87)], closed=False, n=6)), 4.0, .4),
               sliver(np.array(spline([(2, 62), (6, 74), (12, 84)], closed=False, n=5)), 2.4, .6),
               sliver(np.array([(22, 97), (14, 103), (8, 108)]), 2.2, .6))
    # the forelegs' sinews, the elbow's point
    sinew = U(sliver(np.array([(84, 97), (91, 106), (97, 112)]), 2.2, .6), sliver(np.array([(86, 68), (84, 80), (82, 90)]), 2.6, .6),
              sliver(np.array([(103, 98), (111, 105), (119, 108)]), 1.8, .6))
    # the nape: the head's cuts running on into the shoulders
    nape = U(sliver(np.array([(92, 46), (86, 54), (82, 64)]), 2.4, .6), sliver(np.array([(98, 52), (95, 62), (93, 70)]), 2.0, .6))
    rings = U(*[gouge(a, b_, w) for a, b_, w in [((-10, 52), (-6, 59), 1.3), ((-25, 73), (-19, 77), 1.1), ((-35, 101), (-29, 102), 1.0), ((-57, 125), (-54, 130), .9), ((-88, 136), (-87, 142), .8)]])
    claw_light = claws
    bone = U(*ribs, *spine, blade, haunch, sinew, nape).intersection(ink.buffer(-.8))
    return U(ink, claws), [('b', bone), ('b', rings.intersection(tail.buffer(-.3))), ('b', claw_light)]


def lean_figure(breath=0.0, pose=None, turn=0.0, crown=True, hiss=False):
    """The title's Lead Rat as one print: the lean body, the HUD head on its neck turned
    `turn` degrees (clockwise on the page, as the figure is cut, facing +x)."""
    ink, light = lean_body_layers(breath, hiss)
    nk = LEAN_NECK
    k = LEAN_K
    ang = LEAN_TILT + turn
    H = head_layers(pose or {})
    to = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, k, k, origin=NECK_H), nk[0] - NECK_H[0], nk[1] - NECK_H[1]), ang, origin=nk)
    H = [(r, to(g)) for r, g in H if not g.is_empty]
    head_ink = U(*[g for r, g in H if r == 'k'])
    # the neck: a hard mass from the withers and the chest up into the skull
    nape = turn_pt((nk[0] - 8, nk[1] - 5), ang, nk)
    throat = turn_pt((nk[0] + 10, nk[1] + 6), ang, nk)
    neck = furred(spline([(nk[0] - 16, nk[1] + 14), nape, (nk[0] + 2, nk[1] - 8), throat, (nk[0] + 12, nk[1] + 22), (nk[0] - 2, nk[1] + 26)]),
                  3.6, 4.0, .9, [(.08, .4)], jitter=.6)
    out = [('k', U(ink, neck))]
    out += [(r, g.difference(head_ink.buffer(.4))) for r, g in light]
    out += H
    if crown:
        cx, cy = to(Point(*CROWN_H)).coords[0]
        out += crown_at(cx, cy, .9, -14 + ang)
    return out


# ------------------------------------------------------------------ the whole rat
def figure(breath=0.0, rear=0.0, pose=None, turn=0.0, red_eye=False, stone=False, gulp=False, crown=False):
    """The Lead Rat as one print. turn: the head's turn about the neck in degrees,
    clockwise on the page as the figure is cut (facing +x)."""
    ink, light = body_layers(breath, rear)
    nk = neck_of(rear)
    k = FIG_K
    H = head_layers(pose or {}, red_eye, stone, gulp)
    to = lambda g: affinity.rotate(affinity.translate(affinity.scale(g, k, k, origin=NECK_H), nk[0] - NECK_H[0], nk[1] - NECK_H[1]), turn, origin=nk)
    H = [(r, to(g)) for r, g in H if not g.is_empty]
    head_ink = U(*[g for r, g in H if r == 'k'])
    # the neck: a furred mass from the shoulders up into the back of the skull, so the
    # black runs through unbroken; its own slivers carry the ruff over the join
    nape = turn_pt((nk[0] - 9, nk[1] - 4), turn, nk)
    throat = turn_pt((nk[0] + 12, nk[1] + 2), turn, nk)
    neck = furred(spline([(nk[0] - 20, nk[1] + 18), nape, (nk[0] + 2, nk[1] - 9), throat, (nk[0] + 18, nk[1] + 20), (nk[0], nk[1] + 26)]),
                  4.6, 4.4, .9, [(.08, .5)], jitter=.6)
    neck_cuts = U(gouge(turn_pt((nk[0] - 2, nk[1] - 6), turn, nk), (nk[0] - 12, nk[1] + 10), 2.2, -1.2),
                  gouge(turn_pt((nk[0] + 6, nk[1] - 4), turn, nk), (nk[0] - 1, nk[1] + 14), 1.8, -.8))
    out = [('k', U(ink, neck))]
    out += [(r, g.difference(head_ink.buffer(.4))) for r, g in light]
    out.append(('b', neck_cuts.intersection(U(ink, neck).buffer(-.8)).difference(head_ink.buffer(.4))))
    out += H
    if crown:
        cx, cy = to(Point(*CROWN_H)).coords[0]
        out += crown_at(cx, cy, .92, -14 + turn)
    return out
