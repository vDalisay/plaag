"""Contact sheet: python contact.py <dir> <out> <cols> <tile_w> [crop x0,y0,x1,y1]"""
import sys, os, glob
from PIL import Image, ImageDraw

d, out, cols, tw = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
crop = [int(v) for v in sys.argv[5].split(",")] if len(sys.argv) > 5 else None
files = sorted(glob.glob(os.path.join(d, "**", "*.jpg"), recursive=True), key=os.path.getmtime)
tiles = []
for f in files:
    im = Image.open(f).convert("RGB")
    if crop:
        im = im.crop(crop)
    im = im.resize((tw, int(im.height * tw / im.width)))
    ImageDraw.Draw(im).rectangle((0, 0, tw, 14), fill=(0, 0, 0))
    ImageDraw.Draw(im).text((3, 1), os.path.basename(f)[:-4], fill=(255, 241, 207))
    tiles.append(im)
th = max(t.height for t in tiles)
rows = -(-len(tiles) // cols)
sheet = Image.new("RGB", (cols * (tw + 4), rows * (th + 4)), (20, 18, 16))
for i, t in enumerate(tiles):
    sheet.paste(t, ((i % cols) * (tw + 4), (i // cols) * (th + 4)))
sheet.save(out, quality=88)
print(len(tiles), sheet.size)
