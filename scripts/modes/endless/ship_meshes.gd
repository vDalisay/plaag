extends RefCounted
## The Plague Ship, cut as blocks: a hull of black strakes with bone edges, a
## castle, a mast whose bellied sail carries a rat's face, an oar that is a tail,
## an anchor, and the tide of rats it all rides on. Forward is -Z and the helm,
## where the Lead Rat stands, is the origin.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED
const TIMBER := Color("463a30")

const BOW := -7.2               # where the stem stands
const STERN := 3.4
const DECK := 1.0
const BEHIND := Vector3(0, -0.08, 0.06)     # the back of the cloth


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
				var ink := INK if k != 3 else FUR
				wood.quad(rows[0], rows[2], rows[3], rows[1], ink, Vector3(0, 0.9, (z0 + z1) * 0.5))
			# The rail along the top, one whole line of bone: the ship's outline.
			var r0 := Vector3(side * a.x, a.y, z0)
			var r1 := Vector3(side * b.x, b.y, z1)
			trim.quad(r0 + Vector3(side * 0.10, 0.12, 0), r1 + Vector3(side * 0.10, 0.12, 0), r1 + Vector3(-side * 0.26, 0.12, 0), r0 + Vector3(-side * 0.26, 0.12, 0), BONE, Vector3(0, -9, 0))
			trim.quad(r0, r1, r1 + Vector3(side * 0.10, 0.12, 0), r0 + Vector3(side * 0.10, 0.12, 0), INK, Vector3(0, 0.9, (z0 + z1) * 0.5))
			# The deck: black, and a bone floor at the helm for the Lead Rat to stand on.
			var helm := z0 > -1.3
			for p in 3:
				var x0 := p / 3.0
				var x1 := (p + 1) / 3.0
				var plank: Color = BONE if helm and p < 2 else (FUR if (p + i / 5) % 2 else INK)
				var d0 := Vector3(0, DECK + 0.01, z0)
				var d1 := Vector3(0, DECK + 0.01, z1)
				trim.quad(d0 + Vector3(side * a.x * x0 * 0.92, 0, 0), d1 + Vector3(side * b.x * x0 * 0.92, 0, 0), d1 + Vector3(side * b.x * x1 * 0.92, 0, 0), d0 + Vector3(side * a.x * x1 * 0.92, 0, 0), plank, Vector3(0, -9, 0))
				if helm and p < 2 and i % 3 == 0:
					trim.box(d0.lerp(d1, 0.2) + Vector3(side * a.x * (x0 + x1) * 0.46, 0.02, 0), Vector3(a.x * 0.28, 0.02, 0.06), Basis.IDENTITY, INK)
	var back := _section(STERN)
	wood.quad(Vector3(-back.x * 0.5, back.z, STERN), Vector3(back.x * 0.5, back.z, STERN), Vector3(back.x, back.y, STERN), Vector3(-back.x, back.y, STERN), INK, Vector3(0, 1, 0))
	trim.box(Vector3(0, back.y + 0.06, STERN), Vector3(back.x * 2.0 + 0.2, 0.14, 0.3), Basis.IDENTITY, BONE)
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
	return _uncut(_bind(figures, wood, trim, 0.085))


## A low notched castle over the stern, behind the helm.
static func castle(figures: Node) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	wood.box(Vector3(0, 0.62, 0), Vector3(2.5, 1.25, 1.5), Basis.IDENTITY, INK)
	trim.box(Vector3(0, 1.28, 0), Vector3(2.7, 0.10, 1.7), Basis.IDENTITY, BONE)
	wood.box(Vector3(0, 1.34, 0), Vector3(2.2, 0.08, 1.2), Basis.IDENTITY, INK)
	for x in 4:
		for z: float in [-0.76, 0.76]:
			wood.box(Vector3(-1.1 + x * 0.73, 1.5, z), Vector3(0.40, 0.4, 0.2), Basis.IDENTITY, INK)
			trim.box(Vector3(-1.1 + x * 0.73, 1.72, z), Vector3(0.40, 0.06, 0.22), Basis.IDENTITY, BONE)
	return _bind(figures, wood, trim, 0.07)


