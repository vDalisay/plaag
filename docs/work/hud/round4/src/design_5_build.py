"""Build the three woodblock vignettes as inline SVG."""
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
    f = TTFont('C:/Windows/Fonts/palabi.ttf')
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
    for rim in (2.6,0):
        for tr,d in letters:
            out.append(f'<g transform="{tr}">')
            draw(d,color,rim/scale)
            end()
    end()
    f.close()

begin(24,18,'Lead rat')
# A running profile. The taper of the naked tail continues the line of the spine.
draw('M166 29 C190 24 207 43 226 49 C252 59 278 53 290 34 C281 57 252 63 226 54 C204 48 183 32 166 38 Z',K,2)
# Three whiskers fan clear of the muzzle.
for whisker in ['M26 56 Q16 47 6 45 Q15 46 28 54 Z','M24 58 Q11 54 -3 56 Q10 52 26 56 Z','M25 60 Q13 61 4 66 Q12 59 25 58 Z']:
    draw(whisker,K,1.3)
# The far hind paw is drawn up under the belly in mid-stride.
draw('M151 44 Q147 53 141 58 L130 58 124 61 128 57 120 59 124 55 132 53 138 52 141 42 Z',K,1.8)
draw('M16 57 Q31 48 43 37 Q49 30 55 31 C49 18 54 8 64 10 C75 12 74 22 70 28 Q88 25 106 18 C131 7 157 6 172 17 Q184 27 180 39 L170 52 180 63 194 65 201 70 192 68 198 73 188 70 191 75 182 69 175 69 157 56 151 52 Q134 44 117 50 Q98 58 79 56 L73 65 63 68 55 67 48 70 52 66 44 68 49 64 42 65 49 61 60 62 66 58 67 54 Q54 55 47 57 Q34 64 18 62 L14 60 Z',K,2.7)
# Cheek, eye, ear bowl and folded haunch are single scoops of the block.
cuts('M57 15 C65 9 73 17 66 25 L60 28 Q64 18 57 15 Z|M40 43 Q45 37 51 39 Q49 46 42 46 Z|M24 57 Q36 55 45 50 Q39 57 24 59 Z|M146 17 Q163 13 171 23 Q154 21 149 40 Q148 24 157 20 Z|M158 50 Q168 49 174 36 Q172 49 164 54 Z')
draw('M44 41 q4 -2 4 1 l-3 2 Z')
# Incised borders enclose the black bed, leaving space around each white rib.
cuts('M77 34 Q101 22 140 17 Q116 23 98 28 Z|M80 49 Q99 55 135 41 Q105 58 80 49 Z')
begin(0,0,'Six intact ribs')
for x,y,h in [(80,35,12),(88,32,17),(96,29,20),(104,27,21),(112,25,21),(120,23,21)]:
    draw(f'M{x} {y} q8 3 6 {h*.52} q-1 {h*.35} -6 {h*.48} q5 {-h*.55} 0 {-h*.78} l-2 -2 Z',P)
end()
begin(0,0,'Two lost ribs','redmark')
for x,y in [(130,23),(139,22)]:
    draw(f'M{x} {y} l4 1 2 5 -4 7 -3 2 2 -9 -2 -3 Z',R,1.25)
end()
end()

lettering(39,124,'511',38,'Colony')
lettering(107,122,'+4',27,'Pups')
begin(161,99,'Pestilence flea')
draw('M3 16 L0 21 1 13 7 9 Q9 -2 16 1 L19 5 18 10 24 11 20 14 18 12 16 16 20 20 16 19 13 16 7 18 4 25 2 25 4 17 Z',K,2.5)
cuts('M8 11 Q9 5 14 4 L11 9 Z|M9 14 L15 8 13 12 Z')
end()
lettering(189,122,'11',27,'Pestilence')
begin(230,99,'Bone')
draw('M2 14 Q0 9 5 9 L8 11 17 4 Q16 -2 20 0 L23 3 Q28 2 27 7 Q26 11 21 9 L11 17 Q12 23 7 22 L4 19 Q-3 21 0 15 Z',K,2.5)
end()
lettering(264,122,'13',27,'Bones')

