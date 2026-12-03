extends RefCounted
## The Church's people, cut as one block per pose. +Z is where a figure faces.
## Cloth is black inside a bone rim, cut with white folds; what is holy is bare
## white paper and the enemy ink.

const Block := preload("res://scripts/modes/endless/shroud_meshes.gd").Block
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const INK := Cast.K_INK
const BONE := Cast.K_BONE
const WHITE := Cast.K_WHITE
const FOE := Cast.K_FOE
const LIT := Cast.K_LIT
const GREY := Cast.K_GREY
const LINEN := Cast.K_LINEN
const DARK := Cast.K_DARK


class Set extends RefCounted:
	var dark := Block.new()
	var pale := Block.new()

	func prepare() -> void:
		dark.prepare()
		pale.prepare()

	func mesh(cast: Node, width := 0.09, lift := 1.2, layer := 0, flat := false) -> ArrayMesh:
		var m := ArrayMesh.new()
		dark.commit(m, cast.cut(1, width, lift, layer, flat))
		pale.commit(m, cast.cut(0, 0.0 if flat else width * 0.5, lift + 0.006, layer, flat))
		return m


## pose: step (-1..1), lean, bob, hood ("cowl", "cone", "bald"), left and right
## (hands, from the shoulder), prop, cloth, kneel (0..1), side, wide.
static func person(pose: Dictionary) -> Set:
	var s := Set.new()
	var step: float = pose.get("step", 0.0)
	var lean: float = pose.get("lean", 0.0)
	var bob: float = pose.get("bob", 0.0)
	var kneel: float = pose.get("kneel", 0.0)
	var side: float = pose.get("side", 0.0)
	var wide: float = pose.get("wide", 1.0)
	var cloth: Color = pose.get("cloth", INK)
	var trim: Color = pose.get("trim", BONE)
	var rows := []
	for row: Array in [[0.0, 0.50], [0.22, 0.45], [0.55, 0.38], [0.92, 0.31], [1.10, 0.285], [1.36, 0.36], [1.52, 0.33], [1.64, 0.16]]:
		var h: float = row[0]
		var up := h * (1.0 - 0.42 * kneel)
		var t := h / 1.5
		var low := 1.0 - smoothstep(0.0, 1.0, h)
		var at := Vector3(side * t * t, up + bob * smoothstep(0.1, 0.7, h), lean * t * t - low * 0.10 * absf(step) + 0.2 * kneel * low)
		var ring := []
		for k in 18:
			var a := TAU * k / 18
			var wave := cos(a * 6.0) * 0.5 + 0.5 * cos(a * 4.0 + 1.1)
			var r: float = row[1] * wide * (1.0 + low * (0.16 * wave + 0.10 * kneel))
			var p := at + Vector3(cos(a) * r, 0, sin(a) * r * (0.86 + low * 0.28))
			# The hem follows the leg that is forward.
			p.z += low * 0.30 * step * signf(cos(a)) * absf(cos(a))
			if h <= 0.0:
				p.y += 0.05 * float(k % 3 == 0)
			ring.append(p)
		rows.append([ring, at])
	for i in rows.size() - 1:
		var heart: Vector3 = (rows[i][1] as Vector3).lerp(rows[i + 1][1], 0.5)
		for k in 18:
			var n := (k + 1) % 18
			var fold := k % 3 == 0 and i < 4
			s.dark.tri(rows[i][0][k], rows[i + 1][0][k], rows[i + 1][0][n], cloth, heart)
			s.dark.tri(rows[i][0][k], rows[i + 1][0][n], rows[i][0][n], trim if fold and i == 0 else cloth, heart)
			if fold and i == 1:
				# The fold's cut runs out to a point above.
				var out: Vector3 = ((rows[1][0][k] as Vector3) - heart).normalized() * 0.02
				s.dark.tri((rows[1][0][k] as Vector3).lerp(rows[1][0][n], 0.15) + out, (rows[1][0][k] as Vector3).lerp(rows[1][0][n], 0.85) + out, (rows[2][0][k] as Vector3).lerp(rows[2][0][n], 0.5) + out, trim, heart)
	for f: float in [-1.0, 1.0]:
		var foot := Vector3(f * 0.2, 0.06, 0.34 + step * f * 0.30)
		s.dark.tube([foot - Vector3(0, 0, 0.2), foot + Vector3(0, 0, 0.22)], [0.11, 0.07], DARK, 5)
	var belt: Vector3 = rows[4][1]
	s.pale.tube(_ring(belt, 0.30 * wide), _same(0.04, 9), LINEN, 4)
	s.pale.tube([belt + Vector3(0.16, 0, 0.27), belt + Vector3(0.18, -0.3, 0.34), belt + Vector3(0.2 + side * 0.2, -0.62, 0.36 - step * 0.1)], [0.035, 0.04, 0.05], LINEN, 4)
	var shoulders: Vector3 = rows[6][1]
	var neck: Vector3 = rows[7][1]
	var head := neck + Vector3(side * 0.12, 0.20, 0.04 + lean * 0.22)
	_head(s, neck, head, pose)
	if pose.get("stole", false):
		for f: float in [-1.0, 1.0]:
			var low := belt + Vector3(0, -0.55 * (1.0 - 0.5 * kneel), 0.42 + lean * 0.1)
			s.pale.quad(shoulders + Vector3(f * 0.24, 0.08, 0.24), shoulders + Vector3(f * 0.08, 0.08, 0.34), low + Vector3(f * 0.05, 0, 0.04), low + Vector3(f * 0.23, 0, 0.0), WHITE, belt - Vector3(0, 0, 1))
			s.pale.quad(low + Vector3(f * 0.06, 0.19, 0.06), low + Vector3(f * 0.22, 0.19, 0.02), low + Vector3(f * 0.22, 0.05, 0.02), low + Vector3(f * 0.06, 0.05, 0.06), FOE, belt - Vector3(0, 0, 1))
	var hands := {}
	for f: float in [-1.0, 1.0]:
		var to: Vector3 = pose.get("left" if f > 0.0 else "right", Vector3(-0.14 * f, -0.36, 0.34))
		var from := shoulders + Vector3(f * 0.31 * wide, 0.02, 0.0)
		var hand := from + to
		_sleeve(s, from, hand, Vector3(f * 0.10, -0.10, -0.06), cloth, trim)
		hands[f] = hand
	_prop(s, pose, hands)
	return s


