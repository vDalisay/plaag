"""The Lead Rat's whole figure (lead.py) in its drawings, on the moon and on the black,
for cutting it. python -B look_fig.py out.png [px]
The engine's film decides; this is for cutting."""
import sys
from PIL import Image, ImageDraw
from kit import *
import lead

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
BOX = (-100, -60, 260, 200)


def printed(layers):
    """As menus.py's build() prints a rimmed piece: one rim under the whole, the knife on the rest."""
    out = [('h', rim([(0, unary_union([g for _, g in layers]).buffer(-.95).buffer(.95))], 1.7).simplify(.3))]
    return out + [(r, knife(g, .12, .16)) for r, g in layers if not g.is_empty]


def draw(layers, px, bg, flip=False, ss=3):
    W, H = int(BOX[2] * px * ss), int(BOX[3] * px * ss)
    im = Image.new('RGB', (W, H), bg)
    sc = px * ss
    for role, g in layers:
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - BOX[0]) * sc, (y - BOX[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - BOX[0]) * sc, (y - BOX[1]) * sc) for x, y in h.coords], fill=0)
        im.paste(COL[role], (0, 0), m)
    im = im.resize((W // ss, H // ss), Image.LANCZOS)
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


DRAWINGS = [
    ('title rest', dict(pose=dict(open_=52.0), turn=6.0, crown=True), True),
    ('title hiss', dict(pose=dict(open_=66.0, nod=-4.0, eye='eye_narrow', whisk='whisk1'), turn=21.0, crown=True), True),
    ('p7 bite', dict(pose=dict(open_=34.0, nod=-2.0), turn=4.0, stone=True), False),
    ('p7 gulp', dict(pose=dict(open_=4.0, nod=4.0, eye='eye_narrow', tongue='tongue_flat', whisk='whisk1'), turn=-12.0, red_eye=True, gulp=True), False),
    ('p8 risen', dict(rear=-1.0, pose=dict(open_=52.0), turn=-26.0, red_eye=True), False),
]

if __name__ == '__main__':
    px = float(sys.argv[2]) if len(sys.argv) > 2 else 2.4
    pick = sys.argv[3].split(',') if len(sys.argv) > 3 else None
    ims = []
    for name, kw, flip in DRAWINGS:
        if pick and not any(p in name for p in pick):
            continue
        L = printed(lead.figure(**kw))
        ims.append(draw(L, px, (232, 238, 240), flip))
    sheet = Image.new('RGB', (sum(i.width for i in ims), ims[0].height))
    x = 0
    for i in ims:
        sheet.paste(i, (x, 0))
        x += i.width
    sheet.save(sys.argv[1])
