extends RefCounted
## The Shire as a printed scroll map (docs/adr/0011, the user's decision of
## 2026-12-09; their reference docs/reference/woodcut/shire_scroll_map_by_the_user.png).
## One sheet of cold pale paper, rolled at both ends, torn black along its top and
## foot, printed in our inks: each Area a small black woodcut vignette of its
## buildings standing on the paper, white roads edged in black between them, one
## teal river with its bridges, pine clumps, ploughed patches, mountains.
##
## It is cut as one SVG in metres of the ground (x east, z south, vignettes drawn
## standing up toward the north), rasterized in tiles and laid flat on the ground
## unshaded, so the page pass prints it in its inks: black, the paper, our red (the
## church's cross, the Starstone) and the enemy's teal (the river).
##
## The gnawing is printed apart: bites torn out of a landmark's door, in stages
## (gnaw_svg()), laid over it while the Colony is at it.

const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")

## The sheet printed: its world rect (black past the paper's torn edge), pixels a
## metre, and tiles across and down.
const SHEET := Rect2(-66.0, -31.0, 132.0, 62.0)
const PX := 56.0
const TILES := Vector2i(4, 2)
## The paper and the inks, as the page pass reads them.
const PAPER := "#e0effb"
const ROAD := "#f6fafd"
const INK := "#0d0c0b"
const RED := "#b3170f"
const TEAL := "#0d7a66"
const GLINT := "#7cc4b6"

var _rng := RandomNumberGenerator.new()
var _out := PackedStringArray()


# ---------------------------------------------------------------- the sheet
## The whole sheet as SVG (viewBox in decimetres over SHEET).
func svg() -> String:
	_rng.seed = 1351
	_out.clear()
	_add('<rect x="0" y="0" width="%d" height="%d" fill="%s"/>' % [int(SHEET.size.x * 10), int(SHEET.size.y * 10), INK])
	_paper()
	for f: Array in Land.FIELDS:
		_field(f[0], f[1], f[2])
	_river()
	# Every road's black edge first, then every road's white, so where they meet
	# they run into each other.
	var paths: Array = []
	for r: Array in Land.ROADS:
		paths.append(_smooth(r, 0.6, 0.05))
	for path: Array in paths:
		_line(path, INK, 2.1)
	for path: Array in paths:
		_road(path)
	for b: Vector2 in Land.BRIDGES:
		_bridge(b)
	_grounds()
	for p: Array in Land.PINES:
		_pines(p[0], int(p[1]), float(p[2]))
	for m: Array in Land.MOUNTAINS:
		_mountains(m[0], float(m[1]))
	for t: Vector2 in Land.TUFTS:
		_tuft(t)
	_farmstead(Land.base("countryside"))
	_harbour(Land.base("harbour"))
	_church(Land.base("pits"))
	_city(Land.base("town"))
	_ruins(Land.base("abbey"))
	_burrow(Land.base("nest"))
	_ring(Land.base("starstone"))
	_rolls()
	return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">%s</svg>' % [
		int(SHEET.size.x * 10), int(SHEET.size.y * 10), int(SHEET.size.x * 10), int(SHEET.size.y * 10), "".join(_out)]


## The sheet's tiles, [Rect2 world, ImageTexture], rasterized from svg()'s `whole`.
static func tiles(whole: String) -> Array:
	var out: Array = []
	var tw := SHEET.size.x / TILES.x
	var th := SHEET.size.y / TILES.y
	for j in TILES.y:
		for i in TILES.x:
			var r := Rect2(SHEET.position + Vector2(tw * i, th * j), Vector2(tw, th))
			# The same drawing, its viewBox moved onto this tile.
			var box := 'viewBox="%d %d %d %d" width="%d" height="%d"' % [int(tw * 10 * i), int(th * 10 * j), int(tw * 10), int(th * 10), int(tw * PX), int(th * PX)]
			var one := whole.replace('viewBox="0 0 %d %d" width="%d" height="%d"' % [int(SHEET.size.x * 10), int(SHEET.size.y * 10), int(SHEET.size.x * 10), int(SHEET.size.y * 10)], box)
			var img := Image.new()
			img.load_svg_from_string(one, 1.0)
			img.generate_mipmaps()
			out.append([r, ImageTexture.create_from_image(img)])
	return out


# ---------------------------------------------------------------- helpers
func _add(s: String) -> void:
	_out.append(s)


static func _s(p: Vector2) -> Vector2:
	return (p - SHEET.position) * 10.0


func _poly(pts: Array, fill: String, stroke := "", width := 0.0) -> void:
	var d := PackedStringArray()
	for k in pts.size():
		var q := _s(pts[k])
		d.append("%s%.1f %.1f" % ["M" if k == 0 else "L", q.x, q.y])
	var extra := ' stroke="%s" stroke-width="%.1f" stroke-linejoin="round"' % [stroke, width * 10.0] if stroke != "" else ""
	_add('<path d="%sZ" fill="%s"%s/>' % [" ".join(d), fill, extra])


func _line(pts: Array, stroke: String, width: float, cap := "round") -> void:
	var d := PackedStringArray()
	for k in pts.size():
		var q := _s(pts[k])
		d.append("%s%.1f %.1f" % ["M" if k == 0 else "L", q.x, q.y])
	_add('<path d="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linecap="%s" stroke-linejoin="round"/>' % [" ".join(d), stroke, width * 10.0, cap])


## A path smoothed through `pts` (Catmull-Rom), every `step` metres, wobbled.
func _smooth(pts: Array, step := 0.6, wobble := 0.0) -> Array:
	var out: Array = []
	for k in pts.size() - 1:
		var p0: Vector2 = pts[maxi(k - 1, 0)]
		var p1: Vector2 = pts[k]
		var p2: Vector2 = pts[k + 1]
		var p3: Vector2 = pts[mini(k + 2, pts.size() - 1)]
		var n := maxi(2, int(p1.distance_to(p2) / step))
		for i in n:
			var t := float(i) / n
			var t2 := t * t
			var t3 := t2 * t
			var q := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			out.append(q + Vector2(_rng.randf_range(-wobble, wobble), _rng.randf_range(-wobble, wobble)))
	out.append(pts[-1])
	return out


func _j(v: float) -> float:
	return _rng.randf_range(-v, v)


# ---------------------------------------------------------------- the paper
## The paper between the rolls, torn along its top and foot.
func _paper() -> void:
	var r := Land.PAPER
	var top: Array = []
	var foot: Array = []
	var x := r.position.x
	while x < r.end.x:
		var tear := _rng.randf_range(0.0, 0.7) + (1.3 if _rng.randf() < 0.07 else 0.0)
		top.append(Vector2(x, r.position.y + tear))
		var tear2 := _rng.randf_range(0.0, 0.7) + (1.3 if _rng.randf() < 0.07 else 0.0)
		foot.append(Vector2(x, r.end.y - tear2))
		x += _rng.randf_range(0.5, 1.2)
	top.append(Vector2(r.end.x, r.position.y + 0.3))
	foot.append(Vector2(r.end.x, r.end.y - 0.3))
	foot.reverse()
	_poly(top + foot, PAPER)
	# Black chips bitten into the torn edges, and the grain of the press along them.
	for k in 70:
		var at := Vector2(_rng.randf_range(r.position.x, r.end.x), r.position.y if k % 2 == 0 else r.end.y)
		var into := 1.0 if k % 2 == 0 else -1.0
		var l := _rng.randf_range(0.5, 2.4)
		_poly([at + Vector2(-0.12, 0), at + Vector2(_j(0.3), into * l), at + Vector2(0.12, 0)], INK)