static func _head(s: Set, neck: Vector3, head: Vector3, pose: Dictionary) -> void:
	var cloth: Color = pose.get("cloth", INK)
	match String(pose.get("hood", "cowl")):
		"cowl":
			s.dark.tube([neck + Vector3(0, -0.12, 0), neck + Vector3(0, 0.06, 0), head, head + Vector3(0, 0.21, -0.04), head + Vector3(0, 0.36, -0.20), head + Vector3(0, 0.22, -0.44)], [0.36, 0.22, 0.26, 0.22, 0.12, 0.02], cloth, 9)
			_face(s, head + Vector3(0, -0.02, 0.21), 1.0)
		"bald":
			s.dark.tube([neck + Vector3(0, -0.14, 0), neck + Vector3(0, 0.04, 0), neck + Vector3(0, 0.12, 0)], [0.38, 0.27, 0.18], cloth, 9)
			s.pale.tube([neck + Vector3(0, 0.04, 0.02), head + Vector3(0, -0.06, 0.02), head + Vector3(0, 0.12, 0), head + Vector3(0, 0.23, -0.02)], [0.12, 0.19, 0.18, 0.05], LINEN, 8)
			s.dark.tube(_ring(head + Vector3(0, 0.10, -0.01), 0.17), _same(0.06, 9), INK, 4)
			_eyes(s, head + Vector3(0, 0.0, 0.2), 0.9)
		"cone":
			# The penitent's point: tall, with two holes in it.
			var tall: float = pose.get("tall", 0.95)
			var bend: Vector3 = pose.get("bend", Vector3(0, 0, -0.12))
			var cap: Color = pose.get("cap", WHITE)
			var into: Block = s.dark if cap == INK else s.pale
			into.tube([neck + Vector3(0, -0.26, 0.02), neck + Vector3(0, 0.02, 0.02), head, head + Vector3(0, 0.22, 0) + bend * 0.2, head + Vector3(0, tall * 0.62, 0) + bend * 0.6, head + Vector3(0, tall, 0) + bend], [0.40, 0.30, 0.25, 0.20, 0.10, 0.012], cap, 10)
			for f: float in [-1.0, 1.0]:
				var eye: Block = s.pale if cap == INK else s.dark
				eye.tri(head + Vector3(f * 0.19, 0.13, 0.22), head + Vector3(f * 0.04, 0.03, 0.31), head + Vector3(f * 0.17, -0.04, 0.25), WHITE if cap == INK else INK, head)
			if pose.get("cross", false):
				s.pale.box(head + Vector3(0, tall * 0.44, 0.21) + bend * 0.4, Vector3(0.07, 0.42, 0.04), Basis.IDENTITY, WHITE)
				s.pale.box(head + Vector3(0, tall * 0.52, 0.21) + bend * 0.4, Vector3(0.26, 0.07, 0.04), Basis.IDENTITY, WHITE)


