extends RefCounted
## The Plague Ship, cut as blocks: a hull of black strakes with bone edges, a
## castle, a mast whose bellied sail carries a rat's face, an oar that is a tail,
## an anchor, and the black wave with the bone crest it all rides on. Forward is
## -Z and the helm, where the Lead Rat stands, is the origin.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
const TIMBER := Color("463a30")

const BOW := -7.2               # where the stem stands
const STERN := 2.2
const DECK := 1.0


## Half the beam, the gunwale's height and the keel's at a place along the hull.
static func _section(z: float) -> Vector3:
	var t := inverse_lerp(STERN, BOW, z)        # 0 stern .. 1 bow
	var beam := 1.75 * pow(sin(PI * clampf(lerpf(0.23, 0.985, t), 0.0, 1.0)), 0.62)
	var rise := 0.5 * pow(1.0 - t, 4.0) + 1.5 * pow(t, 3.4)
	return Vector3(beam, DECK + 0.55 + rise, 0.1 + 0.7 * pow(t, 3.0))


static func hull(figures: Node) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var steps := 22
	var strakes := 6
	for side: float in [-1.0, 1.0]:
		for i in steps:
			var z0 := lerpf(STERN, BOW, i / float(steps))
			var z1 := lerpf(STERN, BOW, (i + 1) / float(steps))
			var a := _section(z0)
			var b := _section(z1)
			for k in strakes:
				var rows := []
				for s: Array in [[a, z0], [b, z1]]:
					for j in 2:
						var up := (k + j) / float(strakes)
						var wide: float = s[0].x * (0.42 + 0.58 * pow(up, 0.5))
						rows.append(Vector3(side * wide, lerpf(s[0].z, s[0].y, up), s[1]))
				var ink := TIMBER if k % 2 else INK
				if k == 4 and i % 3 == 1:
					ink = BONE
				wood.quad(rows[0], rows[2], rows[3], rows[1], ink, Vector3(0, 0.9, (z0 + z1) * 0.5))
			# The rail along the top, in bone, broken by the strokes of the knife.
			var r0 := Vector3(side * a.x, a.y, z0)
			var r1 := Vector3(side * b.x, b.y, z1)
			trim.quad(r0 + Vector3.UP * 0.12, r1 + Vector3.UP * 0.12, r1 + Vector3(-side * 0.24, 0.12, 0), r0 + Vector3(-side * 0.24, 0.12, 0), BONE if i % 5 else INK, Vector3(0, -9, 0))
			trim.quad(r0, r1, r1 + Vector3.UP * 0.12, r0 + Vector3.UP * 0.12, INK, Vector3(0, 0.9, (z0 + z1) * 0.5))
			# The deck, in planks.
			var d0 := Vector3(0, DECK, z0)
			var d1 := Vector3(0, DECK, z1)
			for p in 10:
				var seam := p % 3 == 2 or p == 9
				var x0: float = (p / 3 + [0.0, 0.40, 0.82][p % 3]) / 3.34
				var x1: float = (p / 3 + [0.40, 0.82, 1.0][p % 3]) / 3.34
				var plank: Color = INK if seam or (p % 3 == 1 and (i + p) % 7 == 0) else (LINEN if (i / 4 + p / 3) % 2 else BONE)
				trim.quad(d0 + Vector3(side * a.x * x0 * 0.9, 0, 0), d1 + Vector3(side * b.x * x0 * 0.9, 0, 0), d1 + Vector3(side * b.x * x1 * 0.9, 0, 0), d0 + Vector3(side * a.x * x1 * 0.9, 0, 0), plank, Vector3(0, -9, 0))
	var back := _section(STERN)
	wood.quad(Vector3(-back.x * 0.5, back.z, STERN), Vector3(back.x * 0.5, back.z, STERN), Vector3(back.x, back.y, STERN), Vector3(-back.x, back.y, STERN), TIMBER, Vector3(0, 1, 0))
	# The stern post curls over like a tail.
	wood.tube([Vector3(0, 0.4, STERN), Vector3(0, 1.7, STERN + 0.4), Vector3(0, 2.8, STERN + 0.3), Vector3(0, 3.4, STERN - 0.2), Vector3(0, 3.3, STERN - 0.7), Vector3(0, 2.95, STERN - 0.75)], [0.22, 0.24, 0.22, 0.18, 0.12, 0.05], FUR, 6)
	# The figurehead is a rat, and its two teeth are the ram.
	var bow := _section(BOW)
	var neck := Vector3(0, bow.y - 0.1, BOW + 0.5)
	wood.tube([neck, Vector3(0, bow.y + 0.5, BOW - 0.3), Vector3(0, bow.y + 0.45, BOW - 1.1), Vector3(0, bow.y - 0.05, BOW - 2.0), Vector3(0, bow.y - 0.35, BOW - 2.5)], [0.62, 1.02, 0.95, 0.55, 0.20], BONE, 10)
	for side: float in [-1.0, 1.0]:
		trim.gem(Vector3(side * 0.46, bow.y + 1.20, BOW - 1.0), Vector3(side * 0.5, 0.8, -0.2).normalized(), 0.36, INK)
		trim.gem(Vector3(side * 0.46, bow.y + 1.34, BOW - 1.02), Vector3(side * 0.5, 0.8, -0.2).normalized(), 0.24, RED)
		trim.gem(Vector3(side * 1.05, bow.y + 1.0, BOW + 0.2), Vector3(side * 0.4, 0.85, 0.2).normalized(), 0.72, INK)
		trim.gem(Vector3(side * 1.05, bow.y + 1.16, BOW + 0.18), Vector3(side * 0.4, 0.85, 0.2).normalized(), 0.62, BONE)
		trim.gem(Vector3(side * 1.05, bow.y + 1.45, BOW + 0.16), Vector3(side * 0.4, 0.85, 0.2).normalized(), 0.34, GREY)
		trim.tube([Vector3(side * 0.20, bow.y - 0.2, BOW - 2.2), Vector3(side * 0.22, bow.y - 0.9, BOW - 2.9), Vector3(side * 0.12, bow.y - 1.3, BOW - 4.4)], [0.28, 0.30, 0.04], BONE, 5)
		for k in 3:
			trim.tube([Vector3(side * 0.3, bow.y - 0.1, BOW - 2.2), Vector3(side * (1.3 + 0.2 * k), bow.y + 0.1 + 0.25 * k, BOW - 2.4 + 0.4 * k)], [0.07, 0.015], BONE, 3)
	trim.gem(Vector3(0, bow.y + 0.0, BOW - 2.5), Vector3(0, 0.5, -0.85).normalized(), 0.26, INK)
	for k in 4:
		trim.box(Vector3(0, bow.y + 1.46 - 0.10 * k, BOW - 0.1 - 0.5 * k), Vector3(0.10, 0.06, 0.34), Basis.IDENTITY, INK)
	# Shields of the dead along the side: round, bone, with a red boss.
	for side: float in [-1.0, 1.0]:
		for k in 6:
			var z := lerpf(STERN - 0.8, BOW + 2.2, k / 5.0)
			var s := _section(z)
			trim.gem(Vector3(side * (s.x + 0.02), s.y - 0.16, z), Vector3(side, 0.75, 0).normalized(), 0.34, BONE if k % 2 else GREY)
			trim.gem(Vector3(side * (s.x + 0.12), s.y - 0.02, z), Vector3(side, 0.75, 0).normalized(), 0.14, RED if k % 2 else INK)
	return _bind(figures, wood, trim, 0.075)


