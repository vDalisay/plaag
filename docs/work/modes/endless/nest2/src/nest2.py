"""The Nest as a skill tree: the rats' warren under the street seen in section, its
tunnels the paths and its chambers the upgrades. Cut with the picker's kit.

    python -B nest2.py           writes scripts/ui/nest/nest_cuts.gd
    python -B nest2.py sheet OUT  a contact sheet of the icons and the hub (PIL)

The tree is laid out in tree units, x = 0 its middle, y = 0 the top of the page,
TW wide and 720 tall; nest_page.gd scales it to the room right of the words.

ground   the uncut earth under the street: cobbles in section on top, strata knife
         lines, stones, old bones and roots, and black clearings where the tree is
         (the chambers and the tunnels are drawn on them at runtime, by state)
hub      the Lead Rat's chamber under the shaft: a bone hollow, the crowned rat on
         a seat of skulls
i_<id>   the icon of each of the eighteen boosts (cut in icons.py), round (50, 50)
trun0-3  the tunnel rats' gallop, tdig0-1 their dig (icons.py), rump at x = 0 and
         nose at x = 100

NODES gives every boost its place and its parent (the prerequisite); PATHS the
tunnel from the parent (or the hub) to it, as points. Five branches, left to right:
the Larder (3), the Brood (5), the Throne (4), the Bone Heap (4), the Ossuary (2)."""
import os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'picker', 'src'))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'playtest4', 'menus', 'src'))
from kit import *
from shapely.geometry import Polygon, LineString, Point
from shapely.ops import unary_union
import kit
import rats as R_
import things as T_
import deep as D_
sys.path.insert(0, HERE)
import icons as I_

ART = {}
TW, TH = 880.0, 720.0
STREET = 46.0
HUB = (0.0, 138.0)
HUB_R = 46.0
NODE_R = 31.0

# id: (x, y, parent ("" = the hub))
NODES = {
    # the Larder: Magnet, then Growth and Greed (its root high, so its tunnel runs over Might)
    'magnet': (-366, 232, ''), 'growth': (-416, 352, 'magnet'), 'greed': (-318, 372, 'magnet'),
    # the Brood: Might, then Area and Duration; Area, Cooldown, Amount down the deep end
    'might': (-186, 300, ''), 'area': (-236, 420, 'might'), 'duration': (-120, 424, 'might'),
    'cooldown': (-214, 540, 'area'), 'amount': (-248, 652, 'cooldown'),
    # the Throne: Max Health, then Move Speed; Armour, then Recovery
    'max_health': (2, 278, ''), 'move_speed': (-30, 402, 'max_health'), 'armour': (64, 406, 'max_health'), 'recovery': (40, 530, 'armour'),
    # the Bone Heap: Reroll, then Banish and Skip; Banish, then Luck
    'reroll': (188, 266, ''), 'banish': (156, 392, 'reroll'), 'skip': (250, 392, 'reroll'), 'luck': (140, 516, 'banish'),
    # the Ossuary: Curse, then Revival
    'curse': (364, 240, ''), 'revival': (390, 380, 'curse'),
}
# A tunnel's middle lifted this many units (the long root tunnels clear the chambers under them).
LIFT = {'magnet': 14.0, 'curse': 40.0, 'reroll': 6.0}


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def piece(box, rimmed=False):
    def wrap(f):
        ART[f.__name__] = (box, f, rimmed)
        return f
    return wrap


MOT = {}
for _m in (R_, T_, D_):
    MOT.update(_m.MOTIFS)


def mot(name, x=50, y=50, s=1.0, rot=0, fl=False):
    L = MOT[name]()
    if fl:
        L = [(r, flip(g)) for r, g in L]
    return ML(L, s, s, rot, x - 50, y - 50)


