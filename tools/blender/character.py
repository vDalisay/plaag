"""Geometry in metres. Blender +Y is the face, exported as glTF -Z."""
import bpy
import math
import subprocess
import struct
import zlib
from pathlib import Path
from mathutils import Vector, Matrix
from math import sin, cos, pi, radians
import re
import json

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'Assets/characters'
PREVIEW = ROOT / 'docs/work/models'
TAU = 2*pi


def ink_palette(**swatches):
    """Author in display sRGB, export Blender/glTF linear-light base colours."""
    def linear(v):
        return v/12.92 if v <= .04045 else ((v+.055)/1.055)**2.4
    return {slot: tuple(linear(v) for v in rgb) for slot,rgb in swatches.items()}


class Character:
    def __init__(self, name, scale, palette, reset=True):
        if reset:
            bpy.ops.wm.read_factory_settings(use_empty=True)
        self.name, self.scale = name, scale
        self.verts, self.faces, self.weights, self.indices = [], [], [], []
        self.joints = {}
        self.materials = {}
        for label, rgb in palette.items():
            mat = bpy.data.materials.new(label)
            mat.diffuse_color = (*rgb, 1)
            mat.roughness = 1
            self.materials[label] = mat
        self.out = ART / name
        self.out.mkdir(parents=True, exist_ok=True)

    def joint(self, name, pivot, parent=None):
        self.joints[name] = (pivot, parent)
        return name

    def rings(self, rows, material, bone, sides=10, folds=0, axis='z', warp=0):
        """Loft cross-sections (centre x,y,z, radii) with controlled pleats."""
        if self.name == "rat_catcher" and sides >= 8:
            sides = max(6, sides-2)
        base = len(self.verts)
        faces = []
        for j,(x,y,z,a,b) in enumerate(rows):
            for i in range(sides):
                t = TAU*i/sides
                r = 1 + folds*(-1)**i
                u,v = a*cos(t)*r,b*sin(t)*r
                point = (x+u,y+v,z+warp*sin(3*t+.4)) if axis=='z' else (x+u,y,z-v)
                self.verts.append(tuple(k*self.scale for k in point))
                self.weights.append(bone)
                n = base+j*sides+i
                m = base+j*sides+(i+1)%sides
                if j:
                    faces.append((n-sides,m-sides,m,n))
        faces += [tuple(base+i for i in reversed(range(sides))),
                  tuple(base+(len(rows)-1)*sides+i for i in range(sides))]
        self.faces.extend(faces)
        self.indices.extend([list(self.materials).index(material)]*len(faces))

    def oval(self, p, size, mat, bone, n=10):
        x,y,z=p
        a,b,c=size
        self.rings([(x,y,z+c*h,a*r,b*r) for h,r in
                    [(-1,.23),(-.63,.81),(.08,1),(.72,.74),(1,.26)]],mat,bone,n)

    def rod(self, start, end, width, mat, bone, tip=None, n=6):
        a,b=Vector(start),Vector(end)
        d=(b-a).normalized()
        u=d.orthogonal().normalized()
        v=d.cross(u)
        base=len(self.verts)
        for p,r in [(a,width),(b,width if tip is None else tip)]:
            for i in range(n):
                angle=TAU*i/n
                self.verts.append(tuple((p+r*(u*cos(angle)+v*sin(angle)))*self.scale))
                self.weights.append(bone)
        faces=[tuple(base+i for i in reversed(range(n))),tuple(base+n+i for i in range(n))]
        faces.extend((base+i,base+(i+1)%n,base+n+(i+1)%n,base+n+i) for i in range(n))
        self.faces.extend(faces)
        self.indices.extend([list(self.materials).index(mat)]*len(faces))

    def finish(self, rig=True):
        mesh=bpy.data.meshes.new(self.name)
        mesh.from_pydata(self.verts,[],self.faces)
        mesh.update()
        obj=bpy.data.objects.new(self.name,mesh)
        bpy.context.collection.objects.link(obj)
        for mat in self.materials.values():
            mesh.materials.append(mat)
        for face,index in zip(mesh.polygons,self.indices):
            face.material_index=index
        if 'Grip1' in self.joints:
            mesh.set_sharp_from_angle(angle=radians(35))
            for face in mesh.polygons:
                face.use_smooth = mesh.materials[face.material_index].name in ('Cloth','Accent')
        if self.name in ('cat','terrier','lead_rat'):
            mesh.set_sharp_from_angle(angle=radians(47))
            for face in mesh.polygons:
                if all(self.weights[i].startswith('Tail') for i in face.vertices):
                    face.use_smooth=True
        self.obj=obj
        if not rig:
            return
        data=bpy.data.armatures.new('Skeleton')
        arm=bpy.data.objects.new('Rig',data)
        bpy.context.collection.objects.link(arm)
        bpy.context.view_layer.objects.active=arm
        bpy.ops.object.mode_set(mode='EDIT')
        for name,(pivot,parent) in self.joints.items():
            b=data.edit_bones.new(name)
            b.head=Vector(pivot)*self.scale
            b.tail=b.head+Vector((0,0,.1*self.scale))
            if parent:
                b.parent=data.edit_bones[parent]
        bpy.ops.object.mode_set(mode='OBJECT')
        for name in self.joints:
            group=obj.vertex_groups.new(name=name)
            indices=[i for i,w in enumerate(self.weights) if w==name]
            if indices:
                group.add(indices,1,'REPLACE')
        # Cloth below the waist follows both pelvis and nearest thigh.
        if 'Thigh1' in self.joints:
            for i,(xyz,attached) in enumerate(zip(self.verts,self.weights)):
                x,y,z=(v/self.scale for v in xyz)
                if attached=='Spine' and z<1.12:
                    if self.name in ('peasant_woman','guard'):
                        hem=.08 if self.name=='peasant_woman' else .78
                        blend=min(1,max(0,(1.12-z)/(1.12-hem-.09)))
                        for side in (-1,1):
                            obj.vertex_groups['Thigh'+str(side)].add([i],.5*blend,'REPLACE')
                        obj.vertex_groups['Spine'].add([i],1-blend,'REPLACE')
                        continue
                    mix=min(.73,(1.12-z)*1.05)
                    thigh=obj.vertex_groups['Thigh'+str(1 if x>=0 else -1)]
                    thigh.add([i],mix,'REPLACE')
                    obj.vertex_groups['Spine'].add([i],1-mix,'REPLACE')
        obj.parent=arm
        obj.modifiers.new('Skeleton','ARMATURE').object=arm
        self.arm=arm

    def export(self):
        bpy.context.scene.render.fps=24
        bpy.ops.export_scene.gltf(filepath=str(self.out/(self.name+'.glb')),
            export_yup=True,export_animation_mode='ACTIONS',export_anim_slide_to_zero=True,
            export_force_sampling=True,export_optimize_animation_size=False,
            export_def_bones=False,export_texcoords=True)


        # glTF 2.0 has no loop flag. Store it in the native Godot scene import.
        path=self.out/(self.name+'.glb.import')
        config=path.read_text(encoding='utf-8') if path.exists() else '[remap]\nimporter="scene"\n\n[params]\n'
        options={'animation/fps':'24'}
        if hasattr(self,'actions'):
            loops={n:{'settings/loop_mode':1} for n in self.actions if n in ('idle','walk','run','feed')}
            options['_subresources']=json.dumps({'animations':loops})
        if self.name=='swarm_rat':
            options.update({'meshes/generate_lods':'false','meshes/create_shadow_meshes':'false',
                            'meshes/force_disable_compression':'true','meshes/light_baking':'0'})
        for key,value in options.items():
            # Godot serializes dictionaries over multiple lines when it reimports.
            pattern=r'^'+re.escape(key)+r'=.*?(?=\n(?:[a-zA-Z_][\w/]*=|\[)|\Z)'
            if re.search(r'^'+re.escape(key)+'=',config,re.M):
                config=re.sub(pattern,lambda m:key+'='+value,config,flags=re.M|re.S)
            else:
                config+='\n'+key+'='+value+'\n'
        path.write_text(config,encoding='utf-8')


