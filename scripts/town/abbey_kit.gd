extends RefCounted
## The Abbey, seen through the missing roof. A procession of clustered
## piers, dark against the pale flags. High lancets stand in the outside
## wall. The low screens on the inside leave the cross aisle in plain view.
## The whole crossing costs two batches. Only the pavement survives a Square.

const Stone := preload("res://scripts/town/harbour_kit.gd")
const Cut := Stone.Cut
const Field := preload("res://scripts/town/field_kit.gd")
const INK := Stone.BLACK
const DARK := Stone.TAR
const GREY := Stone.DEEP
const PALE := Stone.STONE
const BONE := Stone.BONE


static func material() -> ShaderMaterial:
	return Stone.material()


static func pavement(hall: String) -> ArrayMesh:
	var cut := Cut.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["flags", hall])
	# Broken joints on a worn floor. Let plenty of the ground wash show
	# through the path where the processions have worn the stones smooth.
	for row in 14:
		var z := -14.0 + 2.0 * row
		var x := -14.0
		while x < 13.95:
			var end := minf(14.0, x + rng.randf_range(2.0, 3.8))
			if 14.0 - end < 0.9:
				end = 14.0
			var dark := absf(x + end) > 10.0 and absf(z + 1.0) > 3.0
			if dark or rng.randf() < 0.3:
				var a := Vector2(x, z + rng.randf_range(0.0, 0.13))
				var b := Vector2(end, z + rng.randf_range(0.0, 0.1))
				var shade := Stone.WORN if dark and rng.randf() < 0.58 else PALE
				cut.floor_at(PackedVector2Array([a, b, Vector2(end - 0.04, z + 1.89),
					Vector2(x + 0.25, z + 1.97), Vector2(x + 0.04, z + 1.77)]), 0.008, shade)
				Field.sliver(cut, a, b, rng.randf_range(0.05, 0.12), 0.014, GREY, Vector3.ZERO)
				if rng.randf() < 0.6:
					Field.sliver(cut, a + Vector2(0.03, 0.1), a + Vector2(0.09, 1.84), 0.07, 0.014, GREY, Vector3.ZERO)
			x = end
	# The court is bare where the tower, chest or altar may stand.
	if hall == "abbey_rite":
		return cut.commit()
	# The nave's inlaid borders, worn through at the crossing. Broken
	# runs of pale lozenges so the open floor cannot read as a wall.
	for side: int in [-1, 1]:
		for end: int in [-1, 1]:
			var x := 4.8 * side
			for i in 4:
				var at := Vector2(x, (4.4 + i * 2.65) * end)
				var long := Vector2(0, rng.randf_range(0.32, 0.62))
				cut.floor_at(PackedVector2Array([at - long, at + Vector2(0.18, 0), at + long, at - Vector2(0.18, 0)]), 0.022, Stone.WALL)
				var tip := at + long * end
				Field.sliver(cut, tip, tip + Vector2(0.024, 1.53 * end), 0.09, 0.021, Stone.WALL, Vector3.ZERO)
	# A broken rose window cast slantwise on the floor, no coloured ground
	# marks in the arena. Only the old outer leaves are still visible.
	if hall in ["nave", "cloister", "ossuary"]:
		var centre := Vector2(-1.25, -5.7 if hall != "cloister" else 7.3)
		for i: int in [0, 1, 2, 4, 5, 6, 8]:
			var a := i * TAU / 9.0 + 0.21
			var ray := Vector2(cos(a), sin(a))
			var cross_ray := ray.orthogonal()
			var petal := PackedVector2Array()
			for q: Vector2 in [Vector2(0.52, 0.0), Vector2(1.95, -0.55), Vector2(2.42, -0.31),
					Vector2(2.95, 0.0), Vector2(2.36, 0.32), Vector2(1.93, 0.53)]:
				var p := ray * q.x + cross_ray * q.y
				p.x += p.y * 0.51
				p.y *= 0.73
				petal.append(centre + p)
			cut.floor_at(petal, 0.026, Stone.WALL)
			Field.sliver(cut, petal[3], petal[0], 0.26, 0.032, BONE, Vector3.ZERO)
	return cut.commit()