# ------------------------------------------------------------------ the paths
def tunnel_points(a, b, seed, lift=None):
    """From a to b, sagging and wandering a little, as rats dig: points every ~6 units.
    `lift` replaces the random bend: the middle raised that many units."""
    reseed(seed)
    ax, ay = a
    bx, by = b
    mx, my = (ax + bx) / 2, (ay + by) / 2
    dx, dy = bx - ax, by - ay
    L = math.hypot(dx, dy)
    nx, ny = -dy / L, dx / L
    bend = R.uniform(-.12, .12) * L
    c = (mx + nx * bend, my + ny * bend + L * .06)
    if lift is not None:
        c = (mx, my + L * .06 - lift)
    pts = []
    n = max(6, int(L / 6))
    ph = R.uniform(0, 6)
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 2 * ax + 2 * (1 - t) * t * c[0] + t * t * bx
        y = (1 - t) ** 2 * ay + 2 * (1 - t) * t * c[1] + t * t * by
        w = math.sin(t * math.pi) * (1.8 * math.sin(t * 9 + ph) + 1.0 * math.sin(t * 23 + ph * 2))
        pts.append((x + nx * w, y + ny * w))
    return pts


def start_of(nid):
    p = NODES[nid][2]
    if p == '':
        return HUB
    return NODES[p][:2]


PATHS = {}
for _i, _id in enumerate(NODES):
    a = start_of(_id)
    b = NODES[_id][:2]
    PATHS[_id] = tunnel_points(a, b, 700 + _i, LIFT.get(_id))
SHAFT = tunnel_points((26, STREET - 4), (HUB[0] + 6, HUB[1] - HUB_R + 6), 690)


# ------------------------------------------------------------------ the ground
def noise(x, y, k=0):
    return .5 + .25 * math.sin(x * .031 + y * .017 + k) + .25 * math.sin(x * .011 - y * .043 + 2.1 * k)


def clearing():
    """Where the tree is: black, the strata stopping short of it, ragged."""
    parts = [ell(HUB[0], HUB[1], HUB_R + 12, HUB_R + 10, 0, 30)]
    for nid, (x, y, _) in NODES.items():
        parts.append(ell(x, y, NODE_R + 12, NODE_R + 11, 0, 26))
        # under each chamber the rank tallies
        parts.append(P_((x - 30, y + NODE_R + 2), (x + 30, y + NODE_R + 2), (x + 30, y + NODE_R + 22), (x - 30, y + NODE_R + 22)))
    for pts in list(PATHS.values()) + [SHAFT]:
        parts.append(LineString(pts).buffer(11.5, cap_style=1))
    c = U(*parts)
    reseed(611)
    bites = []
    ring = c.boundary
    for g in polys(c):
        r = g.exterior
        s = 0.0
        while s < r.length:
            p = r.interpolate(s)
            if R.random() < .5:
                bites.append(ell(p.x, p.y, R.uniform(3, 7), R.uniform(2, 4.5), R.uniform(-30, 30), 10))
            s += R.uniform(8, 22)
    return U(c, *bites)


def strata(earth, seed):
    reseed(seed)
    out = []
    y = STREET + 12.0
    k = 0
    while y < TH + 10:
        x = -TW / 2 - 40 + R.uniform(0, 30)
        gap = 5.0 + (y / TH) * 3.0
        while x < TW / 2 + 40:
            l = R.uniform(24, 130)
            dip = math.sin(x * .006 + k * .7) * 3.5 + math.sin(x * .021 + k) * 1.2
            n = noise(x, y)
            w = (1.0 + 1.1 * n) * R.uniform(.8, 1.15)
            if R.random() < .82:
                out.append(gouge((x, y + dip), (x + l, y + dip + R.uniform(-2.2, 2.2)), w, R.uniform(-1.6, 1.6)))
            x += l + R.uniform(4, 16)
        y += gap * R.uniform(.8, 1.25)
        k += 1
    return U(*out).intersection(earth)


