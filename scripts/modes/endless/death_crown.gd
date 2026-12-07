extends RefCounted
## The Lead Rat's crown as its death throws it (plates.gd). It is the crown of the
## street (chain_marks.gd: three points, the middle one tallest, a band under an
## ink groove, a red stone set in the band, a lozenge cut in the middle point) cut
## large and turned in the round, so that each drawing of the throw shows it as it
## lies: face, tipped towards us or away, into the ring, its back.
##
## Made as a strip of gold bent round a ring of uneven radius, its top edge cut
## into four points (the front one tallest, the back one bent and bitten), the
## points flaring out, the sheet's cut edge showing where it turns to us. Every
## drawing is that strip turned and printed flat, lit from the upper left: the side
## to the light gold in one shape, the side from it ink. The turn between them is
## engraved: lines that follow the band round (five, unevenly spaced) and run up
## each point swell from nothing into ink as the gold turns away and go on into the
## shadow as gold lines thinning to nothing; a few gold lines light the inside. A
## lip of bone under the groove and down the lit edge of each point; on the back a
## seam and its rivets, no stone. A drawing that turns a broad face to the light
## catches it: a lens of bone along the band and a star of gouges struck from it.
## All of it inside one ink mass with a thin bone rim, so that it reads on the black.
##
## cut() makes the SVG of one drawing; poses() is the throw, one drawing a twelfth
## of a second from the blow. Printed on a worker (plates.gd). The landing knocks the
## stone out (death_plate.gd throws it): from the landing on, the setting is empty,
## an ink hollow with a bone chip at its lip.

const GOLD := "#e0a92c"         # chain_marks.gd YELLOW: the crown's alone
const INK := "#191512"
const BONE := "#fff1cf"
const RED := "#98291f"
## Band from its foot to the groove; the crest and the points stand above it.
const BAND := 0.44
## The height it turns about.
const MID := 0.66
## [azimuth, height of the tip, lean of the tip]: azimuth 0 is the stone's side.
const POINTS := [[0.0, 1.40, 0.03], [1.57, 1.15, 0.11], [3.20, 1.22, -0.17], [4.71, 1.09, -0.07]]
## [azimuth, height] of the valley after each point.
const VALLEYS := [[0.64, 0.66], [2.37, 0.72], [3.94, 0.63], [5.63, 0.70]]
## The widest column of the strip, radians.
const STEP := 0.15
## The face-on width, flare to flare, that a pose's `wide` measures.
const FACE := 2.5
## Studs on the band: [azimuth, height].
const STUDS := [[-1.02, 0.21], [0.98, 0.25], [2.60, 0.20], [3.80, 0.23]]
## Where the strip's ends were joined, at the back.
const SEAM := 3.34
## A face this bright catches the light.
const CATCH := 0.955
## Where the light turns to shadow on the outside: gold above it, ink below.
const TURN := 0.20

