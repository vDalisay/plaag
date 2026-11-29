"""Build the lead rat asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import animal, generate
from mathutils import Vector


def anatomy(c,profile,body,head):
    trunk=[(-.40,.22,.09,.10),(-.28,.255,.218,.199),(-.05,.275,.237,.218),
           (.18,.217,.195,.163),(.33,.213,.14,.124)]
    sides=12
    first_vert,first_face=len(c.verts),len(c.faces)
    profile(trunk,'Fur',body,sides)
    # Carry the grey roots between clumps on the actual back, so the marking
    # bends with the haunch and stays legible when the tufts overlap in projection.
    grizzle=list(c.materials).index('Grizzle')
    for row,width in enumerate([.10,.64,.73,.54,.09]):
        top=first_vert+row*sides+9
        ridge=Vector(c.verts[top])
        for side in (-1,1):
            v=top+side
            c.verts[v]=tuple(ridge.lerp(Vector(c.verts[v]),width))
        if row:
            for sector in (8,9):
                c.indices[first_face+(row-1)*sides+sector]=grizzle
    # Back-swept clumps rise unevenly along the arched dorsal line.
    for i,(y,z) in enumerate([(-.255,.437),(-.164,.465),(-.062,.484),(.035,.458),(.12,.408)]):
        side=(-1)**i
        c.rings([(side*.016,y,z-.03,.072,.073),(side*.019,y-.024,z+.015,.058,.058),
                 (side*(.03+.007*i),y-.066,z+.054-.009*(i%3),.007,.008)],'Grizzle',body,5)
    profile([(.23,.23,.147,.14),(.37,.26,.164,.147),(.49,.232,.12,.101),
             (.67,.19,.045,.046),(.71,.19,.022,.022)],'Fur',head,12)


generate(animal('lead_rat',anatomy))
