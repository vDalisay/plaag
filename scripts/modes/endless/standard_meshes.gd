extends RefCounted
## The Standard (ADR 0017): a gonfanon in the enemy's ink hanging from a black
## yard over a Band of the Watch and above. Its tails count its Tier, one for
## the Watch and one more each Tier up; torn up the middle, its yard dropped at
## one end, it says the Colony's Adults could break this line now.
## Opus, 2026-12-13.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block
const BONE := Color("f4e6c3")
const INK := Color("191512")
const DARK := Color("2b241e")
const TRIM := preload("res://scripts/style/enemy_ink.gd").KEY

## Tiers that carry a Standard. Below them the Band is food and carries none.
const FIRST_TIER := 3
const TAILS_MAX := 4
## Whole cloth, per number of tails: [width, body depth, tail depth] in metres.
const CLOTH := [[1.30, 0.92, 0.50], [1.40, 0.98, 0.56], [1.50, 1.04, 0.62], [1.62, 1.10, 0.68]]
## No two tails hang alike.
const TAIL_LONG := [1.0, 0.74, 1.16, 0.86]
## The pole from the bearer's hand: its butt, the yard and the finial's tip.
const BUTT := -1.15
const YARD := 2.86
const TIP := 3.42
## The cloth is blown toward the camera so the page sees its whole face.
const FACE := 0.62


static func tails_for(tier: int) -> int:
	return clampi(tier - FIRST_TIER + 1, 0, TAILS_MAX)


static func key(tails: int, wave: int, torn: bool) -> String:
	return "standard%d_%d%s" % [tails, wave, "_torn" if torn else ""]


## One drawing: `tails` 1-4, `wave` 0-1, `torn` when the line can be broken.
static func standard(figures: Node, tails: int, wave: int, torn: bool) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var cloth := Block.new()
	var n := clampi(tails, 1, TAILS_MAX)
	var size: Array = CLOTH[n - 1]
	var w: float = size[0]
	var body: float = size[1]
	var drop: float = size[2]
	# The yard sags at its fly end when the line can be broken.
	var yard_tilt := -0.30 if torn else 0.05 * (1.0 if wave == 0 else -0.6)
	var yard_dir := Vector3(cos(yard_tilt), sin(yard_tilt), 0.0)
	var yard_mid := Vector3(0.0, YARD, 0.0)
	# The pole: black, a little thicker at the hand.
	dark.tube([Vector3(0, BUTT, 0), Vector3(0, 0.0, 0), Vector3(0.01, YARD + 0.05, 0)], [0.055, 0.06, 0.046], INK, 6)
	# The yard, the cloth's left end a hand past the pole.
	var left := yard_mid - yard_dir * (w * 0.5 + 0.06)
	var right := yard_mid + yard_dir * (w * 0.5 + 0.12)
	dark.tube([left, yard_mid, right], [0.036, 0.042, 0.03], INK, 6)
	# Bone knobs at the yard's ends, the left one smaller.
	pale.tube([left - yard_dir * 0.02, left - yard_dir * 0.07, left - yard_dir * 0.13], [0.03, 0.06, 0.0], BONE, 6)
	pale.tube([right + yard_dir * 0.02, right + yard_dir * 0.09, right + yard_dir * 0.17], [0.03, 0.075, 0.0], BONE, 6)
	# The finial: a partisan's head, its lugs uneven.
	pale.tube([Vector3(0, YARD + 0.04, 0), Vector3(0, YARD + 0.22, 0), Vector3(0.01, TIP, 0)], [0.05, 0.095, 0.0], BONE, 6)
	pale.tube([Vector3(0, YARD + 0.10, 0), Vector3(-0.10, YARD + 0.13, 0), Vector3(-0.15, YARD + 0.24, 0)], [0.035, 0.03, 0.0], BONE, 5)
	pale.tube([Vector3(0, YARD + 0.10, 0), Vector3(0.12, YARD + 0.12, 0), Vector3(0.19, YARD + 0.20, 0)], [0.035, 0.03, 0.0], BONE, 5)
	_cloth(cloth, pale, n, w, body, drop, wave, torn, left + yard_dir * 0.06, yard_dir)
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, 0.075))
	pale.commit(mesh, figures.ink(Color.WHITE, INK, 0.032))
	cloth.commit(mesh, figures.flat(Color.WHITE))
	return mesh


