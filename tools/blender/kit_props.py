from kit_mesh import *
from kit_yard import NAMES as YARD_NAMES, yard_prop

NAMES='well trough stall_striped stall_plain handcart barrel crate crate_slatted grain_sack basket_grain grain_spill notice_post tree_a tree_b fence_wattle fence_palisade gate drain_grate sign_bread sign_tankard bench log_pile bucket awning_linen awning_madder awning_indigo sign_fish shrub flowering_weeds wares_counter'.split() + YARD_NAMES

def vessel(b,p,r,h,mat,n=10,bulge=1.06):
    x,y,z=p
    b.loft(p,[(0,r*.83,r*.83),(h*.53,r*bulge,r*bulge),(h,r,r)],mat,n)
    for t,f in [(.15,.91),(.84,1.03)]:
        b.rod((x,y,z+t*h),(x,y,z+(t+.07)*h),r*f+.012,M if mat==W else mat,n)

def bucket(b,p,r=.175,h=.36):
    x,y,z=p
    vessel(b,p,r,h,W,8)
    b.rod((x,y,z+h),(x,y,z+h+.008),r*.8,I)
    for side in (-1,1):
        b.rod((x+side*r,y,z+h),(x,y,z+h+.18),.025,M,5)

def logs(b,p):
    x,y,z=p
    for i,(v,h) in enumerate([(-.25,.135),(0,.13),(.25,.13),(-.12,.35),(.13,.35),(0,.55)]):
        a=x-.78+.035*(i%3)
        end=x+.76-.025*(i%2)
        b.rod((a,y+v,z+h),(end,y+v,z+h),.142,D,8)
        for side,xx in [(-1,a),(1,end)]:
            for j,(r,mat) in enumerate([(.123,L),(.081,W),(.055,L),(.022,W)]):
                b.face([(xx+side*(j+1)*.002,y+v+r*math.cos(side*k*TAU/8),
                         z+h+r*math.sin(side*k*TAU/8)) for k in range(8)],mat)

def sign(b,kind,x=0,y=0,z=0):
    # The picture faces the street and reads on both sides.
    b.rod((x-.55,y,z+1.07),(x+.64,y,z+1.07),.046,M)
    b.rod((x-.55,y,z+.74),(x-.13,y,z+1.07),.043,M)
    first_link=len(b.f)
    b.wind_weights=lambda p,mat,i: (max(0,z+1.07-p.z) if i>=first_link else 0,0)
    for a in (-.3,.3): b.rod((x+a,y,z+.8),(x+a,y,z+1.07),.035,M)
    b.box((x,y,z+.52),(.9,.09,.57),'Wood_RED')
    for side in (-1,1):
        yy=y+.049*side
        paths=([ [(-.18,.67),(-.14,.37),(.10,.37),(.14,.67),(-.18,.67)],
                  [(.14,.62),(.24,.62),(.22,.46),(.12,.46)], [(-.17,.70),(-.08,.74),(0,.7),(.09,.73),(.14,.69)] ]
               if kind=='tankard' else [[(-.31,.46),(-.28,.56),(-.12,.65),(.12,.66),(.28,.58),(.31,.46),(.21,.42),(-.24,.42),(-.31,.46)],
                 [(-.11,.61),(-.17,.53)],[(.03,.63),(-.04,.54)],[(.17,.61),(.10,.53)]])
        if kind == 'fish':
            paths = [[(-.29,.52),(-.13,.64),(.08,.62),(.18,.53),(.08,.44),(-.14,.42),(-.29,.52)],
                     [(.17,.53),(.29,.63),(.29,.42),(.17,.53)], [(-.12,.57),(-.10,.55)]]
        for path in paths:
            for (a,c),(d,e) in zip(path,path[1:]):
                b.rod((x+a,yy,z+c),(x+d,yy,z+e),.019,'Ink_CREAM',5)

