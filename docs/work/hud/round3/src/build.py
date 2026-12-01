"""Generate design.html, The Scribe's Anatomy (HUD round 3).

One object: a plague scribe's notebook. Four leaves torn from the same sheet
sit in the corners of the screen. The scribe writes in a shaking iron-gall
hand (round 2 #3, The Dying Scribe) and has copied the anatomist's
engravings onto the leaves in the same ink (round 2 #5, The Anatomist's
Plate): the opened rat whose ribs are the Lead Rat's health, the graduated
candle clock, the lancets and the Rat-catcher's neck with its bubo.

Colour is rubrication: iron-gall black for everything, vermilion only for
what matters right now (lost ribs, Infection, the newest Outcry stroke, the
Vigilance tier, the Candle flame, a small paragraph mark at each note).

Gauges share one grammar: solid ink is what you have, pricked dots are what
is missing, red is what has been lost or is dangerous.

Every element the contrast checker measures carries data-box (name),
data-group (target group) and, for text, data-cap (cap height in px).

Run from anywhere: python build.py  ->  ../design.html
"""
from pathlib import Path
from random import Random
from math import sin, cos, tau, hypot, pi
from html import escape
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen

ROOT = Path(__file__).resolve().parents[1]
rng = Random(1347)

INK = '#110c09'      # iron-gall: values and drawings
LABEL = '#1a130e'    # labels
DIM = '#241a13'      # quiet words (other Vigilance tiers, the year, captions)
RED = '#b2271a'      # rubric vermilion
PAPER = '#f1e5c9'    # the leaves
TINT = '#dcc59d'     # flesh wash inside the engravings
UNDER = '#2e2016'    # the leaf's dark broken edge

COLOUR = {'live': INK, 'name': INK, 'label': LABEL, 'dim': DIM, 'minor': DIM,
          'redtext': RED, 'redmark': RED, 'gauge': INK}

out = []
fonts = {}
ext = []   # extents of what is written on the current leaf (local coords)


def add(s):
    out.append(s)


def group(transform, attr=''):
    add(f'<g transform="{transform}" {attr}>')


def end():
    add('</g>')


def path(d, fill=INK, stroke='none', w=1, attr=''):
    add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" {attr}/>')


def line(d, w=1, col=INK, attr=''):
    path(d, 'none', col, w, 'stroke-linecap="round" stroke-linejoin="round" ' + attr)


def tag(name, kind, extra=''):
    """Open a group the contrast checker measures."""
    add(f'<g data-box="{escape(name)}" data-group="{kind}" {extra}>')


# --------------------------------------------------------------- the hand
# Per style: face, baseline jitter, lean range, slow tremor amplitude, pressure range.
HANDS = {
    'caption': ('constanb', .9, (-2.5, 2.5), 1.2, (.9, 1.3)),
    'major':   ('palabi',   1.1, (-3.5, 3.0), 1.1, (.95, 1.25)),
    'script':  ('palai',    1.4, (-4.5, 4.0), 1.6, (.85, 1.45)),
    'note':    ('palai',    1.1, (-3.5, 3.5), 1.3, (.85, 1.35)),
}
TRACK = {'caption': 1.2, 'major': .4, 'script': 0, 'note': 0}


def font(face):
    if face not in fonts:
        fonts[face] = TTFont(f'C:/Windows/Fonts/{face}.ttf')
    return fonts[face]


def width(value, size, style):
    f = font(HANDS[style][0])
    cmap, hmtx, upm = f.getBestCmap(), f['hmtx'], f['head'].unitsPerEm
    w = 0
    for ch in value:
        char = ch.upper() if style == 'caption' else ch
        cap = .95 if style == 'caption' and ch.islower() else 1
        w += hmtx[cmap[ord(char)]][0] * size * cap / upm + TRACK[style]
    return w - TRACK[style]


def txt(x, y, value, size, style='caption', kind='label', name=None, color=None,
        attr='', inside=None, anchor='start', live=False, heavy=1.0):
    """Write a word as glyph outlines in a shaking hand; returns the end x.

    inside: callable drawing extra ink (strike-outs, underlines) into the
    word's own group, so the checker counts it as the word's ink.
    """
    face, jit, lean, tremor, press = HANDS[style]
    f = font(face)
    glyphs, cmap, upm = f.getGlyphSet(), f.getBestCmap(), f['head'].unitsPerEm
    if anchor != 'start':
        w = width(value, size, style)
        x -= w if anchor == 'end' else w / 2
    hand = Random(value + style + str(size))
    color = color or COLOUR[kind]
    phase = hand.uniform(0, tau)
    x0 = x
    marks, tops = [], []
    # Big figures shake less: the hand slows down for what matters.
    calm = .55 if size >= 40 else 1
    for ch in value:
        char = ch.upper() if style == 'caption' else ch
        cap = .95 if style == 'caption' and ch.islower() else 1
        scale = size * cap / upm
        gname = cmap[ord(char)]
        pen = SVGPathPen(glyphs)
        glyphs[gname].draw(pen)
        if char.isupper() or char.isdigit():
            bp = BoundsPen(glyphs)
            glyphs[gname].draw(bp)
            tops.append(bp.bounds[3] * scale)
        baseline = y + (sin((x - x0) * .05 + phase) * tremor + hand.uniform(-jit, jit)) * calm
        angle = hand.uniform(*lean) * calm
        weight = (19 if style in ('script', 'note') else 6) * hand.uniform(*press) * heavy
        if style in ('script', 'note') and size < 24:
            weight *= 2.4   # small script is pressed harder so its hairlines hold
        if pen.getCommands():
            marks.append((pen.getCommands(), f'translate({x:.2f} {baseline:.2f}) rotate({angle:.2f}) scale({scale:.6f} {-scale:.6f})', weight))
        x += glyphs[gname].width * scale + TRACK[style]
    capx = min(tops) if tops else size * f['OS/2'].sxHeight / upm
    ext.append((x0, y - size * .74, x - TRACK[style], y + size * .2))
    lv = ' data-live="1"' if live or kind == 'live' else ''
    add(f'<g role="img" aria-label="{escape(value)}" data-box="{escape(name or value)}" '
        f'data-group="{kind}" data-cap="{capx:.1f}"{lv} {attr}>')
    for d, tr, weight in marks:
        path(d, color, color, f'{weight:.1f}', f'transform="{tr}"')
    if inside:
        inside()
    end()
    return x - TRACK[style]


