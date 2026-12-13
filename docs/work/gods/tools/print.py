"""Prints the Standard's dumped drawings as the game's camera sees them (62 degrees down,
leaned back), rims first, painter's order. No page pass, no hatch: for shapes only."""
import json, math, sys
from PIL import Image, ImageDraw, ImageFilter

PAPER = (233, 220, 192); INK = (25, 21, 18); BONE = (244, 230, 195)
data = json.load(open(sys.argv[1], encoding="utf-8"))
ppm = float(sys.argv[3]) if len(sys.argv) > 3 else 60.0
yaw = float(sys.argv[4]) if len(sys.argv) > 4 else 0.0
LEAN, PITCH = 0.40, math.radians(62)
RIMS = [(BONE, 0.075), (INK, 0.032), (None, 0)]

def xf(p):
    x, y, z = p
    c, s = math.cos(yaw), math.sin(yaw)
    x, z = c * x + s * z, -s * x + c * z
    c, s = math.cos(-LEAN), math.sin(-LEAN)
    y, z = c * y - s * z, s * y + c * z
    sy = y * math.cos(PITCH) - z * math.sin(PITCH)
    depth = y * math.sin(PITCH) + z * math.cos(PITCH)
    return x, sy, depth

def hexc(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def cell(key, W, H, ox, oy):
    img = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(img)
    d.rectangle([0, int(H * 0.72), W, H], fill=INK)
    def scr(p):
        x, y, dep = xf(p)
        return (W * 0.42 + x * ppm, H * 0.80 - (y + 1.1) * ppm, dep)
    # A man of the Watch for scale: 1.8 m, his hand at the pole.
    man = [(-0.28, -1.1), (0.28, -1.1), (0.22, 0.5), (0.10, 0.62), (0.12, 0.74), (0.0, 0.80), (-0.12, 0.74), (-0.10, 0.62), (-0.22, 0.5)]
    d.polygon([(scr((mx - 0.35, my, 0))[0], scr((mx - 0.35, my, 0))[1]) for mx, my in man], fill=(107, 97, 87))
    tris = []
    for si, surf in enumerate(data[key]):
        for i in range(0, len(surf), 3):
            pts = [scr(surf[i + k][:3]) for k in range(3)]
            dep = sum(p[2] for p in pts) / 3
            tris.append((dep, si, [(p[0], p[1]) for p in pts], hexc(surf[i][3])))
    # Rims: each rimmed surface's mask dilated.
    for si, (rc, width) in enumerate(RIMS):
        if rc is None: continue
        m = Image.new("L", (W, H), 0); md = ImageDraw.Draw(m)
        for dep, s2, pts, col in tris:
            if s2 == si: md.polygon(pts, fill=255)
        r = max(1, int(round(width * ppm)))
        m = m.filter(ImageFilter.MaxFilter(r * 2 + 1))
        img.paste(rc, mask=m)
    d = ImageDraw.Draw(img)
    for dep, si, pts, col in sorted(tris, key=lambda t: t[0]):
        d.polygon(pts, fill=col)
    return img

keys = [(t, w, torn) for t in range(1, 5) for (w, torn) in [(0, False), (1, False), (0, True), (1, True)]]
W, H = int(3.6 * ppm), int(5.8 * ppm)
sheet = Image.new("RGB", (W * 4, H * 4), PAPER)
for i, (t, w, torn) in enumerate(keys):
    k = "standard%d_%d%s" % (t, w, "_torn" if torn else "")
    sheet.paste(cell(k, W, H, 0, 0), ((i % 4) * W, (i // 4) * H))
sheet.save(sys.argv[2])
print(sheet.size)
