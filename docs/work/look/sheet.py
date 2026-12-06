"""Contact sheet of the looks of one scene, two rows, in the order given.
Usage: python sheet.py <films_dir> <scene> <out.jpg> <look> <look> ...
Reads <films_dir>/look_<look>_<scene>.jpg; with n looks the sheet is ceil(n/2) wide.
Each look's name is set small in a corner, bone on a black slip."""
import sys
from PIL import Image, ImageDraw, ImageFont

films, scene, out = sys.argv[1], sys.argv[2], sys.argv[3]
order = sys.argv[4:] or ["today", "quiet", "night", "dusk"]
cols = (len(order) + 1) // 2
frames = [Image.open(f"{films}/look_{n}_{scene}.jpg").convert("RGB") for n in order]
w, h = frames[0].size
gap = 6
sheet = Image.new("RGB", (w * cols + gap * (cols - 1), h * 2 + gap), (18, 14, 13))
try:
    font = ImageFont.truetype("C:/Windows/Fonts/georgia.ttf", max(18, h // 34))
except OSError:
    font = ImageFont.load_default()
for i, (name, im) in enumerate(zip(order, frames)):
    x, y = (i % cols) * (w + gap), (i // cols) * (h + gap)
    sheet.paste(im, (x, y))
    d = ImageDraw.Draw(sheet)
    box = d.textbbox((0, 0), name, font=font)
    tw, th = box[2] - box[0], box[3] - box[1]
    pad = th // 2
    bx, by = x + pad * 3, y + h - th - pad * 3
    d.rectangle([bx - pad, by - pad, bx + tw + pad, by + th + pad * 1.6], fill=(18, 14, 13))
    d.text((bx - box[0], by - box[1]), name, font=font, fill=(244, 230, 195))
sheet.save(out, quality=85)
print(out, sheet.size)
