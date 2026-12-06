"""Measure the printed page colour of open ground in a film frame.
Usage: python page_rgb.py <frame.jpg> [<frame.jpg> ...]
For each frame: the median sRGB (0-255) of the brightest tier (open paper) in the
lit middle of the play area and at its left and right edges (clear of the HUD)."""
import sys
from PIL import Image


def paper(im, box):
    px = list(im.crop(box).getdata())
    px.sort(key=lambda p: p[0] * 0.299 + p[1] * 0.587 + p[2] * 0.114)
    top = px[int(len(px) * 0.55):int(len(px) * 0.9)]
    return tuple(sorted(c[i] for c in top)[len(top) // 2] for i in range(3))


for path in sys.argv[1:]:
    im = Image.open(path).convert("RGB")
    w, h = im.size
    lit = paper(im, (int(w * 0.35), int(h * 0.3), int(w * 0.65), int(h * 0.7)))
    left = paper(im, (0, int(h * 0.35), int(w * 0.07), int(h * 0.65)))
    right = paper(im, (int(w * 0.93), int(h * 0.35), w, int(h * 0.65)))
    print(f"{path.split(chr(92))[-1]}: lit {lit} left {left} right {right}")
