"""Build The Rat's Own Mark, a two-ink, path-only HUD for a 1920 x 1080 frame."""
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
        cut(d,rim=3.2/scale)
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
lettering(880,48,'0:53',2.08,'Candle 0:53')
group(891,17,'Burning wick',scale=1.5)
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=2.4)
cut('M5 17 Q5 14 9 10 L8 14Z',BONE)
end()

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(869,121,'Rat-catcher',scale=1.48)
cut('M1 12 6 8 6 5 Q10 -1 19 0 L23 2 26 9 28 11 25 13 24 19 21 23 23 27 30 31 27 33 8 32 12 28 15 25 14 22 9 22 7 20 8 17 4 16 7 12Z',rim=2.2)
cut('M8 6 Q11 1 18 2 L13 3Z M3 11 Q13 5 24 8 L25 10 Q16 8 3 12Z M9 13 L18 11 13 14 11 14 8 16 12 16 9 18 13 18 18 15 Q15 21 10 20 L9 19 10 17 6 16Z M14 29 L21 25 22 26 16 30Z',BONE)
end()
group(889.72,152.08,'Neck bubo','redmark',1.48)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(908,156,'Infection track',scale=1.30)
cut('M0 0 L105 -1 111 0 109 4 1 5Z',rim=2.3)
cut('M1 1 L108 0 107 3 2 4Z',BONE)
end()
group(908,156,'Infection 23 percent','redmark',1.30)
cut('M0 0 L25.5 -.4 24.5 4.7 0 5Z',RED,1.9)
end()

# Place the shoulders below the Lead Rat, open around the point of play.
for side, direction in [('Left', -1), ('Right', 1)]:
    group(960,593,side + ' rib roots')
    out.append(f'<g transform="scale({direction} 1)">')
    cut('M13 -6 Q39 -2 65 -14 L63 -10 Q46 1 17 4Z',rim=2.1)
    end()
    end()
    for i, (x, y, depth) in enumerate([(25,0,20),(37,-2,18),(49,-5,17),(61,-10,14)]):
        lost = side == 'Right' and i >= 2
        group(960+direction*x,593+y,side + ' rib ' + str(i+1),'redmark' if lost else 'gauge')
        out.append(f'<g transform="scale({direction} 1)">')
        path = (f'M-3 -3 Q5 -4 6 2 Q7 {depth-4} -1 {depth} L-5 {depth+1} '
                f'Q1 {depth-8} 0 4Z')
        if lost:
            path = 'M-3 -3 Q6 -4 6 2 L5 9 2 7 -2 12 0 4Z'
        cut(path, RED if lost else INK, rim=1.8)
        end()
        end()

group(936,556,'Outcry bell',scale=1.6)
cut('M0 27 3 23 Q3 10 10 7 L11 4 14 2 17 3 18 6 Q26 9 26 22 L30 26 30 28 1 30Z M11 31 L20 30 Q19 37 13 34Z',rim=1.9)
cut('M3 27 Q14 24 25 25 L27 26 Q14 26 3 28Z M13 5 L15 4 15 6 13 7Z',BONE)
end()
group(952,568.5,'Outcry 9','num',0.86,25.8)
cut('M1 6 L5 2 11 0 16 2 19 6 19 13 Q18 24 8 30 L3 29 9 23 13 16 9 18 4 17 1 14 0 10Z M6 9 L6 12 8 14 11 13 14 10 14 6 12 4 9 5Z',BONE)
end()
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>The Rat's Own Mark</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Candle 0:53. Rat-catcher Infection 23 percent. Lead Rat health six of eight. Outcry nine of twelve.">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_6.html').write_text(html, encoding='utf-8')



