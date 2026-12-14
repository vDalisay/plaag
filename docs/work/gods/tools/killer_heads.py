"""The killers' heads for the death's "Slain by": the eight Elites and the Watch's
soldier, cut as merged layers like the Countryside's heads (field_hunt/heads.py,
whose shapes this borrows).

    python killer_heads.py [preview.png]

Prints the portraits.gd HEADS entries, and with a path renders them on the death's
black page at 4 px a unit and at the 54 px they print, beside the Field-Burner, the
Mother of Cats and the Executioner. Needs shapely and Pillow.
"""
import importlib.util
import math
import random
import sys

from shapely import affinity

ROOT = __file__.replace("\\", "/").split("/docs/")[0]
_spec = importlib.util.spec_from_file_location("field_heads", ROOT + "/docs/work/modes/endless/field_hunt/heads.py")
F = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(F)
P, U, band, disc, clip, d_of = F.P, F.U, F.band, F.disc, F.clip, F.d_of


def body(top=9.0, neck=(-16, 12), far=36.0):
    """Shoulders run off the foot, the near (left) one lower and nearer."""
    a, b = neck
    return P("M-48 46 L-47 %g Q-43 %g -27 %g L%g %g L%g %g Q%g %g %g %g L%g 46Z" % (
        top + 22, top + 10, top + 4, a, top, b, top, b + 14, top + 3, far - 2, top + 11, far + 2))


def near_shoulder(top=9.0):
    return P("M-46 41 Q-44 %g -31 %g L-21 %g Q-31 %g -37 %g L-38 %g L-40.5 %g Q-42 %g -43 41Z" % (
        top + 16, top + 8, top + 4, top + 12, top + 21, top + 24, top + 23, top + 28))


def fist(at):
    x, y = at
    return P("M%g %g Q%g %g %g %g L%g %g Q%g %g %g %g L%g %g Z" % (
        x - 4, y + 5, x - 5, y - 2, x, y - 4, x + 8, y - 4, x + 10, y + 2, x + 8, y + 7, x - 2, y + 8))


def knuckles(at):
    x, y = at
    return U(P("M%g %g L%g %g L%g %g L%g %g Z" % (x - 2, y - 1, x + 7, y - 2, x + 6.5, y, x - 1, y + 1)),
             P("M%g %g L%g %g L%g %g L%g %g Z" % (x - 2, y + 3, x + 7, y + 2, x + 6.5, y + 4, x - 1, y + 5)))


def pole(foot, top, w=3.2, bow=0.0):
    (x0, y0), (x1, y1) = foot, top
    mid = ((x0 + x1) / 2 + bow, (y0 + y1) / 2)
    return band([foot, mid, top], [w, w * 0.94, w * 0.86])


def pole_lit(foot, top, upto=0.55, bow=0.0):
    (x0, y0), (x1, y1) = foot, top
    pts = [(x0 - 0.8, y0), ((x0 + x1) / 2 + bow - 0.8, (y0 + y1) / 2)]
    return band([pts[0], (pts[0][0] + (pts[1][0] - pts[0][0]) * upto * 2, pts[0][1] + (pts[1][1] - pts[0][1]) * upto * 2)], [0.4, 1.1])


def notch(x, y, w=7.0, h=3.0, tilt=-1.0):
    """An eye or a mouth's fold cut out of a lit face: a sliver, deep at its inner end."""
    return P("M%g %g L%g %g L%g %g Z" % (x, y, x + w, y + tilt, x + w * 0.7, y + h))


def _lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def family(seed, starts, ends, n, w=2.2, bow=3.0, least=0.45):
    """Slivers that follow one form, from along `starts` toward along `ends`: none as
    long as the next (1:3), their gaps 1:2, each fattest a third of the way and
    tapering to nothing."""
    rng = random.Random(seed)
    out = []
    for i in range(n):
        t = (i + rng.uniform(0.2, 0.8)) / n
        a, b = _lerp(starts[0], starts[1], t), _lerp(ends[0], ends[1], t)
        b = _lerp(a, b, rng.uniform(least, 1.0))
        dx, dy = b[0] - a[0], b[1] - a[1]
        ln = math.hypot(dx, dy) or 1.0
        bend = rng.uniform(-bow, bow)
        mid = (a[0] + dx * 0.38 - dy / ln * bend, a[1] + dy * 0.38 + dx / ln * bend)
        out.append(band([a, mid, b], [0.3, w * rng.uniform(0.6, 1.25), 0.2]))
    return U(*out)


