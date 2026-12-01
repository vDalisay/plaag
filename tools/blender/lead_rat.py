"""Build Bristle with a swept guard coat and an inset dorsal marking."""
from pathlib import Path
import math
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from character import animal
from ink_beast import animal_region, finish


def anatomy(c, profile, body, head):
    trunk = [(-.46,.225,.09,.09),(-.35,.25,.221,.171),
             (-.21,.27,.276,.212),(-.09,.276,.289,.218),
             (.015,.27,.272,.209),(.14,.245,.24,.183),
             (.25,.231,.201,.155),(.36,.215,.139,.122)]
    profile(trunk, 'Fur', body, 12)
    # A low patch follows the crown without turning the dorsal hairs red.
    profile([(-.095,.490,.011,.009),(-.062,.489,.058,.012),
             (.006,.475,.063,.014),(.047,.464,.049,.013),
             (.079,.454,.009,.008)], 'Grizzle',body,8)

    c.guard_tips=[]
    def blade(base, points):
        start=len(c.verts)
        if abs(points[3][0])>.19:
            c.guard_tips.append(start+3)
        for xyz in points:
            c.verts.append(tuple(v*c.scale for v in xyz))
            c.weights.append(base)
        for face in ((0,2,1),(0,1,3),(1,2,3),(2,0,3)):
            c.faces.append(tuple(start+k for k in face))
            c.indices.append(0)

    # Continue the sweep around the rump, where the guard coat meets the tail.
    for side in (-1,1):
        for x,y,z in ((.045,-.40,.327),(.10,-.377,.349),(.158,-.349,.355)):
            blade(body,[(side*(x-.032),y+.059,z+.009),(side*(x+.027),y+.026,z-.029),
                        (side*x,y-.038,z-.023),(side*(x+.018),y-.114,z+.051)])
    for side in (-1,1):
        for i,(y,w,z) in enumerate([(-.32,.22,.28),(-.25,.256,.31),
                (-.175,.267,.32),(-.102,.279,.32),(-.025,.27,.32),
                (.052,.257,.317),(.126,.23,.30),(.197,.209,.285),
                (.259,.184,.267),(.305,.155,.25)]):
            # Embedded root, broad heel and a free tip trailing aft.
            pts=[(side*(w-.046),y+.066,z+.053),(side*(w-.027),y-.052,z+.061),
                 (side*(w+.005),y+.019,z-.035),
                 (side*(w+.043+.014*(i%2)),y-.112,z+.045+.014*(i%3))]
            blade(body,pts if side>0 else [pts[1],pts[0],*pts[2:]])
        for i,(y,z) in enumerate([(-.31,.419),(-.235,.464),(-.155,.478),
                                  (-.065,.486),(.028,.472),(.12,.43),(.202,.385)]):
            blade(body,[(side*.041,y+.044,z-.01),(side*.131,y+.014,z-.045),
                        (side*.085,y-.051,z-.027),(side*(.113+.014*(i%2)),y-.108,z+.042)])
    profile([(.26,.24,.16,.14),(.395,.26,.166,.144),(.50,.226,.115,.095),
             (.615,.194,.048,.048),(.654,.19,.024,.026)],'Fur',head,12)


