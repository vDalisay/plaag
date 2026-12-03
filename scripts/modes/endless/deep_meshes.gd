extends RefCounted
## What comes up with the limbs, cut as blocks: a hole broken in the paving, the
## water thrown up round a limb, and the robed people who kneel to what is below.

const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const BONE := Shrouds.BONE
const LINEN := Shrouds.LINEN
const GREY := Shrouds.GREY
const FUR := Shrouds.FUR
const INK := Shrouds.INK
const RED := Shrouds.RED


static func _bind(figures: Node, body: RefCounted, trim: RefCounted, rim: Color, rim_width: float) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	body.commit(mesh, figures.ink(Color.WHITE, rim, rim_width))
	if trim:
		trim.commit(mesh, figures.ink(Color.WHITE, INK, 0.0))
	return mesh


## Black, one across, with the paving stood up round it like teeth.
static func hole(figures: Node) -> ArrayMesh:
	var dark := Shrouds.Block.new()
	var stones := Shrouds.Block.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 19
	var n := 17
	var lip: Array[Vector3] = []
	for k in n:
		var a := TAU * (k + rng.randf_range(-0.25, 0.25)) / n
		lip.append(Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.84, 1.08) + Vector3.UP * 0.10)
	for k in n:
		dark.tri(Vector3(0, 0.10, 0), lip[k], lip[(k + 1) % n], INK, Vector3.DOWN)
	for k in n:
		var out := lip[k]
		out.y = 0.0
		var wide := rng.randf_range(0.20, 0.34)
		var tall := rng.randf_range(0.28, 0.62)
		var turn := Basis(Vector3.UP, atan2(out.x, out.z)) * Basis(Vector3.RIGHT, rng.randf_range(0.5, 1.1))
		stones.box(out * 1.06 + Vector3.UP * tall * 0.28, Vector3(wide, tall, 0.16), turn, [BONE, LINEN, GREY, LINEN, BONE][k % 5])
	# Cracks running out of it.
	for k in 7:
		var a := TAU * (k + rng.randf_range(-0.3, 0.3)) / 7
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-out.z, 0, out.x)
		var far := rng.randf_range(1.7, 2.6)
		var bent := side * rng.randf_range(-0.3, 0.3)
		dark.quad(out * 0.9 + side * 0.11 + Vector3.UP * 0.09, out * 0.9 - side * 0.11 + Vector3.UP * 0.09, out * far * 0.6 + bent - side * 0.06 + Vector3.UP * 0.09, out * far * 0.6 + bent + side * 0.06 + Vector3.UP * 0.09, INK, Vector3.DOWN)
		dark.tri(out * far * 0.6 + bent + side * 0.06 + Vector3.UP * 0.09, out * far * 0.6 + bent - side * 0.06 + Vector3.UP * 0.09, out * far + bent * 0.4 + Vector3.UP * 0.09, INK, Vector3.DOWN)
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, 0.045))
	stones.commit(mesh, figures.ink(Color.WHITE, INK, 0.05))
	return mesh


## Water thrown up in a ring, one of three drawings.
static func collar(figures: Node, drawing: int) -> ArrayMesh:
	var water := Shrouds.Block.new()
	var crest := Shrouds.Block.new()
	var n := 22
	var rows := []
	for k in n:
		var a := TAU * (k + 0.3 * sin(k * 2.7 + drawing)) / n
		var out := Vector3(cos(a), 0, sin(a))
		var spike := fposmod(sin(k * 12.9898 + drawing * 4.7) * 43758.5453, 1.0)
		var tall := 0.16 + 0.62 * spike * spike
		rows.append([out * 0.86 + Vector3.UP * 0.04, out * 1.04 + Vector3.UP * tall * 0.55, out * (1.16 + 0.25 * spike) + Vector3.UP * tall, out * (1.34 + 0.16 * spike) + Vector3.UP * tall * 0.30, out * 1.55 + Vector3.UP * 0.03])
	for k in n:
		var a: Array = rows[k]
		var b: Array = rows[(k + 1) % n]
		for j in 4:
			var bone := j == 2 and (k * 5 + drawing * 3) % 4 != 0
			(crest if bone else water).quad(a[j], b[j], b[j + 1], a[j + 1], BONE if bone else INK, (a[2] + b[2]) * 0.4 + Vector3.DOWN * 0.3)
		water.tri(Vector3(0, 0.03, 0), a[0], b[0], INK, Vector3.DOWN)
	return _bind(figures, water, crest, BONE, 0.04)


