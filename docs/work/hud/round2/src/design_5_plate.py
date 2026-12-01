"""Generate design_5.html, The Anatomist's Plate.

The HUD is a few things lifted out of an anatomist's cabinet and pinned over
the world: engravings cut from a plate (the dissected Lead Rat, the
Rat-catcher's neck study, three lancets), each standing on the world inside a
solid paper-coloured cut margin, and small aged specimen labels, cut by hand,
pinned slightly crooked, carrying the readouts.

Every text and gauge element that the contrast checker measures carries a
data-box attribute; src/design_5_render.py collects their screen rectangles.
"""
from pathlib import Path
from random import Random
import math

root = Path(__file__).resolve().parents[1]
svg = []
put = svg.append

ink = '#30271f'      # engraving line
deep = '#120e0b'     # live values
quiet = '#33291f'    # label words
bone = '#e9d8b6'     # cut margin / halo
red = '#4c0012'
sick = '#5a0915'     # Infection ink, the one accent


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;')


def path(d, fill='none', width=1, stroke=ink, extra=''):
    put(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" '
        f'stroke-linecap="round" stroke-linejoin="round"{extra}/>')


def line(x, y, u, v, width=.8, color=ink, extra=''):
    path(f'M{x:.2f} {y:.2f}L{u:.2f} {v:.2f}', width=width, stroke=color, extra=extra)


