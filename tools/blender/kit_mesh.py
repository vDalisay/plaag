"""Mesh vocabulary in Blender metres. The street-facing direction is negative Y."""
import math
import random
from pathlib import Path
import bpy
from mathutils import Vector

ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'Assets/kit'
QA=ROOT/'docs/work/kit'
COLORS=dict(LINEN='E6D6B4',CREAM='EFE3C8',CREAM_SHADE='D8C6A2',STONE='CBBE9F',SKIN='E2C29A',INK='2A211B',
            BROWN_DARK='5E4A3A',BROWN='8B6B4E',BROWN_LIGHT='B8946A',RED='B5523B',
            RED_DARK='8E3B2B',OCHRE='C9973F',OCHRE_LIGHT='DDB46A',BLUE='4F6A92',
            BLUE_DARK='3B5072',SAGE='6E7F4A',SAGE_DARK='55633A',METAL='A9A699')
TEXTURES=dict(Wood='planks',Stone='stone_blocks',Cloth='cloth',Leaf='leaf',Shingle='shingle',
              Thatch='thatch',Tile='tile',Rope='rope',Wicker='wicker',Plaster='plaster',Fur='fur')
W='Wood_BROWN'
D='Wood_BROWN_DARK'
L='Wood_BROWN_LIGHT'
S='Stone_STONE'
M='Metal_METAL'
I='Ink_INK'
P='Plaster_CREAM_SHADE'
R='Rope_OCHRE'
G='Leaf_SAGE'
GD='Leaf_SAGE_DARK'
C='Cloth_CREAM'
RED='Cloth_RED'
BLUE='Water_BLUE'
TAU=math.tau

def rgb(swatch):
    def linear(v): return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
    return tuple(linear(int(COLORS[swatch][i:i+2],16)/255) for i in (0,2,4))+(1,)

def material(label):
    m=bpy.data.materials.get(label)
    if m: return m
    surface,swatch=label.split('_',1)
    m=bpy.data.materials.new(label)
    m.use_nodes=True
    m.diffuse_color=rgb(swatch)
    tree=m.node_tree
    shader=tree.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=1
    shader.inputs['Base Color'].default_value=rgb(swatch)
    if surface in TEXTURES:
        tex=tree.nodes.new('ShaderNodeTexImage')
        drawing = 'planks' if label in ('Shingle_CREAM_SHADE','Shingle_BROWN_LIGHT') else TEXTURES[surface]
        if label in ("Tile_BLUE", "Tile_STONE"):
            drawing = "slate"
        if label in ("Thatch_RED", "Thatch_CREAM_SHADE"):
            drawing = "cloth"
        tex.image=bpy.data.images.load(str(ROOT/'Assets/ink/textures'/(drawing+'.png')),check_existing=True)
        mult=tree.nodes.new('ShaderNodeMixRGB')
        mult.blend_type='MULTIPLY'
        mult.inputs[0].default_value=1
        mult.inputs[2].default_value=rgb(swatch)
        tree.links.new(tex.outputs['Color'],mult.inputs[1])
        tree.links.new(mult.outputs[0],shader.inputs['Base Color'])
    return m

def empty(name,p=(0,0,0)):
    obj=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(obj)
    obj.location=p
    return obj