## Mast, yard, crow's nest and a sail so full of wind that its belly faces the
## page: a rat's face cut in bone cloth. `plain` is the small striped one astern,
## which has no nest; set astern-first it never crosses the other.
static func mast(figures: Node, plain := false) -> ArrayMesh:
	var wood := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var cloth := Shrouds.Block.new()
	wood.tube([Vector3(0, 0.8, 0), Vector3(0, 3.4, 0.05), Vector3(0, 6.0, 0.12)], [0.26, 0.22, 0.12], INK, 6)
	wood.tube([Vector3(-3.0, 5.2, -0.35), Vector3(0, 5.4, -0.30), Vector3(3.0, 5.2, -0.35)], [0.12, 0.19, 0.12], INK, 5)
	if not plain:
		# The nest, like a tub of rats, and one red tail for a pennant.
		wood.tube([Vector3(0, 5.3, 0.12), Vector3(0, 5.4, 0.12), Vector3(0, 5.9, 0.12)], [0.2, 0.58, 0.74], INK, 9)
		for k in 9:
			var a := TAU * k / 9
			trim.box(Vector3(cos(a) * 0.74, 5.92, 0.12 + sin(a) * 0.74), Vector3(0.56, 0.12, 0.14), Basis(Vector3.UP, -a + PI * 0.5), BONE)
		trim.tube([Vector3(0, 5.9, 0.15), Vector3(0.3, 6.5, 0.4), Vector3(0.0, 6.7, 1.1), Vector3(0.5, 6.4, 1.9)], [0.10, 0.18, 0.12, 0.02], RED, 4)
	# The cloth is a coarse curve; what is cut on it is printed, so its edges are clean.
	var cols := 18
	var rows := 14
	var uvs := {}
	var at := func(u: float, v: float) -> Vector3:
		# v 0 at the yard, 1 at the foot. The belly swells forward and down.
		var wide := lerpf(2.9, 2.2, v) * (1.0 + 0.16 * sin(v * PI))
		var belly := sin(v * PI) * 1.05 * (1.0 - 0.8 * u * u)
		return Vector3(u * wide, 5.2 - 2.7 * v + belly * 0.8, -0.4 - 3.5 * v - belly * 0.6)
	for i in cols:
		for j in rows:
			var corner: Array[Vector3] = []
			for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				var uv := Vector2((i + c.x) / cols, (j + c.y) / rows)
				var p: Vector3 = at.call(uv.x * 2.0 - 1.0, uv.y)
				corner.append(p)
				uvs[(p * 400.0).round()] = uv
				uvs[((p + BEHIND) * 400.0).round()] = uv
			cloth.quad(corner[0], corner[1], corner[2], corner[3], BONE, Vector3(0, 2.0, 1.5))
			cloth.quad(corner[0] + BEHIND, corner[1] + BEHIND, corner[2] + BEHIND, corner[3] + BEHIND, BONE, (corner[0] + corner[2]) * 0.5 + Vector3(0, 3.0, -3.0))
	var print_of := Image.create(256, 256, false, Image.FORMAT_RGB8)
	for x in 256:
		for y in 256:
			var u := (x + 0.5) / 128.0 - 1.0
			print_of.set_pixel(x, y, _stripes(u, (y + 0.5) / 256.0) if plain else _sail(u, (y + 0.5) / 256.0))
	print_of.generate_mipmaps()
	var mesh := _bind(figures, wood, trim, 0.06)
	var body: ShaderMaterial = figures.ink(Color.WHITE, INK, 0.07, false)
	body.set_shader_parameter("albedo_texture", ImageTexture.create_from_image(print_of))
	(body.next_pass as ShaderMaterial).next_pass = figures.rim(BONE, 0.13)
	var bolt := ArrayMesh.new()
	cloth.commit(bolt, body)
	var arrays := bolt.surface_get_arrays(0)
	var map := PackedVector2Array()
	for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		map.append(uvs.get((p * 400.0).round(), Vector2.ZERO))
	arrays[Mesh.ARRAY_TEX_UV] = map
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(mesh.get_surface_count() - 1, body)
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
	var ear := _cut(Vector2(x - 0.52, (y - 0.24) * 1.25), 8, 0.3)
	if ear < 0.25:
		return LINEN if ear < 0.14 else INK
	var half := lerpf(0.56, 0.13, smoothstep(0.20, 0.84, y))
	if y > 0.17 and y < 0.90 and x < half:
		if y > 0.74 and x > 0.02:
			return BONE
		if _cut(Vector2(x - 0.27, (y - 0.45) * 1.2 - 0.25 * (x - 0.27)), 6, 0.1) < 0.115:
			return RED
		return INK
	# Whiskers.
	for k in 3:
		if x > 0.1 and x < 0.80 and absf(y - (0.64 + 0.07 * k) - (x - 0.2) * (0.10 * k - 0.12)) < 0.016:
			return INK
	return BONE


