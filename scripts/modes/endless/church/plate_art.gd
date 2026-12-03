extends RefCounted
## The Church's plates: black blocks with the light cut out round the figure, the
## enemy ink on what strikes. Built as SVG and rasterised on a worker thread.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const INK := "#171310"
const BONE := "#efe2c2"
const OLD := "#d3c19a"
const SMALL := Rect2(0, 0, 240, 260)
const WHOLE := Rect2(0, 0, 320, 180)

static var foe := ""


static func list() -> Dictionary:
	foe = "#" + Cast.bright().to_html(false)
	return {
		"reliquary": Emblems.image(Emblems.svg(SMALL, _reliquary()), 4.2),
		"inquisitor": Emblems.image(Emblems.svg(SMALL, _inquisitor()), 4.2),
		"bell": Emblems.image(Emblems.svg(SMALL, _bell()), 4.2),
		"angel0": Emblems.image(Emblems.svg(WHOLE, _angel(0)), 6.0),
		"angel1": Emblems.image(Emblems.svg(WHOLE, _angel(1)), 6.0),
		"angel2": Emblems.image(Emblems.svg(WHOLE, _angel(2)), 6.0),
		"won": Emblems.image(Emblems.svg(WHOLE, _won()), 6.0),
	}


# ------------------------------------------------------------------ the knife
static func _p(d: String, fill: String, stroke := "none", width := 0.0) -> String:
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%.2f" stroke-linejoin="round"/>' % [d, fill, stroke, width]


static func _poly(points: Array, fill: String, stroke := "none", width := 0.0) -> String:
	var d := ""
	for k in points.size():
		d += "%s%.2f %.2f" % ["M" if k == 0 else "L", points[k].x, points[k].y]
	return _p(d + "Z", fill, stroke, width)


static func _wedge(from: Vector2, to: Vector2, width: float, fill: String) -> String:
	var side := (to - from).orthogonal().normalized() * width * 0.5
	return _poly([from - side, from + side, to], fill)


## A cut: nothing at both ends, fattest a third of the way, bowed by `bend`.
static func _cut(from: Vector2, to: Vector2, width: float, fill := BONE, bend := 0.0) -> String:
	var side := (to - from).orthogonal().normalized()
	var m := from.lerp(to, 0.36) + side * bend
	return _p("M%.2f %.2fQ%.2f %.2f %.2f %.2fQ%.2f %.2f %.2f %.2fZ" % [from.x, from.y, m.x + side.x * width, m.y + side.y * width, to.x, to.y, m.x - side.x * width, m.y - side.y * width, from.x, from.y], fill)


## Light, as what is cut away round something dark: rays of unequal length and
## unequal spacing, torn at the root.
static func _glory(c: Vector2, inner: float, outer: float, n: int, seed_value: int, from := 0.0, to := TAU, fill := BONE) -> String:
	var out := ""
	var a := from
	for k in n:
		var gap := (to - from) / n * (0.62 + 0.76 * _roll(k, seed_value))
		a += gap
		if a > to:
			break
		var long := lerpf(0.42, 1.0, pow(_roll(k + 40, seed_value), 0.8))
		var d := Vector2.from_angle(a)
		var root := inner * (1.0 + 0.16 * _roll(k + 80, seed_value))
		var wide := gap * root * lerpf(0.30, 0.52, _roll(k + 11, seed_value))
		out += _poly([c + d * root - d.orthogonal() * wide, c + d * root * 1.04 + d.orthogonal() * wide * 0.8, c + d * lerpf(root, outer * long, 0.5) + d.orthogonal() * wide * 0.5, c + d * outer * long, c + d * lerpf(root, outer * long, 0.45) - d.orthogonal() * wide * 0.65], fill)
	return out


static func _roll(k: int, seed_value: int) -> float:
	return fposmod(sin(k * 127.1 + seed_value * 311.7) * 43758.5453, 1.0)