def oval(x, y, rx, ry, fill, stroke=ink, width=1, extra=''):
    put(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"{extra}/>')


def group(x, y, rot=0, extra=''):
    r = f' rotate({rot})' if rot else ''
    put(f'<g transform="translate({x} {y}){r}"{extra}>')


def end():
    put('</g>')


def box(name, target=4.5, rev=False):
    """Attributes that tag an element for the contrast checker."""
    r = ' data-rev="1"' if rev else ''
    return f' data-box="{esc(name)}" data-target="{target}"{r}'


def text(x, y, value, size, cls='', anchor='start', name=None, target=None, halo=False):
    """Text; `name` registers it with the contrast checker."""
    if target is None:
        target = 4.5 if size < 24 else 3
    tag = box(name or value, target) if name is not False else ''
    h = ' halo' if halo else ''
    put(f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" class="{cls}{h}"{tag}>{esc(value)}</text>')


# --- specimen labels ------------------------------------------------------

_label_id = [0]


def paper(w, h, seed, clip='tr', deckle='b', nick=None):
    """A hand-cut slip: straight-ish scissor cuts, one clipped corner,
    one torn (deckled) edge, maybe a small nick."""
    r = Random(seed)
    j = lambda a: r.uniform(-a, a)
    c = 6 + r.uniform(0, 3)
    corners = {
        'tl': [(0 + j(.8), c), (c, 0 + j(.8))] if clip == 'tl' else [(j(.8), j(.8))],
        'tr': [(w - c, j(.8)), (w + j(.8), c)] if clip == 'tr' else [(w + j(.8), j(.8))],
        'br': [(w + j(.8), h - c), (w - c, h + j(.8))] if clip == 'br' else [(w + j(.8), h + j(.8))],
        'bl': [(c, h + j(.8)), (j(.8), h - c)] if clip == 'bl' else [(j(.8), h + j(.8))],
    }
    verts = corners['tl'] + corners['tr'] + corners['br'] + corners['bl']
    edge_of = lambda a, b: ('t' if abs(a[1]) < 2 and abs(b[1]) < 2 else
                            'b' if abs(a[1] - h) < 2 and abs(b[1] - h) < 2 else
                            'l' if abs(a[0]) < 2 and abs(b[0]) < 2 else
                            'r' if abs(a[0] - w) < 2 and abs(b[0] - w) < 2 else '')
    pts = []
    for k in range(len(verts)):
        a, b = verts[k], verts[(k + 1) % len(verts)]
        side = edge_of(a, b)
        L = math.dist(a, b)
        nx, ny = (b[1] - a[1]) / L, -(b[0] - a[0]) / L  # outward normal (clockwise)
        torn = side == deckle
        n = max(1, int(L / (2.6 if torn else 15)))
        bow = j(.7)
        for i in range(n):
            t = i / n
            off = bow * math.sin(t * math.pi)
            if i and torn:
                off += r.uniform(-1.7, .25)
            elif i:
                off += j(.35)
            if nick and side == nick[0] and abs(t - nick[1]) < .5 / n:
                pts.append((a[0] + (b[0] - a[0]) * (t - .012), a[1] + (b[1] - a[1]) * (t - .012)))
                pts.append((a[0] + (b[0] - a[0]) * t - nx * 3.2, a[1] + (b[1] - a[1]) * t - ny * 3.2))
                t += .012
            pts.append((a[0] + (b[0] - a[0]) * t + nx * off, a[1] + (b[1] - a[1]) * t + ny * off))
    return 'M' + 'L'.join(f'{x:.1f} {y:.1f}' for x, y in pts) + 'Z'


def label(x, y, w, h, rot, seed, tone='#ead9b8', pin=None, **cut):
    """Open a pinned label group; call close_label(pin) after its contents."""
    _label_id[0] += 1
    i = _label_id[0]
    r = Random(seed * 7 + 3)
    d = paper(w, h, seed, **cut)
    group(x, y, rot)
    put(f'<clipPath id="lab{i}"><path d="{d}"/></clipPath>')
    put(f'<path d="{d}" fill="{tone}"/>')
    # Foxing: small rust freckles in the paper, never a fade.
    put(f'<g clip-path="url(#lab{i})" fill="#93622f">')
    for _ in range(int(w * h / 1500)):
        fx, fy = r.uniform(3, w - 3), r.uniform(3, h - 3)
        put(f'<ellipse cx="{fx:.1f}" cy="{fy:.1f}" rx="{r.uniform(.6, 2.4):.1f}" ry="{r.uniform(.5, 1.8):.1f}" '
            f'transform="rotate({r.uniform(0, 180):.0f} {fx:.1f} {fy:.1f})" opacity="{r.uniform(.12, .3):.2f}"/>')
    # A yellowed rim where the slip has handled: a hard inner band.
    put(f'<path d="{d}" fill="none" stroke="#c9ab7c" stroke-width="3.4"/>')
    put('</g>')
    put(f'<path d="{d}" fill="none" stroke="#241c15" stroke-width="1.1" stroke-linejoin="round"/>')
    return pin


def close_label(pin):
    if pin:
        px, py = pin
        # An entomologist's pin seen from above: black head, one glint.
        oval(px, py, 4, 4, '#1b1714', '#f1e4c8', 1.1)
        oval(px - 1.2, py - 1.3, 1.2, 1.1, '#a69d92', 'none', 0)
    end()


# --- document head --------------------------------------------------------

put('''<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag — The Anatomist’s Plate</title><style>
body{margin:0;width:1920px;height:1080px;overflow:hidden;background:#000}
#stress{position:absolute;inset:0;background:url(../frame_nohud.png) no-repeat 0 0}
#stress:target{transform:scaleY(-1)}
svg{position:relative;display:block}
text{font-family:Constantia,Georgia,serif;fill:#33291f}
.word{font-family:Constantia,Georgia,serif;letter-spacing:.02em;font-variant-numeric:lining-nums}
.name{font-family:"Sitka Display",Georgia,serif;fill:#1d1712}
.val{font-family:Cambria,Georgia,serif;font-weight:bold;fill:#120e0b}
.num{font-family:Cambria,Georgia,serif;font-weight:bold;fill:#120e0b}
.lost{font-family:Cambria,Georgia,serif;font-weight:normal;fill:#4a3d30}
.yr{font-family:Cambria,Georgia,serif;fill:#2a2119}
.fig{font-family:Constantia,Georgia,serif;font-style:italic;fill:#2a2119}
.ital{font-style:italic}
.sick{fill:#6b1722}
.val.sick{fill:#4a0711}
.halo{stroke:#e9d8b6;stroke-width:4.2px;stroke-linejoin:round;paint-order:stroke}
</style><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs>
<pattern id="hatch" width="3.3" height="3.3" patternUnits="userSpaceOnUse" patternTransform="rotate(32)"><path d="M0 0V3.3" stroke="#483b2d" stroke-width="1"/></pattern>
<filter id="cut" x="-6%" y="-8%" width="112%" height="116%" color-interpolation-filters="sRGB">
<feMorphology in="SourceAlpha" operator="dilate" radius="2.4" result="m"/>
<feFlood flood-color="#e9d8b6"/><feComposite in2="m" operator="in" result="h"/>
<feMorphology in="SourceAlpha" operator="dilate" radius="3.0" result="o"/>
<feFlood flood-color="#241c15"/><feComposite in2="o" operator="in" result="e"/>
<feMerge><feMergeNode in="e"/><feMergeNode in="h"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter></defs>''')

# ==========================================================================
# Top left: the Lead Rat, Fig. I, and the Colony label.
# ==========================================================================
RX, RY = 30, 104                     # rat plate origin on screen
RIB_X = [81 + i * 15 for i in range(8)]
RIB_H = [10 + 8 * math.sin((i + 1) * math.pi / 9) for i in range(8)]
LOST = {6, 7}
NUM_Y = -14                          # numeral baseline in rat coordinates
NUM_X = [134 + (i - 3.5) * 28 for i in range(8)]

lab = label(20, 14, 214, 46, -1.1, 11, pin=(12, 23), clip='br', deckle='r')
text(28, 33, 'Lead Rat', 27, 'name', name='Lead Rat')
text(204, 35, '6 / 8', 31, 'val', 'end', name='6 / 8')
close_label(lab)

group(RX, RY)
# Leader underlay first, so the rat covers it where they cross.
for i in range(8):
    x, hgt = RIB_X[i], RIB_H[i]
    line(x + 1, 47 - hgt, NUM_X[i], NUM_Y + 5, 3.2, bone)
put('<g filter="url(#cut)">')
# The ventral preparation. Near and far limbs share a line of dissection.
path('M215 44C238 42 239 70 257 71C273 72 277 53 268 49C281 52 276 77 255 76C235 75 235 53 214 51Z', '#bba98b', 1.1)
for j in range(10):
    t = j / 10
    path(f'M{222 + 29 * t} {46 + 23 * t}q-1 1 -2 4', width=.65)
for side in (1, -1):
    put(f'<g transform="translate(0 48) scale(1 {side})">')
    for d in ['M173 14C184 19 183 32 197 38L213 45 221 43 215 47 222 47 228 45 222 50 213 49 220 53 211 50 201 46Q189 44 185 40L165 29Z',
              'M77 14Q67 17 64 25L54 33 46 32 40 34 47 35 40 37 48 36 42 40 51 36 49 40 59 36Q68 29 73 27L86 23Z']:
        path(d, '#beab90', 1.05)
    for j in range(5):
        path(f'M{175 + j * 1.6} {24 + j * .7}q4 9 14 15', width=.55)
        path(f'M{64 + j * 2} {25 + j * .2}l-9 8', width=.55)
    end()
body = 'M9 49Q13 45 22 42C29 40 38 32 46 32C54 32 62 37 68 35C88 22 111 18 143 19C183 17 209 25 218 39Q225 48 217 58C205 79 174 79 145 77Q93 78 67 60C55 59 45 65 34 60L17 54Q12 54 9 49Z'
path(body, '#cab698', 1.25)
put(f'<clipPath id="hide"><path d="{body}"/></clipPath><g clip-path="url(#hide)">')
for s in (1, -1):
    for j in range(5):
        path(f'M60 {48 + s * (9 + j * 2)}C90 {48 + s * (30 + j * 2)} 125 {48 + s * (25 + j * 2)} 163 {48 + s * (24 + j * 2)}S209 {48 + s * (13 + j * 2)} 222 {48 + s * j * 2}', width=.62)
end()
for s in (1, -1):
    put(f'<g transform="translate(0 48) scale(1 {s})">')
    path('M39 12C38 20 47 24 53 19Q55 15 50 11L48 15Q43 17 39 12Z', '#ac9477', .9)
    path('M40 15Q43 21 49 18M31 9q3 3 6 2M29 9l4 2')
    for j in range(7):
        path(f'M{26 + j * 2.7} {4 + j * .65}q6 4 11 2', width=.6)
    for j in range(12):
        path(f'M{35 + j * 2.7} {4 + j * .26}q5 1 8 -1.6', width=.48)
    path('M17 3Q22 2 28 4M43 10Q50 11 54 8M52 11Q60 10 65 6', width=.65)
    # Retracted skin and fascia fan out from the margin of the cut.
    for x, w in [(72, 62), (135, 65)]:
        path(f'M{x} 8q17 3 {w} 4q-12 8 -17 22q-5 -3 -12 -3T{x} 8Z', '#ceb698', 1)
        for j in range(1, 11):
            a = x + j * (w - 5) / 11
            path(f'M{a:.2f} {11 + 2 * math.sin(j / 11 * math.pi):.2f}Q{a + 5} 20 {x + w - 17 + (j - 6) * 1.5} {30 - abs(j - 6) * .6}', width=.53)
        path(f'M{x + 3} 11Q{x + 12} 25 {x + w - 19} 34l-2 -3Q{x + 17} 23 {x + 3} 11Z', '#927961', .64)
        u = x + w - 18
        path(f'M{u - 3} 25l5 13', width=1.35)
        oval(u + 2, 38, 2.1, 2.1, ink)
        oval(u + 1.5, 37.4, .65, .65, bone, 'none')
    end()
path('M12 48Q15 45 19 47L16 50Z', ink, .65)
path('M19 48Q25 47 31 46L35 48 31 50Q26 51 19 49Z', '#77634f', .75)
path('M23 47l3 -.5 .5 2 -3 .4Z', bone, .4)
# Open thorax, with a dusky bed of pleura showing between the ribs.
path('M69 48C82 31 111 29 140 30Q173 28 199 41L208 48Q196 65 162 67C121 69 83 66 69 48Z', '#5a4a3c', 1.35)
for s in (1, -1):
    put(f'<g transform="translate(0 48) scale(1 {s})">')
    for j in range(6):
        path(f'M77 {j * .8}Q111 {9 + j * 2} 153 {7 + j * 2}T202 1', width=.6, stroke='#a08a6f')
    end()
for d in ['M77 46Q84 35 108 33Q116 33 115 37Q100 43 77 46Z',
          'M113 41Q138 27 161 33Q158 38 151 43Z',
          'M87 52Q110 50 131 58Q130 63 116 64Q98 62 87 52Z',
          'M132 53Q153 48 164 56L158 63Q141 66 132 53Z']:
    path(d, '#86705a', .7)
path('M73 48Q103 43 126 45T171 48Q151 52 115 50T73 48Z', '#aa947a', .8)
# Six ribs remain. The last two have been taken: only their empty
# sockets are left, outlined in dots of bare paper.
for i in range(8):
    x, h = RIB_X[i], RIB_H[i]
    bend = 2 + i * .95
    for side in (-1, 1):
        put(f'<g transform="translate({x} 48) scale(1 {side})"' + (box(f'Rib {i + 1}', 3, True) if side == -1 and i not in LOST else '') + '>')
        d = f'M0 {h:.2f}C7 {h:.2f} {bend + 8} {h * .65:.2f} {bend + 5} 5Q{bend + 4} 2 {bend} 1L{bend - 1} 3Q{bend + 7} {h * .5:.2f} 0 {h - 1:.2f}Z'
        if i not in LOST:
            path(d, '#f6e3c0', .9)
            path(f'M2 {h - 1:.2f}Q{bend + 10} {h * .69:.2f} {bend + 4} 5', width=.48)
        else:
            d = f'M-1 {h:.2f}Q17 {h:.2f} 12 4Q10 1 5 1Q12 8 -1 {h:.2f}Z'
            put(f'<path d="{d}" fill="#2a2018" stroke="#e1cfb1" stroke-width="1.1" stroke-dasharray="1.6 2.4"/>')
        end()
put('</g>')  # end of cut margin
# Whiskers stay fine: drawn outside the cut margin with their own hairline halo.
for s_ in (1, -1):
    put(f'<g transform="translate(0 48) scale(1 {s_})">')
    for wc, ww in ((bone, 1.9), (ink, .5)):
        for j in range(4):
            path(f'M{20 + j} {3 + j}Q{13 + j} {7 + j * 2} {4 + j * 2} {10 + j * 3}', width=ww, stroke=wc)
    end()
# Leaders: a fine engraved line from each rib to its numeral.
for i in range(8):
    x, hgt = RIB_X[i], RIB_H[i]
    if i in LOST:
        line(x + 1, 47 - hgt, NUM_X[i], NUM_Y + 5, 1.05, '#3a2c20', ' stroke-dasharray="1.2 2.6"')
    else:
        line(x + 1, 47 - hgt, NUM_X[i], NUM_Y + 5, .85, '#241b13')
        oval(x + 1, 47 - hgt, 1.3, 1.3, '#241b13', 'none', 0)
for i in range(8):
    if i in LOST:
        text(NUM_X[i], NUM_Y, str(i + 1), 22, 'lost', 'middle', name=f'Rib numeral {i + 1} (lost)', target=4.5, halo=True)
    else:
        text(NUM_X[i], NUM_Y, str(i + 1), 23, 'num', 'middle', name=f'Rib numeral {i + 1}', target=4.5, halo=True)
# The two lost ribs are struck from the key with one cancelling stroke.
a, b = NUM_X[6] - 10, NUM_X[7] + 10
line(a, NUM_Y - 3, b, NUM_Y - 11, 4.6, bone)
line(a, NUM_Y - 3, b, NUM_Y - 11, 1.5, '#241b13')
text(14, 116, 'Fig. I.  Mus rattus, dux', 16, 'fig', name='Fig. I', halo=True)
end()

lab = label(20, 232, 342, 70, .9, 12, tone='#e8d5b1', pin=(12, 35), clip='tr', deckle='b', nick=('b', .62))
text(26, 29, 'Colony', 22, 'word', name='Colony')
text(328, 30, '511 Adults  +4 Pups', 25, 'val', 'end', name='511 Adults +4 Pups')
text(26, 59, 'Pestilence', 22, 'word', name='Pestilence')
text(144, 60, '11', 25, 'val', name='11')
text(274, 59, 'Bones', 22, 'word', 'end', name='Bones')
text(310, 60, '13', 25, 'val', 'end', name='13')
close_label(lab)

# ==========================================================================
# Top right: the district label, and the Candle as a standing candle clock.
# ==========================================================================
lab = label(1516, 12, 338, 110, 1.0, 21, tone='#e9d8b6', pin=(12, 16), clip='br', deckle='l', nick=('b', .4))
text(26, 31, 'The Market Square', 26, 'name', name='The Market Square')
text(324, 31, '1347', 23, 'yr', 'end', name='1347')
text(26, 66, 'Outcry', 22, 'word', name='Outcry')
put('<g' + box('Outcry drops', 3) + '>')
for i in range(12):
    x = 109 + i * 11.6
    d = f'M{x:.1f} 50q1.1 5.2 3.7 8q1 6.2 -3.7 6.2q-5.2 -1 -3.2 -6.2Z'
    if i < 9:
        path(d, deep, 1.1, deep)
    else:
        path(d, 'none', 1.2, '#3a2c20')
put('</g>')
text(324, 67, '9 / 12', 27, 'val', 'end', name='9 / 12')
text(26, 98, 'Vigilance', 22, 'word', name='Vigilance')
text(324, 98, 'Wary · II / IV', 24, 'val ital', 'end', name='Wary II/IV')
close_label(lab)

# The Candle: a candle clock graduated in tens of seconds, burned down to
# 0:53 of 2:00. What has burned away is left as a dotted ghost.
CX, CT, CB = 1877, 40, 190
CW = CB - (CB - CT) * 53 / 120
group(CX, 0)
# The graduated scale beside the candle, for the whole two minutes.
for k in range(13):
    y = CB - k * (CB - CT) / 12
    w = 7 if k % 3 == 0 else 4
    line(-13 - w, y, -13, y, 3.4, bone)
line(-13, CT, -13, CB, 3.4, bone)
line(-13, CT, -13, CB, 1.1, '#241b13')
for k in range(13):
    y = CB - k * (CB - CT) / 12
    w = 7 if k % 3 == 0 else 4
    line(-13 - w, y, -13, y, 1.1, '#241b13')
put(f'<rect x="-21" y="{CT - 2}" width="9" height="{CB - CT + 4}" fill="none"' + box('Candle scale', 3) + '/>')
ghost = f'M-9 {CW:.1f}V{CT + 4}Q-9 {CT} 0 {CT}Q9 {CT} 9 {CT + 4}V{CW:.1f}'
path(ghost, 'none', 3.4, bone)
path(ghost, 'none', 1.1, '#2a2018', ' stroke-dasharray="1.4 2.6"')
put('<g filter="url(#cut)">')
# Iron pricket dish.
path(f'M-19 {CB}Q-17 {CB + 8} 0 {CB + 8}Q17 {CB + 8} 19 {CB}Q0 {CB + 4} -19 {CB}Z', '#3b3027', 1.1)
put('<g' + box('Candle wax', 3) + '>')
path(f'M-9 {CB + 2}V{CW + 2:.1f}Q0 {CW + 5:.1f} 9 {CW + 2:.1f}V{CB + 2}Q0 {CB + 5} -9 {CB + 2}Z', '#f1e3c6', 1.25)
put('</g>')
for k in range(14):
    x = 2.5 + k * .45
    path(f'M{x:.2f} {CW + 6:.1f}V{CB + 1}', width=.5)
for k in range(13):
    y = CB - k * (CB - CT) / 12
    if y < CW + 4:
        continue
    path(f'M-9 {y:.1f}Q0 {y + 2.6:.1f} 9 {y:.1f}', width=1.3 if k % 3 == 0 else .7)
# Melted crown, a run of wax, the wick and an engraved flame.
oval(0, f'{CW + 2:.1f}', 9, 2.6, '#dccaa6', ink, .8)
path(f'M-8 {CW + 3:.1f}Q-11 {CW + 9:.1f} -9 {CW + 20:.1f}Q-7 {CW + 23:.1f} -6.5 {CW + 18:.1f}L-6 {CW + 5:.1f}', '#f1e3c6', .8)
line(0, CW + 1, .6, CW - 6, 1.5)
path(f'M0 {CW - 3:.1f}C-7 {CW - 8:.1f} -6 {CW - 19:.1f} 1 {CW - 31:.1f}C6 {CW - 20:.1f} 7 {CW - 9:.1f} 0 {CW - 3:.1f}Z', '#f6ead0', 1.1)
path(f'M0 {CW - 7:.1f}C-3 {CW - 11:.1f} -2 {CW - 16:.1f} .8 {CW - 21:.1f}C2 {CW - 15:.1f} 3 {CW - 10:.1f} 0 {CW - 7:.1f}Z', '#b79a6d', .6)
put('</g>')
end()

# The Candle's own tag, keyed to the wax line.
lab = label(1580, 132, 266, 44, -.8, 23, tone='#ebdbbb', pin=(11, 22), clip='tr', deckle='b')
text(24, 30, 'Candle', 22, 'word', name='Candle')
text(256, 31, '0:53 / 2:00', 28, 'val', 'end', name='0:53 / 2:00')
close_label(lab)
line(CX - 10, CW + 3, 1846, 148, 3.4, bone)
line(CX - 10, CW + 3, 1846, 148, .9, '#241b13')
oval(CX - 10, f'{CW + 3:.1f}', 1.5, 1.5, '#241b13', 'none', 0)

# ==========================================================================
# Bottom right: Fig. II, the Rat-catcher's neck, and the Exterminator label.
# ==========================================================================
NX, NY = 1494, 864
lab = label(1667, 896, 230, 136, -.9, 31, tone='#e9d7b4', pin=(216, 13), clip='bl', deckle='r')
text(14, 28, 'Exterminator', 22, 'word', name='Exterminator')
text(13, 63, 'The Rat-catcher', 30, 'name', name='The Rat-catcher')
text(14, 101, 'Infection', 22, 'word sick', name='Infection')
text(217, 103, '23%', 34, 'val sick', 'end', name='23%')
sx0, sx1 = 14, 216
line(sx0, 117, sx1, 117, 1.3, '#241b13')
for i in range(21):
    x = sx0 + i * (sx1 - sx0) / 20
    line(x, 117, x, 117 + (7 if i % 5 == 0 else 3.5), 1.2, '#241b13')
put(f'<path d="M{sx0} 112H{sx0 + (sx1 - sx0) * .23:.1f}V117H{sx0}Z" fill="{sick}"' + box('Infection fill', 3) + '/>')
put(f'<rect x="{sx0 + (sx1 - sx0) * .23 + 2:.1f}" y="115" width="{(sx1 - sx0) * .77:.1f}" height="10" fill="none"' + box('Infection rule', 3) + '/>')
close_label(lab)

group(NX, NY)
put('<g filter="url(#cut)">')
path('M28 148Q43 133 57 125Q73 115 73 91Q62 96 53 91Q48 88 50 80L45 77 48 74 42 71 46 65 35 64Q31 62 40 52L46 41Q43 23 59 14Q80 2 102 11Q130 19 130 44Q131 59 121 72Q113 87 121 106Q126 119 141 128L151 143Q129 159 88 162Q48 161 28 148Z', '#c7b394', 1.65)
path('M47 36Q48 14 78 12Q111 7 125 32Q135 54 113 76L109 64Q117 48 110 43Q101 35 94 48Q94 39 84 36Q67 30 47 36Z', 'url(#hatch)', .85)
for d in ['M47 42Q54 38 62 43L49 45', 'M46 47Q54 50 59 45', 'M38 61Q43 59 46 62', 'M46 73Q53 70 58 72', 'M51 83Q58 84 63 80', 'M56 91Q81 92 97 68', 'M68 90Q84 88 96 73', 'M98 51Q97 37 107 42Q118 47 107 60Q102 68 99 61', 'M101 52Q104 44 108 48L103 57', 'M112 68Q102 93 86 130Q98 111 111 92', 'M117 88Q113 115 128 130', 'M75 99Q79 110 73 125L60 140', 'M35 147Q67 133 87 141Q109 129 137 131', 'M88 144L89 155']:
    path(d)
for i in range(15):
    path(f'M{63 + i * 2.85} {32 - i * .12}q7 -5 9 -13', width=.55)
for i in range(13):
    path(f'M{59 + i * 2} {57 + i * .82}q5 -2 8 -6', width=.55)
    path(f'M{71 + i * 1.3} {129 - i * 1.3}q5 -9 6 -17', width=.65)
    path(f'M{94 + i * 2.6} {152 - i * .46}q6 -3 9 -7', width=.55)
for i in range(7):
    path(f'M{46 + i} {53 + i * .6}l3 -4', width=.55)
oval(53, 45, .95, 1.3, ink)
for i in range(10):
    path(f'M{51 + i * 2} {84 + i * .47}q8 0 13 -7', width=.6)
    path(f'M{92 + i * 2.7} {138 - i * .6}q3 -4 5 -8', width=.6)
for x, y, rx, ry in [(87, 94, 10, 12), (94, 101, 6, 6), (81, 99, 5, 6)]:
    oval(x, y, rx, ry, '#8e3f33', red, .9)
    for k in range(3):
        path(f'M{x - rx + 2 + k * 2} {y + 1}q0 4 3 6', width=.7, stroke=red)
    path(f'M{x - 3} {y - 4}q1 -3 4 -3', width=1, stroke='#e1bb99')
put('</g>')
# The bubo's leader runs to the Infection entry on the label.
lx, ly = 1667 + 14 - NX - 6, 896 + 92 - NY + 3
path(f'M100 104L{lx} {ly}', width=3.6, stroke=bone)
path(f'M100 104L{lx} {ly}', width=1.2, stroke=sick)
oval(100, 104, 1.8, 1.8, sick, 'none', 0)
text(8, 196, 'Fig. II.  Bubo cervicalis', 16, 'fig', name='Fig. II', halo=True)
end()

# ==========================================================================
# Bottom left: three lancets, each laid above its own tag.
# ==========================================================================
ABIL = [  # name, state on the name line, control line, tag width, x, blade tilt
    ('Surge', 'Ready', 'Hold Left Mouse', 212, 20, -2.5),
    ('Raid', None, 'E  ·  40%', 130, 248, 1.5),
    ('Hide', None, 'E  ·  Ready', 150, 396, -1.5),
]
for k, (name, state, control, w, x, tilt) in enumerate(ABIL):
    lab = label(x, 990, w, 66, [-.8, 1.1, -.4][k], 41 + k, tone=['#e9d7b4', '#e6d3ae', '#ebdabb'][k],
                pin=(w - 10, 34), clip=['tr', 'bl', 'br'][k], deckle=['b', 't', 'l'][k])
    text(12, 28, name, 26, 'name', name=name)
    if state:
        text(w - 12, 27, state, 22, 'val ital', 'end', name=name + ' Ready')
    text(12, 56, control, 22, 'val', name=f'{name} control')
    close_label(lab)
    # Each instrument is a dark steel fleam with a bone handle, laid on the world.
    group(x + 4, 951, tilt, ' filter="url(#cut)"')
    put('<g' + box(name + ' blade', 3, True) + '>')
    path('M2 44Q0 41 5 39L43 34 57 37 142 29 126 41 57 44 46 48Z', '#2b231b', 1.25, '#e9d8b6')
    path('M3 42L45 36 53 39 44 45 4 46Z', '#c4af8e', .75)
    oval(43, 40, 1.7, 1.7, ink)
    path('M57 41L137 32 124 39Z', '#f1e2c4' if k != 1 else '#2b231b', .85, '#e9d8b6')
    if k == 1:
        # Raid is still being honed: 40% of its edge is back.
        path('M57 41L89 37 86 41Z', '#f1e2c4', .5, '#e9d8b6')
    put('</g>')
    end()

put('</svg></body></html>')
(root / 'design_5.html').write_text('\n'.join(svg), encoding='utf-8')
