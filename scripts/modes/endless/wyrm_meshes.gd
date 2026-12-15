extends RefCounted
## The Bone Wyrm (ADR 0016): a charred skull as big as a cart dragging its own
## spine through the gutter, its lower jaw a trap wider than the head so the
## hellfire in its throat shows from above. Once it has ribs the fire burns in
## the cage of its chest, where the sacrificed go. The bones are black, lit
## along their tops in bone; the fire is red with a bone heart. It grows by
## joints: ribs, then legs, then wings.
## +Z ahead, +X its left, Y 0 the street. Opus, 2026-12-13.

const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const INK := Knife.INK
const DARK := Knife.DARK
const BONE := Knife.BONE
const RED := Knife.RED
const FLAT := preload("res://shaders/ink/ink_titan_flat.gdshader")
## The black's bone rim, as the Black Mother's: the Colony's Abominations are one hand.
const RIM := 0.07

## Stages: the skull and spine, ribs, legs, wings.
const SKULL := 0
const RIBS := 1
const LEGS := 2
const WINGS := 3
## The spine from the skull's back to the tail's tip, metres at size one.
const LENGTH := 7.0
const BONES := 17
## The skull is cut this much larger than the spine it ends: it is the beast.
const HEAD := 1.5
## The bones that carry the legs (shoulders, hips) and the wings.
const LEG_BONES := [3, 11]
const WING_BONE := 3
const BREATH := ["gather", "gather1", "gape", "roar"]
## Its drawings: crawl 0-3, the breath (gather, deeper, gape, roar), the flight 0-3.
const POSES := {
	"crawl0": {"phase": 0.0}, "crawl1": {"phase": 0.25}, "crawl2": {"phase": 0.5}, "crawl3": {"phase": 0.75},
	"gather": {"phase": 0.1, "jaw": 0.15, "head": -0.25, "reel": 0.35},
	# Reeled further back, the skull lower, the jaw cracking on the fire (Wrath's tell).
	"gather1": {"phase": 0.12, "jaw": 0.34, "head": -0.4, "reel": 0.62},
	"gape": {"phase": 0.15, "jaw": 1.05, "head": 0.30, "reel": -0.30},
	"roar": {"phase": 0.2, "jaw": 0.85, "head": 0.22, "reel": -0.20},
	"fly0": {"phase": 0.0, "fly": 0.0}, "fly1": {"phase": 0.3, "fly": 0.33}, "fly2": {"phase": 0.55, "fly": 0.66}, "fly3": {"phase": 0.8, "fly": 1.0},
}


static func key(stage: int, pose: String) -> String:
	return "wyrm%d_%s" % [stage, pose]


## One drawing of the whole Wyrm at a stage, its spine waved in place (the
## drawings' sheets; the street lays it in pieces).
static func wyrm(figures: Node, stage: int, pose: Dictionary) -> ArrayMesh:
	return _cut(figures, stage, pose, pose.has("fly"), -1)


## The Wyrm in pieces, so its spine follows the path its skull takes
## (bone_wyrm.gd trail_at): piece 0 is the skull and the neck's bone, each other
## piece one bone with its ribs, its legs, its wings. A piece is cut about its
## pivot, the front of its bone over the street, +Z ahead along the spine;
## whoever lays it puts the pivot `pivot(i)` metres behind the skull at size one
## (lay()) and turns it toward the pivot before.
## `foe`: turned on the Colony (Wrath), its coals and its throat in the enemy's ink.
static func piece(figures: Node, stage: int, i: int, variant: String, foe := false) -> ArrayMesh:
	_foe = foe
	var mesh := _cut(figures, stage, POSES[variant.trim_prefix("air_")], variant.begins_with("air_"), i)
	_foe = false
	return mesh


static var _foe := false


static func _fire() -> Color:
	return Knife.TRIM if _foe else RED


static func piece_key(stage: int, i: int, variant: String) -> String:
	return "wyrm%d_%02d_%s" % [stage, i, variant]


## Which drawing piece `i` needs in a pose: the bones are alike crawling; the
## skull breathes, the legs step and the wings beat. "air_" while it flies.
static func variant(stage: int, i: int, pose: String, flying: bool) -> String:
	var name := "crawl0"
	if i == 0:
		name = pose if pose in BREATH else "crawl0"
	elif flying and i == WING_BONE:
		name = pose if pose.begins_with("fly") else "fly1"
	elif not flying and stage >= LEGS and i in LEG_BONES and pose.begins_with("crawl"):
		name = pose
	return ("air_" if flying else "") + name


static func pivot(i: int) -> float:
	return i * LENGTH / BONES


## The wave that runs down the Wyrm as it goes, as (wavelength, height) in shares
## of its length: slithering it bends hard, on legs it walks low and stiff like a
## lizard, flying it glides in long S-curves.
static func wave(stage: int, flying: bool) -> Vector2:
	if flying:
		return Vector2(1.3, 0.035)
	if stage >= LEGS:
		return Vector2(1.15, 0.04)
	return Vector2(0.75, 0.085)


## The pieces' pivots, BONES + 1 of them down to the tail's tip: `sample` gives
## the trail's place and turn `d` metres behind the skull. The wave is laid across
## it fixed to the street: each stone the Wyrm passes keeps its place in the wave,
## so the body slides through its S as a snake's does, and lies still in it when
## the Wyrm stops. The skull rides the trail itself; its breath goes where it looks.
static func lay(sample: Callable, size: float, travel: float, stage: int, flying: bool) -> Array[Vector3]:
	var body := LENGTH * size
	var w := wave(stage, flying)
	var pts: Array[Vector3] = []
	for i in BONES + 1:
		var d := pivot(i) * size
		var t := i / float(BONES)
		var xf: Transform3D = sample.call(d)
		var high := w.y * body * minf(1.0, t * 3.0) * (0.8 + 0.4 * t)
		pts.append(xf.origin + xf.basis.x * high * sin(TAU * (travel - d) / (w.x * body)))
	return pts


