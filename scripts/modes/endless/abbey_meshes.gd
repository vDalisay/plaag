extends RefCounted
## The Abbey's inhabitants. A black veil over a white wimple, a pointed cowl
## with a censer, a shaven crown and a staff, a peaked iron helm. Cut through
## the poses in the Crowd's order. Each mark keeps its vertices from one
## impression to the next, including the four stages of falling.

const Shroud := preload("res://scripts/modes/endless/shroud_meshes.gd")
const Block := Shroud.Block
const Knife := preload("res://scripts/modes/endless/church/knife.gd")
const Archers := preload("res://scripts/modes/endless/archer_meshes.gd")
const ROLES := ["abbey_nun", "abbey_monk", "abbey_lay", "abbey_guard"]
const INK := Shroud.INK
const BONE := Shroud.BONE
const LINEN := Shroud.LINEN
const CUT := preload("res://scripts/style/enemy_ink.gd").KEY


static func cut(role: String, pose: int) -> Block:
	var b := Block.new()
	var nun := role == "abbey_nun"
	var monk := role == "abbey_monk"
	var guard := role == "abbey_guard"
	var run := pose >= 6 and pose < 12
	var beat := pose * TAU / 6.0
	var step := cos(beat) * (0.50 if run else 0.31) if pose < 12 else 0.0
	var lift := sin(beat) * (0.31 if run else 0.15) if pose < 12 else 0.0
	var swing := pose - 12 if pose >= 12 and pose < 16 else -1
	var fall := (pose - 15) * 0.25 if pose >= 16 and pose <= 19 else 0.0
	var prayer := nun and pose == 20
	var bow := 0.25 if run or prayer else 0.09
	if swing >= 0:
		bow = [-0.08, -0.19, 0.11, 0.42][swing]
		step = -0.28
	var shift := Vector3(0.12 * step, absf(lift) * 0.34 - (0.28 if prayer else 0.0), 0.0)
	var waist := Vector3(0, 0.96, 0) + shift
	var neck := waist + Vector3(-step * 0.22, 0.63 - absf(bow) * 0.14, bow)
	var head := neck + Vector3(0, 0.20, bow * 0.44 + 0.04)
	var hem := Vector3(0.0, 0.54 if guard else (0.16 if nun else 0.24), -0.06 - absf(step) * 0.33)
	var cloth := Shroud.GREY if role == "abbey_lay" else INK
	# The robe sways against the stride, each toe clears the ground on the return.
	for s: float in [-1.0, 1.0]:
		var toe := Vector3(s * 0.17, 0.08 + maxf(0.0, s * lift), step * s)
		var knee := waist.lerp(toe, 0.53) + Vector3(0, 0, 0.08 + absf(lift) * 0.65)
		b.tube([waist + Vector3(s * 0.14, 0, 0), knee, toe], [0.16, 0.135, 0.087], INK)
		b.tube([toe - Vector3.BACK * 0.07, toe, toe + Vector3.BACK * 0.24], [0.025, 0.118, 0.034], INK)
	_habit(b, hem, waist, neck, step, cloth, nun, guard)
	if nun:
		_wimple(b, head, neck, run)
	elif monk:
		_cowl(b, head, neck)
	elif guard:
		_helm(b, head)
	else:
		_tonsure(b, head)
	var hand := neck + Vector3(-0.49, -0.40, 0.39 + 0.32 * step)
	var other := neck + Vector3(0.47, -0.47, 0.16 - 0.65 * step)
	if nun:
		var hands := neck + Vector3(0.0, 0.01 if prayer else -0.24, 0.49)
		hand = hands + Vector3(-0.068, 0.04, 0)
		other = hands + Vector3(0.043, -0.04, 0.022)
	elif monk:
		hand = neck + Vector3(-0.48, -0.13, 0.45 + step * 0.18)
		other = neck + Vector3(0.10, -0.18, 0.35)
		if swing >= 0:
			hand += [Vector3(-0.25, 0.17, -0.22), Vector3(-0.14, 0.65, -0.20),
				Vector3(0.26, 0.43, 0.13), Vector3(0.69, -0.20, 0.10)][swing]
		_censer(b, hand, step, swing)
	else:
		var lean := 0.21 + 0.2 * step
		if swing >= 0:
			lean = [-0.31, -0.93, 0.28, 1.78][swing]
			hand += [Vector3(0, 0.39, -0.22), Vector3(0.04, 0.76, -0.33),
				Vector3(0.21, 0.62, 0.09), Vector3(0.37, 0.01, 0.23)][swing]
		if guard:
			other = neck + Vector3(0.36, -0.36, 0.40)
		_staff(b, hand, lean, guard)
	_sleeve(b, neck, -1.0, hand, cloth, nun)
	_sleeve(b, neck, 1.0, other, cloth, nun)
	if fall > 0.0:
		# The knees come down before the shoulder. Leave the low edge just
		# above the floor when laid out, including the trailing veil.
		var turn := Basis(Vector3.BACK, fall * 0.34) * Basis(Vector3.RIGHT, -fall * PI * 0.5)
		var lie := Transform3D(turn, Vector3.ZERO) * b.points
		var floor_y := 0.0
		for point: Vector3 in lie:
			floor_y = minf(floor_y, point.y)
		b.points = Transform3D(Basis.IDENTITY, Vector3(0, -floor_y + 0.014, fall * 0.81)) * lie
	return b