## How far out of a shape the knife made in `sides` straight cuts.
static func _cut(p: Vector2, sides: int, turn: float) -> float:
	var step := TAU / sides
	var a := fposmod(p.angle() + turn, TAU)
	return p.length() * cos(fposmod(a, step) - step * 0.5) * (1.0 + 0.05 * sin(floorf(a / step) * 2.7))


## The other sail: black, a bone stripe to every bolt, and the plague's red spot.
static func _stripes(u: float, v: float) -> Color:
	var x := absf(u)
	if x > 0.94 or v < 0.05 or v > 0.90 and fposmod(u * 4.0, 1.0) < 0.5:
		return INK
	var spot := _cut(Vector2(u, (v - 0.46) * 1.35), 9, 0.2)
	if spot < 0.34:
		return INK if spot > 0.27 else RED
	return BONE if fposmod(u * 2.5 + 0.5, 1.0) < 0.56 else INK


## A tail for an oar, with a blade to it: one long, root at the origin, along -Z.
static func oar(figures: Node) -> ArrayMesh:
	var b := Shrouds.Block.new()
	b.tube([Vector3(0, 0, 0), Vector3(0.05, 0.10, -0.3), Vector3(-0.03, 0.06, -0.6), Vector3(0.03, -0.04, -0.78), Vector3(0.06, -0.04, -0.92), Vector3(0.12, -0.02, -1.06)],
		[0.05, 0.055, 0.05, 0.075, 0.10, 0.012], INK, 5)
	return _bind(figures, b, Shrouds.Block.new(), 0.055)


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


