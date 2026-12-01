"""Build The Crown, a two-ink, path-only HUD for a 1920 x 1080 frame."""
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
        cut(d,rim=2.3/scale)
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
lettering(870,50,'0:53',2.30,'Candle 0:53')
group(881,18,'Burning wick',scale=1.48)
cut('M3 22 Q-2 17 2 11 L8 4 9 -2 Q11 1 11 6 L14 3 Q17 11 11 16 L7 21 6 25 3 25Z',rim=1.9)
cut('M4 20 Q2 16 5 12 L9 7 8 11 Q5 15 6 16 L9 13 7 17Z',BONE)
end()

# The lifted back sweeps towards the wick. The last two ribs break short.
group(682,72,'Rib cage spine')
cut('M0 19 Q31 1 77 0 Q113 -2 151 10 L159 16 Q112 6 79 7 Q35 8 4 22Z',rim=2.7)
cut('M22 13 Q51 1 86 3 Q50 5 22 13Z',BONE)
end()

ribs = [(12,13,26),(28,7,37),(46,3,44),(64,1,47),
        (85,1,44),(103,2,37),(122,5,23),(140,9,17)]
for i,(x,y,depth) in enumerate(ribs):
    lost = i >= 6
    group(682+x,72+y,'Rib '+str(i+1),'redmark' if lost else 'gauge')
    if lost:
        cut(f'M-4 0 L2 -2 Q14 3 12 12 L7 {depth} 3 {depth-4} 0 {depth-2} 4 9Z',RED,2.4)
    else:
        cut(f'M-5 1 L0 -2 Q14 4 13 14 Q11 {depth-7} 1 {depth} L-2 {depth+1} Q4 {depth-12} 4 14 Q5 8 -5 1Z',rim=1.85)
        cut(f'M1 3 Q9 6 9 14 L7 10Z M6 {depth-9} L8 {depth-16} 9 {depth-18}Z',BONE)
    end()
group(1063,68,'Colony rat',scale=1.66)
cut('M-3 20 L2 17 7 12 10 10 10 5 Q13 1 17 4 L18 7 Q24 3 30 4 Q38 5 38 14 Q37 18 34 19 L38 22 35 23 29 21 24 21 19 23 15 23 18 19 13 19 8 22 4 22 7 19 1 21 -2 22Z M34 10 Q37 6 41 11 C48 19 49 14 49 9 Q52 16 48 17 Q45 19 40 14 Q36 10 34 13Z',rim=1.65)
cut('M-1 19 L5 16 3 18Z M6 13 L9.5 12 8.5 14 6 14.5Z M12 7 Q12 4 15 5 L16 7 13 10Z M16 12 L20 8 18 11Z M19 12 Q23 6 29 6 Q24 7 21 11Z M24 10 L28 7 32 7 28 8Z M25 19 Q29 13 34 14 L31 15 29 19Z M12 17 L17 14 14 17Z',BONE)
end()
lettering(1170,68,'511',1.32,'Adult count')
lettering(1250,49,'+4',.84,'Birth pulse')

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(868,135,'Rat-catcher',scale=1.42)
cut('M-2 12 4 9 5 5 Q10 -2 18 -1 L23 1 26 8 29 10 25 13 24 18 21 22 23 26 31 30 28 33 7 32 11 28 15 25 14 22 9 23 6 21 7 18 3 17 7 12Z',rim=1.75)
cut('M0 11 Q13 5 25 8 L25 10 Q15 8 0 12Z M6 7 L9 3 14 2 10 4Z M11 5 Q15 1 19 2 L16 3Z M10 13 L18 11 13 14 11 14 8 16 12 16 9 18 13 18 18 15 Q15 21 10 21 L8 20 9 18 6 17Z M18 14 Q22 10 22 14 L19 18 20 14Z M15 25 L18 20 17 24Z M13 30 L21 25 22 26 16 30Z M19 30 L23 27 24 28Z',BONE)
end()
group(888,165,'Neck bubo','redmark',1.42)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(922,160,'Infection track')
cut('M0 0 L115 -1 127 0 124 5 1 6Z',rim=2.3)
cut('M1 1 L124 .4 122 3 2 4Z',BONE)
end()
group(922,160,'Infection 23 percent','redmark')
cut('M0 0 L29.2 -.4 27.5 5.6 0 6Z',RED,1.9)
end()

html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>The Crown</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="The Crown run HUD">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_3.html').write_text(html, encoding='utf-8')

