"""The Perk picker's three actions, cut as marks beside their words (picker.gd _draw_action):
Reroll, a rat that runs round after its own tail; Skip, a rat that leaps a fallen leaf;
Banish, a leaf that burns from its corner (two drawings of the flame).

They are printed small, about 34 units of the page for the 100-unit box, so a cut is 3 or
more units wide or it is lost; the silhouette carries them.

  python -B actions.py sheet <out.png>     the three on the page's black, large and at size
"""
import math, sys
from kit import *
from rats import paw
MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


# ------------------------------------------------------------------ Reroll
C = (50.0, 51.0)
R0 = 31.0
SNOUT = -62.0           # the snout's bearing; it runs clockwise, bearings grow ahead of it


def ring_at(s, dr=0.0):
    """`s` degrees back from the snout along the ring, `dr` out from its middle line."""
    a = math.radians(SNOUT - s)
    return (C[0] + (R0 + dr) * math.cos(a), C[1] + (R0 + dr) * math.sin(a))


def bearing(s):
    return SNOUT - s


def band(s0, s1, widths, step=3.0):
    """A closed shape along the ring from s0 to s1, half as wide as `widths` [(s, w)] says."""
    ss, ws = zip(*widths)
    s = np.arange(s0, s1 + .01, step)
    w = np.interp(s, ss, ws)
    outer = [ring_at(a, b) for a, b in zip(s, w)]
    inner = [ring_at(a, -b) for a, b in zip(s, w)]
    return outer, inner


def ring_paw(s, side, w, turn, size=.85):
    """A leg and its foot off the body at `s`, on the outer (1) or inner (-1) side."""
    root = ring_at(s - 3 * side * 0, side * (w - 3))
    foot = ring_at(s + turn * .12, side * (w + 4.5))
    rot = bearing(s) + (0 if side > 0 else 180) + turn
    return U(taper([root, foot], 5.6, 3.2), paw(foot[0], foot[1], size, rot))


@motif
def act_reroll():
    reseed(71)
    # The head: a wedge from the snout to the skull, the ears either side of it.
    hw = [(0, .6), (5, 2.8), (12, 4.8), (20, 6.4), (28, 7.2), (34, 6.8)]
    o, i = band(0, 34, hw, 2.0)
    head = poly(o + i[::-1])
    # The body: neck, back, haunch, and down to the root of the tail.
    bw = [(30, 6.4), (44, 7.6), (72, 8.4), (104, 9.6), (128, 9.2), (146, 6.6), (158, 4.2)]
    o, i = band(30, 158, bw, 3.0)
    body = furred(o + i[::-1], 2.4, 4.4, .9, [(.04, .46)])
    # The tail runs on round the ring, thinning, and ends just ahead of the snout.
    tail = taper([ring_at(s, -.9 * math.sin(math.radians(s * 1.8))) for s in range(150, 347, 12)], 7.6, 1.6, n=6)
    ear_at = [ring_at(24, side * 8.4) for side in (1, -1)]
    ears = U(*[ell(x, y, 4.2, 5.0, bearing(24)) for x, y in ear_at])
    legs = U(ring_paw(46, 1, 7.6, 40, .72), ring_paw(46, -1, 7.6, 40, .72), ring_paw(128, 1, 9.2, -36, .8), ring_paw(128, -1, 9.2, -36, .8))
    whisk = U(*[gouge(ring_at(4, side * 1.6), ring_at(-7, side * (7 + j * 3)), 1.6, side * .8) for side in (1, -1) for j in (0, 1)])
    ink = U(head, body, tail, legs, whisk)
    # Black, as the title page's rats: the light on its fur from the upper left, on the
    # ring's outer side, dying into black on the inner side and round the far side.
    def light(x, y):
        r = math.hypot(x - C[0], y - C[1])
        a = math.atan2(y - C[1], x - C[0])
        side = .25 + .75 * max(0.0, math.cos(a - math.radians(-140)))
        return max(0.0, min(1.0, (r - R0 + 4.0) / 8.0)) * side
    flow = lambda x, y: math.degrees(math.atan2(y - C[1], x - C[0])) - 96
    cuts = fur(U(head, body), flow, light, 4.4, 8.4, 1.9, 1.8, 17)
    cuts = cuts.difference(ears.buffer(1.4)).difference(Point(*ring_at(10, 0)).buffer(5.5))
    # The spine's light, the haunch, the tail's rings while the light still reaches it.
    spine = taper([ring_at(s, 2.6) for s in range(46, 122, 6)], .4, .4, n=6, mid=3.0)
    haunch = gouge(ring_at(108, 8.6), ring_at(130, -1.0), 2.6, 2.0)
    rings = U(*[gouge(ring_at(s, 4.0), ring_at(s + 2.6, -4.0), 1.7 - .003 * s, .3) for s in range(168, 250, 13)])
    lip = taper([ring_at(s, 2.8 + s * .2) for s in range(1, 24, 4)], .5, .5, n=6, mid=2.2)
    b = U(cuts, spine, haunch, rings, lip).intersection(ink.buffer(-.9))
    eyes = U(*[ell(*ring_at(11, side * 3.4), 2.1, 1.9) for side in (1, -1)])
    er = U(*[ell(x, y, 2.4, 3.2, bearing(24)) for x, y in ear_at])
    return [('k', ink), ('b', b), ('k', ears), ('b', er), ('r', eyes)]


