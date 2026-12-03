extends RefCounted
## The Church's plates: white line cut out of a black block, the enemy ink where
## it burns. Built as SVG and rasterised on a worker thread.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const Wings := preload("res://scripts/modes/endless/church/wings.gd")
const INK := "#171310"
const BONE := "#efe2c2"
const WHITE := "#fffdf6"
const SMALL := Rect2(0, 0, 240, 260)
const WHOLE := Rect2(0, 0, 320, 180)

static var foe := "#3f9c82"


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


static func _rays(c: Vector2, inner: float, outer: float, n: int, width: float, fill: String, from := 0.0, to := TAU, jag := 0.22) -> String:
	var out := ""
	for k in n:
		var a := lerpf(from, to, (k + 0.5) / n)
		var d := Vector2.from_angle(a)
		out += _wedge(c + d * inner, c + d * outer * (1.0 - jag * float((k * 7) % 3) * 0.5), width * (1.0 if k % 2 else 0.6), fill)
	return out


static func _eye(at: Vector2, r: float, turn := 0.0, open := 1.0) -> String:
	var out := '<g transform="translate(%.2f %.2f) rotate(%.1f)">' % [at.x, at.y, rad_to_deg(turn)]
	var h := r * 0.62 * open
	out += _p("M%.2f 0Q0 %.2f %.2f 0Q0 %.2f %.2f 0Z" % [-r, -h * 2.0, r, h * 2.0, -r], WHITE if open > 0.3 else INK, INK, r * 0.22)
	if open > 0.3:
		out += '<circle r="%.2f" fill="%s"/><circle r="%.2f" fill="%s"/>' % [r * 0.46, foe, r * 0.22, INK]
	return out + "</g>"


static func _skull(c: Vector2, r: float) -> String:
	var out := _p("M%.1f %.1fq%.1f %.1f %.1f %.1fq%.1f %.1f %.1f %.1fl%.1f 0l0 %.1fl%.1f 0l0 %.1fl%.1f 0q%.1f %.1f 0 %.1fZ" % [c.x - r, c.y, 0.0, -r * 1.15, r, -r * 1.15, r, 0.0, r, r * 1.15, -r * 0.3, r * 0.75, -r * 1.4, -r * 0.75, -r * 0.3, 0.0, 0.0], BONE)
	out = '<g transform="translate(%.1f %.1f) scale(%.3f)">' % [c.x, c.y, r / 20.0]
	out += _p("M-20 -2C-20 -18 -11 -24 0 -24C11 -24 20 -18 20 -2C20 5 16 8 13 10L12 22L8 19L5 24L0 20L-5 24L-8 19L-12 22L-13 10C-16 8 -20 5 -20 -2Z", WHITE)
	out += _p("M-14 -4C-13 -10 -5 -10 -4 -3C-4 3 -12 5 -14 -4ZM14 -4C13 -10 5 -10 4 -3C4 3 12 5 14 -4Z", INK)
	out += _p("M0 4L-3 11L3 11Z", INK)
	for k in 5:
		out += _p("M%.1f 14L%.1f 22L%.1f 14Z" % [-8.0 + k * 4.0 - 0.6, -8.0 + k * 4.0, -8.0 + k * 4.0 + 0.6], INK)
	for k in 5:
		out += _p("M%.1f -22L%.1f -13L%.1f -22Z" % [4.0 + k * 2.6, 6.0 + k * 2.4, 5.0 + k * 2.6], INK)
	return out + "</g>"


