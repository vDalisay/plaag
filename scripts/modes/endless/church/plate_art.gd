extends RefCounted
## The Church's plates: black blocks with the light cut out round the figure, the
## enemy ink on what strikes. Built as SVG and rasterised on a worker thread.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const INK := "#171310"
const BONE := "#efe2c2"
const OLD := "#d3c19a"
const RED := "#98291f"
const SMALL := Rect2(0, 0, 240, 260)
const WHOLE := Rect2(0, 0, 320, 180)

static var foe := ""


static func list() -> Dictionary:
	foe = "#" + Cast.bright().to_html(false)
	return {
		"reliquary": Emblems.image(Emblems.svg(SMALL, _reliquary()), 4.2),
		"inquisitor": Emblems.image(Emblems.svg(SMALL, _inquisitor()), 4.2),
		"bell": Emblems.image(Emblems.svg(SMALL, _bell()), 4.2),
		"cherub": Emblems.image(Emblems.svg(SMALL, _cherub()), 4.2),
		"forsworn": Emblems.image(Emblems.svg(SMALL, _forsworn()), 4.2),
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
	# A split in the sun, and the nail marks on the two blessing fingers.
	for i in 12:
		var angle := lerpf(3.21, 6.21, float(i) / 11)
		var d := Vector2.from_angle(angle)
		if absf(d.x) > 0.39:
			out += _cut(Vector2(122,74) + d*37, Vector2(122,74) + d*54, 3.4, foe, 1.0)
	out += _p("M112 30L113 18 118 18 117 28Z M129 22L131 9 135 10 134 19Z M115 63L122 58 124 72Z", INK)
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
	for side: float in [-1,1]:
		for i in 4:
			var start := Vector2(121 + side * (11.0 + i*6), 137 + i*3)
			out += _wedge(start, start + Vector2(side*9, 18 - i*2), 3.2, BONE)
	out += _p("M107 202L116 205 113 210Z M125 205L133 202 131 210Z", foe)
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
	out += _p("M87 153L107 162 95 164Z M124 163L144 155 139 164Z", foe)
	for i in 7:
		var h := Vector2(112 + 2.4*i, 144 - 13.0*i)
		out += _cut(h, h + Vector2(-4, 7), 2.0, BONE)
	out += _p("M107 169L112 190 116 171 122 199 128 176 129 193 142 184 130 207 103 208 97 195Z", INK)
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


## The bell seen from under it: its mouth gapes at us, what it says breaks out round
## the lip, the dead hang in it for a clapper and two pull the ropes.
static func _bell() -> String:
	var c := Vector2(120, 166)
	var out := _glory(c, 100, 230, 25, 12, -0.5, PI + 0.5)
	# The headstock, split and bound.
	out += _p("M8 24L22 6L104 14L132 8L228 18L236 34L222 44L138 36L96 42L14 40Z", INK, BONE, 3.0)
	for q: Array in [[20, 14, 92, 20, 3.4], [224, 24, 150, 20, 4.0], [24, 34, 80, 34, 2.2], [214, 38, 164, 32, 2.4]]:
		out += _cut(Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[4])
	for x: float in [92.0, 105.0, 124.0, 137.0]:
		out += _p("M%.0f 6L%.0f 5L%.0f 56L%.0f 58Z" % [x, x + 8, x + 5, x - 3], BONE, INK, 2.2)
	# The waist of it, going away from us: black, lit down one side.
	out += _p("M92 60C82 54 88 46 100 46L142 46C154 46 158 54 150 60C172 64 180 84 186 106C192 128 208 142 226 158L14 160C32 144 48 128 54 106C60 84 70 64 92 60Z", INK, BONE, 3.4)
	out += _cut(Vector2(38, 142), Vector2(98, 62), 15.0, BONE, 9.0) + _cut(Vector2(70, 122), Vector2(104, 70), 4.6, BONE, 3.0)
	out += _cut(Vector2(204, 142), Vector2(160, 72), 5.4, BONE, -8.0) + _cut(Vector2(172, 116), Vector2(152, 72), 2.8, BONE, -2.0) + _cut(Vector2(86, 58), Vector2(154, 58), 3.4, BONE, 2.0)
	# The cross and the split are visible before the clapper turns out.
	out += _p("M116 64L124 63 123 75 139 72 137 80 123 81 121 106 116 97 116 82 100 83 99 76 116 76Z", BONE)
	out += _p("M119 68L123 79 120 96Z M146 65L165 90 158 95 179 126 168 126 153 94 160 89Z", foe)
	# Its lip: a ring of bone, the Church's ink on it, broken where it cracked.
	out += _p("M8 168C6 128 58 108 120 108C184 108 234 130 232 168C232 210 182 236 120 236C56 236 10 210 8 168Z", BONE, INK, 4.0)
	out += _p("M14 168C14 134 62 114 120 114C178 114 226 134 226 168C226 204 178 229 120 229C62 229 14 204 14 168ZM24 169C25 198 66 219 120 219C174 219 215 198 216 169C215 142 174 123 120 123C66 123 25 142 24 169Z", foe)
	for k in 13:
		# Bites, none like the next.
		var at := TAU * (k + 0.6 * _roll(k, 3)) / 13.0
		var d := Vector2(cos(at) * 1.38, sin(at) * 0.78)
		var wide := Vector2(-sin(at) * 1.38, cos(at) * 0.78) * (2.0 + 4.0 * _roll(k, 8))
		out += _poly([c + d * 76 - wide, c + d * 76 + wide, c + d * (66.0 + 3.0 * _roll(k, 2))], INK)
	out += _p("M27 169C29 144 68 127 120 127C172 127 211 144 213 169C211 196 172 215 120 215C68 215 29 196 27 169Z", INK)
	# Inside, what light there is runs round it, and looks like teeth.
	for k in 22:
		var at := PI * 1.06 + PI * 0.90 * (k + 0.5 * _roll(k, 5)) / 22.0
		var d := Vector2(cos(at) * 1.36, sin(at) * 0.62)
		out += _wedge(c + Vector2(0, 2) + d * 64, c + Vector2(0, 8) + d * (34.0 + 20.0 * _roll(k, 9)), 3.0 + 4.0 * _roll(k, 4), BONE)
	for k in 9:
		var at := PI * 0.08 + PI * 0.84 * (k + 0.5 * _roll(k, 15)) / 9.0
		var d := Vector2(cos(at) * 1.36, sin(at) * 0.62)
		out += _wedge(c + Vector2(0, 2) + d * 66, c + d * (50.0 + 8.0 * _roll(k, 19)), 3.0 + 2.0 * _roll(k, 14), OLD)
	# Cracked from the lip up through the waist.
	out += _p("M196 222L188 208L192 198L198 196L196 208L206 216ZM196 136L190 122L194 112L182 100L186 88L176 74L192 88L190 100L201 112L198 122L206 140Z", INK, BONE, 1.2)
	# Those who hang behind.
	for h: Array in [[68.0, 128.0, -7.0, 0.72], [176.0, 130.0, 9.0, 0.62]]:
		out += '<g transform="translate(%.0f %.0f) rotate(%.0f) scale(%.2f)">' % h
		out += _cut(Vector2(0, -16), Vector2(1, 14), 3.0, OLD)
		out += _p("M-13 22C-20 40 -18 64 -14 86L-9 78L-4 92L2 80L8 94L12 80C18 62 18 38 12 22Z", INK, OLD, 3.4) + _cut(Vector2(-8, 76), Vector2(-9, 30), 5.0, OLD) + _cut(Vector2(5, 80), Vector2(6, 40), 4.0, OLD)
		out += _skull(Vector2(1, 18), 13, 16) + "</g>"
	# The clapper: a monk, hung by the neck, feet bound, out over the lip.
	out += '<g transform="translate(118 112) rotate(5) scale(0.90)">'
	out += _p("M-3 -2L3 -2L4 36L-4 36Z", BONE, INK, 1.6) + _cut(Vector2(-3, 8), Vector2(4, 12), 2.0, INK) + _cut(Vector2(-3, 20), Vector2(4, 24), 2.0, INK)
	out += _p("M-18 58C-28 74 -32 92 -30 116L-22 106L-18 124L-10 112L-4 128L4 112L12 126L18 108L28 120C32 96 28 72 18 58C8 52 -8 52 -18 58Z", INK, BONE, 3.4)
	out += _cut(Vector2(-22, 108), Vector2(-14, 62), 7.0, BONE, 2.0) + _cut(Vector2(-8, 114), Vector2(-6, 72), 3.4, BONE, 1.0) + _cut(Vector2(20, 108), Vector2(15, 66), 5.0, BONE, -2.0) + _cut(Vector2(8, 112), Vector2(6, 84), 2.6)
	# Its arms are tied behind it; a stole hangs.
	out += _p("M-6 64L6 64L9 100L3 94L-2 104L-7 96Z", foe)
	for s: float in [-1.0, 1.0]:
		# Feet.
		out += _p("M%.0f 118L%.0f 120L%.0f 150L%.0f 160L%.0f 160L%.0f 146Z" % [s * 4 - 5, s * 4 + 5, s * 6 + 5, s * 10 + 5, s * 7 - 7, s * 5 - 4], BONE, INK, 2.4)
		for toe in 3:
			out += _cut(Vector2(s * 8 - 5 + toe * 4, 160), Vector2(s * 8 - 5 + toe * 4, 153), 1.4, INK)
	out += _p("M-12 128L12 126L13 133L-11 135Z", OLD, INK, 2.0)
	out += _p("M-14 52C-6 64 14 66 22 54L23 62C12 74 -8 72 -16 60Z", BONE, INK, 2.0)
	out += _skull(Vector2(5, 38), 24, 20) + "</g>"
	# The ringers, and the ropes they have of it: hoods with no face, two lights in them.
	for r: Array in [[26.0, 226.0, 1.0, 17.0, 30.0], [214.0, 224.0, -1.0, 226.0, 34.0]]:
		var hand := Vector2(r[0] + r[2] * 20, r[1] - 40)
		out += _poly([Vector2(r[3] - 2.4, r[4]), Vector2(r[3] + 2.4, r[4]), hand + Vector2(2.6, 40), hand + Vector2(-2.6, 40)], BONE, INK, 2.4)
		for k in 10:
			var at := Vector2(r[3], r[4]).lerp(hand + Vector2(0, 40), (k + 0.5) / 10.0)
			out += _cut(at + Vector2(-3, -3), at + Vector2(3, 3), 1.8, INK)
		out += '<g transform="translate(%.0f %.0f) scale(%.0f 1)">' % [r[0], r[1], r[2]]
		out += _p("M16 24C26 8 28 -14 24 -32L15 -34C14 -18 8 -2 -4 10Z", INK, BONE, 3.0) + _p("M-6 18C2 4 10 -10 13 -24L23 -20C22 -2 14 18 4 28Z", INK, BONE, 3.0)
		out += _p("M12 -30L27 -34L29 -44L25 -50L13 -46ZM10 -16L24 -18L26 -28L13 -27Z", BONE, INK, 2.4) + _cut(Vector2(14, -40), Vector2(27, -42), 1.6, INK) + _cut(Vector2(12, -22), Vector2(24, -24), 1.6, INK)
		out += _p("M-40 44C-40 22 -34 8 -22 2C-28 -16 -16 -32 -2 -28C8 -24 10 -10 4 2C14 8 24 22 26 44Z", INK, BONE, 3.4)
		out += _cut(Vector2(-30, 42), Vector2(-20, 8), 7.0, BONE, 2.0) + _cut(Vector2(-10, 42), Vector2(-8, 14), 3.4) + _cut(Vector2(14, 42), Vector2(4, 16), 4.0) + _cut(Vector2(-21, -2), Vector2(-4, -26), 5.4, BONE, 5.0)
		out += _cut(Vector2(-12, -8), Vector2(-4, -5), 4.4, foe) + _cut(Vector2(6, -9), Vector2(0, -5), 4.0, foe) + "</g>"
	return out


# ------------------------------------------------------------------ under the tree
## The Forsworn, seen from below as the pilgrims at his feet see him: the King's bough
## over him, the rope from it to his neck, his ring of hooks against the light, his
## helm split, his great pauldrons, and his sword coming down at us in the enemy's ink.
static func _forsworn() -> String:
	var out := _glory(Vector2(120, 80), 66, 250, 27, 47, PI * 0.94, TAU + PI * 0.06)
	# The bough, and the rope off it.
	out += _p("M-6 30L30 18L78 23L120 12L170 16L214 5L248 9L248 30L206 31L168 37L122 30L80 41L34 38L-6 48Z", INK, BONE, 3.0)
	out += _cut(Vector2(8, 30), Vector2(70, 22), 3.4) + _cut(Vector2(150, 22), Vector2(232, 11), 3.0, BONE, 1.5)
	out += _poly([Vector2(120, 27), Vector2(127, 27), Vector2(131, 120), Vector2(124, 120)], BONE, INK, 2.2)
	for k in 8:
		var at := Vector2(123.5, 27).lerp(Vector2(127.5, 120), (k + 0.4 + 0.3 * _roll(k, 61)) / 8.0)
		out += _cut(at + Vector2(-3.2, -2.6), at + Vector2(3.2, 2.6), 1.5, INK)
	# His ring of hooks, broken, behind the helm.
	# One black too, under one bone line: rims first, then the blacks.
	var hc := Vector2(120, 92)
	var iron: Array = []
	for arc: Vector2 in [Vector2(PI * 1.06, PI * 1.6), Vector2(PI * 1.68, PI * 1.95)]:
		var ring: Array = []
		for k in 7:
			ring.append(hc + Vector2.from_angle(lerpf(arc.x, arc.y, k / 6.0)) * 66.0)
		for k in 7:
			ring.append(hc + Vector2.from_angle(lerpf(arc.y, arc.x, k / 6.0)) * 56.0)
		iron.append(ring)
	for h: Array in [[PI * 1.12, 18.0, -1.0], [PI * 1.31, 24.0, -1.0], [PI * 1.5, 20.0, 1.0], [PI * 1.76, 23.0, 1.0], [PI * 1.92, 16.0, 1.0]]:
		var d := Vector2.from_angle(h[0])
		var s: Vector2 = d.orthogonal() * float(h[2])
		var root := hc + d * 61.0
		var long: float = h[1] + 3.0
		iron.append([root - s * 3.4, root + d * long + s * -2.6, root + d * (long + 5.0) + s * 3.0, root + d * (long - 1.0) + s * 10.0, root + d * (long - 7.0) + s * 11.0, root + d * (long - 4.0) + s * 7.0, root + d * (long - 1.0) + s * 3.6, root + d * 2.0 + s * 3.4])
	for piece: Array in iron:
		out += _poly(piece, BONE, BONE, 5.0)
	for piece: Array in iron:
		out += _poly(piece, INK)
	# One black: the body, the helm sunk in it, the pauldrons over both. All their rims
	# are printed first and all their blacks over them, so one bone line runs round the
	# whole and none round a part; the lames part by the light cut along their tops.
	var parts := ["M84 116L156 112L164 200L174 266L66 266L76 200Z", "M90 62L95 50L146 46L153 57L155 124L122 131L87 126Z",
		"M-6 106L18 90L62 82L94 95L98 122L60 117L22 126L-6 140Z", "M-6 134L24 120L62 113L96 119L98 146L58 141L20 152L-6 168Z", "M-6 162L22 148L58 139L94 145L92 172L54 167L16 180L-6 196Z",
		"M246 112L224 98L184 92L152 102L148 126L182 121L218 130L246 141Z", "M246 140L220 126L184 119L150 126L150 150L186 145L220 156L246 172Z", "M246 168L222 154L190 147L152 152L154 176L176 169L190 182L204 171L226 184L246 198Z"]
	for l: String in parts:
		out += _p(l, BONE, BONE, 6.0)
	for l: String in parts:
		out += _p(l, INK)
	out += _p("M108 176L134 175L142 266L100 266Z", OLD)
	out += _p("M111 196L113 236L119 236L118 203L133 202L133 196Z", INK) + _poly([Vector2(127.5, 202), Vector2(130.5, 202), Vector2(130.5, 214), Vector2(127.5, 214)], INK) + _p("M129 213L134 219L129 225L124 219Z", INK)
	out += _cut(Vector2(97, 54), Vector2(145, 50), 3.6) + _cut(Vector2(130, 56), Vector2(124, 94), 9.0, BONE, 2.0) + _cut(Vector2(124, 92), Vector2(127, 124), 5.0, BONE, -1.6)
	# Through the split, the eye: bone, its heart red, a slit of black down it.
	out += _p("M118 76L127 68L135 77L132 92L122 95Z", BONE, INK, 2.0) + _p("M122 82L127 77L131 82L128 89L123 89Z", RED) + _cut(Vector2(127, 74), Vector2(126, 92), 1.6, INK)
	# The noose: the knot under his helm, the loop slack down his chest.
	out += _poly([Vector2(96, 128), Vector2(103, 126), Vector2(124, 170), Vector2(119, 175)], BONE) + _poly([Vector2(156, 124), Vector2(162, 127), Vector2(124, 175), Vector2(119, 171)], BONE)
	out += _p("M120 118L134 116L137 134L121 136Z", BONE) + _cut(Vector2(121, 123), Vector2(135, 121), 1.6, INK) + _cut(Vector2(122, 129), Vector2(136, 127), 1.6, INK)
	out += _cut(Vector2(-2, 106), Vector2(70, 85), 5.0, BONE, -2.4) + _cut(Vector2(4, 134), Vector2(66, 115), 3.4, BONE, -1.4) + _cut(Vector2(10, 163), Vector2(52, 145), 2.6) + _cut(Vector2(60, 118), Vector2(92, 121), 2.2)
	out += _cut(Vector2(244, 112), Vector2(184, 95), 3.4, BONE, 1.6) + _cut(Vector2(240, 141), Vector2(190, 122), 2.4) + _cut(Vector2(236, 169), Vector2(206, 154), 1.8)
	# The sword, heaved over his left shoulder and coming down at us.
	var hilt := Vector2(200, 84)
	var tip := Vector2(14, 262)
	var along := (tip - hilt).normalized()
	var side := along.orthogonal()
	# Black iron under one bone line; the light lifted along its back, and the enemy's ink
	# only on the edge that is coming at us.
	out += _poly([hilt + side * 13.0, hilt - side * 13.0, tip - side * 3.0 - along * 16.0, tip, tip + side * 4.0 - along * 18.0], INK, BONE, 2.6)
	out += _poly([hilt - side * 13.0 + along * 12.0, hilt - side * 7.5 + along * 12.0, tip - side * 0.5 - along * 22.0, tip, tip - side * 3.0 - along * 16.0], foe)
	out += _cut(hilt + side * 7.0 + along * 26.0, tip + side * 1.5 - along * 70.0, 4.2, BONE, 1.4)
	for k in 4:
		var at := hilt.lerp(tip, 0.2 + 0.19 * k + 0.05 * _roll(k, 67))
		var s := 1.0 if k % 2 == 0 else -1.0
		out += _poly([at + side * s * 13.5, at + side * s * (6.0 + 3.0 * _roll(k, 71)) + along * 4.0, at + side * s * 13.5 + along * 9.0], INK)
	out += _poly([hilt - side * 30 + along * 3, hilt + side * 30 + along * 1, hilt + side * 28 - along * 6, hilt - side * 32 - along * 4], INK, BONE, 2.2)
	out += _poly([hilt - side * 5 - along * 4, hilt + side * 5 - along * 4, hilt + side * 5 - along * 28, hilt - side * 5 - along * 28], INK, BONE, 1.8)
	var fist := hilt - along * 16.0
	out += _p("M%.1f %.1fL%.1f %.1fL%.1f %.1fL%.1f %.1fL%.1f %.1fL%.1f %.1fZ" % [fist.x - 15, fist.y - 2, fist.x - 9, fist.y - 15, fist.x + 9, fist.y - 13, fist.x + 15, fist.y + 1, fist.x + 9, fist.y + 13, fist.x - 11, fist.y + 11], INK, BONE, 2.4)
	for k in 3:
		out += _cut(fist + Vector2(-11, -7 + k * 6.0), fist + Vector2(4, -8 + k * 6.0), 1.8)
	# The pilgrims under it: hoods with no face, bowed, one looking up.
	for r: Array in [[44.0, 236.0, 1.0, 1.05, -6.0], [104.0, 250.0, -1.0, 0.9, 12.0], [206.0, 240.0, -1.0, 1.0, -16.0]]:
		out += '<g transform="translate(%.0f %.0f) rotate(%.0f) scale(%.2f %.2f)">' % [r[0], r[1], r[4], r[2] * r[3], r[3]]
		out += _p("M-40 44C-40 22 -34 8 -22 2C-28 -16 -16 -32 -2 -28C8 -24 10 -10 4 2C14 8 24 22 26 44Z", INK, BONE, 3.4)
		out += _cut(Vector2(-30, 42), Vector2(-20, 8), 7.0, BONE, 2.0) + _cut(Vector2(-21, -2), Vector2(-4, -26), 5.4, BONE, 5.0) + "</g>"
	return out


# ------------------------------------------------------------------ the Countryside's
## The Cherub at the gate: four faces on one neck, each to its own quarter (the Man
## to us, the Lion and the Ox to either side, the Eagle over them), two wings raised
## and two drawn down over its body, and in its hand the sword that turns every way,
## alight; the ring of its fire along the foot.
static func _cherub() -> String:
	var c := Vector2(120, 104)
	var out := _glory(c, 60, 232, 26, 21, PI * 0.96, TAU + PI * 0.04)
	# The sword's turning: its fire run round the whole of it.
	for a: Array in [[-2.7, -1.9, 104.0, 3.2], [-1.5, -0.6, 110.0, 2.4], [-0.3, 0.5, 100.0, 3.0], [2.4, 3.2, 96.0, 2.0]]:
		var from: Vector2 = c + Vector2.from_angle(a[0]) * float(a[2])
		var to: Vector2 = c + Vector2.from_angle(a[1]) * float(a[2])
		out += _cut(from, to, a[3], foe, (to - from).length() * 0.16)
	for side: float in [-1.0, 1.0]:
		out += _cherub_wing_up(side)
	for side: float in [-1.0, 1.0]:
		out += _cherub_wing_down(side)
	# The neck they all come out of.
	out += _p("M104 116C104 130 100 146 96 156L144 156C140 146 136 130 136 116Z", INK, BONE, 2.6)
	out += _cut(Vector2(110, 152), Vector2(112, 124), 2.4, BONE) + _cut(Vector2(130, 150), Vector2(128, 126), 1.6, BONE)
	out += _cherub_eagle(Vector2(120, 54))
	out += _cherub_lion(Vector2(80, 104))
	out += _cherub_ox(Vector2(160, 102))
	out += _cherub_man(Vector2(120, 104))
	out += _cherub_sword(Vector2(178, 190), Vector2(228, 66))
	# The ring of its fire, along the foot.
	for k in 14:
		var x := -6.0 + k * 18.6 + 4.0 * _roll(k, 23)
		var tall := 20.0 + 14.0 * _roll(k, 29)
		var sway := (_roll(k, 31) - 0.5) * 10.0
		out += _poly([Vector2(x - 9, 262), Vector2(x - 5, 250), Vector2(x - 7 + sway * 0.5, 242), Vector2(x + sway, 262 - tall), Vector2(x + 3 + sway * 0.4, 246), Vector2(x + 2, 252), Vector2(x + 9, 262)], foe, INK, 1.8)
		out += _cut(Vector2(x - 2, 260), Vector2(x + sway * 0.7, 262 - tall * 0.7), 1.2, INK)
	return out


static func _cherub_wing_up(s: float) -> String:
	var root := Vector2(120 + s * 12, 124)
	var tip := Vector2(120 + s * 116, 8)
	var back := Vector2(120 + s * 30, 160)
	var pts: Array = [root, Vector2(120 + s * 20, 76), Vector2(120 + s * 52, 34), tip]
	for k in range(1, 8):
		var t := float(k) / 8.0
		pts.append(tip.lerp(back, t - 0.5 / 8.0) + Vector2(s * (4.0 + 2.0 * _roll(k, 41)), 15.0 + 6.0 * _roll(k, 43)))
		pts.append(tip.lerp(back, t))
	var out := _poly(pts, INK, BONE, 2.6)
	# Tongues of fire point the way the raised wings sweep.
	for i in 5:
		var joint := root.lerp(tip, 0.52 + i * 0.09)
		out += _poly([joint, joint + Vector2(9*s,-11), joint + Vector2(14*s, -7), joint + Vector2(24*s,-14), joint + Vector2(10*s, -2)], foe)
	# The quills, cut from the arm of the wing out to each feather's point.
	for k in range(1, 8):
		var t := float(k) / 8.0
		var on_arm := Vector2(120 + s * 20, 80).lerp(tip, 1.0 - t * 0.86)
		var point: Vector2 = tip.lerp(back, t - 0.5 / 8.0) + Vector2(s * 4.0, 12.0)
		out += _cut(on_arm, point, 1.4 + 0.8 * _roll(k, 47), BONE, s * 3.0)
	out += _cut(Vector2(120 + s * 22, 80), Vector2(120 + s * 98, 20), 2.6, BONE, -s * 6.0)
	return out


static func _cherub_wing_down(s: float) -> String:
	var pts: Array = [Vector2(120 + s * 6, 136), Vector2(120 + s * 42, 140), Vector2(120 + s * 74, 168), Vector2(120 + s * 86, 212), Vector2(120 + s * 76, 250)]
	for k in range(1, 6):
		var x := 120 + s * (76.0 - 14.0 * k)
		pts.append(Vector2(x + s * 6.0, 258.0 - 4.0 * _roll(k, 53)))
		pts.append(Vector2(x, 244.0 + 2.0 * _roll(k, 59)))
	pts.append(Vector2(120 + s * 4, 250))
	var out := _poly(pts, INK, BONE, 2.6)
	for k in 5:
		var x := 120 + s * (12.0 + 14.0 * k)
		out += _cut(Vector2(x + s * 4.0, 148 + k * 4.0), Vector2(x + s * 4.0, 246), 1.2 + 0.9 * _roll(k, 61), BONE, s * 2.0)
	return out


## The Eagle over them, looking up and away, its beak hooked.
static func _cherub_eagle(at: Vector2) -> String:
	var out := '<g transform="translate(%.1f %.1f)">' % [at.x, at.y]
	out += _p("M-18 18C-22 0 -14 -16 2 -18C14 -18 22 -10 24 0L34 4C42 8 42 18 36 22L26 18C22 24 12 28 2 28C-8 28 -16 24 -18 18Z", INK, BONE, 2.4)
	out += _p("M22 -2C32 -4 42 2 42 12C42 20 36 22 32 20C34 14 30 8 22 8Z", BONE, INK, 2.0)
	out += _cut(Vector2(24, 8), Vector2(38, 14), 1.2, INK)
	out += '<circle cx="10" cy="0" r="4.6" fill="%s"/><circle cx="11" cy="0" r="2.0" fill="%s"/>' % [BONE, INK]
	out += _cut(Vector2(2, -6), Vector2(18, -6), 1.6, BONE, -2.0)
	for f: Array in [[-14, 2, -4, 20, 2.4], [-8, -8, 2, 14, 2.0], [-16, 14, -6, 26, 1.6], [0, 12, 10, 24, 1.4]]:
		out += _cut(Vector2(f[0], f[1]), Vector2(f[2], f[3]), f[4], BONE)
	return out + "</g>"


## The Lion to the left, turned to us: a broad face of bone with the black nose on its
## short muzzle, frowning, in a great ruff of mane like flames.
static func _cherub_lion(at: Vector2) -> String:
	var out := '<g transform="translate(%.1f %.1f) scale(1.18)">' % [at.x, at.y]
	var mane: Array = []
	for k in 22:
		var a := TAU * float(k) / 22.0 - PI * 0.5
		if k % 2 == 0:
			# A tongue of it, curled to the side as a flame is.
			var r := 33.0 + 8.0 * _roll(k, 67) + (5.0 if sin(a) > 0.3 else 0.0)
			mane.append(Vector2.from_angle(a + 0.10 * (1.0 if cos(a) > 0.0 else -1.0)) * Vector2(r * 0.92, r))
		else:
			mane.append(Vector2.from_angle(a) * Vector2(21.0, 23.0))
	out += _poly(mane, INK, BONE, 2.0)
	for k in 7:
		var a := TAU * (float(k) + 0.3) / 7.0 - PI * 0.3
		out += _cut(Vector2.from_angle(a) * 20.0, Vector2.from_angle(a + 0.16) * 33.0, 1.7 + 0.6 * _roll(k, 69), BONE, 3.0)
	# The ears, round, in the ruff.
	for s: float in [-1.0, 1.0]:
		out += '<circle cx="%.1f" cy="-20" r="4.6" fill="%s" stroke="%s" stroke-width="1.6"/>' % [s * 13.0, INK, BONE]
	out += _p("M-17 -15C-11 -22 11 -22 17 -15C21 -7 21 3 17 9C15 17 9 23 0 25C-9 23 -15 17 -17 9C-21 3 -21 -7 -17 -15Z", BONE, INK, 2.2)
	for side: float in [-1.0, 1.0]:
		# The frown, and the eye under it.
		out += _cut(Vector2(side * 2.0, -7), Vector2(side * 15.0, -11), 2.6, INK, -1.4 * side)
		var e := Vector2(side * 8.0, -2.0)
		out += _p("M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ" % [e.x - 5, e.y, e.x, e.y - 3.4, e.x + 5, e.y, e.x, e.y + 2.6, e.x - 5, e.y], INK)
		out += '<circle cx="%.1f" cy="%.1f" r="1.1" fill="%s"/>' % [e.x, e.y - 0.3, BONE]
		# The mouth drawn back from the nose, and the whisker spots.
		out += _cut(Vector2(0, 15), Vector2(side * 9.0, 18.5), 1.3, INK, 1.2)
		for j in 3:
			out += '<circle cx="%.1f" cy="%.1f" r="0.9" fill="%s"/>' % [side * (5.0 + 2.6 * j), 12.0 - 1.2 * (j % 2), INK]
	out += _cut(Vector2(0, -6), Vector2(0, 4), 1.4, INK)
	out += _poly([Vector2(-7.5, 4), Vector2(7.5, 4), Vector2(1.5, 11), Vector2(-1.5, 11)], INK)
	out += _cut(Vector2(0, 10), Vector2(0, 15), 1.2, INK)
	return out + "</g>"


## The Ox to the right, turned to us: horns out and up, a brow as broad as a door with
## the forelock curled on it, the long face, and the square muzzle of bone.
static func _cherub_ox(at: Vector2) -> String:
	var out := '<g transform="translate(%.1f %.1f) scale(1.1)">' % [at.x, at.y]
	for s: float in [-1.0, 1.0]:
		# A horn out from the poll and up; an ear under it like a leaf.
		out += _p("M%.1f -18C%.1f -24 %.1f -24 %.1f -30C%.1f -36 %.1f -44 %.1f -50C%.1f -42 %.1f -30 %.1f -22C%.1f -16 %.1f -14 %.1f -12Z" % [
			s * 10.0, s * 22.0, s * 34.0, s * 40.0, s * 44.0, s * 44.0, s * 40.0, s * 50.0, s * 50.0, s * 42.0, s * 30.0, s * 20.0, s * 12.0], BONE, INK, 2.2)
		out += _p("M%.1f -12C%.1f -16 %.1f -16 %.1f -10C%.1f -6 %.1f -4 %.1f -6Z" % [s * 18.0, s * 26.0, s * 34.0, s * 38.0, s * 30.0, s * 22.0, s * 18.0], INK, BONE, 1.6)
	out += _p("M-20 -20C-10 -26 10 -26 20 -20C22 -12 16 0 13 10C16 16 17 24 14 30C8 36 -8 36 -14 30C-17 24 -16 16 -13 10C-16 0 -22 -12 -20 -20Z", INK, BONE, 2.4)
	# The forelock: curls of light on the brow.
	for c: Array in [[-12, -21, -6, -15, 1.6], [-4, -23, 2, -16, 1.9], [5, -22, 11, -15, 1.6], [-8, -16, -3, -11, 1.2], [3, -16, 8, -11, 1.3]]:
		out += _cut(Vector2(c[0], c[1]), Vector2(c[2], c[3]), c[4], BONE, 2.2)
	# The light down the long face.
	out += _wedge(Vector2(0, -9), Vector2(1.0, 12), 3.4, BONE)
	for side: float in [-1.0, 1.0]:
		var e := Vector2(side * 14.5, -7.0)
		out += '<circle cx="%.1f" cy="%.1f" r="3.4" fill="%s"/><circle cx="%.1f" cy="%.1f" r="1.5" fill="%s"/>' % [e.x, e.y, BONE, e.x + side * 0.8, e.y, INK]
		out += _cut(e + Vector2(-side * 5.0, -5.0), e + Vector2(side * 4.0, -5.5), 1.3, BONE, -1.0)
	out += _p("M-14 18C-8 15 8 15 14 18C16 24 15 30 12 33C6 37 -6 37 -12 33C-15 30 -16 24 -14 18Z", BONE, INK, 2.0)
	for side: float in [-1.0, 1.0]:
		out += _cut(Vector2(side * 3.0, 23), Vector2(side * 9.0, 28), 2.0, INK, 1.2 * side)
	out += _cut(Vector2(-8, 33), Vector2(8, 33), 1.1, INK)
	return out + "</g>"

## The Man, to us: grave, his hair black, his eyes open.
static func _cherub_man(at: Vector2) -> String:
	var out := '<g transform="translate(%.1f %.1f)">' % [at.x, at.y]
	out += _p("M0 -22C12 -22 20 -12 20 2C20 18 12 30 0 32C-12 30 -20 18 -20 2C-20 -12 -12 -22 0 -22Z", BONE, INK, 2.6)
	out += _p("M-22 0C-24 -20 -12 -30 0 -30C12 -30 24 -20 22 0C18 -12 10 -16 0 -16C-10 -16 -18 -12 -22 0Z", INK, BONE, 1.4)
	for side: float in [-1.0, 1.0]:
		var e := Vector2(side * 8.0, 0.0)
		out += _cut(Vector2(side * 2.0, -6), Vector2(side * 15.0, -6), 1.6, INK, 2.0 * -side)
		out += _p("M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ" % [e.x - 6, e.y, e.x, e.y - 4.2, e.x + 6, e.y, e.x, e.y + 3.0, e.x - 6, e.y], INK)
		out += '<circle cx="%.1f" cy="%.1f" r="1.3" fill="%s"/>' % [e.x, e.y - 0.4, BONE]
	out += _cut(Vector2(1.4, 0), Vector2(2.0, 12), 1.2, INK, 0.8)
	out += _cut(Vector2(-6, 20), Vector2(6, 20), 1.5, INK, 1.2)
	out += _cut(Vector2(14, 6), Vector2(10, 24), 1.2, INK)
	return out + "</g>"


## The sword, raised: a bone blade with the enemy's fire off both edges, in a black fist.
static func _cherub_sword(hilt: Vector2, tip: Vector2) -> String:
	var along := (tip - hilt).normalized()
	var side := along.orthogonal()
	var out := ""
	for k in 9:
		var t := (float(k) + 0.4) / 9.0
		var p := hilt.lerp(tip, t * 0.96)
		for s: float in [-1.0, 1.0]:
			var reach := 9.0 + 9.0 * _roll(k * 2 + int(s > 0.0), 71)
			out += _wedge(p + side * s * 3.0, p + side * s * reach + along * (8.0 + 4.0 * _roll(k, 73)), 6.0, foe)
	out += _poly([hilt - side * 4.6, hilt + side * 4.6, tip + side * 1.0 - along * 6.0, tip, tip - side * 1.0 - along * 6.0], BONE, INK, 2.2)
	out += _cut(hilt + along * 6.0, tip - along * 14.0, 1.2, INK)
	out += _poly([hilt - side * 14 + along * 2, hilt + side * 14 + along * 2, hilt + side * 14 - along * 4, hilt - side * 14 - along * 4], INK, BONE, 1.8)
	out += _poly([hilt - side * 3.4 - along * 4, hilt + side * 3.4 - along * 4, hilt + side * 3.4 - along * 20, hilt - side * 3.4 - along * 20], INK, BONE, 1.4)
	# The fist round the grip.
	var fist := hilt - along * 12.0
	out += _p("M%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1fZ" % [fist.x - 10, fist.y - 4, fist.x - 10, fist.y - 14, fist.x + 10, fist.y - 14, fist.x + 10, fist.y - 2, fist.x + 10, fist.y + 10, fist.x - 10, fist.y + 10, fist.x - 10, fist.y - 4], INK, BONE, 2.0)
	for k in 3:
		out += _cut(fist + Vector2(-7, -6 + k * 5.0), fist + Vector2(4, -7 + k * 5.0), 1.4, BONE)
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


## A bone feather, its shaft and two barbs cut out of it; a scythe of them has its
## trailing half black.
static func _plume(root: Vector2, angle: float, long: float, side: float, fat: float, half_black := false) -> String:
	var out := '<g transform="translate(%.2f %.2f) rotate(%.2f) scale(1 %.0f)">' % [root.x, root.y, rad_to_deg(angle), side]
	var w := long * fat
	out += _p("M0 %.2fC%.2f %.2f %.2f %.2f %.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fZ" % [-w * 0.5, long * 0.3, -w * 1.3, long * 0.75, -w * 1.0, long, w * 0.7, long * 0.80, w * 1.25, long * 0.30, w * 1.15, 0.0, w * 0.6], BONE, INK, 2.2)
	if half_black:
		out += _p("M%.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fC%.2f %.2f %.2f %.2f %.2f %.2fZ" % [long * 0.06, w * 0.1, long * 0.4, -w * 0.3, long * 0.8, w * 0.1, long, w * 0.7, long * 0.80, w * 1.2, long * 0.40, w * 1.1, long * 0.06, w * 0.1], INK)
		out += _cut(Vector2(long * 0.84, w * 0.80), Vector2(long * 0.50, w * 0.52), w * 0.12)
	else:
		out += _cut(Vector2(long * 0.02, 0), Vector2(long * 0.92, w * 0.45), maxf(0.7, w * 0.11), INK, w * 0.2)
		out += _cut(Vector2(long * 0.80, w * 1.0), Vector2(long * 0.58, w * 0.40), w * 0.16, INK) + _cut(Vector2(long * 0.50, w * 1.12), Vector2(long * 0.30, w * 0.42), w * 0.18, INK)
	return out + "</g>"


## An eye among them: 0 shut, 1 parted, 2 open.
static func _eye(c: Vector2, r: float, turn: float, open: int) -> String:
	var out := '<g transform="translate(%.2f %.2f) rotate(%.1f) scale(%.3f)">' % [c.x, c.y, turn, r / 10.0]
	if open == 0:
		return out + _cut(Vector2(-10, -1), Vector2(10, -1), 2.6, INK, -5.0) + _cut(Vector2(-4, 3), Vector2(-6, 8), 1.4, INK) + _cut(Vector2(3, 3), Vector2(5, 8), 1.4, INK) + "</g>"
	var h := 3.4 if open == 1 else 6.4
	out += _p("M-14 0L-9 %.1fL-4 %.1fL0 %.1fL5 %.1fL9 %.1fL14 0L10 %.1fL6 %.1fL1 %.1fL-4 %.1fL-9 %.1fZ" % [-h * 0.9, -h * 1.15 - 1.0, -h * 1.25 - 1.0, -h * 1.15 - 1.0, -h * 0.8, h + 1.0, h * 1.1 + 4.0, h * 1.1 + 2.0, h * 1.1 + 5.0, h + 1.0], INK)
	out += _p("M-10.5 0Q0 %.1f 10.5 0Q0 %.1f -10.5 0Z" % [-h * 2.0, h * 1.8], BONE)
	out += '<circle cx="0" cy="0" r="%.2f" fill="%s"/><circle cx="0" cy="0" r="%.2f" fill="%s"/>' % [h * 0.78, foe, h * 0.34, INK]
	return out + "</g>"


static func _turned(way: float, side: float) -> float:
	return way if side > 0.0 else PI - way


static func _wing(at: Vector2, side: float, spread: float, reach: float, open := 0) -> String:
	var out := ""
	var tip := 46.0 * lerpf(0.4, 1.0, spread)
	# Behind: black scythes.
	for k in 5:
		var way := lerpf(0.5, -1.15, k / 4.0) * lerpf(0.5, 1.0, spread) - 0.1
		out += _scythe(at + Vector2(side * (8.0 + 9.0 * k * spread), -12.0 - 5.0 * k * spread), _turned(way, side), (70.0 + 13.0 * (k % 2)) * reach, side, k % 2 == 0)
	for row in 4:
		var n: int = [8, 9, 9, 8][row]
		for k in n:
			var t := (k + 0.3) / float(n)
			var long: float = [[58.0, 80.0, 70.0, 98.0, 86.0, 116.0, 100.0, 108.0][k % 8], 58.0 + 12.0 * sin(k * 2.1), 38.0 + 6.0 * sin(k * 1.7), 22.0 + 4.0 * sin(k * 2.9)][row] * reach
			var way: float = lerpf(1.36, lerpf(1.05, -0.66, spread), pow(t, 0.9)) + 0.06 * sin(k * 3.3 + row)
			var root := at + Vector2(side * (4.0 + tip * t * (1.0 + 0.10 * row)), -16.0 * t * spread)
			out += _plume(root, _turned(way, side), long, side, [0.11, 0.14, 0.19, 0.26][row], row == 0 and k % 3 != 1)
	for e: Array in [[0.16, 46.0, 7.0], [0.44, 62.0, 9.0], [0.70, 34.0, 6.4], [0.92, 58.0, 7.4], [0.40, 24.0, 5.0], [0.99, 24.0, 5.4]]:
		var way: float = lerpf(1.36, lerpf(1.05, -0.66, spread), pow(e[0], 0.9))
		var d := Vector2.from_angle(_turned(way, side))
		out += _eye(at + Vector2(side * (4.0 + tip * e[0]), -16.0 * e[0] * spread) + d * e[1] * reach * (0.8 if spread < 0.2 else 1.0), e[2], rad_to_deg(way - PI * 0.5) * side * 0.5, open)
	return out


## Its mask: fair and grave, the hair black on both sides. 0 the lids are down, 1 they
## part, 2 it looks, and there is a mouth under it.
static func _mask(c: Vector2, scale_by: float, open: int) -> String:
	var out := '<g transform="translate(%.1f %.1f) scale(%.3f)">' % [c.x, c.y, scale_by]
	if open == 2:
		out += _p("M-17 22C-20 44 -8 52 0 52C10 52 20 42 17 20Z", INK, BONE, 1.6)
		for k in 7:
			var x := -13.0 + 4.3 * k
			out += _wedge(Vector2(x, 49.0 - absf(x) * 0.5), Vector2(x * 0.9, 38.0 - 4.0 * (k % 2)), 4.4, BONE) + _wedge(Vector2(x, 27), Vector2(x * 0.9, 34.0 + 3.0 * (k % 2)), 4.0, BONE)
		out += '<circle cx="0" cy="37" r="3.6" fill="%s"/><circle cx="0" cy="37" r="1.4" fill="%s"/>' % [foe, INK]
		out += '<g transform="translate(0 -7) rotate(3)">'
	for side: float in [-1.0, 1.0]:
		out += _p("M0 -40C%.0f -42 %.0f -30 %.0f -16C%.0f -4 %.0f 4 %.0f 12C%.0f 24 %.0f 30 %.0f 42C%.0f 34 %.0f 20 %.0f 4Z" % [side * 16, side * 26, side * 27, side * 22, side * 30, side * 27, side * 24, side * 33, side * 28, side * 16, side * 18, side * 12], INK, BONE, 1.4)
		out += _cut(Vector2(side * 3, -37), Vector2(side * 22, -14), 2.2, BONE, -5.0 * side) + _cut(Vector2(side * 24, 2), Vector2(side * 24, 22), 1.6, BONE) + _cut(Vector2(side * 22, 14), Vector2(side * 28, 36), 1.8, BONE)
	out += _p("M0 -34C11 -34 19 -26 20 -11C20 4 15 18 8 27C4 32 -4 32 -8 27C-15 18 -20 4 -20 -11C-19 -26 -11 -34 0 -34Z", BONE, INK, 2.6)
	# Her circlet: a fine band, a glint over the hair, two small points, the setting.
	out += _cut(Vector2(-19.5, -18.2), Vector2(19.5, -18.2), 1.25, INK, 5.0)
	for side: float in [-1.0, 1.0]:
		out += _cut(Vector2(side * 20, -19.2), Vector2(side * 27.5, -14.5), 1.3 if side < 0.0 else 1.0, BONE, -0.6)
	out += _wedge(Vector2(-6.6, -21.4), Vector2(-7.0, -25.4), 2.0, INK) + _wedge(Vector2(6.0, -21.6), Vector2(6.3, -24.4), 1.7, INK)
	out += _p("M0 -30.5L2.6 -25.6L0 -21L-2.6 -25.6Z", INK) + _p("M0 -28.6L1.4 -25.6L0 -22.8L-1.4 -25.6Z", foe)
	for side: float in [-1.0, 1.0]:
		var e := Vector2(side * 9.0, -3.5)
		out += _cut(Vector2(side * 2.6, -9), Vector2(side * 17, -9), 1.7, INK, 3.4 * -side)
		if open == 0:
			out += _cut(e + Vector2(-7, -1), e + Vector2(7, -1), 1.9, INK, -3.2)
		else:
			var h := 1.9 if open == 1 else 3.2
			out += _p("M%.1f %.1fQ%.1f %.1f %.1f %.1fQ%.1f %.1f %.1f %.1fZ" % [e.x - 7, e.y, e.x, e.y - h * 2.2, e.x + 7, e.y, e.x, e.y + h * 1.6, e.x - 7, e.y], INK)
			out += '<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/><circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>' % [e.x, e.y - 0.4, h * 0.95, foe, e.x, e.y - 0.4, h * 0.36, INK]
		# What it has wept.
		out += _cut(e + Vector2(0, 3), e + Vector2(side * 1.6, 19.0 - 4.0 * side), 1.5, INK if open == 0 else foe)
	out += _cut(Vector2(2.4, -8), Vector2(2.4, 7.5), 1.2, INK, 0.8) + _cut(Vector2(-3.4, 9), Vector2(4, 8.6), 1.3, INK, 1.0)
	out += _cut(Vector2(-6.4, 17), Vector2(6.4, 17), 1.5, INK, -1.8) + _cut(Vector2(-2.6, 21.4), Vector2(3.4, 21.2), 1.1, INK, 0.6)
	for h: Array in [[19.4, -6, 14, -3, 0.9], [18.4, 1, 11, 4, 1.2], [16.6, 8, 10, 11, 0.9], [13.6, 15, 9, 17, 1.0], [10, 22, 5, 23.4, 0.7]]:
		out += _cut(Vector2(h[0], h[1]), Vector2(h[2], h[3]), h[4], INK)
	out += _cut(Vector2(-8, -32), Vector2(-13, -16), 1.1, INK, 1.0)
	if open == 2:
		out += _p("M0 -34L-3 -17 1 -11 -4 1 0 7 -8 17 -2 25 0 31 5 18 1 10 4 2 -1 -4 4 -14Z", INK)
		out += _p("M-12 14L-5 17 1 13 6 16 13 12 4 26 -2 27Z", INK)
		out += _p("M-9 16L-5 18 -5 22Z M7 16L10 15 6 21Z M-1 26L2 20 3 25Z", BONE)
		out += _p("M-2 17L2 15 0 21Z", foe)
	return out + ("</g></g>" if open == 2 else "</g>")


## Three drawings: shut, opening, and looking.
static func _angel(drawn: int) -> String:
	var c := Vector2(160, 62)
	var out := ""
	if drawn > 0:
		out += _glory(c, 66, [0.0, 110.0, 200.0][drawn], 19, 4, PI * 1.02, TAU - PI * 0.02)
	for side: float in [-1.0, 1.0]:
		out += _wing(Vector2(160 + side * 22, 92), side, [0.0, 0.5, 1.0][drawn], [0.74, 0.92, 1.12][drawn], drawn)
	# The wheel: a rim of bone, the Church's ink inside it, black flames off it, and eyes.
	for k in 19:
		if k in [5, 12]:
			continue
		var a := TAU * k / 19.0 + 0.05 * sin(k * 2.7)
		var d := Vector2.from_angle(a)
		out += _poly([c + d * 44 - d.orthogonal() * 4.6, c + d * (54.0 + 12.0 * _roll(k, 6)), c + d * 44 + d.orthogonal() * 4.6], INK, BONE, 1.2)
	out += '<circle cx="%.0f" cy="%.0f" r="49" fill="%s"/><circle cx="%.0f" cy="%.0f" r="47" fill="%s"/><circle cx="%.0f" cy="%.0f" r="37" fill="%s"/><circle cx="%.0f" cy="%.0f" r="33" fill="%s"/>' % [c.x, c.y, INK, c.x, c.y, BONE, c.x, c.y, foe, c.x, c.y, INK]
	for k in 24:
		var d := Vector2.from_angle(TAU * (k + 0.4 * _roll(k, 2)) / 24.0)
		out += _cut(c + d * 47, c + d * (40.0 - 2.0 * (k % 2)), 1.6, INK)
	for k in 9:
		var a := TAU * k / 9.0 - 0.3
		out += _eye(c + Vector2.from_angle(a) * 41.5, 4.6, rad_to_deg(a) + 90.0, drawn)
	# A white gown that hangs to a point, torn; the black is left down its sides.
	out += _p("M160 66C138 68 128 80 124 96C120 106 132 112 138 116C142 138 148 152 152 168L157 182L162 170L168 180C172 156 178 136 182 116C190 110 200 106 196 96C192 80 180 68 160 66Z", INK, BONE, 2.0)
	out += _p("M146 104L176 104C176 128 170 152 166 170L161 160L157 176C154 156 148 132 146 104Z", BONE)
	for g: Array in [[157, 172, 155, 112, 2.6], [163, 160, 166, 112, 2.2], [150, 140, 150, 112, 1.6], [172, 138, 172, 110, 1.8]]:
		out += _cut(Vector2(g[0], g[1]), Vector2(g[2], g[3]), g[4], INK)
	# Its cape of feathers.
	for k in 11:
		var way := lerpf(PI * 0.98, PI * 0.02, k / 10.0)
		out += _plume(Vector2(160 + 18.0 * cos(way), 90), way, 34.0 + 6.0 * _roll(k, 5), 1.0, 0.17)
	out += _mask(Vector2(160, 62), 0.94, drawn)
	if drawn > 0:
		# The sword before it, point down, in hands that are claws.
		out += _p("M155 116L165 116L167 162L160 182L153 162Z", BONE, INK, 2.0) + _p("M161 117L165 117L167 162L160 181Z", foe) + _cut(Vector2(157.4, 162), Vector2(158, 118), 1.2, INK)
		out += _p("M132 108C146 114 152 113 160 112C168 113 176 114 186 104L183 115C173 120 165 118 160 118C149 119 142 118 132 108Z", INK, BONE, 1.6)
		for side: float in [-1.0, 1.0]:
			for k in 4:
				var root := Vector2(160 + side * 13, 112 + k * 3.4)
				out += _cut(root, Vector2(160 - side * 4, 113 + k * 3.6), 3.4, BONE) + _cut(Vector2(160 - side * 2, 113 + k * 3.6), Vector2(160 - side * 11, 116 + k * 4.0), 2.0, INK)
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
			out += _poly([d * 46 - e * 5.0, d * (54.0 + 18.0 * _roll(k, 6)), d * 46 + e * 5.0], BONE)
		# The rim of the wheel, and its eyes, shut.
		for k in 9:
			var a0 := PI * (k - 4.5) / 9.0 + (PI if half < 0.0 else 0.0)
			var d0 := Vector2.from_angle(a0)
			var d1 := Vector2.from_angle(a0 + PI / 9.0)
			out += _poly([d0 * 33, d0 * 45, d1 * 45, d1 * 33], BONE) + _cut(d0 * 45, d0 * (36.0 - 2.0 * (k % 2)), 1.7, INK)
			if k % 2 == 1:
				var m := (d0 + d1) * 19.6
				out += _eye(m, 4.6, rad_to_deg(m.angle()) + 90.0, 0)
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
