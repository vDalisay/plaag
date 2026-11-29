"""Build the peasant woman asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import human, generate


def build():
    c=human('peasant_woman')
    head='Head'
    # Bias-cut veil: the same edge runs from above the brow down the sides
    # and across the back, where it falls below the shoulder blades.
    from math import sin, cos, pi
    start=len(c.verts)
    sides=24
    c.rings([(0,0,2,.234,.211),(0,0,2.27,.237,.220),(0,0,2.39,.198,.187),
             (0,-.012,2.43,.14,.13),(0,-.012,2.465,.086,.080),(0,-.012,2.48,.029,.027)],'Accent',head,sides)
    del c.faces[-2]
    del c.indices[-2]
    for ring in range(2):
        for i in range(sides):
            theta=2*pi*i/sides
            forward=sin(theta)
            drape=((1-forward)/2)**.78
            x,y,z=[v/c.scale for v in c.verts[start+ring*sides+i]]
            if ring==0:
                x*=1+.11*drape
                y-=.052*drape
                z=2.224-.69*drape+.017*cos(5*theta)*drape
            else:
                x*=1+.045*drape
                y-=.025*drape
                z-=.22*drape
            c.verts[start+ring*sides+i]=(x*c.scale,y*c.scale,z*c.scale)
    for side in [-1,1]:
        c.oval((side*.213,.113,2.112),(.019,.015,.02),'Brass',head,6)
    c.rings([(0,.025,1.864,.139,.138),(0,.038,1.906,.184,.165),
             (0,.049,1.946,.182,.161)],'Accent',head,14,warp=.012)
    return c


generate(build())
