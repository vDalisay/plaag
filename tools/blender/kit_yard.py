"""Town trades and yards, in Blender's Z-up kit frame."""
from kit_mesh import *

NAMES = ("smith_anvil wash_tub plank_trestle hay_sheaf hen pig herb_bed "
         "votive_shrine stocks cloth_bolts cooper_frame river_punt "
         "shrouds market_pennon fish_board bee_skeps forge_hearth plague_door "
         "fish_rack pot_shelf dovecote").split()


def tub(b):
    # Open, flared staves with a recessed water surface and a washboard.
    for i in range(10):
        a, c = TAU*i/10, TAU*(i+1)/10
        verts = [(r*math.cos(t), r*.82*math.sin(t), z)
                 for r,z in [(.42,.05),(.58,.52),(.49,.52),(.36,.15)] for t in (a,c)]
        b.mesh(verts, [(0,1,3,2),(2,3,5,4),(4,5,7,6)], W if i%3 else L)
    ring = [(math.cos(i*TAU/12),math.sin(i*TAU/12)) for i in range(12)]
    b.face([(.46*x,.37*y,.30) for x,y in ring], 'Water_BLUE',
           [(.5+x*.5,.5+y*.5) for x,y in ring])
    b.rod((-.43,0,.48),(.27,.20,.64),.13,L,4)