def rubric(x, y, size=24, name='Rubric'):
    """A small vermilion paragraph mark opening a note."""
    return txt(x, y, '\u00b6', size, 'major', 'redmark', name=name)


# --------------------------------------------------------------- the paper
def torn(points, seed, bite=4.0):
    """Tear a coarse outline: short irregular runs, the odd deeper bite."""
    rand = Random(seed)
    edge = []
    for (x, y), (xx, yy) in zip(points, points[1:] + points[:1]):
        length = hypot(xx - x, yy - y)
        nx, ny = -(yy - y) / length, (xx - x) / length
        t = 0
        while t < length:
            off = rand.uniform(-bite, bite) * (.5 if t == 0 else 1)
            if rand.random() < .12:
                off += rand.choice((-1, 1)) * bite * 1.6
            edge.append(f'{x + (xx - x) * t / length + nx * off:.1f} {y + (yy - y) * t / length + ny * off:.1f}')
            t += rand.uniform(9, 26)
    return 'M' + ' L'.join(edge) + 'Z'


def leaf(points, seed, box, bite=3.5, fox=()):
    """A leaf torn from the scribe's sheet: dark broken edge, sheet, faint fibres,
    and a few rust freckles (foxing) kept to the empty margins."""
    d = torn(points, seed, bite)
    x, y, w, h = box
    add(f'<defs><clipPath id="c{seed}"><path d="{d}"/></clipPath></defs><g filter="url(#tear)">')
    path(d, UNDER, attr='transform="translate(2.5 2.5)"')
    path(d, PAPER)
    add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" clip-path="url(#c{seed})" filter="url(#fibres)" opacity=".09"/>')
    end()
    rand = Random(seed + 'fox')
    add(f'<g clip-path="url(#c{seed})" fill="#8b5a2c">')
    for x0, y0, x1, y1, n in fox:
        for _ in range(n):
            fx, fy = rand.uniform(x0, x1), rand.uniform(y0, y1)
            add(f'<ellipse cx="{fx:.1f}" cy="{fy:.1f}" rx="{rand.uniform(.6, 2.3):.1f}" ry="{rand.uniform(.5, 1.7):.1f}" '
                f'transform="rotate({rand.uniform(0, 180):.0f} {fx:.1f} {fy:.1f})" opacity="{rand.uniform(.14, .3):.2f}"/>')
    end()


# --------------------------------------------------------------- scribe's marks
def blot(x, y, r, drops=7, reach=(1.3, 3.8), seed=None, col=INK):
    rand = Random(seed) if seed is not None else rng
    points = []
    add('<g filter="url(#wick)">')
    for i in range(25):
        a = tau * i / 25
        rr = r * rand.uniform(.65, 1.3)
        points.append(f'{x + cos(a) * rr:.1f} {y + sin(a) * rr:.1f}')
    path('M' + ' L'.join(points) + 'Z', col)
    for _ in range(drops):
        a = rand.uniform(0, tau)
        dist = r * rand.uniform(*reach)
        px, py = x + cos(a) * dist, y + sin(a) * dist
        s = rand.uniform(.6, 1.3)
        path(f'M{px:.1f} {py:.1f}q{-2 * s:.1f} {-2 * s:.1f} {-.4 * s:.1f} {-3.1 * s:.1f}l{2.1 * s:.1f} {1.5 * s:.1f}Z', col)
    end()


def dropped_blot(x, y, r, seed):
    """A blot that fell from the nib: a lobed body, a crown of beads, flung tails."""
    rand = Random(seed)
    add('<g filter="url(#wick)">')
    pts = []
    for i in range(36):
        a = tau * i / 36
        rr = r * (1 + .22 * sin(a * 3 + 1) + .12 * sin(a * 7)) * rand.uniform(.88, 1.12)
        pts.append(f'{x + cos(a) * rr:.1f} {y + sin(a) * rr:.1f}')
    path('M' + ' L'.join(pts) + 'Z')
    for i in range(14):
        a = rand.uniform(0, tau)
        dist = r * rand.uniform(1.25, 2.1)
        rr = rand.uniform(.7, 1.9)
        path(f'M{x + cos(a) * dist - rr:.1f} {y + sin(a) * dist:.1f}a{rr:.1f} {rr:.1f} 0 1 0 {2 * rr:.1f} 0a{rr:.1f} {rr:.1f} 0 1 0 {-2 * rr:.1f} 0Z')
    for a in (rand.uniform(-.6, .2), rand.uniform(2.2, 2.8), rand.uniform(3.6, 4.2)):
        L = r * rand.uniform(1.6, 2.6)
        bx, by = x + cos(a) * r * .8, y + sin(a) * r * .8
        ex, ey = x + cos(a) * (r + L), y + sin(a) * (r + L)
        w = r * .32
        nx, ny = -sin(a) * w, cos(a) * w
        path(f'M{bx + nx:.1f} {by + ny:.1f}L{ex:.1f} {ey:.1f}L{bx - nx:.1f} {by - ny:.1f}Z')
    end()


def spatter(x, y, angle, spread, count, reach, seed, size=(.6, 2.2)):
    """Flecks flung off a jabbing nib, thinning with distance."""
    rand = Random(seed)
    add('<g filter="url(#wick)">')
    for _ in range(count):
        a = angle + rand.uniform(-spread, spread)
        d = rand.uniform(*reach)
        px, py = x + cos(a) * d, y + sin(a) * d
        s = rand.uniform(*size) * (1.15 - d / (reach[1] * 1.6))
        tail = s * rand.uniform(1.2, 3.2)
        path(f'M{px:.1f} {py:.1f}l{cos(a + 1.57) * s:.1f} {sin(a + 1.57) * s:.1f}l{cos(a) * tail:.1f} {sin(a) * tail:.1f}l{cos(a - 1.57) * 2 * s:.1f} {sin(a - 1.57) * 2 * s:.1f}Z')
    end()


def scratch(x0, y0, x1, y1, passes, w, seed, rise=3.0, col=INK):
    """A strike-out scrubbed back and forth."""
    rand = Random(seed)
    line(f'M{x0:.1f} {y0:.1f}Q{(x0 + x1) / 2:.1f} {(y0 + y1) / 2 + rand.uniform(-2, 2):.1f} {x1:.1f} {y1:.1f}', w * 1.2, col)
    pts = []
    for i in range(passes + 1):
        t = i / passes
        x = x1 + (x0 - x1) * t + rand.uniform(-2, 2)
        y = y1 + (y0 - y1) * t + (rise if i % 2 else -rise) + rand.uniform(-1, 1)
        pts.append(f'{x:.1f} {y:.1f}')
    line('M' + ' L'.join(pts), w * .7, col)


def ruling(x, y, length, tilt, wander=1.0, seed='rule'):
    """The nib wanders, lifts, catches in a bead of ink and restarts on a new track."""
    rand = Random(seed)
    group(f'translate({x} {y}) rotate({tilt})')
    for start, stop, pressure, drop in [(0, .44, 2.6, 0), (.40, .78, 1.8, 1.4), (.80, 1, 1.2, -1.0)]:
        points, tails = [], []
        for i in range(25):
            t = i / 24
            xx = length * (start + (stop - start) * t)
            yy = (sin(xx * .11) * .8 + sin(xx * .031) * 2.6) * wander + drop * t + rand.uniform(-.6, .6)
            points.append(f'{xx:.1f} {yy:.1f}')
            tails.append(f'{xx:.1f} {yy + pressure * (1 - t * .8) + .3:.1f}')
        path('M' + ' L'.join(points + tails[::-1]) + 'Z')
        if start:
            sx = length * start
            sy = (sin(sx * .11) * .8 + sin(sx * .031) * 2.6) * wander
            path(f'M{sx - 1.5:.1f} {sy + 1:.1f}a2.4 2.1 0 1 0 4.8 0a2.4 2.1 0 1 0 -4.8 0Z')
    end()


def thumbprint(x, y, rot, opacity=.16):
    group(f'translate({x} {y}) rotate({rot})')
    add(f'<g filter="url(#wick)" opacity="{opacity}">')
    for i in range(0, 17, 2):
        rx, ry = 3 + i * 1.3, 4 + i * 1.8
        path(f'M{-rx} 2C{-rx * 1.3} {-ry} {rx * .8} {-ry * 1.4} {rx} -2s{-rx * .4} {ry} {-rx} {ry * .85}',
             'none', INK, 1.6, f'stroke-dasharray="{8 + i} 2 5 2"')
    path('M-20 14q12 14 30 9 6 -2 9 -9q-6 10 -20 9t-19 -9Z')
    end()
    end()


def quill_stroke(x0, y0, x1, y1, w, seed, col=INK):
    """One pressed downstroke: heavy where the nib lands, tailing off, a small hook."""
    rand = Random(seed)
    n = 9
    L = hypot(x1 - x0, y1 - y0)
    nx, ny = -(y1 - y0) / L, (x1 - x0) / L
    left, right = [], []
    for i in range(n + 1):
        t = i / n
        px = x0 + (x1 - x0) * t + sin(t * 3 + rand.uniform(0, .4)) * .6
        py = y0 + (y1 - y0) * t
        half = w * (1.05 - .62 * t) / 2 * rand.uniform(.92, 1.08)
        left.append(f'{px + nx * half:.1f} {py + ny * half:.1f}')
        right.append(f'{px - nx * half:.1f} {py - ny * half:.1f}')
    path(f'M{x0 - 1:.1f} {y0 - 1.2:.1f}L' + ' L'.join(left + right[::-1]) + 'Z', col)
    line(f'M{x1:.1f} {y1:.1f}q-2 2 -4 1', w * .35, col)


# --------------------------------------------------------------- the engravings
def ink_path(d, fill='none', width=1, stroke=INK, extra=''):
    """#5's drawing primitive, in the scribe's ink."""
    add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" '
        f'stroke-linecap="round" stroke-linejoin="round"{extra}/>')


