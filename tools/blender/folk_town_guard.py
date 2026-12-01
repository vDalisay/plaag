"""Rebuild the Town Guard, animation sheets and round-one concept comparison."""
from math import cos, pi, sin
from pathlib import Path
import sys
from unittest.mock import patch

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import ink_folk as folk
from ink_folk import BLUE, SHADE, HIDE, SKIN, INK, IRON, WOOD
from mathutils import Vector
from PIL import Image, ImageDraw


def helmet(c):
    # A rolled edge encloses a brim extending 15% beyond the bowl.
    c.shape([(0,0,2.172,.397,.378),(0,0,2.193,.402,.380)],
            INK, 'Head', 15, 24, caps=(True,False))
    profile = [(2.193,.402,.380,0), (2.224,.350,.330,0),
               (2.266,.346,.326,.006), (2.355,.318,.300,.017),
               (2.431,.255,.242,.024), (2.479,.177,.168,.030),
               (2.495,.085,.081,.037), (2.503,.012,.012,.035)]
    angles = [i*pi/12 for i in range(24)]
    rings = [[(rx*cos(a), ry*sin(a), z) for a in angles]
             for z,rx,ry,_ in profile]
    c.loft(rings[:2], IRON, 'Head', 15, caps=(False,False))
    c.loft(rings[1:], IRON, 'Head', 15, caps=(False,True))
    c.shape([(0,0,2.226,.351,.332),(0,0,2.240,.349,.331)],
            INK,'Head',15,24,caps=(False,False))

    # The folded metal crest follows the bowl, broadening at its apex.
    arch = [(ry,z,lift) for z,_,ry,lift in profile[1:-1]]
    arch += [(0,2.503,.037)]
    arch += [(-y,z,lift) for y,z,lift in reversed(arch[:-1])]
    crest = [[(-.024,y,z-.001),(0,y,z+.011+lift),(.024,y,z-.001)]
             for y,z,lift in reversed(arch)]
    c.loft(crest, IRON, 'Head', 15, closed=False)


def body(c, name):
    c.shape([(0,0,.77,.44,.34),(0,0,.86,.44,.33),(0,0,1.19,.34,.26),
             (0,0,1.57,.43,.32),(0,0,1.76,.45,.26),(0,0,1.84,.22,.18)],
            BLUE,tile=11,n=20,fold=.055,warp=.018)
    for side in (-1,1):
        s=str(side)
        x=side*.20
        c.stick((x,0,.49),(x,0,1.09),.12,.17,HIDE,0,bone='Thigh'+s)
        c.stick((x,0,.20),(x,0,.59),.10,.125,SHADE,1,bone='Shin'+s)
        c.shape([(x,.08,0,.146,.22),(x,.10,.09,.15,.23),(x,.02,.20,.114,.15),(x,0,.30,.115,.115)],HIDE,'Shin'+s,1)
        sleeve=SHADE
        c.shape([(side*.44,.04,1.35,.143,.14),(side*.43,.03,1.51,.18,.18),(side*.37,0,1.73,.208,.197),(side*.34,0,1.82,.13,.14)],sleeve,'Arm'+s,1,12,.05)
        c.shape([(side*.408,.016,1.51,.16,.158),(side*.39,.012,1.65,.207,.193),
                     (side*.35,0,1.78,.184,.174),(side*.34,0,1.835,.106,.102)],BLUE,'Arm'+s,11,n=12,fold=.03)
        c.stick((side*.47,.153,1.12),(side*.44,.04,1.43),.114,.14,sleeve,1,10,'Elbow'+s)
        c.bulb((side*.47,.18,1.075),(.123,.135,.13),SKIN,'Grip'+s)
        c.bulb((side*.39,.252,1.088),(.064,.064,.086),SKIN,'Grip'+s,n=6)
    c.bulb((0,.05,2.08),(.271,.245,.269),SKIN,'Head',n=14)
    c.bulb((0,.293,2.085),(.074,.077,.082),SKIN,'Head',n=8)
    for side in (-1,1):
        c.bulb((side*.105,.273,2.13),(.031,.021,.026),INK,'Head',n=6)
        c.stick((side*.062,.284,2.168),(side*.157,.244,2.178),.020,.012,HIDE,15,5,'Head')
    c.stick((-.054,.273,2.006),(.048,.273,2.002),.012,.009,HIDE,15,5,'Head')
    helmet(c)


