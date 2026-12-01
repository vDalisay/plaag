from pathlib import Path
import math

root = Path(__file__).resolve().parents[1]
svg = []
put = svg.append
ink = '#30271f'
bone = '#dfcba9'
red = '#78352d'

def path(d, fill='none', width=1, stroke=ink):
    put(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>')

def text(x,y,value,size=20,style='',anchor='start'):
    ground = '#3a3027' if 'white' in style else '#d3bd9b'
    put(f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" class="{style}" stroke="{ground}" stroke-width="2.6" stroke-linejoin="round">{value}</text>')
    put(f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" class="{style}">{value}</text>')

def line(x,y,u,v,width=.8,color=ink):
    path(f'M{x} {y}L{u} {v}',width=width,stroke=color)

def oval(x,y,rx,ry,fill,stroke=ink,width=1):
    put(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')

def group(x,y):
    put(f'<g transform="translate({x} {y})">')

def end():
    put('</g>')

put('''<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag — The Anatomist’s Plate</title><style>body{margin:0;width:1920px;height:1080px;overflow:hidden;background:url(../frame_nohud.png) no-repeat 0 0}svg{display:block}text{font-family:Constantia,Georgia,serif;fill:#30271f}.cap{font-family:Constantia,Georgia,serif}.italic{font-style:italic}.major{font-family:"Sitka Display",Georgia}.sick{fill:#672820}.white{fill:#f1ddba}</style><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs><pattern id="hatch" width="3.3" height="3.3" patternUnits="userSpaceOnUse" patternTransform="rotate(32)"><path d="M0 0V3.3" stroke="#483b2d" stroke-width="1"/></pattern></defs>''')
group(27,22)
text(13,27,'Lead Rat',31,'major')
text(280,27,'6 / 8',28,'major','end')
line(14,36,279,36)
# The ventral preparation. Near and far limbs share a line of dissection.
group(9,65)
path('M215 44C238 42 239 70 257 71C273 72 277 53 268 49C281 52 276 77 255 76C235 75 235 53 214 51Z','#bba98b',1.1)
for j in range(10):
    t=j/10
    path(f'M{222+29*t} {46+23*t}q-1 1 -2 4',width=.65)
for side in (1,-1):
    put(f'<g transform="translate(0 48) scale(1 {side})">')
    # Hind thigh, flexed hock and the spread digits of each paw.
    for d in ['M173 14C184 19 183 32 197 38L213 45 221 43 215 47 222 47 228 45 222 50 213 49 220 53 211 50 201 46Q189 44 185 40L165 29Z',
              'M77 14Q67 17 64 25L54 33 46 32 40 34 47 35 40 37 48 36 42 40 51 36 49 40 59 36Q68 29 73 27L86 23Z']:
        path(d,'#beab90',1.05)
    for j in range(5):
        path(f'M{175+j*1.6} {24+j*.7}q4 9 14 15',width=.55)
        path(f'M{64+j*2} {25+j*.2}l-9 8',width=.55)
    end()
body='M9 49Q13 45 22 42C29 40 38 32 46 32C54 32 62 37 68 35C88 22 111 18 143 19C183 17 209 25 218 39Q225 48 217 58C205 79 174 79 145 77Q93 78 67 60C55 59 45 65 34 60L17 54Q12 54 9 49Z'
path(body,'#cab698',1.25)
put(f'<defs><clipPath id="hide"><path d="{body}"/></clipPath></defs><g clip-path="url(#hide)">')
for s in (1,-1):
    for j in range(5):
        path(f'M60 {48+s*(9+j*2)}C90 {48+s*(30+j*2)} 125 {48+s*(25+j*2)} 163 {48+s*(24+j*2)}S209 {48+s*(13+j*2)} 222 {48+s*j*2}',width=.62)
end()
for s in (1,-1):
    put(f'<g transform="translate(0 48) scale(1 {s})">')
    path('M39 12C38 20 47 24 53 19Q55 15 50 11L48 15Q43 17 39 12Z','#ac9477',.9)
    path('M40 15Q43 21 49 18M31 9q3 3 6 2M29 9l4 2')
    for j in range(7):
        path(f'M{26+j*2.7} {4+j*.65}q6 4 11 2',width=.6)
    for j in range(4):
        path(f'M{20+j} {3+j}Q{13+j} {7+j*2} {4+j*2} {10+j*3}',width=.48)
    # Short burin cuts turn from the jaw around the throat.
    for j in range(12):
        path(f'M{35+j*2.7} {4+j*.26}q5 1 8 -1.6',width=.48)
    path('M17 3Q22 2 28 4M43 10Q50 11 54 8M52 11Q60 10 65 6',width=.65)
    # Retracted skin and fascia fan out from the margin of the cut.
    for x,w in [(72,62),(135,65)]:
        path(f'M{x} 8q17 3 {w} 4q-12 8 -17 22q-5 -3 -12 -3T{x} 8Z','#ceb698',1)
        for j in range(1,11):
            a=x+j*(w-5)/11
            path(f'M{a:.2f} {11+2*math.sin(j/11*math.pi):.2f}Q{a+5} 20 {x+w-17+(j-6)*1.5} {30-abs(j-6)*.6}',width=.53)
        path(f'M{x+3} 11Q{x+12} 25 {x+w-19} 34l-2 -3Q{x+17} 23 {x+3} 11Z','#927961',.64)
        u=x+w-18
        path(f'M{u-3} 25l5 13',width=1.35)
        oval(u+2,38,2.1,2.1,ink)
        oval(u+1.5,37.4,.65,.65,bone,'none')
    end()
path('M12 48Q15 45 19 47L16 50Z',ink,.65)
path('M19 48Q25 47 31 46L35 48 31 50Q26 51 19 49Z','#77634f',.75)
path('M23 47l3 -.5 .5 2 -3 .4Z',bone,.4)
# Open thorax, with a dusky bed of pleura showing between the ribs.
path('M69 48C82 31 111 29 140 30Q173 28 199 41L208 48Q196 65 162 67C121 69 83 66 69 48Z','#695848',1.35)
for s in (1,-1):
    put(f'<g transform="translate(0 48) scale(1 {s})">')
    for j in range(6):
        path(f'M77 {j*.8}Q111 {9+j*2} 153 {7+j*2}T202 1',width=.6,stroke='#af997d')
    end()
# Lobes in the pleural bed have their own curved intaglio strokes.
for d in ['M77 46Q84 35 108 33Q116 33 115 37Q100 43 77 46Z',
          'M113 41Q138 27 161 33Q158 38 151 43Z',
          'M87 52Q110 50 131 58Q130 63 116 64Q98 62 87 52Z',
          'M132 53Q153 48 164 56L158 63Q141 66 132 53Z']:
    path(d,'#927b63',.7)
for j in range(10):
    path(f'M{87+j*1.9} {42-j*.65}q4 -3 8 -4',width=.46)
    path(f'M{99+j*2.3} {55+j*.25}q3 3 6 4',width=.5)
# The costal cartilage terminates at the sternum. Rib angle steepens
# toward the diaphragm. The final two impressions expose bare paper.
path('M73 48Q103 43 126 45T171 48Q151 52 115 50T73 48Z','#aa947a',.8)
for i in range(8):
    x=81+i*15
    h=10+8*math.sin((i+1)*math.pi/9)
    bend=2+i*.95
    for side in (-1,1):
        put(f'<g transform="translate({x} 48) scale(1 {side})">')
        d=f'M0 {h:.2f}C7 {h:.2f} {bend+8} {h*.65:.2f} {bend+5} 5Q{bend+4} 2 {bend} 1L{bend-1} 3Q{bend+7} {h*.5:.2f} 0 {h-1:.2f}Z'
        if i<6:
            path(d,'#dec8a5',.88)
            path(f'M2 {h-1:.2f}Q{bend+10} {h*.69:.2f} {bend+4} 5',width=.48)
        else:
            d=f'M-1 {h:.2f}Q17 {h:.2f} 12 4Q10 1 5 1Q12 8 -1 {h:.2f}Z'
            put(f'<path d="{d}" fill="#c6b393" stroke="#382c22" stroke-width="1" stroke-dasharray=".8 1.8"/>')
        end()
    X=77+i*15
    line(x+3,47-h,X,-1,1.8,'#bda88a')
    line(x+3,47-h,X,-1,.76)
    text(X,-5,str(i+1),14,'italic','middle')
end()
text(14,181,'Fig. I.   Mus rattus, dux',15,'italic')
line(14,188,279,188)
text(14,211,'Colony',18,'cap')
text(280,211,'511 Adults   +4 Pups',20,'','end')
text(14,236,'Pestilence  11',18)
text(280,236,'Bones  13',18,'','end')
end()
group(1507,22)
text(16,28,'The Market Square',30,'major')
text(382,27,'1347',22,'italic','end')
line(16,40,384,40)
text(16,68,'Candle',18,'cap')
text(382,69,'0:53  /  2:00',25,'major','end')
line(16,83,382,83,2.1,bone)
line(16,83,382,83)
for i in range(31):
    x=16+i*12.2
    line(x,83,x,83+(8 if i%5==0 else 3))
path('M16 79H178V83H16Z',ink,.4)
text(16,124,'Outcry',18,'cap')
for i in range(12):
    x=115+i*13
    path(f'M{x} 111q1 5 3.5 8q1 6 -3.5 6q-5 -1 -3 -6Z','none',2.4,bone)
    path(f'M{x} 111q1 5 3.5 8q1 6 -3.5 6q-5 -1 -3 -6Z',ink if i<9 else 'none',.9)
text(382,125,'9 / 12',25,'major','end')
line(16,140,383,140)
text(16,169,'Vigilance',17,'cap')
text(383,169,'Wary   ·   II / IV',21,'italic','end')
end()
group(1494,882)
group(9,8)
path('M28 148Q43 133 57 125Q73 115 73 91Q62 96 53 91Q48 88 50 80L45 77 48 74 42 71 46 65 35 64Q31 62 40 52L46 41Q43 23 59 14Q80 2 102 11Q130 19 130 44Q131 59 121 72Q113 87 121 106Q126 119 141 128L151 143Q129 159 88 162Q48 161 28 148Z','#c7b394',1.65)
path('M47 36Q48 14 78 12Q111 7 125 32Q135 54 113 76L109 64Q117 48 110 43Q101 35 94 48Q94 39 84 36Q67 30 47 36Z','url(#hatch)',.85)
for d in ['M47 42Q54 38 62 43L49 45','M46 47Q54 50 59 45','M38 61Q43 59 46 62','M46 73Q53 70 58 72','M51 83Q58 84 63 80','M56 91Q81 92 97 68','M68 90Q84 88 96 73','M98 51Q97 37 107 42Q118 47 107 60Q102 68 99 61','M101 52Q104 44 108 48L103 57','M112 68Q102 93 86 130Q98 111 111 92','M117 88Q113 115 128 130','M75 99Q79 110 73 125L60 140','M35 147Q67 133 87 141Q109 129 137 131','M88 144L89 155']:
    path(d)
for i in range(15):
    path(f'M{63+i*2.85} {32-i*.12}q7 -5 9 -13',width=.55)
for i in range(13):
    path(f'M{59+i*2} {57+i*.82}q5 -2 8 -6',width=.55)
    path(f'M{71+i*1.3} {129-i*1.3}q5 -9 6 -17',width=.65)
    path(f'M{94+i*2.6} {152-i*.46}q6 -3 9 -7',width=.55)
for i in range(7):
    path(f'M{46+i} {53+i*.6}l3 -4',width=.55)
oval(53,45,.95,1.3,ink)
for i in range(10):
    path(f'M{51+i*2} {84+i*.47}q8 0 13 -7',width=.6)
    path(f'M{92+i*2.7} {138-i*.6}q3 -4 5 -8',width=.6)
for x,y,rx,ry in [(87,94,10,12),(94,101,6,6),(81,99,5,6)]:
    oval(x,y,rx,ry,'#964f40',red,.9)
    for k in range(3):
        path(f'M{x-rx+2+k*2} {y+1}q0 4 3 6',width=.7,stroke=red)
    path(f'M{x-3} {y-4}q1 -3 4 -3',width=1,stroke='#e1bb99')
end()
text(172,15,'Fig. II.   Bubo cervicalis',15,'italic white')
text(172,39,'Exterminator',17,'cap white')
text(170,76,'The Rat-catcher',32,'major white')
path('M102 103L150 124H169',width=2.6,stroke=bone)
path('M102 103L150 124H169',width=1.1,stroke=red)
text(172,130,'Infection',19,'cap sick')
text(382,131,'23%',34,'major sick','end')
line(172,148,382,148,2.4,bone)
line(172,148,382,148)
for i in range(21):
    x=172+i*10.5
    line(x,148,x,152+(4 if i%5==0 else 0),2.2,bone)
    line(x,148,x,152+(4 if i%5==0 else 0))
path('M172 144H220V148H172Z',red,.6,red)
end()
group(30,966)
for i,(name,control) in enumerate([('Surge','Hold Left Mouse'),('Raid','E  ·  40%'),('Hide','E  ·  Ready')]):
    group(i*168,0)
    # Each instrument is a dark steel fleam with a bone handle.
    path('M2 44Q0 41 5 39L43 34 57 37 142 29 126 41 57 44 46 48Z','#392f25',1.25,bone)
    path('M3 42L45 36 53 39 44 45 4 46Z','#bfaa89',.75)
    oval(43,40,1.7,1.7,ink)
    path('M57 41L137 32 124 39Z',bone if i!=1 else '#514538',.5,bone)
    if i==1:
        path('M57 41L89 37 86 41Z',bone,.5,bone)
    text(3,27,name,27,'major white')
    if i==0:
        text(139,25,'Ready',16,'italic white','end')
    text(3,70,control,18,'white')
    end()
end()
put('</svg></html>')
html='\n'.join(svg)
(root/'design_5.html').write_text(html,encoding='utf-8')
