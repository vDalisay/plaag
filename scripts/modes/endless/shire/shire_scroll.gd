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


func _rect(x0: float, z0: float, x1: float, z1: float, fill: String) -> void:
	_poly([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)], fill)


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


# ---------------------------------------------------------------- land
## A patch of ploughland: furrows across it, the field's edge black on its foot.
func _field(c: Vector2, size: Vector2, lean: float) -> void:
	var n := int(size.y / 0.55)
	for k in n:
		var z := c.y - size.y * 0.5 + k * 0.55 + _j(0.05)
		var x0 := c.x - size.x * 0.5 + _rng.randf_range(0.0, 1.0) + (z - c.y) * lean
		var x1 := c.x + size.x * 0.5 - _rng.randf_range(0.0, 1.0) + (z - c.y) * lean
		_line([Vector2(x0, z), Vector2(x1, z + _j(0.08))], INK, 0.13 + _rng.randf_range(0.0, 0.05))
	var foot := c.y + size.y * 0.5 + 0.3
	var edge: Array = []
	var x := c.x - size.x * 0.55
	while x < c.x + size.x * 0.55:
		edge.append(Vector2(x + (foot - c.y) * lean, foot + _j(0.12)))
		x += 0.6
	_line(edge, INK, 0.3)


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


func _bridge(c: Vector2) -> void:
	_rect(c.x - 2.2, c.y - 0.95, c.x + 2.2, c.y + 0.95, ROAD)
	_line([Vector2(c.x - 2.2, c.y - 0.95), Vector2(c.x + 2.2, c.y - 0.95)], INK, 0.3)
	# Its parapet arching over the water, and the posts at its ends.
	var arch: Array = []
	for i in 9:
		var t := float(i) / 8.0
		arch.append(Vector2(lerpf(c.x - 2.2, c.x + 2.2, t), c.y + 0.95 - sin(t * PI) * 0.6))
	_line(arch, INK, 0.34)
	for x: float in [c.x - 2.3, c.x + 2.3]:
		_rect(x - 0.3, c.y - 1.5, x + 0.3, c.y + 1.1, INK)
		_rect(x - 0.12, c.y - 1.3, x + 0.12, c.y - 0.9, ROAD)


func _pine(base: Vector2, h: float) -> void:
	var w := h * 0.42
	var tiers := 3
	var pts: Array = [Vector2(base.x - 0.12, base.y), Vector2(base.x - 0.12, base.y - h * 0.12)]
	for t in tiers:
		var y0 := base.y - h * (0.12 + 0.88 * t / tiers)
		var ww := w * (1.0 - 0.22 * t)
		pts.append(Vector2(base.x - ww + _j(0.08), y0))
		pts.append(Vector2(base.x - ww * 0.35, y0 - h * 0.18))
	pts.append(Vector2(base.x + _j(0.05), base.y - h))
	for t in range(tiers - 1, -1, -1):
		var y0 := base.y - h * (0.12 + 0.88 * t / tiers)
		var ww := w * (1.0 - 0.22 * t)
		pts.append(Vector2(base.x + ww * 0.35, y0 - h * 0.18))
		pts.append(Vector2(base.x + ww + _j(0.08), y0))
	pts.append(Vector2(base.x + 0.12, base.y - h * 0.12))
	pts.append(Vector2(base.x + 0.12, base.y))
	_poly(pts, INK)


func _pines(c: Vector2, n: int, spread: float) -> void:
	var trees: Array = []
	for k in n:
		trees.append(Vector2(c.x + _rng.randf_range(-spread, spread), c.y + _rng.randf_range(-spread * 0.35, spread * 0.35)))
	trees.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for t: Vector2 in trees:
		_pine(t, _rng.randf_range(2.6, 4.6))
	# The ground under them, black, ragged.
	var g: Array = []
	var x := c.x - spread - 1.0
	while x < c.x + spread + 1.0:
		g.append(Vector2(x, c.y + spread * 0.35 + _j(0.25)))
		x += 0.7
	_line(g, INK, 0.35)


