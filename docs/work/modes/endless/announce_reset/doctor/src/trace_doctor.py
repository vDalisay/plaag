"""Trace the user's Plague Doctor (docs/reference/woodcut/plague_doctor_by_the_user.webp)
into the Cutter's path data: scripts/modes/endless/announce/doctor_print.gd.

Each colour of the drawing becomes loops, painted in order: the black silhouette, then
the bone cuts and the black inside them by depth, then the teal. The flask is traced on
its own so it can leave his hand; the eye too, so it can burn alone in the dark.

    python trace_doctor.py
"""
import os, sys
import numpy as np
import cv2
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, *[".."] * 7))
SRC = os.path.join(ROOT, "docs", "reference", "woodcut", "plague_doctor_by_the_user.webp")
OUT = os.path.join(ROOT, "scripts", "modes", "endless", "announce", "doctor_print.gd")

INK, WHITE, FOE = 0, 1, 2
SCALE = 0.64            # page units to a pixel of the drawing
MIDDLE_X = 936.0        # the drawing's middle, at x = 0 on the page
GROUND = 812.0          # the hem's foot in the drawing ...
GROUND_Y = 604.0        # ... sits here on the page

FLASK_C, FLASK_R = (1387, 696), 79
NECK = (1356, 606, 1418, 632)
EYE_BOX = (745, 115, 800, 150)


def page(p):
    return ((p[0] - MIDDLE_X) * SCALE, (p[1] - GROUND) * SCALE)


def loops(mask, mode=cv2.RETR_TREE, eps=0.75, least=12.0):
    """Every outline of the mask with its depth, outermost first."""
    found, tree = cv2.findContours(mask.astype(np.uint8), mode, cv2.CHAIN_APPROX_NONE)
    if tree is None:
        return []
    tree = tree[0]
    out = []
    for i, c in enumerate(found):
        if cv2.contourArea(c) < least:
            continue
        d, j = 0, tree[i][3]
        while j >= 0:
            d += 1
            j = tree[j][3]
        c = cv2.approxPolyDP(c, eps, True)[:, 0, :]
        if len(c) < 3:
            continue
        out.append((d, c))
    return out


def d_of(rings, at):
    s = []
    for r in rings:
        pts = [page(p) for p in r]
        s.append("M" + " ".join("%.1f %.1f" % (x - at[0], y - at[1]) for x, y in pts) + "Z")
    return "".join(s)


def layer(opaque, bone, teal, at, hole_ink=INK):
    """Paint order for one piece: [[ink, d], ...] with every piece relative to `at`."""
    out = []
    sil = loops(opaque, cv2.RETR_CCOMP)
    out.append([INK, d_of([c for d, c in sil if d == 0], at)])
    holes = [c for d, c in sil if d == 1]
    b = loops(bone)
    for depth in range(0, 8):
        rings = [c for d, c in b if d == depth]
        if rings:
            out.append([WHITE if depth % 2 == 0 else INK, d_of(rings, at)])
    t = loops(teal)
    for depth in range(0, 6):
        rings = [c for d, c in t if d == depth]
        if rings:
            out.append([FOE if depth % 2 == 0 else hole_ink, d_of(rings, at)])
    return out, d_of(holes, at), d_of([c for d, c in sil if d == 0], at)


def gd(name, paint):
    rows = ",\n\t".join('[%d, "%s"]' % (ink, d) for ink, d in paint if d)
    return "const %s := [\n\t%s,\n]\n" % (name, rows)


def main():
    a = np.asarray(Image.open(SRC).convert("RGBA")).astype(int)
    h, w = a.shape[:2]
    opaque = a[..., 3] >= 128
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    teal = opaque & (g - r > 40) & (b - r > 30)
    bone = opaque & (r + g + b > 420) & ~teal

    yy, xx = np.mgrid[0:h, 0:w]
    flask = ((xx - FLASK_C[0]) ** 2 + (yy - FLASK_C[1]) ** 2 <= FLASK_R ** 2)
    flask |= (xx >= NECK[0]) & (xx <= NECK[2]) & (yy >= NECK[1]) & (yy <= NECK[3])
    flask &= opaque
    # Behind the flask the cape goes on: below the line from its shoulder to its hem.
    behind = flask & (yy - 600 > (xx - 1300) * 0.72)
    body_op = (opaque & ~flask) | behind
    body_bone = bone & ~flask
    body_teal = teal & ~flask
    eye = teal & (xx >= EYE_BOX[0]) & (xx <= EYE_BOX[2]) & (yy >= EYE_BOX[1]) & (yy <= EYE_BOX[3])

    ground = (0.0, 0.0)
    fc = page(FLASK_C)
    ex, ey = np.nonzero(eye.T)
    eye_c = page((ex.mean(), ey.mean()))
    body, holes, sil = layer(body_op, body_bone, body_teal, ground)
    fl, _, _ = layer(flask, bone & flask, teal & flask, fc)
    ey_paint = [[FOE, d_of([c for d, c in loops(eye) if d == 0], eye_c)]]
    n = sum(s.count(" ") for _, s in body + fl) // 2
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("## The Plague Doctor as the user drew him (docs/reference/woodcut/plague_doctor_by_the_user.webp),\n")
        f.write("## traced into loops by docs/work/modes/endless/announce_reset/doctor/src/trace_doctor.py.\n")
        f.write("## Generated: change the drawing or the tracer, never this file. Units are the page's;\n")
        f.write("## BODY is about the hem's foot, FLASK about the flask's middle, EYE about the eye.\n\n")
        f.write("const FOOT := Vector2(0.0, %.1f)\n" % GROUND_Y)
        f.write("const FLASK_AT := Vector2(%.1f, %.1f)\n" % fc)
        f.write("const EYE_AT := Vector2(%.1f, %.1f)\n" % eye_c)
        f.write("const TOP := %.1f\n" % (page((0, np.nonzero(opaque.any(1))[0].min()))[1]))
        f.write("const WIDE := Vector2(%.1f, %.1f)\n\n" % (page((np.nonzero(opaque.any(0))[0].min(), 0))[0], page((np.nonzero(opaque.any(0))[0].max(), 0))[0]))
        f.write('const SILHOUETTE := "%s"\n' % sil)
        f.write('const HOLES := "%s"\n\n' % holes)
        f.write(gd("BODY", body) + "\n" + gd("FLASK", fl) + "\n" + gd("EYE", ey_paint))
    print("wrote", OUT, "points", n, "bytes", os.path.getsize(OUT), "holes", holes.count("M"), "flask at", fc, "eye at", eye_c)


if __name__ == "__main__":
    main()