static func _face(s: Set, at: Vector3, size: float) -> void:
	var heart := at - Vector3(0, 0, 1)
	s.pale.quad(at + Vector3(-0.15, 0.10, 0.02) * size, at + Vector3(0.15, 0.10, 0.02) * size, at + Vector3(0.10, -0.12, 0.06) * size, at + Vector3(-0.10, -0.12, 0.06) * size, LINEN, heart)
	s.pale.tri(at + Vector3(0.10, -0.12, 0.06) * size, at + Vector3(-0.10, -0.12, 0.06) * size, at + Vector3(0, -0.24, 0.04) * size, LINEN, heart)
	_eyes(s, at, size)


static func _eyes(s: Set, at: Vector3, size: float) -> void:
	for f: float in [-1.0, 1.0]:
		s.dark.tri(at + Vector3(f * 0.14, 0.08, 0.10) * size, at + Vector3(f * 0.03, 0.02, 0.12) * size, at + Vector3(f * 0.11, -0.02, 0.10) * size, INK, at - Vector3(0, 0, 1))


static func _sleeve(s: Set, from: Vector3, hand: Vector3, bend: Vector3, cloth: Color, trim: Color) -> void:
	var elbow := (from + hand) * 0.5 + bend
	var along := (hand - elbow).normalized()
	s.dark.tube([from + Vector3(0, 0.06, 0), elbow, hand - along * 0.10], [0.16, 0.14, 0.20], cloth, 7)
	s.pale.tube([hand - along * 0.13, hand - along * 0.07], [0.205, 0.215], trim, 7)
	s.pale.tube([hand - along * 0.08, hand + along * 0.10], [0.085, 0.07], LINEN, 5)


static func _prop(s: Set, pose: Dictionary, hands: Dictionary) -> void:
	var left: Vector3 = hands[1.0]
	var right: Vector3 = hands[-1.0]
	match String(pose.get("prop", "")):
		"censer":
			var pot := right + (pose.get("swing", Vector3(0, -0.8, 0.2)) as Vector3)
			s.pale.tube([right, right.lerp(pot, 0.5) + Vector3(0, -0.04, 0), pot], [0.03, 0.025, 0.03], BONE, 4)
			s.pale.tube([pot + Vector3(0, 0.26, 0), pot + Vector3(0, 0.14, 0), pot, pot + Vector3(0, -0.17, 0), pot + Vector3(0, -0.24, 0)], [0.02, 0.16, 0.21, 0.15, 0.03], LIT, 7)
			s.pale.tube(_ring(pot, 0.20), _same(0.04, 9), BONE, 3)
		"candle":
			s.pale.tube([right + Vector3(0, -0.3, 0.02), right + Vector3(0, 0.62, 0.02)], [0.07, 0.06], WHITE, 6)
			s.pale.tube([right + Vector3(0, 0.62, 0.02), right + Vector3(0, 0.78, 0.02), right + Vector3(0.05 * float(pose.get("flick", 1.0)), 1.12, 0.02)], [0.03, 0.12, 0.005], LIT, 6)
		"halberd":
			var up: Vector3 = (pose.get("aim", Vector3(0.05, 1, 0.1)) as Vector3).normalized()
			var tip := right + up * 1.35
			s.dark.tube([right - up * 0.9, tip], [0.05, 0.045], DARK, 5)
			var flat := up.cross(Vector3.BACK).normalized() if absf(up.z) < 0.8 else Vector3.RIGHT
			var out := up.cross(flat)
			s.pale.tube([tip, tip + up * 0.18, tip + up * 0.66], [0.05, 0.10, 0.005], WHITE, 4)
			for f: float in [-1.0, 1.0]:
				s.pale.quad(tip + up * 0.12 + flat * 0.05, tip + up * 0.18 + flat * 0.48, tip - up * 0.26 + flat * 0.40, tip - up * 0.14 + flat * 0.05, WHITE, tip - out * f)
				s.pale.tri(tip + up * 0.06 - flat * 0.04, tip - flat * 0.36, tip - up * 0.12 - flat * 0.04, WHITE, tip - out * f)
				s.pale.quad(tip - up * 0.3 - flat * 0.06, tip - up * 0.3 + flat * 0.06, tip - up * 0.55 + flat * 0.18, tip - up * 0.57 - flat * 0.18, FOE, tip - out * f)
		"staff":
			var up: Vector3 = (pose.get("aim", Vector3(0.0, 1, 0.1)) as Vector3).normalized()
			var base := right - up * float(pose.get("grip", 1.15))
			cross_staff(s, base, base + up * 2.7)
		"rope":
			s.pale.tube([right, left], [0.05, 0.05], LINEN, 4)
		"book":
			var at := left + Vector3(-0.06, 0.06, 0.1)
			for f: float in [-1.0, 1.0]:
				s.pale.quad(at, at + Vector3(0, -0.05, 0.40), at + Vector3(f * 0.36, 0.08, 0.42), at + Vector3(f * 0.36, 0.10, 0.0), WHITE, at - Vector3(0, 1, 0))
				s.dark.quad(at + Vector3(0, -0.03, -0.03), at + Vector3(0, -0.08, 0.44), at + Vector3(f * 0.40, 0.05, 0.46), at + Vector3(f * 0.40, 0.07, -0.03), INK, at + Vector3(0, 1, 0))


## A processional cross: square ends, cut through, rays between its arms.
static func cross_staff(s: Set, low: Vector3, high: Vector3, size := 1.0) -> void:
	var up := (high - low).normalized()
	s.dark.tube([low, high - up * 0.5 * size], [0.06 * size, 0.05 * size], DARK, 6)
	var side := Vector3.RIGHT
	var turn := Basis(side, up, side.cross(up)).orthonormalized()
	s.pale.tube([high - up * 1.0 * size, high - up * 0.92 * size], [0.12 * size, 0.12 * size], FOE, 6)
	s.pale.box(high - up * 0.28 * size, Vector3(0.17, 1.0, 0.11) * size, turn, WHITE)
	s.pale.box(high - up * 0.14 * size, Vector3(0.86, 0.17, 0.11) * size, turn, WHITE)
	for e: Vector3 in [Vector3(0.45, -0.14, 0), Vector3(-0.45, -0.14, 0), Vector3(0, 0.28, 0)]:
		s.pale.box(high + turn * (e * size), Vector3(0.26, 0.26, 0.13) * size, turn, WHITE)
	for k in 4:
		var a := PI * 0.25 + PI * 0.5 * k
		var c := high - up * 0.14 * size
		var d := turn * Vector3(cos(a), sin(a), 0)
		var w := turn * Vector3(-sin(a), cos(a), 0) * 0.07 * size
		for f: float in [-1.0, 1.0]:
			s.pale.tri(c + d * 0.1 * size - w, c + d * 0.1 * size + w, c + d * 0.5 * size, LIT, c - turn.z * f)


static func _ring(at: Vector3, r: float, n := 8) -> Array:
	var out := []
	for k in n + 1:
		out.append(at + Vector3(cos(TAU * k / n) * r, 0, sin(TAU * k / n) * r))
	return out


static func _same(w: float, n: int) -> Array:
	var out := []
	for k in n:
		out.append(w)
	return out


# ------------------------------------------------------------------ who there is
const WALK := [{"step": 0.9, "lean": 0.10, "bob": 0.0}, {"step": 0.2, "lean": 0.07, "bob": 0.08}, {"step": -0.9, "lean": 0.10, "bob": 0.0}, {"step": -0.2, "lean": 0.07, "bob": 0.08}]


