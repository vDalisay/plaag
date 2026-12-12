extends RefCounted
## A long stoop, a flat cap and one raised fist at the end of the living knot.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const Work := preload("res://scripts/modes/endless/bosses/work_clothes.gd")
const INK := Knife.INK
const BONE := Knife.BONE
const TRIM := Knife.TRIM
const RIM := 0.10
const AIMED := {"cast": false, "snatch": false, "wind": false, "sweep": false}
const SHOWN := ["walk0", "wind", "sweep", "walk2", "spent0", "ward1", "snatch", "tie"]

## The Colony supplies the caught rats and draws the cord to knot_hand. An
## empty hand must mean an empty knot, even on a Ward or the first snatch.
const POSES := {
	"walk0": Vector3(1.95, 29, 0.74), "walk1": Vector3(2.08, 23, 0.13),
	"walk2": Vector3(1.92, 35, -0.75), "walk3": Vector3(2.03, 25, -0.10),
	"cast": Vector3(1.72, 12, 0.56), "snatch": Vector3(1.36, 67, 0.68),
	"tie": Vector3(1.58, 46, 0.52), "brace": Vector3(1.70, 27, -0.63),
	"wind": Vector3(2.01, -24, -0.72), "sweep": Vector3(1.57, 48, -0.78),
	"drag": Vector3(1.42, 63, -0.76), "ward0": Vector3(2.06, 3, 0.41),
	"ward1": Vector3(1.94, 19, 0.41), "spent0": Vector3(0.94, 45, 0.59),
	"spent1": Vector3(0.90, 51, 0.59), "flinch": Vector3(1.99, -34, -0.55),
	"kneel": Vector3(0.78, 20, -0.49), "collapse": Vector3(0.62, 66, 0.19),
	"fallen": Vector3(0.33, 86, 0.05),
}


static func drawing(action: String, t: float, _since: float, clock: float, stride: float) -> Array:
	match action:
		"mark_snatch":
			return ["cast" if t < 0.74 else "snatch", 0.0, 1.0]
		"miss":
			return ["snatch" if t < 0.39 else "tie", 0.0, 0.65]
		"tie":
			return ["snatch" if t < 0.23 else "tie", 0.0, 0.65]
		"mark_swing":
			return ["brace" if t < 0.3 else "wind", 0.0, 1.0]
		"recover":
			return ["sweep" if t < 0.14 else "drag" if t < 0.45 else "tie", 0.0, 1.0]
	return Work.rest(action, t, clock, stride)


static func cut(name: String, _quarter := 0) -> Knife:
	var k := Knife.new()
	var p: Vector3 = POSES[name]
	var twist := -0.84 if name == "wind" else 0.71 if name == "sweep" else -0.16 * p.z
	var h := Work.coat(k, p, Vector3(0.74, 1.60, 0.47), 1.41, twist)
	Work.boots(k, h, p.z, 0.28 if name == "walk1" else -0.36 if name == "walk3" else 0.0, 0.52)
	var mid := h.middle(4.62) + Vector3(-0.15, 0.36, 0.41)
	var b := Basis(Vector3.RIGHT, -0.47 + p.y * 0.006) * Basis(Vector3.UP, -0.34 + twist)
	Work.face(k, mid, b, 1.10)
	_cap(k, mid, b)
	_cord(k, h, p)
	var grip := h.middle(4.0) + Vector3(1.64, 0.83 + p.z * 0.31, 0.61)
	var hand := h.at(1.43, -1.02, 0.37)
	if name == "wind" or name == "ward0":
		grip = Vector3(2.31, 4.12, -0.67)
		hand = Vector3(-1.38, 2.85, 1.59)
	elif name == "sweep":
		grip = Vector3(-0.31, 2.29, 3.14)
		hand = Vector3(-2.51, 2.30, 0.24)
	elif name == "cast":
		grip = Vector3(1.76, 2.71, 0.92)
		hand = Vector3(-1.22, 3.81, 1.36)
	elif name == "snatch":
		hand = Vector3(-0.76, 0.49, 2.92)
		grip = Vector3(1.76, 2.40, 0.42)
	elif name in ["tie", "brace"]:
		grip = h.middle(2.46) + Vector3(0.36, -0.06, 1.37)
		hand = grip + Vector3(-0.66, 0.11, 0.25)
	elif name in ["drag", "spent0", "spent1", "kneel", "collapse", "fallen"]:
		grip = Vector3(1.36, 0.29, 1.86)
		hand = Vector3(-1.28, 0.21, 1.10)
	Work.arm(k, h, 1.0, grip, 0.25)
	Work.arm(k, h, -1.0, hand, 0.23, 0.15 if name in ["snatch", "cast"] else 0.81)
	# Knot of coloured thread immediately below the fist.
	var knot := grip + Vector3(0.1, -0.37, 0.17)
	# The hanging cord disappears under a raised fist from above. Its upper
	# bight shows over the fingers, with the braid crossing at the thumb.
	var eye := grip + Vector3(0.0, 0.28, 0.06)
	var swing := Vector3(0.42 + p.z * 0.26, 0.05, 0.16 * p.z)
	var loop := [eye + Vector3(-0.08, -0.09, 0), eye + swing * 0.39 + Vector3(-0.31, 0.44, -0.24),
			eye + swing + Vector3(-0.15, 0.73, -0.34), eye + swing + Vector3(0.22, 0.70, -0.4),
			eye + swing * 0.91 + Vector3(0.33, 0.46, -0.20), eye + swing * 0.43 + Vector3(0.22, 0.17, -0.08), eye]
	k.pale.tube(Knife.curve(loop, 2), Knife.taper(0.09, 0.12, 13), BONE, 7)
	k.marks.tube([eye + Vector3(-0.07, 0.21, -0.04), eye + Vector3(0.05, -0.12, 0.02)], [0.19, 0.16], TRIM, 7)
	k.pale.tube([grip + Vector3.UP * 0.37, grip, knot, knot - Vector3.UP * 0.22], [0.09, 0.105, 0.16, 0.09], Knife.BONE_FAR, 7)
	k.marks.tube([knot + Vector3.UP * 0.12, knot - Vector3.UP * 0.17], [0.225, 0.21], TRIM, 7)
	k.set_meta("knot_hand", knot)
	return k