def stones(earth, seed, n=40):
    reseed(seed)
    ink, lids = [], []
    tries = 0
    while len(ink) < n and tries < 3000:
        tries += 1
        x, y = R.uniform(-TW / 2, TW / 2), R.uniform(80, TH - 8)
        r = R.uniform(3.5, 9.0) * (1.3 if y > 460 else 1)
        st = S((x - r * 1.5, y), (x - r, y - r * .9), (x + r * .4, y - r), (x + r * 1.5, y - r * .3), (x + r * 1.2, y + r * .7), (x - r * .4, y + r))
        if not earth.buffer(-5).contains(st) or any(st.distance(o) < 12 for o in ink):
            continue
        ink.append(st)
        lids.append(gouge((x - r * 1.0, y - r * .5), (x + r * 1.1, y - r * .45), r * .34, -r * .25).intersection(st.buffer(-1.2)))
    return U(*ink), U(*lids)


def buried(earth):
    out = []
    for name, x, y, s, rot in [('skull', -430, 452, .22, -20), ('bone', -268, 300, .26, 30), ('bone', 92, 300, .22, -50), ('ribs', -90, 600, .26, 80),
                               ('bone', -300, 650, .22, 70), ('skull', 300, 400, .2, 15), ('bone', 40, 640, .26, 10), ('skull', 260, 640, .17, -35),
                               ('bone', -90, 170, .2, -20), ('skull', 128, 150, .18, 12), ('bone', 430, 470, .22, 60), ('bone', -440, 600, .2, -40)]:
        f = {'skull': T_.skull, 'bone': T_.bone, 'ribs': T_.ribs}[name]
        L = ML(f(), s, s, rot, x - 50, y - 50)
        g = U(*[gg for _, gg in L])
        if earth.buffer(-4).contains(g):
            out.append(L)
    return out


def roots(seed):
    reseed(seed)
    out = []
    for x0 in [-420, -350, -300, -230, -120, -70, 70, 150, 240, 300, 380, 430]:
        x = x0 + R.uniform(-10, 10)
        pts = [(x, STREET - 6)]
        y = STREET - 6
        for k in range(R.randint(3, 6)):
            y += R.uniform(14, 30)
            x += R.uniform(-12, 12)
            pts.append((x, y))
        out.append(taper(pts, R.uniform(4.0, 6.5), .5, n=8))
        for j in range(R.randint(1, 3)):
            a = pts[R.randint(1, len(pts) - 2)]
            b = (a[0] + R.uniform(-28, 28), a[1] + R.uniform(12, 36))
            out.append(taper([a, ((a[0] + b[0]) / 2 + R.uniform(-6, 6), (a[1] + b[1]) / 2), b], 2.6, .3, n=6))
    return U(*out)


def cobbles(seed):
    reseed(seed)
    stones_, lids, rub = [], [], []
    for i in range(160):
        x, y = R.uniform(-TW / 2 - 40, TW / 2 + 40), R.uniform(STREET - 30, STREET + 2)
        rub.append(ell(x, y, R.uniform(2, 5), R.uniform(1.3, 2.8), R.uniform(-40, 40), 7))
    x = -TW / 2 - 40
    while x < TW / 2 + 40:
        w = R.uniform(28, 48)
        h = R.uniform(17, 23)
        y0 = STREET - 26 + R.uniform(-2, 2)
        st = S((x + 3, y0 + 2, 'c'), (x + w * .5, y0 - 1.5), (x + w - 3, y0 + 1, 'c'), (x + w - 1, y0 + h * .6), (x + w - 4, y0 + h, 'c'), (x + w * .5, y0 + h + 1.5), (x + 4, y0 + h - .5, 'c'), (x + 1, y0 + h * .5))
        stones_.append(st)
        if R.random() < .7:
            a = R.uniform(.08, .4)
            b = min(.92, a + R.uniform(.25, .6))
            lids.append(gouge((x + w * a, y0 + 3.4 + R.uniform(-.6, .8)), (x + w * b, y0 + 2.6 + R.uniform(-.6, .8)), R.uniform(1.6, 3.2), -1.1))
        x += w + R.uniform(3, 6)
    return U(*stones_), U(*lids), U(*rub)


