"""Build Tall Wick, a two-ink, path-only HUD for a 1920 x 1080 frame."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INK, BONE, RED = '#191512', '#fff1cf', '#98291f'
out = []

def group(x, y, name, kind='gauge', scale=1, cap=None):
    size = f' data-cap="{cap:g}"' if cap else ''
    out.append(f'<g transform="translate({x} {y}) scale({scale})" data-box="{name}" data-group="{kind}"{size}>')

def end():
    out.append('</g>')

def cut(d, fill=INK, rim=0):
    # Separate impressions keep the pale keyline outside counters in every renderer.
    if rim:
        out.append(f'<path d="{d}" fill="{BONE}" stroke="{BONE}" stroke-width="{2*rim}" stroke-linejoin="round" fill-rule="evenodd"/>')
    out.append(f'<path d="{d}" fill="{fill}" fill-rule="evenodd"/>')

# A single cut alphabet in a 30-unit em. The sharp terminals and clipped
# shoulders recur on the rat's back, the flame and the Exterminator's cap.
glyph = {
    '0': (21,'M0 17 Q0 6 6 2 L13 0 19 3 Q23 10 20 21 L15 28 8 30 2 27 Z M6 18 Q6 25 9 26 L12 25 Q17 19 15 9 L13 5 10 5 Q6 10 6 18 Z'),
    ':': (6,'M1 8 L5 7 6 11 2 13 0 11 Z M1 22 L5 21 6 25 2 27 0 25 Z'),
    '5': (20,'M4 1 L20 0 17 6 7 6 6 12 Q14 8 19 14 Q23 21 16 27 L8 30 2 29 0 23 3 21 6 25 Q10 28 14 22 Q17 15 11 15 L3 18 1 16 Z'),
    '3': (19,'M0 6 Q4 -1 13 0 L18 3 18 8 11 14 Q18 13 19 19 Q20 25 12 29 L5 30 0 28 0 24 3 22 7 26 Q13 26 13 20 Q12 16 6 17 L5 15 12 8 12 5 8 4 2 9 Z'),
    '1': (13,'M0 6 L8 1 11 0 10 24 11 26 14 27 13 29 0 30 0 28 5 25 5 7 1 9 Z'),
    '+': (18,'M7 6 L11 5 11 13 18 12 17 16 11 17 10 24 6 25 7 17 0 18 0 14 7 13 Z'),
    '4': (20,'M12 1 L18 0 16 17 20 16 19 21 16 21 16 26 19 27 18 29 6 30 6 28 10 26 11 22 0 23 0 19 Z M5 17 L11 17 13 7 Z'),
}

def lettering(x, y, s, scale, name):
    group(x,y,name,'num',scale,30*scale)
    shapes = []
    pos = 0
    for char in s:
        width, d = glyph[char]
        shapes.append((pos,d))
        pos += width + (3.4 if scale > 1 else 4.1)
    for offset,d in shapes:
        out.append(f'<g transform="translate({offset:.2f} 0)">')
        cut(d,rim=3.0/scale)
        if scale > 1:
            # Fine skew cuts follow the stress of the large printed curves.
            gouge = {
                glyph['0'][1]: 'M2.3 14 Q3 8 7 4 L4.5 9Z',
                glyph['5'][1]: 'M4.6 3.2 L14.5 2.2 7.8 3.8Z',
                glyph['3'][1]: 'M14.4 18.5 Q16.4 20.6 14 24 L15 21Z',
            }.get(d)
            if gouge:
                cut(gouge,BONE)
        end()
    end()

# Timer zero doubles as a candle cup, with its own flame cut.
lettering(879,49,'0:53',2.14,'Candle 0:53')
group(893,17,'Burning wick',scale=1.5)
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=2.4)
cut('M5 17 Q5 14 9 10 L8 14Z',BONE)
end()

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(851,123,'Rat-catcher',scale=1.52)
cut('M0 12 4 9 6 8 7 4 Q10 0 16 -1 L21 0 25 3 26 8 29 10 28 12 25 13 25 18 21 24 24 27 31 31 29 34 6 33 10 28 14 25 13 22 9 23 7 21 8 18 4 17 7 13Z',rim=1.9)
cut('M2 11 Q14 5 25 8 L26 10 Q16 8 2 12Z M9 13 L19 11 15 13 12 13 10 15 8 16Z M9 18 L14 17 11 19 9 19Z M11 21 L19 16 17 20 14 22Z M13 30 L21 25 23 26 16 30Z',BONE)
cut('M8 7 Q10 2 14 2 L12 3 10 6Z M19 2 L22 4 23 7 21 6Z M24 28 L27 31 23 30Z',BONE)
end()
group(872.28,154.92,'Neck bubo','redmark',1.52)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(908,150,'Infection track',scale=1.48)
cut('M0 0 L105 -1 111 0 109 4 1 5Z',rim=2.3)
cut('M2 1.4 L107 .4 106 2.8 2 3.5Z',BONE)
end()
group(908,150,'Infection 23 percent','redmark',1.48)
cut('M1 0 L26 -.25 24.6 4.65 1 4.95Z',RED)
end()

# Eight paired banks echo the Lead Rat's rib cage, with a snapped tip at loss.
group(919,565,'Six sound ribs',scale=1.52)
for x, y, length in [(0,2,9), (6.2,.7,10.5), (12.8,-.4,12), (19.8,-1,12.5),
                     (28.2,-1,12.5), (35.2,-.4,12)]:
    cut(f'M{x} {y} q4.6 .8 4.9 4.5 q-.1 3.8 -4.8 {length-4.5} l-1.6 .6 q3.1 -6 2.5 -8.2Z',rim=1.5)
end()
group(984.06,565,'Two lost ribs','redmark',1.52)
for x, y in [(0,.7), (6.4,2)]:
    cut(f'M{x} {y} q3.5 .4 4.3 3.5 l-1.1 3.4 -1.7 -.8 -1.6 1 .8 -3.1Z',RED,1.6)
end()

# Colony and birth pulse share a line above the threshold warning.
group(40,927,'Colony rat',scale=1.65)
# Keep the rounded back and low snout of the parent block. A tapered
# tail, nicked feet and open ear distinguish the rat from a flea.
cut('M-1 19 L3 17 7 13 10 11 Q9 5 12 4 Q16 2 17 8 L18 9 Q23 3 29 5 Q35 5 36 13 Q42 18 46 12 Q49 9 47 5 Q53 13 46 17 Q41 20 35 17 L32 20 36 22 35 24 29 23 25 21 18 21 14 24 9 24 12 20 6 21 2 21 Z',rim=2.2)
cut('M15 17 L20 13 17 17Z M3 19 L9 17 6 19Z M6.5 14 L10.5 11.8 10.1 15 7.3 15.9Z M12 10 Q10.8 6.7 13 6 Q15 5 15 8.5 L13.5 10.5Z M20 12 Q23 6 29 7 L24 9Z M24 18 Q27 13 31 14 L29 16Z',BONE)
end()
lettering(135,927,'511',1.28,'Adult count')
lettering(218,918,'+4',.96,'Birth pulse')
group(58,979,'Wary half-open eye in bell',scale=1.40)
cut('M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z',rim=2.2)
cut('M6 16 Q15 9 22 14 Q15 21 6 16Z',BONE)
cut('M13 13 L17 12 17 15 15 17 13 16Z')
end()
group(135,994,'Outcry nine of twelve',scale=1.62)
for i in range(12):
    x=(i%4)*4.8 + (i//4)*24
    cut(f'M{x} 11 l1 -10 3 -1 -1 10Z' if i<9 else f'M{x} 11 l.6 -3 3 -1 -.6 3Z',rim=1.75)
end()

html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Tall Wick</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Tall Wick run HUD">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_1.html').write_text(html, encoding='utf-8')
