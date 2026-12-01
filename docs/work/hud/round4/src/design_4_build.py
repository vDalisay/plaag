"""Build the Wounds HUD. Engravings and lettering adapted from round three."""
from pathlib import Path
from random import Random
from math import sin, cos, tau, hypot, pi
from html import escape
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen

ROOT = Path(__file__).resolve().parents[1]
rng = Random(1347)

INK = '#160e0e'      # iron-gall: values and drawings
LABEL = '#1a130e'    # labels
DIM = '#241a13'      # quiet words (other Vigilance tiers, the year, captions)
RED = '#9b2019'      # rubric vermilion
PAPER = '#f8ead2'    # the leaves
TINT = '#d7b79a'     # flesh wash inside the engravings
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
            d = f'M-1 {h:.1f}l3 -4 -2 -1 3 -3 -1 -4 4 1 1 -4 5 1 -1 4 2 -1 -3 7 1 1Z'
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
    tag('Torn pleura', 'redmark')
    for x, length in [(177, 19), (192, 27)]:
        path(f'M{x-5} 57q3 1 4 -5l2 5 5 -3 -3 8q-2 2 -2 {length-8}q-2 8 -4 0l1 -10 -3 -3 1 -4Z', RED)
        line(f'M{x-1} 60q1 7 0 11', .9, PAPER)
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
    tag('Weeping cervical bubo', 'redmark')
    d = ('M72 101q-2 -7 4 -12 1 -12 10 -13 7 -2 12 6 6 2 6 11'
         'q8 8 0 15 -4 5 -11 2 -7 6 -13 0 -7 0 -8 -9Z')
    ink_path(d, PAPER, 3.8, PAPER)
    ink_path(d, RED, 1.15)
    for j in range(7):
        line(f'M{74+j*1.35} {95-j*1.9}q-1 6 4 9',.7)
    for j in range(5):
        line(f'M{87+j*3} {105-j*.6}q3 -1 4 -5',.7)
    line('M84 82q3 -3 7 0m3 2 2 3',1.25,PAPER)
    path('M76 99q5 -6 11 -3l3 -4 2 3 -5 5 -4 -1 -4 4Z',INK)
    path('M81 100l5 -3 2 3q-3 5 -1 11t-1 14q-4 3 -3 -5l1 -9Z',RED)
    line('M85 113v6',.8,PAPER)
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
    blade = {
        'Surge': 'M57 37Q100 36 142 25L127 39 57 44Z',
        'Raid': 'M57 37L142 29 126 41 57 44Z',
        'Hide': 'M57 37L123 31Q136 30 142 25Q140 39 120 42L57 44Z',
    }[name]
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
        # Five equal hone lengths: the last three are bare.
        for k in (1, 3, 4):
            px = 57 + 17 * k
            py = 37 - k * 1.6
            line(f'M{px} {py + .8}l-.8 4', .95, PAPER if k == 1 else INK)
        # The hone's last pass: a hard stop across the blade.
        ink_path(f'M{cut:.1f} {37 - (cut - 57) * 8 / 85 - 3:.1f}l1 {11 - (cut - 57) * 3 / 85:.1f}', width=1.6)
    end()
    end()



def number(x, y, value, size, name):
    txt(x, y, value, size, 'major', 'num', name, color=INK)

add("""<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag | Wounds</title>
<style>*{box-sizing:border-box}html,body{margin:0;width:1920px;height:1080px;overflow:hidden}#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}svg{position:relative}</style>
<body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="Wounds, in-round HUD">
<defs><filter id="rim" x="-25%" y="-50%" width="150%" height="200%" color-interpolation-filters="sRGB"><feMorphology in="SourceAlpha" operator="dilate" radius="2.8" result="edge"/><feFlood flood-color="#f8ead2"/><feComposite in2="edge" operator="in"/><feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<pattern id="hatch" width="3" height="3" patternUnits="userSpaceOnUse" patternTransform="rotate(32)"><rect width="3" height="3" fill="#d7b79a"/><path d="M0 0V3" stroke="#483027" stroke-width=".85"/></pattern></defs>""")

def cluster(x, y):
    group(f'translate({x} {y})', 'filter="url(#rim)"')

cluster(22,20)
tag('Opened Lead Rat','gauge')
rat(0,0,1.10)
end()
number(18,141,'511',38,'Adults')
number(82,134,'+4',28,'Pups')
# Flea, with its hooked hind leg, and a knuckled long bone.
group('translate(143 128) rotate(-23) scale(1.13)')
tag('Pestilence flea','gauge')
oval(0,0,7,5,INK)
oval(8,-1,3.8,3.4,TINT)
for j in range(3):
    line(f'M{j*3-5} -4q3 4 0 8',.8,PAPER)
line('M-3 3l-8 7 -5 -3m16 -4 4 6 6 -1m-4 -9 4 5 3 -1',1.7)
end();end()
number(161,140,'11',30,'Pestilence')
group('translate(215 125) rotate(-19)')
tag('Bone emblem','gauge')
ink_path('M-10 -2c-5 -7 -9 1 -5 4q-1 6 5 3l2 -3 15 1q2 5 6 2 3 -2 0 -5 2 -6 -3 -5l-3 3Z',TINT,1.6)
end();end()
number(236,140,'13',30,'Bones')
end()

