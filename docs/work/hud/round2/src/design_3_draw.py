"""Draw the static Dying Scribe HUD with repeatable quill and paper edges."""
from pathlib import Path
from random import Random
from math import sin, cos, tau
from html import escape

rng = Random(1347)
folder = Path(__file__).resolve().parents[1]
ink = '#241911'
paper = '#e0c49a'
pale = '#f2dcbc'
red = '#732e23'
out = []
def add(s):
    out.append(s)
def group(transform):
    add(f'<g transform="{transform}">')
def end():
    add('</g>')
def path(d, fill=ink, stroke='none', w=1, attr=''):
    add(f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{w}" {attr}/>')
def line(d, w=1, col=ink):
    path(d,'none',col,w)
def txt(x,y,value,size,style='caption',attr=''):
    hand = Random(value)
    pieces = []
    pieces.append(f'<text x="{x}" class="{style}" font-size="{size}" aria-label="{escape(value)}" {attr}>')
    for wi, word in enumerate(value.split()):
        if wi:
            pieces.append('<tspan> </tspan>')
        angle = hand.uniform(-3.2, 2.8)
        for i, char in enumerate(word):
            baseline = y + hand.uniform(-2, 2) + (i-(len(word)-1)/2)*size*.009*angle
            lean = angle + hand.uniform(-3.5, 3.5)
            heavy = hand.random() < .28
            pressure = 'text-shadow:.75px .4px #302018' if heavy else ''
            if i == 0 and wi == 0 and size >= 26:
                pressure = 'text-shadow:-1.4px .9px #493322'
            pieces.append(f'<tspan y="{baseline:.2f}" rotate="{lean:.2f}" style="{pressure}">{escape(char)}</tspan>')
    pieces.append('</text>')
    add(''.join(pieces))
def blot(x,y,r):
    points=[]
    add('<g filter="url(#wick)">')
    for i in range(25):
        a=tau*i/25
        rr=r*rng.uniform(.65,1.3)
        points.append(f'{x+cos(a)*rr:.1f} {y+sin(a)*rr:.1f}')
    path('M'+' L'.join(points)+'Z')
    for _ in range(7):
        a=rng.uniform(0,tau)
        dist=r*rng.uniform(1.3,3.8)
        px, py = x+cos(a)*dist, y+sin(a)*dist
        path(f'M{px:.1f} {py:.1f}q-2 -2 -.4 -3.1l2.1 1.5Z')
    end()
def ruling(x,y,length,tilt):
    """The nib lifts halfway, catches, then returns on a finer track."""
    group(f'translate({x} {y}) rotate({tilt})')
    for start,stop,pressure in [(0,.47,3),(.405,.79,1.8),(.806,1,1.2)]:
        points=[]
        tails=[]
        for i in range(25):
            t=i/24
            xx=length*(start+(stop-start)*t)
            yy=sin(xx*.11)*.7+sin(xx*.037)*2.1+rng.uniform(-.65,.65)
            points.append(f'{xx:.1f} {yy:.1f}')
            tails.append(f'{xx:.1f} {yy+pressure*(1-t)+.3:.1f}')
        path('M'+' L'.join(points+tails[::-1])+'Z')
    line(f'M{length*.6} 1q-15 -1 -26 1t-17 1q11 -4 23 -4m19 -.6 17 1',.85)
    line(f'M{length*.31} 4q16 -2 31 -1t24 -1m12 -.5 15 -.9',.65)
    end()

add("""<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag · The Dying Scribe</title><style>
html,body{margin:0;width:1920px;height:1080px;overflow:hidden}body{background:url(../frame_nohud.png) no-repeat 0 0}
svg{display:block;fill:#241911}text{fill:#241911}.caption{font-family:Constantia,serif;font-variant:small-caps;letter-spacing:1.6px;font-weight:bold}
.script,.major{font-family:"Palatino Linotype",Palatino,serif;font-style:italic}.major{font-weight:bold}.fig{font:italic 36px Georgia,serif}.note{font-family:Georgia,serif;font-style:italic}
.reverse text{fill:#f2dcbc}.direct text{paint-order:stroke;stroke:#ead0a9;stroke-linejoin:round;stroke-width:2.4px}
</style><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="The Dying Scribe in-Round HUD"><defs>
<filter id="quill" x="-4%" y="-8%" width="108%" height="116%"><feTurbulence baseFrequency=".16 .26" numOctaves="2" seed="11" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale=".72" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="wick" x="-25%" y="-25%" width="150%" height="150%"><feTurbulence type="fractalNoise" baseFrequency=".26 .17" numOctaves="3" seed="23" result="edgeNoise"/><feDisplacementMap in="SourceGraphic" in2="edgeNoise" scale="4" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="tear"><feTurbulence baseFrequency=".16 .11" numOctaves="3" seed="8" result="grain"/><feDisplacementMap in="SourceGraphic" in2="grain" scale="15" xChannelSelector="R" yChannelSelector="G"/></filter>
<filter id="fibres"><feTurbulence type="fractalNoise" baseFrequency=".48 .16" numOctaves="3"/><feColorMatrix type="saturate" values="0"/></filter>
<clipPath id="leaf"><path id="edge" d="M-20 -20H391L387 25 391 54 385 70 385 96 378 111 382 154 374 171 376 199 356 197 346 202 333 200 330 206 309 203 295 208 285 206 260 214 245 211 231 216 218 212 197 218 180 214 167 220 145 219 137 225 124 222 104 227 91 224 66 231 55 228 33 233 19 232 -20 239Z"/></clipPath></defs>""")
add('<g filter="url(#tear)"><use href="#edge" transform="translate(2 2)" fill="#513722" opacity=".75"/><use href="#edge" fill="#d8ba8d"/><rect width="396" height="240" clip-path="url(#leaf)" filter="url(#fibres)" opacity=".22"/></g><g filter="url(#quill)">')
# Broken whorls where the thumb rubbed the outer corner.
group('translate(363 39) rotate(-32)')
add('<g filter="url(#wick)" opacity=".49">')
for i in range(0,15,2):
    rx, ry = 3+i*1.35, 4+i*1.9
    path(f'M{-rx} 2C{-rx*1.3} {-ry} {rx*.8} {-ry*1.4} {rx} -2s{-rx*.4} {ry} {-rx} {ry*.85}',
         'none','#69625b',1.5, f'stroke-dasharray="{7+i} 2 4 2"')
end();end()
# A rat drawn in a handful of nib strokes. The long tail leads into the census.
group('translate(30 28) rotate(-5 60 24) scale(.86)')
path('M4 35Q-10 33 -3 24Q4 17 20 24Q36 30 39 22C43 5 62 -2 78 7Q79 -2 86 0Q91 2 88 8L103 18 115 23 103 27 91 27 78 35 76 41 70 40 71 34 48 36 42 41 36 40 41 33Q31 34 17 27Q4 22 0 27Q-3 31 4 35Z')
for i in range(8):
    line(f'M{43+3*i} {23-i*1.1}q3 -7 10 -9',.85,paper)
for x,y in [(45,26),(48,23),(52,21),(56,21),(62,17),(67,18),(73,16)]:
    line(f'M{x} {y}l5 -4',.85,paper)
line('M88 14l3 1 M100 21l17 -4 M101 24l16 4',1,paper)
end()
txt(141,53,'Colony',20)
# Broad downstrokes and split-nib tails form the corrected census in one hand.
group('translate(141 60) rotate(-3 45 24)')
add('<title>511 Adults</title>')
path('M4 20L9 0Q20 4 36 0L32 7 12 6 8 17Q21 10 29 18C43 36 16 53 0 42L1 37Q8 47 20 39C31 31 29 17 18 18Q10 19 5 23Z')
path('M39 14L54 0 58 -1 50 39 59 38 58 41 36 44 38 41 44 39 51 9 40 17Z')
path('M65 13L80 -2 83 -1 77 36 86 37 84 39 62 42 64 39 70 37 76 8 65 16Z')
path('M62 42q4 -3 8 -3l3 2q-4 3 -9 3Z',attr='filter="url(#wick)"')
line('M9 -2q13 5 29 0M2 44q13 6 24 -4M49 32l5 -22M78 4l-7 32M39 45l18 -3',.65)
end()
txt(239,86,'Adults',28,'script')
txt(239,109,'+4 Pups',23,'script')
txt(48,101,'512',32,'script','opacity=".72" transform="rotate(-9 48 103)"')
line('M37 99l64 -16 -53 21 51 -12',1.8)
blot(43,101,3)
for dx,dy in [(0,0),(2,3),(8,1)]:
    line(f'M{63+dx} {99+dy}q11 -11 23 -16',.65)
line('M92 93q20 1 36 -7m-7 -3 9 2 -6 6',1.2)
# The palm pulled ink away from the halted census stroke in broken ridges.
for i in range(22):
    y=rng.uniform(-5,5)
    reach=rng.uniform(16,54)
    path(f'M43 {101+y:.1f}q-11 5 -{reach:.1f} {8+y:.1f}q18 -2 {reach:.1f} -6Z',
         attr=f'opacity="{rng.uniform(.09,.27):.2f}"')
ruling(30,124,324,-1.7)
txt(33,155,'Lead Rat',17)
for i in range(8):
    x=156+i*16
    path(f'M{x} 157q3 -10 12 -23l-2 9 -7 14 -5 5Z',ink if i<6 else 'none',ink,1)
txt(298,154,'6 / 8',24,'script')
txt(33,195,'Pestilence',16);txt(153,195,'11',30,'major')
txt(218,190,'Bones',16);txt(290,190,'13',30,'major')
blot(350,105,12)
path('M342 108q-3 -8 -17 -11 9 2 17 4l-3 -10 8 11 8 -1 9 -9 -6 13 12 4q-12 -2 -17 5l-3 10Z')
blot(351,115,5.3)
path('M348 114q4 1 6 -1c-2 7 -1 16 -2 22s2 11 -1 13q-4 0 -2 -5c2 -8 1 -21 -1 -29Z')
# Alarm and timer, penned onto the top margin.
add('<g class="direct">')
group('translate(1100 37) rotate(-1)')
txt(0,21,'The Market Square',35,'major')
# The returning nib overshoots the foot of the district's initial T.
line('M3 21q7 1 11 -1m-7 2 4 -14 2 -6',.82)
txt(342,17,'1347',28,'script')
ruling(-4,33,373,-.6)
txt(1,69,'Outcry',18)
add('<g style="paint-order:stroke;stroke-linejoin:round">')
for i in range(8):
    x=108+i*9+(9 if i>=4 else 0)
    y=rng.randint(39,53)
    foot=rng.randint(72,85)
    path(f'M{x-2} {foot+2}Q{x+1} {foot-9} {x+1} 64L{x+6} {y}l1 -3 1 4Q{x+6} 61 {x+5} 68L{x+2} {foot-1}Z',ink,paper,.7)
for x,y in [(106,51),(132,50),(171,45)]:
    line(f'M{x} 83q2 -11 4 -14l5 -{72-y}',.7)
# Flecks follow the diagonal where the nib sprang off the crossing stroke.
for x,y,r in [(146,53,2.1),(152,49,1.4),(157,46,.8),(161,44,.65)]:
    path(f'M{x} {y}q-{r} -{r} 1 -{r*1.6}t{r} 1.1Z')
add('<g filter="url(#wick)">')
flick = Random(53)
for i in range(48):
    distance = flick.uniform(4,95)
    slope = flick.uniform(.08,.31)
    x, y = 153+distance, 54-slope*distance
    nib = flick.uniform(.9,2.5)*(1-distance/200)
    path(f'M{x:.1f} {y:.1f}q{-nib*2:.1f} {nib:.1f} {-nib*1.5:.1f} {-nib:.1f}l{nib*3.4:.1f} {-nib:.1f}Z')
end()
path('M90 77q17 -13 33 -17l30 -11 -8 7 -30 11 -18 9Z')
line('M97 78l49 -24m-40 28 9 -34m54 32 7 -31',.65)
blot(101,71,3.8);end()
txt(208,72,'9 / 12',30,'major')
group('translate(0 5)')
txt(1,109,'Vigilance',17)
txt(106,110,'Calm',22,'script');txt(160,111,'Wary',35,'major');txt(258,110,'Alarmed',22,'script');txt(352,110,'Hunting',22,'script')

path('M156 118q20 -5 37 -6l60 -3 -20 5 -49 4 -26 4Z')
line('M150 123l53 -7m10 0 35 -5M103 106l49 -10 -40 17 42 -10',1.4)
end()
end()
group('translate(1698 23)')
txt(0,20,'Candle',17);txt(0,59,'0:54',26,'script', 'transform="rotate(-7 0 59)"')
path('M-3 54l59 -19 -4 5 -51 17Z')
line('M-3 60l54 -17',1)
txt(59,53,'0:53',48,'major')
txt(93,81,'of 2:00',21,'script')
line('M-16 7l-4 90',1.3)
path('M-16 12q-10 -4 -3 -12l6 -10q-2 7 1 11 4 7 -4 11Z')
path('M-16 8q-4 -1 0 -7l1 -2q2 6 -1 9Z',paper)
line('M-23 18l12 -1 -4 85 -11 1Z',1)
line('M-22 20q4 -3 4 2t3 4l2 -7',1)
path('M-18 59l3 -4 -2 44 -5 3Z')
end();end()
# A second torn scrap catches the quill over the roof tiles.
group('translate(41 979) rotate(-1)')
strip='M-39 -9l39 -5 19 2 37 -4 15 3 48 -2 27 3 14 -4 92 3 11 -3 32 2 57 -3 25 4 38 -2 27 3 24 -2 11 5 -4 9 5 4 -5 14 2 9 -7 18 2 5 -25 4 -16 -2 -31 5 -21 -3 -48 3 -16 -2 -53 3 -15 -3 -91 4 -12 -3 -31 4 -18 -3 -39 3 -18 -4 -39 2Z'
add(f'<defs><clipPath id="strip"><path d="{strip}"/></clipPath></defs><g filter="url(#tear)">')
path(strip,'#513722',attr='transform="translate(2 3)"')
path(strip,'#d8ba8d')
add('<rect x="-45" y="-25" width="550" height="105" clip-path="url(#strip)" filter="url(#fibres)" opacity=".22"/>')
end()
for offset,name,prompt in [(0,'Surge','Hold Left Mouse'),(201,'Raid','E  /  40%'),(367,'Hide','E  /  Ready')]:
    group(f'translate({offset} 0) rotate({dict(Surge=-2,Raid=1,Hide=-3)[name]})')
    txt(2,25,name,36,'major')
    txt(3,50,prompt,19,'note')
    if name=='Hide':
        path('M4 25q4 -2 6 -4l5 -18 -3 20 3 1 -11 3Z')
    if name=='Surge':
        line('M3 24q6 4 13 -1m-9 4q6 1 10 -3',.9)
        txt(110,22,'Ready',19,'note')
    if name=='Raid':
        line('M3 26q6 -1 9 -2M8 24l5 -22m5 17 7 11 4 -1',.93)
        line('M93 19q13 -4 18 -3t10 -1m4 0 17 -2',1,'#756347')
        path('M93 19q10 -4 20 -5l2 3 -10 .5 -13 4Z')
        blot(113,16,2.6)
    end()
end()
# A catchpole, drawn from wire loops. Its shaft carries the boss's name.
group('translate(1498 797) rotate(-1)')
add('<g class="direct">')
txt(68,10,'Exterminator',16)
txt(65,49,'The Rat-catcher',37,'major')
txt(70,85,'Infection',16);txt(288,88,'23%',34,'major')
end()
line('M47 48C29 55 4 41 7 22S26 -1 42 13Q60 31 47 48L19 80',1.8)
line('M11 37C-2 17 10 0 25 3Q40 3 49 24M34 9q13 6 14 23',.75)
line('M37 54l8 -9m-6 12 10 -11m-7 12 10 -10',1.25)
line('M45 47C30 52 11 42 10 26Q8 6 25 7M22 76l24 -24',1)
path('M45 47l8 3 -5 7 -8 -4Z')
line('M195 72q13 -2 23 -1t21 -2l-5 2 17 -1m3 -.2q10 -1 23 .2',.95)
path('M195 70q7 -.1 12 -1l7 .5 -1 4 -11 .2 -8 1Z',red)
ruling(49,54,319,.2)
blot(48,52,4.2)
path('M49 53q3 0 3 2 -2 7 -2 14c0 3 -4 3 -3 0 3 -10 2 -16 2 -16ZM251 54q4 1 6 -1c-4 5 -3 14 -3 17q1 4 -2 5 -3 -1 -1 -6 2 -7 0 -15Z',attr='filter="url(#wick)"')
end()
add('</g></svg></html>')
(folder/'design_3.html').write_text('\n'.join(out),encoding='utf-8')