CLOTH = {'peasant_man':(.108,.120,.103),'peasant_woman':(.166,.141,.130),
         'guard':(.111,.134,.155),'rat_catcher':(.146,.122,.104),'plague_doctor':(.125,.139,.133)}


def human(name):
    woman=name=='peasant_woman'
    guard=name=='guard'
    catcher=name=='rat_catcher'
    doctor=name=='plague_doctor'
    scale={'rat_catcher':1.25,'plague_doctor':1.2}.get(name,1.1)
    c=Character(name,scale,ink_palette(Skin=(.25,.235,.22) if doctor else (.58,.50,.43), Cloth=CLOTH[name],
        Accent=(.62,.605,.565) if woman else (.43,.405,.37) if doctor else (.17,.155,.136),
        Leather=(.096,.085,.074), Ink=(.055,.050,.048),
        Iron=(.325,.34,.35), Brass=(.31,.28,.23)))
    root=c.joint('Root',(0,0,0))
    body=c.joint('Spine',(0,0,1.14),root)
    head=c.joint('Head',(0,0,1.91),body)
    def garment(rows,mat,bone=body,n=16,fold=0,warp=0):
        c.rings([(0,y,z,a,b) for z,y,a,b in rows],mat,bone,n,fold,warp=warp)
    hem=.08 if woman else .28 if doctor else .49 if catcher else .78
    garment([(hem,0,.54 if woman else .48,.36),(hem+.09,0,.52 if woman else .47,.34),(1.05,0,.406 if woman else .36,.27),
        (1.24,0,.28,.22),(1.53,0,.36,.25),(1.73,-.01,.348 if woman else .41,.24),
        (1.82,0,.20,.15)],'Cloth',n=38 if guard else 20,fold=.031 if guard else .045,warp=.018)
    if guard or woman:
        # Quilting eases into a plain turned hem. The inset lining closes
        # the bottom and folds inward between the legs when the hips roll.
        sides=38 if guard else 20
        for ring in range(2):
            for i in range(sides):
                idx=ring*sides+i
                x,y,z=c.verts[idx]
                if guard:
                    pleat=1+.031*(-1)**i
                    x*=.79/pleat
                    y*=.84/pleat
                c.verts[idx]=(x,y,z+scale*.027*cos(2*TAU*i/sides+.6))
        edge=c.faces.pop(-2)
        material=c.indices.pop(-2)
        center=len(c.verts)
        c.verts.append((0,0,(hem+.10)*scale))
        c.weights.append(body)
        for i,v in enumerate(edge):
            c.faces.append((v,edge[(i+1)%len(edge)],center))
            c.indices.append(material)
    for s in [-1,1]:
        x=s*.17
        thigh=c.joint('Thigh'+str(s),(x,0,1.07),root)
        shin=c.joint('Shin'+str(s),(x,0,.55),thigh)
        c.rings([(x,0,.48,.093,.092),(x,.025,.63,.105,.12),(x,0,1.09,.145,.15)],'Leather',thigh)
        c.rings([(x,-.03,.12,.078,.08),(x,-.025,.33,.097,.10),(x,0,.55,.093,.095)],'Cloth',shin)
        c.rings([(x,.066,.0,.11,.213),(x,.08,.05,.116,.217),(x,.067,.11,.108,.19),
                 (x,-.024,.18,.088,.088),(x,-.028,.23,.092,.096)],'Leather',shin)
        a=c.joint('Arm'+str(s),(s*.35,0,1.72),body)
        f=c.joint('Elbow'+str(s),(s*.44,.04,1.39),a)
        hand=c.joint('Grip'+str(s),(s*.47,.165,1.08),f)
        c.rings([(s*.44,.04,1.34,.095,.092),(s*.43,.025,1.48,.11,.107),
            (s*.38,0,1.70,.119,.116),(s*.35,0,1.79,.10,.115)],'Cloth',a)
        c.rings([(s*.47,.154,1.1,.082,.083),(s*.47,.137,1.17,.102,.103),
            (s*.44,.04,1.42,.112,.108)],'Cloth',f)
        c.rod((s*.47,.148,1.11),(s*.47,.13,1.18),.101,'Leather',f,n=9)
        c.oval((s*.47,.17,1.055),(.077,.09,.109),'Skin' if not doctor else 'Ink',hand)
        c.oval((s*.42,.216,1.067),(.041,.046,.066),'Skin' if not doctor else 'Ink',hand,6)
    # The face is a tapering jaw, cheek and brow loft inside the hood opening.
    garment([(1.79,0,.116,.115),(2.02,0,.125,.123)],'Skin',head,10)
    garment([(1.89,.088,.08,.09),(1.96,.08,.153,.152),(2.09,.044,.203,.201),
             (2.22,.02,.208,.196),(2.32,.005,.16,.16)],'Accent' if doctor else 'Skin',head,12)
    if woman:
        # Round cheeks, shorter chin and a lower, softer brow.
        for i,(v,bone) in enumerate(zip(c.verts,c.weights)):
            if bone==head:
                x,y,z=(k/scale for k in v)
                chin=max(0,min(1,(2.09-z)/.20))
                c.verts[i]=(x*(1-.12*chin)*scale,y*scale,(z+.038*chin)*scale)
    if catcher or guard:
        # Give the trapper hollow temples and the helmeted watchman a broad jaw.
        for i,(point,bone) in enumerate(zip(c.verts,c.weights)):
            if bone!=head:
                continue
            x,y,z=(k/scale for k in point)
            cheek=max(0,1-abs(z-2.01)/.14)
            x*=1+(.14 if guard else -.13)*cheek
            c.verts[i]=(x*scale,(y+.014*cheek)*scale,z*scale)
    for s in [-1,1]:
        if not doctor:
            c.oval((s*.086,.222,2.13),(.030,.016,.012),'Ink',head,8)
            c.rod((s*.05,.238,2.154),(s*(.124 if woman else .145),.211,2.168),.012 if woman else .018,'Leather',head,tip=.007)
    if doctor:
        c.rings([(0,.17,2.09,.153,.114),(0,.32,2.065,.146,.12),(0,.68,2.008,.10,.082),
                 (0,.91,1.945,.065,.06),(0,1.045,1.846,.033,.042),(0,1.10,1.774,.009,.010)],'Accent',head,10,axis='y')
    else:
        nose=.7 if woman else 1.0
        c.rings([(0,.227,2.041,.043*nose,.045*nose),(0,.239,2.068,.052*nose,.062*nose),(0,.199,2.153,.035*nose,.035*nose)],'Skin',head,8)
        c.rod((-.045,.223,1.998),(.047,.223,2.002),.008,'Leather',head)
    # Mantle and turned collar with a lobed shoulder line.
    garment([(1.55,-.025,.40 if woman else .59 if name=='peasant_man' else .45,.336),(1.70,-.012,.401 if woman else .523 if name=='peasant_man' else .46,.313),(1.83,0,.271,.215),
             (1.91,0,.20,.17)],'Cloth' if woman else 'Accent' if guard else 'Leather',fold=.045,warp=.036)
    garment([(1.82,0,.221,.192),(1.88,.005,.206,.195),(1.925,0,.183,.174)],'Accent' if not doctor else 'Ink')
    if name=='peasant_man':
        for side in [-1,1]:
            c.rings([(side*.178,.015,1.91,.067,.104),(side*.187,.006,2.05,.08,.157),
                     (side*.166,0,2.22,.09,.175),(side*.114,-.013,2.34,.085,.14)],'Leather',head)
        garment([(2.19,-.028,.238,.211),(2.28,-.021,.24,.235),
                 (2.39,-.054,.18,.18),(2.44,-.123,.073,.074)],'Leather',head)
        c.rings([(0,-.12,2.36,.094,.065),(.028,-.24,2.18,.070,.056),
                 (.047,-.283,1.96,.047,.036),(.052,-.312,1.70,.014,.010)],
                'Leather',head,9)
    elif guard:
        first=len(c.verts)
        garment([(2.186,-.015,.49,.45),(2.208,-.015,.49,.45),
                 (2.286,-.015,.235,.218),(2.356,-.018,.23,.209),
                 (2.465,-.02,.202,.187),(2.537,-.02,.133,.121),
                 (2.568,-.02,.045,.043)],'Iron',head,20)
        for i in range(first,len(c.verts)):
            x,y,z=c.verts[i]
            c.verts[i]=(x,y,z+.11*y)
    elif doctor:
        garment([(2.20,-.04,.50,.47),(2.224,-.04,.50,.47),(2.23,-.03,.25,.218),
                 (2.36,-.035,.23,.204),(2.43,-.035,.213,.191)],'Cloth',head,16)
        garment([(2.257,-.03,.256,.224),(2.30,-.034,.25,.221)],'Ink',head)
    if woman or catcher:
        # Shaped apron/tabard cut as a shallow curved panel.
        z0=hem+.07
        rows=[(0,.385 if woman else .295,z0,.282,.052),(0,.342 if woman else .27,(z0+1.22)/2,.25,.042),
              (0,.224,1.22,.208,.038),(0,.235,1.57,.21,.038)]
        c.rings(rows,'Leather' if woman else 'Accent',body,10)
    if not woman:
        garment([(1.20,.018,.331,.293),(1.273,.018,.325,.288)],'Leather')
    if guard:
        c.oval((.012,.313,1.236),(.066,.027,.053),'Brass',body,8)
        for i in range(3):
            c.oval((0,.266,1.34+i*.1),(.021,.017,.019),'Brass',body,6)
    if catcher:
        c.oval((-.29,.146,1.12),(.115,.085,.139),'Leather',body,10)
    return c


