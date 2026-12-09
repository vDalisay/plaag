"""Trace the head and shoulders of the user's Plague Doctor
(docs/reference/woodcut/plague_doctor_by_the_user.webp) into his HUD head
(scripts/modes/endless/bosses/portraits.gd HEADS["doctor"]) and his boss-bar stamp
(scripts/ui/woodcut.gd STAMPS["doctor"]), which is the same head at 0.42 (ADR 0010).

    python trace_head.py        # rewrites both entries in place
"""
import os, re
import numpy as np
import cv2
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, *[".."] * 7))
SRC = os.path.join(ROOT, "docs", "reference", "woodcut", "plague_doctor_by_the_user.webp")
HEADS = os.path.join(ROOT, "scripts", "modes", "endless", "bosses", "portraits.gd")
STAMPS = os.path.join(ROOT, "scripts", "ui", "woodcut.gd")

CROP = (470, 0, 1190, 690)      # the hat, the beak, the glove and the shoulders
K = 96.0 / (CROP[2] - CROP[0])  # drawing pixels to the head's units (box -48..48, -46..46)


def head(p):
    return ((p[0] - CROP[0]) * K - 48.0, (p[1] - CROP[1]) * K - 46.0)


def stamp(p):
    # The stamps are the heads at 0.42 in their own 40 x 36 box.
    return ((p[0] + 48.0) * 0.42, (p[1] + 43.0) * 0.42)


def loops(mask, eps, least):
    found, tree = cv2.findContours(mask.astype(np.uint8), cv2.RETR_TREE, cv2.CHAIN_APPROX_NONE)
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


def layers():
    a = np.asarray(Image.open(SRC).convert("RGBA")).astype(int)
    a = a[CROP[1]:CROP[3], CROP[0]:CROP[2]]
    opaque = a[..., 3] >= 128
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    teal = opaque & (g - r > 40) & (b - r > 30)
    bone = opaque & (r + g + b > 420) & ~teal
    # The silhouette, its holes, then the bone by depth (bone, the black inside it...), then the eye.
    sil = loops(opaque, 2.0, 400)
    bon = loops(bone, 1.6, 60)
    eye = loops(teal, 1.2, 20)
    out = [("k", [c for d, c in sil if d == 0])]
    for depth in range(6):
        rings = [c for d, c in bon if d == depth]
        if rings:
            out.append(("b" if depth % 2 == 0 else "i", rings))
    out.append(("e", [c for d, c in eye if d == 0]))
    return out


def main():
    ls = layers()
    rows = ",\n\t\t".join('["%s", "%s"]' % (k, d_of(r, lambda p: p)) for k, r in ls if r)
    entry = '"doctor": [\n\t\t%s],\n' % rows
    src = open(HEADS, encoding="utf-8").read()
    src2, n = re.subn(r'"doctor": \[\n.*?\]\],\n', lambda m: entry, src, count=1, flags=re.S)
    assert n == 1
    open(HEADS, "w", encoding="utf-8", newline="\n").write(src2)
    ink = {"k": ("INK", 1.9), "b": ("BONE", 0.0), "i": ("INK", 0.0), "e": ("ENEMY", 0.0)}
    rows = ",\n\t\t".join('["%s", %s, %.1f]' % (d_of(r, stamp), ink[k][0], ink[k][1]) for k, r in ls if r)
    entry = '"doctor": [Vector2(40, 36), [\n\t\t%s]],\n' % rows
    src = open(STAMPS, encoding="utf-8").read()
    src2, n = re.subn(r'"doctor": \[Vector2\(40, 36\), \[\n.*?\]\]\],\n', lambda m: entry, src, count=1, flags=re.S)
    assert n == 1
    open(STAMPS, "w", encoding="utf-8", newline="\n").write(src2)
    print("layers", [(k, len(r)) for k, r in ls], "head bytes", len(rows))


if __name__ == "__main__":
    main()
