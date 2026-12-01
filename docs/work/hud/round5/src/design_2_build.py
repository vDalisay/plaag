"""Build the corner specimen. Coordinates are native pixels in the 1920x1080 frame."""
from pathlib import Path
from random import Random
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

ROOT = Path(__file__).resolve().parents[1]
INK, BONE, RED, SHADE = '#201710', '#f8ebce', '#a42e24', '#c5ab80'
out = []
def group(x, y, name=None, kind='gauge', extra=''):
    box = f'data-box="{name}" data-group="{kind}"' if name else ''
    out.append(f'<g transform="translate({x} {y})" {box} {extra}>')
def end():
    out.append('</g>')
def cut(d, ink=INK, rim=0):
    # Draw the silhouette twice so the ground follows its edge on all renderers.
    if rim:
        out.append(f'<path d="{d}" fill="{BONE}" stroke="{BONE}" stroke-width="{2*rim}" stroke-linejoin="round"/>')
    out.append(f'<path d="{d}" fill="{ink}"/>')
def line(d, width=1, color=INK):
    out.append(f'<path d="{d}" stroke="{color}" stroke-width="{width}" fill="none" stroke-linecap="round" stroke-linejoin="round"/>')

def numeral(x,y,value,size,name,face='palabi'):
    with TTFont(f'C:/Windows/Fonts/{face}.ttf') as f:
        glyphs = f.getGlyphSet()
        s = size / f['head'].unitsPerEm
        group(x,y,name,'num',f'data-cap="{s*f["OS/2"].sCapHeight:.1f}" aria-label="{value}"')
        hand = Random(value)
        pos, chars = 0, []
        for c in value:
            g = glyphs[f.getBestCmap()[ord(c)]]
            p = SVGPathPen(glyphs)
            g.draw(p)
            chars.append((p.getCommands(),f'translate({pos:.2f} {hand.uniform(-.45,.45):.2f}) rotate({hand.uniform(-1.5,1.5):.2f}) scale({s} {-s})'))
            pos += g.width*s + .3
        for rim in (2.35,0):
            for d,t in chars:
                out.append(f'<g transform="{t}">')
                cut(d,INK,rim/s)
                end()
        end()

def specimen():
    # Lateral dissection. The remaining ribs stand in a single pale opening.
    group(0,0,'Opened Lead Rat')
    out.append('<g transform="translate(22 0) scale(.77 1)">')
    cut('M87 13Q105 6 118 18C128 26 141 26 145 15Q147 12 147 9Q149 19 141 25Q130 31 116 22Q102 12 90 18Z',SHADE,2.1)
    line('M93 13Q108 10 118 19T139 25Q146 22 147 15',1.2)
    end()
    cut('M8 22L17 17Q21 13 27 12Q23 3 28 1Q36 -1 36 10L45 8Q62 0 81 4Q100 6 102 17Q104 23 98 27L105 33 112 34 114 37 108 36 111 39 105 36 106 39 100 35 89 29Q72 31 54 28L44 28 38 33 32 33 25 36 28 32 22 34 25 31 22 31 28 29 34 29 36 25Q23 29 15 26L7 25 3 23Z',INK,2.3)
    cut('M27 4Q33 1 34 9L31 13Q33 6 29 5L30 10ZM11 23Q17 20 24 20Q20 23 12 24ZM19 17Q22 14 25 16L22 18ZM86 9Q98 10 99 18Q95 13 91 13Z',BONE)
    line('M14 24L3 29M16 23L2 20',2.6,BONE)
    line('M14 24L3 29M16 23L2 20',.9)
    cut('M34 16Q40 9 59 7Q76 4 86 8Q92 12 88 20Q83 27 66 27Q44 29 35 23Q32 21 34 16Z',BONE)
    # Cuts at the shoulder and haunch keep the specimen legible in profile.
    cut('M25 19L31 15 28 19ZM23 22L31 18 28 21ZM91 12Q96 14 95 18L92 15ZM91 18L94 21 91 23ZM94 26L98 24 96 27Z',BONE)
    group(0,0,'Six intact ribs')
    for i,(x,y,h) in enumerate([(36,15,7),(41,12,12),(47,10,15),(53,9,16),(59,8,17),(65,8,16)]):
        cut(f'M{x} {y}q5 1 5 {h*.48}q0 {h*.39} -4 {h*.52}q2 {-h*.47} .6 {-h*.65}Z')
    end()
    group(0,0,'Two lost ribs','redmark')
    for x,y,h in [(73,8,14),(80,9,11)]:
        cut(f'M{x} {y}q6 0 5 5l-2 2 -1 -4Z M{x+3} {y+h-6}l2 -1q0 5 -4 7Z',RED)
    end()
    line('M26 24l5 -3m-2 4 3 -2M86 10l3 2m-2 .2 3 2m-2 .5 2 2M91 28l5 4m-2 -4 5 4M45 6l4 -2m0 1 4 -2',.7,BONE)
    line('M41 8Q57 3 71 4M49 29Q61 31 74 28M88 25Q94 24 97 20',.8,BONE)
    end()