static func _skull(c: Vector2, r: float, turn := 0.0) -> String:
	var out := '<g transform="translate(%.1f %.1f) rotate(%.1f) scale(%.3f)">' % [c.x, c.y, turn, r / 20.0]
	out += _p("M-19 -3C-20 -18 -10 -25 1 -24C12 -24 20 -16 19 -2C19 5 15 8 12 11L11 20L6 17L4 22L-1 18L-5 23L-9 17L-12 20L-13 10C-17 8 -19 4 -19 -3Z", BONE, INK, 2.0)
	out += _p("M-15 -5C-13 -12 -4 -11 -3 -3C-4 4 -13 6 -15 -5ZM15 -1C14 -8 6 -9 4 -2C4 5 13 7 15 -1Z", INK)
	out += _p("M0 5L-4 12L3 12Z", INK)
	out += _cut(Vector2(6, -22), Vector2(15, -11), 1.6, INK) + _cut(Vector2(11, -20), Vector2(17, -8), 1.0, INK)
	return out + "</g>"


# ------------------------------------------------------------------ the three
static func _reliquary() -> String:
	# The saint's arm out of the roof; the light is cut round it.
	var out := _glory(Vector2(122, 74), 44, 190, 25, 3, PI * 0.92, TAU + PI * 0.08)
	out += _p("M102 120L106 74C92 70 90 56 96 50C100 46 106 52 108 60L110 22C110 12 121 12 121 23L122 52L126 12C127 2 138 4 138 14L134 54C142 46 152 48 150 58C150 66 148 70 142 78L140 120Z", BONE, INK, 4.0)
	out += _p("M128 60C136 54 146 56 142 66C138 70 132 70 128 66Z", INK)
	out += _cut(Vector2(116, 58), Vector2(124, 88), 4.6, INK) + _cut(Vector2(111, 40), Vector2(120, 42), 1.2, INK) + _cut(Vector2(127, 32), Vector2(136, 34), 1.2, INK) + _cut(Vector2(138, 84), Vector2(130, 112), 3.0, INK)
	# The house: black, crooked, its ridge a backbone.
	out += _p("M88 124C100 112 144 110 154 122L206 168L196 176L190 170L188 236L58 240L50 178L44 184L36 176Z", INK, BONE, 3.2)
	out += _p("M100 104L98 128L146 126L142 102Z", INK, BONE, 2.4)
	out += _p("M100 108L143 105L144 112L132 113L131 118L122 113L112 114L110 120L100 115Z", foe)
	for c: Array in [[86, 132, 46, 176, 4.4], [104, 132, 78, 172, 2.6], [120, 130, 114, 172, 3.6], [140, 130, 160, 170, 2.8], [156, 130, 196, 170, 4.8]]:
		out += _cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	out += _p("M92 238L90 198C92 178 112 172 124 174C142 174 152 186 152 200L150 238Z", BONE)
	for c: Array in [[90, 200, 66, 186, 4.0], [94, 188, 78, 170, 2.4], [152, 198, 178, 184, 5.0], [150, 214, 182, 214, 2.6], [90, 216, 64, 218, 3.0]]:
		out += _cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	out += _skull(Vector2(121, 208), 25, -4)
	for x: Array in [[64.0, 182.0, 60.0, 238.0], [180.0, 180.0, 184.0, 236.0]]:
		# Thigh bones for corner posts.
		out += _p("M%.0f %.0fq-7 -8 -2 -10q4 0 4 4q4 -5 7 -1q2 6 -4 9L%.0f %.0fq6 6 2 9q-5 0 -5 -4q-5 4 -8 0q-1 -6 5 -8Z" % [x[0], x[1], x[2] + 2, x[3] - 8], OLD, INK, 2.0)
	# Who carries it: crowns, and shoulders gone.
	for b: Array in [[40.0, 252.0, 1.0], [92.0, 260.0, 0.9], [146.0, 258.0, 1.0], [200.0, 250.0, 1.1]]:
		out += '<g transform="translate(%.0f %.0f) scale(%.2f)">' % b
		out += _p("M-28 22C-24 -2 -14 -12 0 -12C14 -12 26 0 28 22Z", INK, BONE, 2.4) + _p("M-12 -4C-12 -18 -6 -22 1 -22C9 -22 13 -16 12 -4C8 6 -8 6 -12 -4Z", OLD, INK, 2.0)
		out += _p("M-12 -6L-13 -14L-8 -12L-6 -19L-1 -15L4 -20L6 -13L12 -15L12 -5L7 -9L2 -7L-4 -10Z", INK) + "</g>"
	return out


