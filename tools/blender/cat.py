"""Build the cat asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import animal, generate


def anatomy(c,profile,body,head):
    start=len(c.verts)
    profile([(-.48,.43,.10,.13),(-.33,.46,.202,.218),(-.13,.45,.221,.20),
        (.12,.40,.162,.15),(.31,.47,.18,.216),(.42,.59,.196,.215),(.51,.68,.161,.148)],'Fur',body)
    # Thin tabby saddles lie on the actual back facets and taper toward each flank.
    # The stored Fur and Ink slots can still be tinted independently in Godot.
    from mathutils import Vector
    ink=list(c.materials).index('Ink')
    for row,fraction in [(1,.35),(2,.29),(2,.65),(3,.38)]:
        base=len(c.verts)
        for k in range(5,11):
            index=k%10
            a=Vector(c.verts[start+row*10+index])
            b=Vector(c.verts[start+(row+1)*10+index])
            width=.04+.082*(1-abs(k-7.5)/2.5)
            offset=.14 if k>=8 else 0
            for f in [fraction-width+offset,fraction+width+offset]:
                v=a.lerp(b,f)
                v.x*=1.024
                v.z+=.003*c.scale
                c.verts.append(tuple(v))
                c.weights.append(body)
            if k>5 and k!=8:
                i=base+(k-5)*2
                c.faces.append((i-2,i,i+1,i-1))
                c.indices.append(ink)
    profile([(.40,.71,.12,.13),(.52,.72,.20,.175),(.64,.70,.183,.15),
        (.72,.69,.101,.092),(.78,.686,.057,.049)],'Fur',head)


generate(animal('cat',anatomy))
