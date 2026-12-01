"""Blender 4.4 entry point. Optional asset names after -- select a partial rebuild."""
import sys
import json
import struct
from pathlib import Path
sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parent))
from kit_buildings import HEIGHTS, building
from kit_props import NAMES, prop
from kit_mesh import *

def preview(name,root,kind):
    scene=bpy.context.scene
    scene.render.engine='BLENDER_EEVEE_NEXT'
    scene.eevee.taa_render_samples=12
    scene.render.resolution_x=520
    scene.render.resolution_y=416
    scene.render.resolution_percentage=100
    scene.render.dither_intensity=0
    scene.view_settings.view_transform='Standard'
    world=bpy.data.worlds.new('Paper')
    scene.world=world
    world.use_nodes=True
    nodes=world.node_tree.nodes
    links=world.node_tree.links
    bg=nodes.get('Background')
    mix=nodes.new('ShaderNodeMixRGB')
    mix.inputs[1].default_value=(.73,.73,.73,1)
    mix.inputs[2].default_value=rgb('CREAM')
    links.new(nodes.new('ShaderNodeLightPath').outputs['Is Camera Ray'],mix.inputs[0])
    links.new(mix.outputs[0],bg.inputs['Color'])
    sun=bpy.data.lights.new('Daylight','SUN')
    sun.energy=1.55
    light=bpy.data.objects.new('Daylight',sun)
    scene.collection.objects.link(light)
    light.rotation_euler=(.87,-.32,-.12)
    camera=bpy.data.cameras.new('Review')
    cam=bpy.data.objects.new('Review',camera)
    scene.collection.objects.link(cam)
    camera.type='ORTHO'
    scene.camera=cam
    pitch=math.radians(65)
    offset=Vector((0,-math.cos(pitch),math.sin(pitch)))
    cam.rotation_euler=(-offset).to_track_quat('-Z','Y').to_euler()
    bpy.context.view_layer.update()
    verts=[o.matrix_world@v.co for o in root.children if o.type=='MESH' for v in o.data.vertices]
    up=Vector((0,math.sin(pitch),math.cos(pitch)))
    xx=[p.x for p in verts]
    yy=[p.dot(up) for p in verts]
    camera.ortho_scale=max(max(xx)-min(xx),(max(yy)-min(yy))*1.25)*1.14
    cam.location=Vector(((max(xx)+min(xx))/2,0,0))+up*((max(yy)+min(yy))/2)+offset*30
    dest=QA/kind
    dest.mkdir(parents=True,exist_ok=True)
    for j in range(3 if kind=='buildings' else 1):
        for o in root.children:
            if o.name.startswith('Roof_Y'): o.hide_render=o.name!=f'Roof_Y{j}'
        suffix=f'_Y{j}' if kind=='buildings' else ''
        scene.render.filepath=str(dest/(name+suffix+'.png'))
        bpy.ops.render.render(write_still=True)

def generate(name, previews=True):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    root=empty(name)
    if name in HEIGHTS:
        kind='buildings'
        building(name,root)
    else:
        kind='props'
        prop(name).finish('Body',root)
    dest=ART/kind
    dest.mkdir(parents=True,exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(dest/(name+'.glb')),export_format='GLB',export_yup=True,
                              export_texcoords=True,export_animations=False)
    # Blender 4.4 gathers the MixRGB texture but drops its constant tint.
    # Preserve the embedded binary chunk verbatim and supply the glTF PBR factor.
    path=dest/(name+'.glb')
    data=path.read_bytes()
    end=20+struct.unpack_from('<I',data,12)[0]
    doc=json.loads(data[20:end])
    for mat in doc['materials']:
        mat['pbrMetallicRoughness']['baseColorFactor']=rgb(mat['name'].split('_',1)[1])
    chunk=json.dumps(doc,separators=(',',':')).encode()
    chunk+=b' '*(-len(chunk)%4)
    path.write_bytes(struct.pack('<4sIIII',b'glTF',2,20+len(chunk)+len(data)-end,len(chunk),0x4E4F534A)+chunk+data[end:])
    if previews: preview(name,root,kind)

if __name__=='__main__':
    names=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [*HEIGHTS,*NAMES]
    previews = "--no-preview" not in names
    names = [n for n in names if n != "--no-preview"] or [*HEIGHTS,*NAMES]
    for asset in names: generate(asset, previews)