## The tide it rides on: a black heap of rats bent round the stem, torn at the
## edge, where they climb over one another and fall. A thin bone line breaks along
## the crest, there are eyes in it, and black spray curls off ahead. Every rat in
## it is at its own point of the same lunge, so no two drawings are the same.
static func wave(figures: Node, drawing: int) -> ArrayMesh:
	var mass := Shrouds.Block.new()
	var cut := Shrouds.Block.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 71 + drawing * 13
	var steps := 56
	var rows := []
	var jag := 0.0
	for i in steps + 1:
		var s := i / float(steps) * 2.0 - 1.0
		jag = lerpf(jag, dice.randf_range(0.0, 0.55), 0.5)
		var edge := _tide_edge(s)
		var out: Vector3 = edge[1]
		var tall := _tide_height(s) * dice.randf_range(0.82, 1.16)
		var wide := 1.0 - pow(absf(s), 5.0)
		rows.append([edge[0] - out * 2.3 * wide + Vector3.UP * 0.05, edge[0] - out * 0.9 * wide + Vector3.UP * tall * 0.75,
			edge[0] + Vector3.UP * tall, edge[0] + out * (0.2 + 0.3 * jag) * wide + Vector3.UP * tall * 0.5, edge[0] + out * (0.2 + jag) * wide + Vector3.UP * 0.03])
	for i in steps:
		var a: Array = rows[i]
		var b: Array = rows[i + 1]
		for k in 4:
			mass.quad(a[k], b[k], b[k + 1], a[k + 1], INK, (a[0] + b[0] + a[4] + b[4]) * 0.25 + Vector3.DOWN * 0.6)
	var same := RandomNumberGenerator.new()
	same.seed = 4021
	var backs := Shrouds.Block.new()
	# They pour off to both sides. Those on the crest are lined in bone, so the line
	# breaks where they part; those at the edge are black on the page.
	for ring in 2:
		var count := 17 if ring else 24
		for n in count:
			var s := lerpf(-0.96, 0.96, (n + same.randf_range(0.1, 0.9)) / count)
			var late := same.randf()
			var size := same.randf_range(1.0, 1.7) * lerpf(1.15, 0.8, absf(s))
			var turn := -signf(s) * same.randf_range(0.15, 1.35) + same.randf_range(-0.4, 0.4)
			var row := same.randf()
			var rears := same.randf() < 0.45
			# Out over the edge, and back under the others.
			var go := fmod(late + drawing / 3.0, 1.0)
			var edge := _tide_edge(s)
			var out: Vector3 = (edge[1] as Vector3).rotated(Vector3.UP, turn)
			var climb := sin(go * PI)
			var at: Vector3 = edge[0] + (edge[1] as Vector3) * ((-0.75 + 0.5 * row if ring else 0.15 + 0.75 * row) + 0.6 * go)
			at.y = _tide_height(s) * (0.95 if ring else 0.3) + (0.5 if ring else 0.2) * climb
			var pitch := (0.45 if rears else -0.05) * climb - 0.25 * go * (1.0 if ring else 0.3)
			var b := Basis.looking_at(out, Vector3.UP) * Basis(Vector3.RIGHT, pitch)
			_tide_rat(backs if ring and same.randf() < 0.8 else mass, cut, Transform3D(b.scaled(Vector3.ONE * size), at), same.randf() < (0.6 if ring else 0.45), same.randf_range(-1.0, 1.0))
	# Eyes lower down, of those underneath.
	for n in 4:
		var s := same.randf_range(-0.7, 0.7)
		var edge := _tide_edge(s)
		for flank: float in [-0.2, 0.2]:
			cut.gem(edge[0] + (edge[1] as Vector3) * 0.4 + (edge[1] as Vector3).cross(Vector3.UP) * flank + Vector3.UP * _tide_height(s) * 0.95, ((edge[1] as Vector3) + Vector3.UP).normalized(), 0.14, RED)
	# Spray: hooked drops, flung wider in each drawing.
	for n in 15:
		var s := same.randf_range(-0.85, 0.85)
		var go := fmod(same.randf() + drawing / 3.0, 1.0)
		var edge := _tide_edge(s)
		var out: Vector3 = (edge[1] as Vector3).rotated(Vector3.UP, same.randf_range(-0.5, 0.5))
		var at: Vector3 = edge[0] + out * lerpf(0.9, 2.7, go) + Vector3.UP * (_tide_height(s) * 0.6 + 1.3 * sin(go * PI))
		var big := same.randf_range(0.6, 1.2) * (1.0 - 0.55 * go)
		var side := out.cross(Vector3.UP) * (1.0 if same.randf() < 0.5 else -1.0)
		mass.tube([at - out * 0.62 * big, at - out * 0.28 * big + Vector3.UP * 0.16 * big, at, at + out * 0.18 * big + side * 0.16 * big, at + side * 0.34 * big - out * 0.02],
			[0.012, 0.09 * big, 0.22 * big, 0.16 * big, 0.015], INK, 5)
	var mesh := _bind(figures, mass, cut, 0.0)
	backs.commit(mesh, figures.ink(Color.WHITE, BONE, 0.095))
	return _uncut(mesh)


## Where the tide's edge runs, and which way is out, from port quarter to starboard.
static func _tide_edge(s: float) -> Array:
	var bend := s * 1.5
	var out := Vector3(sin(bend), 0, -cos(bend))
	var at := Vector3(out.x * 2.9, 0, out.z * 4.6 - 4.4)
	var rest := maxf(0.0, absf(s) - 0.55) / 0.45
	at += Vector3(signf(s) * 0.5, 0, 2.6) * rest
	return [at, out]


static func _tide_height(s: float) -> float:
	return 1.35 * pow(1.0 - absf(s), 0.6) + 0.18