def shop_awning(b, name):
    width = 2.30
    variant = ('awning_linen','awning_madder','awning_indigo').index(name)
    depth = (1.25,1.37,1.48)[variant]
    drop = depth*math.tan(math.radians(25))
    for x in (-width/2, width/2):
        b.rod((x, 0, 1.12), (x, -depth, 2.26-drop), .047, D, 6)
        b.rod((x, 0, 2.21), (x, -depth, 2.26-drop), .04, W, 6)

    def cloth(u,t,lift=0):
        # The middle wall tie fans out towards the lip. The outer corners
        # remain tensioned while the unsupported cloth between them hangs low.
        tie = (.37,.54,.43)[variant] + .15*t
        f = u/tie if u < tie else (1-u)/(1-tie)
        swag = (math.cosh(1.6*(2*f-1))-1)/(math.cosh(1.6)-1)
        sag = (.13+.09*t)*(1-swag) + .20*t*math.sin(math.pi*u)
        return ((u-.5)*width,-depth*t,2.26-drop*t-sag-.09*math.sin(math.pi*t)+lift)

    first_panel=len(b.f)
    def awning_weight(p,label,i):
        if i<first_panel or p.z<1: return (0,0)
        t=min(1,max(0,-p.y/depth))
        across=max(0,1-abs(2*p.x/width))
        return (t*(1-t+t*math.sin(across*math.pi/2)),t)
    b.wind_weights=awning_weight
    for col in range(12):
        u,v = col/12,(col+1)/12
        striped = variant == 1 and col//2 % 2 == 0
        base = RED if striped else ('Cloth_BLUE' if variant == 2 else 'Cloth_LINEN')
        shade = 'Cloth_RED_DARK' if striped else ('Cloth_BLUE_DARK' if variant == 2 else 'Cloth_CREAM_SHADE')
        for j in range(4):
            t,r = j/4,(j+1)/4
            b.face([cloth(u,t),cloth(u,r),cloth(v,r),cloth(v,t)],base)
            if col in (0,11) or (variant == 1 and col%2 == 0):
                edge = v-.009 if col == 11 else u
                b.face([cloth(edge,t,.007),cloth(edge,r,.007),cloth(edge+.009,r,.007),cloth(edge+.009,t,.007)],shade)
        left,right = cloth(u,1),cloth(v,1)
        lip = [(x,y-.012,z-.095) for x,y,z in (left,right)]
        b.face([left,lip[0],lip[1],right],shade)
        b.rod(left,right,.014,D,5)

    # Short tapered curves converge on the four bracket ends and middle tie.
    for u,t,du,dt in ((0,0,.29,.64),(0,0,.38,.32),(1,0,-.36,.54),
                      (1,0,-.21,.72),(0,1,.23,-.36),(1,1,-.30,-.32),
                      ((.37,.54,.43)[variant],0,.12,.42)):
        for j in range(4):
            a,c = j/4,(j+1)/4
            def mark(f,edge):
                return cloth(u+du*f+edge*.020*(1-f),t+dt*f**1.32,.031)
            stroke = [mark(a,0),mark(c,0),mark(c,1),mark(a,1)]
            b.face(stroke if dt>0 else stroke[::-1],'Cloth_BLUE_DARK' if variant==2 else 'Cloth_BROWN_LIGHT')
    # Each diagonal slack fold curls downward between a corner and the low
    # middle of the sheet. Taper the shade away before the two folds meet.
    for corner,reach in ((0,.46),(1,-.37)):
        for j in range(8):
            def ribbon(k,lower):
                f = k/8
                t = .18 + .64*f + .10*math.sin(math.pi*f) + lower*.027*math.sin(math.pi*f)
                return cloth(corner+reach*f,t,.030)
            stroke = [ribbon(j,0),ribbon(j,1),ribbon(j+1,1),ribbon(j+1,0)]
            b.face(stroke if reach>0 else stroke[::-1],
                   'Cloth_BLUE_DARK' if variant==2 else 'Cloth_BROWN_LIGHT')
    if variant == 0:
        for u,t in ((.31,.76),(.79,.30)):
            b.face([cloth(u+x,t+y,.014) for x,y in ((0,0),(.02,.027),(.053,.012),(.035,-.014))],'Cloth_BROWN_LIGHT')
    # Individual pen strokes let the paving show through the cast shadow.
    for n in range(14):
        x = -1.06 + n*.155
        y = -.25 - .15*math.cos(n*1.8)
        b.face([(x,y,.078),(x-.25,y-1.05,.078),(x-.230,y-.95-.10*math.sin(n),.078),
                (x+.027,y,.078)], 'Ink_BROWN_LIGHT')