## The Wyrm, or its piece `only` of it (-1 the whole). Every bone's dice are thrown
## either way, so a piece is cut as it is in the whole drawing.
static func _cut(figures: Node, stage: int, pose: Dictionary, flying: bool, only: int) -> ArrayMesh:
	var k := Knife.new()
	var pick := func(i: int) -> Knife: return k if only < 0 or i == only else null
	var dice := RandomNumberGenerator.new()
	dice.seed = 1347
	var spine := _spine(pose, flying) if only < 0 else _line(pose, flying, only)
	_vertebrae(pick, spine, dice)
	if only <= 0:
		_skull(k, spine, pose)
	if stage >= RIBS:
		_ribs(pick, spine, dice, flying)
	if stage >= LEGS:
		_legs(pick, spine, pose, flying)
	if (stage >= WINGS or flying) and (only < 0 or only == WING_BONE):
		_wings(k, spine, pose, flying)
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])


## The middle line from the skull's back (0) to the tail (BONES): a wave runs down
## it toward the tail, wider behind. The neck rears; the tail drags. Flying, it
## hangs in an S under the wings.
static func _spine(pose: Dictionary, flying: bool) -> Array[Vector3]:
	var phase: float = pose.get("phase", 0.0)
	var reel: float = pose.get("reel", 0.0)
	var pts: Array[Vector3] = []
	for i in BONES + 1:
		var t := i / float(BONES)
		var z := -t * LENGTH + reel * (1.0 - t) * 0.8
		var wide := 0.2 + 1.05 * t * t
		var x := sin(TAU * (t * 1.1 - phase)) * wide
		var y := 0.62 - 0.40 * t + 0.42 * (1.0 - t) * (1.0 - t) * (1.0 - t)
		if flying:
			y = 3.4 + sin(TAU * (t * 0.8 - phase)) * 0.45 * t - 1.2 * t * t
			x = sin(TAU * (t * 0.9 - phase)) * (0.15 + 0.6 * t)
		pts.append(Vector3(x, y, z))
	return pts


## The spine laid straight down the street with piece `only`'s pivot on the
## origin: the trail bends it. The breath's reel moves only the skull's piece.
## Flying, it hangs from its lift (bone_wyrm.gd LIFT), the tail lowest.
static func _line(pose: Dictionary, flying: bool, only: int) -> Array[Vector3]:
	var reel: float = pose.get("reel", 0.0) if only == 0 else 0.0
	var pts: Array[Vector3] = []
	for i in BONES + 1:
		var t := i / float(BONES)
		var z := pivot(only) - pivot(i) + reel * (1.0 - t) * 0.8
		var y := 0.62 - 0.40 * t + 0.42 * (1.0 - t) * (1.0 - t) * (1.0 - t)
		if flying:
			y = sin(TAU * t * 0.8) * 0.45 * t - 1.2 * t * t
		pts.append(Vector3(0.0, y, z))
	return pts


## The bone of the spine nearest a point on the street.
static func _bone_at(spine: Array[Vector3], at: Vector3) -> int:
	var best := 0
	var near := INF
	for i in BONES:
		var mid := (spine[i] + spine[i + 1]) * 0.5
		var far := Vector2(mid.x - at.x, mid.z - at.z).length_squared()
		if far < near:
			near = far
			best = i
	return best


## Each bone of the spine: a thick body, a blade standing up and back over it,
## two side spikes. The blades are tallest over the shoulders and not all of them
## catch the light; the tail's last bone is a bone spike.
static func _vertebrae(pick: Callable, spine: Array[Vector3], dice: RandomNumberGenerator) -> void:
	for i in BONES:
		var k: Knife = pick.call(i)
		var a: Vector3 = spine[i]
		var b: Vector3 = spine[i + 1]
		var t := i / float(BONES)
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var thick := lerpf(0.29, 0.05, pow(t, 0.75))
		# A gap between bones so the chain reads as bones.
		var p0 := a.lerp(b, 0.08)
		var p1 := a.lerp(b, 0.88)
		if i == BONES - 1:
			if k:
				k.pale.tube([p0, p0.lerp(b, 0.5) + Vector3.UP * 0.04, b + along * 0.55], [thick * 1.2, thick * 0.75, 0.0], BONE, 5)
			continue
		if k:
			k.dark.tube([p0, p0.lerp(p1, 0.5) + Vector3.UP * thick * 0.15, p1], [thick * 0.8, thick, thick * 0.8], INK, 8)
		var tall := (0.30 + 0.72 * sin(PI * clampf(t * 1.8 + 0.06, 0.0, 1.0))) * (0.78 + 0.38 * dice.randf())
		if t > 0.5:
			tall *= lerpf(1.0, 0.2, (t - 0.5) / 0.5)
		var root := a.lerp(b, 0.45) + Vector3.UP * thick * 0.6
		var tip := root + (Vector3.UP * 0.85 - along * 0.6 + side * (dice.randf() - 0.5) * 0.3).normalized() * tall
		if k:
			k.dark.tube([root - along * thick * 0.7, root.lerp(tip, 0.4) - along * thick * 0.15, tip], [thick * 0.95, thick * 0.5, 0.0], INK, 5)
		# Its lit front edge, on most.
		if k and tall > 0.24 and i % 4 != 2:
			k.sliver(root + Vector3.UP * thick * 0.35 + along * thick * 0.3, tip - (tip - root) * 0.14, 0.05 + 0.07 * tall, (Vector3.UP + along).normalized(), BONE)
		if t < 0.7:
			for s: float in [-1.0, 1.0]:
				var long := (0.26 + 0.22 * dice.randf()) * (1.0 - t) * (1.3 if s > 0.0 else 0.85)
				var at := a.lerp(b, 0.5) + side * s * thick * 0.6
				if k:
					k.dark.tube([at, a.lerp(b, 0.62) + side * s * (thick + long) - Vector3.UP * 0.06], [thick * 0.45, 0.0], INK, 4)


