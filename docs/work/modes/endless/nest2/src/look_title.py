"""A PIL preview of the NEST2 title, laid out as title_page.gd lays it out.

    python -B look_title.py out.png [W H]
The engine's film decides; this is for composing."""
import os, sys, math, random
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'playtest4', 'menus', 'src'))
from PIL import Image, ImageDraw, ImageFont
import look
from look import render, ART, COL, ridge_y, clip
import menus
import numpy as np

PEAK_DX, PEAK_Y = 44.0, 420.0
LEAD_S, HEAD_S = 1.42, 0.82
TREE_DX = 176.0
LEFT = [(0.0, 676.0), (0.1, 660.0), (0.28, 632.0), (0.42, 600.0), (0.56, 558.0), (0.68, 514.0), (0.78, 476.0), (0.87, 448.0), (0.95, 430.0), (1.0, PEAK_Y)]
RIGHT = [(0.06, 425.0), (0.18, 437.0), (0.34, 452.0), (0.55, 468.0), (0.8, 486.0), (1.0, 496.0)]


def main(out, Wpx=1920, Hpx=1080):
    zoom = Hpx / 720.0
    half = 360.0 * Wpx / Hpx
    cx = 170 + (half - 640) * 0.55
    page = Image.new('RGB', (Wpx, Hpx), COL['k'])
    P = lambda x, y: (int(round((x + half) * zoom)), int(round(y * zoom)))

    def put(name, x, y, s=1.0, rot=0.0, flipx=False, dim=0, anchor=None):
        box = ART[name][0]
        im = render(name, zoom * s, dim)
        if flipx:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        ax, ay = anchor if anchor else (box[0], box[1])
        ox = (ax - box[0]) * zoom * s
        if flipx:
            ox = im.width - ox
        oy = (ay - box[1]) * zoom * s
        if rot:
            w0, h0 = im.size
            im = im.rotate(-rot, resample=Image.BICUBIC, expand=True)
            c = math.radians(-rot)
            dx, dy = ox - w0 / 2, oy - h0 / 2
            nx = dx * math.cos(c) + dy * math.sin(c)
            ny = -dx * math.sin(c) + dy * math.cos(c)
            ox, oy = im.width / 2 + nx, im.height / 2 + ny
        px, py = P(x, y)
        page.paste(im, (int(px - ox), int(py - oy)), im)

    px_ = cx + PEAK_DX
    pts = [(-half - 60 + (px_ + half + 60) * u, y) for u, y in LEFT] + [(px_ + (half + 60 - px_) * u, y) for u, y in RIGHT]
    put('moon', cx, menus.MOON_Y, menus.MOON_SCALE, anchor=(200, 200))
    put('city', cx - menus.CITY_CX, menus.CITY_Y, anchor=(0, 0))
    for (tx, w, bt, bel, tip, lean), rot in zip(menus.TOWERS, [12, -8]):
        put('bell', cx + tx - menus.CITY_CX, bel + 12, 0.95, rot, anchor=(0, 0))
    foot = (cx + TREE_DX, ridge_y(pts, cx + TREE_DX) + 14)
    put('tree', foot[0], foot[1], 1.0, anchor=(0, 0))
    rope = (foot[0] + menus.TREE_ROPE[0], foot[1] + menus.TREE_ROPE[1])
    put('king', rope[0], rope[1], 1.0, 1.0, anchor=(0, 0))
    for i, (ox, oy, s) in enumerate(menus.TREE_PERCHES):
        put('crow_perch%d' % (i % 2), foot[0] + ox, foot[1] + oy, s * .62, 0, i % 3 == 1, anchor=(0, 26))
    for i, (x, y, s, r) in enumerate([(-150, 60, .5, 20), (420, 120, .42, -150), (300, 20, .36, 170), (-40, -20, .3, 40)]):
        put('crow_fly%d' % (i % 4), cx + x, y, s, r, anchor=(0, 0))
    dr = ImageDraw.Draw(page)
    poly_ = [P(x, ridge_y(pts, x) + 6) for x in np.linspace(-half - 60, half + 60, 200)] + [P(half + 60, 760), P(-half - 60, 760)]
    dr.polygon(poly_, fill=COL['k'])
    rng = random.Random(4)
    rats = []
    tries = 0
    peak = (px_, PEAK_Y)
    while len(rats) < 1500 and tries < 50000:
        tries += 1
        x = rng.uniform(-half - 30, half + 30)
        top = ridge_y(pts, x)
        y = rng.uniform(top - 4, 770)
        t = clip((y - PEAK_Y) / (770 - PEAK_Y))
        s = 0.13 + 0.42 * t ** 1.5
        if any(abs(r[0] - x) < 15 * (s + r[2]) and abs(r[1] - y) < 7 * (s + r[2]) for r in rats[-300:]):
            continue
        rats.append((x, y, s))
    rats.sort(key=lambda r: r[1])
    names = ['climb0', 'climb1', 'climb2', 'climb3']
    for i, (x, y, s) in enumerate(rats):
        under = y - ridge_y(pts, x)
        dim = 3 if rng.random() < .8 else 2
        if under < 12:
            dim = 2
        slope = math.degrees(math.atan2(ridge_y(pts, x + 10) - ridge_y(pts, x - 10), 20))
        fr = x < peak[0]
        put(names[rng.randrange(4)], x, y, s, slope * .8 + rng.uniform(-14, 14) - (12 if fr else -12), not fr, dim, anchor=(50, 50))
        if dim == 3 and rng.random() < .12:
            put('eyes_open', x, y, s * .8, 0, False, 0, anchor=(50, 50))
    # creepers on the ridge, in the moonlight
    for k in range(26):
        u = k / 26.0
        x = cx - 270 + u * 520
        if abs(x - peak[0]) < 46:
            continue
        fr = x < peak[0]
        y = ridge_y(pts, x) + 3
        slope = math.degrees(math.atan2(ridge_y(pts, x + 10) - ridge_y(pts, x - 10), 20))
        put(names[k % 4], x, y, .24 + .05 * (k % 3), slope + (-10 if fr else 10), not fr, 2, anchor=(50, 74))
    # the blood trail down the hill
    kx = rope[0]
    tr = []
    x = kx
    w = 6.0
    k = 0
    while x > -half + 160:
        y = ridge_y(pts, x) + 16 + 40 * clip((kx - x) / 500.0)
        nx = x - 14
        ny = ridge_y(pts, nx) + 16 + 40 * clip((kx - nx) / 500.0)
        if k % 7 != 5:
            dr.polygon([P(x, y - w / 2), P(nx, ny - w * .4), P(nx, ny + w * .4), P(x, y + w / 2)], fill=COL['r'])
        w = max(2.0, w * 0.985)
        x = nx
        k += 1
    for n, x, y, s, rot, dim in look.FRONT(half):
        put(n, x, y, s, rot, True, dim, anchor=(50, 50))
    ls = LEAD_S
    fx, fy = peak[0], peak[1] + 4
    put('lead_body', fx, fy, ls, 0, True, 0, anchor=menus.LEAD_FEET)
    nx = fx - (menus.LEAD_NECK[0] - menus.LEAD_FEET[0]) * ls
    ny = fy - (menus.LEAD_FEET[1] - menus.LEAD_NECK[1]) * ls
    put('lead_head', nx, ny, ls * HEAD_S, -6, True, 0, anchor=(10, 62))
    font = ImageFont.truetype('georgia.ttf', int(30 * zoom))
    big = ImageFont.truetype('georgia.ttf', int(58 * zoom))
    x0 = -half + 84
    dr = ImageDraw.Draw(page)
    dr.text(P(x0, 236), 'Plaag', fill=COL['b'], font=big, anchor='ls')
    for i, t in enumerate(['Play', 'The Nest', 'Settings', 'Quit']):
        dr.text(P(x0, 336 + i * 50), t, fill=COL['b'] if i == 0 else COL['g'], font=font, anchor='ls')
    page.save(out)


if __name__ == '__main__':
    main(sys.argv[1], *(int(v) for v in sys.argv[2:4]))
