"""Rasterize the inline SVG at double resolution and composite over the game frame."""
import ctypes as c
import os
from pathlib import Path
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
def rasterize(svg, scale=1):
    """Render an SVG into a straight-alpha Pillow image."""
    data = svg.encode()
    handle = bind(rsvg,'rsvg_handle_new_from_data',p,c.c_char_p,c.c_size_t,p)(data,len(data),None)
    surface = bind(cairo,'cairo_image_surface_create',p,c.c_int,c.c_int,c.c_int)(0,1920*scale,1080*scale)
    context = bind(cairo,'cairo_create',p,p)(surface)
    try:
        bind(cairo,'cairo_scale',None,p,c.c_double,c.c_double)(context,scale,scale)
        if not bind(rsvg,'rsvg_handle_render_cairo',c.c_int,p,p)(handle,context):
            raise RuntimeError('SVG render failed')
        bind(cairo,'cairo_surface_flush',None,p)(surface)
        pixels = bind(cairo,'cairo_image_surface_get_data',p,p)(surface)
        size = (1920*scale,1080*scale)
        raw = c.string_at(pixels,size[0]*size[1]*4)
        return Image.frombytes('RGBa',size,raw,'raw','BGRa').convert('RGBA')
    finally:
        bind(cairo,'cairo_destroy',None,p)(context)
        bind(cairo,'cairo_surface_destroy',None,p)(surface)
        obj = c.CDLL(str(bin_dir/'libgobject-2.0-0.dll'))
        bind(obj,'g_object_unref',None,p)(handle)


def inline_svg():
    html = (root/'design_3.html').read_text(encoding='utf-8')
    return html[html.index('<svg'):html.index('</svg>')+6]


if __name__ == '__main__':
    overlay = rasterize(inline_svg(),2).resize((1920,1080),Image.Resampling.LANCZOS)
    background = Image.open(root.parent/'frame_nohud.png').convert('RGBA')
    for flipped, name in [(False, 'design_3.png'), (True, 'design_3_stress.png')]:
        scene = background.transpose(Image.Transpose.FLIP_TOP_BOTTOM) if flipped else background
        Image.alpha_composite(scene, overlay).convert('RGB').save(root/name)
