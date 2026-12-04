"""Poses of the king, as king.gd bends him."""
import sys, re, json
import numpy as np
from gd import *
import gd

import os, tempfile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '../../../../../../..'))
HERE = tempfile.gettempdir()
SRC = ROOT + '/scripts/modes/endless/king_meshes.gd'


class Flesh(Block):
    trunk = None
    def __init__(s): super().__init__(); s.names = []; s.bind = None; s.w = []
    def tri(s, a, b, c, ink, heart):
        n = len(s.points)
        super().tri(a, b, c, ink, heart)
        for p in s.points[n:]: s.w.append(s.bind(p))
    def on(s, j): s.bind = lambda p, j=j: {j: 1.0}
    def rooted(s, at):
        sh = at if isinstance(at, dict) else Flesh.trunk(at); s.bind = lambda p: sh


TAILN = 9
def names_(): return []
ns = gd.load(SRC, {'Flesh': Flesh, 'names': names_, 'Callable': None})
Flesh.trunk = ns['_trunk']
fur, bone = ns['cut']()
J = ns['JOINTS']
parents = {k: v[0] for k, v in J.items()}
places = {k: v[1] for k, v in J.items()}
for k in range(TAILN):
    parents['tail_%d' % k] = 'hips' if k == 0 else 'tail_%d' % (k - 1)
    places['tail_%d' % k] = ns['tail_at'](k)
order = list(J.keys()) + ['tail_%d' % k for k in range(TAILN)]
print('tris', len(fur.points) // 3, len(bone.points) // 3)


def poses():
    src = open(ROOT + '/scripts/modes/endless/king_poses.gd', encoding='utf-8').read()
    body = re.sub(r'^\t*#.*$', '', src, flags=re.M)
    out = {}
    body = body[:body.index('static func')]
    body = body.replace('extends RefCounted', '')
    body = re.sub(r'^const (\w+) :?= ', r'\1 = ', body, flags=re.M)
    exec(body, out)
    return out


POSES = poses()


def turned(p, w, r): return Basis.from_euler(V(math.radians(p), math.radians(w), math.radians(r)))


def bend(pose, size, feet=None, move=''):
    f = smoothstep(1.05, 2.9, size); full = smoothstep(2.9, 5.6, size)
    P = {}
    def bone_(j, at=None, turn=None, grown=None):
        P[j] = (at, turn or Basis(), grown or V(1, 1, 1))
    g = pose.get
    s = g('s', 1.0); wide = 1 + (1 - s) * .55
    root = turned(g('p', 0), g('w', 0), g('r', 0))
    at = places['root'] + V(g('x', 0), g('y', 0) - .36 * (1 - s) - .05 * (1 - f), g('z', 0))
    bone_('root', at, root, V(wide, s, 1 + (1 - s) * .30))
    bone_('hips', None, turned(g('hp', 0), g('hw', 0), 0))
    bone_('chest', None, turned(g('cp', 0), g('cw', 0), 0))
    bone_('neck', None, turned(g('np', 0), g('nw', 0), 0))
    skull = lerpf(.80, 1.02, f) * lerpf(1, 1.04, full)
    bone_('head', places['head'] - places['neck'] + V(0, 0, 0), turned(g('dp', 0) + HEADUP, g('dw', 0), g('dr', 0)), V(1, 1, 1) * skull)
    bone_('jaw', None, turned(-(g('j', 0) + REST * f), 0, 0), V(1, 1, 1) * lerpf(.58, 1.0, f) * lerpf(1, 1.10, full))
    t = g('tongue', [0, 1])
    bone_('tongue', None, turned(-t[0], 0, 0), V(1, 1, t[1]))
    ear = g('ears', 0)
    for k, sg in (('ear_l', -1), ('ear_r', 1)): bone_(k, None, turned(ear * .6, -sg * ear * .8, 0), V(1, 1, 1) * lerpf(1.0, .92, f))
    for k in ('jowl_l', 'jowl_r'): bone_(k, None, None, V(g('jowl', 1.0), 1, 1) * lerpf(.4, 1, f))
    lump = g('lump', [0, 0, 0])
    gut = g('gut', 1.0) * (1 + .16 * lump[2])
    bone_('gut', None, None, V(lerpf(.50, 1 + .14 * full, f) * gut, lerpf(.56, 1 + .05 * full, f) * lerpf(1, gut, .6), lerpf(.9, 1, f) * lerpf(1, gut, .3)))
    bone_('rump', None, None, V(1, 1, 1) * lerpf(.6, 1, f) * lerpf(1, gut, .25))
    bone_('hump', None, None, V(1, 1, 1) * lerpf(.56, 1 + .08 * full, f) * (1 + .3 * lump[1]))
    bone_('throat', None, None, V(1, 1, 1) * lerpf(.8, 1, f) * (1 + .5 * lump[0]))
    bone_('mane', None, None, V(1, 1, 1) * lerpf(.5, 1.0, smoothstep(.3, 1, f)) * lerpf(1, 1.16, full))
    stance = lerpf(.58, 1, f)
    asked = g('feet', [])
    for i, j in enumerate(['paw_l', 'paw_r', 'foot_l', 'foot_r']):
        pl = places[j] * V(stance, 1, 1)
        off = V()
        if feet and j in feet: off = feet[j]
        if i < len(asked): off = V(*asked[i])
        r = g('r', 0)
        if abs(r) > 30:
            m = places['root']
            bone_(j, at + root * ((pl + off - m) * V(.85, 1, .9)), root)
        else: bone_(j, pl + off)
    for k in range(TAILN):
        c = g('tl', 3) * (.5 if k == 0 else 1) + (lerpf(3, 8, k / 9) if not move else 0)
        up = -g('tp', 0) * .6 if k == 0 else (g('tp', 0) * .25 if k == 3 else 0)
        bone_('tail_%d' % k, None, turned(up, c, 0), V(1, 1, 1))
    for k in range(3):
        j = 'kick_%d' % k
        away = (places[j] - V(0, .40, .14)).normalized()
        out = KICK[k]
        fatty = P['gut'][2]; far = places['gut'] + (places[j] - places['gut']) * V(lerpf(1, fatty.x, .9), lerpf(1, fatty.y, .7), lerpf(1, fatty.z, .8))
        bone_(j, far - places['root'] - away * (.26 * (1 - out) + .02), None, V(1, 1, 1) * (.2 if out <= 0 else 1))
    G = {}
    for j in order:
        par = parents[j]
        rest = places[j] - (places[par] if par else V())
        at_, tn, gr = P.get(j, (None, None, None))
        loc = Transform3D((tn or Basis()).scaled_local(gr or V(1, 1, 1)), at_ if at_ is not None else rest)
        G[j] = (G[par] * loc) if par else loc
    return G


HEADUP = 0
REST = 14
KICK = [0, 0, 0]


def mats(G):
    M = {}
    for j in order:
        t = G[j]; b = t.basis
        m = np.array([[b.x.x, b.y.x, b.z.x], [b.x.y, b.y.y, b.z.y], [b.x.z, b.y.z, b.z.z]], np.float64)
        o = np.array([t.origin.x, t.origin.y, t.origin.z]) - m @ np.array([places[j].x, places[j].y, places[j].z])
        M[j] = (m, o)
    return M


def skin(b, M):
    pts = np.array([(p.x, p.y, p.z) for p in b.points])
    out = np.zeros_like(pts)
    if not hasattr(b, 'W'):
        b.W = {}
        for j in order:
            w = np.zeros(len(pts)); b.W[j] = w
        for i, sh in enumerate(b.w):
            tot = sum(sh.values())
            for j, v in sh.items(): b.W[j][i] = v / tot
        b.W = {j: w for j, w in b.W.items() if w.any()}
    for j, w in b.W.items():
        m, o = M[j]
        out += w[:, None] * (pts @ m.T + o)
    return out


def draw(page, pose, size, yaw, at=(0, 0), move='', feet=None):
    M = mats(bend(pose, size, feet, move))
    c, s = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    R = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]]) * size * .88
    class B: pass
    for b, rim, w in ((fur, BONE, .034), (bone, INK, .014)):
        pts = skin(b, M) @ R.T + np.array([at[0], 0, at[1]])
        f = Block(); f.points = [V(*p) for p in pts]; f.colors = b.colors
        page.block(f, rim, w * size * .88 * (0.8 if size > 3 else 1), scale=size)


