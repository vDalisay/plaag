import math, random, re, sys
random.seed(11)
B = "#d8cfbb"

HEAD = [(10,124),(13,100),(18,84),(26,70),(36,59),(46,52),(56,48),(64,48),(71,51),(80,56),(90,62),(100,68),(107,72),(110,76),(107,80),(99,80),(90,81),(81,84),
        (92,88),(98,91),(94,94),(84,95),(74,99),(66,105),(61,113),(59,124)]
EAR = [(37,57),(31,49),(28,40),(29,31),(34,25),(40,24),(42,29),(45,27),(49,32),(51,41),(49,51),(43,53)]
TOP = [(14,92),(18,84),(26,70),(36,59),(46,52),(56,48),(64,48),(71,51),(80,56),(90,62),(100,68),(107,72),(110,76)]

def inside(p, poly):
    x, y = p; c = False; n = len(poly)
    for i in range(n):
        x1,y1 = poly[i]; x2,y2 = poly[(i+1)%n]
        if (y1 > y) != (y2 > y):
            xi = x1 + (y - y1) * (x2 - x1) / (y2 - y1)
            if x < xi: c = not c
    return c

def ytop(x):
    for (x1,y1),(x2,y2) in zip(TOP, TOP[1:]):
        if x1 <= x <= x2:
            return y1 + (y2-y1)*(x-x1)/(x2-x1)
    return TOP[0][1] if x < TOP[0][0] else TOP[-1][1]

def light_head(x, y):
    d = y - ytop(x)
    L = max(0.0, 1.0 - d/17.0)
    # cheekbone: thin catch-light running under the hollow
    dc = abs((y - (66 + (x-60)*0.22)))/2.2
    if 56 < x < 96: L = max(L, 0.7*max(0, 1-dc))
    # eye socket: deep hollow
    de = math.hypot((x-68)/8.5, (y-57)/6.0)
    if de < 1: L *= de**3
    # sunken hollow beneath the eye
    dh = math.hypot((x-64)/9, (y-63)/3.2)
    if dh < 1: L *= dh**2
    # lower jaw: faint underlight
    if y > 84: L = 0.28 if x > 70 else L*0.2
    # back of the skull falls into dark
    if x < 42: L *= max(0, (x-16)/26)
    return L

segs = []
def emit(pts, lightf, wmax, wmin=0.25, cut=0.08, polys=(HEAD,)):
    for (x1,y1),(x2,y2) in zip(pts, pts[1:]):
        mx, my = (x1+x2)/2, (y1+y2)/2
        if not any(inside((mx,my), P) for P in polys): continue
        L = lightf(mx, my)
        if L < cut: continue
        segs.append((x1,y1,x2,y2,wmin + (wmax-wmin)*L))

# head: contour lines that follow the brow and snout, with gouged breaks
y_off = 0.9
for k in range(0, 30):
    y_off += 2.3 + random.uniform(-0.25, 0.35)
    pts = []
    for i in range(0, 64):
        x = 14 + i*1.5
        sag = 1.4*math.sin((x-14)/96*math.pi)
        pts.append((x, ytop(x) - 1.4 + y_off + sag + random.uniform(-0.15, 0.15)))
    # break the line in a couple of random places
    breaks = {random.randint(4, 60) for _ in range(2)}
    pts2 = [p if i not in breaks else None for i, p in enumerate(pts)]
    run = []
    for p in pts2 + [None]:
        if p is None:
            if len(run) > 1: emit(run, light_head, 1.75)
            run = []
        else: run.append(p)

# neck and nape: wiry fur strokes along the neck, sparse, mange gaps
def light_neck(x, y):
    if y < 60: return 0
    return 0.5*max(0, 1 - abs(x - (44 - (y-60)*0.2))/13)
for k in range(0, 12):
    x0 = 22 + k*2.4 + random.uniform(-0.5, 0.5)
    t0 = random.uniform(0, 10); t1 = t0 + random.uniform(18, 44)
    pts = [(x0 + 14 - t*0.26 + random.uniform(-0.2,0.2), 60 + t) for t in [t0 + j*2 for j in range(int((t1-t0)/2))]]
    emit(pts, light_neck, 1.2)


# throat: faint underlight from the lit ground, short strokes along the throat edge
def light_throat(x, y):
    edge = 74 - (y-99)*0.55  # approx throat contour x at y
    d = edge - x
    if d < 0 or y < 96: return 0
    return 0.42*max(0, 1 - d/11)
