"""Build the cat asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import animal
from ink_beast import animal_region, finish


def anatomy(c,profile,body,head):
    profile([(-.48,.43,.10,.13),(-.33,.46,.202,.218),(-.13,.45,.221,.20),
        (.12,.42,.142,.158),(.31,.47,.18,.216),(.42,.59,.148,.185),(.51,.68,.132,.12)],'Fur',body)
    profile([(.40,.71,.12,.13),(.52,.72,.20,.175),(.64,.70,.183,.15),
        (.72,.69,.101,.092),(.78,.686,.057,.049)],'Fur',head)


c = animal('cat', anatomy)
# Flare the triangular pinnae away from the crown, preserving overall width.
for i,(point,bone) in enumerate(zip(c.verts,c.weights)):
    x,y,z=(q/c.scale for q in point)
    if bone=='Head' and .375<y<.56 and z>.86:
        flare=(z-.86)*.45
        c.verts[i]=((x+(flare if x>0 else -flare))*c.scale,(y-.04*flare/.05)*c.scale,z*c.scale)
# Find each pinna's root ring and colour its forward-facing inner facets.
for side in (-1,1):
    root_x=(side*.114+.105)*c.scale
    ring=next(i for i,(x,y,z) in enumerate(c.verts)
              if abs(x-root_x)<1e-6 and abs(y-.476*c.scale)<1e-6 and abs(z-.789*c.scale)<1e-6)
    for i,face in enumerate(c.faces):
        if all(ring<=j<ring+21 for j in face) and len(face)==4:
            if (face[0]-ring)%7 in (0,1,2):
                c.indices[i]=list(c.materials).index('Skin')
finish(c, {'Fur': 'Fur_BROWN_DARK', 'Skin': 'Skin_BROWN_LIGHT', 'Accent': 'Skin_BROWN_LIGHT', 'Ink': 'Ink_INK'}, animal_region('cat'))