## The rolled ends: the paper rolled on itself, its curl at the foot, shaded in
## strokes toward the outer side.
func _rolls() -> void:
	var r := Land.PAPER
	for side: float in [-1.0, 1.0]:
		var inner := r.position.x if side < 0 else r.end.x
		var outer := inner + side * 5.6
		var x0 := minf(inner, outer)
		var x1 := maxf(inner, outer)
		var z0 := r.position.y - 2.4
		var z1 := r.end.y + 1.6
		var body: Array = []
		body.append(Vector2(x0 + 0.4, z0))
		body.append(Vector2(x1 - 0.4, z0 - 0.3))
		var z := z0
		while z < z1:
			z += _rng.randf_range(0.6, 1.4)
			body.append(Vector2(x1 + _j(0.12), minf(z, z1)))
		body.append(Vector2(x0 + 0.3, z1 + 0.4))
		var back: Array = []
		z = z1
		while z > z0:
			z -= _rng.randf_range(0.6, 1.4)
			back.append(Vector2(x0 + _j(0.12), maxf(z, z0)))
		_poly(body + back, PAPER, INK, 0.42)
		# The roll's shade, strokes thickening toward its outer edge.
		var k := 0
		var xs := outer - side * 0.5
		while k < 9:
			var w := 0.16 - k * 0.012
			var zz := z0 + 1.0
			while zz < z1 - 1.0:
				var l := _rng.randf_range(1.5, 6.0)
				if _rng.randf() < 0.8 - k * 0.06:
					_line([Vector2(xs + _j(0.05), zz), Vector2(xs + _j(0.05), minf(zz + l, z1 - 1.0))], INK, w)
				zz += l + _rng.randf_range(0.4, 2.2)
			xs -= side * _rng.randf_range(0.3, 0.45)
			k += 1
		# The curl at the foot and at the head: a spiral.
		for end: float in [z0 + 1.2, z1 - 1.0]:
			var c := Vector2((x0 + x1) * 0.5, end)
			var spiral: Array = []
			for i in 46:
				var a := float(i) * 0.36 * (1.0 if side > 0 else -1.0)
				var rr := 2.4 - float(i) * 0.048
				spiral.append(c + Vector2(cos(a) * rr, sin(a) * rr * 0.7))
			_line(spiral, INK, 0.28)


# ---------------------------------------------------------------- strokes
## `pts` with every edge broken every `step` metres and nudged off its line by up
## to `amp`: a knife's edge, not a ruler's.
func _rough(pts: Array, amp := 0.05, step := 0.45, closed := true) -> Array:
	var out: Array = []
	var n := pts.size()
	for k in (n if closed else n - 1):
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[(k + 1) % n]
		var m := maxi(1, int(a.distance_to(b) / step))
		var nrm := (b - a).normalized().orthogonal()
		out.append(a)
		for i in range(1, m):
			out.append(a.lerp(b, float(i) / m) + nrm * _j(amp))
	if not closed:
		out.append(pts[-1])
	return out


## A shape cut out: `pts` filled, its edges roughened.
func _cut(pts: Array, fill: String, amp := 0.05) -> void:
	_poly(_rough(pts, amp), fill)


## A brush stroke along `path`: `w` wide at its belly, thinning to nothing at both
## ends, or from full at its head to nothing at its tail when `blunt`.
func _brush(path: Array, w: float, fill := INK, blunt := false) -> void:
	var n := path.size()
	if n < 2:
		return
	var l: Array = []
	var r: Array = []
	for i in n:
		var a: Vector2 = path[maxi(i - 1, 0)]
		var b: Vector2 = path[mini(i + 1, n - 1)]
		var nrm := (b - a).normalized().orthogonal()
		var t := float(i) / (n - 1)
		var prof := sin(lerpf(0.5 if blunt else 0.0, 1.0, t) * PI)
		var ww := w * 0.5 * pow(maxf(prof, 0.0), 0.5) * _rng.randf_range(0.8, 1.1)
		l.append((path[i] as Vector2) + nrm * ww)
		r.append((path[i] as Vector2) - nrm * ww)
	r.reverse()
	_poly(l + r, fill)


## A sliver: a cut from `a` tapering to nothing at `b`, `w` at its widest.
func _sliver(a: Vector2, b: Vector2, w: float, fill := PAPER) -> void:
	var nrm := (b - a).normalized().orthogonal() * w * 0.5
	var m := a.lerp(b, 0.28)
	_poly([a, m + nrm, b, m - nrm], fill)


## A round-headed opening, its foot on `foot`, `w` wide and `h` high.
func _arch(cx: float, foot: float, w: float, h: float) -> Array:
	var pts: Array = [Vector2(cx - w * 0.5, foot)]
	for i in 9:
		var a := PI - PI * i / 8.0
		pts.append(Vector2(cx + cos(a) * w * 0.5, foot - h + w * 0.5 - sin(a) * w * 0.5))
	pts.append(Vector2(cx + w * 0.5, foot))
	return pts


func _box(x0: float, z0: float, x1: float, z1: float) -> Array:
	return [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]


## A lump of ink about `c`, `r` across: a bush, a stone.
func _blob(c: Vector2, r: float, fill := INK) -> void:
	var pts: Array = []
	for i in 8:
		var a := TAU * i / 8.0
		pts.append(c + Vector2(cos(a), sin(a) * 0.8) * r * _rng.randf_range(0.75, 1.1))
	_poly(pts, fill)


# ---------------------------------------------------------------- land
## The pale rise a landmark stands on, its front brushed black on both sides of
## where the road comes in.
func _ground(b: Vector2, half: float, back: float, front: float) -> void:
	var c := Vector2(b.x, b.y - back * 0.5 + front * 0.5)
	var ry := (back + front) * 0.5
	var pts: Array = []
	for i in 30:
		var a := TAU * i / 30.0
		var squash := 1.0 if sin(a) > 0.0 else 0.85
		pts.append(c + Vector2(cos(a) * half * _rng.randf_range(0.95, 1.03), sin(a) * ry * squash * _rng.randf_range(0.93, 1.03)))
	_cut(pts, ROAD, 0.08)
	for arc: Vector2 in [Vector2(0.6, 1.0), Vector2(0.0, 0.4)]:
		var path: Array = []
		for i in 14:
			var a := PI * lerpf(arc.x, arc.y, i / 13.0)
			path.append(c + Vector2(cos(a) * half, sin(a) * ry + 0.12))
		_brush(path, 0.46)


func _grounds() -> void:
	_ground(Land.base("town"), 12.8, 5.0, 1.0)
	_ground(Land.base("harbour") + Vector2(-2.6, 0.0), 6.6, 3.6, 1.0)
	_ground(Land.base("pits"), 8.6, 3.6, 0.9)
	_ground(Land.base("countryside") + Vector2(-1.6, 0.0), 7.6, 3.4, 0.7)
	_ground(Land.base("abbey"), 6.8, 2.6, 1.0)
	_ground(Land.base("nest"), 5.6, 2.0, 1.2)
	_ground(Land.base("starstone"), 5.4, 2.4, 1.0)


