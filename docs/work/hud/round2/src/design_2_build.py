"""Build the static Bleed HUD and its deterministic capillary ink drawing."""
from pathlib import Path
import numpy as np
from PIL import Image

out = Path(__file__).resolve().parents[1]

parts = ['''<!doctype html><html lang="en"><meta charset="utf-8"><title>Plaag - The Bleed</title>
<style>
*{box-sizing:border-box}html,body{margin:0;width:1920px;height:1080px;overflow:hidden}body{background:url(../frame_nohud.png) no-repeat 0 0}
text{fill:#251813;stroke:#d9b78c;stroke-opacity:.46;stroke-width:1.3;stroke-linejoin:round;paint-order:stroke fill}
.cap{font:16px Constantia,Georgia,serif;letter-spacing:1.55px}
.val{font:italic 22px Constantia,Georgia,serif}.rubric{fill:#58261f}
.abilities text{stroke:#e6c699;stroke-width:1.9;stroke-opacity:.94}
</style><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-labelledby="heading"><title id="heading">The Bleed - Plaag round HUD</title>''']

def path(d, fill, extra=''):
    parts.append(f'<path d="{d}" fill="{fill}" {extra}/>')

def label(x,y,content,style='',end=False):
    anchor='end' if end else 'start'
    parts.append(f'<text x="{x}" y="{y}" text-anchor="{anchor}" class="{style}">{content}</text>')

