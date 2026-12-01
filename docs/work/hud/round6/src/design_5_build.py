"""Build Three Seals, a two-ink, path-only HUD for a 1920 x 1080 frame."""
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

def lettering(x, y, s, scale, name, reverse=False):
    group(x,y,name,'num',scale,30*scale)
    shapes = []
    pos = 0
    for char in s:
        width, d = glyph[char]
        shapes.append((pos,d))
        pos += width + (3.4 if scale > 1 else 4.1)
    for offset,d in shapes:
        out.append(f'<g transform="translate({offset:.2f} 0)">')
        cut(d, BONE if reverse else INK, rim=0 if reverse else 2.3/scale)
        if scale > 1:
            # Fine skew cuts follow the stress of the large printed curves.
            gouge = {
                glyph['0'][1]: 'M2.3 14 Q3 8 7 4 L4.5 9Z',
                glyph['5'][1]: 'M4.6 3.2 L14.5 2.2 7.8 3.8Z',
                glyph['3'][1]: 'M14.4 18.5 Q16.4 20.6 14 24 L15 21Z',
            }.get(d)
            if gouge:
                cut(gouge, INK if reverse else BONE)
        end()
    end()


glyph['2'] = (19,'M0 6 Q4 -1 12 0 L17 2 19 7 Q19 12 15 16 L6 24 13 24 18 21 17 29 0 30 0 26 10 14 Q15 8 12 5 L8 4 2 10Z')

# The candle is a low tallow stub. The top plane slopes into the
# wick socket, directly above the opening of the zero.
group(49,87,'Tallow candle')
cut('M4 7 Q7 -3 19 -2 L28 -5 43 -2 48 -4 57 -1 58 12 Q62 18 67 13 L74 10 86 13 96 10 Q115 13 125 11 L143 8 151 11 165 9 170 12 170 42 Q170 55 175 62 L184 65 193 66 197 70 Q187 76 161 74 L149 77 133 74 92 75 82 73 59 77 38 74 26 78 7 75 0 71 8 67 Q15 64 12 55 L8 49 8 28 Q1 26 4 7Z',rim=2.8)
cut('M7 7 Q18 -1 27 0 L40 2 28 2 20 5Z M45 1 Q50 8 49 13 L46 10Z M7 12 L13 9 16 15 15 31 Q18 35 15 42 L11 39 12 23Z M141 13 151 14 161 12 154 16Z M165 17 L167 15 167 41 164 48Z M17 68 Q28 66 40 69 L27 71Z M146 70 L164 66 178 68 159 71Z',BONE)
end()
lettering(67,102,'0:53',1.8,'Candle 0:53',True)
group(76,40,'Flame and wick',scale=1.96)
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=1.45)
cut('M5 17 Q5 14 9 10 L8 14Z',BONE)
end()

# Profile and coat share a continuous contour. The cuts at the brim,
# nose and collar survive at thumbnail size.
group(904,39,'Rat-catcher portrait')
cut('M0 24 9 17 12 9 Q19 -2 31 0 L40 2 47 10 51 18 56 21 55 24 47 27 46 36 42 43 49 47 Q68 44 79 48 L101 60 112 72 112 77 17 77 23 67 30 58 26 52 24 44 16 43 12 39 15 34 8 32 13 25Z',rim=2.6)
cut('M3 22 Q22 11 47 16 L51 20 Q29 15 3 24Z M15 14 Q21 4 31 3 L22 8Z M28 11 37 5 32 10Z',BONE)
cut('M15 27 32 23 25 28 21 29 16 32 23 31 18 35 25 34 34 29 Q29 39 18 40 L16 38 19 34 12 32Z M35 26 40 23 39 30 35 33 37 27Z',BONE)
cut('M26 65 44 49 49 49 39 59Z M30 68 41 61 34 70Z M23 73 32 71 29 74Z M93 56 102 62 106 68Z',BONE)
end()
group(931,79,'Neck bubo','redmark',1.55)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.35)
end()
lettering(954,88,'23',.82,'Infection 23',True)
group(924,119,'Infection track')
cut('M0 1 L82 -1 80 4 0 6Z',rim=2)
cut('M2 2 L79 0 77 2 2 4Z',BONE)
end()
group(924,119,'Infection fill','redmark')
cut('M0 1 L19 .5 18 5 0 6Z',RED,1.6)
end()

# Grow the round-five Colony silhouette into a crouched rat. Retain the
# snout, cleft ear and upturned tail. Its flank is the type ground.
group(870,563,'Colony rat')
cut('M6 38 18 31 30 22 36 20 38 10 Q40 3 46 6 L51 12 53 16 Q68 4 91 4 Q118 0 134 8 Q148 16 149 29 L151 33 Q158 49 172 42 Q182 35 185 19 Q187 13 187 21 Q185 45 173 51 Q157 57 143 43 L139 39 132 45 138 50 148 52 146 55 130 54 119 48 Q99 54 73 48 L62 46 56 52 43 53 44 49 50 44 41 45 34 49 24 49 27 46 34 42 18 44 8 43 3 41Z',rim=2.65)
cut('M12 38 L21 33 29 30 22 35Z M29 29 L34 25 35 27 32 30Z M41 11 Q45 6 47 14 L42 19 44 13Z M38 33 L46 26 42 32Z M24 36 L14 41 22 36Z M48 13 L47 9 50 11Z M50 46 L55 43 53 46Z M61 14 Q69 8 81 7 L74 10Z M77 10 L87 7 82 10Z M141 21 Q146 25 144 32 L141 35 142 30Z M125 42 L132 36 129 42Z M154 46 Q164 52 173 46 Q167 53 154 47Z',BONE)
end()
lettering(919,578,'511',.88,'Colony 511',True)
group(973,578,'Six sound ribs')
for i in range(6):
    x=i*4.9 + (2 if i >= 4 else 0)
    y=(4,1,0,0,1,2)[i]
    cut(f'M{x} {y} q5 3 4.2 9.5 l-1.8 6.7 -2.4 2.2 1 -10.3 -1.6 -5.3Z',BONE)
end()
group(1005,582,'Two lost ribs','redmark')
for x in (0,6.6):
    cut(f'M{x} 0 l3.4 1.3 1.2 4.1 -2.5 4.2 -1.4 -1.2 .9 -3.2 -2.4 -2Z',RED,1.15)
end()

html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Three seals</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Three seals. Candle 0:53, Rat-catcher Infection 23 percent, Colony 511 Adults, Lead Rat health six of eight.">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_5.html').write_text(html, encoding='utf-8')