func _mountains(c: Vector2, size: float) -> void:
	for k in 3:
		var at := c + Vector2((k - 1) * size * 0.75 + _j(1.0), (1 if k == 1 else 0) * 0.8)
		var h := size * _rng.randf_range(0.55, 0.85) * (1.2 if k == 1 else 1.0)
		var w := size * 0.6
		var peak := at + Vector2(_j(0.6), -h)
		_poly([at + Vector2(-w, 0), peak, at + Vector2(w, 0)], INK)
		# Snow and the light down its slopes, cut in paper.
		_poly([peak, peak + Vector2(-w * 0.22, h * 0.3), peak + Vector2(-w * 0.05, h * 0.22), peak + Vector2(w * 0.08, h * 0.34), peak + Vector2(w * 0.16, h * 0.2)], PAPER)
		for i in 4:
			var t := 0.35 + i * 0.14
			_line([peak + Vector2(-w * t * 0.5, h * t), peak + Vector2(-w * t * 0.5 - w * 0.12, h * (t + 0.12))], PAPER, 0.16)


func _tuft(c: Vector2) -> void:
	for k in 5:
		var a := -PI * 0.5 + (k - 2) * 0.32
		_line([c + Vector2((k - 2) * 0.12, 0), c + Vector2(cos(a), sin(a)) * _rng.randf_range(0.5, 0.9)], INK, 0.12)


# ---------------------------------------------------------------- buildings
## A house standing on `base` (its middle at the foot): walls, a roof, windows and
## a door. `pale` walls are paper with black edges, else black with paper windows.
func _house(base: Vector2, w: float, h: float, roof: float, pale := false, chimney := true) -> void:
	var x0 := base.x - w * 0.5
	var x1 := base.x + w * 0.5
	var top := base.y - h
	if pale:
		_poly([Vector2(x0, base.y), Vector2(x0, top), Vector2(x1, top), Vector2(x1, base.y)], PAPER, INK, 0.28)
	else:
		_rect(x0, top, x1, base.y, INK)
	# The roof, overhanging, black, its tiles cut in paper.
	var ridge := top - roof
	_poly([Vector2(x0 - 0.35, top + 0.1), Vector2(x0 + w * 0.18, ridge), Vector2(x1 - w * 0.18, ridge), Vector2(x1 + 0.35, top + 0.1)], INK)
	for i in 3:
		var t := 0.3 + i * 0.22
		_line([Vector2(x0 + w * 0.1 + _j(0.1), lerpf(ridge, top, t)), Vector2(x1 - w * 0.1 + _j(0.1), lerpf(ridge, top, t) + _j(0.05))], PAPER, 0.1)
	if chimney and w > 2.6:
		_rect(x1 - w * 0.3, ridge - 0.6, x1 - w * 0.3 + 0.45, ridge + 0.4, INK)
	var win := INK if pale else PAPER
	var n := maxi(1, int(w / 1.3))
	for i in n:
		var cx := x0 + w * (i + 0.5) / n
		if absf(cx - base.x) < 0.5 and n > 1:
			continue
		_rect(cx - 0.22, top + h * 0.22, cx + 0.22, top + h * 0.22 + 0.5, win)
	_rect(base.x - 0.32, base.y - h * 0.5, base.x + 0.32, base.y, win)


func _tower(base: Vector2, w: float, h: float, crenels := true, spire := 0.0) -> void:
	_rect(base.x - w * 0.5, base.y - h, base.x + w * 0.5, base.y, INK)
	var top := base.y - h
	if crenels:
		var n := maxi(2, int(w / 0.7))
		for i in n:
			if i % 2 == 0:
				var a := base.x - w * 0.5 + w * i / n
				_rect(a, top - 0.55, a + w / n, top + 0.02, INK)
	if spire > 0.0:
		_poly([Vector2(base.x - w * 0.55, top + 0.05), Vector2(base.x, top - spire), Vector2(base.x + w * 0.55, top + 0.05)], INK)
		_line([Vector2(base.x + 0.05, top - spire * 0.85), Vector2(base.x + w * 0.2, top - 0.2)], PAPER, 0.08)
	# Arrow slits and a window.
	_rect(base.x - 0.12, top + h * 0.25, base.x + 0.12, top + h * 0.25 + 0.7, PAPER)
	_rect(base.x - 0.25, top + h * 0.55, base.x + 0.25, top + h * 0.55 + 0.55, PAPER)