def animal(name, anatomy):
    cat=name=='cat'
    dog=name=='terrier'
    rat=not cat and not dog
    scale={'cat':1.3,'terrier':1.8,'lead_rat':1.54}[name]
    palette=ink_palette(Fur=(.17,.149,.126) if dog else (.14,.137,.128) if cat else (.088,.081,.076),
        Skin=(.165,.137,.129), Accent=(.26,.238,.199) if dog else (.36,.33,.25) if cat else (.73,.09,.07),
        Ink=(.048,.046,.044))
    if rat:
        palette.update(ink_palette(Grizzle=(.405,.400,.385)))
    c=Character(name,scale,palette)
    root=c.joint('Root',(0,0,0))
    h=.23 if rat else .43
    body=c.joint('Spine',(0,-.15,h),root)
    head=c.joint('Head',(0,.25,h+.04),body)
    def profile(rows,mat,bone,n=10):
        c.rings([(0,y,z,a,b) for y,z,a,b in rows],mat,bone,n,axis='y')
    anatomy(c,profile,body,head)
    if rat:
        haunch=c.joint('Haunch',(0,-.10,h),body)
        for i,point in enumerate(c.verts):
            if c.weights[i]==body and point[1]<-.14*scale:
                c.weights[i]=haunch
    mouth_y,mouth_z=(.48,.172) if rat else (.59,.62) if cat else (.52,.53)
    jaw=c.joint('Jaw',(0,mouth_y,mouth_z),head)
    length=.188 if rat or dog else .16
    c.oval((0,mouth_y+length*.48,mouth_z),(.063 if rat else .085,length*.55,.032),
           'Fur',jaw,8)
    if rat:
        for side in [-1,1]:
            c.rod((side*.014,.647,.175),(side*.014,.65,.145),.013,'Skin',head,.011,n=4)
    for s in [-1,1]:
        if rat:
            # Round pinnae face forward. A split in the left rim folds into a V.
            ear=len(c.verts)
            c.rings([(s*.14,.295,.396,.069,.075),(s*.143,.325,.40,.086,.089),
                     (s*.14,.351,.396,.071,.073)],'Skin',head,11,axis='y')
            if s==-1:
                for ring in range(3):
                    i=ear+ring*11+8
                    x,y,z=c.verts[i]
                    c.verts[i]=(x,y,z-.055*c.scale)
        elif cat:
            c.rings([(s*.114,.476,.789,.105,.088),(s*.145,.463,.878,.058,.047),
                     (s*.169,.442,.965,.009,.009)],'Fur',head,7)
        else:
            ear_start=len(c.verts)
            # A button ear folds forwards along the back of the brow.
            c.rings([(s*.106,.411,.715,.075,.056),(s*.124,.433,.77,.091,.053),
                     (s*.138,.505,.752,.071,.039),(s*.145,.548,.692,.015,.012)],
                    'Fur',head,7)
            for i in range(ear_start,len(c.verts)):
                x,y,z=c.verts[i]
                c.verts[i]=(x,y-.04,z+.04)
        p=(s*(.118 if rat else .122),.458 if rat else .654 if cat else .558,.294 if rat else .754 if cat else .671)
        c.oval(p,(.029,.021,.029),'Accent' if not dog else 'Ink',head,8)
        if cat:
            c.oval((p[0],p[1]+.018,p[2]),(.008,.006,.021),'Ink',head,6)
        if rat:
            for k in range(3):
                c.rod((s*.063,.59,.21),(s*(.19+.023*k),.59+.045*k,.205+.026*k),.004,'Skin',head,.001,n=3)
        for j in [-1,1]:
            x=s*(.13 if rat or dog else .142)
            y=j*(.244 if rat else .278)
            bend=.088 if dog else .03
            knee_y=y-bend if j==1 or not dog else y+bend
            leg_h=h*1.30 if rat else h
            upper=c.joint('Leg%d_%d'%(s,j),(x,y,leg_h),haunch if rat and j<0 else body)
            knee=c.joint('Paw%d_%d'%(s,j),(x,knee_y,leg_h*.52),upper)
            w=.048 if rat else .074
            c.rings([(x,knee_y,leg_h*.46,w*.67,w*.74),(x,(y+knee_y)/2,leg_h*.77,w,w*1.26),
                     (x,y,leg_h*1.10,w*.91,w*1.08)],'Fur',upper,8)
            c.rings([(x,y+.04,.003,w*.80,w*1.54),(x,y+.038,.044,w*.91,w*1.43),
                     (x,knee_y,leg_h*.37,w*.54,w*.62),(x,knee_y,leg_h*.53,w*.66,w*.73)],
                    'Skin' if rat else 'Fur',knee,8)
    c.oval((0,.704 if rat else .772 if cat else .717,.193 if rat else .687 if cat else .603),
           (.045,.032,.031),'Skin' if rat else 'Ink',head,8)
    if rat:
        pts=[(0,-.32,.171),(.083,-.57,.107),(.14,-.83,.058),(.093,-1.10,.049),(-.052,-1.32,.057)]
    elif dog:
        # A thick root rises out of the rump, then the brush sweeps back nearly level.
        pts=[(0,-.33,.48),(.006,-.399,.563),(.019,-.498,.620),(.034,-.608,.646)]
    else:
        # Cubic controls give a continuous taper and a gentle S in side view.
        controls=[Vector(p) for p in [(0,-.39,.49),(-.31,-.78,.80),(.38,-.73,1.13),(.235,-.92,1.38)]]
        pts=[]
        for i in range(15):
            t=i/14
            pts.append(tuple((1-t)**3*controls[0]+3*t*(1-t)**2*controls[1]+
                             3*t*t*(1-t)*controls[2]+t**3*controls[3]))
    c.tail_points=[Vector(point) for point in pts]
    # Continuous transverse rings share vertices at every tail joint.
    if cat:
        base=Vector(pts[0])
        pts=[tuple(base+.8*(Vector(point)-base)) for point in pts]
    start=len(c.verts)
    sides=12 if rat else 8
    for i,pt in enumerate(pts):
        t=i/(len(pts)-1)
        bone='Tail'+str(min(i,len(pts)-2))
        if i<len(pts)-1:
            c.joint(bone,pt,('Haunch' if rat else body) if i==0 else 'Tail'+str(i-1))
        tangent=Vector(pts[min(i+1,len(pts)-1)])-Vector(pts[max(0,i-1)])
        u=tangent.normalized().cross(Vector((1,0,0))).normalized()
        v=tangent.normalized().cross(u)
        radius=.077*(1-.8*t) if rat else (.035 if cat else .088)*(1-t)**.84+(.009 if cat else .015)
        for j in range(sides):
            angle=TAU*j/sides
            c.verts.append(tuple((Vector(pt)+radius*(u*cos(angle)+v*sin(angle)))*scale))
            c.weights.append(bone)
            if i:
                lo=start+(i-1)*sides
                k=(j+1)%sides
                c.faces.append((lo+j,lo+k,lo+sides+k,lo+sides+j))
                c.indices.append(list(c.materials).index('Skin' if rat else 'Fur' if dog else 'Ink'))
    c.faces.append(tuple(start+(len(pts)-1)*sides+j for j in range(sides)))
    c.indices.append(list(c.materials).index('Skin' if rat else 'Fur' if dog else 'Ink'))
    if rat:
        # Raise the trunk with the longer legs; keep the distal tail low.
        def elevation(bone):
            if bone.startswith('Tail'):
                return .069*(1-int(bone[4:])/4)
            return 0 if bone.startswith(('Leg','Paw','Root')) else .069
        for i,(x,y,z) in enumerate(c.verts):
            c.verts[i]=(x,y,z+scale*elevation(c.weights[i]))
        for bone,((x,y,z),parent) in c.joints.items():
            c.joints[bone]=((x,y,z+elevation(bone)),parent)
    return c