# ------------------------------------------------------------------ the three
static func _reliquary() -> String:
	var c := Vector2(120, 128)
	var out := _rays(c, 60, 196, 46, 5.0, WHITE)
	out += _rays(c, 70, 150, 23, 2.6, foe, 0.07, TAU + 0.07)
	# The shrine: gable, pinnacles, the open doors.
	out += _poly([Vector2(66, 214), Vector2(66, 110), Vector2(120, 34), Vector2(174, 110), Vector2(174, 214)], INK, BONE, 3.0)
	for side: float in [-1.0, 1.0]:
		var x := 120.0 + side * 62.0
		out += _poly([Vector2(x - 9, 216), Vector2(x - 9, 96), Vector2(x, 44), Vector2(x + 9, 96), Vector2(x + 9, 216)], INK, BONE, 2.6)
		for k in 9:
			out += _wedge(Vector2(x - 7.0 * side, 104 + k * 12), Vector2(x + 7.0 * side, 109 + k * 12), 4.0, BONE)
		out += _wedge(Vector2(x - 4, 94), Vector2(x, 54), 6.0, BONE)
		out += '<circle cx="%.1f" cy="40" r="5" fill="%s"/>' % [x, foe]
		for k in 8:
			# Scales of the roof.
			var t := (k + 0.5) / 8.0
			var e := Vector2(120 + side * 50 * t, 46 + 68 * t)
			out += _wedge(e, e + Vector2(-side * 2, 13), 7.0, BONE)
			if t > 0.4:
				out += _wedge(e + Vector2(-side * 14, 6), e + Vector2(-side * 14, 18), 6.0, BONE)
	out += _p("M84 214L84 132Q84 96 120 92Q156 96 156 132L156 214Z", WHITE)
	out += _rays(Vector2(120, 156), 36, 60, 26, 3.4, foe, 0.0, TAU, 0.1)
	out += _skull(Vector2(120, 152), 27)
	for side: float in [-1.0, 1.0]:
		# The doors, thrown back.
		var x := 120.0 + side * 36.0
		out += _poly([Vector2(x, 214), Vector2(x, 112), Vector2(x + side * 22, 100), Vector2(x + side * 22, 226)], INK, BONE, 2.2)
		for k in 6:
			out += _wedge(Vector2(x + side * 4, 122 + k * 16), Vector2(x + side * 19, 118 + k * 18), 5.0, BONE)
		# An arm bone either side of the skull.
		out += '<g transform="translate(%.1f 196) rotate(%.1f)">' % [120.0 + side * 16, side * 24.0]
		out += _p("M-13 -3Q-19 -7 -18 0Q-19 7 -13 3L13 3Q19 7 18 0Q19 -7 13 -3Z", WHITE, INK, 1.4) + "</g>"
	out += _poly([Vector2(50, 214), Vector2(190, 214), Vector2(194, 228), Vector2(46, 228)], INK, BONE, 2.6)
	for k in 12:
		out += _poly([Vector2(52 + k * 12, 229), Vector2(62 + k * 12, 229), Vector2(57 + k * 12, 243)], BONE if k % 2 else foe)
	out += _poly([Vector2(116, 36), Vector2(116, 24), Vector2(106, 24), Vector2(106, 16), Vector2(116, 16), Vector2(116, 4), Vector2(124, 4), Vector2(124, 16), Vector2(134, 16), Vector2(134, 24), Vector2(124, 24), Vector2(124, 36)], WHITE, INK, 1.6)
	return out


static func _inquisitor() -> String:
	var out := ""
	# Fire behind him, as tongues of white and enemy ink.
	for k in 17:
		var x := 8.0 + k * 14.0
		var h := 70.0 + 60.0 * absf(sin(k * 1.9)) + 26.0 * (1.0 - absf(x - 120.0) / 120.0)
		out += _p("M%.1f 262C%.1f %.1f %.1f %.1f %.1f %.1fC%.1f %.1f %.1f %.1f %.1f 262Z" % [x - 13, x - 16, 262 - h * 0.45, x + 10, 262 - h * 0.6, x - 2, 262 - h, x + 22, 262 - h * 0.55, x + 8, 262 - h * 0.3, x + 13], WHITE if k % 2 else foe)
	# The hood.
	out += _p("M28 264C40 214 66 196 86 178C92 128 104 60 124 6C134 64 148 128 156 178C176 196 202 214 214 264Z", INK, BONE, 3.4)
	out += _p("M86 178C100 196 142 196 156 178C150 206 138 214 121 214C104 214 92 206 86 178Z", INK, BONE, 1.6)
	for k in 13:
		# The light on its left side, cut.
		var t := k / 12.0
		var y := lerpf(30, 172, t)
		var x := lerpf(121, 89, pow(t, 0.95))
		out += _wedge(Vector2(x + 2, y), Vector2(x + 6 + 15 * t, y + 9 + 7 * t), 3.0 + 3.4 * t, BONE)
	for k in 8:
		var t := k / 7.0
		out += _wedge(Vector2(lerpf(54, 98, t * 0.9) - 10, 262), Vector2(lerpf(70, 104, t), 214), 6.0, BONE)
		out += _wedge(Vector2(lerpf(150, 204, t), 262), Vector2(lerpf(142, 168, t), 220), 4.4, BONE)
	# Eyes.
	for side: float in [-1.0, 1.0]:
		out += '<g transform="translate(%.1f 150) scale(%.1f 1)">' % [121 + side * 15, side]
		out += _p("M-9 3C-4 -8 8 -9 14 -2C9 7 -3 9 -9 3Z", WHITE) + '<circle cx="2" cy="0" r="4.6" fill="%s"/><circle cx="2" cy="0" r="2" fill="%s"/></g>' % [foe, INK]
	out += _poly([Vector2(117, 118), Vector2(117, 98), Vector2(108, 98), Vector2(108, 90), Vector2(117, 90), Vector2(117, 72), Vector2(125, 72), Vector2(125, 90), Vector2(134, 90), Vector2(134, 98), Vector2(125, 98), Vector2(125, 118)], WHITE)
	# The cross he holds up, and the chain.
	out += '<g transform="translate(196 40) rotate(9)">'
	out += _p("M-5 224L-5 10L-26 10L-26 -2L-5 -2L-5 -28L7 -28L7 -2L28 -2L28 10L7 10L7 224Z", WHITE, INK, 3.0)
	out += _rays(Vector2(1, 4), 16, 40, 4, 8.0, foe, PI * 0.25, TAU + PI * 0.25, 0.0) + "</g>"
	for k in 9:
		out += '<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" transform="rotate(%.1f %.1f %.1f)" fill="none" stroke="%s" stroke-width="3.4"/>' % [24 + k * 11, 206 + 34 * sin(k * 0.39), 9.0, 5.4 if k % 2 else 3.0, 26.0 - k * 7, 24 + k * 11, 206 + 34 * sin(k * 0.39), BONE]
	return out