## A fighting castle for the bow, notched, taller than a house's eaves.
static func castle(figures: Node) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	wood.box(Vector3(0, 1.3, 0), Vector3(2.4, 2.2, 1.8), Basis.IDENTITY, TIMBER)
	trim.box(Vector3(0, 2.44, 0), Vector3(2.7, 0.14, 2.1), Basis.IDENTITY, BONE)
	wood.box(Vector3(0, 2.52, 0), Vector3(2.3, 0.14, 1.7), Basis.IDENTITY, INK)
	for x in 4:
		for z: float in [-0.95, 0.95]:
			wood.box(Vector3(-1.1 + x * 0.73, 2.8, z), Vector3(0.42, 0.6, 0.22), Basis.IDENTITY, TIMBER)
			trim.box(Vector3(-1.1 + x * 0.73, 3.12, z), Vector3(0.42, 0.06, 0.24), Basis.IDENTITY, BONE)
	for x: float in [-1.24, 1.24]:
		wood.box(Vector3(x, 2.8, 0), Vector3(0.22, 0.6, 0.45), Basis.IDENTITY, TIMBER)
		trim.box(Vector3(x, 3.12, 0), Vector3(0.24, 0.06, 0.45), Basis.IDENTITY, BONE)
	for k in 3:
		trim.box(Vector3(-0.7 + k * 0.7, 1.4, 0.92), Vector3(0.3, 0.8, 0.06), Basis.IDENTITY, INK)
		trim.box(Vector3(0, 0.5 + k * 0.75, 0.93), Vector3(2.4, 0.06, 0.05), Basis.IDENTITY, BONE)
	return _bind(figures, wood, trim, 0.07)


