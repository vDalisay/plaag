"""Build The wick. The SVG is a still of a 53-second Candle."""
from pathlib import Path
from random import Random
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

ROOT = Path(__file__).resolve().parents[1]
INK, VELLUM, RUBRIC = '#211812', '#f4e3bf', '#9c3025'
out = []

def group(x, y, name, kind='gauge', extra=''):
    out.append(f'<g transform="translate({x} {y})" data-box="{name}" data-group="{kind}" {extra}>')

def end():
    out.append('</g>')

def shape(d, color=INK, rim=2):
    if rim:
        out.append(f'<path d="{d}" fill="{VELLUM}" stroke="{VELLUM}" stroke-linejoin="round" stroke-width="{2*rim}"/>')
    out.append(f'<path d="{d}" fill="{color}"/>')

def numerals(x, baseline, value, cap, name):
    """Round four's Palatino pen outlines, with a restrained tilt per sort."""
    with TTFont('C:/Windows/Fonts/palabi.ttf') as font:
        glyphs = font.getGlyphSet()
        size = cap / font['OS/2'].sCapHeight
        group(x, baseline, name, 'num', f'data-cap="{cap}"')
        hand = Random(value)
        advance = 0
        for char in value:
            glyph = glyphs[font.getBestCmap()[ord(char)]]
            pen = SVGPathPen(glyphs)
            glyph.draw(pen)
            out.append(f'<g transform="translate({advance:.2f} {hand.uniform(-.3,.3):.2f}) rotate({hand.uniform(-1.5,1.5):.2f}) scale({size} {-size})">')
            shape(pen.getCommands(), rim=2.2/size)
            end()
            advance += glyph.width*size + .7
        end()

# The unburnt wick has weight. A thin ash trace preserves the full duration.
flame_x = 1920 * 53 / 120
group(0, 0, 'Unburnt wick')
shape(f'M0 16 Q240 15 446 16 T{flame_x} 16 L{flame_x} 20 Q610 19.5 415 20 L0 20Z', rim=2)
end()
group(flame_x, 0, 'Ash trace')
# A hairline gives the player a far endpoint without another row of ticks.
shape('M0 17 H1072 V18 H0Z', rim=2)
end()

