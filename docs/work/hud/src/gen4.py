import math, random

OUT = r"C:/Users/Home/Documents/plaag/docs/work/hud/design_4.html"

IRON = "#1b1918"
NICHE = "#100f0e"
CREAM = "#e4d7b9"
MUTED = "#9d8d6f"
DIM = "#6f624d"
RED = "#8a281e"
BRONZE_DK = "#4d3d29"

def lancet_plate(x0, x1, apex, spring, bottom, ch=6):
    w = x1 - x0
    r = w * 1.1
    mx = (x0 + x1) / 2
    return (f"M{x0},{spring} A{r:.1f} {r:.1f} 0 0 1 {mx},{apex} "
            f"A{r:.1f} {r:.1f} 0 0 1 {x1},{spring} V{bottom-ch} L{x1-ch},{bottom} "
            f"H{x0+ch} L{x0},{bottom-ch} Z")

def niche(x0, x1, apex, spring, bottom):
    w = x1 - x0
    r = w * 1.0
    mx = (x0 + x1) / 2
    return (f"M{x0},{spring} A{r:.1f} {r:.1f} 0 0 1 {mx},{apex} "
            f"A{r:.1f} {r:.1f} 0 0 1 {x1},{spring} V{bottom} H{x0} Z")

def rect_plate(x0, y0, x1, y1, ch=6):
    return (f"M{x0+ch},{y0} H{x1-ch} L{x1},{y0+ch} V{y1-ch} L{x1-ch},{y1} "
            f"H{x0+ch} L{x0},{y1-ch} V{y0+ch} Z")

def rivet(x, y):
    return (f'<circle cx="{x}" cy="{y}" r="2.3" fill="#3e3122"/>'
            f'<circle cx="{x-0.6}" cy="{y-0.7}" r="1" fill="#8a6d45"/>')

parts = []
P = parts.append

# ------------------------------------------------------------------ defs
P(f'''
<defs>
  <filter id="plate" x="-8%" y="-8%" width="116%" height="124%" color-interpolation-filters="sRGB">
    <feTurbulence type="fractalNoise" baseFrequency="0.85" numOctaves="3" seed="7" result="n"/>
    <feColorMatrix in="n" type="matrix" values="0 0 0 0 0.62  0 0 0 0 0.56  0 0 0 0 0.50  0.55 0 0 0 -0.2" result="nt"/>
    <feComposite in="nt" in2="SourceAlpha" operator="in" result="tex"/>
    <feTurbulence type="fractalNoise" baseFrequency="0.035" numOctaves="2" seed="3" result="n2"/>
    <feColorMatrix in="n2" type="matrix" values="0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0.9 0 0 0 -0.38" result="mot"/>
    <feComposite in="mot" in2="SourceAlpha" operator="in" result="mottle"/>
    <feMorphology in="SourceAlpha" operator="erode" radius="1" result="e1"/>
    <feMorphology in="SourceAlpha" operator="erode" radius="2.2" result="e2"/>
    <feComposite in="SourceAlpha" in2="e1" operator="out" result="r1"/>
    <feComposite in="e1" in2="e2" operator="out" result="r2"/>
    <feFlood flood-color="#070606" result="c1"/>
    <feComposite in="c1" in2="r1" operator="in" result="rim1"/>
    <feFlood flood-color="#5f4c33" flood-opacity="0.75" result="c2"/>
    <feComposite in="c2" in2="r2" operator="in" result="rim2"/>
    <feGaussianBlur in="SourceAlpha" stdDeviation="3" result="sb"/>
    <feOffset in="sb" dx="0" dy="2.5" result="so"/>
    <feFlood flood-color="#000" flood-opacity="0.5"/>
    <feComposite in2="so" operator="in" result="shadow"/>
    <feMerge>
      <feMergeNode in="shadow"/><feMergeNode in="SourceGraphic"/>
      <feMergeNode in="mottle"/><feMergeNode in="tex"/>
      <feMergeNode in="rim2"/><feMergeNode in="rim1"/>
    </feMerge>
  </filter>
  <filter id="grain" x="0" y="0" width="100%" height="100%">
    <feTurbulence type="fractalNoise" baseFrequency="1.4" numOctaves="2" seed="11" result="n"/>
    <feColorMatrix in="n" type="matrix" values="0 0 0 0 0.2  0 0 0 0 0.15  0 0 0 0 0.1  0.5 0 0 0 -0.18" result="nt"/>
    <feComposite in="nt" in2="SourceAlpha" operator="in" result="tex"/>
    <feMerge><feMergeNode in="SourceGraphic"/><feMergeNode in="tex"/></feMerge>
  </filter>
  <linearGradient id="bronze" x1="0" x2="1" y1="0" y2="0">
    <stop offset="0" stop-color="#4a3820"/><stop offset="0.3" stop-color="#a07d4b"/>
    <stop offset="0.55" stop-color="#86683f"/><stop offset="1" stop-color="#3e2f1b"/>
  </linearGradient>
  <linearGradient id="tallow" x1="0" x2="1" y1="0" y2="0">
    <stop offset="0" stop-color="#b9a47c"/><stop offset="0.28" stop-color="#eee2c4"/>
    <stop offset="0.6" stop-color="#dccba5"/><stop offset="1" stop-color="#a8936c"/>
  </linearGradient>
  <linearGradient id="nail" x1="0" x2="1" y1="0" y2="0">
    <stop offset="0" stop-color="#9c9184"/><stop offset="0.45" stop-color="#6f675e"/>
    <stop offset="1" stop-color="#3b3632"/>
  </linearGradient>
</defs>
<style>
  .sc  {{ font-family: 'Palatino Linotype', Palatino, serif; font-variant: small-caps; letter-spacing: 0.11em; }}
  .ttl {{ font-family: 'Sitka Display', 'Sitka Banner', Constantia, serif; }}
  .num {{ font-family: 'Palatino Linotype', Palatino, serif; font-feature-settings: 'onum' 1; }}
</style>
''')

