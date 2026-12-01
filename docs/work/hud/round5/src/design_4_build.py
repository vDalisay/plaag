"""Build Split Wick, a two-ink, path-only HUD for a 1920 x 1080 frame."""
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
lettering(906,36,'0:53',1.42,'Candle 0:53')
group(915,13,'Burning wick')
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=2.4)
cut('M5 17 Q5 14 9 10 L8 14Z',BONE)
end()

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(885,86,'Rat-catcher')
cut('M1 12 6 8 6 5 Q10 -1 19 0 L23 2 26 9 28 11 25 13 24 19 21 23 23 27 30 31 27 33 8 32 12 28 15 25 14 22 9 22 7 20 8 17 4 16 7 12Z',rim=2.2)
cut('M3 11 Q13 5 24 8 L25 10 Q16 8 3 12Z M9 13 L18 11 13 14 11 14 8 16 12 16 9 18 13 18 18 15 Q15 21 10 20 L9 19 10 17 6 16Z M14 29 L21 25 22 26 16 30Z',BONE)
end()
group(899,107,'Neck bubo','redmark')
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(921,104,'Infection track')
cut('M0 0 L105 -1 111 0 109 4 1 5Z',rim=2.3)
cut('M1 1 L108 0 107 3 2 4Z',BONE)
end()
group(921,104,'Infection 23 percent','redmark')
cut('M0 0 L25.5 -.4 24.5 4.7 0 5Z',RED,1.9)
end()

# Eight paired banks echo the Lead Rat's rib cage, with a snapped tip at loss.
group(933,567,'Six sound ribs')
for i in range(6):
    x=i*6.8 + (2 if i>=4 else 0)
    y=(1,0,-1,-1,-1,-1)[i]
    cut(f'M{x} {y} q4 1 4.5 4.5 l-2 5 -2 1 .8 -6 -2.7 -3Z',rim=2)
end()
group(975.8,567,'Two lost ribs','redmark')
for x in [0,6.8]:
    cut(f'M{x} 0 l3 1 1.5 3 -2.4 3 -1.5 -1 1 -2.5 -2.5 -1Z',RED,2)
end()

# Corner: swarm ledger above the three orders and the town alarm.
group(33,973,'Colony rat')
cut('M0 20 7 14 11 10 12 5 Q15 2 18 6 L18 9 Q28 0 33 8 Q38 18 31 21 L35 23 31 24 26 21 19 21 14 24 10 24 12 20 7 21 2 22Z M31 10 Q34 7 38 11 Q44 18 46 7 Q47 23 38 16 L34 12Z',rim=2.4)
cut('M7 16 10 14 10 16 8 17Z M14 7 Q16 5 16 9 L14 11Z M20 13 Q24 6 30 8 Q25 8 22 13Z M24 18 Q28 13 31 15 L28 19Z',BONE)
end()
lettering(86,974,'511',.79,'Adult count')
lettering(140,970,'+4',.60,'Birth pulse')
group(183,976,'Pestilence flea')
cut('M1 21 3 13 9 9 Q9 4 15 2 L20 3 22 9 19 14 24 12 27 15 22 15 19 19 15 16 11 17 8 24 4 26 7 18 5 17Z',rim=2.2)
cut('M11 12 Q12 6 17 5 L15 10Z M12 14 L18 10 16 14Z',BONE)
end()
lettering(215,978,'11',.67,'Pestilence count')

group(34,1014,'Surge ready')
cut('M0 14 10 9 Q14 4 22 7 L24 3 Q28 1 29 6 L28 8 36 13 34 15 29 15 27 18 32 19 29 21 23 20 21 16 15 16 9 21 2 21 7 18 10 14 1 16Z M0 9 L10 5 15 5 8 8Z',rim=2.2)
cut('M29 10 l3 1 -3 2Z M11 12 Q14 7 20 9 L17 10Z',BONE)
end()
group(81,1010,'Raid 40 percent')
raid='M0 15 16 1 20 1 34 12 32 16 29 14 28 28 6 28 7 15 3 18Z'
cut(raid,rim=2.2)
# The dark impression wipes across the house as Raid recovers.
cut('M14 8 17 5 30 14 26 13 25 25 14 25Z',BONE)
cut('M17 16 l4 -7 1 2 -5 9Z M19 22 l6 -11 1 2 -6 11Z M23 23 l2 -5 0 4Z')
cut('M4 13 L14 5 13 8 7 13Z',BONE)
end()
group(127,1011,'Hide ready')
cut('M0 15 17 1 24 6 24 2 28 2 28 10 34 14 32 17 28 15 27 27 5 28 6 16 2 18Z',rim=2.2)
cut('M6 14 L17 5 24 10 17 8Z M9 23 14 19 17 16 20 18 24 18 24 21 18 22 13 24Z',BONE)
end()
group(182,1015,'Wary half-open eye in bell',scale=.82)
cut('M0 22 3 18 Q4 8 11 7 L11 4 14 2 17 3 18 6 Q25 7 26 18 L30 21 30 23 1 25Z M11 26 L20 25 Q19 31 13 29Z',rim=2.2)
cut('M6 16 Q15 9 22 14 Q15 21 6 16Z',BONE)
cut('M13 13 L17 12 17 15 15 17 13 16Z')
end()
group(213,1020,'Outcry nine of twelve')
for i in range(12):
    x=(i%4)*4.1 + (i//4)*19
    cut(f'M{x} 11 l1 -10 3 -1 -1 10Z' if i<9 else f'M{x} 11 l.6 -3 3 -1 -.6 3Z',rim=1.95)
end()

html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Split Wick</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Split Wick run HUD">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_4.html').write_text(html, encoding='utf-8')
