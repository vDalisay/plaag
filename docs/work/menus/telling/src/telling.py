"""The Telling, cut like the cards (decision 18 of docs/plan/feel-and-telling.md; the story,
the camera and the beats are decisions 15-17). One camera locked on the Starstone, which
holds one place on the screen (STONE_AT, a little above the middle) at one size across
every cut, while the world changes round it in match cuts.

Every picture is cut from the hand's recipe (the Perk emblems, docs/work/modes/endless/
picker/src): big flat fields of bone and ink, about half of each; a bone field with a black
figure on it, or a black field with a bone one. Detail is a few placed gouges: fur along a
silhouette's edge, folds, flame tongues, sawtooth on a cut edge, short strokes radiating
round a bright field (the cards' frame cut, `carve`). A sky or a ground is a flat field with
a handful of cuts; nothing is filled with an all-over tone. Red is the stone, eyes and
blood only.

    python -B telling.py          writes scripts/ui/menus/story_cuts.gd (the Telling) and
                                  scripts/ui/menus/lean_cuts.gd (the title's Lead Rat,
                                  unchanged: its code is at the foot of this file)
    python -B look.py ...         previews without the engine (see look.py)

Beats, in story order (story.gd tells them; Run keeps which earned ones are reached):
  star (cold)  the star falls, burning, over a town under a lit bank of cloud
  crown        the forge's mouth: the stone held in tongs, set in the crown, hammered
  kneel        the King kneels before the great window; the kings bow in the side lights
  daughter     the King against her burning sky, the keep and its smoke behind
  rope         the King hanged against the moon
  crows        dawn: a crow on his shoulder at his eyes
  mud (cold)   the crown falls through the night into the moonlit mud; the stone thrown out
  bite (cold)  the lean rat bites down on the stone and its eyes take the red

The stone keeps one size (1.0) and one place through every cut: the crown in the forge is
the crown on the King's head at the same size, so the forge cuts to the kneel on it. Only
inside the mud does the camera come down to the ground with it (1.0 to MUD_S), and the bite
keeps MUD_S.

Units: page units, 720 to the screen's height, x = 0 at its middle. Every piece is cut
with the stone's middle at (0, 0) where it touches the stone, and every drawing of a beat
places pieces relative to the stone; story.gd adds STONE_AT. A 21:9 screen shows x from
-860 to 860, a 16:9 one -640 to 640, so every world is cut to 960 and more.

A piece is (box, layers): box [x, y, w, h] in its own units, layers (role, geometry) in
order. Roles: k ink, b bone, r red (and, for the title's Rat King only, y its crown)."""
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
import kit
import crows as CR
from title_cuts import sliver, Bough

ART = {}          # name -> (box, function returning layers, which file)
BEATS = {}        # beat -> dict(len, hold, frames)
ORDER = ['star', 'crown', 'kneel', 'daughter', 'rope', 'crows', 'mud', 'bite']
COLD = ['star', 'mud', 'bite']
STONE_AT = (0.0, 300.0)
STEP = 1.0 / 12.0


def piece(name, box, dest='story'):
    def wrap(f):
        ART[name] = (box, f, dest)
        return f
    return wrap


def register(name, box, f, dest='story'):
    ART[name] = (box, f, dest)


def clip(v, a=0.0, b=1.0):
    return max(a, min(b, v))


def smooth(a, b, v):
    t = clip((v - a) / (b - a))
    return t * t * (3 - 2 * t)


def turn_pt(p, deg, o=(0, 0)):
    """p turned `deg` degrees about o, clockwise on the page (shapely's sense)."""
    a = math.radians(deg)
    x, y = p[0] - o[0], p[1] - o[1]
    return (o[0] + x * math.cos(a) - y * math.sin(a), o[1] + x * math.sin(a) + y * math.cos(a))


def moved(layers, s=1.0, rot=0.0, dx=0.0, dy=0.0, flipx=False, o=(0, 0)):
    """Layers flipped in x about o, scaled and turned there, then moved."""
    out = []
    for r, g in layers:
        if g.is_empty:
            continue
        if flipx:
            g = affinity.scale(g, -1, 1, origin=o)
        if s != 1:
            g = affinity.scale(g, s, s, origin=o)
        if rot:
            g = affinity.rotate(g, rot, origin=o)
        out.append((r, affinity.translate(g, dx, dy)))
    return out


def ink_of(layers):
    return U(*[g for r, g in layers if r == 'k'])


def sl(pts, w, prof=.55, n=6):
    """A cut along a spline through pts, w at its fattest, tapering to nothing at both ends."""
    return sliver(np.array(spline(pts, closed=False, n=n)), w, prof)


# ------------------------------------------------------------------ the cards' cut
# A card's window is a seventh of the screen high and its frame's strokes are cut for it;
# a scene's field fills the screen, so its strokes are the same cut this much bigger (or
# they turn to a fringe of grass).
CARVE = 2.2


def carve(field, seed, into=None, step=7.2, long=(18.0, 30.0), short=(10.0, 17.0), w=2.6, skip=0.0, off=4.0, k=CARVE, where=None, lean=0.0, close=40.0):
    """The cards' frame cut (picker frames.carve): short gouges radiating out of a bright
    `field` into the black round it, every `step` along its edge, long and short in turn,
    one left out now and then (`skip`). `where(x, y)` keeps them to part of the edge;
    `into` clips them to the black they may cut. They radiate from the field's edge with
    its notches filled (`close`), so they never cross in a crook of it."""
    r = random.Random(seed)
    out = []
    edge = field.buffer(close + off * k, 16).buffer(-close, 16).simplify(1.0)
    for p in polys(edge):
        ring = p.exterior
        ln = ring.length
        s = r.uniform(0, step * k)
        i = 0
        while s < ln:
            a = np.array(ring.interpolate(s).coords[0])
            b = np.array(ring.interpolate((s + .8) % ln).coords[0])
            t = b - a
            t /= max(1e-6, np.linalg.norm(t))
            n = np.array([t[1], -t[0]])
            if p.contains(Point(*(a + n * 1.2))):
                n = -n
            if r.random() >= skip and (where is None or where(a[0], a[1])):
                l = (r.uniform(*short) if i % 2 else r.uniform(*long)) * k
                d = n + t * lean
                d = d / np.linalg.norm(d)
                out.append(gouge(tuple(a), tuple(a + d * l), w * k * r.uniform(.85, 1.15), r.uniform(-.6, .6)))
            s += step * k * r.uniform(.8, 1.25)
            i += 1
    g = U(*out) if out else Polygon()
    if into is not None:
        g = g.intersection(into)
    return g.difference(field.buffer(1.0))


def saw(pts, depth, width, seed, flip=False, vary=(.55, 1.35), gap=(0.0, 0.0), lean=0.0):
    """Sawtooth teeth along an open line, on its left going along it (on the page, up when
    it runs to +x; the other side when `flip`): uneven, the cards' cut edge."""
    r = random.Random(seed)
    L = LineString(pts)
    out = []
    s = r.uniform(0, width * .5)
    while s < L.length - 1:
        wv = width * r.uniform(.7, 1.3)
        a = np.array(L.interpolate(s).coords[0])
        b = np.array(L.interpolate(min(L.length, s + wv)).coords[0])
        m = (a + b) / 2
        t = b - a
        t /= max(1e-6, np.linalg.norm(t))
        n = np.array([t[1], -t[0]]) * (-1 if flip else 1)
        tip = m + n * depth * r.uniform(*vary) + t * wv * (lean + r.uniform(-.2, .2))
        out.append(P_(tuple(a - n * 1.5), tuple(tip), tuple(b - n * 1.5)))
        s += wv + r.uniform(*gap)
    return U(*out)


def streak(a, b, w, bow=0.0):
    """One long cut, pointed at both ends: a cloud, a furrow, a bar of light."""
    return gouge(a, b, w, bow, 16)


def scallops(top, x0, x1, seed, rad=(46.0, 104.0), rows=2, w=4.6, skip=.25):
    """A bank of cloud cut as the cards cut theirs (Black Bile, House Clouds, Miasma): a row
    of round lobes standing on the line top(x), and under them a row or two of arcs, the
    tops of the lobes behind, bowed up. Returns (lobes, arcs); the caller fills under the
    lobes and clips the arcs to the bank."""
    r = random.Random(seed)
    lobes = []
    x = x0 - rad[1]
    while x < x1 + rad[1]:
        rr = r.uniform(*rad)
        lobes.append((x, top(x) + rr, rr))
        x += rr * r.uniform(1.0, 1.45)
    bank = U(*[Point(x, y).buffer(rr, 48) for x, y, rr in lobes])
    arcs = []
    for row in range(1, rows + 1):
        for i, (x, y, rr) in enumerate(lobes):
            if r.random() < skip:
                continue
            R = rr * r.uniform(.72, 1.0)
            cx = x + rr * r.uniform(.45, .7) * (1 if (i + row) % 2 else -1)
            cy = y + rr * r.uniform(.75, .95) * row
            a0, a1 = math.pi + r.uniform(.3, .6), 2 * math.pi - r.uniform(.3, .6)
            pts = [(cx + R * math.cos(a), cy + R * math.sin(a)) for a in np.linspace(a0, a1, 9)]
            arcs.append(sliver(np.array(pts), w * r.uniform(.8, 1.2), .5))
    return bank, U(*arcs)


def edge_of(f, x0, x1, n=120):
    return [(x, f(x)) for x in np.linspace(x0, x1, n)]


def halo(g, w=1.6):
    """The cards' rim round a figure: bone printed under its ink, so it stands off the black."""
    return g.buffer(w, join_style=1)


def nick_star(x, y, s, seed):
    """A star cut with four uneven strokes, never a cross of equal arms."""
    r = random.Random(seed)
    arms = []
    a0 = r.uniform(0, math.pi / 2)
    for k in range(4):
        a = a0 + k * math.pi / 2 + r.uniform(-.25, .25)
        l = s * r.uniform(.55, 1.5) * (1.6 if k == 0 else 1.0)
        arms.append(gouge((x, y), (x + math.cos(a) * l, y + math.sin(a) * l), max(.9, s * .32), r.uniform(-.3, .3)))
    return U(ell(x, y, max(.8, s * .22)), *arms)


def tongue(x, y, h, w, lean, curl, phase, seed):
    """A tongue of fire standing on (x, y), h high: a body that sways as it climbs and
    thins to a point, a smaller tongue torn off its side. Returns the body."""
    r = random.Random(seed)
    line = [(x + lean * h * t + curl * w * math.sin(t * math.pi * 1.4 + phase), y - h * t) for t in np.linspace(0, 1, 8)]
    body = taper(line, w, .4, n=6)
    t0 = r.uniform(.3, .5)
    bx, by = x + lean * h * t0 + curl * w * math.sin(t0 * math.pi * 1.4 + phase), y - h * t0
    side = 1 if r.random() < .5 else -1
    twig = taper([(bx, by), (bx + side * w * .5, by - h * .18), (bx + side * w * .7 + lean * h * .2, by - h * .42)], w * .38, .3, n=5)
    return U(body, twig, ell(x, y, w * .55, w * .2))


def fire(spots, seed, k, rim=2.6, licks=True):
    """Tongues of fire the cards' way without the red: bone tongues, black rimmed, a black
    lick cut up the biggest. spots: (x, y, h, w, lean). Returns (rim, bone, licks)."""
    r = random.Random(seed + 17 * k)
    bodies, cuts = [], []
    for j, (x, y, h, w, lean) in enumerate(spots):
        h *= r.uniform(.85, 1.15)
        b = tongue(x, y, h, w, lean + r.uniform(-.06, .06), r.uniform(.4, .8), k * 2.1 + j, seed + 10 * k + j)
        bodies.append(b)
        if licks and h > 70:
            cx = x + lean * h * .3 + r.uniform(-.15, .15) * w
            cuts.append(sl([(cx, y - h * .1), (cx + lean * h * .3 + r.uniform(-3, 3), y - h * .38), (cx + lean * h * .5, y - h * .62)], w * .22, .45))
    body = U(*bodies)
    return body.buffer(rim), body, U(*cuts).intersection(body.buffer(-1.5)) if cuts else Polygon()


# ------------------------------------------------------------------ the stone
# The Starstone as the loading ring and the death cut it (loading.STONE): a lump of red,
# a black rim, a bone heart along its upper face. One size and one place in every beat;
# story.gd draws it at STONE_AT between the world and whatever closes on it.
STONE = [(-17, 3), (-9, 9), (-2, 15), (9, 10), (15, 2), (11, -5), (4, -13), (-7, -10), (-12, -4)]
ST_K = 0.86


def stone_shape():
    return affinity.scale(P_(*STONE), ST_K, ST_K, origin=(0, 0))


@piece('t_stone', [-24, -24, 48, 48])
def t_stone():
    st = stone_shape()
    heart = affinity.scale(gouge((-10, -6), (6, 6), 3.2, -1.6), ST_K, ST_K, origin=(0, 0))
    return [('k', st.buffer(3.0)), ('r', st), ('b', heart.intersection(st.buffer(-1.3)))]


# ================================================================== 1. the star falls
# The stone falls down and to the left, burning; the camera falls with it, so the sky
# drifts up and to the right and the land comes up from under the page. The night is
# black with a handful of cloud cuts; low down a bank of cloud the star lights is one
# bone field, the town and its hills black on it.
FALL = np.array([-0.86, 0.51])
STAR_LEN = 3.8
STAR_SPEED = 52.0          # page units a second the land moves past
STAR_SKY = 0.35            # the sky's share of it
LAND0 = (-160.0, 300.0)    # the land piece's origin (its horizon's middle) at the start


def ground1(x):
    return 22 * math.sin(x * .0061 + 1.1) + 12 * math.sin(x * .017 + .4) - 52 * math.exp(-((x - 420) / 170) ** 2) - 70 * math.exp(-((x + 560) / 120) ** 2)


def bank1(x):
    """The lit bank's torn top: higher behind the town."""
    return (-252 + 24 * math.sin(x * .0047 + .8) + 13 * math.sin(x * .017 + 2.1) + 6 * math.sin(x * .061)
            - 44 * math.exp(-((x - 400) / 210) ** 2) - 20 * math.exp(-((x + 560) / 160) ** 2))


def fir(x, gy, h, seed):
    """A fir, black: tiers that hang and lift, uneven, a spire on top."""
    r = random.Random(seed)
    pts = [(x - h * .2, gy)]
    for j in range(5):
        f = j / 5
        pts += [(x - h * (.24 - .17 * f) - r.uniform(1, 4), gy - h * (f + .1)), (x - h * .05, gy - h * (f + .16))]
    pts += [(x, gy - h * 1.1)]
    for j in range(5)[::-1]:
        f = j / 5
        pts += [(x + h * .05, gy - h * (f + .16)), (x + h * (.24 - .17 * f) + r.uniform(1, 4), gy - h * (f + .1))]
    pts += [(x + h * .2, gy)]
    return P_(*pts)


def gibbet(x, gy, s, seed):
    """A gibbet on its hill: a post, an arm, a cage hanging with what is left in it, a
    crow on the arm. Black; returns (ink, light)."""
    post = U(taper([(x, gy + 4), (x + 1, gy - 92 * s)], 6 * s, 4.4 * s, n=3),
             taper([(x - 3 * s, gy - 88 * s), (x + 46 * s, gy - 92 * s)], 4.6 * s, 3.6 * s, n=3),
             taper([(x + 2, gy - 64 * s), (x + 22 * s, gy - 88 * s)], 3 * s, 2.4 * s, n=3))
    cx = x + 38 * s
    chain = taper([(cx, gy - 90 * s), (cx + 1, gy - 74 * s)], 1.6 * s, 1.4 * s, n=3)
    cage = S((cx - 9 * s, gy - 72 * s), (cx, gy - 76 * s), (cx + 9 * s, gy - 70 * s), (cx + 8 * s, gy - 40 * s), (cx + 1, gy - 34 * s), (cx - 8 * s, gy - 42 * s))
    legs = U(taper([(cx - 3 * s, gy - 40 * s), (cx - 5 * s, gy - 22 * s)], 2.6 * s, 1.6 * s, n=3), taper([(cx + 2 * s, gy - 40 * s), (cx + 3 * s, gy - 24 * s)], 2.4 * s, 1.4 * s, n=3))
    crow_ = U(S((x + 6 * s, gy - 95 * s), (x + 12 * s, gy - 101 * s), (x + 18 * s, gy - 99 * s), (x + 16 * s, gy - 94 * s)),
              P_((x + 18 * s, gy - 100 * s), (x + 24 * s, gy - 99 * s), (x + 18 * s, gy - 97 * s)), P_((x + 7 * s, gy - 96 * s), (x - 2 * s, gy - 92 * s), (x + 6 * s, gy - 94 * s)))
    bars = U(*[gouge((cx - 6 * s + j * 4.6 * s, gy - 69 * s), (cx - 5 * s + j * 4.2 * s, gy - 44 * s), 1.6 * s, .3) for j in range(4)])
    return U(post, chain, cage, legs, crow_), bars.intersection(cage.buffer(-1.5))


