"""Assembles the gallery's pictures (elites/gallery.gd): python sheets.py <run folder> <out folder> [tag]."""
import sys, glob, os, re
from PIL import Image, ImageDraw
src, out = sys.argv[1], sys.argv[2]
tag = sys.argv[3] if len(sys.argv) > 3 else ""
os.makedirs(out, exist_ok=True)
KINDS = "Butcher Leper Sexton Midwife Miller Knight Houndmaster Torchbearer".split()


def films():
    for kind in KINDS:
        files = sorted(glob.glob(os.path.join(src, "film_%s_*.jpg" % kind)))
        if not files:
            continue
        w, h, across = 264, 208, 10
        im = Image.new("RGB", (w * across, (h + 14) * -(-len(files) // across)), (25, 21, 18))
        d = ImageDraw.Draw(im)
        for i, f in enumerate(files):
            x, y = i % across * w, i // across * (h + 14)
            im.paste(Image.open(f).resize((w, h), Image.LANCZOS), (x, y + 14))
            d.text((x + 3, y + 1), re.sub(r".*_(\d+)_(\w+)\.jpg", r"\1 \2", f), fill=(244, 230, 195))
        im.save(os.path.join(out, "film_%s%s.jpg" % (kind.lower(), tag)), quality=78)


def poses():
    """Near, middle and far of each kind on one sheet."""
    for kind in KINDS:
        rows = []
        for zoom in ("near", "middle", "far"):
            for f in sorted(glob.glob(os.path.join(src, "sheet_%s_%s*.jpg" % (kind, zoom)))):
                im = Image.open(f)
                if zoom == "far":
                    im = im.crop((300, 270, 1620, 810))
                rows.append(im.resize((1200, im.height * 1200 // im.width), Image.LANCZOS))
        if not rows:
            continue
        im = Image.new("RGB", (1200, sum(r.height for r in rows)))
        y = 0
        for r in rows:
            im.paste(r, (0, y))
            y += r.height
        im.save(os.path.join(out, "poses_%s%s.jpg" % (kind.lower(), tag)), quality=78)


films()
poses()