## A hedge from `a` to `b`: a ragged line of bushes.
func _hedge(a: Vector2, b: Vector2, size := 1.0) -> void:
	var n := maxi(2, int(a.distance_to(b) / 0.5))
	var path: Array = []
	for i in n + 1:
		path.append(a.lerp(b, float(i) / n) + Vector2(0.0, _j(0.06)))
	_brush(path, 0.32 * size)
	for i in n:
		if _rng.randf() < 0.75:
			var at := a.lerp(b, (i + _rng.randf()) / n)
			_blob(at + Vector2(0.0, -0.16 * size), _rng.randf_range(0.16, 0.34) * size)


## A patch of ploughland seen across: two plots parted by a hedge, their back edges
## hedged, their furrows thick strokes slanting over them.
func _field(c: Vector2, size: Vector2, lean: float) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var skew := lean * size.y
	var bl := c + Vector2(-hx + skew * 0.5, -hy)
	var br := c + Vector2(hx + skew * 0.5, -hy)
	var fl := c + Vector2(-hx - skew * 0.5, hy)
	var fr := c + Vector2(hx - skew * 0.5, hy)
	var split := 0.46 + _j(0.06)
	var mb := bl.lerp(br, split)
	var mf := fl.lerp(fr, split + 0.06)
	var drop := Vector2(0.0, size.y * 0.16)
	# Furrows: thick strokes, those of the first plot running with its sides, the
	# second's slanting across, each its own length.
	var front := fl.y
	var wide := bl.distance_to(mb)
	var n := int(fl.distance_to(mf) / 0.62)
	for i in n:
		var u := (i + 0.4) / n
		var a := mb.lerp(mf, u * 0.92) + Vector2(-0.45, 0.0)
		var l := minf(wide * _rng.randf_range(0.5, 0.85), (front - a.y) / 0.55)
		if l > 0.8:
			_sliver(a, a + Vector2(-0.84, 0.55) * l, _rng.randf_range(0.2, 0.28), INK)
	n = int(mf.distance_to(mb + drop) / 0.7)
	for i in n:
		var u := (i + 0.5) / n
		var a := (mb + drop).lerp(mf, u)
		var e := (br + drop).lerp(fr, clampf(u + 0.4, 0.0, 1.0))
		_sliver(a.lerp(e, _rng.randf_range(0.08, 0.2)), a.lerp(e, _rng.randf_range(0.55, 0.85)), _rng.randf_range(0.2, 0.28), INK)
	_hedge(bl, mb)
	_hedge(mb + drop, br + drop, 0.9)
	_hedge(mb, mf + Vector2(0.0, -0.4), 0.8)
	_hedge(fl + Vector2(0.4, 0.2), mf + Vector2(-0.6, 0.3), 0.9)


func _river() -> void:
	var pts := _smooth(Land.RIVER, 0.5, 0.0)
	_line(pts, TEAL, 1.9)
	# Its glints: broken pale lines running with the water.
	var k := 2
	while k < pts.size() - 4:
		var l := _rng.randi_range(2, 6)
		var seg: Array = []
		var off := Vector2(_j(0.35), 0.0)
		for i in l:
			seg.append((pts[mini(k + i, pts.size() - 1)] as Vector2) + off)
		_line(seg, GLINT, 0.18)
		k += l + _rng.randi_range(2, 6)


## A road: white, edged in black that runs on and breaks a little.
func _road(path: Array) -> void:
	_line(path, ROAD, 1.5)
	# Nicks in its edges.
	for k in range(1, path.size() - 1, 3):
		if _rng.randf() < 0.35:
			var p: Vector2 = path[k]
			var along := ((path[k + 1] as Vector2) - (path[k - 1] as Vector2)).normalized()
			var side := along.orthogonal() * (1.0 if _rng.randf() < 0.5 else -1.0)
			_poly([p + side * 0.95 - along * 0.25, p + side * 0.55, p + side * 0.95 + along * 0.25], INK)


## A humped stone bridge seen from its side: the deck arching over the water, the
## arch's black mouth under it, a post at each end.
func _bridge(c: Vector2) -> void:
	var half := 2.7
	var rise := 1.0
	var top: Array = []
	var under: Array = []
	for i in 13:
		var t := float(i) / 12.0
		var x := lerpf(c.x - half, c.x + half, t)
		var y := c.y - 0.75 - sin(t * PI) * rise
		top.append(Vector2(x, y))
		under.append(Vector2(x, y + 1.15))
	# The face below the deck, down to the water, and the arch black in it.
	var face: Array = under.duplicate()
	face.append(Vector2(c.x + half - 0.3, c.y + 1.3))
	face.append(Vector2(c.x - half + 0.3, c.y + 1.3))
	_cut(face, ROAD, 0.03)
	var mouth: Array = [Vector2(c.x - 1.6, c.y + 1.35)]
	for i in 9:
		var a := PI - PI * i / 8.0
		mouth.append(Vector2(c.x + cos(a) * 1.6, c.y + 1.35 - sin(a) * 1.25))
	mouth.append(Vector2(c.x + 1.6, c.y + 1.35))
	_cut(mouth, INK, 0.04)
	var deck: Array = top.duplicate()
	var low := under.duplicate()
	low.reverse()
	_poly(deck + low, ROAD, INK, 0.26)
	# The parapet's stones, a few cut lines along it.
	for i in 4:
		var t := _rng.randf_range(0.15, 0.85)
		var p: Vector2 = (top[int(t * 12)] as Vector2) + Vector2(0.0, 0.5)
		_sliver(p, p + Vector2(_rng.randf_range(0.7, 1.2), _j(0.08)), 0.1, INK)
	for x: float in [c.x - half - 0.2, c.x + half + 0.2]:
		_cut(_box(x - 0.36, c.y - 2.3, x + 0.36, c.y + 1.2), INK, 0.03)
		_cut(_box(x - 0.48, c.y - 2.5, x + 0.48, c.y - 2.1), INK, 0.02)
		_sliver(Vector2(x - 0.12, c.y - 1.9), Vector2(x - 0.12, c.y - 0.6), 0.14)


## A fir: tiers of drooping, ragged boughs to a point, black.
func _pine(base: Vector2, h: float) -> void:
	var w := h * 0.34
	var tiers := 5 if h < 3.8 else 6
	var step := h * 0.84 / tiers
	var left: Array = [Vector2(base.x - 0.2, base.y + 0.4)]
	var right: Array = [Vector2(base.x + 0.2, base.y + 0.4)]
	for t in tiers:
		var f := float(t) / tiers
		var y := base.y - h * (0.04 + 0.84 * f)
		for s: float in [-1.0, 1.0]:
			var ww := w * (1.0 - 0.84 * f) * _rng.randf_range(0.85, 1.12)
			var side: Array = left if s < 0.0 else right
			side.append(Vector2(base.x + s * ww, y + step * 0.22 + _j(0.06)))
			side.append(Vector2(base.x + s * ww * 0.58, y - step * 0.12))
			side.append(Vector2(base.x + s * ww * 0.76, y - step * 0.02))
			side.append(Vector2(base.x + s * ww * 0.3, y - step * 0.58))
	right.reverse()
	_poly(left + [Vector2(base.x + _j(0.04), base.y - h)] + right, INK)