static func _bell() -> String:
	var out := ""
	var c := Vector2(120, 132)
	# The sound, in rings with gaps.
	for k in 5:
		var r := 92.0 + k * 24.0
		for g in 3:
			var from := g * TAU / 3 + 0.35 + k * 0.10
			var to := from + TAU / 3 - 0.7
			var pts := []
			for i in 21:
				pts.append(c + Vector2.from_angle(lerpf(from, to, i / 20.0)) * (r + 2.4 * sin(i * 2.1)))
			for i in 21:
				pts.append(c + Vector2.from_angle(lerpf(to, from, i / 20.0)) * (r - (7.0 - k) - 1.6 * sin(i * 1.3)))
			out += _poly(pts, WHITE if k % 2 == 0 else foe)
	out += '<g transform="rotate(-13 120 40)">'
	out += _poly([Vector2(52, 14), Vector2(188, 14), Vector2(192, 34), Vector2(48, 34)], INK, BONE, 3.0)
	for k in 10:
		out += _wedge(Vector2(58 + k * 13, 17), Vector2(66 + k * 13, 31), 4.0, BONE)
	out += _p("M104 34Q104 48 120 48Q136 48 136 34L148 34Q148 56 136 60Q160 74 164 120C168 164 178 178 192 196L192 206L48 206L48 196C62 178 72 164 76 120Q80 74 104 60Q92 56 92 34Z", INK, BONE, 3.4)
	out += _p("M48 196L192 196L194 208L46 208Z", INK, BONE, 2.4)
	out += _p("M78 112Q120 124 162 112L163 120Q120 132 77 120Z", foe)
	out += _p("M66 170Q120 184 174 170L177 176Q120 191 63 176Z", BONE)
	for k in 12:
		var t := k / 11.0
		out += _wedge(Vector2(94 - 22 * t * t, 66 + 124 * t), Vector2(104 - 6 * t + 8, 70 + 124 * t), 5.0, BONE)
	# Saint Roch's cross, and letters round the waist.
	out += _poly([Vector2(126, 160), Vector2(126, 146), Vector2(117, 146), Vector2(117, 139), Vector2(126, 139), Vector2(126, 128), Vector2(133, 129), Vector2(133, 139), Vector2(143, 139), Vector2(143, 146), Vector2(133, 146), Vector2(133, 160)], WHITE)
	out += _p("M112 206L112 214Q104 222 108 232Q120 244 132 232Q136 222 128 214L128 206Z", INK, BONE, 3.0)
	out += _wedge(Vector2(112, 222), Vector2(126, 232), 7.0, BONE)
	out += "</g>"
	# A dead rat under it, on its back.
	out += _p("M74 250C82 238 108 234 128 238C142 240 152 246 166 244C158 252 150 254 140 254C118 258 92 258 74 250Z", WHITE)
	out += _p("M74 250C58 252 52 244 38 250C52 258 62 254 76 254Z", WHITE)
	for x: float in [92.0, 104.0, 122.0, 132.0]:
		out += _wedge(Vector2(x, 240), Vector2(x + 4, 226), 4.0, WHITE)
	return out


