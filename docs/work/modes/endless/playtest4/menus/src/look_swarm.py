"""The ESC swarm's small rats and eyes (swarm.py) for cutting them, without the engine.
    python -B look_swarm.py out.png [px]
Each rat drawing on the paper, on the black and across the torn edge; the eye pairs
large; then all of it at the sizes it has at 1920x1080 (1.5 px a unit) on the black.
The engine's film decides; this is for cutting."""
import sys
from PIL import Image, ImageDraw
from kit import *
import swarm

COL = {'k': (25, 21, 18), 'b': (255, 241, 207), 'r': (152, 41, 31), 'y': (224, 169, 44), 'd': (43, 36, 30), 'g': (107, 97, 87), 'h': (255, 241, 207)}
PAPER = (226, 228, 226)
INK = COL['k']
RAT_BOX = [-60, -40, 200, 130]
EYE_BOX = [-16, -16, 42, 32]


def printed(layers):
    return [(r, knife(g, .12, .16) if r != 'h' else g) for r, g in layers if not g.is_empty]


def draw(layers, box, px, bg, ss=3, half=None, tone=1.0):
    W, H = max(1, int(box[2] * px * ss)), max(1, int(box[3] * px * ss))
    im = Image.new('RGB', (W, H), bg)
    if half is not None:
        ImageDraw.Draw(im).rectangle([0, 0, int((half - box[0]) * px * ss), H], fill=INK)
    sc = px * ss
    for role, g in layers:
        m = Image.new('L', (W, H), 0)
        d = ImageDraw.Draw(m)
        for p in polys(g):
            d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in p.exterior.coords], fill=255)
            for h in p.interiors:
                d.polygon([((x - box[0]) * sc, (y - box[1]) * sc) for x, y in h.coords], fill=0)
        c = COL[role]
        if role != 'k':
            c = tuple(int(INK[i] + (c[i] - INK[i]) * tone) for i in range(3))
        im.paste(c, (0, 0), m)
    return im.resize((max(1, W // ss), max(1, H // ss)), Image.LANCZOS)


def stack(rows, gap=4, bg=(90, 80, 66)):
    W = max(r.width for r in rows)
    im = Image.new('RGB', (W, sum(r.height + gap for r in rows)), bg)
    y = 0
    for r in rows:
        im.paste(r, (0, y))
        y += r.height + gap
    return im


def side(ims, gap=8, bg=(90, 80, 66)):
    im = Image.new('RGB', (sum(i.width + gap for i in ims), max(i.height for i in ims)), bg)
    x = 0
    for i in ims:
        im.paste(i, (x, 0))
        x += i.width + gap
    return im


RATS = [
    ('bite shut', dict(body='bite', step=0, jaw=dict(open_=6.0, nod=5.0, eye='eye_narrow', tongue='tongue_flat', whisk='whisk1'))),
    ('bite wide', dict(body='bite', step=1, jaw=dict(open_=62.0, nod=-4.0))),
    ('bite tear', dict(body='bite', step=0, jaw=dict(open_=30.0, nod=1.0), scrap=True)),
    ('climb', dict(body='climb', step=0, jaw=dict(open_=44.0, nod=-2.0))),
    ('climb b', dict(body='climb', step=1, jaw=dict(open_=22.0, nod=2.0), kin=dict(eye='eye_slit', ear='ear_low', worn={'un': 3, 'lf': 2}, scars=2))),
]
EYES = [('front', 1.0, True), ('front', 0.45, True), ('turn', 1.0, True), ('wide', 1.0, True), ('front', 1.0, False), ('turn', 1.0, False), ('wide', 0.45, False)]

if __name__ == '__main__':
    px = float(sys.argv[2]) if len(sys.argv) > 2 else 2.6
    rows = []
    rats = [(n, printed(swarm.figure(**kw))) for n, kw in RATS]
    for n, L in rats:
        rows.append(side([draw(L, RAT_BOX, px, PAPER), draw(L, RAT_BOX, px, INK), draw(L, RAT_BOX, px, PAPER, half=58)]))
    eyes = [printed(swarm.eyes_layers(k, lid, lit)) for k, lid, lit in EYES]
    rows.append(side([draw(L, EYE_BOX, 7.0, INK) for L in eyes]))
    # at 1920x1080: rats at 0.45-0.8 of their units, eyes at 0.3-0.55, on the black
    small = []
    for s in (0.8, 0.6, 0.45):
        small.append(side([draw(L, RAT_BOX, 1.5 * s, INK, half=None) for _, L in rats[:4]], 4, INK))
    small.append(side([draw(L, EYE_BOX, 1.5 * s, INK, tone=t) for s in (0.55, 0.42, 0.3) for L in eyes for t in (1.0, 0.55)], 2, INK))
    rows.append(stack(small, 2, INK))
    stack(rows).save(sys.argv[1])