# ------------------------------------------------------------------ A: district + Outcry bell
P(f'<path d="{rect_plate(24,24,338,156)}" fill="{IRON}" filter="url(#plate)"/>')
P(f'<path d="{niche(38,126,36,84,146)}" fill="{NICHE}" stroke="{BRONZE_DK}" stroke-width="1"/>')
# twelve strike marks in an arc over the bell
cx, cy, r = 82, 100, 39
for i in range(12):
    th = math.radians(196 + i * (148 / 11))
    x, y = cx + r * math.cos(th), cy + r * math.sin(th)
    rot = math.degrees(th) + 90
    if i < 9:
        P(f'<path d="M0,-4.6 L2.3,0 L0,4.6 L-2.3,0 Z" transform="translate({x:.1f},{y:.1f}) rotate({rot:.1f})" fill="{RED}" stroke="#2a0a07" stroke-width="0.6"/>')
    else:
        P(f'<path d="M0,-4.2 L2,0 L0,4.2 L-2,0 Z" transform="translate({x:.1f},{y:.1f}) rotate({rot:.1f})" fill="none" stroke="#857052" stroke-width="1.1"/>')
# bell
P('''<g>
  <path d="M77.5,68 C77.5,61 86.5,61 86.5,68" fill="none" stroke="#7d6139" stroke-width="2.6"/>
  <path d="M72.5,73 C72.5,67 91.5,67 91.5,73 L92.6,94 C93.6,104.5 98.5,110 104,113 L104,117.5 L60,117.5 L60,113 C65.5,110 70.4,104.5 71.4,94 Z" fill="url(#bronze)" stroke="#1e1710" stroke-width="0.8"/>
  <path d="M71.9,77 H92.1" stroke="#3a2c1a" stroke-width="1"/>
  <path d="M72.6,79 H91.4" stroke="#b8935c" stroke-width="0.6" opacity="0.6"/>
  <path d="M63,108.8 H101" stroke="#3a2c1a" stroke-width="1"/>
  <path d="M61,112.6 H103" stroke="#3a2c1a" stroke-width="0.9"/>
  <path d="M75.5,75 C75,88 74.5,100 69,110" fill="none" stroke="#c9a46a" stroke-width="1.1" opacity="0.55"/>
  <line x1="82" y1="117.5" x2="82" y2="121" stroke="#5a4428" stroke-width="1.6"/>
  <circle cx="82" cy="123.6" r="3.1" fill="#6d5331" stroke="#20180f" stroke-width="0.6"/>
</g>''')
P(f'<text x="142" y="63" class="ttl" font-size="24" fill="{CREAM}">The Market Square</text>')
P(f'<text x="143" y="85" class="sc" font-size="14" fill="{MUTED}">Year <tspan class="num" font-variant="normal" letter-spacing="0.04em">1347</tspan></text>')
P(f'<line x1="143" y1="100" x2="324" y2="100" stroke="#3b3128" stroke-width="1"/>')
P(f'<text x="143" y="133" class="sc" font-size="15" fill="{MUTED}">Outcry</text>')
P(f'<text x="324" y="134" text-anchor="end" class="num" font-size="27" fill="{CREAM}">9<tspan font-size="17" fill="{MUTED}" dx="3"> / 12</tspan></text>')
for (x, y) in [(31, 31), (331, 31), (31, 149), (331, 149)]:
    P(rivet(x, y))

