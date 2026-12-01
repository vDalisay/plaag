from kit_mesh import *
from kit_props import logs, sign

HEIGHTS={'gabled_house_1':2.9,'gabled_house_2':5.8,'cottage':2.4,'inn':2.9,'warehouse':3.2,'workshop':2.9}
ROOFS={
    'cottage':['Thatch_OCHRE','Thatch_OCHRE','Thatch_OCHRE_LIGHT'],
    'inn':['Shingle_BROWN','Tile_RED','Tile_RED'],
    'warehouse':['Shingle_BROWN_DARK']*3,'workshop':['Shingle_BROWN']*3,
}
def building(name,root):
    b=Batch()
    h=HEIGHTS[name]
    w=9 if name=='warehouse' else 6
    tall=name=='gabled_house_2'
    # Recess the lower front so the jettied upper storey fits the specified footprint.
    front=-1.55 if tall else -2
    dx=-.58 if name!='warehouse' else 0
    width=2.35 if name=='warehouse' else .96
    back=front+.34
    b.box((0,(2+back)/2,.23),(w,2-back,.46),S)
    for a,c in [(-w/2,dx-width/2-.10),(dx+width/2+.10,w/2)]:
        b.box(((a+c)/2,(front+back)/2,.23),(c-a,back-front,.46),S)
    foundation_vertices=len(b.v)
    b.box((0,(2+front)/2,(h+.36)/2),(w-.16,2-front-.16,h-.36),P)
    if tall: b.box((0,0,4.35),(w-.09,3.91,2.9),P)
    for y in (front+.06,1.92):
        for i in range(5):
            x=(w-.18)*(i/4-.5)
            b.box((x,y,(h+.39)/2),(.16,.13,h-.39),W)
        for z in (.47,h-.10): b.box((0,y,z),(w,.16,.18),W)
    for side in (-1,1):
        x=side*(w/2-.08)
        for y in (-.85,.85):
            b.box((x,y,h*.51),(.14,.17,h*.96),W)
        b.rod((x,-1.85,.48),(x,-.9,2.20),.10,W,4)
        for z in (.48,h-.08): b.box((x,0,z),(.15,3.95,.15),W)
        gable=1.04 if name=='cottage' else 1.65
        b.face([(x,-2,h-.12),(x,2,h-.12),(x,0,h+gable)],P)
        b.box((x,0,h+gable/2),(.14,.19,gable),W)
    if tall:
        for i in range(7):
            x=(i-3)*.95
            b.box((x,-1.77,2.84),(.18,.46,.19),D)
            b.box((x,-1.94,4.35),(.14,.12,2.9),W)
        b.box((0,-1.93,2.97),(w,.14,.18),W)
        for x in (-2.7,.14,2.05):
            b.rod((x,-1.96,3.13),(x+.62,-1.96,4.15),.09,W,4)
    b.box((dx,front,1.02),(width+.20,.11,2.04),D)
    for i in range(6):
        x=dx+width*((i+.5)/6-.5)
        b.box((x,front-.059,.97),(width/6-.012,.07,1.92),L if i%3==1 else W)
    for z in (.38,1.52):
        for side in ((-1,1) if name=='warehouse' else (1,)):
            b.box((dx+side*width*.26,front-.11,z),(width*.43,.055,.085),M)
    empty('Door',(dx,front-.095+.22,0)).parent=root
    def window(x,y,z):
        b.box((x,y,z),(.97,.12,.94),D)
        for s in (-1,1):
            b.box((x+s*.218,y-.074,z),(.395,.065,.74),L)
            b.rod((x+s*.22-.15,y-.12,z-.28),(x+s*.22+.15,y-.12,z+.26),.049,W,4)
        b.box((x,y-.08,z-.46),(1.05,.22,.12),W)
    window(1.72,front,1.58)
    window(-1.74,-1.96 if tall else front,4.38 if tall else 1.55)
    for s in (-1,1):
        b.rod((s*(w/2-.16),front,2.38),(s*(w/2-.87),front,1.52),.088,W,4)
    for i in range(10):
        x=(i%5)*.21+(-2.89 if i<5 else 1.62)
        b.oval((x,front-.30,.18+.05*math.sin(i)),(.16,.13,.16),G if i%3 else GD,5)
    cx=w/2-.84
    cy=.49
    top=h+2.28
    brick='Stone_RED_DARK' if name=='workshop' else S
    b.box((cx,cy,h+1.05),(.56,.62,2.10),brick)
    b.box((cx,cy,top-.11),(.71,.77,.22),brick)
    b.box((cx,cy,top+.003),(.44,.48,.014),I)
    empty('Chimney',(cx,cy,top+.01)).parent=root
    if name=='inn':
        b.box((-1,3,.23),(4,2,.46),S)
        b.box((-1,2.97,(h+.4)/2),(3.88,1.98,h-.4),P)
        for x in (-2.91,.91):
            for y in (2.05,3.91): b.box((x,y,h/2),(.16,.16,h),W)
        badge=Batch()
        sign(badge,'tankard',-2.40,front+.06,1.08)
        badge.finish('Sign',root)
        b.rod((-2.91,front+.07,2.15),(-2.91,front-.16,2.15),.055,M)
    elif name=='gabled_house_1':
        pile=Batch()
        logs(pile,(0,0,0))
        b.mesh([(3.41-y,x-.61,z) for x,y,z in pile.v],pile.f,W)
        b.labels[-len(pile.labels):]=pile.labels
        b.face([(3,-1.51,.79),(3,.3,.79),(3.79,.3,.65),(3.79,-1.51,.65)],W)
    elif name=='warehouse':
        b.face([(-1.54,-1.97,2.41),(1.54,-1.97,2.41),(1.54,-2.71,2.18),(-1.54,-2.71,2.18)],L)
        for x in (-1.32,1.32): b.rod((x,-1.96,1.71),(x,-2.15,2.35),.070,W,4)
    elif name=='workshop':
        for y in (-1.48,1.88): b.box((5.07,y,1.03),(.17,.18,2.06),W)
        for i in range(10):
            y=-1.59+i*.359
            b.face([(2.98,y,2.76),(5.2,y,2.08),(5.2,y+.358,2.08),(2.98,y+.358,2.76)],L if i%4 else W)
        b.rod((4.25,-1.70,0),(4.25,-1.70,.5),.26,W,9)
        b.box((4.25,-1.70,.62),(.32,.23,.24),M)
        b.box((4.25,-1.70,.78),(.54,.28,.13),M)
        b.rod((4.50,-1.70,.79),(4.76,-1.70,.81),.11,M,5,.025)
        logs(b,(4.03,.85,0))
    # Recess street joinery within the stone footprint, including shutters
    # and their sills. Leave the masonry and street threshold in place.
    for i in range(foundation_vertices,len(b.v)):
        x,y,z=b.v[i]
        if y<0:
            y+=.22*min(1,-y)
        b.v[i]=(x,y,z)
    b.finish('Timberwork',root)
    for year in range(3): roof(name,w,h,year).finish('Roof_Y'+str(year),root)