static func arcade(hall: String, pieces: Array) -> ArrayMesh:
	var cut := Cut.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(["arcade", hall])
	for piece: Array in pieces:
		var at := Vector3(piece[1], 0.0, piece[2])
		var w := float(piece[3]) * 0.5
		var d := float(piece[4]) * 0.5
		var h: float = piece[5]
		match String(piece[0]):
			"pier":
				_pier(cut, at, w, h, rng)
			"arcade":
				_wall(cut, at, w, d, h, hall == "cloister")
			"screen":
				cut.block(at.x - w, at.x + w, at.z - d, at.z + d, 0.0, h, PALE, DARK, 0.08)
				for s in 3:
					var z := at.z + (s - 1) * 0.44
					cut.post(Vector3(at.x, h, z), 0.135, 0.31 if s != 1 else 0.52, 5, INK, BONE, 0.04)
			"stalls":
				cut.block(at.x - w, at.x + w, at.z - d, at.z + d, 0.0, 0.56, Stone.PLANK, DARK, 0.06)
				for i in 4:
					var x := at.x - w + 0.45 + i * 0.9
					cut.block(x - 0.44, x + 0.4, at.z + 0.38, at.z + d, 0.3, h + rng.randf_range(0.0, 0.23), PALE, INK, 0.04)
			"altar", "nave":
				_altar(cut, at, w, d, h)
			"refectory", "scriptorium":
				_table(cut, at, w, d, piece[0] == "scriptorium")
			"ossuary":
				_tomb(cut, at, w, d)
			"cloister":
				_font(cut, at, w)
	return cut.commit()


static func _pier(cut: Cut, at: Vector3, w: float, h: float, rng: RandomNumberGenerator) -> void:
	var x := at.x
	var z := at.z
	cut.block(x - w, x + w, z - w, z + w, 0.0, 0.28, PALE, INK, 0.09)
	cut.post(at + Vector3.UP * 0.27, w * 0.84, 0.21, 8, DARK, GREY, w * 0.7)
	cut.post(at + Vector3.UP * 0.47, w * 0.63, h - 0.47, 8, DARK, DARK)
	# Four attached shafts, light on the two that turn to the camera.
	for k in 4:
		var a := k * PI * 0.5 + 0.25
		var root := at + Vector3(cos(a) * w * 0.55, 0.39, sin(a) * w * 0.55)
		cut.post(root, 0.21, h - 0.36, 6, Stone.WALL if k in [1, 2] else INK, PALE, 0.15)
		cut.post(root + Vector3.UP * (h - 0.65), 0.15, 0.32, 6, INK, PALE, 0.29)
	cut.post(at + Vector3.UP * (h - 0.1), w * 0.67, 0.24, 8, INK, PALE, w * 1.04)
	cut.post(at + Vector3.UP * (h + 0.14), w * 0.74, 0.09, 8, DARK, INK)
	# The cut-off ribs of the vault fork as they leave the capital.
	for k: int in [-1, 1]:
		var root := at + Vector3(0, h + 0.16, k * 0.15)
		var top := root + Vector3(k * 0.71, rng.randf_range(0.42, 0.87), k * 0.49)
		cut.beam(root, top, 0.36, 0.41, INK, PALE)
		cut.beam(root + Vector3(-0.2, 0, 0), top + Vector3(-0.2, -0.16, 0), 0.105, 0.16, PALE)
		var spur := root + Vector3(-k * 0.52, 0.38, k * 0.42)
		cut.beam(root, spur, 0.27, 0.29, INK, BONE)


## The long wall is solid at the foot. A run of pointed windows, each broken
## into a pair of tall dark openings by a central stone mullion.
static func _wall(cut: Cut, at: Vector3, w: float, d: float, h: float, open_walk: bool) -> void:
	var x := at.x
	var z := at.z
	var foot := 0.56 if open_walk else 1.35
	cut.block(x - w, x + w, z - d, z + d, 0.0, foot, PALE, INK, 0.09)
	var step := 2.0 * (d - 0.31) / 3.0
	for k in 4:
		var start := Vector3(x, foot, z - d + 0.31 + step * k)
		cut.post(start, 0.34, h - foot, 8, DARK, PALE, 0.27)
		cut.post(start + Vector3(-0.31, 0, 0.03), 0.14, h - foot + 0.16, 6, Stone.WALL, BONE, 0.08)
		if k == 3:
			break
		var centre := start + Vector3(0, 0, step * 0.5)
		cut.post(centre, 0.10, h - foot - 0.25, 6, INK, GREY)
		var peak := h + 0.75 if k != 2 else h + 0.5
		for side: int in [-1, 1]:
			var a := centre + Vector3(0, h - foot - 0.7, side * step * 0.5)
			var b := centre + Vector3(0, h - foot + 0.12, side * step * 0.35)
			var c := Vector3(x, peak, centre.z)
			cut.beam(a, b, 0.6, 0.35, INK)
			cut.beam(b, c, 0.6, 0.42, INK)
			cut.beam(b + Vector3.UP * 0.22, c + Vector3.UP * 0.22, 0.27, 0.09, PALE)
			cut.beam(centre + Vector3.UP * (h - foot - 0.3), b, 0.12, 0.16, GREY)


