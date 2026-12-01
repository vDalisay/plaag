"""Bas-de-page. Anatomy plates and glyph outlines adapted from round 3."""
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

COLOUR = {'num': INK,'live': INK, 'name': INK, 'label': LABEL, 'dim': DIM, 'minor': DIM,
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
    if name == 'Hide':
        blade = 'M57 37Q83 40 112 31L141 25Q130 43 105 44L57 44Z'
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
    line(f'M-6 {CW+10:.1f}q3 -3 3 2v12q1.5 5 3 -1l1 -9', 1.4, PAPER)
    line(f'M8 {CB-17}v13m-3 -8v9', .9, PAPER)
    # Engraver's highlights cut into the wax, and a run down its side.
    ink_path(f'M-11 {CW + 3:.1f}Q-15 {CW + 10:.1f} -13 {CW + 24:.1f}Q-11 {CW + 27:.1f} -10.5 {CW + 21:.1f}L-10 {CW + 5:.1f}', INK, .8)
    line(f'M0 {CW + 1:.1f}L.6 {CW - 6:.1f}', 1.6)
    tag('Candle flame', 'redmark')
    ink_path(f'M0 {CW - 3:.1f}C-10 {CW - 10:.1f} -9 {CW - 24:.1f} 1 {CW - 40:.1f}C9 {CW - 25:.1f} 10 {CW - 11:.1f} 0 {CW - 3:.1f}Z', RED, .9, INK)
    ink_path(f'M0 {CW - 9:.1f}C-3.5 {CW - 13:.1f} -2.5 {CW - 19:.1f} .8 {CW - 25:.1f}C2.4 {CW - 18:.1f} 3.5 {CW - 12:.1f} 0 {CW - 9:.1f}Z', PAPER, 0, 'none')
    end()
    end()
    return CW



add("""<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag | Bas-de-page</title><style>
html,body{margin:0;width:1920px;height:1080px;overflow:hidden}
#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat}
#stress:target{transform:scaleY(-1)} svg{position:relative;display:block}
</style><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="Bas-de-page, Plaag HUD"><defs>
<pattern id="hatch" width="3" height="3" patternUnits="userSpaceOnUse" patternTransform="rotate(32)"><rect width="3" height="3" fill="#dcc59d"/><path d="M0 0V3" stroke="#382a20" stroke-width=".9"/></pattern>
<filter id="rim" x="-15%" y="-30%" width="130%" height="160%" color-interpolation-filters="sRGB"><feMorphology in="SourceAlpha" operator="dilate" radius="3" result="edge"/><feFlood flood-color="#fff0cf"/><feComposite in2="edge" operator="in"/><feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter>
</defs>""")


def vignette(x, y, label):
    group(f'translate({x} {y})', f'filter="url(#rim)" aria-label="{label}"')


def numeral(x, y, value, size, name):
    txt(x, y, value, size, 'major', 'num', name=name, heavy=3)


vignette(26, 946, 'Lead Rat and Colony')
tag('Opened rat', 'gauge')
rat(0, 0, 1.12)
end()
group('translate(17 0)')
numeral(303, 60, '511', 46, 'Adults')
numeral(380, 49, '+4', 29, 'Pups')
# Currency emblems share the baseline beneath the census.
group('translate(310 81)')
tag('Flea', 'gauge')
ink_path('M-3 -6C-13 -6 -14 5 -6 7Q0 9 5 1L8 0 9 -5 5 -8 2 -7Z', TINT, 1.5)
line('M-8 -4q-5 5 -1 9m3 -11q-5 5 -1 11m6 -8l-1 6 6 4m-9 -6l-7 9 -5 -1m18 -13l6 -6', 1.6)
end()
end()
numeral(325, 92, '11', 29, 'Pestilence')
group('translate(376 83) rotate(-30)')
tag('Bone', 'gauge')
ink_path('M-6 -3Q-13 -11 -15 -5Q-16 -2 -13 0Q-16 4 -12 6Q-8 8 -6 3H7Q11 9 15 4Q17 2 14 0Q18 -6 13 -7Q9 -8 7 -3Z', PAPER, 1.8)
end()
end()
numeral(396, 92, '13', 29, 'Bones')
end()
end()

vignette(526, 1000, 'Surge, Raid, Hide')
for x, name, key, charge, tilt in [(0,'Surge','LMB',1,-6),(104,'Raid','E',.4,-6),(208,'Hide','E',1,-6)]:
    lancet(x, 6, .66, charge, name, tilt)
    if name == 'Surge':
        txt(x, 43, 'Hold', 21, 'note', 'gauge', name='Hold gesture', heavy=3)
    txt(x+(45 if name=='Surge' else 6), 43, key, 21, 'caption', 'gauge', name=name+' control', heavy=4)
    if name == 'Raid':
        numeral(x+29, 44, '40%', 26, 'Raid recovery')
end()

vignette(936, 942, 'Candle clock')
candle_clock(0, 0, 106)
numeral(24, 21, '2:00', 26, 'Full candle')
numeral(30, 101, '0:53', 51, 'Candle time')
end()

vignette(1220, 954, 'Outcry and Vigilance')
tag('Town bell', 'gauge')
ink_path('M64 17Q59 -1 69 1Q80 0 74 17Z', PAPER, 2)
ink_path('M10 72Q23 63 28 44C34 13 48 10 69 12Q99 11 109 40Q116 64 129 71L131 77Q78 91 8 79Z', TINT, 2)
ink_path('M8 77Q63 86 130 74L128 80Q68 94 9 82Z', INK, 1)
ink_path('M59 86Q65 100 76 86Z', INK, 1)
line('M32 40Q61 47 106 39M38 31Q59 38 101 31M45 24Q52 19 61 19', 1.4)
end()
for k in range(11):
    line(f'M{35+k*1.6} {36-k*.35}q4 -4 6 -11', .73)
for i in range(12):
    x=30+i*6.2+(i//4)*4
    tag(f'Outcry {i+1}', 'redmark' if i==8 else 'gauge')
    if i<9:
        quill_stroke(x+4, 49, x, 67, 3.8, i, RED if i==8 else INK)
    else:
        line(f'M{x+4} 50l-4 17', 1.8, INK,'stroke-dasharray="1 3"')
    end()
txt(143, 80, 'Wary', 31, 'major', 'redtext', heavy=4)
end()

vignette(1652, 925, 'The Rat-catcher')
tag('Rat-catcher study','gauge')
neck(0, 0, .84)
end()
txt(127, 105, '23%', 48, 'major', 'redtext', name='Infection', color='#982318', heavy=4)
end()
add('</svg></body></html>')
(ROOT / 'design_3.html').write_text('\n'.join(out), encoding='utf-8')

