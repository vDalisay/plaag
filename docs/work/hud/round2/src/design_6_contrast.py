"""Audit design_6.png and design_6_stress.png against the CONTRAST.md targets.

Boxes come from src/design_6_boxes.json, written by design_6_draw.py from the
same coordinates it draws with, in native 1920 x 1080 pixels. For each box:
find pixels that match the authored pigment, keep those on a stroke edge,
sample the immediate surround in a 2-4 px annulus (CONTRAST.md allows a
halo from a hairline up to 3 px) (light side, 80th
percentile; dark side for the light gilt M), and report the 10th-percentile
WCAG ratio. Also checks that live values out-rank every label and that
essential capitals are at least 15 px cap-to-baseline.

Usage: python design_6_contrast.py [normal.png stress.png]
"""
import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageColor

ROOT = Path(__file__).resolve().parents[1]
BOXES = json.loads((ROOT / 'src' / 'design_6_boxes.json').read_text(encoding='utf-8'))
LIGHT = '#ffe9ba'


def luminance(rgb):
    rgb = rgb / 255
    return np.where(rgb <= .04045, rgb / 12.92, ((rgb + .055) / 1.055) ** 2.4) @ [.2126, .7152, .0722]


def measure(frame, rect, pigment):
    l, t, r, b = rect
    pixels = frame[t:b, l:r]
    rgb = np.array(ImageColor.getrgb(pigment))
    y, x = np.where(np.max(abs(pixels - rgb), axis=2) <= 7)
    if not len(x):
        raise ValueError(f'No rendered pigment {pigment} in {rect}')
    H, W = frame.shape[:2]

    def at(yy, xx):
        # Clamp to the frame: marks on the screen edge must not wrap to the far side.
        return frame[np.clip(yy, 0, H - 1), np.clip(xx, 0, W - 1)]

    edge = np.zeros(len(x), dtype=bool)
    for dy, dx in [(-2, 0), (2, 0), (0, -2), (0, 2)]:
        edge |= np.max(abs(at(y + t + dy, x + l + dx) - rgb), axis=1) > 80
    if edge.sum() >= 4:
        y, x = y[edge], x[edge]
    offsets = [(a, c) for a in range(-5, 6) for c in range(-5, 6) if 4 <= a * a + c * c <= 16]
    samples = np.stack([at(y + t + a, x + l + c) for a, c in offsets])
    light = pigment == LIGHT
    bg = np.percentile(luminance(samples), 20 if light else 80, axis=0)
    fg = luminance(pixels[y, x])
    ratios = (np.maximum(bg, fg) + .05) / (np.minimum(bg, fg) + .05)
    return float(np.median(fg)), float(np.median(bg)), float(np.percentile(ratios, 10))


def main(paths):
    frames = [np.asarray(Image.open(p).convert('RGB'), dtype=np.int16) for p in paths]
    passed = True
    rows = []
    print(f"{'Box':34} | {'normal ink/surround/ratio':26} | {'stress ink/surround/ratio':26} | target | cap")
    for box in BOXES:
        res = [measure(f, box['rect'], box['pigment']) for f in frames]
        ok = all(r[2] >= box['target'] for r in res)
        cap = box.get('cap')
        if cap is not None and cap < 15 and box['target'] >= 4.5:
            ok = False
        passed &= ok
        rows.append((box, res))
        print(f"{box['name'][:34]:34} | " + ' | '.join(f'{a:.3f} / {b:.3f} / {c:5.2f}     ' for a, b, c in res)
              + f" | {box['target']:>4} | {cap if cap is not None else '-'}{'' if ok else '  FAIL'}")
    for i, label in enumerate(['normal', 'stress']):
        live = min(r[i][2] for b, r in rows if b['live'])
        text = max(r[i][2] for b, r in rows if not b['live'] and b['target'] >= 4.5 and b['pigment'] != LIGHT)
        rank = live > text
        passed &= rank
        print(f'{label}: lowest live value {live:.2f}, highest label {text:.2f} -> live values {"out-rank" if rank else "DO NOT out-rank"} labels')
    groups = {}
    for b, r in rows:
        key = ('Live values' if b['live'] else 'Border divisions' if b['name'].startswith('Border') else
               'Gauges' if b['target'] == 3 else 'Labels and names')
        for i in range(2):
            groups.setdefault((key, i), []).append((r[i][2], b['name']))
    print('\nLowest ratio per group')
    for key in ['Labels and names', 'Live values', 'Gauges', 'Border divisions']:
        n, s = min(groups[(key, 0)]), min(groups[(key, 1)])
        print(f'{key:18} normal {n[0]:5.2f} ({n[1]}) | stress {s[0]:5.2f} ({s[1]})')
    print('PASS' if passed else 'FAIL')
    return 0 if passed else 1


if __name__ == '__main__':
    args = sys.argv[1:] or [ROOT / 'design_6.png', ROOT / 'design_6_stress.png']
    raise SystemExit(main(args))