ATTACKS={
    'peasant_man':['club_overhead','broom_sweep'],
    'peasant_woman':['broom_sweep','club_overhead'],
    'guard':['club_overhead','torch_thrust'],
    'rat_catcher':['pole_sweep','drop_trap','cage_slam','whistle'],
    'plague_doctor':['ritual','incense','flask','lunge'],
    'terrier':['bite'],'cat':['bite'],'lead_rat':['feed','hurt']}
# Torso pitch, twist, right shoulder pitch, right elbow, left shoulder, left elbow.
STRIKES={
    'club_overhead':((-9,-18,132,32,28,46),(24,24,39,14,-12,25)),
    'broom_sweep':((10,-51,23,48,24,42),(22,64,66,8,37,13)),
    'pole_sweep':((5,-58,36,16,45,36),(16,64,57,8,-20,37)),
    'torch_thrust':((-10,-27,-16,61,29,39),(26,26,89,2,-28,23)),
    'drop_trap':((10,18,2,29,-28,88),(24,-25,16,19,76,11)),
    'cage_slam':((-26,0,80,44,81,45),(39,0,-31,12,-29,12)),
    'whistle':((7,-6,12,16,40,98),(-8,8,5,29,51,105)),
    'ritual':((12,0,-16,47,4,31),(-11,5,139,17,85,38)),
    'incense':((4,39,6,23,-19,51),(18,-49,18,35,76,13)),
    'flask':((-13,37,11,20,132,52),(22,-29,-20,17,64,8)),
    'lunge':((-14,-26,-26,64,34,46),(32,23,90,7,-31,11))}