static func _ring(at: Vector3, wide: float, deep: float) -> Array:
	return [at, Vector3.RIGHT, Vector3.BACK, wide, deep]


static func _habit(b: Block, hem: Vector3, waist: Vector3, neck: Vector3, step: float, cloth: Color, nun: bool, guard: bool) -> void:
	var rings := Knife.loft(b, [
		_ring(hem, 0.46, 0.43 + 0.41 * absf(step)),
		_ring(waist, 0.31, 0.25),
		_ring(waist.lerp(neck, 0.83), 0.44 if guard else 0.36, 0.28),
		_ring(neck, 0.25, 0.22)], cloth, 12)
	# Fold a few wedges of linen into the black hem, broader at the turn.
	for k: int in [0, 2, 3, 5, 6, 8, 10]:
		var a: Vector3 = rings[0][k]
		var out := (a - hem).normalized()
		var end: Vector3 = a.lerp(rings[1][k], 0.36 + 0.09 * (k % 6))
		b.tri(a + out * 0.012, a.lerp(rings[0][k + 1], 0.33) + out * 0.013, end + out * 0.015,
			BONE if k % 2 else LINEN, waist)
	if not nun:
		Knife.loft(b, [_ring(waist, 0.34, 0.29), _ring(waist + Vector3.UP * 0.10, 0.35, 0.30)], CUT, 10, false)
		b.box(waist + Vector3(0.06, 0.055, 0.29), Vector3(0.14, 0.11, 0.08), Basis.IDENTITY, BONE)


static func _sleeve(b: Block, neck: Vector3, s: float, hand: Vector3, cloth: Color, nun: bool) -> void:
	var shoulder := neck + Vector3(s * 0.30, -0.065, 0.0)
	var elbow := shoulder.lerp(hand, 0.5) + Vector3(s * 0.135, -0.14, -0.09)
	var wrist := elbow.lerp(hand, 0.82)
	b.tube([neck, shoulder, elbow, wrist, hand], [0.18, 0.21, 0.145, 0.175, 0.08], cloth, 7)
	b.tube([wrist, hand, hand + (hand - wrist).normalized() * 0.13], [0.081, 0.117, 0.03], LINEN, 6)
	var out := Vector3(s, 0.5, 0.34).normalized()
	Knife.nick(b, shoulder + out * 0.19, elbow + out * 0.135, out, 0.079, BONE)
	b.tube([wrist.lerp(elbow, 0.28), wrist], [0.176, 0.184], BONE if nun else CUT, 7)