def coat(seed, top=9.0, near=4, far=2):
    """The coat's drape: long folds from the neck out and down over each shoulder,
    more and longer on the near side, and the far side's short."""
    return U(family(seed, ((-19, top + 6), (-6, top + 4)), ((-47, top + 30), (-24, 52)), near, 2.6, 4.0, 0.55),
             family(seed + 1, ((6, top + 5), (14, top + 6)), ((26, top + 24), (22, 52)), far, 1.4, 3.0, 0.4))


ZOOM = (1.0, -4.0, -46.0)


def zoom(layers):
    """Nearer: the head larger, the bust run further off the foot of the box."""
    k, x0, y0 = ZOOM
    return [[t, affinity.scale(g, k, k, origin=(x0, y0))] for t, g in layers]


def held(layers):
    """The cuts laid before the enemy's ink kept inside the mass they are cut from;
    the enemy's ink and what is laid on it (a flame's heart) stand on their own."""
    k = U(*[g for t, g in layers if t == "k"])
    out, free = [], False
    for t, g in layers:
        free = free or t == "e"
        out.append([t, g if t == "k" or free else g.intersection(k.buffer(0.2))])
    return out


# ------------------------------------------------------------------ the heads
def knight():
    """A great helm, flat-topped, turned to his left; his standard over his far shoulder."""
    helm = P("M-25 10 L-27 -28 Q-27 -39 -17 -41 L8 -43 Q15 -42 17 -35 L19 5 Q8 12 -8 12 Q-18 12 -25 10Z")
    k = U(body(10, (-17, 13)), helm, pole((32, 46), (38, -44)), fist((32, 4)))
    pennant = P("M37.5 -44 L48 -42 L43 -38.5 L48 -34 L37 -32Z")
    lit = U(
        # The helm's near face lit from crown to chin, the slit cut through it.
        P("M-24 9 L-26 -28 Q-26 -37 -18 -40 L-13 -40.5 L-12.5 -6 L-12 10 Q-18 10.5 -24 9Z"),
        # The keel down its front, and the crown's rim.
        band([(-10.5, -40), (-10, -8), (-10.4, 10)], [0.4, 1.5, 0.6]),
        P("M-12 -41 L8 -42.4 Q13 -41.5 15.5 -38 Q8 -40 -11 -39Z"),
        # The rivets round its foot, on the dark side.
        disc((-4, 7.4), 0.9), disc((2.5, 7.2), 0.85), disc((9, 5.8), 0.8), disc((14.5, 3.4), 0.7),
        near_shoulder(10), coat(11, 10),
        family(12, ((2, -38), (15, -32)), ((3, 6), (16, 2)), 4, 1.1, 0.6, 0.3),
        pole_lit((32, 46), (38, -44), 0.45), knuckles((30, 2)))
    ink = U(
        # The eye slit, across the lit face and into the dark; the breaths below it.
        P("M-28 -18.5 L-11 -20 L-11 -16.6 L-28 -15.4Z"),
        disc((-21.5, -5), 0.95), disc((-18, -2.6), 0.95), disc((-22, 0), 0.9), disc((-17.6, 1.6), 0.9), disc((-20, 4), 0.85))
    return [["k", k], ["b", lit], ["i", ink], ["e", pennant]]


