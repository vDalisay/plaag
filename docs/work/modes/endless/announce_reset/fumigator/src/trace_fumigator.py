"""Trace the Fumigator's portrait (docs/reference/woodcut/fumigator_portrait.webp, from the
exterminator redesign pack of 2026-12-11) into the Cutter's path data:
scripts/modes/endless/announce/fumigator_print.gd.

The drawing is bone cut out of black on a black ground, so his silhouette is what the
ground cannot reach: everything inside his outer bone line. It is cut into the parts the
page moves: the body (hood, mask, hose, tank, coat), the hand, the pot, its lid, the lens,
and the smoke, each curl apart so the wind can take it.

    python trace_fumigator.py [preview.png]
"""
import os, sys
import numpy as np
import cv2
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, *[".."] * 7))
SRC = os.path.join(ROOT, "docs", "reference", "woodcut", "fumigator_portrait.webp")
OUT = os.path.join(ROOT, "scripts", "modes", "endless", "announce", "fumigator_print.gd")

INK, WHITE, FOE = 0, 1, 2
SCALE = 0.48            # page units to a pixel of the drawing
MIDDLE_X = 661.0        # the drawing's middle, at x = 0 on the page
GROUND = 1149.0         # the top of the bust's base line in the drawing ...
GROUND_Y = 740.0        # ... sits here on the page: under its foot, so he runs off it

# Drawn by hand over the drawing (its pixels): the fingers, apart from the smoke that
# rises behind them; the pot, its handle and lugs, apart from the sleeve and the coat.
HAND_POLY = [(205, 690), (258, 652), (300, 640), (345, 622), (432, 650), (444, 760), (424, 818), (330, 824), (212, 802)]
POT_POLY = [(150, 1147), (165, 990), (186, 952), (190, 905), (205, 860), (228, 800), (255, 780), (290, 788), (300, 822),
            (350, 822), (412, 800), (420, 760), (424, 688), (452, 688), (500, 722), (548, 770), (590, 830), (625, 940), (642, 1147)]
LID_BOX = (240, 805, 545, 925)          # the lid and its knob
SMOKE_BOX = (0, 90, 450, 680)           # where the smoke curls rise beside his face
# The arched vents in the pot's belly (their bone outlines; the black inside two of them) and the clamp where the
# hose meets the tank: both printed in the enemy's ink since 2026-12-11, the gas showing.
VENT_BOX = (250, 995, 560, 1085)
CLAMP_BOX = (1040, 450, 1150, 540)
# Where each part turns: the wrist, the grip on the handle, the lid's knob.
WRIST = (215, 690)
GRIP = (335, 790)
KNOB = (392, 850)
# Where the smoke rises from: behind his knuckles, off the pot.
SOURCE = (335, 655)
# His outline is a run of separate cuts, not one closed line: the silhouette closes
# over gaps narrower than this (pixels).
CLOSE = 71


def page(p, at=(0.0, 0.0)):
    return ((p[0] - MIDDLE_X) * SCALE - at[0], (p[1] - GROUND) * SCALE - at[1])


def poly_mask(shape, pts):
    m = np.zeros(shape, np.uint8)
    cv2.fillPoly(m, [np.array(pts, np.int32)], 1)
    return m.astype(bool)


def fill(mask, close=0):
    """The mask with every hole the ground cannot reach filled."""
    m = mask.astype(np.uint8)
    if close:
        # Padded, so that the closing does not run out to the drawing's edge.
        m = cv2.copyMakeBorder(m, close, close, close, close, cv2.BORDER_CONSTANT, value=0)
        m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (close, close)))
        m = m[close:-close, close:-close]
    h, w = m.shape
    pad = np.zeros((h + 2, w + 2), np.uint8)
    pad[1:-1, 1:-1] = m
    ground = pad.copy()
    flood = np.zeros((h + 4, w + 4), np.uint8)
    cv2.floodFill(ground, flood, (0, 0), 2)
    return (ground[1:-1, 1:-1] != 2) | mask