def reaction_poses(c):
    # Give only the free tips a secondary influence from the nearest foot.
    # As the startled rat spreads its feet, the embedded roots stay on the coat.
    paws=set()
    for i in c.guard_tips:
        x,y,_=c.verts[i]
        name=f'Paw{1 if x>0 else -1}_{1 if y>-.09*c.scale else -1}'
        paws.add(name)
        c.obj.vertex_groups[c.weights[i]].add([i],.73,'REPLACE')
        c.obj.vertex_groups[name].add([i],.27,'REPLACE')
    for clip in ('death','hurt'):
        action=c.actions[clip]
        c.arm.animation_data.action=action
        end=int(action.frame_range.y)
        for f in range(end+1):
            bpy.context.scene.frame_set(f)
            t=f/end
            spine=c.arm.pose.bones['Spine']
            if clip=='hurt':
                flare=math.sin(math.pi*t)**2
                spine.scale=(1+.12*flare,1+.08*flare,1-.04*flare)
                for name in sorted(paws):
                    foot=c.arm.pose.bones[name]
                    sign=-1 if name.startswith('Paw-') else 1
                    foot.location=(sign*.156*c.scale*flare,.043*c.scale*flare,0)
                    foot.keyframe_insert(data_path='location',frame=f)
            else:
                fall=min(1,t/.84)
                fall=fall*fall*(3-2*fall)
                root=c.arm.pose.bones['Root']
                root.rotation_euler=(0,0,0)
                root.location.y=-.106*c.scale*fall
                for prop in ('rotation_euler','location'):
                    root.keyframe_insert(data_path=prop,frame=f)
                spine.scale=(1+.085*fall,1-.41*fall,1)
                for s in (-1,1):
                    for j in (-1,1):
                        leg=c.arm.pose.bones[f'Leg{s}_{j}']
                        leg.rotation_euler=(j*.32*fall,0,s*1.43*fall)
                        leg.keyframe_insert(data_path='rotation_euler',frame=f)
            spine.keyframe_insert(data_path='scale',frame=f)
            if clip=='death':
                bpy.context.view_layer.update()
                mesh=c.obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
                root.location.y-=min(v.co.z for v in mesh.vertices)
                root.keyframe_insert(data_path='location',frame=f)
    c.arm.animation_data.action=c.actions['idle']
    bpy.context.scene.frame_set(0)


c=animal('lead_rat',anatomy)
# Remove the six inherited whisker rods, including their end caps.
skip=set()
for face in c.faces:
    if len(face)==4 and c.weights[face[0]]=='Head' and any(
            abs(c.verts[i][0])>.18*c.scale and c.verts[i][1]>.57*c.scale for i in face):
        skip.update(face)
keep=[(f,m) for f,m in zip(c.faces,c.indices) if not skip.intersection(f)]
c.faces,c.indices=map(list,zip(*keep))
skin=list(c.materials).index('Skin')
skin_verts={v for f,m in zip(c.faces,c.indices) if m==skin for v in f}
for index,(face,mat) in enumerate(zip(c.faces,c.indices)):
    if mat==skin and c.weights[face[0]]=='Head' and all(c.verts[i][1]<.38*c.scale for i in face):
        if len(face)==4:
            c.indices[index]=list(c.materials).index('Ink')
for i,((x,y,z),bone) in enumerate(zip(c.verts,c.weights)):
    x,y,z=(v/c.scale for v in (x,y,z))
    if bone=='Head' and .29<y<.352 and z>.36:
        side=1 if x>0 else -1
        front=y>.345
        x=side*.166+(x-side*.14)*(1.38 if front else 1.21)
        if front: z=.465+(z-.465)*1.22
        y+=(.47-z)*1.16
    elif bone in ('Head','Jaw') and y>.52 and i not in skip:
        # Shorten inherited teeth, jaw and nose with the muzzle loft.
        if bone=='Jaw' or i in skin_verts:
            y=.52+(y-.52)*.735
    elif bone.startswith('Tail'):
        # Slim the distal rings around their section centres and kink the last bend.
        sections=[(0,-.32,.24),(.083,-.57,.159),(.14,-.83,.093),(.093,-1.10,.066),(-.052,-1.32,.074)]
        cx,cy,cz=min(sections,key=lambda q:abs(q[1]-y))
        x=cx+(x-cx)*.70 + (.052 if cy==-1.10 else -.034 if cy==-1.32 else 0)
        z=cz+(z-cz)*.76
        y-=.05*min(1,max(0,(-y-.35)/.8))
    c.verts[i]=(x*c.scale,y*c.scale,z*c.scale)
finish(c,dict(Fur='Fur_BROWN',Skin='Skin_BROWN_LIGHT',Accent='Glow_RED',
              Grizzle='Fur_RED',Ink='Ink_INK'),animal_region('lead_rat'),reaction_poses)