# ------------------------------------------------------------------ the leaf
def leaf(cx, cy, w, h, turn, seed, torn=None):
    """A Perk leaf, small: a black block with a torn rim, a bone window in its top and two
    lines of bone under it. `torn`: a shape bitten out of it."""
    r = random.Random(seed)
    pts = []
    for side in range(4):
        a = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)][side]
        b = [(w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2), (-w / 2, -h / 2)][side]
        for k in range(5):
            t = k / 5
            nx, ny = (b[1] - a[1]), -(b[0] - a[0])
            n = math.hypot(nx, ny)
            bite = 0 if k == 0 else r.uniform(-.6, .9)
            pts.append((a[0] + (b[0] - a[0]) * t + nx / n * bite, a[1] + (b[1] - a[1]) * t + ny / n * bite))
    card = poly(pts)
    win = P_((-w / 2 + 4.6, -h / 2 + 4.6), (w / 2 - 4.2, -h / 2 + 4.0), (w / 2 - 4.4, h * .08), (-w / 2 + 4.4, h * .10))
    lines = G((-w * .26, h * .24, w * .28, h * .23, 2.6, .3), (-w * .18, h * .36, w * .16, h * .36, 2.2, .2))
    mark = U(gouge((-w * .14, h * .02), (w * .02, -h * .30), 3.4, -1.0), ell(w * .06, -h * .2, 3.0, 2.4))
    win = win.difference(mark)
    out = []
    for g in (card, win, lines):
        g = affinity.rotate(g, turn, origin=(0, 0))
        out.append(affinity.translate(g, cx, cy))
    if torn is not None:
        out = [g.difference(torn) for g in out]
    return out


# ------------------------------------------------------------------ Skip
@motif
def act_skip():
    reseed(72)
    # The rat at the top of its leap, stretched out, nose to the right.
    pts = spline([(95, 38, 'c'), (88, 33), (79, 29), (68, 25), (55, 22), (42, 22), (30, 25), (20, 31), (16, 39), (21, 46), (33, 48), (47, 49), (61, 48), (73, 45), (83, 42), (90, 40)])
    body = furred(pts, 2.8, 4.0, .9, [(.08, .42)])
    ear = S((72, 28), (66, 24), (65, 16), (70, 12), (76, 15), (78, 22), (76, 28))
    fore = U(taper([(78, 42), (87, 49), (96, 53)], 7.4, 3.0), paw(96, 53, .8, 18))
    fore2 = U(taper([(71, 44), (77, 53), (85, 59)], 6.2, 2.8), paw(85, 59, .72, 40))
    hind = U(taper([(26, 41), (15, 44), (4, 44)], 11, 3.2), paw(3, 44, .8, 178))
    hind2 = U(taper([(33, 46), (23, 53), (13, 56)], 8.4, 2.8), paw(12, 56, .72, 168))
    tail = taper([(19, 33), (9, 28), (1, 30), (-4, 38), (-3, 48)], 5.6, .9)
    whisk = G((92, 39, 102, 33, 1.5, -.6), (92, 40, 104, 40, 1.5, -.3))
    ink = U(body, fore, fore2, hind, hind2, tail, whisk)
    # Black, as the title page's rats: the light on the back's fur from above, dying
    # into black under it.
    lt = lambda x, y: max(0, min(1, (40 - y) / 13)) * (1 if 20 < x < 80 else .5)
    cuts = fur(body, lambda x, y: 174 + (y - 30) * .5 + (x - 50) * .12, lt, 4.6, 9.0, 1.9, 1.9, 8)
    cuts = cuts.difference(ear.buffer(1.8)).difference(ell(86, 35, 6.0, 4.6))
    haunch = gouge((36, 27), (28, 45), 2.6, 4.2)
    legs = G((79, 45, 92, 51.5, 2.2, .6), (12, 43.6, 22, 42.4, 2.0, -.3))
    lip = gouge((93, 37.5), (84, 39.4), 2.0, .4)
    tailring = U(*[gouge((x, y - 2.8), (x + .8, y + 2.8), 1.5, .2) for x, y in [(12, 29.6), (5, 28.4), (-.6, 32)]])
    b = U(cuts, haunch, legs, lip, tailring).intersection(ink.buffer(-.9))
    eye = ell(85.5, 34.2, 2.2, 2.0)
    er = ear.buffer(-2.4).difference(G((75, 26, 70, 15, 2.8, -1)))
    # Over the top and on its way down: nose a little under the level.
    tip = lambda g: affinity.rotate(g, 8, origin=(50, 38))
    ink, b, ear, er, eye = tip(ink), tip(b), tip(ear), tip(er), tip(eye)
    # The leaf it clears, knocked over on its back edge.
    card, win, lines = leaf(50, 80, 32, 32, -14, 5)
    return [('k', U(ink, card)), ('b', U(b, win, lines)), ('k', ear), ('b', er), ('r', eye)]


