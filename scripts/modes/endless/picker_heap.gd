## The Colony as a black tide along the foot of the screen: rows of woodcut rats
## piled on one another, the nearest the darkest. Two of these sandwich the
## leaves, so the rats in front hold them up.
extends Node2D

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")

var front := false
var rats: Array[Dictionary] = []
var span := Vector2(1280, 720)
var top := 488.0                # where the tide stands at rest
var unit := 1.0
var rise := 0.0                 # 0 sunk .. 1 at rest, may overshoot
var t := 0.0
var focus_x := -1.0
var focus := 0.0


## Lays out the tide for a screen `size` wide. `spots`: the leaves' centres.
func lay(size: Vector2, at: float, u: float, spots: PackedFloat32Array, seed_value := 5) -> void:
	span = size
	top = at
	unit = u
	rats.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	if front:
		for x in spots:
			for side: float in [-1.0, 1.0]:
				_add("rat_hold", x + side * 148.0 * u, 52.0 + rng.randf_range(-5, 5), 1.26, side * -rng.randf_range(0, 6), side > 0.0, 0, rng)
			_add("rat_face", x + rng.randf_range(-30, 30) * u, 74.0, 0.74, rng.randf_range(-8, 8), false, 0, rng)
			for side: float in [-1.0, 1.0]:
				_add("rat_head", x + side * rng.randf_range(76, 84) * u, 78.0, 0.72, side * rng.randf_range(10, 22), side > 0.0, 0, rng)
		return
	_row(rng, -10.0, 78.0, 14.0, 0.96, 2, ["rat_hold", "rat_head", "rat_face", "rat_hold"])
	_row(rng, 30.0, 104.0, 13.0, 1.08, 1, ["rat_hold", "rat_head", "rat_hold", "rat_face", "rat_head"])


func _row(rng: RandomNumberGenerator, y: float, step: float, jitter: float, s: float, dim: int, kinds: Array) -> void:
	var x := -50.0 * unit
	var last := ""
	while x < span.x + 50.0 * unit:
		var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
		if kind == last:
			kind = kinds[rng.randi_range(0, kinds.size() - 1)]
		last = kind
		var rot := rng.randf_range(-14, 14)
		if kind == "rat_top":
			rot = rng.randf_range(-50, 50)
		_add(kind, x, y + rng.randf_range(-jitter, jitter), s * rng.randf_range(0.88, 1.12), rot, rng.randf() < 0.5, dim, rng)
		x += step * unit * rng.randf_range(0.8, 1.2)


func _add(motif: String, x: float, y: float, s: float, rot: float, flip: bool, dim: int, rng: RandomNumberGenerator) -> void:
	rats.append({"m": motif, "x": x, "y": y, "s": s, "rot": rot, "flip": flip, "dim": dim, "phase": rng.randf() * TAU, "lag": rng.randf()})


## Every stamp this heap will want, as [motif, px, dim].
func wanted() -> Array:
	var px := Woodcut.pixel_scale(self)
	var out := []
	for r in rats:
		out.append([r.m, px * r.s * unit, r.dim])
	return out


func _draw() -> void:
	if rise <= 0.0:
		return
	var sunk := (1.0 - rise) * 330.0 * unit
	var px := Woodcut.pixel_scale(self)
	var calm := UiKit.reduce_motion()
	if not front:
		# The row behind, the dark between, then the row in front of it.
		_rats(0, _split(), sunk, px, calm)
		_body(sunk, 12.0, 0.0)
		_rats(_split(), rats.size(), sunk, px, calm)
		_body(sunk, 62.0, 3.0)
		return
	_rats(0, rats.size(), sunk, px, calm)
	_body(sunk, 98.0, 5.0)


func _split() -> int:
	for i in rats.size():
		if rats[i].dim == 1:
			return i
	return rats.size()


## The dark the rats stand in: backs with a furry edge, solid ink below.
func _body(sunk: float, depth: float, phase: float) -> void:
	var pts := PackedVector2Array()
	var y := top + depth * unit + sunk
	var x := -30.0
	var i := 0
	while x < span.x + 60.0:
		var q := x / unit
		var hump := absf(sin(q * 0.017 + phase)) * -17.0 + sin(q * 0.041 + phase * 2.0) * 5.0
		pts.append(Vector2(x, y + hump * unit))
		var tuft := 5.0 + 8.0 * absf(sin(float(i) * 2.7 + phase))
		pts.append(Vector2(x + (9.0 + tuft * 0.4) * unit, y + (hump - tuft) * unit))
		x += (12.0 + 8.0 * absf(sin(float(i) * 1.9))) * unit
		i += 1
	pts.append(Vector2(span.x + 80.0, span.y + 400.0))
	pts.append(Vector2(-60.0, span.y + 400.0))
	draw_colored_polygon(pts, Woodcut.INK_COLOR)
	draw_polyline(pts, Woodcut.INK_COLOR, 2.0, true)


func _rats(from: int, to: int, sunk: float, px: float, calm: bool) -> void:
	var pose := floorf(t * 12.0) / 12.0
	for i in range(from, to):
		var r := rats[i]
		var y: float = top + r.y * unit + sunk * (0.82 + 0.5 * r.lag)
		var rot: float = r.rot
		var x: float = r.x
		if not calm:
			# Quiet breathing, and now and then one shifts its weight.
			var breath := sin(pose * 2.3 + r.phase)
			y += roundf(breath * 1.6) * unit
			if fmod(pose * 0.31 + r.phase, TAU) < 0.28:
				rot += 5.0 * sin(pose * 18.0)
			# Coming up it churns.
			if rise < 0.98:
				rot += sin(pose * 23.0 + r.phase) * 11.0 * (1.0 - rise)
				x += sin(pose * 17.0 + r.phase * 2.0) * 9.0 * (1.0 - rise) * unit
		if focus > 0.0:
			var near := clampf(1.0 - absf(x - focus_x) / (190.0 * unit), 0.0, 1.0)
			y -= roundf(near * focus * 12.0) * unit
			if r.m == "rat_hold" or r.m == "rat_head":
				rot += signf(focus_x - x) * near * focus * 5.0
		var s: float = r.s * unit
		var tex := Emblems.stamp(r.m, px * s, r.dim)
		draw_set_transform(Vector2(x, y), deg_to_rad(rot), Vector2(-s if r.flip else s, s))
		draw_texture_rect(tex, Rect2(-65, -65, 130, 130), false)
	draw_set_transform(Vector2.ZERO)