static var _rat_points := PackedVector3Array()

## One rat of the tide, nose along -Z: the Colony's own rat, broader and black,
## with an eye, an ear and a cut along the fur for what the light finds.
static func _tide_rat(mass: RefCounted, cut: RefCounted, at: Transform3D, eyes: bool, curl: float) -> void:
	if _rat_points.is_empty():
		var model := (preload("res://Assets/characters/swarm_rat/swarm_rat.glb") as PackedScene).instantiate()
		var arrays: Array = (model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.surface_get_arrays(0)
		for k: int in arrays[Mesh.ARRAY_INDEX]:
			_rat_points.append((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)[k] * Vector3(1.45, 1.1, 1.0))
		model.free()
	for p in _rat_points:
		# The spine bends with the way it runs.
		mass.points.append(at * (p + Vector3(curl * 0.22 * (p.z * p.z - 0.1), 0, 0)))
		mass.colors.append(INK)
	var k := at.basis.x.length()
	if absf(curl) > 0.35:
		mass.tube([at * Vector3(0, 0.12, 0.55), at * Vector3(curl * 0.30, 0.2, 0.95), at * Vector3(curl * 0.15, 0.2, 1.35), at * Vector3(curl * 0.6, 0.22, 1.62), at * Vector3(curl * 0.95, 0.2, 1.5)], [0.10 * k, 0.085 * k, 0.065 * k, 0.045 * k, 0.012], INK, 4)
	for side: float in [-1.0, 1.0]:
		if eyes:
			cut.gem(at * Vector3(side * 0.13, 0.36, -0.52), (at.basis * Vector3(side * 0.3, 0.95, -0.1)).normalized(), 0.062 * k, RED)
	if not eyes or curl > 0.0:
		var lean := 0.13 * signf(curl)
		cut.tri(at * Vector3(lean * 0.6, 0.44, 0.30), at * Vector3(lean * 0.6, 0.46, -0.14), at * Vector3(lean + 0.05 * signf(curl), 0.43, 0.10), BONE, at * Vector3(0, -1, 0))


## One swell of the wake: a few backs going under, and the crest they leave.
static func swell(figures: Node, drawing: int) -> ArrayMesh:
	var mass := Shrouds.Block.new()
	var cut := Shrouds.Block.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 311 + drawing * 7
	var same := RandomNumberGenerator.new()
	same.seed = 88
	for n in 6:
		var x := same.randf_range(-1.9, 1.9)
		var go := fmod(same.randf() + drawing / 3.0, 1.0)
		var size := same.randf_range(0.9, 1.4) * (1.1 - 0.25 * absf(x))
		var b := Basis(Vector3.UP, same.randf_range(-0.6, 0.6)) * Basis(Vector3.RIGHT, 0.4 - 0.8 * go)
		_tide_rat(mass, cut, Transform3D(b.scaled(Vector3.ONE * size), Vector3(x, 0.15 * sin(go * PI), 0.16 * x * x + 0.3 - 0.5 * go)), same.randf() < 0.2, same.randf_range(-1.0, 1.0))
	for n in 3:
		var x := dice.randf_range(-1.8, 1.4)
		cut.tube([Vector3(x, 0.5, 0.2), Vector3(x + 0.22, 0.56, 0.05), Vector3(x + dice.randf_range(0.35, 0.7), 0.5, 0.1)], [0.01, 0.05, 0.01], BONE, 4)
	return _bind(figures, mass, cut, 0.0)


## What can never stand before the Lead Rat is not opened for it.
static func _uncut(mesh: ArrayMesh) -> ArrayMesh:
	for i in mesh.get_surface_count():
		var pass_at := mesh.surface_get_material(i) as ShaderMaterial
		while pass_at:
			pass_at.set_shader_parameter("window_radius", 0.0)
			pass_at = pass_at.next_pass as ShaderMaterial
	return mesh


static func _bind(figures: Node, body: RefCounted, trim: RefCounted, rim_width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	body.commit(mesh, figures.ink(Color.WHITE, BONE, rim_width))
	trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh
