"""Build the F02 Cage Bearer with a folded linen hood and framed timber cage."""
from pathlib import Path
import math
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Vector, Quaternion
from character import human
from ink_beast import finish


def build():
    c=human('rat_catcher')
    # Replace the whole inherited head, including features inside the cowl.
    kept=[i for i,b in enumerate(c.weights) if b!='Head']
    lookup={old:new for new,old in enumerate(kept)}
    faces=[(tuple(lookup[i] for i in f),m) for f,m in zip(c.faces,c.indices) if f[0] in lookup]
    c.faces,c.indices=map(list,zip(*faces))
    c.verts=[c.verts[i] for i in kept]
    c.weights=[c.weights[i] for i in kept]
    # Each section runs around the hood opening. The brow slopes down to
    # a projecting centre pleat, with longer linen falls on the sides.
    # Crown, shaped brow and recessed linen veil. The last two sections
    # double back under the brim so its edge casts a real crease.
    sections=[(-.245,2.13,.105,.125),(-.145,2.145,.246,.223),
              (.048,2.143,.283,.264),(.209,2.102,.269,.229),
              (.297,2.070,.242,.183),(.243,2.055,.204,.137),
              (.26,2.035,.145,.094),(.272,2.022,.065,.043)]
    start=len(c.verts)
    c.rings([(0,y,z,w,h) for y,z,w,h in sections],'Accent','Head',14,axis='y')
    for row,(y,z,w,h) in enumerate(sections):
        for j in range(12):
            i=start+12*row+j
            x,_,height=(v/c.scale for v in c.verts[i])
            crown=max(0,(height-z)/h)
            centre=max(0,1-abs(x)/w)
            projection=(.125 if row==4 else .094 if row==3 else .015)*crown
            peak=.063*centre*crown
            if row==4: projection+=.065*centre*crown
            c.verts[i]=(x*c.scale,(y+projection)*c.scale,
                        (height+peak-projection*.79)*c.scale)
    # Shoulder mantle broadens over the sleeve heads and falls lower behind.
    start=len(c.verts)
    c.rings([(0,-.018,1.46,.526,.345),(0,-.018,1.64,.52,.35),
             (0,0,1.77,.423,.298),(0,0,1.90,.207,.188)],
            'Leather','Spine',20,.043,warp=.027)
    for i in range(start,start+18):
        x,y,z=c.verts[i]
        c.verts[i]=(x,y,z+(.22*y-.05*c.scale))
    cage=c.joint('Cage',(0,-.6,1.45),'Spine')
    def plank(a,b,w,n=4):
        c.rod(a,b,w,'Brass',cage,n=n)
    # Heavy square edge rails surround recessed, thinner lattice bars.
    front,back=-.245,-1.015
    low,high=1.48,2.23
    r=.39
    for z in (low,high):
        for y in (front,back):
            plank((-r,y,z),(r,y,z),.055)
        for x in (-r,r):
            plank((x,front,z),(x,back,z),.055)
    for x in (-r,r):
        for y in (front,back):
            plank((x,y,low),(x,y,high),.064)
    for j in range(1,5):
        f=j/5
        x=r*(2*f-1)
        y=front+(back-front)*f
        plank((x,front,high-.006),(x,back,high-.006),.025)
        plank((-r,y,high-.031),(r,y,high-.031),.025)
        for edge in (front,back):
            plank((x,edge,low),(x,edge,high),.025)
        for edge in (-r,r):
            plank((edge,y,low),(edge,y,high),.025)
    # A close-boarded floor gives the open lid a readable interior.
    for j in range(5):
        y=back+.085+j*.15
        first=len(c.verts)
        c.rings([(0,y,low-.018,.388,.073),(0,y,low+.014,.388,.073)],'Brass',cage,4)
        for k,(dx,dy) in enumerate(((r,.073),(-r,.073),(-r,-.073),(r,-.073))*2):
            idx=first+k
            c.verts[idx]=(dx*c.scale,(y+dy)*c.scale,c.verts[idx][2])
    for x in (-.16,.13):
        c.oval((x,-.63,1.59),(.12,.18,.10),'Ink',cage,6)
    for s in (-1,1):
        # Broad continuous leather bands over the mantle and down the chest.
        stations=[(.29,-.32,1.88),(.30,-.16,1.854),(.265,.005,1.867),
                  (.268,.217,1.801),(.273,.31,1.682),(.24,.329,1.53),
                  (.128,.268,1.34),(.073,.291,1.255)]
        for (ax,ay,az),(bx,by,bz) in zip(stations,stations[1:]):
            start=len(c.verts)
            c.rod((s*ax,ay,az),(s*bx,by,bz),.046,'Iron','Spine',n=4)
            # Keep ribbon edges at a consistent width over curved shoulders.
            for j,(cx,cy,cz) in enumerate(((ax,ay,az),(bx,by,bz))):
                for k,(dx,dy,dz) in enumerate(((-.045,0,0),(0,.01,.015),(.045,0,0),(0,-.01,-.015))):
                    c.verts[start+4*j+k]=((s*cx+dx)*c.scale,(cy+dy)*c.scale,(cz+dz)*c.scale)
    grip=Vector((.47,.17,1.055))
    staff=c.joint('Staff',grip,'Grip1')
    along=Vector((-.76,.59,-.20)).normalized()
    across=Vector((-.59,-.76,0)).normalized()
    def shaft(h):
        return grip+h*along
    c.rod(shaft(-.83),shaft(1.34),.042,'Brass',staff,.033,n=8)
    def hook(i):
        a=math.pi*i/8
        return shaft(1.34)+.164*((1-math.cos(a))*across+math.sin(a)*along)
    for i in range(9):
        c.rod(hook(i),hook(i+1),.033,'Brass',staff,n=6)
    return c


