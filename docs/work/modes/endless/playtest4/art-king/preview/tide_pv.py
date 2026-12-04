import sys
from gd import *
import gd
from PIL import Image
import os, tempfile
ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../../../../../../..'))
HERE=tempfile.gettempdir()
SRC=ROOT+'/scripts/modes/endless/tide_meshes.gd'
src=open(SRC,encoding='utf-8').read()
# lambdas with three args
src=src.replace('var on := func(x: float, y: float, z: float) -> Vector3: return','var on := lambda x, y, z:').replace('on.call(','on(')
open(HERE+'/tide_tmp.gd','w',encoding='utf-8').write(src)
ns=gd.load(HERE+'/tide_tmp.gd')
D=ns['DRAWINGS']; K=.62
def draw(page,d,yaw,scale,at=(0,0),lean=.60,wide=1.0,ex=1.15):
    bl=ns['cut'](d)
    R=Basis(V(0,1,0),math.radians(yaw)); B=Basis(R.x*(scale*wide),V(0,1,-K)*(scale*ex),R.z*scale)
    xf=Transform3D(B,V(at[0],0,at[1]))
    for b,rim,w in zip(bl,(BONE,BONE,INK),(.05,.045,.035)):
        page.block(b,rim,w,xf=xf,scale=scale)
    return sum(len(b.points) for b in bl)//3
mode=sys.argv[1]
tiles=[]
if mode=='views':
    d=int(sys.argv[2]) if len(sys.argv)>2 else 5
    for yaw in (0,45,90,135,180,225,270,315):
        p=Page(640,480,15); n=draw(p,d,yaw,3.2); tiles.append(p.finish())
    print(n); W=3
    tiles.append(tiles[0])
elif mode=='frames':
    yaw=float(sys.argv[2])
    for d in range(len(D)):
        p=Page(560,400,14); draw(p,d,yaw,3.2); tiles.append(p.finish())
    W=4
else:
    for view in (13,34,55,70):
        p=Page(800,540,view*540/1080); draw(p,5,60,3.2 if view<60 else 4.5,wide=1.0); tiles.append(p.finish())
    W=2
w,h=tiles[0].size
sh=Image.new('RGB',(w*W,h*((len(tiles)+W-1)//W)))
for i,t in enumerate(tiles): sh.paste(t,(i%W*w,i//W*h))
sh.save(os.path.join(HERE,'pv_tide_%s.png'%mode))