for k in range(0, 9):
    y0 = 98 + k*2.8 + random.uniform(-0.4, 0.4)
    pts = [(46 + t, y0 + t*0.18) for t in range(0, 34, 2)]
    emit(pts, light_throat, 1.2)

# ear: thin rim light, dark hollow, sparse vein lines
def light_ear(x, y):
    return 0.9 if y < 33 else (0.45 if x < 36 else 0.15)
for k in range(0, 9):
    x0 = 30 + k*2.4
    pts = [(x0 + t*0.16, 24 + t) for t in range(0, 30, 2)]
    emit(pts, light_ear, 1.1, polys=(EAR,))

def smooth(pts, closed=False):
    # Catmull-Rom to cubic bezier
    P = pts[:]
    d = f"M{P[0][0]:.1f} {P[0][1]:.1f}"
    for i in range(len(P)-1):
        p0 = P[i-1] if i > 0 else P[i]
        p1, p2 = P[i], P[i+1]
        p3 = P[i+2] if i+2 < len(P) else P[i+1]
        c1 = (p1[0] + (p2[0]-p0[0])/6, p1[1] + (p2[1]-p0[1])/6)
        c2 = (p2[0] - (p3[0]-p1[0])/6, p2[1] - (p3[1]-p1[1])/6)
        d += f" C{c1[0]:.1f} {c1[1]:.1f} {c2[0]:.1f} {c2[1]:.1f} {p2[0]:.1f} {p2[1]:.1f}"
    return d

bg = []
for k in range(0, 40):
    y = 3 + k*3
    x = 2
    while x < 118:
        ln = random.uniform(3, 9)
        mx = x + ln/2
        if not inside((mx, y), HEAD) and not inside((mx, y), EAR) and random.random() > 0.08:
            bg.append((x, y, min(118, x+ln)))
        x += ln
bgp = '<path d="' + "".join(f"M{a:.1f} {b}H{c:.1f}" for a,b,c in bg) + f'" stroke="{B}" stroke-width="0.5" opacity="0.14"/>'

hatch = f'<g stroke="{B}" stroke-linecap="round">' + "".join(
    f'<line x1="{a:.1f}" y1="{b:.1f}" x2="{c:.1f}" y2="{d:.1f}" stroke-width="{w:.2f}"/>' for a,b,c,d,w in segs) + '</g>'

contour = f'''<g fill="none" stroke="{B}" stroke-linecap="round" stroke-linejoin="round">
<path d="{smooth(TOP[1:] + [(107,80),(99,80)])}" stroke-width="1.9"/>
<path d="{smooth([(18,84),(13,100),(10,124)])}" stroke-width="1.6"/>
<path d="{smooth([(99,80),(90,81),(81,84)])}" stroke-width="1.2"/>
<path d="{smooth([(81,84),(92,88),(98,91)])}" stroke-width="1.3"/>
<path d="{smooth([(98,91),(94,94),(84,95),(74,99),(66,105),(61,113),(59,124)])}" stroke-width="1.6"/>
<path d="{smooth(EAR[:-1])}" stroke-width="1.5"/>
<path d="M104 73 C106 74 107 75 106.5 77" stroke-width="1"/>
<path d="M60 52 L72 64" stroke-width="0.9" opacity="0.9"/>
<path d="M97 72 C105 66 112 62 124 59" stroke-width="0.6" opacity="0.75"/>
<path d="M98 74 C107 73 115 73 124 75" stroke-width="0.6" opacity="0.75"/>
<path d="M97 76 C104 80 109 85 115 93" stroke-width="0.6" opacity="0.6"/>
<path d="M93 70 C98 62 101 56 106 48" stroke-width="0.5" opacity="0.5"/>
</g>
<path d="M98.6 80 L97.6 90.5 L100.2 90 L100.8 80 Z" fill="#c4b89f" stroke="{B}" stroke-width="0.6"/>
<path d="M94.2 92.5 L95.2 85 L97.2 85.4 L96.6 92.2 Z" fill="#a89c84" stroke="{B}" stroke-width="0.5"/>
<ellipse cx="68.4" cy="57.2" rx="2.7" ry="2.1" fill="#8a2a1e"/>
<circle cx="69.3" cy="56.4" r="0.65" fill="{B}"/>'''

block = "<!--HATCH-->" + bgp + hatch + contour + "<!--/HATCH-->"
path = sys.argv[1]
s = open(path, encoding="utf-8").read()
s = re.sub(r"<!--HATCH-->.*?<!--/HATCH-->", lambda m: block, s, flags=re.S)
open(path, "w", encoding="utf-8").write(s)
print(len(segs), "segs")