## The skull: long, horned, the snout a black tongue lying in a lower jaw wider
## than the head; holes for eyes with a red coal in each, uneven bone teeth.
static func _skull(k: Knife, spine: Array[Vector3], pose: Dictionary) -> void:
	var neck: Vector3 = spine[0]
	var head_up: float = pose.get("head", 0.0)
	var jaw: float = pose.get("jaw", 0.08)
	var ahead := (spine[0] - spine[2]).normalized()
	ahead = (ahead * Vector3(1, 0, 1)).normalized()
	var side := Vector3.UP.cross(ahead).normalized()
	var up := ahead.cross(side).normalized() * -1.0
	if up.y < 0.0:
		up = -up
	# Pitched up by `head`: the snout lifts, the jaw drops toward the page.
	var fwd := (ahead * cos(head_up) + up * sin(head_up)).normalized()
	var top := (up * cos(head_up) - ahead * sin(head_up)).normalized()
	var back := neck + ahead * 0.10 + Vector3.UP * 0.26
	var at := func(f: float, s: float, u: float) -> Vector3: return back + (fwd * f + side * s + top * u) * HEAD
	# The neck: two thick bones up into the skull's back.
	k.dark.tube([spine[1], neck, at.call(0.05, 0.0, -0.05)], [0.22, 0.27, 0.20 * HEAD], INK, 8)
	# The cranium and snout: a hide from the back of the skull to the snout's tip.
	var sizes := [Vector2(0.30, 0.22), Vector2(0.42, 0.27), Vector2(0.31, 0.18), Vector2(0.21, 0.12), Vector2(0.09, 0.06)]
	for j in sizes.size():
		sizes[j] = (sizes[j] as Vector2) * HEAD
	var h := Knife.Hide.new([at.call(-0.05, 0.0, 0.02), at.call(0.30, 0.0, 0.08), at.call(0.70, 0.0, 0.03), at.call(1.10, 0.0, -0.04), at.call(1.48, 0.0, -0.10)],
		sizes, 0.0, 3, Callable(), top)
	k.skin(k.dark, h, 10, INK)
	for s: float in [-1.0, 1.0]:
		# The brow over each eye, lit; the eye a hole with a coal in it, the left larger.
		var eye: Vector3 = at.call(0.46, s * 0.27, 0.13)
		k.dark.gem(eye + top * 0.03, (top * 0.8 + side * s * 0.6).normalized(), 0.13 * HEAD, DARK)
		k.marks.gem(eye + top * 0.09 + side * s * 0.03, (top + side * s * 0.4).normalized(), (0.065 if s > 0.0 else 0.05) * HEAD, _fire())
		k.sliver(at.call(0.22, s * 0.31, 0.23), at.call(0.68, s * 0.21, 0.17), 0.07 * HEAD, top, BONE, side * s * 0.06)
		# Horns swept back off the skull, the right one snapped short.
		var root: Vector3 = at.call(0.06, s * 0.24, 0.16)
		var long := (1.35 if s > 0.0 else 0.75) * HEAD
		var h0 := root + (-fwd * 0.8 + side * s * 0.5 + top * 0.35).normalized() * long * 0.45
		var h1 := h0 + (-fwd * 0.9 + side * s * 0.3 - top * 0.05).normalized() * long * 0.55
		k.dark.tube([root, h0, h1], [0.13 * HEAD, 0.085 * HEAD, 0.015 if s > 0.0 else 0.07 * HEAD], INK, 6)
		k.sliver(root + top * 0.08, h0.lerp(h1, 0.62) + top * 0.04, 0.05 * HEAD, top, BONE)
		# The snout's long cut, one side only lit full length.
		k.sliver(at.call(0.74, s * 0.10, 0.12), at.call(1.36 if s > 0.0 else 1.12, s * 0.04, 0.05), (0.05 if s > 0.0 else 0.04) * HEAD, top, BONE)
	# Nostrils: two torn holes at the tip, uneven.
	k.marks.gem(at.call(1.37, 0.05, 0.05), top, 0.045 * HEAD, DARK)
	k.marks.gem(at.call(1.35, -0.055, 0.05), top, 0.034 * HEAD, DARK)
	# Upper teeth along the snout's edge.
	var lengths := [0.10, 0.17, 0.09, 0.24, 0.12, 0.08, 0.15, 0.20, 0.07]
	for s: float in [-1.0, 1.0]:
		for i in lengths.size():
			var f := 0.42 + 0.115 * i
			var w := lerpf(0.28, 0.08, f / 1.48)
			var root: Vector3 = at.call(f, s * w, -0.06)
			var long: float = float(lengths[(i + (2 if s > 0.0 else 0)) % lengths.size()]) * HEAD
			k.pale.tube([root, root - top * long * 0.6 + side * s * 0.03, root - top * long + fwd * 0.04], [0.04 * HEAD, 0.025 * HEAD, 0.0], BONE, 4)
	# The lower jaw: a trap wider and longer than the skull, hinged under its back, dropped by `jaw`.
	var hinge: Vector3 = at.call(0.10, 0.0, -0.14)
	var jaw_fwd := (fwd * cos(jaw) - top * sin(jaw)).normalized()
	var jaw_top := (top * cos(jaw) + fwd * sin(jaw)).normalized()
	var jat := func(f: float, s: float, u: float) -> Vector3: return hinge + (jaw_fwd * f + side * s + jaw_top * u) * HEAD
	var mouth := []
	for s: float in [-1.0, 1.0]:
		var path := [jat.call(0.0, s * 0.34, 0.0), jat.call(0.45, s * 0.52, 0.01), jat.call(1.0, s * 0.38, 0.0), jat.call(1.55, s * 0.10, -0.02)]
		k.dark.tube(path, [0.13 * HEAD, 0.12 * HEAD, 0.09 * HEAD, 0.05 * HEAD], INK, 6)
		k.sliver((path[0] as Vector3) + jaw_top * 0.10, (path[2] as Vector3) + jaw_top * 0.08, 0.055 * HEAD, jaw_top, BONE)
		mouth.append(path)
		var low := [0.15, 0.09, 0.22, 0.11, 0.17, 0.08, 0.14]
		for i in low.size():
			var f := 0.30 + 0.17 * i
			var root: Vector3 = jat.call(f, s * lerpf(0.50, 0.12, f / 1.55), 0.04)
			var long: float = float(low[(i + (0 if s > 0.0 else 3)) % low.size()]) * HEAD
			# Leaning out of the trap so a crescent shows from above.
			k.pale.tube([root, root + (jaw_top * 0.8 + side * s * 0.5).normalized() * long], [0.045 * HEAD, 0.0], BONE, 4)
	k.dark.tube([jat.call(1.45, 0.10, -0.02), jat.call(1.58, 0.0, -0.03), jat.call(1.45, -0.10, -0.02)], [0.05 * HEAD, 0.065 * HEAD, 0.05 * HEAD], INK, 5)
	# The throat's fire between the jaws: red with a bone heart, open as the jaw drops.
	var gape := clampf(jaw / 1.0, 0.12, 1.0)
	var l: Array = mouth[0]
	var r: Array = mouth[1]
	for i in 3:
		var a: Vector3 = (l[i] as Vector3).lerp(r[i], 0.07)
		var b: Vector3 = (l[i + 1] as Vector3).lerp(r[i + 1], 0.07)
		var c: Vector3 = (r[i + 1] as Vector3).lerp(l[i + 1], 0.07)
		var d: Vector3 = (r[i] as Vector3).lerp(l[i], 0.07)
		var lift := jaw_top * 0.06
		if _foe:
			# Black fire with the enemy's ink up its middle (the enemy's fire is never red).
			k.marks.quad(a + lift, b + lift, c + lift, d + lift, DARK, (a + c) * 0.5 - jaw_top)
			k.marks.quad(a.lerp(d, 0.3) + lift * 1.3, b.lerp(c, 0.3) + lift * 1.3, b.lerp(c, 0.7) + lift * 1.3, a.lerp(d, 0.7) + lift * 1.3, Knife.TRIM, (a + c) * 0.5 - jaw_top)
		else:
			k.marks.quad(a + lift, b + lift, c + lift, d + lift, RED, (a + c) * 0.5 - jaw_top)
	var heart: Vector3 = ((l[1] as Vector3) + (r[1] as Vector3)) * 0.5 + jaw_top * 0.10
	k.marks.gem(heart, jaw_top, (0.13 * gape + 0.06) * HEAD, BONE)


