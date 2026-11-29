"""Build the plague doctor asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import human, generate


def build():
    c=human('plague_doctor')
    for side in [-1,1]:
        x=side*.149
        start=len(c.verts)
        c.rings([(x,.202,2.137,.058,.058),(x,.295,2.137,.059,.059),
                 (x,.307,2.137,.052,.052)],'Leather','Head',12,axis='y')
        c.rings([(x,.306,2.137,.046,.046),(x,.317,2.137,.044,.044),
                 (x,.327,2.137,.027,.027)],'Ink','Head',12,axis='y')
        for i in range(start,len(c.verts)):
            vx,vy,vz=(v/c.scale for v in c.verts[i])
            vx=x+(vx-x)*1.30
            vz=2.137+(vz-2.137)*1.30
            vy-=side*.35*(vx-x)+.38*(vz-2.137)
            c.verts[i]=(vx*c.scale,vy*c.scale,vz*c.scale)
    c.rod((.47,.16,1.12),(.52,.34,.02),.032,'Leather','Grip1')
    c.oval((.47,.16,1.17),(.075,.072,.067),'Accent','Grip1')
    censer=c.joint('Censer',(-.47,.17,1.06),'Grip-1')
    tip=c.joint('ChainTip',(-.47,.17,.88),censer)
    c.rod((-.47,.17,1.06),(-.47,.17,.88),.009,'Brass',censer,n=5)
    c.rod((-.47,.17,.88),(-.47,.17,.71),.009,'Brass',tip,n=5)
    from math import cos, sin, tau
    cx,cy=-.47,.17
    # Openwork lantern bowl. Skip alternating panels in the pierced band.
    start=len(c.faces)
    c.rings([(cx,cy,z,r,r) for z,r in [(.45,.046),(.49,.105),(.53,.129),
             (.60,.117),(.621,.13),(.64,.128),(.695,.047),(.712,.024)]],'Brass',tip,16)
    for i in reversed(range(1,16,2)):
        del c.faces[start+32+i]
        del c.indices[start+32+i]
    for i in range(3):
        t=tau*i/3
        c.rod((cx,cy,.724),(cx+.116*cos(t),cy+.116*sin(t),.633),.008,'Ink',tip,n=4)
    return c


generate(build())
