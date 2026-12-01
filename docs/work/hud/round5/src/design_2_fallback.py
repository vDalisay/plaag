"""Render the static SVG with librsvg when sandboxed Chrome cannot start."""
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
svg = c.CDLL(str(bin_dir / 'librsvg-2-2.dll'))
cairo = c.CDLL(str(bin_dir / 'libcairo-2.dll'))
ptr = c.c_void_p
string = c.c_char_p
integer = c.c_int

def api(lib, name, result, *args):
    f = getattr(lib, name)
    f.restype, f.argtypes = result, args
    return f

class Rect(c.Structure):
    _fields_ = [(key, c.c_double) for key in ('x', 'y', 'w', 'h')]

html = (root / 'design_2.html').read_text(encoding='utf-8')
doc = ET.fromstring(html[html.index('<svg'):html.index('</svg>')+6])
ET.register_namespace('', 'http://www.w3.org/2000/svg')
items = list(doc.findall('.//*[@data-box]'))
for i, item in enumerate(items):
    item.set('id', f'metric{i}')
data = ET.tostring(doc, encoding='utf-8')
handle = api(svg,'rsvg_handle_new_from_data',ptr,string,c.c_size_t,ptr)(data,len(data),None)
view = Rect(0,0,1920,1080)
surface = api(cairo,'cairo_image_surface_create',ptr,integer,integer,integer)(0,1920,1080)
ctx = api(cairo,'cairo_create',ptr,ptr)(surface)
assert api(svg,'rsvg_handle_render_document',integer,ptr,ptr,ptr,ptr)(handle,ctx,c.byref(view),None)
overlay = root / 'src/design_2_overlay.png'
assert api(cairo,'cairo_surface_write_to_png',integer,ptr,string)(surface,os.fsencode(overlay)) == 0
with Image.open(overlay) as ink, Image.open(root.parent / 'frame_nohud.png') as bg:
    for frame, suffix in [(bg,''),(bg.transpose(Image.Transpose.FLIP_TOP_BOTTOM),'_stress')]:
        result = frame.convert('RGBA')
        result.alpha_composite(ink.convert('RGBA'))
        result.convert('RGB').save(root / f'design_2{suffix}.png')
overlay.unlink()
geometry = api(svg,'rsvg_handle_get_geometry_for_layer',integer,ptr,string,ptr,ptr,ptr,ptr)
boxes = []
for item in items:
    logical = Rect()
    assert geometry(handle,('#'+item.get('id')).encode(),c.byref(view),None,c.byref(logical),None)
    x,y,w,h = logical.x,logical.y,logical.w,logical.h
    boxes.append(dict(name=item.get('data-box'),group=item.get('data-group'),cap=float(item.get('data-cap',0)),
                      box=list(map(round,(x,y,x+w,y+h)))))
check = runpy.run_path(str(root / 'tools/contrast.py'))['main']
check.__globals__['read_boxes'] = lambda _: boxes
sys.argv = ['contrast.py','2']
check()