## Ribs: thick hoops out of the chest's bones, arching out and down to the street
## and curling under, longest behind the shoulders. Inside them the fire.
static func _ribs(pick: Callable, spine: Array[Vector3], dice: RandomNumberGenerator, flying: bool) -> void:
	var first := 2
	var last := 9
	# Seven pairs, not evenly spaced; the near fifth is snapped short.
	for i: int in [2, 3, 4, 5, 6, 8, 9]:
		var k: Knife = pick.call(i)
		var a: Vector3 = spine[i]
		var b: Vector3 = spine[i + 1]
		var along := (b - a).normalized()
		var side := along.cross(Vector3.UP).normalized()
		var t := (i - first) / float(last - first)
		var reach := (0.85 + 0.6 * sin(PI * (0.2 + 0.75 * t))) * (0.88 + 0.2 * dice.randf())
		for s: float in [-1.0, 1.0]:
			var root := a.lerp(b, 0.5) + side * s * 0.14
			if i == 5 and s > 0.0:
				if not k:
					continue
				var stub := root + side * s * reach * 0.5 + Vector3.UP * 0.16 - along * 0.1
				k.dark.tube([root, root.lerp(stub, 0.5) + Vector3.UP * 0.06, stub], [0.115, 0.09, 0.05], INK, 6)
				k.pale.tube([stub, stub + (side * s * 0.6 + Vector3.DOWN * 0.4).normalized() * 0.18], [0.05, 0.0], BONE, 4)
				continue
			var out := root + side * s * reach * 0.75 + Vector3.UP * 0.20 - along * 0.15
			# Down to the street; flying, they hang under the spine.
			var floor_y := root.y - 0.55 if flying else 0.08
			var low := root + side * s * reach + Vector3.DOWN * (root.y - floor_y) - along * 0.32
			var curl := low - side * s * reach * 0.30 - along * 0.05 + Vector3.UP * 0.03
			if k:
				k.dark.tube(Knife.curve([root, out, low, curl], 3), Knife.taper(0.115, 0.035, 10, 0.02), INK, 6)
			# Not every rib catches the light, and never two neighbours alike.
			if (i + (1 if s > 0.0 else 0)) % 3 != 0:
				var lit := 0.05 + 0.02 * dice.randf()
				if k:
					k.sliver(root + Vector3.UP * 0.10, out.lerp(low, 0.18) + Vector3.UP * 0.07, lit, Vector3.UP, BONE)
	# The fire in the cage: tongues on the street between the ribs, a bone heart.
	var mid: Vector3 = spine[5] * Vector3(1, 0, 1) + Vector3.UP * 0.05
	var long := spine[3].distance_to(spine[8])
	var along := (spine[3] - spine[8]).normalized()
	var side := along.cross(Vector3.UP).normalized()
	# They rise past the spine so the fire shows between the blades from above.
	var tongues := [[-0.42, 1.25, 0.46], [-0.16, 1.85, 0.62], [0.10, 1.35, 0.52], [0.34, 1.95, 0.44], [0.55, 0.95, 0.34], [-0.66, 0.80, 0.30]]
	for tg: Array in tongues:
		var foot := mid + along * float(tg[0]) * long * 0.55 + side * (float(tg[0]) * 0.45)
		var tip := foot + Vector3.UP * float(tg[1]) - along * 0.22 + side * 0.16 * signf(float(tg[0]))
		var w: float = tg[2]
		var k: Knife = pick.call(_bone_at(spine, foot))
		if not k:
			continue
		for way: Vector3 in [side, along]:
			k.marks.tri(foot - way * w * 0.5, foot + way * w * 0.5, tip, RED, foot + Vector3.DOWN)
			k.marks.tri(foot + way * w * 0.5, foot - way * w * 0.5, tip, RED, foot + Vector3.UP)
	for heart: Array in [[mid + Vector3.UP * 0.55, 0.26], [mid + Vector3.UP * 0.40 - along * 0.6, 0.14]]:
		var k: Knife = pick.call(_bone_at(spine, heart[0]))
		if k:
			k.marks.gem(heart[0], Vector3.UP, heart[1], BONE)


