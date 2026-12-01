"""Rasterize the authored markup when the Chrome profile is unavailable."""
import ctypes as ct
import os
import re
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
markup = (root / 'design_6.html').read_text(encoding='utf-8')
style = re.search(r'<style>.*?</style>', markup).group()
svg = re.search(r'<svg .*?</svg>', markup).group()
svg = svg.replace('<defs>', style + '<defs>', 1).encode('utf-8')
bin_dir = Path('C:/Program Files/GIMP 3/bin')
dll_path = os.add_dll_directory(str(bin_dir))
rsvg = ct.CDLL(str(bin_dir / 'librsvg-2-2.dll'))
pixbuf = ct.CDLL(str(bin_dir / 'libgdk_pixbuf-2.0-0.dll'))

def bind(lib, name, result, *args):
    func = getattr(lib, name)
    func.restype = result
    func.argtypes = args
    return func

pointer = ct.c_void_p
handle = bind(rsvg, 'rsvg_handle_new_from_data', pointer, ct.c_char_p, ct.c_size_t, pointer)(svg, len(svg), None)
assert handle
image = bind(rsvg, 'rsvg_handle_get_pixbuf', pointer, pointer)(handle)
assert image
stride = bind(pixbuf, 'gdk_pixbuf_get_rowstride', ct.c_int, pointer)(image)
pixels = bind(pixbuf, 'gdk_pixbuf_get_pixels', pointer, pointer)(image)
layer = Image.frombytes('RGBA', (1920,1080), ct.string_at(pixels, stride*1080), 'raw', 'RGBA', stride)
base = Image.open(root.parent / 'frame_nohud.png').convert('RGBA')
Image.alpha_composite(base, layer).convert('RGB').save(root / 'design_6.png')
Image.alpha_composite(base.transpose(Image.Transpose.FLIP_TOP_BOTTOM), layer).convert('RGB').save(root / 'design_6_stress.png')
