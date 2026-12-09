"""The Countryside's HUD heads and boss-bar stamps, cut as merged layers.

    python heads.py [preview.jpg]

Prints the portraits.gd HEADS entries and the woodcut.gd STAMPS entries for the
Field-Burner, the Mother of Cats and the Rat-Knotter, and with a path renders them at
plate size (6 px a unit) beside the Pits heads, with every stamp at 1, 2 and 3 px a
unit. Each layer is one union, its rings wound so nonzero and even-odd fill print the
same. Needs shapely and Pillow.
"""
import math
import re
import sys

from shapely import affinity
from shapely.geometry import LineString, MultiPolygon, Point, Polygon
from shapely.geometry.polygon import orient
from shapely.ops import unary_union

ROOT = __file__.replace("\\", "/").split("/docs/")[0]
STAMP = (0.42, 20.2, 18.0)


# ------------------------------------------------------------------ shapes
def _curve(a, c, b, n=8):
    return [((1 - t) ** 2 * a[0] + 2 * (1 - t) * t * c[0] + t * t * b[0],
             (1 - t) ** 2 * a[1] + 2 * (1 - t) * t * c[1] + t * t * b[1]) for t in (i / n for i in range(1, n + 1))]


def rings(d):
    """The rings of an SVG path of M, L, Q and Z, all absolute."""
    toks = re.findall(r"[MLQZ]|-?\d*\.?\d+", d)
    out, ring, cmd, i = [], [], None, 0
    while i < len(toks):
        t = toks[i]
        if t in "MLQZ":
            cmd = t
            i += 1
            if t == "Z":
                if len(ring) > 2:
                    out.append(ring)
                ring = []
            continue
        if cmd == "M":
            if len(ring) > 2:
                out.append(ring)
            ring = [(float(t), float(toks[i + 1]))]
            i += 2
            cmd = "L"
        elif cmd == "L":
            ring.append((float(t), float(toks[i + 1])))
            i += 2
        elif cmd == "Q":
            c = (float(t), float(toks[i + 1]))
            b = (float(toks[i + 2]), float(toks[i + 3]))
            ring += _curve(ring[-1], c, b)
            i += 4
    if len(ring) > 2:
        out.append(ring)
    return out


def P(d):
    return unary_union([Polygon(r).buffer(0) for r in rings(d)])


def band(pts, widths):
    """A stroke down `pts`, `widths` across at each, tapering between."""
    parts = []
    for k in range(len(pts) - 1):
        a, b = pts[k], pts[k + 1]
        wa, wb = widths[k] / 2.0, widths[k + 1] / 2.0
        dx, dy = b[0] - a[0], b[1] - a[1]
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        quad = Polygon([(a[0] + nx * wa, a[1] + ny * wa), (b[0] + nx * wb, b[1] + ny * wb),
                        (b[0] - nx * wb, b[1] - ny * wb), (a[0] - nx * wa, a[1] - ny * wa)])
        parts.append(quad)
        if 0 < k and wa > 0.05:
            parts.append(Point(a).buffer(wa, 8))
    return unary_union(parts)


def disc(c, r, sy=1.0):
    return affinity.scale(Point(c).buffer(r, 12), 1.0, sy, origin=c)


def U(*gs):
    return unary_union(list(gs))


def rat(at, turn, long):
    """A rat cut small: hunched back, snout out along `turn`, a tail curling off its rump."""
    body = U(P("M-6 1 Q-7 -2 -3.5 -3.5 Q0.5 -4.5 3.5 -3 Q7.6 -1.6 9.5 0 Q7.8 1 5.6 1.3 Q3 2.6 0 2.6 Q-4 2.8 -6 1Z"),
             disc((4.0, -3.4), 1.3))
    body = affinity.scale(body, long, long, origin=(0, 0))
    body = affinity.rotate(body, turn, origin=(0, 0))
    return affinity.translate(body, at[0], at[1])