## Mast, yard, crow's nest and a sail so full of wind that its belly faces the
## page: a rat's face cut in bone cloth.
static func mast(figures: Node, plain := false) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var cloth := Shrouds.Block.new()
	wood.tube([Vector3(0, 0.8, 0), Vector3(0, 4.0, 0.05), Vector3(0, 7.6, 0.15)], [0.26, 0.22, 0.12], TIMBER, 6)
	wood.tube([Vector3(-3.0, 6.0, -0.35), Vector3(0, 6.2, -0.30), Vector3(3.0, 6.0, -0.35)], [0.10, 0.17, 0.10], TIMBER, 5)
	# The nest, like a tub of rats.
	wood.tube([Vector3(0, 6.5, 0.12), Vector3(0, 6.6, 0.12), Vector3(0, 7.15, 0.12)], [0.2, 0.62, 0.80], INK, 9)
	for k in 9:
		var a := TAU * k / 9
		trim.box(Vector3(cos(a) * 0.80, 7.16, 0.12 + sin(a) * 0.80), Vector3(0.36, 0.12, 0.14), Basis(Vector3.UP, -a + PI * 0.5), BONE)
	trim.tube([Vector3(0, 7.5, 0.15), Vector3(0.3, 8.0, 0.4), Vector3(0.0, 8.2, 1.2), Vector3(0.5, 7.9, 2.2)], [0.10, 0.18, 0.12, 0.02], RED, 4)
	# The shrouds, in the sailor's sense, are tails.
	for side: float in [-1.0, 1.0]:
		for z: float in [0.6, 1.7]:
			trim.tube([Vector3(0, 6.4, 0.1), Vector3(side * 0.9, 3.4, z * 0.6), Vector3(side * 1.6, 1.4, z)], [0.05, 0.06, 0.07], FUR, 4)
		trim.tube([Vector3(side * 2.9, 6.0, -0.35), Vector3(side * 2.4, 3.0, 0.4), Vector3(side * 1.5, 1.5, 1.2)], [0.03, 0.05, 0.05], FUR, 3)
	var cols := 40
	var rows := 34
	var at := func(u: float, v: float) -> Vector3:
		# v 0 at the yard, 1 at the foot. The belly swells forward and down.
		var wide := lerpf(2.9, 2.2, v) * (1.0 + 0.16 * sin(v * PI))
		var belly := sin(v * PI) * 1.15 * (1.0 - 0.8 * u * u)
		return Vector3(u * wide, 6.0 - 3.1 * v + belly * 0.8, -0.4 - 4.3 * v - belly * 0.7)
	for i in cols:
		for j in rows:
			var u := (i + 0.5) / cols * 2.0 - 1.0
			var v := (j + 0.5) / rows
			var p: Vector3 = at.call(i * 2.0 / cols - 1.0, j / float(rows))
			var q: Vector3 = at.call((i + 1) * 2.0 / cols - 1.0, j / float(rows))
			var r: Vector3 = at.call((i + 1) * 2.0 / cols - 1.0, (j + 1.0) / rows)
			var s: Vector3 = at.call(i * 2.0 / cols - 1.0, (j + 1.0) / rows)
			cloth.quad(p, q, r, s, (_stripes(u, v) if plain else _sail(u, v)), Vector3(0, 2.0, 1.5))
			var behind := Vector3(0, -0.08, 0.06)
			cloth.quad(p + behind, q + behind, r + behind, s + behind, (_stripes(u, v) if plain else _sail(u, v)), (p + r) * 0.5 + Vector3(0, 3.0, -3.0))
	var mesh := _bind(figures, wood, trim, 0.06)
	var body: ShaderMaterial = figures.ink(Color.WHITE, INK, 0.07)
	(body.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, 0.13)
	cloth.commit(mesh, body)
	return mesh