## Four legs, elbows out like a lizard's, three-toed with bone claws; the wave of
## the spine carries their step.
static func _legs(pick: Callable, spine: Array[Vector3], pose: Dictionary, flying: bool) -> void:
	var phase: float = pose.get("phase", 0.0)
	for pair: Array in [[LEG_BONES[0], 0.0, 1.05], [LEG_BONES[1], 0.5, 0.9]]:
		var i: int = pair[0]
		var k: Knife = pick.call(i)
		if not k:
			continue
		var a: Vector3 = spine[i]
		var along := (spine[i - 1] - spine[i + 1]).normalized()
		var side := along.cross(Vector3.UP).normalized()
		for s: float in [-1.0, 1.0]:
			var step := sin(TAU * (phase + float(pair[1])) + (0.0 if s > 0.0 else PI))
			var size: float = pair[2]
			var hip := a + side * s * 0.18
			var foot := hip + side * s * 1.0 * size + along * step * 0.6 * size
			foot.y = 0.02
			if flying:
				foot = hip + side * s * 0.45 * size - along * 0.8 * size + Vector3.DOWN * 0.75 * size
			var elbow := k.limb(k.dark, hip, foot, Vector2(0.66, 0.74) * size, side * s + Vector3.UP * 0.9, [0.14, 0.12, 0.095, 0.085, 0.065], INK, 6)
			k.sliver(hip + Vector3.UP * 0.10, elbow + Vector3.UP * 0.08, 0.05, Vector3.UP, BONE)
			for toe in 3:
				var way := (along * cos((toe - 1) * 0.55) + side * s * sin((toe - 1) * 0.55 + 0.3)).normalized()
				var t1 := foot + way * (0.32 + 0.07 * toe) * size
				k.dark.tube([foot, t1], [0.06, 0.04], INK, 4)
				k.pale.tube([t1, t1 + way * 0.17 * size + Vector3.DOWN * 0.05], [0.04, 0.0], BONE, 4)


## Wings off the shoulders: an arm, a forearm, a hooked thumb and four long finger
## bones lit along their tops, the skin between them the second black. Folded, the
## elbows jut above the back like horns and the skin hangs over the ribs in a
## scalloped drape; flying, it spreads into a broad wing torn once, sweeping
## back on the upstroke and forward on the down.
static func _wings(k: Knife, spine: Array[Vector3], pose: Dictionary, flying: bool) -> void:
	var beat: float = pose.get("fly", 0.0)
	var along := (spine[2] - spine[4]).normalized()
	var side := along.cross(Vector3.UP).normalized()
	for s: float in [-1.0, 1.0]:
		var root: Vector3 = spine[WING_BONE] + side * s * 0.22 + Vector3.UP * 0.18
		if flying:
			_wing_spread(k, spine, root, along, side, s, beat)
		else:
			_wing_folded(k, spine, root, along, side, s)


static func _wing_spread(k: Knife, spine: Array[Vector3], root: Vector3, along: Vector3, side: Vector3, s: float, beat: float) -> void:
	var lift := sin(TAU * beat)
	var sweep := cos(TAU * beat) * 0.22
	var elbow := root + side * s * 1.5 + Vector3.UP * (0.3 + lift * 0.6) + along * 0.25
	var wrist := elbow + side * s * 1.8 + Vector3.UP * lift * 0.9 + along * 0.15
	var tips: Array[Vector3] = []
	var fan := [0.0, 0.5, 1.02, 1.58]
	var reach := [3.5, 3.8, 3.3, 3.0]
	for f in 4:
		var a: float = float(fan[f]) + sweep
		tips.append(wrist + (side * s * cos(a) - along * sin(a)).normalized() * float(reach[f]) + Vector3.UP * lift * 0.4)
	var sag := Vector3.DOWN * 0.18
	# Between the fingers, scallops cut deep enough to point every finger; the
	# second torn deeper still.
	for f in 3:
		var t0: Vector3 = tips[f]
		var t1: Vector3 = tips[f + 1]
		var scallop := ((t0 + t1) * 0.5).lerp(wrist, 0.55 if f == 1 else 0.34) + sag
		k.dark.tri(wrist, t0, scallop, DARK, scallop + Vector3.DOWN * 3.0)
		k.dark.tri(wrist, scallop, t1, DARK, scallop + Vector3.DOWN * 3.0)
		# A vein down two of the three, so the skin is cut and not a slab.
		if f != 1:
			var vein := wrist.lerp((t0 + t1) * 0.5 + sag, 0.78)
			k.sliver(wrist.lerp(vein, 0.18) + Vector3.UP * 0.07, vein + Vector3.UP * 0.05, 0.085, Vector3.UP, BONE, (t1 - t0).normalized() * 0.18)
	# The inner skin from the last finger back to the hind legs, its edge
	# cut in toward the wrist.
	var hip: Vector3 = spine[10] + side * s * 0.14
	var flank: Vector3 = spine[6] + side * s * 0.18
	var trail := tips[3].lerp(hip, 0.5).lerp(wrist, 0.26) + sag
	_fan(k, [elbow, wrist, tips[3], trail, hip, flank, root], sag)
	k.sliver(elbow.lerp(wrist, 0.3) + sag * 0.5 + Vector3.UP * 0.06, trail.lerp(hip, 0.25) + Vector3.UP * 0.04, 0.085, Vector3.UP, BONE, (flank - wrist).normalized() * 0.25)
	_wing_bones(k, root, elbow, wrist, tips, along, side, s)