# ------------------------------------------------------------------ the three heads
def field_burner():
    body = P("M-48 46 L-47 33 Q-43 21 -28 15 L-16 10 L12 10 Q24 13 30 18 L31 46Z")
    face = P("M-22 -8 L12 -8 L13 10 Q6 17 -6 16 Q-16 14 -19 9 L-26 2 Q-26 -2 -22 -6Z")
    hat = P("M-47 -12 Q-42 -16 -26 -19 Q-27 -32 -18 -40 Q-6 -46 6 -44 L9 -40 L12 -43 L15 -38 L18 -40 Q22 -32 21 -20 Q30 -19 33 -15 Q28 -9 14 -8 Q-10 -7 -30 -8 Q-42 -9 -47 -12Z")
    arm = band([(30, 30), (37, 12), (40, 4)], [16, 12, 10])
    fist = P("M34 6 Q33 -2 38 -4 L46 -4 Q48 2 46 8 L36 9Z")
    cage = P("M33 -5 L47 -5 L48 -8 Q49 -16 46 -21 L34 -21 Q31 -16 32 -8Z")
    k = U(body, face, hat, arm, fist, cage)
    # The fire in his basket, tongues up off it: the enemy's ink.
    fire = P("M33 -20 Q30 -27 34 -33 L36 -26 Q36 -34 41 -41 L41 -30 Q44 -35 47 -36 Q46 -28 48 -24 L47 -20Z")
    lit = U(
        # The crown lit down its near side and over the top, broken at the bite.
        P("M-26 -18 Q-27 -31 -18 -39 Q-7 -45 4 -43 Q-8 -40 -15 -33 Q-22 -27 -22 -18Z"),
        # The brim's near lip, a long sliver.
        P("M-47 -12 Q-42 -16 -26 -19 Q-8 -21 10 -20 L10 -17.6 Q-8 -18.4 -26 -16.4 Q-40 -14 -47 -12Z"),
        # The near side of his face in the brim's shadow: cheek, the nose out, the chin.
        P("M-20 -4 L-4 -5 Q-6 3 -4 13 Q-10 16 -15 13 L-19 9 Q-20 6 -19 4 L-25 1 Q-24 -2 -20 -4Z"),
        band([(-15, 10), (-26, 13), (-36, 16)], [2.4, 2.0, 0.6]),
        # His near shoulder, the smock's top lit.
        P("M-46 40 Q-44 24 -30 17 L-20 13 Q-32 22 -38 32 L-41 40Z"),
        # The hoop of his basket and its bars; his knuckles.
        P("M33 -21 L47 -21 L46 -19 L34 -19Z"),
        band([(36, -18), (37, -7)], [1.8, 1.4]), band([(41, -18), (41, -7)], [1.8, 1.4]), band([(45, -18), (44, -7)], [1.6, 1.2]),
        P("M36 0 L44 -1 L43 1 L37 2Z"), P("M36 4 L44 3 L43 5 L37 6Z"))
    ink = P("M-17 -2 L-9 -3 L-12 0Z")
    return [["k", k], ["b", lit], ["i", ink], ["e", fire]]


def mother_of_cats():
    body = P("M-48 46 L-47 31 Q-42 19 -26 13 L-16 9 L12 9 Q28 12 40 22 L46 33 L46 46Z")
    head = P("M-25 11 Q-31 -6 -29 -22 Q-25 -40 -7 -44 Q9 -46 18 -36 Q26 -25 24 -7 Q22 6 14 12 L4 16 L-8 15Z")
    cat = P("M18 13 Q15 2 20 -5 L18 -17 L27 -10 Q32 -11 37 -10 L44 -17 L43 -5 Q47 3 43 13 Q31 19 18 13Z")
    k = U(body, head, cat)
    lit = U(
        # The kerchief lit broad down its near side, its fold over the brow.
        P("M-25 8 Q-31 -8 -28 -24 Q-23 -40 -7 -43 Q-18 -37 -22 -25 Q-25 -10 -19 4 Q-14 10 -6 12 L-8 14 Q-19 13 -25 8Z"),
        P("M-21 -26 Q-14 -31 -4 -31 L-5 -28 Q-13 -28 -19 -24Z"),
        # The near side of her face: brow, nose, the mouth's fold, the jowl.
        P("M-19 -23 L-6 -25 Q-4 -16 -7 -9 L-5 -5 Q-7 0 -11 2 L-9 7 Q-16 8 -19 4 L-22 -1 L-20 -5 L-23 -9 Q-21 -15 -19 -23Z"),
        # The shawl lit over her near shoulder, its edge torn.
        P("M-47 42 Q-45 26 -32 18 L-20 13 Q-27 19 -32 24 L-32 27 L-35 27 Q-39 32 -41 38 L-43 42Z"),
        # The cat: the top of its head and the insides of its ears lit.
        P("M20 -15 L26 -10 L22 -8Z"), P("M43 -15 L42 -7 L38 -10Z"),
        P("M21 -5 Q30 -10 40 -6 Q30 -8 22 -2Z"),
        P("M19 8 Q22 12 28 13 Q22 14 19 11Z"))
    ink = U(P("M-17 -19 L-10 -20 L-12 -17Z"), P("M-19 -2 L-13 -3 L-15 -1Z"),
            P("M26.6 -2 L27.4 -2 L27.4 2 L26.6 2Z"), P("M35.6 -2 L36.4 -2 L36.4 2 L35.6 2Z"))
    # Her cat's eyes, the enemy's ink.
    eyes = U(P("M23 0 Q27 -3.4 31 0 Q27 2.6 23 0Z"), P("M32 0 Q36 -3.4 40 0 Q36 2.6 32 0Z"))
    return [["k", k], ["b", lit], ["e", eyes], ["i", ink]]