@piece('t_star_land', [-1260, -320, 2420, 680])
def t_star_land():
    """The land the star falls toward, in its own units: the horizon's middle at (0, 0).
    A bank of cloud lit by the star, one bone field, its top a row of the cards' lobes with
    their arcs; on it the black hills, a gibbet on the left hill, a walled town crowded
    under its church on the right, firs; lit windows; a few furrows caught on the near
    slopes. (The cards' radiating strokes are left off it: along a long level edge they
    stand up like grass.)"""
    reseed(2101)
    xs = np.linspace(-1260, 1160, 300)
    land = poly([(x, ground1(x)) for x in xs] + [(1160, 360), (-1260, 360)])
    lobes, arcs = scallops(bank1, -1260, 1160, 2102, rad=(56, 126), rows=2, w=5.4)
    band = U(lobes, poly([(x, bank1(x) + 70) for x in xs] + [(1160, 60), (-1260, 60)])).intersection(P_((-1260, -320), (1160, -320), (1160, 60), (-1260, 60)))
    hx = 430.0
    hy = ground1(hx)
    town = []
    r = random.Random(2103)
    x = hx - 250
    while x < hx + 250:
        w = r.uniform(26, 46)
        h = r.uniform(26, 52) * (1.25 - abs(x - hx) / 400)
        gy = ground1(x + w / 2) + 8
        ridge = x + w * .5 + r.uniform(-4, 4)
        town.append(P_((x, gy), (x, gy - h), (ridge, gy - h - w * .7), (x + w, gy - h), (x + w, gy)))
        x += w * r.uniform(.6, .9)
    church = U(P_((hx - 30, hy + 4), (hx - 30, hy - 104), (hx + 40, hy - 104), (hx + 40, hy + 4)),
               P_((hx - 38, hy - 98), (hx + 5, hy - 142), (hx + 48, hy - 98)),
               P_((hx - 70, hy + 4), (hx - 70, hy - 170), (hx - 34, hy - 170), (hx - 34, hy + 4)),
               P_((hx - 75, hy - 166), (hx - 52, hy - 268), (hx - 29, hy - 166)),
               taper([(hx - 52, hy - 264), (hx - 52, hy - 294)], 3.6, 2.6, n=3),
               taper([(hx - 61, hy - 285), (hx - 43, hy - 285)], 3.0, 2.6, n=3))
    for k in range(3):
        church = church.difference(P_((hx - 62 + k * 9, hy - 146), (hx - 57 + k * 9, hy - 146), (hx - 57 + k * 9, hy - 128), (hx - 62 + k * 9, hy - 128)))
    gx = -520.0
    gib, bars = gibbet(gx, ground1(gx) + 4, 2.1, 2105)
    firs = [fir(x, ground1(x) + 8, h, 2110 + i) for i, (x, h) in enumerate([(-330, 96), (-298, 138), (-262, 84), (-60, 70), (150, 112), (186, 76), (820, 100), (858, 140)])]
    dark = U(*town, church, gib, *firs)
    windows = U(*[P_((hx + dx, hy + dy), (hx + dx + 6, hy + dy), (hx + dx + 6, hy + dy + 12), (hx + dx, hy + dy + 12)) for dx, dy in [(-12, -70), (14, -70), (-56, -146), (120, -24), (-150, -18), (-96, -30)]])
    # the lobes' arcs, and one long dark streak of cloud lying low across the bank
    clouds = U(arcs, streak((-1240, -96), (-640, -112), 12, 3), streak((560, -120), (1150, -104), 10, 2)).intersection(band.buffer(-5))
    # the near slopes: a few furrows caught by the star, following the hills
    furrows = U(sl([(-1180, 66), (-1000, 40), (-860, 52)], 4.4), sl([(-720, 112), (-560, 70), (-420, 84)], 3.6), sl([(-380, 150), (-200, 120), (-40, 132)], 4.0),
                sl([(40, 96), (200, 60), (330, 74)], 3.2), sl([(560, 120), (720, 84), (880, 96)], 4.2), sl([(-80, 230), (180, 200), (420, 214)], 5.0),
                sl([(-900, 210), (-700, 186), (-520, 200)], 4.6)).intersection(land.buffer(-4))
    lit = U(sl([(hx - 70, hy - 160), (hx - 69, hy - 100), (hx - 68, hy - 20)], 3.0), sl([(hx - 73, hy - 172), (hx - 60, hy - 216), (hx - 53, hy - 262)], 2.4),
            sl([(gx - 1, ground1(gx) - 10), (gx, ground1(gx) - 120), (gx + 1, ground1(gx) - 186)], 3.0)).intersection(dark.buffer(-.6))
    return [('b', band), ('k', clouds), ('k', U(land, dark)), ('b', U(windows, bars, furrows, lit))]


@piece('t_star_sky', [-1100, -420, 2200, 760])
def t_star_sky():
    """The night the star falls through: black, a few uneven stars, none along its way, and
    a handful of long cuts of cloud lying along the wind."""
    reseed(2201)
    stars = []
    r = random.Random(2203)
    tries = 0
    while len(stars) < 24 and tries < 3000:
        tries += 1
        x, y = r.uniform(-1080, 1080), r.uniform(-400, 300)
        if any(math.hypot(x - a, y - b) < 120 for a, b, _ in stars):
            continue
        along = -(x * FALL[0] + y * FALL[1])
        side = abs(x * FALL[1] - y * FALL[0])
        if along > -40 and side < 120:
            continue
        stars.append((x, y, r.uniform(4.0, 7.0) * (1.7 if r.random() < .15 else 1.0)))
    sky = U(*[nick_star(x, y, s, 2210 + i) for i, (x, y, s) in enumerate(stars)])
    clouds = U(streak((-1090, -330), (-430, -352), 8, 2), streak((-860, -300), (-560, -306), 4, -1), streak((-320, -240), (330, -262), 6, -3),
               streak((420, -372), (1090, -354), 9, 2), streak((560, -330), (840, -334), 4, 1), streak((-1000, -40), (-560, -62), 5, 1),
               streak((640, 40), (1080, 20), 6, -1))
    return [('b', U(sky.difference(clouds.buffer(8)), clouds))]


def star_fire(k):
    """The stone burning as it falls, at (0, 0): tongues of bone streaming back up its way,
    black rimmed so they hold on the lit bank as on the night; its hair, long cuts that break
    up behind; the cards' glory of strokes round its head. Three drawings of its boil."""
    r = random.Random(2300 + k)
    u = -FALL                          # back along the trail
    nrm = np.array([-u[1], u[0]])
    P = lambda a, s: tuple(u * a + nrm * s)
    tongues = []
    for j, (side, h, w) in enumerate([(-15, 130, 22), (-6, 210, 30), (3, 260, 34), (12, 190, 28), (20, 120, 20), (-22, 80, 14)]):
        h *= r.uniform(.88, 1.12)
        pts = [P(10 + h * t, side * (1 + .6 * t) + 7 * math.sin(t * 5.2 + k * 2.1 + j)) for t in np.linspace(0, 1, 8)]
        tongues.append(taper(pts, w, .5, n=6))
    head = ell(0, 0, 21, 20)
    hair = []
    for j in range(9):
        side = (j - 4) * 9 + r.uniform(-4, 4)
        a0 = 170 + r.uniform(0, 120) + abs(side) * 2
        L = r.uniform(260, 700) * (1.1 - abs(side) / 70)
        w = r.uniform(5, 9) * (1.1 - abs(side) / 70)
        a = a0
        n = 0
        while a < a0 + L:
            b = min(a0 + L, a + r.uniform(120, 300))
            hair.append(streak(P(a, side * (1 + a / 400)), P(b, side * (1 + b / 400)), w * (1 - .5 * (a - a0) / L), r.uniform(-2, 2)))
            a = b + r.uniform(16, 50) * (1 + n * .4)
            n += 1
    glory = []
    for j in range(21):
        a = 2 * math.pi * (j + r.uniform(-.2, .2)) / 21
        d = np.array([math.cos(a), math.sin(a)])
        if -(d @ u) < -.45:
            continue
        r0 = 34 + r.uniform(0, 4)
        r1 = r0 + (r.uniform(34, 56) if j % 2 else r.uniform(16, 28))
        glory.append(gouge(tuple(d * r0), tuple(d * r1), 3.6, r.uniform(-1.4, 1.4)))
    body = U(*tongues, head)
    licks = U(*[sl([P(60 + 50 * j, s0), P(110 + 60 * j, s0 * 1.2 + 4), P(170 + 70 * j, s0 * 1.3)], 5.0, .45) for j, s0 in [(0, -2), (1, 5)]]).intersection(body.buffer(-3))
    light = U(body, *hair, *glory)
    return [('k', light.buffer(3.2)), ('b', light), ('k', licks), ('k', stone_shape().buffer(7.0))]


for _k in range(3):
    register('t_star_fire%d' % _k, [-160, -620, 1140, 760], (lambda k=_k: star_fire(k)))