# ------------------------------------------------------------------ B: Vigilance eye
P(f'<path d="{rect_plate(24,168,250,266)}" fill="{IRON}" filter="url(#plate)"/>')
P(f'<path d="{niche(38,94,178,204,256)}" fill="{NICHE}" stroke="{BRONZE_DK}" stroke-width="1"/>')
P('''<defs><clipPath id="almond"><path d="M47,227 C54,215.5 78,215.5 85,227 C78,238 54,238 47,227 Z"/></clipPath></defs>
<g>
  <path d="M51,218.5 C58,209.5 74,209.5 81,218.5" fill="none" stroke="#5f4f3a" stroke-width="1"/>
  <path d="M47,227 C54,215.5 78,215.5 85,227 C78,238 54,238 47,227 Z" fill="#d9caa7"/>
  <g clip-path="url(#almond)">
    <circle cx="66" cy="228" r="8" fill="#6a4c2b"/>
    <circle cx="66" cy="228" r="8" fill="none" stroke="#2c1e10" stroke-width="1"/>
    <circle cx="66" cy="228" r="3.4" fill="#0c0b0a"/>
    <circle cx="68.4" cy="229.6" r="1" fill="#efe4c9"/>
    <path d="M44,212 H88 V227.2 C78,226.2 54,226.2 44,227.2 Z" fill="#2c2623"/>
    <path d="M47,227.6 C54,226.4 78,226.4 85,227.6" fill="none" stroke="#0b0a09" stroke-width="1.7"/>
    <path d="M47,231 C58,235.5 74,235.5 85,231" fill="none" stroke="#9c8a69" stroke-width="0.8" opacity="0.4"/>
  </g>
  <path d="M47,227 C54,215.5 78,215.5 85,227 C78,238 54,238 47,227 Z" fill="none" stroke="#0b0a09" stroke-width="1.1"/>
  <path d="M52,238.5 C60,242 72,242 80,238.5" fill="none" stroke="#5f4f3a" stroke-width="0.9"/>
</g>''')
P(f'<text x="108" y="195" class="sc" font-size="14" fill="{MUTED}">Vigilance</text>')
P(f'<text x="107" y="229" class="ttl" font-size="27" fill="{CREAM}">Wary</text>')
for i in range(4):
    x = 110 + i * 17
    d = f"M{x},254 V246 A9 9 0 0 1 {x+4},240 A9 9 0 0 1 {x+8},246 V254 Z"
    if i == 1:
        P(f'<path d="{d}" fill="#c9b893" stroke="#1a1612" stroke-width="0.6"/>')
    elif i < 1:
        P(f'<path d="{d}" fill="#7a6142"/>')
    else:
        P(f'<path d="{d}" fill="none" stroke="#5a4a37" stroke-width="1"/>')
P(f'<text x="182" y="253" class="sc" font-size="11.5" fill="{DIM}">of four</text>')
for (x, y) in [(31, 175), (243, 175), (31, 259), (243, 259)]:
    P(rivet(x, y))

