extends RefCounted
## The Captain salutes with his spade, then puts his whole weight on it.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Work := preload("res://scripts/modes/endless/bosses/work_clothes.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
const RIM := 0.10
const AIMED := {"draw": false, "shoulder": false, "dig": false}
const SHOWN := ["walk0", "shoulder", "dig", "walk2", "spent0", "ward1", "haul", "flinch"]

## Hip height, bow, step. The blade stays over the shoulder until the dig.
const POSES := {
	"walk0": Vector3(1.86, 7, 0.56), "walk1": Vector3(1.98, 3, 0.12),
	"walk2": Vector3(1.84, 11, -0.61), "walk3": Vector3(1.97, 6, -0.11),
	"draw": Vector3(1.62, 34, 0.48), "shoulder": Vector3(1.99, -25, 0.61),
	"dig": Vector3(1.24, 68, 0.81), "haul": Vector3(1.52, 48, 0.61),
	"ward0": Vector3(1.96, -8, 0.36), "ward1": Vector3(1.85, 10, 0.36),
	"spent0": Vector3(0.92, 48, 0.65), "spent1": Vector3(0.88, 55, 0.65),
	"flinch": Vector3(1.91, -39, -0.45), "kneel": Vector3(0.81, 14, -0.32),
	"collapse": Vector3(0.62, 68, -0.12), "fallen": Vector3(0.31, 88, 0.05),
}


static func drawing(action: String, t: float, _since: float, clock: float, stride: float) -> Array:
	match action:
		"mark_dig":
			return ["draw" if t < 0.23 else "shoulder", 0.0, 1.0]
		"recover":
			return ["dig" if t < 0.19 else "haul" if t < 0.82 else "draw", 0.0, 1.0]
	return Work.rest(action, t, clock, stride)


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Vector3 = POSES[name]
	var h := Work.coat(k, p, Vector3(0.93, 1.78, 0.62), 0.94, -0.14 * p.z)
	Work.boots(k, h, p.z, 0.25 if name == "walk1" else -0.25 if name == "walk3" else 0.0, 0.54)
	# Baldric diagonally over the double row of buttons. A high turned collar.
	var strap := []
	for i in 12:
		var u := i / 11.0
		strap.append(h.at(1.63 + 2.67 * u, -1.30 + 2.32 * u, 0.07))
	k.strap(k.pale, strap, Knife.taper(0.13, 0.19, 12), 0.07, Vector3.BACK, Knife.LINEN)
	for a: float in [-0.38, 0.42]:
		for u: float in [1.32, 2.54, 3.28]:
			k.marks.gem(h.at(u, a, 0.04), h.out(u, a), 0.095, BONE)
	var collar := h.middle(4.0)
	k.dark.tube([collar, collar + Vector3.UP * 0.29, collar + Vector3.UP * 0.60], [0.69, 0.75, 0.88], INK, 10)
	var at := h.middle(4.64) + Vector3(0.08, 0.41, 0.53)
	_helmet(k, at, Basis(Vector3.RIGHT, -0.52 + p.y * 0.006) * Basis(Vector3.BACK, 0.16))
	_spade(k, h, name, p)
	return k


static func _helmet(k: Knife, at: Vector3, b: Basis) -> void:
	Work.face(k, at, b, 1.23)
	var rim := at + b.y * 0.17
	k.dark.tube([rim - b.y * 0.09, rim, rim + b.y * 0.04, rim + b.y * 0.39, rim + b * Vector3(-0.12, 0.65, -0.07)], [0.87, 0.92, 0.62, 0.56, 0.26], INK, 12)
	k.sliver(rim + b * Vector3(-0.86, 0, 0.25), rim + b * Vector3(0.34, 0, 0.86), 0.087, b.y, BONE, b.z * 0.21)
	k.sliver(rim + b * Vector3(-0.56, 0.08, 0.22), rim + b * Vector3(-0.17, 0.68, 0.15), 0.084, b.z, BONE, b * Vector3(-0.06, 0.04, 0.18))
	# Beard between the two hooked halves of his moustache.
	var lip := at + b * Vector3(0, -0.20, 0.54)
	k.dark.tube([lip - b.z * 0.17, lip - b.y * 0.33, lip - b.y * 0.71], [0.33, 0.26, 0.03], INK, 8)
	for s: float in [-1, 1]:
		var side := b.x * s
		k.pale.tube([lip, lip + side * 0.19 + b.z * 0.14, lip + side * 0.43 - b.y * 0.14, lip + side * 0.69 - b.y * 0.12, lip + side * 0.74 + b.y * (0.16 + 0.09 * s)], [0.06, 0.17, 0.14, 0.085, 0.01], BONE, 7)


static func _spade(k: Knife, h: Knife.Hide, name: String, p: Vector3) -> void:
	var grip := h.middle(3.0) + Vector3(-0.91, -0.13, 0.93)
	var shaft := Vector3(-0.32, 0.75, -0.67 + p.z * 0.16)
	var other := h.at(1.94, 1.22, 0.38)
	if name == "shoulder" or name == "ward0":
		grip = Vector3(-0.88, 3.72, 0.76)
		shaft = Vector3(-0.75, 0.58, -0.52)
		other = grip - shaft.normalized() * 1.10
	elif name in ["dig", "haul", "spent0", "spent1", "collapse", "fallen"]:
		grip = h.middle(3.68) + Vector3(-0.58, 0.33, 0.68)
		shaft = Vector3(-0.20, -minf(0.91, (grip.y - 0.17) / 2.36), 0.0)
		shaft.z = sqrt(maxf(0.01, 1.0 - shaft.length_squared()))
		other = grip + shaft * 0.78 + Vector3.RIGHT * 0.08
	elif name == "draw" or name == "ward1":
		shaft = Vector3(-0.91, 0.18, 0.55)
		other = grip - shaft.normalized() * 1.02
	Work.arm(k, h, -1.0, grip, 0.31)
	Work.arm(k, h, 1.0, other, 0.29)
	var way := shaft.normalized()
	var blade := grip + way * 1.21
	k.pale.tube([grip - way * 1.46, grip, blade], [0.13, 0.10, 0.12], Knife.LINEN, 8)
	var left := way.cross(Vector3(0.48, 0.81, 0.62)).normalized()
	var xf := Transform3D(Basis(left, way, left.cross(way)), blade)
	k.plate(k.dark, [Vector2(-0.13, -0.13), Vector2(-0.62, 0.15), Vector2(-0.57, 0.78), Vector2(-0.09, 1.22), Vector2(0.53, 0.91), Vector2(0.61, 0.15), Vector2(0.19, -0.04)], xf, 0.14, Knife.INK_FAR)
	k.plate(k.marks, [Vector2(-0.57, 0.69), Vector2(-0.07, 0.98), Vector2(0.56, 0.72), Vector2(0.53, 0.91), Vector2(-0.09, 1.23), Vector2(-0.58, 0.79)], xf, 0.18, TRIM, TRIM)
	k.sliver(blade + xf.basis.z * 0.09, blade + way * 0.80 + xf.basis.z * 0.09, 0.12, xf.basis.z)