# ------------------------------------------------------------------ the fourth
static func _feather(at: Vector2, angle: float, long: float, wide: float, bright: bool) -> String:
	var out := '<g transform="translate(%.2f %.2f) rotate(%.2f)">' % [at.x, at.y, rad_to_deg(angle)]
	out += _p("M0 %.2fC%.2f %.2f %.2f %.2f %.2f 0C%.2f %.2f %.2f %.2f 0 %.2fZ" % [-wide * 0.2, long * 0.25, -wide * 1.1, long * 0.85, -wide * 0.9, long, long * 0.85, wide * 0.6, long * 0.25, wide * 1.0, wide * 0.2], INK, BONE, maxf(0.35, wide * 0.10))
	out += _wedge(Vector2(0, 0), Vector2(long * 0.93, 0), wide * 0.16, WHITE)
	for k in int(clampf(long / 4.0, 2, 9)):
		var t := (k + 1.0) / (clampf(long / 4.0, 2, 9) + 1.0)
		out += _wedge(Vector2(long * t, -wide * 0.10), Vector2(long * (t + 0.10), -wide * 0.72), wide * 0.16, WHITE)
	if bright:
		out += _wedge(Vector2(long * 0.97, 0), Vector2(long * 0.78, wide * 0.4), wide * 0.35, foe)
	return out + "</g>"


static func _wing(at: Vector2, side: float, long: float, pose: Array, feathers: float, n: int) -> String:
	var out := ""
	for row in 3:
		var many: int = [n, int(n * 0.8), int(n * 0.65)][row]
		for i in many:
			var u := (i + 0.5) / many
			var p := Wings.along(pose, long, u * 0.97)
			var way := deg_to_rad(lerpf(pose[3], pose[4], pow(u, 1.2)))
			var size: float = long * feathers * lerpf(0.24, 0.44, pow(sin(PI * clampf(0.18 + u * 0.62, 0.0, 1.0)), 1.2)) * [1.0, 0.54, 0.28][row]
			var d := Vector2(cos(way) * side, -sin(way))
			out += _feather(at + Vector2(p.x * side, -p.y), d.angle(), size, size * [0.085, 0.13, 0.2][row], row == 0 and i % 2 == 0)
	return out


## Three drawings: folded and blind, opening, and looking.
static func _angel(drawn: int) -> String:
	var out := ""
	var c := Vector2(160, 62)
	if drawn > 0:
		out += _rays(c, 22, 170 if drawn == 2 else 90, 64, 3.2, WHITE if drawn == 2 else BONE, 0.0, TAU, 0.5)
		out += _rays(c, 30, 120 if drawn == 2 else 60, 32, 1.6, foe, 0.05, TAU + 0.05, 0.4)
	var wide: Array = [Wings.WIDE.fold, Wings.WIDE.half, Wings.WIDE.spread][drawn]
	for side: float in [-1.0, 1.0]:
		out += _wing(Vector2(160 + side * 6, 72), side, [70.0, 130.0, 160.0][drawn], wide, 0.60, 26)
		out += _wing(Vector2(160 + side * 5, 66), side, 74.0, Wings.UPPER.veil if drawn == 0 else Wings.UPPER.open, 0.80, 18)
	# The wheel.
	if drawn == 2:
		out += _rays(Vector2(160, 46), 22, 34, 28, 3.0, WHITE, 0.0, TAU, 0.2)
		out += '<circle cx="160" cy="46" r="20" fill="none" stroke="%s" stroke-width="4.6"/><circle cx="160" cy="46" r="20" fill="none" stroke="%s" stroke-width="2.6"/>' % [BONE, INK]
		for k in 8:
			var a := TAU * k / 8
			out += _eye(Vector2(160, 46) + Vector2.from_angle(a) * 20, 3.0, a + PI * 0.5)
	# The robe and the face.
	out += _p("M160 60C148 62 142 72 142 84C140 112 132 140 126 168L134 162L139 173L147 164L153 178L160 166L167 178L173 164L181 173L186 162L194 168C188 140 180 112 178 84C178 72 172 62 160 60Z", WHITE, INK, 2.0)
	for k in 9:
		var t := (k - 4) / 4.0
		out += _wedge(Vector2(160 + t * 26, 166), Vector2(160 + t * 11, 92 + 8 * absf(t)), 2.8, INK if k % 2 else foe)
	out += _p("M146 90L160 100L174 90L174 94L160 105L146 94Z", INK)
	out += _rays(Vector2(160, 84), 2.4, 8, 10, 1.6, foe, 0.0, TAU, 0.3)
	if drawn == 2:
		for k in 9:
			var a := lerpf(PI * 0.95, TAU + 0.15, k / 8.0)
			out += _wedge(Vector2(160, 48) + Vector2.from_angle(a) * 8, Vector2(160, 48) + Vector2.from_angle(a) * 17, 5.0, INK)
		out += _p("M152 44C152 35 168 35 168 44C168 54 164 60 160 63C156 60 152 54 152 44Z", WHITE, INK, 1.2)
		for e: Array in [[3.4, 45.0, 2.4], [3.0, 50.4, 1.7], [3.2, 40.4, 1.5]]:
			for side: float in [-1.0, 1.0]:
				out += _eye(Vector2(160 + side * e[0], e[1]), e[2], side * 0.2)
		for side: float in [-1.0, 1.0]:
			out += _wedge(Vector2(160 + side * 3.4, 47), Vector2(160 + side * 3.0, 58), 0.9, foe)
	# Its hands, and the sword point down between them.
	out += _p("M157 96L157 170L160 177L163 170L163 96Z", WHITE, INK, 1.4) + _wedge(Vector2(160, 98), Vector2(160, 168), 1.6, foe)
	out += _poly([Vector2(147, 94), Vector2(173, 94), Vector2(171, 98), Vector2(149, 98)], INK, BONE, 1.0)
	for side: float in [-1.0, 1.0]:
		out += _wing(Vector2(160 + side * 5, 92), side, 62.0, Wings.LOWER.veil if drawn < 2 else Wings.LOWER.open, 0.74, 15)
	# It looks at you out of the wings.
	if drawn > 0:
		for side: float in [-1.0, 1.0]:
			for k in 6:
				var p := Wings.along(wide, [70.0, 130.0, 160.0][drawn], 0.15 + k * 0.14)
				out += _eye(Vector2(160 + side * (6 + p.x), 78 - p.y), 5.4 + 1.2 * (k % 2), side * 0.15, 1.0 if drawn == 2 else 0.2)
			for k in 2:
				var p := Wings.along(Wings.UPPER.open, 74.0, 0.45 + 0.3 * k)
				out += _eye(Vector2(160 + side * (5 + p.x), 66 - p.y), 4.4, 0.0, 1.0 if drawn == 2 else 0.2)
	return out