def butcher():
    """Bald and heavy, his head sunk between shoulders up round his ears; the cleaver up."""
    torso = P("M-48 46 L-48 20 Q-45 8 -31 4 L-18 2 L14 2 Q30 4 38 14 L42 46Z")
    head = P("M-23 7 Q-30 -3 -29 -18 Q-27 -33 -12 -37 Q2 -39 10 -31 Q16 -23 14 -9 Q12 3 4 8 L-10 10Z")
    arm = band([(30, 32), (35, 10), (36, -6)], [16, 12, 10])
    haft = band([(37, -6), (38, -27)], [3.2, 3.0])
    blade = P("M29 -27 L47 -28.5 L47.5 -45 L31 -44 Q28 -36 29 -27Z")
    k = U(torso, head, arm, fist((33, -8)), haft, blade)
    edge = band([(29.4, -27.5), (28.8, -36), (31, -44.5)], [2.0, 2.6, 1.4])
    lit = U(
        # The dome lit broad down its near side and over the top.
        P("M-25 1 Q-30 -9 -28 -21 Q-25 -34 -12 -37 Q-2 -38.5 5 -36 Q-9 -34 -16 -28 Q-22 -19 -21 -8 Q-20 -2 -17 4Z"),
        # The shelf of his brow; the near cheek and the jowl.
        band([(-28, -16.5), (-18, -19), (-7, -17.5)], [0.6, 2.8, 0.4]),
        P("M-24 -11 L-14 -12.5 Q-15 -6 -13 -1 Q-15 3 -19 4 Q-23 1 -25 -4Z"),
        # The near shoulder humped up round his ear; the apron's strap.
        P("M-47 34 Q-47 15 -33 8 L-23 5 Q-34 13 -40 24 L-42 34Z"),
        band([(-28, 46), (-14, 24), (-5, 11)], [0.4, 3.0, 2.2]), coat(21, 4, 6, 2),
        family(22, ((-10, -36), (8, -33)), ((-6, -26), (12, -22)), 4, 1.0, 1.0, 0.5),
        band([(-14, 24), (-2, 30), (12, 34)], [2.2, 1.6, 0.3]),
        # The blade's flat along its spine; his knuckles round the haft.
        P("M33 -42.5 L45.5 -43.5 L45.5 -40.5 L34 -39.5Z"), knuckles((32, -10)))
    ink = U(notch(-25, -14.5, 7.5, 2.6), notch(-24, -3.5, 6, 2.0, -0.6))
    return [["k", k], ["b", lit], ["i", ink], ["e", edge]]


def leper():
    """A hood with a point, the face bound in rag but for one eye; a cross on a staff."""
    hood = P("M-29 14 Q-34 -4 -31 -20 Q-27 -35 -13 -41 L7 -46 L5 -39 Q16 -33 18 -19 Q20 -4 14 12 L-4 16Z")
    staff = pole((33, 46), (39, -42), 3.0, 1.0)
    bar = band([(27, -29), (48, -32.5)], [2.8, 2.6])
    k = U(body(12, (-18, 12), 34), hood, staff, bar, fist((33, 4)))
    rag = P("M43.5 -31.5 Q47.5 -25 45.5 -15 L44 -19 L42.5 -14 Q41 -22 43.5 -31.5Z")
    lit = U(
        # The hood lit broad down its near side; its point.
        P("M-28 10 Q-32 -4 -29 -20 Q-25 -33 -13 -39 Q-21 -31 -24 -20 Q-26 -6 -22 6Z"),
        band([(-6, -41), (2, -44), (6.5, -45.5)], [0.4, 1.8, 0.3]),
        # The rag bound across his face: three strips, the eye between the first two.
        band([(-26, -23.5), (-16, -24.5), (-7, -23)], [0.4, 3.2, 0.5]),
        band([(-27, -14), (-16, -15), (-6, -13)], [0.4, 3.6, 0.6]),
        band([(-25, -6), (-16, -6.2), (-8, -4)], [0.4, 2.8, 0.4]),
        disc((-18.5, -19.4), 0.95),
        # The hood's ragged hem over his near shoulder.
        P("M-46 41 Q-44 27 -31 20 L-22 16 Q-30 23 -35 31 L-36 35 L-38.6 33.5 Q-41 37 -42.5 41Z"),
        coat(31, 12, 6, 3), family(32, ((-8, -38), (8, -36)), ((2, -10), (14, -4)), 5, 1.2, 2.0, 0.35),
        band([(-20, 18), (-17, 30), (-19, 40)], [0.3, 1.6, 0.3]),
        pole_lit((33, 46), (39, -42), 0.45, 1.0), knuckles((31, 2)),
        band([(27.5, -30.5), (37, -32)], [0.3, 1.0]))
    return [["k", k], ["b", lit], ["e", rag]]