if __name__ == '__main__':
    from PIL import Image
    mode = sys.argv[1] if len(sys.argv) > 1 else 'views'
    if mode == 'views':
        tiles = []
        for yaw in (0, 45, 90, 135, 180, 225, 270, 315):
            p = Page(560, 480, 12); draw(p, {'tl': 4, 'tp': 4}, 5.0, yaw); tiles.append(p.finish())
        W = 4
    elif mode == 'grow':
        tiles = []
        for size in (1.05, 1.6, 2.2, 2.9, 4.0, 5.6):
            p = Page(480, 400, size * 3.0); draw(p, {}, size, 215); tiles.append(p.finish())
        W = 3
    elif mode == 'small':
        tiles = []
        for view in (13, 34, 55, 70):
            p = Page(640, 400, view * 400 / 1080); draw(p, {}, 5.0 if view > 13 else 2.0, 225 if view > 13 else 200); tiles.append(p.finish())
        W = 2
    else:
        m = mode; yaw = float(sys.argv[2]) if len(sys.argv) > 2 else 215
        rows = POSES['MOVES'][m]['drawings'] if m in POSES['MOVES'] else POSES[m]
        if isinstance(rows, dict): rows = [rows]
        if len(sys.argv) > 3: KICK = [1, 1, 1]
        tiles = []
        for k, r in enumerate(rows):
            p = Page(400, 360, 13); draw(p, dict(r), 5.0, yaw, move=m); tiles.append(p.finish())
        W = 4
    w, h = tiles[0].size
    sheet = Image.new('RGB', (w * W, h * ((len(tiles) + W - 1) // W)))
    for i, t in enumerate(tiles): sheet.paste(t, (i % W * w, i // W * h))
    sheet.save(os.path.join(HERE, 'pv_%s.png' % mode))