## The halo in two, and the sword standing in the street.
static func _won() -> String:
	var out := ""
	var c := Vector2(160, 62)
	for half: float in [-1.0, 1.0]:
		out += '<g transform="translate(%.1f %.1f) rotate(%.1f)">' % [c.x + half * 10, c.y + (3.0 if half < 0.0 else 0.0), half * 13.0]
		var from := -PI * 0.5 + 0.06 if half > 0.0 else PI * 0.5 + 0.06
		out += _rays(Vector2.ZERO, 34, 56, 14, 4.2, WHITE, from, from + PI - 0.12, 0.3)
		out += _rays(Vector2.ZERO, 36, 48, 13, 2.0, foe, from + 0.1, from + PI - 0.22, 0.2)
		for ring: Array in [[32.0, 5.5], [23.0, 3.0]]:
			var pts := []
			for i in 17:
				pts.append(Vector2.from_angle(lerpf(from, from + PI - 0.1, i / 16.0)) * (ring[0] + ring[1] * 0.5))
			pts.append(Vector2.from_angle(from + PI - 0.02) * ring[0])
			for i in 17:
				pts.append(Vector2.from_angle(lerpf(from + PI - 0.1, from, i / 16.0)) * (ring[0] - ring[1] * 0.5))
			pts.append(Vector2.from_angle(from - 0.06) * ring[0])
			out += _poly(pts, BONE)
		for k in 4:
			var a := from + (k + 0.5) * (PI - 0.1) / 4.0
			out += _eye(Vector2.from_angle(a) * 27.6, 3.2, a + PI * 0.5, 0.12 if k != 1 else 1.0)
		out += "</g>"
	# The sword, and what fell round it.
	out += _p("M156 20L164 20L165 106L160 112L155 106Z", WHITE, INK, 2.0) + _wedge(Vector2(160, 24), Vector2(160, 104), 2.0, foe)
	out += _poly([Vector2(143, 22), Vector2(177, 22), Vector2(175, 27), Vector2(145, 27)], WHITE, INK, 1.4)
	out += _p("M157 6L163 6L163 22L157 22Z", BONE)
	out += _p("M118 112Q160 102 202 112Q186 117 160 117Q134 117 118 112Z", BONE)
	for k in 13:
		var x := 96.0 + k * 10.6
		out += _feather(Vector2(x, 112 + 4 * sin(k * 2.0)), -0.5 + 1.3 * sin(k * 1.7) + (PI if k % 2 else 0.0), 22 + 8 * absf(sin(k)), 2.6, false)
	return out
