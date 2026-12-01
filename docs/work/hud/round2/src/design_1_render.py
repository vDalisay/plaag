"""Set the Parish Ledger in screen coordinates shared by SVG and Pillow."""
from pathlib import Path
from html import escape
from PIL import Image, ImageDraw, ImageFont

root = Path(__file__).resolve().parents[1]
frame = Image.open(root.parent / "frame_nohud.png").convert("RGBA")
scale = 3
layer = Image.new("RGBA", (1920 * scale, 1080 * scale))
draw = ImageDraw.Draw(layer)
svg = []
ink = "#2c2018"
paper = "#d4b995"
red = "#773b30"


def text(x, y, value, size=19, *, italic=False, end=False, color=ink):
    face = "constani.ttf" if italic else "constan.ttf"
    font = ImageFont.truetype("C:/Windows/Fonts/" + face, size * scale)
    draw.text((x * scale, y * scale), value, font=font,
              anchor="rs" if end else "ls", fill=color,
              stroke_width=2, stroke_fill=paper)
    anchor = "end" if end else "start"
    style = "italic" if italic else "normal"
    svg.append(f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-size="{size}" '
               f'font-style="{style}" fill="{color}">{escape(value)}</text>')
    return font.getlength(value) / scale


def heading(x, y, label):
    x += text(x, y, label[0], 18) + 1
    for letter in label[1:].upper():
        x += text(x, y, letter, 14) + 1


def line(x, y, u, v, color="#735b45", width=0.7):
    draw.line((x*scale, y*scale, u*scale, v*scale), fill=color,
              width=max(1, round(width*scale)))
    svg.append(f'<path d="M{x} {y}L{u} {v}" stroke="{color}" stroke-width="{width}"/>')


def amount(x, right, y, label, value):
    text(x, y, label)
    text(right, y, value, 21, end=True)


heading(32, 38, "District")
text(277, 38, "Anno 1347", 16, italic=True, end=True)
text(31, 70, "The Market Square", 28)
line(32, 80, 277, 80)
text(32, 111, "Candle")
text(217, 111, "0:53", 28, end=True)
text(277, 111, "/ 2:00", 18, end=True)
amount(32, 277, 139, "Outcry", "9 / 12")
text(32, 166, "Vigilance")
text(277, 166, "Wary  ·  II / IV", 19, end=True, italic=True)

heading(1556, 30, "Exterminator")
text(1555, 60, "The Rat-catcher", 25)
text(1888, 60, "Infection 23%", 21, italic=True, end=True, color=red)
line(1556, 70, 1888, 70)

heading(32, 796, "Colony")
line(32, 803, 282, 803)
amount(32, 282, 870, "Lead Rat", "6 / 8")
for i in range(8):
    x = 138 + 8*i
    line(x, 869, x+2.5, 857, ink, 1.7)
line(182, 866, 200, 860, ink, 1.7)
amount(32, 145, 826, "Adults", "511")
amount(168, 282, 826, "Pups", "+4")
amount(32, 145, 848, "Pestilence", "11")
amount(168, 282, 848, "Bones", "13")

heading(320, 796, "Abilities")
line(320, 803, 574, 803)
for y, name, key, state in [(826,"Surge","hold Left Mouse","ready"),
                             (848,"Raid","E","40%"),
                             (870,"Hide","E","ready")]:
    text(320, y, name)
    text(388, y, key, 16, italic=True)
    text(574, y, state, 19, end=True)

html = """<!doctype html>
<html lang="en"><meta charset="utf-8"><title>The Parish Ledger</title>
<style>
body { margin:0; width:1920px; height:1080px; overflow:hidden; background:url(../frame_nohud.png) no-repeat }
svg { display:block; font-family:Constantia,serif; font-variant-numeric:oldstyle-nums }
text { stroke:#d4b995; stroke-width:1.33px; stroke-linejoin:round; paint-order:stroke fill }
</style>
<body><svg width="1920" height="1080" xmlns="http://www.w3.org/2000/svg" role="img" aria-labelledby="title">
<title id="title">The Parish Ledger</title>
"""
(root / "design_1.html").write_text(html + "\n".join(svg) + "\n</svg></body></html>\n", encoding="utf-8")
frame.alpha_composite(layer.resize(frame.size, Image.Resampling.LANCZOS))
frame.convert("RGB").save(root / "design_1.png")