def region(mat,bone,p):
    if bone in ('Staff','Cage') and mat!='Ink':
        return 'Wood_BROWN_LIGHT','grain'
    if bone=='Head':
        return 'Cloth_CREAM_SHADE','hood'
    if bone=='Spine':
        if mat=='Iron':
            return 'Leather_BROWN_DARK','fold'
        if mat=='Leather' and p.z>1.30 and (p.z>1.44 or abs(p.x)>.34 or p.y<0):
            return 'Cloth_RED','fold'
        if mat in ('Cloth','Accent') and p.z<1.8:
            return ('Cloth_RED' if p.y<-.035 else 'Cloth_BLUE'),'fold'
    return mat,('fold' if mat in ('Cloth','Accent','Leather') else 'plain')


def release_staff(c):
    action=c.actions['death']
    c.arm.animation_data.action=action
    staff=c.arm.pose.bones['Staff']
    # The carried shaft is nearly horizontal. Lay its hook plane flat on release.
    level=Quaternion(Vector((-.59,-.76,0)).normalized(),-math.atan2(.20,math.hypot(.59,.76))).to_matrix()
    target=level @ staff.bone.matrix_local.to_3x3()
    for frame in range(11,20):
        bpy.context.scene.frame_set(frame)
        release=min(1,(frame-10)/6)
        local=staff.parent.matrix.to_3x3().inverted() @ target
        staff.rotation_euler=Quaternion().slerp(local.to_quaternion(),release).to_euler()
        staff.location=(0,0,0)
        bpy.context.view_layer.update()
        mesh=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
        lowest=min(v.co.z for v,b in zip(mesh.vertices,c.weights) if b=='Staff')
        staff.location=staff.parent.matrix.to_3x3().inverted() @ Vector((0,0,(.012-lowest)*release))
        for prop in ('location','rotation_euler'):
            staff.keyframe_insert(data_path=prop,frame=frame)
    c.arm.animation_data.action=c.actions['idle']
    bpy.context.scene.frame_set(0)


finish(build(),dict(Skin='Skin_SKIN',Cloth='Cloth_CREAM_SHADE',Accent='Cloth_CREAM_SHADE',
                    Leather='Cloth_BROWN_DARK',Ink='Ink_INK'),region,release_staff)