## A clump of firs, the tallest in its middle, standing in one ragged black band.
func _pines(c: Vector2, n: int, spread: float) -> void:
	var trees: Array = []
	for k in n:
		trees.append(Vector2(c.x + _rng.randf_range(-spread, spread), c.y + _rng.randf_range(-spread * 0.3, spread * 0.3)))
	trees.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for t: Vector2 in trees:
		var mid := 1.0 - absf(t.x - c.x) / (spread + 0.01)
		_pine(t, _rng.randf_range(2.8, 3.6) + 2.0 * mid)
	var foot := c.y + spread * 0.3
	var top: Array = []
	var bottom: Array = []
	var x := c.x - spread - 1.4
	var x1 := c.x + spread + 1.4
	while x <= x1:
		var t := (x - (c.x - spread - 1.4)) / (x1 - (c.x - spread - 1.4))
		var thick := sin(t * PI)
		top.append(Vector2(x, foot - 0.3 * thick + _j(0.1)))
		bottom.append(Vector2(x + _j(0.15), foot + thick * _rng.randf_range(0.3, 0.9)))
		x += 0.45
	bottom.reverse()
	_poly(top + bottom, INK)


## Mountains: three ranges, back to front, each black with its snow lying on its
## west faces, the black running down into the snow in streaks.
func _mountains(c: Vector2, size: float) -> void:
	for p: Array in [[Vector2(-0.95, 0.0), 0.75], [Vector2(0.25, -0.15), 1.0], [Vector2(1.25, 0.45), 0.62]]:
		var at := c + (p[0] as Vector2) * size
		var h := size * float(p[1]) * _rng.randf_range(0.9, 1.05)
		var w := h * 1.15
		var peak := at + Vector2(_j(0.3), -h)
		var bl := at + Vector2(-w, 0.0)
		var br := at + Vector2(w * 0.95, 0.0)
		var left: Array = []
		var right: Array = []
		for i in range(1, 6):
			var t := i / 6.0
			left.append(bl.lerp(peak, t) + Vector2(_j(0.15), _rng.randf_range(-0.1, 0.35) * h * 0.12))
			right.append(peak.lerp(br, t) + Vector2(_j(0.15), _rng.randf_range(-0.1, 0.35) * h * 0.12))
		# Its foot ragged, the paper biting up into it.
		var foot: Array = []
		for i in range(1, 9):
			var x := lerpf(br.x, bl.x, i / 9.0)
			foot.append(Vector2(x + _j(0.2), at.y - (h * _rng.randf_range(0.1, 0.22) if i % 2 == 1 else _rng.randf_range(-0.1, 0.1))))
		_poly([bl] + left + [peak] + right + [br] + foot, INK)
		# The snow over the west face, its foot in teeth; the east face black.
		var mid := Vector2(peak.x + w * 0.1, at.y - h * 0.3)
		var snow: Array = [peak + Vector2(0.0, 0.18)]
		for i in range(4, -1, -1):
			snow.append((left[i] as Vector2) + Vector2(0.22, 0.16))
		var from := bl.lerp(peak, 0.1) + Vector2(0.5, 0.0)
		for i in range(1, 8):
			var q := from.lerp(mid, i / 8.0)
			snow.append(q + Vector2(0.0, (-h * 0.13) if i % 2 == 1 else h * 0.02))
		snow.append(mid)
		snow.append(peak.lerp(mid, 0.45) + Vector2(_j(0.15), 0.0))
		snow.append(peak + Vector2(w * 0.04, h * 0.12))
		_cut(snow, PAPER, 0.04)
		# Black running down into the snow from the ridges.
		for i in 3:
			var at2 := peak.lerp(mid, _rng.randf_range(0.2, 0.7))
			_sliver(at2, at2 + Vector2(-w * _rng.randf_range(0.2, 0.35), h * _rng.randf_range(0.15, 0.3)), h * 0.06, INK)
		_sliver((left[2] as Vector2) + Vector2(0.1, 0.1), (left[2] as Vector2) + Vector2(w * 0.3, h * 0.12), h * 0.05, INK)


func _tuft(c: Vector2) -> void:
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.32
		_sliver(c + Vector2((k - 2) * 0.12, 0.05), c + Vector2(cos(a), sin(a)) * _rng.randf_range(0.6, 1.0), 0.14, INK)


# ---------------------------------------------------------------- buildings
## A house in three-quarter view standing on `base`, the middle of its gable end's
## foot. The gable end faces the camera, lit: paper-white, edged black, its door and
## windows black. The long side runs back toward `side` (-1 west, 1 east) in shade,
## its windows cut pale, or lit with them black. The roof is black over both, the
## light caught on it in slivers. `o` may set: lit (the long side lit), arched (its
## windows tall), door (width, 0 for none), door_h, door_at (off the middle),
## wins (front windows' offsets), chimney.
func _house3(base: Vector2, w: float, h: float, roof: float, depth: float, side: float, o := {}) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * depth * 0.6, -depth * 0.42)
	var corner := Vector2(base.x + side * hw, base.y)
	var eave := Vector2(corner.x, top)
	var apex := Vector2(base.x, top - roof)
	var lit: bool = o.get("lit", false)
	# The long side and its windows.
	var wall := [corner, eave, eave + back, corner + back]
	if lit:
		_poly(_rough(wall, 0.03), ROAD, INK, 0.16)
	else:
		_cut(wall, INK, 0.03)
	var along := back.normalized()
	var n := maxi(1, int(depth / 1.8))
	var win := INK if lit else PAPER
	for i in n:
		var p := corner + back * ((i + 0.55) / (n + 0.1)) + Vector2(0.0, -h * 0.22)
		if o.get("arched", false):
			var tall := h * 0.5
			_poly([p, p + along * 0.55, p + along * 0.55 + Vector2(0.0, -tall), p + along * 0.27 + Vector2(0.0, -tall - 0.4), p + Vector2(0.0, -tall)], win)
		else:
			_poly([p + Vector2(0.0, -h * 0.12), p + along * 0.42 + Vector2(0.0, -h * 0.12), p + along * 0.42 + Vector2(0.0, -h * 0.12 - 0.5), p + Vector2(0.0, -h * 0.12 - 0.5)], win)
	# The roof over the long side, overhanging, and the light caught along it.
	var e2 := eave + Vector2(side * 0.35, 0.22)
	var a2 := apex + Vector2(0.0, -0.12)
	_cut([a2, e2, e2 + back, a2 + back], INK, 0.05)
	var slope := e2 - a2
	var ns := clampi(int(depth / 0.8), 2, 4)
	for i in ns:
		var r0 := a2.lerp(a2 + back, (i + 0.3 + _rng.randf() * 0.4) / ns) + slope * 0.12
		_sliver(r0, r0 + slope * _rng.randf_range(0.3, 0.6), _rng.randf_range(0.1, 0.17))
	if o.get("chimney", false):
		var ch := a2 + back * 0.68 + slope * 0.22
		_cut(_box(ch.x - 0.24, ch.y - 0.95, ch.x + 0.24, ch.y + 0.3), INK, 0.02)
	# The gable end, its eaves black and heavy.
	var x0 := base.x - hw
	var x1 := base.x + hw
	_poly(_rough([Vector2(x0, base.y), Vector2(x0, top), apex, Vector2(x1, top), Vector2(x1, base.y)], 0.03), ROAD, INK, 0.2)
	_line([Vector2(x0 - 0.34, top + 0.3), apex + Vector2(0.0, -0.1), Vector2(x1 + 0.34, top + 0.3)], INK, 0.38, "butt")
	# Its door and windows.
	var dw: float = o.get("door", 0.66)
	var dx := base.x + float(o.get("door_at", 0.0))
	if dw > 0.0:
		_poly(_arch(dx, base.y, dw, float(o.get("door_h", minf(h * 0.62, 1.45)))), INK)
	var wins: Array = o.get("wins", [-hw * 0.6, hw * 0.6] if w > 2.7 else [])
	for wx: float in wins:
		var cx := base.x + wx
		_cut(_box(cx - 0.22, top + h * 0.2, cx + 0.22, top + h * 0.2 + 0.52), INK, 0.02)
	if roof > 1.3:
		var g := apex + Vector2(0.0, roof * 0.6)
		_cut(_box(g.x - 0.16, g.y - 0.2, g.x + 0.16, g.y + 0.22), INK, 0.02)
	# Its foot in the ground.
	_brush(_rough([corner + back + Vector2(0.0, 0.08), corner + Vector2(0.0, 0.12), Vector2(base.x - side * (hw + 0.5), base.y + 0.12)], 0.02, 0.4, false), 0.3)


