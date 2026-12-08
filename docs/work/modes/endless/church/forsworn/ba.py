"""Before/after sheet: one row a view, the before crop and the after crop side by side.
python ba.py <out> "label|before.jpg|x0,y0,x1,y1|after.jpg|x0,y0,x1,y1" ...
Each crop is scaled to the row's height, labelled in its corner."""
import sys
from PIL import Image, ImageDraw

out = sys.argv[1]
H = int(__import__("os").environ.get("BA_H", "520"))
rows = []
for arg in sys.argv[2:]:
    label, bp, bb, ap, ab = arg.split("|")
    tiles = []
    for tag, p, box in (("before", bp, bb), ("after", ap, ab)):
        x0, y0, x1, y1 = [int(v) for v in box.split(",")]
        im = Image.open(p).convert("RGB").crop((x0, y0, x1, y1))
        im = im.resize((int(im.width * H / im.height), H), Image.LANCZOS)
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, 330, 22), fill=(20, 18, 16))
        d.text((6, 5), "%s  %s" % (label, tag), fill=(240, 228, 196))
        tiles.append(im)
    rows.append(tiles)
W = max(sum(t.width for t in r) + 12 for r in rows)
sheet = Image.new("RGB", (W, len(rows) * (H + 12)), (60, 56, 52))
y = 0
for r in rows:
    x = 0
    for t in r:
        sheet.paste(t, (x, y))
        x += t.width + 12
    y += H + 12
sheet.save(out, quality=92)
print(sheet.size)
