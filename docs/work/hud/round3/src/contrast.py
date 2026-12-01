"""Contrast and size check for design.html on its two renders.

Boxes are read from the page itself: every element tagged data-box (name),
data-group (target group), data-cap (cap height, px) and data-live. A probe
copy of design.html, with a small script that writes each tagged element's
screen rectangle into the DOM, is loaded in headless Chrome with --dump-dom.

For each box, on design.png and design_stress.png:
  ground(p) = 80th percentile of luminance in the 9x9 window around p, the
              stroke's immediate ground (leaf paper, or the world where a
              mark meets an edge); a single bright speck cannot lift it;
  ratio(p)  = WCAG (ground + .05) / (L(p) + .05);
  marked    = pixels with ratio > 1.5 (for red groups, also reddish pixels
              only, so neighbouring black ink cannot stand in for the red);
  core      = the darkest 40% of the marked pixels (the body of the stroke,
              not its antialiased fringe);
  reported  = median ratio over the core.

Targets (round 3 brief): live values 9, labels, names and quiet words 7,
red text 4.5, red marks 3, gauges and drawings 4.5, minor marks (struck old
values, Fig. captions) 4.5. Cap heights: live values, names and red text at
least 17 px; small-caps labels, quiet words and red key numerals at least
14 px; live values
at least 15% taller than any label.

usage: python contrast.py [dir_with_pngs]     exits 1 on any failure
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

SRC = Path(__file__).resolve().parent
ROOT = SRC.parent
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
TEMP = Path('C:/Users/Home/AppData/Local/Temp')
PROFILE = TEMP / 'hud_r3_scribe_check'
PROBE = TEMP / 'hud_r3_scribe_probe.html'

TARGET = {'live': 9, 'name': 7, 'label': 7, 'dim': 7, 'minor': 4.5,
          'redtext': 4.5, 'redmark': 3, 'gauge': 4.5}
GROUP_NAME = {'live': 'Live values (ink)', 'redtext': 'Red text (incl. red live values)',
              'name': 'Names', 'label': 'Labels', 'dim': 'Quiet words', 'minor': 'Minor marks',
              'redmark': 'Red marks', 'gauge': 'Gauges and drawings'}
FLOOR = {'live': 17, 'name': 17, 'redtext': 17, 'label': 14, 'dim': 14}
SCRIPT = '''<script>addEventListener('load',()=>{const r=[];for(const e of document.querySelectorAll('[data-box]')){
const b=e.getBoundingClientRect();r.push({name:e.dataset.box,group:e.dataset.group,cap:+(e.dataset.cap||0),
live:!!e.dataset.live,box:[b.left,b.top,b.right,b.bottom].map(Math.round)})}
const p=document.createElement('pre');p.id='boxes';p.textContent=JSON.stringify(r);document.body.append(p)})</script>'''


def read_boxes():
    html = (ROOT / 'design.html').read_text(encoding='utf-8')
    PROBE.write_text(html.replace('</body>', SCRIPT + '</body>'), encoding='utf-8')
    try:
        dom = subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--window-size=1920,1080',
                              '--force-device-scale-factor=1', f'--user-data-dir={PROFILE}',
                              '--virtual-time-budget=3000', '--dump-dom', PROBE.as_uri()],
                             check=True, capture_output=True, text=True, encoding='utf-8').stdout
    finally:
        shutil.rmtree(PROFILE, ignore_errors=True)
        PROBE.unlink(missing_ok=True)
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
    d = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT
    boxes = read_boxes()
    frames = [np.asarray(Image.open(d / n).convert('RGB'), dtype=float)
              for n in ('design.png', 'design_stress.png')]
    failed = []
    rows = []
    print(f'{"Box":34} {"group":8} {"cap":>5} {"normal":>7} {"stress":>7} {"target":>6}')
    for item in boxes:
        grp, red = item['group'], item['group'].startswith('red')
        target = TARGET[grp]
        n, s = (measure(f, item['box'], red) for f in frames)
        bad = min(n, s) < target
        if bad:
            failed.append(f'{item["name"]}: {min(n, s):.2f} < {target}')
        rows.append((grp, item['name'], n, s))
        cap = f'{item["cap"]:.1f}' if item['cap'] else ''
        print(f'{item["name"][:34]:34} {grp:8} {cap:>5} {n:7.2f} {s:7.2f} {target:6}{"  FAIL" if bad else ""}')
    # Size rules.
    label_caps = [i['cap'] for i in boxes if i['group'] in ('label', 'dim') and i['cap']]
    for i in boxes:
        floor = FLOOR.get(i['group'], 0) if i['live'] or i['group'] != 'redtext' else 14
        if i['cap'] and i['cap'] < floor:
            failed.append(f'{i["name"]}: cap height {i["cap"]} < {floor} px')
        if i['live'] and i['cap'] < 1.15 * max(label_caps):
            failed.append(f'{i["name"]}: live value cap {i["cap"]} not clearly above labels ({max(label_caps)})')
    print('\nLowest ratio per group            normal  stress  target')
    for grp in ('live', 'redtext', 'name', 'label', 'dim', 'redmark', 'gauge', 'minor'):
        sel = [r for r in rows if r[0] == grp]
        if not sel:
            continue
        ln = min(sel, key=lambda r: r[2])
        ls = min(sel, key=lambda r: r[3])
        print(f'{GROUP_NAME[grp]:32} {ln[2]:7.2f} {ls[3]:7.2f} {TARGET[grp]:7}   ({ln[1]} / {ls[1]})')
    print(f'\nLabel cap max {max(label_caps):.1f} px; smallest live cap '
          f'{min(i["cap"] for i in boxes if i["live"]):.1f} px')
    if failed:
        print('\nFAILED:\n  ' + '\n  '.join(failed))
    else:
        print('\nAll targets met.')
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