## The sail's drawing: ears, a long wedge of a face, red eyes, two teeth, and a
## hem torn into strips. `v` runs down it, so the face looks ahead of the ship.
static func _sail(u: float, v: float) -> Color:
	var x := absf(u)
	if x > 0.95 or v < 0.05:
		return INK
	# Seams of the bolts of cloth.
	if v > 0.90 and fposmod(u * 4.0, 1.0) < 0.5:
		return INK
	var y := v * 1.06
	var ear := Vector2(x - 0.52, (y - 0.24) * 1.25).length()
	if ear < 0.25:
		return LINEN if ear < 0.14 else INK
	var half := lerpf(0.56, 0.13, smoothstep(0.20, 0.84, y))
	if y > 0.17 and y < 0.90 and x < half:
		if y > 0.74 and x > 0.02:
			return BONE
		if Vector2(x - 0.27, (y - 0.45) * 1.2).length() < 0.115:
			return RED
		return INK
	# Whiskers.
	for k in 3:
		if x > 0.1 and x < 0.80 and absf(y - (0.64 + 0.07 * k) - (x - 0.2) * (0.10 * k - 0.12)) < 0.016:
			return INK
	return BONE


## The other sail: black, a bone stripe to every bolt, and the plague's red spot.
static func _stripes(u: float, v: float) -> Color:
	var x := absf(u)
	if x > 0.94 or v < 0.05 or v > 0.90 and fposmod(u * 4.0, 1.0) < 0.5:
		return INK
	var spot := Vector2(u, (v - 0.46) * 1.35).length()
	if spot < 0.34:
		return INK if spot > 0.27 else RED
	return BONE if fposmod(u * 2.5 + 0.5, 1.0) < 0.56 else INK