# ------------------------------------------------------------------ Banish
FLAMES = [
    # tongue tips: main, right, left; and the ash
    dict(main=(70, 3), right=(88, 20), left=(50, 16), ash=[(86, 8, 20), (93, 31, -30), (77, -4, 50)]),
    dict(main=(64, 6), right=(86, 27), left=(54, 12), ash=[(90, 12, -10), (82, 1, 35), (95, 26, 70)]),
]


def flame(d):
    """A flame off the leaf's burnt corner: red, a bone heart, an ink rim."""
    mx, my = d['main']
    rx, ry = d['right']
    lx, ly = d['left']
    outer = S((46, 46), (46, 36), (lx, ly, 'c'), (55, 30), (60, 22), (mx, my, 'c'), (70, 18), (75, 26), (rx, ry, 'c'), (80, 36), (79, 46), (72, 54), (60, 56), (50, 53))
    heart = S((55, 47), (56, 39), (61, 32), (63, 23, 'c'), (66, 31), (70, 38), (71, 46), (65, 51), (59, 51))
    return outer, heart


def banish(d):
    reseed(73)
    # What has burnt away: the leaf's top right, behind a ragged edge.
    burnt = P_((40, 20), (47, 34), (52, 37), (57, 44), (64, 47), (70, 54), (76, 57), (100, 60), (100, 0), (40, 0))
    card, win, lines = leaf(42, 60, 40, 54, -10, 9, burnt)
    outer, heart = flame(d)
    ash = U(*[M(P_((x - 3.4, y), (x - .6, y - 2.6), (x + 3.2, y - .4), (x + .4, y + 2.6)), rot=a, o=(x, y)) for x, y, a in d['ash']])
    # Embers along the burnt edge, under the flame.
    embers = G((38, 24, 46, 35, 2.2, -.6), (58, 45.5, 66, 49, 2.0, .3), (70, 55.5, 76, 58, 1.8, .2))
    fire = outer.difference(heart)
    return [('k', U(card, outer.buffer(2.4, join_style=1), ash)), ('b', U(win, lines)), ('r', U(fire, embers.intersection(card.buffer(1.2)))), ('b', heart)]


@motif
def act_banish():
    return banish(FLAMES[0])


@motif
def act_banish_b():
    return banish(FLAMES[1])


# ------------------------------------------------------------------ preview
def sheet(out):
    """As picker_emblems.gd prints them: the ground's rim in bone under the motif, on black."""
    from PIL import Image, ImageDraw
    INK, BONE, RED = (25, 21, 18), (255, 241, 207), (152, 41, 31)
    col = {'g': BONE, 'k': INK, 'b': BONE, 'r': RED}

    def draw(layers, size):
        ss = 3
        W = size * ss
        im = Image.new('RGB', (W, W), (22, 19, 17))
        sc = W / 130.0
        ls = [('g', rim([(0, unary_union([g for _, g in layers]).buffer(-.95).buffer(.95))], 1.7 + .65))] + layers
        for role, g in ls:
            for p in polys(g):
                m = Image.new('L', (W, W), 0)
                d = ImageDraw.Draw(m)
                d.polygon([((x + 15) * sc, (y + 15) * sc) for x, y in p.exterior.coords], fill=255)
                for h in p.interiors:
                    d.polygon([((x + 15) * sc, (y + 15) * sc) for x, y in h.coords], fill=0)
                im.paste(col[role], (0, 0), m)
        return im.resize((size, size), Image.LANCZOS)

    names = list(MOTIFS)
    big = 300
    small = [44, 66, 88]      # the 130 box at 1080 and 1440 (and larger), in pixels
    im = Image.new('RGB', (len(names) * (big + 10) + 10, big + 120), (22, 19, 17))
    for i, n in enumerate(names):
        layers = [(r, knife(g, .12, .16)) for r, g in MOTIFS[n]()]
        x = 10 + i * (big + 10)
        im.paste(draw(layers, big), (x, 10))
        sx = x
        for s in small:
            im.paste(draw(layers, s), (sx, big + 20))
            sx += s + 8
        ImageDraw.Draw(im).text((x, big + 105), n, fill=(255, 241, 207))
    im.save(out)


if __name__ == '__main__':
    if sys.argv[1] == 'sheet':
        sheet(sys.argv[2])
