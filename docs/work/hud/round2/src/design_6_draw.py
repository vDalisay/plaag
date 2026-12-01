"""Draw the Rotting Marginalia manuscript in the margins of the supplied frame."""
import math
import random
import numpy as np
from PIL import Image
from pathlib import Path

root = Path(__file__).resolve().parents[1]
rng = random.Random(1347)
ink, rust, gold, green, paper = '#30251c', '#743b31', '#b48f50', '#586047', '#d6bd91'
svg = []

def path(d, fill='none', stroke='none', width=1, attrs=''):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}" {attrs}/>'

def circle(x,y,r,fill):
    return f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r:.2f}" fill="{fill}"/>'

def text(x,y,value,size=20,cls='',anchor='start'):
    return f'<text x="{x}" y="{y}" font-size="{size}" class="{cls}" text-anchor="{anchor}">{value}</text>'

def at(x,y,content,transform=''):
    return f'<g transform="translate({x} {y}) {transform}">{content}</g>'

def glyph(name,x,y,transform=''):
    return at(x,y,f'<use href="#{name}"/>',transform)

def line(x,y,end,color=ink):
    return path(f'M{x} {y}H{end}',stroke=color,width=.9)

leaf=path('M0 0Q-9 -1 -11 -14Q-6 -11 -5 -12L-7 -19Q2 -14 0 0Z',green,ink,1)+path('M0 0Q-5 -8 -7 -12',stroke=gold)
flower=''.join(at(0,0,path('M0 0Q-6 -4 -3 -9Q0 -13 3 -9Q6 -4 0 0Z','#746641',ink,.9),f'rotate({i*72})') for i in range(5))+circle(0,0,3,gold)+circle(0,0,1.3,ink)
fly=path('M0 0Q-9 -12 -9 -5Q-9 -2 -1 1M1 0Q8 -10 8 -4Q7 0 1 1',paper,ink,1)+path('M-3 -1L-5 0M3 -1L5 0M-2 2L-5 4M2 2L5 4',stroke=ink)+path('M0 -3C-4 -1 -2 6 0 7Q4 4 2 -1Z',ink)+circle(0,-3,1.8,ink)
signs=[
    path('M-12 8Q0 3 8 -11L4 -1L11 -5Q7 6 -4 12L0 5Z',green,ink,1.2)+path('M-12 2Q-4 -1 -1 -7M-9 -4L-3 -10',stroke=ink),
    path('M-11 -7Q-8 7 -4 10Q-4 0 -7 -8ZM-3 -9Q0 6 4 11Q3 -1 1 -11ZM5 -8Q9 4 12 6Q11 -3 9 -10Z','#746641',ink,.9),
    path('M-13 0Q-5 -12 4 -8Q9 -5 13 0Q0 12 -13 0Z',paper,ink,1.3)+path('M-12 0Q-1 5 12 0M-6 4L-8 8M0 5V9M6 4L8 7',stroke=ink,width=1.4)
]
# Folded scroll for the boss, with the progress pigment keyed to the exact value.
boss=path('M9 29L-16 27L-8 47L-20 62L34 64L39 35Z', '#ae946e',ink,1.3)+path('M9 29L34 39L31 57L10 48Z','#79694e',ink,1.3)
boss+=path('M9 9Q109 -3 222 7T420 7L417 68Q323 79 218 67T9 70Q14 39 9 9Z',paper,ink,1.6)
boss+=path('M9 9Q109 -3 222 7T420 7L417 68Q323 79 218 67T9 70Q14 39 9 9Z','url(#grain)')
boss+=path('M16 14Q109 4 221 13T416 13M14 64Q106 53 220 62T414 63',stroke='#76623f',width=1)
boss+=text(29,29,'EXTERMINATOR',13,'rubric')+text(28,54,'The Rat-catcher',26,'display')+text(386,38,'Infection 23%',19,'infection','end')+line(274,50,386)+path('M274 50h25.76',stroke=rust,width=4)

# Each stretch is measured clockwise from the top left. Rot stops at 9/12.
edges = [(11,11,1898,0),(1909,11,1058,90),(1909,1069,1898,180),(11,1069,1058,270)]
outcry = 9

def blob(x,y,r,stretch=1):
    points = []
    for i in range(24):
        a = i*math.tau/24
        n = r*rng.uniform(.72,1.18)
        points.append(f'{x+stretch*n*math.cos(a):.1f},{y+n*math.sin(a):.1f}')
    return 'M'+' '.join(points)+'Z'

