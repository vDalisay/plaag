import sys, os, tempfile
from gd import *
from PIL import Image
ROOT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../../../../../../..'))
HERE=tempfile.gettempdir()
src=open(ROOT+'/scripts/modes/endless/tide_meshes.gd',encoding='utf-8').read()
src=src.replace('var on := func(x: float, y: float, z: float) -> Vector3: return','var on := lambda x, y, z:').replace('on.call(','on(')
open(HERE+'/tide_tmp.gd','w',encoding='utf-8').write(src)
ns=gd_ns=load(HERE+'/tide_tmp.gd')
D=ns['DRAWINGS']
def basis(hx,hz,w,h,flat):          # as tide_figures.gd _stand()
    if flat: return Basis(V(-hz,0,hx)*(w/3.7), V(0,1,-.62)*(h*1.15*(1-.45*max(0,-hz))), V(-hx,0,-hz)*h), V()
    n=V(0,.88,.47)
    if abs(hx)>=.5:
        m=1 if hx>0 else -1
        hz*=.35; l=math.hypot(hx,hz); hx/=l; hz/=l
        a=V(hz*m,0,-hx*m); u=.60*w; l=.52*w
        return Basis(V(hx,0,hz)*l*m, a*(.72*w)+V(0,.15*w,0), n*u), a*(-.45*w)+V(hx,0,hz)*(-.33*w)
    u=w/2.3; m=1 if hx>=0 else -1
    s=1 if hz>0 else -1
    return Basis(V(hz*s,0,-hx*s)*u, V(0,1,-.62)*u, n*u), V()
def draw(page,d,ang,w,h,at=(0,0),hand=1):
    hx,hz=math.sin(ang),math.cos(ang)
    flat=d>=ns['FLAT']; behind=abs(hx)<.5 and hz<0
    bl=ns['cut'](d,behind)
    if abs(hx)>=.5 and not flat: hand=1 if hx>0 else -1
    if hand<0:
        for b in bl:
            pts=[p*V(-1,1,1) for p in b.points]
            for i in range(0,len(pts),3): pts[i+1],pts[i+2]=pts[i+2],pts[i+1]
            b.points=pts
    B,o=basis(hx,hz,w,h,flat)
    xf=Transform3D(B,o+V(at[0],0,at[1]))
    for b,rim,k in zip(bl,(None,BONE,INK),(0,.05,.03)):
        page.block(b,rim,k*(w*.02+.25),xf=xf,scale=w*.5)
    return sum(len(b.points) for b in bl)//3
S=[(30,7,2.4),(100,10.8,3.2),(400,19.2,4.6),(1000,29*1.2,9)]
mode=sys.argv[1]; tiles=[]; W=4
if mode=='views':
    for ang in (90,45,0,-45,-90,-135,180,135):
        p=Page(560,460,34); n=draw(p,int(sys.argv[2]) if len(sys.argv)>2 else 5,math.radians(ang),19.2,4.6); tiles.append(p.finish())
    print(n)
elif mode=='frames':
    for d in range(len(D)):
        p=Page(520,400,34); draw(p,d,math.radians(float(sys.argv[2])),19.2,4.6); tiles.append(p.finish())
else:
    for view,(c,w,h) in zip((20,34,50,70),S):
        p=Page(800,540,view); draw(p,5,math.radians(float(sys.argv[2]) if len(sys.argv)>2 else 90),w,h); tiles.append(p.finish())
    W=2
w,h=tiles[0].size
sh=Image.new('RGB',(w*W,h*((len(tiles)+W-1)//W)))
for i,t in enumerate(tiles): sh.paste(t,(i%W*w,i//W*h))
sh.save(os.path.join(HERE,'pv_tide_%s.png'%mode))