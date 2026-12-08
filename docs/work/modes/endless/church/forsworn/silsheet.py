"""Flat-black silhouette sheet: the Forsworn beside the Archangel and the Cherub.
Row 1: the knife's own blocks all in ink (previewer, 12 px/m, the gameplay camera's tilt).
Row 2: frames from the films at the gameplay camera, every dark pixel in the crop made black,
the rest grey (rats and props in the crop go black too)."""
import sys
from PIL import Image, ImageDraw

out = sys.argv[1]
row1 = sys.argv[2].split(";")          # png paths, previewer sheets in black mode
row2 = [a.split("|") for a in sys.argv[3].split(";")]   # path|x0,y0,x1,y1|label[|cut]
H2 = 420


def flat(im, cut=70):
    g = im.convert("L")
    return g.point(lambda v: 25 if v < cut else 150).convert("RGB")


tiles1 = [Image.open(p).convert("RGB") for p in row1]
tiles2 = []
for item in row2:
    path, box, label = item[:3]
    cut = int(item[3]) if len(item) > 3 else 70
    x0, y0, x1, y1 = [int(v) for v in box.split(",")]
    im = flat(Image.open(path).crop((x0, y0, x1, y1)), cut)
    im = im.resize((int(im.width * H2 / im.height), H2))
    ImageDraw.Draw(im).text((6, 6), label, fill=(120, 20, 20))
    tiles2.append(im)
W = max(sum(t.width for t in tiles1) + 10 * len(tiles1), sum(t.width for t in tiles2) + 10 * len(tiles2))
Hh = max(t.height for t in tiles1) + H2 + 30
sheet = Image.new("RGB", (W, Hh), (150, 150, 150))
x = 0
for t in tiles1:
    sheet.paste(t, (x, 0)); x += t.width + 10
y = max(t.height for t in tiles1) + 20
x = 0
for t in tiles2:
    sheet.paste(t, (x, y)); x += t.width + 10
sheet.save(out)
print(sheet.size)