def loops(mask, mode=cv2.RETR_TREE, eps=0.8, least=12.0):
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
        s.append("M" + " ".join("%.1f %.1f" % page(p, at) for p in r) + "Z")
    return "".join(s)


def layer(sil, bone, teal, at, close=0):
    """Paint order for one part: [[ink, d], ...], every point relative to `at`."""
    out = []
    s = loops(fill(sil, close), cv2.RETR_EXTERNAL)
    out.append([INK, d_of([c for _, c in s], at)])
    b = loops(bone)
    for depth in range(0, 8):
        rings = [c for d, c in b if d == depth]
        if rings:
            out.append([WHITE if depth % 2 == 0 else INK, d_of(rings, at)])
    t = loops(teal)
    for depth in range(0, 6):
        rings = [c for d, c in t if d == depth]
        if rings:
            out.append([FOE if depth % 2 == 0 else INK, d_of(rings, at)])
    return out, d_of([c for _, c in s], at)


def gd(name, paint):
    rows = ",\n\t".join('[%d, "%s"]' % (ink, d) for ink, d in paint if d)
    return "const %s := [\n\t%s,\n]\n" % (name, rows)


def main():
    a = np.asarray(Image.open(SRC).convert("RGB")).astype(int)
    h, w = a.shape[:2]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    lum = (r + g + b) / 3.0
    teal = (g - r > 40) & (b - r > 30) & (lum < 200)
    bone = (lum > 128) & ~teal

    n, lab = cv2.connectedComponents(bone.astype(np.uint8), connectivity=8)
    hand_poly = poly_mask(bone.shape, HAND_POLY)
    pot_poly = poly_mask(bone.shape, POT_POLY)
    yy, xx = np.mgrid[0:h, 0:w]
    in_box = lambda box: (xx >= box[0]) & (xx <= box[2]) & (yy >= box[1]) & (yy <= box[3])
    smoke_box = in_box(SMOKE_BOX)

    # Sort the bone shapes: smoke is what lies wholly in the smoke's corner, and the
    # part of the stroke that runs on into his knuckles outside the fingers.
    smoke = np.zeros_like(bone)
    hand = np.zeros_like(bone)
    pot = np.zeros_like(bone)
    for i in range(1, n):
        part = lab == i
        size = part.sum()
        if size < 8:
            continue
        frac_smoke = (part & smoke_box).sum() / size
        frac_hand = (part & hand_poly).sum() / size
        frac_pot = (part & pot_poly).sum() / size
        if frac_smoke > 0.98 and not (part & hand_poly).any():
            smoke |= part
        elif frac_hand > 0.05 and (part & smoke_box & ~hand_poly).sum() > 0.2 * size:
            # The smoke's long stroke runs into the knuckles: split it at the fingers.
            hand |= part & hand_poly
            smoke |= part & ~hand_poly
        elif frac_hand > 0.9:
            hand |= part
        elif frac_pot > 0.98:
            pot |= part
        elif frac_pot > 0.02 and size > 50000:
            # The base: sleeve, coat and pot in one line. The pot's share goes with it.
            pot |= part & pot_poly
    lid = pot & in_box(LID_BOX)
    lid_n, lid_lab = cv2.connectedComponents(lid.astype(np.uint8))
    # Only the lid's own shape (the largest in its box), not the handle passing by.
    sizes = [(lid_lab == i).sum() for i in range(1, lid_n)]
    lid = lid_lab == (1 + int(np.argmax(sizes)))
    pot &= ~lid
    body = bone & ~smoke & ~hand & ~pot & ~lid

    # The clamp on the tank: its own bone shape, printed green over the body.
    clamp = np.zeros_like(bone)
    for i in range(1, n):
        part = lab == i
        if part.sum() > 500 and (part & in_box(CLAMP_BOX)).sum() > 0.9 * part.sum():
            clamp |= part
    body &= ~clamp
    # The vents: what is black inside each arch of bone, the arch's hull less its bone.
    vents = []
    vn, vlab = cv2.connectedComponents((pot & in_box(VENT_BOX)).astype(np.uint8), connectivity=8)
    for i in range(1, vn):
        arch = vlab == i
        if arch.sum() < 600:
            continue
        hull = cv2.convexHull(np.argwhere(arch)[:, ::-1].astype(np.int32))
        inside = np.zeros(bone.shape, np.uint8)
        cv2.fillPoly(inside, [hull], 1)
        inside = cv2.erode(inside, np.ones((3, 3), np.uint8)).astype(bool) & ~bone
        found, _ = cv2.findContours(inside.astype(np.uint8), cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
        c = max(found, key=cv2.contourArea)
        if cv2.contourArea(c) < 250:
            continue                # the right one is solid bone, a sliver of black at most
        c = cv2.approxPolyDP(c, 1.2, True)[:, 0, :]
        vents.append(c)
    vents.sort(key=lambda c: c[:, 0].mean())

    # His silhouette: inside his outer cuts, closed over the gaps between them.
    whole = body | hand | pot | lid | teal
    sil = fill(whole, CLOSE)

    ground = page((MIDDLE_X, GROUND))
    wrist = page(WRIST)
    grip = page(GRIP)
    knob = page(KNOB)
    ty, tx = np.nonzero(teal)
    lens = page((tx.mean(), ty.mean()))
    lens_r = np.sqrt(teal.sum() / np.pi) * SCALE

    body_paint, sil_d = layer(sil, body, teal & False, ground)
    hand_paint, _ = layer(fill(hand, 9), hand, teal & False, wrist)
    pot_paint, _ = layer(fill(pot, 9), pot, teal & False, grip)
    lid_paint, _ = layer(fill(lid, 5), lid, teal & False, knob)
    lens_paint = [[FOE, d_of([c for d, c in loops(teal) if d == 0], lens)]]

    # The smoke, curl by curl: each a list of points and its root, the point of it
    # nearest where the smoke rises from.
    curls = []
    sn, slab = cv2.connectedComponents(smoke.astype(np.uint8), connectivity=8)
    for i in range(1, sn):
        part = slab == i
        if part.sum() < 200:
            continue
        for d, c in loops(part, cv2.RETR_EXTERNAL, eps=0.9):
            pts = [page(p) for p in c]
            src = page(SOURCE)
            root = min(pts, key=lambda p: (p[0] - src[0]) ** 2 + (p[1] - src[1]) ** 2)
            curls.append((root, pts))
    curls.sort(key=lambda c: c[0][1])

    n_pts = sum(s.count(" ") for _, s in body_paint + hand_paint + pot_paint + lid_paint) // 2
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write("## The Fumigator as the redesign pack drew him (docs/reference/woodcut/fumigator_portrait.webp),\n")
        f.write("## traced into loops by docs/work/modes/endless/announce_reset/fumigator/src/trace_fumigator.py.\n")
        f.write("## Generated: change the drawing or the tracer, never this file. Units are the page's.\n")
        f.write("## BODY is about the middle of the bust's base line, HAND about the wrist, POT about\n")
        f.write("## the grip on its handle, LID about its knob, LENS about its middle; each of those\n")
        f.write("## places is given from the base line. SMOKE is curls of [root, [x, y, x, y...]], the root\n")
        f.write("## the point of each nearest SOURCE, where the smoke rises off the pot; all from the base line.\n\n")
        f.write("const FOOT := Vector2(0.0, %.1f)\n" % GROUND_Y)
        f.write("const WRIST := Vector2(%.1f, %.1f)\n" % wrist)
        f.write("const GRIP := Vector2(%.1f, %.1f)\n" % grip)
        f.write("const KNOB := Vector2(%.1f, %.1f)\n" % knob)
        f.write("const LENS_AT := Vector2(%.1f, %.1f)\n" % lens)
        f.write("const SOURCE := Vector2(%.1f, %.1f)\n" % page(SOURCE))
        f.write("const LENS_R := %.1f\n" % lens_r)
        py, px = np.nonzero(fill(pot | lid, 9))
        f.write("const POT_MID := Vector2(%.1f, %.1f)\n" % page((px.mean(), py.mean()), grip))
        top = page((0, np.nonzero(sil.any(1))[0].min()))[1]
        f.write("const TOP := %.1f\n" % top)
        xs = np.nonzero(sil.any(0))[0]
        f.write("const WIDE := Vector2(%.1f, %.1f)\n\n" % (page((xs.min(), 0))[0], page((xs.max(), 0))[0]))
        f.write('const SILHOUETTE := "%s"\n\n' % sil_d)
        f.write(gd("BODY", body_paint) + "\n" + gd("HAND", hand_paint) + "\n" + gd("POT", pot_paint) + "\n")
        f.write(gd("LID", lid_paint) + "\n" + gd("LENS", lens_paint) + "\n")
        clamp_paint = [[FOE, d_of([c for d, c in loops(clamp) if d == 0], ground)],
                       [INK, d_of([c for d, c in loops(clamp) if d == 1], ground)]]
        f.write("## The clamp where the hose meets the tank, about the base line.\n")
        f.write(gd("CLAMP", clamp_paint) + "\n")
        f.write("## The black inside each vent of the pot, left to right, about the grip: [x, y, x, y...].\n")
        rows = []
        for c in vents:
            rows.append("[%s]" % ", ".join("%.1f, %.1f" % page(p, grip) for p in c))
        f.write("const VENTS := [\n\t%s,\n]\n\n" % ",\n\t".join(rows))
        # The fist's black: the hull of his fingers, a little inside their outer cuts, so
        # the smoke rising behind his hand does not show between them.
        hy, hx = np.nonzero(hand)
        hull = cv2.convexHull(np.stack([hx, hy], 1).astype(np.int32))[:, 0, :].astype(np.float64)
        mid = hull.mean(0)
        hull = mid + (hull - mid) * (1.0 - 6.0 / np.linalg.norm(hull - mid, axis=1, keepdims=True))
        f.write("## The black of his fist, under its cuts, about the wrist: [x, y, x, y...].\n")
        f.write("const FIST := [%s]\n\n" % ", ".join("%.1f, %.1f" % page(p, wrist) for p in hull))
        rows = []
        for root, pts in curls:
            nums = ", ".join("%.1f, %.1f" % p for p in pts)
            rows.append("[Vector2(%.1f, %.1f), [%s]]" % (root[0], root[1], nums))
        f.write("const SMOKE := [\n\t%s,\n]\n" % ",\n\t".join(rows))
    print("wrote", OUT, "points", n_pts, "bytes", os.path.getsize(OUT), "curls", len(curls),
          "lens", lens, "r", round(lens_r, 1), "top", top)

    if len(sys.argv) > 1:
        # The parts in false colour over the drawing, to check the sorting.
        view = (a * 0.35).astype(np.uint8)
        view[sil & ~bone & ~teal] = (40, 40, 70)
        for m, c in [(body, (230, 230, 230)), (hand, (240, 180, 60)), (pot, (90, 200, 250)), (lid, (250, 90, 200)), (smoke, (120, 250, 120)), (teal, (40, 170, 150)), (clamp, (255, 60, 60))]:
            view[m] = c
        for c in vents:
            cv2.fillPoly(view, [c.astype(np.int32)], (60, 250, 200))
        for p in [WRIST, GRIP, KNOB]:
            cv2.circle(view, p, 7, (255, 0, 0), -1)
        Image.fromarray(view).save(sys.argv[1])


if __name__ == "__main__":
    main()