def yard_prop(b, name):
    box, rod, oval = b.box, b.rod, b.oval
    if name == 'dovecote':
        box((0,0,.14),(.83,.83,.28),S)
        box((0,0,1.08),(.30,.30,1.94),W)
        b.loft((0,0,1.9),[(0,.82,.82),(.16,.88,.88),(.22,.70,.70),
                            (1.03,.70,.70)],P,8)
        for i in range(8):
            a=(i+.5)*TAU/8
            x,y=math.cos(a),math.sin(a)
            rod((x*.65,y*.65,2.52),(x*.72,y*.72,2.52),.14,I,8)
            box((x*.74,y*.74,2.35),(.32,.33,.09),L)
        b.loft((0,0,2.91),[(0,.95,.95),(.12,.95,.95),(.83,.12,.12)],'Shingle_BROWN',8)
        rod((0,0,3.68),(0,0,3.99),.095,L,7)
    elif name == 'pot_shelf':
        for x in (-1.02,1.02):
            for y in (-.34,.34):
                box((x,y,.78),(.14,.14,1.56),W)
        for z in (.47,1.46):
            box((0,0,z),(2.28,.92,.13),L)
            for i,swatch in enumerate(['RED_DARK','OCHRE','BROWN','RED']):
                size=[.23,.20,.27,.25][i]
                b.loft(((i-1.5)*.54,.06*(i%2),z+.066),
                       [(0,size*.68,size*.68),(.18,size,size),(.30,size*.78,size*.78),
                        (.39,size*.50,size*.50),(.45,size*.63,size*.63)],'Tile_'+swatch,7)
                b.face([((i-1.5)*.54+size*.41*math.cos(j*TAU/7),
                         .06*(i%2)+size*.41*math.sin(j*TAU/7),z+.518)
                        for j in range(7)],I)
    elif name == 'fish_rack':
        for x in (-1.30,1.30):
            for y in (-.50,.50):
                rod((x,y,.04),(x,0,2.15),.103,W,6)
        rod((-1.54,0,2.02),(1.54,0,2.02),.11,L,8)
        for i in range(6):
            x=(i-2.5)*.40
            rod((x,0,1.66),(x,0,2.13),.04,R,6)
            rod((x,0,1.72),(x,0,1.47),.14,'Metal_STONE',4,.06)
            oval((x,0,1.20),(.14,.10,.34),M if i%2 else 'Skin_CREAM_SHADE',6)
    elif name == 'bee_skeps':
        # Two coiled straw hives on a raised plank bee bench.
        for x in (-.87,.87):
            for y in (-.31,.31):
                box((x,y,.26),(.17,.18,.52),D)
        box((0,0,.53),(2.12,.98,.15),L)
        for x,scale in [(-.51,1.0),(.49,.85)]:
            for tier,r in enumerate([.44,.45,.43,.39,.33,.24,.13]):
                z=.62+tier*.125*scale
                b.loft((x,0,z),[(0,r*scale*.93,r*scale*.93),
                                 (.07*scale,r*scale,r*scale),
                                 (.14*scale,r*scale*.90,r*scale*.90)],'Wicker_OCHRE',8)
            box((x,-.43*scale,.72),(.18,.08,.105),I)
    elif name == 'forge_hearth':
        box((0,0,.42),(1.62,1.47,.84),S)
        box((0,0,.89),(1.74,1.55,.14),'Stone_BROWN')
        box((0,.49,1.37),(1.35,.49,.87),S)
        b.loft((0,.49,1.76),[(0,.77,.39),(.49,.32,.26),(1.1,.30,.24)],'Stone_BROWN',4)
        for side in (-1,1):
            box((side*.7,-.09,1.06),(.19,.89,.23),S)
        for i in range(7):
            a=i*TAU/7
            oval((.39*math.cos(a),-.17+.24*math.sin(a),1.01),
                 (.20,.15,.13),'Stone_RED_DARK' if i%2 else D,5)
        rod((-.46,-.41,1.08),(.39,.17,1.14),.065,M,6)
    elif name == 'plague_door':
        # A sealed service entrance, fixed to the gable beside the cart.
        box((0,0,.99),(1.32,.16,1.98),D)
        for i in range(5):
            box(((i-2)*.24,-.10,.96),(.22,.10,1.86),W)
        for z,slope in [(.51,.12),(1.42,-.14)]:
            rod((-.72,-.21,z-slope),(.72,-.21,z+slope),.14,L,4)
        box((0,-.25,1.06),(.14,.08,.66),'Ink_RED')
        box((0,-.26,1.13),(.55,.08,.15),'Ink_RED')
    elif name == 'smith_anvil':
        b.loft((0,0,0), [(0,.46,.39),(.53,.39,.33)], W, 9)
        b.loft((0,0,.53), [(0,.48,.33),(.12,.42,.29),(.22,.26,.18),
                            (.39,.45,.28)], 'Metal_BROWN_DARK', 8)
        box((-.08,0,1.0),(.93,.47,.21),M)
        rod((.30,0,.99),(.91,0,1.01),.24,M,6,.05)
        rod((-.30,-.24,1.15),(-.10,.23,1.15),.055,L,6)
        box((-.12,.17,1.18),(.30,.14,.15),'Metal_BROWN_DARK')
    elif name == 'wash_tub':
        tub(b)
    elif name == 'plank_trestle':
        for x in (-.77,.77):
            for side in (-1,1):
                rod((x,side*.43,.05),(x,-side*.19,.88),.096,W,4)
        for i in range(3):
            box((.09*(i-1),.23*(i-1),.93),(2.62-.13*i,.21,.13),L if i!=1 else W)
        rod((-.76,0,.39),(.77,0,.39),.085,D,4)
    elif name == 'hay_sheaf':
        for x,y,h in ((-.32,-.17,.82),(.36,-.14,.91),(-.04,.26,1.12)):
            b.loft((x,y,0),[(0,.39,.34),(.34,.32,.30),(.48,.21,.18),
                              (h,.28,.23),(h+.12,.10,.08)],'Thatch_OCHRE',9)
            b.loft((x,y,.42),[(0,.25,.23),(.10,.24,.21)],R,9)
    elif name == 'hen':
        for x in (-.105,.105):
            rod((x,0,.05),(x,0,.27),.048,'Skin_OCHRE',5)
        oval((0,.03,.35),(.22,.33,.23),'Cloth_CREAM_SHADE',7)
        for x in (-.18,.18):
            oval((x,.03,.35),(.08,.22,.15),'Cloth_OCHRE_LIGHT',6)
        rod((0,.23,.39),(0,.44,.61),.16,'Cloth_BROWN',5,.06)
        neck_start = len(b.f)
        oval((0,-.20,.49),(.145,.16,.22),'Cloth_CREAM',6)
        oval((0,-.29,.62),(.14,.14,.14),'Cloth_CREAM',6)
        oval((0,-.29,.76),(.055,.105,.075),RED,6)
        rod((0,-.37,.62),(0,-.53,.59),.075,'Skin_OCHRE',5,.033)
        b.wind_weights = lambda p, label, i: (float(i >= neck_start), 0)
    elif name == 'pig':
        for x in (-.19,.19):
            for y in (-.30,.33):
                rod((x,y,.04),(x,y,.42),.095,'Skin_BROWN',6,.12)
        oval((0,.07,.49),(.37,.60,.34),'Fur_BROWN_LIGHT',9)
        oval((0,-.46,.47),(.31,.30,.27),'Skin_SKIN',8)
        oval((0,-.74,.40),(.18,.12,.11),'Skin_BROWN_LIGHT',7)
        for side in (-1,1):
            rod((side*.17,-.41,.63),(side*.28,-.48,.84),.14,'Skin_BROWN',5,.045)
            oval((side*.078,-.79,.477),(.036,.041,.032),'Ink_BROWN_DARK',5)
            oval((side*.21,-.57,.62),(.042,.046,.039),'Ink_BROWN_DARK',5)
        rod((0,.55,.56),(.15,.72,.69),.056,'Skin_BROWN',6)
    elif name == 'herb_bed':
        box((0,0,.07),(2.4,1.17,.14),'Plaster_BROWN')
        for side in (-1,1):
            box((0,side*.59,.12),(2.52,.12,.24),W)
            box((side*1.21,0,.12),(.12,1.16,.24),L)
        for i in range(6):
            x,y = (i%3-1)*.70,(i//3-.5)*.51
            oval((x,y,.23),(.22,.19,.16),GD,6)
            for j in range(3):
                a = j*TAU/3+i
                rod((x,y,.25),(x+.27*math.cos(a),y+.27*math.sin(a),.40),
                    .105,G,4,.065)
    elif name == 'votive_shrine':
        box((0,0,.13),(1.04,.76,.26),S)
        box((0,.09,.65),(.64,.48,.90),'Stone_CREAM_SHADE')
        box((0,.07,1.40),(.74,.37,.73),W)
        box((0,-.15,1.43),(.52,.09,.54),D)
        box((0,-.22,1.45),(.09,.08,.42),'Metal_OCHRE_LIGHT')
        box((0,-.23,1.51),(.30,.08,.09),'Metal_OCHRE_LIGHT')
        for side in (-1,1):
            rod((0,.05,1.95),(side*.49,.05,1.68),.31,'Shingle_BROWN',4)
        box((0,-.24,1.02),(.88,.52,.11),L)
        for x,h in [(-.29,.20),(.22,.29),(.33,.16)]:
            rod((x,-.38,1.07),(x,-.38,1.07+h),.05,C,6)
    elif name == 'stocks':
        for x in (-.88,.88):
            box((x,0,.62),(.18,.24,1.24),D)
            box((x,0,.10),(.30,.84,.20),W)
        box((0,0,1.10),(1.72,.22,.19),L)
        box((0,0,.61),(1.72,.22,.23),W)
        for x,w in [(-.63,.43),(0,.45),(.63,.43)]:
            box((x,0,.87),(w,.21,.30),L)
        box((0,.50,.40),(1.68,.37,.14),W)
        for x in (-.61,.61): box((x,.5,.18),(.14,.22,.36),D)
    elif name == 'cloth_bolts':
        for x,z,label in [(-.26,.17,'Cloth_BLUE'),(.10,.17,C),(-.05,.44,'Cloth_OCHRE')]:
            rod((x,-.60,z),(x,.60,z),.18,label,9)
            rod((x,-.67,z),(x,-.59,z),.08,W,7)
    elif name == 'cooper_frame':
        for i in range(9):
            a = i*TAU/12
            rod((.36*math.cos(a),.36*math.sin(a),.03),
                (.48*math.cos(a),.48*math.sin(a),.94),.115,W if i%3 else L,4)
        for i in range(12):
            a,c = i*TAU/12,(i+1)*TAU/12
            rod((.41*math.cos(a),.41*math.sin(a),.30),
                (.41*math.cos(c),.41*math.sin(c),.30),.055,M,5)
    elif name == 'river_punt':
        # Flat bottom, flared sides, raked ends and two transverse thwarts.
        box((0,0,.12),(3.1,.94,.18),D)
        for side in (-1,1):
            for i in range(2):
                z=.19+i*.20
                rod((-1.83,side*.57,z+.17),(-1.22,side*.65,z),.13,W,4)
                box((0,side*.65,z),(2.45,.16,.22),W if i==0 else L)
                rod((1.22,side*.65,z),(1.83,side*.57,z+.17),.13,W,4)
            box((side*1.75,0,.43),(.16,1.17,.38),L)
            box((side*.74,0,.43),(.29,1.28,.13),L)
        rod((-1.50,-.36,.51),(1.41,.34,.57),.048,L,7)
        box((-1.42,-.34,.53),(.48,.22,.08),L)
    elif name == 'shrouds':
        for x,y,h,r in [(-.13,-.31,.24,.23),(.10,.17,.22,.24)]:
            oval((x,y,h),(r,.47,h),C,8)
            oval((x,y+.37,h*.96),(.15,.17,.17),'Cloth_CREAM_SHADE',7)
            for dy in (-.20,.17):
                rod((x-r*.76,y+dy,h*1.31),(x+r*.78,y+dy,h*1.31),.046,R,6)
    elif name == 'market_pennon':
        box((-.56,0,1.30),(.15,.15,2.60),W)
        rod((-.65,0,2.56),(.66,0,2.56),.065,L,6)
        # An indigo, fork-tailed guild cloth with a broad cream band.
        for i in range(4):
            x=-.40+i*.24
            hem=1.09+.16*min(i,3-i)
            for top,bot,mat in [(2.50,2.06,'Cloth_BLUE'),(2.06,1.83,C),(1.83,hem,'Cloth_BLUE')]:
                b.box((x+.12,.045*math.cos(i*1.8),(top+bot)*.5),(.244,.085,top-bot),mat)
        b.wind_weights=lambda p,label,i: (max(0,(2.50-p.z)/1.41),max(0,(2.50-p.z)/1.41)) if label.startswith('Cloth_') else (0,0)
    elif name == 'fish_board':
        for x in (-.66,.66):
            for y in (-.30,.30): box((x,y,.39),(.13,.14,.78),W)
        box((0,0,.80),(1.74,.92,.16),L)
        for i in range(3):
            x,y=(i-1)*.48,.06*(i%2)
            oval((x,y,.96),(.14,.30,.09),M,7)
            rod((x,y+.21,.96),(x,y+.39,.96),.065,'Metal_STONE',4,.13)
            oval((x+.07,y-.17,1.02),(.04,.04,.034),I,5)
    return b
