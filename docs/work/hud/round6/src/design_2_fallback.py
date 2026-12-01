"""Render with librsvg when the local Chrome process cannot start."""
import ctypes as C
import os
import sys
import re
from pathlib import Path
from xml.etree import ElementTree as ET
from PIL import Image
import numpy as np
from runpy import run_path

ROOT = Path(__file__).resolve().parents[1]
bin_path = Path('C:/Program Files/GIMP 3/bin')
dll_path = os.add_dll_directory(str(bin_path))
rsvg = C.CDLL(str(bin_path/'librsvg-2-2.dll'))
cairo = C.CDLL(str(bin_path/'libcairo-2.dll'))
ptr, string, integer = C.c_void_p, C.c_char_p, C.c_int
def api(lib,name,result,*args):
    fn=getattr(lib,name)
    fn.restype=result
    fn.argtypes=args
    return fn
class Rect(C.Structure):
    _fields_=[(s,C.c_double) for s in ('x','y','w','h')]
new=api(rsvg,'rsvg_handle_new_from_data',ptr,string,C.c_size_t,ptr)
geometry=api(rsvg,'rsvg_handle_get_geometry_for_layer',integer,ptr,string,ptr,ptr,ptr,ptr)
render=api(rsvg,'rsvg_handle_render_document',integer,ptr,ptr,ptr,ptr)
surface=api(cairo,'cairo_image_surface_create',ptr,integer,integer,integer)(0,1920,1080)
context=api(cairo,'cairo_create',ptr,ptr)(surface)
html=(ROOT/'design_2.html').read_text('utf-8')
svg=ET.fromstring(re.search(r'<svg.*?</svg>',html,re.S).group())
ET.register_namespace('','http://www.w3.org/2000/svg')
items=svg.findall('.//*[@data-box]')
for i,g in enumerate(items):
    g.set('id',f'check{i}')
data=ET.tostring(svg)
handle=new(data,len(data),None)
viewport=Rect(0,0,1920,1080)
assert render(handle,context,C.byref(viewport),None)
api(cairo,'cairo_surface_flush',None,ptr)(surface)
import io
stream = io.BytesIO()
Callback = C.CFUNCTYPE(integer, ptr, ptr, C.c_uint)
@Callback
def collect(_, chunk, size):
    stream.write(C.string_at(chunk,size))
    return 0
assert api(cairo,'cairo_surface_write_to_png_stream',integer,ptr,Callback,ptr)(surface,collect,None)==0
overlay = Image.open(io.BytesIO(stream.getvalue())).convert('RGBA')
for suffix in ['', '_stress']:
    with Image.open(ROOT.parent/'frame_nohud.png') as base:
        frame = base.convert('RGB') if not suffix else base.transpose(Image.Transpose.FLIP_TOP_BOTTOM).convert('RGB')
    frame.paste(overlay,mask=overlay.getchannel('A'))
    frame.save(ROOT/f'design_2{suffix}.png')
    frame.close()
if '--contrast' in sys.argv:
    check=run_path(str(ROOT/'tools/contrast.py'))
    for g in items:
        ink,logical=Rect(),Rect()
        assert geometry(handle,('#'+g.get('id')).encode(),C.byref(viewport),C.byref(ink),C.byref(logical),None)
        l,t,r,b=[round(i) for i in [logical.x,logical.y,logical.x+logical.w,logical.y+logical.h]]
        kind=g.get('data-group')
        values=[]
        for suffix in ['', '_stress']:
            with Image.open(ROOT/f'design_2{suffix}.png') as frame:
                crop=np.asarray(frame.crop((l-4,t-4,r+4,b+4)),dtype=float)
            values.append(check['measure'](crop,[4,4,r-l+4,b-t+4],kind.startswith('red')))
        print(g.get('data-box'),kind,g.get('data-cap','-'),*(round(i,2) for i in values),'FAIL' if min(values)<check['TARGET'][kind] else '')
