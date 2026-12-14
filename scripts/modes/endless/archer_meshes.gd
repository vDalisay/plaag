extends RefCounted
## The archers, cut as one block per pose: a hooded man with a dagged mantle, a
## bow taller than he is and a sheaf of feathers at his hip. +Z is where he
## shoots. Black inside a bone rim; the bow and the arrows bone inside an ink
## one; the feathers the enemy's ink.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block
const BONE := Color("f4e6c3")
const LINEN := Color("d9c69c")
const GREY := Color("6b6157")
const INK := Color("191512")
const DARK := Color("2b241e")
const TRIM := preload("res://scripts/style/enemy_ink.gd").KEY

## Elevation of the aim in degrees, how far the string is drawn (-1: hanging at
## the side), the lean back, and the strides of the two legs.
const POSES := {
	"stand": {"draw": -1.0},
	"walk0": {"draw": -1.0, "step": 0.40, "lean": 0.10, "bob": 0.0},
	"walk1": {"draw": -1.0, "step": 0.08, "lean": 0.06, "bob": 0.09},
	"walk2": {"draw": -1.0, "step": -0.40, "lean": 0.10, "bob": 0.0},
	"walk3": {"draw": -1.0, "step": -0.08, "lean": 0.06, "bob": 0.09},
	"nock": {"draw": 0.12, "aim": 8.0, "step": 0.24, "lean": 0.16, "arrow": true},
	"draw": {"draw": 0.55, "aim": 20.0, "step": 0.30, "lean": -0.06, "arrow": true},
	"hold": {"draw": 1.0, "aim": 28.0, "step": 0.36, "lean": -0.30, "arrow": true},
	"loose": {"draw": 0.0, "aim": 26.0, "step": 0.36, "lean": -0.12, "open": true},
	"kneel_nock": {"kneel": 1.0, "draw": 0.12, "aim": 8.0, "lean": 0.14, "arrow": true},
	"kneel_draw": {"kneel": 1.0, "draw": 0.55, "aim": 20.0, "lean": -0.04, "arrow": true},
	"kneel_hold": {"kneel": 1.0, "draw": 1.0, "aim": 28.0, "lean": -0.26, "arrow": true},
	"kneel_loose": {"kneel": 1.0, "draw": 0.0, "aim": 26.0, "lean": -0.10, "open": true},
	"knife0": {"knife": 0.0, "step": 0.34, "lean": 0.05},
	"knife1": {"knife": 1.0, "step": -0.30, "lean": 0.42},
	"fall": {"knife": -1.0, "step": 0.5, "lean": -0.55},
}


static func archer(figures: Node, pose: Dictionary) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	var body := _body(dark, pale, pose)
	_hood(dark, pale, body, float(pose.get("lean", 0.0)))
	_quiver(dark, pale, red, body)
	if pose.has("knife"):
		_knife_arms(dark, pale, body, float(pose.knife))
	else:
		_bow_arms(dark, pale, red, body, pose)
	return _bind(figures, dark, pale, red)


