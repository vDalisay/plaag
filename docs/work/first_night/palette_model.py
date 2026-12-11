import numpy as np
def c(h): return np.array([int(h[i:i+2],16)/255 for i in (0,2,4)])
SRC=dict(ink=c('191512'),bone=c('fff1cf'),red=c('98291f'),enemy=np.array([0.16,0.66,0.60]))
DEF=dict(ink=c('0b0f13'),bone=c('e8eff3'),red=c('961429'),enemy=SRC['enemy'])
USER=dict(ink=np.array([0.043137256,0.05882353,0.07450981]),bone=np.array([0.74800014,0.80872005,0.88]),red=np.array([0.5882353,0.078431375,0.16078432]),enemy=SRC['enemy'])
def proj(p,a,b,cc):
    u=b-a; v=cc-a; q=p-a; uu=u@u; uv=u@v; vv=v@v; qu=q@u; qv=q@v
    det=uu*vv-uv*uv; s=t=0
    if abs(det)>1e-6: s=(qu*vv-qv*uv)/det; t=(qv*uu-qu*uv)/det
    r=1-s-t
    if r>=0 and s>=0 and t>=0:
        d=q-s*u-t*v; return np.array([r,s,t]), d@d
    s_ab=np.clip(qu/uu,0,1); d=q-s_ab*u; best=d@d; bw=np.array([1-s_ab,s_ab,0])
    tac=np.clip(qv/vv,0,1) if vv>1e-6 else 0; d=q-tac*v; 
    if d@d<best: best=d@d; bw=np.array([1-tac,0,tac])
    e=cc-b; qb=p-b; ee=e@e; tbc=np.clip(qb@e/ee,0,1) if ee>1e-6 else 0; d=qb-tbc*e
    if d@d<best: best=d@d; bw=np.array([0,1-tbc,tbc])
    return bw,best
def remap(col,dst):
    S=SRC; u=S['bone']-S['ink']; uu=u@u; qu=(col-S['ink'])@u
    wr,dr=proj(col,S['ink'],S['bone'],S['red']); we,de=proj(col,S['ink'],S['bone'],S['enemy'])
    pe=np.clip((dr-de+0.0005)/0.001,0,1); pe=pe*pe*(3-2*pe)
    w=(1-pe)*np.array([wr[0],wr[1],wr[2],0])+pe*np.array([we[0],we[1],0,we[2]])
    x=np.clip((qu/uu-1.0)/0.08,0,1); past=x*x*(3-2*x)
    off=col-(w[0]*S['ink']+w[1]*S['bone']+w[2]*S['red']+w[3]*S['enemy'])
    return np.clip(w[0]*dst['ink']+w[1]*dst['bone']+w[2]*dst['red']+w[3]*dst['enemy']+off*(1-past),0,1)
def show(name,rgb):
    col=np.array(rgb)/255
    d=remap(col,DEF)*255; us=remap(col,USER)*255
    ok=lambda o: 'warm' if o[0]>=o[1]>=o[2] else 'COLD'
    print('%-14s in %s  default %s %s  user %s %s'%(name,tuple(rgb),tuple(np.round(d).astype(int)),ok(d),tuple(np.round(us).astype(int)),ok(us)))
if __name__=='__main__':
    show('cream now',(237,223,192))
    show('fourth 6b6355',(0x6b,0x63,0x55))
    show('dark mid',(39,34,30))
    show('black',(18,14,13))
    show('lantern2 guess',(249,220,164))
