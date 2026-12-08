"""Forsworn stamps: polygons cut with straight knife strokes, written as Woodcut STAMPS
entries, previewed with PIL (rim = bone stroke 2*rim under the fill, as Woodcut.raster)."""
import math, sys
from PIL import Image, ImageDraw, ImageChops

INK, BONE, RED, ENEMY = "INK", "BONE", "RED", "ENEMY"
COL = {INK: (25, 21, 18), BONE: (255, 241, 207), RED: (152, 41, 31), ENEMY: (47, 160, 150)}
PAD = 9.0


def thick(line, widths):
    """A polyline thickened to a polygon, width per point (0 = point)."""
    left, right = [], []
    n = len(line)
    for i, (x, y) in enumerate(line):
        a = line[max(i - 1, 0)]; b = line[min(i + 1, n - 1)]
        dx, dy = b[0] - a[0], b[1] - a[1]
        l = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / l, dx / l
        w = widths[i] * 0.5
        left.append((x + nx * w, y + ny * w)); right.append((x - nx * w, y - ny * w))
    return left + right[::-1]


def sliver(a, b, w, bend=0.0):
    """A cut: nothing at both ends, fattest a third of the way."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    l = math.hypot(dx, dy); nx, ny = -dy / l, dx / l
    pts = []
    for i in range(6):
        t = i / 5
        pts.append((a[0] + dx * t + nx * bend * math.sin(t * math.pi), a[1] + dy * t + ny * bend * math.sin(t * math.pi)))
    ws = [w * math.sin(math.pi * (t / 5) ** 0.62) for t in range(6)]
    ws[-1] = 0.0
    return thick(pts, ws)


def d(*polys):
    out = []
    for p in polys:
        out.append("M" + " ".join("%g %g" % (round(x, 1), round(y, 1)) for x, y in p[:1]) + "L" + " ".join("%g %g" % (round(x, 1), round(y, 1)) for x, y in p[1:]) + "Z")
    return " ".join(out)


def polar(c, r, deg):
    a = math.radians(deg)
    return (c[0] + math.cos(a) * r, c[1] + math.sin(a) * r)


def forsworn():
    c = (20.0, 16.6)
    # The broken ring behind his helm, and its hooks, the barbs the enemy's.
    ring1 = [polar(c, 12.0, a) for a in (-174, -156, -134, -110, -88, -68)]
    ring1 += [polar(c, 10.0, a) for a in (-68, -88, -110, -132, -154, -172)]
    ring2 = [polar(c, 11.8, a) for a in (-54, -34, -10)] + [polar(c, 9.9, a) for a in (-10, -34, -54)]
    hooks, barbs = [], []
    for a, side, long in ((-160, -1, 3.0), (-122, -1, 3.8), (-90, 1, 3.2), (-40, 1, 3.6)):
        r = math.radians(a)
        dx, dy = math.cos(r), math.sin(r)
        sx, sy = -dy * side, dx * side
        p = lambda k, s: (c[0] + dx * k + sx * s, c[1] + dy * k + sy * s)
        hooks.append(thick([p(10.6, 0), p(11.8 + long * 0.6, 0.1), p(11.8 + long, 0.8), p(11.8 + long * 0.95, 2.0), p(11.8 + long * 0.7, 2.5), p(11.8 + long * 0.5, 2.3)], [1.7, 1.6, 1.4, 1.1, 0.8, 0.0]))
        barbs.append([p(11.8 + long * 0.76, 2.1), p(11.8 + long * 0.36, 2.0), p(11.8 + long * 0.55, 3.0)])
    # One mass: hunched pauldrons, the bucket helm sunk between them.
    body = [(1, 42), (2.2, 35.4), (1.2, 30.2), (3.0, 25.4), (6.6, 22.2), (11.4, 21.4), (14.2, 22.6), (13.8, 16.2), (14.4, 13.6), (16.0, 12.8),
            (24.2, 12.2), (25.8, 13.4), (26.4, 16.6), (25.8, 22.8), (28.4, 22.0), (32.6, 23.0), (36.2, 26.4), (37.4, 30.8), (35.6, 34.2), (37.8, 42)]
    cuts = [sliver((22.0, 13.6), (21.0, 18.6), 1.5, 0.3), sliver((21.0, 18.4), (21.8, 23.0), 1.1, -0.2),
            sliver((3.0, 27.0), (11.8, 23.2), 1.3, -0.6), sliver((15.2, 26.0), (20.4, 34.2), 1.5, 0.4), sliver((26.0, 25.8), (20.6, 34.0), 1.3, -0.4)]
    return (40, 42), [[d(*hooks), INK, 1.4], [d(ring1, ring2), INK, 1.4], [d(body), INK, 1.8], [d(*cuts), BONE, 0.0], [d(*barbs), ENEMY, 0.0]]


def hanged_tree():
    tree = [(1.0, 38), (5.6, 35.6), (9.4, 34.4), (11.4, 30.0), (12.0, 22.0), (10.8, 16.0), (6.8, 11.6), (4.2, 5.0), (8.0, 9.6), (11.8, 12.6),
            (12.6, 8.4), (11.8, 1.6), (14.6, 8.0), (15.8, 3.0), (16.4, 10.4), (17.4, 12.0), (22.4, 8.4), (27.6, 6.6), (33.0, 6.8), (33.4, 8.4),
            (28.4, 9.2), (23.4, 11.4), (18.2, 15.8), (17.6, 23.6), (18.8, 31.0), (22.2, 34.6), (27.0, 36.2), (31.0, 38)]
    cuts = [sliver((12.4, 31.0), (12.2, 17.6), 1.3, 0.4), sliver((19.0, 12.6), (31.0, 7.6), 1.0, 0.5)]
    rope = thick([(29.2, 8.4), (29.4, 14.0), (29.6, 18.6)], [1.1, 1.1, 1.1])
    loop = [polar((29.6, 21.0), 2.8, a) for a in range(-80, 280, 30)] + [polar((29.6, 21.0), 1.5, a) for a in range(250, -110, -30)]
    return (34, 38), [[d(tree), INK, 1.8], [d(*cuts), BONE, 0.0], [d(rope, loop), BONE, 1.0, INK]]


def signet():
    # Seen from just above its edge: a wide, low ring, its seal set up off the middle
    # (an upright pair of loops reads as an 8 at the HUD's size).
    c = (14.0, 20.6)
    outer = [(c[0] + math.cos(math.radians(a)) * (13.6 + 0.4 * math.sin(math.radians(a * 3))), c[1] + math.sin(math.radians(a)) * 5.6) for a in range(0, 360, 20)]
    inner = [(c[0] - 0.6 + math.cos(math.radians(a)) * 9.6, c[1] + 0.9 + math.sin(math.radians(a)) * 2.5) for a in range(340, -20, -20)]
    bezel = [(9.4, 15.6), (9.2, 6.6), (12.6, 2.6), (21.4, 1.4), (25.6, 4.6), (26.4, 12.8), (23.0, 16.4), (13.4, 17.4)]
    face = [(11.8, 14.2), (11.6, 7.4), (14.0, 4.4), (21.0, 3.6), (23.8, 6.0), (24.2, 12.0), (21.6, 14.6), (14.0, 15.4)]
    gallows = [(14.6, 13.4), (14.4, 6.6), (21.4, 6.0), (21.6, 7.6), (16.4, 8.0), (16.6, 13.4)]
    drop = thick([(20.2, 7.4), (20.4, 9.6)], [1.0, 1.0])
    noose = [polar((20.4, 10.9), 1.3, a) for a in range(-90, 270, 45)]
    cuts = [sliver((1.2, 18.6), (9.0, 15.8), 1.4, -0.4), sliver((5.4, 25.0), (16.0, 26.0), 1.1, 0.3), sliver((12.8, 4.2), (20.6, 2.6), 0.9, -0.2)]
    return (28, 27), [[d(outer, inner), INK, 1.6], [d(bezel), INK, 1.6], [d(face), BONE, 0.0], [d(gallows, drop, noose), INK, 0.0], [d(*cuts), BONE, 0.0]]

def parse(path):
    polys = []
    for sub in path.split("M")[1:]:
        nums = [float(v) for v in sub.replace("L", " ").replace("Z", " ").split()]
        polys.append(list(zip(nums[0::2], nums[1::2])))
    return polys


def draw(img, ox, oy, box, layers, px, ground):
    dr = ImageDraw.Draw(img)
    for l in layers:
        polys = parse(l[0])
        rimc = COL[l[3]] if len(l) > 3 else COL[BONE]
        if l[2] > 0:
            rm = Image.new("1", img.size, 0)
            for p in polys:
                q = [(ox + (x + PAD) * px, oy + (y + PAD) * px) for x, y in p]
                one = Image.new("1", img.size, 0)
                ImageDraw.Draw(one).polygon(q, fill=1)
                rm = ImageChops.logical_xor(rm, one)
            img.paste(rimc, (0, 0), rm)
            for p in polys:
                q = [(ox + (x + PAD) * px, oy + (y + PAD) * px) for x, y in p]
                dr.line(q + [q[0]], fill=rimc, width=max(1, int(round(l[2] * 2 * px))), joint="curve")
        mask = Image.new("1", img.size, 0)
        for p in polys:
            q = [(ox + (x + PAD) * px, oy + (y + PAD) * px) for x, y in p]
            one = Image.new("1", img.size, 0)
            ImageDraw.Draw(one).polygon(q, fill=1)
            mask = ImageChops.logical_xor(mask, one)
        img.paste(COL[l[1]], (0, 0), mask)
        if l[2] > 0 and len(polys) > 1:
            pass


if __name__ == "__main__":
    out = sys.argv[1]
    stamps = {"forsworn": forsworn(), "hanged_tree": hanged_tree(), "signet": signet()}
    img = Image.new("RGB", (1500, 620), (185, 169, 138))
    x = 10
    for name, (box, layers) in stamps.items():
        for i, px in enumerate((1.0, 1.5, 7.0)):
            draw(img, x + (0 if px < 5 else 0), 10 + (0 if px == 1.0 else 70 if px == 1.5 else 150), box, layers, px, None)
        x += 480
    img.save(out)
    for name, (box, layers) in stamps.items():
        print('\t"%s": [Vector2(%d, %d), [' % (name, box[0], box[1]))
        rows = []
        for l in layers:
            extra = ", %s" % l[3] if len(l) > 3 else ""
            rows.append('\t\t["%s", %s, %s%s]' % (l[0], l[1], l[2], extra))
        print(",\n".join(rows) + "]],")