## Merlons along `y` from x0 to x1, `h` high, black.
func _merlons(x0: float, x1: float, y: float, h: float, w := 0.42) -> void:
	var x := x0
	while x < x1 - 0.1:
		_cut(_box(x, y - h, minf(x + w, x1), y + 0.06), INK, 0.02)
		x += w * 2.0


## A square tower in three-quarter view on `base`: its front lit and edged black,
## its side in shade running back toward `side`, and its head: "crenels", "roof"
## (a pyramid `cap` high) or "spire" (`cap` high, pinnacles at its corners).
func _tower3(base: Vector2, w: float, h: float, side: float, head := "crenels", cap := 0.0) -> void:
	var hw := w * 0.5
	var top := base.y - h
	var back := Vector2(side * w * 0.42, -w * 0.3)
	var corner := Vector2(base.x + side * hw, base.y)
	var x0 := base.x - hw
	var x1 := base.x + hw
	_cut([corner, corner + Vector2(0.0, -h), corner + Vector2(0.0, -h) + back, corner + back], INK, 0.03)
	_poly(_rough(_box(x0, top, x1, base.y), 0.03), ROAD, INK, 0.18)
	# Its slits and windows.
	var pair := w > 2.2
	for row: float in [0.3, 0.62]:
		if h * (1.0 - row) < 1.2:
			continue
		if pair:
			for s: float in [-0.25, 0.25]:
				_poly(_arch(base.x + s * w, top + h * row + 1.0, 0.38, 1.0), INK)
		else:
			_poly(_arch(base.x, top + h * row + 0.9, 0.32, 0.9), INK)
	match head:
		"crenels":
			_merlons(x0 - 0.1, x1 + 0.1, top, 0.55)
			var c2 := corner + Vector2(0.0, -h)
			for i in 2:
				var p := c2 + back * (0.3 + 0.45 * i)
				_cut([p, p + back * 0.22, p + back * 0.22 + Vector2(0.0, -0.55), p + Vector2(0.0, -0.55)], INK, 0.01)
		"roof", "spire":
			var tip := Vector2(base.x + back.x * 0.5, top - cap + back.y * 0.5)
			_cut([Vector2(x0 - 0.22, top + 0.12), tip, Vector2(x1 + 0.22, top + 0.12)], INK, 0.03)
			_cut([Vector2(corner.x + side * 0.22, top + 0.12), tip, corner + Vector2(0.0, -h) + back + Vector2(side * 0.1, 0.0)], INK, 0.03)
			_sliver(tip + (Vector2(x0, top) - tip) * 0.12, Vector2(x0 + w * 0.25, top - 0.1), 0.14)
			if head == "spire":
				for x: float in [x0, x1]:
					_poly([Vector2(x - 0.17, top + 0.1), Vector2(x, top - 1.0), Vector2(x + 0.17, top + 0.1)], INK)
				_line([tip, tip + Vector2(0.0, -0.7)], INK, 0.12)


## A stretch of town wall from `p` to `q` on the ground, `h` high: its face black,
## the walk along its top lit, merlons on its lip, a few stones caught in the light.
func _wall3(p: Vector2, q: Vector2, h: float) -> void:
	var up := Vector2(0.0, -h)
	var walk := Vector2(0.0, -0.5)
	_cut([p, q, q + up, p + up], INK, 0.04)
	_poly(_rough([p + up, q + up, q + up + walk, p + up + walk], 0.02), ROAD, INK, 0.14)
	var n := int(p.distance_to(q) / 0.8)
	for i in n:
		var a := p.lerp(q, (i + 0.15) / n) + up + walk
		var b := p.lerp(q, (i + 0.6) / n) + up + walk
		_cut([a + Vector2(0.0, 0.08), b + Vector2(0.0, 0.08), b + Vector2(0.0, -0.5), a + Vector2(0.0, -0.5)], INK, 0.01)
	for i in int(n * 0.6):
		var t := _rng.randf_range(0.1, 0.9)
		var at := p.lerp(q, t) + up * _rng.randf_range(0.25, 0.8)
		_sliver(at, at + (q - p).normalized() * _rng.randf_range(0.5, 1.1), 0.1)


## A market stall: its canopy pale and edged black, seen from above it, on black
## posts over its counter.
func _stall(base: Vector2, w := 2.2) -> void:
	var d := Vector2(0.8, -0.6)
	var hgt := 1.5
	var x0 := base.x - w * 0.5
	var x1 := base.x + w * 0.5
	for x: float in [x0 + 0.1, x1 - 0.1]:
		_line([Vector2(x, base.y) + d, Vector2(x, base.y - hgt) + d], INK, 0.13)
		_line([Vector2(x, base.y), Vector2(x, base.y - hgt)], INK, 0.18)
	_cut(_box(x0 + 0.1, base.y - 0.85, x1 - 0.1, base.y - 0.55), INK, 0.02)
	var t := base.y - hgt
	_poly(_rough([Vector2(x0 - 0.25, t), Vector2(x1 + 0.25, t), Vector2(x1 + 0.25, t) + d + Vector2(0.0, -0.35), Vector2(x0 - 0.25, t) + d + Vector2(0.0, -0.35)], 0.02), ROAD, INK, 0.2)
	_cut(_box(x0 - 0.25, t, x1 + 0.25, t + 0.32), INK, 0.02)


func _cypress(base: Vector2, h: float) -> void:
	var w := h * 0.17
	_cut([base + Vector2(-w * 0.7, 0.15), base + Vector2(-w, -h * 0.32), base + Vector2(-w * 0.75, -h * 0.68), base + Vector2(0.0, -h),
			base + Vector2(w * 0.7, -h * 0.7), base + Vector2(w, -h * 0.34), base + Vector2(w * 0.7, 0.15)], INK, 0.07)


func _bare_tree(base: Vector2, h: float) -> void:
	_cut([base + Vector2(-0.5, 0.15), base + Vector2(-0.22, -h * 0.42), base + Vector2(0.22, -h * 0.42), base + Vector2(0.5, 0.15)], INK, 0.04)
	_branch(base + Vector2(0.0, -h * 0.4), -PI * 0.5 - 0.45, h * 0.36, 0.42, 3)
	_branch(base + Vector2(0.0, -h * 0.4), -PI * 0.5 + 0.1, h * 0.4, 0.4, 3)
	_branch(base + Vector2(0.0, -h * 0.36), -PI * 0.5 + 0.7, h * 0.3, 0.32, 2)