static func _inquisitor() -> String:
	var out := _glory(Vector2(112, 172), 66, 226, 27, 8, PI * 0.98, TAU + PI * 0.04)
	# The cross behind his shoulder: burnt timber, its edge alight.
	out += '<g transform="translate(210 84) rotate(9) scale(0.94)">'
	out += _p("M-9 196L-7 30L-34 24L-40 18L-33 14L-38 6L-7 8L-9 -40L-4 -46L-1 -38L5 -48L9 -38L8 6L40 0L48 6L41 10L46 18L8 28L10 196Z", BONE, INK, 4.0)
	out += _p("M8 6L40 0L48 6L41 10L46 18L38 20L34 10L9 14ZM8 4L9 -38L5 -48L2 -40L4 -8Z", foe)
	out += _cut(Vector2(-2, -34), Vector2(-1, 60), 2.0, INK) + _cut(Vector2(-28, 16), Vector2(-4, 18), 1.6, INK) + _cut(Vector2(2, 60), Vector2(0, 170), 2.6, INK) + "</g>"
	# A steeple of black cloth that nods over.
	out += _p("M4 264C20 226 48 204 70 190C66 150 66 92 84 50C94 24 118 8 144 14C172 20 190 44 186 78L180 92L170 76C166 54 152 44 140 50C132 60 140 120 152 186C184 200 206 226 222 264Z", INK, BONE, 3.4)
	out += _cut(Vector2(78, 178), Vector2(128, 22), 7.0, BONE, -8.0)
	out += _cut(Vector2(150, 22), Vector2(180, 78), 4.6, BONE, 6.0)
	out += _cut(Vector2(94, 160), Vector2(104, 74), 2.4, BONE, -3.0)
	for c: Array in [[146, 176, 134, 106, 3.2], [140, 180, 126, 132, 1.8]]:
		out += _cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# Two slits.
	out += _cut(Vector2(84, 152), Vector2(110, 164), 6.0, BONE, 2.0) + _cut(Vector2(148, 154), Vector2(122, 164), 5.0, BONE, -2.0)
	# The collar, and a band down the front.
	out += _p("M62 196C84 214 136 216 162 190L172 200C150 226 78 228 52 206Z", BONE, INK, 2.4) + _cut(Vector2(70, 204), Vector2(110, 216), 2.0, INK) + _cut(Vector2(160, 200), Vector2(130, 214), 2.4, INK)
	out += _p("M106 222L126 221L128 264L118 252L110 264Z", foe)
	for c: Array in [[18, 262, 56, 216, 5.0], [44, 262, 70, 224, 2.6], [70, 264, 84, 232, 4.0], [200, 262, 170, 212, 5.6], [176, 264, 160, 226, 2.6], [150, 264, 144, 234, 3.6]]:
		out += _cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4])
	# The chain hangs across him.
	for k in 7:
		var at := Vector2(34 + k * 13.0, 234 + 12.0 * sin(k * 0.52) + (3.0 if k % 2 else 0.0))
		out += '<g transform="translate(%.1f %.1f) rotate(%.1f)">' % [at.x, at.y, 24.0 - k * 8.0]
		out += _p("M-10 0C-10 -7 10 -7 10 0C10 7 -10 7 -10 0ZM-5 0C-5 3 5 3 5 0C5 -3 -5 -3 -5 0Z" if k % 2 == 0 else "M-9 -3L9 -2L9 3L-9 2Z", BONE, INK, 2.0) + "</g>"
	return out


