"""Build the swarm rat asset and studio previews."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import math
import struct
import zlib
from math import pi, sin, cos
from character import Character, ink_palette
from ink_beast import decorate, export, review


def swarm(c):
    # A reduced, single-surface version keeps one draw per MultiMesh pass.
    # One continuous rump, withers, neck and muzzle. Four open quads
    # in the belly become socket rims shared with the upper legs.
    sides=6
    rows=[(-.40,.212,.078,.093),(-.30,.226,.204,.169),(-.17,.235,.231,.184),
          (.13,.22,.193,.165),(.26,.231,.135,.12),(.374,.253,.151,.133),
          (.516,.222,.105,.089),(.71,.19,.022,.023)]
    c.rings([(0,y,z,w,h) for y,z,w,h in rows],'Fur','body',sides,axis='y')
    sockets=[]
    for row in [1,3]:
        for side in [0,2]:
            sockets.append((row*sides+side,1 if side==0 else -1,row))
    for face_index,sign,row in reversed(sockets):
        rim=c.faces.pop(face_index)
        c.indices.pop(face_index)
        y=(rows[row][0]+rows[row+1][0])*.5
        x=sign*(.137 if row==1 else .119)
        for height,forward,width,depth in [(.064,-.025,.037,.044),(.007,.035,.04,.075)]:
            base=len(c.verts)
            for index in rim:
                rx,ry,_=c.verts[index]
                c.verts.append((x+(width if rx>x else -width),
                                y+forward+(depth if ry>y else -depth),height))
                c.weights.append('leg')
            new=tuple(range(base,base+4))
            for i in range(4):
                j=(i+1)%4
                c.faces.append((rim[i],rim[j],new[j],new[i]))
                c.indices.append(0)
            rim=new
        c.faces.append(rim)
        c.indices.append(0)
    for s in [-1,1]:
        c.rings([(s*.12,.35,.33,.043,.036),(s*.155,.318,.41,.069,.053),
                 (s*.164,.287,.46,.035,.026)],'Fur','head',4)
    for i in range(4):
        def tail(k):
            return (.14*sin(k*.86),-.32-.25*k,.055+.09*math.exp(-k))
        c.rod(tail(i),tail(i+1),.032-.005*i,'Fur','tail',.027-.005*i,4)
    c.finish(False)
    mesh=c.obj.data
    for mat in list(mesh.materials)[1:]:
        mesh.materials.pop(index=1)
    width=len(c.verts)
    mesh.uv_layers.new(name='UVMap')
    lookup=mesh.uv_layers.new(name='VAT')
    for loop in mesh.loops:
        lookup.data[loop.index].uv=((loop.vertex_index+.5)/width,.5)
    def chunk(kind,data):
        return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data))
    pixels=bytearray()
    for frame in range(16):
        pixels.append(0)
        phase=2*pi*frame/16
        for (x,y,z),group in zip(c.verts,c.weights):
            dx=0
            flex=math.radians(8)*sin(phase)
            hinge=max(-.3,min(.40,y))
            dz=.04*(1-cos(phase)) + hinge*sin(flex)
            dy=(.22-z)*sin(flex)+hinge*(cos(flex)-1)
            if group=='leg':
                stride=sin(phase+(2.8 if y<0 else 0)+(.65 if x<0 else 0))
                reach=max(0,1-z/.18)
                dy+=.23*reach*stride
                dz=dz*(1-reach)+reach*.082*max(0,cos(phase+(2.8 if y<0 else 0)+(.65 if x<0 else 0)))
            if group=='tail':
                amount=min(1,max(0,(-y-.32)))
                dx=.15*amount*sin(phase-amount*2)
                dz*=1-amount*.82
            for v in [dx,dz,-dy]:
                pixels.extend(struct.pack('>H',round((.5+v/.56)*65535)))
    png=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',width,16,16,2,0,0,0))
    (c.out/'swarm_rat_vat.png').write_bytes(png+chunk(b'IDAT',zlib.compress(pixels))+chunk(b'IEND',b''))



c=Character('swarm_rat',1,ink_palette(Fur=(.06,.05,.04)))
swarm(c)
def region(mat,bone,p):
    island={'head':'ear','tail':'rings','leg':'plain'}.get(bone,'face' if p.y>.34 else 'coat')
    return 'Fur_BROWN',island

decorate(c,{},region)
export(c)
review(c)