static func _wing_folded(k: Knife, spine: Array[Vector3], root: Vector3, along: Vector3, side: Vector3, s: float) -> void:
	var elbow := root + side * s * 0.35 + Vector3.UP * 1.15 - along * 0.25
	var wrist := elbow - along * 1.6 + Vector3.DOWN * 0.15 + side * s * 0.25
	var tips: Array[Vector3] = []
	for f in 4:
		tips.append(wrist - along * (2.4 - 0.3 * f) + side * s * (0.45 + 0.12 * f) + Vector3.DOWN * (0.35 + 0.12 * f))
	# The drape: its top along the arm and the first finger, its foot on the
	# flank over the ribs, scalloped, one strip hanging longer.
	var tops: Array[Vector3] = []
	var feet: Array[Vector3] = []
	var a0: Vector3 = spine[3] + side * s * 1.05
	var a1: Vector3 = spine[10] + side * s * 0.75
	for j in 7:
		var u := j / 6.0
		var top: Vector3
		if u < 0.5:
			top = elbow.lerp(wrist, u * 2.0)
		else:
			top = wrist.lerp(tips[0], (u - 0.5) * 2.0)
		tops.append(top)
		var drop := 0.30 + (0.16 if j % 2 == 1 else 0.0) - (0.18 if j == 4 else 0.0)
		var foot := a0.lerp(a1, u)
		foot.y = drop
		feet.append(foot)
	for j in 6:
		var heart := (tops[j] + feet[j + 1]) * 0.5 + side * s * -1.0 + Vector3.DOWN
		k.dark.quad(tops[j], tops[j + 1], feet[j + 1], feet[j], DARK, heart)
	_wing_bones(k, root, elbow, wrist, tips, along, side, s)


## The arm, forearm, thumb and fingers over the skin, lit along their tops; one
## finger left dark so they are not alike.
static func _wing_bones(k: Knife, root: Vector3, elbow: Vector3, wrist: Vector3, tips: Array[Vector3], along: Vector3, side: Vector3, s: float) -> void:
	k.dark.tube([root, root.lerp(elbow, 0.5) + Vector3.UP * 0.05, elbow], [0.15, 0.11, 0.13], INK, 7)
	k.dark.tube([elbow, elbow.lerp(wrist, 0.5), wrist], [0.12, 0.085, 0.10], INK, 7)
	k.pale.tube([elbow, elbow + (Vector3.UP * 0.7 - along * 0.5 + side * s * 0.2).normalized() * 0.32], [0.06, 0.0], BONE, 4)
	k.sliver(root + Vector3.UP * 0.10, elbow + Vector3.UP * 0.09, 0.10, Vector3.UP, BONE)
	k.sliver(elbow + Vector3.UP * 0.09, wrist.lerp(elbow, 0.12) + Vector3.UP * 0.08, 0.09, Vector3.UP, BONE)
	k.pale.tube([wrist, wrist + (along * 0.7 + Vector3.UP * 0.45 + side * s * 0.2).normalized() * 0.5], [0.07, 0.0], BONE, 4)
	for f in tips.size():
		var tip: Vector3 = tips[f]
		k.dark.tube([wrist, wrist.lerp(tip, 0.45) + Vector3.UP * 0.10, tip], [0.10, 0.065, 0.0], INK, 5)
		if f != 2:
			k.sliver(wrist.lerp(tip, 0.06) + Vector3.UP * 0.11, wrist.lerp(tip, 0.82) + Vector3.UP * 0.08, 0.09, Vector3.UP, BONE)


## A skin stretched over a ring of points, faced up.
static func _fan(k: Knife, ring: Array, sag: Vector3) -> void:
	var middle := Vector3.ZERO
	for p: Vector3 in ring:
		middle += p
	middle = middle / float(ring.size()) + sag
	for j in ring.size():
		k.dark.tri(ring[j], ring[(j + 1) % ring.size()], middle, DARK, middle + Vector3.DOWN * 3.0)


## The hellfire's length at scale one: whoever places it scales +Z to its reach (and
## +X twice over for Brimstone's arc).
const GOUT := 6.0
## Its drawings at twelve a second: a lick, the burst (oversized), torn, torn
## apart, the last licks.
const GOUTS := 5


## The hellfire out of the jaw along +Z, falling from the jaw's height to the
## street: a core with a bone heart, tongues peeling off it on both sides and
## curling forward, three long ones at the front with their tips up, each red in
## a black edge. `foe` (Wrath): the enemy's fire, black tongues with the enemy's ink
## up the middles of the core and the long ones, and the same bone heart.
static func gout(figures: Node, drawing: int, foe := false) -> ArrayMesh:
	var k := Knife.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 6131 + drawing * 17
	var reach: float = [0.45, 1.1, 1.0, 0.95, 0.8][drawing]
	var fat: float = [0.8, 1.15, 1.0, 0.85, 0.6][drawing]
	var length := GOUT * reach
	# How far it has torn off the jaw, and its tongues off the core.
	var gone: float = [0.0, 0.0, 0.0, 0.3, 0.62][drawing]
	var torn: float = [0.0, 0.0, 0.12, 0.35, 0.6][drawing]
	var tongues: Array = []
	if drawing < 4:
		tongues.append([0.0, gone * length, length * 0.74, 0.55 * fat, 0.0, 0.0, 1.0])
	for j: int in 3:
		var a := (j - 1) * 0.24 + dice.randf_range(-0.04, 0.04)
		var from := length * (0.3 + 0.08 * j + gone * 0.6)
		tongues.append([a, from, length * dice.randf_range(0.66, 0.74), 0.3 * fat, 0.0, dice.randf_range(-0.3, 0.3), 0.6])
	if drawing >= 1:
		var count := 8 if drawing < 4 else 4
		for j in count:
			var s := 1.0 if j % 2 == 0 else -1.0
			var at := lerpf(0.12, 0.66, (j + 0.5) / count) + dice.randf_range(-0.04, 0.04)
			if at < gone:
				continue
			var turn := s * dice.randf_range(0.5, 0.95)
			var long := length * dice.randf_range(0.2, 0.36) * (1.0 + at)
			tongues.append([turn, length * at, long, dice.randf_range(0.16, 0.26) * fat, torn * long * 0.6 * s, dice.randf_range(-0.2, 0.2), 0.45])
	# Its head rolls out as wide as it burns: fat tongues fanned off the front,
	# curling back, none alike.
	if drawing >= 1 and drawing <= 3:
		for j in 5:
			var s := 1.0 if j % 2 == 0 else -1.0
			var at := dice.randf_range(0.58, 0.74)
			var turn := s * (0.35 + 0.11 * j) + dice.randf_range(-0.06, 0.06)
			tongues.append([turn, length * at, length * dice.randf_range(0.20, 0.30), dice.randf_range(0.24, 0.34) * fat, torn * 0.4 * s, -s * dice.randf_range(0.15, 0.35), 0.35])
	for t: Array in tongues:
		_tongue(k.dark, t, 0.13, -0.07, INK)
	for t: Array in tongues:
		if not foe:
			_tongue(k.marks, t, 0.0, 0.0, RED)
		elif float(t[3]) >= 0.24 * fat:
			# Only the broad tongues carry the ink, a third of their width, lying in black.
			_tongue(k.marks, t, -float(t[3]) * 0.66, 0.02, Knife.TRIM)
	if drawing < 3:
		_tongue(k.marks, [0.0, length * 0.1, length * 0.5, 0.2 * fat, 0.0, 0.0, 1.0], 0.0, 0.05, BONE)
	elif drawing == 3:
		_tongue(k.marks, [0.0, length * 0.36, length * 0.4, 0.12 * fat, 0.0, 0.0, 0.8], 0.0, 0.05, BONE)
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])


