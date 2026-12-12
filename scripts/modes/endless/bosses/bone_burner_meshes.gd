extends RefCounted
## A barred face between two shoulders. One carries his bones, the other throws.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Work := preload("res://scripts/modes/endless/bosses/work_clothes.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
const RIM := 0.10
const AIMED := {"cock": false, "hurl": false, "follow": false}
const SHOWN := ["walk0", "cock", "hurl", "walk2", "spent0", "ward1", "rake", "follow"]

const POSES := {
	"walk0": Vector3(1.63, 26, 0.52), "walk1": Vector3(1.77, 21, 0.09),
	"walk2": Vector3(1.61, 32, -0.54), "walk3": Vector3(1.75, 23, -0.11),
	"rake": Vector3(1.26, 64, 0.49), "lift": Vector3(1.62, 18, 0.54),
	"cock": Vector3(1.87, -31, 0.61), "hurl": Vector3(1.57, 48, 0.72),
	"follow": Vector3(1.15, 72, 0.75), "stoop": Vector3(1.36, 44, 0.54),
	"ward0": Vector3(1.79, 10, 0.43), "ward1": Vector3(1.71, 22, 0.43),
	"spent0": Vector3(1.02, 52, 0.51), "spent1": Vector3(0.94, 58, 0.51),
	"flinch": Vector3(1.76, -37, 0.45), "kneel": Vector3(0.84, 18, 0.40),
	"collapse": Vector3(0.60, 59, 0.18), "fallen": Vector3(0.32, 83, 0.03),
}


static func drawing(action: String, t: float, _since: float, clock: float, stride: float) -> Array:
	match action:
		"draw_bone":
			return ["rake" if t < 0.27 else "lift" if t < 0.54 else "cock", 0.0, 1.0]
		"hurl_bone":
			return ["hurl" if t < 0.31 else "follow", 0.0, 1.0]
		"recover":
			return ["stoop" if t < 0.78 else "rake", 0.0, 0.55]
	return Work.rest(action, t, clock, stride)


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Vector3 = POSES[name]
	var twist := -0.69 if name == "cock" else 0.60 if name in ["hurl", "follow"] else -0.21 * p.z
	var h := Work.coat(k, p, Vector3(1.02, 1.78, 0.75), 0.97, twist)
	Work.boots(k, h, p.z, 0.27 if name == "walk1" else -0.26 if name == "walk3" else 0.0, 0.62)
	_apron(k, h)
	_mask(k, h, p)
	var shoulder := h.at(3.83, 2.45)
	for s: float in [-1, 1]:
		_bone(k, shoulder + Vector3(0.27 * s, 0.10, -0.06), Vector3(0.35 + s * 0.20, 1, -0.27).normalized(), 0.76 if s < 0 else 0.92)
	var grip := h.middle(3.24) + Vector3(-1.51, 0.15, 0.99)
	var brace := h.middle(1.35) + Vector3(1.48, 0.10, 0.47)
	var axis := Vector3(-0.19, 0.92, 0.14)
	var held := name in ["walk0", "walk1", "walk2", "walk3", "lift", "cock", "ward0", "ward1"]
	if name == "cock" or name == "ward0":
		grip = Vector3(-1.63, 4.65, -1.18)
		brace = Vector3(1.16, 2.73, 1.72)
		axis = Vector3(-0.26, 0.94, -0.22)
	elif name in ["hurl", "follow"]:
		grip = h.middle(3.96) + Vector3(-0.61, 0.18 if name == "hurl" else -0.74, 2.10)
		brace = h.middle(3.28) + Vector3(2.07, -0.22, -0.83)
	elif not held:
		grip = h.middle(2.60) + Vector3(-1.16, -1.52, 0.97)
		grip.y = maxf(0.20, grip.y)
	Work.arm(k, h, -1.0, grip, 0.37, 0.88 if held else 0.17)
	Work.arm(k, h, 1.0, brace, 0.36, 0.34)
	if held:
		var length := 1.40 if name == "cock" else 1.04
		_bone(k, grip, axis, length)
		Work.fire(k, grip + axis * (0.90 * length), -0.12, p.z, 0.85 if name == "cock" else 0.73)
	return k