def candle():
    group(136,0,'Candle')
    cut('M4 35Q6 35 7 32L7 14Q9 12 12 14Q15 16 19 13L20 34 25 33Q24 38 16 39L15 41 21 43 2 43 8 40 7 38Q2 38 0 34Z',INK,2.3)
    cut('M9 16Q11 19 13 16L12 25 10 26 10 20ZM16 19L17 18 18 31 16 33Z',BONE)
    cut('M12 14Q4 10 10 2Q14 -4 14 -8Q20 2 17 8L14 12 14 15Z',INK,2.2)
    cut('M12 9Q10 7 14 1Q15 6 12 9Z',BONE)
    end()

def warning():
    group(136,53,'Wary half-open eye')
    cut('M0 5Q9 -5 19 4Q12 14 0 5Z',INK,2)
    cut('M3 5Q10 1 16 4Q10 10 3 5Z',BONE)
    cut('M8 4L12 3Q13 8 9 8Z')
    end()
    group(162,53,'Outcry nine of twelve')
    for i in range(12):
        x=i*4.4+i//4*3
        cut(f'M{x} 9l2 -9 1.7 -.5 -1.5 9Z' if i<9 else f'M{x} 9l1 -3 1.8 -.4 -.9 3.4Z',INK,1.7)
    end()

def lancets():
    profiles = ['L21 2 17 8 10 10Z','L23 -2 22 4 16 9 10 10Z','Q17 6 20 1Q22 9 14 10L10 10Z']
    for i,name in enumerate(('Surge ready','Raid recharging','Hide ready')):
        group(136+29*i,78,name)
        cut('M0 11Q-1 9 1 8L8 6 10 7 10 9 8 11 2 13Z',INK,2)
        cut('M10 7'+profiles[i],INK,1.6)
        cut('M4 8L10 6 11 8 9 10 3 12Z')
        cut('M7.5 8.2l1.2 -.3 .5 1 -1.3 .6Z',BONE)
        line('M2 10L7 8.5',.9,BONE)
        if i==1:
            cut('M15.2 4.2L22.1 -1 21.3 3.9 16.3 8.1 15.2 8.5Z',BONE)
        end()

def accounts():
    group(4,74,'Pestilence flea')
    cut('M2 13L0 18 0 13 4 9Q6 0 12 2Q16 3 14 8L18 9 16 11 13 10 11 12 14 15 12 15 9 13 5 14 3 20 2 19 3 14Z',INK,2)
    cut('M6 9Q8 4 11 4L9 8Z',BONE)
    end()
    numeral(25,92,'11',25,'Pestilence')
    group(68,75,'Bone')
    cut('M0 12Q0 8 4 9L6 10 13 4Q11 0 15 0Q18 0 18 3Q22 2 21 6Q20 9 16 7L8 13Q9 18 5 18Q2 18 3 15Q-1 16 0 12Z',INK,2)
    line('M7 11L13 6',.8,BONE)
    end()
    numeral(93,92,'13',25,'Bones')

def boss():
    group(883,25,'Rat-catcher')
    cut('M1 12L5 9Q3 4 8 2L17 0Q24 -1 26 6L28 11 25 14 24 19 21 23 22 27 28 31Q21 34 7 31L12 26 13 23 8 23 6 21 7 19 4 19 5 16 1 16 3 13Z',INK,2.2)
    cut('M3 11Q12 4 25 8L26 9Q15 7 3 13ZM7 14L16 11 11 15 8 16 7 18 5 17ZM8 20Q13 21 17 16Q14 23 9 22ZM18 26L26 30 14 31Z',BONE)
    group(12,21,'Neck bubo','redmark')
    cut('M0 2Q0 -1 3 0Q7 -1 7 3Q6 6 2 5Q0 5 0 2Z',RED,1.2)
    end()
    end()
    group(917,40,'Infection scale')
    cut('M0 0L119 0 124 1 118 3.3 1 4Z',INK,2.1)
    cut('M2 .8L119 .8 116 2.7 2 3.3Z',BONE)
    end()
    group(917,40,'Infection at 23 percent','redmark')
    cut('M0 -.2L28.5 -.2 28.5 3.8 1 4Z',RED,1.1)
    end()

group(37,949)
specimen()
candle()
numeral(165,35,'0:53',45,'Candle time')
numeral(8,62,'511',30,'Colony')
numeral(61,59,'+4',25,'Pups','palai')
warning()
lancets()
accounts()
end()
boss()
svg = '<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="The Plate in the corner">' + ''.join(out) + '</svg>'
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Plaag | The Plate in the corner</title><style>
html,body{margin:0;width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}
</style></head><body><div id="stress"></div>""" + svg + '</body></html>'
(ROOT / 'design_2.html').write_text(html,encoding='utf-8')


