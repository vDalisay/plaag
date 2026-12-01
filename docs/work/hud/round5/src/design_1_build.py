"""Build Corners, whispered as a single engraved SVG over the run frame."""
from pathlib import Path
from random import Random

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.ttLib import TTFont


ROOT = Path(__file__).resolve().parents[1]
INK, IVORY, RED = "#1a1510", "#f7eacf", "#94281f"
out = []


def begin(x, y, name, kind="gauge", extra=""):
    out.append(f'<g transform="translate({x} {y})" data-box="{name}" data-group="{kind}" {extra}>')


def end():
    out.append("</g>")


def shape(d, fill=INK, rim=0):
    # Two impressions keep the whole boundary visible in Chrome and librsvg.
    if rim:
        out.append(f'<path d="{d}" fill="{IVORY}" stroke="{IVORY}" stroke-width="{2*rim}" stroke-linejoin="round"/>')
    out.append(f'<path d="{d}" fill="{fill}"/>')


def cut(d, width=1, color=IVORY):
    out.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>')


def number(x, y, value, height, name):
    # Set each impression separately, like the hand-set Palatino in round four.
    with TTFont("C:/Windows/Fonts/palabi.ttf") as font:
        glyphs = font.getGlyphSet()
        scale = height / font["OS/2"].sCapHeight
        begin(x, y, name, "num", f'data-cap="{height}" aria-label="{value}"')
        hand = Random(value)
        advance = 0
        letters = []
        for ch in value:
            glyph = glyphs[font.getBestCmap()[ord(ch)]]
            pen = SVGPathPen(glyphs)
            glyph.draw(pen)
            transform = (f'translate({advance:.2f} {hand.uniform(-.35,.35):.2f}) '
                         f'rotate({hand.uniform(-1.3,1.3):.2f}) scale({scale} {-scale})')
            letters.append((transform, pen.getCommands()))
            advance += glyph.width*scale + .5
        for edge in (True, False):
            for transform, d in letters:
                out.append(f'<g transform="{transform}">')
                if edge:
                    shape(d, IVORY, 2.45/scale)
                else:
                    shape(d)
                end()
        end()


# The opened rat faces the counter. Back, ears and curled tail are a single impression.
begin(37, 39, "Colony rat")
shape("M1 4 C-2 17 10 23 22 17 C26 15 28 12 33 11 C39 3 51 3 62 6 Q70 9 77 10 "
      "C76 3 80 0 84 3 Q87 5 85 10 Q91 10 94 15 L104 21 Q101 25 95 25 "
      "L84 25 Q82 28 78 28 L80 30 88 31 84 32 89 33 79 32 75 32 72 27 Q60 26 52 27 "
      "L45 27 39 31 46 32 43 33 47 34 36 33 31 32 Q31 28 37 23 Q31 22 29 17 "
      "Q23 19 18 21 C6 24 -3 16 1 4Z", rim=2.3)
shape("M34 14 Q44 4 58 7 Q69 9 76 13 L73 23 Q57 27 40 23 Q35 22 34 18Z", IVORY)
cut("M79 9 Q78 3 82 4 Q85 5 81 10 M92 17 l2 -.4 M96 23 l5 -1.5", 1.3)
cut("M30 16 Q21 23 13 21 M32 16 q1 -6 8 -8 M33 20 q0 -6 7 -10", .85)
shape("M77 13 Q83 10 90 14 Q85 12 82 15 Q80 19 78 20 Q81 16 77 13Z "
      "M87 22 Q94 21 100 21 Q96 23 90 23Z M90 16 Q93 13 95 17 L92 18Z", IVORY)
shape("M92 15.1 q1 -.5 1.1 .7 l-1 1Z")
cut("M91 22 l-8 2.4 M94 21 l-6 2 M77 11 l-3 -1.5 M67 9 l-5 -2", .7)
end()
for name, indices, color in [("Six sound ribs", range(6), INK), ("Two lost ribs", range(6,8), RED)]:
    begin(37, 39, name, "redmark" if color == RED else "gauge")
    for i in indices:
        x = 38 + i*4.85
        y = 12 - (2 if 1 <= i <= 4 else 0)
        shape(f"M{x} {y} q3.6 1.3 4 5.4 q-.1 4.5 -4.3 6.5 q3 -6.2 -.8 -10.3Z", color)
    end()
number(148, 65, "511", 23, "Adults")
number(203, 54, "+4", 18, "Pup birth")


