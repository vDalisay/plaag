extends RefCounted
## The Field-Burner dips his torch under a wind-torn brim. The fork stays planted.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Work := preload("res://scripts/modes/endless/bosses/work_clothes.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
const RIM := 0.10
const AIMED := {"reach": false, "light": false, "scorch": false}
const SHOWN := ["walk0", "reach", "light", "walk2", "spent0", "ward1", "stoop", "flinch"]

const POSES := {
	"walk0": Vector3(2.07, 16, 0.72), "walk1": Vector3(2.19, 9, 0.11),
	"walk2": Vector3(2.04, 21, -0.75), "walk3": Vector3(2.16, 12, -0.09),
	"gather": Vector3(1.82, 35, 0.34), "reach": Vector3(2.13, -19, 0.61),
	"light": Vector3(1.53, 65, 0.72), "scorch": Vector3(1.33, 75, 0.72),
	"stoop": Vector3(1.75, 42, 0.57), "ward0": Vector3(2.06, 3, 0.40),
	"ward1": Vector3(1.94, 19, 0.40), "spent0": Vector3(1.07, 50, 0.74),
	"spent1": Vector3(0.99, 56, 0.74), "flinch": Vector3(2.10, -42, -0.61),
	"kneel": Vector3(0.91, 24, 0.49), "collapse": Vector3(0.55, 64, 0.09),
	"fallen": Vector3(0.31, 86, 0.05),
}


static func drawing(action: String, t: float, _since: float, clock: float, stride: float) -> Array:
	match action:
		"mark_line":
			return ["gather" if t < 0.22 else "reach", 0.0, 1.0]
		"ignite":
			return ["light" if t < 0.35 else "scorch", 0.0, 1.0]
		"recover":
			return ["stoop" if t < 0.74 else "gather", 0.0, 0.70]
	return Work.rest(action, t, clock, stride)


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Vector3 = POSES[name]
	var h := Work.coat(k, p, Vector3(0.73, 1.67, 0.53), 1.15, p.z * 0.26)
	Work.boots(k, h, p.z, 0.36 if name == "walk1" else -0.32 if name == "walk3" else 0.0, 0.47)
	k.rags(k.dark, h, 0.21, [[0.38, 0.49, 0.47], [1.50, 0.70, 0.30], [2.91, 0.80, 0.63], [5.51, 0.57, 0.40]], INK)
	for a: float in [-0.08, 0.04]:
		var rope := []
		for i in 13:
			rope.append(h.at(1.54 + a + 0.13 * sin(i * 0.524), TAU * i / 12.0, 0.04))
		k.pale.tube(rope, Knife.taper(0.062, 0.062, 13), Knife.LINEN, 5)
	k.tail(k.pale, h.at(1.55, -0.66), Vector3(-0.54, -0.61, 0.57), 0.79, 0.26, BONE)
	var mid := h.middle(4.62) + Vector3(0.06, 0.38, 0.44)
	var b := Basis(Vector3.RIGHT, -0.44 + p.y * 0.006) * Basis(Vector3.BACK, -0.09 + p.z * 0.11)
	Work.face(k, mid, b, 1.16)
	_straw(k, mid + b.y * 0.16, b)
	var high := name == "ward0" or name == "flinch"
	var low := name in ["light", "scorch", "collapse", "fallen"]
	var grip := h.middle(3.0) + Vector3(-1.48, 0.05, 0.84)
	var way := Vector3(-0.31, 0.93, 0.08)
	if name == "reach":
		# Swing below the brim. The wind catches the flame before he strikes the row.
		grip = Vector3(-1.66, 2.45, 0.58)
		way = Vector3(-0.94, -0.21, 0.26)
	elif high:
		grip = Vector3(-1.66, 3.78, 0.31)
		way = Vector3(-0.68, 0.69, -0.29)
	elif low:
		grip = h.middle(3.2) + Vector3(-1.19, -0.30, 0.94)
		way = Vector3(-0.64 if name == "light" else 0.22, -0.90, 0.67).normalized()
	elif name in ["stoop", "spent0", "spent1", "kneel"]:
		grip = Vector3(-1.13, 0.86, 1.19)
		way = Vector3(-0.88, -0.25, 0.40)
	Work.arm(k, h, -1.0, grip, 0.25)
	var cup := grip + way * 0.85
	cup.y = maxf(cup.y, 0.15)
	k.pale.tube([grip - way * 0.57, grip, cup], [0.09, 0.12, 0.16], Knife.LINEN, 7)
	k.dark.tube([cup - way * 0.27, cup, cup + way * 0.18], [0.16, 0.28, 0.38], INK, 8)
	if name == "reach":
		Work.fire(k, cup + way * 0.09, -1.78, p.z, 0.98)
	elif name != "fallen":
		Work.fire(k, cup + way * 0.09, -0.92 if low else -1.18, p.z, 1.13 if high else 0.85)
	_fork(k, h, low, p)
	return k


## A bitten edge. Separate strands at two torn corners, the rest in one mass.
static func _straw(k: Knife, at: Vector3, b: Basis) -> void:
	var radii := [1.10, 1.02, 1.14, 0.96, 1.29, 0.95, 1.23, 1.31, 1.02, 1.16, 1.04, 1.13, 0.97, 1.12, 1.26, 1.04, 1.28, 0.94, 1.26, 1.32, 1.01, 1.12]
	var rim := []
	for i in radii.size():
		var a := TAU * i / radii.size()
		rim.append(at + b * Vector3(sin(a) * float(radii[i]) * 1.18, 0.09 * sin(3.0 * a) - 0.12, cos(a) * float(radii[i]) * 0.87))
	var crown := at + b.y * 0.38
	for i in rim.size():
		var j := (i + 1) % rim.size()
		var v: Vector3 = rim[i]
		var w: Vector3 = rim[j]
		k.dark.tri(crown, v, w, INK, at)
		k.dark.tri(at, v - b.y * 0.09, w - b.y * 0.09, INK, crown)
		k.dark.quad(v, w, w - b.y * 0.09, v - b.y * 0.09, INK, at)
		if i in [2, 4, 7, 13, 14, 17, 18, 21]:
			k.sliver(v + b.y * 0.03, v.lerp(crown, 0.43 if i % 2 else 0.67) + b.y * 0.03, 0.064 if i % 3 else 0.10, b.y)
	k.dark.tube([at, crown + b.y * 0.09, crown + b * Vector3(-0.15, 0.31, -0.05)], [0.66, 0.49, 0.36], INK, 9)
	k.pale.tube([crown - b.y * 0.07, crown + b.y * 0.04], [0.59, 0.54], Knife.LINEN, 9)


static func _fork(k: Knife, h: Knife.Hide, low: bool, p: Vector3) -> void:
	var grip := h.middle(2.68) + Vector3(1.26, -0.39, 0.50)
	var way := Vector3(0.20, 1.0, -0.22).normalized()
	if low:
		way = Vector3(0.68, 0.10, -0.79).normalized()
	Work.arm(k, h, 1.0, grip, 0.26)
	var head := grip + way * 1.48
	var foot := grip - way * minf(grip.y - 0.07, 2.45)
	k.pale.tube([foot, grip, head], [0.105, 0.10, 0.075], Knife.LINEN, 7)
	for s: float in [-1, 0, 1]:
		var root := head + Vector3.RIGHT * s * 0.44
		k.dark.tube([head - way * 0.16, root + way * 0.08, root + way * 0.37, root + way * (0.91 + 0.12 * s + 0.08 * p.z)], [0.11, 0.10, 0.074, 0.012], INK, 6)