def sexton():
    """A gaunt face under a slouch hat's drooping brim; the fork up, its tines the danger."""
    face = P("M-20 -7 L8 -8 Q10 3 6 13 Q0 18 -8 17 Q-15 15 -18 9 L-25 2 Q-25 -2 -20 -5Z")
    hat = P("M-47 -6 Q-41 -13 -24 -15 Q-27 -33 -20 -42 L-9 -38 L1 -45 Q14 -41 16 -25 L17 -15 Q28 -14 33 -10 Q24 -5 10 -6 Q-10 -5 -30 -4 Q-42 -3 -47 -6Z")
    shaft = pole((31, 46), (37, -24), 3.0)
    bar = band([(29.5, -24), (45, -26)], [2.6, 2.4])
    tines = U(band([(30.5, -24), (29.5, -36)], [2.2, 1.8]), band([(37.5, -25), (38, -37)], [2.2, 1.8]), band([(44, -25.5), (46, -36)], [2.2, 1.8]))
    k = U(body(11, (-16, 10), 32), face, hat, shaft, bar, tines, fist((31, 4)))
    points = U(band([(29.5, -36), (29.3, -45)], [1.8, 0.3]), band([(38, -37), (38.4, -45.5)], [1.8, 0.3]), band([(46, -36), (47.5, -44)], [1.8, 0.3]))
    lit = U(
        # The crown's near side, the brim's near lip drooping.
        P("M-24 -15 Q-27 -32 -20 -41 L-10 -37.4 Q-16 -33 -17 -26 Q-19 -21 -19 -15Z"),
        band([(-9, -38), (-4, -41.5), (0.6, -44)], [0.4, 1.4, 0.3]),
        P("M-47 -6 Q-41 -13 -24 -15 Q-6 -17 12 -16 L12 -14 Q-6 -15 -24 -12.6 Q-38 -10 -47 -6Z"),
        # The near side of his face: the long nose out, the cheek sunk, the chin long.
        P("M-18 -3 L-5 -4 Q-7 4 -5 13 Q-9 16 -13 13 L-17 8 Q-18 5 -17 3 L-23 1.5 Q-23 -1 -18 -3Z"),
        near_shoulder(11), coat(41, 11),
        family(42, ((-14, -34), (10, -37)), ((-12, -17), (13, -17)), 5, 1.0, 1.2, 0.5),
        pole_lit((31, 46), (37, -24), 0.45), knuckles((29, 2)))
    ink = U(notch(-16, -1, 7, 2.4), P("M-14 4 Q-10 6 -8 11 Q-12 9.5 -15 7Z"))
    return [["k", k], ["b", lit], ["i", ink], ["e", points]]


