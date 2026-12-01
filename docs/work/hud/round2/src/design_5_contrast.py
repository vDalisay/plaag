"""Contrast check for design 5 on the normal and the stress render.

Boxes come from design_5_boxes.json, written by design_5_render.py from the
live DOM (screen rectangles of every element tagged data-box, with its target
ratio and ink polarity). For each box, on both renders: every pixel is paired
with the brightest pixel within 3 px (the darkest, for reverse/light ink),
which is the glyph's immediate ground: halo, label paper or world. The report
is the median WCAG ratio over the quarter of marked pixels with the strongest
separation (the stroke cores), excluding blank ground and antialias fringe.

usage: python design_5_contrast.py [dir_with_pngs]
"""
import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image

SRC = Path(__file__).resolve().parent
ROOT = SRC.parent


def luminance(image):
    rgb = np.asarray(image.convert('RGB'), dtype=float) / 255
    linear = np.where(rgb <= .04045, rgb / 12.92, ((rgb + .055) / 1.055)**2.4)
    return linear @ [.2126, .7152, .0722]


def measure(frame, bounds, reverse):
    l, t, r, b = bounds
    values = luminance(frame.crop((l - 3, t - 3, r + 3, b + 3)))
    windows = np.lib.stride_tricks.sliding_window_view(values, (7, 7))
    surround = (windows.min if reverse else windows.max)(axis=(-1, -2))
    stroke = values[3:-3, 3:-3]
    ratios = (np.maximum(stroke, surround) + .05) / (np.minimum(stroke, surround) + .05)
    marked = ratios[ratios > 1.15]
    if not marked.size:
        return (0., 0., 1.)
    core = ratios >= np.quantile(marked, .75)
    return tuple(np.median(a[core]) for a in (stroke, surround, ratios))


if __name__ == '__main__':
    d = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT
    boxes = json.loads((SRC / 'design_5_boxes.json').read_text(encoding='utf-8'))
    frames = [Image.open(d / n) for n in ('design_5.png', 'design_5_stress.png')]
    print(f'{"Box":34} | normal ratio | stress ratio | target')
    failed = False
    for name, bounds, target, reverse in boxes:
        scores = [measure(f, bounds, reverse) for f in frames]
        bad = any(s[2] < target for s in scores)
        failed |= bad
        print(f'{name:34} | {scores[0][2]:12.2f} | {scores[1][2]:12.2f} | {target:4}{"  FAIL" if bad else ""}')
    raise SystemExit(int(failed))
