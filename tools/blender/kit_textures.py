"""Generate wrapped pen marks on a white, metre-square texture (host Python + Pillow)."""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "Assets/ink/textures"
OUT.mkdir(parents=True, exist_ok=True)
N = 512

def roof_drawing(name):
    # Twelve metres wide, longer than any single roof. The slope runs up the image.
    rng = random.Random(name)
    width, height = 1536, 512
    image = Image.new("L", (width, height), 249)
    pen = ImageDraw.Draw(image)
    if name == "shingle":
        row_height = height/12
        for row in range(12):
            phase = rng.uniform(0, math.tau)
            def course(x):
                return row*row_height + 3*math.sin(x/64 + phase)
            widths = [rng.uniform(32, 53) for _ in range(50)]
            scale = width/sum(widths)
            x = rng.uniform(-22, 0)
            for span in widths:
                end = x + span*scale
                y, v = course(x), course(end)
                shoulder = rng.uniform(.62,.92)
                chip = rng.uniform(-2,2)
                tilt = rng.uniform(-5,5)
                edge = [(x+1,y+2),(x+4,y),(x+(end-x)*shoulder,v-1),(end-3,v+chip),(end,v+1)]
                tint = rng.randint(218,255) if rng.random()>.08 else rng.randint(201,222)
                for dx in (0,width):
                    for dy in (0,height,-height):
                        def shift(path):
                            return [(a+dx,b+dy) for a,b in path]
                        pen.polygon(shift(edge+[(end+tilt,v+row_height+7),(x+tilt,y+row_height+7)]),fill=tint)
                        pen.line(shift(edge),fill=78,width=4)
                        pen.line(shift([(x+1,y+1),(x+tilt*.5,y+16),(x+tilt,y+row_height+2)]),fill=100,width=3)
                for _ in range(rng.randint(2,4)):
                    a=x+rng.uniform(.14,.86)*(end-x)
                    b=y+rng.uniform(3,8)
                    length=rng.uniform(23,33)
                    for dx in (0,width):
                        pen.line([(a+dx,b),(a+dx+tilt*.45,b+length*.6),(a+dx+tilt*.82,b+length)],fill=rng.randint(78,139),width=rng.choice((1,2,2)))
                x=end
    else:
        # Broad pigment grooves underneath independently rooted, overlapping straws.
        for y in range(height):
            for x in range(width):
                groove=math.cos(y*math.tau/100 + 1.05*math.cos(x*math.tau/156) + .28*math.sin(x*.084))
                image.putpixel((x,y),round(254-22*max(0,groove)**2))
        # Most nibs start in the shaded groove; isolated tips cross the lit crown.
        for _ in range(14500):
            x,y=rng.randrange(width),rng.randrange(height)
            groove=math.cos(y*math.tau/100 + 1.05*math.cos(x*math.tau/156) + .28*math.sin(x*.084))
            if rng.random() > .19 + .74 * max(0,groove):
                continue
            length=rng.uniform(7,25)
            lean=length*(.38*math.sin(x*math.tau/149+.9*math.cos(y*.021))) + rng.uniform(-3,3)
            shade=rng.randint(78,118)
            nib=rng.choice((1,2,2))
            for dx in (0,-width,width) if x<25 or x>width-25 else (0,):
                for dy in (0,-height) if y+length>=height else (0,):
                    a,b=x+dx,y+dy
                    pen.line([(a,b),(a+.38*lean,b+length*.55),(a+lean,b+length)],fill=shade,width=nib)
    image.convert("RGB").save(OUT/(name+".png"))


def tile_drawing(name):
    rng = random.Random(name)
    clay = name == "tile"
    width, height = 1536, 512
    image = Image.new("L", (width, 2*height), 242)
    rows, columns = (17, 69) if clay else (13, 58)
    front_count = (4, 7) if clay else (3, 6)
    h, w = height / rows, width / columns
    # Work uphill, so each lower lip overlaps the course below it.
    for back in (False, True):
        panel = Image.new("L", (width, height), 242)
        pen = ImageDraw.Draw(panel)
        # Vary complete course heights while keeping the drawing periodic.
        heights = [rng.uniform(.89, 1.11) for _ in range(rows)] if clay else [1]*rows
        heights = [weight*height/sum(heights) for weight in heights]
        bottoms = [sum(heights[:i+1]) for i in range(rows)]
        for row in reversed(range(-1, rows)):
            h = heights[row]
            bottom = bottoms[row] if row >= 0 else 0
            phase = (row % 2)*.5 + rng.uniform(-.11, .11)
            joints = [(i + phase + rng.uniform(-.17, .17))*w for i in range(columns)]
            if clay:
                widths = [rng.uniform(.66, 1.34) for _ in range(columns)]
                x = rng.uniform(-.5, .5)*w
                joints = [x]
                factor = width/sum(widths)
                for tile_width in widths[:-1]:
                    joints.append(joints[-1] + tile_width*factor)
            for i, x in enumerate(joints):
                end = joints[(i+1)%columns] + (width if i+1==columns else 0)
                span = end-x
                y = bottom + rng.uniform(-2,2)
                tip = rng.uniform(2,3.8)
                lip = [(0,-2),(.14,1),(.35,tip),(.68,tip),(.86,1),(1,-2)] if clay else [(0,-1),(.12,2),(.77,1),(.92,0),(1,-3)]
                tint = rng.randint(217,230) if back else rng.randint(211,252)
                strokes = []
                count = rng.randint(0, 2) if back else rng.randint(*front_count)
                lean = rng.uniform(-.15, .04)*span
                for k in range(count):
                    u = (.06 + .89*(k+rng.random())/count)*span
                    v = rng.uniform(-.99, -.78)*h
                    drift = lean + rng.uniform(-.04, .04)*span
                    length = h*rng.uniform(.63, 1.16)
                    ink = rng.randint(155,195) if back else rng.randint(54,132)
                    nib = 1 if back else rng.choice((1,1,2))
                    strokes.append((u, v, drift, length, ink, nib))
                for shift in (-width,0,width):
                    a=x+shift
                    edge=[(a+k*span,y+dy) for k,dy in lip]
                    pen.polygon([(a+2,y-h-7),(a+span+1,y-h-7)]+edge[::-1],fill=tint)
                    pen.line([(a+2,y-h-5)]+edge,fill=125 if back else 57,width=2)
                    for u, v, drift, length, ink, nib in strokes:
                        pen.line([(a+u,y+v),(a+u+drift*.6,y+v+length*.4),
                                  (a+u+drift,y+v+length)],fill=ink,width=nib)
        image.paste(panel, (0, height if back else 0))
    image.transpose(Image.Transpose.FLIP_TOP_BOTTOM).convert("RGB").save(OUT/(name+".png"))