## A town wall from x0 to x1 on `z`, `h` high, crenellated, its stones cut in paper.
func _wall(x0: float, x1: float, z: float, h: float) -> void:
	_rect(x0, z - h, x1, z, INK)
	var a := x0
	var k := 0
	while a < x1 - 0.3:
		if k % 2 == 0:
			_rect(a, z - h - 0.5, minf(a + 0.55, x1), z - h + 0.02, INK)
		a += 0.55
		k += 1
	for i in 9:
		var y := z - h * _rng.randf_range(0.15, 0.85)
		var xx := _rng.randf_range(x0 + 0.3, x1 - 1.0)
		_line([Vector2(xx, y), Vector2(xx + _rng.randf_range(0.4, 1.0), y)], PAPER, 0.08)


func _bare_tree(base: Vector2, h: float) -> void:
	_poly([base + Vector2(-0.3, 0), base + Vector2(-0.12, -h * 0.55), base + Vector2(0.12, -h * 0.55), base + Vector2(0.3, 0)], INK)
	for b in 6:
		var a := -PI * 0.5 + _rng.randf_range(-0.9, 0.9)
		var from := base + Vector2(_j(0.08), -h * _rng.randf_range(0.4, 0.6))
		var to := from + Vector2(cos(a), sin(a)) * h * _rng.randf_range(0.3, 0.5)
		_line([from, to], INK, 0.16)
		for t in 2:
			var a2 := a + _j(0.7)
			var f2 := from.lerp(to, _rng.randf_range(0.5, 0.9))
			_line([f2, f2 + Vector2(cos(a2), sin(a2)) * h * 0.18], INK, 0.08)


# ---------------------------------------------------------------- the landmarks
## The Countryside: a farmstead, a bare tree, a stook and the fenced yard.
func _farmstead(b: Vector2) -> void:
	_bare_tree(b + Vector2(-5.4, -0.6), 5.0)
	_house(b + Vector2(-0.4, -1.4), 4.2, 2.4, 1.9, true)
	_house(b + Vector2(-3.2, 0.0), 3.4, 1.7, 1.3, false, false)
	# The stook.
	_poly([b + Vector2(2.6, 0.0), b + Vector2(3.6, -2.0), b + Vector2(4.6, 0.0)], INK)
	for i in 3:
		_line([b + Vector2(3.1 + i * 0.3, -0.2), b + Vector2(3.4 + i * 0.15, -1.4)], PAPER, 0.08)
	# The fence round the yard, its gate on the road (the door).
	var posts: Array = []
	for i in 8:
		posts.append(b + Vector2(-6.2 + i * 0.9, 0.9 + i * 0.12))
	for p: Vector2 in posts:
		_line([p, p + Vector2(0, -0.9)], INK, 0.16)
	_line([posts[0] + Vector2(0, -0.3), posts[-1] + Vector2(0, -0.3)], INK, 0.12)
	_line([posts[0] + Vector2(0, -0.7), posts[-1] + Vector2(0, -0.7)], INK, 0.12)


## The Harbour: a quay town on the river, a warehouse with its doors, boats moored
## and a mast standing.
func _harbour(b: Vector2) -> void:
	_house(b + Vector2(-5.0, -1.0), 3.0, 2.0, 1.4, false)
	_house(b + Vector2(-2.6, -1.8), 2.6, 2.6, 1.5, true)
	# The warehouse: tall, black, its loft door and its big doors (the door).
	_rect(b.x - 1.0, b.y - 3.6, b.x + 2.6, b.y, INK)
	_poly([Vector2(b.x - 1.3, b.y - 3.5), Vector2(b.x + 0.8, b.y - 5.4), Vector2(b.x + 2.9, b.y - 3.5)], INK)
	_rect(b.x + 0.5, b.y - 3.2, b.x + 1.1, b.y - 2.5, PAPER)
	_rect(b.x - 0.3, b.y - 1.9, b.x + 1.9, b.y, PAPER)
	for i in 4:
		_line([Vector2(b.x - 0.3 + i * 0.55 + 0.27, b.y - 1.85), Vector2(b.x - 0.3 + i * 0.55 + 0.27, b.y)], INK, 0.1)
	# The jetty into the water and a boat with her mast.
	for i in 6:
		_line([b + Vector2(3.2 + i * 0.5, -0.4), b + Vector2(3.2 + i * 0.5, 0.5)], INK, 0.14)
	_line([b + Vector2(3.0, -0.4), b + Vector2(6.0, -0.4)], INK, 0.16)
	var hull := b + Vector2(5.6, -0.9)
	_poly([hull + Vector2(-1.8, -0.6), hull + Vector2(1.9, -0.7), hull + Vector2(1.2, 0.3), hull + Vector2(-1.2, 0.35)], INK)
	_line([hull + Vector2(0.0, -0.6), hull + Vector2(0.1, -6.0)], INK, 0.16)
	_line([hull + Vector2(-1.3, -4.9), hull + Vector2(1.5, -5.1)], INK, 0.14)
	_poly([hull + Vector2(-1.2, -4.85), hull + Vector2(1.4, -5.05), hull + Vector2(1.2, -4.6), hull + Vector2(-1.0, -4.5)], INK)
	_line([hull + Vector2(0.1, -6.0), hull + Vector2(-1.8, -0.6)], INK, 0.06)
	_line([hull + Vector2(0.1, -6.0), hull + Vector2(1.9, -0.7)], INK, 0.06)
	# Nets on poles.
	for x: float in [-7.2, -6.0]:
		_line([b + Vector2(x, 0.4), b + Vector2(x, -1.4)], INK, 0.12)
	for i in 4:
		_line([b + Vector2(-7.2, -1.3 + i * 0.4), b + Vector2(-6.0, -1.1 + i * 0.4)], INK, 0.06)


