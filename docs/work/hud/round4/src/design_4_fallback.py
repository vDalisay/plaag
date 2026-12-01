"""Offline SVG render and geometry fallback for machines where Chrome cannot start."""
import ctypes as C
import os
import re
import sys
import runpy
from pathlib import Path
import xml.etree.ElementTree as ET
from PIL import Image

root = Path(__file__).resolve().parents[1]
dlls = Path(os.environ["ProgramFiles"]) / "GIMP 3/bin"
dll_path = os.add_dll_directory(str(dlls))
cairo = C.CDLL(str(dlls/"libcairo-2.dll"))
svg = C.CDLL(str(dlls/"librsvg-2-2.dll"))
ptr, string, integer = C.c_void_p, C.c_char_p, C.c_int

def bind(lib, name, result, *args):
    fn = getattr(lib, name)
    fn.argtypes = args
    fn.restype = result
    return fn

class Rect(C.Structure):
    _fields_ = [(k, C.c_double) for k in ("x", "y", "w", "h")]

viewport = Rect(0,0,1920,1080)
html = (root/"design_4.html").read_text(encoding="utf8")
doc = ET.fromstring(re.search(r"<svg .*?</svg>", html, re.S)[0])
items = list(doc.findall(".//*[@data-box]"))
for i, el in enumerate(items):
    el.set("id", f"measure{i}")
data = ET.tostring(doc)
handle = bind(svg,"rsvg_handle_new_from_data",ptr,string,C.c_size_t,ptr)(data,len(data),None)
surface = bind(cairo,"cairo_image_surface_create",ptr,integer,integer,integer)(0,1920,1080)
context = bind(cairo,"cairo_create",ptr,ptr)(surface)
assert bind(svg,"rsvg_handle_render_document",integer,ptr,ptr,ptr,ptr)(handle,context,C.byref(viewport),None)
bind(cairo,"cairo_surface_flush",None,ptr)(surface)
pixels = bind(cairo,"cairo_image_surface_get_data",ptr,ptr)(surface)
layer = Image.frombytes("RGBa",(1920,1080),C.string_at(pixels,1920*1080*4),"raw","BGRa").convert("RGBA")
bg = Image.open(root.parent/"frame_nohud.png").convert("RGBA")
for suffix, frame in [("",bg),("_stress",bg.transpose(Image.Transpose.FLIP_TOP_BOTTOM))]:
    Image.alpha_composite(frame,layer).convert("RGB").save(root/f"design_4{suffix}.png")

if "--contrast" in sys.argv:
    geometry = bind(svg,"rsvg_handle_get_geometry_for_layer",integer,ptr,string,ptr,ptr,ptr,ptr)
    boxes=[]
    for el in items:
        ink,logical=Rect(),Rect()
        assert geometry(handle,("#"+el.get("id")).encode(),C.byref(viewport),C.byref(ink),C.byref(logical),None)
        x,y,w,h=logical.x,logical.y,logical.w,logical.h
        boxes.append(dict(name=el.get("data-box"),group=el.get("data-group"),cap=float(el.get("data-cap",0)),box=list(map(round,[x,y,x+w,y+h]))))
    check=runpy.run_path(str(root/"tools/contrast.py"))["main"]
    check.__globals__["read_boxes"]=lambda n:boxes
    sys.argv=["contrast.py","4"]
    check()
