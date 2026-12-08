"""Forsworn preview: taller cells, flat-black silhouette and light-mass modes.
python fpv.py <repo> <poses|all> <px per m> <yaw> <out.png> [mode: ink|black|light] [kind]"""
import sys, os, math, numpy as np
repo = sys.argv[1]
sys.path.insert(0, os.path.join(repo, ".claude", "skills", "woodcut-art"))
import preview as P
P.Basis.get_scale = lambda s: P.V(s.x.length(), s.y.length(), s.z.length())
from PIL import Image, ImageDraw

poses = sys.argv[2]
s = float(sys.argv[3]); yaw = float(sys.argv[4]); out = sys.argv[5]
mode = sys.argv[6] if len(sys.argv) > 6 else "ink"
kind = sys.argv[7] if len(sys.argv) > 7 else "forsworn"
P.FAR = s < 24.5
g = P.load(kind)
names = [n for n in g["POSES"] if poses == "all" or any(n == p or n.startswith(p) for p in poses.split(","))]
cwm, chm = [float(v) for v in os.environ.get("FPV_CELL", "10,12").split(",")]; lean = float(os.environ.get("FPV_LEAN", "0.46"))
cw, ch = int(cwm * s), int(chm * s)
across = min(len(names), max(1, int(2400 // cw)))
rows = -(-len(names) // across)
img = np.zeros((rows * ch, across * cw, 3), np.uint8); img[:] = (P.hx("d9c9a3") if mode == "ink" else (150, 150, 150))
rim = g.get("RIM", 0.07)
for i, n in enumerate(names):
    k = g["cut"](n)
    sub = img[(i // across) * ch:(i // across + 1) * ch, (i % across) * cw:(i % across + 1) * cw]
    zb = np.full(sub.shape[:2], -1e9)
    if mode == "ink":
        P.figure(sub, zb, k, rim, cw / 2, ch * 0.8, s, yaw, lean)
    else:
        # recolour blocks: black mode -> all ink; light mode -> pale/trim/red lit, rest black
        def recol(blk, light):
            cols = []
            for c in blk.c:
                c3 = tuple(c[:3])
                if mode == "black":
                    cols.append(P.C["INK"])
                else:
                    pale = c3 in (P.C["BONE"], P.C["LINEN"], P.C["TRIM"], P.C["RED"], P.C["GREY"])
                    cols.append(c3 if pale and c3 != P.C["GREY"] else (P.C["LINEN"] if c3 == P.C["GREY"] else P.C["INK"]))
            blk.c = cols
        for blk in (k.dark, k.pale, k.marks, k.flag):
            recol(blk, mode == "light")
        e = math.radians(62)
        cam = np.array([[1, 0, 0], [0, math.cos(e), -math.sin(e)], [0, math.sin(e), math.cos(e)]])
        b = P.Basis(P.V.RIGHT, -lean) * P.Basis(P.V.UP, yaw)
        T = np.array([[b.x.x, b.y.x, b.z.x], [b.x.y, b.y.y, b.z.y], [b.x.z, b.y.z, b.z.z]])
        M = cam @ T
        for blk in (k.dark, k.pale, k.flag, k.marks):
            Pp, Cc = P.arr(blk)
            P.draw(sub, zb, M, Pp, Cc, cw / 2, ch * 0.8, s, cull=0, bias=(0.01 if blk is k.marks else 0.0))
im = Image.fromarray(img); d = ImageDraw.Draw(im)
for i, n in enumerate(names):
    d.text(((i % across) * cw + 4, (i // across) * ch + 4), n, fill=(120, 20, 20))
im.save(out); print(len(names), "drawn", im.size)