## One tongue lying on the gout, faced up: [turn off the axis, where on the axis it
## starts, its length, its half width, how far it has torn sideways, its lick, how
## late it is fattest]. It leaves at its turn and curls part way to the front,
## pointed, its tip up.
static func _tongue(b: Knife.Block, t: Array, grow: float, lift: float, ink: Color) -> void:
	var turn: float = t[0]
	var long: float = t[2]
	var half: float = t[3] + grow
	var steps := 10
	var at := Vector3(0.0, 0.0, t[1]) + Vector3.RIGHT * float(t[4])
	var left: Array[Vector3] = []
	var right: Array[Vector3] = []
	var step := (long + grow * 1.6) / steps
	at -= Vector3(sin(turn), 0.0, cos(turn)) * grow * 0.6
	for j in steps + 1:
		var u := j / float(steps)
		var a := turn * (1.0 - 0.45 * u) + float(t[5]) * sin(PI * u)
		var ahead := Vector3(sin(a), 0.0, cos(a))
		var across := Vector3(cos(a), 0.0, -sin(a))
		var c := at
		c.y = lerpf(0.95, 0.28, clampf(at.z / GOUT, 0.0, 1.0)) + 0.55 * u * u * u + lift
		var w := half * pow(sin(PI * pow(u, float(t[6]))), 0.8)
		left.append(c - across * w)
		right.append(c + across * w)
		at += ahead * step
	for j in steps:
		var under := (left[j] + right[j + 1]) * 0.5 + Vector3.DOWN * 3.0
		b.tri(left[j], right[j], right[j + 1], ink, under)
		b.tri(left[j], right[j + 1], left[j + 1], ink, under)


# ------------------------------------------------------------------ the Egg
## The drawings of the Egg in the street (bone_wyrm.gd hatch()).
enum { EGG_WHOLE, EGG_CRACKED, EGG_HALF, EGG_TOP }
## It lies on its side along +X, in shares of its length from the blunt end.
const EGG_ALONG := [0.0, 0.05, 0.22, 0.44, 0.64, 0.80, 0.88]
const EGG_SIZES := [0.02, 0.19, 0.31, 0.34, 0.29, 0.17, 0.02]
const EGG_LIFT := 0.31
## Where it breaks: a ring of (u along the hide, angle from the top) round its waist.
const EGG_WAIST := [[3.10, -PI], [2.78, -2.5], [3.24, -1.85], [2.86, -1.2], [3.30, -0.55], [2.92, 0.05], [3.18, 0.62], [2.74, 1.25], [3.22, 1.90], [2.95, 2.55], [3.10, PI]]


