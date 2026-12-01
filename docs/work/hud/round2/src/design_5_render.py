"""Build design_5.html, render it in Chrome (normal and #stress), and record
the screen boxes of every element tagged data-box for design_5_contrast.py.

usage: python design_5_render.py [out_dir]   (default: the round2 folder)
"""
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

src = Path(__file__).resolve().parent
root = src.parent
chrome = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
profile = Path(tempfile.gettempdir()) / 'hudchk' / 'design_5_chrome'
out = Path(sys.argv[1]) if len(sys.argv) > 1 else root

subprocess.run([sys.executable, str(src / 'design_5_plate.py')], check=True)
html = root / 'design_5.html'
base = ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
        '--window-size=1920,1080', f'--user-data-dir={profile}']
for frag, name in (('', 'design_5.png'), ('#stress', 'design_5_stress.png')):
    subprocess.run([chrome, *base, f'--screenshot={out / name}', html.as_uri() + frag],
                   check=True, capture_output=True)

# Measure: a throwaway copy with a script that writes each tagged box out.
probe = Path(tempfile.gettempdir()) / 'hudchk' / 'design_5_probe.html'
script = '''<script>addEventListener('load',()=>{const r=[];for(const e of document.querySelectorAll('[data-box]')){
const b=e.getBoundingClientRect();r.push([e.dataset.box,[b.left,b.top,b.right,b.bottom].map(Math.round),
+e.dataset.target,!!e.dataset.rev])}const p=document.createElement('pre');p.id='boxes';p.textContent=JSON.stringify(r);
document.body.append(p)})</script>'''
probe.write_text(html.read_text(encoding='utf-8').replace('</body>', script + '</body>'), encoding='utf-8')
dom = subprocess.run([chrome, *base, '--virtual-time-budget=2000', '--dump-dom', probe.as_uri()],
                     check=True, capture_output=True, text=True, encoding='utf-8').stdout
boxes = json.loads(re.search(r'<pre id="boxes">(.*?)</pre>', dom, re.S).group(1).replace('&amp;', '&'))
(src / 'design_5_boxes.json').write_text(json.dumps(boxes, indent=0), encoding='utf-8')
print(len(boxes), 'boxes ->', out)