def animate(c):
    human='Grip1' in c.joints
    names=['idle']+([] if c.name=='lead_rat' else ['walk'])+['run']+ATTACKS[c.name]
    if human:
        names+=['hurt']
    names+=['death']
    c.actions={}
    soles={}
    if human:
        for side in [-1,1]:
            shin='Shin'+str(side)
            soles[side]=[Vector(v)/c.scale for v,w in zip(c.verts,c.weights)
                         if w==shin and v[2]<.125*c.scale]
    arm=c.arm
    arm.animation_data_create()
    for name in names:
        action=bpy.data.actions.new(name)
        arm.animation_data.action=action
        c.actions[name]=action
        end={'idle':32,'walk':24,'run':14,'hurt':10,'death':19,'feed':12}.get(name,18)
        for frame in range(end+1):
            t=frame/end
            phase=2*pi*t
            for bone in arm.pose.bones:
                bone.rotation_mode='XYZ'
                bone.rotation_euler=(0,0,0)
                bone.location=(0,0,0)
                bone.scale=(1,1,1)
            def pose(b,x=0,twist=0,side=0):
                arm.pose.bones[b].rotation_euler=tuple(map(radians,(x,twist,side)))
            def lift(h):
                arm.pose.bones['Root'].location.y=h*c.scale
            if name in ('walk','run'):
                fast=name=='run'
                lift((1-cos(2*phase))*(.038 if fast else .018))
                pose('Spine',(-18 if human and fast else -10 if fast else -2)+2*cos(2*phase),4*sin(phase))
                pose('Head',4*cos(2*phase),-3*sin(phase))
                pelvis_pitch=-7 if fast and c.name=='peasant_man' else 0
                contact=1-abs(sin(phase)) if pelvis_pitch else 0
                pose('Root',pelvis_pitch)
                for s in [-1,1]:
                    wave=s*sin(phase)
                    if human:
                        pose('Thigh'+str(s),wave*(46 if fast else 28)-pelvis_pitch+12*contact)
                        recovery=max(0,s*cos(phase))
                        pose('Shin'+str(s),-(8+62*recovery**1.5+28*contact if fast else 3+25*recovery**1.5))
                        pose('Arm'+str(s),-wave*(47 if fast else 23))
                        pose('Elbow'+str(s),33-wave*18 if fast else 10-wave*8)
                    else:
                        for j in [-1,1]:
                            w=sin(phase+(0 if j==1 else 2.75)+(s*.45 if fast else s*pi/2))
                            if fast and c.name in ('terrier','lead_rat'):
                                # Fore and hind pairs extend apart in flight and fold
                                # toward the belly at gather. Each pair lands in sequence.
                                stride=sin(phase+s*.27)
                                extension=(68 if c.name=='terrier' else 82)*j*stride
                                flex=(39 if j>0 else -51)*max(0,-stride)
                                pose('Leg%d_%d'%(s,j),extension)
                                pose('Paw%d_%d'%(s,j),flex-extension*.22)
                            else:
                                pose('Leg%d_%d'%(s,j),w*(49 if fast else 28))
                                pose('Paw%d_%d'%(s,j),-max(0,w)*30)
                if fast and c.name in ('terrier','lead_rat'):
                    lift(.04*(1-cos(phase))/c.scale)
                    pose('Spine',(15 if c.name=='lead_rat' else 12)*sin(phase))
                    pose('Head',-6*sin(phase+.6))
                    if c.name=='lead_rat':
                        pose('Haunch',-15*max(0,-sin(phase)))
                for b in c.joints:
                    if b.startswith('Tail'):
                        pose(b,(1.8 if c.name=='cat' else 4)*sin(phase+int(b[4:])),(2.7 if c.name=='cat' else 7)*sin(phase+int(b[4:])*.75))
            elif name in STRIKES:
                wind,hit=STRIKES[name]
                points=[(0,(0,)*6),(.44,wind),(.61,hit),(.74,hit),(1,(0,)*6)]
                for (a,v),(b,w) in zip(points,points[1:]):
                    if a<=t<=b:
                        u=(t-a)/(b-a)
                        v=[x+(y-x)*u for x,y in zip(v,w)]
                        break
                pose('Spine',-v[0],v[1])
                pose('Arm1',v[2],0,-8*sin(pi*t))
                pose('Elbow1',v[3])
                pose('Arm-1',v[4],0,11*sin(pi*t))
                pose('Elbow-1',v[5])
                pose('Head',v[0]*.3,-v[1]*.5)
                if name=='club_overhead':
                    pose('Grip1',-82*sin(pi*t))
                if name=='torch_thrust':
                    pose('Grip1',-92*sin(pi*t))
                if name=='incense':
                    pose('Censer',-56*sin(phase),0,51*sin(pi*t))
                if name=='cage_slam':
                    amount=t/.44 if t<.44 else max(0,1-(t-.44)/.18)
                    arm.pose.bones['Cage'].location=(0,1.19*amount*c.scale,-.81*amount*c.scale)
                    pose('Cage',-32*amount)

            elif name=='death':
                fall=min(1,(t/.77)**1.8)
                pose('Root',0,0,89*fall)
                lift(fall*(.34 if human else .17))
                pose('Head',-16*fall,13*fall)
                if human:
                    buckle=min(1,max(0,(frame-4)/4))
                    for side in (-1,1):
                        pose('Thigh'+str(side),20*buckle+side*27*fall)
                        if c.name in ('guard','peasant_woman'):
                            arm.pose.bones['Thigh'+str(side)].scale.x=1-.52*fall
                        pose('Shin'+str(side),-36*buckle)
                    # Hips roll onto the ground first; the chest follows.
                    pose('Spine',-14*buckle,8*fall,-38*sin(pi*min(1,t/.92)))
                    pose('Elbow-1',68*fall)
                    lift(0)
                elif c.name=='terrier':
                    for side in (-1,1):
                        for pair in (-1,1):
                            pose('Leg%d_%d'%(side,pair),20*pair*fall)
                            pose('Paw%d_%d'%(side,pair),-20*pair*fall)
                elif c.name=='cat':
                    # Resolve each tail segment against a low, rearward curve.
                    parent=arm.pose.bones['Root'].rotation_euler.to_matrix()
                    axes=arm.data.bones['Root'].matrix_local.to_3x3()
                    height=.17*fall+(axes @ parent @ axes.inverted() @ c.tail_points[0]).z
                    for i,(a,b) in enumerate(zip(c.tail_points,c.tail_points[1:])):
                        bone='Tail'+str(i)
                        segment=axes.inverted()@(b-a)
                        radius=.035*(1-(i+1)/14)**.84+.009
                        drop=max(-.8*segment.length,min(.8*segment.length,radius-.029-height))
                        planar=Vector((.55*sin(i*.32),-1,0)).normalized()
                        aim=planar*math.sqrt(max(0,segment.length_squared-drop*drop))+Vector((0,0,drop))
                        turn=segment.rotation_difference(parent.inverted()@axes.inverted()@aim)
                        arm.pose.bones[bone].rotation_euler=tuple(v*fall for v in turn.to_euler())
                        parent=parent@arm.pose.bones[bone].rotation_euler.to_matrix()
                        height+=(axes@parent@segment).z
            elif name=='hurt':
                recoil=sin(pi*t)**2
                pose('Spine',23*recoil,-19*recoil)
                pose('Head',12*recoil,30*recoil)
                if human:
                    for side in [-1,1]:
                        pose('Arm'+str(side),23*recoil,0,side*11*recoil)
                        pose('Elbow'+str(side),60*recoil)
            elif name=='bite':
                lunge=sin(pi*t)**4
                pose('Jaw',-37*sin(pi*min(1,t/.62))**2)
                pose('Spine',-22*lunge)
                if c.name=='terrier':
                    arm.pose.bones['Root'].location.z=-.20*lunge
                    pose('Head',-15*lunge)
                else:
                    pose('Head',32*lunge-12*sin(phase))
                for s in [-1,1]:
                    pose('Leg%d_1'%s,49*lunge)
            elif name=='feed':
                pose('Jaw',-11*(1-cos(phase*2)))
                pose('Spine',-9)
                pose('Head',-18+8*cos(phase*2))
            else:
                pose('Spine',2*sin(phase))
                pose('Head',2*cos(phase),5*sin(phase))
                if not human:
                    pose('Tail0',2*sin(phase),7*cos(phase))
            if human and name in ('walk','run'):
                # Place the lowest heel or toe at street level during support.
                ground=[]
                for side in [-1,1]:
                    hip='Thigh'+str(side)
                    shin='Shin'+str(side)
                    origin=Vector(c.joints[hip][0])
                    knee=Vector(c.joints[shin][0])
                    upper=arm.pose.bones[hip].rotation_euler.to_matrix()
                    lower=arm.pose.bones[shin].rotation_euler.to_matrix()
                    pelvis=arm.pose.bones['Root'].rotation_euler.to_matrix()
                    ground.extend((pelvis@(origin+upper@((knee-origin)+lower@(v-knee)))).z for v in soles[side])
                flight=.068*max(0,abs(sin(phase))-.4)/.6 if name=='run' else 0
                lift(flight-min(ground))
            if c.name=='rat_catcher':
                # Keep the shaft over the outside hand through each footfall and
                # flinch. Root space also keeps the pole beside the fallen body.
                arm.pose.bones['Arm1'].rotation_euler.z+=radians(17)
                from mathutils import Euler
                carry=(0,0,0)
                if name=='death':
                    carry=(-87*fall,0,-25*fall)
                if name=='pole_sweep':
                    arc=sin(pi*t)
                    carry=(-73*arc,(-65+138*t)*arc,0)
                parents=Matrix.Identity(3)
                for parent in ('Spine','Arm1','Elbow1'):
                    parents=parents @ arm.pose.bones[parent].rotation_euler.to_matrix()
                target=Euler(tuple(radians(v) for v in carry)).to_matrix()
                arm.pose.bones['Grip1'].rotation_euler=(parents.inverted() @ target).to_euler()
            if c.name=='plague_doctor':
                swing={'idle':4,'walk':13,'run':23,'incense':46}.get(name,9)
                envelope=1 if name in ('idle','walk','run') else sin(pi*t)
                pose('Censer',swing*sin(phase)*envelope,0,.45*swing*sin(phase)*envelope)
                pose('ChainTip',swing*.65*sin(phase-.7)*envelope,0,-.25*swing*sin(phase-.4)*envelope)
            for bone in arm.pose.bones:
                bone.keyframe_insert(data_path='rotation_euler',frame=frame)
                if bone.name.startswith('Thigh') and c.name in ('guard','peasant_woman'):
                    bone.keyframe_insert(data_path='scale',frame=frame)
            if 'Cage' in c.joints:
                arm.pose.bones['Cage'].keyframe_insert(data_path='location',frame=frame)
            arm.pose.bones['Root'].keyframe_insert(data_path='location',frame=frame)
            if human and name=='death':
                # Anchor the downhill heel horizontally and settle the lowest
                # supporting surface onto the street throughout the fall.
                bpy.context.scene.frame_set(frame)
                evaluated=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
                heel=min((i for i,w in enumerate(c.weights) if w=='Shin-1' and c.verts[i][2]<.01),
                         key=lambda i:c.verts[i][1])
                shift=Vector(c.verts[heel])-evaluated.vertices[heel].co
                shift.z=-min(v.co.z for i,v in enumerate(evaluated.vertices) if c.weights[i]!='Staff')
                root=arm.pose.bones['Root']
                root.location+=root.bone.matrix_local.to_3x3().inverted()@shift
                root.keyframe_insert(data_path='location',frame=frame)
                if 'Staff' in c.joints:
                    bpy.context.view_layer.update()
                    evaluated=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
                    staff=arm.pose.bones['Staff']
                    release=min(1,max(0,(frame-10)/6))
                    # Release the grip into a world-space orientation: the shaft
                    # and cord loop share a plane parallel to the ground.
                    target=Matrix.Rotation(math.atan2(.905,.423),3,'Y') @ staff.bone.matrix_local.to_3x3()
                    local=staff.parent.matrix.to_3x3().inverted() @ target
                    from mathutils import Quaternion
                    staff.location=(0,0,0)
                    staff.rotation_euler=Quaternion().slerp(local.to_quaternion(),release).to_euler()
                    staff.keyframe_insert(data_path='rotation_euler',frame=frame)
                    bpy.context.view_layer.update()
                    evaluated=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
                    lowest=min(v.co.z for i,v in enumerate(evaluated.vertices) if c.weights[i]=='Staff')
                    staff.location=staff.parent.matrix.to_3x3().inverted()@Vector((0,0,(.012-lowest)*release))
                    staff.keyframe_insert(data_path='location',frame=frame)
        action.use_fake_user=True
    arm.animation_data.action=c.actions['idle']
    bpy.context.scene.frame_set(0)