## The tails: n points along the foot, notches between them and at the corners.
static func _foot(u: float, n: int, body: float, drop: float) -> float:
	var x := u * n
	var i := mini(int(x), n - 1)
	var f := x - i
	var deep := 1.6 if n == 1 else 1.0
	return body + drop * deep * float(TAIL_LONG[i]) * (1.0 - absf(f * 2.0 - 1.0))


## The cloth in strips from the yard down to its foot, both faces in the enemy's
## ink, its hoist band and folds in black, a torn cloth split and pulled apart.
static func _cloth(cloth: Block, pale: Block, n: int, w: float, body: float, drop: float, wave: int, torn: bool, hoist: Vector3, along: Vector3) -> void:
	var cols := 4 * n if n > 1 else 6
	var rows := 7
	# The tear runs up from the notch nearest the middle, or from the one point.
	var split := cols / 2
	var tear_top := 0.16
	var phase := wave * PI
	var amp := 0.05 if torn else 0.13
	var swing := 0.05 if torn else (0.16 if wave == 0 else 0.25)
	var us: Array[float] = []
	for c in cols + 1:
		us.append(c / float(cols))
	var down := (Vector3(along.y, -along.x, 0.0) * cos(FACE) + Vector3(0.0, 0.0, sin(FACE))).normalized()
	var grid := []   # [side][row][col] for a torn cloth both sides of the split
	for side in 2:
		var rows_pts := []
		for r in rows + 1:
			var v := r / float(rows)
			var row := []
			for c in cols + 1:
				var u: float = us[c]
				var long := _foot(u, n, body, drop) * (1.0 + (0.08 if torn and c > split else 0.0))
				var at := hoist + along * (u * w) + down * (v * long)
				# Wind: the foot swings out to the fly, the cloth ripples.
				at.x += swing * pow(v, 1.5) * (0.5 + u)
				at.z += amp * sin(u * 5.5 - phase + v * 0.9) * (0.25 + 0.75 * v) * (0.4 + 0.6 * u)
				if torn and v > tear_top:
					var open := (v - tear_top) / (1.0 - tear_top)
					var away := -1.0 if side == 0 else 1.0
					# The fly half slides down the dropped yard and hangs lower.
					at += Vector3(away * (0.20 if side == 0 else 0.17) * open, -(0.26 if side == 1 else 0.06) * open, 0.05 * away * open)
				row.append(at)
			rows_pts.append(row)
		grid.append(rows_pts)
	var face := Vector3(0, 0, 1)
	var thick := 0.018
	for r in rows:
		var v := r / float(rows)
		for c in cols:
			var side := 0 if c < split else 1
			if not torn:
				side = 0
			var a: Vector3 = grid[side][r][c]
			var b: Vector3 = grid[side][r][c + 1]
			var cc: Vector3 = grid[side][r + 1][c + 1]
			var d: Vector3 = grid[side][r + 1][c]
			var heart := (a + cc) * 0.5
			cloth.quad(a + face * thick, b + face * thick, cc + face * thick, d + face * thick, TRIM, heart - face)
			cloth.quad(a - face * thick, b - face * thick, cc - face * thick, d - face * thick, TRIM, heart + face)
			# The hoist band: black under the yard, its lower edge ragged.
			var band := 0.16 + 0.04 * sin(float(c) * 2.7 + wave)
			if v < band:
				var t := minf(1.0, (band - v) * rows)
				var lo := a.lerp(d, t)
				var lo2 := b.lerp(cc, minf(1.0, (0.16 + 0.04 * sin(float(c + 1) * 2.7 + wave) - v) * rows))
				cloth.quad(a + face * thick * 2.2, b + face * thick * 2.2, lo2 + face * thick * 2.2, lo + face * thick * 2.2, INK, heart - face)
				cloth.quad(a - face * thick * 2.2, b - face * thick * 2.2, lo2 - face * thick * 2.2, lo - face * thick * 2.2, INK, heart + face)
	# The town's key, painted across the cloth, and one long fold at the fly.
	_key(cloth, grid, n, w, body, drop, split, cols, rows, torn, face * thick * 2.4)
	var u0 := (0.80 if n == 1 else 0.86) + 0.04 * sin(phase)
	var c0 := clampi(int(round(u0 * cols)), 1, cols - 1)
	var fold_side := 1 if torn else 0
	var pts := []
	var widths := []
	for r in rows + 1:
		var v := r / float(rows)
		if v < 0.24 or v > 0.80:
			continue
		pts.append((grid[fold_side][r][c0] as Vector3) + face * thick * 2.4)
		var t := (v - 0.24) / 0.56
		widths.append(0.07 * sin(PI * (0.12 + 0.86 * t)) * (1.15 - 0.5 * t))
	for i in pts.size() - 1:
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var side_dir := (p1 - p0).cross(face).normalized()
		cloth.quad(p0 - side_dir * widths[i], p0 + side_dir * widths[i], p1 + side_dir * widths[i + 1], p1 - side_dir * widths[i + 1], INK, p0 - face)
	if not torn:
		return
	# The torn edges: two long bone threads hang from each lip of the tear.
	for side in 2:
		for r: int in ([rows - 1, rows - 3] if side == 0 else [rows - 2, rows - 4]):
			var lip: Vector3 = grid[side][r][split]
			var hang := 0.20 + 0.07 * float((r + side) % 2)
			var out := Vector3(-0.05 if side == 0 else 0.05, 0, 0.02)
			pale.tube([lip, lip + out + Vector3(0, -hang * 0.55, 0), lip + out * 1.4 + Vector3(0, -hang, 0)], [0.03, 0.022, 0.0], BONE, 4)


