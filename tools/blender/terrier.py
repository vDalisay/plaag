"""Build the terrier asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import animal
from ink_beast import animal_region, finish


def anatomy(c,profile,body,head):
    profile([(-.38,.42,.108,.13),(-.28,.42,.174,.161),(-.11,.43,.182,.17),
        (.13,.432,.153,.156),(.29,.442,.168,.182),(.39,.54,.122,.151)],'Fur',body)
    # Split saddle facets at the boundaries of two asymmetric oval markings.
    from mathutils import Vector
    def marking(vertex):
        x,y,z=Vector(c.verts[vertex])/c.scale
        return min(((x+.065)/.225)**2+((y+.20-.28*x)/.18)**2,
                   ((x-.086)/.165)**2+((y-.16+.4*x)/.135)**2)-1 if z>.42 else 2
    sides=c.faces[:50]
    del c.faces[:50],c.indices[:50]
    for corners in sides:
        fields=[marking(i) for i in corners]
        for color,sign in (('Fur',1),('Accent',-1)):
            polygon=[]
            for k,i in enumerate(corners):
                j=corners[k-1]
                a,b=fields[k-1]*sign,fields[k]*sign
                if (a<0)!=(b<0):
                    polygon.append(len(c.verts))
                    c.verts.append(tuple(Vector(c.verts[j]).lerp(Vector(c.verts[i]),a/(a-b))))
                    c.weights.append(body)
                if b>=0:
                    polygon.append(i)
            if len(polygon)>2:
                c.faces.append(tuple(polygon))
                c.indices.append(list(c.materials).index(color))
    profile([(.315,.62,.10,.117),(.42,.639,.156,.154),(.536,.621,.141,.14),
             (.60,.589,.115,.087),(.72,.582,.091,.07)],'Fur',head)
    c.rod((0,.31,.50),(0,.34,.548),.144,'Ink',body,n=12)
    c.oval((0,.462,.477),(.042,.024,.051),'Accent',body)
    for side in [-1,1]:
        # Strands rake sideways into the whisker pad, leaving a serrated outline.
        for strand in range(3):
            x=side*(.046+.027*strand)
            c.rod((x,.675,.555),(x+side*.044,.643,.49+.009*strand),
                  .025,'Accent',head,.007,n=3)
            c.rod((x,.546,.687),(x+side*.045,.567,.67-.005*strand),
                  .017,'Fur',head,.006,n=3)
    # The beard is a broad scalloped bib. Its tips turn back into the jaw.
    for side in [-1,1]:
        c.rings([(side*.060,.628,.49,.034,.054),(side*.068,.641,.529,.059,.081),
                 (side*.069,.619,.586,.064,.086)],'Accent',head,7)
        c.rings([(side*.119,.536,.658,.046,.034),(side*.106,.542,.684,.066,.042),
                 (side*.084,.516,.702,.055,.032)],'Fur',head,7)


c = animal('terrier', anatomy)
# Sweep the brush through an open hook. The original tail joints drive the bend.
from math import cos, sin, tau
from mathutils import Vector
base=len(c.verts)-32
del c.verts[base:], c.weights[base:]
del c.faces[-25:], c.indices[-25:]
path=[(0,-.33,.48),(-.034,-.418,.559),(-.044,-.513,.604),
      (-.024,-.585,.638),(.029,-.614,.667),(.091,-.599,.686),
      (.119,-.554,.682),(.102,-.517,.670),(.077,-.513,.659)]
# Tuck the curl into the original fore-to-aft footprint.
path=[(x,-.33+(y+.33)*.815,z) for x,y,z in path]
for i,p in enumerate(path):
    bone='Tail'+str(0 if i<2 else 1 if i<4 else 2)
    if i in (0,2,4):
        c.joints[bone]=(p,c.joints[bone][1])
    tangent=(Vector(path[min(i+1,8)])-Vector(path[max(0,i-1)])).normalized()
    u=tangent.cross(Vector((0,0,1))).normalized()
    v=tangent.cross(u)
    for k in range(8):
        angle=tau*k/8
        radius=.083*(1-i/8)**.78+.008
        c.verts.append(tuple((Vector(p)+radius*(u*cos(angle)+v*sin(angle)))*c.scale))
        c.weights.append(bone)
        if i:
            a=base+(i-1)*8+k
            b=base+(i-1)*8+(k+1)%8
            c.faces.append((a,b,b+8,a+8))
            c.indices.append(0)
c.faces.append(tuple(base+64+k for k in range(8)))
c.indices.append(0)
finish(c, {'Fur': 'Fur_CREAM', 'Accent': 'Fur_BROWN', 'Ink': 'Ink_INK'}, animal_region('terrier'))