def roof(name,w,h,year):
    b=Batch()
    cottage=name=='cottage'
    mat=ROOFS.get(name,['Shingle_BROWN_DARK','Tile_BLUE','Tile_BLUE'])[year]
    half=w/2+(.45 if cottage else .27)
    depth=2.5 if cottage else 2.32
    ridge=h+1.81
    def point(x,t,s,lip=0):
        sag=[.14,.045,0][year]*(1-(x/half)**2)*(1-t*.5)
        uneven=(.039*math.sin(4.8*x)+.023*math.cos(8*x)) if cottage else (.048-.012*year)*math.sin(x*9)
        curve=.59*math.sin(t*math.pi) if cottage else 0
        edge=(abs(x)/half)**5
        hood=.13*edge if cottage else 0
        fringe = (.059*math.sin(x*5.7+.5)+.025*math.cos(12.3*x)) * t**3 if cottage else 0
        return (x*(1-(.34-.24*t)*edge) if cottage else x,
                s*(depth*t+fringe+min(0,uneven)*t**3-(.34*t*edge if cottage else 0)),
                ridge-(ridge-h+.18)*t+curve-sag+uneven*t*t+lip-hood)
    verge=(.072,"Wood_CREAM_SHADE",6)
    back_mat = {"Tile_BLUE": "Tile_STONE", "Tile_RED": "Tile_OCHRE"}.get(mat, mat)
    for s in (-1,1):
        nx=26 if cottage else 11
        rows=7 if cottage else 6
        for j in range(rows):
            t,u=j/rows,(j+1)/rows
            segments=nx
            for i in range(segments):
                x,v=half*(2*i/segments-1),half*(2*(i+1)/segments-1)
                a,c=point(x,t,s),point(v,t,s)
                lip = .045 if j == rows-1 else 0
                d,e=point(v,u,s,lip),point(x,u,s,lip)
                if j==rows-1 and not cottage:
                    # Hand-split ends vary slightly in length along the final course.
                    slip=.024+.024*math.sin(i*13.2+year)
                    d=(d[0],d[1]+s*slip,d[2]-slip)
                    e=(e[0],e[1]+s*slip,e[2]-slip)
                verts = [a,c,d,e] if s == 1 else [e,d,c,a]
                # The ridge belongs to both slopes. Give each face its own
                # atlas coordinate there so the back never interpolates through the front.
                uvs = None
                if mat in ("Tile_BLUE", "Tile_RED"):
                    panel = .5 if s == 1 else 0
                    uvs = [((px+5.5)/12, panel+abs(py)*1.3/8) for px,py,pz in verts]
                b.face(verts,back_mat if s == 1 else mat,uvs)
                drop=.20 if cottage and j==rows-1 else (.11 if j==rows-1 else 0)
                if j == rows-1:
                    lo,hi=point(x,u,s,-drop),point(v,u,s,-drop)
                    b.face([e,d,hi,lo],mat if cottage else D)
                    if cottage:
                        b.face([lo,hi,(hi[0],hi[1],hi[2]+.021),(lo[0],lo[1],lo[2]+.021)],D)
                        for tip in range(5):
                            root=x+(v-x)*(tip+.35)/5
                            tuft=point(root,1,s,.041)
                            fan=.047*math.sin(root*43+s)
                            reach=.095+.063*math.cos(root*27)
                            blade=[tuft,(tuft[0]+.037,tuft[1],tuft[2]),
                                    (tuft[0]+fan,tuft[1]+s*reach,tuft[2]-.16)]
                            b.face(blade if s==1 else blade[::-1],mat)
                if j == rows-1 and not cottage:
                    b.rod(e,d,.032,D,4)
                if not cottage and i == 0:
                    b.rod(a,e,*verge)
                if not cottage and i == nx-1:
                    b.rod(c,d,*verge)
        for x in (() if cottage else (-half,half)):
            b.face([point(x,0,s),point(x,1,s,.054),point(x,1,s,-.14),(x,0,ridge-.14)],mat)
    if cottage:
        for side in (-1,1):
            # Thatched hips fan straw over the gable and roll under at the eave.
            for j in range(rows):
                def hip(t,k):
                    x,y,z=point(side*half,t,1)
                    a=k*math.pi/8
                    return (x+side*(.42+.042*math.sin(5*a))*t*math.sin(a),y*math.cos(a),z+.10*t*math.sin(a))
                for k in range(8):
                    a,c=hip(j/rows,k),hip(j/rows,k+1)
                    d,e=hip((j+1)/rows,k+1),hip((j+1)/rows,k)
                    face=[a,d,e] if j==0 else [a,c,d,e]
                    uv=[(k/32,j/rows*.8),((k+1)/32,j/rows*.8),
                        ((k+1)/32,(j+1)/rows*.8),(k/32,(j+1)/rows*.8)]
                    if j==0: uv.pop(1)
                    b.face(face if side==1 else face[::-1],mat,uv if side==1 else uv[::-1])
                    if j==rows-1:
                        lip=[d,e,(e[0]-.035*side,e[1],e[2]-.17),(d[0]-.035*side,d[1],d[2]-.17)]
                        b.face(lip if side==1 else lip[::-1],mat)
                        for strand in range(5):
                            t=(strand+.5)/5
                            root=tuple(e[n]+(d[n]-e[n])*t for n in range(3))
                            angle=(k+1-t)*math.pi/8
                            reach=.10+.048*math.sin(19*angle)
                            tip=(root[0]+side*reach*math.sin(angle),root[1]+reach*math.cos(angle),root[2]-.13)
                            shoulder=(root[0]+side*.043*math.cos(angle),root[1]-.043*math.sin(angle),root[2])
                            blade=[root,shoulder,tip]
                            b.face(blade if side==1 else blade[::-1],mat)
    # A capped ridge timber projects past the upper courses.
    a,v=point(-half,0,1,.17),point(half,0,1,.17)
    def pole_z(x):
        return a[2]-.155*(1-(x/a[0])**2)
    clay = mat == "Tile_RED"
    def cap_run(start, end):
        a, v = Vector(start), Vector(end)
        count = max(1, round((v-a).length/.43))
        axis = (v-a).normalized()
        side = Vector((axis.y,-axis.x,0)).normalized()
        up = side.cross(axis)
        arc = [side*math.cos(k*math.pi/4)+up*math.sin(k*math.pi/4) for k in range(5)]
        for i in range(count):
            p, q = a.lerp(v,i/count), a.lerp(v,(i+1)/count)
            lip = p.lerp(q,.06)
            for left,right in zip(arc,arc[1:]):
                b.face([p+left*.145,lip+left*.15,lip+right*.15,p+right*.145],I)
                b.face([lip+left*.15,q+left*.165,q+right*.165,lip+right*.15],"Tile_RED_DARK")
    if clay:
        cap_run(a,v)
        for end in (a,v):
            b.oval(end,(.18,.18,.19),"Tile_RED_DARK",8)
    elif cottage:
        for i in range(6):
            x=a[0]+(v[0]-a[0])*i/6
            end=x+(v[0]-a[0])/6
            b.rod((x,0,pole_z(x)),(end,0,pole_z(end)),.135,L,8)
    else:
        b.rod(a,v,.135,"Wood_CREAM_SHADE",8)
    for end,side in ([] if clay else [(a,-1),(v,1)]):
        b.rod(end,(end[0]+side*.045,end[1],end[2]),.142,W,8)
    if cottage:
        for i in range(7):
            x=(i-3)*half/3.4
            x *= .67
            arc = [(x+.04*math.sin(t), .19*math.cos(t), pole_z(x)+.18*math.sin(t))
                   for t in [k*math.pi/6 for k in range(7)]]
            for start,end in zip(arc,arc[1:]):
                b.rod(start,end,.033,D,4)
    patch_count=(3 if cottage else 2) if year==0 else int(clay or mat.startswith("Shingle") or cottage and year==1)
    for i in range(patch_count):
        x=[-.67,.27,.60,-.24][i]*half
        if not cottage:
            # Vary the repair site from house to house and reserve a clean course around it.
            x=([.3,-.62][i] if name in ('inn','gabled_house_1','warehouse') else [-.63,.32][i])*half
        t=[.62,.41,.70,.36][i]
        s=1 if i==1 and not cottage else -1
        course_step = (4/12)/(depth*1.3) if mat.startswith("Shingle") else 1/12
        if not cottage:
            t=round(t/course_step)*course_step
        if clay:
            # Place the repair on the same UV lattice as the front tile drawing.
            for row, cols in enumerate(((0,1),(0,1,2),(1,2))):
                course = 7 + row
                tt = course*4/(17*depth*1.3)
                for col in cols:
                    xx = (38+col+.48*(course%2))*12/69-5.5
                    outline=[(0,0),(1,0),(1,.87),(.82,.98),(.30,1),(0,.88)]
                    face=[point(xx+u*12/69,tt+v*4/(17*depth*1.3),s,.035) for u,v in outline]
                    b.face(face[::-1],"Tile_CREAM_SHADE")
            continue
        patch=(['Thatch_RED','Thatch_CREAM_SHADE'] if cottage else ['Shingle_CREAM_SHADE','Shingle_BROWN_LIGHT'])[i%2]
        if not cottage:
            # A repair follows individual shingles and steps between courses.
            for row, count in enumerate((3, 4, 2) if i else (2, 4, 3)):
                for col in range(count):
                    xx=x+(col+0.45*(row%2))*.28
                    tt=t+row*course_step
                    corners=[point(xx,tt,s,.083),point(xx+.275,tt,s,.083),point(xx+.270,tt+course_step*.98,s,.088),point(xx-.007,tt+course_step*.96,s,.088)]
                    b.face(corners if s==1 else corners[::-1],patch)
                    for edge in ([point(xx,tt,s,.090),point(xx+.018,tt,s,.090),
                                  point(xx+.012,tt+course_step*.98,s,.095),point(xx-.007,tt+course_step*.98,s,.095)],
                                 [point(xx,tt+course_step*.90,s,.095),point(xx+.27,tt+course_step*.90,s,.095),
                                  point(xx+.27,tt+course_step*.98,s,.095),point(xx,tt+course_step*.98,s,.095)]):
                        b.face(edge if s==1 else edge[::-1],D)
            continue
        # Sewn cloth follows the crown through the middle as well as at the corners.
        def cloth(u,v,lift=.12):
            return point(x+u*.83-v*.035,t+.2*v+.012*u,s,lift)
        for row in range(3):
            v=row/3
            for col in range(3):
                u=col/3
                quad=[cloth(u,v),cloth(u+1/3,v),cloth(u+1/3,v+1/3),cloth(u,v+1/3)]
                b.face(quad if s==1 else quad[::-1],patch)
            for u in (0,1):
                edge=[cloth(u-.016,v,.13),cloth(u+.016,v,.13),cloth(u+.016,v+1/3,.13),cloth(u-.016,v+1/3,.13)]
                b.face(edge if s==1 else edge[::-1],D)
        for v in (0,1):
            for j in range(3):
                edge=[cloth(j/3,v-.022,.13),cloth((j+1)/3,v-.022,.13),
                      cloth((j+1)/3,v+.022,.13),cloth(j/3,v+.022,.13)]
                b.face(edge if s==1 else edge[::-1],D)
            for j in range(4):
                u=.10+j*.24
                b.rod(cloth(u,v-.045,.14),cloth(u+.04,v+.055,.15),.015,L,4)
    if name=='inn':
        # Valley lines follow the main north slope. A clipped hip closes the rear end.
        left,right,mid=-3.27,1.27,-1
        r=(mid,.01,ridge+.015)
        q=(mid,2.66,ridge+.015)
        for x in (left,right):
            verts=[r,q,(x,4.28,h-.16),(x,2.32,h-.16)]
            if x > mid: verts.reverse()
            # The right plane uses the tightly inked half of the same tile atlas.
            atlas_start = .5 if x < mid else 0
            b.face(verts,back_mat,[((y+4)/12,(atlas_start + abs(xx-mid)*1.3/8) if clay else abs(xx-mid)*1.3/4) for xx,y,z in verts])
        hip=[q,(right,4.28,h-.16),(left,4.28,h-.16)]
        b.face(hip,back_mat,[((x+5)/12,(y-2.66)*1.55/(8 if clay else 4) + (.5 if clay else 0)) for x,y,z in hip])
        for end in [r,(left,4.28,h-.16),(right,4.28,h-.16)]:
            if clay:
                cap_run(q,end)
                b.oval(end,(.15,.15,.16),"Tile_RED_DARK",8)
            else:
                b.rod(q,end,.089,mat,6)
        if clay:
            b.oval(q,(.18,.18,.19),"Tile_RED_DARK",8)
    if name=='warehouse':
        for x in (-2.66,0,2.48):
            b.box((x,0,ridge+.11),(.79,.41,.29),W)
            b.box((x,-.213,ridge+.13),(.59,.036,.12),I)
            b.box((x,0,ridge+.29),(.94,.57,.095),mat)
            if year==2:
                for dx in (-.17,0,.17): b.box((x+dx,-.23,ridge+.14),(.046,.05,.15),L)
    return b