## A branch from `from` at angle `a`, `l` long and `w` thick, forking `depth` times.
func _branch(from: Vector2, a: float, l: float, w: float, depth: int) -> void:
	var dir := Vector2(cos(a), sin(a))
	var to := from + dir * l
	var bend := dir.orthogonal() * _j(l * 0.12)
	_brush([from, from.lerp(to, 0.35) + bend, from.lerp(to, 0.7) + bend * 0.5, to], w, INK, true)
	if depth <= 0:
		return
	for k in (3 if depth > 1 else 2):
		var at := from.lerp(to, _rng.randf_range(0.55, 0.9))
		_branch(at, a + _rng.randf_range(-0.85, 0.85), l * _rng.randf_range(0.5, 0.7), w * 0.6, depth - 1)


func _stook(base: Vector2, h: float) -> void:
	var w := h * 0.62
	_cut([base + Vector2(-w, 0.12), base + Vector2(-w * 0.72, -h * 0.45), base + Vector2(-w * 0.2, -h * 0.95), base + Vector2(0.1, -h),
			base + Vector2(w * 0.4, -h * 0.72), base + Vector2(w * 0.85, -h * 0.28), base + Vector2(w, 0.12)], INK, 0.06)
	for i in 5:
		var x := lerpf(-w * 0.7, w * 0.05, i / 4.0)
		_sliver(base + Vector2(x * 0.3 - 0.1, -h * 0.82), base + Vector2(x, -0.25), _rng.randf_range(0.1, 0.16))


func _fence(path: Array) -> void:
	var pts := _smooth(path, 0.85, 0.04)
	for p: Vector2 in pts:
		_line([p + Vector2(0.0, 0.1), p + Vector2(0.0, -1.0)], INK, 0.2)
	for y: float in [-0.35, -0.78]:
		var rail: Array = []
		for p: Vector2 in pts:
			rail.append(p + Vector2(0.0, y))
		_line(rail, INK, 0.13)


# ---------------------------------------------------------------- the landmarks
## The Countryside: a farmstead, a bare tree over it, a stook and the fenced yard.
func _farmstead(b: Vector2) -> void:
	_bare_tree(b + Vector2(-5.8, -3.2), 6.4)
	_house3(b + Vector2(-0.4, -1.4), 3.8, 2.4, 2.0, 3.2, -1.0, {"chimney": true})
	_house3(b + Vector2(-4.6, 0.3), 3.0, 1.7, 1.4, 2.6, -1.0, {"door_at": 0.55, "wins": [-0.7]})
	_stook(b + Vector2(3.6, 0.2), 2.4)
	_fence([b + Vector2(-8.2, -2.8), b + Vector2(-8.6, -1.2), b + Vector2(-7.6, 0.2), b + Vector2(-5.6, 0.75), b + Vector2(-3.2, 0.85)])


## The Harbour: a village on the quay, its tower behind, its houses, the hall whose
## great doors are bitten, the stalls before them and a boat at the jetty.
func _harbour(b: Vector2) -> void:
	_tower3(b + Vector2(-3.4, -3.8), 1.8, 5.4, 1.0, "roof", 2.2)
	_house3(b + Vector2(-6.8, -1.8), 3.0, 2.0, 1.8, 3.0, -1.0, {"chimney": true})
	_house3(b + Vector2(-0.4, -3.6), 2.8, 2.0, 1.7, 2.6, 1.0)
	_house3(b + Vector2(-4.4, 0.5), 2.6, 1.8, 1.4, 2.2, -1.0, {"wins": [0.7]})
	_house3(b + Vector2(0.8, 0.0), 3.6, 2.6, 2.0, 3.0, 1.0, {"door": 1.5, "door_h": 2.0, "wins": []})
	_stall(b + Vector2(-8.0, 1.0))
	_stall(b + Vector2(-1.9, 1.4), 1.8)
	# The jetty out into the river and the boat at it.
	for i in 7:
		_line([b + Vector2(3.4 + i * 0.5, -0.1), b + Vector2(3.4 + i * 0.5, 0.7)], INK, 0.16)
	_line([b + Vector2(3.2, -0.1), b + Vector2(6.6, -0.1)], INK, 0.2)
	var hull := b + Vector2(6.8, -0.7)
	_cut([hull + Vector2(-2.0, -1.0), hull + Vector2(-1.3, -0.5), hull + Vector2(1.2, -0.5), hull + Vector2(2.1, -1.1),
			hull + Vector2(1.5, 0.25), hull + Vector2(-1.4, 0.3)], INK, 0.03)
	_sliver(hull + Vector2(-1.2, -0.3), hull + Vector2(1.3, -0.32), 0.12)
	_line([hull + Vector2(0.0, -0.5), hull + Vector2(0.0, -4.6)], INK, 0.18)
	_poly(_rough([hull + Vector2(0.15, -4.4), hull + Vector2(1.7, -1.0), hull + Vector2(0.15, -0.95)], 0.03), ROAD, INK, 0.16)
	_poly([hull + Vector2(0.0, -4.6), hull + Vector2(-0.9, -4.35), hull + Vector2(0.0, -4.15)], INK)


## The Plague Pits: the church with our cross bleeding on its front, its nave lit
## with tall black windows, the chapel house and annex, cypresses, graves.
func _church(b: Vector2) -> void:
	for t: Array in [[Vector2(-8.4, 0.4), 3.4], [Vector2(-7.4, -0.5), 5.2], [Vector2(-6.4, 0.2), 4.0], [Vector2(6.0, 0.3), 4.4], [Vector2(7.2, 0.7), 3.2]]:
		_cypress(b + (t[0] as Vector2), t[1])
	_house3(b, 4.4, 4.6, 3.0, 8.0, -1.0, {"lit": true, "arched": true, "door": 1.3, "door_h": 2.5, "wins": []})
	# The cross over the gable.
	var apex := b + Vector2(0.0, -7.6)
	_cut(_box(apex.x - 0.13, apex.y - 1.7, apex.x + 0.13, apex.y), INK, 0.01)
	_cut(_box(apex.x - 0.55, apex.y - 1.3, apex.x + 0.55, apex.y - 1.05), INK, 0.01)
	# Ours on its front, running.
	var c := b + Vector2(0.0, -4.6)
	_cut(_box(c.x - 0.18, c.y - 1.2, c.x + 0.18, c.y + 1.4), RED, 0.03)
	_cut(_box(c.x - 0.75, c.y - 0.6, c.x + 0.75, c.y - 0.3), RED, 0.03)
	for d: Array in [[Vector2(-0.6, -0.3), 0.5], [Vector2(-0.35, -0.3), 0.8], [Vector2(0.5, -0.3), 0.6], [Vector2(-0.08, 1.4), 0.6], [Vector2(0.1, 1.4), 0.35]]:
		var at := c + (d[0] as Vector2)
		_sliver(at + Vector2(0.0, -0.05), at + Vector2(_j(0.03), float(d[1])), 0.12, RED)
	# The annex east, dark, and the chapel house before the nave to the west.
	_house3(b + Vector2(3.8, 0.2), 2.2, 2.4, 1.1, 1.8, 1.0, {"door": 0.0, "wins": [0.0]})
	_house3(b + Vector2(-4.4, 0.9), 2.8, 2.0, 1.5, 2.4, -1.0)
	# Graves before it.
	for i in 6:
		var g := b + Vector2(2.6 + i * 0.95 + _j(0.15), 1.6 + (i % 2) * 0.5 + _j(0.15))
		if i % 2 == 0:
			_cut(_box(g.x - 0.08, g.y - 1.0, g.x + 0.08, g.y + 0.05), INK, 0.01)
			_cut(_box(g.x - 0.32, g.y - 0.75, g.x + 0.32, g.y - 0.6), INK, 0.01)
		else:
			_cut([Vector2(g.x - 0.32, g.y + 0.05), Vector2(g.x - 0.32, g.y - 0.5), Vector2(g.x, g.y - 0.78), Vector2(g.x + 0.32, g.y - 0.5), Vector2(g.x + 0.32, g.y + 0.05)], INK, 0.02)