## A tail for an oar: one long, root at the origin, blade along -Z.
static func oar(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	b.tube([Vector3(0, 0, 0), Vector3(0.05, 0.10, -0.3), Vector3(-0.03, 0.06, -0.6), Vector3(0.04, -0.06, -0.85), Vector3(0.10, -0.02, -1.0)], [0.055, 0.06, 0.05, 0.035, 0.012], FUR, 5)
	var trim := Shrouds.Block.new()
	for k in 5:
		trim.box(Vector3(0.02, 0.09, -0.16 - k * 0.14), Vector3(0.12, 0.03, 0.022), Basis.IDENTITY, GREY)
	return _bind(figures, b, trim, 0.03)


static func anchor(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	b.tube([Vector3(0, 0, 0), Vector3(0, 3.4, 0)], [0.24, 0.20], FUR, 6)
	b.tube([Vector3(-1.3, 2.9, 0), Vector3(0, 3.0, 0), Vector3(1.3, 2.9, 0)], [0.14, 0.2, 0.14], FUR, 5)
	b.tube([Vector3(-1.9, 1.4, 0), Vector3(-1.4, 0.4, 0), Vector3(0, -0.1, 0), Vector3(1.4, 0.4, 0), Vector3(1.9, 1.4, 0)], [0.06, 0.26, 0.32, 0.26, 0.06], FUR, 6)
	for side: float in [-1.0, 1.0]:
		trim.tube([Vector3(side * 1.75, 1.0, 0), Vector3(side * 1.1, 1.5, 0), Vector3(side * 1.9, 2.1, 0)], [0.06, 0.24, 0.03], BONE, 4)
	trim.tube([Vector3(0.45, 3.7, 0), Vector3(0, 4.15, 0), Vector3(-0.45, 3.7, 0), Vector3(0, 3.3, 0), Vector3(0.45, 3.7, 0)], [0.12, 0.12, 0.12, 0.12, 0.12], BONE, 5)
	return _bind(figures, b, trim, 0.09)


## The bow wave: a black ridge bent round the stem that curls over ahead of it,
## with a bone crest of teeth. Each drawing moves the teeth along.
static func wave(figures: Node, drawing: int) -> ArrayMesh:
	var water := Shrouds.Block.new()
	var crest := Shrouds.Block.new()
	var steps := 44
	var last := []
	for i in steps + 1:
		var s := i / float(steps) * 2.0 - 1.0       # -1 port quarter .. 1 starboard quarter
		var bend := s * 1.75
		var out := Vector3(sin(bend), 0, -cos(bend))
		var foot := Vector3(out.x * 3.5, 0, out.z * 5.2 - 4.2)
		if absf(s) > 0.5:
			foot += Vector3(signf(s) * 0.9, 0, 4.2) * (absf(s) - 0.5) * 2.0
		var tall := (2.5 * pow(1.0 - absf(s), 0.75) + 0.35) * (0.9 + 0.14 * sin(i * 1.7 + drawing * 2.1) + 0.06 * sin(i * 2.9 - drawing))
		var tooth := 0.62 * absf(fposmod(i * 0.34 + drawing / 3.0, 1.0) - 0.5) * 2.0 * (0.6 + 0.4 * sin(i * 1.3))
		last.append([
			foot - out * 1.7 + Vector3.UP * 0.05,
			foot - out * 0.5 + Vector3.UP * tall * 0.62,
			foot + out * 0.15 + Vector3.UP * tall,
			foot + out * (0.62 + tall * 0.24) + Vector3.UP * (tall * (0.96 + tooth * 0.2)),
			foot + out * (0.95 + tall * 0.34 + tooth) + Vector3.UP * tall * (0.62 - tooth * 0.5),
			foot + out * 0.62 + Vector3.UP * tall * 0.34,
			foot + out * 1.25 + Vector3.UP * 0.02,
		])
	for i in steps:
		var a: Array = last[i]
		var b: Array = last[i + 1]
		var heart: Vector3 = (a[0] + b[0] + a[6] + b[6]) * 0.25 + Vector3.UP * 0.2
		for k in 6:
			var target := crest if k == 2 or (k == 3 and fposmod(i * 0.34 + drawing / 3.0, 1.0) < 0.66) else water
			var ink := BONE if target == crest else (BONE if (k == 1 and fposmod(i * 0.27 + drawing / 3.0, 1.0) < 0.13) else (GREY if k == 0 and (i + drawing) % 6 == 0 else INK))
			target.quad(a[k], b[k], b[k + 1], a[k + 1], ink, heart if k < 3 else (a[k] + b[k]) * 0.5 + Vector3.DOWN * 0.2)
	return _bind(figures, water, crest, 0.06)


## One swell of the wake: a low black hump with a broken bone crest.
static func swell(figures: Node, drawing: int) -> ArrayMesh:
	var water := Shrouds.Block.new()
	var crest := Shrouds.Block.new()
	var steps := 18
	var last := []
	for i in steps + 1:
		var s := i / float(steps) * 2.0 - 1.0
		var tall := 0.62 * (1.0 - s * s) * (0.85 + 0.25 * sin(i * 2.2 + drawing * 2.1)) + 0.03
		var z := 0.55 * s * s
		last.append([Vector3(s * 2.2, 0.02, z + 0.75), Vector3(s * 2.2, tall * 0.8, z + 0.25), Vector3(s * 2.2, tall, z), Vector3(s * 2.2, tall * 0.5, z - 0.35), Vector3(s * 2.2, 0.02, z - 0.65)])
	for i in steps:
		for k in 4:
			var bone := k == 2 and (i + drawing * 2) % 5 != 0
			(crest if bone else water).quad(last[i][k], last[i + 1][k], last[i + 1][k + 1], last[i][k + 1], BONE if bone else INK, Vector3(last[i][2].x, -0.4, last[i][2].z))
	return _bind(figures, water, crest, 0.05)


static func _bind(figures: Node, body: RefCounted, trim: RefCounted, rim_width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	body.commit(mesh, figures.ink(Color.WHITE, BONE, rim_width))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh
