"""Contrast and size check for design_N.html on its two renders.

Boxes are read from the page: every element tagged data-box (name),
data-group (num, redtext, redmark, gauge) and optionally data-cap (cap
height, px). A probe copy of the page with a small script that writes each
tagged element's screen rectangle into the DOM is loaded with --dump-dom.

For each box, on design_N.png and design_N_stress.png:
  ground(p) = 80th percentile of luminance in the 9x9 window around p
              (the stroke's immediate ground, its rim included);
  ratio(p)  = WCAG (ground + .05) / (L(p) + .05);
  marked    = pixels with ratio > 1.5 (red groups: reddish pixels only);
  core      = darkest 40% of the marked pixels;
  reported  = median ratio over the core.

Targets (round 5 brief): numerals 7, red text 4.5, red marks 3, gauges and
drawings 4.5. Numerals and red text: cap height at least 17 px when data-cap
is given.

usage: python contrast.py N [dir_with_pngs]     exits 1 on any failure
"""
import json
import re
import shutil
import subprocess
import sys
from html import unescape
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'

TARGET = {'num': 7, 'redtext': 4.5, 'redmark': 3, 'gauge': 4.5}
FLOOR = {'num': 17, 'redtext': 17}
SCRIPT = '''<script>addEventListener('load',()=>{const r=[];for(const e of document.querySelectorAll('[data-box]')){
const b=e.getBoundingClientRect();r.push({name:e.dataset.box,group:e.dataset.group,cap:+(e.dataset.cap||0),
box:[b.left,b.top,b.right,b.bottom].map(Math.round)})}
const p=document.createElement('pre');p.id='boxes';p.textContent=JSON.stringify(r);document.body.append(p)})</script>'''


def read_boxes(n):
    profile = ROOT / 'src' / f'_chrome_check_{n}'
    probe = ROOT / f'_probe_{n}.html'
    html = (ROOT / f'design_{n}.html').read_text(encoding='utf-8')
    probe.write_text(html.replace('</body>', SCRIPT + '</body>'), encoding='utf-8')
    try:
        dom = subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--window-size=1920,1080',
                              '--force-device-scale-factor=1', f'--user-data-dir={profile}',
                              '--virtual-time-budget=3000', '--dump-dom', probe.as_uri()],
                             check=True, capture_output=True, text=True, encoding='utf-8',
                             timeout=120).stdout
    finally:
        shutil.rmtree(profile, ignore_errors=True)
        probe.unlink(missing_ok=True)
    return json.loads(unescape(re.search(r'<pre id="boxes">(.*?)</pre>', dom, re.S).group(1)))


def luminance(rgb):
    c = rgb / 255
    lin = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
    return lin @ [.2126, .7152, .0722]


def measure(rgb, box, red):
    pad = 4
    l, t, r, b = box
    l, t = max(l - pad, 0), max(t - pad, 0)
    r, b = min(r + pad, rgb.shape[1]), min(b + pad, rgb.shape[0])
    crop = rgb[t:b, l:r]
    if crop.size == 0:
        return 0.0
    L = luminance(crop)
    win = np.lib.stride_tricks.sliding_window_view(np.pad(L, 4, mode='edge'), (9, 9))
    ground = np.percentile(win.reshape(*L.shape, 81), 80, axis=-1)
    ratio = (ground + .05) / (L + .05)
    mask = ratio > 1.5
    if red:
        R, G, B = crop[..., 0], crop[..., 1], crop[..., 2]
        mask &= (R > 110) & (R - G > 55) & (R - B > 55)
    if mask.sum() < 4:
        return 0.0
    core = mask & (L <= np.quantile(L[mask], .4))
    return float(np.median(ratio[core]))


def main():
    n = sys.argv[1]
    d = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT
    boxes = read_boxes(n)
    frames = [np.asarray(Image.open(d / name).convert('RGB'), dtype=float)
              for name in (f'design_{n}.png', f'design_{n}_stress.png')]
    failed = []
    print(f'{"Box":30} {"group":8} {"cap":>5} {"normal":>7} {"stress":>7} {"target":>6}')
    for item in boxes:
        grp = item['group']
        target = TARGET.get(grp)
        if target is None:
            failed.append(f'{item["name"]}: unknown group {grp}')
            continue
        a, s = (measure(f, item['box'], grp.startswith('red')) for f in frames)
        bad = min(a, s) < target
        if bad:
            failed.append(f'{item["name"]}: {min(a, s):.2f} < {target}')
        if item['cap'] and item['cap'] < FLOOR.get(grp, 0):
            failed.append(f'{item["name"]}: cap {item["cap"]} < {FLOOR[grp]} px')
        cap = f'{item["cap"]:.1f}' if item['cap'] else ''
        print(f'{item["name"][:30]:30} {grp:8} {cap:>5} {a:7.2f} {s:7.2f} {target:6}{"  FAIL" if bad else ""}')
    if failed:
        print('\nFAILED:\n  ' + '\n  '.join(failed))
    else:
        print('\nAll targets met.')
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
