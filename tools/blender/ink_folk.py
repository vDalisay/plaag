"""Generate M3b villagers. Lengths below use the original 1.10-scale human authoring space."""
import bpy
import math
import random
import subprocess
import sys
from pathlib import Path
from math import sin, cos, pi, radians
from mathutils import Vector, Matrix, Euler
from character import Character, human, animate, ATTACKS, ART, PREVIEW, ink_palette
from kit_mesh import COLORS

# Use the same host Pillow installation as the character contact-sheet compositor.
try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.path.append(subprocess.check_output(['python','-c','import PIL,pathlib;print(pathlib.Path(PIL.__file__).parent.parent)'],text=True).strip())
    from PIL import Image, ImageDraw

COLORS = dict(COLORS, SKIN='E2C29A')
BLUE='Cloth_BLUE'
CREAM='Cloth_CREAM'
SHADE='Cloth_CREAM_SHADE'
SAGE='Cloth_SAGE'
RED='Cloth_RED'
GOLD='Cloth_OCHRE'
HIDE='Cloth_BROWN_DARK'
SKIN='Skin_SKIN'
INK='Ink_INK'
WOOD='Wood_BROWN_LIGHT'
DARK='Wood_BROWN'
IRON='Metal_METAL'
WICKER='Wicker_OCHRE_LIGHT'
BREAD='Thatch_OCHRE'
LEAF='Leaf_SAGE'
WATER='Water_BLUE'
LIGHT='Glow_OCHRE'