## The Town: a walled city, the keep on its hill, roofs crowded behind the wall, a
## spire, and the gate in the wall (the door).
func _city(b: Vector2) -> void:
	# The keep: a black mass crenellated, its high tower lit.
	var k := b + Vector2(-1.2, -4.4)
	_cut(_box(k.x - 4.8, k.y - 5.4, k.x + 3.8, k.y + 0.6), INK, 0.05)
	_merlons(k.x - 4.8, k.x + 3.8, k.y - 5.4, 0.6)
	for i in 7:
		var at := k + Vector2(_rng.randf_range(-4.4, -0.6), _rng.randf_range(-4.8, -0.2))
		_sliver(at, at + Vector2(_rng.randf_range(0.6, 1.4), _j(0.08)), 0.12)
	_tower3(k + Vector2(1.0, -2.4), 3.2, 6.4, -1.0, "crenels")
	_tower3(b + Vector2(-8.6, -2.2), 1.6, 5.6, -1.0, "roof", 2.4)
	_tower3(b + Vector2(6.8, -2.8), 1.8, 7.8, -1.0, "spire", 6.0)
	# Roofs crowded behind the wall.
	_house3(b + Vector2(-1.8, -3.0), 2.8, 2.2, 1.8, 2.4, -1.0)
	_house3(b + Vector2(3.4, -2.6), 3.0, 2.4, 1.9, 3.0, 1.0, {"chimney": true})
	_house3(b + Vector2(-5.4, -1.6), 3.0, 2.0, 1.7, 2.6, -1.0, {"chimney": true})
	_house3(b + Vector2(0.8, -1.4), 2.8, 2.2, 1.7, 2.4, 1.0)
	_house3(b + Vector2(5.4, -0.9), 2.2, 2.0, 1.4, 2.0, 1.0)
	# The wall, curving round to its gate, and its towers.
	var l := b + Vector2(-10.8, -1.6)
	var p1 := b + Vector2(-5.8, -0.4)
	var gl := b + Vector2(-1.8, 0.1)
	var gr := b + Vector2(1.8, 0.1)
	var p2 := b + Vector2(6.0, -0.5)
	var r := b + Vector2(10.4, -1.9)
	for seg: Array in [[l, p1], [p1, gl], [gr, p2], [p2, r]]:
		_wall3(seg[0], seg[1], 3.0)
	_tower3(l, 2.0, 4.6, -1.0, "crenels")
	_tower3(p2, 1.5, 3.9, 1.0, "crenels")
	_tower3(r, 2.0, 4.8, 1.0, "crenels")
	# The gate: its tower lit, its arch black.
	_tower3(b + Vector2(0.0, 0.15), 3.6, 5.4, 1.0, "crenels")
	_poly(_rough(_arch(b.x, b.y + 0.15, 1.9, 2.9), 0.02), INK)
	_brush(_rough([l + Vector2(-1.4, 0.2), p1 + Vector2(0.0, 0.3), b + Vector2(0.0, 0.45), p2 + Vector2(0.0, 0.3), r + Vector2(1.4, 0.2)], 0.06, 0.5, false), 0.55)


## The Abbey: ruins, a tower broken off with a window open high in it, walls
## standing with their arches open, the stones about them.
func _ruins(b: Vector2) -> void:
	# The west wall, its face lit, an arch black in it.
	_cut([b + Vector2(-5.0, 0.15), b + Vector2(-5.0, -2.6), b + Vector2(-4.6, -3.1), b + Vector2(-4.1, -2.6), b + Vector2(-3.4, -3.7),
			b + Vector2(-2.7, -3.5), b + Vector2(-2.3, -2.3), b + Vector2(-1.5, -2.7), b + Vector2(-1.3, 0.15)], INK, 0.05)
	_poly(_rough([b + Vector2(-4.6, 0.0), b + Vector2(-4.6, -2.5), b + Vector2(-4.1, -2.2), b + Vector2(-3.4, -3.2), b + Vector2(-2.9, -3.0), b + Vector2(-2.7, 0.0)], 0.04), ROAD, INK, 0.14)
	_poly(_arch(b.x - 3.65, b.y, 0.9, 1.8), INK)
	# The tower, broken off, its west face lit, the window open high in it.
	_cut([b + Vector2(-1.0, 0.15), b + Vector2(-1.0, -6.3), b + Vector2(-0.6, -6.7), b + Vector2(-0.2, -6.2), b + Vector2(0.3, -6.9),
			b + Vector2(0.8, -6.4), b + Vector2(1.3, -6.8), b + Vector2(1.4, -3.4), b + Vector2(1.6, 0.15)], INK, 0.05)
	_poly(_rough([b + Vector2(-1.0, 0.0), b + Vector2(-1.0, -6.0), b + Vector2(-0.6, -6.3), b + Vector2(-0.35, 0.0)], 0.03), ROAD, INK, 0.12)
	_poly(_arch(b.x + 0.45, b.y - 4.2, 0.7, 1.4), PAPER)
	_poly(_arch(b.x + 0.45, b.y, 0.8, 1.7), PAPER)
	for i in 4:
		var at := b + Vector2(_rng.randf_range(0.0, 1.0), _rng.randf_range(-3.0, -1.8))
		_sliver(at, at + Vector2(_rng.randf_range(0.3, 0.6), _j(0.05)), 0.1)
	# The east arcade, broken.
	_cut([b + Vector2(2.0, 0.15), b + Vector2(2.0, -3.3), b + Vector2(2.6, -3.9), b + Vector2(3.3, -3.2), b + Vector2(3.7, -3.5),
			b + Vector2(4.3, -2.3), b + Vector2(4.9, -1.7), b + Vector2(5.1, 0.15)], INK, 0.05)
	_poly(_arch(b.x + 3.2, b.y, 1.0, 2.2), PAPER)
	# Stubs and stones.
	_cut([b + Vector2(-6.4, 0.2), b + Vector2(-6.3, -0.9), b + Vector2(-5.8, -1.2), b + Vector2(-5.5, 0.2)], INK, 0.03)
	_cut([b + Vector2(5.6, 0.3), b + Vector2(5.7, -1.0), b + Vector2(6.3, -0.7), b + Vector2(6.5, 0.3)], INK, 0.03)
	for i in 11:
		_blob(b + Vector2(_rng.randf_range(-5.6, 6.0), _rng.randf_range(0.3, 1.2)), _rng.randf_range(0.18, 0.42))


