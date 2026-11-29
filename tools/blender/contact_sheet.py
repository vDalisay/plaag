"""Assemble Blender renders, using the host Python and Pillow."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw, ImageFont

folder=Path(sys.argv[1])
poses=sorted(folder.glob('pose_*.png'))
cols=min(4,len(poses))
sheet=Image.new('RGB',(cols*300,66+((len(poses)+cols-1)//cols)*305),'#e5dac4')
draw=ImageDraw.Draw(sheet)
font=ImageFont.truetype('C:/Windows/Fonts/georgia.ttf',31)
small=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',19)
draw.text((16,10),folder.name.replace('_',' ').title(),font=font,fill='#34281d')
for i,p in enumerate(poses):
    x=i%cols*300
    y=66+i//cols*305
    with Image.open(p) as im:
        sheet.paste(im.convert('RGB').resize((274,274),Image.Resampling.LANCZOS),(x+13,y))
    draw.text((x+14,y+274),p.stem[5:].replace('_',' '),font=small,fill='#34281d')
sheet.save(folder/'animation_poses.jpg',quality=93)
for p in poses:
    p.unlink()


for clip in ('run','death'):
    frames=sorted(folder.glob(f'strip_{clip}_*.png'))
    if not frames:
        continue
    strip=Image.new('RGB',(6*320,382),'#e5dac4')
    caption=ImageDraw.Draw(strip)
    caption.text((12,4),folder.name.replace('_',' ').title()+'  /  '+clip,font=font,fill='#34281d')
    for col,path in enumerate(frames):
        with Image.open(path) as im:
            strip.paste(im.convert('RGB').resize((320,320),Image.Resampling.LANCZOS),(320*col,39))
        caption.text((320*col+9,360),'Frame '+str(int(path.stem.split('_')[-1])),font=small,fill='#34281d')
    strip.save(folder/(clip+'_strip.png'))
    for path in frames:
        path.unlink()