## About 0.9 m long, black, lying in a nest of old bones; light runs along its
## top in slivers either side of one broad plane. Cracked, a jagged seam of fire
## goes round its waist, with splits running from it along the top. Burst, it is
## two halves, the blunt one left where it lay with the fire spilled out of it on
## the street (EGG_HALF), the other thrown (EGG_TOP), each open at the origin.
static func egg(figures: Node, drawing: int) -> ArrayMesh:
	var k := Knife.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 1366
	var pts := []
	for x: float in EGG_ALONG:
		pts.append(Vector3(x - 0.44, EGG_LIFT, 0))
	if drawing <= EGG_CRACKED:
		var whole := Knife.Hide.new(pts, EGG_SIZES, 0.0, 3, Callable(), Vector3.UP)
		k.skin(k.dark, whole, 12, INK)
		_egg_light(k, whole, 0.6, 5.5)
		_nest(k, dice)
		if drawing == EGG_CRACKED:
			for i in EGG_WAIST.size() - 1:
				var a: Array = EGG_WAIST[i]
				var b: Array = EGG_WAIST[i + 1]
				k.gouge(whole, Vector2(a[0], a[1]), Vector2(b[0], b[1]), 0.06, RED, 0.0, 0.03)
				k.gouge(whole, Vector2(a[0], a[1]), Vector2(b[0], b[1]), 0.02, BONE, 0.0, 0.045)
			for split: Array in [[3.30, -0.55, 4.75, -0.25], [2.92, 0.05, 1.55, 0.30], [3.18, 0.62, 4.30, 0.95]]:
				k.gouge(whole, Vector2(split[0], split[1]), Vector2(split[2], split[3]), 0.04, RED, 0.12, 0.03)
	else:
		var blunt := drawing == EGG_HALF
		var part: Array = pts.slice(0, 4) if blunt else pts.slice(3)
		var sizes: Array = EGG_SIZES.slice(0, 4) if blunt else EGG_SIZES.slice(3)
		var h := Knife.Hide.new(part, sizes, 0.0, 3, Callable(), Vector3.UP)
		k.skin(k.dark, h, 12, INK, false)
		_egg_light(k, h, 0.3 if blunt else 0.2, 2.8 if blunt else 2.7)
		var waist := Vector3(0.0, EGG_LIFT, 0)
		_broken_rim(k, waist, 0.34, 1.0 if blunt else -1.0, dice)
		# Its inside, dark, seen at the break.
		for side: float in [1.0, -1.0]:
			for i in 10:
				var a0 := TAU * i / 10.0
				var a1 := TAU * (i + 1) / 10.0
				k.dark.tri(waist + Vector3(-0.02 if blunt else 0.02, 0, 0), waist + Vector3(0, cos(a0), sin(a0)) * 0.32, waist + Vector3(0, cos(a1), sin(a1)) * 0.32, DARK, waist + Vector3(side, 0, 0))
		if blunt:
			_nest(k, dice)
			# The fire it held, spilled on the street out of the break: red, ragged,
			# its heart in bone.
			var pool := Vector3(0.30, 0.03, 0.04)
			var n := 13
			for i in n:
				var a0 := TAU * i / n
				var a1 := TAU * (i + 1) / n
				var r0 := 0.34 * (0.65 + 0.7 * dice.randf())
				var r1 := 0.34 * (0.65 + 0.7 * dice.randf())
				k.marks.tri(pool, pool + Vector3(cos(a0) * 1.25, 0, sin(a0)) * r0, pool + Vector3(cos(a1) * 1.25, 0, sin(a1)) * r1, RED, pool + Vector3.DOWN)
			var heart := pool + Vector3(0.06, 0.01, -0.02)
			for i in 7:
				var a0 := TAU * i / 7.0
				var a1 := TAU * (i + 1) / 7.0
				k.marks.tri(heart, heart + Vector3(cos(a0), 0, sin(a0)) * 0.11 * (0.6 + 0.8 * dice.randf()), heart + Vector3(cos(a1), 0, sin(a1)) * 0.11 * (0.6 + 0.8 * dice.randf()), BONE, heart + Vector3.DOWN)
	var bone: ShaderMaterial = figures.ink(Color.WHITE, INK, RIM * 0.45)
	bone.set_shader_parameter("flat_tones", true)
	var cuts := ShaderMaterial.new()
	cuts.shader = FLAT
	cuts.set_shader_parameter("tint", Color.WHITE)
	return k.commit([figures.ink(Color.WHITE, BONE, RIM), bone, cuts])


## Light along the top of a shell lying on its side, u from `u0` to `u1`: one
## broad plane, slivers either side of it, longest nearest it.
static func _egg_light(k: Knife, h: Knife.Hide, u0: float, u1: float) -> void:
	if u1 - u0 > 2.4:
		k.crest(h, lerpf(u0, u1, 0.78), lerpf(u0, u1, 0.30), -0.20, -0.10, 0.30)
	for cut: Array in [[0.45, 0.80, 0.040], [-0.75, 0.70, 0.034], [0.95, 0.55, 0.028], [-1.25, 0.45, 0.024], [1.45, 0.35, 0.020], [-0.05, 0.40, 0.026]]:
		var a: float = cut[0]
		var from := u1 - 0.1 - absf(a) * 0.35
		var to := lerpf(from, u0, cut[1])
		if to < from - 0.3:
			k.gouge(h, Vector2(from, a), Vector2(to, a + 0.08 * signf(a)), cut[2], BONE, 0.10 * signf(a))


## A nest of old bones round it: lying round it, across each other, as a nest
## is laid and not as legs; flat bone, knobbed at both ends, none alike.
static func _nest(k: Knife, dice: RandomNumberGenerator) -> void:
	var n := 9
	for i in n:
		var a := TAU * (i + dice.randf_range(-0.25, 0.25)) / n
		var out := Vector3(cos(a) * 1.35, 0, sin(a)) * dice.randf_range(0.40, 0.52)
		var along := Vector3(-sin(a), 0, cos(a) * 1.35).normalized().rotated(Vector3.UP, dice.randf_range(-0.45, 0.45))
		var long := dice.randf_range(0.22, 0.36)
		var from := out - along * long + Vector3(0, 0.04 + 0.02 * (i % 2), 0)
		var to := out + along * long + Vector3(0, 0.04 + 0.02 * ((i + 1) % 2), 0)
		var thick := dice.randf_range(0.040, 0.055)
		var across := along.cross(Vector3.UP).normalized()
		k.dark.tube([from, to], [thick * 1.6, thick * 1.6], INK, 5)
		k.marks.tube([from + Vector3.UP * 0.05, from.lerp(to, 0.5) + Vector3.UP * 0.06, to + Vector3.UP * 0.05], [thick, thick * 0.75, thick], BONE, 4)
		for end: Vector3 in [from, to]:
			k.marks.tube([end - across * thick * 1.7 + Vector3.UP * 0.05, end + across * thick * 1.7 + Vector3.UP * 0.05], [thick * 1.15, thick * 1.15], BONE, 4)


## A broken edge round a shell's waist at `at`, across X: teeth of shell, none
## as tall as the next, pointing `way` along X, the break in bone along them.
static func _broken_rim(k: Knife, at: Vector3, r: float, way: float, dice: RandomNumberGenerator) -> void:
	var n := 11
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var p0 := at + Vector3(0, cos(a0), sin(a0)) * r
		var p1 := at + Vector3(0, cos(a1), sin(a1)) * r
		var mid := (Vector3(0, cos(a0), sin(a0)) + Vector3(0, cos(a1), sin(a1))).normalized()
		var tip := at + mid * r * 0.97 + Vector3(dice.randf_range(0.03, 0.15) * way, 0, 0)
		for side: float in [1.0, -1.0]:
			k.dark.tri(p0, p1, tip, INK, at + mid * r * (1.0 - side * 0.5))
		k.marks.tube([p0 + mid * 0.012, tip + mid * 0.012], [0.014, 0.004], BONE, 3)
		k.marks.tube([tip + mid * 0.012, p1 + mid * 0.012], [0.004, 0.014], BONE, 3)
