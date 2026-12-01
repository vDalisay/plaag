"""Build design.html and render it in Chrome: design.png and design_stress.png.

usage: python render.py [out_dir]   (default: the round3 folder)
The Chrome profile lives in the user's temp folder and is removed afterwards.
"""
import shutil
import subprocess
import sys
from pathlib import Path

SRC = Path(__file__).resolve().parent
ROOT = SRC.parent
CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
PROFILE = Path('C:/Users/Home/AppData/Local/Temp/hud_r3_scribe')
BASE = ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
        '--window-size=1920,1080', f'--user-data-dir={PROFILE}']


def main():
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(SRC / 'build.py')], check=True)
    url = (ROOT / 'design.html').as_uri()
    try:
        for frag, name in (('', 'design.png'), ('#stress', 'design_stress.png')):
            subprocess.run([CHROME, *BASE, f'--screenshot={out / name}', url + frag],
                           check=True, capture_output=True)
    finally:
        shutil.rmtree(PROFILE, ignore_errors=True)
    print('rendered ->', out)


if __name__ == '__main__':
    main()