def midwife():
    """An old woman in a stiff winged coif and a wimple; a banner on a pole."""
    coif = P("M-39 -25 Q-31 -42 -8 -43 Q12 -44 24 -34 L31 -30 Q23 -27 20 -19 Q22 -5 14 9 L0 15 L-14 14 Q-26 7 -30 -5 Q-32 -15 -30 -21 Q-36 -21 -39 -25Z")
    k = U(body(10, (-16, 12), 34), coif, pole((32, 46), (37, -43), 3.2), band([(30.5, -42), (46, -44)], [2.4, 2.2]), fist((32, 4)))
    banner = P("M31.5 -41 L47 -43 L47.5 -24 L43.5 -27.5 L39.5 -22.5 L35.5 -26.5 L31.5 -23Z")
    lit = U(
        # The coif's near side and its wing, broad; a fold down its front edge.
        P("M-39 -25 Q-31 -41 -8 -42 Q-22 -38 -27 -30 Q-31 -21 -29 -9 Q-27 3 -20 10 L-24 9.5 Q-30 2 -31 -9 Q-32 -17 -30 -21 Q-35 -21 -39 -25Z"),
        band([(-12, -38), (-23, -28), (-24, -10)], [0.4, 2.2, 0.4]),
        # Her face: the hooked nose, the mouth sunk in, the chin.
        P("M-21 -22 L-10 -24 Q-8 -16 -10 -10 L-8 -6 Q-10 -2 -13 0 L-11 4 Q-17 6 -20 2 L-23.5 -2 L-21 -6 L-25 -10 Q-23.5 -16 -21 -22Z"),
        # The wimple under her chin.
        P("M-21 6 Q-10 12 3 12 L1 15 Q-12 15.5 -23 9Z"),
        near_shoulder(10), coat(51, 10),
        family(52, ((-4, -40), (20, -33)), ((2, -10), (18, 4)), 5, 1.1, 2.5, 0.35),
        pole_lit((32, 46), (37, -43), 0.45), knuckles((30, 2)))
    ink = U(notch(-20, -17.5, 6.5, 2.4), notch(-22, -3, 5.5, 1.8, -0.4))
    return [["k", k], ["b", lit], ["i", ink], ["e", banner]]


def miller():
    """A fat face under a floppy cap, the mouth open on a few teeth; little eyes in the fat."""
    torso = P("M-48 46 L-48 27 Q-44 14 -28 10 L-18 8 L16 8 Q32 10 42 20 L47 30 L47 46Z")
    head = P("M-27 12 Q-33 0 -31 -14 Q-28 -26 -14 -29 Q2 -31 12 -25 Q20 -17 20 -3 Q20 9 12 15 L0 19 L-14 18Z")
    cap = P("M-28 -17 Q-33 -31 -21 -41 Q-5 -47 13 -43 Q29 -39 38 -31 Q41 -25 35 -23 Q27 -25 19 -23 Q3 -19 -14 -19Z")
    k = U(torso, head, cap)
    lit = U(
        # The cap's near side, the flop's top, its band.
        P("M-28 -18 Q-32 -31 -21 -40 Q-9 -45 5 -44.5 Q-11 -40 -18 -33 Q-23 -27 -23 -19Z"),
        band([(8, -43), (24, -39.5), (37, -31)], [0.4, 2.4, 0.4]),
        P("M-27 -18 Q-8 -21 14 -24 L14 -21.6 Q-8 -18.6 -26 -15.6Z"),
        disc((0, -38), 0.8), disc((6, -35), 0.6), disc((16, -36), 0.7),
        # The near jowl, hanging; the chins.
        P("M-27 -12 L-13 -14 Q-13 -9 -15 -5 Q-11 -3 -11 1 Q-15 3 -17 3 Q-15 7 -13 11 Q-19 15 -25 11 Q-30 3 -29 -5Z"),
        band([(-14, 15), (-4, 18), (6, 16)], [0.4, 1.8, 0.3]),
        P("M-47 38 Q-46 22 -31 14 L-21 11 Q-32 19 -38 28 L-41 38Z"), coat(61, 9, 7, 4),
        family(62, ((-12, -42), (26, -40)), ((-6, -26), (30, -28)), 6, 1.2, 1.5, 0.4))
    mouth = P("M-24 -0.5 Q-17 -3 -8 -2 Q-8 4.5 -14 8 Q-21 7 -24 -0.5Z")
    teeth = U(P("M-20.5 -1.5 L-18 -2 L-19.4 1.8Z"), P("M-14.5 -2.2 L-12 -2.2 L-13.2 2.2Z"), P("M-17 7 L-14.6 7.2 L-16 4.4Z"))
    eyes = U(P("M-23 -10.5 Q-20 -12.6 -17 -10.6 Q-20 -9.4 -23 -10.5Z"), P("M-6 -11.5 Q-3.6 -13 -1.2 -11.6 Q-3.6 -10.4 -6 -11.5Z"))
    return [["k", k], ["b", lit], ["i", mouth], ["b", teeth], ["e", eyes]]