def rat_knotter():
    body = P("M-48 46 L-47 29 Q-42 17 -27 12 L-16 7 L10 7 Q22 9 32 14 L36 46Z")
    face = P("M-22 8 L-27 2 L-24 -2 L-27 -6 L-20 -12 L10 -14 Q14 -2 8 8Z")
    cap = P("M-21 -12 Q-27 -21 -22 -29 Q-12 -38 4 -38 Q16 -37 18 -28 Q19 -20 14 -13 L-10 -11 L-30 -10 L-42 -8 Q-36 -12 -21 -12Z")
    # His near arm up the right edge, the fist high, the cord out of it.
    arm = band([(30, 30), (40, 8), (41, -26)], [18, 13, 10])
    fist = P("M35 -24 Q34 -33 40 -35 L46 -34 Q49 -29 47 -23 L37 -22Z")
    k = U(body, face, cap, arm, fist)
    # One rat hung by its tail from his fist, head down, kicking, its forepaws reaching:
    # at this size one rat says what the knot of them says on the page.
    knot_at = (38, -27)
    hung = U(P("M31 -22 Q24 -21 22 -13 Q20 -6 21 0 Q21 4 21.5 9.5 Q25 5 28 3 Q33 -2 35 -10 Q36 -19 31 -22Z"),
             disc((31.6, -3.4), 3.2),
             band([(29, 1), (33, 6), (34.5, 10)], [2.6, 1.8, 0.6]),
             band([(34, -13), (39, -10), (40.5, -6)], [3.0, 2.0, 0.6]),
             band([(31, -22), (34, -26), knot_at], [2.6, 2.0, 1.6]))
    lit = U(
        # The cap's crown lit over the top and down the front; the peak's edge to its point.
        P("M-22 -14 Q-27 -22 -22 -29 Q-12 -37 3 -37 Q-10 -34 -17 -28 Q-21 -22 -18 -14Z"),
        P("M-42 -8 L-30 -10 L-10 -11 L-10 -9.6 L-30 -8.6 Q-38 -7.5 -42 -8Z"),
        # The near side of his face: the long nose out, the hollow cheek, the chin.
        P("M-20 -9 L-6 -10 Q-8 -4 -9 2 Q-7 5 -6 8 Q-14 8 -19 6 L-23 2 L-21 -1 L-24 -5Z"),
        # The near shoulder lit; the twine round his middle; the cuff.
        P("M-46 40 Q-44 22 -30 16 L-21 12 Q-31 20 -37 30 L-40 40Z"),
        band([(-46, 34), (-24, 30), (0, 30), (16, 32)], [0.2, 2.6, 2.6, 0.2]),
        P("M35 -21 L46 -22 L45 -19 L36 -18Z"),
        )
    lit_rat = U(P("M25 -18 Q21.4 -10 22.4 -2 Q22.6 -10 27.4 -19Z"), disc((24.0, 3.0), 0.9), P("M30.4 -5.4 Q33.6 -5.6 33.4 -2.4 Q32.4 -4.2 30.4 -5.4Z"),
                band([(32, -21), (34.5, -24.5)], [0.9, 0.6]))
    ink = U(P("M-17 -6 L-11 -7 L-13 -4Z"), P("M-19 4 L-14 3 L-15 5Z"))
    # The cord from his fist into the knot, and the twine bound round it: the enemy's ink.
    cord = U(band([(36, -25.5), (40, -28.5)], [2.6, 2.6]), band([(35.4, -23.8), (39.4, -26.8)], [1.4, 1.4]))
    return [["k", k], ["b", lit], ["i", ink], ["k", hung], ["b", lit_rat], ["e", cord]]


HEADS = {"field_burner": field_burner, "mother_of_cats": mother_of_cats, "rat_knotter": rat_knotter}


# ------------------------------------------------------------------ out
def clip(g):
    return g.intersection(Polygon([(-48, -46), (48, -46), (48, 46), (-48, 46)])).buffer(0)


