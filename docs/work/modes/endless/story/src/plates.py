"""The Telling, second cut: eight plates cut as lino blocks (lino.py) and printed to PNG.

    python -B plates.py draft n out.png [t]        one plate at t seconds, 2400 x 1200
    python -B plates.py look n out.png [W H [t]]   as story.gd lays it on a W x H screen
    python -B plates.py sheet out.png              all eight, with their lines
    python -B plates.py bake [n ...]               prints into Assets/story and writes
                                                   scripts/ui/menus/story_plates.gd

A plate is 1200 x 600 units (p1.py .. p8.py), laid on the black page by story.gd: 720
units to the screen's height, its top at 24 and its middle on the screen's middle, its
line under it at 676. Printed at two pixels a unit (2400 x 1200): at 1440 lines one to
one, at 1080 and 720 shrunk with mipmaps.

Each plate is a back (what stands still) and overlays: cropped prints of what moves,
in its drawings, each with its box on the plate. `scene(t, reduced)` in each plate
says what is drawn over the back at t; story.gd mirrors it.
"""
import os, sys, math, importlib
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from lino import *

ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..', '..', '..', '..'))
OUT = os.path.join(ROOT, 'Assets', 'story')
GD = os.path.join(ROOT, 'scripts', 'ui', 'menus', 'story_plates.gd')
PRINT = 2

LINES = [
    "A star fell.",
    "Its stone was set in a crown.",
    "Kings knelt to the light.",
    "His daughter would not.",
    "The king hanged himself.",
    "The crows took his eyes.",
    "The crown fell. A rat ate the stone.",
    "And the rat rose.",
]


def mod(n):
    return importlib.import_module('p%d' % n)


def print_block(b, seed):
    return press(b.rgba(out_scale=PRINT), seed)


def preview_church(im):
    a = np.array(im)
    m = (a[..., 0] > 250) & (a[..., 1] > 250) & (a[..., 2] > 250)
    a[m, :3] = CHURCH_PREVIEW
    return Image.fromarray(a, 'RGBA')


_prints = {}


def split_church(blk, base):
    """The Church's ink comes off a block into a layer of its own (printed white, tinted
    by the engine); where it was, the block shows `base` (INK on a back, CLEAR on an
    overlay). Returns the church block or None."""
    a = np.array(blk.img)
    m = a == CHURCH
    if not m.any():
        return None
    ch = Block(blk.box, blk.S, CLEAR)
    c = np.full(a.shape, CLEAR, np.uint8)
    c[m] = CHURCH
    ch.img = Image.fromarray(c, 'L')
    a[m] = base
    blk.img = Image.fromarray(a, 'L')
    blk.d = ImageDraw.Draw(blk.img)
    return ch


def prints(n):
    """The plate's back and overlays printed: {key: (image, box, anchor)}. A layer with
    the Church's ink gets a companion '<key>+' printed white."""
    if n not in _prints:
        m = mod(n)
        out = {}
        bk = m.back()
        ch = split_church(bk, INK)
        out['back'] = (print_block(bk, n), (0, 0, W, H), None)
        if ch is not None:
            out['back+'] = (ch.rgba(out_scale=PRINT), ch.box, None)
        for key, (blk, anchor) in m.overlays().items():
            ch = split_church(blk, CLEAR)
            out[key] = (print_block(blk, 50 + n), blk.box, anchor)
            if ch is not None:
                out[key + '+'] = (ch.rgba(out_scale=PRINT), ch.box, anchor)
        _prints[n] = out
    return _prints[n]


def church_tint(im):
    a = np.array(im).astype(np.float32)
    a[..., :3] = a[..., :3] / 255.0 * np.array(CHURCH_PREVIEW, np.float32)
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def compose(n, t=2.5, reduced=False):
    P = prints(n)
    im = P['back'][0].copy()
    L = []
    if 'back+' in P:
        L.append(('back+', 0, 0, 0))
    for key, x, y, turn in mod(n).scene(t, reduced):
        L.append((key, x, y, turn))
        if key + '+' in P:
            L.append((key + '+', x, y, turn))
    for key, x, y, turn in L:
        pim, box, anchor = P[key]
        if key.endswith('+'):
            pim = church_tint(pim)
        if anchor is None:
            layer = Image.new('RGBA', im.size, (0, 0, 0, 0))
            layer.paste(pim, (int(round(box[0] * PRINT)), int(round(box[1] * PRINT))))
            im.alpha_composite(layer)
            continue
        ox, oy = (anchor[0] - box[0]) * PRINT, (anchor[1] - box[1]) * PRINT
        if turn:
            w0, h0 = pim.size
            pim = pim.rotate(-turn, resample=Image.BICUBIC, expand=True, center=(ox, oy))
            c = math.radians(-turn)
            dx, dy = ox - w0 / 2, oy - h0 / 2
            ox = pim.width / 2 + dx * math.cos(c) + dy * math.sin(c)
            oy = pim.height / 2 - dx * math.sin(c) + dy * math.cos(c)
        layer = Image.new('RGBA', im.size, (0, 0, 0, 0))
        layer.paste(pim, (int(round(x * PRINT - ox)), int(round(y * PRINT - oy))))
        im.alpha_composite(layer)
    return im


def on_screen(n, plate_im, Wpx, Hpx):
    k = Hpx / 720.0
    half = Wpx / k / 2
    fit = min(1.0, (half * 2 - 40) / W)
    page = Image.new('RGB', (Wpx, Hpx), RGB[INK])
    pw, ph = int(W * k * fit), int(H * k * fit)
    im = plate_im.resize((pw, ph), Image.LANCZOS)
    page.paste(im, (int(Wpx / 2 - pw / 2), int(24 * k)), im)
    try:
        font = ImageFont.truetype('georgia.ttf', int(24 * k))
        ImageDraw.Draw(page).text((Wpx / 2, 676 * k), LINES[n - 1], fill=RGB[BONE], font=font, anchor='ms')
    except Exception as e:
        print(e)
    return page


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'draft':
        n = int(sys.argv[2])
        t = float(sys.argv[4]) if len(sys.argv) > 4 else 2.5
        compose(n, t).convert('RGB').save(sys.argv[3])
    elif cmd == 'parts':
        import common
        b = Block((0, 0, 600, 300), 4, GREY)
        common.crown(b, (70, 80), 1.6)
        common.crown(b, (200, 80), 1.0, 0.6)
        for k, pose in enumerate(['perch', 'caw', 'peck', 'tug']):
            common.crow(b, (60 + k * 130, 200), 1.4, pose, seed=k)
        for k in range(4):
            common.crow(b, (340 + (k % 2) * 120, 50 + (k // 2) * 70), 1.4, 'fly%d' % k, seed=k)
        print_block(b, 0).save(sys.argv[2])
    elif cmd == 'look':
        n = int(sys.argv[2])
        Wp, Hp = (int(sys.argv[4]), int(sys.argv[5])) if len(sys.argv) > 5 else (1920, 1080)
        t = float(sys.argv[6]) if len(sys.argv) > 6 else 2.5
        on_screen(n, compose(n, t), Wp, Hp).save(sys.argv[3])
