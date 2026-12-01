"""Draw the static Dying Scribe HUD with repeatable quill and paper edges.

Run from anywhere: writes ../design_3.html. Three torn notes (census, the
district-and-Candle note, the ability strip) are torn from the same sheet; the
Rat-catcher is written straight onto the page under a solid paper halo.
"""
from pathlib import Path
from random import Random
from math import sin, cos, tau, atan2, hypot
from html import escape
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

rng = Random(1347)
folder = Path(__file__).resolve().parents[1]
ink = '#241911'
paper = '#e0c49a'      # halo colour; the contrast checker treats it as background
sheet = '#d8ba8d'      # the torn notes
under = '#513722'      # the torn note's darker broken edge
red = '#732e23'
out = []
fonts = {}


def add(s):
    out.append(s)


def group(transform):
    add(f'<g transform="{transform}">')


def end():
    add('</g>')


def path(d, fill=ink, stroke='none', w=1, attr=''):
    add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" {attr}/>')


def line(d, w=1, col=ink):
    path(d, 'none', col, w, 'stroke-linecap="round" stroke-linejoin="round"')


# Per style: face, baseline jitter, lean range, slow tremor amplitude, pressure range.
HANDS = {
    'caption': ('constanb', 1.2, (-3.0, 3.0), 1.8, (.85, 1.35)),
    'major':   ('palabi',   1.4, (-4.5, 3.5), 1.3, (.9, 1.2)),
    'script':  ('palai',    1.8, (-5.5, 4.5), 2.2, (.8, 1.6)),
    'note':    ('palai',    1.5, (-4.5, 4.0), 1.7, (.75, 1.4)),
}
DIM = ('1347', 'Calm', 'Alarmed', 'Hunting', 'of 2:00', '0:54', '512')
NAMES = ('The Market Square', 'The Rat-catcher')  # bold, but a step below the live values


def txt(x, y, value, size, style='caption', attr='', halo=0, inside=None):
    """Write a word as glyph outlines in a shaking hand.

    halo: solid paper ring width in px, drawn under every glyph first.
    inside: callable that draws extra ink (strike-outs, underlines) into the
    same labelled group, so the checker counts it as the word's own ink.
    """
    face, jit, lean, tremor, press = HANDS[style]
    if face not in fonts:
        fonts[face] = TTFont('C:/Windows/Fonts/' + face + '.ttf')
    font = fonts[face]
    glyphs = font.getGlyphSet()
    hand = Random(value)
    size = 23 if style == 'caption' else max(size, 23)
    color = '#130c08' if style in ('major', 'note') or value in ('6 / 8', '+4 Pups') else '#2f2118'
    if value in DIM:
        color = '#36261b'
    elif value in NAMES:
        color = '#241911'
    phase = hand.uniform(0, tau)
    x0 = x
    marks = []
    for ch in value:
        char = ch.upper() if style == 'caption' else ch
        cap = .95 if style == 'caption' and ch.islower() else 1
        scale = size * cap / font['head'].unitsPerEm
        name = font.getBestCmap()[ord(char)]
        pen = SVGPathPen(glyphs)
        glyphs[name].draw(pen)
        # A slow tremor carries the whole line; each letter then lands on its own.
        baseline = y + sin((x - x0) * .05 + phase) * tremor + hand.uniform(-jit, jit)
        angle = hand.uniform(*lean)
        weight = (19 if style in ('script', 'note') else 4) * hand.uniform(*press)
        if pen.getCommands():
            marks.append((pen.getCommands(), f'translate({x:.2f} {baseline:.2f}) rotate({angle:.2f}) scale({scale:.6f} {-scale:.6f})', scale, weight))
        x += glyphs[name].width * scale + (.45 if style == 'caption' else 0)
    add(f'<g role="img" aria-label="{escape(value)}" {attr}><title>{escape(value)}</title>')
    if halo:
        for d, tr, scale, weight in marks:
            path(d, paper, paper, f'{weight + 2 * halo / scale:.1f}', f'stroke-linejoin="round" transform="{tr}"')
    for d, tr, scale, weight in marks:
        path(d, color, color, f'{weight:.1f}', f'transform="{tr}"')
    if inside:
        inside()
    end()
    return x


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