def noise(rng, width, height, wavelengths):
    field = np.zeros((height, width))
    for sx, sy, strength in wavelengths:
        grid = rng.normal(size=(2+height//sy, 2+width//sx)).astype("float32")
        smooth = Image.fromarray(grid).resize((width, height), Image.Resampling.BICUBIC)
        field += strength * np.asarray(smooth)
    return field


def deposit(field, level, colour, opacity):
    # March the threshold and join its edges into even-odd vector contours.
    mask = np.pad(field > level, 1)
    corners = (mask[:-1,:-1].astype(int) + 2*mask[:-1,1:] +
               4*mask[1:,1:] + 8*mask[1:,:-1])
    links = {}
    for y,x in zip(*np.where((corners > 0) & (corners < 15))):
        code = corners[y,x]
        edges = [(2*x+1,2*y),(2*x+2,2*y+1),(2*x+1,2*y+2),(2*x,2*y+1)]
        crossed = [e for i,e in enumerate(edges) if bool(code & (1<<i)) != bool(code & (1<<((i+1)%4)))]
        for a,b in zip(crossed[::2],crossed[1::2]):
            links.setdefault(a,[]).append(b)
            links.setdefault(b,[]).append(a)
    contours = []
    while links:
        start = point = next(iter(links))
        loop = []
        while point in links:
            loop.append(point)
            nxt = links[point].pop()
            links[nxt].remove(point)
            if not links[point]:
                del links[point]
            point = nxt
            if point == start:
                del links[start]
                break
        turns = [a for i,a in enumerate(loop) if
                 (a[0]-loop[i-1][0],a[1]-loop[i-1][1]) !=
                 (loop[(i+1)%len(loop)][0]-a[0],loop[(i+1)%len(loop)][1]-a[1])]
        contours.append("M"+" ".join(f"{x},{y}" for x,y in turns)+"Z")
    path("".join(contours),colour,f'fill-rule="evenodd" opacity="{opacity}"')


def bloom(seed, cy, radius, depth):
    rng = np.random.default_rng(seed)
    width,height = 314,250
    y,x = np.indices((height,width))
    # Broad lobes split into fine channels along the slightly sloping grain.
    warp = noise(rng,width,height,[(62,38,12),(21,19,4)])
    distance = np.sqrt(((x-25)/radius)**2 + ((y-125 + x*.09 + warp)/depth)**2)
    grain = noise(rng,width,height,[(59,29,.085),(28,13,.048),(10,8,.025)])
    fibres = noise(rng,width,height,[(30,3,.060),(15,2,.042),(7,1,.026)])
    bend = (5*np.sin(x/47+y/41) + .11*x + warp*.25).astype(int)
    grain += fibres[(y+bend)%height,x] * np.clip(distance,0,1.3)
    wet = 1-distance+grain
    parts.append(f'<g transform="translate(-1 {cy-125}) scale(.5)">')
    deposit(wet,-.095,"#42312a",.35)
    deposit(wet,-.035,"#352b27",.60)
    deposit(wet,.028,"#211919",.95)
    deposit(wet,.090,"#614c40",.85)
    deposit(wet+.19*grain,.21,"#483932",.78)
    deposit(wet+.34*grain,.34,"#2c2523",.91)
    core = wet+.37*grain
    deposit(core,.49,"#191817",1)
    deposit(core,.59,"#101212",1)
    # Sparse slivers where paper fibres catch light through the pooled ink.
    tooth = noise(rng,width,height,[(7,2,.61),(2,1,.48)])
    deposit(np.minimum(tooth-1.42, (core-.50)*6),0,"#65574c",.48)
    parts.append('</g>')


bloom(341,111,205,64)
bloom(109,327,183,70)
for x,y,r in [(237,111,3.8),(245,108,1.4),(188,165,2.1),(219,318,3),(226,323,1.3),(167,398,2.7)]:
    path(f'M{x-r} {y} q0 {-r} {r} {-r*1.1} t{r*.8} {r*1.4} q{-r*.2} {r} {-r} {r*.8} t{-r*.8} {-r*1.1}Z','#2e2420')
label(37,211,'LEAD RAT','cap')
label(37,237,'6 / 8','val')
label(29,439,'COLONY','cap')
label(29,464,'511 Adults','val')
label(29,488,'+4 Pups','val')
for y, name, value in [(527,'PESTILENCE','11'),(589,'BONES','13')]:
    label(29,y,name,'cap')
    label(29,y+24,value,'val')

# The lower 53/120 of the wick remains unburnt.
x, top, bottom = 1888, 109, 395
burn = bottom-(bottom-top)*53/120
path(f'M{x} {top} Q{x-2} 138 {x} 176 T{x} {burn:.2f}','none','stroke="#301f19" stroke-width="4" stroke-linecap="round"')
for y in range(top+4,int(burn)-2,7):
    path(f'M{x-2} {y+2} l3 -2','none','stroke="#a08066" stroke-width="1"')
path(f'M{x} {burn:.2f} V{bottom}','none','stroke="#493426" stroke-width="4.3"')
path(f'M{x} {burn:.2f} V{bottom}','none','stroke="#ead1a0" stroke-width="2.5"')
path(f'M{x} {burn:.2f} c-11 -3 -9 -12 -3 -17 q3 -4 3 -8 c1 9 13 19 0 25Z','#3e271f')
path(f'M{x} {burn-3:.2f} q-5 -3 -2 -12 q7 9 2 12Z','#f0c77c')

right = 1864
label(right-114,269,'CANDLE','cap',True)
label(right,269,'0:53 / 2:00','val',True)
label(right,313,'The Market Square · 1347','val',True)
label(right-94,344,'OUTCRY','cap',True)
label(right,344,'9 / 12','val',True)
label(right-131,368,'VIGILANCE','cap',True)
label(right,368,'Wary · II / IV','val',True)
label(right,404,'EXTERMINATOR','cap',True)
label(right,428,'The Rat-catcher','val',True)
label(right-60,453,'INFECTION','cap',True)
label(right,453,'23%','val rubric',True)
parts.append('<g class="abilities">')
for x,name,key,state in [(1496,'SURGE','hold Left Mouse','ready'),(1689,'RAID','E','40%'),(1809,'HIDE','E','ready')]:
    label(x,988,name,'cap')
    label(x,1013,key,'val')
    label(x,1037,state,'val')
parts.append('</g></svg></html>')
(out/'design_2.html').write_text('\n'.join(parts),encoding='utf-8')