## The captain: a broad hat with a feather, a tabard, one arm up to a staff.
static func captain(figures: Node, pose: Dictionary, reach: Vector3) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	var body := _body(dark, pale, pose)
	var head: Vector3 = body.neck + Vector3(0, 0.24, 0.02)
	dark.tube([body.neck, head, head + Vector3(0, 0.20, 0)], [0.15, 0.22, 0.17], DARK, 8)
	_face(pale, dark, head + Vector3(0, -0.02, 0.15), 1.1)
	# The hat: a brim turned up at one side, the feather lying along it.
	var rim: Array[Vector3] = []
	for k in 12:
		var a := TAU * k / 12
		rim.append(head + Vector3(cos(a) * 0.56, 0.18 + 0.15 * maxf(0.0, cos(a)), sin(a) * 0.48))
	for k in 12:
		dark.tri(head + Vector3(0, 0.36, 0), rim[k], rim[(k + 1) % 12], INK, head)
		dark.tri(head + Vector3(0, 0.12, 0), rim[k], rim[(k + 1) % 12], INK, head + Vector3(0, 1, 0))
	dark.tube([head + Vector3(0, 0.2, 0), head + Vector3(0, 0.42, 0), head + Vector3(0, 0.52, 0)], [0.28, 0.26, 0.06], INK, 8)
	var last := head + Vector3(0.18, 0.36, 0.12)
	for k in 5:
		var t := (k + 1) / 5.0
		var next := head + Vector3(0.18 - 0.5 * t, 0.40 + 0.42 * sin(t * 2.4), 0.10 - 0.95 * t)
		red.quad(last + Vector3(0.11, 0, 0.05), next + Vector3(0.13 * (1.15 - t), 0, 0.05), next - Vector3(0.15 * (1.15 - t), 0, 0.05), last - Vector3(0.12, 0, 0.05), TRIM, last - Vector3.UP)
		last = next
	# The tabard, bone with a black bar.
	var chest: Vector3 = body.chest
	var hem: Vector3 = body.hip + Vector3(0, -0.34, 0.36)
	pale.quad(chest + Vector3(-0.22, 0.12, 0.27), chest + Vector3(0.22, 0.12, 0.27), hem + Vector3(0.24, 0, 0), hem + Vector3(-0.24, 0, 0), BONE, body.hip - Vector3(0, 0, 1))
	dark.quad(chest + Vector3(-0.05, 0.1, 0.31), chest + Vector3(0.05, 0.1, 0.31), hem + Vector3(0.06, 0.02, 0.05), hem + Vector3(-0.06, 0.02, 0.05), INK, body.hip - Vector3(0, 0, 1))
	var right: Vector3 = chest + Vector3(-0.30, 0.08, 0.0)
	var hand := right + reach
	_arm(dark, pale, right, hand, Vector3(-0.1, -0.08, 0.0))
	var left: Vector3 = chest + Vector3(0.30, 0.08, 0.0)
	_arm(dark, pale, left, left + Vector3(0.16, -0.5, 0.2), Vector3(0.16, 0.0, -0.1))
	# His sword hangs behind him.
	pale.tube([body.hip + Vector3(0.28, 0.1, 0.22), body.hip + Vector3(0.40, -0.42, -0.62)], [0.045, 0.02], BONE, 4)
	return _bind(figures, dark, pale, red)


## Where a captain's hand is, for his flag.
static func hand_of(reach: Vector3) -> Vector3:
	return Vector3(-0.30, 1.62, 0.0) + reach


## The flag faces the page whichever way its bearer does: a long swallowtail
## with a bone edge on a black staff.
static func flag(figures: Node, wave: int) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	dark.tube([Vector3(0, -0.9, 0), Vector3(0, 2.75, 0)], [0.06, 0.05], INK, 6)
	pale.tube([Vector3(0, 2.72, 0), Vector3(0, 2.92, 0), Vector3(0, 3.12, 0)], [0.04, 0.11, 0.01], BONE, 6)
	var rows := []
	var steps := 7
	for k in steps + 1:
		var t := k / float(steps)
		var bend := sin(t * 5.2 + wave * PI) * 0.22 * t
		rows.append([Vector3(0.06 + 2.15 * t, 2.62 + bend - 0.16 * t, 0.1 * sin(t * 4.0)), Vector3(0.06 + 2.15 * t, 1.42 + bend + 0.12 * t, 0.1 * sin(t * 4.0))])
	for k in steps:
		var a: Vector3 = rows[k][0]
		var b: Vector3 = rows[k + 1][0]
		var c: Vector3 = rows[k + 1][1]
		var d: Vector3 = rows[k][1]
		if k >= steps - 3:
			# The two tails.
			var u := (k - (steps - 3)) / 3.0
			var v := (k + 1 - (steps - 3)) / 3.0
			var m0 := (a + d) * 0.5
			var m1 := (b + c) * 0.5
			red.quad(a, b, m1.lerp(b, v), m0.lerp(a, u), TRIM, a - Vector3(0, 0, 1))
			red.quad(m0.lerp(d, u), m1.lerp(c, v), c, d, TRIM, a - Vector3(0, 0, 1))
			continue
		red.quad(a, b, c, d, TRIM, a - Vector3(0, 0, 1))
		if k < 3:
			# A cut bone bend across the hoist.
			pale.quad(a.lerp(d, 0.30) + Vector3(0, 0, 0.03), b.lerp(c, 0.40) + Vector3(0, 0, 0.03), b.lerp(c, 0.60) + Vector3(0, 0, 0.03), a.lerp(d, 0.50) + Vector3(0, 0, 0.03), BONE, a - Vector3(0, 0, 1))
	return _bind(figures, dark, pale, red)