def preview(c):
    scene=bpy.context.scene
    scene.render.engine='BLENDER_WORKBENCH'
    shade=scene.display.shading
    shade.light='STUDIO'
    shade.color_type='MATERIAL'
    shade.show_shadows=True
    shade.show_cavity=True
    shade.cavity_type='WORLD'
    shade.background_type='WORLD'
    scene.world=bpy.data.worlds.new('Studio')
    scene.world.color=(.19,.164,.136)
    scene.view_settings.view_transform='Standard'
    scene.render.resolution_x=scene.render.resolution_y=480
    scene.render.resolution_percentage=100
    data=bpy.data.cameras.new('Inspection')
    cam=bpy.data.objects.new('Inspection',data)
    bpy.context.collection.objects.link(cam)
    scene.camera=cam
    data.type='ORTHO'
    folder=PREVIEW/c.name
    folder.mkdir(parents=True,exist_ok=True)
    prop=None
    def render(label,direction,locked=False):
        deps=bpy.context.evaluated_depsgraph_get()
        ob=c.obj.evaluated_get(deps)
        pts=[ob.matrix_world@v.co for v in ob.data.vertices]
        if prop is not None:
            pts.extend(prop.matrix_world@v.co for v in prop.data.vertices)
        direction=Vector(direction).normalized()
        rot=(-direction).to_track_quat('-Z','Y')
        proj=[rot.inverted()@p for p in pts]
        lo=Vector([min(p[i] for p in proj) for i in range(3)])
        hi=Vector([max(p[i] for p in proj) for i in range(3)])
        if not locked:
            cam.location=rot@((lo+hi)*.5)+direction*10
            cam.rotation_euler=rot.to_euler()
            data.ortho_scale=max((hi-lo).x,(hi-lo).y)*1.18
        scene.render.filepath=str(folder/(label+'.png'))
        bpy.ops.render.render(write_still=True)
    for label,direction in [('front',(0,1,.02)),('side',(1,0,.02)),('three_quarter',(.65,1,2.245))]:
        render(label,direction)
    if hasattr(c,'actions'):
        for label,action in c.actions.items():
            c.arm.animation_data.action=action
            scene.frame_set(round(action.frame_range.y*(1 if label=='death' else .25 if label in ['run','walk'] else .62)))
            item={'club_overhead':'club','broom_sweep':'broom','torch_thrust':'torch'}.get(label)
            if item:
                prop=weapon(item,standalone=False)
                hand=c.arm.pose.bones['Grip1']
                prop.matrix_world=hand.matrix @ hand.bone.matrix_local.inverted() @ Matrix.Translation(hand.bone.head_local)
                bpy.context.view_layer.update()
            render('pose_'+label,(.82,1,.55))
            if prop is not None:
                bpy.data.objects.remove(prop,do_unlink=True)
                prop=None
        if c.name in ('peasant_man','terrier','lead_rat'):
            for label in ('run','death'):
                action=c.actions[label]
                c.arm.animation_data.action=action
                direction=Vector((1,.42,.19) if label=='run' else (.49,1,.23)).normalized()
                rot=(-direction).to_track_quat('-Z','Y')
                frames=[round(action.frame_range.y*i/(6 if label=='run' else 5)) for i in range(6)]
                bounds=[]
                for frame in frames:
                    scene.frame_set(frame)
                    obj=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
                    bounds.extend(rot.inverted() @ (obj.matrix_world @ v.co) for v in obj.data.vertices)
                low=Vector([min(p[i] for p in bounds) for i in range(3)])
                high=Vector([max(p[i] for p in bounds) for i in range(3)])
                cam.location=rot@((low+high)*.5)+direction*10
                cam.rotation_euler=rot.to_euler()
                data.ortho_scale=max((high-low).x,(high-low).y)*1.12
                for frame in frames:
                    scene.frame_set(frame)
                    render(f'strip_{label}_{frame:02d}',direction,locked=True)
    else:
        # Reconstruct four baked stride poses for inspection.
        raw=(c.out/'swarm_rat_vat.png').read_bytes()
        offset=raw.index(b'IDAT')
        size=struct.unpack('>I',raw[offset-4:offset])[0]
        rows=zlib.decompress(raw[offset+4:offset+4+size])
        for frame in [0,4,8,12]:
            for i,v in enumerate(c.obj.data.vertices):
                at=frame*(6*len(c.verts)+1)+1+6*i
                dx,dz,ny=[(t/65535-.5)*.56 for t in struct.unpack_from('>HHH',rows,at)]
                v.co=Vector(c.verts[i])+Vector((dx,-ny,dz))
            c.obj.data.update()
            render('pose_stride_%02d'%frame,(.82,1,.55))
    subprocess.run(['python',str(ROOT/'tools/blender/contact_sheet.py'),str(folder)],check=True)


