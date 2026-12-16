"""The Flagellants' scourge (Perk "rib", 2026-12-16), in the picker's kit. Its line in
picker_cuts.gd was cut as export.py cuts every motif (the ground's rim, then knife()),
and put in by hand: export.py does not list this module, and regenerating the whole
file today no longer matches it (wyrm_egg and caffa_dead were also put in by hand).
    python scourge.py <sheet.png> [px]   the emblem beside the old one and the Flail"""
from kit import *

MOTIFS = {}


def motif(f):
    MOTIFS[f.__name__] = f
    return f


def _thong(pts, w0, w1, knots):
    """One knotted thong: a tapering strap with knots tied along it, lit along its
    upper left edge by one thin cut broken at each knot."""
    line = LineString(spline(pts, False))
    strap = taper(pts, w0, w1, 14)
    lumps, glints = [], []
    for i, s in enumerate(knots):
        p = line.interpolate(s, normalized=True)
        q = line.interpolate(min(s + 0.02, 1.0), normalized=True)
        a = np.degrees(np.arctan2(q.y - p.y, q.x - p.x))
        r = (w0 + (w1 - w0) * s) * 0.5 + 2.2 - 0.3 * i
        lumps.append(ell(p.x, p.y, r * 1.3, r, a))
        glints.append(gouge((p.x - r * 0.75, p.y - r * 0.15), (p.x - r * 0.05, p.y - r * 0.75), 1.1, -0.3))
    lit = []
    for a, b in zip([0.03] + [k + 0.07 for k in knots], knots + [0.92]):
        if b - a < 0.10:
            continue
        p0 = line.interpolate(a, normalized=True)
        p1 = line.interpolate(b - 0.05, normalized=True)
        w = (w0 + (w1 - w0) * (a + b) * 0.5)
        dx, dy = p1.x - p0.x, p1.y - p0.y
        n = (dx * dx + dy * dy) ** 0.5 or 1.0
        # Toward the light (up and left) by a third of the strap's width.
        nx, ny = dy / n, -dx / n
        if nx + ny > 0:
            nx, ny = -nx, -ny
        o = w * 0.20
        lit.append(gouge((p0.x + nx * o, p0.y + ny * o), (p1.x + nx * o, p1.y + ny * o), max(0.9, w * 0.24), 0.2))
    return U(strap, *lumps), U(*glints, *lit)


@motif
def scourge():
    """A scourge raised over a bowed back: the haft up at the right, its three knotted
    thongs flung down and left in a fan, each landing (red where it lands)."""
    reseed(901)
    # The haft, a short club of wood, its butt knobbed, bound where the thongs go in.
    haft = taper([(90, 12), (84, 19), (77, 28), (72, 36)], 9.6, 11.4, 12)
    knob = ell(91.5, 10.5, 6.6, 5.4, -40)
    bind = U(*[taper([(76 - i * 2.8 - 3.4, 30 + i * 2.8 - 3.0), (76 - i * 2.8 + 3.4, 30 + i * 2.8 + 3.0)], 2.6, 2.6, 4) for i in range(3)])
    head = ell(69.5, 39.5, 6.8, 5.8, -40)
    grain = G((86, 11.5, 77.5, 22.5, 1.7, 0.5), (82, 15.5, 77, 20.5, 1.0, -0.2), (89.5, 6.6, 94, 6.2, 1.2, 0.2), (75, 32.5, 70.5, 35.5, 1.2, 0.2), (84.5, 20.5, 81, 24.5, 0.8, 0.3),
                  (80, 22.5, 76.5, 27.2, 0.9, 0.2), (88.2, 14.6, 85.4, 18.2, 0.7, -0.1), (66, 41.5, 63.5, 43.6, 0.9, 0.1))
    t1 = _thong([(68, 41), (60, 52), (50, 64), (42, 76), (36, 86)], 6.4, 2.8, [0.26, 0.55, 0.80])
    t2 = _thong([(71, 42), (66, 56), (61, 70), (57, 82), (55, 93)], 6.8, 3.0, [0.20, 0.46, 0.68, 0.88])
    t3 = _thong([(66, 39), (55, 48), (41, 60), (29, 74), (21, 90)], 6.0, 2.6, [0.33, 0.62, 0.85])
    # Each thong frays into two short strands where it lands.
    frays = U(taper([(36, 85), (31.5, 91)], 1.6, 0.3), taper([(36, 85), (38.5, 92)], 1.4, 0.3),
              taper([(55, 92), (51, 97.5)], 1.6, 0.3), taper([(55, 92), (58.5, 97)], 1.4, 0.3),
              taper([(21, 89), (16, 94)], 1.5, 0.3), taper([(21, 89), (23.5, 96)], 1.3, 0.3))
    # The swing: two hair-thin strokes of air outside the fan.
    air = U(taper([(84, 46), (80, 62), (72, 76)], 1.4, 0.1), taper([(44, 30), (30, 38), (18, 52)], 1.3, 0.1))
    ink = U(haft, knob, bind, head, t1[0], t2[0], t3[0], frays, air)
    bone = U(grain, t1[1], t2[1], t3[1], ell(67.5, 37, 1.5, 1.0, -40))
    # Where they land: a weal in our red under each, small.
    red = U(ell(35, 90.5, 2.6, 1.2, 25), ell(56, 96.5, 2.4, 1.1, -10), ell(19.5, 94, 2.2, 1.0, 35))
    return [('k', ink), ('b', bone), ('r', red)]

if __name__ == '__main__':
    import sys
    from PIL import Image
    import importlib
    import preview
    import rats, things
    # The emblem as it is composed (picker_emblems.gd): [motif, x, y, scale, rot, flip].
    want = [["rat_bow", 50, 66, 0.70, 0, False], ["scourge", 48, 38, 0.78, 0, False]]
    old = [["ribs", 50, 50, 0.86, 0, False], ["heart", 50, 54, 0.24, 0, False]]
    lash = [["flail", 46, 52, 0.98, 0, False]]
    src = dict(MOTIFS)
    src.update(rats.MOTIFS)
    src.update(things.MOTIFS)

    def compose(es):
        out = []
        for e in es:
            k = e[3]
            ls = src[e[0]]()
            # Each motif's own bone rim, as export.py gives it (picker_emblems.gd "g").
            ls = [('b', rim([(0, unary_union([g for _, g in ls]).buffer(-.95).buffer(.95))], 1.7).simplify(.3))] + [(r, knife(g, .12, .16)) for r, g in ls]
            for role, g in ls:
                g = M(g, -k if e[5] else k, k, e[4], e[1] - 50, e[2] - 50)
                out.append((role, g))
        return out
    items = [("rib now", compose(old)), ("lash (Flail)", compose(lash)), ("Flagellants", compose(want)), ("scourge alone", src["scourge"]())]
    preview.sheet(items, 4, int(sys.argv[2]) if len(sys.argv) > 2 else 260, sys.argv[1], box=(0, 0, 100, 100), rimw=1.7)
