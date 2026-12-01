"""How much of the world the HUD hides, for design N.

Share of 1920x1080 pixels where any channel differs from the bare frame
(../frame_nohud.png, flipped for the stress render) by more than 8.

usage: python footprint.py N [dir_with_pngs]     exits 1 above 2.5%
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
LIMIT = 2.5


def share(render, frame):
    a = np.asarray(Image.open(render).convert('RGB'), dtype=int)
    b = np.asarray(frame.convert('RGB'), dtype=int)
    return 100 * (np.abs(a - b).max(axis=-1) > 8).mean()


def main():
    n = sys.argv[1]
    d = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT
    frame = Image.open(ROOT.parent / 'frame_nohud.png')
    a = share(d / f'design_{n}.png', frame)
    s = share(d / f'design_{n}_stress.png', frame.transpose(Image.Transpose.FLIP_TOP_BOTTOM))
    print(f'design {n} footprint: normal {a:.1f}%  stress {s:.1f}%  (limit {LIMIT}%)')
    sys.exit(1 if max(a, s) > LIMIT else 0)


if __name__ == '__main__':
    main()