static func _bell() -> String:
	var out := ""
	# What it says: broken strokes flung off the lip.
	for k in 22:
		var a := lerpf(-0.10, PI + 0.10, (k + 0.3 * _roll(k, 5)) / 21.0)
		var d := Vector2.from_angle(a)
		var c := Vector2(116, 150)
		var from := 98.0 + 16.0 * _roll(k, 2)
		out += _cut(c + d * from, c + d * (from + 26.0 + 62.0 * _roll(k, 9)), 2.4 + 2.6 * _roll(k, 4), BONE if k % 5 != 2 else foe)
	out += _p("M18 22L34 4L226 14L232 34L220 46L24 42Z", INK, BONE, 3.2)
	out += _cut(Vector2(30, 14), Vector2(150, 18), 3.6) + _cut(Vector2(226, 24), Vector2(168, 26), 2.4) + _cut(Vector2(60, 34), Vector2(120, 36), 1.8)
	for x: float in [96.0, 107.0, 119.0, 130.0]:
		out += _p("M%.0f 8L%.0f 8L%.0f 52L%.0f 52Z" % [x, x + 7, x + 9, x + 2], OLD, INK, 1.6)
	out += '<g transform="rotate(-11 118 44)">'
	out += _p("M96 46C98 56 108 58 118 58C130 58 138 54 140 46L150 48C150 58 146 64 140 68C164 80 170 104 174 132C178 162 188 178 208 196L206 214L180 222L120 226L62 220L30 212L30 196C50 178 60 160 64 130C68 102 76 80 98 68C90 64 86 56 86 48Z", INK, BONE, 3.4)
	out += _p("M30 198C80 214 160 214 207 197L206 214L186 220L176 210L160 224L120 226L92 222L84 213L70 221L30 212Z", foe)
	out += _cut(Vector2(48, 194), Vector2(98, 78), 10.0, BONE, -8.0) + _cut(Vector2(72, 190), Vector2(94, 110), 3.4, BONE, -4.0) + _cut(Vector2(182, 190), Vector2(160, 108), 3.6, BONE, 4.0)
	# A cross of four blows.
	out += _cut(Vector2(130, 188), Vector2(126, 134), 5.4) + _cut(Vector2(126, 94), Vector2(127, 128), 4.8) + _cut(Vector2(158, 128), Vector2(130, 130), 4.2) + _cut(Vector2(98, 136), Vector2(122, 131), 4.6)
	out += _p("M104 226L108 238C96 248 100 264 120 266C140 264 144 246 132 238L134 224Z", INK, BONE, 3.0) + _cut(Vector2(104, 250), Vector2(128, 258), 4.0) + "</g>"
	# Under it, on its back.
	out += _p("M150 250C160 238 188 236 204 242C216 246 226 244 236 240C232 252 218 254 208 254C196 262 168 262 150 250Z", BONE, INK, 2.0) + _cut(Vector2(152, 251), Vector2(124, 260), 2.4, BONE, 4.0)
	for x: float in [168.0, 176.0, 194.0, 200.0]:
		out += _wedge(Vector2(x, 244), Vector2(x + 3, 230), 4.4, BONE)
	return out


# ------------------------------------------------------------------ the fourth
## A great feather: a black scythe with its edge lit.
static func _scythe(root: Vector2, angle: float, long: float, side: float, lit: bool) -> String:
	var out := '<g transform="translate(%.2f %.2f) rotate(%.2f) scale(1 %.0f)">' % [root.x, root.y, rad_to_deg(angle), side]
	var w := long * 0.15
	out += _p("M0 %.2fC%.2f %.2f %.2f %.2f %.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fL%.2f %.2fL%.2f %.2fL0 %.2fZ" % [-w * 0.4, long * 0.3, -w * 1.3, long * 0.7, -w * 1.1, long, w * 0.9,
		long * 0.86, w * 0.7, long * 0.74, w * 0.9, long * 0.66, w * 0.75, long * 0.60, w * 1.25, long * 0.42, w * 0.80, w * 0.5], INK, INK, 2.0)
	# No line goes round it: the light lies on the upper edge, fat at the shoulder of
	# the blade and gone at its root, and two notches of the torn edge catch some.
	var fat := w * (0.62 if lit else 0.34)
	out += _p("M%.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fZ" % [long * 0.04, -w * 0.42, long * 0.3, -w * 1.3, long * 0.7, -w * 1.1, long, w * 0.9, long * 0.72, -w * 1.1 + fat * 1.3, long * 0.36, -w * 1.2 + fat, long * 0.04, -w * 0.42], BONE)
	out += _cut(Vector2(long * 0.99, w * 0.86), Vector2(long * 0.76, w * 0.80), w * 0.13) + _cut(Vector2(long * 0.62, w * 1.22), Vector2(long * 0.34, w * 0.92), w * (0.10 if lit else 0.16))
	if lit:
		out += _cut(Vector2(long * 0.90, w * 0.45), Vector2(long * 0.30, w * 0.10), w * 0.16, BONE, w * 0.2)
	return out + "</g>"


