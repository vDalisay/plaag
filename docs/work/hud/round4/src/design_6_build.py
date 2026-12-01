"""Build the Quill Sketch overlay in native 1920 x 1080 coordinates."""
from pathlib import Path
from random import Random
from math import sin
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

root = Path(__file__).resolve().parents[1]
ink, red, rim = '#201917', '#ad291a', '#fff1cc'
parts = []

def study(name, x, y, lines, solids=(), color=ink, kind='gauge', width=2):
    parts.append(f'<g transform="translate({x} {y})" aria-label="{name}" data-box="{name}" data-group="{kind}" stroke-linecap="round" stroke-linejoin="round">')
    for edge in (True, False):
        c = rim if edge else color
        for d in lines:
            parts.append(f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{width + 4 if edge else width}"/>')
        for d in solids:
            parts.append(f'<path d="{d}" fill="{c}" stroke="{c}" stroke-width="{4.4 if edge else .45}"/>')
    parts.append('</g>')

def letter(name, x, y, value, size, face='palai', color=ink, kind='num'):
    font = TTFont('C:/Windows/Fonts/'+face+'.ttf')
    glyphs = font.getGlyphSet()
    scale = size/font['head'].unitsPerEm
    hand = Random(value)
    cap = font['OS/2'].sCapHeight * scale
    parts.append(f'<g aria-label="{name}" data-box="{name}" data-group="{kind}" data-cap="{cap:.1f}">')
    marks = []
    for ch in value:
        glyph = glyphs[font.getBestCmap()[ord(ch)]]
        pen = SVGPathPen(glyphs)
        glyph.draw(pen)
        tr = f'translate({x:.2f} {y + sin(x*.08)*.6:.2f}) rotate({hand.uniform(-3,3):.2f}) scale({scale} {-scale})'
        marks.append((tr, pen.getCommands()))
        x += glyph.width*scale+.55
    for edge in (True,False):
        c = rim if edge else color
        for tr,d in marks:
            parts.append(f'<path transform="{tr}" d="{d}" fill="{c}" stroke="{c}" stroke-linejoin="round" stroke-width="{(4.5 if edge else .25)/scale:.2f}"/>')
    parts.append('</g>')

# The tail, haunch, spine and muzzle belong to one continuous gesture.
parts.append('<g transform="translate(-5 -3) scale(1.16 1.06)">')
parts.append('<g transform="translate(-8 0) scale(1.09 1)">')
study('Lead rat', 32,26,[
'M156 33 C134 20 102 17 74 24 C50 29 44 45 52 54 C61 65 34 71 14 67 Q-4 63 3 55 Q8 49 23 50',
'M54 53 Q75 65 108 56 L132 51 M64 53 Q74 46 71 41 M75 57 l-10 8 18 -3',
'M149 44 Q154 48 160 55 l12 1 M152 44 Q165 49 179 41 L197 34 Q187 28 178 23 L168 17',
'M161 27 C143 24 142 6 150 7 Q160 7 162 19 M160 14 q4 -17 11 -9 q4 5 -1 13',
'M187 35 l16 2 M184 38 l15 5'],[
'M175 27 q1 -6 6 -4 q2 5 -6 4Z','M194 32 l6 0 -3 4Z'])
parts.append('</g>')
rib = 'M0 0 Q16 6 6 23 Q3 25 4 21 Q8 11 0 2Z'
for i in range(8):
    lost = i >= 6
    study(f'{"Lost socket" if lost else "Rib"} {i+1}', 101+13*i, 54,
          [rib] if lost else [], [] if lost else [rib],
          color=red if lost else ink, kind='redmark' if lost else 'gauge', width=1.3)
parts.append('</g>')
letter('Adults',82,124,'511',38)
letter('Pups',147,123,'+4',28)
study('Pestilence flea',43,140,['M4 13 Q-1 6 5 3 Q12 -2 16 4 Q19 10 12 13Z','M8 11 l-4 8 -6 0 M13 9 l2 6 6 2 M15 4 l5 -4'],['M4 9 Q4 2 12 2 L7 10Z'])
letter('Pestilence',70,157,'11',28,'palabi')
study('Bone',114,140,['M2 9 q-6 -5 -3 -8 q3 -4 6 1 l12 7 q4 -4 7 0 q2 4 -3 5 q2 6 -3 6 q-4 0 -4 -6 L4 7Z'])
letter('Bones',146,157,'13',28,'palabi')

# Small dry ticks keep the original two-minute length visible above the flame.
study('Candle graduations',1850,30,[
    f'M0 {i*9} h{34 if i in (0,8) else 9 if i%2==0 else 5}' for i in range(9)])
# The top of the wax sits 53/120 of the 72 px scale above its foot.
wax_height = 72 * 53 / 120
study('Candle',1865,102-wax_height,[
    f'M-1 0 q8 3 17 0 l-1 {wax_height} q-7 2 -16 0Z',
    'M2 3 q0 12 4 9 l1 -7 M7 0 l1 -6'])
study('Candle flame',1865,102-wax_height-5,[],[
    'M8 0 C2 -3 5 -9 11 -18 Q9 -12 12 -7 Q14 -2 8 0Z'],color=red,kind='redmark')
letter('Candle time',1751,100,'0:53',41)
# Four sets of three rising scratches; the last set is still empty.
for i in range(12):
    x=1744+10*i+4*(i//3)
    study(f'Outcry {i+1}',x,121,[],['M0 16 Q1 9 4 -1 L7 -2 Q6 5 3 15Z' if i<9 else 'M0 16 l2 -7 4 -1 -2 8Z'],color=red if i==8 else ink,kind='redmark' if i==8 else 'gauge')
study('Wary half-open eye',1825,152,['M0 6 Q12 0 31 5 Q17 13 0 6','M1 1 Q13 -5 26 -1'],['M13 4 Q16 3 19 4 Q20 9 15 8Z'])
for i in range(4):
    active = i == 1
    mark = 'M-2 3 l1 -7 4 -1 -1 8Z' if not active else 'M0 -5 l3 5 -3 4 -3 -4Z'
    study(f'Vigilance step {i+1}',1827+9*i,170,
          [], [mark],
          color=red if active else ink, kind='redmark' if active else 'gauge', width=1.35)

# Three tools, individually profiled: hooked, serrated, and narrow stiletto.
for i,(name,tip,key) in enumerate([
    ('Surge','M30 2 Q50 0 68 -11 Q63 2 30 7Z','LMB'),
    ('Raid','M30 2 L67 -8 L59 0 l-3 -1 -4 4 -3 -1 -5 3 -14 2Z','E'),
    ('Hide','M30 2 Q49 -4 73 -4 L31 6Z','E')]):
    x,y=34+i*6,198+i*36
    study(name+' lancet',x,y,['M0 11 Q9 5 27 3 L29 7 Q13 11 1 14Z','M26 0 l6 10'], [tip] if i!=1 else [])
    if i == 1:
        study('Raid blade',x,y,[tip],width=1.3)
        study('Raid recovery',x,y,[],['M30 2 L44.8 -2 L44 5 L30 7Z'])
    letter(name+' key',x+(129 if i==0 else 85),y+10,key,22,'palabi',kind='gauge')
    if i == 0:
        letter('Hold',x+85,y+10,'hold',21,'palai',kind='gauge')

study('Rat-catcher profile',1774,183,[
'M23 46 Q17 37 21 26 Q23 10 40 6 C60 -3 78 7 83 21 Q87 35 76 48 L71 66 Q72 77 92 85',
'M21 39 L16 48 L9 57 Q9 60 17 60 L15 65 L20 66 L16 69 Q18 78 35 73 Q47 71 52 59',
'M35 74 Q33 83 20 91 L4 103 M24 94 Q44 97 66 77 M51 77 l-6 12 M68 55 Q60 72 56 76',
'M17 35 Q29 29 42 32 M39 49 Q35 57 29 59 M26 69 l6 -2 M22 29 Q47 18 79 25 M55 11 Q70 9 78 19',
'M61 40 Q67 31 71 38 Q73 45 64 50 M64 44 q4 -6 5 -4'],
['M18 45 q8 -7 16 -4 q-6 1 -10 6Z','M19 54 l3 2 -5 0Z'])
study('Bubo',1827,252,['M-5 4 Q-10 -3 -4 -8 Q2 -13 8 -6 Q15 2 8 8'],['M-4 5 Q-8 0 -3 -5 Q3 -10 7 -3 Q13 5 6 8 Q0 12 -4 5Z'],color=red,kind='redmark')
letter('Infection',1831,293,'23%',34,color=red,kind='redtext')

svg='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">'+''.join(parts)+'</svg>'
(root/'design_6.html').write_text('<!doctype html><html lang="en"><meta charset="utf-8"><title>Quill Sketch</title><style>body{margin:0;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{width:1920px;height:1080px;background:url(../frame_nohud.png)}#stress:target{transform:scaleY(-1)}</style><body><div id="stress"></div>'+svg+'</body></html>',encoding='utf-8')