class Batch:
    def __init__(self):
        self.v=[]
        self.f=[]
        self.labels=[]
        self.grain=[]
        self.face_uvs={}
        self.wind_weights=None
    def mesh(self,verts,faces,mat):
        base=len(self.v)
        points=[tuple(v) for v in verts]
        self.v.extend(points)
        self.f.extend(tuple(base+i for i in f) for f in faces)
        self.labels.extend([mat]*len(faces))
        axis=None
        if mat.startswith('Wood_'):
            spans=[max(p[k] for p in points)-min(p[k] for p in points) for k in range(3)]
            axis=Vector(tuple(float(k==spans.index(max(spans))) for k in range(3)))
        self.grain.extend([axis]*len(faces))
    def face(self,verts,mat,uvs=None):
        if uvs is not None:
            self.face_uvs[len(self.f)]=uvs
        self.mesh(verts,[tuple(range(len(verts)))],mat)
    def box(self,p,size,mat):
        x,y,z=p
        a,b,c=[s/2 for s in size]
        self.mesh([(x+i*a,y+j*b,z+k*c) for k in (-1,1) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],
                  [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],mat)
    def rod(self,p,q,r,mat,n=8,tip=None):
        a,b=Vector(p),Vector(q)
        axis=(b-a).normalized()
        u=axis.orthogonal().normalized()
        v=axis.cross(u)
        verts=[o+radius*(u*math.cos(TAU*i/n)+v*math.sin(TAU*i/n)) for o,radius in
               [(a,r),(b,r if tip is None else tip)] for i in range(n)]
        self.mesh(verts,[tuple(reversed(range(n))),tuple(range(n,2*n))]+
                  [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],mat)
    def loft(self,p,rows,mat,n=10):
        x,y,z=p
        verts=[(x+a*math.cos(TAU*i/n),y+b*math.sin(TAU*i/n),z+h) for h,a,b in rows for i in range(n)]
        end=len(verts)-n
        self.mesh(verts,[tuple(reversed(range(n))),tuple(range(end,end+n))]+
                  [(k+i,k+(i+1)%n,k+(i+1)%n+n,k+i+n) for k in range(0,end,n) for i in range(n)],mat)
    def oval(self,p,r,mat,n=7):
        a,b,c=r
        self.loft(p,[(k*c,a*f,b*f) for k,f in [(-1,.23),(-.35,.91),(.37,1),(1,.32)]],mat,n)
    def finish(self,name,parent):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(self.v,[],self.f)
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent=parent
        names=list(dict.fromkeys(self.labels))
        for label in names: mesh.materials.append(material(label))
        uv=mesh.uv_layers.new()
        for face,label in zip(mesh.polygons,self.labels):
            face.material_index=names.index(label)
            n=face.normal
            u=Vector((1,0,0)) if abs(n.x)<.7 else Vector((0,1,0))
            axis=self.grain[face.index]
            if axis is not None and abs(axis.dot(n))<.88: u=axis
            u=(u-u.dot(n)*n).normalized()
            v=n.cross(u)
            if v.z<0: v=-v
            for corner,i in enumerate(face.loop_indices):
                p=mesh.vertices[mesh.loops[i].vertex_index].co
                if face.index in self.face_uvs:
                    uv.data[i].uv=self.face_uvs[face.index][corner]
                elif label in ('Shingle_CREAM_SHADE','Shingle_BROWN_LIGHT'):
                    uv.data[i].uv=(p.y*1.9, p.x*.81)
                elif name.startswith("Roof_") and label.startswith("Shingle_") and abs(n.x) > .48 and abs(n.x)>abs(n.y):
                    uv.data[i].uv=((p.y+5)/12, (p.x+3)/4)
                elif label.startswith(('Shingle_', 'Thatch_')):
                    uv.data[i].uv=((p.x+5.5+(abs(p.y)*.35 if label.startswith("Shingle_") else 0))/12, (abs(p.y)*1.3 + (.65 if p.y>0 else 0))/4)
                elif label.startswith('Tile_') and abs(n.z) > .3:
                    # Common roof coordinates across facets keep courses and straw bundles continuous.
                    uv.data[i].uv=((p.x+5.5)/12, abs(p.y)*1.3/8 + (.5 if p.y>0 else 0))
                else:
                    uv.data[i].uv=(p.dot(u),p.dot(v))
        if self.wind_weights:
            pins=mesh.uv_layers.new(name="Wind")
            for face,label in zip(mesh.polygons,self.labels):
                for i in face.loop_indices:
                    p=mesh.vertices[mesh.loops[i].vertex_index].co
                    weight,travel=self.wind_weights(p,label,face.index)
                    pins.data[i].uv=(weight,1-travel)
        return obj
