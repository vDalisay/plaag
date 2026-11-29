"""Build the rat catcher asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from character import human, generate
from math import sin, cos, pi


def build():
    c=human('rat_catcher')
    body='Spine'
    # Three uneven dents in soft leather; only the crown is blocked off-axis.
    start=len(c.verts)
    c.rings([(0,-.026,2.19,.48,.405),(0,-.026,2.216,.477,.403),
             (0,-.024,2.278,.251,.228),(0,-.025,2.39,.226,.192),
             (0,-.04,2.48,.159,.135)],'Leather','Head',18)
    for i in range(start,len(c.verts)):
        x,y,z=[v/c.scale for v in c.verts[i]]
        ring,sector=divmod(i-start,16)
        t=2*pi*sector/16
        if ring<2:
            z+=.045*sin(2*t+.4)-.052*(.5+.5*cos(t-.6))**5+.015*sin(3*t)
        else:
            dent=.12*max(0,cos(3*t+.7))**6
            x*=1-dent
            tilt=pi/18
            x,z=x*cos(tilt)+(z-2.25)*sin(tilt),2.25-x*sin(tilt)+(z-2.25)*cos(tilt)
            y*=1-.62*dent
            z-=.022*max(0,cos(3*t+.7))
        c.verts[i]=(x*c.scale,y*c.scale,z*c.scale)
    cage=c.joint('Cage',(0,-.6,1.45),body)
    for side in [-1,1]:
        c.rod((side*.24,.208,1.77),(side*.19,.275,1.29),.032,'Leather',body,n=4)
    for z in [1.19,1.80]:
        for y in [-.39,-.80]:
            c.rod((-.34,y,z),(.34,y,z),.043,'Leather',cage)
        for x in [-.34,.34]:
            c.rod((x,-.39,z),(x,-.8,z),.04,'Leather',cage)
    for x in [-.32,-.16,0,.16,.32]:
        for y in [-.4,-.79]:
            c.rod((x,y,1.19),(x,y,1.8),.021,'Brass',cage,n=4)
    for x in [-.18,0,.18]:
        c.oval((x,-.58,1.32),(.09,.16,.10),'Ink',cage,6)
        c.rod((x,-.49,1.32),(x+.026,-.405,1.30),.055,'Ink',cage,.014,n=4)
        c.rod((x,-.69,1.29),(x+.064,-.762,1.22),.013,'Leather',cage,.007,n=3)
    # Short counterweight below the grip; staff leans 25 degrees away from the coat.
    grip=(.47,.17,1.055)
    staff=c.joint('Staff',grip,'Grip1')
    def shaft(h):
        return (grip[0]+.423*h,grip[1]+.05*h,grip[2]+.905*h)
    c.rod(shaft(-.22),shaft(1.83),.044,'Leather',staff,.032)
    x,y,z=shaft(1.83)
    def cord(i):
        t=2*pi*i/14
        return (x+.085*(1-cos(t)),y+.151*sin(t),z+.33*(1-cos(t))/2-.043*sin(t)**2)
    for i in range(14):
        c.rod(cord(i),cord(i+1),.014,'Accent',staff,n=5)
    return c


generate(build())
