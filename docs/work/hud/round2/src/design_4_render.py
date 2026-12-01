"""Rasterize the inline woodcut with the installed librsvg when browser profiles are unavailable."""
import ctypes as c
import os
from pathlib import Path
import re
from PIL import Image

root = Path(__file__).resolve().parents[1]
html = (root / "design_4.html").read_text(encoding="utf-8")
svg = html[html.index("<svg "):html.index("</svg>") + 6]
css = html.split("<style>")[1].split("</style>")[0]
css = css[css.index("svg{"):].replace("var(--ink)", "#201910").replace("var(--bone)", "#e0c49a")
svg = svg.replace("<defs>", "<style>" + css + "</style><defs>", 1)
svg = svg.replace('xmlns=', 'xmlns:xlink="http://www.w3.org/1999/xlink" xmlns=', 1).replace(' href=', ' xlink:href=')
data = svg.encode()
libdir = Path("C:/Program Files/GIMP 3/bin")
dlls = os.add_dll_directory(str(libdir))
rsvg = c.CDLL(str(libdir / "librsvg-2-2.dll"))
cairo = c.CDLL(str(libdir / "libcairo-2.dll"))
ptr, integer = c.c_void_p, c.c_int

def bind(lib, name, result, *args):
    func = getattr(lib, name)
    func.argtypes, func.restype = args, result
    return func

handle = bind(rsvg, "rsvg_handle_new_from_data", ptr, c.c_char_p, c.c_size_t, ptr)(data, len(data), None)
assert handle, "Invalid SVG"
surface = bind(cairo, "cairo_image_surface_create", ptr, integer, integer, integer)(0, 1920, 1080)
context = bind(cairo, "cairo_create", ptr, ptr)(surface)
assert bind(rsvg, "rsvg_handle_render_cairo", integer, ptr, ptr)(handle, context)
bind(cairo, "cairo_surface_flush", None, ptr)(surface)
pixels = bind(cairo, "cairo_image_surface_get_data", ptr, ptr)(surface)
layer = Image.frombytes("RGBa", (1920, 1080), c.string_at(pixels, 1920 * 1080 * 4), "raw", "BGRa").convert("RGBA")
world = Image.open(root.parent / "frame_nohud.png").convert("RGBA")
Image.alpha_composite(world, layer).convert("RGB").save(root / "design_4.png")