## The throw: LAUNCH drawings on the head (the blow), then AIR drawings in the air,
## turning over once as it comes at us, then the ground. On the ground: [theta, phi,
## psi, dx, lift, hit] (dx and lift of the page's height; hit 2 the landing, 1 the
## second fall).
const LAUNCH := 2
const AIR := 6
const TURNS := 1.0
const STREET := 21.0 / 720.0    # chain_marks.gd CROWN_LEAST
const PEAK := 0.50
const LANDED := 0.34
## It lands tipped towards us, then bounces and rocks round to stand nearly face
## on, turned a little so that all four points stand clear against the black and
## the front point's lozenge and the stone look at us, leaning onto its side.
const GROUND := [
	[0.60, 0.40, 0.20, 0.000, 0.000, 2],
	[0.42, 0.38, 0.10, 0.012, 0.045, 0],
	[0.24, 0.36, -0.06, 0.024, 0.062, 0],
	[0.10, 0.35, -0.22, 0.033, 0.034, 0],
	[-0.05, 0.34, -0.34, 0.040, 0.000, 1],
	[0.15, 0.33, -0.04, 0.045, 0.000, 0],
	[0.01, 0.33, -0.27, 0.048, 0.000, 0],
	[0.11, 0.32, -0.08, 0.050, 0.000, 0],
	[0.04, 0.32, -0.20, 0.051, 0.000, 0],
	[0.09, 0.32, -0.12, 0.052, 0.000, 0],
	[0.06, 0.32, -0.17, 0.052, 0.000, 0],
	[0.07, 0.32, -0.15, 0.052, 0.000, 0],
]
## Every drawing of the death, from the blow: {theta, phi, psi, wide, fly, dx,
## lift, hit, star, empty, cut}. fly < 0 on the head, 0..1 along the throw, 2 on
## the ground; star 1 lets the drawing catch the light; empty once the stone is out;
## cut is the index of the drawing in cuts() it uses.
static func poses(count: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var turn := float(GROUND[0][0]) + TAU * TURNS
	for n in count:
		var p := {"theta": 0.0, "phi": 0.0, "psi": 0.0, "wide": STREET, "fly": -1.0, "dx": 0.0, "lift": 0.0, "hit": 0, "star": 0, "empty": false}
		if n >= LAUNCH and n < LAUNCH + AIR:
			var s := (n - LAUNCH + 0.5) / AIR
			p.fly = s + 0.06 * sin(TAU * s)
			p.theta = float(GROUND[0][0]) - turn * pow(1.0 - s, 1.25)
			p.phi = float(GROUND[0][1]) * s + 0.38 * sin(PI * s)
			p.psi = 0.22 * sin(PI * s * 1.3) - 0.08
			# Slow at first and then faster, as a thing thrown towards us comes.
			var grow := pow(minf(s / 0.55, 1.0), 1.4)
			p.wide = lerpf(STREET * 1.15, PEAK, grow) if s < 0.55 else lerpf(PEAK, LANDED, pow((s - 0.55) / 0.45, 1.5))
			p.star = 1
		elif n >= LAUNCH + AIR:
			var g: int = mini(n - LAUNCH - AIR, GROUND.size() - 1)
			var row: Array = GROUND[g]
			p.theta = row[0]
			p.phi = row[1]
			p.psi = row[2]
			p.dx = row[3]
			p.lift = row[4]
			p.hit = row[5]
			p.fly = 2.0
			p.wide = LANDED * (1.05 if int(row[5]) == 2 else 1.0)
			p.empty = true
		out.append(p)
	# The same drawing at the same size is cut once.
	var seen := {}
	for p: Dictionary in out:
		var key := "%.3f %.3f %.3f %.4f %d %d" % [p.theta, p.phi, p.psi, p.wide, p.star, int(p.empty)]
		if not seen.has(key):
			seen[key] = seen.size()
		p.cut = seen[key]
	return out


## The distinct drawings poses() asks for, in cut order.
static func cuts(poses_list: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in poses_list:
		if int(p.cut) == out.size():
			out.append(p)
	return out


# ------------------------------------------------------------------ the strip
## The top edge as [azimuth, height], from the valley before the front point all
## the way round to it again. The sides bow out a little, the tips are cut blunt
## and higher on one side, and the bent back point is bitten once.
static func _profile() -> PackedVector2Array:
	var out := PackedVector2Array()
	var last: Array = VALLEYS[3]
	out.append(Vector2(float(last[0]) - TAU, float(last[1])))
	for k in 4:
		var p: Array = POINTS[k]
		var v: Array = VALLEYS[k]
		var from: Vector2 = out[out.size() - 1]
		var tip := Vector2(float(p[0]) + float(p[2]), float(p[1]))
		var to := Vector2(float(v[0]), float(v[1]))
		out.append(from.lerp(tip, 0.5) + Vector2(-0.03, 0.0))
		out.append(tip + Vector2(-0.024, -0.014))
		out.append(tip + Vector2(0.022, 0.0))
		if k == 2:
			out.append(tip.lerp(to, 0.2) + Vector2(-0.07, 0.0))
			out.append(tip.lerp(to, 0.3))
		out.append(tip.lerp(to, 0.5) + Vector2(0.03, 0.0))
		out.append(to)
	return out


static func _top(profile: PackedVector2Array, a: float) -> float:
	for i in range(1, profile.size()):
		if a <= profile[i].x:
			var p := profile[i - 1]
			var q := profile[i]
			return lerpf(p.y, q.y, clampf((a - p.x) / maxf(q.x - p.x, 0.0001), 0.0, 1.0))
	return profile[profile.size() - 1].y


static func _foot(a: float) -> float:
	return 0.022 * sin(3.0 * a + 0.4) + 0.012 * sin(7.0 * a)


## Uneven round, dented once on the right behind, flaring above the band.
static func _radius(a: float, y: float) -> float:
	var dent := wrapf(a - 2.12, -PI, PI) / 0.24
	var r := 1.0 + 0.03 * sin(2.0 * a + 0.6) + 0.018 * sin(5.0 * a + 1.3) - 0.075 * exp(-dent * dent)
	return r * (1.0 + 0.05 * y + 0.27 * maxf(0.0, y - BAND))


static func _at(a: float, y: float) -> Vector3:
	var r := _radius(a, y)
	return Vector3(r * sin(a), y - MID, r * cos(a))


## The outward normal of the strip at (a, y), in its own frame.
static func _normal(a: float, y: float) -> Vector3:
	var e := 0.01
	var along := _at(a + e, y) - _at(a - e, y)
	var up := _at(a, y + e) - _at(a, y - e)
	return along.cross(up).normalized()


## The strip's quads in four rows (two of band, two of crest) over its columns:
## [corners, column, row, outward normal, a0, a1].
static func _quads() -> Array:
	var profile := _profile()
	var cols := PackedFloat32Array()
	for i in range(profile.size() - 1):
		var a := profile[i].x
		var b := profile[i + 1].x
		var n := maxi(1, ceili((b - a) / STEP))
		for k in n:
			cols.append(lerpf(a, b, float(k) / n))
	cols.append(profile[profile.size() - 1].x)
	var out := []
	for i in range(cols.size() - 1):
		var a0 := cols[i]
		var a1 := cols[i + 1]
		var t0 := _top(profile, a0)
		var t1 := _top(profile, a1)
		var h0: Array[float] = [_foot(a0), 0.22, BAND, (BAND + t0) * 0.5, t0]
		var h1: Array[float] = [_foot(a1), 0.22, BAND, (BAND + t1) * 0.5, t1]
		for r in 4:
			var corners: Array[Vector3] = [_at(a0, h0[r]), _at(a1, h1[r]), _at(a1, h1[r + 1]), _at(a0, h0[r + 1])]
			var normal := _normal((a0 + a1) * 0.5, (h0[r] + h1[r] + h0[r + 1] + h1[r + 1]) * 0.25)
			out.append([corners, i, r, normal, a0, a1])
	return out


static func _basis(view: Dictionary) -> Basis:
	return Basis(Vector3.BACK, float(view.psi)) * Basis(Vector3.RIGHT, float(view.theta)) * Basis(Vector3.UP, float(view.phi))


static func _light() -> Vector3:
	return Vector3(-0.40, 0.45, 0.80).normalized()


static func _hash(i: float, j: float) -> float:
	return fposmod(sin(i * 12.9898 + j * 78.233) * 43758.5453, 1.0)


# ------------------------------------------------------------------ one drawing
## One drawing: {svg, origin (the crown's middle in the image, units), size
## (units), bottom (units below the middle its lowest point lies), caught, stone
## (where the stone sits from the middle, units)}. px is how many pixels a unit is
## printed at.
##
## Printed in this order: the bone rim and the ink mass of the whole strip; gold
## lines on the inside where it is lit; the gold of every face turned to us (one
## shape, so no seam shows between faces) and the cut edges of the sheet; then on
## the gold the groove, the bone lips, the ink lines that swell into the shadow,
## the stone and its marks, and the star where it catches the light.
static func cut(view: Dictionary, px: float, shown := 0.0) -> Dictionary:
	var b := _basis(view)
	_view_basis = b
	var light := _light()
	# The rim is as many pixels wide as it is shown at, whatever it is cut at.
	var seen_px := shown if shown > 0.0 else px
	var edge := maxf(0.07, 1.6 / seen_px)
	var rim := clampf(2.0 + 0.005 * FACE * seen_px, 2.0, 3.6) / seen_px
	var profile := _profile()
	var quads := _quads()
	var columns := {}          # column -> [kind, shade, a0, a1] of its upper band
	var body := PackedStringArray()
	var gold := PackedStringArray()
	var dark := PackedStringArray()
	var lit := PackedStringArray()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	var bright := -1.0
	var bright_at := Vector2.ZERO
	for quad: Array in quads + _edges_of(profile):
		var q: Array = quad[0]
		var poly := PackedVector2Array()
		for c: Vector3 in q:
			var v := b * c
			poly.append(Vector2(v.x, -v.y))
			lo = lo.min(poly[poly.size() - 1])
			hi = hi.max(poly[poly.size() - 1])
		var n := b * (quad[3] as Vector3)
		var shade := n.dot(light)
		var kind := 0
		if n.z > 0.03:
			kind = 4 if shade > 0.62 else 3 if shade > TURN else 2 if shade > -0.25 else 1
		if int(quad[2]) == 1:
			columns[int(quad[1])] = [kind, shade, float(quad[4]), float(quad[5])]
		var wound := _wound(poly)
		if _area(wound) < 0.6 / (px * px):
			# Edge-on: nothing to print, and a sliver like that spikes the stroke.
			continue
		var d := _d(wound)
		body.append(d)
		if int(quad[2]) >= 4:
			# The sheet's cut edge: gold, bone where it takes the light full on.
			# Broken here and there, never an even ring.
			var along := float(quad[4]) * 3.0 + float(quad[2])
			if kind > 0 and shade > 0.9 and sin(along + 1.1) + 0.6 * sin(along * 2.3) > -0.55:
				lit.append(d)
			elif kind >= 3:
				gold.append(d)
			continue
		if kind >= 3:
			gold.append(d)
		elif kind > 0:
			dark.append(d)
		if kind > 0 and int(quad[2]) <= 1 and n.z > 0.3 and shade > bright:
			bright = shade
			bright_at = Vector2(float(quad[4]) * 0.5 + float(quad[5]) * 0.5, 0.2)
	var caught := int(view.get("star", 0)) == 1 and bright > CATCH
	var bottom := hi.y
	var whole := " ".join(body)
	var layers := PackedStringArray()
	layers.append(_path(whole, BONE, BONE, 2.0 * (edge + rim)))
	layers.append(_path(whole, INK, INK, 2.0 * edge))
	var inside := []
	_engrave(profile, inside, -1.0)
	_flat(inside, b, -1.0, layers)
	if not dark.is_empty():
		# The front in shadow hides the inside behind it.
		layers.append(_path(" ".join(dark), INK, "", 0.0))
	if not gold.is_empty():
		layers.append(_path(" ".join(gold), GOLD, "", 0.0))
	if not lit.is_empty():
		layers.append(_path(" ".join(lit), BONE, "", 0.0))
	var marks := []            # [param polygon, fill]: on the strip, shown where it faces us
	_grooves(columns, marks)
	_lips(columns, marks)
	_engrave(profile, marks, 1.0)
	_edges(marks, b, light)
	_jewels(marks, bool(view.get("empty", false)))
	if caught:
		# The light runs along the band.
		var a := bright_at.x
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		for i in 9:
			var s := i / 8.0
			var w := 0.075 * pow(maxf(sin(PI * pow(s, 0.8)), 0.0), 0.7)
			top.append(Vector2(lerpf(a - 0.5, a + 0.34, s), 0.21 + w * 0.5))
			low.append(Vector2(lerpf(a - 0.5, a + 0.34, s), 0.21 - w * 0.5))
		low.reverse()
		top.append_array(low)
		marks.append([top, BONE])
	_flat(marks, b, 1.0, layers)

	var stars: Array[PackedVector2Array] = []
	if caught:
		var v := b * _at(bright_at.x, BAND - 0.1)
		stars = _star(Vector2(v.x, -v.y), 0.62, float(view.theta) * 3.1)
	for ray in stars:
		for c in ray:
			lo = lo.min(c)
			hi = hi.max(c)
		layers.append(_path(_d(ray), BONE, "", 0.0))

	var margin := edge + rim + 0.05
	lo -= Vector2.ONE * margin
	hi += Vector2.ONE * margin
	var span := hi - lo
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%.4f" height="%.4f" viewBox="%.4f %.4f %.4f %.4f">%s</svg>' % [
		span.x, span.y, lo.x, lo.y, span.x, span.y, "".join(layers)]
	var set_at := b * _at(0.02, 0.225)
	return {"svg": svg, "origin": -lo, "size": span, "bottom": bottom + edge, "caught": caught, "stone": Vector2(set_at.x, -set_at.y)}


## Prints marks made on the strip (azimuth, height) flat, those whose middle faces
## `side` (1 the outside towards us, -1 the inside).
static func _flat(marks: Array, b: Basis, side: float, layers: PackedStringArray) -> void:
	for m: Array in marks:
		var poly: PackedVector2Array = m[0]
		if poly.size() < 3:
			continue
		var centre := Vector2.ZERO
		for c in poly:
			centre += c
		centre /= poly.size()
		if (b * _normal(centre.x, centre.y)).z * side < 0.06:
			continue
		var flat := PackedVector2Array()
		for c in poly:
			var v := b * _at(c.x, c.y)
			flat.append(Vector2(v.x, -v.y))
		layers.append(_path(_d(flat), m[1], "", 0.0))


## The sheet's thickness: a strip along its top edge, facing up, and a ring at
## its foot, facing down: [corners, column, row (4 top, 5 foot), normal, a0, a1].
static func _edges_of(profile: PackedVector2Array) -> Array:
	var out := []
	var deep := 0.065
	for i in range(profile.size() - 1):
		var p := profile[i]
		var q := profile[i + 1]
		var n := maxi(1, ceili((q.x - p.x) / STEP))
		for k in n:
			var a0 := lerpf(p.x, q.x, float(k) / n)
			var a1 := lerpf(p.x, q.x, float(k + 1) / n)
			var t0 := lerpf(p.y, q.y, float(k) / n)
			var t1 := lerpf(p.y, q.y, float(k + 1) / n)
			var o0 := _at(a0, t0)
			var o1 := _at(a1, t1)
			var i0 := _at(a0, t0) * Vector3(1.0 - deep, 1.0, 1.0 - deep) + Vector3(0.0, 0.0, 0.0)
			var i1 := _at(a1, t1) * Vector3(1.0 - deep, 1.0, 1.0 - deep)
			var up := (o1 - o0).cross(i0 - o0).normalized()
			var rise := _at((a0 + a1) * 0.5, (t0 + t1) * 0.5 + 0.01) - _at((a0 + a1) * 0.5, (t0 + t1) * 0.5 - 0.01)
			if up.dot(rise) < 0.0:
				up = -up
			out.append([[o0, o1, i1, i0], i, 4, up, a0, a1])
			var f0 := _at(a0, _foot(a0))
			var f1 := _at(a1, _foot(a1))
			out.append([[f0, f1, f1 * Vector3(1.0 - deep, 1.0, 1.0 - deep), f0 * Vector3(1.0 - deep, 1.0, 1.0 - deep)], i, 5, Vector3.DOWN, a0, a1])
	return out


## The engraving: lines that follow the strip round. On the outside each is ink
## on the gold, thin where it starts and swelling as the face turns from the
## light until it runs into the ink of the shadow; past the turn it goes on as
## gold on the ink, thinning to nothing in the dark. Round the band at five
## heights, unevenly spaced, each starting and dying at its own shade; up each
## point from its root. On the inside (side -1), a few gold lines where it is lit.
static func _engrave(profile: PackedVector2Array, marks: Array, side: float) -> void:
	var from := profile[0].x
	var to := profile[profile.size() - 1].x + 1.2
	# [height, shade an ink line starts at, shade a gold line dies at, how fat]
	var rounds := [[0.05, 0.46, -0.10, 0.085], [0.12, 0.33, -0.30, 0.07], [0.235, 0.42, -0.16, 0.09],
		[0.29, 0.30, -0.36, 0.065], [0.375, 0.38, -0.04, 0.055]]
	if side < 0.0:
		rounds = [[0.09, 0.28, 0.0, 0.05], [0.27, 0.16, 0.0, 0.06], [0.62, 0.30, 0.0, 0.045], [0.93, 0.22, 0.0, 0.04]]
	for r: Array in rounds:
		_line_round(profile, marks, side, float(r[0]), float(r[1]), float(r[2]), float(r[3]), from, to)
	if side < 0.0:
		return
	# Up the points: [where across the point, shade it starts at, dies at].
	var fracs := [[0.20, 0.42, -0.12], [0.41, 0.30, -0.30], [0.64, 0.38, -0.20], [0.84, 0.27, -0.06]]
	for k in 4:
		var p: Array = POINTS[k]
		var tip := Vector2(float(p[0]) + float(p[2]), float(p[1]))
		var before: Array = VALLEYS[(k + 3) % 4]
		var left := float(before[0]) - (TAU if k == 0 else 0.0)
		var right := float(VALLEYS[k][0])
		for j in fracs.size():
			var f: Array = fracs[j]
			var root := Vector2(lerpf(left, right, float(f[0])), BAND + 0.035)
			var end := root.lerp(tip, 0.62 + 0.2 * _hash(k, j))
			var shade := _shade_at(root.lerp(end, 0.35), side)
			if shade.x < 0.06:
				continue
			var fw := _fill_width(shade.y, float(f[1]), float(f[2]), 0.075)
			var w: float = fw[1]
			if w < 0.006:
				continue
			var across := (end - root).normalized().orthogonal()
			var poly := PackedVector2Array()
			var back := PackedVector2Array()
			for i in 7:
				var s := i / 6.0
				var c := root.lerp(end, s)
				var half := w * 0.5 * pow(1.0 - s, 0.8) * (0.6 + 0.4 * sin(PI * minf(s * 2.5, 1.0) * 0.5))
				poly.append(c + across * half)
				back.append(c - across * half)
			back.reverse()
			poly.append_array(back)
			marks.append([poly, fw[0]])


## [fill, width] of an engraved line at a shade: ink on the gold above TURN,
## widest at it; gold on the ink below, widest at it and gone at `dies`.
static func _fill_width(shade: float, starts: float, dies: float, most: float) -> Array:
	if shade >= TURN:
		return [INK, most * pow(clampf((starts - shade) / maxf(starts - TURN, 0.01), 0.0, 1.0), 0.85)]
	return [GOLD, most * pow(clampf((shade - dies) / maxf(TURN - dies, 0.01), 0.0, 1.0), 0.85)]


## (how much the strip faces `side` there, how lit that side is), side 1 the outside.
static var _view_basis := Basis.IDENTITY

static func _shade_at(at: Vector2, side: float) -> Vector2:
	var n := _view_basis * _normal(at.x, at.y)
	return Vector2(n.z * side, n.dot(_light()) * side)


## One line round the strip at `y`, from `from` to `to` (past a full turn, so a
## run over the join is whole), wherever the strip faces `side`; ink or gold by
## _fill_width outside, gold where lit past `starts` inside; cut short under the
## crest's edge.
static func _line_round(profile: PackedVector2Array, marks: Array, side: float, y: float, starts: float, dies: float,
		most: float, from: float, to: float) -> void:
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	var count := ceili((to - from) / 0.04)
	var last := from
	var fill := ""
	var prev := 0.0
	for i in count + 1:
		var a := lerpf(from, to, float(i) / count)
		var wrapped := a if a <= profile[profile.size() - 1].x else a - TAU
		var room := _top(profile, wrapped) - 0.05 - y
		var shade := _shade_at(Vector2(wrapped, y), side)
		var w := 0.0
		var now := GOLD
		if shade.x > 0.03 and room > 0.0:
			if side > 0.0:
				var fw := _fill_width(shade.y, starts, dies, most)
				now = fw[0]
				w = fw[1]
			else:
				w = most * pow(clampf((shade.y - starts) / 0.45, 0.0, 1.0), 0.85)
			w = minf(w, room * 2.0)
		if not top.is_empty() and (w <= 0.003 or now != fill):
			# The line ends here, or turns from ink to gold at its widest.
			top.append(Vector2(a, y) if w <= 0.003 else Vector2(a, y + w * 0.5))
			if w > 0.003:
				low.append(Vector2(a, y - w * 0.5))
			low.reverse()
			top.append_array(low)
			marks.append([top, fill])
			top = PackedVector2Array()
			low = PackedVector2Array()
		if w > 0.003:
			if top.is_empty():
				fill = now
				top.append(Vector2(last, y) if i > 0 and prev <= 0.003 else Vector2(a, y + w * 0.5))
				if top[0].x == a:
					low.append(Vector2(a, y - w * 0.5))
			top.append(Vector2(a, y + w * 0.5 + 0.004 * sin(a * 7.0)))
			low.append(Vector2(a, y - w * 0.5))
		last = a
		prev = w
	if not top.is_empty():
		low.reverse()
		top.append_array(low)
		marks.append([top, fill])


## The groove under the crest, along every run of band that faces us.
static func _grooves(columns: Dictionary, marks: Array) -> void:
	for run: Vector2 in _runs(columns, func(c: Array) -> bool: return int(c[0]) > 0):
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		var n := maxi(2, ceili((run.y - run.x) / 0.08))
		for i in n + 1:
			var a := lerpf(run.x, run.y, float(i) / n)
			top.append(Vector2(a, BAND - 0.012))
			low.append(Vector2(a, BAND - 0.062 + 0.006 * sin(a * 9.0)))
		low.reverse()
		top.append_array(low)
		marks.append([top, INK])


## A sliver of bone under the groove where the band is lit, dying both ways.
static func _lips(columns: Dictionary, marks: Array) -> void:
	for run: Vector2 in _runs(columns, func(c: Array) -> bool: return int(c[0]) == 4):
		if run.y - run.x < 0.22:
			continue
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		var n := maxi(4, ceili((run.y - run.x) / 0.06))
		for i in n + 1:
			var s := float(i) / n
			var a := lerpf(run.x + 0.02, run.y - 0.04, s)
			top.append(Vector2(a, BAND - 0.076))
			low.append(Vector2(a, BAND - 0.076 - 0.05 * pow(maxf(sin(PI * pow(s, 0.75)), 0.0), 0.7)))
		low.reverse()
		top.append_array(low)
		marks.append([top, BONE])


## Bone down the lit edge of each point, from under the tip.
static func _edges(marks: Array, b: Basis, light: Vector3) -> void:
	for k in 4:
		var p: Array = POINTS[k]
		var tip := Vector2(float(p[0]) + float(p[2]), float(p[1]))
		var before: Array = VALLEYS[(k + 3) % 4]
		var left := Vector2(float(before[0]) - (TAU if k == 0 else 0.0), float(before[1]))
		var right := Vector2(float(VALLEYS[k][0]), float(VALLEYS[k][1]))
		var best := 0.45
		var pick := 0.0
		for side: float in [-1.0, 1.0]:
			var foot := left if side < 0.0 else right
			var probe := tip.lerp(foot, 0.4) - Vector2(side * 0.05, 0.0)
			var n := b * _normal(probe.x, probe.y)
			var shade := n.dot(light)
			if n.z > 0.1 and shade > best:
				best = shade
				pick = side
		if pick == 0.0:
			continue
		var foot := left if pick < 0.0 else right
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i in 8:
			var t := lerpf(0.08, 0.78, i / 7.0)
			var e := tip.lerp(foot, t)
			var w := 0.06 * pow(maxf(sin(PI * (t - 0.08) / 0.70), 0.0), 0.7)
			outer.append(e - Vector2(pick * 0.012, 0.0))
			inner.append(e - Vector2(pick * (0.012 + w), 0.0))
		inner.reverse()
		outer.append_array(inner)
		marks.append([outer, BONE])


## The stone in its setting (or, `empty`, the hollow it left and a bone chip
## broken from its lip), the lozenge in the front point, studs, the seam.
static func _jewels(marks: Array, empty := false) -> void:
	marks.append([PackedVector2Array([Vector2(0.02, 0.385), Vector2(0.19, 0.225), Vector2(0.02, 0.06), Vector2(-0.16, 0.235)]), INK])
	if empty:
		marks.append([PackedVector2Array([Vector2(0.05, 0.345), Vector2(0.135, 0.262), Vector2(0.085, 0.29)]), BONE])
	else:
		marks.append([PackedVector2Array([Vector2(0.02, 0.35), Vector2(0.15, 0.225), Vector2(0.025, 0.095), Vector2(-0.12, 0.232)]), RED])
		marks.append([PackedVector2Array([Vector2(-0.085, 0.235), Vector2(0.01, 0.325), Vector2(-0.03, 0.245)]), BONE])
	marks.append([PackedVector2Array([Vector2(0.03, 1.12), Vector2(0.085, 0.95), Vector2(0.03, 0.80), Vector2(-0.03, 0.97)]), INK])
	for s: Array in STUDS:
		var a: float = s[0]
		var y: float = s[1]
		marks.append([PackedVector2Array([Vector2(a, y + 0.05), Vector2(a + 0.045, y), Vector2(a, y - 0.045), Vector2(a - 0.04, y + 0.004)]), INK])
	marks.append([PackedVector2Array([Vector2(SEAM - 0.022, 0.05), Vector2(SEAM + 0.02, 0.07), Vector2(SEAM + 0.01, BAND - 0.08),
		Vector2(SEAM - 0.006, BAND - 0.074)]), INK])
	for y: float in [0.13, 0.31]:
		for side: float in [-1.0, 1.0]:
			var a := SEAM + side * 0.085
			marks.append([PackedVector2Array([Vector2(a, y + 0.03), Vector2(a + 0.028, y), Vector2(a, y - 0.028), Vector2(a - 0.026, y)]), INK])


## Runs of neighbouring columns that pass `keep`, as (from, to) azimuths; the
## run round the back joins the last column to the first.
static func _runs(columns: Dictionary, keep: Callable) -> Array[Vector2]:
	var count := columns.size()
	var out: Array[Vector2] = []
	var start := -1
	for i in count:
		if not keep.call(columns[i]):
			start = i
			break
	if start < 0:
		return out
	var from := -1.0
	var last := 0.0
	for step in range(1, count + 1):
		var i := (start + step) % count
		var c: Array = columns[i]
		var a0: float = c[2]
		var a1: float = c[3]
		if keep.call(c):
			if from < -0.5:
				from = a0
			else:
				# Unwrap across the join.
				while a0 < last - 0.5:
					a0 += TAU
					a1 += TAU
			last = a1
		elif from > -0.5:
			out.append(Vector2(from, last))
			from = -1.0
	if from > -0.5:
		out.append(Vector2(from, last))
	return out


## A star of gouges struck from `at`: few, uneven, fat at the root.
static func _star(at: Vector2, reach: float, turn: float) -> Array[PackedVector2Array]:
	var lengths := [1.0, 0.42, 0.74, 0.30, 0.88, 0.38, 0.60]
	var out: Array[PackedVector2Array] = []
	for i in lengths.size():
		var a := turn + TAU * i / lengths.size() + (_hash(i, 5.0) - 0.5) * 0.5
		var dir := Vector2(cos(a), sin(a))
		var side := dir.orthogonal() * reach * 0.045 * (0.7 + 0.6 * _hash(i, 6.0))
		var root := at + dir * reach * 0.07
		out.append(PackedVector2Array([root - side, at + dir * reach * float(lengths[i]), root + side * 0.6]))
	return out


static func _area(poly: PackedVector2Array) -> float:
	var area := 0.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		area += p.x * q.y - q.x * p.y
	return area * 0.5


static func _wound(poly: PackedVector2Array) -> PackedVector2Array:
	var area := 0.0
	for i in poly.size():
		var p := poly[i]
		var q := poly[(i + 1) % poly.size()]
		area += p.x * q.y - q.x * p.y
	if area < 0.0:
		var flipped := poly.duplicate()
		flipped.reverse()
		return flipped
	return poly


static func _d(poly: PackedVector2Array) -> String:
	var parts := PackedStringArray()
	for i in poly.size():
		parts.append("%s%.4f %.4f" % ["M" if i == 0 else "L", poly[i].x, poly[i].y])
	return " ".join(parts) + "Z"


static func _path(d: String, fill: String, stroke: String, width: float) -> String:
	if stroke == "":
		return '<path d="%s" fill="%s"/>' % [d, fill]
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%.4f" stroke-linejoin="round" fill-rule="nonzero"/>' % [d, fill, stroke, width]


# ------------------------------------------------------------------ the floor
## Where the crown lies: a few slivers of bone floor that catch the light round
## it, longest away from it, broken under it by its shadow. Units of the crown's
## face width; the origin is where it lies. `boil` 0 or 1.
static func floor_cut(boil: int, px: float) -> Dictionary:
	# [height below the foot, from, to, thickness]
	var rows := [[0.00, -1.05, -0.40, 0.030], [0.004, 0.44, 1.12, 0.026], [0.07, -1.32, -0.12, 0.026],
		[0.075, 0.18, 0.98, 0.022], [0.15, -0.94, 0.82, 0.021], [0.152, 1.00, 1.38, 0.016],
		[0.24, -1.20, -0.30, 0.018], [0.245, -0.14, 0.66, 0.015], [0.34, -0.72, 0.32, 0.012]]
	var layers := PackedStringArray()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for i in rows.size():
		var r: Array = rows[i]
		var jit := (_hash(i, 11.0 + boil) - 0.5) * 0.06
		var x0: float = float(r[1]) + jit
		var x1: float = float(r[2]) - jit * 0.6
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		for k in 9:
			var s := k / 8.0
			var x := lerpf(x0, x1, s) * FACE
			var y := float(r[0]) * FACE + 0.012 * sin(s * 5.0 + i) * FACE
			var w := float(r[3]) * FACE * pow(maxf(sin(PI * s), 0.0), 0.6)
			top.append(Vector2(x, y - w * 0.4))
			low.append(Vector2(x, y + w * 0.6))
		low.reverse()
		top.append_array(low)
		for c in top:
			lo = lo.min(c)
			hi = hi.max(c)
		layers.append(_path(_d(top), BONE, "", 0.0))
	lo -= Vector2.ONE * 0.05
	hi += Vector2.ONE * 0.05
	var span := hi - lo
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%.4f" height="%.4f" viewBox="%.4f %.4f %.4f %.4f">%s</svg>' % [
		span.x, span.y, lo.x, lo.y, span.x, span.y, "".join(layers)]
	return {"svg": svg, "origin": -lo, "size": span}


## Prints a drawing made by cut() or floor_cut() at `px` pixels a unit.
static func image(drawing: Dictionary, px: float) -> Image:
	var img := Image.new()
	if img.load_svg_from_string(String(drawing.svg), px) != OK:
		return null
	img.fix_alpha_edges()
	return img