def edge_block(seed):
    """The block of earth: its sides torn so it never ends in a straight line."""
    reseed(seed)
    left, right = [], []
    y = STREET - 30
    while y < TH + 30:
        left.append((-TW / 2 - 30 + R.uniform(-14, 10) + (20 if R.random() < .2 else 0), y))
        right.append((TW / 2 + 30 + R.uniform(-10, 14) - (20 if R.random() < .2 else 0), y))
        y += R.uniform(10, 34)
    return poly(left + [(-TW / 2 - 30, TH + 40), (TW / 2 + 30, TH + 40)] + right[::-1])


@piece([-TW / 2 - 60, 0, TW + 120, TH])
def ground():
    block = edge_block(600)
    clear = clearing()
    earth = block.difference(clear)
    soil = earth.difference(P_((-900, -10), (900, -10), (900, STREET + 4), (-900, STREET + 4)))
    st_ink, st_lids = stones(soil.difference(clear.buffer(6)), 602)
    bones_ = buried(soil.difference(clear.buffer(6)))
    keep_off = U(*[U(*[g for _, g in L]).buffer(2.4) for L in bones_]) if bones_ else Polygon()
    rts = roots(603).intersection(block).difference(clear.buffer(2)).difference(P_((-900, -10), (900, -10), (900, STREET - 4), (-900, STREET - 4)))
    lines = strata(soil.difference(st_ink.buffer(2.5)).difference(rts.buffer(1.8)), 601).difference(keep_off)
    sett, sett_lids, rubble = cobbles(604)
    rubble = rubble.intersection(block).difference(sett.buffer(1.2)).difference(LineString(SHAFT).buffer(12))
    sett = sett.intersection(block).difference(LineString(SHAFT).buffer(12))
    root_cuts = hatch(rts.buffer(-.9), 84, 7, 1.0, 0, None, 0, .6, 608)
    out = [('g', lines), ('k', st_ink), ('g', st_lids)]
    for L in bones_:
        out += [('k', U(*[g for _, g in L]).buffer(1.2))] + [('g' if r == 'b' else r, g) for r, g in L if r != 'r']
    out += [('k', rts), ('g', root_cuts), ('g', rubble), ('k', sett), ('b', sett_lids.intersection(sett))]
    return out


# ------------------------------------------------------------------ the hub
@piece([-80, 60, 160, 160])
def hub():
    """The Lead Rat's chamber: a hollow cut out of the black (bone), and in it the
    crowned rat, black, on a seat of skulls."""
    reseed(620)
    cx, cy = HUB
    pts = []
    for i in range(22):
        a = math.tau * i / 22
        r = HUB_R * (1 + .06 * math.sin(a * 3 + 1) + R.uniform(-.04, .04))
        pts.append((cx + math.cos(a) * r * 1.12, cy + math.sin(a) * r * .92))
    hollow = poly(pts)
    # knife lines across the bottom of the hollow: its floor in shadow
    floor = []
    for k in range(5):
        y = cy + 14 + k * 5.2
        floor.append(gouge((cx - 60, y + R.uniform(-1, 1)), (cx + 60, y + R.uniform(-1, 1)), 1.4 + k * .5, R.uniform(-1, 1)))
    floor = U(*floor).intersection(hollow)
    seat = []
    for nm, x, y, s, rot in [('skull', -30, 32, .26, -12), ('skull', -10, 36, .28, 4), ('skull', 12, 34, .26, 10), ('bone', 0, 26, .46, 84), ('skull', 30, 36, .22, -8), ('bone', -34, 24, .34, -30)]:
        seat += mot(nm, cx + x, cy + y, s, rot)
    king = mot('rat_rear', cx + 2, cy - 4, .62, 0, True) + mot('crown', cx + 4, cy - 34, .3)
    inside = hollow.buffer(-1.5)
    return [('b', hollow)] + [(r, g.intersection(inside)) for r, g in [('k', floor)] + seat + king]


# ------------------------------------------------------------------ the icons
# One a boost, cut in icons.py; the bone mark beside the Bones held; the tunnel rats.
for _k, _f in I_.ICONS.items():
    def _mk(f=_f):
        return f()
    _mk.__name__ = 'i_' + _k
    piece([-10, -10, 120, 120], True)(_mk)


