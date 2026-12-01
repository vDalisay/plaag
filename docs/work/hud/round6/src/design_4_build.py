"""Build Red Means Now, a two-ink woodcut HUD for a 1920 x 1080 frame."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INK, BONE, RED = '#191512', '#fff1cf', '#a12619'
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
                glyph['0'][1]: 'M2.3 14 Q3 8 7 4 L4.8 9Z M16 20 Q17 17 17.4 14 L18 16Z',
                glyph['5'][1]: 'M4.6 3.2 L14.5 2.2 7.8 3.8Z M16.4 20 Q16.4 22.5 14.6 24.7 L15.6 21Z',
                glyph['3'][1]: 'M14.4 18.5 Q16.4 20.6 14 24 L15 21Z',
            }.get(d)
            if gouge:
                cut(gouge,BONE)
        end()
    end()

# Timer zero doubles as a candle cup, with its own flame cut.
lettering(768,60,'0:53',2.38,'Candle 0:53')
group(781,23,'Burning wick',scale=1.65)
cut('M3 20 Q-1 16 3 10 L9 3 10 0 Q15 8 12 14 L7 20 6 24 3 24Z',rim=1.9)
cut('M4 17 Q4.5 12 9.5 8.5 L8.5 12 6 16Z',BONE)
end()

# Portrait cut across the cheek in one sweep. Infection grows from the bubo.
group(979,66,'Rat-catcher',scale=1.5)
cut('M1 12 6 8 6 5 Q10 -1 19 0 L23 2 26 9 28 11 25 13 24 19 21 23 23 27 30 31 27 33 8 32 12 28 15 25 14 22 9 22 7 20 8 17 4 16 7 12Z',rim=2.2)
cut('M8 5 Q15 0 20 3 L16 2.5 9 6Z M18 4 l4 1 1 2 -3 -1Z M21 14 l3 -2 -1 4 -5 5 1 -3Z M17 27 l4 -3 1 1 -3 3Z',BONE)
cut('M3 11 Q13 5 24 8 L25 10 Q16 8 3 12Z M9 13 L18 11 13 14 11 14 8 16 12 16 9 18 13 18 18 15 Q15 21 10 20 L9 19 10 17 6 16Z M14 29 L21 25 22 26 16 30Z',BONE)
end()
group(1000,97.5,'Neck bubo','redmark',1.5)
cut('M0 3 1 0 4 0 6 2 5 5 2 6 0 5Z',RED,1.7)
end()
group(1033,98,'Infection track',scale=1.36)
cut('M0 0 L105 -1 111 0 109 4 1 5Z',rim=2.3)
cut('M1 1 L108 0 107 3 2 4Z',BONE)
end()
group(1033,98,'Infection 23 percent','redmark',1.36)
cut('M0 0 L25.5 -.4 24.5 4.7 0 5Z',RED,1.9)
end()


# A shallow arc leaves the screen centre open. A snapped rib has a cleft
# where the long, curved point would be, so damage also changes the contour.
for first, last, name, kind in [(0, 6, 'Sound ribs', 'gauge'), (6, 8, 'Lost ribs', 'redmark')]:
    group(905,561,name,kind)
    for i in range(first,last):
        x=i*13.6 + (5 if i>=4 else 0)
        y=(0,3,5,6,6,5,3,0)[i]
        out.append(f'<g transform="translate({x} {y}) rotate({(3.5-i)*3.2})">')
        if i < 6:
            cut('M0 0 Q7 0 9 5 Q12 11 5 20 L2 22 Q7 13 5 8 Q4 4 0 2Z',rim=2.5)
        else:
            cut('M0 0 Q7 0 9 5 L10 8 6 13 5 10 2 12 4 7 0 2Z',RED,2.5)
            if i == 6:
                # The loose tip picks out the hit that just landed.
                cut('M6.5 16 L9.5 13.5 8.5 18 5 21 3.5 21Z',RED,1.8)
        end()
    end()
group(55,982,'Colony rat',scale=1.55)
cut('M0 19 6 15 11 10 12 5 Q14 1 17 4 L18 8 Q24 3 30 5 Q36 7 35 14 L34 19 32 21 36 23 34 24 28 23 26 21 19 21 16 24 10 25 11 23 14 21 12 20 8 21 4 21 1 22Z M31 9 Q35 5 40 11 Q48 21 51 9 Q51 22 44 17 L37 12 33 12Z',rim=2.4)
cut('M7 16 10 14 10 16 8 17Z M14 7 Q16 5 16 9 L14 11Z M20 13 Q24 6 30 8 Q25 8 22 13Z M24 18 Q28 11 32 13 Q29 13 27 17Z M23 12 Q26 7 29 7 L27 9Z M18 16 l4 -5 -2 5Z M6 18 l4 -1 -3 2Z M29 19 l4 -3 -2 3Z',BONE)
end()
lettering(148,981,'511',1.26,'Adult count')

# The red bell is a threshold warning at 9/12. Its pitched mouth and
# displaced clapper make ringing visible even without the second ink.
group(244,968,'Outcry warning','redmark',1.5)
out.append('<g transform="rotate(-17 17 20)">')
cut('M0 28 L3 23 Q4 11 11 8 L12 5 Q12 1 16 1 Q21 1 20 7 Q28 11 28 20 L31 24 33 26 Q21 31 1 31Z M20 32 L27 30 Q27 36 23 37 Q20 38 18 35Z',RED,1.9)
cut('M5.5 15 Q7 10 11 8 L12 5 Q12 1 16 1 Q21 1 20 7 Q24 9 25 12 L26 13Z',INK)
cut('M5.5 14.3 L25.5 12.2 26 13.6 5 15.9Z M21 15.8 l1.5 -.2 2 4.3 -2 -.8Z M24 15.6 l1 -.2 1.6 3.2 -1 -.3Z',BONE)
cut('M14 5 Q15 2 17 4 L17 7 14 7Z M6 21 Q7 12 13 10 Q10 15 9 20Z M3 27 Q14 26 29 24 Q20 28 4 29Z M19 34 l5 -2 -3 2.8Z',BONE)
end()
end()
html = """<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Red Means Now</title>
<style>*{margin:0}body{width:1920px;height:1080px;overflow:hidden}#stress,svg{position:absolute;inset:0}#stress{background:url(../frame_nohud.png) no-repeat}#stress:target{transform:scaleY(-1)}</style>
</head><body><div id="stress"></div><svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080" role="img" aria-label="Red Means Now run HUD">""" + ''.join(out) + '</svg></body></html>'
(ROOT / 'design_4.html').write_text(html, encoding='utf-8')


