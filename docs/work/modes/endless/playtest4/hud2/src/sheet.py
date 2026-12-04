"""Contact sheets from a HUD film (scripts/ui/hud_film.gd).
  python sheet.py <vfx folder> <out folder> <tag>
Writes <tag>_hud.jpg (whole screens), <tag>_top.jpg (the top band, every moment) and
<tag>_corner.jpg (the health icon close, every state)."""
import os, sys, glob
from PIL import Image, ImageDraw

src, out, tag = sys.argv[1], sys.argv[2], sys.argv[3]


def load(name):
    p = os.path.join(src, name + '.jpg')
    return Image.open(p).convert('RGB') if os.path.exists(p) else None


def grid(ims, cols, w, out_path, label=True):
    ims = [(n, i) for n, i in ims if i is not None]
    if not ims:
        return
    h = int(w * ims[0][1].size[1] / ims[0][1].size[0])
    rows = (len(ims) + cols - 1) // cols
    sheet = Image.new('RGB', (cols * w + (cols - 1) * 6, rows * (h + 6) - 6), (16, 13, 11))
    d = ImageDraw.Draw(sheet)
    for k, (n, im) in enumerate(ims):
        x, y = (k % cols) * (w + 6), (k // cols) * (h + 6)
        sheet.paste(im.resize((w, h), Image.LANCZOS), (x, y))
        if label:
            d.rectangle((x, y + h - 18, x + 8 + 7 * len(n), y + h), fill=(16, 13, 11))
            d.text((x + 4, y + h - 16), n, fill=(244, 230, 195))
    sheet.save(out_path, quality=90)
    print(out_path, sheet.size)


whole = ['full', 'hurt', 'last', 'banked', 'boss', 'boss_hurt', 'quest']
grid([(n, load(n)) for n in whole], 2, 1280, os.path.join(out, tag + '_hud.jpg'))

# The top band at full size: the icon, the tail, the boss.
band = []
for n in ['full', 'wound4_0', 'wound4_1', 'wound4_2', 'hurt', 'wound1_0', 'last'] + ['level_%d' % i for i in range(8)] + ['banked', 'boss', 'boss_struck', 'boss_hurt', 'quest']:
    im = load(n)
    if im is not None:
        band.append((n, im.crop((0, 0, im.size[0], int(im.size[1] * 0.2)))))
grid(band, 1, min(1720, band[0][1].size[0]) if band else 1280, os.path.join(out, tag + '_top.jpg'))

corner = []
for n in ['full', 'wound4_0', 'wound4_1', 'wound4_2', 'wound4_3', 'wound4_4', 'hurt', 'wound2_0', 'wound1_0', 'wound1_2', 'last', 'boss_hurt']:
    im = load(n)
    if im is not None:
        s = im.size[1]
        corner.append((n, im.crop((0, 0, int(s * 0.34), int(s * 0.17)))))
grid(corner, 4, 480, os.path.join(out, tag + '_corner.jpg'))
