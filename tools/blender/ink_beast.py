"""Palette, anatomical UV regions and orthographic pose proofs for the M3a cast."""
from pathlib import Path
import math
import json
import random
import subprocess
import sys
import struct
import zlib

import bpy
from mathutils import Vector
from character import PREVIEW, animate, ink_palette

# Blender and the project's Pillow-equipped host both use CPython 3.11.
sys.path.append(subprocess.check_output(
    ['python', '-c', 'import PIL;print(PIL.__path__[0])'], text=True
).strip().rsplit(str(Path('/')), 1)[0])
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HEX = dict(CREAM="EFE3C8", CREAM_SHADE="D8C6A2", INK="2A211B", BROWN="8B6B4E",
           BROWN_DARK="5E4A3A", BROWN_LIGHT="B8946A", BLUE="4F6A92", RED="B5523B", SKIN="E2C29A")
PAPER = (239, 227, 200)
TILE = 256
REGIONS = ['coat','face','ear','rings','grain','fold','bone','skull','plain']


def atlas(c):
    """Nine padded UV islands. Coordinates below are in pen-space, y down."""
    img = Image.new('RGB',(3*TILE,3*TILE),'white')
    for index, region in enumerate(REGIONS):
        part = Image.new('RGB',(TILE,TILE),'white')
        pen = ImageDraw.Draw(part)
        rng = random.Random(c.name + region)
        def stroke(points, width=2.8):
            tone = rng.randint(68,108)
            for k, (a,b) in enumerate(zip(points,points[1:])):
                pen.line([a,b], fill=(tone,)*3,
                         width=max(1,round(width*(1-k/len(points)))))
        if region in ('coat','face'):
            if c.name=='lead_rat' and region=='coat':
                for j in range(285):
                    x,y=rng.randrange(256),rng.randrange(256)
                    drift=(x-128)*.115+rng.uniform(-3,3)
                    length=rng.uniform(12,31)
                    stroke([(x,y),(x+drift*.34,y+length*.54),(x+drift,y+length)],2.4)
            for row in range(14 if region=='coat' else 8):
                for col in range(10):
                    x=col*27+rng.randrange(-9,10)
                    y=row*20+rng.randrange(-8,9)
                    dx=(x-128)*.10
                    length=rng.uniform(11,29)
                    stroke([(x,y),(x+dx*.7,y+length*.55),(x+dx,y+length)])
                    if rng.random()<.38:
                        stroke([(x+4,y+5),(x+dx+5,y+length*.83),(x+dx,y+length)])
            if region=='face':
                if c.name=='swarm_rat':
                    for s in (-1,1):
                        eye=128+s*64
                        pen.ellipse((eye-10,153,eye+10,173),fill=(70,)*3)
                for sign in (-1,1):
                    for j in range(4):
                        if c.name=='lead_rat':
                            stroke([(128+sign*(10+2*j),64+j*7),
                                    (128+sign*32,61+j*10),(128+sign*68,54+j*15)],4)
                            continue
                        x=128+sign*(15+3*j)
                        stroke([(x,47+j*8),(x+sign*18,42+j*10),
                                (x+sign*(44+j*4),38+j*13)],4)
        elif region=='ear':
            for inset in (0,16):
                stroke([(49+inset,168),(48+inset,117),(64+inset,78),(106,56+inset),
                        (143,54+inset),(181-inset,77),(204-inset,121),(196-inset,164)],5)
        elif region=='rings':
            for y in range(0,257,15):
                stroke([(0,y),(60,y-2),(128,y+2),(182,y+4),(255,y+1)],4)
        elif region in ('grain','fold','bone'):
            count={'grain':48,'fold':22,'bone':15}[region]
            for j in range(count):
                x,y=rng.randrange(256),rng.randrange(256)
                l=rng.randrange(14,94)
                stroke([(x,y),(x+2,y+l*.3),(x-2,y+l*.76),(x+1,y+l)],3)
            if region=='bone':
                for y in (36,200):
                    stroke([(28,y),(69,y+9),(107,y+5),(142,y+13),(195,y+2)],4)
        elif region=='plain' and c.name=='skeleton':
            stroke([(8,177),(54,178),(107,175),(162,178),(205,173),(250,174)],12)
        elif region=='skull' and c.name=='rat_catcher':
            for side in (-1,1):
                def fold(points,width):
                    stroke([(128+side*x,y) for x,y in points],width)
                fold([(4,217),(19,213),(36,207),(52,198),(67,190),(80,180)],5)
                fold([(39,200),(53,193),(68,186)],2)
                fold([(88,172),(83,145),(76,128),(80,136)],4)
                fold([(52,77),(34,61),(22,56)],3)
                fold([(10,79),(5,110),(8,128)],2)
                for j in range(40):
                    x,y=rng.randrange(4,109),rng.randrange(53,213)
                    fold([(x,y),(x+2,y+4),(x+3,y+6)],2)
        elif region=='skull':
            stroke([(123,28),(117,57),(131,73),(122,88),(136,103),(128,118)],4)
            for s in (-1,1):
                stroke([(128+s*16,159),(128+s*30,145),(128+s*62,142),
                        (128+s*81,156),(128+s*68,176)],5)
        img.paste(part,((index%3)*TILE,(index//3)*TILE))
    name=c.name+('_fur' if c.name in ('swarm_rat','cat','terrier','lead_rat') else '_ink')
    path=c.out/(name+'.png')
    img.save(path)
    return bpy.data.images.load(str(path))


def decorate(c, mapping, classify):
    mesh=c.obj.data
    image=atlas(c)
    uv=mesh.uv_layers.get('UVMap') or mesh.uv_layers.new(name='UVMap')
    uv.active_render=True
    old=list(c.materials)
    slots={}
    mesh.materials.clear()
    for face,original in zip(mesh.polygons,c.indices):
        coords=[Vector(c.verts[i])/c.scale for i in face.vertices]
        center=sum(coords,Vector())/len(coords)
        bone=c.weights[face.vertices[0]]
        label,region=classify(old[original],bone,center)
        rib_uv=getattr(c,'rib_uv',{})
        rib=face.vertices[0] in rib_uv
        if rib: region='plain'
        label=mapping.get(label,label)
        if label not in slots:
            mat=bpy.data.materials.new(label)
            swatch=label.split('_',1)[1]
            if c.name=='swarm_rat': swatch='CREAM'
            rgb=tuple(bytes.fromhex(HEX[swatch]))
            linear=ink_palette(m=tuple(v/255 for v in rgb))['m']
            mat.diffuse_color=(*linear,1)
            mat.use_nodes=True
            bs=mat.node_tree.nodes.get('Principled BSDF')
            bs.inputs['Roughness'].default_value=1
            bs.inputs['Base Color'].default_value=(*linear,1)
            if not label.startswith(('Ink_','Glow_')):
                tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
                tex.image=image
                mult=mat.node_tree.nodes.new('ShaderNodeMixRGB')
                mult.blend_type='MULTIPLY'
                mult.inputs[0].default_value=1
                mult.inputs[2].default_value=(*linear,1)
                mat.node_tree.links.new(tex.outputs['Color'],mult.inputs[1])
                mat.node_tree.links.new(mult.outputs[0],bs.inputs['Base Color'])
            slots[label]=len(mesh.materials)
            mesh.materials.append(mat)
        face.material_index=slots[label]
        island=REGIONS.index('skull' if region=='hood' else region)
        for i,p in zip(face.loop_indices,coords):
            x,y,z=p
            if region=='face':
                u,v=(.5+x/.34,(.69-y)/.34) if c.name=="lead_rat" else (.5+x/.42,(.8-y)/.44)
            elif region=='ear':
                side=1 if center.x>0 else -1
                u=.5+(x-side*.14)/.19
                v=.53
                if c.name=='cat': v=(.97-z)/.19
                elif c.name=='lead_rat': v=(.563-z)/.20
                else: v=(.48-z)/.18
            elif region=='rings':
                u=.5+x/.6
                v=(-y-.27)/1.12
            elif region=='coat':
                u=.5+x/(.72 if c.name=="lead_rat" else .5)
                v=(.43-y)/.94
            elif region=='hood':
                u,v=.5+x/.64,(y+.265)/.76
            elif region=='skull':
                u=.5+x/.44
                v=(2.41-z+.15*y)/.53
            elif region in ('fold','bone','grain'):
                u=(x if abs(face.normal.y)>abs(face.normal.x) else y)
                v=-z
                if abs(face.normal.z)>.65: u,v=x,y
                # Repeated planar projection with one common tile origin per polygon.
                uc=(center.x if abs(face.normal.y)>abs(face.normal.x) else center.y)
                vc=-center.z
                if abs(face.normal.z)>.65: uc,vc=center.x,center.y
                u=.5+(u-uc)+(.25*math.sin(uc*10))
                v=.5+(v-vc)+(.18*math.sin(vc*6))
            elif rib: u,v=rib_uv[mesh.loops[i].vertex_index]
            else: u=v=.5
            u=max(.006,min(.994,u)); v=max(.006,min(.994,v))
            uv.data[i].uv=((island%3+u)/3,1-(island//3+v)/3)


def animal_region(name):
    def classify(mat,bone,p):
        x,y,z=p
        if bone.startswith('Tail'):
            return ('Skin','rings') if name=='lead_rat' else ('Fur','plain')
        if name=='terrier' and bone=='Head' and (y>.595 or (y<.55 and z>.738)):
            return 'Accent','face'
        if name=='cat' and bone=='Head' and mat=='Skin':
            return 'Skin','ear'
        if mat=='Skin' and bone=='Head' and y<.38:
            return mat,'ear'
        return mat,('face' if bone in ('Head','Jaw') else 'coat')
    return classify


def finish(c, palette, classify, refine_actions=None):
    # Fit sleeve and hand pivots exactly as character.generate does before binding.
    def fit(p,bone):
        x,y,z=p
        if bone.startswith(('Arm','Elbow','Grip')) or bone=='Staff':
            z-=.055+(.045*max(0,min(1,(z-1.39)/.33)) if bone.startswith('Arm') else 0)
        return x,y,z
    if 'Grip1' in c.joints:
        c.verts=[tuple(q*c.scale for q in fit(Vector(p)/c.scale,b))
                 for p,b in zip(c.verts,c.weights)]
        c.joints={b:(fit(p,b),parent) for b,(p,parent) in c.joints.items()}
    c.finish()
    decorate(c,palette,classify)
    if c.name=='skeleton':
        c.name='peasant_man'
        animate(c)
        c.name='skeleton'
        death=c.actions['death']
        c.arm.animation_data.action=death
        bpy.context.scene.frame_set(19)
        lie=bpy.data.actions.new('lie')
        c.arm.animation_data.action=lie
        for b in c.arm.pose.bones:
            for f in (0,24):
                for prop in ('location','rotation_euler'):
                    b.keyframe_insert(data_path=prop,frame=f)
        for a in list(c.actions.values()):
            if a!=death: bpy.data.actions.remove(a)
        c.actions={'death':death,'lie':lie}
    else:
        animate(c)
    if refine_actions:
        refine_actions(c)
    export(c)
    review(c)


def export(c):
    """Keep the grayscale PNG and the linear tint separate in glTF's PBR inputs."""
    links=[]
    for mat in c.obj.data.materials:
        nodes=mat.node_tree.nodes
        tex=next((n for n in nodes if n.type=='TEX_IMAGE'),None)
        if tex:
            pin=nodes['Principled BSDF'].inputs['Base Color']
            links.append((mat,pin,pin.links[0].from_socket))
            mat.node_tree.links.new(tex.outputs['Color'],pin)
    c.export()
    path=c.out/(c.name+'.glb')
    raw=path.read_bytes()
    count=struct.unpack_from('<I',raw,12)[0]
    gltf=json.loads(raw[20:20+count])
    for mat in gltf['materials']:
        pbr=mat['pbrMetallicRoughness']
        pbr['baseColorFactor']=list(c.obj.data.materials[mat['name']].diffuse_color)
    data=json.dumps(gltf,separators=(',',':')).encode()
    data+=b' '*(-len(data)%4)
    binary=raw[20+count:]
    path.write_bytes(raw[:8]+struct.pack('<II',20+len(data)+len(binary),len(data))+b'JSON'+data+binary)
    for mat,pin,socket in links:
        mat.node_tree.links.new(socket,pin)


def review(c):
    """Render six evaluated mesh poses with one locked orthographic camera per strip."""
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.cycles.samples=24
    scene.cycles.use_denoising=True
    scene.render.threads_mode='FIXED'
    scene.render.threads=6
    scene.render.film_transparent=True
    scene.view_settings.view_transform='Standard'
    scene.world=bpy.data.worlds.new('Paper light')
    scene.world.use_nodes=True
    scene.world.node_tree.nodes['Background'].inputs[0].default_value=(1,1,1,1)
    scene.world.node_tree.nodes['Background'].inputs[1].default_value=.92
    lamp=bpy.data.lights.new('Raking daylight','SUN')
    lamp.energy=1.1
    light=bpy.data.objects.new('Raking daylight',lamp)
    scene.collection.objects.link(light)
    light.rotation_euler=(.48,-.62,-.3)
    camera=bpy.data.cameras.new('65 degree proof')
    cam=bpy.data.objects.new('Inspection',camera)
    scene.collection.objects.link(cam)
    scene.camera=cam
    # Face the nose towards the lower edge as on the A-series sheets.
    direction=Vector((0,math.cos(math.radians(65)),math.sin(math.radians(65))))
    rot=(-direction).to_track_quat('-Z','Y')
    cam.rotation_euler=rot.to_euler()
    camera.type='ORTHO'
    folder=PREVIEW/c.name
    folder.mkdir(exist_ok=True,parents=True)
    actions=getattr(c,'actions',{'run':None})
    if not hasattr(c,'arm'):
        vat=(c.out/'swarm_rat_vat.png').read_bytes()
        rows=zlib.decompress(vat[vat.index(b'IDAT')+4:-12-4])
    if c.name=='swarm_rat':
        # Show an adult brown instance tint in the proof; the exported base stays neutral.
        mult=next(n for n in c.obj.data.materials[0].node_tree.nodes if n.type=='MIX_RGB')
        mult.inputs[2].default_value=(*ink_palette(m=(139/255,107/255,78/255))['m'],1)
    for label in ['top65',*actions]:
        single=label=='top65'
        action=next(iter(actions.values())) if single else actions[label]
        end=int(action.frame_range.y) if action else 16
        if action: c.arm.animation_data.action=action
        frames=[0] if single else [round(end*i/(6 if label in ('idle','run','walk','feed') else 5)) for i in range(6)]
        copies=[]
        points=[]
        for frame in frames:
            if action: scene.frame_set(frame)
            else:
                for i,v in enumerate(c.obj.data.vertices):
                    dx,dz,ny=[(q/65535-.5)*.56 for q in struct.unpack_from('>HHH',rows,frame*(len(c.verts)*6+1)+1+6*i)]
                    v.co=Vector(c.verts[i])+Vector((dx,-ny,dz))
                c.obj.data.update()
            evaluated=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
            mesh=bpy.data.meshes.new_from_object(evaluated)
            ob=bpy.data.objects.new('Proof pose',mesh)
            scene.collection.objects.link(ob)
            copies.append(ob)
            points.extend(rot.inverted()@v.co for v in mesh.vertices)
        lo=Vector([min(p[i] for p in points) for i in range(3)])
        hi=Vector([max(p[i] for p in points) for i in range(3)])
        tile=max((hi-lo).x,(hi-lo).y)*1.16
        for i,ob in enumerate(copies):
            ob.location=rot@Vector((tile*(i-(len(frames)-1)/2),0,0))
        cam.location=rot@((lo+hi)*.5)+direction*15
        camera.ortho_scale=tile*len(frames)
        size=520 if single else 236
        scene.render.resolution_x=size*len(frames)
        scene.render.resolution_y=size
        scene.render.resolution_percentage=100
        c.obj.hide_render=True
        path=folder/(label+('' if single else '_strip')+'.png')
        scene.render.filepath=str(path)
        bpy.ops.render.render(write_still=True)
        with Image.open(path) as raw: layer=raw.convert('RGBA')
        canvas=Image.new('RGB',(layer.width,size+(0 if single else 32)),PAPER)
        canvas.paste((59,43,33),(0,0,layer.width,size),layer.getchannel('A').filter(ImageFilter.MaxFilter(3)))
        canvas.paste(layer,(0,0),layer)
        if not single:
            pen=ImageDraw.Draw(canvas)
            font=ImageFont.truetype('C:/Windows/Fonts/georgia.ttf',15)
            for i,f in enumerate(frames):
                pen.text(((i+.5)*size,size+13),f'{label.replace("_"," ")}   |   {f:02}',anchor='mm',fill=(67,49,36),font=font)
        canvas.save(path)
        for ob in copies:
            mesh=ob.data
            bpy.data.objects.remove(ob,do_unlink=True)
            bpy.data.meshes.remove(mesh)
        c.obj.hide_render=False