static func _with(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out


## key -> what to cut. Each is one pose.
static func list() -> Dictionary:
	var all := {}
	for k in 4:
		var w: Dictionary = WALK[k]
		var bob: float = w.bob
		# Bearers: one shoulder under the pole, and both hands on it.
		all["bear%d" % k] = _with(w, {"hood": "bald", "lean": 0.22, "left": Vector3(0.0, 0.38, 0.16), "right": Vector3(0.30, 0.20, 0.30), "bob": bob * 0.6})
		all["heave%d" % k] = _with(w, {"hood": "bald", "lean": 0.42, "left": Vector3(0.0, 0.36, 0.2), "right": Vector3(0.3, 0.18, 0.4), "bob": -0.10 + bob, "side": 0.1 if k < 2 else -0.1})
		var swing: Vector3 = [Vector3(-0.62, -0.48, 0.25), Vector3(0.0, -0.82, 0.30), Vector3(0.62, -0.48, 0.30), Vector3(0.0, -0.82, 0.25)][k]
		all["censer%d" % k] = _with(w, {"hood": "cowl", "prop": "censer", "right": Vector3(-0.24, 0.12, 0.36), "swing": swing, "left": Vector3(-0.16, -0.3, 0.32), "stole": true})
		all["candle%d" % k] = _with(w, {"hood": "cowl", "prop": "candle", "right": Vector3(0.20, -0.12, 0.42), "left": Vector3(-0.22, -0.22, 0.42), "flick": 1.0 if k % 2 else -1.0})
		all["pike%d" % k] = _with(w, {"hood": "cone", "prop": "halberd", "right": Vector3(-0.08, -0.20, 0.34), "left": Vector3(-0.30, -0.05, 0.42), "aim": Vector3(0.1, 1, 0.18)})
		all["pull%d" % k] = _with(w, {"hood": "cone", "lean": 0.62, "bob": -0.06 + bob, "left": Vector3(-0.08, -0.42, 0.18), "right": Vector3(0.08, -0.42, 0.18), "prop": "rope", "bend": Vector3(0, -0.1, -0.35)})
		# The censer thrown round the head: what the escort fights with.
		var a := TAU * k / 4
		all["whirl%d" % k] = {"hood": "cowl", "prop": "censer", "right": Vector3(0.1, 0.48, 0.1), "swing": Vector3(cos(a) * 1.25, 0.1, sin(a) * 1.25), "left": Vector3(0.25, 0.1, 0.2), "stole": true, "lean": -0.06, "side": cos(a) * -0.12}
	all["pike_up"] = {"hood": "cone", "prop": "halberd", "right": Vector3(-0.1, 0.45, -0.15), "left": Vector3(-0.3, 0.3, 0.2), "aim": Vector3(-0.3, 1, -0.7), "lean": -0.2, "step": 0.8}
	all["pike_cut"] = {"hood": "cone", "prop": "halberd", "right": Vector3(0.05, -0.1, 0.55), "left": Vector3(-0.15, -0.3, 0.6), "aim": Vector3(0.15, 0.1, 1.0), "lean": 0.35, "step": 1.0, "bend": Vector3(0, 0, -0.3)}
	all["kneel"] = {"hood": "bald", "kneel": 1.0, "lean": 0.35, "left": Vector3(-0.22, 0.05, 0.45), "right": Vector3(0.22, 0.05, 0.45)}
	for hood: String in ["bald", "cowl", "cone"]:
		all["fall_" + hood] = {"hood": hood, "lean": -0.5, "left": Vector3(0.45, 0.35, 0.1), "right": Vector3(-0.45, 0.4, 0.0), "step": 0.9, "bend": Vector3(0.2, 0, -0.4)}
	# The ringer: reaches up, hauls, hangs with his whole weight.
	all["ring0"] = {"hood": "cone", "left": Vector3(-0.16, 0.66, 0.16), "right": Vector3(0.16, 0.74, 0.16), "prop": "rope", "lean": -0.06, "bob": 0.12}
	all["ring1"] = {"hood": "cone", "left": Vector3(-0.18, 0.10, 0.36), "right": Vector3(0.18, 0.22, 0.36), "prop": "rope", "lean": 0.2, "bob": -0.05}
	all["ring2"] = {"hood": "cone", "kneel": 0.8, "left": Vector3(-0.18, -0.15, 0.36), "right": Vector3(0.18, 0.0, 0.36), "prop": "rope", "lean": 0.5, "bend": Vector3(0, -0.1, -0.4)}
	all["ring3"] = {"hood": "cone", "kneel": 0.4, "left": Vector3(-0.18, 0.45, 0.22), "right": Vector3(0.18, 0.55, 0.22), "prop": "rope", "lean": -0.25, "side": 0.14, "bend": Vector3(0.1, 0, 0.2)}
	# The Inquisitor.
	var him := {"hood": "cone", "tall": 1.15, "cross": true, "cap": INK, "trim": WHITE, "stole": true, "wide": 1.08}
	for k in 4:
		all["inq_walk%d" % k] = _with(_with(him, WALK[k]), {"prop": "staff", "right": Vector3(-0.22, 0.02, 0.36), "aim": Vector3(-0.06, 1, 0.10 if k % 2 else 0.28), "left": Vector3(-0.12, -0.36, 0.30)})
	all["inq_stand"] = _with(him, {"prop": "staff", "right": Vector3(-0.24, 0.04, 0.34), "left": Vector3(0.10, -0.36, 0.28)})
	all["inq_raise0"] = _with(him, {"prop": "staff", "right": Vector3(-0.28, 0.46, 0.10), "aim": Vector3(-0.25, 1, -0.1), "left": Vector3(0.40, 0.18, 0.18), "lean": -0.10, "grip": 1.0})
	all["inq_raise1"] = _with(him, {"prop": "staff", "right": Vector3(-0.10, 0.72, 0.05), "aim": Vector3(-0.1, 1, -0.22), "left": Vector3(0.52, 0.46, 0.05), "lean": -0.24, "grip": 0.8, "bob": 0.06})
	all["inq_strike"] = _with(him, {"prop": "staff", "right": Vector3(0.05, -0.06, 0.52), "aim": Vector3(0.0, 1, 0.75), "left": Vector3(-0.28, 0.0, 0.5), "lean": 0.42, "step": 0.9, "grip": 0.9})
	all["inq_cast0"] = _with(him, {"prop": "staff", "right": Vector3(-0.4, -0.05, 0.1), "aim": Vector3(-0.35, 1, -0.2), "left": Vector3(0.36, 0.52, -0.35), "lean": -0.22, "side": 0.12, "step": -0.6})
	all["inq_cast1"] = _with(him, {"prop": "staff", "right": Vector3(-0.42, -0.1, -0.12), "aim": Vector3(-0.4, 1, -0.4), "left": Vector3(-0.05, 0.16, 0.72), "lean": 0.34, "step": 0.9})
	all["inq_pull0"] = _with(him, {"right": Vector3(0.12, -0.10, 0.60), "left": Vector3(-0.14, 0.02, 0.48), "lean": -0.16, "step": 0.8})
	all["inq_pull1"] = _with(him, {"right": Vector3(0.10, -0.14, 0.34), "left": Vector3(-0.14, -0.02, 0.58), "lean": -0.42, "step": 0.9, "bob": -0.08})
	all["inq_stagger0"] = _with(him, {"right": Vector3(-0.55, 0.30, -0.2), "left": Vector3(0.52, 0.40, 0.0), "lean": -0.45, "side": 0.16, "step": -0.9, "bend": Vector3(0.2, 0, 0.3)})
	all["inq_stagger1"] = _with(him, {"right": Vector3(-0.30, -0.30, 0.45), "left": Vector3(0.28, -0.34, 0.45), "kneel": 1.0, "lean": 0.48, "bend": Vector3(-0.1, -0.1, -0.35)})
	all["inq_stagger2"] = _with(him, {"right": Vector3(-0.26, -0.28, 0.48), "left": Vector3(0.05, 0.20, 0.5), "kneel": 1.0, "lean": 0.36, "side": -0.08, "bend": Vector3(0.1, -0.1, -0.3)})
	all["inq_pray0"] = _with(him, {"prop": "book", "right": Vector3(0.0, 0.50, 0.22), "left": Vector3(-0.20, -0.10, 0.42), "lean": 0.05})
	all["inq_pray1"] = _with(him, {"prop": "book", "right": Vector3(-0.16, 0.62, 0.10), "left": Vector3(-0.20, -0.08, 0.42), "lean": -0.06})
	var sets := {}
	for key: String in all:
		sets[key] = person(all[key])
	return sets