def note(d, cid, box):
    """A torn note from the census sheet: dark broken edge, sheet, fibres, one tear filter."""
    x, y, w, h = box
    add(f'<defs><clipPath id="{cid}"><path d="{d}"/></clipPath></defs><g filter="url(#tear)">')
    path(d, under, attr='transform="translate(2 2)" opacity=".75"')
    path(d, sheet)
    add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" clip-path="url(#{cid})" filter="url(#fibres)" opacity=".22"/>')
    end()


def blot(x, y, r, drops=7, reach=(1.3, 3.8), seed=None):
    rand = Random(seed) if seed is not None else rng
    points = []
    add('<g filter="url(#wick)">')
    for i in range(25):
        a = tau * i / 25
        rr = r * rand.uniform(.65, 1.3)
        points.append(f'{x + cos(a) * rr:.1f} {y + sin(a) * rr:.1f}')
    path('M' + ' L'.join(points) + 'Z')
    for _ in range(drops):
        a = rand.uniform(0, tau)
        dist = r * rand.uniform(*reach)
        px, py = x + cos(a) * dist, y + sin(a) * dist
        s = rand.uniform(.6, 1.3)
        path(f'M{px:.1f} {py:.1f}q{-2 * s:.1f} {-2 * s:.1f} {-.4 * s:.1f} {-3.1 * s:.1f}l{2.1 * s:.1f} {1.5 * s:.1f}Z')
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
        path(f'M{ex - 1:.1f} {ey:.1f}a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z')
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


def scratch(x0, y0, x1, y1, passes, w, seed, rise=3.0):
    """A strike-out scrubbed back and forth: a hard first stroke, then a looser
    return that zigzags across it, each pass a little off the last."""
    rand = Random(seed)
    line(f'M{x0:.1f} {y0:.1f}Q{(x0 + x1) / 2:.1f} {(y0 + y1) / 2 + rand.uniform(-2, 2):.1f} {x1:.1f} {y1:.1f}', w * 1.2)
    pts = []
    for i in range(passes + 1):
        t = i / passes
        x = x1 + (x0 - x1) * t + rand.uniform(-2, 2)
        y = y1 + (y0 - y1) * t + (rise if i % 2 else -rise) + rand.uniform(-1, 1)
        pts.append(f'{x:.1f} {y:.1f}')
    line('M' + ' L'.join(pts), w * .7)


def ruling(x, y, length, tilt, wander=1.0):
    """The nib wanders, lifts, catches in a bead of ink and restarts on a new track."""
    group(f'translate({x} {y}) rotate({tilt})')
    for start, stop, pressure, drop in [(0, .44, 3, 0), (.40, .78, 2.0, 1.6), (.80, 1, 1.3, -1.2)]:
        points = []
        tails = []
        for i in range(25):
            t = i / 24
            xx = length * (start + (stop - start) * t)
            yy = (sin(xx * .11) * .8 + sin(xx * .031) * 2.6) * wander + drop * t + rng.uniform(-.7, .7)
            points.append(f'{xx:.1f} {yy:.1f}')
            tails.append(f'{xx:.1f} {yy + pressure * (1 - t * .8) + .3:.1f}')
        path('M' + ' L'.join(points + tails[::-1]) + 'Z')
        if start:
            # The restart: the nib lands, pools, then drags off.
            sx = length * start
            sy = (sin(sx * .11) * .8 + sin(sx * .031) * 2.6) * wander
            path(f'M{sx - 1.5:.1f} {sy + 1:.1f}a2.4 2.1 0 1 0 4.8 0a2.4 2.1 0 1 0 -4.8 0Z')
    line(f'M{length * .6} 1q-15 -1 -26 1t-17 1q11 -4 23 -4m19 -.6 17 1', .85)
    line(f'M{length * .31} 4q16 -2 31 -1t24 -1m12 -.5 15 -.9', .65)
    end()


add("""<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag · The Dying Scribe</title><style>
html,body{margin:0;width:1920px;height:1080px;overflow:hidden}body{position:relative}#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat 0 0}#stress:target{transform:scaleY(-1)}svg{position:relative;display:block}
</style><div id="stress" aria-hidden="true"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="The Dying Scribe in-Round HUD"><defs>
<filter id="quill" x="-4%" y="-8%" width="108%" height="116%"><feTurbulence baseFrequency=".16 .26" numOctaves="2" seed="11" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale=".72" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="wick" x="-25%" y="-25%" width="150%" height="150%"><feTurbulence type="fractalNoise" baseFrequency=".26 .17" numOctaves="3" seed="23" result="edgeNoise"/><feDisplacementMap in="SourceGraphic" in2="edgeNoise" scale="4" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="tear"><feTurbulence baseFrequency=".16 .11" numOctaves="3" seed="8" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale="15" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="fibres"><feTurbulence type="fractalNoise" baseFrequency=".48 .16" numOctaves="3"/><feColorMatrix type="saturate" values="0"/></filter>
<filter id="halo" x="-10%" y="-10%" width="120%" height="120%"><feMorphology in="SourceAlpha" operator="dilate" radius="2" result="fat"/><feFlood flood-color="#e0c49a"/><feComposite in2="fat" operator="in" result="ring"/><feMerge><feMergeNode in="ring"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<clipPath id="leaf"><path id="edge" d="M-20 -20H391L387 25 391 54 385 70 385 96 378 111 382 154 374 171 376 199 356 197 346 202 333 200 330 206 309 203 295 208 285 206 260 214 245 211 231 216 218 212 197 218 180 214 167 220 145 219 137 225 124 222 104 227 91 224 66 231 55 228 33 233 19 232 -20 239Z"/></clipPath></defs>""")

# ---------------------------------------------------------------- census note
add(f'<g filter="url(#tear)"><use href="#edge" transform="translate(2 2)" fill="{under}" opacity=".75"/><use href="#edge" fill="{sheet}"/><rect width="396" height="240" clip-path="url(#leaf)" filter="url(#fibres)" opacity=".22"/></g><g filter="url(#quill)">')
# An inky thumb held the corner while the hand shook: whorls, a smeared heel.
group('translate(360 40) rotate(-32)')
add('<g filter="url(#wick)" opacity=".42">')
for i in range(0, 17, 2):
    rx, ry = 3 + i * 1.3, 4 + i * 1.8
    path(f'M{-rx} 2C{-rx * 1.3} {-ry} {rx * .8} {-ry * 1.4} {rx} -2s{-rx * .4} {ry} {-rx} {ry * .85}',
         'none', '#3a2a1e', 1.7, f'stroke-dasharray="{8 + i} 2 5 2"')
path('M-20 14q12 14 30 9 6 -2 9 -9q-6 10 -20 9t-19 -9Z', '#3a2a1e')
end(); end()
# A rat drawn in a handful of nib strokes. The long tail leads into the census.
group('translate(30 20) rotate(-5 60 24) scale(.86)')
path('M4 35Q-10 33 -3 24Q4 17 20 24Q36 30 39 22C43 5 62 -2 78 7Q79 -2 86 0Q91 2 88 8L103 18 115 23 103 27 91 27 78 35 76 41 70 40 71 34 48 36 42 41 36 40 41 33Q31 34 17 27Q4 22 0 27Q-3 31 4 35Z')
for i in range(8):
    line(f'M{43 + 3 * i} {23 - i * 1.1}q3 -7 10 -9', .85, sheet)
for x, y in [(45, 26), (48, 23), (52, 21), (56, 21), (62, 17), (67, 18), (73, 16)]:
    line(f'M{x} {y}l5 -4', .85, sheet)
line('M88 14l3 1 M100 21l17 -4 M101 24l16 4', 1, sheet)
end()
txt(141, 53, 'Colony', 20)
# Broad downstrokes and split-nib tails form the corrected census in one hand.
group('translate(141 60) rotate(-3 45 24)')
add('<g aria-label="511" role="img"><title>511 Adults</title>')
path('M4 20L9 0Q20 4 36 0L32 7 12 6 8 17Q21 10 29 18C43 36 16 53 0 42L1 37Q8 47 20 39C31 31 29 17 18 18Q10 19 5 23Z')
path('M39 14L54 0 58 -1 50 39 59 38 58 41 36 44 38 41 44 39 51 9 40 17Z')
path('M65 13L80 -2 83 -1 77 36 86 37 84 39 62 42 64 39 70 37 76 8 65 16Z')
path('M62 42q4 -3 8 -3l3 2q-4 3 -9 3Z', attr='filter="url(#wick)"')
line('M9 -2q13 5 29 0M2 44q13 6 24 -4M49 32l5 -22M78 4l-7 32M39 45l18 -3', .65)
end()
end()
txt(239, 86, 'Adults', 28, 'script')
txt(239, 109, '+4 Pups', 23, 'script')
# The old count, scrubbed out twice and abandoned.
txt(52, 96, '512', 32, 'major', 'transform="rotate(-9 48 103)"',
    inside=lambda: scratch(47, 89, 104, 82, 5, 1.6, 'x512', 5))
blot(43, 101, 3)
line('M94 103q20 1 36 -9m-7 -3 9 2 -6 6', 1.2)
# The palm pulled ink away from the halted census stroke in broken ridges.
for i in range(22):
    y = rng.uniform(-5, 5)
    reach = rng.uniform(16, 54)
    path(f'M43 {101 + y:.1f}q-11 5 -{reach:.1f} {8 + y:.1f}q18 -2 {reach:.1f} -6Z',
         attr=f'opacity="{rng.uniform(.09, .27):.2f}"')
ruling(28, 124, 330, -1.7, 1.3)
txt(33, 155, 'Lead Rat', 17)
add('<g aria-label="Health strokes">')
for i in range(8):
    x = 156 + i * 16
    j = Random(i).uniform(-1.5, 1.5)
    path(f'M{x} {157 + j:.1f}q3 -10 {12 + j:.1f} -23l-2 9 -7 14 -5 5Z', ink if i < 6 else 'none', ink, 1.55)
end()
txt(293, 154, '6 / 8', 28, 'script')
txt(18, 195, 'Pestilence', 16); txt(166, 195, '11', 30, 'major')
txt(220, 190, 'Bones', 16); txt(309, 190, '13', 30, 'major')
dropped_blot(350, 104, 8.5, 'census')
blot(351, 114, 4.6, 3, (1.6, 2.4), 'neck')
# The drip runs down the note, thins, beads at the foot.
path('M348 114q4 1 6 -1c-2 7 -1 16 -2 22s2 11 -1 13q-4 0 -2 -5c2 -8 1 -21 -1 -29Z')
path('M349 147a2.6 3.2 0 1 0 5.2 0a2.6 3.2 0 1 0 -5.2 0Z', attr='filter="url(#wick)"')

# ---------------------------------------------- district, alarm and Candle note
group('translate(1224 38) rotate(-1)')
# Torn off the same sheet as the census: a corner bitten away top left, the
# foot torn on a slant and stepped where the Candle column ends.
top = torn([(-36, -10), (-10, -34), (200, -31), (420, -35), (652, -30), (658, 30), (650, 108),
            (572, 112), (550, 122), (538, 144), (380, 148), (200, 145), (60, 154), (-28, 150),
            (-40, 100), (-33, 40)], 'district', 3.5)
note(top, 'districtnote', (-50, -50, 720, 220))
txt(0, 21, 'The Market Square', 35, 'major')
# The returning nib overshoots the foot of the district's initial T.
line('M3 21q7 1 11 -1m-7 2 4 -14 2 -6', .82)
txt(342, 19, '1347', 29, 'script')
ruling(-6, 34, 378, -.6, 1.2)
txt(-7, 69, 'Outcry', 18)
add('<g aria-label="Outcry tallies" style="paint-order:stroke;stroke-linejoin:round">')
for i in range(8):
    x = 108 + i * 9 + (9 if i >= 4 else 0)
    y = rng.randint(39, 53)
    foot = rng.randint(72, 85)
    path(f'M{x - 2} {foot + 2}Q{x + 1} {foot - 9} {x + 1} 64L{x + 6} {y}l1 -3 1 4Q{x + 6} 61 {x + 5} 68L{x + 2} {foot - 1}Z', ink, sheet, .7)
for x, y in [(106, 51), (132, 50), (171, 45)]:
    line(f'M{x} 83q2 -11 4 -14l5 -{72 - y}', .7)
path('M90 77q17 -13 33 -17l30 -11 -8 7 -30 11 -18 9Z')
line('M97 78l49 -24m-40 28 9 -34m54 32 7 -31', .65)
blot(103, 73, 3.4, 0, seed='tallyfoot')
end()
# The nib sprang off the crossing stroke; flecks fly up and back, clear of the count.
spatter(158, 46, -.16, .07, 30, (10, 120), 'jab', (.9, 2.6))
txt(208, 72, '9 / 12', 30, 'major')
group('translate(0 5)')
txt(-4, 113, 'Vigilance', 17)
txt(148, 115, 'Calm', 22, 'script',
    inside=lambda: scratch(143, 108, 199, 104, 6, 1.8, 'calm', 4))
txt(210, 115, 'Wary', 35, 'major', inside=lambda: (
    path('M206 129q20 -6 37 -7l58 -4 -20 6 -49 4 -26 4Z'),
    line('M200 133l53 -8m10 0 35 -5', 1.15),
    path('M296 118l7 -2 -3 3Z')))
# Where the underline stopped hard the ink pooled and ran.
add('<g filter="url(#wick)">')
path('M291 124a3.4 3 0 1 0 6.8 0a3.4 3 0 1 0 -6.8 0Z')
path('M293 125q2 6 .6 11q-1.4 1.4 -2 -1 0 -5 1.4 -10Z')
path('M290.6 137a2 2.4 0 1 0 4 0a2 2.4 0 1 0 -4 0Z')
end()
spatter(300, 127, .45, .35, 8, (5, 16), 'wary', (.5, 1.4))
txt(312, 115, 'Alarmed', 22, 'script'); txt(412, 115, 'Hunting', 22, 'script')
end()
# The Candle, written at the right end of the same note.
group('translate(452 -6)')
txt(8, 17, 'Candle', 17)
txt(-1, 66, '0:54', 26, 'script', 'transform="rotate(-7 0 59)"',
    inside=lambda: scratch(-4, 60, 52, 46, 3, 1.6, 'x054', 3.5))
txt(59, 53, '0:53', 48, 'major')
txt(93, 81, 'of 2:00', 21, 'script')
# Gauge: the full candle pricked out in dry-point, the wax that is left in solid
# ink (53 of 120 seconds), the flame sitting on what remains.
add('<g aria-label="Candle gauge">')
top_y, foot_y = 10, 96
wax = foot_y - (foot_y - top_y) * 53 / 120
for side in (-25, -12):
    for k in range(int((wax - top_y) / 6)):
        yy = top_y + k * 6
        line(f'M{side} {yy:.1f}l0 2.6', 1.1)
line(f'M-25 {top_y}q6 -2 13 0', 1)
path(f'M-26 {wax:.1f}q3 -2.5 6 -.5t7 -.2l.8 {foot_y - wax:.1f} -14 0Z')
path(f'M-12.6 {wax + 1:.1f}q3 4 1.4 11q-.6 4 1 6l-2.4 .2q-1.3 -5 -.6 -9Z')
path(f'M-30 {foot_y:.1f}h22l-3 4h-16Z')
line(f'M-19 {wax:.1f}l.2 -4', 1.1)
path(f'M-19 {wax - 3:.1f}q-9 -6 -2 -15l5 -9q-1 8 2 12 4 7 -5 12Z')
path(f'M-19 {wax - 6:.1f}q-3 -3 0 -8l1 -2q1 6 -1 10Z', sheet)
end()
end()
end()

# ------------------------------------------------------------- ability strip
group('translate(41 979) rotate(-1)')
strip = torn([(-44, -14), (300, -16), (560, -13), (580, 20), (566, 72), (420, 70), (300, 75), (150, 69), (-40, 72), (-46, 30)], 'strip', 3)
note(strip, 'stripnote', (-60, -30, 660, 120))
for offset, name, prompt in [(0, 'Surge', 'Hold Left Mouse'), (208, 'Raid', 'E  /  40%'), (430, 'Hide', 'E  /  Ready')]:
    group(f'translate({offset} 0) rotate({dict(Surge=-2, Raid=1, Hide=-3)[name]})')
    if name == 'Surge':
        txt(2, 25, name, 36, 'major', inside=lambda: line('M3 24q6 4 13 -1m-9 4q6 1 10 -3', .9))
        txt(110, 22, 'Ready', 19, 'note')
    elif name == 'Hide':
        txt(2, 25, name, 36, 'major', inside=lambda: path('M4 25q4 -2 6 -4l5 -18 -3 20 3 1 -11 3Z'))
    else:
        txt(2, 25, name, 36, 'major', inside=lambda: line('M3 26q6 -1 9 -2M8 24l5 -22', .93))
    txt(3, 50, prompt, 19, 'note')
    if name == 'Raid':
        # Cooldown: a rule still being written. 40% of it is down in wet ink,
        # ending in the bead where the nib rests; the rest is pricked guide.
        add('<g aria-label="Raid gauge">')
        x0, x1, gy = 90, 200, 14
        xm = x0 + (x1 - x0) * .4
        # The wet stroke: heavy where the nib bit in, swelling into the bead.
        path(f'M{x0} {gy + 2.6}q4 -5.4 9 -5.2q{(xm - x0) * .45:.1f} -.6 {xm - x0 - 9:.1f} -.4l.4 5.4q{-(xm - x0) * .5:.1f} .4 {-(xm - x0) + 5:.1f} 2.6Z')
        add('<g filter="url(#wick)">')
        # The bead: ink pooled where the nib rests, sagging a little.
        path(f'M{xm - 8:.1f} {gy - 1}q4 -6 10 -5.4q6 .8 6 6.6q0 5.4 -6 6.6q-6 .6 -9 -3.4q-1.6 -2.4 -1 -4.4Z')
        end()
        spatter(xm + 6, gy - 2, -.5, .5, 6, (8, 20), 'raidnib', (.6, 1.4))
        path(f'M{xm - 2.6:.1f} {gy - 2.6}q2.4 -2 4.8 -.6l-1.2 1.2Z', sheet)
        for k in range(int((x1 - xm - 14) / 7) + 1):
            px = xm + 14 + k * 7
            path(f'M{px:.1f} {gy + .4 + .3 * sin(k * 1.7):.1f}a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0Z')
        line(f'M{x1} {gy - 6}l1.5 12', 1.5)
        end()
    end()
end()

# ------------------------------------------- the Rat-catcher, on the page itself
group('translate(1498 797) rotate(-1)')
add('<g filter="url(#halo)">')
# A catchpole, drawn from wire loops. Its shaft carries the boss's name.
line('M47 48C29 55 4 41 7 22S26 -1 42 13Q60 31 47 48L19 80', 1.8)
line('M11 37C-2 17 10 0 25 3Q40 3 49 24M34 9q13 6 14 23', .75)
line('M37 54l8 -9m-6 12 10 -11m-7 12 10 -10', 1.25)
line('M45 47C30 52 11 42 10 26Q8 6 25 7M22 76l24 -24', 1)
path('M45 47l8 3 -5 7 -8 -4Z')
ruling(49, 55, 282, .2, 1.1)
blot(48, 52, 4.2, seed='pole')
path('M49 53q3 0 3 2 -2 7 -2 14c0 3 -4 3 -3 0 3 -10 2 -16 2 -16Z', attr='filter="url(#wick)"')
end()
txt(68, 10, 'Exterminator', 16, halo=3)
txt(65, 49, 'The Rat-catcher', 37, 'major', halo=3)
txt(65, 85, 'Infection', 16, halo=3)
txt(310, 88, '23%', 34, 'major', halo=3)
# Infection: a red rule a quarter written over the dry track of the whole,
# with its own solid paper ring so it holds over roofs.
gauge = [('M207 73q13 -2 23 -1t21 -2l-5 2 17 -1m3 -.2q10 -1 22 .2', 'none', 1.8),
         ('M205 63l-1 18M293 62l1 18', 'none', 1.7),
         ('M205 69.6q8 -1.6 13 -1.5l9 .2 -1 5.6 -12 .3 -9 1.7Z', red, 0)]
add('<g aria-label="Infection gauge">')
for d, fill, w in gauge:
    path(d, paper if fill != 'none' else 'none', paper, w + 6, 'stroke-linecap="round" stroke-linejoin="round"')
for d, fill, w in gauge:
    if fill == 'none':
        line(d, w)
    else:
        path(d, fill)
end()
end()
add('</g></svg></html>')
(folder / 'design_3.html').write_text('\n'.join(out), encoding='utf-8')
