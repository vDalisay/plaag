"""Build Two Reads, a two-ink, path-only HUD for a 1920 x 1080 frame."""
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
                glyph['0'][1]: 'M2.3 17 Q2 9 7 4 L5 8 4 9Z M2 22 l.1 -3 .8 2Z',
                glyph['5'][1]: 'M4 4.7 L6 2.9 16.4 2.1 12.8 3.2 7.1 3.9Z M17 18 Q18.4 22 14.6 25 L16.2 22Z',
                glyph['3'][1]: 'M2.6 6.4 Q5 1.8 10.1 1.8 L6.5 3.2Z M15.1 17.4 Q18.8 21.3 13.7 25.3 L15.6 21.8Z',
            }.get(d)
            if gouge:
                cut(gouge,BONE)
        end()
    end()

# Candle and encounter share one anchor at the top centre.
lettering(875,49,'0:53',2.24,'Candle 0:53')
group(889,16,'Burning wick',scale=1.44)
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=2)
cut('M5 17 Q5 14 9 10 L8 14Z',BONE)
end()

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(863,126,'Rat-catcher',scale=1.48)
cut('M1 12 6 8 6 5 Q10 -1 19 0 L23 2 26 9 28 11 25 13 24 19 21 23 23 27 30 31 27 33 8 32 12 28 15 25 14 22 9 22 7 20 8 17 4 16 7 12Z',rim=2.2)
cut('M3 11 Q13 5 24 8 L25 10 Q16 8 3 12Z M9 13 L18 11 13 14 11 14 8 16 12 16 9 18 13 18 18 15 Q15 21 10 20 L9 19 10 17 6 16Z M14 29 L21 25 22 26 16 30Z M8.7 6.8 Q10 2.1 16 1.5 L12.5 3 11 5.2Z M23 14 L22 18.1 20.3 19.7 21.5 15.6Z',BONE)
end()
group(884,157,'Neck bubo','redmark',1.48)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(917,151,'Infection track',scale=1.25)
cut('M0 0 L105 -1 111 0 109 4 1 5Z',rim=2.3)
cut('M1 1 L108 0 107 3 2 4Z',BONE)
end()
group(917,151,'Infection 23 percent','redmark',1.25)
cut('M0 0 L25.5 -.4 24.5 4.7 0 5Z',RED,1.9)
end()

# Four swept ribs on either side leave a small cleft under the Lead Rat.
for index in range(8):
    side = -1 if index < 4 else 1
    distance = 3-index if side == -1 else index-4
    x = 960 + side*(11+13*distance)
    y = 566 - (0, 1, 4, 8)[distance]
    lost = index >= 6
    group(x,y,('Broken' if lost else 'Sound') + f' rib {index+1}', 'redmark' if lost else 'gauge')
    out.append(f'<g transform="scale({side} 1)">')
    if lost:
        cut('M4 0 Q9 3 7 9 L4 13 3 10 -.5 11 2 6Z', RED,2.4)
    else:
        cut('M4 0 Q10 3 8 10 Q5 19 -5 22 L-3 17 Q2 12 2 7 L.5 5Z',rim=2.4)
        cut('M4.6 3.3 Q7 5.3 6.4 8.5 L5.3 6.7Z',BONE)
    end()
    end()

# The town bell carries the tally in its flared lip, in four sets of three.
group(46,966,'Outcry bell',scale=1.15)
out.append('<g transform="rotate(-9 30 30)">')
cut('M4 40 L10 33 Q13 27 14 19 Q17 10 25 8 L25 4 Q26 -2 32 0 Q38 1 36 8 Q47 9 50 21 Q51 31 57 35 L61 38 63 48 Q37 55 2 50Z M24 53 Q34 55 42 52 Q40 61 33 61 Q27 61 24 53Z',rim=2.3)
cut('M28 6 Q27 3 30 2 Q33 1 33 5 L32 7 31 4 29 4Z M16 27 Q17 15 26 12 Q22 16 21 21 L19 22Z M22 23 Q23 16 28 14 L24 20Z M8 37 Q28 40 56 34 Q45 39 29 40 L7 40Z M26 55 L34 57 29 57Z',BONE)
end()
end()

group(46,966,'Outcry 9 of 12',scale=1.15)
out.append('<g transform="rotate(-9 30 30)">')
for i in range(12):
    x = 5.3 + (i//3)*14.4 + (i%3)*4.0
    y = 44 + (0,1.3,1,-.8)[i//3]
    height = 7 if i < 9 else 3.2
    cut(f'M{x} {y+4} l1.6 {-height} 2.6 -.8 -1.6 {height}Z',BONE)
end()
end()

group(140,983,'Newborn pup',scale=1.30)
cut('M0 19 5 15 9 10 9 6 Q10 1 15 4 L17 7 Q25 2 31 7 Q36 12 33 17 Q36 18 39 16 Q44 12 42 8 Q48 12 43 18 Q39 22 32 21 L33 23 25 23 23 21 17 21 14 24 9 24 11 20 5 21 2 21Z',rim=2)
cut('M2 17 L5 16 4 18Z M6 14 L10 12 9 14Z M11 7 Q12 4 14 6 L14 10 12 11 13 7Z M18 12 Q23 6 28 8 L24 9 21 12Z M23 17 Q26 13 30 14 Q27 15 26 18 L28 19 23 19Z',BONE)
end()
lettering(207,980,'+4',1.08,'Four Pups born')
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Two Reads</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Two Reads run HUD">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_2.html').write_text(html, encoding='utf-8')