static func _altar(cut: Cut, at: Vector3, w: float, d: float, h: float) -> void:
	var x := at.x
	var z := at.z
	cut.block(x - w, x + w, z - d, z + d, 0.0, 0.23, PALE, INK, 0.07)
	cut.block(x - w + 0.36, x + w - 0.36, z - 0.55, z + 0.56, 0.2, h, INK, INK, 0.1)
	cut.block(x - w + 0.13, x + w - 0.13, z - 0.68, z + 0.7, h, h + 0.15, BONE, GREY, 0.07)
	var foot := at + Vector3(0.03, h, -0.36)
	cut.beam(foot, foot + Vector3(-0.06, 2.27, -0.79), 0.28, 0.29, INK, PALE)
	cut.beam(foot + Vector3(-0.8, 1.58, -0.55), foot + Vector3(0.72, 1.64, -0.57), 0.24, 0.28, INK, BONE)
	for i: float in [-1.4, -1.05, 0.84, 1.18, 1.45]:
		var wax := at + Vector3(i, h + 0.1, sin(i * 5.2) * 0.27)
		var height := 0.58 + sin(i * 11.6) * 0.23
		cut.post(wax, 0.11, height, 6, Stone.WALL, BONE, 0.09)
		cut.post(wax + Vector3.UP * height, 0.045, 0.12, 4, INK, INK, 0.02)


static func _table(cut: Cut, at: Vector3, w: float, d: float, books: bool) -> void:
	var x := at.x
	var z := at.z
	for side: int in [-1, 1]:
		cut.beam(at + Vector3(side * 1.34, 0, -d), at + Vector3(side * 1.34, 0.92, d), 0.21, 0.23, DARK)
		cut.beam(at + Vector3(side * 1.34, 0, d), at + Vector3(side * 1.34, 0.92, -d), 0.21, 0.23, INK)
	cut.block(x - w, x + w, z - d, z + d, 0.88, 1.0, DARK, GREY, 0.04)
	if books:
		for dx: float in [-0.98, 0.28]:
			var seam := at + Vector3(dx, 1.07, 0.06)
			for s: int in [-1, 1]:
				cut.quad(seam + Vector3(0, 0, 0.44), seam - Vector3(0, 0, 0.42),
					seam + Vector3(s * 0.49, 0.18, -0.45), seam + Vector3(s * 0.54, 0.15, 0.58), Vector3.UP, BONE)
				for line in 3:
					var a := seam + Vector3(s * 0.06, 0.05, -0.25 + 0.17 * line)
					cut.beam(a, a + Vector3(s * (0.32 - line * 0.05), 0.109, 0), 0.04, 0.04, INK)
		cut.post(at + Vector3(1.37, 1, 0), 0.27, 0.38, 6, GREY, INK, 0.18)
		cut.beam(at + Vector3(1.37, 1.3, 0), at + Vector3(1.75, 2.16, -0.43), 0.09, 0.15, BONE)
	else:
		for dx: float in [-1.38, -0.5, 0.55, 1.38]:
			var centre := at + Vector3(dx, 1.01, sin(dx * 7.5) * 0.38)
			cut.post(centre, 0.19, 0.17, 7, PALE, BONE, 0.36)
			cut.post(centre + Vector3.UP * 0.17, 0.29, 0.02, 7, GREY, DARK)


static func _tomb(cut: Cut, at: Vector3, w: float, d: float) -> void:
	var x := at.x
	var z := at.z
	cut.block(x - w, x + w, z - d, z + d, 0.0, 0.18, GREY, INK, 0.09)
	cut.block(x - w + 0.12, x + w - 0.12, z - d + 0.1, z + d - 0.1, 0.1, 0.72, DARK, INK, 0.1)
	cut.block(x - w, x + w, z - d, z + d, 0.64, 0.9, GREY, PALE, 0.1)
	cut.post(at + Vector3(-1.19, 0.89, 0), 0.39, 0.33, 8, GREY, BONE, 0.24)
	cut.beam(at + Vector3(-0.83, 1, 0), at + Vector3(1.45, 0.96, 0), 0.86, 0.34, PALE)
	for s: int in [-1, 1]:
		cut.beam(at + Vector3(-0.66, 1.12, s * 0.4), at + Vector3(-0.02, 1.28, 0), 0.18, 0.19, BONE)
		cut.beam(at + Vector3(0.22, 1.16, s * 0.22), at + Vector3(1.24, 1.14, s * 0.15), 0.09, 0.07, DARK)


static func _font(cut: Cut, at: Vector3, w: float) -> void:
	cut.post(at, 0.9, 0.24, 8, INK, PALE)
	cut.post(at + Vector3.UP * 0.24, 0.63, 0.52, 8, GREY, DARK, 0.38)
	cut.post(at + Vector3.UP * 0.76, 0.4, 0.47, 8, DARK, PALE, 0.94)
	cut.post(at + Vector3.UP * 1.23, 0.79, 0.01, 8, INK, INK)
	for side: int in [-1, 1]:
		cut.post(at + Vector3(side * (w - 0.52), 0, -0.06), 0.48, 0.72, 7, INK, PALE, 0.36)