# ------------------------------------------------------------------ Notice
P(f'<g opacity="0.92"><path d="{rect_plate(24,278,250,312,5)}" fill="{IRON}" filter="url(#plate)"/>')
P('<path d="M38,303 V295 L44,289.5 L50,295 V303 Z" fill="none" stroke="#8d7048" stroke-width="1.3" stroke-linejoin="round"/>'
  '<path d="M36.5,296.5 L44,289 L51.5,296.5" fill="none" stroke="#8d7048" stroke-width="1.3"/>'
  '<path d="M41.5,293 L46.8,301" stroke="#8a281e" stroke-width="1.2"/>')
P(f'<text x="60" y="301" font-family="Palatino Linotype" font-style="italic" font-size="16.5" fill="#cdbf9f">A house has fallen</text></g>')

# ------------------------------------------------------------------ C: Candle
P(f'<path d="{lancet_plate(24,146,604,662,1056)}" fill="{IRON}" filter="url(#plate)"/>')
ccx, cw = 66, 26
yb, yf = 990, 690
ytop = yb - 300 * 53 / 120   # 857.5
x0, x1 = ccx - cw / 2, ccx + cw / 2
# scorched ghost of the burnt length
P(f'<rect x="{x0}" y="{yf}" width="{cw}" height="{ytop-yf+4:.1f}" fill="#24211f" opacity="0.55"/>')
P(f'<path d="M{x0},{yf+0.5} H{x1}" stroke="#2f2a26" stroke-width="1"/>')
# candle-clock ticks (every 10 s; long every 30 s)
for s in range(0, 121, 10):
    y = yb - 300 * s / 120
    if s % 30 == 0:
        P(f'<line x1="118" y1="{y:.1f}" x2="134" y2="{y:.1f}" stroke="#7a6040" stroke-width="1.4"/>')
    else:
        P(f'<line x1="126" y1="{y:.1f}" x2="134" y2="{y:.1f}" stroke="#4e3f2b" stroke-width="1"/>')
P(f'<line x1="134.5" y1="{yf}" x2="134.5" y2="{yb}" stroke="#3c3127" stroke-width="1"/>')
for s, lab in []:
    y = yb - 300 * s / 120
    P(f'<text x="116" y="{y+4:.1f}" text-anchor="end" class="sc" font-size="12" fill="#6d5a3e" letter-spacing="0">{lab}</text>')