def prop(name):
    b=Batch()
    box,rod,oval=b.box,b.rod,b.oval
    rng=random.Random(name)
    if name in YARD_NAMES:
        return yard_prop(b, name)
    if name.startswith('awning_'):
        shop_awning(b, name)
    elif name=='wares_counter':
        for x in (-.71,.71):
            for y in (-.29,.29): box((x,y,.41),(.10,.11,.82),D)
            box((x,0,.35),(.08,.65,.09),L)
        for i in range(4): box((0,(i-1.5)*.20,.86),(1.68,.194,.10),L if i%3 else W)
        for x in (-.42,.43):
            b.loft((x,0,.91),[(0,.30,.24),(.11,.37,.30)],'Wicker_OCHRE',10)
            for i in range(5):
                a=i*TAU/5
                xx,yy=x+.19*math.cos(a),.14*math.sin(a)
                if x<0:
                    oval((xx,yy,1.035),(.12,.16,.08),'Cloth_OCHRE',6)
                    b.face([(xx-.056,yy-.045,1.095),(xx+.042,yy+.045,1.10),(xx+.039,yy+.062,1.10)],'Ink_CREAM_SHADE')
                else:
                    oval((xx,yy,1.045),(.11,.10,.095),'Leaf_RED',6)
    elif name=='shrub':
        for x,y,h,r in [(-.52,.04,.45,.56),(.13,.15,.66,.72),(.66,-.13,.34,.45),(-.16,-.37,.32,.44)]:
            oval((x,y,h),(r,r*.84,h),G if h>.4 else GD,8)
    elif name=='flowering_weeds':
        for i in range(13):
            x,y = rng.uniform(-.55,.55),rng.uniform(-.2,.2)
            h = rng.uniform(.16,.37)
            for angle in (0,2.1,4.2):
                dx,dy = math.cos(angle),math.sin(angle)
                b.face([(x,y,0),(x+.12*dx-.045*dy,y+.12*dy+.045*dx,h*.6),
                        (x+.22*dx,y+.22*dy,h),(x+.12*dx+.045*dy,y+.12*dy-.045*dx,h*.6)],G)
            if i%3==0:
                rod((x,y,0),(x,y,h),.018,GD,4)
                oval((x,y,h),(.065,.065,.04),'Leaf_OCHRE_LIGHT',5)
    elif name=='well':
        for j in range(2):
            for i in range(12):
                a=(i+j*.5)*TAU/12+.009
                c=a+TAU/12-.035
                def stone(r,t,z):
                    return (r*math.cos(t),r*math.sin(t),z)
                low,high=j*.5,(j+1)*.5-.015
                for k in range(3):
                    u=a+k*TAU/36
                    v=u+TAU/36
                    b.face([stone(1.1,u,j*.5),stone(1.1,v,j*.5),
                            stone(1.1,v,high),stone(1.1,u,high)],'Plaster_STONE',
                           [(k/3,0),((k+1)/3,0),((k+1)/3,1),(k/3,1)])
                for u,v in [(a,(a+c)/2),((a+c)/2,c)]:
                    if j:
                        b.face([stone(1.1,u,high),stone(1.1,v,high),
                                stone(.81,v,high),stone(.81,u,high)],'Plaster_OCHRE_LIGHT')
                if j:
                    b.face([stone(.81,c,low),stone(.81,a,low),stone(.81,a,high),stone(.81,c,high)],D)
                    # Recessed mortar closes the narrow radial joint.
                    b.face([stone(1.09,c,high-.005),stone(1.09,c+.035,high-.005),
                            stone(.815,c+.035,high-.005),stone(.815,c,high-.005)],D)
        cap = len(b.f) + 1  # rod emits its bottom and top caps first
        rod((0,0,.52),(0,0,.65),.86,I,24)
        b.labels[cap] = 'Water_INK'
        b.face_uvs[cap] = [(.5+b.v[i][0]/1.72,.5+b.v[i][1]/1.72) for i in b.f[cap]]
        # The submerged liner keeps the original timber bounds: Godot packs
        # the bucket and uprights relative to this same material surface.
        b.face([(.674*math.cos(i*TAU/12),.674*math.sin(i*TAU/12),.64)
                for i in range(12)], W)
        for x in (-.94,.94): box((x,0,1.34),(.19,.19,1.32),W)
        rod((-1.09,0,1.94),(1.09,0,1.94),.115,L)
        rod((-.12,0,1.94),(.13,0,1.94),.14,R)
        rod((0,0,1.94),(0,0,1.27),.034,R)
        bucket(b,(0,0,.74))
        # Open staves and a narrow end-grain rim around the dark interior.
        for i in range(9):
            a,c=i*TAU/9,(i+1)*TAU/9
            def stave(t,r,h):
                return (-.72+r*math.cos(t),-1.09+r*math.sin(t),h)
            b.face([stave(a,.18,0),stave(c,.18,0),stave(c,.23,.4),stave(a,.23,.4)],W if i%3 else L)
            b.face([stave(a,.23,.4),stave(c,.23,.4),stave(c,.19,.4),stave(a,.19,.4)],L)
            b.face([stave(a,.19,.4),stave(c,.19,.4),stave(c,.16,.29),stave(a,.16,.29)],D)
        b.face([stave(j*TAU/9,.16,.29) for j in range(9)],I)
        for i in range(5):
            a=i*TAU/5+.24
            for turn in (-.62,0,.62):
                tx,ty=math.cos(a+turn),math.sin(a+turn)
                x,y=1.07*math.cos(a),1.07*math.sin(a)
                b.face([(x,y,.06),(x+.17*tx+.07*ty,y+.17*ty-.07*tx,.17),
                        (x+.34*tx,y+.34*ty,.25),(x+.17*tx-.05*ty,y+.17*ty+.05*tx,.19)],G if turn else GD)
    elif name=='trough':
        for y in (-.255,.255):
            for j in range(3): box((0,y,.08+j*.17),(2,.09,.155),W)
            for x in (-.94,.94): box((x,y,.27),(.16,.17,.54),L)
        for x in (-.95,.95): box((x,0,.25),(.1,.45,.5),L)
        b.face([(-.92,-.225,.38),(.92,-.225,.38),(.92,.225,.38),(-.92,.225,.38)],
               BLUE, [(0,0),(1,0),(1,1),(0,1)])
    elif name.startswith('stall'):
        for x in (-1.23,1.23):
            for y in (-.43,.73): rod((x,y,0),(x,y,2.15),.056,W,6)
        box((0,-.28,.82),(2.44,1,.15),L)
        for x in (-1,1):
            for y in (-.3,.5): box((x,y,.4),(.12,.12,.8),W)
        first_panel=len(b.f)
        def canopy_weight(p,label,i):
            if i<first_panel or p.z<1.85: return (0,0)
            t=min(1,max(0,(.8-p.y)/1.23))
            hem=max(0,min(1,(-.43-p.y)/.02))
            return (max(hem*.8,math.sin(math.pi*t)*max(0,1-(abs(p.x)/1.3)**4)),t)
        b.wind_weights=canopy_weight
        for i in range(7):
            x=-1.3+2.6*i/7
            color=(RED if i%2==0 else C) if name=='stall_striped' else 'Cloth_BLUE'
            profile=[(-.45,1.97+(.055 if i%2 else 0)),(-.43,2.15),(-.05,2.04),(.42,2.13),(.8,2.2)]
            for (y,h),(v,k) in zip(profile,profile[1:]):
                # The cloth droops between seams. Both ink and the lighter plane
                # follow that same profile, including the overhanging hem.
                mid=x+.18+.036*math.sin(3*y+i)
                end=x+.18+.036*math.sin(3*v+i)
                sag=.050+.015*math.sin(i)
                b.face([(x,y,h),(mid,y,h-sag),(end,v,k-sag),(x,v,k)],color)
                b.face([(mid,y,h-sag),(x+2.6/7,y,h),(x+2.6/7,v,k),(end,v,k-sag)],color)
                if y>-.45 and (name=='stall_plain' or i%2==0):
                    b.face([(mid,y,h-sag+.012),(mid+(.079 if name=="stall_plain" else .033),y,h-sag+.019),
                            (end+(.056 if name=="stall_plain" else .011),v,k-sag+.014),(end,v,k-sag+.012)],
                           'Cloth_BLUE_DARK' if name=='stall_plain' else 'Cloth_RED_DARK')
            hem=profile[0][1]
            b.face([(x,-.453,hem),(x+2.6/7,-.453,hem),(x+2.6/7,-.453,hem+(.085 if name=='stall_plain' else .032)),
                    (x,-.453,hem+(.079 if name=='stall_plain' else .027))],D)
        last_panel=len(b.f)
        b.wind_weights=lambda p,mat,i: canopy_weight(p,mat,i) if i<last_panel else (0,0)
        box((.58,-.52,.91),(.91,.50,.07),'Cloth_BLUE')
        b.face([(.14,-.775,.94),(1.02,-.775,.94),(.96,-.79,.66),(.48,-.79,.61),(.14,-.79,.72)],'Cloth_BLUE')
        for i in range(3):
            x=(i-1)*.78
            if name=='stall_plain':
                for y in (-.74,-.06): box((x,y,.99),(.74,.055,.2),W)
                for xx in (-.34,.34): box((x+xx,-.40,.99),(.06,.68,.2),L)
            else: b.loft((x,-.46,.90),[(0,.26,.21),(.13,.35,.29)],'Wicker_OCHRE',8)
            for k in range(5):
                a=k*TAU/5
                xx,yy=x+.17*math.cos(a),-.46+.12*math.sin(a)
                if i==0:
                    b.loft((xx,yy,1.04),[(-.046,.052,.051),(.025,.10,.098),(.095,.056,.054)],'Leaf_RED',5)
                    b.face([(xx,yy,1.139),(xx+.019,yy+.024,1.152),(xx+.053,yy+.02,1.142)],GD)
                elif i==1:
                    b.loft((xx,yy,1.05),[(-.045,.057,.12),(.02,.079,.15),(.075,.045,.10)],'Cloth_OCHRE',5)
                    b.face([(xx-.036,yy-.05,1.126),(xx+.027,yy-.018,1.126),(xx+.036,yy-.01,1.126),(xx-.031,yy-.033,1.126)],'Ink_CREAM_SHADE')
                else:
                    for n in range(5):
                        ang=n*TAU/5+a
                        dx,dy=.11*math.cos(ang),.11*math.sin(ang)
                        b.face([(xx,yy,1.03),(xx+dx*.6-dy*.25,yy+dy*.6+dx*.25,1.12),
                                (xx+dx,yy+dy,1.19),(xx+dx*.6+dy*.25,yy+dy*.6-dx*.25,1.13)],G if n%2 else GD)
        if name=='stall_striped':
            rod((-.92,-.62,.34),(-.92,-.62,.42),.19,L)
            for i in range(3):
                x,y=.12*math.cos(i*TAU/3)-.92,.12*math.sin(i*TAU/3)-.62
                rod((x,y,0),(x,y,.34),.034,W,5)
    elif name=='handcart':
        for i in range(5): box(((i-2)*.162,.23,.47),(.154,1.48,.1),L)
        for i in range(5):
            x=(i-2)*.162+.03*math.sin(i)
            b.face([(x,-.4+.1*(i%2),.522),(x+.016,-.26,.522),
                    (x+.009,.36,.522),(x-.008,.76-.07*i,.522)],W)
        for x in (-.39,.39):
            box((x,.23,.69),(.08,1.5,.45),W)
            rod((x,-1.16,.30),(x,.94,.47),.056,L)
        for y in (-.48,.95): box((0,y,.69),(.8,.07,.45),L)
        rod((-.52,.26,.4),(.52,.26,.4),.07,D)
        for x in (-.5,.5):
            for i in range(12):
                a,c=i*TAU/12,(i+1)*TAU/12
                end=(x,.26+.36*math.cos(a),.4+.36*math.sin(a))
                rod(end,(x,.26+.36*math.cos(c),.4+.36*math.sin(c)),.044,D,5)
                if i%2==0: rod((x,.26,.4),end,.034,L,5)
    elif name=='barrel':
        vessel(b,(0,0,0),.30,.9,W,12,1.16)
        rod((0,0,.90),(0,0,.91),.26,L,12)
        for x in (-.13,-.02,.105):
            extent=math.sqrt(.245**2-x*x)
            b.face([(x,-extent,.913),(x+.012,-extent,.913),
                    (x+.018,extent*.32,.913),(x+.007,extent,.913)],D)
        for i in range(12):
            a=i*TAU/12
            b.face([(r*math.cos(t),r*math.sin(t),z) for r,t,z in
                    [(.26,a,.14),(.35,a,.477),(.31,a,.77),(.35,a+.033,.477)]],D)
    elif name.startswith('crate'):
        open_slats=name.endswith('slatted')
        h,d=(.60,.70) if open_slats else (.9,.9)
        for x in (-.405,.405):
            for y in (-(d-.09)/2,(d-.09)/2): box((x,y,h/2),(.09,.09,h),D)
        for j in range(3):
            z=h*(j+.5)/3
            for y in (-d/2+.03,d/2-.03): box((0,y,z),(.90,.06,h*(.22 if open_slats else .32)),L)
            for x in (-.42,.42): box((x,0,z),(.06,d-.12,h*(.22 if open_slats else .32)),W)
        box((0,0,.045 if open_slats else h-.06),(.82,d-.06,.09),W)
        if not open_slats:
            for x in (-.36,.36):
                for y in (-.35,.35): rod((x,y,h+.025),(x,y,h+.043),.026,M,5)
            for side in (-1,1):
                rod((-.39,-.37*side,h-.015),(.39,.37*side,h-.015),.065,L,4)
                rod((-.39,-.44,h/2-.37*side),(.39,-.44,h/2+.37*side),.059,L,4)
    elif name in ('basket_grain','grain_sack'):
        sack=name=='grain_sack'
        h=.8 if sack else .38
        mat='Cloth_CREAM_SHADE' if sack else 'Wicker_OCHRE'
        b.loft((0,0,0),[(0,.2,.18),(.2,.30,.27),(h*.77,.26,.23),(h,.27,.235)],mat,12)
        if sack:
            b.loft((0,0,h-.16),[(0,.29,.24),(.16,.075,.07),(.25,.15,.11)],mat,10)
            rod((0,0,h-.01),(0,0,h+.025),.095,R,10)
            return b
        b.loft((0,0,h),[(0,.25,.216),(.035,.21,.17),(.055,.075,.065)],'Cloth_OCHRE_LIGHT',12)
        for i in range(17):
            a=rng.random()*TAU
            r=.17*math.sqrt(rng.random())
            oval((r*math.cos(a),r*math.sin(a),h+.053-.08*r),(.026,.019,.02),'Cloth_OCHRE_LIGHT',4)
    elif name=='grain_spill':
        for i in range(47):
            x,y=rng.uniform(-.57,.55),rng.uniform(-.38,.38)
            b.loft((x,y,0),[(0,.028,.014),(.023,.02,.009)],'Cloth_OCHRE_LIGHT',4)
        # Flattened wicker mouth and fan of split reeds keep the scrap spot walkable.
        for i in range(12):
            a,c=i*TAU/12,(i+1)*TAU/12
            p=(-.18,.04+.19*math.cos(a),.024+.018*math.sin(a))
            q=(-.18,.04+.19*math.cos(c),.024+.018*math.sin(c))
            rod(p,q,.006,'Wicker_BROWN',4)
            b.face([p,q,(-.55,.04+.11*math.cos(c),.02+.01*math.sin(c)),(-.55,.04+.11*math.cos(a),.02+.01*math.sin(a))],'Wicker_OCHRE')
    elif name=='notice_post':
        box((0,0,1),(.18,.18,2),W)
        box((0,-.08,1.52),(.83,.13,.86),L)
        box((-.04,-.155,1.52),(.52,.03,.65),C)
        for size in [(.083,.03,.34),(.3,.03,.08)]: box((-.04,-.18,1.54),size,RED)
        for s in (-1,1):
            b.face([(-.52,0,2.2),(.52,0,2.2),(.52,s*.26,2.02),(-.52,s*.26,2.02)],W)
    elif name.startswith('tree'):
        rod((0,0,0),(.14,.06,1.22),.34,W,8,.24)
        rod((.14,.06,1.22),(-.19,.02,2.73),.24,W,8,.14)
        for i in range(7):
            a=(i+rng.uniform(-.2,.2))*TAU/7
            x,y=math.cos(a),math.sin(a)
            if name=='tree_b':
                x=x*1.12+.13
                y=y*.90
            rod((0,0,1.45),(x*.95,y*.95,2.72),.15,W,5,.09)
            rod((x*.57,y*.57,.05),(0,0,.36),.075,W,4,.18)
            oval((x*1.03,y*1.03,2.97+rng.uniform(-.22,.19)),(.85,.82,.80),GD if i%3==0 else G,5)
            for side in (-1,1):
                a=i*TAU/7 + side*.29
                tip=(1.77*math.cos(a),1.69*math.sin(a),3.21)
                b.face([(x*.92,y*.92,3.46),(tip[0]+y*.15,tip[1]-x*.15,3.17),tip,
                        (tip[0]-y*.17,tip[1]+x*.17,3.18)],G if side<0 else GD)
        for i in range(4):
            a=i*TAU/4+(.92 if name=='tree_b' else .3)
            x=.68*math.cos(a)
            y=.62*math.sin(a)
            if name=='tree_b':
                x=.32+x*1.12
                y*=.78
            oval((x,y,3.63+rng.uniform(-.13,.08)),(.91,.86,.79),GD if name=='tree_b' and i==1 else G,6)
    elif name.startswith('fence') or name=='gate':
        if name=='fence_wattle':
            for i in range(5):
                x=(i-2)*.475
                h=1.02+.10*(i%2)
                rod((x,0,0),(x,.03,h),.102,W,7)
                rod((x,.03,h),(x,.03,h+.025),.103,L,5)
            rod((-.99,.025,.89),(.99,.025,.91),.082,L,7)
            for j in range(6):
                verts=[]
                for i in range(9):
                    x=(i-4)*.2375
                    y=.13*math.cos(math.pi*i/2+j*math.pi)
                    h=.12+j*.125+.024*math.sin(i*1.9+j*.28)
                    for k in range(4):
                        a=TAU*(k+.5)/4
                        verts.append((x,y+.067*math.cos(a),h+.053*math.sin(a)))
                faces=[(4*i+k,4*i+(k+1)%4,4*i+4+(k+1)%4,4*i+4+k) for i in range(8) for k in range(4)]
                b.mesh(verts,faces,L if j%2 else W)
            for i in range(6): oval((-.85+i*.13,-.13,.18+.08*i),(.12,.07,.10),G,4)
        elif name=='gate':
            for x in (-.91,.91): box((x,0,.69),(.18,.21,1.38),W)
            for i in range(8): box(((i-3.5)*.2,0,.63),(.194,.12,1.08),L)
            for z in (.21,1.04): box((0,-.10,z),(1.58,.10,.12),W)
            rod((-.71,-.09,.23),(.71,-.09,1.04),.075,W,4)
            for i in range(8):
                a,c=i*TAU/8,(i+1)*TAU/8
                rod((.6+.066*math.cos(a),-.19,.72+.066*math.sin(a)),(.6+.066*math.cos(c),-.19,.72+.066*math.sin(c)),.018,M,5)
        else:
            for i in range(9):
                x=(i-4)*.221
                h=1.07+rng.random()*.17
                rod((x,0,0),(x,0,h),.12,W if i%2 else L,6)
                rod((x,0,h),(x+.025,0,h+.21),.12,L,6,.008)
            for z in (.34,.85): rod((-.98,-.11,z),(.98,-.11,z),.043,R)
        if name != 'fence_wattle':
            for i in range(7):
                z=.09 + .1*i
                x=-.86 + .07*math.sin(i)
                side=(-1)**i
                b.face([(x,-.13,z),(x+.09*side,-.17,z+.02),(x+.15*side,-.20,z+.10),
                        (x+.04*side,-.14,z+.07)],G if i%3 else GD)
    elif name=='drain_grate':
        box((0,0,.035),(.8,.6,.07),S)
        box((0,0,.073),(.64,.45,.018),I)
        for i in range(5): box(((i-2)*.125,0,.091),(.045,.45,.032),M)
    elif name.startswith('sign'): sign(b,name.split('_')[1],z=-.235)
    elif name=='bench':
        for y in (-.105,.105): box((0,y,.46),(1.6,.196,.10),L)
        for x in (-.59,.59): box((x,0,.21),(.13,.34,.42),W)
        box((0,0,.23),(1.22,.09,.1),W)
    elif name=='log_pile':
        logs(b,(0,0,0))
        # Stack slightly askew so the cut rings also read from the south.
        angle=.31
        b.v=[(.95*(x*math.cos(angle)-y*math.sin(angle)),
              .74*(x*math.sin(angle)+y*math.cos(angle)),z) for x,y,z in b.v]
    elif name=='bucket': bucket(b,(0,0,0))
    return b