## A place on the cloth: `u` across from the hoist, `v` down to the foot.
static func _on(grid: Array, side: int, u: float, v: float, cols: int, rows: int) -> Vector3:
	var x := clampf(u, 0.0, 1.0) * cols
	var y := clampf(v, 0.0, 1.0) * rows
	var c := mini(int(x), cols - 1)
	var r := mini(int(y), rows - 1)
	var fx := x - c
	var fy := y - r
	var top: Vector3 = (grid[side][r][c] as Vector3).lerp(grid[side][r][c + 1], fx)
	var low: Vector3 = (grid[side][r + 1][c] as Vector3).lerp(grid[side][r + 1][c + 1], fx)
	return top.lerp(low, fy)


## The key, in metres on the cloth: a bow with its hole, a shaft leaning to the
## fly, two uneven teeth. Black on both faces; a torn cloth tears it too.
static func _key(cloth: Block, grid: Array, n: int, w: float, body: float, drop: float, split: int, cols: int, rows: int, torn: bool, lift: Vector3) -> void:
	var k := w / 1.30
	var bow := Vector2(0.36, 0.40) * k
	var d := Vector2(0.50, 0.866)
	var p := Vector2(0.866, -0.50)
	var shapes := []
	# The bow: a ring cut with uneven radii.
	var outer := [1.0, 0.92, 1.06, 0.95, 1.02, 0.90, 1.08, 0.97]
	var inner := [1.0, 1.20, 0.90, 1.10, 0.85, 1.15, 0.95, 1.05]
	for i in 8:
		var a0 := TAU * i / 8.0 + 0.3
		var a1 := TAU * (i + 1) / 8.0 + 0.3
		shapes.append([bow + Vector2(cos(a0), sin(a0)) * 0.19 * k * outer[i], bow + Vector2(cos(a1), sin(a1)) * 0.19 * k * outer[(i + 1) % 8],
			bow + Vector2(cos(a1), sin(a1)) * 0.075 * k * inner[(i + 1) % 8], bow + Vector2(cos(a0), sin(a0)) * 0.075 * k * inner[i]])
	# The shaft, a little narrower toward the bit.
	var s0 := bow + d * 0.17 * k
	var s1 := bow + d * 0.88 * k
	shapes.append([s0 + p * 0.06 * k, s1 + p * 0.05 * k, s1 - p * 0.05 * k, s0 - p * 0.06 * k])
	# Two teeth hanging toward the hoist, the far one shorter.
	for tooth: Array in [[0.62, 0.71, 0.19], [0.77, 0.88, 0.14]]:
		var t0 := bow + d * float(tooth[0]) * k
		var t1 := bow + d * float(tooth[1]) * k
		shapes.append([t0 - p * 0.04 * k, t1 - p * 0.04 * k, t1 - p * float(tooth[2]) * k, t0 - p * (float(tooth[2]) - 0.02) * k])
	for shape: Array in shapes:
		var mid := Vector2.ZERO
		for q: Vector2 in shape:
			mid += q * 0.25
		var side := 0
		if torn and mid.x / w * cols >= split:
			side = 1
		var at := []
		for q: Vector2 in shape:
			var u := q.x / w
			at.append(_on(grid, side, u, q.y / _foot(u, n, body, drop), cols, rows))
		var heart: Vector3 = (at[0] + at[2]) * 0.5
		cloth.quad(at[0] + lift, at[1] + lift, at[2] + lift, at[3] + lift, INK, heart - lift)
		cloth.quad(at[0] - lift, at[1] - lift, at[2] - lift, at[3] - lift, INK, heart + lift)
