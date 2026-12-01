"""Build the On the rat study. Dimensions are screen pixels at 1920 x 1080."""
from math import cos, sin, radians
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INK, BONE, RUBRIC = "#201911", "#fff0cc", "#a52b23"
svg = []

def group(transform="", name="", kind="gauge", cap=0):
    attrs = f' transform="{transform}"' if transform else ""
    if name:
        attrs += f' data-box="{name}" data-group="{kind}"'
    if cap:
        attrs += f' data-cap="{cap}"'
    svg.append(f"<g{attrs}>")

def end():
    svg.append("</g>")

def path(d, color=INK, rim=0):
    # Two passes keep the edge identical in SVG engines without paint-order.
    if rim:
        svg.append(f'<path d="{d}" fill="{BONE}" stroke="{BONE}" stroke-width="{2*rim:.3f}" stroke-linejoin="round"/>')
    svg.append(f'<path d="{d}" fill="{color}" fill-rule="evenodd"/>')

# A small set of broad-nib figures, drawn on a 32-unit cap line.
glyphs = {
    "0": (23, "M14 0C22 -1 24 7 22 17C20 26 15 33 8 32C0 32 -1 24 1 14C3 6 8 1 14 0ZM15 3C11 2 8 9 6 18C4 26 5 30 9 29C13 30 16 22 18 13C19 7 18 3 15 3Z"),
    ":": (8, "M4 8l4 2 -2 5 -5 -1z M2 22l5 2 -2 5 -5 -2z"),
    "5": (20, "M7 1Q14 2 21 0L18 6 8 6 6 13Q13 10 17 14C23 21 15 32 7 32Q1 33 -1 28L2 24Q4 30 8 29C14 28 17 18 12 16Q8 14 3 18L2 17Z"),
    "3": (20, "M2 5Q8 -1 15 0C24 1 20 11 12 15C24 16 17 31 7 32Q0 33 -2 28L1 24Q4 32 10 28C16 23 14 16 6 18L5 16C14 12 18 3 11 3Q7 3 3 8Z"),
    "1": (15, "M2 7Q9 4 14 0L16 0 10 28 15 30 14 32 0 32 0 30 5 28 10 6 2 10Z"),
    "+": (19, "M8 9l4 -1 -1 8 8 -1 -1 4 -8 0 -1 8 -4 0 2 -8 -8 0 1 -3 8 0z"),
    "4": (22, "M16 0l4 0 -4 20 6 -1 -1 4 -6 0 -1 6 3 1 -1 2 -12 0 1 -2 4 -1 1 -6 -11 0 0 -3zM14 6 3 20l8 0z"),
}

def figures(x, baseline, value, cap, name, centered=False):
    scale = cap/32
    width = sum(glyphs[c][0]+2.7 for c in value)-2.7
    if centered:
        x -= scale*width/2
    group(f"translate({x:.2f} {baseline-cap}) scale({scale})", name, "num", cap)
    # Rim the word as a unit so neighboring strokes never erase a serif.
    advance = 0
    for char in value:
        group(f"translate({advance:.2f} 0)")
        path(glyphs[char][1], rim=2.3/scale)
        end()
        advance += glyphs[char][0]+2.7
    end()

# A running rat, cut large enough to retain the ear, hind leg and lifted tail.
group("translate(42 35)", "Colony rat")
path("M-.5 17Q5 13 9 10Q8 4 11 4Q15 3 15 8Q21 3 29 4Q35 4 36 10C42 11 48 10 51 6Q53 3 52 1Q57 6 50 11Q43 16 34 13L31 16 35 18 39 19 39 21 32 21 26 17 24 15Q19 17 15 16L11 19 6 20 7 18 10 17Q5 20 0 19L-2 18Z",rim=2)
path("M10 6q3 -1.5 2.8 2.5z M5 13.8l2.8 -2 .9 1.8 -2.4 1.1z M23 8q6 -5 10 0 -5 -1.8 -8 3.8z M26 14q2 -5 4 -4 -.2 3 -4 4z",BONE)
end()
figures(102,58,"511",22,"Adults")
figures(152,45,"+4",17,"Pups born")

