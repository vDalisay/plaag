"""Rasterize the inline SVG at double resolution and composite over the game frame."""
import ctypes as c
import os
from pathlib import Path
import re
from PIL import Image

root = Path(__file__).resolve().parents[1]
bin_dir = Path('C:/Program Files/GIMP 3/bin')
dll_dir = os.add_dll_directory(str(bin_dir))
cairo = c.CDLL(str(bin_dir/'libcairo-2.dll'))
rsvg = c.CDLL(str(bin_dir/'librsvg-2-2.dll'))

def bind(lib, name, result, *args):
    func = getattr(lib, name)
    func.argtypes = args
    func.restype = result
    return func

p = c.c_void_p
html = (root/'design_5.html').read_text(encoding='utf-8')
css = re.search(r'<style>(.*?)</style>', html).group(1).split('text{',1)[1]
svg = html[html.index('<svg'):html.index('</svg>')+6]
data = svg.replace('<defs>', '<style>text{'+css+'</style><defs>',1).encode()
handle = bind(rsvg,'rsvg_handle_new_from_data',p,c.c_char_p,c.c_size_t,p)(data,len(data),None)
surface = bind(cairo,'cairo_image_surface_create',p,c.c_int,c.c_int,c.c_int)(0,3840,2160)
context = bind(cairo,'cairo_create',p,p)(surface)
bind(cairo,'cairo_scale',None,p,c.c_double,c.c_double)(context,2,2)
assert bind(rsvg,'rsvg_handle_render_cairo',c.c_int,p,p)(handle,context)
target = root/'design_5.png'
assert bind(cairo,'cairo_surface_write_to_png',c.c_int,p,c.c_char_p)(surface,os.fsencode(target)) == 0
with Image.open(target) as f:
    overlay = f.convert('RGBA').resize((1920,1080),Image.Resampling.LANCZOS)
background = Image.open(root.parent/'frame_nohud.png').convert('RGBA')
Image.alpha_composite(background,overlay).convert('RGB').save(target)