def polys(g):
    if g.is_empty:
        return []
    if isinstance(g, Polygon):
        return [g]
    return [p for p in getattr(g, "geoms", []) if isinstance(p, Polygon) and p.area > 0.05]


def d_of(g, f=lambda x, y: (x, y)):
    out = []
    for p in polys(g):
        p = orient(p.simplify(0.05), 1.0)
        for ring in [p.exterior] + list(p.interiors):
            pts = list(ring.coords)[:-1]
            s = []
            for j, (x, y) in enumerate(pts):
                x, y = f(x, y)
                s.append(("M" if j == 0 else ("L" if j == 1 else "")) + "%s %s" % (_n(x), _n(y)))
            out.append(" ".join(s) + "Z")
    return " ".join(out)


def _n(v):
    v = round(v, 1)
    return str(int(v)) if v == int(v) else str(v)


def build():
    return {name: [[t, clip(g)] for t, g in fn()] for name, fn in HEADS.items()}


def gd(heads):
    s, k, dx, dy = STAMP[0], STAMP[0], STAMP[1], STAMP[2]
    lines = ["# portraits.gd HEADS"]
    for name, layers in heads.items():
        lines.append('\t"%s": [' % name)
        lines.append(",\n".join('\t\t["%s", "%s"]' % (t, d_of(g)) for t, g in layers) + "],")
    lines.append("# woodcut.gd STAMPS")
    ink = {"k": ("INK", "1.9"), "b": ("BONE", "0.0"), "i": ("INK", "0.0"), "e": ("ENEMY", "0.0")}
    for name, layers in heads.items():
        lines.append('\t"%s": [Vector2(40, 36), [' % name)
        lines.append(",\n".join('\t\t["%s", %s, %s]' % (d_of(g, lambda x, y: (x * s + dx, y * s + dy)), *ink[t]) for t, g in layers) + "]],")
    return "\n".join(lines)


# ------------------------------------------------------------------ preview
INK, BONE, TEAL, PAPER = (25, 21, 18), (244, 230, 195), (38, 160, 140), (120, 112, 104)


def _existing(names):
    text = open(ROOT + "/scripts/modes/endless/bosses/portraits.gd", encoding="utf-8").read()
    out = {}
    for name in names:
        m = re.search(r'"%s": \[(.*?)\]\](?:,|\s*\})' % name, text, re.S)
        layers = re.findall(r'\["([kbie])", "([^"]+)"\]', m.group(1))
        out[name] = [[t, unary_union([Polygon(r).buffer(0) for r in rings(d)])] for t, d in layers]
    return out


def render(heads, path):
    from PIL import Image, ImageDraw
    allh = dict(heads)
    allh.update(_existing(["bone_burner", "fumigator", "gravedigger_captain"]))

    def paint(img, g, colour, scale, ox, oy):
        mask = Image.new("L", img.size, 0)
        dr = ImageDraw.Draw(mask)
        for p in polys(g):
            dr.polygon([((x + 48) * scale + ox, (y + 46) * scale + oy) for x, y in p.exterior.coords], fill=255)
            for r in p.interiors:
                dr.polygon([((x + 48) * scale + ox, (y + 46) * scale + oy) for x, y in r.coords], fill=0)
        img.paste(colour, mask=mask)

    def head(img, layers, scale, ox, oy, rim):
        for t, g in layers:
            if t == "k":
                paint(img, g.buffer(rim / 2.0), BONE, scale, ox, oy)
            paint(img, g, {"k": INK, "b": BONE, "i": INK, "e": TEAL}[t], scale, ox, oy)

    n = len(allh)
    W, H = 6 * 96 + 20, 6 * 92 + 3 * 92 + 40
    img = Image.new("RGB", (W * n, H), PAPER)
    for i, (name, layers) in enumerate(allh.items()):
        ox = i * W + 10
        head(img, layers, 6.0, ox, 10, 2.2)
        x = ox
        for s in (1, 2, 3):
            sl = [[t, affinity.scale(g, 0.42, 0.42, origin=(0, 0))] for t, g in layers]
            # A stamp is drawn at 0.42 with a 1.9 rim; show it at s px a stamp unit.
            head(img, sl, s * 1.0, x, 6 * 92 + 30 + 0.0 * s, 1.9)
            x += int(96 * 0.42 * s) + 24
        ImageDraw.Draw(img).text((ox, H - 16), name, fill=(0, 0, 0))
    img.save(path, quality=92)


if __name__ == "__main__":
    heads = build()
    print(gd(heads))
    if len(sys.argv) > 1:
        render(heads, sys.argv[1])