def _hound(at, left, tilt, size, seed):
    """One of Cerberus's heads, built facing left with its jaws open and its neck
    going back and down; `left` false mirrors it to face right; `tilt` lifts the snout."""
    skull = P("M9 -3 Q9 -13 1 -15.5 Q-5 -16.5 -10 -12.5 L-17 -9.6 Q-21.5 -8.6 -22 -5.6 L-20.4 -3.2 L-10 -2.2 L0 1.4 Q7 1.6 9 -3Z")
    jaw = P("M1 1.2 L-7 2.2 Q-14 4.6 -18.6 8.8 L-17 10.8 Q-10 8.2 -2 7.4 Q5.4 6.6 6.6 2Z")
    ears = U(P("M1 -13.6 L4.4 -25 L8.6 -12Z"), P("M6 -11.6 L12.6 -21.4 L12 -7.6Z"))
    neck = band([(4, -2), (10, 6), (14, 16)], [12, 13, 14])
    ruff = U(*[P("M%g %g L%g %g L%g %g Z" % (x, y, x + 5.5, y + 1.0 + d, x + 0.6, y + 3.4)) for x, y, d in [(12, -6, -0.8), (14.5, -1, 0.6), (16.4, 4, -0.4), (18, 9.4, 0.8)]])
    g = U(skull, jaw, ears, neck, ruff)
    lit = U(band([(-21.5, -6.6), (-11, -10.6), (-1, -14.6)], [0.3, 1.9, 0.7]),
            band([(-17, 9.6), (-8, 7.4)], [0.3, 1.1]),
            band([(3, -15), (4.6, -22.6)], [1.1, 0.3]),
            family(seed, ((5, -6), (13, 2)), ((11, 6), (19, 16)), 4, 1.0, 1.2, 0.45))
    teeth = U(*[P("M%g -2.6 L%g -2.6 L%g %g Z" % (x - 1.2, x + 1.2, x + 0.2, -2.6 + h)) for x, h in [(-19, 3.6), (-14.6, 2.0), (-10.6, 2.8), (-6.6, 1.8)]],
              *[P("M%g %g L%g %g L%g %g Z" % (x - 1.1, y, x + 1.1, y - 0.6, x - 0.2, y - h)) for x, y, h in [(-15.4, 8.6, 3.2), (-10.6, 7.6, 2.0), (-5.8, 7.0, 2.6)]])
    eye = P("M-5.4 -9.4 Q-3 -10.8 -0.4 -9.4 Q-3 -8.4 -5.4 -9.4Z")

    def place(x):
        x = affinity.scale(x, size if left else -size, size, origin=(0, 0))
        x = affinity.rotate(x, tilt if left else -tilt, origin=(0, 0))
        return affinity.translate(x, at[0], at[1])
    return [place(x) for x in (g, lit, teeth, eye)]


def cerberus():
    """Three hounds' heads off one spiked collar, every jaw open: one at you, one
    up, one off to the side."""
    chest = P("M-48 46 L-46 30 Q-40 18 -24 13 L-6 10 L18 10 Q34 13 42 22 L46 32 L46 46Z")
    up = _hound((10, -22), False, 26, 0.92, 3)
    side = _hound((24, 0), False, -4, 0.88, 5)
    main = _hound((-6, -6), True, -10, 1.18, 7)
    collar = P("M-23 12 Q0 6 27 12 L28 18.5 Q0 12.5 -24 18.5Z")
    spikes = U(*[P("M%g %g L%g %g L%g %g Z" % (x - 1.6, 13.6 - 0.12 * abs(x - 2), x + 1.6, 13.6 - 0.12 * abs(x - 2), x + d, 9.4 - 0.12 * abs(x - 2) - h))
                 for x, d, h in [(-17, -0.4, 2.0), (-10, 0.3, 3.2), (-3, -0.2, 2.4), (4, 0.4, 3.6), (11, -0.3, 2.2), (18, 0.2, 2.8)]])
    k = U(chest, up[0], side[0], main[0], collar)
    lit = U(up[1], side[1], main[1],
            P("M-47 40 Q-45 26 -32 19 L-22 16 Q-31 23 -36 31 L-40 40Z"), coat(71, 12, 4, 2),
            band([(-21, 17), (0, 12), (25, 17)], [0.4, 1.2, 0.4]))
    return [["k", k], ["b", lit], ["b", U(up[2], side[2], main[2], spikes)], ["e", U(up[3], side[3], main[3])]]