## The Nest: a bank with the burrow's black mouth in it, its lip cut in paper,
## grass along its top, roots over the mouth and the bones thrown out.
func _burrow(b: Vector2) -> void:
	var bank: Array = []
	for i in 21:
		var t := float(i) / 20.0
		bank.append(Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 + _j(0.12)))
	_poly(bank, INK)
	for i in 9:
		var t := _rng.randf_range(0.08, 0.92)
		var at := Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 + 0.1)
		for k in 3:
			_sliver(at + Vector2(k * 0.15, 0.0), at + Vector2(k * 0.15 + _j(0.3), -_rng.randf_range(0.5, 0.9)), 0.13, INK)
	for i in 6:
		var t := _rng.randf_range(0.1, 0.9)
		var at := Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 * _rng.randf_range(0.4, 0.85))
		_sliver(at, at + Vector2(_rng.randf_range(0.6, 1.4), _j(0.1)), 0.12)
	# The mouth: its lip in paper, the black in it deeper.
	var lip: Array = []
	var hole: Array = []
	for i in 17:
		var a := PI + PI * i / 16.0
		lip.append(Vector2(b.x + cos(a) * 1.7, b.y + 0.05 + sin(a) * 1.6))
		hole.append(Vector2(b.x + cos(a) * 1.3, b.y + 0.05 + sin(a) * 1.25))
	_cut(lip, PAPER, 0.06)
	_cut(hole, INK, 0.05)
	for i in 4:
		var x := b.x + _rng.randf_range(-1.0, 1.0)
		_sliver(Vector2(x, b.y - 1.5), Vector2(x + _j(0.3), b.y - 0.7), 0.1)
	# Bones in the spoil before it.
	for i in 3:
		var c := b + Vector2(_rng.randf_range(-2.4, 2.4), _rng.randf_range(0.6, 1.3))
		var a := _rng.randf_range(-0.5, 0.5)
		var half := Vector2(cos(a), sin(a)) * 0.4
		_line([c - half, c + half], INK, 0.16)
		for end: Vector2 in [c - half, c + half]:
			_blob(end, 0.14)


## The Starstone: our red stone standing in a ring of black stones, one fallen.
func _ring(b: Vector2) -> void:
	var c := b + Vector2(0.0, -1.2)
	var stones: Array = []
	for i in 7:
		var a := PI * 0.5 + TAU * i / 7.0 + 0.2
		stones.append(c + Vector2(cos(a) * 4.4, sin(a) * 1.7))
	stones.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.y < q.y)
	var red_done := false
	for i in stones.size():
		var s: Vector2 = stones[i]
		if not red_done and s.y > c.y:
			_red_stone(c)
			red_done = true
		if i == stones.size() - 1:
			# The fallen one, lying in front, its top caught in the light.
			_cut([s + Vector2(-1.1, 0.15), s + Vector2(-1.0, -0.45), s + Vector2(0.95, -0.55), s + Vector2(1.1, 0.15)], INK, 0.03)
			_sliver(s + Vector2(-0.8, -0.32), s + Vector2(0.8, -0.42), 0.14)
			continue
		var h := _rng.randf_range(1.7, 2.4)
		var lean := _j(0.2)
		_cut([s + Vector2(-0.45, 0.1), s + Vector2(-0.42 + lean, -h * 0.82), s + Vector2(-0.1 + lean, -h), s + Vector2(0.4 + lean, -h * 0.8), s + Vector2(0.45, 0.1)], INK, 0.04)
		_sliver(s + Vector2(-0.25 + lean, -h * 0.85), s + Vector2(-0.3, -0.15), 0.12)
		_brush([s + Vector2(-0.7, 0.15), s + Vector2(0.0, 0.2), s + Vector2(0.8, 0.15)], 0.22)
	if not red_done:
		_red_stone(c)


## The red stone standing on `c`, its shape in metres a quarter larger than drawn.
func _red_stone(c: Vector2) -> void:
	_brush(_rough([c + Vector2(-1.6, 0.25) * 1.25, c + Vector2(1.7, 0.25) * 1.25], 0.05, 0.4, false), 0.4)
	_poly(_rough([c + Vector2(-1.05, 0.2) * 1.25, c + Vector2(-1.2, -0.9) * 1.25, c + Vector2(-0.65, -2.3) * 1.25, c + Vector2(0.05, -2.8) * 1.25, c + Vector2(0.8, -2.1) * 1.25,
			c + Vector2(1.15, -0.7) * 1.25, c + Vector2(1.0, 0.2) * 1.25], 0.03), RED, INK, 0.24)
	# Its shade east, black, and the light cut down its west edge.
	_cut([c + Vector2(0.15, -2.6) * 1.25, c + Vector2(0.8, -2.1) * 1.25, c + Vector2(1.15, -0.7) * 1.25, c + Vector2(1.0, 0.2) * 1.25, c + Vector2(0.35, 0.2) * 1.25, c + Vector2(0.5, -1.2) * 1.25], INK, 0.03)
	_sliver(c + Vector2(-0.6, -2.1) * 1.25, c + Vector2(-0.95, -0.4) * 1.25, 0.14)
	_sliver(c + Vector2(-0.2, -2.4) * 1.25, c + Vector2(-0.35, -1.5) * 1.25, 0.08)


# ---------------------------------------------------------------- the gnawing
## Bites torn out of `id`'s door at drawing `stage` (1..STAGES; 0 draws nothing),
## as SVG over GNAW_BOX (metres round the door's foot).
const STAGES := 4
const GNAW_BOX := Rect2(-1.6, -3.0, 3.2, 3.4)


static func gnaw_svg(id: String, stage: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["gnaw", id])
	var parts := PackedStringArray()
	var w := GNAW_BOX.size.x * 10.0
	var h := GNAW_BOX.size.y * 10.0
	var foot := -GNAW_BOX.position.y * 10.0
	var mid := w * 0.5
	var g := float(stage) / STAGES
	# The torn hole: paper showing through, its rim ragged, growing up from the foot.
	if stage > 0:
		var reach := 6.0 + 22.0 * g
		var pts := PackedStringArray()
		var n := 18
		for i in n + 1:
			var a := PI + PI * i / n
			var r := reach * rng.randf_range(0.7, 1.05)
			var p := Vector2(mid + cos(a) * r * 0.9, foot + sin(a) * r)
			pts.append("%s%.1f %.1f" % ["M" if i == 0 else "L", p.x, p.y])
		parts.append('<path d="%sZ" fill="%s" stroke="%s" stroke-width="2.6" stroke-linejoin="miter"/>' % [" ".join(pts), PAPER, INK])
		# Tooth marks round it: black notches.
		for k in int(4 + 6 * g):
			var a := PI + rng.randf_range(0.1, PI - 0.1)
			var p := Vector2(mid + cos(a) * reach * 1.02 * 0.9, foot + sin(a) * reach * 1.02)
			var out := Vector2(cos(a), sin(a))
			parts.append('<path d="M%.1f %.1f L%.1f %.1f L%.1f %.1f Z" fill="%s"/>' % [p.x - out.y * 1.2, p.y + out.x * 1.2, p.x + out.x * 3.0, p.y + out.y * 3.0, p.x + out.y * 1.2, p.y - out.x * 1.2, INK])
		# Splinters thrown out on the paper.
		for k in int(3 + 5 * g):
			var p := Vector2(rng.randf_range(2.0, w - 2.0), rng.randf_range(foot - reach * 1.3, foot + 3.0))
			var a := rng.randf_range(0.0, TAU)
			parts.append('<path d="M%.1f %.1f L%.1f %.1f" stroke="%s" stroke-width="1.4" stroke-linecap="round"/>' % [p.x, p.y, p.x + cos(a) * 2.6, p.y + sin(a) * 2.6, INK])
	return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d">%s</svg>' % [int(w), int(h), int(GNAW_BOX.size.x * PX * 1.5), int(GNAW_BOX.size.y * PX * 1.5), "".join(parts)]