def beat_star():
    frames = []
    n = int(round(STAR_LEN * 12))
    up = -FALL
    for i in range(n):
        t = i * STEP
        d = up * STAR_SPEED * t
        f = [('t_star_sky', d[0] * STAR_SKY, d[1] * STAR_SKY), ('t_star_land', LAND0[0] + d[0], LAND0[1] + d[1]),
             ('t_star_fire%d' % ((i // 2) % 3), 0, 0), ('t_stone', 0, 0)]
        frames.append(f)
    BEATS['star'] = dict(len=STAR_LEN, hold=int(n * .55), frames=frames)


beat_star()


# ================================================================== the crown
# An old iron crown seen a little from above, its front to us: a band that sags at the
# front, five thorns on it, the Starstone in a collet in the middle of the band. The
# stone's middle is (0, 0). Cut as the card's crown: black, one cut up each thorn's lit
# flank, the band's top caught, studs; a thin bone rim so it holds on the night.
CRX = 58.0


def _band_y(x, c, ry):
    return c + ry * math.sqrt(max(0.0, 1 - (x / CRX) ** 2))


def thorn(x, y, W, H, lean, seed):
    """A crown's point: a thorn, its flanks bowed in, from a base W wide at y to a tip H up."""
    r = random.Random(seed)
    L = [(-.5, 0), (-.33, .2), (-.17, .48), (-.07, .78)]
    pts = [(x + W * a + lean * f, y + 4 - (H + 4) * f) for a, f in L] + [(x + lean + r.uniform(-.6, .6), y - H)]
    pts += [(x - W * a * r.uniform(.9, 1.1) + lean * f, y + 4 - (H + 4) * f) for a, f in L[::-1]]
    return P_(*pts)


CROWN_POINTS = [(-55, 24, 12, -3), (-31, 36, 16, -1.5), (0, 50, 20, 0), (31, 36, 16, 1.5), (55, 24, 12, 3)]


def crown_layers(empty=False, inside=False, seed=3300, lx=-1, rim=1.6):
    """The crown, stone's middle at (0, 0), lit from the side lx (-1 left). inside: the back
    of the band and the black inside it show (off a head). empty: the collet stands empty,
    its stone knocked out."""
    r = random.Random(seed)
    xs = np.linspace(-CRX, CRX, 28)
    top = [(x, _band_y(x, -22, 9)) for x in xs]
    bot = [(x, _band_y(x, 6, 9)) for x in xs[::-1]]
    band = poly(top + bot)
    thorns = [thorn(x, _band_y(x, -22, 9) + 2, w, h, lean, seed + 5 + i) for i, (x, h, w, lean) in enumerate(CROWN_POINTS)]
    back = Polygon()
    if inside:
        bxs = np.linspace(-CRX, CRX, 28)
        back = poly([(x, _band_y(x, -22, -9) - 9) for x in bxs] + [(x, _band_y(x, -22, -9) + 3) for x in bxs[::-1]])
        bthorns = [thorn(x, _band_y(x, -22, -9) - 6, w * .8, h * .62, -lean * .5, seed + 15 + i) for i, (x, h, w, lean) in enumerate([(-40, 24, 14, 0), (-13, 30, 16, 0), (14, 28, 15, 0), (41, 22, 13, 0)])]
        hollow = poly([(x, _band_y(x, -22, -9)) for x in bxs] + [(x, _band_y(x, -22, 9)) for x in bxs[::-1]])
        back = U(back, *bthorns, hollow)
    mass = U(band, *thorns, back).buffer(1.2, join_style=2, mitre_limit=2.2)
    cuts = []
    for i, (x, h, w, lean) in enumerate(CROWN_POINTS):
        y0 = _band_y(x, -22, 9) + 2
        sx = x + lx * w * .16
        cuts.append(sl([(sx, y0 - 1), (sx + lean * .4 - lx * w * .02, y0 - h * .42), (x + lean * .85, y0 - h * .8)], 2.6 if abs(x) < 40 else 2.1, .45))
    a, b = (-54, 4) if lx < 0 else (-4, 54)
    upper = sl([(a, _band_y(a, -22, 9) + 3.6), ((a + b) / 2, _band_y((a + b) / 2, -22, 9) + 4.0), (b, _band_y(b, -22, 9) + 3.6)], 2.8, .5)
    c0, c1 = (18, 50) if lx < 0 else (-50, -18)
    lower = sl([(c0, _band_y(c0, 6, 9) - 3.4), ((c0 + c1) / 2, _band_y((c0 + c1) / 2, 6, 9) - 3.2), (c1, _band_y(c1, 6, 9) - 3.6)], 2.0, .5)
    studs = []
    for x in [-44, -24, 24, 44]:
        y = (_band_y(x, -22, 9) + _band_y(x, 6, 9)) / 2 + r.uniform(-1, 1)
        s = r.uniform(3.0, 3.8)
        studs.append(P_((x - s, y), (x, y - s * 1.2), (x + s * .9, y), (x, y + s * 1.1)))
    light_ = U(*cuts, upper, lower, *studs).difference(ell(0, 0, 22, 20)).intersection(mass.buffer(-.6))
    if inside:
        light_ = U(light_, sl([(-40, _band_y(-40, -22, -9) - 6), (-10, _band_y(-10, -22, -9) - 7), (24, _band_y(24, -22, -9) - 6)], 2.2, .5))
    collet = ell(0, 0, 19, 17)
    prongs = U(*[gouge((math.cos(a_) * 12, math.sin(a_) * 11), (math.cos(a_) * 20.5, math.sin(a_) * 18.5), 3.2, .4) for a_ in [math.radians(d) for d in (-128, -52, 40, 142)]])
    ink = U(mass, collet.buffer(1.5))
    out = ([('b', halo(ink, rim))] if rim else []) + [('k', ink), ('b', light_), ('b', prongs.difference(ell(0, 0, 14.5, 13)) if not empty else prongs)]
    if empty:
        out += [('b', sl([(-11, -3), (-6, -9), (2, -11)], 2.4, .5)), ('b', sl([(4, 9), (9, 6), (12, 1)], 1.6, .5))]
    return out


# ================================================================== the King
# The last king to wear the stone, cut as the cards cut a face: he looks out of black. A
# long gaunt head, one black mass with the lank hair and the long forked beard, and on it a
# few cuts the light lifts: the lit edge of the face, the brow, the cheekbone, the ridge of
# the nose, a lip; the eyes are what the beat needs (shut, a glint, red threads). The
# crown sits on his brow with the stone at (0, 0). Every head is cut lit from the left and
# turned round for a light from the right.
def lock(pts_out, pts_in, ends):
    """A lock of lank hair: its outer edge down, a ragged end of points, its inner edge up."""
    return S(*(pts_out + ends + pts_in))


def king_head(eyes='shut', seed=3400, lx=-1):
    """The head under the crown (no crown), stone's middle at (0, 0). eyes: 'shut', 'open'
    (a glint in each), 'holes' (put out: black sockets with their lower rims caught), 'red'
    (taken: red threads down the cheeks). Returns layers."""
    cap = S((-48, -8), (-26, -16), (0, -18), (26, -16), (48, -8), (50, 14), (0, 22), (-50, 14))
    lock_l = lock([(-46, 0), (-56, 26), (-62, 64), (-68, 104), (-74, 140)], [(-50, 128), (-44, 94), (-38, 58), (-34, 26)],
                  [(-84, 170), (-70, 154), (-68, 180), (-60, 150), (-54, 162)])
    lock_r = lock([(32, 20), (36, 46), (40, 78), (46, 110), (50, 136)], [(64, 124), (60, 92), (56, 58), (52, 24), (44, 0)],
                  [(52, 166), (58, 148), (64, 170), (66, 146)])
    face = S((-34, 24), (-35, 46), (-31, 66), (-24, 82), (-12, 90), (0, 88), (12, 90), (24, 82), (31, 64), (34, 44), (32, 24), (0, 20))
    beard = S((-32, 70), (-38, 96), (-36, 126), (-30, 156), (-22, 180), (-17, 202), (-12, 188), (-8, 214), (-2, 186), (3, 176), (8, 194), (14, 222),
              (18, 196), (24, 206), (26, 180), (32, 148), (36, 112), (34, 74), (20, 82), (6, 80), (-8, 82), (-20, 82))
    ink = U(cap, lock_l, lock_r, face, beard)
    lit = [sl([(-31, 24), (-35, 44), (-32, 64), (-25, 80)], 3.0, .45),           # the lit edge of the face
           sl([(-31, 35), (-20, 29.5), (-7, 32)], 3.8, .5),                       # the brow
           sl([(-31, 57), (-21, 61), (-11, 61)], 3.2, .5),                        # the cheekbone
           sl([(-2, 35), (-4, 50), (-9, 66)], 3.0, .5),                           # the nose's ridge
           gouge((-11, 68.5), (-3, 71), 2.6, .4),                                 # the nostril's wing
           sl([(-10, 79), (-2, 81), (6, 79)], 2.4, .5),                           # the lower lip
           sl([(10, 33), (19, 30.5), (28, 34)], 2.2, .5)]                         # the far brow
    if eyes == 'shut':
        lit += [sl([(-27, 44), (-18, 46.6), (-9, 44.6)], 2.0, .5), sl([(11, 45), (18, 46.6), (24, 45)], 1.5, .5)]
    elif eyes == 'open':
        lit += [P_((-21, 43), (-16, 40.5), (-12, 43.5), (-16, 45.5)), P_((14, 43.5), (18, 41.5), (21, 44), (18, 45.5))]
    elif eyes == 'holes':
        # put out: no glint, the socket a black hollow with its lower rim caught under it
        for ex, ey, w in [(-17, 44, 2.4), (18, 44.5, 1.9)]:
            lit += [sl([(ex - 8.5, ey + .5), (ex, ey - 4.5), (ex + 8, ey + .5)], w * .8, .5),
                    sl([(ex - 7.5, ey + 3), (ex + .5, ey + 9), (ex + 7.5, ey + 3.5)], w, .5)]
    hair = U(sl([(-50, 24), (-56, 70), (-64, 128)], 3.4), sl([(-42, 54), (-48, 96), (-56, 146)], 2.6), sl([(46, 40), (50, 84), (56, 128)], 2.0),
             sl([(-24, 98), (-27, 134), (-20, 172)], 3.0), sl([(-9, 96), (-10, 142), (-8, 194)], 2.6), sl([(10, 100), (12, 146), (15, 200)], 2.0),
             sl([(25, 104), (27, 140)], 1.8)).intersection(ink.buffer(-1.0)).difference(face.buffer(1.5))
    out = [('k', ink), ('b', U(hair, U(*lit).intersection(face.buffer(-.4))))]
    if eyes == 'red':
        out.append(('r', U(*[sl([(ex - 3, ey), (ex - 1, ey + 18), (ex + 2, ey + 38)], 3.4, .3) for ex, ey in [(-17, 43), (17, 43)]],
                           P_((-22, 43), (-16, 39.5), (-11, 43), (-16, 46.5)), P_((13, 43), (18, 40), (22, 43.5), (17, 46.5)))))
    return moved(out, flipx=True) if lx > 0 else out


def king_crowned(eyes='shut', lean=0.0, seed=3400, lx=-1):
    """Head and crown as layers, turned `lean` degrees about the stone."""
    out = king_head(eyes, seed, lx) + crown_layers(seed=seed + 50, lx=lx)
    return moved(out, 1.0, lean) if lean else out


def top_at(g, x):
    """The highest point of g on the upright through x."""
    seg = g.intersection(LineString([(x, -2000), (x, 2000)]))
    return seg.bounds[1] if not seg.is_empty else None


def ermine(mantle, deep, seed, half):
    """The ermine over the shoulders: the mantle's top for `deep` below its edge, bone, a
    few black tails set in it in two uneven rows. Returns (bone band, black tails)."""
    r = random.Random(seed)
    band = mantle.difference(affinity.translate(mantle, 0, deep)).intersection(P_((-half, -100), (half, -100), (half, 178), (-half, 178)))
    tails = []
    for row, fs in enumerate([(-.86, -.6, -.32, .3, .58, .84), (-.74, -.46, .44, .72)]):
        for f in fs:
            x = half * f + r.uniform(-4, 4)
            y0 = top_at(mantle, x)
            if y0 is None:
                continue
            y = y0 + deep * (.26 + .36 * row) + r.uniform(-2, 2)
            s = r.uniform(1.0, 1.3)
            tails.append(P_((x - 3 * s, y), (x + 3 * s, y), (x + 1.4 * s, y + 9 * s), (x, y + 14 * s), (x - 1.4 * s, y + 9 * s)))
    return band, U(*tails).intersection(band.buffer(-1.5))


def hand_down(seed, spread=1.0):
    """A hand laid down over something, its wrist at (0, 0) and the fingers hanging
    toward +y: the back of the hand, four fingers a little spread, the thumb out to the
    side. Returns (bone, black cuts)."""
    r = random.Random(seed)
    palm = S((-15, 0), (0, -2), (15, 0), (17, 20), (14, 30), (-13, 31), (-17, 20))
    fingers, gaps = [], []
    for j, (x, L, w) in enumerate([(-10.5, 22, 7.6), (-3.5, 27, 8.2), (3.6, 26, 8.2), (10.5, 20, 7.2)]):
        dx = (x / 10.5) * 3.2 * spread
        tip = (x + dx, 28 + L)
        fingers.append(U(taper([(x, 26), tip], w, w * .8, n=3), ell(tip[0], tip[1], w * .4, 4)))
    for xa in (-7, 0, 7):
        gaps.append(sl([(xa, 31), (xa + (xa / 10.5) * 3.2 * spread, 46), (xa + (xa / 10.5) * 4.6 * spread, 56)], 2.4, .3))
    thumb = U(taper([(-15, 8), (-24, 20), (-27, 30)], 9, 7, n=3), ell(-27, 30, 3.6, 4))
    knuckles = U(*[gouge((x - 3, 27), (x + 3, 27.5), 1.8, .2) for x in (-10, -3.5, 3.5, 10)])
    hand = U(palm, *fingers, thumb)
    cuts = U(*gaps, knuckles, sl([(-14, 10), (-18, 18), (-20, 26)], 2.0, .4))
    return hand, cuts.intersection(hand)


def sword_hilt():
    """The King's sword stood upright before him, its point on the floor, his hands laid
    one over the other on the pommel, fingers hanging, the cross-guard under them and the
    blade going down. The bone of it is the brightest thing on him. Returns (bone, black)."""
    pommel = ell(0, 246, 13, 12)
    grip = P_((-6, 252), (6, 252), (6, 318), (-6, 318))
    guard = U(taper([(-70, 332), (-32, 323), (0, 321), (32, 323), (70, 332)], 11, 11, n=6), ell(-72, 333, 7, 6), ell(72, 333, 7, 6))
    blade = taper([(0, 330), (0, 400), (0, 470)], 22, 10, n=4)
    hr, cr_ = hand_down(3701)
    hr, cr_ = [affinity.translate(affinity.rotate(g, -38, origin=(0, 0)), -34, 218) for g in (hr, cr_)]
    hl, cl = hand_down(3702, .8)
    hl, cl = [affinity.translate(affinity.rotate(affinity.scale(g, -1, 1, origin=(0, 0)), 34, origin=(0, 0)), 34, 222) for g in (hl, cl)]
    under = U(pommel, grip, guard, blade, hr)
    black = U(gouge((0, 340), (0, 466), 3.4, 0), sl([(-62, 329), (0, 325), (62, 329)], 2.2, .5).intersection(guard.buffer(-2)),
              *[gouge((-6, y), (6, y + 5), 2.0, .2) for y in (290, 300, 310)], cr_)
    black = U(black.intersection(under).difference(hl.buffer(2.4)), hl.buffer(2.4).difference(hl), cl)
    return U(under, hl), black


def king_body(kind, seed=3600, lx=-1):
    """The King below the head, stone's middle at (0, 0), lit from lx: a black mantle,
    the ermine over the shoulders, a few long folds cut down it on the lit side, nothing
    else. kind: 'kneel' (his sword stood before him, his hands laid on its pommel, the
    mantle spread on the floor), 'stand' (the mantle falling past the foot of the page), 'hang' (the shoulders
    dropped, the arms bound behind him, the hem in rags)."""
    out_b, extra = [], []
    band = tails = Polygon()
    if kind == 'kneel':
        mantle = S((-50, 112), (-112, 140), (-146, 190), (-164, 252), (-182, 316), (-214, 370), (-262, 412), (-286, 446), (-120, 452), (0, 444), (130, 452),
                   (280, 448), (254, 408), (210, 362), (182, 308), (164, 248), (144, 190), (110, 140), (50, 112), (0, 104))
        band, tails = ermine(mantle, 46, seed + 1, 160)
        folds = [([(-136, 230), (-160, 320), (-206, 404)], 6.0), ([(-96, 340), (-112, 400), (-126, 444)], 5.0), ([(-170, 360), (-220, 410), (-250, 440)], 4.0),
                 ([(70, 352), (84, 400), (88, 444)], 3.6), ([(150, 340), (190, 396), (222, 440)], 3.0)]
        sleeves = [taper([(sx * 128, 176), (sx * 100, 214), (sx * 46, 220)], 50, 40, n=6) for sx in (-1, 1)]
        cuffs = [affinity.rotate(P_((sx * 52 - 8, 198), (sx * 52 + 8, 198), (sx * 52 + 8, 242), (sx * 52 - 8, 242)), sx * 8, origin=(sx * 52, 220)) for sx in (-1, 1)]
        hilt, hcuts = sword_hilt()
        mass = U(mantle, *sleeves)
        out_b = [sl([(-140, 196), (-118, 206), (-70, 206)], 4.6, .45), sl([(136, 200), (114, 206), (80, 206)], 2.6, .45)]
        cuff = U(*cuffs).difference(hilt.buffer(2.4))
        extra = [('b', cuff), ('k', U(*[gouge((sx * 52, 212), (sx * 53, 226), 3.0, .3) for sx in (-1, 1)]).intersection(cuff)),
                 ('k', hilt.buffer(2.6)), ('b', hilt), ('k', hcuts)]
    elif kind == 'stand':
        mantle = S((-50, 112), (-118, 142), (-150, 200), (-164, 300), (-176, 470), (176, 470), (168, 300), (152, 200), (120, 142), (50, 112), (0, 104))
        band, tails = ermine(mantle, 46, seed + 1, 160)
        folds = [([(-124, 200), (-136, 270), (-144, 340)], 5.0), ([(-80, 214), (-88, 280), (-92, 340)], 4.0), ([(120, 210), (130, 280)], 2.6)]
        mass = mantle
    else:
        mantle = S((-46, 116), (-96, 160), (-110, 230), (-104, 330), (-112, 420), (-92, 470), (-68, 448), (-40, 478), (-8, 452), (28, 482), (60, 452), (94, 476),
                   (112, 424), (104, 330), (108, 230), (96, 160), (46, 116), (0, 110))
        folds = [([(-80, 196), (-90, 300), (-84, 420)], 5.0), ([(-36, 216), (-44, 330), (-40, 440)], 4.0), ([(30, 236), (36, 340), (32, 430)], 3.0),
                 ([(74, 196), (82, 300)], 2.4)]
        mass = mantle
        out_b = [sl([(-90, 168), (-104, 230), (-100, 290)], 3.6, .45)]
    fold = U(*[sl(p, w, .4) for p, w in folds]).intersection(mass.buffer(-3))
    out = [('k', mass), ('b', U(fold, *out_b).difference(band.buffer(2))), ('b', band), ('k', tails)] + extra
    return moved(out, flipx=True) if lx > 0 else out


def king_figure(kind, eyes='shut', lean=0.0, seed=3400, body_off=(0.0, 0.0), lx=-1):
    """Head, crown and body as one print, the body laid `body_off` from the head's place."""
    body = king_body(kind, seed + 200, lx)
    if body_off != (0.0, 0.0):
        body = moved(body, 1.0, 0.0, body_off[0], body_off[1])
    head = king_crowned(eyes, lean, seed=seed, lx=lx)
    head_ink = U(*[g for r_, g in head if r_ in 'kb']).buffer(.6)
    return [(r_, g.difference(head_ink)) for r_, g in body] + head


# ================================================================== crows
# The Murder's crow from the cards (crows.py: its head, its tail, its wings), at the scale
# of the King: one black mass with a heavy hooked beak, a ragged tail, the folded wing told
# by three cuts, the card's bone rim round it, the Starstone's red in its eye.
def crow(pose, seed=7000):
    """A crow facing -x, its feet's grip at (0, 0). pose: 'perch' hunched; 'reach' its neck
    thrown forward and up, the beak open; 'tear' drawing back with its head up and a red
    thread in its beak; 'land' its wings flung up over it, the feet reaching."""
    reseed(seed)
    o = (4, -12)
    lean = {'perch': 0.0, 'reach': -14.0, 'tear': 10.0, 'land': -6.0}[pose]
    T_ = lambda pts: [turn_pt(p, lean, o) for p in pts]
    body = furred(spline(T_([(-34, -44), (-18, -58), (6, -60), (28, -50), (46, -34), (54, -22), (40, -10), (20, -6), (0, -6), (-20, -14), (-32, -28)])),
                  2.8, 3.6, .8, [(.26, .56)])
    tl, tc = CR.tail(turn_pt((44, -24), lean, o), 14 + lean, 48, 9.5, (1.0, .74, 1.08, .62, .94), 1.0)
    hd_at, hd_deg, gape = {'perch': ((-40, -56), 168, 0.0), 'reach': ((-66, -70), 206, .55), 'tear': ((-30, -80), 214, .35), 'land': ((-42, -60), 176, .2)}[pose]
    hd_at = turn_pt(hd_at, lean, o)
    hd, hcut, hred = CR.head(hd_at, hd_deg, 1.55, gape)
    nb = turn_pt((-24, -40), lean, o)
    neck = S(nb, (hd_at[0] + 10, hd_at[1] - 8), (hd_at[0] + 4, hd_at[1] + 10), turn_pt((-14, -22), lean, o))
    legs = U(taper([turn_pt((-2, -12), lean, o), (-3, 0)], 4.4, 3.0, n=3), taper([turn_pt((12, -12), lean, o), (10, 0)], 4.2, 2.8, n=3),
             *[taper([(x, 1), (x + d, 3)], 2.6, .8, n=3) for x, d in [(-3, -11), (-3, 7), (10, -10), (10, 8)]])
    cuts = [CR.G(*[(a[0], a[1], b[0], b[1], w, bw) for a, b, w, bw in [(turn_pt((-14, -50), lean, o), turn_pt((22, -34), lean, o), 2.8, 1.2),
                                                                      (turn_pt((-4, -40), lean, o), turn_pt((36, -24), lean, o), 2.3, 1.4),
                                                                      (turn_pt((16, -30), lean, o), turn_pt((50, -18), lean, o), 1.9, .9)]]), hcut, tc]
    parts = [body, tl, hd, neck, legs]
    if pose == 'land':
        far = CR.wing(turn_pt((8, -50), lean, o), (-24, -128), 150, (-150, -112), [26, 30, -20, 28, 22], 6.4, (12, 16), 6, 4)
        near = CR.wing(turn_pt((20, -46), lean, o), (34, -132), 40, (-92, -48), [30, 36, -24, 32, 26], 7.4, (14, 18), 7, -4)
        parts += [far[0], near[0]]
        cuts += [far[1], near[1]]
    mass = U(*parts)
    red = hred
    if pose == 'tear':
        tip = np.array(hd_at) + np.array([math.cos(math.radians(hd_deg)), math.sin(math.radians(hd_deg))]) * 40
        red = U(red, taper([tuple(tip), (tip[0] - 2, tip[1] + 16), (tip[0] + 4, tip[1] + 30)], 3.6, .8, n=4))
    return [('b', halo(mass, 1.7)), ('k', mass), ('b', U(*cuts).intersection(mass.buffer(-.4))), ('r', red)]


for _p in ['perch', 'reach', 'tear', 'land']:
    register('cw_crow_%s' % _p, [-110, -190, 200, 200], (lambda p=_p: crow(p)))


# ================================================================== the forge
# The forge's fire is the bone field: one great heap of flame on the hearth behind the
# anvil, its top torn into tongues, dark licks rising in it from the coals, the cards'
# strokes thrown off it into the black of the wall; its light lies on the floor in front,
# and the anvil's shadow runs out of it toward us. Black on the fire: the anvil, the crown
# on it, the tongs holding the stone, the smith's fist and hammer. The world comes up under
# the stone (the camera goes down with it) at one size: the crown here is the crown on
# the King's head in the kneel, so the cut matches on it.
FORGE_FLOOR = 236.0
FIRE_X = (-540.0, 620.0)


def anvil_shape():
    face = P_((-150, 18), (150, 18), (152, 50), (98, 60), (72, 124), (128, 180), (150, FORGE_FLOOR), (-150, FORGE_FLOOR), (-128, 180), (-72, 124), (-98, 60), (-150, 52))
    horn = S((-150, 20), (-232, 28), (-300, 40), (-236, 50), (-150, 52))
    heel = P_((150, 18), (196, 22), (198, 40), (152, 46))
    return U(face, horn, heel)


def fire_top(x):
    """The heap of the fire before its tongues: highest behind the anvil."""
    return -20 + 170 * ((x - 40) / 580) ** 2 + 9 * math.sin(x * .021)


@piece('cr_world', [-1000, -300, 2000, 780])
def cr_world():
    """The wall of the smithy, black; the hood over the hearth caught from under by the
    fire in a few broken cuts, its jambs either side."""
    reseed(8101)
    wall = P_((-1000, -300), (1000, -300), (1000, 480), (-1000, 480))
    r = random.Random(8102)
    soffit = []
    for a0, a1 in [(.95, .8), (.74, .58), (.52, .4), (.33, .18), (.13, .04)]:
        a = np.linspace(math.pi * a0, math.pi * a1, 8)
        pts = [(40 + 650 * math.cos(t), 60 - 330 * math.sin(t) + r.uniform(-3, 3)) for t in a]
        soffit.append(sl(pts, r.uniform(5, 7), .45))
    jambs = U(sl([(-604, 40), (-610, 140), (-606, 232)], 6.0, .45), sl([(684, 40), (690, 140), (686, 232)], 5.0, .45))
    stones = U(*[gouge((40 + 650 * math.cos(t), 60 - 330 * math.sin(t)), (40 + 730 * math.cos(t), 60 - 400 * math.sin(t)), 4.6, r.uniform(-1, 1))
                 for t in np.linspace(math.pi * .9, math.pi * .1, 7)])
    return [('k', wall), ('b', U(*soffit, jambs, stones))]


def forge_fire(k):
    """The fire, three drawings of its boil: a heap of bone with its top torn into tongues,
    dark licks rising in it from the coals, the cards' strokes thrown off it."""
    r = random.Random(8200)
    xs = np.linspace(*FIRE_X, 90)
    body = poly([(x, fire_top(x)) for x in xs] + [(FIRE_X[1], 240), (FIRE_X[0], 240)])
    tongues = []
    x = FIRE_X[0] + 40
    j = 0
    while x < FIRE_X[1] - 30:
        f = 1 - .45 * abs(x - 40) / 580
        w = r.uniform(60, 104) * f
        h = r.uniform(100, 240) * f
        ph = r.uniform(0, 2 * math.pi)
        lean = r.uniform(-.12, .12) + .1 * math.sin(k * 2.3 + ph)
        tongues.append(tongue(x, fire_top(x) + 34, h * (1 + .16 * math.sin(k * 2.1 + ph)), w, lean, .55, k * 2.1 + ph, 8210 + j))
        x += w * r.uniform(.5, .8)
        j += 1
    heap = U(body, *tongues)
    licks = []
    for j, (x, h) in enumerate([(-400, 130), (-250, 104), (260, 120), (430, 140)]):
        ph = r.uniform(0, 6.28)
        hk = h * (1 + .16 * math.sin(k * 1.9 + ph))
        licks.append(sl([(x, 236), (x + 12 * math.sin(ph + k * 2.1), 236 - hk * .45), (x + 22 * math.sin(ph + k * 2.1 + 1), 236 - hk)], r.uniform(14, 20), .35))
    licks = U(*licks).intersection(heap.buffer(-12))
    above = P_((-1000, -300), (1000, -300), (1000, 236), (-1000, 236)).difference(heap)
    glow = carve(heap, 8220 + k, into=above, skip=.3, where=lambda x, y: y < 200, close=90, long=(22, 40))
    return [('b', U(heap, glow)), ('k', licks)]


for _k in range(3):
    register('cr_fire%d' % _k, [-760, -440, 1540, 700], (lambda k=_k: forge_fire(k)))


@piece('cr_anvil', [-1000, 0, 2000, 480])
def cr_anvil():
    """In front of the fire: the coals heaped on the hearth's lip, the anvil on its block,
    and the fire's light on the floor, the anvil's shadow running out of it toward us."""
    reseed(8150)
    anvil = anvil_shape()
    bed = U(saw([(-560, 236), (-150, 236)], 30, 34, 8120, vary=(.4, 1.4)), saw([(150, 236), (640, 236)], 32, 36, 8121, vary=(.4, 1.4)),
            P_((-1000, 232), (1000, 232), (1000, 252), (-1000, 252)))
    coal_lit = U(sl([(-500, 222), (-420, 214), (-340, 222)], 4.0), sl([(230, 220), (330, 212), (430, 222)], 4.4), sl([(470, 226), (560, 220)], 3.0))
    # the floor: the fire's light lies on it in front of the hearth and dies toward us
    # in a few strips, shorter as they come
    pool = U(knife(P_((-560, 252), (640, 252), (700, 300), (-610, 300)), .9, .6),
             *[streak((-hw + 40 + dx, y), (hw + 60 + dx, y + 3), t, 1) for hw, y, t, dx in [(660, 316, 20, 0), (560, 344, 18, -20), (440, 374, 16, 10), (300, 406, 14, -10), (170, 440, 12, 0)]])
    shadow = P_((-150, 240), (150, 240), (330, 480), (-330, 480))
    joints = Polygon()
    anvil_lit = U(sl([(-292, 36), (-200, 25), (-60, 21), (130, 21)], 4.6, .35), sl([(140, 70), (110, 120), (130, 176)], 3.0, .5),
                  sl([(-140, 196), (-124, 214), (-120, 230)], 2.4)).intersection(anvil.buffer(-1.0))
    return [('b', pool.difference(shadow)), ('k', U(joints.intersection(pool), bed, anvil)), ('b', U(coal_lit, anvil_lit))]


@piece('cr_crown', [-80, -100, 160, 140])
def cr_crown():
    return crown_layers(inside=True, seed=8300, lx=1)


def tongs(open_):
    """Smith's tongs from the upper right: the jaws round the stone, the reins crossing
    at a rivet and running up out of the screen; a cut of light down each rein."""
    a = 9.0 if open_ else 0.0
    inks, lits = [], []
    for sx in (-1, 1):
        jaw = S((sx * 18, -14), (sx * 25, -2), (sx * 23, 12), (sx * 17, 18), (sx * 14, 8), (sx * 17, -4))
        line = [(sx * 20, -10), (sx * 34 + 30, -60), (60 + sx * 6, -110), (250 + sx * 26, -360), (460 + sx * 40, -620)]
        rein = taper(line, 13, 19, n=6)
        g = affinity.rotate(U(jaw, rein), a * sx, origin=(60, -110))
        inks.append(g)
        off = [(x + 4 * sx, y - 2) for x, y in line[2:]]
        lits.append(affinity.rotate(sl(off, 3.0, .5), a * sx, origin=(60, -110)))
    rivet = ell(60, -110, 10)
    ink = U(*inks, rivet)
    return [('b', halo(ink, 1.6).difference(stone_shape().buffer(5))), ('k', ink.difference(stone_shape().buffer(2.0))),
            ('b', U(*lits, ell(60, -110, 4.6).difference(ell(60, -110, 2.2))).intersection(ink.buffer(-.8)))]


register('cr_tongs0', [-70, -650, 580, 700], lambda: tongs(False))
register('cr_tongs1', [-70, -650, 580, 700], lambda: tongs(True))


@piece('cr_hammer', [-330, -600, 380, 660])
def cr_hammer():
    """A smith's hammer, its face at (0, 0) striking left to right, the haft up and back
    in the smith's fist, his forearm going up out of the page: black, the haft and the
    knuckles caught."""
    head = P_((-74, -18), (0, -22), (3, 20), (-74, 18), (-84, 0))
    haft = taper([(-38, -16), (-62, -130), (-86, -250)], 13, 16, n=4)
    fist = S((-112, -232), (-90, -262), (-62, -262), (-54, -236), (-60, -208), (-92, -204))
    arm = taper([(-90, -246), (-150, -380), (-230, -560)], 64, 82, n=5)
    ink = U(head, haft, fist, arm)
    lit = U(sl([(-76, -14), (-38, -19), (-3, -19)], 3.6, .45), gouge((-1, -16), (-1, 16), 2.4),
            sl([(-50, -40), (-62, -130), (-74, -196)], 2.8, .5),
            gouge((-62, -258), (-60, -244), 2.4, .3), gouge((-58, -240), (-56, -226), 2.2, .3), gouge((-58, -222), (-58, -210), 2.0, .3),
            sl([(-104, -270), (-150, -380), (-206, -520)], 4.2, .5), sl([(-130, -290), (-170, -390)], 2.6, .5))
    return [('b', halo(ink, 1.6)), ('k', ink), ('b', lit.intersection(ink.buffer(-.8)))]


def sparks(k):
    """Sparks thrown off where iron meets: bone slivers rimmed in black, flying out and
    falling."""
    r = random.Random(8600)
    out = []
    for j in range(22):
        a = math.radians(r.uniform(-175, -5) if j % 3 else r.uniform(-40, 220))
        d0 = 24 + k * 36 * r.uniform(.7, 1.3)
        l = r.uniform(12, 30) * (1.2 - k * .25)
        p0 = (math.cos(a) * d0, math.sin(a) * d0 + 10 * k * k)
        p1 = (p0[0] + math.cos(a) * l, p0[1] + math.sin(a) * l + 4 * k)
        out.append(gouge(p0, p1, r.uniform(2.4, 3.8), r.uniform(-1, 1)))
    g = U(*out).difference(ell(0, 0, 18, 16))
    return [('k', g.buffer(1.8)), ('b', g)]


for _k in range(3):
    register('cr_spark%d' % _k, [-220, -220, 440, 330], (lambda k=_k: sparks(k)))


def beat_crown():
    frames = []
    n = 46
    for i in range(n):
        u = min(1.0, i / 13)
        oy = 200 * (1 - u) ** 2
        fire = 'cr_fire%d' % ((i // 2) % 3)
        f = [('cr_world', 0, oy), (fire, 0, oy), ('cr_anvil', 0, oy), ('cr_crown', 0, oy)]
        if i in (14, 15, 16):
            f.append(('cr_spark%d' % (i - 14), -40, 0))
        hammer = {17: (-250, -150, -34), 18: (-240, -140, -34), 19: (-170, -80, -12), 20: (-66, -6, 6), 21: (-120, -50, -6), 22: (-220, -130, -28)}.get(i)
        if hammer:
            f.append(('cr_hammer', hammer[0], hammer[1], 1.0, hammer[2]))
        if i in (20, 21, 22):
            f.append(('cr_spark%d' % (i - 20), -62, -2))
        if i < 26:
            f.append(('cr_tongs0', 0, 0))
        elif i < 35:
            k = i - 26
            f.append(('cr_tongs1', 26 * k, -34 * k))
        f.append(('t_stone', 0, 0))
        frames.append(f)
    BEATS['crown'] = dict(len=n / 12.0, hold=14, frames=frames)


beat_crown()


# ================================================================== the kings kneel
# The great window of the nave is the bone field, a pointed light behind the King with
# its tracery cut black across it and the cards' strokes round it on the black wall; its
# light is thrown down on the floor toward us in a second field with the shadows of its
# bars across it, and the King kneels in it, black, his sword stood before him and his
# hands laid on its pommel. In the side lights the far kings kneel, black against the
# glass, and bow.
def lancet(cx, hw, sill, spring, R):
    """A pointed window: sides from the sill up to the springing, two arcs of radius R."""
    pts = [(cx - hw, sill), (cx - hw, spring)]
    c_l, c_r = cx - hw + R, cx + hw - R
    top = spring - math.sqrt(max(0.0, R * R - (R - hw) ** 2))
    for a in np.linspace(math.pi, math.acos((cx - c_l) / R) if R > hw else math.pi / 2, 16):
        pts.append((c_l + R * math.cos(a), spring - R * math.sin(a)))
    for a in np.linspace(math.acos((cx - c_r) / R) if R > hw else math.pi / 2, 0, 16):
        pts.append((c_r + R * math.cos(a), spring - R * math.sin(a)))
    pts += [(cx + hw, spring), (cx + hw, sill)]
    return poly(pts), top


@piece('kn_nave', [-1000, -320, 2000, 780])
def kn_nave():
    reseed(8801)
    r = random.Random(8802)
    wall = P_((-1000, -320), (1000, -320), (1000, 460), (-1000, 460))
    great, gtop = lancet(-46, 176, 168, -36, 268)
    sides = [lancet(-590, 100, 236, -10, 150)[0], lancet(560, 94, 232, -2, 142)[0], lancet(-930, 76, 240, 20, 112)[0], lancet(920, 72, 236, 24, 108)[0]]
    glass = U(great, *sides)
    # the tracery: a mullion, two sub-arches, a round foil in the head, saddle bars
    mull = taper([(-46, 170), (-46, -40)], 15, 13, n=3)
    sub_l = lancet(-46 - 88, 80, -40, -40, 120)[0].exterior.buffer(6.0).intersection(P_((-300, -320), (-46, -320), (-46, -40), (-300, -40)))
    sub_r = lancet(-46 + 88, 80, -40, -40, 120)[0].exterior.buffer(6.0).intersection(P_((-46, -320), (200, -320), (200, -40), (-46, -40)))
    foil_c = (-46, -176)
    foil = ell(*foil_c, 58, 56).difference(ell(*foil_c, 46, 44))
    cusps = U(*[P_(tuple(np.array(foil_c) + np.array([math.cos(a), math.sin(a)]) * 46 + np.array([-math.sin(a), math.cos(a)]) * 10),
                   tuple(np.array(foil_c) + np.array([math.cos(a), math.sin(a)]) * 30),
                   tuple(np.array(foil_c) + np.array([math.cos(a), math.sin(a)]) * 46 - np.array([-math.sin(a), math.cos(a)]) * 10)) for a in np.linspace(0, 2 * math.pi, 5)[:-1] + .4])
    bars = U(streak((-226, 74), (136, 70), 7, 1), streak((-226, -2), (136, -6), 6, -1), *[streak((cx - hw, y), (cx + hw, y + r.uniform(-3, 3)), 6, 0)
                                                                                  for cx, hw, y in [(-590, 100, 120), (-590, 100, 30), (560, 94, 124), (560, 94, 40), (-930, 76, 130), (920, 72, 126)]])
    side_mull = U(taper([(-590, 236), (-590, -60)], 9, 7, n=3), taper([(560, 232), (560, -50)], 8, 6, n=3))
    tracery = U(mull, sub_l, sub_r, foil, cusps, bars, side_mull).intersection(glass.buffer(2))
    rays = carve(glass, 8810, into=wall.difference(glass), skip=.12, where=lambda x, y: y < 160)
    # the floor: the great window's light thrown down on it toward us, widening, the
    # shadows of its saddle bars lying across it; the King kneels in it and his shadow
    # runs out of it with his mantle. Joints of the floor caught in the dark beside it.
    pool = knife(U(P_((-246, 244), (154, 244), (660, 470), (-752, 470)),
                   *[P_((cx - hw, 248), (cx + hw, 248), (cx + hw * 1.7 + 40 * sgn, 330), (cx - hw * 1.7 + 40 * sgn, 330)) for cx, hw, sgn in [(-590, 100, -1), (560, 94, 1)]]), .9, .6)
    bar_shadows = U(streak((-420, 312), (400, 318), 12, 2), streak((-620, 404), (560, 414), 20, -2)).intersection(pool)
    joints = U(sl([(-420, 250), (-700, 340), (-990, 430)], 4.4), sl([(330, 250), (620, 340), (990, 440)], 4.0), sl([(-700, 250), (-990, 300)], 3.4),
               sl([(600, 252), (990, 310)], 3.2), sl([(-900, 380), (-760, 376)], 3.0), sl([(760, 386), (920, 380)], 3.0))
    piers = U(sl([(-370, -300), (-366, -40), (-362, 240)], 5.0, .4), sl([(-394, -200), (-392, 80)], 2.8, .5), sl([(318, -300), (322, -20), (318, 236)], 4.4, .4),
              sl([(-770, -280), (-768, 0), (-764, 236)], 3.8, .4), sl([(746, -280), (750, 230)], 3.4, .4))
    return [('k', wall), ('b', U(glass, pool)), ('k', U(tracery, bar_shadows)), ('b', U(rays, joints, piers).difference(pool.buffer(3)))]


def far_king(bow, seed):
    """A king kneeling far off, in profile facing -x: a black mass of mantle over his
    heels, the back bowed, the hands joined before the face, crowned; the light behind
    him caught along his back in one long cut, a fold or two."""
    b = 1.0 if bow else 0.0
    hip = (8.0, -34.0)
    up = lambda p: turn_pt(p, -26 * b, hip)
    upper = [up(q) for q in [(-32, -42), (-26, -66), (-14, -82), (4, -86), (20, -74), (30, -50)]]
    mantle = S((-40, -2), (-46, -18), *upper, (36, -26), (56, -10), (78, 0), (10, 4))
    hc = up((-8, -98))
    head = ell(hc[0], hc[1], 11, 13, -26 * b)
    crown = P_((-12, -5), (-11, -19), (-6, -10), (-1, -23), (3, -10), (8, -19), (11, -5)).buffer(.8)
    crown = affinity.translate(affinity.rotate(crown, -26 * b, origin=(0, 0)), hc[0], hc[1] - 9)
    h0, h1 = up((-28, -62)), up((-42, -78))
    hands = taper([h0, h1], 8, 6, n=3)
    ink = U(mantle, head, crown, hands)
    back = [up(q) for q in [(-12, -80), (8, -82), (24, -66), (32, -44)]] + [(40, -24), (56, -10)]
    cut_ = U(sl(back, 3.0, .45), sl([up((-18, -64)), up((-20, -40)), (-26, -14)], 2.2, .5), sl([up((4, -70)), (6, -40), (12, -12)], 2.0, .5),
             sl([(hc[0] - 6, hc[1] - 2), (hc[0] - 2, hc[1] + 6)], 1.8, .5))
    return [('b', halo(ink, 1.4)), ('k', ink), ('b', cut_.intersection(ink.buffer(-.5)))]


KN_FAR = [(-560, 238, 1.15, 8701), (-900, 244, .95, 8703), (540, 236, 1.1, 8704), (890, 240, .92, 8706)]


def kn_far(bow):
    out = []
    for x, y, s, seed in KN_FAR:
        L = far_king(bow, seed)
        if x > 0:
            L = moved(L, 1.0, 0, 0, 0, flipx=True)
        out += moved(L, s * 1.6, 0, x, y)
    halo_ = U(*[g for r_, g in out[0::3]])
    return [('b', halo_), ('k', U(*[g for r_, g in out[1::3]])), ('b', U(*[g for r_, g in out[2::3]]))]


register('kn_far0', [-1000, -40, 2000, 320], lambda: kn_far(False))
register('kn_far1', [-1000, -40, 2000, 320], lambda: kn_far(True))


@piece('kn_king', [-360, -90, 720, 560])
def kn_king():
    return king_figure('kneel', eyes='shut', seed=3400, lx=-1)


def beat_kneel():
    frames = []
    n = 44
    for i in range(n):
        bow = 1 if i >= 14 else 0
        frames.append([('kn_nave', 0, 0), ('kn_far%d' % bow, 0, 0), ('kn_king', 0, 0), ('t_stone', 0, 0)])
    BEATS['kneel'] = dict(len=n / 12.0, hold=20, frames=frames)


beat_kneel()


# ================================================================== the daughter
# Her land burns: the sky is the fire's light, one bone field, and the smoke stands out of
# her keep in a black column and rolls over the top of the page, its belly hung in the
# cards' lobes with their arcs. The fire is bone tongues going up the column out of the
# keep. The King black against the burning sky, looking out; the land and his mantle black
# at the foot, where the words come. She is not seen.
DT_KX = 500.0


def dt_hz(x):
    return 150 + 14 * math.sin(x * .006 + .4) + 8 * math.sin(x * .019)


def smoke_belly(x):
    """The smoke's underside: low by the keep, lifting as it rolls away to the left."""
    t = clip((DT_KX - 40 - x) / 1500)
    return -150 - 96 * t ** .7 + 14 * math.sin(x * .013 + 1.0)


def dt_smoke():
    """The smoke as one black mass and its arcs: the column out of the keep, the canopy."""
    r = random.Random(9105)
    xs = np.linspace(-1000, DT_KX - 40, 80)
    lobes, arcs = [], []
    x = -1000.0
    while x < DT_KX - 60:
        rr = r.uniform(40, 84) * (1 - .3 * clip((x + 1000) / 1500))
        lobes.append((x, smoke_belly(x) - rr * .9, rr))
        x += rr * r.uniform(1.05, 1.5)
    # the column's flank, lobed, from the keep's head up into the canopy
    for f in np.linspace(0, 1, 6):
        y = -170 - 130 * f
        lobes.append((DT_KX - 60 - 70 * f + r.uniform(-6, 6), y, r.uniform(34, 50)))
        lobes.append((DT_KX + 62 + 40 * f + r.uniform(-6, 6), y - 10, r.uniform(26, 40)))
    canopy = poly([(x, smoke_belly(x) - 30) for x in xs] + [(DT_KX + 60, -200), (DT_KX + 140, -330), (-1000, -330)])
    column = P_((DT_KX - 62, -150), (DT_KX + 60, -150), (DT_KX + 120, -330), (DT_KX - 160, -330))
    smoke = U(canopy, column, *[Point(x, y).buffer(rr, 40) for x, y, rr in lobes])
    for i, (x, y, rr) in enumerate(lobes[:-12]):
        if r.random() < .3:
            continue
        R = rr * r.uniform(.75, 1.0)
        cx, cy = x + rr * r.uniform(.4, .7) * (1 if i % 2 else -1), y - rr * r.uniform(.7, .9)
        a0, a1 = r.uniform(.35, .6), math.pi - r.uniform(.35, .6)
        arcs.append(sliver(np.array([(cx + R * math.cos(a), cy + R * math.sin(a)) for a in np.linspace(a0, a1, 9)]), r.uniform(4.0, 5.4), .5))
    return smoke, U(*arcs).intersection(smoke.buffer(-5))


@piece('dt_land', [-1000, -330, 2000, 790])
def dt_land():
    reseed(9101)
    hz = dt_hz
    kx = DT_KX
    xs = np.linspace(-1000, 1000, 200)
    land = poly([(x, hz(x)) for x in xs] + [(1000, 460), (-1000, 460)])
    sky = P_((-1000, -330), (1000, -330), (1000, 220), (-1000, 220))
    smoke, arcs = dt_smoke()
    keep = U(P_((kx - 56, 40), (kx - 56, -150), (kx + 54, -150), (kx + 54, 40)),
             *[P_((kx - 56 + j * 24, -150), (kx - 44 + j * 24, -150), (kx - 44 + j * 24, -168), (kx - 56 + j * 24, -168)) for j in range(5)],
             P_((kx + 54, 40), (kx + 54, -54), (kx + 150, -54), (kx + 150, 40)))
    keep = keep.difference(P_((kx + 84, -56), (kx + 100, -84), (kx + 116, -60), (kx + 134, -78), (kx + 152, -48), (kx + 82, -46)))
    crag = S((kx - 240, hz(kx - 240) + 4), (kx - 150, 90), (kx - 84, 34), (kx + 70, 28), (kx + 170, 60), (kx + 260, hz(kx + 260) + 4))
    windows = U(*[P_((kx + dx, dy), (kx + dx + 10, dy), (kx + dx + 10, dy + 22), (kx + dx, dy + 22)) for dx, dy in [(-34, -118), (8, -118), (-14, -56), (84, -24), (114, -20)]])
    trees = []
    for j, (x, h) in enumerate([(-780, 150), (-640, 104), (-400, 84), (230, 70), (860, 120)]):
        y = hz(x) + 4
        trunk = taper([(x, y), (x + 5, y - h)], 10, 2, n=3)
        limbs = U(*[taper([(x + 2, y - h * f), (x + 2 + sgn * h * .4, y - h * (f + .28))], 5.4, 1, n=3) for f, sgn in [(.46, -1), (.62, 1), (.8, -1)]])
        trees.append(U(trunk, limbs))
    py = hz(-260)
    pole = U(taper([(-260, py + 4), (-256, py - 110)], 7, 5, n=3), taper([(-256, py - 110), (-208, py - 80)], 5, 3, n=3))
    cloth = S((-214, py - 84), (-202, py - 50), (-196, py - 28), (-210, py - 16), (-220, py - 44))
    dark = U(crag, keep, *trees, pole, cloth)
    furrows = U(sl([(kx - 380, 186), (kx - 160, 176), (kx + 40, 186)], 5.0), sl([(kx - 560, 226), (kx - 300, 214), (kx - 60, 228)], 4.0),
                sl([(kx + 160, 182), (kx + 380, 192)], 3.6), sl([(-940, 186), (-720, 180)], 3.2), sl([(kx - 700, 270), (kx - 440, 258)], 3.4)).intersection(land.buffer(-3))
    return [('b', sky), ('k', smoke), ('b', arcs), ('k', U(land, dark)), ('b', U(windows, furrows))]


def dt_fire(k):
    """Fire out of the keep's head and its breach, three drawings: tongues of bone going up
    the black column of the smoke, a black lick up the big ones, sparks thrown up."""
    kx = DT_KX
    spots = [(kx - 50, -160, 120, 30, -.18), (kx - 24, -162, 200, 38, -.26), (kx + 4, -162, 160, 34, -.14), (kx + 32, -160, 220, 40, -.3), (kx + 50, -156, 100, 26, -.1),
             (kx + 100, -64, 80, 24, -.22), (kx + 126, -66, 120, 28, -.3)]
    rim_, body, licks = fire(spots, 9200, k, 2.4)
    r = random.Random(9230 + k)
    sparks_ = U(*[gouge((x, y), (x - 8, y - 14), 4.0, .4) for x, y in [(kx - 90 + r.uniform(-20, 20), -330 + 30 * k), (kx + 20 + r.uniform(-20, 20), -300 - 10 * k),
                                                                        (kx - 30 + r.uniform(-20, 20), -360 + 34 * k), (kx + 70, -250 - 20 * k)]])
    return [('k', rim_), ('b', U(body, sparks_)), ('k', licks)]


for _k in range(3):
    register('dt_fire%d' % _k, [300, -420, 400, 420], (lambda k=_k: dt_fire(k)))


@piece('dt_ash', [-1000, -360, 2000, 900])
def dt_ash():
    """Ash coming down over the lit sky, black flakes, few and scattered; drawn twice, one
    over the other, so it falls without a seam. Where it crosses the black it is gone."""
    r = random.Random(9300)
    ash = []
    for j in range(30):
        x, y = r.uniform(-990, 990), r.uniform(-350, 520)
        if abs(x) < 200 and -110 < y < 460:
            continue
        s = r.uniform(4.5, 8.5)
        a = r.uniform(0, math.pi)
        ash.append(gouge((x, y), (x + math.cos(a) * s * 2.2, y + math.sin(a) * s), s * .9, .4))
    return [('k', U(*ash))]


@piece('dt_king', [-260, -90, 520, 580])
def dt_king():
    return king_figure('stand', eyes='holes', seed=3400, lx=1)


def beat_daughter():
    frames = []
    n = 44
    for i in range(n):
        fall = (i * 3.0) % 435
        frames.append([('dt_land', 0, 0), ('dt_fire%d' % ((i // 2) % 3), 0, 0), ('dt_ash', 0, fall - 435), ('dt_ash', 0, fall),
                       ('dt_king', 0, 0), ('t_stone', 0, 0)])
    BEATS['daughter'] = dict(len=n / 12.0, hold=12, frames=frames)


beat_daughter()


# ================================================================== the rope
# The King hanged from a bough: behind him the moon, low and huge, going down behind the
# black of the hills, one bone field cut across by three black bars of cloud, the cards'
# strokes round it on the night. He hangs at its edge, not in its middle. He turns a little
# on the rope; the camera holds the stone, so the bough and the night swing round him.
# ROPE_B is the rope's knot on the bough, from the stone.
ROPE_B = np.array([70.0, -250.0])
HANG_LEAN = -24.0
HANG_OFF = (40.0, 24.0)
MOON_C = (-250.0, 160.0)
MOON_R = 380.0


def rp_hz(x):
    return 300 + 16 * math.sin(x * .0052 + .9) + 8 * math.sin(x * .017) - 26 * math.exp(-((x - 560) / 160) ** 2)


@piece('rp_king', [-280, -300, 560, 800])
def rp_king():
    """The rope black with its lay cut in bone, down from the bough behind the head to the
    hangman's coil at the side of the neck, its turns caught on the lit side; the noose
    goes under the beard. The card's rim round all of it, for the night."""
    fig = king_figure('hang', eyes='shut', lean=HANG_LEAN, seed=3400, body_off=HANG_OFF, lx=-1)
    fig_ink = U(*[g for r_, g in fig if r_ in 'kb'])
    COIL0, COIL1 = np.array([58.0, 4.0]), np.array([63.0, 66.0])
    line = [tuple(COIL0), (64, -90), (68, -190), tuple(ROPE_B)]
    rope = U(taper(line, 11.0, 9.0, n=8), taper([tuple(COIL1), (50, 94), (34, 108)], 9.0, 8.0, n=4))
    pts = np.array(spline(line, closed=False, n=8))
    seg = np.cumsum(np.r_[0, np.hypot(*np.diff(pts, axis=0).T)])
    lay = []
    for s_ in np.arange(8.0, seg[-1] - 4, 13.0):
        x, y = np.interp(s_, seg, pts[:, 0]), np.interp(s_, seg, pts[:, 1])
        lay.append(gouge((x - 5, y + 3.0), (x + 4, y - 3.5), 2.4, .25))
    ax = (COIL1 - COIL0) / np.linalg.norm(COIL1 - COIL0)
    nx = np.array([ax[1], -ax[0]])
    coil = LineString([tuple(COIL0), tuple(COIL1)]).buffer(10.0)
    turns = U(*[sl([tuple(COIL0 + ax * t - nx * 9), tuple(COIL0 + ax * (t + 1.5) - nx * 2), tuple(COIL0 + ax * (t + 3.5) + nx * 4)], 3.0, .5) for t in np.arange(6.0, 62.0, 9.0)])
    rope_k = rope.difference(fig_ink)
    ink = U(fig_ink, rope_k, coil)
    return ([('b', halo(ink, 1.8)), ('k', rope_k), ('b', U(*lay).intersection(rope_k.buffer(-1.2)))] + fig +
            [('k', coil), ('b', turns.intersection(coil.buffer(-1.5)))])


@piece('rp_bough', [-1000, -440, 2000, 320])
def rp_bough():
    """The bough across the top as the title's oak is cut (title_cuts.Bough): a limb that
    gnarls, twigs off it in crooked hands, the moon's light along its underside; the
    rope's turns round it at ROPE_B."""
    reseed(9401)
    bx, by = ROPE_B
    limb = Bough([(-1000, by - 74), (-600, by - 46), (-200, by - 22), (bx, by - 10), (400, by - 30), (700, by - 70), (900, by - 120)],
                 [52, 46, 38, 30, 24, 18, 10], 9402, end='broken', knots=[(.3, 1, .16, .05), (.62, -1, .12, .04)], gnarl=.08)
    r = random.Random(9403)
    twigs = []
    for x in [-780, -540, -330, -150, 250, 460, 660]:
        y = np.interp(x, [-1000, -600, -200, bx, 400, 700, 900], [by - 74, by - 46, by - 22, by - 10, by - 30, by - 70, by - 120]) - 10
        twigs.append(taper([(x, y), (x + r.uniform(-50, 50), y - r.uniform(50, 100)), (x + r.uniform(-90, 90), y - r.uniform(110, 170))], 13, 2, n=4))
        if r.random() < .6:
            twigs.append(taper([(x, y + 8), (x + r.uniform(30, 70), y + r.uniform(26, 50))], 7, 1.5, n=3))
    turns = U(*[gouge((bx - 14 + j * 7, by - 32), (bx - 10 + j * 7, by + 6), 8, .4) for j in range(4)])
    ink = U(limb.shape, *twigs)
    lit = U(limb.bark(14, limb.lit_side(MOON_C), 3.4, 5.0, 40, 110, .04, .96, .2, 9410),
            *[gouge((bx - 13 + j * 7, by - 26), (bx - 11 + j * 7, by - 2), 2.4, .3) for j in range(4)])
    return [('b', halo(U(ink, turns), 1.8)), ('k', U(ink, turns)), ('b', lit.intersection(U(ink, turns).buffer(-.8)))]


@piece('rp_sky', [-1100, -520, 2200, 1040])
def rp_sky():
    """The night behind him: black, a few stars; the moon, one bone field, low and huge to
    his left, cut across by three black bars of cloud, the cards' strokes round it, going
    down behind the hills."""
    reseed(9501)
    r = random.Random(9502)
    xs = np.linspace(-1100, 1100, 120)
    land = poly([(x, rp_hz(x)) for x in xs] + [(1100, 520), (-1100, 520)])
    trees = U(*[fir(x, rp_hz(x) + 8, h, 9530 + i) for i, (x, h) in enumerate([(-700, 90), (-664, 130), (-630, 70), (420, 76), (452, 112), (760, 96)])])
    moon = knife(Point(*MOON_C).buffer(MOON_R, 72), .9, .6).difference(land)
    bars = U(streak((-620, -40), (-40, -58), 30, 4), streak((-470, -6), (-180, -12), 9, -1), streak((-560, 150), (-90, 136), 22, -3),
             streak((-520, 236), (40, 250), 26, 3)).intersection(moon.buffer(20))
    night = P_((-1100, -520), (1100, -520), (1100, 520), (-1100, 520)).difference(U(moon, land))
    rays = carve(moon, 9510, into=night, skip=.1)
    stars = []
    tries = 0
    while len(stars) < 14 and tries < 2000:
        tries += 1
        x, y = r.uniform(-1080, 1080), r.uniform(-500, 220)
        if math.hypot(x - MOON_C[0], y - MOON_C[1]) < MOON_R + 110 or any(math.hypot(x - a, y - b) < 140 for a, b in stars):
            continue
        stars.append((x, y))
    stars = U(*[nick_star(x, y, r.uniform(4.0, 7.0), 9520 + i) for i, (x, y) in enumerate(stars)])
    # clouds off the moon's edge, lit by it: long bone cuts in the night to his right
    lit_clouds = U(streak((240, -150), (960, -176), 16, 3), streak((380, -112), (760, -120), 7, -1), streak((300, 40), (1060, 20), 20, -2),
                   streak((520, 84), (880, 80), 8, 1), streak((200, 196), (700, 186), 12, 2)).difference(moon.buffer(60))
    return [('b', U(moon, rays, stars, lit_clouds)), ('k', U(bars, trees))]


@piece('rp_crows', [-1000, -480, 2000, 300])
def rp_crows():
    """Two crows waiting on the bough, hunched."""
    out = []
    bx, by = ROPE_B
    for x, s, flip in [(-420, 1.3, False), (330, 1.15, True)]:
        y = np.interp(x, [-1000, -600, -200, bx, 400, 700, 900], [by - 74, by - 46, by - 22, by - 10, by - 30, by - 70, by - 120]) - 26
        L = crow('perch', 7100 + int(x))
        if flip:
            L = moved(L, 1.0, 0, 0, 0, flipx=True)
        out += moved(L, s, 0, x, y)
    return [('b', U(*[g for r_, g in out[0::4] + out[4::4]])), ('k', U(*[g for r_, g in out if r_ == 'k'])),
            ('b', U(*[g for r_, g in out[2::4]])), ('r', U(*[g for r_, g in out if r_ == 'r']))]


def sway_at(t, amp=2.6, period=3.4):
    return amp * math.sin(2 * math.pi * t / period)


def world_off(theta):
    """Where the world (laid out from the stone at rest) goes when he has swung `theta`
    degrees about ROPE_B: the camera keeps the stone still."""
    a = math.radians(theta)
    R = np.array([[math.cos(a), -math.sin(a)], [math.sin(a), math.cos(a)]])
    d = R @ ROPE_B - ROPE_B
    return float(d[0]), float(d[1])


def beat_rope():
    frames = []
    n = 46
    for i in range(n):
        th = sway_at(i * STEP)
        wx, wy = world_off(th)
        frames.append([('rp_sky', wx * .4, wy * .4), ('rp_bough', wx, wy), ('rp_crows', wx, wy), ('rp_king', 0, 0, 1.0, th), ('t_stone', 0, 0)])
    BEATS['rope'] = dict(len=n / 12.0, hold=0, frames=frames)


beat_rope()


# ================================================================== the crows
# Dawn: the same bough and the same King, the sway nearly gone. The sky is the cards'
# sunburst: the sun coming up out of the land just right of him, the dawn bone, and the
# night going out of it in black rays that are points at the sun and fill toward the top.
# A crow comes down onto his shoulder, black on the dawn, reaches for his eye and draws
# back with a red thread.
CW_SUN = (150.0, 326.0)


@piece('cw_sky', [-1100, -520, 2200, 1040])
def cw_sky():
    reseed(9601)
    r = random.Random(9602)
    hz = lambda x: 318 + 12 * math.sin(x * .007) + 6 * math.sin(x * .023)
    land = poly([(x, hz(x)) for x in np.linspace(-1100, 1100, 100)] + [(1100, 520), (-1100, 520)])
    sky = P_((-1100, -520), (1100, -520), (1100, 330), (-1100, 330))
    sx, sy = CW_SUN
    n = 19
    rays = []
    for j in range(n):
        a = math.pi + (j + .5 + r.uniform(-.2, .2)) * math.pi / n
        hw = math.pi / n * r.uniform(.3, .44)
        r0 = r.uniform(150, 210)
        tip = (sx + r0 * math.cos(a), sy + r0 * math.sin(a))
        rays.append(P_(tip, (sx + 2400 * math.cos(a - hw), sy + 2400 * math.sin(a - hw)), (sx + 2400 * math.cos(a + hw), sy + 2400 * math.sin(a + hw))))
    rays = U(*rays).intersection(sky)
    ring = U(*[sl([(sx + 112 * math.cos(t), sy + 112 * math.sin(t)) for t in np.linspace(a0, a1, 9)], 6.0, .4) for a0, a1 in [(math.pi * 1.04, math.pi * 1.45), (math.pi * 1.53, math.pi * 1.96)]])
    fields = U(sl([(-1000, 350), (-700, 340), (-420, 352)], 4.6), sl([(300, 346), (640, 338), (980, 350)], 4.0), sl([(-600, 404), (-200, 392)], 3.4), sl([(420, 414), (800, 402)], 3.2))
    return [('b', sky), ('k', U(rays, ring, land)), ('b', fields)]


@piece('cw_eyes', [-60, -20, 120, 140])
def cw_eyes():
    """His eyes taken: red in the sockets and threads down the cheeks (the head lolled as
    on the rope)."""
    out = [sl([(ex - 3, ey), (ex - 1, ey + 18), (ex + 2, ey + 38)], 3.4, .3) for ex, ey in [(-17, 43), (17, 43)]]
    out += [P_((-22, 43), (-16, 39.5), (-11, 43), (-16, 46.5)), P_((13, 43), (18, 40), (22, 43.5), (17, 46.5))]
    return [('r', affinity.rotate(U(*out), HANG_LEAN, origin=(0, 0)))]


CROW_PERCH = (-52.0, 160.0)
CROW_S = 1.45


def beat_crows():
    frames = []
    n = 52
    for i in range(n):
        th = sway_at(i * STEP, amp=.9, period=4.0)
        wx, wy = world_off(th)
        f = [('cw_sky', wx * .4, wy * .4), ('rp_bough', wx, wy), ('rp_king', 0, 0, 1.0, th)]
        if i >= 30:
            f.append(('cw_eyes', 0, 0, 1.0, th))
        if i < 8:
            k = (8 - i) / 8
            c = ('cw_crow_land', CROW_PERCH[0] - 160 * k, CROW_PERCH[1] - 220 * k * k)
        elif i < 14:
            c = ('cw_crow_perch', CROW_PERCH[0], CROW_PERCH[1])
        elif i < 30:
            c = ('cw_crow_reach' if (i - 14) % 6 < 3 else 'cw_crow_perch', CROW_PERCH[0], CROW_PERCH[1])
        else:
            c = ('cw_crow_tear', CROW_PERCH[0], CROW_PERCH[1])
        p = turn_pt((c[1], c[2]), th)
        f.append((c[0], p[0], p[1], CROW_S, th, True))
        f.append(('t_stone', 0, 0))
        frames.append(f)
    BEATS['crows'] = dict(len=n / 12.0, hold=31, frames=frames)


beat_crows()


# ================================================================== the lean rat
# The Rat King of the title, kept as the last pass cut it: lean_cuts.gd comes out of
# this code unchanged. Its anatomy (rat_body, rat_head) also stands under the bite's
# rat below, which is recut the cards' way. The knife's tones here are the title rat's
# only; nothing in the Telling uses them.

def knife_lines(region, width, y0, y1, spacing=6.1, seed=1, step=4.0, least=0.35, breaks=True, jitter=0.6, vary=(.8, 1.45)):
    """Horizontal knife lines across `region` from y0 to y1, `width(x, y)` wide; where the
    width falls under `least` the line stops, so every run tapers out by itself. The gap
    between lines varies by `vary` (1 : 2 at most), never a comb."""
    r = random.Random(seed)
    lines = []
    y = y0 + r.uniform(0, spacing * .5)
    k = 0
    bx0, by0, bx1, by1 = region.bounds
    while y < y1:
        yy = y + r.uniform(-jitter, jitter)
        bow = math.sin(k * 1.7) * .4
        seg = LineString([(bx0 - 4, yy), (bx1 + 4, yy)]).intersection(region)
        for g in getattr(seg, 'geoms', [seg]):
            if g.is_empty or g.length < 4:
                continue
            xa, xb = sorted([g.coords[0][0], g.coords[-1][0]])
            cuts = sorted(r.uniform(xa + 20, xb - 20) for _ in range(r.randint(0, 2))) if (breaks and xb - xa > 80) else []
            bounds = [xa] + [c for c in cuts for _ in (0, 1)] + [xb]
            for j in range(0, len(bounds), 2):
                a, b = bounds[j] + (r.uniform(3, 9) if j else 0), bounds[j + 1]
                if b - a < 4:
                    continue
                xs = np.linspace(a, b, max(4, int((b - a) / step)))
                run_t, run_b = [], []
                for x in xs:
                    w = width(x, yy)
                    if w < least:
                        if len(run_t) >= 2:
                            lines.append(poly(run_t + [(x, yy + bow)] + run_b[::-1]))
                        run_t, run_b = [], []
                        continue
                    run_t.append((x, yy - w / 2 + bow))
                    run_b.append((x, yy + w / 2 + bow))
                if len(run_t) >= 2:
                    lines.append(poly(run_t + run_b[::-1]))
        y += spacing * r.uniform(*vary)
        k += 1
    return U(*lines).intersection(region) if lines else Polygon()


def tone(region, angle, width, spacing=6.0, seed=1, least=0.35, step=4.0, breaks=True, vary=(.8, 1.45)):
    """knife_lines laid at `angle` degrees (clockwise from +x on the page)."""
    if region.is_empty:
        return Polygon()
    rot = affinity.rotate(region, -angle, origin=(0, 0))
    a = math.radians(angle)
    ca, sa = math.cos(a), math.sin(a)
    w = lambda x, y: width(x * ca - y * sa, x * sa + y * ca)
    x0, y0, x1, y1 = rot.bounds
    g = knife_lines(rot, w, y0, y1, spacing, seed, step, least, breaks, .5, vary)
    return affinity.rotate(g, angle, origin=(0, 0)) if not g.is_empty else g


def lit_rim(shape, light, w, seed, min_dot=0.3, run=(24, 80), gap=(4, 12), step=2.0, inset=.55):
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
                    line = [tuple(pts[q] - nrms[min(q, n - 1)] * w * inset) for q in range(k, e + 1)]
                    out.append(taper(line, .3, .3, n=2, mid=w * r.uniform(.75, 1.1)))
                k = e + max(1, int(r.uniform(*gap) / step))
            i = j
    g = U(*out) if out else Polygon()
    return g.intersection(shape.buffer(-.4))

def lambert(c, radii, light, z=.55, cylinder=False):
    """A light function over a form taken as an ellipsoid (or an upright cylinder) about c
    with radii (rx, ry), lit from `light` (a page direction, z toward us)."""
    L = np.array([light[0], light[1], z], float)
    L /= np.linalg.norm(L)
    cx, cy = c
    rx, ry = radii

    def f(x, y):
        nx = (x - cx) / rx
        ny = 0.0 if cylinder else (y - cy) / ry
        d = nx * nx + ny * ny
        nz = math.sqrt(1 - d) if d < 1 else 0.0
        n = np.array([nx, ny, nz])
        n /= max(1e-6, np.linalg.norm(n))
        return max(0.0, float(n @ L))
    return f


def model(region, lit, angle, spacing, wmax, seed, thr=.45, gamma=1.3, least=.5, breaks=True, vary=(.8, 1.4)):
    """A form modelled the way an engraver does it: lines across `region` at `angle`,
    fat where `lit(x, y)` is high, thinning to nothing past `thr`, so the lit side of the
    form is a plane of cuts and its shadow side stays black."""
    def width(x, y):
        k = (lit(x, y) - thr) / (1 - thr)
        return wmax * clip(k) ** gamma if k > 0 else 0.0
    return tone(region, angle, width, spacing, seed, least, 3.0, breaks, vary)


def lens(cx, cy, ang, L, w, bow=0.0):
    """One gouge: a lens of a cut L long and w wide at its middle, pointed at both ends,
    laid at `ang` radians, bowed sideways by `bow` of its length."""
    ca, sa = math.cos(ang), math.sin(ang)
    top, bot = [], []
    for t in (-1.0, -.55, 0.0, .55, 1.0):
        hw = w * .5 * max(0.0, 1 - t * t) ** .6
        b = bow * L * (1 - t * t)
        x, y = cx + ca * t * L * .5 - sa * b, cy + sa * t * L * .5 + ca * b
        top.append((x - sa * hw, y + ca * hw))
        bot.append((x + sa * hw, y - ca * hw))
    return Polygon(top + bot[::-1][1:-1])


def gouges(region, width, seed, angle=0.0, spacing=7.0, length=(12.0, 40.0), gap=(2.0, 10.0), least=.5, wobble=4.0, bow=.05, turn=None, scale=None, dither=.6):
    """A worked tone: short gouges in staggered rows across `region`, laid at `angle`
    degrees (clockwise from +x) or at `turn(x, y)` degrees where given, each `width(x, y)`
    wide at its middle and left out where that falls under `least`; `scale(x, y)` grows
    the rows' spacing and the cuts' length (the near ground is cut coarser than the far).
    Thin where it is dark, fat and running together where the light is, to the edges;
    each cut's threshold is shaken by dither so a tone thins out with no hard edge."""
    if region.is_empty:
        return Polygon()
    from shapely.prepared import prep
    a = math.radians(angle)
    ca, sa = math.cos(a), math.sin(a)
    rot = affinity.rotate(region, -angle, origin=(0, 0))
    inside = prep(rot.buffer(4))
    x0, y0, x1, y1 = rot.bounds
    r = random.Random(seed)
    out = []
    y = y0 + r.uniform(0, spacing)
    while y < y1:
        k = 1.0
        x = x0 - r.uniform(0, length[1])
        while x < x1:
            px0, py0 = x * ca - y * sa, x * sa + y * ca
            k = scale(px0, py0) if scale else 1.0
            L = r.uniform(*length) * k
            cxr, cyr = x + L * .5, y + r.uniform(-.2, .2) * spacing * k
            px, py = cxr * ca - cyr * sa, cxr * sa + cyr * ca
            w = width(px, py)
            if w >= least * (1 + dither * (2 * r.random() - 1)) and inside.contains(Point(cxr, cyr)):
                t = (turn(px, py) if turn else angle) + r.uniform(-wobble, wobble)
                out.append(lens(px, py, math.radians(t), L, w * r.uniform(.8, 1.15), bow * r.uniform(-1, 1)))
            x += L + r.uniform(*gap) * k
        y += spacing * r.uniform(.85, 1.2) * (scale(x0 * ca - y * sa, x0 * sa + y * ca) if scale else 1.0)
    return U(*out).intersection(region) if out else Polygon()


# The Rat King: the title's lean rat, recut as a period woodcut. Long and low, crouched to
# spring, facing +x with its feet on y = 120 (the title's frame); a long wedge of a head
# held low, a torn ear laid back, a small eye under a heavy brow, chisel teeth. Every
# drawing of it is a whole figure. RAT_JAW is where the stone sits between its teeth.
RAT_NECK = (93.0, 50.0)
RAT_FEET = (74.0, 116.0)
RAT_HINGE = (102.0, 57.0)
RAT_JAW = (139.0, 61.5)
TAIL0 = [(4, 46), (-10, 55), (-22, 74), (-31, 98), (-44, 120), (-68, 133), (-96, 141), (-122, 147), (-140, 152), (-147, 150)]


def tail_pts(swing=0.0, wave=0.0, phase=0.0):
    """The tail's line, its tip lifted `swing` degrees (turned about the root, more
    toward the tip) and a ripple `wave` degrees running down it at `phase`."""
    root = TAIL0[0]
    L = np.array(TAIL0, float)
    seg = np.linalg.norm(np.diff(L, axis=0), axis=1)
    s = np.concatenate([[0], np.cumsum(seg)])
    s /= s[-1]
    out = [root]
    for i in range(1, len(TAIL0)):
        a = swing * s[i] ** 1.6 + wave * s[i] * math.sin(math.pi * 2 * (s[i] * .8 - phase))
        out.append(turn_pt(TAIL0[i], a, root))
    return out


def rat_body(breath=0.0, hiss=False, swing=0.0, wave=0.0, phase=0.0, light=(-.5, -1.0), with_tail=True, fur=False):
    """The lean body (after lead.lean_body_layers): a deep narrow chest, the belly drawn
    up, the shoulder blades and the pelvis standing out of a bowed back with the spine's
    knobs along it, hard haunches, sinewy forelegs, the far one lifted with the claws
    out; a whip of a tail. Returns (ink, light layers)."""
    import lead
    reseed(84)
    b = breath
    rr = random.Random(85)
    back = spline([(95, 44), (86, 35), (77, 30 - b * .4), (66, 34), (55, 37), (44, 32), (32, 25), (20, 25), (9, 32), (2, 42)], closed=False, n=8)
    back, knobs, _ = lead.knobbed(back, 9, 2.6, 86)
    under = spline([(1, 50), (-3, 60), (0, 72), (7, 84), (16, 93), (27, 96), (35, 88), (41, 76), (46, 72 - b * .4), (54, 82 + b * .8), (66, 94 + b * 1.6),
                    (82, 100 + b * 1.4), (97, 97), (105, 84), (103, 68)], closed=False, n=8)
    torso = poly(back + under)
    shin = taper([(30, 86), (20, 98), (7, 110)], 11, 6.4, n=6)
    hfoot = taper([(6, 110), (18, 117), (34, 119.4)], 7.4, 4.6, n=6)
    hfoot2 = taper([(30, 112), (42, 117), (54, 119.2)], 6, 4, n=5)
    arm = U(taper([(88, 64), (84, 80), (80, 94)], 16, 10, n=6), taper([(80, 94), (88, 106), (99, 115)], 9.4, 6.0, n=6),
            taper([(98, 115), (104, 119), (110, 119.6)], 6.6, 5, n=4))
    arm2 = U(taper([(98, 70), (100, 84), (101, 96)], 12, 8, n=6), taper([(101, 96), (110, 106), (122, 110)], 7.6, 5.0, n=6),
             taper([(121, 110), (127, 110.6), (132, 112)], 5.4, 4.2, n=4))
    tl = tail_pts(swing, wave, phase)
    tail = taper(tl, 7.4, .5, n=8)
    tufts = []
    hk = 1.6 if hiss else 1.0
    for k, (f, l) in enumerate([(0, 5.0), (.13, 8.6), (.3, 6.4), (.42, 9.8), (.6, 7.0), (.77, 4.4), (.92, 6.0)]):
        x = 94 - 34 * f + rr.uniform(-1, 1)
        y = np.interp(x, [60, 66, 77, 86, 95], [36, 34, 30, 35, 44])
        l *= hk * rr.uniform(.9, 1.1)
        tufts.append(taper([(x + 2.6, y + 2.4), (x - 1, y - l * .55), (x - l * .5 - 1, y - l)], 4.4, .3, n=3))
    belly = [taper([(x, y), (x - 1.6, y + 3.6), (x - 3.2, y + 5.6 + d)], 3.4, .3, n=3) for x, y, d in [(57, 86 + b, .8), (71, 97 + b * 1.4, -.6)]]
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
    ink = U(torso, shin, hfoot, hfoot2, arm, arm2, *tufts, *belly)
    if with_tail:
        ink = U(ink, tail)
    # the light: ribs fat at the spine dying down the flank, the knobs nicked, the blade,
    # the haunch's crest, the sinews; then the flank and the haunch hatched across the
    # form, fattest where the light strikes, so the body has weight and is not an outline
    ribs = []
    for k, (x0, y0, L, w, bow) in enumerate([(89, 48, 30, 3.0, 3.0), (80, 44, 41, 3.8, 3.8), (72.5, 47, 45, 3.3, 2.6), (62, 45, 37, 2.7, 3.6), (55.5, 46, 26, 2.2, 2.0),
                                             (47, 43, 15, 1.6, 2.4)]):
        x0 += -k * b * .7
        L += b * 1.6
        pts = [(x0, y0), (x0 + bow, y0 + L * .4), (x0 + bow * .3, y0 + L * .78), (x0 - 2.4, y0 + L)]
        ribs.append(sliver(np.array(spline(pts, closed=False, n=6)), w, .55))
    spine = [sliver(np.array([(x - 2.6, y + 2.2), (x, y + 1.4), (x + 2.6, y + 2.2)]), 2.0, 1.0) for x, y in knobs]
    blade = U(sliver(np.array(spline([(80, 36), (84, 48), (88, 62), (90, 70)], closed=False, n=5)), 3.4, .5),
              sliver(np.array([(73, 38), (76, 47), (80, 56)]), 2.2, .6))
    haunch = U(sliver(np.array(spline([(4, 44), (12, 37), (24, 37), (33, 46), (37, 60), (34, 76), (29, 87)], closed=False, n=6)), 3.6, .4),
               sliver(np.array([(22, 97), (14, 103), (8, 108)]), 2.0, .6))
    sinew = U(sliver(np.array([(84, 97), (91, 106), (97, 112)]), 2.0, .6), sliver(np.array([(86, 68), (84, 80), (82, 90)]), 2.4, .6),
              sliver(np.array([(103, 98), (111, 105), (119, 108)]), 1.8, .6))
    haunch_lit = lambert((20, 62), (22, 30), light, .6)
    hatch_h = model(ell(20, 64, 17, 24, -14).intersection(torso).buffer(-2), haunch_lit, 62, 3.4, 1.9, 87, thr=.5)
    flank_lit = lambert((64, 70), (30, 26), light, .4, cylinder=True)
    rib_zone = P_((48, 44), (92, 50), (98, 90), (60, 90), (44, 70))
    hatch_f = model(rib_zone.intersection(torso).buffer(-2.5).difference(U(*ribs).buffer(2.2)), flank_lit, 72, 4.6, 1.3, 88, thr=.72)
    rings = Polygon()
    for i in range(1, len(tl) - 2, 1):
        if i % 2:
            continue
        p, q = np.array(tl[i]), np.array(tl[i + 1])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nrm = np.array([-d[1], d[0]])
        c = p + (q - p) * .4
        rings = U(rings, gouge(tuple(c - nrm * 3), tuple(c + nrm * 3 + d * 1.5), 1.2 - i * .05))
    rim_ = lit_rim(ink, light, 2.6, 89, .4, run=(14, 40), gap=(6, 16))
    bone = U(*ribs, *spine, blade, haunch, sinew, hatch_h, hatch_f, rim_).intersection(ink.buffer(-.8))
    if fur:
        bone = U(rat_fur(torso, light), *spine, sinew, rim_).intersection(ink.buffer(-.8))
    if not with_tail:
        rings = Polygon()
    return U(ink, claws), [('b', bone), ('b', rings.intersection(tail.buffer(-.3))), ('b', claws)]


def rat_fur(torso, light, seed=91):
    """The body's fur in gouges that follow the form, fat where the light strikes and
    gone into the black where it does not: along the flank from the shoulder back, round
    the haunch, down over the belly; never a rib."""
    flank_lit = lambert((60, 62), (46, 30), light, .45)
    haunch_lit = lambert((20, 64), (20, 26), light, .6)
    hz = ell(20, 64, 21, 28, -14)

    def lit(x, y):
        return max(haunch_lit(x, y), flank_lit(x, y) * .9) if hz.contains(Point(x, y)) else flank_lit(x, y)

    def turn(x, y):
        if hz.contains(Point(x, y)):    # round the haunch
            return math.degrees(math.atan2(y - 64, x - 20)) + 90
        return 190 - 30 * clip((y - 58) / 34)   # back along the flank, falling at the belly
    w = lambda x, y: 1.6 * clip((lit(x, y) - .3) / .7) ** .8
    return gouges(torso.buffer(-1.2), w, seed, 0.0, 2.3, (3.5, 8.0), (1.0, 3.0), least=.32, wobble=7, turn=turn, bow=.12)


def rat_tail(swing=0.0, wave=0.0, phase=0.0, light=(-.5, -1.0)):
    """The tail alone, for the title's flicks: its root under the haunch."""
    tl = tail_pts(swing, wave, phase)
    tail = taper(tl, 7.4, .5, n=8)
    rings = Polygon()
    for i in range(2, len(tl) - 2, 2):
        p, q = np.array(tl[i]), np.array(tl[i + 1])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nrm = np.array([-d[1], d[0]])
        c = p + (q - p) * .4
        rings = U(rings, gouge(tuple(c - nrm * 3), tuple(c + nrm * 3 + d * 1.5), 1.2 - i * .05))
    rim_ = lit_rim(tail, light, 2.2, 90, .4, run=(14, 40), gap=(6, 16))
    return [('k', tail), ('b', U(rings, rim_).intersection(tail.buffer(-.3)))]


def rat_head(jaw=0.0, eye='bone', light=(-.5, -1.0), seed=5200, fur=False):
    """The head, facing +x, unturned: a long wedge of a skull, the masseter's bulge, a
    torn ear laid back, a small eye under the brow; the lower jaw dropped `jaw` degrees
    about the hinge; chisel teeth. eye: 'bone' a glint, 'red' taken by the stone, 'shut'.
    Returns (ink, light layers drawn over it, layers outside it: whiskers)."""
    r = random.Random(seed)
    skull = S((84, 42), (88, 31), (97, 26.5), (107, 28), (117, 33.5), (128, 40.5), (138, 47.5), (144, 52.5), (145.5, 56.5), (141, 59), (132, 59.5),
              (120, 60), (108, 61.5), (97, 61), (89, 55))
    J = lambda g: affinity.rotate(g, jaw, origin=RAT_HINGE)
    lowjaw = J(S((101, 56), (116, 59.5), (130, 60.5), (137, 61.2), (136.5, 65.5), (127, 67.5), (113, 67), (100, 63.5)))
    ear = S((89, 37), (82, 31), (75.5, 24), (74, 17.5), (79, 15), (86, 17.5), (93, 22.5), (98, 29)).difference(U(P_((73, 20.5), (80.5, 21.5), (75, 25.5)), P_((80, 13), (82.5, 18.5), (85.5, 14.5))))
    up_teeth = P_((136.6, 58.5), (140.6, 58.4), (139.8, 66.8), (137.3, 67.3))
    low_teeth = J(P_((131.4, 61.2), (134.6, 60.6), (136.4, 55.2), (133.8, 54.8)))
    ink = U(skull, lowjaw, ear)
    # the light: hatching down the wedge, fat where the light comes from, a heavy brow cut
    # over the eye, the cheek's bulge, nicks on the nose; the ear's thin skin caught
    lit = lambert((114, 40), (32, 15), light, .5)
    eye_c = (110.5, 38.2)
    socket = ell(eye_c[0], eye_c[1], 6.4, 4.6, -10)
    face = skull.difference(socket.buffer(1.5)).buffer(-1.2)
    cuts = [model(face, lit, -62, 3.1, 1.9, seed + 1, thr=.42) if not fur else
            gouges(face, lambda x, y: 1.5 * clip((lit(x, y) - .35) / .65) ** .9, seed + 1, 20.0, 2.0, (2.4, 5.0), (.8, 2.2), least=.3, wobble=8, turn=lambda x, y: 18 + 14 * clip((y - 44) / 14))]
    cuts.append(sl([(99, 31.5), (106, 32.2), (114, 34.4), (119, 37.4)], 2.8, .45))
    cuts.append(sl([(98, 50), (106, 53.5), (117, 55)], 2.2, .5))
    cuts.append(sl([(118, 44.5), (129, 48), (138, 52.4)], 1.9, .5))
    cuts.append(gouge((142.2, 54.2), (144.2, 55.6), 1.6, .2))
    cuts.append(J(sl([(108, 63.2), (120, 64.6), (131, 64)], 1.8, .5)))
    cuts.append(sl([(93, 29), (86, 23), (79.5, 19)], 1.9, .5).intersection(ear.buffer(-.5)))
    out_eye = []
    if eye == 'bone':
        cuts.append(gouge((eye_c[0] - 2.6, eye_c[1] + .4), (eye_c[0] + 2.6, eye_c[1] - .3), 2.3, .5))
    elif eye == 'red':
        out_eye.append(('r', P_((eye_c[0] - 3.4, eye_c[1] + .8), (eye_c[0] - .2, eye_c[1] - 1.9), (eye_c[0] + 3.4, eye_c[1] - .6), (eye_c[0] + .4, eye_c[1] + 2.1))))
    cuts.append(lit_rim(ink, light, 2.4, seed + 5, .35, run=(10, 30), gap=(5, 12)))
    bone = U(*cuts).intersection(ink.buffer(-.6))
    teeth = U(up_teeth, low_teeth.difference(skull)) if jaw > 4 else up_teeth
    whisk = []
    for (a, b_, c_), w in [(((140, 54.5), (150, 49), (163, 45.6)), 1.1), (((140.5, 56), (153, 56.6), (166, 58.5)), 1.0), (((139, 57), (148, 62.5), (157, 69)), .9),
                           (((136, 54), (142, 46), (150, 40)), .8)]:
        whisk.append(taper([a, b_, c_], w, .2, n=4))
    whisk = U(*whisk).difference(ink.buffer(1.0))
    return ink, [('b', bone)] + out_eye + [('b', teeth)], [('b', whisk)]


def rat(breath=0.0, turn=0.0, jaw=0.0, eye='bone', swing=0.0, wave=0.0, phase=0.0, crown=False, hiss=False, light=(-.5, -1.0), seed=5200, with_tail=True, fur=False):
    """The Rat King as one print, the head turned `turn` degrees about its neck."""
    body_ink, body_light = rat_body(breath, hiss, swing, wave, phase, light, with_tail, fur)
    hink, hlight, hout = rat_head(jaw, eye, light, seed, fur)
    T_ = lambda g: affinity.rotate(g, turn, origin=RAT_NECK) if turn else g
    hink = T_(hink)
    nk = RAT_NECK
    neck = furred(spline([(nk[0] - 16, nk[1] + 14), turn_pt((nk[0] - 8, nk[1] - 5), turn, nk), (nk[0] + 2, nk[1] - 8), turn_pt((nk[0] + 10, nk[1] + 6), turn, nk),
                          (nk[0] + 12, nk[1] + 22), (nk[0] - 2, nk[1] + 26)]), 3.6, 4.0, .9, [(.08, .4)], jitter=.6)
    out = [('k', U(body_ink, neck, hink))]
    out += [(r_, g.difference(hink.buffer(.4))) for r_, g in body_light]
    out += [(r_, T_(g)) for r_, g in hlight]
    out += [(r_, T_(g)) for r_, g in hout]
    if crown:
        import lead
        cx, cy = turn_pt((103.0, 30.5), turn, nk)
        out += lead.crown_at(cx, cy, .72, -12 + turn)
    return out


def rat_jaw(turn=0.0):
    """Where the stone sits between the teeth with the head turned `turn` degrees."""
    return turn_pt(RAT_JAW, turn, RAT_NECK)


# ================================================================== the bite's rat
# The lean Rat King of the title (its anatomy is the title's: rat_body, rat_head above),
# recut as a card's rat for the bite: one black mass that stands on the bone mud, the fur
# told by a row of cuts laid back along the spine, the haunch swept, three ribs of a
# starved thing, the sinews; the ear's skin caught; whiskers black on the mud; the eye a
# glint, then red.
_BACK = ([2, 9, 20, 32, 44, 55, 66, 77, 86, 95], [42, 32, 25, 25, 32, 37, 34, 30, 35, 44])


def back_y(x):
    return float(np.interp(x, *_BACK))


def bite_rat(breath=0.0, turn=0.0, jaw=0.0, eye='bone', swing=0.0, wave=0.0, phase=0.0):
    light = (.5, -1.0)
    body_ink, _ = rat_body(breath, False, swing, wave, phase, light, True, False)
    hink, _, _ = rat_head(jaw, eye, light, 5200, False)
    T_ = lambda g: affinity.rotate(g, turn, origin=RAT_NECK) if turn else g
    hink = T_(hink)
    nk = RAT_NECK
    reseed(5300)
    neck = furred(spline([(nk[0] - 16, nk[1] + 14), turn_pt((nk[0] - 8, nk[1] - 5), turn, nk), (nk[0] + 2, nk[1] - 8), turn_pt((nk[0] + 10, nk[1] + 6), turn, nk),
                          (nk[0] + 12, nk[1] + 22), (nk[0] - 2, nk[1] + 26)]), 3.6, 4.0, .9, [(.08, .4)], jitter=.6)
    # the body's cuts, placed: fur laid back along the spine in two uneven rows
    fur_ = []
    r = random.Random(5310)
    for x, l, w in [(90, 8, 1.5), (83, 10, 1.7), (75, 11, 1.8), (67, 10, 1.6), (59, 11, 1.8), (51, 10, 1.6), (43, 11, 1.8), (35, 10, 1.7), (27, 9, 1.6), (19, 8, 1.5), (11, 7, 1.3)]:
        y = back_y(x) + 4.2 + r.uniform(-.6, .6)
        fur_.append(gouge((x, y), (x - l * .92, y + l * .36 + r.uniform(-.8, .8)), w, r.uniform(.3, .9)))
    for x in [86, 71, 55, 39, 24]:
        y = back_y(x) + 10.5 + r.uniform(-.8, .8)
        l = r.uniform(5.5, 7.5)
        fur_.append(gouge((x, y), (x - l * .9, y + l * .42), 1.3, .4))
    b = breath
    cuts = U(*fur_, sl([(7, 46), (20, 41), (31, 52), (34, 70), (28, 87)], 2.3, .45),
             sl([(76 - b, 49), (79 - b, 62), (77 - b, 75 + b)], 1.8, .5), sl([(68 - b, 51), (71 - b, 64), (69 - b, 77 + b)], 1.6, .5), sl([(60 - b, 51), (62 - b, 62), (60 - b, 72)], 1.4, .5),
             sl([(82, 39), (86, 52), (88, 64)], 2.0, .5), sl([(84, 97), (91, 106), (97, 112)], 1.4, .6), sl([(103, 98), (111, 105), (119, 108)], 1.3, .6),
             sl([(26, 90), (18, 100), (10, 108)], 1.4, .6))
    tl = tail_pts(swing, wave, phase)
    rings = []
    for i in range(2, len(tl) - 2, 2):
        p, q = np.array(tl[i]), np.array(tl[i + 1])
        d = (q - p) / max(1e-6, np.linalg.norm(q - p))
        nrm = np.array([-d[1], d[0]])
        c = p + (q - p) * .4
        rings.append(gouge(tuple(c - nrm * 2.6), tuple(c + nrm * 2.6 + d * 1.4), 1.1))
    body_cuts = U(cuts, *rings).intersection(body_ink.buffer(-.7)).difference(hink.buffer(1.0))
    # the head's cuts: the brow, the cheek, the ridge of the nose, a little fur behind the
    # brow, the ear's skin; whiskers black
    ear = S((89, 37), (82, 31), (75.5, 24), (74, 17.5), (79, 15), (86, 17.5), (93, 22.5), (98, 29)).difference(U(P_((73, 20.5), (80.5, 21.5), (75, 25.5)), P_((80, 13), (82.5, 18.5), (85.5, 14.5))))
    eye_c = (110.5, 38.2)
    hc = U(sl([(99, 31.5), (106, 32.2), (114, 34.4), (119, 37.4)], 2.4, .45), sl([(98, 50), (106, 53.5), (117, 55)], 1.9, .5), sl([(118, 44.5), (129, 48), (138, 52.4)], 1.6, .5),
           gouge((142.2, 54.2), (144.2, 55.6), 1.4, .2), gouge((98, 30), (92, 33), 1.4, .3), gouge((101, 35), (95, 39), 1.2, .3),
           sl([(95, 30), (87, 23.5), (80, 19)], 2.4, .5).intersection(ear.buffer(-.6)))
    if eye == 'bone':
        hc = U(hc, gouge((eye_c[0] - 2.6, eye_c[1] + .4), (eye_c[0] + 2.6, eye_c[1] - .3), 2.3, .5))
    J = lambda g: affinity.rotate(g, jaw, origin=RAT_HINGE)
    up_teeth = P_((136.6, 58.5), (140.6, 58.4), (139.8, 66.8), (137.3, 67.3))
    low_teeth = J(P_((131.4, 61.2), (134.6, 60.6), (136.4, 55.2), (133.8, 54.8)))
    teeth = U(up_teeth, low_teeth) if jaw > 4 else up_teeth
    whisk = U(*[taper([a, b_, c_], w, .2, n=4) for (a, b_, c_), w in [(((140, 54.5), (150, 49), (163, 45.6)), 1.0), (((140.5, 56), (153, 56.6), (166, 58.5)), .9),
                                                                      (((139, 57), (148, 62.5), (157, 69)), .8), (((136, 54), (142, 46), (150, 40)), .7)]])
    out = [('b', halo(U(body_ink, neck, hink, T_(teeth)), .9)), ('k', U(body_ink, neck, hink, T_(whisk))), ('b', body_cuts),
           ('b', T_(hc).intersection(hink.buffer(-.5))), ('k', T_(teeth.buffer(.9))), ('b', T_(teeth))]
    if eye == 'red':
        out.append(('r', T_(P_((eye_c[0] - 3.6, eye_c[1] + .8), (eye_c[0] - .2, eye_c[1] - 2.1), (eye_c[0] + 3.6, eye_c[1] - .6), (eye_c[0] + .4, eye_c[1] + 2.3)))))
    return out


# ================================================================== the mud
# Where the crown comes down: a field of mud under a moon off the page, one bone field
# between the black bank and the black of the near ground; two ruts running away into it,
# black water standing in them, puddles holding the moon in a sliver each, hoofprints, the
# clods the crown threw. The bank black on the black night, its top caught in a broken
# cut, its foot torn into the mud. The near ground is black, so the words are cut on
# black; a skull sunk in it on the left and ribs on the right, bone on the black.
FAR = -72.0


def bank_y(x):
    return -112 + 9 * math.sin(x * .0071 + .6) + 5 * math.sin(x * .023 + 2.0) - 16 * math.exp(-((x - 600) / 200) ** 2)


def mud_y(x):
    """The mud's far edge, where it meets the bank."""
    return FAR + 4 * math.sin(x * .013 + .4) + 2 * math.sin(x * .041)


def near_y(x):
    """The near ground's shadow: its edge across the mud."""
    return 214 + 26 * math.sin(x * .0062 + .5) + 14 * math.sin(x * .017 + 1.3) - 30 * math.exp(-((x - 300) / 200) ** 2)


@piece('md_ground', [-1000, -230, 2000, 690])
def md_ground():
    reseed(6101)
    r = random.Random(6102)
    xs = np.linspace(-1000, 1000, 160)
    # the bank: black on the night, its top caught by the moon in a broken cut, its foot
    # torn into the mud in the cards' sawtooth
    bank = poly([(x, bank_y(x)) for x in xs] + [(x, mud_y(x) + 2) for x in xs[::-1]])
    bank = U(bank, saw(edge_of(lambda x: mud_y(x) - 2, 1000, -1000, 80), 12, 26, 6105, vary=(.35, 1.3)))
    bank_lit = U(*[sl(edge_of(lambda x: bank_y(x) + 4, a, b, 12), r.uniform(4.0, 5.6), .4) for a, b in [(-1000, -760), (-700, -380), (-300, -60), (40, 330), (420, 720), (780, 1000)]])
    mud = poly([(x, mud_y(x)) for x in xs] + [(x, near_y(x)) for x in xs[::-1]])
    near = poly([(x, near_y(x)) for x in xs] + [(1000, 460), (-1000, 460)])
    near = U(near, saw(edge_of(near_y, -1000, 1000, 80), 16, 30, 6104, vary=(.4, 1.3)))
    # two ruts running away from us to the bank, black, water in them catching nothing
    ruts = []
    for x0, x1, ph in [(-34, -820, .3), (66, 700, 1.9)]:
        pts = [(x0 + (x1 - x0) * f + 16 * math.sin(f * 5 + ph) * f, mud_y(x0) + 4 + 470 * f) for f in np.linspace(0, 1, 12)]
        ruts.append(taper(pts, 5, 64, n=6))
    rut = U(*ruts)
    pools = [(-430, 40, 96, 12, 2), (330, 10, 66, 8, -1), (-120, 140, 104, 15, 3), (560, 120, 128, 17, -2), (-700, 130, 90, 12, 1)]
    pool = U(*[S((x - a, y + b * .2), (x - a * .5, y - b * .9), (x + a * .2, y - b * .7), (x + a * .9, y - b * .3), (x + a, y + b * .4), (x + a * .3, y + b),
                 (x - a * .4, y + b * .8)) for x, y, a, b, t in pools])
    glints = U(*[streak((x - a * .5, y - b * .15), (x + a * .35, y - b * .3), b * .55, 0) for x, y, a, b, t in pools])
    prints = []
    for j, (x, y) in enumerate([(-560, 18), (-300, 96), (200, 66), (430, 160), (760, 40), (-820, 60)]):
        s = .9 + (y + 72) / 260
        c = ell(x, y, 13 * s, 7 * s, r.uniform(-12, 12)).difference(ell(x, y + 4 * s, 7 * s, 4.2 * s))
        prints.append(c)
    clods = []
    cr = random.Random(6150)
    for j in range(14):
        x, y = cr.uniform(-340, 110), cr.uniform(-50, 50)
        if abs(x) < 46 and abs(y) < 30 or abs(x + 178) < 70 and abs(y + 10) < 40:
            continue
        s = cr.uniform(4, 9)
        clods.append(affinity.rotate(S((x - s, y), (x - s * .3, y - s * .8), (x + s * .9, y - s * .4), (x + s * .6, y + s * .5), (x - s * .4, y + s * .6)), cr.uniform(0, 90), origin=(x, y)))
    dark_on_mud = U(rut, pool, *prints, *clods).intersection(mud.buffer(1))
    # the near ground: black, the ruts' lips caught, a few long ridges, a skull, ribs
    lips = U(sl([(-200, 230), (-380, 330), (-560, 430)], 4.4), sl([(-260, 240), (-450, 340), (-620, 440)], 3.0), sl([(250, 230), (420, 320), (590, 430)], 4.0),
             sl([(300, 236), (480, 330), (650, 440)], 2.8))
    ridges = U(sl([(-980, 280), (-860, 262), (-720, 272)], 3.6), sl([(-120, 300), (60, 288), (180, 298)], 3.0), sl([(700, 300), (860, 286), (990, 296)], 3.4),
               sl([(-900, 380), (-760, 370)], 3.0), sl([(760, 392), (920, 380)], 2.8))
    sx, sy = -620.0, 300.0
    cran = U(ell(sx, sy - 10, 30, 25, -8), S((sx + 14, sy - 2), (sx + 36, sy + 4), (sx + 34, sy + 18), (sx + 12, sy + 18)))
    skull = cran.difference(U(ell(sx + 9, sy - 4, 7, 6, 10), P_((sx + 26, sy + 6), (sx + 31, sy + 5), (sx + 29, sy + 13)),
                              *[P_((sx + 15 + k * 4.4, sy + 14), (sx + 17 + k * 4.4, sy + 14), (sx + 17 + k * 4.4, sy + 19), (sx + 15 + k * 4.4, sy + 19)) for k in range(4)]))
    skull = skull.difference(poly([(x, sy + 12 + 5 * math.sin(x * .3)) for x in np.linspace(sx - 50, sx + 50, 20)] + [(sx + 50, sy + 60), (sx - 50, sy + 60)]))
    skull = skull.difference(sl([(sx - 20, sy - 26), (sx - 6, sy - 4), (sx - 12, sy + 8)], 3.0))
    ribs = []
    for k in range(5):
        x0 = 600 + k * 24
        y0 = 330 + k * 4
        ribs.append(taper([(x0, y0), (x0 - 10 - k * 2, y0 - 30 - k * 3), (x0 - 2, y0 - 56 + k * 4)], 7.0 - k * .6, 1.0, n=5))
    ribs = U(*ribs)
    near_bone = U(lips, ridges).difference(U(cran, ribs).buffer(4)).intersection(near.buffer(-2))
    return [('k', bank), ('b', bank_lit.intersection(bank.buffer(-1))), ('b', mud), ('k', dark_on_mud), ('b', glints.intersection(pool.buffer(-1.5))),
            ('k', near), ('b', U(near_bone, skull, ribs))]


@piece('md_sky', [-1000, -520, 2000, 620])
def md_sky():
    """The night over the field, for the fall: black, a few stars, long cuts of cloud the
    crown falls past."""
    reseed(6201)
    r = random.Random(6202)
    stars = []
    while len(stars) < 18:
        x, y = r.uniform(-980, 980), r.uniform(-500, 60)
        if any(math.hypot(x - a, y - b) < 120 for a, b in stars):
            continue
        stars.append((x, y))
    clouds = U(streak((-980, -400), (-340, -416), 12, 2), streak((-860, -370), (-560, -376), 5, -1), streak((180, -300), (900, -320), 14, -3),
               streak((-500, -170), (60, -186), 9, 2), streak((360, -60), (960, -76), 10, -1), streak((-960, 20), (-420, 6), 7, 1))
    sky = U(*[nick_star(x, y, r.uniform(4.0, 7.0), 6210 + i) for i, (x, y) in enumerate(stars)]).difference(clouds.buffer(10))
    return [('b', U(sky, clouds))]


@piece('md_feather', [-50, -18, 100, 36])
def md_feather():
    """A crow's feather: a black vane parted in two places, its shaft and the barbs along
    its upper edge caught by the moon."""
    vane = S((-36, 1), (-20, -7), (6, -9), (30, -5), (37, 0), (28, 4), (4, 7), (-22, 5))
    vane = vane.difference(U(P_((-6, -10), (0, -10), (-4, -2)), P_((14, 8), (18, 8), (13, 2))))
    shaft = sl([(-38, 1.5), (-10, 0), (20, -1), (36, 0)], 2.4, .7)
    barbs = U(*[gouge((x, -1.5), (x + 7, -6.5), 2.0, .3) for x in (-22, -12, 8, 20)])
    return [('k', vane), ('b', U(shaft, barbs).intersection(vane.buffer(-.4)))]


def splash(k):
    """The mud thrown up where the crown comes down: black clods flung out in arcs, drops;
    drawing k of three, further out and falling."""
    r = random.Random(6300)
    clods, drops = [], []
    for j in range(16):
        a = math.radians(r.uniform(-170, -10))
        sp = r.uniform(.6, 1.4)
        d = (28 + k * 46) * sp
        x = math.cos(a) * d * 1.5
        y = math.sin(a) * d + 30 * k * k * sp * .5
        s = r.uniform(4, 11) * (1 - k * .15)
        clods.append(affinity.rotate(S((x - s, y), (x - s * .3, y - s * .8), (x + s * .9, y - s * .4), (x + s * .6, y + s * .6), (x - s * .4, y + s * .7)), r.uniform(0, 90), origin=(x, y)))
    for j in range(18):
        a = math.radians(r.uniform(-175, -5))
        d = (40 + k * 60) * r.uniform(.5, 1.5)
        x, y = math.cos(a) * d * 1.4, math.sin(a) * d + 26 * k * k
        drops.append(gouge((x, y), (x - math.cos(a) * 10, y - math.sin(a) * 10), r.uniform(2.0, 3.2), .3))
    ink = U(*clods, *drops).difference(ell(0, 0, 20, 18))
    lip = S((-60 - k * 14, 16), (-30, 4 - k * 2), (0, 10), (34, 3 - k * 2), (64 + k * 14, 16), (20, 22), (-24, 22))
    return [('k', U(ink, lip))]


for _k in range(3):
    register('md_splash%d' % _k, [-300, -260, 600, 300], (lambda k=_k: splash(k)))


@piece('md_lip', [-40, -6, 80, 30])
def md_lip():
    """The mud the stone lies in, lipped up round its foot."""
    return [('k', S((-30, 14), (-18, 6), (-6, 9), (8, 7), (22, 5), (32, 13), (12, 19), (-14, 19)))]


@piece('md_crown', [-80, -84, 160, 120])
def md_crown():
    return crown_layers(seed=6400, lx=-1)


@piece('md_crown_empty', [-80, -84, 160, 120])
def md_crown_empty():
    return crown_layers(empty=True, seed=6400, lx=-1)


MUD_LEN = 3.8
MUD_HIT = 12
MUD_S = 1.6                 # the stone and the crown come down to this size with the ground
CROWN_REST = (-178.0, -20.0, -24.0)
CROWN_LIP = (-190.0, 14.0)


def mud_feathers(i):
    out = []
    for x0, y0, sp, r0, rs in [(-190, -150, 26, 20, 23), (230, -230, 20, -40, -17)]:
        if i < MUD_HIT:
            u = (i + 1) / MUD_HIT
            y = y0 - 600 * (u * u) * .55 + 600 * .55
        else:
            y = y0 + (i - MUD_HIT) * sp * .25
        y = min(y, mud_y(x0) - 6)
        x = x0 + 14 * math.sin(i * .5)
        out.append(('md_feather', x, y, 1.0, r0 + rs * math.sin(i * .45)))
    return out


def beat_mud():
    frames = []
    n = int(round(MUD_LEN * 12))
    T = 9
    for i in range(n):
        if i < MUD_HIT:
            u = (i + 1) / MUD_HIT
            oy = 600 * (1 - u * u)
            sc = 1 + (MUD_S - 1) * u * u
            # it leaves the hanged King's head at his lean and tumbles as it falls
            rot = HANG_LEAN * (1 - u) + 9 * math.sin(i * .8) * u
            f = [('md_sky', 0, oy * .25), ('md_ground', 0, oy)] + mud_feathers(i) + [('md_crown', 0, 0, sc, rot), ('t_stone', 0, 0, sc)]
        else:
            k = i - MUD_HIT
            f = [('md_sky', 0, 0), ('md_ground', 0, 0)] + mud_feathers(i)
            if k <= T:
                v = k / T
                cx = CROWN_REST[0] * v
                cy = CROWN_REST[1] * v - 70 * 4 * v * (1 - v)
                rot = CROWN_REST[2] * v ** .8
                f.append(('md_crown_empty' if k else 'md_crown', cx, cy, MUD_S, rot))
            else:
                wob = {T + 1: 8, T + 2: -4, T + 3: 2}.get(k, 0)
                f.append(('md_crown_empty', CROWN_REST[0], CROWN_REST[1], MUD_S, CROWN_REST[2] + wob))
                f.append(('md_lip', CROWN_LIP[0], CROWN_LIP[1], 2.6))
            if k < 3:
                f.append(('md_splash%d' % k, 0, 0, MUD_S))
            f += [('t_stone', 0, 0, MUD_S), ('md_lip', 0, 0, MUD_S)]
        frames.append(f)
    BEATS['mud'] = dict(len=MUD_LEN, hold=MUD_HIT + T + 6, frames=frames)


beat_mud()


# ================================================================== the bite
# The same mud, later: the crown lies where it fell. The lean rat is there, crouched by
# the stone; it lifts its head, scents, lowers it, opens its jaws over the stone and bites
# down; its eye takes the red; its tail lashes. Facing left, cut at BITE_S of its units.
BITE_S = 2.7
BITE_TURN = 30.0
TAIL_DOWN = -22.0          # the tail laid down along the mud, inside a 16:9 page
BITE_POSES = {
    'bt_rat0': dict(turn=-14),
    'bt_rat1': dict(turn=-17, breath=.8, swing=3),
    'bt_rat2': dict(turn=4, breath=.3),
    'bt_rat3': dict(turn=22, jaw=26, breath=.5),
    'bt_rat4': dict(turn=BITE_TURN, jaw=8),
    'bt_rat5': dict(turn=BITE_TURN, jaw=8, eye='red'),
    'bt_rat6': dict(turn=BITE_TURN, jaw=8, eye='red', swing=10, wave=6, phase=.3, breath=.6),
    'bt_rat7': dict(turn=BITE_TURN, jaw=8, eye='red', swing=-4, wave=-5, phase=.6, breath=.2),
}
for _n, _kw in BITE_POSES.items():
    register(_n, [-160, 0, 340, 220], (lambda kw=_kw: bite_rat(**dict(kw, swing=kw.get('swing', 0) + TAIL_DOWN))))


def bite_at():
    """Where the rat's origin goes (flipped, at BITE_S) so its jaw closes on the stone."""
    jx, jy = rat_jaw(BITE_TURN)
    return (jx * BITE_S, -jy * BITE_S)


BITE_LEN = 4.6


def beat_bite():
    frames = []
    n = int(round(BITE_LEN * 12))
    ox, oy = bite_at()
    seq = ['bt_rat0'] * 5 + ['bt_rat1'] * 3 + ['bt_rat0'] * 3 + ['bt_rat1'] * 3 + ['bt_rat2'] * 2 + ['bt_rat3'] * 4 + ['bt_rat4'] * 8 + ['bt_rat5'] * 6
    seq += ['bt_rat6', 'bt_rat6', 'bt_rat7', 'bt_rat7', 'bt_rat5', 'bt_rat5']
    while len(seq) < n:
        seq.append('bt_rat5')
    for i in range(n):
        f = [('md_sky', 0, 0), ('md_ground', 0, 0), ('md_crown_empty', CROWN_REST[0], CROWN_REST[1], MUD_S, CROWN_REST[2]),
             ('md_lip', CROWN_LIP[0], CROWN_LIP[1], 2.6), ('md_lip', 0, 0, MUD_S), (seq[i], ox, oy, BITE_S, 0.0, True), ('t_stone', 0, 0, MUD_S)]
        frames.append(f)
    BEATS['bite'] = dict(len=BITE_LEN, hold=seq.index('bt_rat5') + 2, frames=frames)


beat_bite()


# ================================================================== the title's Rat King
# The lean rat crowned on the title's peak (title_page.gd), its eye taken by the stone:
# its head turned toward each menu word (LEAN_TURNS), each at rest, breathing ('b') and
# hissing ('h'); the tail cut apart (lean_tail0..3) so it flicks by itself, under the
# body at the same origin. Lit from behind by the moon: the light comes from up-left.
LEAN_TURNS = [-4.0, -9.0, -14.0, -19.0]


def title_rat(turn, breath=0, jaw=0, hiss=False, sniff=False):
    """The Lead Rat in profile. The crown and snout turn as one over planted toes."""
    import lead
    reseed(917)
    b = 3.2 * breath
    if sniff:
        turn -= 3.5
    haunch = S((1,74),(7,51-b),(24,38-b),(47,35-b),(71,42-b),
                (96,51-b),(108,63),(99,89),(80,96),(55,99),(22,97),(9,93))
    # Three raised locks break the same low arc as the Lead Rat's dorsal tufts.
    pelt = P_((3,62),(0,43),(12,48),(9,34-b),(27,40-b),(24,28-b),(44,35-b),
              (40,26-b),(62,37-b),(59,31-b),(87,46-b),(79,45-b),(97,53),
              (94,73),(29,75))
    rear = S((10,75),(24,61),(44,67),(48,83),(34,97,'c'),(44,108,'c'),
             (49,112),(28,112),(20,105),(17,97),(10,91))
    elbow = S((80,67),(96,70),(93,88),(85,99,'c'),(96,109,'c'),
              (103,111),(99,115),(80,112),(71,100),(73,88))
    def toes(x,y):
        return U(*[taper([(x-4,y),(x+3,y+i*2),(x+8-abs(i),y+i*3+1)],3.3,.35,n=4)
                   for i in (-1,0,1)])
    body = U(haunch,pelt,rear,elbow,toes(47,114),toes(98,114),
             M(elbow,dx=14,dy=-1),toes(113,111),M(rear,dx=-13,dy=2),toes(34,114))
    grain = G((7,68,31,43-b,3,-7),(12,65,32,49-b,2.4,-5),(20,67,43,59,3.8,-7),
              (32,60,45,75,3,-4),(43,77,32,95,3,-1),(27,86,33,96,2,1),
              (22,98,36,109,2,1),(82,70,75,96,3,2),(96,78,87,101,3,2),
              (77,100,92,111,2,1),(50,67,60,89,3.2,2),(59,62,69,85,2.4,2),
              (18,44,12,37-b,1.8),(39,41,28,33-b,2.4),(58,41,45,31-b,2))
    locks = []
    for x,y,n in [(36,41,5),(48,49,4),(58,56,3)]:
        for i in range(n):
            u,v=x+i*10,y+i*3.1-b
            locks.append(gouge((u+10,v+4),(u-4-i%3,v-2),3.7-i*.28,.95+i*.24))
    # The upper lip is pulled off the big chisel tooth. The hinge, lower
    # incisor and jaw turn together, leaving a wedge of moon in the gape.
    neck=(92,67-b)
    def turn_head(g):
        return affinity.rotate(affinity.translate(g,0,-b),turn,origin=neck)
    def bite(g):
        return affinity.rotate(g,jaw,origin=(106,78))
    skull = S((78,65),(85,52),(99,47),(111,51),(125,62,'c'),(131,64,'c'),
              (129,66,'c'),(139,68),(148,72),(146,78),(139,79),(129,77),
              (115,80),(109,87),(95,91),(79,83))
    whiskers = G((137,73,158,58,1.7,-2.5),(134,74,161,68,1.9,-3),
                 (134,76,163,81,1.55,-2),(140,77,157,92,1.2,-2))
    cheek = P_((111,71),(85,59),(76,69),(90,69),(75,81),(91,78),
               (79,88),(98,84),(93,91),(108,84))
    ear = S((84,62),(71,54),(63,41),(66,33),(78,30),(88,35),(94,47),(91,57))
    ear = ear.difference(P_((61,36),(73,41),(62,43)))
    inner = S((85,56,'c'),(72,49),(68,36),(76,34),(85,38),(89,46),(87,52,'c'),
              (79,40),(74,39),(78,48))
    if sniff:
        # Pivot the ear at its root. The fine whiskers part a beat before
        # the head comes back down. Neither movement shifts a paw.
        ear,inner = [affinity.rotate(g,-13,origin=(85,56)) for g in (ear,inner)]
        whiskers = G((137,73,154,53,1.7,-2.5),(134,74,163,65,1.9,-4),
                     (134,76,161,84,1.55,-2),(140,77,151,94,1.2,-2))
    low = bite(S((101,80),(113,81),(123,86),(134,87),(135,91),(126,96),
                 (110,96),(102,92),(96,91,'c')))
    teeth = U(S((137,76,'c'),(145,76,'c'),(142,84),(137,89,'c'),(138,83)),
              P_((131,77),(135,77),(133,83),(130,81)),
              bite(P_((128,90),(132,83),(134,88),(133,91))))
    # The eye narrows toward the muzzle beneath a hard shelf of bone.
    eye = S((106,58,'c'),(114,61),(124,66,'c'),(118,68),(112,67),(109,63))
    brow = P_((99,51),(113,55),(125,64),(115,59),(116,61),(108,56))
    cracks = G((101,59,91,58,1.7,.3),(108,64,96,63,2.4,.8),
               (122,69,116,72,1.8,-1),(127,67,133,72,2.1,1.2),
               (132,68,139,72,1.3,1),(143,72,148,72,1.45,-1))
    fur = G((107,66,85,74,3.8,1.4),(108,70,91,81,3.5,1.9),
            (104,77,96,85,1.9,.45),(112,75,126,73,2.7,-1.7),
            (90,40,95,52,1.6,-1),(109,56,102,57,1.3,.5))
    jaw_light = bite(G((106,84,131,92,2.8,2.0),(115,91,127,94,1.45,.7)))
    skull = U(skull,cheek,ear,low,ell(147,73,4.6,4.1),teeth.buffer(1.35))
    cuts = U(fur,inner,teeth,brow,cracks,jaw_light)
    light = U(grain,*locks).intersection(body.buffer(-.8)).difference(turn_head(skull))
    cx,cy=turn_pt((105,51-b),turn,neck)
    return [('b',body.buffer(1.1)),('k',U(body,turn_head(skull),turn_head(whiskers))),('b',U(light,turn_head(cuts))),
            ('r',turn_head(eye)),('b',turn_head(ell(116.8,64.5,1.15,.85))),
            *lead.crown_at(cx,cy,.83,9+turn)]


def title_tail(swing=0, wave=0, phase=0):
    """Thickening at the haunch. A loose hook lifts clear of the slope."""
    y = swing*1.6
    pts=[(14,79),(-8,83),(-28,102),(-51,113),(-77,115-wave),
         (-105,111-y),(-126,95-y),(-139,92-y+wave),(-149,100-y+wave)]
    tail = taper(pts,12,.45,mid=6)
    cuts = [sl(pts[:5],2.2)]
    for x in range(-48,0,7):
        cuts.append(gouge((x-8,80),(x+7,120),1.6,.6))
    return [('b',tail.buffer(1.25)),('k',tail),('b',U(*cuts).intersection(tail.buffer(-1)))]


for _k, _turn in enumerate(LEAN_TURNS):
    for _sfx, _kw in [('', {}), ('m', dict(breath=.46,jaw=1.5)), ('b', dict(breath=.97,jaw=3)),
                      ('s', dict(sniff=True,breath=1,jaw=-2)), ('h', dict(jaw=24, hiss=True, breath=.5))]:
        register('lean_%d%s' % (_k, _sfx), [-12, 0, 190, 128],
                 (lambda turn=_turn, kw=_kw: title_rat(turn, **kw)), 'lean')
for _k, _kw in enumerate([dict(), dict(swing=6, wave=4, phase=.2), dict(swing=12, wave=7, phase=.45), dict(swing=5, wave=-5, phase=.7)]):
    register('lean_tail%d' % _k, [-180, 34, 196, 128], (lambda kw=_kw: title_tail(**kw)), 'lean')


# ================================================================== export
def build(name):
    box, f, dest = ART[name]
    layers = f()
    return box, [(r, knife(g, .1, .14)) for r, g in layers if not g.is_empty]


def frame_pieces(beat):
    """Every piece a beat draws, with the largest scale it is drawn at."""
    out = {}
    for f in BEATS[beat]['frames']:
        for e in f:
            s = e[3] if len(e) > 3 else 1.0
            out[e[0]] = max(out.get(e[0], 0.0), s)
    return out


def gd_frames(beat):
    b = BEATS[beat]
    rows = []
    for f in b['frames']:
        items = []
        for e in f:
            name, x, y = e[0], e[1], e[2]
            s = e[3] if len(e) > 3 else 1.0
            rot = e[4] if len(e) > 4 else 0.0
            flip = e[5] if len(e) > 5 else False
            items.append('["%s", %g, %g, %g, %g, %s]' % (name, round(x, 1), round(y, 1), round(s, 3), round(rot, 2), 'true' if flip else 'false'))
        rows.append('[' + ', '.join(items) + ']')
    pieces = frame_pieces(beat)
    pl = ', '.join('["%s", %g]' % (k, round(v, 3)) for k, v in pieces.items())
    return '\t"%s": {"len": %g, "hold": %d, "pieces": [%s],\n\t\t"frames": [\n\t\t\t%s]},' % (beat, b['len'], b['hold'], pl, ',\n\t\t\t'.join(rows))


def export(dests=('story', 'lean')):
    for dest, fname, head in [('story', 'story_cuts.gd', 'the Telling\'s cut pieces and its beats'), ('lean', 'lean_cuts.gd', 'the title\'s Lead Rat')]:
        if dest not in dests:
            continue
        out = os.path.join(ROOT, 'scripts', 'ui', 'menus', fname)
        L = ['## Generated by docs/work/menus/telling/src/telling.py: %s.' % head,
             '## A piece is [box x, y, w, h, [[role, path], ...]]; roles k ink, b bone, r red,',
             '## d dark, g grey, c the Church\'s ink, y the Lead Rat\'s crown. Do not edit.',
             'extends RefCounted', '']
        if dest == 'story':
            L += ['## Where the stone stands on the page; every drawing is laid out from it.',
                  'const STONE_AT := Vector2(%g, %g)' % STONE_AT,
                  '## The beats in story order, and the cold open\'s.',
                  'const ORDER := %s' % ('[' + ', '.join('"%s"' % b for b in ORDER) + ']'),
                  'const COLD := %s' % ('[' + ', '.join('"%s"' % b for b in COLD) + ']'),
                  '## beat -> {len: seconds, hold: the drawing reduced motion holds, pieces: [[piece,',
                  '## largest scale drawn]], frames: one list a twelfth of a second of',
                  '## [piece, x, y from the stone, scale, degrees clockwise, flipped]}.',
                  'const BEATS := {']
            for b in ORDER:
                if b in BEATS:
                    L.append(gd_frames(b))
            L.append('}')
            L.append('')
        L.append('const ART := {')
        for name in ART:
            if ART[name][2] != dest:
                continue
            box, layers = build(name)
            d = '[%s, [' % ', '.join('%g' % v for v in box)
            d += ', '.join('["%s", "%s"]' % (r, path(g)) for r, g in layers if not g.is_empty)
            L.append('\t"%s": %s]],' % (name, d))
            print(name, len(L[-1]))
        L.append('}')
        open(out, 'w', newline='\n').write('\n'.join(L) + '\n')
        print(out, os.path.getsize(out))


if __name__ == '__main__':
    export(tuple(sys.argv[1:]) or ('story', 'lean'))