@piece([-10, -10, 120, 120], True)
def i_bonemark():
    return mot('bone', 50, 50, 1.0, 30)


# The tunnel rats, the Colony Adult's build in profile: four drawings of the gallop and
# two of the dig. Rump at x = 0, nose at x = 100, the belly on y = 0.
RAT_BOX = [-112, -70, 232, 128]
for _k, _p in enumerate(I_.GALLOP):
    def _mk(p=_p, k=_k):
        return I_.tunnel_rat(p, 41 + k)
    _mk.__name__ = 'trun%d' % _k
    piece(RAT_BOX, True)(_mk)
for _k, _p in enumerate(I_.DIG):
    def _mk(p=_p, k=_k):
        return I_.tunnel_rat(p, 51 + k)
    _mk.__name__ = 'tdig%d' % _k
    piece(RAT_BOX, True)(_mk)


# ------------------------------------------------------------------ export
def build(name):
    box, f, rimmed = ART[name]
    layers = f()
    out = []
    if rimmed:
        out.append(('h', rim([(0, unary_union([g for _, g in layers]).buffer(-.95).buffer(.95))], 1.9).simplify(.3)))
    for r, g in layers:
        out.append((r, knife(g, .12, .16) if r != 'h' else g))
    return box, out


def export():
    dest = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..', '..', '..', 'scripts', 'ui', 'nest', 'nest_cuts.gd'))
    L = ['## Generated by docs/work/modes/endless/nest2/src/nest2.py: the Nest as a skill tree,',
         '## its cut pieces as SVG paths. A piece is [box x, y, w, h, [[role, path], ...]].',
         '## Roles: k ink, b bone, r red, y crown, d dark, g grey, h the bone rim under a small thing.',
         'extends RefCounted', '', 'const ART := {']
    for name in ART:
        box, layers = build(name)
        d = '[%s, [' % ', '.join('%g' % v for v in box)
        d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
        L.append('\t"%s": %s]],' % (name, d))
        print(name, len(L[-1]))
    L.append('}')
    L.append('')
    L.append('## The tree: %g units wide (x = 0 its middle), the page\'s 720 tall.' % TW)
    L.append('const TW := %.1f' % TW)
    L.append('const STREET := %.1f' % STREET)
    L.append('const HUB := Vector2(%.1f, %.1f)' % HUB)
    L.append('const HUB_R := %.1f' % HUB_R)
    L.append('const NODE_R := %.1f' % NODE_R)
    L.append('## Each upgrade\'s chamber: [x, y, parent ("" the hub)].')
    L.append('const NODES := {')
    for k, (x, y, p) in NODES.items():
        L.append('\t"%s": [%.1f, %.1f, "%s"],' % (k, x, y, p))
    L.append('}')
    L.append('## The tunnel to each chamber from its parent (or the hub): x, y, x, y ...')
    L.append('const PATHS := {')
    for k, pts in PATHS.items():
        L.append('\t"%s": [%s],' % (k, ', '.join('%.1f, %.1f' % (x, y) for x, y in pts)))
    L.append('}')
    L.append('const SHAFT := [%s]' % ', '.join('%.1f, %.1f' % (x, y) for x, y in SHAFT))
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    open(dest, 'w', newline='\n').write('\n'.join(L) + '\n')
    print(dest, os.path.getsize(dest))


def sheet(out):
    sys.path.insert(0, HERE)
    from draw import render, sheet as sh
    cells = []
    for name in ART:
        if not name.startswith(('i_', 'trun', 'tdig')) and name != 'hub':
            continue
        box, layers = build(name)
        for dim in ([0, 1, 3] if name.startswith('i_') else [0]):
            cells.append(('%s d%d' % (name, dim), render(box, layers, 1.2, dim)))
    sh(out, cells, cell=150, cols=9)


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'sheet':
        sheet(sys.argv[2])
    else:
        export()
