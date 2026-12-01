"""Render with librsvg when headless Chrome is unavailable."""
import ctypes as c
import os
import runpy
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
bin_dir = Path('C:/Program Files/GIMP 3/bin')
dll_path = os.add_dll_directory(str(bin_dir))
svg = c.CDLL(str(bin_dir/'librsvg-2-2.dll'))
cairo = c.CDLL(str(bin_dir/'libcairo-2.dll'))
P, I, S = c.c_void_p, c.c_int, c.c_char_p

def bind(lib, name, ret, *args):
    f = getattr(lib, name)
    f.restype, f.argtypes = ret, args
    return f

class Rect(c.Structure):
    _fields_ = [(k,c.c_double) for k in ('x','y','w','h')]

html = (root/'design_6.html').read_text(encoding='utf-8')
ET.register_namespace('', 'http://www.w3.org/2000/svg')
tree = ET.fromstring(html[html.index('<svg'):html.index('</svg>')+6])
items = tree.findall('.//*[@data-box]')
for i,e in enumerate(items):
    e.set('id', f'check{i}')
data = ET.tostring(tree, encoding='utf-8')
handle = bind(svg,'rsvg_handle_new_from_data',P,S,c.c_size_t,P)(data,len(data),None)
view = Rect(0,0,1920,1080)
surface = bind(cairo,'cairo_image_surface_create',P,I,I,I)(0,1920,1080)
context = bind(cairo,'cairo_create',P,P)(surface)
assert bind(svg,'rsvg_handle_render_document',I,P,P,P,P)(handle,context,c.byref(view),None)
buf = bind(cairo,'cairo_image_surface_get_data',P,P)(surface)
# Cairo pixels are premultiplied BGRA, Pillow RGBa is premultiplied RGBA.
raw = Image.frombytes('RGBA',(1920,1080),c.string_at(buf,1920*1080*4),'raw','BGRA')
hud = Image.frombytes('RGBa',raw.size,raw.tobytes()).convert('RGBA')
bg = Image.open(root.parent/'frame_nohud.png').convert('RGBA')
for suffix,base in [('',bg),('_stress',bg.transpose(Image.Transpose.FLIP_TOP_BOTTOM))]:
    Image.alpha_composite(base,hud).convert('RGB').save(root/f'design_6{suffix}.png')
geometry = bind(svg,'rsvg_handle_get_geometry_for_layer',I,P,S,P,P,P,P)
boxes = []
for i,e in enumerate(items):
    rect = Rect()
    assert geometry(handle,f'#check{i}'.encode(),c.byref(view),None,c.byref(rect),None)
    boxes.append(dict(name=e.get('data-box'),group=e.get('data-group'),cap=float(e.get('data-cap',0)),
                      box=[round(v) for v in [rect.x,rect.y,rect.x+rect.w,rect.y+rect.h]]))
main = runpy.run_path(str(root/'tools/contrast.py'))['main']
main.__globals__['read_boxes'] = lambda n: boxes
sys.argv = [sys.argv[0],'6']
main()