# Palm turned upward, wrist entering from the right. The cuts sit in the forearm.
cluster(1628,28)
tag('Scored forearm', 'gauge')
outline = ('M302 14Q246 22 206 30L132 38Q111 42 98 32L81 12Q76 5 70 8'
           'Q65 11 69 18L78 35Q68 35 58 30L29 14Q20 11 18 16Q17 19 24 24L48 42'
           'L14 28Q5 25 4 30Q3 33 11 37L43 54 11 44Q3 43 4 48Q4 51 12 54L45 68'
           'L22 63Q15 63 17 68Q22 73 42 79L65 86Q84 89 101 81L123 76'
           'Q178 79 209 83T302 97Z')
ink_path(outline,TINT,1.7)
for d in ['M78 35q14 6 18 23 -7 8 -20 12','M49 42q12 4 19 13t17 11',
          'M43 54q15 4 23 13','M45 68q13 4 18 9','M97 39q6 8 8 14',
          'M108 45q5 11 0 23m5 -20q4 10 -1 18','M125 71q31 -9 63 0t69 9',
          'M123 44q42 -4 73 -10t66 -7','M68 13q3 -2 6 2l4 6 -5 -1Z',
          'M24 18l6 3m-19 10 5 2m-5 15 5 2m7 16 6 3']:
    line(d,1)
# Flexion folds at the joints and short diagonal cuts in the palm.
for x,y in [(34,26),(47,35),(20,38),(33,44),(23,52),(35,57),(34,69),(72,22)]:
    line(f'M{x} {y}q2 -2 3 -2m-2 4 3 -3',.64)
for j in range(8):
    line(f'M{77+j*1.8} {39+j*1.8}q3 -1 5 -4',.7)
for j in range(14):
    x=42+j*3
    line(f'M{x} {78+5*sin(j*pi/14):.1f}q5 -1 10 -6',.68)
for j in range(23):
    x=120+j*8
    line(f'M{x} {75+(j/22)**1.8*18:.1f}l7 -4',.65)
end()
for i in range(12):
    x=129+11*i+5*(i//4)
    y=58-9*sin(pi*i/14)
    group(f'translate({x} {y:.2f}) rotate({-5+i*.8})')
    tag(f'Cut {i+1}' if i<9 else f'Uncut site {i+1}','redmark' if i==8 else 'gauge')
    if i<9:
        col=RED if i==8 else INK
        ink_path('M-3 10Q-3 4 0 -3l7 -9 -2 7 -3 3Z',col,.9,col)
        line('M-1 3l4 -6',.7,PAPER)
        line('M-4 8q-1 -5 3 -11',.75)
        if i==8: path('M-2 4q2 3 0 12t-3 0Z',RED)
    else:
        oval(0,0,1.7,1.7,PAPER,INK,1.5)
    end();end()
txt(74,114,'Wary',29,'major','redtext','Vigilance',color=RED)
end()

cluster(34,934)
txt(42,13,'hold',15,'note','gauge','Hold Surge',color=INK,anchor='end')
for i,(name,key,fill) in enumerate([('Surge','LMB',1),('Raid','E',.4),('Hide','E',1)]):
    y=17+i*37
    lancet(56,y,.85,fill,name,-3+i*1.6)
    txt(41,y+14,key,18,'caption','gauge',name+' key',color=INK,anchor='end')
end()

cluster(913,927)
# Twelve ten-second notches on the wick measure the original wax column.
tag('Candle graduations','gauge')
line('M-15 0v111',1.4)
for i in range(13):
    y=111-i*9.25
    line(f'M-15 {y}h{-8 if i%3==0 else -4}',1.5)
end()
tag('Wax at 53 seconds','gauge')
ink_path('M-7 62q6 -3 11 0t13 -2l2 43q1 6 7 7l7 2q2 5 -17 6l-24 -1q-14 -1 -6 -5l9 -3Z',TINT,1.6)
ink_path('M-7 62q7 2 14 -1l10 -1q4 4 2 14t-1 16q-3 6 -5 -1l1 -16q-3 -5 -4 1l-1 24q-2 10 -5 3l1 -28q-2 -5 -3 2 -2 6 -4 1Z',PAPER,1.25)
line('M4 62l1 -8',2.2)
line('M-3 107q-4 6 6 6m5 1q9 1 14 -2',1)
end()
tag('Flame','redmark')
ink_path('M5 56C-6 50 -2 42 2 35q4 -7 2 -15 15 15 10 27 -3 8 -9 9Z',RED,1)
path('M7 52q-4 -3 -1 -9l2 -6q5 11 -1 15Z',PAPER)
end()
number(44,110,'0:53',40,'Candle time')
end()

cluster(1685,889)
tag('Rat-catcher','gauge')
neck(38,0,1.03)
end()
number(0,142,'23%',36,'Infection')
end()
add('</svg></body></html>')
(ROOT/'design_4.html').write_text('\n'.join(out),encoding='utf8')