## A shield as tall as a kneeling man, propped in the street.
static func pavise(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	var cols := 5
	var top: Array[Vector3] = []
	var low: Array[Vector3] = []
	for k in cols:
		var x := lerpf(-0.62, 0.62, k / float(cols - 1))
		var out := 0.22 * (1.0 - pow(x / 0.62, 2.0))
		top.append(Vector3(x * 0.9, 1.82 - 0.16 * pow(x / 0.62, 2.0), out))
		low.append(Vector3(x, 0.0, out))
	for k in cols - 1:
		dark.quad(low[k], low[k + 1], top[k + 1], top[k], INK, Vector3(0, 0.9, -2.0))
		dark.quad(low[k] - Vector3(0, 0, 0.09), low[k + 1] - Vector3(0, 0, 0.09), top[k + 1] - Vector3(0, 0, 0.09), top[k] - Vector3(0, 0, 0.09), DARK, Vector3(0, 0.9, 2.0))
		dark.quad(top[k], top[k + 1], top[k + 1] - Vector3(0, 0, 0.09), top[k] - Vector3(0, 0, 0.09), DARK, Vector3(0, 0.9, 0))
	# The ridge and a cut cross, painted.
	var up := Vector3(0, 0.07, 0.27)
	red.quad(Vector3(-0.10, 0.10, 0.26), Vector3(0.10, 0.10, 0.26), Vector3(0.08, 1.70, 0.27), Vector3(-0.08, 1.70, 0.27), TRIM, Vector3(0, 0.9, -2))
	red.quad(Vector3(-0.44, 1.02, 0.20), Vector3(0.0, 1.02, 0.28), Vector3(0.0, 1.26, 0.28), Vector3(-0.42, 1.26, 0.20), TRIM, Vector3(0, 0.9, -2))
	red.quad(Vector3(0.0, 1.02, 0.28), Vector3(0.44, 1.02, 0.20), Vector3(0.42, 1.26, 0.20), Vector3(0.0, 1.26, 0.28), TRIM, Vector3(0, 0.9, -2))
	for s: float in [-1.0, 1.0]:
		for y: float in [0.28, 0.58]:
			pale.tri(Vector3(s * 0.50, y, 0.17) + up * 0.2, Vector3(s * 0.22, y + 0.06, 0.25) + up * 0.2, Vector3(s * 0.50, y + 0.13, 0.17) + up * 0.2, BONE, Vector3(0, 0.9, -2))
	dark.tube([Vector3(0, 1.3, -0.05), Vector3(0, 0.0, -0.75)], [0.06, 0.06], DARK, 4)
	return _bind(figures, dark, pale, red)


## Length one, point first along -Z.
static func arrow(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	red.box(Vector3(0, 0, 0.06), Vector3(0.12, 0.12, 0.80), Basis.IDENTITY, TRIM)
	pale.box(Vector3(0, 0, -0.38), Vector3(0.12, 0.12, 0.16), Basis.IDENTITY, BONE)
	dark.tube([Vector3(0, 0, -0.40), Vector3(0, 0, -0.43), Vector3(0, 0, -0.54)], [0.03, 0.15, 0.01], INK, 4)
	for turn: float in [0.0, PI * 0.5]:
		var side := Vector3(cos(turn), sin(turn), 0)
		for s: float in [-1.0, 1.0]:
			red.quad(side * s * 0.05 + Vector3(0, 0, 0.22), side * s * 0.29 + Vector3(0, 0, 0.34), side * s * 0.29 + Vector3(0, 0, 0.52), side * s * 0.05 + Vector3(0, 0, 0.46), TRIM, side * s * -4.0)
	return _bind(figures, dark, pale, red, 0.035)


## An arrow come down in the street, up +Y from its foot at the origin: no longer
## the danger, so a black shaft with one sliver of light, only the fletching in
## the enemy's trim, ragged, and the dirt it threw up lying flat round its foot.
## Lean it with a shear (volleys.gd), so the clods stay on the ground.
static func stuck_arrow(figures: Node) -> ArrayMesh:
	var dark := Block.new()
	var pale := Block.new()
	var red := Block.new()
	dark.tube([Vector3(0, -0.06, 0), Vector3(0.01, 0.50, 0), Vector3(0, 1.02, 0)], [0.075, 0.062, 0.05], INK, 5)
	pale.tube([Vector3(0.035, 0.22, 0.035), Vector3(0.04, 0.52, 0.04), Vector3(0.035, 0.74, 0.035)], [0.004, 0.026, 0.002], BONE, 4)
	pale.box(Vector3(0, 1.06, 0), Vector3(0.10, 0.07, 0.10), Basis(Vector3.UP, 0.5), BONE)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		var out := Vector3(cos(a), 0, sin(a))
		var wide: float = [0.21, 0.15, 0.24][i]
		var low: float = [0.66, 0.72, 0.62][i]
		for s: float in [-1.0, 1.0]:
			red.quad(out * 0.04 + Vector3(0, low, 0), out * wide + Vector3(0, low + 0.12, 0), out * wide * 0.85 + Vector3(0, 0.99, 0), out * 0.04 + Vector3(0, 1.01, 0), TRIM, Vector3(out.z, 0, -out.x) * s * 4.0 + Vector3(0, 0.8, 0))
	for i in 5:
		var a := TAU * i / 5.0 + float([0.0, 0.3, -0.2, 0.5, 0.1][i])
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(out.z, 0, -out.x)
		var far: float = [0.34, 0.22, 0.40, 0.18, 0.29][i]
		dark.tri(out * 0.07 + side * 0.06 + Vector3(0, 0.03, 0), out * 0.07 - side * 0.06 + Vector3(0, 0.03, 0), out * far + side * 0.02 + Vector3(0, 0.03, 0), INK, Vector3(0, -1, 0))
	return _bind(figures, dark, pale, red, 0.035)


# ------------------------------------------------------------------ the parts
static func _body(dark: Block, pale: Block, pose: Dictionary) -> Dictionary:
	var kneel: float = pose.get("kneel", 0.0)
	var lean: float = pose.get("lean", 0.0)
	var step: float = pose.get("step", 0.16)
	var bob: float = pose.get("bob", 0.0)
	var hip := Vector3(0, 0.94 - 0.40 * kneel + bob, 0)
	var chest := hip + Vector3(0, 0.60 - absf(lean) * 0.10, lean * 0.55)
	var neck := chest + Vector3(0, 0.20, lean * 0.20)
	# The tunic, belted.
	dark.tube([hip + Vector3(0, -0.36, -lean * 0.05), hip, hip + Vector3(0, 0.20, lean * 0.15), chest, neck], [0.40, 0.31, 0.23, 0.32, 0.14], INK, 10)
	for k in 5:
		# Folds in the skirt, cut out of it.
		var a := TAU * k / 5 + 0.3
		var out := Vector3(sin(a), 0, cos(a))
		var side := Vector3(out.z, 0, -out.x) * 0.05
		pale.tri(hip + out * 0.43 + Vector3(0, -0.34, 0) - side, hip + out * 0.43 + Vector3(0, -0.34, 0) + side, hip + out * 0.33 + Vector3(0, -0.04, 0), LINEN, hip)
	pale.tube(_ring(hip + Vector3(0, 0.10, lean * 0.1), 0.275), _same(0.045, 9), LINEN, 4)
	for s: float in [-1.0, 1.0]:
		var top := hip + Vector3(s * 0.15, -0.1, 0)
		var forward := step * s
		var foot := Vector3(s * 0.20, 0.07, forward)
		var knee := (top + foot) * 0.5 + Vector3(0, 0.02, 0.14)
		if kneel > 0.0:
			# One knee down, the other foot set.
			knee = Vector3(s * 0.22, 0.12, 0.02) if s < 0.0 else Vector3(s * 0.2, 0.56, 0.42)
			foot = Vector3(s * 0.22, 0.08, -0.48) if s < 0.0 else Vector3(s * 0.2, 0.07, 0.36)
		dark.tube([top, knee, foot], [0.15, 0.115, 0.09], INK, 6)
		dark.tube([foot + Vector3(0, 0.02, -0.10), foot + Vector3(0, 0.0, 0.24)], [0.11, 0.07], DARK, 5)
		pale.tube(_ring((knee + foot) * 0.5, 0.115), _same(0.028, 9), LINEN, 3)
	return {"hip": hip, "chest": chest, "neck": neck}


static func _ring(at: Vector3, r: float) -> Array:
	var out := []
	for k in 9:
		out.append(at + Vector3(cos(TAU * k / 8) * r, 0, sin(TAU * k / 8) * r))
	return out


static func _same(w: float, n: int) -> Array:
	var out := []
	for k in n:
		out.append(w)
	return out


static func _hood(dark: Block, pale: Block, body: Dictionary, lean: float) -> void:
	var neck: Vector3 = body.neck
	var head := neck + Vector3(0, 0.22, lean * 0.12 + 0.03)
	# The mantle, dagged.
	var points := 16
	for k in points:
		var a := TAU * k / points
		var b := TAU * (k + 1) / points
		var low := neck + Vector3(cos(a) * 0.46, -0.30 + (0.16 if k % 2 else 0.0), sin(a) * 0.42)
		var low2 := neck + Vector3(cos(b) * 0.46, -0.30 + (0.0 if k % 2 else 0.16), sin(b) * 0.42)
		var up := neck + Vector3(cos(a) * 0.17, 0.10, sin(a) * 0.17)
		var up2 := neck + Vector3(cos(b) * 0.17, 0.10, sin(b) * 0.17)
		dark.quad(low, low2, up2, up, LINEN if k % 4 < 2 else INK, neck - Vector3(0, 0.6, 0))
	# The hood comes to a point that hangs down the back.
	dark.tube([neck + Vector3(0, 0.02, 0), head + Vector3(0, 0.0, -0.01), head + Vector3(0, 0.20, -0.05), head + Vector3(0, 0.36, -0.20), head + Vector3(0, 0.30, -0.48), head + Vector3(0.04, 0.04, -0.66)],
			[0.17, 0.27, 0.23, 0.13, 0.07, 0.02], GREY, 9)
	_face(pale, dark, head + Vector3(0, -0.01, 0.20), 1.0)


## A pale wedge of face in the shadow of what he wears, the eyes two cuts.
static func _face(pale: Block, dark: Block, at: Vector3, size: float) -> void:
	var heart := at - Vector3(0, 0, 1)
	var brow := [at + Vector3(-0.16, 0.10, 0.02) * size, at + Vector3(0.16, 0.10, 0.02) * size]
	pale.quad(brow[0], brow[1], at + Vector3(0.11, -0.10, 0.07) * size, at + Vector3(-0.11, -0.10, 0.07) * size, LINEN, heart)
	pale.tri(at + Vector3(0.11, -0.10, 0.07) * size, at + Vector3(-0.11, -0.10, 0.07) * size, at + Vector3(0, -0.20, 0.04) * size, LINEN, heart)
	for s: float in [-1.0, 1.0]:
		dark.tri(at + Vector3(s * 0.13, 0.07, 0.10) * size, at + Vector3(s * 0.03, 0.02, 0.11) * size, at + Vector3(s * 0.11, 0.0, 0.10) * size, INK, heart)


static func _quiver(dark: Block, pale: Block, red: Block, body: Dictionary) -> void:
	var hip: Vector3 = body.hip
	var low := hip + Vector3(-0.32, -0.42, -0.30)
	var mouth := hip + Vector3(-0.40, 0.34, -0.08)
	dark.tube([low, mouth], [0.12, 0.17], DARK, 7)
	pale.tube([low.lerp(mouth, 0.86), low.lerp(mouth, 0.96)], [0.18, 0.18], BONE, 7)
	var along := (mouth - low).normalized()
	for k in 7:
		var a := TAU * k / 7
		var out := Vector3(cos(a), 0, sin(a))
		var base := mouth + out * 0.09
		var tip := base + along * 0.40 + out * 0.15
		pale.tube([base, tip], [0.022, 0.022], BONE, 3)
		var side := out.cross(along).normalized() * 0.12
		red.quad(base + along * 0.10 - side, base + along * 0.10 + side, tip + along * 0.12 + side * 1.3, tip + along * 0.12 - side * 1.3, TRIM, hip)
		red.quad(base + along * 0.10 - out * 0.08, base + along * 0.10 + out * 0.08, tip + along * 0.12 + out * 0.12, tip + along * 0.12 - out * 0.12, TRIM, hip + side)


static func _arm(dark: Block, pale: Block, shoulder: Vector3, hand: Vector3, bend: Vector3) -> void:
	var elbow := (shoulder + hand) * 0.5 + bend
	dark.tube([shoulder + Vector3(0, 0.03, 0), elbow, hand], [0.15, 0.12, 0.085], INK, 6)
	pale.tube([hand - (hand - elbow).normalized() * 0.05, hand + (hand - elbow).normalized() * 0.11], [0.085, 0.07], LINEN, 5)


static func _bow_arms(dark: Block, pale: Block, red: Block, body: Dictionary, pose: Dictionary) -> void:
	var chest: Vector3 = body.chest
	var left := chest + Vector3(0.30, 0.10, 0.02)
	var right := chest + Vector3(-0.30, 0.10, 0.0)
	var draw: float = pose.draw
	var grip: Vector3
	var axis: Vector3
	var aim: Vector3
	if draw < 0.0:
		# At the side, its foot by his own.
		grip = left + Vector3(0.22, -0.56, 0.14)
		axis = Vector3(0.16, 1.0, -0.10).normalized()
		aim = Vector3(0.75, 0, 0.66).normalized()
		_arm(dark, pale, left, grip, Vector3(0.12, 0.02, -0.06))
		_arm(dark, pale, right, right + Vector3(-0.10, -0.54, 0.10), Vector3(-0.10, 0.0, -0.04))
	else:
		var e := deg_to_rad(float(pose.aim))
		aim = Vector3(0, sin(e), cos(e))
		var across := Vector3(0, cos(e), -sin(e))
		# Canted hard over, so that its whole curve shows from above the roofs.
		axis = (across * cos(0.95) + Vector3.RIGHT * sin(0.95)).normalized()
		grip = left + aim * 0.70 + Vector3(-0.12, 0.0, 0.0)
		var nock := grip - aim * lerpf(0.34, 1.02, draw) if not pose.get("open", false) else right + Vector3(-0.22, 0.10, -0.42)
		_arm(dark, pale, left, grip, Vector3(0.08, -0.08, 0.0))
		_arm(dark, pale, right, nock, Vector3(-0.26, 0.10, -0.16))
		if pose.get("arrow", false):
			var tip := nock + aim * 1.42
			pale.tube([nock, tip], [0.05, 0.05], BONE, 4)
			dark.tube([tip - aim * 0.02, tip, tip + aim * 0.22], [0.02, 0.13, 0.01], INK, 4)
			for s: Vector3 in [axis, axis.cross(aim)]:
				red.quad(nock + aim * 0.04 - s * 0.11, nock + aim * 0.04 + s * 0.11, nock + aim * 0.30 + s * 0.08, nock + aim * 0.30 - s * 0.08, TRIM, nock - axis.cross(aim) * 2.0 - axis)
	var path := []
	var widths := []
	var bent := 0.42 + 0.38 * maxf(0.0, draw)
	var tall := 1.36 - 0.16 * maxf(0.0, draw)
	for k in 11:
		var u := (k - 5) / 5.0
		path.append(grip + axis * u * tall - aim * (u * u * bent - 0.04))
		widths.append(lerpf(0.10, 0.05, absf(u)))
	pale.tube(path, widths, BONE, 5)
	dark.tube([grip - axis * 0.12, grip + axis * 0.12], [0.125, 0.125], INK, 5)
	var hook: Vector3 = (path[0] + path[10]) * 0.5
	if draw > 0.0:
		hook = grip - aim * lerpf(0.34, 1.02, draw)
	for end: Vector3 in [path[0], path[10]]:
		pale.tube([end, hook], [0.022, 0.022], BONE, 3)


static func _knife_arms(dark: Block, pale: Block, body: Dictionary, thrust: float) -> void:
	var chest: Vector3 = body.chest
	var left := chest + Vector3(0.30, 0.08, 0.0)
	var right := chest + Vector3(-0.30, 0.10, 0.0)
	var hand := right + Vector3(-0.20, 0.55, -0.15)
	var blade := Vector3(0.1, 0.5, 0.5)
	if thrust >= 1.0:
		hand = right + Vector3(0.12, -0.22, 0.62)
		blade = Vector3(0.1, -0.35, 0.65)
	elif thrust < 0.0:
		hand = right + Vector3(-0.50, 0.46, 0.1)
		blade = Vector3(-0.3, 0.5, 0.2)
	_arm(dark, pale, right, hand, Vector3(-0.14, 0.06, 0.0))
	_arm(dark, pale, left, left + (Vector3(0.40, 0.40, 0.1) if thrust < 0.0 else Vector3(0.26, 0.02, 0.36)), Vector3(0.14, 0.0, 0.0))
	pale.tube([hand, hand + blade * 0.35, hand + blade * 1.25], [0.05, 0.09, 0.01], BONE, 4)


static func _bind(figures: Node, dark: Block, pale: Block, red: Block, width := 0.095) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	dark.commit(mesh, figures.ink(Color.WHITE, BONE, width))
	pale.commit(mesh, figures.ink(Color.WHITE, INK, width * 0.42))
	red.commit(mesh, figures.flat(Color.WHITE))
	return mesh
