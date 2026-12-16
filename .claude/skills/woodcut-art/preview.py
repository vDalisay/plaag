"""Contact sheet of an Exterminator without the engine (no queue, seconds).
    python .claude/skills/woodcut-art/preview.py <kind> [poses|all] [pixels per metre] [yaw] [out.png]
Reads scripts/modes/endless/bosses/<kind>_meshes.gd, translates the part of GDScript those
files use, and prints the blocks as the 62 degree camera sees them, rims and all. It knows no
hatching, no page pass and no lift: the film from the engine still decides (review.md). The
knife and the blocks are written out again below; change them when knife.gd changes."""
import math,os,re,sys,numpy as np
from math import sin,cos,pow,sqrt
PI=math.pi;TAU=2*PI
class V:
    __slots__=("x","y","z")
    def __init__(s,x=0,y=0,z=0): s.x=float(x);s.y=float(y);s.z=float(z)
    def __add__(a,b): return V(a.x+b.x,a.y+b.y,a.z+b.z)
    def __sub__(a,b): return V(a.x-b.x,a.y-b.y,a.z-b.z)
    def __neg__(a): return V(-a.x,-a.y,-a.z)
    def __mul__(a,b):
        if isinstance(b,V): return V(a.x*b.x,a.y*b.y,a.z*b.z)
        return V(a.x*b,a.y*b,a.z*b)
    __rmul__=__mul__
    def __truediv__(a,b): return V(a.x/b,a.y/b,a.z/b)
    def __eq__(a,b): return isinstance(b,V) and a.x==b.x and a.y==b.y and a.z==b.z
    def __ne__(a,b): return not a==b
    def dot(a,b): return a.x*b.x+a.y*b.y+a.z*b.z
    def cross(a,b): return V(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x)
    def length(a): return sqrt(a.dot(a))
    def length_squared(a): return a.dot(a)
    def normalized(a):
        l=a.length(); return a/l if l>1e-9 else V()
    def lerp(a,b,t): return a+(b-a)*t
    def rotated(a,ax,ang): return Basis(ax,ang)*a
    def cubic_interpolate(b,c,a,d,t):
        return ((b*2.0)+(c-a)*t+(a*2.0-b*5.0+c*4.0-d)*(t*t)+(b*3.0-a-c*3.0+d)*(t*t*t))*0.5
    def bezier_interpolate(s,c1,c2,e,t):
        o=1-t; return s*(o*o*o)+c1*(3*o*o*t)+c2*(3*o*t*t)+e*(t*t*t)
Vector3=V
V.UP=V(0,1,0);V.DOWN=V(0,-1,0);V.BACK=V(0,0,1);V.FORWARD=V(0,0,-1);V.RIGHT=V(1,0,0);V.LEFT=V(-1,0,0);V.ZERO=V();V.ONE=V(1,1,1);V.INF=V(9e9,9e9,9e9)
class Vector2:
    def __init__(s,x=0,y=0): s.x=float(x);s.y=float(y)
    def __add__(a,b): return Vector2(a.x+b.x,a.y+b.y)
    def __sub__(a,b): return Vector2(a.x-b.x,a.y-b.y)
    def __mul__(a,b): return Vector2(a.x*b.x,a.y*b.y) if isinstance(b,Vector2) else Vector2(a.x*b,a.y*b)
    __rmul__=__mul__
    def __neg__(a): return Vector2(-a.x,-a.y)
    def __truediv__(a,b): return Vector2(a.x/b,a.y/b)
    def lerp(a,b,t): return a+(b-a)*t
    def dot(a,b): return a.x*b.x+a.y*b.y
    def length(a): return sqrt(a.length_squared())
    def length_squared(a): return a.x*a.x+a.y*a.y
    def normalized(a):
        l=sqrt(a.length_squared()) or 1; return a*(1/l)
class Basis:
    def __init__(s,a=None,b=None,c=None):
        if a is None: s.x,s.y,s.z=V(1,0,0),V(0,1,0),V(0,0,1)
        elif c is None:
            k=a.normalized();co,si=cos(b),sin(b)
            f=lambda v:v*co+k.cross(v)*si+k*(k.dot(v)*(1-co))
            s.x,s.y,s.z=f(V(1,0,0)),f(V(0,1,0)),f(V(0,0,1))
        else: s.x,s.y,s.z=a,b,c
    def __mul__(s,o):
        if isinstance(o,V): return s.x*o.x+s.y*o.y+s.z*o.z
        return Basis(s*o.x,s*o.y,s*o.z)
    def rotated(s,ax,ang): return Basis(ax,ang)*s
Basis.IDENTITY=Basis()
class Transform3D:
    def __init__(s,b=None,o=None): s.basis=b or Basis(); s.origin=o or V()
    def __mul__(s,v): return s.basis*v+s.origin