def torchbearer():
    """A deep cowl lit from his torch's side, the face a hole; the torch up, its fire the danger."""
    hood = P("M-28 13 Q-34 -6 -30 -24 Q-24 -40 -6 -44 Q12 -44 20 -30 Q24 -16 20 0 Q18 10 10 15 L-12 16Z")
    arm = band([(24, 34), (30, 14), (32, 4)], [14, 11, 9])
    torch = pole((32, 6), (37, -20), 3.0)
    pitch = P("M33 -19 L42 -21 L42.5 -14 L35 -12.5Z")
    k = U(body(12, (-18, 10), 30), hood, arm, fist((30, 2)), torch, pitch)
    fire = P("M33 -21 Q30 -29 34 -34 L35.4 -28 Q36 -37 41 -45 L41.4 -34 Q44 -39 47.5 -40.5 Q46 -31 48 -26 L44 -21Z")
    heart = P("M36.5 -22.5 Q35.4 -28 38.6 -33 Q39.6 -28 42 -26 L41.4 -22.5Z")
    lit = U(
        # The cowl's near side, faint against the night.
        P("M-27 8 Q-32 -6 -28 -24 Q-23 -36 -10 -42 Q-20 -35 -23 -25 Q-26 -12 -23 2Z"),
        # His torch lights the far edge of the cowl's opening, and in it a cheek and a nose.
        band([(-12, -37), (-4, -32), (1, -20), (-1, -4), (-8, 8)], [0.4, 2.0, 2.8, 2.2, 0.4]),
        P("M-10 -18 L-5 -19 Q-4 -12 -6 -7 Q-8 -9 -11 -10 Q-9 -14 -10 -18Z"),
        band([(6, -36), (15, -24), (18, -4), (13, 10)], [0.4, 2.6, 2.4, 0.4]),
        coat(81, 12, 6, 3), family(82, ((-16, -38), (2, -41)), ((-20, -6), (-14, 4)), 4, 1.0, 2.0, 0.4),
        knuckles((28, 0)), band([(33.5, -12.5), (41.5, -14)], [1.2, 0.8]))
    ink = notch(-14, -14, 5, 1.8)
    return [["k", k], ["b", lit], ["i", ink], ["e", fire], ["b", heart]]


def watch():
    """A soldier of the Watch: a kettle hat's iron dome and sloping brim; a halberd."""
    face = P("M-20 -6 L8 -7 Q10 3 7 11 Q0 15 -8 15 Q-15 13 -18 8 L-24 2 Q-24 -2 -20 -4Z")
    hat = P("M-41 3 Q-37 -8 -24 -14 L-23 -25 Q-18 -37 -4 -39 Q10 -38 15 -27 L16 -14 Q28 -9 33 2 Q24 -2.6 10 -3 Q-10 -2.4 -26 -1 Q-36 0 -41 3Z")
    gorget = P("M-20 8 Q-6 13 8 10 L10 16 Q-6 20 -22 15Z")
    shaft = pole((31, 46), (38, -44), 3.0)
    blade = P("M38.5 -38 Q46 -41 48 -31 Q47 -22 39 -22Z")
    hook = P("M36 -31 L28 -34 L36 -27Z")
    k = U(body(10, (-16, 12), 33), face, hat, gorget, shaft, blade, hook, fist((31, 4)))
    edge = band([(46.5, -39), (48, -31), (46.5, -23)], [0.5, 2.6, 0.5])
    lit = U(
        # The dome's near side, the brim's near lip, a row of rivets on the dark side.
        P("M-23 -13 L-22 -25 Q-17 -36 -6 -38.5 Q-14 -33 -17 -25 L-18 -13Z"),
        P("M-41 3 Q-37 -8 -24 -14 Q-6 -15.6 12 -14.6 L12 -12.4 Q-6 -13.4 -23 -11.4 Q-35 -6 -41 3Z"),
        band([(-23, -13.4), (-4, -15.6), (14, -14.4)], [0.4, 1.4, 0.4]),
        disc((-2, -37), 0.8), disc((5, -35.6), 0.8), disc((11, -32), 0.75),
        # The near side of his face under the brim; the gorget's top edge.
        P("M-18 1 L-6 0.4 Q-7 5 -6 11 Q-10 13.4 -14 11 L-17 7 Q-18 5 -17 3.4 L-22 2.6 Q-21.6 1.4 -18 1Z"),
        band([(-21, 9.6), (-6, 13.2), (8, 11)], [0.4, 2.0, 0.4]),
        near_shoulder(10), coat(91, 10),
        pole_lit((31, 46), (38, -44), 0.45), knuckles((29, 2)),
        band([(40, -36.5), (44.5, -38.5)], [0.3, 1.2]))
    ink = notch(-16, 2.4, 6, 1.8, -0.4)
    return [["k", k], ["b", lit], ["i", ink], ["e", edge]]