## The Plague Pits: the church with our red cross on its front, its graveyard and
## the pit's smoke.
func _church(b: Vector2) -> void:
	for t: Vector2 in [Vector2(-6.4, 0.3), Vector2(-5.6, -0.2), Vector2(6.2, 0.4), Vector2(7.0, 0.0)]:
		# Cypresses.
		var at := b + t
		_poly([at + Vector2(-0.45, 0), at + Vector2(-0.3, -2.4), at + Vector2(0.0, -3.6), at + Vector2(0.3, -2.4), at + Vector2(0.45, 0)], INK)
	_house(b + Vector2(-3.2, 0.0), 2.8, 1.8, 1.2, false, false)
	# The nave: pale, its long windows black.
	_poly([Vector2(b.x - 1.6, b.y), Vector2(b.x - 1.6, b.y - 3.4), Vector2(b.x + 4.2, b.y - 3.4), Vector2(b.x + 4.2, b.y)], PAPER, INK, 0.3)
	_poly([Vector2(b.x - 2.0, b.y - 3.3), Vector2(b.x - 0.4, b.y - 5.2), Vector2(b.x + 4.0, b.y - 5.2), Vector2(b.x + 4.6, b.y - 3.3)], INK)
	for i in 3:
		var x := b.x + 1.1 + i * 1.05
		_poly([Vector2(x - 0.25, b.y - 0.8), Vector2(x - 0.25, b.y - 2.5), Vector2(x, b.y - 2.8), Vector2(x + 0.25, b.y - 2.5), Vector2(x + 0.25, b.y - 0.8)], INK)
	# The west front with the tower over it, the cross red on the gable, the door.
	_poly([Vector2(b.x - 1.6, b.y), Vector2(b.x - 1.6, b.y - 4.0), Vector2(b.x, b.y - 5.8), Vector2(b.x + 1.6, b.y - 4.0), Vector2(b.x + 1.6, b.y)], PAPER, INK, 0.32)
	_rect(b.x - 0.7, b.y - 7.4, b.x + 0.7, b.y - 5.2, INK)
	_poly([Vector2(b.x - 0.8, b.y - 7.3), Vector2(b.x, b.y - 8.4), Vector2(b.x + 0.8, b.y - 7.3)], INK)
	_rect(b.x - 0.06, b.y - 9.4, b.x + 0.06, b.y - 8.3, INK)
	_rect(b.x - 0.35, b.y - 9.05, b.x + 0.35, b.y - 8.9, INK)
	_rect(b.x - 0.16, b.y - 4.6, b.x + 0.16, b.y - 2.6, RED)
	_rect(b.x - 0.6, b.y - 4.05, b.x + 0.6, b.y - 3.75, RED)
	_poly([Vector2(b.x - 0.6, b.y), Vector2(b.x - 0.6, b.y - 1.5), Vector2(b.x, b.y - 2.0), Vector2(b.x + 0.6, b.y - 1.5), Vector2(b.x + 0.6, b.y)], INK)
	# Graves before it.
	for i in 7:
		var g := b + Vector2(-5.4 + i * 1.6 + _j(0.2), 1.7 + _j(0.25))
		if absf(g.x - b.x) < 1.4:
			continue
		if i % 2 == 0:
			_rect(g.x - 0.06, g.y - 0.9, g.x + 0.06, g.y, INK)
			_rect(g.x - 0.3, g.y - 0.7, g.x + 0.3, g.y - 0.58, INK)
		else:
			_poly([Vector2(g.x - 0.3, g.y), Vector2(g.x - 0.3, g.y - 0.5), Vector2(g.x, g.y - 0.75), Vector2(g.x + 0.3, g.y - 0.5), Vector2(g.x + 0.3, g.y)], INK)
	# The pit's smoke going up behind, in black curls.
	var s := b + Vector2(5.6, -4.0)
	for i in 4:
		var c := s + Vector2(sin(i * 1.3) * 0.6, -i * 1.1)
		var arc: Array = []
		for k in 8:
			var a := PI * (0.2 + k * 0.17)
			arc.append(c + Vector2(cos(a), -sin(a)) * (0.7 + i * 0.12))
		_line(arc, INK, 0.2)