def crust(length, age_start, age_end):
    # Four scales of seeded noise break the skin of the page into fungal colonies.
    # Trace the hard pigment thresholds as horizontal runs for portable inline SVG.
    h = 74
    w = length + 12
    noise = np.zeros((h,w))
    for scale, weight in [(72,.49),(25,.28),(8,.16),(2,.13)]:
        tile = np.random.default_rng(rng.getrandbits(32)).integers(
            0,256,(h//scale+2,w//scale+2),dtype=np.uint8)
        noise += np.asarray(Image.fromarray(tile).resize((w,h),Image.Resampling.BICUBIC))/255*weight
    age = np.linspace(age_start,age_end,w)
    depth = np.arange(h)[:,None]
    field = noise - np.maximum(0,depth-8)/(51+63*age) + .17*age
    if age_start==1:
        # The rubric occupies the paper just below the first mould colony.
        field[:,165:255] -= np.maximum(0,depth-31)*.023
    pigments = np.digitize(field,[.27,.36,.44,.53,.60,.69,.78])
    layers = []
    for value,(colour,opacity) in enumerate([
        ('#65482d',.54),('#55402d',.83),('#392d22',.98),('#303127',1),
        ('#555845',1),('#7a8069',1),('#868d76',1)],1):
        runs=[]
        for y,row in enumerate(pigments==value):
            spans=np.flatnonzero(np.diff(row.astype(int),prepend=0,append=0))
            runs.extend(f'M{l-11} {y-11}h{r-l}' for l,r in zip(spans[::2],spans[1::2]))
        layers.append(path(''.join(runs),stroke=colour,width=1.04,attrs=f'opacity="{opacity}"'))
    # Sporulating pinheads and dry, pearled threads sit within individual colonies.
    for _ in range(length//4):
        x=rng.randrange(w)
        y=rng.randrange(8,53)
        if pigments[y,x]>=3:
            radius=rng.uniform(.4,1.35)
            layers.append(circle(x-11,y-11,radius,rng.choice(['#2c3025','#9a9d82','#66533a'])))
    return ''.join(layers)

husk=path('M0 0Q-7 -1 -10 -10L-6 -7L-7 -15L-3 -9L-2 -12Q2 -6 0 0Z','#766a4f',ink,.9)
husk+=path('M0 0L-6 -9',stroke='#a69874',width=.7)
svg.append('<defs><g id="fly">'+fly+'</g><g id="leaf">'+leaf+'</g><g id="husk">'+husk+'</g><g id="flower">'+flower.replace(rust,'#ad9159')+'</g><pattern id="grain" width="7" height="9" patternUnits="userSpaceOnUse">'+circle(2,1,.65,'#bda681')+circle(5,6,.22,'#ebd2a3')+'</pattern></defs>')
# Three illuminated divisions per side. The ninth ends at the lower-left turn.
for n,(x,y,length,angle) in enumerate(edges):
    dead = 3*n < outcry
    rule=path(f'M0 0H{length}M0 4H{length}',stroke=ink,width=.95)+path(f'M0 2H{length}',stroke='#96804d' if dead else gold,width=2)
    holes=''
    tunnels=''
    pos=6
    while pos<length-28:
        age=1-(n+pos/length)/3
        span=rng.randint(30,64)
        height=rng.randint(8,19)
        rule+=at(pos,3,path(f'M0 0q12 -2 23 {height-4}t{span-23} {-height+4}',stroke='#514a34',width=1.5)+glyph('husk' if dead else 'leaf',23,height-2,'rotate(127) scale(.8)'))
        if not dead:
            rule+=glyph('flower',pos+26,height+1,'scale(.44)')
        if dead and rng.random()<.54+.43*age:
            gap=span*rng.uniform(.36,.86)
            holes+=path(f'M{pos} -10l3 9 -4 3 6 5 -7 8v22h{gap:.1f}V9l3 -4 -6 -3 4 -12Z','black')
            for _ in range(rng.randint(1,4)):
                fx=pos+rng.uniform(1,gap)
                fy=rng.uniform(-2,8)
                tunnels+=path(f'M{fx:.1f} {fy:.1f}l-1 2 4 -1 1 -2Z','#a18a55')
            cy=rng.uniform(-6,20)
            for k in range(rng.randint(1,4)):
                cx=pos+k*6+rng.uniform(-2,2)
                cy+=rng.uniform(-3,3)
                radius=rng.uniform(2,5.1)
                cavity=blob(cx,cy,radius,rng.uniform(.85,1.6))
                tunnels+=path(cavity,'#28231d','#a7906c',.95)
                if k==0 and rng.random()<.30:
                    tunnels+=at(cx,cy,path('M-3 -1Q2 -6 7 -4T14 -7L17 -6Q14 -1 9 -2T0 3Z','#29251c','#a7906c',.85))
                tunnels+=path(blob(cx-.5,cy-.5,radius*.64,1.25),'#171913')
        pos+=span
    scar=crust(length,1-n/3,1-(n+1)/3) if dead else ''
    svg.append(at(x,y,f'<defs><mask id="decay{n}" maskUnits="userSpaceOnUse" x="-25" y="-35" width="{length+50}" height="95"><rect x="-25" y="-35" width="{length+50}" height="95" fill="white"/>{holes}</mask></defs>'+scar+f'<g mask="url(#decay{n})">{rule}</g>'+tunnels,f'rotate({angle})'))

# A rat braces its splayed feet and forces its skull underneath a buckled gilded rule.
rat=path('M28 34C4 48 -22 45 -33 32S-53 20 -63 26Q-49 14 -34 26C-16 45 4 41 22 30Z','#957c5b',ink,1.2)
rat+=path('M15 34C9 26 15 12 27 7Q41 -3 56 4Q68 6 76 12L87 12L93 16L86 24L72 25L60 32L49 32L46 43L35 48L29 48L35 44L29 45L39 40L38 33Q30 42 17 39L10 47L-1 48L6 44L0 45L10 40Z','#81775b',ink,1.8)
rat+=path('M34 14Q50 11 47 23Q44 32 37 34M61 14Q68 17 70 23L73 29L86 30L80 34L69 33L62 26M73 11Q70 2 78 4Q83 6 80 13',stroke=ink,width=1.7)
for i in range(80):
    u=rng.uniform(-1,1);v=rng.uniform(-1,1)
    if u*u+v*v<1:
        rat+=path(f'M{45+27*u:.1f} {21+11*v:.1f}l-5 2',stroke=rng.choice([ink,'#baa777']),width=.9)
rat+=path('M80 10L85 6L87 12L96 8L92 16L102 18L92 20L94 26L84 23L79 28L82 19Z',ink)+path('M80 10L82 0L91 -2L87 5L98 1L96 8L88 14Z',paper,ink,1.2)
rat+=path('M18 29Q15 16 28 12Q42 8 40 22Q39 28 32 32M22 33Q30 36 36 29M76 13Q69 0 74 -1Q80 -4 82 8L81 13Z','#96846c',ink,1.3)+path('M76 3Q79 4 79 9',stroke=ink)
svg.append(at(32,1019,rat,'rotate(78) scale(.50)'))
for x,y,angle in [(559,29,25),(570,20,-42),(549,17,68),(580,29,-22)]:
    svg.append(glyph('fly',x,y,f'rotate({angle}) scale(.68)'))

# A snail's empty, fractured whorl crumbles into the top margin.
shell=path('M-25 7Q-12 6 -10 1C-11 -18 13 -24 20 -8Q24 1 17 7L22 11Q12 15 3 12L-17 13L-28 11L-34 7L-29 8L-35 2Z','#a99c77',ink,1.5)
shell+=path('M-8 3Q-9 -12 5 -14Q18 -15 18 -4Q18 6 8 6Q0 6 0 -2Q1 -10 9 -9Q15 -7 11 -2Q8 1 6 -3M-25 9L-17 10M13 -14L10 -10L13 -8L9 -4',stroke=ink,width=1.5)
loss=''.join(path(blob(rng.uniform(1,23),rng.uniform(-12,15),rng.uniform(.8,3.8)),'black') for _ in range(68))
svg.append(at(611,15,'<defs><mask id="shell" x="-40" y="-25" width="70" height="50" maskUnits="userSpaceOnUse"><rect x="-40" y="-25" width="70" height="50" fill="white"/>'+loss+'</mask></defs><g mask="url(#shell)">'+shell+'</g>','rotate(165) scale(.81)'))

# The bitten initial and its gilded penwork.
bites=''.join(circle(x,y,r,'black') for x,y,r in [(48,49,6),(52,41,4),(43,53,4),(41,44,2),(4,16,2.4),(50,30,1.6)])
initial=path('M0 0H53V56H0Z','#474e38',ink,1.5)+path('M3 3H50V53H3Z',stroke=gold)
initial+=path('M5 18Q15 16 11 7Q5 3 6 9Q8 13 11 8M35 50Q39 39 47 42M4 50L9 47',stroke=gold,width=1.4)+text(4,45,'M',45,'initial')
svg.append(at(42,43,'<defs><mask id="initial"><rect width="55" height="58" fill="white"/>'+bites+'</mask></defs><g mask="url(#initial)">'+initial+'</g>'))
svg.extend([text(106,56,'The',18,'italic'),text(169,55,'YEAR 1347',14,'rubric'),text(95,93,'arket Square',36,'display'),
            text(44,134,'Outcry',23,'display'),text(127,134,'9 / 12',25,'display')])
svg+= [text(44,168,'Vigilance',19,'italic'),text(144,168,'Calm',18),text(195,168,'Wary',20,'display'),text(253,168,'Alarmed',18),text(330,168,'Hunting',18),path('M194 173q23 2 47 -1',stroke=ink,width=2)]
# Leaf-gold lettering holds over the shadowed roofs.
svg.append('<g class="gilded">')
wax=path('M-3 -10Q-9 -16 0 -25Q-1 -20 2 -17Q5 -12 0 -10Z',gold,ink,1.1)+path('M-1 -7L0 -12',stroke=ink)+path('M-5 -7Q0 -10 5 -7V11H-5Z',paper,ink,1.5)+path('M-4 -5Q-1 -7 -2 -1T2 0L3 -5M-10 12Q0 9 10 12Q6 17 0 17Q-7 16 -10 12Z',gold,ink,1)
svg.append(at(1608,51,wax))
svg+= [text(1630,60,'Candle',22,'italic'),text(1801,70,'0:53',46,'display','end'),text(1874,64,'/ 2:00',22,'italic','end'),
       text(1582,108,'Lead Rat',21,'display'),text(1874,108,'6 / 8',20,'italic','end')]
for i in range(8):
    svg.append(at(1683+i*18,101,path('M0 -7L7 0L0 7L-7 0Z','#61583b' if i<6 else paper,ink,1.25)+(path('M-3 -1L0 -4',stroke=gold) if i<6 else '')))
svg+= [text(1582,143,'Colony',20,'italic'),text(1657,143,'511 Adults',23,'display'),text(1874,143,'+4 Pups',21,'italic','end'),text(1874,173,'Pestilence  11     ·     Bones  13',20,'','end')]
for x,i,name,prompt in [(45,0,'Surge','Hold Left Mouse'),(220,1,'Raid','E'),(347,2,'Hide','E')]:
    seal=path('M-16 0Q-16 -15 -3 -17Q13 -19 17 -4Q20 11 5 16Q-11 20 -16 5Z',paper,ink,1.4)+path('M-13 0Q-13 -13 -1 -14Q11 -15 14 -5',stroke=gold)+at(0,0,signs[i],'scale(.84)')
    svg.append(at(x+11,982,seal))
    svg.append(text(x+34,991,name,28,'display'))
    svg.append(text(x,1020,prompt,18,'italic'))
    svg.append(text(x,1043,'40%' if i==1 else 'Ready',17,'italic'))
    if i==1:
        svg.append(path('M258 1037h55',stroke=ink,width=4)+path('M258 1037h22',stroke=gold,width=3))
svg.append('</g>')
svg.append(at(1457,971,boss))
css="""html,body{margin:0;width:1920px;height:1080px;overflow:hidden}body{background:url(../frame_nohud.png) no-repeat 0 0}svg{display:block}text{fill:#281e17;font-family:Constantia,Georgia,serif;stroke:#ddc39a;stroke-width:1.55px;stroke-linejoin:round;paint-order:stroke fill}.display{font-family:"Sitka Display",Georgia,serif;font-weight:600}.italic{font-style:italic}.rubric{letter-spacing:1.9px;font-weight:bold}.initial{font-family:"Palatino Linotype";fill:#efd59e;stroke:none}.infection{fill:#773b30}.gilded text{fill:#f1dbb2;stroke:#34261b;stroke-width:2.55px}"""
(root/'design_6.html').write_text('<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag - Rotting Marginalia</title><style>'+css+'</style><body><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" role="img" aria-label="Rotting Marginalia, in-Round HUD">'+''.join(svg)+'</svg></body></html>',encoding='utf-8')