# Three small folding lancets. Only the Raid blade still has uninked steel.
for x,blade,key in [(32,'Surge','LMB'),(134,'Raid','E'),(236,'Hide','E')]:
    begin(x,144,blade+' lancet')
    profiles = {
        'Surge': 'L92 -2 70 13 39 15',
        'Raid': 'L83 -4 85 -1 76 12 39 17',
        'Hide': 'Q68 10 82 -5 Q78 12 66 16 Q55 18 39 15',
    }
    draw('M1 14 Q2 9 9 9 L32 5 40 7 '+profiles[blade]+' L34 19 6 20 Q0 19 1 14 Z',K,2.5)
    cuts('M6 13 L29 8 22 12 Z|M6 16 L19 14 9 17 Z|M31 12 l3 -2 2 2 -3 3 Z')
    if blade=='Raid':
        draw('M58 4 L82 -2 75 10 58 13 Z',P)
        draw('M64 3 l2 -0.5 -4 10 -2 .5 Z M71 1 l2 -.5 -4 11 -2 .5 Z M78 0 l2 -.5 -4 9 -2 1 Z')
        begin(0,0,'Raid 40 percent notch','redmark')
        draw('M54 -3 L62 -4 58 10 Z',R,1.5)
        end()
    elif blade=='Hide':
        cuts('M42 13 Q65 15 78 4 Q71 15 58 15 Z|M9 17 L15 12 13 16 Z')
    else:
        draw('M42 12 L79 4 65 10 Z',P)
    end()
    lettering(x+(4 if key=='LMB' else 35),187,'Hold LMB' if key=='LMB' else key,19,blade+' binding','gauge')

# Candle in a notched iron timekeeper. Four quarters of half a minute.
begin(855,17,'Graduated candlestick')
draw('M0 5 L13 5 13 8 7 8 7 92 16 94 18 54 Q23 58 28 54 L37 54 38 92 48 90 Q44 101 32 102 L32 107 40 111 10 111 20 106 21 102 Q6 102 2 96 Z',K,2.6)
for i in range(1,8):
    y=6+i*11
    draw(f'M4 {y} h{9 if i%2==0 else 6} v2 H4Z',K,1.8)
draw('M20 61 Q23 65 26 59 Q29 67 26 76 L25 64 22 70 Z M32 58 L34 58 34 87 31 91 Z',P)
end()
begin(855,17,'Flame','redmark')
draw('M28 52 Q15 46 24 33 L32 18 Q31 29 35 36 Q39 45 28 52 Z',R,2.3)
draw('M28 47 Q25 44 29 36 L31 42 Z',P)
end()
lettering(915,60,'0:53',48,'Candle time')
begin(918,74,'Outcry bell')
draw('M3 21 L6 18 Q5 8 12 6 Q11 0 15 1 L17 5 Q26 7 26 18 L30 22 1 25 Z M12 25 L21 24 Q18 32 12 25 Z',K,2.4)
cuts('M9 17 Q9 10 14 8 L12 14 Z|M6 21 L24 18 20 21 Z')
end()
for i in range(12):
    x=955+i*6+(i//4)*4
    begin(x,78,f'Outcry {i+1}','redmark' if i==8 else 'gauge')
    draw('M0 18 L1 3 4 0 4 15 2 19 Z' if i<9 else 'M0 18 L1 10 5 9 4 17 Z', R if i==8 else K,2.7)
    end()
lettering(951,123,'Wary',28,'Vigilance','redtext',R)

# A narrow-eyed catcher in a slouched cap with a bare, knotted neck.
begin(1787,17,'Rat-catcher bust')
draw('M8 43 Q2 41 7 36 L22 28 Q14 23 19 15 Q26 4 43 5 L63 2 Q83 -1 92 13 L98 25 L104 38 98 44 95 59 86 73 83 92 90 104 111 116 118 130 Q91 138 63 134 L24 126 36 112 53 101 56 89 46 81 Q34 85 25 80 L22 76 25 72 20 69 22 65 15 64 10 62 12 58 19 49 18 44 Z',K,2.8)
# The brim, lit face and lower jaw each take a single broad cut.
cuts('M14 37 Q43 20 85 26 L94 32 Q53 25 17 41 Z|M24 48 Q37 41 56 43 Q47 46 36 47 L29 50 38 49 35 52 30 53 29 51 17 58 27 57 29 60 Q40 59 51 52 L66 46 Q60 57 49 65 Q44 71 33 74 L27 73 34 68 25 68 23 65 31 62 18 62 21 59 13 59 Z|M28 76 Q43 81 59 64 Q50 81 37 80 Z')
cuts('M60 100 Q67 88 78 77 L70 97 Z|M38 119 L52 107 45 118 Z|M47 125 Q71 114 87 104 L90 108 66 120 Z|M76 128 L100 117 103 120 Z')
begin(0,0,'Bubo','redmark')
draw('M49 89 Q44 81 50 78 Q55 71 61 78 Q66 76 70 82 L69 89 Q65 94 59 91 Q54 96 49 89 Z',R,2.2)
cuts('M49 84 Q49 79 55 79 L52 82 Z|M63 82 L66 81 67 84 Z')
end()
end()
lettering(1701,114,'23%',45,'Infection')

svg='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">' + ''.join(out)+'</svg>'
html='<!doctype html><html lang="en"><head><meta charset="utf-8"><title>The Cutter\'s Proof</title><style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style></head><body><div id="stress"></div>'+svg+'</body></html>'
(ROOT/'design_5.html').write_text(html,encoding='utf-8')