static func _wing(at: Vector2, side: float, spread: float, reach: float) -> String:
	var out := ""
	for k in 7:
		var t := k / 6.0
		var long: float = [52.0, 74.0, 64.0, 94.0, 80.0, 112.0, 96.0][k] * reach
		var way: float = lerpf(1.30, lerpf(1.05, -0.62, spread), pow(t, 0.9)) + [0.0, 0.10, -0.06, 0.05, -0.08, 0.02, 0.0][k]
		var root := at + Vector2(side * (6.0 + 46.0 * t * lerpf(0.4, 1.0, spread)), -10.0 * t * spread)
		out += _scythe(root, way if side > 0.0 else PI - way, long, side, k in [1, 4, 6])
	out += _p("M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ" % [at.x, at.y - 10, at.x + side * 28, at.y - 34 * spread - 8, at.x + side * (30 + 34 * spread), at.y - 14 * spread, at.x + side * 22, at.y + 8, at.x, at.y + 16], INK, BONE, 1.6)
	out += _cut(at + Vector2(side * 8, -9 - 8 * spread), at + Vector2(side * (30 + 26 * spread), -14 * spread - 2), 2.2, BONE, -3.0 * side)
	return out


## Its mask. 0 the lids are down, 1 they part, 2 it looks.
static func _mask(c: Vector2, scale_by: float, open: int) -> String:
	var out := '<g transform="translate(%.1f %.1f) scale(%.3f)">' % [c.x, c.y, scale_by]
	out += _p("M0 -30C10 -30 18 -22 20 -9C21 4 15 16 9 25C5 30 1 32 -1 31C-8 28 -14 17 -17 4C-20 -8 -17 -22 -10 -28C-7 -30 -3 -30 0 -30Z", BONE, INK, 3.0)
	out += _cut(Vector2(1, -11), Vector2(-16, -9), 1.6, INK, -2.0) + _cut(Vector2(2, -11), Vector2(17, -11), 1.5, INK, 2.2)
	out += _cut(Vector2(0, -12), Vector2(3, 9), 1.5, INK, 1.2)
	out += _cut(Vector2(-6, 18), Vector2(6, 17.4), 1.3, INK, 0.8)
	for side: float in [-1.0, 1.0]:
		var e := Vector2(side * 9.2 - 0.4, -3.0)
		if open == 0:
			out += _cut(e + Vector2(-7, -1), e + Vector2(7, -1), 2.4, INK, -3.0)
		else:
			var h := 2.4 if open == 1 else 4.6
			out += _p("M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ" % [e.x - 7, e.y, e.x, e.y - h * 1.8, e.x + 7, e.y - 0.6, e.x, e.y + h * 1.4, e.x - 7, e.y], INK)
			out += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/><circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % [e.x, e.y - 0.4, h * 0.72, foe, e.x, e.y - 0.4, h * 0.30, INK]
	for h: Array in [[19.6, -6, 11, -1, 1.0], [19, 1, 8, 5, 1.4], [16.6, 8, 9, 10, 0.9], [13.6, 15, 6, 16, 1.2], [10, 22, 5, 22, 0.8]]:
		out += _cut(Vector2(h[0], h[1]), Vector2(h[2], h[3]), h[4], INK)
	out += _cut(Vector2(-8, -28), Vector2(-12, -14), 1.2, INK, 1.0)
	return out + "</g>"


