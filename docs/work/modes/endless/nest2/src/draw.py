"""PIL rendering of cut layers, for the sheets and previews of the NEST2 lane.
The engine's film decides; this is for cutting."""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'picker', 'src'))
from PIL import Image, ImageDraw
from kit import polys

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30),
       'g': (107, 97, 87), 'h': (255, 241, 207), 'e': (196, 67, 47)}
DIMS = [(255, 241, 207), (168, 151, 122), (107, 97, 87), (43, 36, 31)]


def render(box, layers, px, dim=0, ss=3):
    """Layers [(role, geometry)] in a box [x, y, w, h] as RGBA, px pixels per unit."""
    W, H = max(1, int(box[2] * px * ss)), max(1, int(box[3] * px * ss))
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    sc = px * ss
    for role, g in layers:
        col = COL[role]
        if dim and role in ('b', 'h', 'g'):
            col = DIMS[dim]
        if dim >= 2 and role in ('r', 'y', 'e'):
            col = COL['k'] if role != 'y' else DIMS[dim]
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
        im.paste(col + (255,), (0, 0), m)
    return im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)


def sheet(out, cells, cell=160, cols=8, ground=(25, 21, 18), label=True):
    """cells: [(name, RGBA image)]."""
    rows = (len(cells) + cols - 1) // cols
    im = Image.new('RGB', (cols * (cell + 10), rows * (cell + 26)), ground)
    d = ImageDraw.Draw(im)
    for i, (n, c) in enumerate(cells):
        x, y = (i % cols) * (cell + 10) + 5, (i // cols) * (cell + 26) + 5
        im.paste(c, (x + (cell - c.width) // 2, y + (cell - c.height) // 2), c)
        if label:
            d.text((x, y + cell + 4), n, fill=(168, 151, 122))
    im.save(out)