static func _wimple(b: Block, head: Vector3, neck: Vector3, run: bool) -> void:
	var trail := neck + Vector3(0.02, -0.28 if run else -0.52, -0.76 if run else -0.42)
	Knife.loft(b, [_ring(trail, 0.39, 0.135), _ring(head - Vector3.BACK * 0.10, 0.346, 0.33),
		_ring(head + Vector3.UP * 0.274, 0.28, 0.24), _ring(head + Vector3(0, 0.33, -0.03), 0.13, 0.14)], INK)
	Knife.loft(b, [_ring(neck + Vector3(0, -0.23, 0.11), 0.449, 0.30),
		_ring(head + Vector3(0, 0.15, 0.13), 0.285, 0.195),
		_ring(head + Vector3(0, 0.32, 0.09), 0.29, 0.23)], BONE)
	# The linen is folded back over the veil, visible even as she flees.
	Knife.loft(b, [_ring(head + Vector3(0, 0.218, -0.02), 0.349, 0.305),
		_ring(head + Vector3(0, 0.35, -0.07), 0.265, 0.194)], BONE)
	Knife.loft(b, [_ring(head + Vector3(0, 0.28, -0.13), 0.207, 0.14),
		_ring(head + Vector3(0, 0.401, -0.104), 0.162, 0.103)], INK)
	for s: float in [-1.0, 1.0]:
		Knife.nick(b, head + Vector3(s * 0.18, 0.19, -0.318),
			trail + Vector3(s * 0.29, 0.03, -0.116), Vector3.FORWARD, 0.078, LINEN)
	b.tube([head + Vector3(0, -0.17, 0.27), head + Vector3(0, 0.084, 0.268)], [0.13, 0.20], INK, 7)
	Archers._face(b, b, head + Vector3(0, -0.047, 0.414), 0.88)


static func _cowl(b: Block, head: Vector3, neck: Vector3) -> void:
	var peak := head + Vector3(0, 0.56, -0.26)
	Knife.loft(b, [_ring(neck - Vector3.UP * 0.23, 0.54, 0.40),
		_ring(head, 0.36, 0.36), _ring(head + Vector3.UP * 0.22, 0.29, 0.31),
		_ring(peak, 0.013, 0.021)], INK)
	Knife.loft(b, [_ring(neck - Vector3.UP * 0.20, 0.547, 0.409),
		_ring(neck - Vector3.UP * 0.07, 0.483, 0.414)], CUT, 10, false)
	for s: float in [-1.0, 1.0]:
		var lip := head + Vector3(s * 0.23, 0.03, 0.283)
		Knife.nick(b, lip, peak, Vector3(s, 0.3, 0.8).normalized(), 0.105, BONE, Vector3(s * 0.06, 0.03, 0.117))
		b.tri(head + Vector3(0, 0.215, 0.347), lip, head + Vector3(s * 0.132, -0.20, 0.424), BONE, head)
		b.tri(head + Vector3(0, 0.151, 0.358), lip + Vector3(-0.06 * s, -0.07, 0.068),
			head + Vector3(0, -0.18, 0.442), INK, head)


static func _tonsure(b: Block, head: Vector3) -> void:
	Knife.loft(b, [_ring(head - Vector3.UP * 0.24, 0.18, 0.20),
		_ring(head, 0.25, 0.25), _ring(head + Vector3.UP * 0.19, 0.21, 0.20)], LINEN)
	Knife.loft(b, [_ring(head + Vector3.UP * 0.09, 0.29, 0.28),
		_ring(head + Vector3.UP * 0.20, 0.282, 0.259), _ring(head + Vector3.UP * 0.26, 0.178, 0.177)], INK)
	Knife.loft(b, [_ring(head + Vector3.UP * 0.24, 0.18, 0.181),
		_ring(head + Vector3.UP * 0.296, 0.139, 0.124)], BONE)
	Archers._face(b, b, head + Vector3(0, -0.044, 0.236), 1.08)
	b.tube([head + Vector3(0, -0.11, 0.19), head + Vector3(0.025, -0.28, 0.29),
		head + Vector3(0.038, -0.47, 0.31)], [0.19, 0.135, 0.021], INK, 7)


static func _helm(b: Block, head: Vector3) -> void:
	Knife.loft(b, [_ring(head - Vector3.UP * 0.215, 0.214, 0.26),
		_ring(head + Vector3.UP * 0.06, 0.27, 0.323), _ring(head + Vector3.UP * 0.256, 0.239, 0.255),
		_ring(head + Vector3.UP * 0.462, 0.04, 0.06)], INK)
	Knife.loft(b, [_ring(head - Vector3.UP * 0.033, 0.424, 0.48),
		_ring(head + Vector3.UP * 0.12, 0.279, 0.30)], CUT)
	for s: float in [-1.0, 1.0]:
		var out := Vector3(s * 0.74, 0.53, 0.45)
		Knife.nick(b, head + Vector3(s * 0.23, 0.10, 0.128), head + Vector3(0.0, 0.48, 0.04),
			out, 0.121, BONE, Vector3(s * 0.053, 0, 0))
		b.tri(head + Vector3(s * 0.18, -0.07, 0.282), head + Vector3(s * 0.033, -0.09, 0.342),
			head + Vector3(s * 0.04, -0.142, 0.318), BONE, head)
	b.tube([head + Vector3.UP * 0.41, head + Vector3(0.055, 0.62, -0.23),
		head + Vector3(0.136, 0.49, -0.72)], [0.063, 0.149, 0.016], CUT)