## Three drawings: shut, opening, and looking.
static func _angel(drawn: int) -> String:
	var c := Vector2(160, 66)
	var out := ""
	if drawn > 0:
		out += _glory(c, 44, [0.0, 96.0, 190.0][drawn], 31, 4)
	for side: float in [-1.0, 1.0]:
		out += _wing(Vector2(160 + side * 16, 84), side, [0.0, 0.45, 1.0][drawn], [0.78, 0.95, 1.16][drawn])
	# The halo is black: a ring of stones with spikes, two of them gone.
	for k in 17:
		if k in [5, 11]:
			continue
		var a := TAU * k / 17.0 + 0.05 * sin(k * 2.7)
		var d := Vector2.from_angle(a)
		var e := d.orthogonal()
		var long: float = 42.0 + 14.0 * _roll(k, 6)
		out += _poly([c + d * 28 - e * 4.4, c + d * 36 - e * 5.8, c + d * long, c + d * 36 + e * 5.4, c + d * 28 + e * 4.4], INK, BONE, 1.0)
		if k % 3 == 0:
			out += _cut(c + d * (long - 3.0), c + d * 29, 1.3)
	# The robe hangs like a nail.
	out += _p("M160 62C138 64 128 78 126 92C120 100 132 108 140 112C146 132 152 150 158 182C164 150 172 132 180 112C190 106 200 100 194 90C190 76 180 64 160 62Z", INK, BONE, 2.0)
	out += _cut(Vector2(157, 176), Vector2(146, 104), 3.4, BONE, 1.0) + _cut(Vector2(162, 168), Vector2(174, 108), 2.2, BONE, -1.0) + _cut(Vector2(160, 150), Vector2(158, 112), 1.6)
	# The hood.
	out += _p("M134 92C128 60 138 30 160 22C176 16 178 10 180 2C188 18 190 30 187 40C194 58 192 76 186 92C176 104 144 104 134 92Z", INK, BONE, 1.8)
	out += _cut(Vector2(142, 36), Vector2(174, 18), 2.8, BONE, -2.0)
	out += _mask(Vector2(160, 64), 1.02, drawn)
	if drawn > 0:
		# The sword before it, point down.
		out += _p("M156 104L164 104L166 160L160 182L154 160Z", INK, BONE, 1.6) + _p("M161 106L164 106L166 160L160 180Z", foe) + _cut(Vector2(157.5, 160), Vector2(158.6, 108), 1.2)
		out += _p("M134 100C146 104 152 104 160 103C168 104 176 104 182 96L180 106C172 110 164 109 160 109C150 109 142 109 134 100Z", INK, BONE, 1.4)
	return out


## The halo in two, the mask with a rat on it, and the sword standing in the street.
static func _won() -> String:
	var c := Vector2(160, 58)
	var out := ""
	for half: float in [-1.0, 1.0]:
		out += '<g transform="translate(%.1f %.1f) rotate(%.1f)">' % [c.x + half * 13, c.y + (5.0 if half < 0.0 else 0.0), half * 15.0]
		for k in 18:
			var a := TAU * (k + 0.4) / 18.0 + 0.05 * sin(k * 2.7)
			var d := Vector2.from_angle(a)
			if d.x * half < 0.06 or k in [3, 12]:
				continue
			var e := d.orthogonal()
			var long: float = 46.0 + 26.0 * _roll(k, 6)
			out += _poly([c * 0.0 + d * 30 - e * 4.6, d * 40 - e * 6.2, d * long, d * 40 + e * 5.6, d * 30 + e * 4.6], BONE)
			out += _cut(d * (long - 5.0), d * 31, 1.5, INK)
		out += "</g>"
	# The sword.
	out += _p("M155 22L165 22L167 96L161 116L153 96Z", BONE, INK, 2.4) + _p("M162 24L165 24L167 96L161 112Z", foe) + _cut(Vector2(158, 98), Vector2(158.4, 26), 1.4, INK)
	out += _p("M128 18C144 24 152 23 160 22C170 23 180 22 188 12L186 22C178 29 168 29 160 29C148 29 138 28 128 18Z", BONE, INK, 2.0) + _p("M156 2L164 2L164 20L156 20Z", OLD, INK, 1.6)
	# The street, and what fell.
	out += _p("M70 118C110 108 140 114 160 110C190 106 220 116 252 112C238 120 214 120 190 119C150 124 110 122 70 118Z", BONE)
	out += '<g transform="rotate(-62 112 104)">' + _mask(Vector2(112, 104), 0.74, 0) + "</g>"
	for f: Array in [[198.0, 112.0, -0.16, 44.0], [226.0, 114.0, -2.9, 34.0], [84.0, 116.0, 2.9, 30.0]]:
		out += _scythe(Vector2(f[0], f[1]), f[2], f[3], 1.0, true)
	# He sits on its face.
	out += '<g transform="translate(112 86) scale(0.52)">' + _p("M-22 14C-28 2 -22 -14 -8 -18C2 -30 18 -32 24 -20C34 -18 40 -12 44 -8C36 -2 28 -2 24 0C26 8 22 16 16 18L18 22L6 22L6 18L-12 20L-10 24L-22 24Z", INK, BONE, 3.2)
	out += _p("M8 -24C6 -34 16 -36 18 -26Z", BONE) + _cut(Vector2(-18, 8), Vector2(6, -16), 3.0, BONE, -3.0) + '<circle cx="25" cy="-13" r="3.4" fill="#b02a1c"/>'
	out += _cut(Vector2(-20, 20), Vector2(-58, 8), 3.0, BONE, -10.0) + "</g>"
	return out
