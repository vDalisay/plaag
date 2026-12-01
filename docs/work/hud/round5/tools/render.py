"""Render design_N.html in Chrome: design_N.png and design_N_stress.png.

usage: python render.py N [out_dir]   (default out_dir: the round4 folder)
Uses a private Chrome profile in round4/src/_chrome_N and deletes it after.
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'


def main():
    n = sys.argv[1]
    out = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT
    out.mkdir(parents=True, exist_ok=True)
    profile = ROOT / 'src' / f'_chrome_{n}'
    base = ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
            '--window-size=1920,1080', f'--user-data-dir={profile}']
    url = (ROOT / f'design_{n}.html').as_uri()
    try:
        for frag, name in (('', f'design_{n}.png'), ('#stress', f'design_{n}_stress.png')):
            subprocess.run([CHROME, *base, f'--screenshot={out / name}', url + frag],
                           check=True, capture_output=True, timeout=120)
    finally:
        shutil.rmtree(profile, ignore_errors=True)
    print('rendered ->', out)


if __name__ == '__main__':
    main()
