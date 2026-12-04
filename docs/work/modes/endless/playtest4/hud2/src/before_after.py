"""Before and after: the last HUD lane's street at 1080p beside this one's.
  python before_after.py <before.jpg> <after.jpg> <out.jpg>"""
import sys
from PIL import Image, ImageDraw

a, b = Image.open(sys.argv[1]).convert('RGB'), Image.open(sys.argv[2]).convert('RGB')
W = 1280
a = a.resize((W, int(a.size[1] * W / a.size[0])), Image.LANCZOS)
b = b.resize((W, int(b.size[1] * W / b.size[0])), Image.LANCZOS)
band = lambda im, y0, y1: im.crop((0, int(im.size[1] * y0), W, int(im.size[1] * y1)))
rows = [(a, b), (band(a, 0, .22), band(b, 0, .22)), (band(a, .9, 1.0), band(b, .9, 1.0))]
H = sum(r[0].size[1] for r in rows) + 8 * len(rows)
out = Image.new('RGB', (2 * W + 8, H + 24), (16, 13, 11))
d = ImageDraw.Draw(out)
d.text((8, 6), 'before (playtest 4 merge)', fill=(244, 230, 195))
d.text((W + 16, 6), 'after (hud2)', fill=(244, 230, 195))
y = 24
for l, r in rows:
    out.paste(l, (0, y))
    out.paste(r, (W + 8, y))
    y += l.size[1] + 8
out.save(sys.argv[3], quality=90)
print(sys.argv[3], out.size)