## The Town: a walled city on its hill, towers, roofs crowded, a spire, and the
## gate in the wall (the door).
func _city(b: Vector2) -> void:
	var g := b
	# Roofs and towers crowded behind the wall.
	_tower(g + Vector2(-6.6, -2.0), 1.8, 7.2)
	_tower(g + Vector2(-1.2, -3.2), 2.4, 8.4)
	_tower(g + Vector2(7.4, -2.4), 1.2, 7.0, false, 5.2)
	for h: Array in [[Vector2(-4.2, -2.2), 2.6, 2.4], [Vector2(2.0, -2.4), 3.0, 2.8], [Vector2(4.8, -2.0), 2.4, 2.2], [Vector2(-8.6, -1.6), 2.2, 1.8], [Vector2(0.4, -1.4), 2.2, 2.0]]:
		_house(g + (h[0] as Vector2), h[1], h[2], 1.6, _rng.randf() < 0.4, _rng.randf() < 0.5)
	_wall(g.x - 10.8, g.x + 9.6, g.y, 3.0)
	for x: float in [-10.8, -3.0, 3.0, 9.6]:
		_tower(Vector2(g.x + x, g.y + 0.2), 1.6, 4.2)
	# The gate: an arch, its portcullis in paper lines over the black.
	_rect(g.x - 1.6, g.y - 5.0, g.x + 1.6, g.y + 0.2, INK)
	var arch: Array = [Vector2(g.x - 1.0, g.y + 0.2)]
	for i in 9:
		var a := PI - PI * i / 8.0
		arch.append(Vector2(g.x + cos(a) * 1.0, g.y - 2.2 - sin(a) * 1.0))
	arch.append(Vector2(g.x + 1.0, g.y + 0.2))
	_poly(arch, PAPER)
	for i in 4:
		_line([Vector2(g.x - 0.75 + i * 0.5, g.y - 2.9), Vector2(g.x - 0.75 + i * 0.5, g.y + 0.2)], INK, 0.12)
	for i in 3:
		_line([Vector2(g.x - 1.0, g.y - 2.1 + i * 0.75), Vector2(g.x + 1.0, g.y - 2.1 + i * 0.75)], INK, 0.1)
	for i in 4:
		if i % 2 == 0:
			_rect(g.x - 1.6 + i * 0.8, g.y - 5.6, g.x - 0.8 + i * 0.8, g.y - 4.95, INK)
	# The hill it stands on, black under the wall.
	var hill: Array = []
	var x := g.x - 12.4
	while x < g.x + 11.2:
		hill.append(Vector2(x, g.y + 0.35 + 0.6 * sin((x - g.x) * 0.35) * 0.3 + _j(0.12)))
		x += 0.8
	_line(hill, INK, 0.5)