HEADS = {"Knight": knight, "Butcher": butcher, "Leper": leper, "Sexton": sexton, "Midwife": midwife,
         "Miller": miller, "Houndmaster": cerberus, "Torchbearer": torchbearer, "watch": watch}


def build():
    return {name: [[t, clip(g)] for t, g in held(zoom(fn()))] for name, fn in HEADS.items()}


def gd(heads):
    lines = []
    for name, layers in heads.items():
        lines.append('\t"%s": [' % name)
        lines.append(",\n".join('\t\t["%s", "%s"]' % (t, d_of(g)) for t, g in layers) + "],")
    return "\n".join(lines)


# ------------------------------------------------------------------ preview
def render(heads, path):
    from PIL import Image, ImageDraw
    INK, BONE, TEAL = (25, 21, 18), (255, 241, 207), (41, 168, 153)
    allh = dict(F._existing(["field_burner", "mother_of_cats", "executioner"]))
    allh.update(heads)

    def paint(img, g, colour, scale, ox, oy):
        mask = Image.new("L", img.size, 0)
        dr = ImageDraw.Draw(mask)
        for p in F.polys(g):
            dr.polygon([((x + 48) * scale + ox, (y + 46) * scale + oy) for x, y in p.exterior.coords], fill=255)
            for r in p.interiors:
                dr.polygon([((x + 48) * scale + ox, (y + 46) * scale + oy) for x, y in r.coords], fill=0)
        img.paste(colour, mask=mask)

    def head(img, layers, scale, ox, oy, rim):
        for t, g in layers:
            if t == "k":
                paint(img, g.buffer(rim / 2.0), BONE, scale, ox, oy)
            paint(img, g, {"k": INK, "b": BONE, "i": INK, "e": TEAL}[t], scale, ox, oy)

    S, cols = 4, 6
    W, H = 96 * S + 16, 92 * S + 16
    rows = math.ceil(len(allh) / cols)
    img = Image.new("RGB", (W * cols, H * rows + 80), INK)
    small = Image.new("RGB", (W * cols, 80), INK)
    for i, (name, layers) in enumerate(allh.items()):
        big = Image.new("RGB", (96 * S, 92 * S), INK)
        head(big, layers, S, 0, 0, 2.2)
        img.paste(big, ((i % cols) * W + 8, (i // cols) * H + 8))
        tiny = big.resize((54, 52), Image.LANCZOS)
        small.paste(tiny, (i * 62 + 8, 14))
    img.paste(small, (0, H * rows))
    img.save(path)
    small.crop((0, 0, 62 * len(allh) + 16, 80)).resize(((62 * len(allh) + 16) * 2, 160), Image.NEAREST).save(path.replace(".png", "_54.png"))


if __name__ == "__main__":
    heads = build()
    print(gd(heads))
    if len(sys.argv) > 1:
        render(heads, sys.argv[1])