def draw_atlas(name):
    """Sixteen padded UV islands. Each pattern is drawn at the scale of one garment or prop."""
    path=ART/name/(name+'_lines.png')
    atlas=Image.new('RGB',(1024,1024),'white')
    rng=random.Random(name)
    for tile in range(16):
        im=Image.new('RGB',(256,256),'white')
        d=ImageDraw.Draw(im)
        def stroke(points,w=2):
            g=rng.randrange(73,111)
            d.line(points,fill=(g,g,g),width=w)
        if tile in (0,1,2,3): # Hem rolls, whip-stitches, gathering, crown and panel seams.
            for y in (18,227):
                stroke([(x,y+2*sin(x/26)) for x in range(256)],3)
                for x in range(2,256,10):
                    stroke([(x,y+6),(x+4,y+3)])
            for x in range(12,250,32 if tile!=2 else 20):
                y=rng.randint(58,147)
                stroke([(x,224),(x+3,y+21),(x+7,y)],2)
                stroke([(x+4,218),(x+7,193)],1)
            if tile==3:
                for y in range(37,211,13):
                    stroke([(x,y+2*sin(x/8)) for x in range(256)],2)
        elif tile==4: # Split staves, grain and knots
            for x in range(0,256,32):
                stroke([(x,0),(x+2,104),(x-1,255)],3)
                stroke([(x+9,39),(x+13,79),(x+10,122)])
                d.ellipse((x+17,145,x+23,177),outline='#676767',width=2)
        elif tile==5: # Paired willow weavers alternating across uprights.
            for y in range(5,256,17):
                for x in range(-24,256,32):
                    a=x+16*((y//17)%2)
                    stroke([(a,y+3),(a+4,y),(a+26,y),(a+30,y+3)],3)
                    stroke([(a+29,y+2),(a+28,y+13)])
        elif tile==6: # Baker's curved scoring cuts.
            for y in (62,117,172):
                stroke([(55,y+24),(88,y+3),(140,y-7),(185,y-7)],5)
        elif tile==7:
            for x,y in [(83,125),(147,87),(100,174)]:
                d.arc((x-34,y-10,x+40,y+10),15,166,fill='#676767',width=3)
        elif tile==8:
            for x in range(8,248,15):
                stroke([(x+6,25),(x,118),(x+5,236)],3)
        elif tile==9:
            stroke([(127,15),(125,133),(133,235)],3)
            for y in (61,106,151):
                stroke([(67,y),(126,y+40),(193,y-8)])
        elif tile==11 and name=='town_guard': # Rows of gambeson quilting, with short needle marks.
            for x in range(6,256,18):
                stroke([(x,8),(x+2,75),(x,156),(x+1,246)],2)
                for y in range(13,245,15):
                    stroke([(x+4,y),(x+4,y+4)],1)
            stroke([(0,237),(119,239),(255,235)],3)
        elif tile==10: # Pinched crown seam. Leave the centre clear.
            for x,y in [(58,64),(174,88),(75,188)]:
                stroke([(x,y),(x+8,y+5),(x+19,y+8)],2)
                stroke([(x+1,y+5),(x+7,y+9)],1)
        atlas.paste(im,(tile%4*256,tile//4*256))
    atlas.save(path)
    return bpy.data.images.load(str(path))

class Folk(Character):
    """Loft arbitrary polygon rings with continuous UVs around sides and planar end caps."""
    def loft(self,rows,mat,bone='Spine',tile=0,closed=True,caps=(True,True)):
        if mat not in self.materials:
            rgb=ink_palette(c=tuple(bytes.fromhex(COLORS[mat.split('_',1)[1]])[i]/255 for i in range(3)))['c']
            m=bpy.data.materials.get(mat) or bpy.data.materials.new(mat)
            m.use_nodes=True
            m.diffuse_color=(*rgb,1)
            shader=m.node_tree.nodes.get('Principled BSDF')
            shader.inputs['Roughness'].default_value=1
            shader.inputs['Base Color'].default_value=(*rgb,1)
            if mat==LIGHT:
                shader.inputs['Emission Color'].default_value=(*rgb,1)
                shader.inputs['Emission Strength'].default_value=.45
            if tile!=15 or mat not in (INK,SKIN,IRON,LIGHT):
                tree=m.node_tree
                tex=tree.nodes.new('ShaderNodeTexImage')
                tex.image=self.atlas
                mix=tree.nodes.new('ShaderNodeMixRGB')
                mix.blend_type='MULTIPLY'
                mix.inputs[0].default_value=1
                mix.inputs[2].default_value=(*rgb,1)
                tree.links.new(tex.outputs['Color'],mix.inputs[1])
                tree.links.new(mix.outputs[0],shader.inputs['Base Color'])
            self.materials[mat]=m
        base=len(self.verts)
        n=len(rows[0])
        for row in rows:
            self.verts.extend(tuple(v*self.scale for v in pt) for pt in row)
            self.weights.extend([bone]*n)
        def face(indices,coords):
            self.faces.append(tuple(base+i for i in indices))
            self.indices.append(list(self.materials).index(mat))
            self.uvs.append([((tile%4+.01+.98*u)/4,1-(tile//4+.01+.98*(1-v))/4) for u,v in coords])
        for j in range(len(rows)-1):
            for i in range(n if closed else n-1):
                k=(i+1)%n
                den=n if closed else n-1
                face((j*n+i,j*n+k,(j+1)*n+k,(j+1)*n+i),[(a/den,b/(len(rows)-1)) for a,b in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]])
        if closed:
            for j,inds in [(0,list(reversed(range(n)))),(len(rows)-1,list(range(n)))]:
                if not caps[int(j!=0)]:
                    continue
                if mat.startswith('Cloth_') and tile in (0,1,2):
                    tile=10
                face([j*n+i for i in inds],[(.5+.49*cos(2*pi*i/n),.5+.49*sin(2*pi*i/n)) for i in inds])

    def shape(self,rows,mat,bone='Spine',tile=0,n=12,fold=0,warp=0,caps=(True,True)):
        rings=[]
        for x,y,z,a,b in rows:
            ring=[]
            for i in range(n):
                t=2*pi*i/n
                r=1+fold*(-1)**i
                ring.append((x+a*r*cos(t),y+b*r*sin(t),z+warp*cos(3*t+.3)))
            rings.append(ring)
        self.loft(rings,mat,bone,tile,caps=caps)

    def bulb(self,p,size,mat,bone='Spine',tile=15,n=10):
        x,y,z=p
        a,b,c=size
        first=len(self.faces)
        self.shape([(x,y,z+c*h,a*r,b*r) for h,r in [(-1,.25),(-.55,.85),(.18,1),(.76,.72),(1,.23)]],mat,bone,tile,n)
        if tile==6:
            # Score across the entire upper crust, including its sloping shoulders.
            for face in range(first,len(self.faces)):
                points=[self.verts[i] for i in self.faces[face]]
                self.uvs[face]=[((tile%4+.5+.48*(px/self.scale-x)/a)/4,
                                 1-(tile//4+.5-.48*(py/self.scale-y)/b)/4)
                                for px,py,pz in points]

    def stick(self,a,b,r,s,mat,tile=4,n=8,bone='Spine'):
        axis=(Vector(b)-Vector(a)).normalized()
        u=axis.orthogonal().normalized()
        v=axis.cross(u)
        self.loft([[Vector(p)+radius*(cos(i*2*pi/n)*u+sin(i*2*pi/n)*v) for i in range(n)] for p,radius in [(a,r),(b,s)]],mat,bone,tile)

    def box(self,p,size,mat,tile=4,tilt=0):
        a,b,c=[v/2 for v in size]
        rot=Matrix.Rotation(radians(tilt),3,'X')
        self.loft([[Vector(p)+rot@Vector((x,y,z)) for x,y in [(-a,-b),(a,-b),(a,b),(-a,b)]] for z in (-c,c)],mat,tile=tile)

    def mesh(self,rig):
        self.finish(rig)
        uv=self.obj.data.uv_layers.new(name='Pen')
        for poly,coords in zip(self.obj.data.polygons,self.uvs):
            for i,coord in zip(poly.loop_indices,coords):
                uv.data[i].uv=coord

def body(c,name):
    skirt=name in ('washerwoman','market_seller','water_carrier')
    coat=GOLD if name=='lantern_watchman' else SHADE if name=='sweeper' else BLUE
    hem=.20 if skirt else .77
    width=.54 if skirt else .44
    c.shape([(0,0,hem,width,.34),(0,0,hem+.09,width,.33),(0,0,1.19,.34,.26),(0,0,1.57,.43,.32),(0,0,1.76,.45,.26),(0,0,1.84,.22,.18)],coat,tile=11 if name=='town_guard' else 0,n=20,fold=.055,warp=.018)
    for side in (-1,1):
        s=str(side)
        x=side*.20
        c.stick((x,0,.49),(x,0,1.09),.12,.17,HIDE,0,bone='Thigh'+s)
        c.stick((x,0,.20),(x,0,.59),.10,.125,SHADE,1,bone='Shin'+s)
        c.shape([(x,.08,0,.146,.22),(x,.10,.09,.15,.23),(x,.02,.20,.114,.15),(x,0,.30,.115,.115)],HIDE,'Shin'+s,1)
        sleeve=SHADE if name in ('town_guard','sweeper') else coat
        c.shape([(side*.44,.04,1.35,.143,.14),(side*.43,.03,1.51,.18,.18),(side*.37,0,1.73,.208,.197),(side*.34,0,1.82,.13,.14)],sleeve,'Arm'+s,1,12,.05)
        if name=='town_guard':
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
    apron=name in ('baker','carpenter')
    if apron:
        c.shape([(0,0,1.21,.368,.285),(0,0,1.29,.365,.29)],CREAM,tile=1)
        c.loft([[(w*sin(t),y+d*cos(t),z+.013*cos(6*t)) for t in [-1.37,-1.08,-.72,-.36,0,.36,.72,1.08,1.37][::-1]] for z,w,y,d in [(.53,.35,.13,.28),(.92,.36,.13,.28),(1.24,.32,.098,.25),(1.36,.224,.197,.17),(1.69,.19,.198,.17)]],CREAM,tile=0,closed=False)
        for side in (-1,1):
            c.stick((side*.177,.315,1.66),(side*.18,-.04,1.83),.042,.047,CREAM,1)
    cape={'water_carrier':GOLD,'washerwoman':SAGE,'market_seller':RED,'sweeper':SAGE,'lantern_watchman':RED}.get(name)
    if cape:
        low=1.23 if name in ('water_carrier','sweeper','lantern_watchman') else 1.47
        c.shape([(0,-.046,low,.56,.385),(0,-.009,1.57,.65,.425),(0,0,1.76,.62,.396),(0,0,1.92,.238,.222)],cape,tile=0,n=18,fold=.085,warp=.05)
        c.bulb((0,.278,1.77),(.048,.04,.055),IRON,n=7)
    if name in ('water_carrier','lantern_watchman','washerwoman'):
        m={'water_carrier':GOLD,'lantern_watchman':SAGE,'washerwoman':CREAM}[name]
        # Bias-cut opening climbs to the forehead in front and falls over the neck behind.
        rows=[]
        pointed=name!='washerwoman'
        for z,a,b,y,drop in [(2.20,.33,.315,-.012,.49),(2.27,.337,.32,-.035,.26),(2.39,.266,.257,-.045,.06),(2.455,.138,.14,-.14 if pointed else -.075,.01),(2.52 if pointed else 2.48,.018,.021,-.385 if pointed else -.08,0)]:
            rows.append([(a*cos(t),y+b*sin(t),z-drop*(1-sin(t))/2) for t in [i*2*pi/16 for i in range(16)]])
        c.loft(rows,m,'Head',2)
        if not pointed:
            c.bulb((0,-.30,2.18),(.128,.13,.108),CREAM,'Head',1)
    else:
        if name in ('town_guard','market_seller'):
            m=IRON if name=='town_guard' else 'Thatch_OCHRE'
            c.shape([(0,0,2.17,.49,.443),(0,0,2.21,.498,.452),(0,0,2.28,.315,.278),(0,-.008,2.41,.27,.243),(0,-.012,2.49,.16,.147),(0,-.014,2.51,.064,.06)],m,'Head',3 if name=='market_seller' else 15,18,warp=.014)
            c.shape([(0,0,2.268,.318,.286),(0,-.005,2.318,.308,.277)],HIDE,'Head',1,18)
        else:
            m=CREAM if name=='baker' else BLUE
            c.shape([(0,0,2.18,.29,.274),(0,0,2.23,.309,.285),(-.034,-.017,2.30,.35,.323),(-.055,-.035,2.40,.313,.282),(-.069,-.04,2.466,.175,.166)],m,'Head',2,16,.055,.021)
            c.shape([(0,0,2.174,.302,.279),(0,0,2.235,.316,.296)],m,'Head',1,16)

def equipment(t,name,second):
    x=.47
    if name=='baker':
        t.stick((x,-.34,.99),(x,1.02,1.20),.052,.063,WOOD)
        t.shape([(x,1.10,1.16,.296,.415),(x,1.10,1.23,.31,.43)],WOOD,tile=4)
        for s in (-1,1):
            t.bulb((x+s*.138,1.13,1.292),(.126,.266,.092),BREAD,tile=6)
    elif name=='water_carrier':
        t.loft([[(x,y+.082*cos(i*pi/4),z+h*sin(i*pi/4)) for i in range(8)]
                for x,y,z,h in [(-.97,-.075,1.80,.066),(-.72,-.08,1.84,.075),
                                (-.38,-.14,1.87,.088),(0,-.21,1.85,.074),
                                (.38,-.14,1.87,.088),(.72,-.08,1.84,.075),(.97,-.075,1.80,.066)]],
               WOOD,tile=4)
        for s in (-1,1):
            x=s*.88
            for dy in (-.15,.15):
                t.stick((x,-.075,1.80),(x,.02+dy,.96),.031,.031,'Rope_BROWN',8,6)
            t.shape([(x,.02,.47,.19,.19),(x,.02,.98,.235,.235),(x,.02,.98,.202,.202),(x,.02,.916,.20,.20)],DARK,tile=4)
            for z,r in [(.54,.203),(.88,.234)]:
                t.shape([(x,.02,z,r,r),(x,.02,z+.052,r+.005,r+.005)],IRON,tile=15,caps=(False,False))
            t.shape([(x,.02,.923,.201,.201),(x,.02,.926,.201,.201)],WATER,tile=7)
        t.stick((.47,.16,1.08),(.49,-.075,1.80),.035,.035,'Rope_BROWN',8)
    elif name=='washerwoman':
        if second:
            # A pinched corner opens into a hanging, rippled free edge.
            folds=[]
            for y,z,w in [(.18,1.11,.085),(.30,1.19,.17),(.43,1.15,.215),(.56,1.06,.19),(.59,.94,.17)]:
                edge=[(-.39+w*i/3,y,z+.035*cos(i*pi/2)) for i in range(-3,4)]
                folds.append(edge+[(x,yy,zz-.035) for x,yy,zz in reversed(edge)])
            t.loft(folds,CREAM,tile=1)
        else:
            t.shape([(0,.49,.79,.406,.25),(0,.50,1.05,.528,.322),(0,.50,1.13,.534,.33)],WICKER,tile=5,n=16)
            for i in range(3):
                t.box((.048,.51,1.14+i*.061),(.54-.05*i,.36,.068),[CREAM,SHADE,CREAM][i],1)
    elif name=='market_seller':
        t.box((0,.50,.87),(.95,.55,.079),WOOD)
        for y in (.24,.76):
            t.box((0,y,1.01),(.96,.068,.24),WOOD)
        for x in (-.45,.45):
            t.box((x,.50,1.01),(.067,.52,.25),DARK)
        for i in range(4):
            x=-.31+.09*i
            t.stick((x,.34,1.09),(x+.025,.60,1.18),.018,.07,'Leaf_OCHRE',9)
            t.bulb((x+.02,.65,1.19),(.055,.11,.06),LEAF,tile=9,n=6)
        for x,y in [(.14,.41),(.31,.47),(.19,.60)]:
            t.bulb((x,y,1.12),(.102,.096,.10),'Leaf_CREAM',tile=15,n=7)
            t.bulb((x,y+.03,1.215),(.068,.095,.064),LEAF,tile=9,n=6)
    elif name=='sweeper':
        t.stick((x,-.16,1.60),(x,.72,.40),.045,.055,WOOD)
        for i in range(9):
            dx=(i-4)*.049
            t.stick((x+dx*.27,.69,.45),(x+dx,1.12+.035*cos(i),.10+.023*cos(i)),.048,.035,'Thatch_OCHRE',8,6)
        t.stick((x,.68,.46),(x,.79,.33),.107,.12,'Rope_BROWN',5)
    elif name=='carpenter':
        if second:
            t.box((-.49,.18,1.12),(.252,1.52,.12),WOOD,4,-9)
            t.stick((-.49,.77,1.08),(-.49,.77,1.18),.021,.027,IRON,15)
        else:
            t.stick((x,.14,.97),(x,.25,1.52),.05,.061,WOOD)
            t.stick((x-.11,.035,1.52),(x+.11,.47,1.52),.145,.148,DARK,n=8)
    elif name=='lantern_watchman':
        if second:
            t.stick((x,.13,.99),(x,.42,1.57),.046,.092,DARK)
        else:
            x=-.47
            for s in (-1,1):
                t.stick((x+s*.14,.22,.91),(x,.18,1.10),.029,.029,IRON,15,6)
            t.shape([(x,.22,.48,.15,.14),(x,.22,.54,.196,.17),(x,.22,.83,.164,.145)],LIGHT,tile=15,n=6)
            for i in range(6):
                a=i*pi/3
                t.stick((x+.19*cos(a),.22+.17*sin(a),.52),(x+.164*cos(a),.22+.145*sin(a),.84),.025,.025,IRON,15,5)
            t.shape([(x,.22,.82,.21,.19),(x,.22,.94,.078,.071)],IRON,tile=15,n=6)
            t.shape([(x,.22,.46,.17,.16),(x,.22,.53,.204,.18)],IRON,tile=15,n=6)
    elif name=='town_guard':
        if second:
            # Convex kite with centre ridge and a painted diagonal across the face.
            def rim(z,w,y,slope=0):
                return [(x-.49,yy,z+slope*x) for x,yy in
                        [(-w,y),(0,y+.104),(w,y),(w,y-.075),(0,y+.022),(-w,y-.075)]]
            rows=[rim(.48,.026,.42),rim(.80,.222,.37),rim(1.04,.30,.34,.48),
                  rim(1.18,.324,.328,.48),rim(1.40,.355,.297),rim(1.52,.29,.274),
                  rim(1.58,.14,.27)]
            for i,(lo,hi) in enumerate(zip(rows,rows[1:])):
                t.loft([lo,hi],'Wood_RED' if i==2 else 'Wood_CREAM',tile=1,caps=(i==0,i==len(rows)-2))
        else:
            t.stick((x,-.57,.23),(x,1.23,2.15),.045,.044,WOOD)
            t.stick((x,1.22,2.14),(x,1.34,2.27),.051,.102,IRON,15,4)
            t.stick((x,1.34,2.27),(x,1.57,2.52),.102,.008,IRON,15,4)

# Shoulder pitch, elbow bend, left shoulder and elbow, torso pitch, torso twist,
# right and left tool pitch (relative to the torso), and tool yaw.
# The wrist counter-rotates when a vessel needs to remain upright.
NEUTRAL=(0,0,0,0,0,0,0,0,0)
GESTURES={
    'baker': ((-19,26,2,23,8,-24,-14,0,-12),(72,8,15,13,-17,21,3,0,2),
              (32,18,14,30,-8,12,8,0,-19)),
    'water_carrier': ((-8,12,13,24,4,-28,0,0,-17),(18,7,25,28,-9,34,7,0,27),
                      (2,4,14,16,-6,10,-4,0,4)),
    'washerwoman': ((-12,23,-12,23,10,-12,-5,-5,0),(59,8,59,8,-16,10,7,7,0),
                    (7,8,52,36,-10,-9,0,62,0)),
    'market_seller': ((-10,21,-10,21,8,-18,-7,-7,0),(56,9,56,9,-17,14,6,6,0),
                      (26,13,26,13,-7,-15,9,9,0)),
    'sweeper': ((14,25,14,44,-7,-47,-14,0,-43),(45,9,24,18,-22,43,-27,0,61),
                (26,12,19,24,-17,28,-22,0,42)),
    'carpenter': ((112,32,5,15,9,-20,64,-4,-12),(32,9,8,14,-21,23,-80,-3,8),
                  (33,21,18,15,-13,21,-68,3,17)),
    'lantern_watchman': ((19,33,-13,46,8,26,9,-9,0),(-5,25,80,9,-17,-30,0,0,0),
                         (10,24,53,37,-6,-19,-5,-4,8)),
    'town_guard': ((-18,34,17,16,8,-30,-24,6,-16),(77,7,27,15,-17,19,-47,8,4),
                   (10,10,14,19,-3,-22,16,6,-12))
}

def animate_folk(c):
    name=c.name
    ATTACKS[name]=[]
    try:
        animate(c)
    finally:
        del ATTACKS[name]
    held_pair=name in ('market_seller','washerwoman')
    def wrist(side,pitch,yaw):
        bones=c.arm.pose.bones
        s=str(side)
        chain=bones['Arm'+s].rotation_euler.to_matrix()@bones['Elbow'+s].rotation_euler.to_matrix()
        goal=Euler((radians(pitch),radians(yaw),0)).to_matrix()
        bones['Grip'+s].rotation_euler=(chain.inverted()@goal).to_euler()
    for clip in ('walk','run','idle','hurt'):
        action=c.actions[clip]
        c.arm.animation_data.action=action
        for f in range(int(action.frame_range.y)+1):
            bpy.context.scene.frame_set(f)
            bones=c.arm.pose.bones
            for side in (-1,1):
                s=str(side)
                if name=='water_carrier' and side==1 or held_pair:
                    for part in ('Arm','Elbow'):
                        bone=bones[part+s]
                        angle=bones[part+'1'].rotation_euler.x if side==-1 else bone.rotation_euler.x*.18
                        bone.rotation_euler=(angle,0,0)
                        bone.keyframe_insert(data_path='rotation_euler',frame=f)
                wrist(side,0,0)
                bones['Grip'+s].keyframe_insert(data_path='rotation_euler',frame=f)
    wind,hit,work=GESTURES[name]
    for clip,poses in [('attack',[(0,NEUTRAL),(40,wind),(61,hit),(70,hit),(100,NEUTRAL)]),
                       ('work',[(0,NEUTRAL),(8,tuple(v*.44 for v in wind)),(17,work),(23,tuple(v*(.57 if name in ('carpenter','washerwoman','sweeper') else .93) for v in work)),(28,work),(38,NEUTRAL)])]:
        action=bpy.data.actions.new(clip)
        c.actions[clip]=action
        c.arm.animation_data.action=action
        for f,values in poses:
            for b in c.arm.pose.bones:
                b.matrix_basis=Matrix.Identity(4)
            ra,re,la,le,sp,tw,rp,lp,yaw=values
            for bone,pitch,turn in [('Arm1',ra,0),('Elbow1',re,0),('Arm-1',la,0),('Elbow-1',le,0),('Spine',sp,tw),('Head',-sp*.48,-tw*.55)]:
                c.arm.pose.bones[bone].rotation_euler=(radians(pitch),radians(turn),0)
            wrist(1,rp,yaw)
            wrist(-1,lp,0)
            if name=='sweeper' and f not in (0,poses[-1][0]):
                # Sweep a ground-level arc while shoulders and elbows move.
                bpy.context.view_layer.update()
                hand=c.arm.pose.bones['Grip1']
                dy,dz=1.12-.165,.10-1.08
                radius=math.hypot(dy,dz)*c.scale
                pitch=-math.asin(min(1,(hand.head.z-.043)/radius))-math.atan2(dz,dy)
                aim=Matrix.Rotation(radians(yaw),3,'Z')@Matrix.Rotation(pitch,3,'X')
                mat=(aim@hand.bone.matrix_local.to_3x3()).to_4x4()
                mat.translation=hand.head
                hand.matrix=mat
            if name=='carpenter' and clip=='work' and f in (17,23,28):
                # Place the left-held board across the bench space. Solve the right
                # arm to put the front of the mallet on the actual nail head.
                wrist(-1,lp,-67)
                bpy.context.view_layer.update()
                bones=c.arm.pose.bones
                def posed(bone,point):
                    b=bones[bone]
                    return b.matrix @ b.bone.matrix_local.inverted() @ (Vector(point)*c.scale)
                nail=posed('Grip-1',(-.49,.77,1.125))
                grip=bones['Grip1']
                basis=bones['Spine'].matrix.to_3x3() @ bones['Spine'].bone.matrix_local.to_3x3().inverted()
                head_offset=Vector((.11,.47-.165,1.52-1.08))*c.scale
                orientation=Matrix.Rotation(radians(-79 if f!=23 else -51),3,'X')
                goal=nail-basis@orientation@head_offset
                arm,elbow=bones['Arm1'],bones['Elbow1']
                origin=arm.head.copy()
                reach=goal-origin
                upper=(elbow.bone.head_local-arm.bone.head_local).length
                lower=(grip.bone.head_local-elbow.bone.head_local).length
                axis=reach.normalized()
                length=max(abs(upper-lower)+.001,min(reach.length,upper+lower-.001))
                along=(length*length+upper*upper-lower*lower)/(2*length)
                pole=basis@Vector((.7,-1,.1))
                joint=origin+axis*along+(pole-axis*axis.dot(pole)).normalized()*math.sqrt(max(0,upper*upper-along*along))
                for joint_bone,child,target in [(arm,elbow,joint),(elbow,grip,origin+axis*length)]:
                    bpy.context.view_layer.update()
                    delta=(child.head-joint_bone.head).rotation_difference(target-joint_bone.head)
                    mat=joint_bone.matrix.copy()
                    pos=mat.translation
                    mat=delta.to_matrix().to_4x4()@mat
                    mat.translation=pos
                    joint_bone.matrix=mat
                bpy.context.view_layer.update()
                mat=(basis@orientation@grip.bone.matrix_local.to_3x3()).to_4x4()
                mat.translation=grip.head
                grip.matrix=mat
            for b in c.arm.pose.bones:
                b.keyframe_insert(data_path='rotation_euler',frame=f)
                if b.name=='Root':
                    b.keyframe_insert(data_path='location',frame=f)
        action.use_fake_user=True
    c.arm.animation_data.action=c.actions['idle']
    bpy.context.scene.frame_set(0)

def sample_attack(g,binary):
    """Sample an 18-frame game timeline, inserting the exact fractional contact key."""
    import struct
    attack=next(a for a in g['animations'] if a['name']=='attack')
    times=sorted([i/24 for i in range(19)]+[.75*.61])
    samplers=attack['samplers']
    others={s[k] for a in g['animations'] if a!=attack for s in a['samplers'] for k in ('input','output')}
    for kind,widths in [('input',{'SCALAR':1}),('output',{'VEC3':3,'VEC4':4})]:
        for idx in {s[kind] for s in samplers}:
            assert idx not in others
            acc=g['accessors'][idx]
            assert acc['count']==101 and acc['componentType']==5126
            view=g['bufferViews'][acc['bufferView']]
            start=view.get('byteOffset',0)+acc.get('byteOffset',0)
            width=widths[acc['type']]
            fmt='<'+str(width)+'f'
            samples=[]
            for t in times:
                if kind=='input':
                    samples.append((t,))
                else:
                    off=start+4*width*round(t/.75*100)
                    samples.append(struct.unpack_from(fmt,binary,off))
            for i,values in enumerate(samples):
                struct.pack_into(fmt,binary,start+4*width*i,*values)
            acc['count']=len(times)
            for field,fn in [('min',min),('max',max)]:
                if field in acc:
                    acc[field]=[fn(column) for column in zip(*samples)]

def finalize_glb(path,colors):
    """Compress the 100 authoring intervals to 18 game frames, preserving the exact 61% key."""
    import json,struct
    raw=path.read_bytes()
    length=struct.unpack_from('<I',raw,12)[0]
    g=json.loads(raw[20:20+length])
    binary=bytearray(raw[28+length:])
    for mat in g['materials']:
        if mat['name'] in colors:
            mat['pbrMetallicRoughness']['baseColorFactor']=colors[mat['name']]
    assert len(g['images'])==1
    sample_attack(g,binary)
    meta=json.dumps(g,separators=(',',':')).encode()
    meta+=b' '*(-len(meta)%4)
    path.write_bytes(struct.pack('<4sIIII',b'glTF',2,28+len(meta)+len(binary),len(meta),0x4E4F534A)+meta+struct.pack('<I4s',len(binary),b'BIN\0')+binary)

def review(c,objects):
    """Stage frozen evaluated meshes side by side with one orthographic view for the entire row."""
    scene=bpy.context.scene
    out=PREVIEW/c.name
    out.mkdir(parents=True,exist_ok=True)
    scene.render.engine='CYCLES'
    scene.cycles.samples=14
    scene.cycles.use_denoising=True
    scene.render.use_freestyle=True
    lines=scene.view_layers[0].freestyle_settings.linesets[0]
    lines.select_crease=False
    lines.select_border=True
    lines.select_external_contour=True
    lines.linestyle=bpy.data.linestyles.new('Warm pen')
    lines.linestyle.color=(.038,.025,.015)
    lines.linestyle.thickness=1.05
    scene.render.film_transparent=True
    scene.view_settings.view_transform='Standard'
    scene.world=bpy.data.worlds.new('Paper fill')
    scene.world.use_nodes=True
    scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.83,.83,.83,1)
    scene.world.node_tree.nodes['Background'].inputs[1].default_value=.76
    bpy.ops.object.light_add(type='SUN',rotation=(radians(28),radians(-26),radians(18)))
    bpy.context.object.data.energy=1.75
    bpy.ops.object.camera_add()
    camera=bpy.context.object
    camera.data.type='ORTHO'
    scene.camera=camera
    direction=Vector((.46*cos(radians(65)),.888*cos(radians(65)),sin(radians(65)))).normalized()
    rot=(-direction).to_track_quat('-Z','Y')
    camera.rotation_euler=rot.to_euler()
    right=rot@Vector((1,0,0))
    up=rot@Vector((0,1,0))
    for obj in objects:
        obj.hide_render=True
    for label,clip in [('top65','idle')]+[(key+'_strip',key) for key in c.actions]:
        action=c.actions[clip]
        c.arm.animation_data.action=action
        end=int(action.frame_range.y)
        times=([0] if label=='top65' else [0,22,40,61,78,100] if clip=='attack' else
               [round(i*end/(6 if clip in ('idle','walk','run') else 5)) for i in range(6)])
        copies=[]
        bounds=[]
        for frame in times:
            scene.frame_set(frame)
            group=[]
            points=[]
            for obj in objects:
                evaluated=obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
                mesh=bpy.data.meshes.new_from_object(evaluated)
                frozen=bpy.data.objects.new('Pose',mesh)
                bpy.context.collection.objects.link(frozen)
                frozen.matrix_world=evaluated.matrix_world.copy()
                points.extend(frozen.matrix_world@v.co for v in mesh.vertices)
                group.append(frozen)
            copies.append(group)
            bounds.extend((p.dot(right),p.dot(up)) for p in points)
        xs,ys=zip(*bounds)
        width=max(max(xs)-min(xs),max(ys)-min(ys))*1.16
        center=right*((min(xs)+max(xs))/2)+up*((min(ys)+max(ys))/2)
        for i,group in enumerate(copies):
            for obj in group:
                obj.location+=right*(width*(i-(len(copies)-1)/2))
        camera.location=center+direction*13
        camera.data.ortho_scale=width*len(copies)
        resolution=420 if label=='top65' else 180
        lines.linestyle.thickness=1.35 if label=='top65' else .83
        scene.render.resolution_x=resolution*len(copies)
        scene.render.resolution_y=resolution
        scene.render.resolution_percentage=100
        path=out/(label+'.png')
        scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True)
        with Image.open(path) as src:
            paper=Image.new('RGB',src.size,'#EFE3C8')
            paper.paste(src,mask=src.getchannel('A'))
        paper.save(path)
        for group in copies:
            for obj in group:
                mesh=obj.data
                bpy.data.objects.remove(obj,do_unlink=True)
                bpy.data.meshes.remove(mesh)

def configure_images(path):
    import re
    config=path.read_text(encoding='utf-8')
    key='gltf/embedded_image_handling'
    if key+'=' in config:
        config=re.sub(r'^'+key+r'=.*$',key+'=3',config,flags=re.M)
    else:
        config+='\n'+key+'=3\n'
    path.write_text(config,encoding='utf-8')


def fit_sleeve(point,bone):
    """The final sleeve fit in character.generate, for the standard-width peasant rig."""
    x,y,z=point
    if bone.startswith(('Arm','Elbow','Grip')):
        z-=.055+(.045*max(0,min(1,(z-1.39)/.33)) if bone.startswith('Arm') else 0)
    return x,y,z

def build(name):
    base=human('peasant_man')
    c=Folk(name,base.scale,{})
    c.joints=base.joints.copy()
    c.uvs=[]
    c.atlas=draw_atlas(name)
    body(c,name)
    c.joints={bone:(fit_sleeve(point,bone),parent) for bone,(point,parent) in c.joints.items()}
    c.verts=[tuple(v*c.scale for v in fit_sleeve(Vector(p)/c.scale,bone))
             for p,bone in zip(c.verts,c.weights)]
    c.mesh(True)
    objects=[c.obj]
    pairs=name in ('lantern_watchman','carpenter','washerwoman','town_guard')
    for second in range(1+int(pairs)):
        t=Folk(name,c.scale,{},reset=False)
        t.uvs=[]
        t.atlas=c.atlas
        equipment(t,name,second)
        t.mesh(False)
        obj=t.obj
        obj.name='Tool2' if second else 'Tool'
        left=bool(second) != (name=='lantern_watchman')
        obj.parent=c.arm
        obj.parent_type='BONE'
        obj.parent_bone='Grip-1' if left else 'Grip1'
        bpy.context.view_layer.update()
        origin=Vector(c.joints[obj.parent_bone][0])*c.scale
        original_grip=Vector(base.joints[obj.parent_bone][0])*c.scale
        obj.data.transform(Matrix.Translation(-original_grip))
        obj.matrix_world=Matrix.Translation(origin)
        objects.append(obj)
    animate_folk(c)
    # glTF 4.4 bakes a MixRGB tint into a separate PNG for every swatch.
    # Export the single neutral pen atlas and set the glTF factors explicitly.
    colors={}
    inputs=[]
    for mat in bpy.data.materials:
        if not mat.use_nodes:
            continue
        tree=mat.node_tree
        shader=tree.nodes.get('Principled BSDF')
        if not shader:
            continue
        socket=shader.inputs['Base Color']
        if socket.is_linked:
            mix=socket.links[0].from_node
            tex=mix.inputs[1].links[0].from_socket
            inputs.append((tree,mix.outputs[0],socket))
            colors[mat.name]=list(mat.diffuse_color)
            tree.links.new(tex,socket)
    c.export()
    for tree,mix,socket in inputs:
        tree.links.new(mix,socket)
    finalize_glb(c.out/(name+'.glb'),colors)
    # Keep the neutral atlas inside the PackedScene on import. The adjacent PNG
    # is the editable source and Godot should not extract another copy of it.
    configure_images(c.out/(name+'.glb.import'))
    review(c,objects)