# candle body
yt = ytop
P(f'''<g filter="url(#grain)">
  <path d="M{x0},{yb} L{x0},{yt+10} C{x0},{yt+5} {x0+3},{yt+3} {x0+7},{yt+4} C{x0+10},{yt+6} {x0+16},{yt+6} {x0+19},{yt+3.5} C{x0+22},{yt+2} {x1},{yt+4} {x1},{yt+9} L{x1},{yb} Z" fill="url(#tallow)"/>
  <path d="M{x0},{yt+10} C{x0-3.2},{yt+15} {x0-3},{yt+30} {x0-2.2},{yt+42} C{x0-2},{yt+47.5} {x0+2.2},{yt+47.5} {x0+2.2},{yt+42} L{x0+2.2},{yt+12} Z" fill="#d6c49d"/>
  <path d="M{x1},{yt+9} C{x1+3},{yt+13} {x1+3},{yt+20} {x1+2.2},{yt+26} C{x1+2},{yt+30.5} {x1-2},{yt+30.5} {x1-2},{yt+26} Z" fill="#c2ad85"/>
  <path d="M{ccx-4},{yt+6} C{ccx-5},{yt+14} {ccx-3},{yt+22} {ccx-4},{yt+31} C{ccx-4},{yt+35} {ccx},{yt+35} {ccx},{yt+31} C{ccx-1},{yt+22} {ccx+1},{yt+14} {ccx},{yt+6} Z" fill="#f2e8cf" opacity="0.85"/>
  <ellipse cx="{ccx}" cy="{yt+6}" rx="11" ry="2.6" fill="#c8b48b"/>
  <ellipse cx="{ccx}" cy="{yt+6.4}" rx="7" ry="1.5" fill="#b29d74"/>
</g>''')
# wick + flame
fy = yt + 6
P(f'''<path d="M{ccx},{fy} C{ccx},{fy-4} {ccx+1.2},{fy-7} {ccx+0.4},{fy-10}" fill="none" stroke="#18110c" stroke-width="1.6" stroke-linecap="round"/>
<path d="M{ccx},{fy-36} C{ccx+3.2},{fy-27} {ccx+6.2},{fy-20} {ccx+6.2},{fy-14.5} C{ccx+6.2},{fy-10} {ccx+3.6},{fy-7} {ccx},{fy-7} C{ccx-3.6},{fy-7} {ccx-6.2},{fy-10} {ccx-6.2},{fy-14.5} C{ccx-6.2},{fy-20} {ccx-3.2},{fy-27} {ccx},{fy-36} Z" fill="#d6a95a"/>
<path d="M{ccx},{fy-26} C{ccx+1.7},{fy-21} {ccx+3.3},{fy-17.5} {ccx+3.3},{fy-13.6} C{ccx+3.3},{fy-10.8} {ccx+1.9},{fy-9.4} {ccx},{fy-9.4} C{ccx-1.9},{fy-9.4} {ccx-3.3},{fy-10.8} {ccx-3.3},{fy-13.6} C{ccx-3.3},{fy-17.5} {ccx-1.7},{fy-21} {ccx},{fy-26} Z" fill="#f4ead0"/>
<ellipse cx="{ccx}" cy="{fy-8.2}" rx="2.4" ry="1.4" fill="#475473" opacity="0.85"/>''')
# time beside the flame
P(f'<text x="87" y="{fy-14+6:.1f}" class="num" font-size="19" fill="{CREAM}">0:53</text>')
# pricket candlestick
P(f'''<g>
  <path d="M{ccx-18},{yb} C{ccx-12},{yb-3} {ccx-8},{yb-1.5} {ccx},{yb-2} C{ccx+8},{yb-1.5} {ccx+13},{yb-3.5} {ccx+18},{yb} Z" fill="#cdb98f"/>
  <path d="M{ccx-25},{yb} H{ccx+25} L{ccx+20},{yb+7} H{ccx-20} Z" fill="url(#bronze)" stroke="#1a140d" stroke-width="0.7"/>
  <path d="M{ccx-24},{yb+0.6} H{ccx+24}" stroke="#c19a63" stroke-width="0.7" opacity="0.7"/>
  <rect x="{ccx-3.5}" y="{yb+7}" width="7" height="30" fill="url(#bronze)"/>
  <ellipse cx="{ccx}" cy="{yb+19}" rx="7.5" ry="4" fill="url(#bronze)" stroke="#1a140d" stroke-width="0.7"/>
  <path d="M{ccx-15},{yb+37} H{ccx+15} L{ccx+25},{yb+47} H{ccx-25} Z" fill="url(#bronze)" stroke="#1a140d" stroke-width="0.7"/>
</g>''')
P(f'<text x="85" y="1052" text-anchor="middle" class="sc" font-size="12" fill="{MUTED}">Candle</text>')

# ------------------------------------------------------------------ D: Lead Rat nails + Colony + currencies
P(f'<path d="{rect_plate(158,946,580,1056)}" fill="{IRON}" filter="url(#plate)"/>')
P(f'<text x="174" y="983" class="sc" font-size="14" fill="{MUTED}">Lead Rat</text>')
P('<rect x="268" y="976" width="296" height="12" fill="#3b2d1d"/>'
  '<line x1="268" y1="976.5" x2="564" y2="976.5" stroke="#6e5536" stroke-width="1"/>'
  '<line x1="268" y1="987.5" x2="564" y2="987.5" stroke="#150f09" stroke-width="1"/>')
P(rivet(274, 982) + rivet(558, 982))
random.seed(4)
for i in range(8):
    x = 296 + i * 34
    if i < 6:
        a = random.uniform(-3.5, 3.5)
        P(f'''<g transform="rotate({a:.1f} {x} 977)">
  <path d="M{x-2.2},958 L{x+2.2},958 L{x+1.7},977 L{x-1.7},977 Z" fill="url(#nail)"/>
  <path d="M{x-8},958.6 C{x-8},953.2 {x+8},953.2 {x+8},958.6 L{x+7.2},960.6 H{x-7.2} Z" fill="url(#nail)" stroke="#191512" stroke-width="0.8"/>
  <path d="M{x-5.4},955.4 C{x-2.6},954.2 {x+1.2},954.2 {x+3.8},954.8" fill="none" stroke="#c9bda9" stroke-width="0.9" opacity="0.75"/>
  <path d="M{x+1.7},964 L{x+1.6},968 M{x-1.9},970 L{x-1.8},973" stroke="#2a2522" stroke-width="0.7"/>
</g>''')
    else:
        P(f'''<ellipse cx="{x}" cy="977.4" rx="4.6" ry="2" fill="#614a2e"/>
<ellipse cx="{x}" cy="977.6" rx="3" ry="1.4" fill="#050404"/>
<path d="M{x-1.6},979 C{x-2.2},982 {x-0.6},984.5 {x-1.3},987.6 L{x+1.2},987.6 C{x+1.2},984.5 {x+2.2},982 {x+1.4},979 Z" fill="#7a2018"/>
<path d="M{x-1.3},987.6 C{x-1.3},989.5 {x+1.2},989.5 {x+1.2},987.6 Z" fill="#5e1812"/>''')
P('<line x1="174" y1="998" x2="564" y2="998" stroke="#3b3128" stroke-width="1"/>')
# rat glyph
def rat(tx, ty, s=1.0, fill=CREAM, op=1.0):
    return (f'<g transform="translate({tx},{ty}) scale({s})" opacity="{op}">'
            f'<path d="M-15,3 C-15,-4.5 -8,-8.5 1,-8 C7,-7.8 11,-5.5 15,-1.5 L20.5,0.8 C19,2.6 16,3.6 12,3.8 C10,6.6 6.5,7.6 2,7.6 L-9,7.6 C-13,7.6 -15,6 -15,3 Z" fill="{fill}"/>'
            f'<path d="M-14,5.5 C-21,6.5 -23.5,11.5 -17.5,14.5" fill="none" stroke="{fill}" stroke-width="1.5" stroke-linecap="round"/>'
            f'<circle cx="8.5" cy="-6.8" r="2.6" fill="{fill}"/>'
            f'<circle cx="14.6" cy="-1.2" r="0.9" fill="#1b1918"/>'
            f'</g>')
P(rat(190, 1022, 0.85, "#d4c6a6"))
P(f'<text x="212" y="1031" class="num" font-size="26" fill="{CREAM}">511</text>')
P(f'<text x="258" y="1031" class="num" font-size="16" fill="{MUTED}">+4 <tspan class="sc" font-size="14">Pups</tspan></text>')
P(f'<text x="213" y="1048" class="sc" font-size="11.5" fill="{DIM}">Colony</text>')
# Pestilence: a dried plague blot / drop
P('<path d="M384,1009 C388,1016 392,1021 392,1025.5 C392,1030 388.6,1033 384,1033 C379.4,1033 376,1030 376,1025.5 C376,1021 380,1016 384,1009 Z" fill="#8a281e" stroke="#2a0a07" stroke-width="0.8"/>'
  '<path d="M380,1025 C380,1022 381.5,1019.5 383,1017.5" fill="none" stroke="#b5543f" stroke-width="1.1" opacity="0.6"/>')
P(f'<text x="400" y="1031" class="num" font-size="26" fill="{CREAM}">11</text>')
P(f'<text x="400" y="1048" class="sc" font-size="11.5" fill="{DIM}">Pestilence</text>')
# Bones
P('<g transform="translate(494,1022) rotate(-35)">'
  '<rect x="-8" y="-1.9" width="16" height="3.8" fill="#d4c6a6"/>'
  '<circle cx="-8.6" cy="-2.6" r="2.7" fill="#d4c6a6"/><circle cx="-8.6" cy="2.6" r="2.7" fill="#d4c6a6"/>'
  '<circle cx="8.6" cy="-2.6" r="2.7" fill="#d4c6a6"/><circle cx="8.6" cy="2.6" r="2.7" fill="#d4c6a6"/></g>')
P(f'<text x="510" y="1031" class="num" font-size="26" fill="{CREAM}">13</text>')
P(f'<text x="510" y="1048" class="sc" font-size="11.5" fill="{DIM}">Bones</text>')
for (x, y) in [(165, 953), (573, 953), (165, 1049), (573, 1049)]:
    P(rivet(x, y))

# ------------------------------------------------------------------ E: Exterminator
ex0, ex1 = 730, 1190
gx0, gx1 = 836, 1084
def gable(x0, x1, ys, apex, r=380):
    m = (x0 + x1) / 2
    return f"A{r} {r} 0 0 1 {m},{apex} A{r} {r} 0 0 1 {x1},{ys}"
gx0, gx1 = 852, 1068
ed = (f"M{ex0+6},994 H{gx0} V968 {gable(gx0, gx1, 968, 920)} V994 "
      f"H{ex1-6} L{ex1},1000 V1040 L{ex1-6},1046 H{ex0+6} L{ex0},1040 V1000 Z")
P(f'<path d="{ed}" fill="{IRON}" filter="url(#plate)"/>')
P(f'<path d="M{gx0+7},994 V970 {gable(gx0+7, gx1-7, 970, 929, 360)} V994" fill="none" stroke="#3f3326" stroke-width="1"/>')
P(f'<text x="960" y="958" text-anchor="middle" class="sc" font-size="12" fill="{MUTED}">Exterminator</text>')
P(f'<text x="960" y="985" text-anchor="middle" class="ttl" font-size="24" fill="{CREAM}">The Rat-catcher</text>')
bx0, bx1, by0, by1 = 744, 1176, 1001, 1014
P(f'<rect x="{bx0-2}" y="{by0-2}" width="{bx1-bx0+4}" height="{by1-by0+4}" fill="#0b0a09" stroke="#55442e" stroke-width="1"/>')
fw = (bx1 - bx0) * 0.23
P(f'<g filter="url(#grain)"><rect x="{bx0}" y="{by0}" width="{fw:.1f}" height="{by1-by0}" fill="#7d2219"/></g>')
P(f'<line x1="{bx0}" y1="{by0+0.6}" x2="{bx0+fw:.1f}" y2="{by0+0.6}" stroke="#a63c2b" stroke-width="1" opacity="0.7"/>')
for q in (0.25, 0.5, 0.75):
    x = bx0 + (bx1 - bx0) * q
    P(f'<line x1="{x:.1f}" y1="{by0}" x2="{x:.1f}" y2="{by1}" stroke="#3a3027" stroke-width="1"/>')
P(f'<text x="{bx0}" y="1036" class="sc" font-size="13" fill="{MUTED}">Infection</text>')
P(f'<text x="{bx1}" y="1037" text-anchor="end" class="num" font-size="19" fill="{CREAM}">23%</text>')
P(rivet(ex0 + 7, 1001) + rivet(ex1 - 7, 1001) + rivet(ex0 + 7, 1039) + rivet(ex1 - 7, 1039))

# ------------------------------------------------------------------ F: abilities
def surge_icon(c, cy):
    return (rat(c - 13, cy - 8, 0.6, "#bfb08f", 0.75) + rat(c - 9, cy + 12, 0.6, "#bfb08f", 0.75)
            + rat(c + 3, cy + 2, 0.95, "#eadfc4"))
def raid_icon(c, cy):
    return (f'<g transform="translate({c-2},{cy}) scale(1.15)">'
            '<path d="M-11,13 C-15,5 -14,-4 -6,-8.5 L-4.5,-12 L4.5,-12 L6,-8.5 C14,-4 15,5 11,13 Z" fill="#e0d3b4"/>'
            '<path d="M-6.5,-8.3 H6.5" stroke="#4a3a26" stroke-width="1.6"/>'
            '<path d="M-4.5,-12 L-7.5,-15.5 M4.5,-12 L7.5,-15.5" stroke="#e0d3b4" stroke-width="1.4" stroke-linecap="round"/>'
            '<path d="M6,6 L9,2 L10.5,7 L13,4" fill="none" stroke="#1b1918" stroke-width="1.3"/>'
            '<ellipse cx="15" cy="12.5" rx="1.6" ry="1.1" fill="#c9b78f"/><ellipse cx="18" cy="9.5" rx="1.5" ry="1" fill="#c9b78f"/>'
            '<ellipse cx="18.5" cy="14" rx="1.5" ry="1" fill="#c9b78f"/>'
            '</g>')
