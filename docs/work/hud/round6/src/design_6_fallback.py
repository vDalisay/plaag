"""Rasterize the mockup with librsvg when sandboxed Chrome cannot start."""
import ctypes as c
import os
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT / 'tools'))
sys.dont_write_bytecode = True
from contrast import TARGET, measure

dlls = Path(os.environ['ProgramFiles']) / 'GIMP 3/bin'
search = os.add_dll_directory(str(dlls))

def bind(lib, name, ret, *args):
    fn = getattr(c.CDLL(str(dlls / lib)), name)
    fn.restype, fn.argtypes = ret,args
    return fn

P, I = c.c_void_p, c.c_int
new = bind('librsvg-2-2.dll','rsvg_handle_new_from_data',P,c.c_char_p,c.c_size_t,P)
pixbuf = bind('librsvg-2-2.dll','rsvg_handle_get_pixbuf',P,P)
pixels = bind('libgdk_pixbuf-2.0-0.dll','gdk_pixbuf_get_pixels',P,P)
unref = bind('libgobject-2.0-0.dll','g_object_unref',None,P)

def raster(data):
    handle = new(data,len(data),None)
    buf = pixbuf(handle)
    img = Image.frombytes('RGBA',(1920,1080),c.string_at(pixels(buf),1920*1080*4))
    unref(buf)
    unref(handle)
    return img

raw = (ROOT / 'design_6.html').read_text(encoding='utf-8')
svg = re.search(r'<svg.*?</svg>',raw,re.S)[0]
overlay = raster(svg.encode())
scene = Image.open(ROOT.parent / 'frame_nohud.png').convert('RGB')
frames = []
for suffix in ('','_stress'):
    im = scene.transpose(Image.Transpose.FLIP_TOP_BOTTOM) if suffix else scene.copy()
    im.paste(overlay,mask=overlay.getchannel('A'))
    frames.append(im)
    im.save(ROOT / f'design_6{suffix}.png')

# Both frames, with matching crops magnified for review.
sheet = Image.new('RGB',(960,630))
for side,im in enumerate(frames):
    for y,box in [(0,(840,0,1080,192)),(384,(840,509,1080,632))]:
        sheet.paste(im.crop(box).resize((480,2*(box[3]-box[1])),Image.Resampling.NEAREST),(side*480,y))
sheet.save(ROOT / 'src/design_6_review.png')

if '--contrast' in sys.argv:
    arrays = [np.asarray(im,dtype=float) for im in frames]
    ET.register_namespace('','http://www.w3.org/2000/svg')
    tree = ET.fromstring(svg)
    for g in tree:
        if 'data-box' not in g.attrib:
            continue
        single = ET.Element(tree.tag,tree.attrib)
        single.append(g)
        for node in g.iter():
            node.attrib.pop('stroke',None)
        box = raster(ET.tostring(single)).getchannel('A').getbbox()
        kind = g.get('data-group')
        a,b = [measure(arr,box,kind.startswith('red')) for arr in arrays]
        print(f"{g.get('data-box'):25s} {a:5.2f} {b:5.2f} target {TARGET[kind]}")
