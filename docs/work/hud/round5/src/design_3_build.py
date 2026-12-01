from pathlib import Path
from random import Random
from math import sin
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

ROOT = Path(__file__).resolve().parents[1]
K, P, R = '#15110e', '#f9edcf', '#ac281a'
out = []
def draw(d, fill=K, rim=0):
    out.append(f'<path d="{d}" fill="{fill}" stroke="{P if rim else "none"}" stroke-width="{2*rim}" stroke-linejoin="round" paint-order="stroke"/>')
def begin(x,y,name='',kind='gauge',extra=''):
    attrs = f'data-box="{name}" data-group="{kind}"' if name else ''
    out.append(f'<g transform="translate({x} {y})" {attrs} {extra}>')
def end():
    out.append('</g>')
def cuts(paths):
    for d in paths.split('|'):
        draw(d,P)
def lettering(x,y,value,size,name,kind='num',color=K):
    # Round 3's Palatino hand, with seeded rotation and baseline tremor.
    face = 'palabi' if value == '0:53' else 'palai'
    f = TTFont(f'C:/Windows/Fonts/{face}.ttf')
    glyphs = f.getGlyphSet()
    scale = size/f['head'].unitsPerEm
    cap = f['OS/2'].sCapHeight*scale
    begin(x,y,name,kind,f'data-cap="{cap:.1f}" aria-label="{value}"')
    hand = Random(value)
    advance = 0
    letters = []
    for c in value:
        g = glyphs[f.getBestCmap()[ord(c)]]
        pen = SVGPathPen(glyphs)
        g.draw(pen)
        letters.append((f'translate({advance:.2f} {hand.uniform(-.6,.6)+.45*sin(advance*.05):.2f}) rotate({hand.uniform(-2,2):.2f}) scale({scale} {-scale})',pen.getCommands()))
        advance += g.width*scale+.55
    for rim in (2.45,0):
        for tr,d in letters:
            out.append(f'<g transform="{tr}">')
            draw(d,color,rim/scale)
            end()
    end()
    f.close()

# A narrow-eyed catcher in a slouched cap with a bare, knotted neck.
out.append('<g transform="translate(854 29) scale(.3)">')
begin(0,0,'Rat-catcher')
draw('M8 43 Q2 41 7 36 L22 28 Q14 23 19 15 Q26 4 43 5 L63 2 Q83 -1 92 13 L98 25 L104 38 98 44 95 59 86 73 83 92 90 104 111 116 118 130 Q91 138 63 134 L24 126 36 112 53 101 56 89 46 81 Q34 85 25 80 L22 76 25 72 20 69 22 65 15 64 10 62 12 58 19 49 18 44 Z',K,7.2)
# The brim, lit face and lower jaw each take a single broad cut.
cuts('M14 37 Q43 20 85 26 L94 32 Q53 25 17 41 Z|M24 48 Q37 41 56 43 Q47 46 36 47 L29 50 38 49 35 52 30 53 29 51 17 58 27 57 29 60 Q40 59 51 52 L66 46 Q60 57 49 65 Q44 71 33 74 L27 73 34 68 25 68 23 65 31 62 18 62 21 59 13 59 Z|M28 76 Q43 81 59 64 Q50 81 37 80 Z')
cuts('M60 100 Q67 88 78 77 L70 97 Z|M38 119 L52 107 45 118 Z|M47 125 Q71 114 87 104 L90 108 66 120 Z|M76 128 L100 117 103 120 Z')
begin(0,0,'Bubo','redmark')
draw('M47 89 Q42 81 50 78 Q55 71 61 78 Q66 76 70 82 L69 89 Q65 94 59 91 Q54 96 49 89 Z','#97251a',3.4)
cuts('M49 84 Q49 79 55 79 L52 82 Z|M63 82 L66 81 67 84 Z')
end()
end()
end()

# A cut opening in the gauge shows how far Infection has travelled.
begin(894,51,'Infection track')
draw('M0 1 Q43 -1 98 0 Q148 0 174 2 Q138 4 100 4 L1 5 Z',K,2.1)
draw('M3 2 L158 1.8 Q126 3 3 3.5 Z',P)
end()
begin(894,51,'Infection 23 percent','redmark')
draw('M0 0 Q19 -1 40 0 L38 4 0 4 Z','#8f261b',2.4)
end()

# The flank is left clear so the eight ribs are visible at run scale.
begin(659,1013,'Lead Rat')
draw('M0 22 Q10 17 17 10 Q13 3 19 2 Q25 0 26 9 C38 7 52 -1 61 5 Q70 9 68 17 C77 16 83 28 94 18 Q89 30 79 24 Q72 20 66 20 L61 24 65 26 69 27 69 29 61 28 57 27 54 23 Q42 28 28 23 L24 28 17 29 13 30 15 28 12 28 15 26 21 26 22 22 Q11 25 1 24 Z',K,2.2)
cuts('M17 5 Q20 2 23 6 L21 9 Q21 6 17 5 Z|M9 18 Q12 15 15 15 Q14 18 11 19 Z|M2 22 L12 20 8 22 Z|M19 19 Q24 17 24 13 Q25 20 18 22 Z|M64 9 Q67 12 65 15 L63 18 Z|M27 12 Q43 6 55 6 Q62 6 62 12 L59 18 Q47 23 28 22 Z')
def rib(x,y,h):
    return f'M{x} {y} q4 3 3 {h*.48} q-1 {h*.38} -4 {h*.52} q3 {-h*.5} 1 {-h*.77} Z'