def shield(t):
    # The forearm supports the upper half, and the point angles forward.
    center = Vector((-.74,.37,1.15))
    across = Vector((.99,.14,0)).normalized()
    down = (Vector((-.14,.99,0)).normalized()*.72 + Vector((0,0,-.694))).normalized()
    outward = across.cross(down).normalized()
    def point(u,v,depth):
        return center + across*u + down*v + outward*depth

    # Horizontal cuts through a convex outline. The shoulders roll into a
    # continuous arched crown, while the lower sides meet at one point.
    sections = [(-.65,.025),(-.626,.16),(-.56,.255),(-.48,.291),
                (-.25,.295),(-.07,.279),(.21,.214),(.48,.109),(.72,.004)]
    outer = [(w,v) for v,w in sections] + [(-w,v) for v,w in reversed(sections)]
    t.loft([[point(u,v,h) for u,v in outer] for h in (-.035,.035)],
           HIDE,tile=15,caps=(True,False))
    def inner(u,v):
        return point(u*.906,v*.935,.043)
    t.loft([[point(u,v,.035) for u,v in outer],[inner(u,v) for u,v in outer]],
           HIDE,tile=15,caps=(False,False))
    for i,((v,w),(end,width)) in enumerate(zip(sections,sections[1:])):
        t.loft([[inner(-w,v),inner(w,v)],[inner(-width,end),inner(width,end)]],
               'Wood_RED' if i==4 else 'Wood_CREAM',tile=15,closed=False)
    # Leather pad spans the space between the hand and the board.
    t.stick((-.49,.18,1.07),center-outward*.096,.093,.115,HIDE,15)


def equipment(t, name, second):
    if second:
        shield(t)
        return
    start = Vector((.47,-.85,.54))
    joint = Vector((.47,1.53,1.80))
    axis = (joint-start).normalized()
    width = Vector((1,0,0))
    bevel = axis.cross(width)
    t.stick(start,joint,.045,.044,WOOD)
    t.stick(joint-axis*.05,joint+axis*.08,.055,.050,IRON,15)
    profile = [(.068,.038,.030),(.14,.093,.040),(.22,.115,.041),
               (.32,.096,.034),(.43,.055,.023),(.55,.003,.003)]
    t.loft([[joint+axis*d+offset for offset in
             (width*w,bevel*h,-width*w,-bevel*h)] for d,w,h in profile],
           IRON,tile=15)


def comparison():
    out = folk.PREVIEW/'town_guard'
    concept = folk.PREVIEW.parents[1]/'concept'
    sheet = Image.new('RGB',(900,340),'#EFE3C8')
    draw = ImageDraw.Draw(sheet)
    for i,(file,box,label) in enumerate([
            (concept/'A11_town_guard.webp',(201,73,371,213),'A11  /  Idle'),
            (concept/'F02_catchers_and_watchmen.webp',(511,559,774,919),'F02  /  Town Guard'),
            (out/'top65.png',None,'Round 1  /  65 degrees')]):
        with Image.open(file) as src:
            crop = src.crop(box) if box else src.copy()
        crop = crop.resize((round(crop.width*280/max(crop.size)),
                            round(crop.height*280/max(crop.size))),Image.Resampling.LANCZOS)
        sheet.paste(crop,(300*i+(300-crop.width)//2,10+(280-crop.height)//2))
        draw.text((300*i+150,314),label,fill='#2A211B',anchor='mm',font_size=16)
    sheet.save(out/'compare_r1.png')


with patch.object(folk,'body',body), patch.object(folk,'equipment',equipment):
    folk.build('town_guard')
comparison()
