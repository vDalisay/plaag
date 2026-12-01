"""Draw three curled wisps in a horizontal billboard atlas."""
from pathlib import Path
from math import sin, pi
from PIL import Image, ImageDraw

atlas = Image.new("RGBA", (768,256))
draw = ImageDraw.Draw(atlas)
for i in range(3):
    # A pointed tail turns into a cloud lobe, then folds back into an open curl.
    curves = [
        ((86,239),(107,213),(69,186),(97,158)),
        ((97,158),(114,136),(172,141),(174,102)),
        ((174,102),(178,65),(130,48),(112,80)),
        ((112,80),(101,101),(125,110),(134,94)),
    ]
    points = []
    for segment in curves:
        for j in range(24):
            t = j / 23
            weights = ((1-t)**3,3*t*(1-t)**2,3*t*t*(1-t),t**3)
            x,y = (sum(w*p[k] for w,p in zip(weights,segment)) for k in (0,1))
            x += (i-1) * 20 * sin(pi*y/160)
            points.append((256*i+x, y))
    for outline,color in [(7,"#463527"),(0,"#efe3c8")]:
        for j,(a,b) in enumerate(zip(points,points[1:])):
            t=j/(len(points)-1)
            width = max(1,round((1+outline+22*sin(pi*t)**1.4)))
            draw.line([a,b],fill=color,width=width)
            if 0.05 < t < .94:
                x,y=b
                r=width*.5
                draw.ellipse((x-r,y-r,x+r,y+r),fill=color)
atlas.resize((384,128), Image.Resampling.LANCZOS).save(Path(__file__).resolve().parents[1] / "Assets/ink/textures/smoke_wisps.png")