def oval(x, y, rx, ry, fill, stroke=INK, width=1, extra=''):
    add(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"{extra}/>')


RIB_X = [81 + i * 15 for i in range(8)]
RIB_H = [10 + 8 * sin((i + 1) * pi / 9) for i in range(8)]
LOST = {6, 7}
NUM_Y = -16
NUM_X = [134 + (i - 3.5) * 27 for i in range(8)]


def rat(RX, RY, S):
    """Fig. I: the Lead Rat pinned on its back and opened; the ribs are its health."""
    group(f'translate({RX} {RY}) scale({S})')
    # Tail, then the near and far limbs.
    ink_path('M215 44C238 42 239 70 257 71C273 72 277 53 268 49C281 52 276 77 255 76C235 75 235 53 214 51Z', TINT, 1.1)
    for j in range(10):
        t = j / 10
        ink_path(f'M{222 + 29 * t} {46 + 23 * t}q-1 1 -2 4', width=.65)
    for side in (1, -1):
        add(f'<g transform="translate(0 48) scale(1 {side})">')
        for d in ['M173 14C184 19 183 32 197 38L213 45 221 43 215 47 222 47 228 45 222 50 213 49 220 53 211 50 201 46Q189 44 185 40L165 29Z',
                  'M77 14Q67 17 64 25L54 33 46 32 40 34 47 35 40 37 48 36 42 40 51 36 49 40 59 36Q68 29 73 27L86 23Z']:
            ink_path(d, TINT, 1.05)
        for j in range(5):
            ink_path(f'M{175 + j * 1.6} {24 + j * .7}q4 9 14 15', width=.55)
            ink_path(f'M{64 + j * 2} {25 + j * .2}l-9 8', width=.55)
        end()
    body = 'M9 49Q13 45 22 42C29 40 38 32 46 32C54 32 62 37 68 35C88 22 111 18 143 19C183 17 209 25 218 39Q225 48 217 58C205 79 174 79 145 77Q93 78 67 60C55 59 45 65 34 60L17 54Q12 54 9 49Z'
    ink_path(body, TINT, 1.3)
    add(f'<clipPath id="hide"><path d="{body}"/></clipPath><g clip-path="url(#hide)">')
    for s in (1, -1):
        for j in range(5):
            ink_path(f'M60 {48 + s * (9 + j * 2)}C90 {48 + s * (30 + j * 2)} 125 {48 + s * (25 + j * 2)} 163 {48 + s * (24 + j * 2)}S209 {48 + s * (13 + j * 2)} 222 {48 + s * j * 2}', width=.6)
    end()
    for s in (1, -1):
        add(f'<g transform="translate(0 48) scale(1 {s})">')
        ink_path('M39 12C38 20 47 24 53 19Q55 15 50 11L48 15Q43 17 39 12Z', 'url(#hatch)', .9)
        ink_path('M40 15Q43 21 49 18M31 9q3 3 6 2M29 9l4 2')
        for j in range(7):
            ink_path(f'M{26 + j * 2.7} {4 + j * .65}q6 4 11 2', width=.6)
        for j in range(12):
            ink_path(f'M{35 + j * 2.7} {4 + j * .26}q5 1 8 -1.6', width=.48)
        ink_path('M17 3Q22 2 28 4M43 10Q50 11 54 8M52 11Q60 10 65 6', width=.65)
        # Retracted skin pinned back from the margin of the cut.
        for x, w in [(72, 62), (135, 65)]:
            ink_path(f'M{x} 8q17 3 {w} 4q-12 8 -17 22q-5 -3 -12 -3T{x} 8Z', PAPER, 1)
            for j in range(1, 11):
                a = x + j * (w - 5) / 11
                ink_path(f'M{a:.2f} {11 + 2 * sin(j / 11 * pi):.2f}Q{a + 5} 20 {x + w - 17 + (j - 6) * 1.5} {30 - abs(j - 6) * .6}', width=.5)
            ink_path(f'M{x + 3} 11Q{x + 12} 25 {x + w - 19} 34l-2 -3Q{x + 17} 23 {x + 3} 11Z', 'url(#hatch)', .64)
            u = x + w - 18
            ink_path(f'M{u - 3} 25l5 13', width=1.35)
            oval(u + 2, 38, 2.1, 2.1, INK)
        end()
    ink_path('M12 48Q15 45 19 47L16 50Z', INK, .65)
    ink_path('M19 48Q25 47 31 46L35 48 31 50Q26 51 19 49Z', 'url(#hatch)', .75)
    # The open thorax: a pale bed of pleura so the ribs stand out hard in ink.
    ink_path('M69 48C82 31 111 29 140 30Q173 28 199 41L208 48Q196 65 162 67C121 69 83 66 69 48Z', PAPER, 1.4)
    for s in (1, -1):
        add(f'<g transform="translate(0 48) scale(1 {s})">')
        for j in range(4):
            ink_path(f'M77 {j * 1.2}Q111 {9 + j * 3} 153 {7 + j * 3}T202 1', width=.45, stroke=DIM)
        end()
    for d in ['M77 46Q84 35 108 33Q116 33 115 37Q100 43 77 46Z',
              'M113 41Q138 27 161 33Q158 38 151 43Z',
              'M87 52Q110 50 131 58Q130 63 116 64Q98 62 87 52Z',
              'M132 53Q153 48 164 56L158 63Q141 66 132 53Z']:
        ink_path(d, TINT, .7)
    ink_path('M73 48Q103 43 126 45T171 48Q151 52 115 50T73 48Z', TINT, .8)
    # Six ribs remain, cut solid in ink. The last two have been taken: their
    # empty sockets are ringed in vermilion.
    tag('Ribs left (6)', 'gauge')
    for i in range(8):
        if i in LOST:
            continue
        x, h = RIB_X[i], RIB_H[i]
        bend = 2 + i * .95
        for side in (-1, 1):
            add(f'<g transform="translate({x} 48) scale(1 {side})">')
            d = f'M0 {h:.2f}C7 {h:.2f} {bend + 8} {h * .65:.2f} {bend + 5} 5Q{bend + 4} 2 {bend} 1L{bend - 1} 3Q{bend + 7} {h * .5:.2f} 0 {h - 1:.2f}Z'
            ink_path(d, INK, 1.3)
            ink_path(f'M2.5 {h - 2.2:.2f}Q{bend + 7} {h * .66:.2f} {bend + 3.2} 6', width=.5, stroke=PAPER)
            end()
    end()
    tag('Lost rib sockets', 'redmark')
    for i in LOST:
        x, h = RIB_X[i], RIB_H[i]
        for side in (-1, 1):
            add(f'<g transform="translate({x} 48) scale(1 {side})">')
            # The empty socket: a pale pocket in the cavity, ringed and finely hatched in red.
            bend = 2 + i * .95
            d = f'M-1.5 {h + .5:.2f}Q{bend + 11} {h + 1.5:.2f} {bend + 8} 2Q{bend + 5} -1 {bend - 1} 0Q-4 {h * .35:.2f} -1.5 {h + .5:.2f}Z'
            cid = f'sock{i}{"a" if side < 0 else "b"}'
            add(f'<clipPath id="{cid}"><path d="{d}"/></clipPath>')
            ink_path(d, PAPER, 0, 'none')
            add(f'<g clip-path="url(#{cid})">')
            for k in range(-2, 8):
                ink_path(f'M{k * 2.6 - 2:.1f} {h + 2:.2f}l{h * .7:.1f} {-h - 3:.1f}', width=.42, stroke=RED)
            end()
            ink_path(d, 'none', 1.6, RED)
            end()
    end()
    # Whiskers and the leaders from each rib to its numeral.
    for s_ in (1, -1):
        add(f'<g transform="translate(0 48) scale(1 {s_})">')
        for j in range(4):
            ink_path(f'M{20 + j} {3 + j}Q{13 + j} {7 + j * 2} {4 + j * 2} {10 + j * 3}', width=.5)
        end()
    for i in range(8):
        x, hgt = RIB_X[i], RIB_H[i]
        if i in LOST:
            add(f'<path d="M{x + 1} {47 - hgt:.2f}L{NUM_X[i]:.2f} {NUM_Y + 5}" stroke="{RED}" stroke-width="1" stroke-dasharray="1.4 2.4" fill="none"/>')
        else:
            ink_path(f'M{x + 1} {47 - hgt:.2f}L{NUM_X[i]:.2f} {NUM_Y + 5}', width=.8)
            oval(x + 1, f'{47 - hgt:.2f}', 1.3, 1.3, INK, 'none', 0)
    end()


def neck(NX, NY, S=1.0):
    """Fig. II: the Rat-catcher's neck, the bubo swelling under the jaw."""
    group(f'translate({NX} {NY}) scale({S})')
    ink_path('M28 148Q43 133 57 125Q73 115 73 91Q62 96 53 91Q48 88 50 80L45 77 48 74 42 71 46 65 35 64Q31 62 40 52L46 41Q43 23 59 14Q80 2 102 11Q130 19 130 44Q131 59 121 72Q113 87 121 106Q126 119 141 128L151 143Q129 159 88 162Q48 161 28 148Z', TINT, 1.7)
    ink_path('M47 36Q48 14 78 12Q111 7 125 32Q135 54 113 76L109 64Q117 48 110 43Q101 35 94 48Q94 39 84 36Q67 30 47 36Z', 'url(#hatch)', .9)
    for d in ['M47 42Q54 38 62 43L49 45', 'M46 47Q54 50 59 45', 'M38 61Q43 59 46 62', 'M46 73Q53 70 58 72', 'M51 83Q58 84 63 80', 'M56 91Q81 92 97 68', 'M68 90Q84 88 96 73', 'M98 51Q97 37 107 42Q118 47 107 60Q102 68 99 61', 'M101 52Q104 44 108 48L103 57', 'M112 68Q102 93 86 130Q98 111 111 92', 'M117 88Q113 115 128 130', 'M75 99Q79 110 73 125L60 140', 'M35 147Q67 133 87 141Q109 129 137 131', 'M88 144L89 155']:
        ink_path(d, width=1.05)
    for i in range(15):
        ink_path(f'M{63 + i * 2.85} {32 - i * .12}q7 -5 9 -13', width=.55)
    for i in range(13):
        ink_path(f'M{59 + i * 2} {57 + i * .82}q5 -2 8 -6', width=.55)
        ink_path(f'M{71 + i * 1.3} {129 - i * 1.3}q5 -9 6 -17', width=.65)
        ink_path(f'M{94 + i * 2.6} {152 - i * .46}q6 -3 9 -7', width=.55)
    for i in range(7):
        ink_path(f'M{46 + i} {53 + i * .6}l3 -4', width=.55)
    oval(53, 45, .95, 1.3, INK)
    for i in range(10):
        ink_path(f'M{51 + i * 2} {84 + i * .47}q8 0 13 -7', width=.6)
        ink_path(f'M{92 + i * 2.7} {138 - i * .6}q3 -4 5 -8', width=.6)
    for x, y, rx, ry in [(87, 94, 11, 13), (95, 102, 7, 7), (80, 100, 6, 7)]:
        oval(x, y, rx + 3.5, ry + 3.5, PAPER, 'none', 0)
    tag('Bubo', 'redmark')
    for x, y, rx, ry in [(87, 94, 11, 13), (95, 102, 7, 7), (80, 100, 6, 7)]:
        oval(x, y, rx, ry, RED, INK, .9)
    for x, y, rx, ry in [(87, 94, 11, 13), (95, 102, 7, 7), (80, 100, 6, 7)]:
        for k in range(3):
            ink_path(f'M{x - rx + 3 + k * 2.4} {y + 2}q0 4 3 6', width=.6, stroke=INK)
        ink_path(f'M{x - 3} {y - 5}q1 -3 4 -3', width=1.1, stroke=PAPER)
    end()
    end()


def lancet(x, y, s, honed, name, tilt):
    """A fleam: bone handle, steel blade. Solid ink blade = honed; pricked = not yet."""
    group(f'translate({x} {y}) rotate({tilt}) scale({s}) translate(0 -29)')
    tag(name + ' blade', 'gauge')
    handle = 'M2 44Q0 41 5 39L43 34 57 37 57 44 46 48Z'
    ink_path(handle, TINT, 1.3)
    for j in range(6):
        ink_path(f'M{9 + j * 6} {37.5 - j * .5}l-2 8', width=.6)
    oval(43, 40.5, 1.9, 1.9, INK)
    blade = 'M57 37L142 29 126 41 57 44Z'
    if honed >= 1:
        ink_path(blade, INK, 1.2)
        ink_path('M61 39L134 32', width=.6, stroke=PAPER)
    else:
        cut = 57 + (142 - 57) * honed
        add(f'<clipPath id="hone{name}"><rect x="50" y="20" width="{cut - 50:.1f}" height="30"/></clipPath>')
        add(f'<path d="{blade}" fill="none" stroke="{INK}" stroke-width="1.3" stroke-dasharray="1.6 2.6" stroke-linecap="round"/>')
        add(f'<g clip-path="url(#hone{name})">')
        ink_path(blade, INK, 1.2)
        ink_path('M61 39L134 32', width=.6, stroke=PAPER)
        end()
        # The hone's last pass: a hard stop across the blade.
        ink_path(f'M{cut:.1f} {37 - (cut - 57) * 8 / 85 - 3:.1f}l1 {11 - (cut - 57) * 3 / 85:.1f}', width=1.6)
    end()
    end()


def candle_clock(CX, CT, CB, left=53, total=120):
    """The Candle: a candle clock graduated in tens of seconds."""
    CW = CB - (CB - CT) * left / total
    group(f'translate({CX} 0)')
    tag('Candle scale', 'gauge')
    line(f'M-21 {CT}L-21 {CB}', 1.4)
    for k in range(13):
        y = CB - k * (CB - CT) / 12
        w = 9 if k % 3 == 0 else 5
        line(f'M{-21 - w} {y:.1f}L-21 {y:.1f}', 1.8 if k % 3 == 0 else 1.2)
    end()
    # What has burned away is a pricked ghost.
    add(f'<path d="M-12 {CW:.1f}V{CT + 5}Q-12 {CT} 0 {CT}Q12 {CT} 12 {CT + 5}V{CW:.1f}" fill="none" stroke="{INK}" '
        f'stroke-width="1.2" stroke-dasharray="1.4 2.8" stroke-linecap="round"/>')
    ink_path(f'M-24 {CB}Q-22 {CB + 10} 0 {CB + 10}Q22 {CB + 10} 24 {CB}Q0 {CB + 4} -24 {CB}Z', INK, 1.1)
    tag('Candle wax', 'gauge')
    ink_path(f'M-12 {CB + 2}V{CW + 2:.1f}Q0 {CW + 6:.1f} 12 {CW + 2:.1f}V{CB + 2}Q0 {CB + 6} -12 {CB + 2}Z', INK, 1.25)
    end()
    # Engraver's highlights cut into the wax, and a run down its side.
    ink_path(f'M-11 {CW + 3:.1f}Q-15 {CW + 10:.1f} -13 {CW + 24:.1f}Q-11 {CW + 27:.1f} -10.5 {CW + 21:.1f}L-10 {CW + 5:.1f}', INK, .8)
    line(f'M0 {CW + 1:.1f}L.6 {CW - 6:.1f}', 1.6)
    tag('Candle flame', 'redmark')
    ink_path(f'M0 {CW - 3:.1f}C-10 {CW - 10:.1f} -9 {CW - 24:.1f} 1 {CW - 40:.1f}C9 {CW - 25:.1f} 10 {CW - 11:.1f} 0 {CW - 3:.1f}Z', RED, .9, INK)
    ink_path(f'M0 {CW - 9:.1f}C-3.5 {CW - 13:.1f} -2.5 {CW - 19:.1f} .8 {CW - 25:.1f}C2.4 {CW - 18:.1f} 3.5 {CW - 12:.1f} 0 {CW - 9:.1f}Z', PAPER, 0, 'none')
    end()
    end()
    return CW


# ===================================================================== page
add("""<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag · The Scribe's Anatomy</title><style>
html,body{margin:0;width:1920px;height:1080px;overflow:hidden;background:#000}body{position:relative}
#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat 0 0}#stress:target{transform:scaleY(-1)}
svg{position:relative;display:block}
</style><body><div id="stress" aria-hidden="true"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="The Scribe's Anatomy in-Round HUD"><defs>
<filter id="quill" x="-4%" y="-8%" width="108%" height="116%"><feTurbulence baseFrequency=".16 .26" numOctaves="2" seed="11" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale=".6" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="wick" x="-25%" y="-25%" width="150%" height="150%"><feTurbulence type="fractalNoise" baseFrequency=".26 .17" numOctaves="3" seed="23" result="edgeNoise"/><feDisplacementMap in="SourceGraphic" in2="edgeNoise" scale="4" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="tear"><feTurbulence baseFrequency=".16 .11" numOctaves="3" seed="8" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale="14" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="fibres"><feTurbulence type="fractalNoise" baseFrequency=".48 .16" numOctaves="3"/><feColorMatrix type="saturate" values="0"/></filter>
<pattern id="hatch" width="3" height="3" patternUnits="userSpaceOnUse" patternTransform="rotate(32)"><rect width="3" height="3" fill="#dcc59d"/><path d="M0 0V3" stroke="#2f231a" stroke-width=".9"/></pattern>
</defs>""")

# ------------------------------------------------ leaves that hug what is written on them
def begin():
    """Start a leaf: remember where its markup begins and forget old extents."""
    ext.clear()
    return len(out)


def close_leaf(start, seed, pad=11, bleed='', bite=3.0, fox=(), inset=None):
    """Tear a leaf round everything written since begin() and slip it underneath.

    bleed: edges (l, t, r, b) that run off the screen; inset: local box of the
    screen, so a bleeding edge is pushed just past it.
    """
    x0 = min(e[0] for e in ext) - pad
    y0 = min(e[1] for e in ext) - pad
    x1 = max(e[2] for e in ext) + pad
    y1 = max(e[3] for e in ext) + pad
    sx0, sy0, sx1, sy1 = inset
    if 'l' in bleed: x0 = sx0 - 40
    if 't' in bleed: y0 = sy0 - 40
    if 'r' in bleed: x1 = sx1 + 40
    if 'b' in bleed: y1 = sy1 + 40
    rand = Random(seed + 'shape')
    pts = []
    for (ax, ay), (bx, by) in [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]:
        n = max(1, int(hypot(bx - ax, by - ay) / 110))
        for k in range(n):
            t = k / n
            j = 0 if k == 0 else rand.uniform(-2.5, 2.5)
            pts.append((ax + (bx - ax) * t + (j if ax == bx else 0), ay + (by - ay) * t + (j if ay == by else 0)))
    body = out[start:]
    del out[start:]
    leaf(pts, seed, (x0 - 30, y0 - 30, x1 - x0 + 60, y1 - y0 + 60), bite, fox)
    out.extend(body)
    return x0, y0, x1, y1


# ------------------------------------------------ top left: the Lead Rat and the Colony
start = begin()
add('<g filter="url(#quill)">')
e = rubric(14, 44, 24, name='Rubric, Lead Rat')
e = txt(e + 6, 44, 'Lead Rat', 22, 'caption', 'label')
hdr = txt(e + 16, 48, '6 / 8', 46, 'major', 'live')
RX, RY, S = 10, 88, .84
rat(RX, RY, S)
ext.append((RX + 9 * S, RY, RX + 277 * S, RY + 96 * S))
NY = RY + S * NUM_Y
for i in range(8):
    nx = RX + S * NUM_X[i]
    if i in LOST:
        txt(nx, NY, str(i + 1), 21, 'major', 'redtext', name=f'Rib {i + 1} (lost)', anchor='middle')
    else:
        txt(nx, NY, str(i + 1), 21, 'major', 'label', name=f'Rib {i + 1}', anchor='middle')
a, b = RX + S * NUM_X[6] - 10, RX + S * NUM_X[7] + 10
tag('Lost ribs struck', 'redmark')
line(f'M{a:.1f} {NY - 3:.1f}Q{(a + b) / 2:.1f} {NY - 7:.1f} {b:.1f} {NY - 10:.1f}', 2, RED)
end()
FX = RX + 242 * S
txt(FX, RY + 14, 'Fig. I.', 17, 'note', 'minor', name='Fig. I')
txt(FX, RY + 32, 'Mus rattus, dux', 17, 'note', 'minor', name='Fig. I name')
ruling(10, RY + 96 * S + 9, 330, -.6, .7, 'tlrule')
CY = RY + 96 * S + 46        # Colony baseline
e = txt(14, CY, 'Colony', 22, 'caption', 'label')
e = txt(e + 10, CY - 7, '512', 20, 'script', 'minor', name='512 (struck)',
        attr=f'transform="rotate(-8 {e + 26:.0f} {CY - 12})"',
        inside=lambda: scratch(e + 7, CY - 12, e + 46, CY - 18, 5, 1.3, 'x512', 3))
g = e + 8
group(f'translate({g:.1f} {CY - 29}) rotate(-2 30 24) scale(.66)')
add(f'<g role="img" aria-label="511" data-box="511" data-group="live" data-cap="{45 * .66:.1f}" data-live="1">')
for d in ('M4 20L9 0Q20 4 36 0L32 7 12 6 8 17Q21 10 29 18C43 36 16 53 0 42L1 37Q8 47 20 39C31 31 29 17 18 18Q10 19 5 23Z',
          'M39 14L54 0 58 -1 50 39 59 38 58 41 36 44 38 41 44 39 51 9 40 17Z',
          'M65 13L80 -2 83 -1 77 36 86 37 84 39 62 42 64 39 70 37 76 8 65 16Z'):
    path(d, INK, INK, 1.6, 'stroke-linejoin="round"')
line('M9 -2q13 5 29 0M2 44q13 6 24 -4M49 32l5 -22M78 4l-7 32M39 45l18 -3', .8)
end()
end()
ext.append((g, CY - 30, g + 58, CY + 2))
line(f'M{g - 6:.1f} {CY - 4}q-4 -1 -8 1', 1)
g += 88 * .66 + 8
txt(g, CY - 12, 'Adults', 21, 'script', 'label')
cend = txt(g, CY + 10, '+4 Pups', 26, 'major', 'live')
PY = CY + 44
e = txt(14, PY, 'Pestilence', 22, 'caption', 'label')
e = txt(e + 10, PY + 1, '11', 30, 'major', 'live')
e = txt(e + 24, PY, 'Bones', 22, 'caption', 'label')
pend = txt(e + 10, PY + 1, '13', 30, 'major', 'live')
right = max(pend, cend, FX + width('Mus rattus, dux', 17, 'note'))
thumbprint(right - 14, 30, -32, .12)
# Where the rule ran out the nib dropped a blot; it ran a little way down.
RB = RY + 96 * S + 9
dropped_blot(right - 8, RB - 1, 5, 'census')
path(f'M{right - 9:.1f} {RB + 4:.1f}q3 1 5 -1c-1.5 4 -1 7 -2 10q-2.5 .4 -2 -3c.5 -3 0 -4 -1 -6Z')
end()
close_leaf(start, 'tl', bleed='lt', inset=(0, 0, 1920, 1080), fox=[(right - 40, 70, right, 150, 6)])

# ------------------------------------------------ top right: district, alarm, Candle
TRX, TRY = 1262, 14
group(f'translate({TRX} {TRY}) rotate(-.5)')
start = begin()
add('<g filter="url(#quill)">')
e = rubric(0, 32, 24, name='Rubric, district')
e = txt(e + 6, 32, 'The Market Square', 28, 'major', 'name')
r1 = txt(e + 12, 30, '1347', 21, 'script', 'dim')
ruling(-4, 42, r1 + 4, -.3, .7, 'trrule')
B2 = 82
e = txt(0, B2, 'Outcry', 22, 'caption', 'label')
# Tallies: a gate of five and four more; the newest stroke in vermilion;
# the three still to come pricked in dry-point, one slot each.
tx = e + 16
xs = [tx + i * 9 for i in range(4)] + [tx + 48 + i * 9 for i in range(4)]
tag('Outcry tallies', 'gauge')
for i, x in enumerate(xs[:7]):
    r = Random(i)
    quill_stroke(x + 3 + r.uniform(-1, 1), B2 - 28 + r.uniform(-2, 1), x, B2 + 2 + r.uniform(-1.5, 1.5), 4.4, f't{i}')
quill_stroke(tx - 5, B2 - 5, xs[3] + 8, B2 - 24, 3.9, 'gate1')
end()
tag('Newest Outcry stroke', 'redmark')
quill_stroke(xs[7] + 3, B2 - 29, xs[7], B2 + 3, 4.8, 'tnew', RED)
end()
tag('Outcry still to come', 'gauge')
for k in range(3):
    x = xs[7] + 11 + k * 9
    add(f'<path d="M{x + 3} {B2 - 26}L{x} {B2}" stroke="{INK}" stroke-width="1.6" stroke-dasharray="1.2 3.2" stroke-linecap="round" fill="none"/>')
end()
ext.append((tx - 6, B2 - 30, xs[7] + 32, B2 + 4))
spatter(xs[7] + 2, B2 - 29, -.6, .25, 10, (6, 26), 'jab', (.6, 1.5))
r2 = txt(xs[7] + 44, B2 + 2, '9 / 12', 34, 'major', 'live')
B3 = 124
e = txt(0, B3, 'Vigilance', 22, 'caption', 'label')
e = txt(e + 12, B3, 'Calm', 21, 'script', 'dim',
        inside=lambda: scratch(e + 9, B3 - 6, e + 58, B3 - 10, 5, 1.4, 'calm', 3))
wx = e + 12


def wary_line():
    path(f'M{wx - 2} {B3 + 9}q17 -4 32 -5l38 -2 -14 4 -35 2 -21 3Z', RED)
    line(f'M{wx - 5} {B3 + 13}l40 -5m8 -1 22 -3', 1, RED)


e = txt(wx, B3, 'Wary', 32, 'major', 'redtext', inside=wary_line, live=True, heavy=5)
add('<g filter="url(#wick)">')
path(f'M{wx + 66} {B3 + 4}a2.6 2.2 0 1 0 5.2 0a2.6 2.2 0 1 0 -5.2 0Z', RED)
end()
e = txt(e + 12, B3, 'Alarmed', 21, 'script', 'dim')
r3 = txt(e + 10, B3, 'Hunting', 21, 'script', 'dim')
# The Candle, beside the three lines.
CXL = max(r1, r2, r3) + 22
txt(CXL + 2, 30, 'Candle', 22, 'caption', 'label')
c53 = txt(CXL - 4, 86, '0:53', 52, 'major', 'live')
txt(CXL + 6, 120, 'of 2:00', 21, 'script', 'label')
CCX = max(c53, CXL + width('Candle', 22, 'caption')) + 36
candle_clock(CCX, 0, 118)
ext.append((CCX - 32, 0, CCX + 25, 128))
end()
close_leaf(start, 'tr', bleed='tr', inset=(-TRX, -TRY, 1920 - TRX, 1080 - TRY),
           fox=[(r2 + 12, 52, CXL - 14, 90, 6)])
end()
print('top right ends at', TRX + CCX + 25)

# ------------------------------------------------ bottom left: the lancets
BLX, BLY = 14, 990
group(f'translate({BLX} {BLY}) rotate(-.6)')
start = begin()
add('<g filter="url(#quill)">')
x = 0
e = rubric(x, 44, 24, name='Rubric, abilities')
x = e + 6
for name, state, prompt, honed, tilt in [('Surge', 'Ready', 'hold Left Mouse', 1, -2.2),
                                         ('Raid', '40%', 'press E', .4, 1.2),
                                         ('Hide', 'Ready', 'press E', 1, -1.4)]:
    lancet(x, 0, .86, honed, name, tilt)
    ext.append((x, -2, x + 142 * .86, 18))
    e = txt(x, 44, name, 22, 'caption', 'label')
    e1 = txt(e + 10, 46, state, 26, 'major', 'live', name=f'{name} {state}')
    e2 = txt(x, 70, prompt, 21, 'note', 'label', name=f'{name} control')
    x = max(e1, e2, x + 142 * .86) + 26
end()
close_leaf(start, 'bl', bleed='lb', inset=(-BLX, -BLY, 1920 - BLX, 1080 - BLY))
end()

# ------------------------------------------------ bottom right: the Exterminator
X0, W = 116, 252
BRX, BRY = 1920 - X0 - W - 20, 918
group(f'translate({BRX} {BRY}) rotate(.5)')
start = begin()
add('<g filter="url(#quill)">')
NS, NXo, NYo = .84, -20, 2
neck(NXo, NYo, NS)
ext.append((NXo + 28 * NS, NYo + 2 * NS, NXo + 151 * NS, NYo + 162 * NS))
e = rubric(X0 - 2, 24, 24, name='Rubric, Exterminator')
txt(e + 6, 24, 'Exterminator', 22, 'caption', 'label')
txt(X0 - 2, 58, 'The Rat-catcher', 28, 'major', 'name')
txt(X0, 100, 'Infection', 22, 'caption', 'label')
txt(X0 + W, 104, '23%', 50, 'major', 'redtext', anchor='end', live=True, heavy=8)
bx, by = NXo + 96 * NS, NYo + 108 * NS
ink_path(f'M{bx:.1f} {by:.1f}L{X0 - 5} 94', width=.9)
oval(f'{bx:.1f}', f'{by:.1f}', 1.6, 1.6, INK, 'none', 0)
SX0, SX1, SY = X0, X0 + W, 124
tag('Infection scale', 'gauge')
line(f'M{SX0} {SY}L{SX1} {SY}', 1.3)
for i in range(21):
    xx = SX0 + i * (SX1 - SX0) / 20
    line(f'M{xx:.1f} {SY}L{xx:.1f} {SY + (8 if i % 5 == 0 else 4)}', 1.4 if i % 5 == 0 else 1)
end()
tag('Infection fill', 'redmark')
fx = SX0 + (SX1 - SX0) * .23
path(f'M{SX0} {SY - 1}L{SX0} {SY - 7}Q{(SX0 + fx) / 2:.1f} {SY - 8.5} {fx:.1f} {SY - 7}L{fx + 2:.1f} {SY - 1}Z', RED)
end()
txt(X0, 152, 'Fig. II.  Bubo cervicalis', 17, 'note', 'minor', name='Fig. II')
end()
close_leaf(start, 'br', bleed='rb', inset=(-BRX, -BRY, 1920 - BRX, 1080 - BRY))
end()

add('</svg></body></html>')
(ROOT / 'design.html').write_text('\n'.join(out), encoding='utf-8')
print('wrote', ROOT / 'design.html')