# Rat-catcher profile and bubo, reduced from the slouched cap in round 4.
group("translate(878 28)", "Rat-catcher")
path("M1 14Q0 12 5 10Q4 4 11 2L19 1Q25 1 27 9L29 12 27 16 26 21 23 25 24 29 32 34Q22 38 7 34L14 28 15 24Q10 26 8 23L7 21 8 20 6 19 7 17 3 17 5 13Z",rim=2.1)
path("M3 12Q11 7 25 9L26 11Q16 9 3 13Z M8 14Q14 11 18 12L12 15 10 15 8 17 11 17 10 19 13 19 10 21Q14 23 19 17Q15 25 9 22L8 20 9 18 6 18Z M11 33L23 28 25 29 16 33Z",BONE)
group(name="Neck bubo",kind="redmark")
path("M14 25Q12.7 22.6 15.4 21.7Q16.7 19 19.3 20.7Q21.7 20.9 21.1 23.3Q23 25.8 19.4 26.9Q15.7 29.3 14 25Z",RUBRIC,1)
end()
end()
group("translate(917 47) scale(.86 1)", "Infection track")
path("M0 -2.7Q62 -2 117 -1.6L138 -.2 118 1.9Q49 1.8 0 3.2Z",rim=2)
path("M2 -1.3L118 -.7 130 -.1 118 .55 2 1.3Z",BONE)
group(name="Infection 23 percent",kind="redmark")
path("M0 -2L31.7 -2 31.7 2 0 3Z",RUBRIC)
end()
end()

group("translate(960 540)")
# The time scale follows the lower half of an ellipse. The wick ends at 53/120.
rx, ry = 97, 82
def point(t):
    angle = radians(160 - 140*t)
    return (rx*cos(angle), ry*sin(angle))
def arc(t0,t1):
    a=point(t0); b=point(t1)
    return f"M{a[0]:.2f} {a[1]:.2f}A{rx} {ry} 0 0 0 {b[0]:.2f} {b[1]:.2f}"
group(name="Candle arc")
for width,color in ((5.3,BONE),(1.2,INK)):
    svg.append(f'<path d="{arc(0,1)}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>')
for width,color in ((7,BONE),(3.3,INK)):
    svg.append(f'<path d="{arc(0,53/120)}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>')
x,y=point(53/120)
group(f"translate({x:.2f} {y:.2f})", "Live wick")
path("M0 1Q-7 -2 -3 -9L2 -15Q0 -11 3 -6Q6 -1 0 1Z",rim=1.7)
path("M0 -2Q-2 -4 0 -8L1 -5Z",BONE)
end()
end()

# Four paired ribs, as on the opened specimen. The last pair is broken.
group("translate(-74 29) rotate(38)")
for i in range(4):
    lost = i==3
    group(f"translate({i*8} 0)", f"Rib pair {i+1}", "redmark" if lost else "gauge")
    height = (7.4,9.5,9.1,7.8)[i]
    for side in (-1,1):
        group(f"scale(1 {side})")
        if lost:
            d="M0 .6Q4 2.2 4.7 4L2.5 4.9Q1.5 2.7 -.8 1.8Z M4.8 5.3Q4.2 7.8 -1.6 8.6L2.5 5.8Z"
        else:
            d=f"M-.8 .7Q5 -.1 5 4.2Q4.9 {height:.2f} -2 {height+1:.2f}Q2 {height-2:.2f} 2.2 4.2Q2.2 2.4 -.8 .7Z"
        path(d,RUBRIC if lost else INK,1.9)
        end()
    end()
end()

# The three lancets open in a fan. On Raid, only 40% of the blade is inked.
for name,x,y,angle,d in [
    ("Surge",51,36,-55,"M0 -2L21 -6Q17 0 11 1L0 2Z"),
    ("Raid",60,43,-45,"M0 -2L22 -5 17 1 0 2Z"),
    ("Hide",68,45,-30,"M0 -2Q9 0 14 -1Q17 -1 18 -7Q22 1 11 4L0 2Z")]:
    group(f"translate({x} {y}) rotate({angle})",name+" lancet")
    path("M-12 0Q-12 -2 -10 -3L1 -3 3 -1 1 3 -9 3Q-12 3 -12 0Z",rim=1.9)
    path(d,rim=1.9)
    path("M-9 0l7 -1 -5 2Z",BONE)
    if name=="Surge":
        path("M4 -1L15 -4 9 -1.2Z",BONE)
    if name=="Raid":
        path("M8.8 -2.7L19 -4 16 .3 8.8 .8Z",BONE)
    end()
figures(0,63,"0:53",32,"Candle time",centered=True)
# An eyelid acts as a shutter: the aperture indicates vigilance and the
# length of its ink wash indicates the Outcry threshold.
group("translate(0 18)", "Wary eye")
path("M-17 1Q-9 -7 1 -6.5Q9 -5 16 -1Q4 7.5 -8 4.5Z",rim=2.3)
path("M-13 1Q-3 -7 13 -1Q2 5 -13 1Z",BONE)
group(name="Outcry nine twelfths")
path("M-13 1Q-4 -5 6.5 -2.9L6.5 1.5Q-4 3.9 -13 1Z M-1 -2.2L1.3 -2.2 .4 .8 -1.6 .8Z")
end()
end()
end()
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>The Wick Below</title><style>
*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}
#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}
</style></head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="The Wick Below, a Lead Rat HUD study">"""
(ROOT/"design_5.html").write_text(html+"".join(svg)+"</svg></body></html>",encoding="utf-8")