def generate(name):
    if name in ("tile", "slate"):
        return tile_drawing(name)
    if name in ("shingle", "thatch"):
        return roof_drawing(name)
    rng = random.Random(name)
    im = Image.new("L", (N, N), 255)
    draw = ImageDraw.Draw(im)
    def stroke(points, width=3):
        # Draw translated copies of each stroke wherever it crosses a tile boundary.
        shade = rng.randrange(78, 148)
        for idx, ((x,y),(u,v)) in enumerate(zip(points,points[1:])):
            w = max(1, width - int(idx == len(points)-2) + rng.choice([-1,0,0,0,1]))
            for dx in (-N,0,N):
                for dy in (-N,0,N):
                    draw.line((x+dx,y+dy,u+dx,v+dy), fill=shade, width=w)
    if name in ("stone_blocks","cobbles"):
        rows,cols = {"stone_blocks":(4,3),"cobbles":(6,5)}[name]
        h,w = N/rows,N/cols
        for j in range(rows):
            for i in range(cols):
                x,y = (i+(j%2)*.5)*w,j*h
                e = rng.uniform(2,9)
                stroke([(x,y),(x+2,y+h*.55),(x+e,y+h-4),(x+w*.35,y+h+e*.4),
                        (x+w*.79,y+h+2),(x+w,y+h-2)],6)
                stroke([(x+8,y+h-12),(x+w*.22,y+h-7),(x+w*.32,y+h-9)],2)
    elif name=="planks":
        for j in range(4):
            y=j*128
            stroke([(i*32,y+3*math.sin(i*math.pi/4)) for i in range(17)],4)
            for k in range(15):
                x,v=rng.randrange(N),y+rng.randrange(12,115)
                stroke([(x,v),(x+23,v-2),(x+50,v+1),(x+77,v)],2)
            x=rng.randrange(N)
            stroke([(x+17*math.cos(i*math.pi/8),y+64+5*math.sin(i*math.pi/8)) for i in range(17)])
    elif name=="wicker":
        for j in range(16):
            for i in range(16):
                x,y=i*32,j*32
                sign=(-1)**(i+j)
                stroke([(x,y),(x+9,y+4*sign),(x+24,y+4*sign),(x+32,y)],4)
                if sign==1: stroke([(x+16,y+8),(x+18,y+25)])
    elif name=="rope":
        for i in range(16):
            stroke([(i*32+y+2*math.sin(y*math.tau/128),y) for y in range(0,513,16)],5)
            for y in range(12,512,64):
                stroke([(i*32+y+7,y),(i*32+y+23,y+17),(i*32+y+row_height+2,y+29)],2)
    else:
        shapes={
          "cloth":[(0,0),(2,8),(1,14)], "water":[(0,0),(11,2),(23,0),(30,-3)],
          "plaster":[(0,0),(3,-2)], "leaf":[(0,0),(6,7),(13,9),(15,1)],
          "fur":[(0,0),(4,13),(9,19),(8,10)]}
        for _ in range({"cloth":225,"water":50,"plaster":118,"leaf":520,"fur":210}[name]):
            x,y=rng.randrange(N),rng.randrange(N)
            scale=rng.uniform(.65,1.6)
            stroke([(x+a*scale,y+b*scale) for a,b in shapes[name]],3)
        if name=="plaster":
            stroke([(75,192),(82,202),(79,210),(92,227),(96,244)],2)
            stroke([(88,221),(97,218),(103,222)],2)
    im.convert("RGB").save(OUT/(name+".png"))

if __name__=="__main__":
    for name in "shingle tile slate thatch planks stone_blocks cobbles plaster wicker cloth leaf rope water fur".split():
        generate(name)