static func _cap(k: Knife, at: Vector3, b: Basis) -> void:
	var crown := at + b.y * 0.22
	k.dark.tube([crown - b.y * 0.11, crown + b.z * 0.12, crown + b.y * 0.26, crown + b * Vector3(0.12, 0.35, -0.11)], [0.48, 0.63, 0.52, 0.33], INK, 10)
	var peak := crown + b.z * 0.34
	k.strap(k.dark, [peak - b.x * 0.51, peak + b.z * 0.25, peak + b.x * 0.44], [0.13, 0.43, 0.24], 0.11, b.y, INK)
	k.sliver(crown + b * Vector3(-0.48, 0.12, 0.48), crown + b * Vector3(0.49, 0.08, 0.50), 0.073, b.z, BONE, b.z * 0.22)
	k.sliver(crown + b * Vector3(-0.54, 0.18, -0.09), crown + b * Vector3(0.24, 0.37, -0.31), 0.057, b.y, BONE, b.y * 0.035)
	k.pale.tube([at - b.y * 0.06 + b.z * 0.40, at - b.y * 0.23 + b.z * 0.73], [0.10, 0.018], BONE, 6)


## Two loops thrown over his right shoulder and a sash knotted at the hip.
static func _cord(k: Knife, h: Knife.Hide, p: Vector3) -> void:
	var shoulder := h.at(4.11, -1.61, 0.17)
	for u: float in [0.0, 0.22]:
		var top := shoulder + Vector3(u, 0.34, 0)
		var lower := h.at(1.82 - u, -1.54, 0.45)
		k.pale.tube(Knife.curve([top, top + Vector3(-0.24, -0.32, 0.51), lower + Vector3(-0.11, 0.22, 0.43), lower, lower + Vector3(-0.11, 0.13, -0.44), top + Vector3(-0.16, -0.26, -0.45), top], 2), Knife.taper(0.104, 0.096, 13), Knife.LINEN, 6)
	var knot := h.at(1.58, -0.64, 0.08)
	k.strap(k.pale, [h.at(1.56, 1.46, 0.04), h.at(1.45, 0.77, 0.07), h.at(1.43, 0, 0.10), knot, h.at(1.68, -1.37, 0.08)],
		[0.10, 0.13, 0.10, 0.13, 0.09], 0.09, Vector3.BACK, BONE)
	k.tail(k.pale, knot, Vector3(-0.40, -0.41, 0.68), 0.92, 0.30 + 0.17 * p.z, BONE, 0.14)