# Three sets of four, thin uncut positions at the end. Vigilance is the eyelid.
for i in range(12):
    x = 56 + 8*i + (i//4)*4
    group(x, 18, f'Outcry score {i+1}')
    shape('M-3 8 L-.5 -.5 3 -2 1 5Z' if i < 9 else 'M-1 4 L0 0 2 0 1 4Z', rim=1.7)
    end()
group(24,18,'Wary half-open eye')
shape('M-1 1 Q8 -7 18 -4 L24 -1 Q13 9 2 4 Z',rim=2)
shape('M3 1 Q10 -2 20 -2 Q13 3 6 3 Z',VELLUM,0)
shape('M10 -2 L15 -3 Q15 3 12 4 Q10 3 10 -2Z',rim=0)
end()

group(flame_x,19,'Candle flame')
shape('M-9 5 Q-11 -.5 -7 -8 Q-6 -4 -4 -5 Q-4 -13 7 -16 Q4 -12 9 -12 Q13 -14 15 -16 Q16 -10 8 -4 Q4 0 4 4 Q3 10 -3 10 Q-7 9 -9 5Z',rim=2.3)
shape('M-5 5 Q-6 1 -2 -3 Q0 -5 0 -8 Q3 -7 4 -9 Q4 -4 1 -1 Q-2 2 -1 6Z',VELLUM,0)
end()
numerals(flame_x-32,61,'0:53',28,'Candle')

# A small woodcut head and its pulse share one contour at the cut neck.
group(920,31,'Rat-catcher')
shape('M1 12 L7 7 Q5 1 14 1 L22 0 Q28 0 28 8 L30 11 27 16 24 20 25 24 31 28 30 30 11 30 9 28 14 23 14 21 Q8 23 8 19 L6 18 7 16 3 15 6 12Z',rim=2)
shape('M3 11 Q16 4 26 8 Q15 8 6 12Z M9 13 L17 11 13 14 10 14 8 16Z M11 20 Q17 19 20 15 Q18 20 12 21Z',VELLUM,0)
end()
group(950,57,'Infection scale')
shape('M0 -1.5 L100 -.5 100 -3 102 -4 102 2 0 2Z',rim=2)
end()
group(946,57,'Bubo and infection at 23 percent','redmark')
shape('M-5 -2 Q-6 -6 -2 -7 Q2 -8 3 -4 Q6 -5 7 -2 L27 -1.7 27 1.4 4 1.7 Q1 4 -2 3 Q-5 3 -5 -2Z',RUBRIC,1.5)
shape('M-2 -4 l2 -1 -1 2 -2 1Z',VELLUM,0)
end()

# One census counter. An event occupies the adjacent space only while fresh.
group(24,41,'Colony rat')
shape('M0 15 Q7 12 9 8 Q9 3 12 4 Q15 4 15 7 Q25 0 30 4 Q36 7 31 13 Q40 17 45 9 Q45 20 31 16 L26 15 27 18 22 17 21 14 Q17 13 13 16 L9 18 7 18 9 15 Q5 17 0 16Z',rim=2)
shape('M10 10 l3 -1 -2 2Z M22 6 Q29 3 30 8 Q27 5 24 10Z',VELLUM,0)
end()
numerals(75,61,'511',20,'Adults')
numerals(127,52,'+4',17,'Pups just born')

# Currency pickup variants occupy the pup popup's slot, briefly on collection.
out.append('<defs>')
for title, total, d in [
    ('Pestilence','11','M2 12 L0 16 1 9 5 7 Q7 0 12 2 L14 5 13 9 17 11 14 12 12 10 10 13 13 17 10 16 8 13 5 14 3 18 2 18Z'),
    ('Bones','13','M1 12 Q0 8 4 9 L6 10 13 4 Q12 0 15 0 L17 2 Q21 1 20 5 Q19 8 16 7 L8 13 Q9 18 5 17 L3 15 Q0 16 1 12Z')]:
    out.append(f'<g id="pickup-{title.lower()}"><path fill="{VELLUM}" stroke="{VELLUM}" stroke-width="4" d="{d}"/><path fill="{INK}" d="{d}"/>')
    # Only the active instance is tagged for on-screen contrast.
    start = len(out)
    numerals(25,18,total,17,title)
    out[start] = '<g transform="translate(25 18)">'
    end()
out.append('</defs>')

# Under the Lead Rat, health is a single splayed row of ribs.
for i in range(8):
    group(933+i*7.7,563, f'Health rib {i+1}', 'gauge' if i<6 else 'redmark')
    shape('M-2 -3 Q5 -1 3 4 Q2 7 -3 8 Q1 3 0 1Z' if i<6 else 'M-1 -2 L3 -1 1 2 3 2 -2 8 -1 4 -3 4Z',INK if i<6 else RUBRIC,2.4)
    end()

for x,name,d in [(921,'Surge','M1 8 L9 5 12 5 25 0 21 6 11 9 3 12 0 11Z'),
                  (948,'Raid','M1 9 L9 5 12 5 22 -1 23 3 21 8 18 7 16 10 13 9 10 11 3 13 0 12Z'),
                  (975,'Hide','M0 9 L9 6 12 6 Q22 7 23 -4 Q29 6 18 10 L10 10 3 13 0 12Z')]:
    group(x,574,name+' lancet')
    shape(d,rim=1.8)
    shape('M3 9 L9 7 8 9 3 10Z',VELLUM,0)
    if name=='Raid':
        shape('M16 3.8 L21.5 .5 22 3 20.5 6.7 18 6 16 8Z',VELLUM,0)
    end()

html = """<!doctype html><html lang="en"><meta charset="utf-8"><title>The wick</title>
<style>*{box-sizing:border-box}html,body{margin:0;width:1920px;height:1080px;overflow:hidden}
#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
<body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="The wick. Candle 0:53. Outcry 9 of 12, Wary. Colony 511, four Pups born. Rat-catcher infection 23 percent. Lead Rat health 6 of 8. Surge and Hide ready, Raid 40 percent recovered.">
""" + '\n'.join(out) + '</svg></body></html>'
(ROOT/'design_6.html').write_text(html, encoding='utf-8')
