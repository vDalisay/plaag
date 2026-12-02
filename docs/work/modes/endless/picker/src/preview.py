"""Contact sheet of motifs, drawn with PIL (3x supersampled)."""
import sys, importlib
from PIL import Image, ImageDraw
from kit import *
COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31)}


def draw(layers, size=260, ground='b', box=(0, 0, 100, 100), rimw=0.0):
    ss = 3
    W = size * ss
    im = Image.new('RGB', (W, W), COL.get(ground, ground))
    sc = W / (box[2] - box[0])
    ls = list(layers)
    if rimw:
        ls = [('b', rim(layers, rimw))] + ls
    for role, g in ls:
        for p in polys(g):
            m = Image.new('L', (W, W), 0)
            d = ImageDraw.Draw(m)
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
            im.paste(COL[role], (0, 0), m)
    return im.resize((size, size), Image.LANCZOS)


def sheet(items, cols, size, out, **k):
    rows = (len(items) + cols - 1) // cols
    im = Image.new('RGB', (cols * (size + 8), rows * (size + 22)), (90, 80, 66))
    d = ImageDraw.Draw(im)
    for i, (n, l) in enumerate(items):
        x, y = (i % cols) * (size + 8) + 4, (i // cols) * (size + 22) + 4
        im.paste(draw(l, size, **k), (x, y))
        d.text((x + 2, y + size + 4), n, fill=(255, 241, 207))
    im.save(out)


if __name__ == '__main__':
    mod = importlib.import_module(sys.argv[1])
    names = sys.argv[3:]
    items = [(n, f()) for n, f in mod.MOTIFS.items() if not names or n in names]
    sheet(items, int(__import__('os').environ.get('COLS', 8)), 230, sys.argv[2], box=(-8, -8, 108, 108))