# Flea in lateral view: armoured abdomen, small head, and the long jumping femur.
begin(1825, 37, "Pestilence flea")
shape("M1 17 Q0 8 6 4 Q14 -2 21 3 Q25 4 24 10 Q31 9 31 15 L27 17 24 15 "
      "L21 18 25 24 28 25 24 26 18 20 15 21 17 26 13 30 14 25 11 22 "
      "L7 22 3 30 -2 32 1 28 4 19Z", rim=2.2)
shape("M2 14 Q2 7 10 4 Q5 8 5 14Z M6 16 Q6 7 15 5 Q10 8 9 15Z "
      "M11 16 Q12 8 19 7 Q15 10 14 15Z M4 19 Q9 15 17 14 L9 19Z",IVORY)
cut("M17 18 l5 -6 M26 13 l1 -.4 M5 21 l-2 5", 1.2)
end()
number(1862, 64, "11", 22, "Pestilence")


begin(892, 24, "Candle")
shape("M7 18 Q2 14 5 8 Q8 4 10 -2 Q10 3 13 7 Q17 14 10 18 L10 21 "
      "Q18 19 18 24 L17 53 Q18 57 20 57 Q15 61 2 58 L4 54 3 25 Q2 20 8 21Z", rim=2.45)
shape("M8 16 Q6 13 9 7 Q8 12 11 13Z M5 23 Q9 25 15 22 Q14 25 11 26 L10 32 Q7 34 8 28Z", IVORY)
end()
# A three-quarter tally is wax scored in three bands of four. Short nicks are unfilled.
begin(892, 24, "Outcry nine of twelve")
for i in range(12):
    column, row = divmod(i, 4)
    x, y = 5.5 + 4.5*column, 35 + row*4.8
    cut(f"M{x} {y+2.4} l{1.8 if i < 9 else .4} {-2.6 if i < 9 else -.45}", 1.2)
end()
begin(892, 24, "Wary half-open eye")
shape("M2 57 Q10 49 19 56 Q12 62 2 57Z", rim=1.6)
shape("M5 56.9 Q9 53.9 15.8 55.8 Q10 59 5 56.9Z", IVORY)
shape("M9 55 h3 l-1 3 h-1Z")
end()
number(920, 63, "0:53", 36, "Candle time")


# Pivoted lancets double as the short underline beneath the time.
for i, (name, blade) in enumerate([
    ("Surge ready", "L26 -4 Q22 2 13 3"),
    ("Raid forty percent", "L24 -6 26 -5 25 1 13 4.5"),
    ("Hide ready", "Q20 2 24 -7 Q26 1 20 4 Q17 6 14 4")
]):
    begin(922+i*31, 76, name)
    shape("M0 3 Q0 .5 3 .3 L11 -1.5 13 0 "+blade+" L11 4.6 2 6 Q0 6 0 3Z",rim=2.3)
    cut("M3 3.2 l3.2 -.65 M11.4 1.6 l.4 -.2", .85)
    if i == 1:
        shape("M17.9 -1.3 L24 -4.5 24.7 -4.1 24 .1 17.9 1.9Z", IVORY)
    end()


# Boss progress starts at the infected neck and runs along a fine, tapered rule.
begin(905, 89, "Rat-catcher profile")
shape("M1 10 L5 7 Q4 0 12 0 Q19 -1 23 7 L24 9 20 11 Q21 16 18 19 L20 24 "
      "26 29 Q19 31 6 28 L12 23 12 19 Q7 20 6 17 L3 17 5 12 0 12Z", rim=2)
shape("M3 10 Q10 6 19 7 L21 8.3 Q13 7 3 11Z M6 13 Q11 10 16 11 L12 13 "
      "9 13 10 14 7 15 7 16 10 16 Q14 16 17 13 Q14 18 8 18Z", IVORY)
cut("M11 26 l4 -4 M17 26 l3 -1 M6 7 q1 -4 5 -5",1)
end()
begin(905,89,"Infected bubo","redmark")
shape("M12 20 Q12 17 15 17 Q18 17 18 20 Q19 22 17 23 Q12 25 12 20Z",RED,1.2)
end()
begin(935,108,"Infection scale")
shape("M0 0 Q35 -.8 66 -.5 L82 .2 Q77 1.6 62 1.8 L0 2.4Z",rim=2.25)
end()
begin(935,108,"Infection 23 percent","redmark")
shape("M0 -1.4 Q7 -2 18.9 -1.1 L18.8 2.4 Q10 2.8 0 2.3Z",RED,1.65)
end()

svg = '<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">' + "".join(out) + "</svg>"
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Corners, whispered</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}
#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div>""" + svg + "</body></html>"
(ROOT / "design_1.html").write_text(html, encoding="utf-8")
