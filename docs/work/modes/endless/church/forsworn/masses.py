"""Silhouette or light-mass sheet: the Forsworn beside the Archangel and the Cherub.
python masses.py <out> <black|light> "<row1 png;...>" "<frame|label;...>" [H2]
Row 1: the previewer's sheets (already in black or light mode), side by side.
Row 2: whole fight-camera frames, the middle two thirds of each, all at the same height,
so each boss's size on screen can be compared. black: every dark pixel black, the rest
grey. light: three tones (black, grey, paper), so what prints pale shows pale."""
import sys
from PIL import Image, ImageDraw

out, mode = sys.argv[1], sys.argv[2]
row1 = [p for p in sys.argv[3].split(";") if p]
row2 = [a.split("|") for a in sys.argv[4].split(";") if a]
H2 = int(sys.argv[5]) if len(sys.argv) > 5 else 460


def tone(v):
    if mode == "black":
        return 25 if v < 70 else 150
    return 25 if v < 70 else (245 if v > 185 else 140)


def flat(im):
    rgb = im.convert("RGB")
    g = rgb.convert("L").point(tone).convert("RGB")
    if mode == "light":
        # keep the eye's red and the enemy ink as they are, so the spark can be found
        px, gp = rgb.load(), g.load()
        for y in range(rgb.height):
            for x in range(rgb.width):
                r, gg, b = px[x, y]
                if r > 120 and r > gg * 1.8 and r > b * 1.8:
                    gp[x, y] = (200, 30, 30)
    return g


tiles1 = [Image.open(p).convert("RGB") for p in row1]
tiles2 = []
for item in row2:
    path, label = item[0], item[1]
    im = Image.open(path)
    w = im.width
    im = im.crop((w // 6, 0, w - w // 6, im.height))
    im = im.resize((int(im.width * H2 / im.height), H2))
    im = flat(im)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 8 + 6 * len(label), 16), fill=(150, 150, 150))
    d.text((4, 3), label, fill=(120, 20, 20))
    tiles2.append(im)
W = max(sum(t.width for t in tiles1) + 10 * len(tiles1), sum(t.width for t in tiles2) + 10 * len(tiles2))
H1 = max(t.height for t in tiles1) if tiles1 else 0
sheet = Image.new("RGB", (W, H1 + H2 + 30), (150, 150, 150))
x = 0
for t in tiles1:
    sheet.paste(t, (x, 0)); x += t.width + 10
x = 0
for t in tiles2:
    sheet.paste(t, (x, H1 + 20)); x += t.width + 10
sheet.save(out)
print(sheet.size)
