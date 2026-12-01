"""Articulated ochre-paper skeleton on the peasant man's bind skeleton."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))

from character import Character, human
from ink_beast import finish


def build():
    template=human('peasant_man')
    c=Character('skeleton',template.scale,{'bone':(.8,.7,.6),'socket':(.03,.02,.01)})
    c.joints=template.joints.copy()
    c.rib_uv={}
    def limb(a,b,r,bone):
        # Expanded epiphyses, narrow shaft and separate rounded joint heads.
        c.rod(a,b,r*.62,'bone',bone,r*.75,7)
        for p in (a,b):
            c.oval(p,(r,r*.91,r*.92),'bone',bone,5)
    c.rings([(0,.02,1.01,.114,.078),(0,-.01,1.105,.235,.12),
             (0,-.025,1.205,.20,.10)],'bone','Spine',10)
    for i in range(9):
        z=1.17+i*.079
        c.rings([(0,-.08,z,.057,.062),(0,-.09,z+.025,.083,.074),
                 (0,-.08,z+.061,.062,.056)],'bone','Spine',6)
    # The ribs leave open intercostal spaces on both the front and the flanks.
    for s in (-1,1):
        for i in range(6):
            z=1.35+.067*i
            width=.17+.072*(1-((i-3)/4)**2)
            path=[(s*.038,-.09,z+.045),(s*width,-.105,z+.044),
                  (s*(width+.026),.034,z),(s*width*.60,.148,z-.034),
                  (s*.029,.158,z-.012)]
            # Continuous square-section curved rib, capped only at the ends.
            from mathutils import Vector
            base=len(c.verts)
            for j,point in enumerate(path):
                tangent=Vector(path[min(j+1,4)])-Vector(path[max(j-1,0)])
                radial=Vector((tangent.y,-tangent.x,0)).normalized()*.025
                up=Vector((0,0,.021))
                for k,offset in enumerate((up,radial,-up,-radial)):
                    c.rib_uv[len(c.verts)]=(.04+j*.23,(.14,.76,.94,.76)[k])
                    c.verts.append(tuple((Vector(point)+offset)*c.scale))
                    c.weights.append('Spine')
                if j:
                    for k in range(4):
                        n=base+j*4
                        c.faces.append((n-4+k,n-4+(k+1)%4,n+(k+1)%4,n+k))
                        c.indices.append(0)
        limb((s*.04,.125,1.715),(s*.35,0,1.72),.061,'Spine')
        a,f,g=['%s%d'%(name,s) for name in ('Arm','Elbow','Grip')]
        limb(c.joints[a][0],c.joints[f][0],.065,a)
        for dx in (-.027,.027):
            c.rod((s*.44+dx,.04,1.39),(s*.47+dx,.165,1.09),.027,'bone',f,n=6)
        c.oval((s*.47,.166,1.055),(.061,.048,.074),'bone',g,7)
        for k in range(4):
            x=s*(.427+.025*k)
            c.rod((x,.17,1.04),(x,.196,.956+.013*abs(1-k)),.013,'bone',g,n=5)
        t,sh=['%s%d'%(name,s) for name in ('Thigh','Shin')]
        limb(c.joints[t][0],c.joints[sh][0],.083,t)
        limb(c.joints[sh][0],(s*.17,-.015,.10),.06,sh)
        c.rings([(s*.17,-.025,0,.059,.064),(s*.17,-.02,.055,.065,.076),
                 (s*.17,-.024,.105,.055,.067)],'bone',sh,7)
        for k in range(4):
            x=s*(.122+.03*k)
            c.rod((s*.17+(x-s*.17)*.55,.008,.057),(x,.176,.034),
                  .022,'bone',sh,.016,n=5)
            c.rod((x,.174,.034),(x,.231-.009*k,.018),.018,'bone',sh,.012,n=4)
    c.rod((0,.152,1.37),(0,.155,1.73),.033,'bone','Spine')
    c.rod((0,-.065,1.78),(0,-.03,2.02),.067,'bone','Head')
    c.rings([(0,.045,1.92,.114,.122),(0,.065,1.99,.155,.135),
             (0,.035,2.056,.183,.167),(0,.012,2.16,.212,.196),
             (0,-.022,2.28,.211,.198),(0,-.046,2.365,.152,.144),
             (0,-.043,2.39,.071,.078)],'bone','Head',12)
    for s in (-1,1):
        c.oval((s*.09,.177,2.132),(.069,.033,.062),'socket','Head',8)
    c.oval((0,.205,2.068),(.03,.019,.04),'socket','Head',6)
    for j in range(6):
        c.oval(((j-2.5)*.039,.197,2.003),(.018,.022,.031),'bone','Head',5)
    return c


finish(build(),{'bone':'Stone_CREAM','socket':'Ink_INK'},
       lambda mat,bone,p:(mat,'skull' if bone=='Head' else 'bone'))