static func _bone(k: Knife, at: Vector3, dir: Vector3, size: float) -> void:
	var along := dir * size
	k.pale.tube([at - along * 0.81, at, at + along * 0.91], [0.18 * size, 0.12 * size, 0.22 * size], BONE, 7)
	for s: float in [-1, 1]:
		var end := at + along * (0.90 if s > 0 else -0.78)
		k.pale.tube([end + Vector3.LEFT * 0.21 * size, end, end + Vector3.RIGHT * 0.20 * size], [0.19 * size, 0.13 * size, 0.17 * size], BONE, 7)


static func _mask(k: Knife, h: Knife.Hide, p: Vector3) -> void:
	var at := h.middle(4.0) + Vector3(-0.08, 0.32, 0.48)
	var b := Basis(Vector3.RIGHT, -0.76 + p.y * 0.006) * Basis(Vector3.BACK, -0.12)
	k.dark.tube([at - b.y * 0.50, at, at + b.y * 0.50, at + b * Vector3(0.13, 0.92, -0.22), at + b * Vector3(0.27, 0.80, -0.80)], [0.68, 0.79, 0.72, 0.40, 0.08], INK, 11)
	k.sliver(at + b * Vector3(-0.66, 0.27, 0.39), at + b * Vector3(0.11, 0.94, -0.26), 0.11, b.y, BONE, b * Vector3(-0.08, 0.18, 0.06))
	# Two bent rails across four staves. The kiln behind them stays dark.
	var front := at + b.z * 0.85
	for c: Array in [[-0.58, 0.54], [-0.21, 0.68], [0.19, 0.71], [0.56, 0.48]]:
		var x := float(c[0])
		var y := float(c[1])
		var mid := front + b * Vector3(x, 0, -x * x * 0.79)
		k.pale.tube([mid - b * Vector3(x * 0.23, y, 0.17), mid, mid + b * Vector3(0, y, -0.24)], [0.058, 0.087, 0.055], Knife.LINEN, 5)
	for y: float in [-0.41, 0.32]:
		var rail := front + b * Vector3(0, y, -0.02)
		k.pale.tube([rail + b * Vector3(-0.68, 0, -0.36), rail - b.x * 0.28, rail, rail + b.x * 0.27, rail + b * Vector3(0.69, 0, -0.37)], [0.06, 0.07, 0.08, 0.07, 0.05], BONE, 6)
	k.sliver(front + b * Vector3(0.11, 0.02, -0.02), front + b * Vector3(0.32, 0.14, 0), 0.05, b.z)


static func _apron(k: Knife, h: Knife.Hide) -> void:
	for s: float in [-1, 1]:
		k.strap(k.pale, [h.at(3.09, s * 0.55, 0.12), h.at(3.89, s * 0.73, 0.09), h.at(4.46, s * 1.12, 0.12), h.at(4.53, s * 2.38, 0.07), h.at(2.15, s * 2.81, 0.06)],
			[0.10, 0.11, 0.12, 0.11, 0.08], 0.08, Vector3.BACK, Knife.LINEN)
	var linen := [h.at(3.32, 0, 0.07), h.at(2.42, 0, 0.10), h.at(1.16, 0, 0.14), h.at(0.02, 0, 0.19)]
	k.strap(k.pale, linen, [0.49, 0.47, 0.53, 0.49], 0.10, Vector3.BACK, Knife.LINEN)
	var fold := [linen[1] + Vector3(0.27, 0, 0.09), linen[2] + Vector3(0.14, 0, 0.1), linen[3] + Vector3(0.08, 0, 0.1)]
	k.strap(k.marks, fold, [0.01, 0.084, 0.16], 0.03, Vector3.BACK, INK)
	for c: Array in [[0.08, 0.22, 0.98], [0.18, 0.04, 0.68], [0.78, -0.19, 0.36], [0.89, -0.40, 0.31]]:
		var from := h.at(c[0], 0, 0.29) + Vector3.RIGHT * float(c[1])
		k.sliver(from, from + Vector3(0.32, c[2], -0.06), 0.13, Vector3.BACK, INK)