Transform3D.IDENTITY=Transform3D()
absf=abs;minf=min;maxf=max;mini=min;maxi=max;deg_to_rad=math.radians
lerpf=lambda a,b,t:a+(b-a)*t
clampf=clampi=lambda v,a,b:max(a,min(b,v))
signf=lambda v:(v>0)-(v<0)
wrapf=lambda v,a,b:a+(v-a)%(b-a)
def smoothstep(a,b,v):
    t=clampf((v-a)/(b-a),0,1); return t*t*(3-2*t)
def R(v): return range(int(v)) if isinstance(v,(int,float)) else v
def gmap(l,f): return [f(x) for x in l]
class D(dict):
    def __getattr__(s,k): return s[k]
    def has(s,k): return k in s
    def merged(s,o,_w=False): return D({**s,**o})
class RandomNumberGenerator: pass
def Callable(): return None
BONE="b";
def hx(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
C=dict(BONE=hx("fff1cf"),LINEN=hx("d8c8a0"),GREY=hx("6f6559"),FUR=hx("2b241e"),INK=hx("191512"),RED=hx("98291f"),DARK=hx("2b241e"),WOOD=hx("4a3f35"),TRIM=hx("3f9aa0"),FLAG=hx("c8b03a"))
C.update(INK_FAR=C["INK"]+(128,),BONE_FAR=C["BONE"]+(128,),LINEN_FAR=C["LINEN"]+(128,),DARK_TO_BONE=C["INK"]+(190,),CLOSES=C["BONE"]+(64,))
class Block:
    def __init__(s): s.p=[];s.c=[]
    def tri(s,a,b,c,ink,heart):
        away=(c-a).cross(b-a).dot((a+b+c)/3.0-heart)>=0
        s.p.append((a,b,c) if away else (a,c,b)); s.c.append(ink)
    def quad(s,a,b,c,d,ink,heart): s.tri(a,b,c,ink,heart); s.tri(a,c,d,ink,heart)
    def tube(s,path,widths,ink,sides=5):
        last=None;n=len(path)
        for i in range(n):
            al=(path[min(i+1,n-1)]-path[max(i-1,0)]).normalized()
            si=al.cross(V.UP if abs(al.y)<.9 else V.RIGHT).normalized(); up=si.cross(al)
            ring=[path[i]+(si*cos(TAU*k/sides)+up*sin(TAU*k/sides))*widths[i] for k in range(sides)]
            if i:
                for k in range(sides): s.quad(last[k],ring[k],ring[(k+1)%sides],last[(k+1)%sides],ink,(path[i]+path[i-1])*.5)
            if (i==0 or i==n-1) and widths[i]>=.08:
                nx=path[1 if i==0 else i-1]
                for k in range(sides): s.tri(path[i],ring[k],ring[(k+1)%sides],ink,nx)
            last=ring
    def box(s,m,size,turn,ink):
        c=[m+turn*(V(1 if k&1 else -1,1 if k&2 else -1,1 if k&4 else -1)*size*.5) for k in range(8)]
        for f in [[4,5,7,6],[1,0,2,3],[5,1,3,7],[0,4,6,2],[6,7,3,2],[0,1,5,4]]: s.quad(*[c[i] for i in f],ink,m)
    def gem(s,at,out,size,ink):
        si=out.cross(V.UP).normalized();up=si.cross(out)
        rim=[at+si*cos(TAU*k/6)*size+up*sin(TAU*k/6)*size*.8 for k in range(6)]
        for k in range(6): s.tri(at+out*size*.7,rim[k],rim[(k+1)%6],ink,at-out*size)
class Hide:
    def __init__(s,points,sizes,twist=0.0,finer=3,shape=None,ahead=V.BACK):
        s.steps=finer;s.wave=shape;n=len(points);s.mid=[];s.size=[];s.frame=[]
        two=lambda v:v if isinstance(v,Vector2) else Vector2(v,v)
        ci=lambda b,c,a,d,t:0.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t*t*t)
        for i in range((n-1)*finer+1):
            k=min(i//finer,n-2);t=(i-k*finer)/finer
            a,b,c,d=points[max(k-1,0)],points[k],points[k+1],points[min(k+2,n-1)]
            s.mid.append(b.cubic_interpolate(c,a,d,t))
            z=[two(sizes[j]) for j in (max(k-1,0),k,k+1,min(k+2,n-1))]
            s.size.append(Vector2(max(.004,ci(z[1].x,z[2].x,z[0].x,z[3].x,t)),max(.004,ci(z[1].y,z[2].y,z[0].y,z[3].y,t))))
        m=len(s.mid)
        for i in range(m):
            al=(s.mid[min(i+1,m-1)]-s.mid[max(i-1,0)]).normalized()
            le=al.cross(ahead).normalized()
            if le.length_squared()<.5: le=V.RIGHT
            ahead=le.cross(al).normalized()
            s.frame.append(Basis(le,al,ahead).rotated(al,twist*i/max(1.0,m-1)))
    def row(s,i,a,grow=0.0):
        r=s.size[i];w=s.wave(i/s.steps,a) if s.wave else 1.0
        return s.mid[i]+s.frame[i].x*(sin(a)*(r.x*w+grow))+s.frame[i].z*(cos(a)*(r.y*w+grow))
    def at(s,u,a,grow=0.0):
        v=clampf(u*s.steps,0.0,len(s.mid)-1.001);i=int(v)
        return s.row(i,a,grow).lerp(s.row(i+1,a,grow),v-i)
    def middle(s,u):
        v=clampf(u*s.steps,0.0,len(s.mid)-1.001);i=int(v); return s.mid[i].lerp(s.mid[i+1],v-i)
    def turn(s,u): return s.frame[clampi(round(u*s.steps),0,len(s.frame)-1)]
    def out(s,u,a): return (s.at(u,a,.05)-s.middle(u)).normalized()
def tripoly(pts):
    # ear clipping
    idx=list(range(len(pts)));area=sum(pts[i].x*pts[(i+1)%len(pts)].y-pts[(i+1)%len(pts)].x*pts[i].y for i in idx)
    if area<0: idx.reverse()
    out=[];cr=lambda a,b,c:(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);g=0
    while len(idx)>3 and g<500:
        g+=1
        for i in range(len(idx)):
            a,b,c=idx[i-1],idx[i],idx[(i+1)%len(idx)];A,B,Cc=pts[a],pts[b],pts[c]
            if cr(A,B,Cc)<=0: continue
            if any(cr(A,B,pts[j])>=0 and cr(B,Cc,pts[j])>=0 and cr(Cc,A,pts[j])>=0 for j in idx if j not in(a,b,c)): continue
            out.append((a,b,c));idx.pop(i);break
    out.append(tuple(idx[:3])); return out
class Knife:
    Hide=Hide;BOLD=1.4
    def __init__(s): s.dark,s.pale,s.marks,s.flag=Block(),Block(),Block(),Block();s.meta={}
    def set_meta(s,k,v): s.meta[k]=v
    def skin(s,b,h,sides,tone,closed=True):
        L=[[h.row(i,TAU*k/sides) for k in range(sides)] for i in range(len(h.mid))]
        for i in range(len(h.mid)-1):
            he=(h.mid[i]+h.mid[i+1])*.5
            for k in range(sides):
                n=(k+1)%sides; ink=tone((i+.5)/h.steps,TAU*(k+.5)/sides) if callable(tone) else tone
                b.quad(L[i][k],L[i][n],L[i+1][n],L[i+1][k],ink,he)
        if closed:
            ink=C["INK"] if callable(tone) else tone
            for k in range(sides):
                b.tri(h.mid[0],L[0][k],L[0][(k+1)%sides],ink,h.mid[1]); b.tri(h.mid[-1],L[-1][k],L[-1][(k+1)%sides],ink,h.mid[-2])
    def rags(s,b,h,u,lst,ink,flare=.25,down=V.DOWN):
        for r in lst:
            l=h.at(u,r[0]-r[1]);m=h.at(u,r[0]+r[1]);o=h.out(u,r[0]);f=(l+m)*.5;inn=f-o*.22;tip=f+down*r[2]+o*flare*r[2];he=(l+m+inn+tip)*.25
            b.tri(l,m,tip,ink,he);b.tri(m,inn,tip,ink,he);b.tri(inn,l,tip,ink,he)
    def gouge(s,h,fr,to,width,ink=C["BONE"],bend=0.0,grow=.035,b=None):
        into=b or s.marks;n=7;ink=C["CLOSES"] if ink==C["BONE"] and width<.08 else ink;width*=1.4;P=[];O=[]
        for i in range(n+1):
            t=i/n;p=fr.lerp(to,t);p.y+=bend*sin(t*PI);P.append(h.at(p.x,p.y,grow));O.append(h.out(p.x,p.y))
        last=None
        for i in range(n+1):
            t=i/n;al=P[min(i+1,n)]-P[max(i-1,0)];ac=O[i].cross(al).normalized();w=width*sin(PI*t**.62)*(1.12-.35*t) if i<n else 0
            now=[P[i]-ac*w,P[i]+ac*w]
            if i: into.quad(last[0],now[0],now[1],last[1],ink,P[i]-O[i])
            last=now
    def crest(s,h,u0,u1,a0,a1,half,ink=C["BONE"],grow=.03,b=None):
        into=b or s.marks;n=9;m=4;last=None
        for i in range(n+1):
            t=i/n;u=lerpf(u0,u1,t);a=lerpf(a0,a1,t);w=half*sin(PI*t**.62)*(1.12-.35*t) if i<n else 0
            lo=a-w*(1+.16*sin(t*11+.7));hi=a+w*(1-.14*sin(t*8+2.1));ring=[h.at(u,lerpf(lo,hi,j/m),grow) for j in range(m+1)]
            if i:
                for j in range(m): into.quad(last[j],ring[j],ring[j+1],last[j+1],ink,h.middle(u))
            last=ring
    def sliver(s,fr,to,width,face,ink=C["BONE"],bend=V.ZERO,b=None):
        into=b or s.marks;ink=C["CLOSES"] if ink==C["BONE"] and width<.08 else ink;width*=1.4;ac=face.cross(to-fr).normalized();last=None
        for i in range(6):
            t=i/5;at=fr.lerp(to,t)+bend*sin(t*PI);w=width*(sin(PI*t**.62) if i<5 else 0);now=[at-ac*w,at+ac*w]
            if i: into.quad(last[0],now[0],now[1],last[1],ink,at-face)
            last=now
    def plate(s,b,outline,xf,thick,ink,edge=C["INK"]):
        ids=tripoly(outline)
        for z in (thick*.5,-thick*.5):
            for t in ids:
                p=[xf*V(outline[i].x,outline[i].y,z) for i in t]
                b.tri(*p,ink,(p[0]+p[1]+p[2])/3-xf.basis.z*z)
        n=len(outline);area=sum(outline[i].x*outline[(i+1)%n].y-outline[(i+1)%n].x*outline[i].y for i in range(n))
        for i in range(n):
            v,w=outline[i],outline[(i+1)%n];e=w-v;nn=Vector2(e.y,-e.x).normalized()
            if area<0: nn=nn*-1
            m=(v+w)*.5-nn
            b.quad(xf*V(v.x,v.y,thick*.5),xf*V(w.x,w.y,thick*.5),xf*V(w.x,w.y,-thick*.5),xf*V(v.x,v.y,-thick*.5),edge,xf*V(m.x,m.y,0))
    def strap(s,b,path,widths,thick,face,ink):
        last=None;n=len(path)
        for i in range(n):
            al=(path[min(i+1,n-1)]-path[max(i-1,0)]).normalized();ac=al.cross(face).normalized();up=ac.cross(al).normalized()*(thick*.5);w=ac*widths[i]
            now=[path[i]-w+up,path[i]+w+up,path[i]+w-up,path[i]-w-up]
            if i:
                for k in range(4): b.quad(last[k],last[(k+1)%4],now[(k+1)%4],now[k],ink,(path[i]+path[i-1])*.5)
            last=now
    @staticmethod
    def curve(points,steps=3):
        o=[];n=len(points)
        for k in range(n-1):
            for i in range(steps): o.append(points[k].cubic_interpolate(points[k+1],points[max(k-1,0)],points[min(k+2,n-1)],i/steps))
        return o+[points[-1]]
    @staticmethod
    def taper(a,b,n,belly=0.0): return [lerpf(a,b,i/max(1,n-1))+belly*sin(i/max(1,n-1)*PI) for i in range(n)]
    def whip(s,b,points,a,z,ink,sides=5):
        p=Knife.curve(points,3); b.tube(p,Knife.taper(a,z,len(p)),ink,sides)
    def tail(s,b,at,out,length,curl,ink,width=.07,sink=.5):
        si=out.cross(V.UP).normalized();P=[]
        for k in range(7):
            t=k/6;P.append(at+out*(length*t*(1-.3*t))+si*(sin(t*PI*1.4)*curl*length)+V.DOWN*(length*t*t*sink)+V.UP*(sin(t*PI)*.16*length))
        b.tube(P,Knife.taper(width,.014,7),ink,5)
    @staticmethod
    def joint(fr,to,up,lo,bend):
        w=to-fr;d=max(w.length(),.01);m=(up+lo)*.999
        if d>m: up*=d/m;lo*=d/m
        al=w/d;a=(up*up-lo*lo+d*d)/(2*d);pe=bend-al*bend.dot(al);pe=pe.normalized() if pe.length_squared()>1e-4 else V.UP
        return fr+al*a+pe*sqrt(max(0,up*up-a*a))
    def limb(s,b,fr,to,lens,bend,w,ink=C["INK"],sides=8):
        e=Knife.joint(fr,to,lens.x,lens.y,bend); b.tube([fr,fr.lerp(e,.45),e,e.lerp(to,.38),to],w,ink,sides); return e
    def hand(s,b,at,al,back,size,curl,ink=C["INK"],spread=.25,thumb=1.0):
        al=al.normalized();back=(back-al*back.dot(al)).normalized();ac=al.cross(back)
        s.strap(b,[at-al*.16*size,at+al*.15*size,at+al*.48*size],[.17*size,.28*size,.27*size],.26*size,back,ink)
        for k in range(4):
            sd=(k-1.5)/1.5;r=at+al*.44*size+ac*sd*.21*size;lo=[.46,.56,.52,.38][k]*size;w=(al+ac*sd*spread).normalized()
            m=r+(w*cos(curl*1.1)-back*sin(curl*1.1))*lo*.55;t=m+(w*cos(curl*2.5)-back*sin(curl*2.5))*lo*.6
            b.tube([r,m,t],[.095*size,.085*size,.035*size],ink,5)
        t0=at+ac*(-.24*size*thumb)+al*.06*size;t1=t0+(al*.6-ac*.75*thumb-back*curl*.5).normalized()*.28*size
        b.tube([t0,t1,t1+(al-back*curl).normalized()*.24*size],[.11*size,.09*size,.04*size],ink,5)
    def slits(s,at,out,side,gap,size,ink=C["BONE"],slant=.35):
        up=out.cross(side).normalized()
        for q in (-1.0,1.0):
            i=at+side*(q*gap*.35)-up*(size*slant*.5);o=at+side*(q*(gap+size*(1 if q>0 else .82)))+up*(size*slant*.5)
            s.sliver(i,o,size*(.24 if q>0 else .2),out,ink)
    def rat(s,b,at,out,z):
        b.tube([at-out*z*.9,at-out*z*.3,at+out*z*.15,at+out*z*.7,at+out*z*1.15],[z*.3,z*.46,z*.46,z*.25,z*.05],C["INK"],7)
        si=out.cross(V.UP).normalized()
        for q in (-1.0,1.0):
            s.marks.gem(at+out*z*.42+si*q*z*.27+V.UP*z*.3,(V.UP*.8+out*.4+si*q*.4).normalized(),z*.17,C["RED"])
            b.gem(at-out*z*.12+si*q*z*.42+V.UP*z*.3,(out+V.UP*.6).normalized(),z*.28,C["INK"])
    # Half eaten (knife.gd gnaw, wounds, patch, picked).
    def gnaw(s,h,bites):
        whole=h.wave;h.whole=whole
        def w(u,a):
            v=whole(u,a) if whole else 1.0
            for b in bites:
                d=Knife.bitten(b,u,a)
                if d<1: v*=1-b[4]*sqrt(1-d*d)
            return v
        h.wave=w
    @staticmethod
    def bitten(b,u,a):
        du=(u-b[0])/b[2];da=wrapf(a-b[1],-PI,PI)/b[3]
        return sqrt(du*du+da*da)*(1+.16*sin(math.atan2(da,du)*5+b[0]*7))
    @staticmethod
    def clear_of(bites,c):
        return all(Knife.bitten(b,(c[0]+c[2])*.5,(c[1]+c[3])*.5)>=1.25 for b in bites)
    def patch(s,h,u,a,hu,ha,ink,grow,jag=0,rise=0.0):
        J=[1.0,.62,.94,.78,1.08,.56,.9,1.02,.7,.98,.64,.86];n=len(J);he=h.middle(u);mid=Knife.risen(h,u,a,grow,rise);rim=[];half=[]
        for k in range(n):
            t=TAU*k/n+.3*jag;r=J[(k+jag*5)%n]
            rim.append(Knife.risen(h,u+hu*r*cos(t),a+ha*r*sin(t),grow,rise));half.append(Knife.risen(h,u+hu*r*.55*cos(t),a+ha*r*.55*sin(t),grow,rise))
        for k in range(n):
            m=(k+1)%n;s.marks.tri(mid,half[k],half[m],ink,he);s.marks.quad(half[k],rim[k],rim[m],half[m],ink,he)
    @staticmethod
    def risen(h,u,a,grow,rise):
        low=h.at(u,a,grow)
        if rise<=0 or not hasattr(h,"whole"): return low
        bit=h.wave;h.wave=h.whole;top=h.at(u,a,grow);h.wave=bit
        return low.lerp(top,rise)
    def wounds(s,h,bites,ribs=0,rib_width=.07):
        whole=getattr(h,"whole",h.wave);T=[.3,.16,.36,.22,.12]
        for n,b in enumerate(bites):
            u0,a0,hu,ha=b[0],b[1],b[2],b[3]
            s.patch(h,u0,a0,hu*1.02,ha*1.02,C["RED"],.03,n,.5)
            s.patch(h,u0+hu*.3,a0+ha*.5,hu*.42,ha*.3,C["INK"],.05,n+3,.5)
            s.gouge(h,Vector2(u0+hu*.55,a0-ha*.55),Vector2(u0-hu*.25,a0-ha*.42),.07,C["BONE"],0.0,.06)
            for k in range(len(T)):
                t=TAU*(k+.4*(n%2))/len(T)+.9
                l=h.at(u0+hu*1.04*cos(t-.16),a0+ha*1.04*sin(t-.16),0);m=h.at(u0+hu*1.04*cos(t+.16),a0+ha*1.04*sin(t+.16),0)
                deep=1-T[k];tip=h.at(u0+hu*deep*cos(t),a0+ha*deep*sin(t),.06);inner=h.at(u0+hu*1.04*cos(t),a0+ha*1.04*sin(t),-.12);he=(l+m+inner+tip)*.25
                s.dark.tri(l,m,tip,C["INK"],he);s.dark.tri(m,inner,tip,C["INK"],he);s.dark.tri(inner,l,tip,C["INK"],he)
            if n>0 or ribs<=0: continue
            sp=[];kn=[]
            for i in range(9):
                u=u0+hu*lerpf(-.82,.82,i/8);sp.append(h.at(u,a0,.05));kn.append(rib_width*(1.25 if i%2==0 else .8))
            s.pale.tube(sp,kn,C["BONE"],5)
            RE=[.95,.7,1.05,.5,.88,.78]
            for i in range(ribs):
                u=u0+hu*lerpf(-.55,.62,i/max(1.0,ribs-1.0))
                for side in (-1.0,1.0):
                    r=ha*RE[(i*2+(1 if side>0 else 0))%len(RE)];path=[]
                    for j in range(6):
                        f=j/5
                        if i==1 and side>0 and f>.5: break
                        a=a0+side*r*f;uu=u+hu*.12*f*f*(1 if i%2 else -1);low=h.at(uu,a,.05)
                        bit=h.wave;h.wave=whole;top=h.at(uu,a,.04);h.wave=bit
                        path.append(low.lerp(top,smoothstep(0,.9,f)))
                    s.pale.tube(path,Knife.taper(rib_width*1.1,rib_width*.6,len(path)),C["BONE"],5)
    def picked(s,fr,joint,to,stump,width,ahead,digits=4):
        cut=fr.lerp(joint,.5);s.dark.tube([fr,fr.lerp(cut,.6),cut],[stump,stump*.92,stump*.8],C["INK"],8)
        al=(joint-fr).normalized();side=al.cross(ahead).normalized()
        if side.length_squared()<.5: side=al.cross(V.UP).normalized()
        for k in range(3):
            t=TAU*k/3+.5;at=cut+(side*cos(t)+side.cross(al)*sin(t))*(stump*.8);tip=at+al*(stump*[.7,1.1,.5][k])+(at-cut).normalized()*(stump*.3)
            s.dark.tri(at-side*(stump*.3),at+side*(stump*.3),tip,C["INK"],cut-al*stump)
        s.pale.tube([fr.lerp(joint,.3),fr.lerp(joint,.55),joint.lerp(fr,.08),joint],[width*.85,width*.62,width*.78,width*1.25],C["BONE"],6)
        below=(to-joint).normalized();ac=below.cross(ahead).normalized()
        if ac.length_squared()<.5: ac=side
        for q in (-1.0,1.0):
            off=ac*(q*width*.55)
            s.pale.tube([joint+off*.6+below*(width*.6),joint.lerp(to,.5)+off,to+off*.8],[width*.62,width*(.42 if q>0 else .5),width*.6],C["BONE"],5)
        for k in range(digits):
            fan=(k-(digits-1)*.5)/max(1.0,(digits-1)*.5);way=(below+ac*(fan*.45)).normalized();root=to+ac*(fan*width*.9)+below*(width*.4)
            lo=width*[3.2,4.0,3.6,2.6,3.0][k%5];kn=root+way*(lo*.5)
            s.pale.tube([root,kn],[width*.36,width*.3],C["BONE"],4);s.pale.tube([kn+way*(width*.12),root+way*lo],[width*.28,width*.16],C["BONE"],4)
    @staticmethod
    def spine(hip,lens,bend,sway=[]):
        o=[hip];p=hip
        for i in range(len(lens)):
            d=Basis(V.BACK,-math.radians(sway[i] if i<len(sway) else 0))*Basis(V.RIGHT,math.radians(bend[i]))*V.UP
            p=p+d*lens[i];o.append(p)
        return o
    @staticmethod
    def set_to(origin,al,toward):
        al=al.normalized();x=(toward-al*toward.dot(al)).normalized(); return Transform3D(Basis(x,al,x.cross(al)),origin)
for k_,v_ in C.items(): setattr(Knife,k_,v_)

def conv(src):
    src=src.replace("\r\n","\n")
    # drop drawing()
    src=re.sub(r'(?ms)^static func drawing\(.*?(?=^static func|^## |\Z)','',src)
    src=re.sub(r'(?ms)^static func cut\(name: String, _quarter := 0\) -> Knife:\n\tvar k := Knife.new\(\)\n\tmatch name:.*?(?=^## )','',src)
    L=[l for l in src.split("\n") if not l.lstrip().startswith("#") and "preload(" not in l and not l.startswith(("extends","class_name","const Knife","const Token","const SHOWN","const AIMED","const ASKED","const LEANS"))]
    out=[];i=0;depth=0;start=0;n=0
    def types(a): return ", ".join(re.sub(r'\s*:\s*[A-Za-z_][\w\.\[\]]*(\s*=)?',lambda m:"=" if m.group(1) else "",x.replace(":=","=")).strip() for x in a.split(","))
    while i<len(L):
        l=L[i]
        if depth==0: start=len(out)
        m=re.search(r'func\(([^()]*)\)(?: -> \w+)?:\s*$',l)
        if m:
            ind=len(l)-len(l.lstrip("\t"));body=[];j=i+1
            while j<len(L) and (L[j].strip()=="" or len(L[j])-len(L[j].lstrip("\t"))>ind): body.append(L[j]);j+=1
            while body and body[-1].strip()=="": body.pop()
            txt=body[-1];d=0
            # strip excess closers
            cnt=txt.count("(")+txt.count("[")-txt.count(")")-txt.count("]");tail=""
            while cnt<0: tail=txt[-1]+tail;txt=txt[:-1];cnt+=1
            # handles ", b.z)" style not needed for multi-line
            body[-1]=txt;name="_lam%d"%n;n+=1
            base="\t"*(len(out[start])-len(out[start].lstrip("\t")) if start<len(out) else ind)
            bind=len(body[0])-len(body[0].lstrip("\t"))
            d=[base+"def %s(%s):"%(name,types(m.group(1)))]+[base+"\t"+b[bind:] for b in body]
            out[start:start]=d; start+=len(d)
            l=l[:m.start()]+name+tail;i=j-1;L[i]=l
            out.append(l);depth+=sum(l.count(c) for c in "([{")-sum(l.count(c) for c in ")]}");i+=1;continue
        l=re.sub(r'func\(([^()]*)\)(?: -> \w+)?: return ',lambda m:"lambda %s: "%types(m.group(1)),l)
        out.append(l);depth+=sum(l.count(c) for c in "([{")-sum(l.count(c) for c in ")]}");i+=1
    s="\n".join(out)
    s=re.sub(r'^static func (\w+)\((.*)\)(?: -> [\w\.\[\]]+)?:$',lambda m:"def %s(%s):"%(m.group(1),types(m.group(2))),s,flags=re.M)
    s=re.sub(r'(?m)^(\s*)(?:var|const) (\w+)\s*:\s*[\w\.\[\]]+\s*=',r'\1\2 =',s)
    s=re.sub(r'(?m)^(\s*)(?:var|const) (\w+) :=',r'\1\2 =',s)
    s=re.sub(r'(?m)^(\s*)var (\w+) =',r'\1\2 =',s)
    s=re.sub(r'(?m)^(\s*)var (\w+)\s*:\s*[\w\.\[\]]+\s*$',r'\1\2 = None',s)
    s=re.sub(r'(?m)^(\s*)for (\w+)(?:: [\w\[\]]+)? in (.*):$',r'\1for \2 in R(\3):',s)
    s=re.sub(r'(?m)^(\s*)for (\w+): [\w\[\]]+ in ',r'\1for \2 in ',s)
    s=s.replace(".new(","(").replace(" as Vector3","").replace("[i / 2]","[i // 2]")
    s=re.sub(r' as (Dictionary|Array|float|int|String|Color|Basis|Transform3D|Vector2)\b','',s)
    s=re.sub(r'(\w+)\.is_empty\(\)',r'(len(\1)==0)',s)
    s=re.sub(r'\btrue\b','True',s);s=re.sub(r'\bfalse\b','False',s);s=re.sub(r'\bnull\b','None',s)
    s=re.sub(r'(\w+)\.map\(',r'gmap(\1, ',s);s=re.sub(r'(\w+)\.size\(\)',r'len(\1)',s);s=re.sub(r'(\w+)\.call\(',r'\1(',s)
    s=re.sub(r'Callable\(\)','None',s)
    s=re.sub(r'\b(from|is|def_)\b(?= =|\.|,|\)| \+| -)',r'\1_',s)
    return s
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..","..","..","scripts","modes","endless","bosses","")
def load(kind):
    g=dict(globals())
    if kind=="doctor":
        class T: pass
        g["Token"]=T;T.bottle=staticmethod(load("token")["bottle"])
    code=conv(open(B+kind+"_meshes.gd",encoding="utf8").read())
    exec(compile(code,kind,"exec"),g)
    if "POSES" in g: g["POSES"]={k:D(v) for k,v in g["POSES"].items()}
    return g
FAR=False
def tone(c):
    # what turns over from far off (knife.gd, ink_exterminator_print)
    if len(c)==3 or not FAR: return c[:3]
    return C["TRIM"] if c[3]==128 else C["BONE"] if c[3]==190 else C["INK"]
def arr(b):
    P=np.array([[[v.x,v.y,v.z] for v in t] for t in b.p],float).reshape(-1,3,3); return P,np.array([tone(c) for c in b.c],np.uint8).reshape(-1,3)
def hull(P,rim):
    n=np.cross(P[:,2]-P[:,0],P[:,1]-P[:,0]);l=np.linalg.norm(n,axis=1,keepdims=True);n=n/np.maximum(l,1e-9)
    acc={};key=np.round(P.reshape(-1,3),3)
    for i,k in enumerate(map(tuple,key)): acc[k]=acc.get(k,0)+n[i//3]
    N=np.array([acc[tuple(k)] for k in key]);N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
    return (P.reshape(-1,3)+N*rim).reshape(-1,3,3)
def draw(img,zb,M,P,Cc,ox,oy,s,cull=0,bias=0.0):
    if not len(P): return
    Q=P@M.T; X=ox+Q[...,0]*s; Y=oy-Q[...,1]*s; Z=Q[...,2]+bias
    H,W=zb.shape
    for t in range(len(P)):
        x,y,z=X[t],Y[t],Z[t]
        ar=(x[1]-x[0])*(y[2]-y[0])-(x[2]-x[0])*(y[1]-y[0])
        if abs(ar)<1e-6: continue
        if cull and (ar>0)!=(cull>0): continue
        x0,x1=max(0,int(x.min())),min(W-1,int(x.max())+1);y0,y1=max(0,int(y.min())),min(H-1,int(y.max())+1)
        if x0>x1 or y0>y1: continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
        a=((x[1]-gx)*(y[2]-gy)-(x[2]-gx)*(y[1]-gy))/ar;b=((x[2]-gx)*(y[0]-gy)-(x[0]-gx)*(y[2]-gy))/ar;c=1-a-b
        d=a*z[0]+b*z[1]+c*z[2];sub=zb[y0:y1+1,x0:x1+1]
        m=(a>=0)&(b>=0)&(c>=0)&(d>sub)
        sub[m]=d[m];img[y0:y1+1,x0:x1+1][m]=Cc[t]
def figure(img,zb,k,rim,ox,oy,s,yaw=0,lean=.46,size=1.0):
    e=math.radians(62)
    cam=np.array([[1,0,0],[0,cos(e),-sin(e)],[0,sin(e),cos(e)]])
    b=Basis(V.RIGHT,-lean)*Basis(V.UP,yaw)
    T=np.array([[b.x.x,b.y.x,b.z.x],[b.x.y,b.y.y,b.z.y],[b.x.z,b.y.z,b.z.z]])*size
    M=cam@T
    for blk,r,col in ((k.dark,rim,C["BONE"]),(k.pale,rim*.5,C["INK"]),(k.flag,rim*.5,C["INK"])):
        P,Cc=arr(blk)
        if not len(P): continue
        r=max(r,(4.0 if blk is k.dark else 1.6)/s)
        # godot front faces are clockwise: (c-a)x(b-a) outward
        draw(img,zb,M,hull(P,r),np.tile(np.array(col,np.uint8),(len(P),1)),ox,oy,s,cull=-1)
        draw(img,zb,M,P,Cc,ox,oy,s,cull=1)
    P,Cc=arr(k.marks); draw(img,zb,M,P,Cc,ox,oy,s,bias=.01)
if __name__=="__main__":
    from PIL import Image,ImageDraw
    kind=sys.argv[1];poses=sys.argv[2].split(",") if len(sys.argv)>2 and sys.argv[2]!="all" else None
    s=float(sys.argv[3]) if len(sys.argv)>3 else 40;yaw=float(sys.argv[4]) if len(sys.argv)>4 else 0
    FAR=s<24.5;q=round(yaw/(PI/2))%4;g=load(kind);names=[n for n in g["POSES"] if not poses or any(n.startswith(p) for p in poses)]
    cw,ch=int(11*s),int(9*s);across=min(len(names),max(1,int(1900//cw)));rows=-(-len(names)//across)
    img=np.zeros((rows*ch,across*cw,3),np.uint8);img[:]=hx("d9c9a3")
    tri=0
    for i,n in enumerate(names):
        k=g["cut"](n,q) if q else g["cut"](n);tri=max(tri,len(k.dark.p)+len(k.pale.p)+len(k.marks.p)+len(k.flag.p))
        sub=img[(i//across)*ch:(i//across+1)*ch,(i%across)*cw:(i%across+1)*cw];zb=np.full(sub.shape[:2],-1e9)
        figure(sub,zb,k,g["RIM"],cw/2,ch*.66,s,yaw)
    im=Image.fromarray(img);d=ImageDraw.Draw(im)
    for i,n in enumerate(names): d.text(((i%across)*cw+4,(i//across)*ch+4),n,fill=(120,20,20))
    im.save(sys.argv[5] if len(sys.argv)>5 else "pv_%s.png"%kind);print(len(names),"poses; max tris",tri,im.size)