def weapon(name,standalone=True):
    c=Character(name,1.1,{'Wood':(.21,.137,.085),'Accent':(.52,.39,.19),'Iron':(.12,.12,.105)},reset=standalone)
    if name=='broom':
        c.rod((0,-.29,.42),(0,.50,-.56),.032,'Wood',None)
        for i in range(-4,5):
            c.rod((i*.016,.47,-.52),(i*.055,.73,-.81+.018*abs(i)),.043,'Accent',None,.046)
        c.rod((-.127,.52,-.60),(.127,.52,-.60),.034,'Wood',None)
    else:
        c.rod((0,0,-.12),(0,.12,.83),.045,'Wood',None,.08)
        c.rings([(0,.13,z,r,r*.90) for z,r in
                 ([(.54,.08),(.71,.15),(.93,.174),(1.01,.106)] if name=='club' else
                  [(.70,.09),(.76,.14),(.90,.12)])],'Wood' if name=='club' else 'Iron',None)
        if name=='torch':
            c.rings([(0,.13,.84,.09,.10),(0,.12,.98,.15,.125),(.03,.13,1.13,.092,.084),
                     (-.034,.13,1.33,.009,.01)],'Accent',None)
    c.finish(False)
    if standalone:
        c.export()
    return c.obj


def generate(c):
    if 'Grip1' in c.joints:
        # Drop the shoulder seam and shorten the sleeve while keeping held props
        # and their grip pivots in the same local space.
        def fit(point, bone):
            x,y,z=point
            if bone.startswith(('Arm','Elbow','Grip')) or bone in ('Censer','ChainTip','Staff'):
                x *= .85 if c.name=='peasant_woman' else 1
                offset=.055
                if bone.startswith('Arm'):
                    offset+=.045*max(0,min(1,(z-1.39)/.33))
                return x,y,z-offset
            return point
        for i,(point,bone) in enumerate(zip(c.verts,c.weights)):
            c.verts[i]=tuple(k*c.scale for k in fit(tuple(k/c.scale for k in point),bone))
        for bone,(point,parent) in c.joints.items():
            c.joints[bone]=(fit(point,bone),parent)
    c.finish()
    animate(c)
    c.export()
    preview(c)