## Someone in a robe too long for them. Pose 0 kneels with both arms up, 1 bows to
## the ground, 2 and 3 walk.
static func cultist(figures: Node, pose: int) -> ArrayMesh:
	var robe := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var kneel := pose < 2
	var bow := 0.95 if pose == 1 else (0.0 if kneel else 0.16)
	var waist := 0.62 if kneel else 1.05
	var sway := 0.0 if kneel else (0.10 if pose == 2 else -0.10)
	var hip := Vector3(sway, waist, 0.05)
	var lean := Basis(Vector3.RIGHT, bow)
	var neck := hip + lean * Vector3(-sway, 0.72, 0.0)
	var crown := neck + lean * Vector3(0, 0.55, 0.10)
	# The skirt, pooled on the ground behind them.
	var sides := 13
	var foot: Array[Vector3] = []
	var belt: Array[Vector3] = []
	for k in sides:
		var a := TAU * k / sides
		var drag := 1.0 + (0.55 if kneel else 0.25) * maxf(0.0, -sin(a))
		var fold := 1.0 + 0.16 * cos(a * 5.0 + pose)
		foot.append(Vector3(cos(a) * 0.62 * fold + sway * 1.6 * signf(sin(a + 0.4)), 0.03, sin(a) * 0.62 * fold * drag))
		belt.append(hip + Vector3(cos(a) * 0.30, 0, sin(a) * 0.26))
	for k in sides:
		var next := (k + 1) % sides
		robe.quad(foot[k], foot[next], belt[next], belt[k], BONE if k % 4 == 1 else INK, Vector3(0, waist * 0.5, 0))
		robe.tri(foot[next], foot[k], Vector3(0, 0.03, 0), INK, Vector3.UP)
	robe.tube([hip, hip + lean * Vector3(0, 0.34, 0.0), neck + lean * Vector3(0, -0.06, 0.0), neck], [0.30, 0.36, 0.33, 0.16], INK, 9)
	# A tall hood that folds over at the point; nothing in it but red.
	robe.tube([neck + lean * Vector3(0, -0.05, 0.0), neck + lean * Vector3(0, 0.16, 0.02), neck + lean * Vector3(0, 0.40, -0.02), crown + lean * Vector3(0, 0.30, -0.20), crown + lean * Vector3(0.06, 0.40, -0.52)], [0.18, 0.31, 0.27, 0.12, 0.02], INK, 8)
	var face := neck + lean * Vector3(0, 0.20, 0.26)
	trim.gem(face, lean * Vector3(0, 0.25, 0.97), 0.21, BONE)
	trim.gem(face + lean * Vector3(0, 0.02, 0.06), lean * Vector3(0, 0.25, 0.97), 0.165, INK)
	for side: float in [-1.0, 1.0]:
		trim.gem(face + lean * Vector3(side * 0.07, 0.04, 0.17), lean * Vector3(0, 0.4, 0.9), 0.045, RED)
		var shoulder := neck + lean * Vector3(side * 0.27, -0.14, 0)
		var elbow := shoulder + (Vector3(side * 0.36, 0.28, 0.16) if pose == 0 else lean * Vector3(side * 0.18, 0.05, 0.36) if pose == 1 else Vector3(side * 0.08, -0.30, 0.24))
		var hand := elbow + (Vector3(side * 0.10, 0.48, 0.08) if pose == 0 else Vector3(side * 0.02, -0.22, 0.46) if pose == 1 else Vector3(-side * 0.16, 0.06, 0.30))
		robe.tube([shoulder, elbow, hand], [0.15, 0.16, 0.24], INK, 6)
		trim.tube([hand, hand + (hand - elbow).normalized() * 0.24], [0.07, 0.05], BONE, 4)
	# The cord, and a cut down the back.
	for k in 8:
		var a := TAU * k / 8
		trim.box(hip + Vector3(cos(a) * 0.31, 0.02, sin(a) * 0.27), Vector3(0.2, 0.07, 0.05), Basis(Vector3.UP, PI * 0.5 - a), LINEN)
	return _bind(figures, robe, trim, BONE, 0.06)
