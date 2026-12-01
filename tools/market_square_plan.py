"""Draws the annotated Market Square plan from the Slums layout coordinates
(scripts/game/district.gd _slum_house_specs / _build_slums). World x -> right,
world z -> down (north = -z at the top)."""
import math, sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
S = 18.0                      # px per metre
MAP_X0, MAP_Y0 = 70, 150      # top-left of the 68x68 m arena on the page
W, H = MAP_X0 + int(68 * S) + 640, MAP_Y0 + int(68 * S) + 90

CREAM = (241, 230, 207); PAPER = (233, 219, 192); INK = (42, 33, 27)
RED = (178, 82, 58); OCHRE = (201, 151, 63); BLUE = (79, 106, 146); SAGE = (110, 127, 74)
BROWN = (110, 88, 70); ROAD = (222, 205, 172); PAVE = (206, 188, 156)

F = "C:/Windows/Fonts/"
def font(name, size): return ImageFont.truetype(F + name, size)
TITLE, H2, BODY, SMALL, TAG = font("palab.ttf", 40), font("palab.ttf", 22), font("pala.ttf", 18), font("pala.ttf", 15), font("palab.ttf", 15)

img = Image.new("RGB", (W, H), PAPER)
d = ImageDraw.Draw(img)

def P(x, z):  # world -> page
    return (MAP_X0 + (x + 34.0) * S, MAP_Y0 + (z + 34.0) * S)

def rect_w(x0, z0, x1, z1, fill, outline=None, width=1):
    d.rectangle([P(x0, z0), P(x1, z1)], fill=fill, outline=outline, width=width)

def poly_local(pos, rot_deg, pts, fill, outline=INK, width=3):
    th = math.radians(rot_deg)
    out = []
    for lx, lz in pts:  # Godot Y rotation
        wx = pos[0] + lx * math.cos(th) + lz * math.sin(th)
        wz = pos[1] - lx * math.sin(th) + lz * math.cos(th)
        out.append(P(wx, wz))
    d.polygon(out, fill=fill, outline=outline)
    d.line(out + [out[0]], fill=outline, width=width)
    return out

def local_to_page(pos, rot_deg, lx, lz):
    th = math.radians(rot_deg)
    return P(pos[0] + lx * math.cos(th) + lz * math.sin(th), pos[1] - lx * math.sin(th) + lz * math.cos(th))

# ---- title
d.text((MAP_X0, 40), "E07 \u2014 THE MARKET SQUARE  \u00b7  District 1 plan", font=TITLE, fill=INK)
d.text((MAP_X0, 95), "Slums layout kept (same 18 house slots, doors, streets and colliders), dressed from E02 / E05 / E06. "
       "North is up; grid = 4 m.", font=SMALL, fill=INK)

# ---- ground, grid, streets
rect_w(-34, -34, 34, 34, CREAM, INK, 3)
for g in range(-32, 33, 4):
    d.line([P(g, -34), P(g, 34)], fill=(228, 214, 186), width=1)
    d.line([P(-34, g), P(34, g)], fill=(228, 214, 186), width=1)
for z0, z1 in [(-24.0, -14.0), (-5.5, 5.5), (14.0, 24.0)]:          # SLUM_STREETS avenues
    rect_w(-34, z0, 34, z1, ROAD)
rect_w(-10, -14, 10, 14, ROAD)                                      # square / cross street
# Year-0 cobble patches (slum_paving stage 0) + Year-2 paving outline
for x0, z0, w, h in [(-5.5, -5.0, 11.0, 10.0), (14.0, -20.5, 9.0, 4.5)]:
    rect_w(x0, z0, x0 + w, z0 + h, PAVE)
    for cx in range(int(x0 * 2) + 1, int((x0 + w) * 2), 2):
        for cz in range(int(z0 * 2) + 1, int((z0 + h) * 2), 2):
            px, py = P(cx / 2.0, cz / 2.0)
            d.ellipse([px - 4, py - 3, px + 4, py + 3], outline=(170, 150, 120), width=1)
d.rectangle([P(-10, -14), P(10, 14)], outline=BROWN, width=1)
d.text(P(-9.6, -13.6), "the square (paved from Year 1)", font=SMALL, fill=BROWN)
for lbl, z in [("north avenue", -19.5), ("middle avenue", -0.4), ("south avenue", 18.6)]:
    d.text(P(-33.2, z - 0.6), lbl, font=SMALL, fill=BROWN)

# ---- houses: (pos x, z, rot, stories, type)
GABLED, COTTAGE, INN, WARE, SHOP = "Gabled House", "Thatched Cottage", "L-shaped Inn", "Warehouse", "Workshop"
ROOF = {GABLED: BROWN, COTTAGE: OCHRE, INN: RED, WARE: (92, 76, 62), SHOP: SAGE}
CODE = {GABLED: "G", COTTAGE: "C", INN: "I", WARE: "W", SHOP: "S"}
houses = [
    (-25.0, -28.5, 3.5, 1, COTTAGE), (-15.5, -28.0, -4.0, 2, GABLED), (-1.5, -28.6, 2.5, 1, WARE),
    (11.5, -28.2, -3.5, 2, GABLED), (23.5, -28.5, 4.0, 1, COTTAGE),
    (-23.5, -10.5, -3.0, 1, GABLED), (-13.5, -10.0, 4.5, 1, INN), (14.5, -10.4, -4.0, 1, GABLED),
    (24.5, -10.6, 2.5, 1, COTTAGE),
    (-24.0, 10.5, 176.5, 1, COTTAGE), (-13.5, 10.9, 183.5, 1, SHOP), (14.0, 10.4, 177.0, 1, GABLED),
    (24.5, 10.8, 184.0, 1, COTTAGE),
    (-25.0, 28.5, 182.5, 1, GABLED), (-14.5, 28.1, 176.0, 1, COTTAGE), (0.5, 28.6, 183.0, 1, GABLED),
    (13.5, 28.3, 177.5, 1, GABLED), (24.5, 28.5, 182.0, 1, COTTAGE),
]
NOTES = {3: "longer: 9 x 4 m", 7: "+ 4 x 2 m wing behind", 8: "bread sign: the Baker's", 11: "+ open lean-to, anvil, logs"}
for i, (x, z, rot, st, kind) in enumerate(houses, 1):
    pos = (x, z)
    body = [(-3, -2), (3, -2), (3, 2), (-3, 2)]
    if kind == WARE:
        body = [(-4.5, -2), (4.5, -2), (4.5, 2), (-4.5, 2)]
    if kind == INN:
        poly_local(pos, rot, [(-3, -4), (1, -4), (1, -2), (-3, -2)], ROOF[kind])
    if kind == SHOP:
        poly_local(pos, rot, [(3, -2), (5.2, -2), (5.2, 2), (3, 2)], (196, 172, 120), BROWN, 2)
    poly_local(pos, rot, body, ROOF[kind])
    half = 4.5 if kind == WARE else 3
    d.line([local_to_page(pos, rot, -half, 0), local_to_page(pos, rot, half, 0)], fill=CREAM, width=2)  # ridge
    d.line([local_to_page(pos, rot, -half, 2), local_to_page(pos, rot, half, 2)], fill=RED, width=5)    # front / door side
    cx, cy = local_to_page(pos, rot, 0, 0)
    tag = f"{i}{CODE[kind]}" + ("\u00b2" if st == 2 else "")
    tw = d.textlength(tag, font=TAG)
    d.rectangle([cx - tw / 2 - 4, cy - 10, cx + tw / 2 + 4, cy + 10], fill=CREAM, outline=INK)
    d.text((cx - tw / 2, cy - 9), tag, font=TAG, fill=INK)

# ---- props
def mark(x, z, sym, label=None, col=INK, r=0.55):
    px, py = P(x, z); rr = r * S
    if sym == "well":
        d.ellipse([px - rr * 2.2, py - rr * 2.2, px + rr * 2.2, py + rr * 2.2], fill=(200, 190, 170), outline=INK, width=3)
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=INK)
    elif sym == "trough":
        d.rectangle([px - rr * 0.7, py - rr * 2.2, px + rr * 0.7, py + rr * 2.2], fill=BLUE, outline=INK, width=2)
    elif sym == "stall":
        for k in range(5):
            c = RED if k % 2 == 0 else CREAM
            d.rectangle([px - rr * 2.5 + k * rr, py - rr * 1.6, px - rr * 1.5 + k * rr, py + rr * 1.6], fill=c)
        d.rectangle([px - rr * 2.5, py - rr * 1.6, px + rr * 2.5, py + rr * 1.6], outline=INK, width=2)
    elif sym == "stall_plain":
        d.rectangle([px - rr * 2.5, py - rr * 1.6, px + rr * 2.5, py + rr * 1.6], fill=(BLUE if col == BLUE else CREAM), outline=INK, width=2)
    elif sym == "cart":
        d.rectangle([px - rr * 1.2, py - rr * 2, px + rr * 1.2, py + rr * 1.2], fill=(196, 160, 110), outline=INK, width=2)
        d.line([px - rr * 0.6, py + rr * 1.2, px - rr * 0.6, py + rr * 3], fill=INK, width=2)
        d.line([px + rr * 0.6, py + rr * 1.2, px + rr * 0.6, py + rr * 3], fill=INK, width=2)
    elif sym == "barrel":
        d.ellipse([px - rr, py - rr, px + rr, py + rr], fill=(176, 132, 84), outline=INK, width=2)
    elif sym == "crate":
        d.rectangle([px - rr, py - rr, px + rr, py + rr], fill=(196, 160, 110), outline=INK, width=2)
        d.line([px - rr, py - rr, px + rr, py + rr], fill=INK, width=1)
    elif sym == "grain":
        d.ellipse([px - rr * 1.1, py - rr * 0.9, px + rr * 1.1, py + rr * 0.9], fill=OCHRE, outline=INK, width=2)
        for k in range(5):
            d.ellipse([px + rr * (1.3 + 0.35 * k), py + rr * (0.2 * k - 0.4), px + rr * (1.5 + 0.35 * k), py + rr * (0.2 * k - 0.2)], fill=OCHRE)
    elif sym == "post":
        d.rectangle([px - rr * 0.9, py - rr * 0.6, px + rr * 0.9, py + rr * 0.6], fill=CREAM, outline=INK, width=2)
        d.line([px, py - rr * 0.45, px, py + rr * 0.45], fill=RED, width=3)
        d.line([px - rr * 0.45, py, px + rr * 0.45, py], fill=RED, width=3)
    elif sym == "tree":
        for ox, oy in [(-0.8, -0.4), (0.7, -0.6), (0, 0.6), (0.2, -1.1)]:
            d.ellipse([px + ox * rr - rr * 1.4, py + oy * rr - rr * 1.4, px + ox * rr + rr * 1.4, py + oy * rr + rr * 1.4], fill=SAGE, outline=INK, width=2)
    elif sym == "drain":
        d.rectangle([px - rr * 0.8, py - rr * 0.5, px + rr * 0.8, py + rr * 0.5], fill=(90, 90, 96), outline=INK, width=2)
        for k in range(-2, 3):
            d.line([px + k * rr * 0.3, py - rr * 0.4, px + k * rr * 0.3, py + rr * 0.4], fill=CREAM, width=1)
    elif sym == "sign":
        d.polygon([(px, py - rr), (px + rr, py), (px, py + rr), (px - rr, py)], fill=RED, outline=INK)
    if label:
        off = 2.8 if sym.startswith("stall") else 1.6
        d.text((px + rr * off, py - 8), label, font=SMALL, fill=INK)

mark(0, 0, "well", r=0.6); mark(2.4, 0, "trough"); mark(-3.2, 2.6, "post", "notice post")
mark(-7.4, -5.2, "stall", "stall"); mark(7.6, -4.6, "stall_plain", "stall", col=BLUE)
mark(-17.5, 22.8, "stall", "stall")
for bx, bz in [(-7.8, 6.2), (-7.0, 6.7), (-19.5, -23.5), (-18.6, -23.6), (-28.0, 2.5), (27.5, -2.5), (-6.0, 23.0), (11.0, -15.5)]:
    mark(bx, bz, "barrel", r=0.45)
for cx_, cz_ in [(7.8, 6.0), (5.5, -23.8), (-27.0, 3.0), (26.8, -3.2), (19.5, 23.2)]:
    mark(cx_, cz_, "crate", r=0.5)
mark(16.0, -21.5, "cart", "handcart"); mark(6.4, 7.6, "grain", "spilled grain (Scrap spot)")
# rubble slots become grain / baskets / loose paving
for rx, rz in [(-3.0, -7.2), (5.6, 7.2 + 1.6), (-11.5, -16.5), (10.5, 16.0), (-20.0, 1.5), (19.5, -1.8)]:
    mark(rx, rz, "grain", r=0.38)
for tx, tz in [(-31.5, -31.6), (31.4, -31.4), (-31.5, 31.6), (31.4, 31.5)]:
    mark(tx, tz, "tree", r=0.7)
for dx, dz in [(-18.6, -14.6), (8.8, -14.6), (-9.4, 13.8), (18.8, 13.8)]:
    mark(dx, dz, "drain", r=0.5)
for sx, sz in [(-10.3, -7.6), (12.0, -7.6)]:
    mark(sx, sz, "sign", r=0.5)
# perimeter fences + gates (same spans as _build_slums)
for x in (-33.5, 33.5):
    for z0, z1 in [(-24.5, -14.0), (14.0, 24.5)]:
        d.line([P(x, z0), P(x, z1)], fill=BROWN, width=6)
    d.line([P(x, -6.0), P(x, -1.6)], fill=BROWN, width=6); d.line([P(x, 1.6), P(x, 6.0)], fill=BROWN, width=6)
    gx, gy = P(x, 0)
    d.rectangle([gx - 6, gy - 1.6 * S, gx + 6, gy + 1.6 * S], outline=INK, width=2)
d.text(P(-32.8, 6.6), "fence + gate", font=SMALL, fill=BROWN)

# ---- legend / notes column
LX, ly = MAP_X0 + int(68 * S) + 40, MAP_Y0
def lt(text, f=BODY, col=INK, gap=26):
    global ly
    d.text((LX, ly), text, font=f, fill=col); ly += gap

lt("Buildings (E05)", H2, gap=34)
counts = {}
for h in houses: counts[h[4]] = counts.get(h[4], 0) + 1
for kind in (GABLED, COTTAGE, INN, WARE, SHOP):
    d.rectangle([LX, ly + 2, LX + 26, ly + 20], fill=ROOF[kind], outline=INK, width=2)
    d.text((LX + 36, ly), f"{CODE[kind]}  {kind}  \u00d7{counts[kind]}", font=BODY, fill=INK); ly += 28
lt("\u00b2 = two storeys.  Red edge = front / door side.", SMALL, gap=22)
lt("Roofs per Year: 0 thatch + patches,", SMALL, gap=20)
lt("1 wooden shingle, 2 slate / brick tile.", SMALL, gap=34)

lt("Props (E06)", H2, gap=34)
for t in ["Well + trough at the centre (kept at 0,0)", "Notice post with red cross beside the well",
          "Striped + plain stalls replace carts at the square", "Handcart, barrels, crates in the old slots",
          "Slum rubble slots become grain / baskets", "Spilled grain = a Scrap spot", "Drains at the cross-street corners",
          "Trees in the four corners", "Hanging signs: Inn (tankard), Baker (bread)", "Fences + gates on the old fence spans"]:
    lt("\u2022 " + t, SMALL, gap=22)
ly += 14
lt("Needs your sign-off", H2, RED, gap=34)
for k, t in sorted(NOTES.items()):
    lt(f"\u2022 House {k}: {t}", SMALL, gap=22)
for t in ["  (only these 3 grow past the 6 x 4 m slot;",
          "   doors, streets and paths stay the same)",
          "\u2022 Baker's = a Gabled House + sign,",
          "   not its own building type",
          "\u2022 No Stone Chapel in this District"]:
    lt(t, SMALL, gap=22)
ly += 14
lt("Palette", H2, gap=32)
for i, c in enumerate([CREAM, INK, RED, OCHRE, BLUE, SAGE]):
    d.rectangle([LX + i * 44, ly, LX + i * 44 + 34, ly + 34], fill=c, outline=INK, width=2)

img.save(OUT)
print("saved", OUT, img.size)