static func _staff(b: Block, hand: Vector3, lean: float, guard: bool) -> void:
	var dir := Vector3(-0.086, cos(lean), sin(lean)).normalized()
	var tip := hand + dir * (1.29 if guard else 0.97)
	b.tube([hand - dir * 0.89, hand, tip, tip + dir * 0.14], [0.043, 0.073, 0.105, 0.044], INK, 7)
	b.tube([tip - dir * 0.21, tip - dir * 0.10], [0.112, 0.116], CUT, 7)
	if guard:
		b.tube([tip - dir * 0.07, tip + dir * 0.113, tip + dir * 0.53], [0.074, 0.196, 0.012], BONE, 4)
		b.tube([tip - dir * 0.05, tip + dir * 0.14, tip + dir * 0.473], [0.079, 0.129, 0.011], INK, 5)
	else:
		b.tube([tip - dir * 0.072, tip, tip + dir * 0.15], [0.091, 0.165, 0.038], Shroud.FUR, 6)
		Knife.nick(b, tip + Vector3(-0.15, 0, 0), hand + Vector3(-0.082, 0, 0), Vector3.LEFT, 0.047, LINEN)


static func _censer(b: Block, hand: Vector3, step: float, swing: int) -> void:
	var hang := Vector3(-0.25, -0.91, 0.12 + step * 0.97)
	if swing >= 0:
		hang = [Vector3(-0.36, -0.77, -0.44), Vector3(-0.58, 0.02, -0.83),
			Vector3(-0.18, 0.39, 0.94), Vector3(0.78, -0.29, 0.57)][swing]
	var bowl := hand + hang.normalized() * 0.87
	for s: float in [-1.0, 1.0]:
		b.tube([hand, bowl + Vector3(s * 0.231, 0.054, 0)], [0.025, 0.035], INK, 4)
	Knife.loft(b, [_ring(bowl - Vector3.UP * 0.24, 0.051, 0.051), _ring(bowl, 0.28, 0.28),
		_ring(bowl + Vector3.UP * 0.13, 0.23, 0.23), _ring(bowl + Vector3.UP * 0.27, 0.026, 0.026)], INK, 8)
	Knife.loft(b, [_ring(bowl - Vector3.UP * 0.03, 0.276, 0.276), _ring(bowl + Vector3.UP * 0.096, 0.29, 0.29)], CUT, 8)
	for k in 5:
		var out := Vector3(cos(TAU * k / 5), 0, sin(TAU * k / 5))
		b.tri(bowl + out * 0.26 + Vector3.UP * 0.115, bowl + out.rotated(Vector3.UP, 0.49) * 0.253 + Vector3.UP * 0.105,
			bowl + out * 0.086 + Vector3.UP * 0.27, BONE, bowl)


## A small dark handbell held out at prayer. It leaves her hands when rung.
static func bell() -> Block:
	var b := Block.new()
	var grip := Vector3(0.0, 1.33, 0.60)
	var lip := grip + Vector3(0, -0.46, 0.24)
	b.tube([grip + Vector3.UP * 0.18, grip, lip], [0.065, 0.046, 0.093], INK)
	Knife.loft(b, [_ring(lip, 0.35, 0.346), _ring(grip + Vector3(0, -0.31, 0.20), 0.232, 0.234),
		_ring(grip + Vector3(0, -0.12, 0.12), 0.184, 0.184), _ring(grip + Vector3(0, -0.06, 0.10), 0.093, 0.093)], INK)
	Knife.loft(b, [_ring(lip + Vector3.UP * 0.022, 0.349, 0.347),
		_ring(lip + Vector3.UP * 0.125, 0.29, 0.29)], CUT, 10, false)
	Knife.nick(b, grip + Vector3(-0.05, -0.10, 0.27), lip + Vector3(-0.081, 0.113, 0.228), Vector3.BACK, 0.087, BONE)
	return b
