"""Trace the head and shoulders of the Fumigator's portrait
(docs/reference/woodcut/fumigator_portrait.webp) into his HUD head
(scripts/modes/endless/bosses/portraits.gd HEADS["fumigator"]) and his boss-bar stamp
(scripts/ui/woodcut.gd STAMPS["fumigator"]), which is the same head at 0.42 (ADR 0010).
The silhouette and the sorting of the bone are trace_fumigator.py's.

    python trace_head.py [preview.png]      # rewrites both entries in place
"""
import os, re, sys
import numpy as np
import cv2
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import trace_fumigator as tf

ROOT = tf.ROOT
HEADS = os.path.join(ROOT, "scripts", "modes", "endless", "bosses", "portraits.gd")
STAMPS = os.path.join(ROOT, "scripts", "ui", "woodcut.gd")

CROP = (340, 0, 1230, 853)  # the hood, the lens and snout, the hose, the tank's top, the shoulder
K = 96.0 / (CROP[2] - CROP[0])  # drawing pixels to the head's units (box -48..48, -46..46)


def head(p):
    return ((p[0] - CROP[0]) * K - 48.0, (p[1] - CROP[1]) * K - 46.0)


def stamp(p):
    # The stamps are the heads at 0.42 in their own 40 x 36 box.
    return ((p[0] + 48.0) * 0.42, (p[1] + 43.0) * 0.42)


def loops(mask, eps, least, mode=cv2.RETR_TREE):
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
        if len(c) >= 3:
            out.append((d, [(p[0] + CROP[0], p[1] + CROP[1]) for p in c]))
    return out


def d_of(rings, f):
    s = []
    for r in rings:
        pts = [f(head(p)) for p in r]
        s.append("M" + " ".join("%.1f %.1f" % p for p in pts) + "Z")
    return "".join(s)


def masks():
    """The silhouette, the bone and the lens of the whole drawing, sorted as the page's."""
    a = np.asarray(Image.open(tf.SRC).convert("RGB")).astype(int)
    h, w = a.shape[:2]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    lum = (r + g + b) / 3.0
    teal = (g - r > 40) & (b - r > 30) & (lum < 200)
    bone = (lum > 128) & ~teal
    n, lab = cv2.connectedComponents(bone.astype(np.uint8), connectivity=8)
    yy, xx = np.mgrid[0:h, 0:w]
    box = tf.SMOKE_BOX
    smoke_box = (xx >= box[0]) & (xx <= box[2]) & (yy >= box[1]) & (yy <= box[3])
    hand_poly = tf.poly_mask(bone.shape, tf.HAND_POLY)
    smoke = np.zeros_like(bone)
    for i in range(1, n):
        part = lab == i
        size = part.sum()
        if (part & smoke_box).sum() / max(size, 1) > 0.98 and not (part & hand_poly).any():
            smoke |= part
        elif (part & hand_poly).any() and (part & smoke_box & ~hand_poly).sum() > 0.2 * size:
            smoke |= part & ~hand_poly
    fig = bone & ~smoke
    sil = tf.fill(fig | teal, tf.CLOSE)
    # The fingers and the handle are cut off by the head's box: left out, they read as chips.
    fig &= ~hand_poly & ~tf.poly_mask(bone.shape, tf.POT_POLY)
    return sil, fig, teal


def layers():
    sil, bone, teal = masks()
    c = lambda m: m[CROP[1]:CROP[3], CROP[0]:CROP[2]]
    sil, bone, teal = c(sil), c(bone), c(teal)
    # The silhouette, the bone by depth (bone, the black inside it...), then the lens.
    out = [("k", [r for d, r in loops(sil, 2.0, 400, cv2.RETR_EXTERNAL)])]
    bon = loops(bone, 1.6, 60)
    for depth in range(6):
        rings = [r for d, r in bon if d == depth]
        if rings:
            out.append(("b" if depth % 2 == 0 else "i", rings))
    out.append(("e", [r for d, r in loops(teal, 1.2, 20) if d == 0]))
    return out


def preview(ls, path):
    """The head at 4x on the card's black, and the stamp at 1x and 3x, drawn roughly."""
    def paint(size, f, stroke, scale):
        im = np.zeros((int(size[1] * scale), int(size[0] * scale), 3), np.uint8)
        im[:] = (11, 14, 20)
        cols = {"k": (11, 14, 20), "b": (244, 230, 195), "i": (11, 14, 20), "e": (42, 167, 154)}
        for k, rings in ls:
            polys = [np.array([[(x * scale) for x in f(head(p))] for p in r], np.int32) for r in rings]
            if k == "k" and stroke:
                cv2.polylines(im, polys, True, cols["b"], max(1, int(stroke * scale)), cv2.LINE_AA)
            cv2.fillPoly(im, polys, cols[k], cv2.LINE_AA)
        return Image.fromarray(im)
    big = paint((96, 92), lambda p: (p[0] + 48, p[1] + 46), 2.2, 4)
    st1 = paint((40, 36), stamp, 1.9, 8).resize((40, 36), Image.LANCZOS)
    st3 = st1.resize((120, 108), Image.NEAREST)
    st3b = paint((40, 36), stamp, 1.9, 3)
    out = Image.new("RGB", (big.width + 260, big.height), (60, 60, 60))
    out.paste(big, (0, 0))
    out.paste(st1, (big.width + 20, 20))
    out.paste(st3, (big.width + 20, 80))
    out.paste(st3b, (big.width + 20, 210))
    out.save(path)


def main():
    ls = layers()
    rows = ",\n\t\t".join('["%s", "%s"]' % (k, d_of(r, lambda p: p)) for k, r in ls if r)
    entry = '"fumigator": [\n\t\t%s],\n' % rows
    src = open(HEADS, encoding="utf-8").read()
    src2, n = re.subn(r'"fumigator": \[\n.*?\]\],\n', lambda m: entry, src, count=1, flags=re.S)
    assert n == 1
    open(HEADS, "w", encoding="utf-8", newline="\n").write(src2)
    ink = {"k": ("INK", 1.9), "b": ("BONE", 0.0), "i": ("INK", 0.0), "e": ("ENEMY", 0.0)}
    rows = ",\n\t\t".join('["%s", %s, %.1f]' % (d_of(r, stamp), ink[k][0], ink[k][1]) for k, r in ls if r)
    entry = '"fumigator": [Vector2(40, 36), [\n\t\t%s]],\n' % rows
    src = open(STAMPS, encoding="utf-8").read()
    src2, n = re.subn(r'"fumigator": \[Vector2\(40, 36\), \[\n.*?\]\]\],\n', lambda m: entry, src, count=1, flags=re.S)
    assert n == 1
    open(STAMPS, "w", encoding="utf-8", newline="\n").write(src2)
    print("layers", [(k, len(r)) for k, r in ls], "stamp bytes", len(rows))
    if len(sys.argv) > 1:
        preview(ls, sys.argv[1])


if __name__ == "__main__":
    main()
