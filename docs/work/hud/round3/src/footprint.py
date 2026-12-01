"""How much of the world the HUD hides.

Counts the pixels of a render that differ from the bare game frame
(../frame_nohud.png, flipped for the stress render), as a share of the
1920x1080 frame. A pixel counts when any channel differs by more than 8.

usage: python footprint.py [dir_with_pngs]     exits 1 above 16%
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
LIMIT = 16.0


def share(render, frame):
    a = np.asarray(Image.open(render).convert('RGB'), dtype=int)
    b = np.asarray(frame.convert('RGB'), dtype=int)
    return 100 * (np.abs(a - b).max(axis=-1) > 8).mean()


def main():
    d = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT
    frame = Image.open(ROOT.parent / 'frame_nohud.png')
    n = share(d / 'design.png', frame)
    s = share(d / 'design_stress.png', frame.transpose(Image.Transpose.FLIP_TOP_BOTTOM))
    print(f'HUD footprint: normal {n:.1f}%  stress {s:.1f}%  (limit {LIMIT}%)')
    sys.exit(1 if max(n, s) > LIMIT else 0)


if __name__ == '__main__':
    main()