begin(0,0,'Six sound ribs')
for i in range(6):
    draw(rib(28+i*4.1,13-i*.73,8.5+i*.38))
end()
begin(0,0,'Two lost ribs','redmark')
for i in range(2):
    draw(rib(53+i*4.4,8-i*.3,11),R)
end()
end()
lettering(760,1038,'511',34,'Adults')
lettering(798,1012,'+4',26,'New Pups')

begin(835,1018,'Pestilence flea')
draw('M1 15 L0 21 -1 14 5 9 Q6 3 11 2 Q17 -1 18 4 L17 8 21 10 18 12 16 11 14 14 18 19 14 18 12 14 7 16 4 22 2 23 4 16 Z',K,2.2)
cuts('M7 10 Q9 4 14 4 L11 8 Z|M9 12 L15 7 13 11 Z')
end()
lettering(860,1038,'11',27,'Pestilence')

begin(908,1002,'Candle')
draw('M10 15 Q2 10 8 2 Q14 -5 13 -12 Q20 -2 18 5 Q18 10 12 14 L12 18 Q15 19 17 16 L18 26 Q24 21 24 27 Q24 31 19 32 L22 32 Q21 36 15 37 L15 40 20 42 3 42 9 39 9 37 Q2 36 0 32 L5 32 5 16 Z',K,2.3)
cuts('M12 9 Q9 6 14 0 Q16 4 12 9 Z|M7 18 Q12 20 16 18 L14 21 13 29 11 28 11 21 8 22 Z|M18 29 Q22 24 22 27 Q22 30 18 30 Z|M6 33 L16 33 12 35 Z')
end()
lettering(940,1041,'0:53',51,'Candle time')

# Three historical lancets, distinguishable by the point, cleaver and hook.
def lancet(x,name,blade,cut):
    begin(x,1013,name)
    draw(blade,K,2.1)
    if name=='Raid':
        out.append(f'<clipPath id="raid-steel"><path d="{blade}"/></clipPath>')
        out.append('<g clip-path="url(#raid-steel)">')
        draw('M20.6 -3 H43 V21 H20.6 Z',P)
        draw('M20.6 11 L37 3 32 6 20.6 13 Z M26 6 L27 5 25 9 Z M30 5 L31 4 29 8 Z')
        end()
    draw('M0 23 Q-1 20 2 18 L13 12 16 14 14 18 4 25 Q2 26 0 23 Z',K,1.6)
    cuts('M2 21 L12 15 9 18 Z|M12.5 15 l1.6 -1 1 1 -1.6 1.2 Z|'+cut)
    end()
lancet(1053,'Surge','M10 16 Q21 6 36 2 L25 13 13 19 Z','M16 14 L30 6 24 11 Z')
lancet(1099,'Raid','M9 16 L19 5 38 1 33 12 14 19 Z','M12 15 L17 10 16 13 Z')
lancet(1145,'Hide','M10 16 Q26 13 36 1 Q35 14 23 18 Q16 20 11 19 Z','M18 16 Q28 13 32 9 Q27 16 18 17 Z')

# A half-open eye is the second lid position. Its lashes count Outcry.
begin(1197,1018,'Wary eye')
draw('M0 10 Q12 3 25 3 Q42 1 54 8 L59 9 Q53 9 44 14 Q25 23 0 10 Z',K,2.1)
cuts('M4 10 Q14 6 24 6 Q21 11 26 14 Q33 16 36 10 L36 6 Q45 5 53 9 Q32 20 12 13 Z|M28 6 L31 6 28 8 Z')
end()
# Nine pen cuts extend the upper lid. The last three are short pin marks.
begin(1199,1018,'Outcry nine of twelve')
for i in range(12):
    x=i*4.25+(i//4)*3
    y=8.4-5.7*(1-((i-5.5)/5.5)**2)
    height=7.8 if i<9 else 2.4
    draw(f'M{x:.1f} {y:.2f} l-1.6 {-height:.2f} 1.1 -0.5 2.3 {height:.2f} Z',K,1.35)
end()

svg='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">' + ''.join(out)+'</svg>'
html='<!doctype html><html lang="en"><head><meta charset="utf-8"><title>The foot line</title><style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style></head><body><div id="stress"></div>'+svg+'</body></html>'
(ROOT/'design_3.html').write_text(html,encoding='utf-8')