def hide_icon(c, cy):
    return (f'<g transform="translate({c},{cy-1}) scale(1.15)">'
            '<rect x="-14" y="-3" width="28" height="17" rx="2" fill="#080706" stroke="#e0d3b4" stroke-width="2"/>'
            '<path d="M-7,-2 V13 M0,-2 V13 M7,-2 V13" stroke="#e0d3b4" stroke-width="1.7"/>'
            '<path d="M2.5,-3 C3,-9 8,-11 10,-15 C11,-17 13.5,-17.5 14.5,-15.5" fill="none" stroke="#e0d3b4" stroke-width="1.5" stroke-linecap="round"/>'
            '</g>')

abil = [("Surge", surge_icon, None, "hold"), ("Raid", raid_icon, 0.40, "E"), ("Hide", hide_icon, None, "E")]
for k, (name, icon, cd, key) in enumerate(abil):
    ax = 1636 + k * 88
    P(f'<path d="{lancet_plate(ax, ax+76, 918, 952, 1056)}" fill="{IRON}" filter="url(#plate)"/>')
    nd = niche(ax + 9, ax + 67, 930, 958, 1002)
    P(f'<path d="{nd}" fill="{NICHE}" stroke="{BRONZE_DK}" stroke-width="1"/>')
    c = ax + 38
    cyy = 976
    if cd is None:
        P(icon(c, cyy))
    else:
        P(f'<defs><clipPath id="cl{k}"><path d="{nd}"/></clipPath></defs>')
        P(f'<g opacity="0.42">{icon(c, cyy)}</g>')
        top, bot = 930, 1002
        ycut = bot - (bot - top) * cd
        P(f'<g clip-path="url(#cl{k})"><rect x="{ax}" y="{top}" width="76" height="{ycut-top:.1f}" fill="#141211" opacity="0.88"/>'
          f'<line x1="{ax}" y1="{ycut:.1f}" x2="{ax+76}" y2="{ycut:.1f}" stroke="#8d7048" stroke-width="1.2"/></g>')
    col = CREAM if cd is None else DIM
    P(f'<text x="{c}" y="1021" text-anchor="middle" class="sc" font-size="14" fill="{col}">{name}</text>')
    if key == "E":
        P(f'<rect x="{c-10}" y="1029" width="20" height="18" rx="2.5" fill="#262220" stroke="#7d6845" stroke-width="1"/>'
          f'<text x="{c}" y="1042.5" text-anchor="middle" font-family="Palatino Linotype" font-size="13" fill="{CREAM if cd is None else MUTED}">E</text>')
    else:
        P(f'<text x="{c+1}" y="1043" text-anchor="end" class="sc" font-size="12" fill="{MUTED}" letter-spacing="0.06em">hold</text>'
          f'<g transform="translate({c+11},1029)"><rect x="-5.5" y="0" width="11" height="16" rx="5.5" fill="none" stroke="#b9a47c" stroke-width="1.1"/>'
          f'<path d="M-5.5,6.5 V5.5 A5.5 5.5 0 0 1 0,0 V6.5 Z" fill="#b9a47c"/><line x1="0" y1="0" x2="0" y2="6.5" stroke="#b9a47c" stroke-width="0.8"/></g>')

svg = "\n".join(parts)
html = f'''<!doctype html>
<html><head><meta charset="utf-8"><title>Plaag HUD 4 - Lancet and Taper</title>
<style>
  html, body {{ margin: 0; padding: 0; }}
  body {{ width: 1920px; height: 1080px; overflow: hidden; background: #2a2420 url(frame_nohud.png) no-repeat 0 0; }}
  svg.hud {{ position: absolute; left: 0; top: 0; }}
</style></head>
<body>
<svg class="hud" width="1920" height="1080" viewBox="0 0 1920 1080" xmlns="http://www.w3.org/2000/svg">
{svg}
</svg>
</body></html>
'''
open(OUT, "w", encoding="utf-8").write(html)
print("ok", len(html))
