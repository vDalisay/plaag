"""Bake independent wash, pen pressure and pebble outlines into a periodic metre-scaled tile."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

size = 512
rng = np.random.default_rng(8261)
white = rng.normal(size=(size, size))
y = np.fft.fftfreq(size)[:, None]
x = np.fft.rfftfreq(size)
spectrum = np.fft.rfft2(white)


def field(radius):
    filtered = np.fft.irfft2(spectrum * np.exp(-(x*x + y*y) * radius**2), s=white.shape)
    return Image.fromarray(np.clip(128 + 36 * filtered / filtered.std(), 0, 255).astype("uint8"))


marks = Image.new("L", (size,size))
pen = ImageDraw.Draw(marks)
for i in range(100):
    if i % 5 == 0:
        center = rng.integers(size,size=2)
    x0,y0 = (center + rng.normal(0,22,size=2).astype(int)) % size
    length = 3 + 17*rng.random()**2.6
    shade = int(rng.integers(130,230))
    for dx in (-size,0,size):
        for dy in (-size,0,size):
            a,b = x0+dx,y0+dy
            if i % 3:
                outline = [(a,b+length*.23),(a+length*.28,b),(a+length*.78,b+.4),
                           (a+length,b+length*.21),(a+length*.77,b+length*.5),(a+length*.18,b+length*.47)]
                pen.polygon(outline,fill=shade)
                pen.polygon(outline[:3]+[(a+length*.88,b+length*.24),(a+length*.19,b+length*.30)],fill=48)
                continue
            pen.line([(a,b),(a+length*.5,b+1),(a+length,b+length*.3)],fill=shade,width=2)
Image.merge("RGB", (field(115),field(19),marks)).save(
    Path(__file__).resolve().parents[1] / "Assets/ink/textures/wash.png")
