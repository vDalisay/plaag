"""Rasterize the HTML's inline SVG over the supplied frame using librsvg."""
from pathlib import Path
import ctypes as c
import os
import re
from PIL import Image

folder = Path(__file__).resolve().parents[1]
bin_dir = Path(os.environ["ProgramFiles"]) / "GIMP 3/bin"
dll_dir = os.add_dll_directory(str(bin_dir))
rsvg = c.CDLL(str(bin_dir/"librsvg-2-2.dll"))
cairo = c.CDLL(str(bin_dir/"libcairo-2.dll"))
ptr = c.c_void_p

def bind(lib, name, returns, *args):
    func = getattr(lib, name)
    func.argtypes, func.restype = args, returns
    return func

html = (folder/"design_2.html").read_text(encoding="utf-8")
css = re.search(r'<style>.*?</style>',html,re.S).group()
svg = re.search(r'<svg.*?</svg>',html,re.S).group().replace('<title', css+'<title',1).encode()
handle = bind(rsvg,'rsvg_handle_new_from_data',ptr,c.c_char_p,c.c_size_t,ptr)(svg,len(svg),None)
surface = bind(cairo,'cairo_image_surface_create',ptr,c.c_int,c.c_int,c.c_int)(0,1920,1080)
context = bind(cairo,'cairo_create',ptr,ptr)(surface)
assert bind(rsvg,'rsvg_handle_render_cairo',c.c_int,ptr,ptr)(handle,context)
bind(cairo,'cairo_surface_flush',None,ptr)(surface)
data = bind(cairo,'cairo_image_surface_get_data',ptr,ptr)(surface)
layer=Image.frombytes("RGBa",(1920,1080),c.string_at(data,1920*1080*4),"raw","BGRa").convert("RGBA")
base=Image.open(folder.parent/"frame_nohud.png").convert("RGBA")
base.alpha_composite(layer)
base.convert("RGB").save(folder/"design_2.png")