## The Abbey: ruins, broken walls with their arches open, the stones about them.
func _ruins(b: Vector2) -> void:
	_poly([b + Vector2(-4.0, 0), b + Vector2(-4.0, -2.6), b + Vector2(-3.4, -3.2), b + Vector2(-2.9, -2.4), b + Vector2(-2.2, -2.6), b + Vector2(-2.0, 0)], INK)
	_poly([b + Vector2(-1.2, 0), b + Vector2(-1.2, -5.6), b + Vector2(-0.6, -6.0), b + Vector2(0.4, -5.2), b + Vector2(0.9, -5.8), b + Vector2(1.2, -4.0), b + Vector2(1.2, 0)], INK)
	_poly([b + Vector2(-0.5, 0), b + Vector2(-0.5, -2.2), b + Vector2(0.0, -2.9), b + Vector2(0.5, -2.2), b + Vector2(0.5, 0)], PAPER)
	_rect(b.x - 0.3, b.y - 4.6, b.x + 0.3, b.y - 3.6, PAPER)
	_poly([b + Vector2(1.8, 0), b + Vector2(1.8, -3.0), b + Vector2(2.6, -3.6), b + Vector2(3.4, -2.6), b + Vector2(4.4, -1.4), b + Vector2(4.6, 0)], INK)
	_poly([b + Vector2(2.4, 0), b + Vector2(2.4, -1.6), b + Vector2(2.9, -2.2), b + Vector2(3.4, -1.6), b + Vector2(3.4, 0)], PAPER)
	for i in 9:
		var r := b + Vector2(_rng.randf_range(-5.0, 5.4), _rng.randf_range(0.2, 1.0))
		_poly([r + Vector2(-0.3, 0.1), r + Vector2(-0.2, -0.3), r + Vector2(0.25, -0.25), r + Vector2(0.35, 0.1)], INK)


## The Nest: a bank with the burrow's black mouth in it, its lip cut in paper,
## roots over it and the bones thrown out.
func _burrow(b: Vector2) -> void:
	var bank: Array = []
	for i in 21:
		var t := float(i) / 20.0
		bank.append(Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 + _j(0.12)))
	_poly(bank, INK)
	for i in 6:
		var t := _rng.randf_range(0.1, 0.9)
		var at := Vector2(b.x - 5.0 + t * 10.0, b.y - sin(t * PI) * 3.0 * _rng.randf_range(0.4, 0.85))
		_line([at, at + Vector2(_rng.randf_range(0.6, 1.4), _j(0.1))], PAPER, 0.1)
	# The mouth: its lip in paper, the black in it deeper.
	var lip: Array = []
	var hole: Array = []
	for i in 17:
		var a := PI + PI * i / 16.0
		lip.append(Vector2(b.x + cos(a) * 1.7, b.y + 0.05 + sin(a) * 1.6))
		hole.append(Vector2(b.x + cos(a) * 1.3, b.y + 0.05 + sin(a) * 1.25))
	_poly(lip, PAPER)
	_poly(hole, INK)
	for i in 4:
		var x := b.x + _rng.randf_range(-1.1, 1.1)
		_line([Vector2(x, b.y - 1.6), Vector2(x + _j(0.3), b.y - 0.9)], PAPER, 0.08)
	# Bones in the spoil before it.
	for i in 3:
		var c := b + Vector2(_rng.randf_range(-2.4, 2.4), _rng.randf_range(0.6, 1.4))
		_line([c + Vector2(-0.35, -0.1), c + Vector2(0.35, 0.1)], INK, 0.22)
		_line([c + Vector2(-0.35, -0.1), c + Vector2(0.35, 0.1)], PAPER, 0.08)


## The Starstone: our red stone in a ring of black standing stones, one fallen.
func _ring(b: Vector2) -> void:
	var c := b + Vector2(0.0, -1.0)
	var stones: Array = []
	for i in 7:
		var a := PI * 0.5 + TAU * i / 7.0
		stones.append(c + Vector2(cos(a) * 3.6, sin(a) * 1.7))
	stones.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.y < q.y)
	for i in stones.size():
		var s: Vector2 = stones[i]
		if i == 2:
			_poly([s + Vector2(-0.9, 0.0), s + Vector2(-0.8, -0.45), s + Vector2(0.9, -0.4), s + Vector2(0.95, 0.05)], INK)
			continue
		var h := _rng.randf_range(1.6, 2.3)
		_poly([s + Vector2(-0.4, 0), s + Vector2(-0.35, -h * 0.8), s + Vector2(_j(0.1), -h), s + Vector2(0.38, -h * 0.75), s + Vector2(0.42, 0)], INK)
		_line([s + Vector2(-0.2, -0.2), s + Vector2(-0.18, -h * 0.7)], PAPER, 0.08)
	_poly([c + Vector2(-1.1, 0.4), c + Vector2(-1.0, -0.4), c + Vector2(-0.3, -0.95), c + Vector2(0.6, -0.85), c + Vector2(1.15, -0.2), c + Vector2(1.0, 0.45)], RED, INK, 0.22)
	_line([c + Vector2(-0.5, -0.5), c + Vector2(-0.1, -0.65)], PAPER, 0.08)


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
