extends RefCounted
## The Murder: crows serving the Colony. They wheel overhead, dive on people,
## peck eyes so the blinded stumble and drop weapons, carry the plague from roof
## to roof, and strip Corpses into Blight. Drawn through street_figures.gd's
## batched MultiMeshes, never one node per bird: the Murder's own crow (one red
## speck of the Starstone on its crown, bird_meshes.gd), a feather that falls
## from dives and circles the heads of the blinded.

const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Pox := preload("res://scripts/modes/endless/pox.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Shrouds := preload("res://scripts/modes/endless/shroud_meshes.gd")
const SHADOW_SHADER := preload("res://shaders/vfx_crow_shadow.gdshader")
const ColonyLine := preload("res://scripts/style/colony_line.gd")

const POOL_SLOTS := 48           # shared with the Great Crow's flock
const FEATHER_SLOTS := 96
const FEATHERS_MOST := 56
const BLIND_SHOWN := 24
const ROOF_SPAN := 32.0
const ROOF_CAP := 24
const CORPSE_SPAN := 24.0
const CORPSE_CAP := 12

## Height presentation in the top-down orthographic camera: high crows draw near
## the camera (large, over roofs, shifted slightly north). A crow that stoops first
## climbs to the top of the sky (HIGH_SCALE), larger than the flock it leaves, then
## shrinks through the whole dive to true ground size as it meets its ground shadow.
## The more crows wheel overhead, the lower and smaller they wheel, so a big flock
## does not cover the street and the one that stoops stands out of it.
const HIGH_SCALE := 2.2          # drawn size multiplier at the top of a stoop
const CIRCLE_FEW := 1.85         # drawn size of the wheeling flock when it is small
const CIRCLE_MANY := 1.4         # and when it is the most there can be
const PULL := 0.18               # share of a stoop spent climbing before it drops
const CIRCLE_SHADOWS := 6        # wheeling crows that cast a shadow; the rest cast none
## The Colony's line round them, in page pixels: red, and the bone hair outside it.
const LINE_RED := 2.8
const LINE_BONE := 1.2
const DIVE_DUR := 0.52           # nominal stoop duration (s), clamped to 0.45..0.60 s
const DIVE_DUR_MIN := DIVE_DUR - 0.07
const DIVE_DUR_MAX := DIVE_DUR + 0.08
const PARALLAX_MAX := 0.60       # metres toward top of screen (-Z) at full height
const HIGH_LIFT := 16.0          # metres toward camera when high (clears all roofs)
const STRIKE_LIFT := 1.25        # metres toward camera at standing-target strike
const GROUND_LIFT := 0.22        # metres toward camera on a corpse
const GROUND_Y := 0.06           # ground shadow plane height
const SHADOW_HIGH_SCALE := 0.40  # shadow size at full height (small and faint)
const SHADOW_LOW_SCALE := 0.95   # shadow size at strike (dark and sharp)
const SHADOW_PAPER := 1.1        # metres of clear paper kept round the Lead Rat
const DEFAULT_CAM_BACK := Vector3(0.0, 0.9063078, 0.4226183) # 65 deg pitch fallback

const CROW_KEYS: PackedStringArray = [
	"murder0", "murder1", "murder2", "murder3", "murder4",
	"murder5", "murder6", "murder7", "murder8", "murder9",
]
const SHADOW_KEYS: PackedStringArray = [
	"murder_shadow0", "murder_shadow1", "murder_shadow2",
]
## Hatch density per shadow tier: [spacing, ink_width] (high/faint -> mid -> low/dark).
const SHADOW_TIERS := [
	[10.5, 1.0],
	[6.2, 1.6],
	[3.8, 2.3],
]

enum { CIRCLE, DIVE, RECOVER, ROOF_FLY, ROOF_PERCH, FEAST_DIVE, FEAST_PECK }

## The beat seen from over the roofs: the wings stay open (glide, level, down,
## level), never the raised or folded drawings that read as a cross from above.
const FLAP := [8, 5, 6, 5]
const FLAP_RISE := [0.0, 0.04, 0.16, 0.04]


class Bird extends RefCounted:
	var state := CIRCLE
	var pos := Vector3.ZERO
	var vel := Vector3.ZERO
	var start := Vector3.ZERO
	var goal := Vector3.ZERO
	var target: Node3D
	var roof_house: Node3D
	var roof_ground := Vector3.ZERO
	var corpse: Node3D
	var t := 0.0
	var dur := 0.45
	var wait := 0.0
	var cd := 0.0
	var ready_at := 0.0
	var orbit_a := 0.0
	var orbit_r := 6.5
	var orbit_h := 5.5
	var orbit_w := 1.4
	var yaw := 0.0
	var bank := 0.0
	var size := 1.25
	var alt := 1.0               # normalized height: 0.0 ground/strike .. 1.0 high circle
	var start_alt := 1.0         # altitude at start of current state
	var anchor := Vector3.ZERO   # ground or roof anchor under the bird
	var start_anchor := Vector3.ZERO
	var order := 0
	var hops := 0
	var carrying_plague := false
	var approach := Vector3.ZERO
	var follow_through := Vector3.ZERO


var arms: Node
var scene: Node
var lead: Node3D
var effects: Node
var birds: Array[Bird] = []
var clock := 0.0
var dives := 0
var blinds := 0
var roof_jumps := 0
var corpses_eaten := 0
var blight_gained := 0.0

var _pools_ready := false
var _next_order := 0
var _roofs: Array[Dictionary] = []
var _roofs_left := 0.0
var _corpses: Array[Node3D] = []
var _corpses_left := 0.0
var _claimed := {}               # corpse instance_id -> clock expiry
var _blinded: Array[Node3D] = [] # recent blinded targets for Star's Eyes follow-ups
var _dive_left := 0.0
var _cursor := 0
var _recent := {}
var _pass_left := -1.0
var _pass_from := Vector3.ZERO
var _pass_dir := Vector3.ZERO
var _pass_length := 0.0
var _pass_hits := {}
var _roof_left := 0.0
var _feast_left := 0.0
var _vfx_left := 0.0
var _puff_left := 0.0
var _circle_scale := CIRCLE_FEW
var _circle_shadows := 0


func _init(owner_arms: Node) -> void:
	arms = owner_arms
	scene = owner_arms.scene
	lead = owner_arms.lead
	effects = owner_arms.effects


func active() -> bool:
	return arms.form == "great_crow" or effects.amount("crow_call") > 0.0


## The Murder's drawings are cut on a worker thread the first time a crow is
## wanted and inked on the next frames; until then nothing is drawn.
var _cut_task := -1
var _cut: Array = []


func ensure_pools() -> bool:
	if _pools_ready:
		return true
	if arms.figures == null:
		return false
	if _cut_task < 0:
		_cut.resize(11)
		_cut_task = WorkerThreadPool.add_group_task(_cut_one, 11, 2, false, "Murder")
		return false
	if not Run.group_done(_cut_task):
		return false
	WorkerThreadPool.wait_for_group_task_completion(_cut_task)
	# No bone rim of their own: the Colony's line is their rim.
	var line := ColonyLine.chain(LINE_RED, LINE_BONE)
	for pose in 10:
		var crow := Birds.mesh(arms.figures, _cut[pose], 0.0, false)
		ColonyLine.hang(crow, line)
		arms.figures.add_pool(CROW_KEYS[pose], crow, POOL_SLOTS)
	for tier in SHADOW_KEYS.size():
		var spec: Array = SHADOW_TIERS[tier]
		var shade := ShaderMaterial.new()
		shade.shader = SHADOW_SHADER
		shade.render_priority = Layers.VEIL
		shade.set_shader_parameter("paper", SHADOW_PAPER)
		shade.set_shader_parameter("spacing", float(spec[0]))
		shade.set_shader_parameter("ink_width", float(spec[1]))
		var smesh := ArrayMesh.new()
		_cut[Birds.GLIDE][0].commit(smesh, shade)
		arms.figures.add_pool(SHADOW_KEYS[tier], smesh, POOL_SLOTS)
	var feather := ArrayMesh.new()
	_cut[10][0].commit(feather, arms.figures.ink(Color.WHITE, Shrouds.BONE, 0.035))
	_cut[10][1].commit(feather, arms.figures.ink(Color.WHITE, Shrouds.BONE, 0.0))
	arms.figures.add_pool("crow_feather", feather, FEATHER_SLOTS)
	_cut.clear()
	_pools_ready = true
	return true


func _cut_one(i: int) -> void:
	var blocks: Array = Birds.small(i, true, true) if i < 10 else _feather_blocks()
	for b: RefCounted in blocks:
		b.prepare()
	_cut[i] = blocks


## One crow's feather, a metre long at size one, lying flat with its quill at -Z:
## one black vane, one bitten, the shaft cut in bone, blood on the quill.
static func _feather_blocks() -> Array:
	var b := Shrouds.Block.new()
	var trim := Shrouds.Block.new()
	var under := Vector3(0, -1, 0)
	var h := Vector3(0, 0.012, 0)
	# The broad vane on the left, the bitten one on the right.
	var left := [Vector3(-0.02, 0, -0.34), Vector3(-0.13, 0, -0.20), Vector3(-0.17, 0, 0.06), Vector3(-0.14, 0, 0.30), Vector3(-0.06, 0, 0.46), Vector3(0.0, 0, 0.52)]
	var right := [Vector3(0.0, 0, 0.52), Vector3(0.05, 0, 0.36), Vector3(0.09, 0, 0.16), Vector3(0.03, 0, 0.08), Vector3(0.10, 0, -0.04), Vector3(0.08, 0, -0.22), Vector3(0.02, 0, -0.34)]
	var ring: Array = left + right.slice(1)
	var middle := Vector3(-0.03, 0, 0.06)
	for k in ring.size():
		var a: Vector3 = ring[k]
		var c: Vector3 = ring[(k + 1) % ring.size()]
		b.tri(middle + h, a + h, c + h, Shrouds.INK, middle + under)
		b.tri(middle - h, a - h, c - h, Shrouds.FUR, middle - under)
		b.quad(a + h, c + h, c - h, a - h, Shrouds.INK, middle)
	# The shaft, a sliver of bone; the bare quill, its end in blood.
	var up := Vector3(0, 0.03, 0)
	trim.quad(Vector3(-0.022, 0, -0.30) + up, Vector3(0.016, 0, -0.30) + up, Vector3(0.004, 0, 0.40) + up, Vector3(-0.006, 0, 0.40) + up, Shrouds.BONE, under)
	trim.quad(Vector3(-0.026, 0, -0.50) + up, Vector3(0.02, 0, -0.50) + up, Vector3(0.016, 0, -0.30) + up, Vector3(-0.022, 0, -0.30) + up, Shrouds.BONE, under)
	trim.tri(Vector3(-0.03, 0, -0.50) + up * 1.2, Vector3(0.024, 0, -0.50) + up * 1.2, Vector3(-0.004, 0, -0.60) + up * 1.2, Shrouds.RED, under)
	return [b, trim]


## What the camera sees from top to bottom, in metres. The Murder is drawn at a
## size the view can read: small at the 13 m view, larger as the Colony grows.
func view() -> float:
	var cam := arms.get_viewport().get_camera_3d() if arms.is_inside_tree() else null
	if cam != null and cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		return cam.size
	return 34.0


func view_scale() -> float:
	return clampf(view() / 34.0, 0.72, 1.55)


func cam_back() -> Vector3:
	var cam := arms.get_viewport().get_camera_3d() if arms.is_inside_tree() else null
	if cam != null:
		return cam.global_transform.basis.z.normalized()
	return DEFAULT_CAM_BACK


static func height_scale(alt: float) -> float:
	return lerpf(1.0, HIGH_SCALE, clampf(alt, 0.0, 1.0))


## How large the wheeling flock is drawn when it is `n` crows.
static func circle_scale(n: int) -> float:
	return lerpf(CIRCLE_FEW, CIRCLE_MANY, clampf((n - 6) / 22.0, 0.0, 1.0))


## A stoop `t` of the way through, begun at `from`: up to the top of the sky, then
## down the whole way to the ground.
static func stoop_scale(t: float, from: float) -> float:
	if t < PULL:
		return lerpf(from, HIGH_SCALE, smoothstep(0.0, 1.0, t / PULL))
	var u := (t - PULL) / (1.0 - PULL)
	return lerpf(HIGH_SCALE, 1.0, u * u * (3.0 - 2.0 * u))


## The size a crow is drawn at against its size on the ground.
func drawn_scale(b: Bird) -> float:
	if b.state == DIVE or b.state == FEAST_DIVE:
		return stoop_scale(b.t, lerpf(1.0, _circle_scale, clampf(b.start_alt, 0.0, 1.0)))
	return lerpf(1.0, _circle_scale, clampf(b.alt, 0.0, 1.0))


static func height_parallax(alt: float) -> float:
	return PARALLAX_MAX * clampf(alt, 0.0, 1.0)


static func height_lift(alt: float, base_lift: float) -> float:
	return lerpf(base_lift, HIGH_LIFT, smoothstep(0.0, 0.55, clampf(alt, 0.0, 1.0)))


static func shadow_scale(alt: float) -> float:
	return lerpf(SHADOW_LOW_SCALE, SHADOW_HIGH_SCALE, clampf(alt, 0.0, 1.0))


static func shadow_tier(alt: float) -> int:
	if alt >= 0.78:
		return 0
	if alt >= 0.32:
		return 1
	return 2


func draw_crow(pose: int, pos: Vector3, yaw: float, size: float, tilt := Vector3.ZERO, grounded := false) -> void:
	if not ensure_pools():
		return
	var lean := -0.38 if grounded else (-0.38 * clampf(1.4 - pos.y * 0.6, 0.0, 1.0))
	var turn := Basis(Vector3.RIGHT, lean) * Basis(Vector3.UP, yaw) * Basis.from_euler(tilt)
	arms.figures.place(CROW_KEYS[clampi(pose, 0, 9)], Transform3D(turn.scaled(Vector3.ONE * size), pos))


func draw_crow_shadow(at: Vector3, yaw: float, size: float, alt: float) -> void:
	if not ensure_pools():
		return
	var s := size * shadow_scale(alt)
	var flat := Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(s, 0.02, s))
	arms.figures.place(SHADOW_KEYS[shadow_tier(alt)], Transform3D(flat, Vector3(at.x, GROUND_Y, at.z)))


func draw_crow_xf(pose: int, xf: Transform3D) -> void:
	if not ensure_pools():
		return
	arms.figures.place(CROW_KEYS[clampi(pose, 0, 9)], xf)


# ------------------------------------------------------------------ feathers
var _feathers: Array[Dictionary] = []


## Feathers knocked out by a dive: they flutter down and lie a moment, then are gone.
func throw_feathers(at: Vector3, count: int, size: float, push := Vector3.ZERO) -> void:
	if arms.figures == null:
		return
	for i in count:
		if _feathers.size() >= FEATHERS_MOST:
			_feathers.pop_front()
		_feathers.append({"p": at + Vector3(randf_range(-0.6, 0.6), randf_range(-0.2, 0.4), randf_range(-0.6, 0.6)) * size,
			"v": push * randf_range(0.25, 0.6) + Vector3(randf_range(-1.6, 1.6), randf_range(0.4, 1.8), randf_range(-1.6, 1.6)),
			"turn": randf() * TAU, "roll": randf_range(-0.7, 0.7), "age": 0.0, "life": randf_range(1.5, 2.3), "size": size * randf_range(0.7, 1.15)})


func _step_feathers(delta: float) -> void:
	for i in range(_feathers.size() - 1, -1, -1):
		var f: Dictionary = _feathers[i]
		f.age += delta
		if f.age >= f.life:
			_feathers.remove_at(i)
			continue
		var p: Vector3 = f.p
		var v: Vector3 = f.v
		if p.y > 0.06:
			# Falls like a leaf: slowed hard, swung from side to side.
			v.y = maxf(v.y - 9.0 * delta, -2.4)
			v.x = lerpf(v.x, sin(f.age * 6.0 + f.turn) * 1.1, minf(1.0, delta * 2.0))
			v.z = lerpf(v.z, cos(f.age * 5.0 + f.turn) * 0.8, minf(1.0, delta * 2.0))
			p += v * delta
			p.y = maxf(p.y, 0.05)
		else:
			v = Vector3.ZERO
		f.p = p
		f.v = v


func _draw_feathers() -> void:
	for f: Dictionary in _feathers:
		var p: Vector3 = f.p
		var landed := p.y <= 0.06
		# Turns over at twelve drawings a second while it falls; lies still once down.
		var step := 0.0 if landed else floorf(float(f.age) * 12.0) * 0.9
		var turn := Basis(Vector3.UP, float(f.turn) + step * 0.35) * Basis(Vector3.BACK, float(f.roll) * (0.0 if landed else cos(step)))
		arms.figures.place("crow_feather", Transform3D(turn.scaled(Vector3.ONE * float(f.size)), p))


## Two feathers wheel over the head of whoever the crows have blinded, a red
## drop at their quills, for as long as they are blind.
func _draw_blind(drawing: int) -> void:
	var shown := 0
	for who in _blinded:
		if shown >= BLIND_SHOWN:
			return
		if not is_instance_valid(who):
			continue
		var head := who.global_position + Vector3.UP * 2.15
		for k in 2:
			var a := float(drawing % 18) / 18.0 * TAU * (1.0 if k == 0 else -1.0) + PI * k + float(who.get_instance_id() % 7)
			var at := head + Vector3(cos(a) * 0.34, 0.10 * k, sin(a) * 0.34)
			var turn := Basis(Vector3.RIGHT, -0.62) * Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.BACK, 0.35)
			arms.figures.place("crow_feather", Transform3D(turn.scaled(Vector3.ONE * 0.48), at))
		shown += 1


func _wanted_count() -> int:
	var rank := clampi(int(effects.amount("crow_call")), 0, 3)
	if rank > 0 and scene.crow_branch == "sky":
		return 8
	return [0, 1, 2, 4][rank]


func _spawn_bird() -> Bird:
	var b := Bird.new()
	b.order = _next_order
	_next_order += 1
	b.orbit_a = randf() * TAU
	b.orbit_r = randf_range(4.8, 11.2)
	b.orbit_h = randf_range(4.6, 7.6)
	b.orbit_w = randf_range(1.05, 1.75) * (1.0 if b.order % 2 == 0 else -1.0)
	b.size = randf_range(0.60, 0.80)
	b.pos = lead.position + Vector3(cos(b.orbit_a) * b.orbit_r, b.orbit_h, sin(b.orbit_a) * b.orbit_r)
	b.alt = 1.0
	b.start_alt = 1.0
	b.anchor = Vector3(b.pos.x, GROUND_Y, b.pos.z)
	b.start_anchor = b.anchor
	b.yaw = b.orbit_a + (PI * 0.5 if b.orbit_w > 0.0 else -PI * 0.5)
	b.cd = randf_range(0.1, 0.7)
	return b


func _sync_flock() -> void:
	var want := _wanted_count()
	while birds.size() < want:
		birds.append(_spawn_bird())
	if birds.size() > want:
		birds.resize(want)


func tick(delta: float) -> void:
	if effects.amount("crow_call") <= 0.0:
		# A trade can put both the wingman and its flight upgrade to sleep
		# while the transformed Crow itself stays on the page.
		if _pass_left >= 0.0:
			_pass_left = -1.0
			_pass_hits.clear()
		if not birds.is_empty():
			birds.clear()
			_recent.clear()
			_dive_left = 0.0
		if arms.form != "great_crow":
			return
	clock += delta
	_vfx_left = maxf(0.0, _vfx_left - delta)
	_puff_left = maxf(0.0, _puff_left - delta)
	_sync_flock()

	var wings_s: float = effects.amount("crow_wings")
	var feast_s: float = effects.amount("crow_feast")
	var is_titan: bool = arms.form == "great_crow"

	if wings_s > 0.0 or is_titan:
		_roofs_left -= delta
		if _roofs_left <= 0.0:
			_roofs_left = 0.45
			_refresh_roofs()

	if feast_s > 0.0 or is_titan:
		_corpses_left -= delta
		if _corpses_left <= 0.0:
			_corpses_left = 0.25
			_refresh_corpses()

	_prune_blinded()
	_assign_tasks(delta)

	var can_draw: bool = arms.figures != null and ensure_pools()
	var drawing := floori(clock * 12.0)
	_second_pass(delta, drawing, can_draw)
	var grow := view_scale() if can_draw else 1.0
	var back := cam_back() if can_draw else DEFAULT_CAM_BACK
	_circle_scale = circle_scale(birds.size())
	_circle_shadows = 0
	for b in birds:
		_step_bird(b, delta)
		if can_draw:
			_draw_bird(b, drawing, grow, back)
	if can_draw:
		_step_feathers(delta)
		_draw_feathers()
		_draw_blind(drawing)


func _prune_blinded() -> void:
	for i in range(_blinded.size() - 1, -1, -1):
		var who: Node3D = _blinded[i]
		if not is_instance_valid(who):
			_blinded.remove_at(i)
			continue
		var inf := who.get_node_or_null("Infection") as InfectionComponent
		var bl: Variant = who.get("blind_left")
		if inf == null or inf.is_dead() or bl == null or float(bl) <= 0.0:
			_blinded.remove_at(i)


func _target() -> Node3D:
	var centre := lead.position
	var focus: bool = lead.surging and lead.surge_point.is_finite()
	if focus:
		centre = lead.surge_point
	var span := 22.0 if arms.form == "great_crow" else 16.5
	var best: Node3D
	var score := INF
	for p in arms.around(centre, span):
		if arms.tests >= arms.TEST_BUDGET:
			break
		arms.tests += 1
		if not is_instance_valid(p) or (p is Person and p.state == Person.AWAY):
			continue
		var distance := centre.distance_squared_to(p.global_position)
		if distance > span * span or p.get_node("Infection").is_dead():
			continue
		if not focus and _recent.has(p.get_instance_id()):
			distance += span * span + 1.0
		if distance < score:
			score = distance
			best = p
	return best


func _assign_tasks(delta: float) -> void:
	if birds.is_empty():
		return
	_dive_left -= delta
	if _dive_left <= 0.0:
		for key in _recent.keys():
			if _recent[key] <= clock:
				_recent.erase(key)
		for j in birds.size():
			var index := (_cursor + j) % birds.size()
			var b := birds[index]
			if b.state in [DIVE, RECOVER] or b.ready_at > clock + 0.001:
				continue
			var target := _target()
			if target == null:
				_dive_left = 0.12
				break
			_start_dive(b, target)
			b.ready_at = clock + 2.0
			_recent[target.get_instance_id()] = clock + 1.99
			_cursor = (index + 1) % birds.size()
			_dive_left = 2.0 / birds.size() + maxf(-delta, _dive_left)
			break

	var wings_s: float = effects.amount("crow_wings")
	var feast_s: float = effects.amount("crow_feast")
	var is_titan: bool = arms.form == "great_crow"
	var haste: float = arms.haste()

	# 1) Eat the dead -> Blight
	_feast_left -= delta
	if (feast_s > 0.0 or is_titan) and _feast_left <= 0.0 and not _corpses.is_empty():
		var sent_feast := 0
		var budget := 2 if (feast_s >= 2.0 or is_titan) else 1
		for b in birds:
			if sent_feast >= budget:
				break
			if b.state != CIRCLE or b.cd > 0.0:
				continue
			var body := _take_corpse()
			if body == null:
				break
			_start_feast(b, body)
			sent_feast += 1
		_feast_left = maxf(0.16, (0.68 - 0.14 * feast_s) * haste)

	# 2) Roof-to-roof plague
	_roof_left -= delta
	if (wings_s > 0.0 or is_titan) and _roof_left <= 0.0 and not _roofs.is_empty():
		var sent_roof := 0
		var budget := 2 if (wings_s >= 2.0 or is_titan) else 1
		for b in birds:
			if sent_roof >= budget:
				break
			if b.state != CIRCLE or b.cd > 0.0:
				continue
			var lot := _pick_roof(b.pos, null)
			if lot.is_empty():
				break
			_start_roof_fly(b, lot, 1 + int(wings_s) + (1 if is_titan else 0))
			sent_roof += 1
		_roof_left = maxf(0.28, (1.35 - 0.22 * wings_s) * haste)


# The wingman cuts across the stoop. Sky Swarm then sweeps the same lane once.
func finish_pass(origin: Vector3, direction: Vector3, length: float) -> void:
	if effects.amount("crow_call") <= 0.0:
		return
	var end := origin + direction * length
	if scene.crow_branch == "burst":
		arms._sweep(end, 4.2, 96.0 * arms.scale_damage(), "crow", 0, 10.0)
		if arms.figures:
			InkEffects.play(arms.get_tree(), &"endless_wave", end, direction, 2.4)
			throw_feathers(end + Vector3.UP, 9, view_scale(), direction * 7.0)
	_pass_dir = direction
	_pass_length = length
	_pass_from = origin
	_pass_left = 0.0
	_pass_hits.clear()


func _second_pass(delta: float, drawing: int, draw: bool) -> void:
	if _pass_left < 0.0:
		return
	_pass_left += delta
	var sky: bool = scene.crow_branch == "sky"
	var rear := _pass_left > 0.25
	if rear and (not sky or _pass_left > 0.82):
		_pass_left = -1.0
		return
	if rear and _pass_left - delta <= 0.25:
		_pass_hits.clear()
	var side := Vector3(-_pass_dir.z, 0, _pass_dir.x)
	var axis := _pass_dir if rear else side
	var pos := _pass_from + _pass_dir * _pass_length * (clampf((_pass_left - 0.25) / 0.57, 0, 1) if rear else 0.76)
	if not rear:
		pos += axis * (_pass_left * 48.0 - 6.0)
	var radius := 3.8 if rear else 2.1
	for p in arms.around(pos, radius):
		if arms.tests >= arms.TEST_BUDGET:
			break
		arms.tests += 1
		if is_instance_valid(p) and not _pass_hits.has(p.get_instance_id()) and pos.distance_squared_to(p.global_position) <= radius * radius:
			_pass_hits[p.get_instance_id()] = true
			arms._hit(p, _power(), "crow", 0)
	if draw:
		for i in (8 if rear else 1):
			var offset := i - 3.5 if rear else 0.0
			var point := pos + side * offset - axis * absf(offset) * 0.45
			draw_crow(Birds.GLIDE, point + Vector3.UP * 1.3, atan2(axis.x, axis.z), view_scale(), Vector3(0.25, 0, sin(drawing + i) * 0.18))


func _start_dive(b: Bird, target: Node3D) -> void:
	# A scheduled stoop interrupts a longer perch or feast.
	if b.state == FEAST_DIVE or b.state == FEAST_PECK:
		if is_instance_valid(b.corpse):
			_claimed.erase(b.corpse.get_instance_id())
		b.corpse = null
	b.roof_house = null
	b.state = DIVE
	b.approach = Vector3(b.vel.x, 0, b.vel.z).limit_length(11.0) * 0.22
	b.target = target
	b.start = b.pos
	b.goal = target.global_position + Vector3.UP * 1.15
	b.start_alt = b.alt
	b.start_anchor = b.anchor
	b.t = 0.0
	b.dur = clampf(b.start.distance_to(b.goal) / 24.0, DIVE_DUR_MIN, DIVE_DUR_MAX)


func _start_roof_fly(b: Bird, lot: Dictionary, hops_left: int) -> void:
	b.state = ROOF_FLY
	b.roof_house = lot.house
	b.roof_ground = lot.ground
	b.start = b.pos
	b.goal = lot.roof
	b.start_alt = b.alt
	b.start_anchor = b.anchor
	b.hops = hops_left
	b.t = 0.0
	b.dur = clampf(b.start.distance_to(b.goal) / 19.0, 0.32, 0.85)


func _start_feast(b: Bird, body: Node3D) -> void:
	b.state = FEAST_DIVE
	b.corpse = body
	b.start = b.pos
	b.goal = body.global_position + Vector3.UP * 0.25
	b.start_alt = b.alt
	b.start_anchor = b.anchor
	b.t = 0.0
	b.dur = clampf(b.start.distance_to(b.goal) / 20.0, DIVE_DUR_MIN, DIVE_DUR_MAX)
	_claimed[body.get_instance_id()] = clock + 2.5


func _step_bird(b: Bird, delta: float) -> void:
	b.cd = maxf(0.0, b.cd - delta)
	var prev := b.pos
	match b.state:
		CIRCLE:
			b.orbit_a = fmod(b.orbit_a + b.orbit_w * delta, TAU)
			var want := lead.position + Vector3(cos(b.orbit_a) * b.orbit_r, b.orbit_h + sin(clock * 1.7 + b.order) * 0.55, sin(b.orbit_a) * b.orbit_r)
			var pull := want - b.pos
			var step_len := minf(pull.length(), 18.0 * delta)
			if pull.length_squared() > 0.001:
				b.pos += pull.normalized() * step_len
			b.alt = lerpf(b.alt, 1.0, minf(1.0, delta * 8.0))
			b.anchor = Vector3(b.pos.x, GROUND_Y, b.pos.z)
			b.bank = clampf(b.orbit_w * 0.35, -0.75, 0.75)

		DIVE:
			if is_instance_valid(b.target) and not (b.target is Person and b.target.state == Person.AWAY):
				var t_inf := b.target.get_node_or_null("Infection") as InfectionComponent
				if t_inf != null and not t_inf.is_dead():
					b.goal = b.target.global_position + Vector3.UP * 1.15
			b.t = minf(1.0, b.t + delta / maxf(0.08, b.dur))
			# Carry the tangent of the orbit into the stoop. The bird gathers,
			# folds, accelerates and reaches the target at full horizontal speed.
			var u := b.t
			var drop := u * u
			var ahead := (b.goal - b.start).normalized()
			b.pos = b.start.lerp(b.goal, u * (0.25 + 0.75 * u)) + b.approach * (u * (1.0 - u) * 3.0)
			b.pos.y = lerpf(b.start.y, b.goal.y, drop) + 0.65 * sin(PI * u)
			b.alt = lerpf(b.start_alt, 0.0, drop)
			b.anchor = Vector3(b.pos.x, GROUND_Y, b.pos.z)
			b.bank = clampf(b.approach.cross(ahead).y * 0.55, -0.75, 0.75) * (1.0 - u)
			b.follow_through = Vector3(ahead.x, 0, ahead.z).normalized() * 4.5
			if b.t >= 1.0:
				_on_dive_hit(b)

		RECOVER:
			b.t = minf(1.0, b.t + delta / maxf(0.12, b.dur))
			var u := smoothstep(0.04, 1.0, b.t)
			var orbit_pt := lead.position + Vector3(cos(b.orbit_a) * b.orbit_r, b.orbit_h, sin(b.orbit_a) * b.orbit_r)
			b.pos = b.start.lerp(orbit_pt, u) + b.follow_through * (b.t * (1.0 - b.t) * 3.0)
			b.alt = lerpf(b.start_alt, 1.0, u)
			b.anchor = Vector3(b.pos.x, lerpf(b.start_anchor.y, GROUND_Y, u), b.pos.z)
			b.bank = 0.25 if b.orbit_w > 0.0 else -0.25
			if b.t >= 1.0:
				b.state = CIRCLE
				b.follow_through = Vector3.ZERO
				b.alt = 1.0
				b.cd = randf_range(0.18, 0.55)

		ROOF_FLY:
			b.t = minf(1.0, b.t + delta / maxf(0.12, b.dur))
			b.pos = b.start.lerp(b.goal, b.t)
			b.pos.y += sin(PI * b.t) * 2.2
			b.anchor = b.start_anchor.lerp(b.goal, b.t)
			b.alt = clampf(lerpf(b.start_alt, 0.0, b.t * b.t) + sin(PI * b.t) * (0.35 if b.start_alt < 0.5 else 0.15), 0.0, 1.0)
			b.bank = 0.2
			if b.t >= 1.0:
				_on_roof_land(b)

		ROOF_PERCH:
			b.wait -= delta
			b.vel = Vector3.ZERO
			b.alt = 0.0
			b.anchor = b.goal
			b.bank = 0.0
			if b.wait <= 0.0:
				b.hops -= 1
				if b.hops > 0 and not _roofs.is_empty():
					var left: Node3D = b.roof_house if is_instance_valid(b.roof_house) else null
					var next_lot := _pick_roof(b.pos, left)
					if not next_lot.is_empty():
						_start_roof_fly(b, next_lot, b.hops)
						return
				b.state = RECOVER
				b.start = b.pos
				b.start_alt = b.alt
				b.start_anchor = b.anchor
				b.t = 0.0
				b.dur = 0.55
				b.roof_house = null

		FEAST_DIVE:
			if not _corpse_alive(b.corpse):
				b.corpse = null
				b.state = RECOVER
				b.start = b.pos
				b.start_alt = b.alt
				b.start_anchor = b.anchor
				b.t = 0.0
				b.dur = 0.45
				return
			b.goal = b.corpse.global_position + Vector3.UP * 0.22
			b.t = minf(1.0, b.t + delta / maxf(0.1, b.dur))
			var u_drop := b.t * b.t
			var u_xz := b.t * (1.7 - 0.7 * b.t)
			b.pos.x = lerpf(b.start.x, b.goal.x, u_xz)
			b.pos.z = lerpf(b.start.z, b.goal.z, u_xz)
			b.pos.y = lerpf(b.start.y, b.goal.y, u_drop)
			b.alt = lerpf(b.start_alt, 0.0, u_drop)
			b.anchor = Vector3(b.pos.x, GROUND_Y, b.pos.z)
			b.bank = 0.0
			if b.t >= 1.0:
				b.state = FEAST_PECK
				b.alt = 0.0
				var feast_s: float = effects.amount("crow_feast")
				b.wait = maxf(0.24, 0.72 - 0.16 * feast_s)

		FEAST_PECK:
			if not _corpse_alive(b.corpse):
				b.corpse = null
				b.state = RECOVER
				b.start = b.pos
				b.start_alt = 0.0
				b.start_anchor = b.anchor
				b.t = 0.0
				b.dur = 0.45
				return
			b.wait -= delta
			b.vel = Vector3.ZERO
			b.alt = 0.0
			b.anchor = Vector3(b.pos.x, GROUND_Y, b.pos.z)
			b.bank = 0.0
			if b.wait <= 0.0:
				_consume_corpse(b.corpse)
				b.corpse = null
				b.state = RECOVER
				b.start = b.pos
				b.start_alt = 0.0
				b.start_anchor = b.anchor
				b.t = 0.0
				b.dur = 0.48

	if delta > 0.0001 and b.state != ROOF_PERCH and b.state != FEAST_PECK:
		b.vel = (b.pos - prev) / delta
		if Vector2(b.vel.x, b.vel.z).length_squared() > 0.04:
			b.yaw = atan2(b.vel.x, b.vel.z)


func _power() -> float:
	# Strip the global weapon ramp so adding a bird never upgrades every hit.
	return 34.0 * arms.scale_damage() / lerpf(0.4, 1.0, scene.ripeness())


func _on_dive_hit(b: Bird) -> void:
	dives += 1
	var peck: float = effects.amount("crow_peck")
	var stars: bool = effects.amount("crow_peck_evolved") > 0.0
	var impact := Vector3(b.goal.x, 0.0, b.goal.z)
	var target: Node3D = b.target if is_instance_valid(b.target) else null
	var power := _power()
	scene.pairs.dive(impact, b.follow_through.normalized())
	if target != null and not (target is Person and target.state == Person.AWAY) and target.global_position.distance_squared_to(impact) < 6.25:
		arms._hit(target, power * (1.65 if stars and _is_blinded(target) else 1.0), "crow", 0)
		if peck > 0.0 or arms.form == "great_crow":
			_apply_blind(target, 2.4 + 0.7 * peck + float(stars))
	if scene.crow_branch == "burst":
		const RADIUS := 2.6
		for p in arms.around(impact, RADIUS):
			if arms.tests >= arms.TEST_BUDGET:
				break
			arms.tests += 1
			if is_instance_valid(p) and p != target and not (p is Person and p.state == Person.AWAY) and impact.distance_squared_to(p.global_position) <= RADIUS * RADIUS:
				arms._hit(p, power * 0.5, "crow", 0)
		if arms.figures:
			var v := InkEffects.get_vfx(arms.get_tree()) as InkEffects
			if v != null and v.areas != null:
				v.areas.add(Areas.Kind.SWIPE, impact, RADIUS, 0.24, Areas.RED, Vector3(sin(b.yaw), 0.0, cos(b.yaw)), 0.7)

	if arms.figures and _puff_left <= 0.0:
		_puff_left = 0.09
		var direction := b.follow_through.normalized()
		throw_feathers(impact + Vector3.UP, 4, 0.68 * view_scale(), direction * 5.0)
		InkEffects.mark(arms.get_tree(), &"crack", impact, atan2(direction.x, direction.z), 0.54, 0.55)
		InkEffects.play(arms.get_tree(), &"bitten", impact + Vector3.UP * 0.9, Vector3.ZERO, 0.75)

	b.target = null
	b.state = RECOVER
	b.start = b.pos
	b.start_alt = b.alt
	b.start_anchor = b.anchor
	b.t = 0.0
	b.dur = 0.64


func _apply_blind(who: Node3D, duration: float) -> bool:
	if not is_instance_valid(who):
		return false
	var fresh := false
	if who is Person:
		fresh = scene.crowd.blind(who as Person, duration)
	elif who.has_method("blind"):
		fresh = bool(who.call("blind", duration))
	else:
		return false
	if fresh:
		blinds += 1
		if _blinded.size() < 24:
			_blinded.append(who)
		if _vfx_left <= 0.0 and arms.figures:
			_vfx_left = 0.09
			InkEffects.play(arms.get_tree(), &"infect", who.global_position + Vector3.UP * 1.4, Vector3.ZERO, 0.6)
	return fresh


func _on_roof_land(b: Bird) -> void:
	roof_jumps += 1
	b.state = ROOF_PERCH
	b.alt = 0.0
	b.anchor = b.goal
	b.wait = 0.55
	var wings_s: float = maxf(1.0, effects.amount("crow_wings"))
	var rad: float = (5.2 + 1.0 * wings_s) * arms.reach()
	var power: float = (18.0 + 10.0 * wings_s) * arms.scale_damage()
	var ground := b.roof_ground
	arms._sweep(ground, rad, power, "crow_roof", 1, 2.0)
	if is_instance_valid(b.roof_house) and not b.roof_house.has_meta("broken") and b.roof_house.has_method("living_occupants"):
		for occupant in b.roof_house.call("living_occupants"):
			if is_instance_valid(occupant):
				(occupant as Node3D).get_node("Infection").catch_plague(2.5, power * 0.45)

	# Rattling roofs under The Murder Dives or Great Crow also spreads a touch further.
	if arms.figures and _vfx_left <= 0.0:
		_vfx_left = 0.11
		InkEffects.play(arms.get_tree(), &"contagion", b.goal, Vector3.ZERO, 0.9)
		var v := InkEffects.get_vfx(arms.get_tree()) as InkEffects
		if v != null and v.areas != null:
			v.areas.add(Areas.Kind.CLOUD, ground, rad * 0.85, 0.55, Areas.RED)
		throw_feathers(b.goal + Vector3.UP * 0.3, 1, 0.5 * view_scale())


func _refresh_roofs() -> void:
	_roofs.clear()
	var origin := lead.position
	var span2 := ROOF_SPAN * ROOF_SPAN
	for cell in scene.chunks:
		var chunk: Node3D = scene.chunks[cell]
		if not is_instance_valid(chunk):
			continue
		for lot: Dictionary in chunk._houses:
			# Checked before the typed assignment: assigning a freed house is an error.
			if not is_instance_valid(lot.house) or not is_instance_valid(lot.root):
				continue
			var house: Node3D = lot.house
			if house.has_meta("broken"):
				continue
			var ground: Vector3 = lot.root.global_position
			if origin.distance_squared_to(ground) > span2:
				continue
			var roof: Vector3
			if house.visual != null and is_instance_valid(house.visual):
				roof = Pox.roof_of(house)
			else:
				roof = ground + Vector3(0.0, 4.8, 0.0)
			_roofs.append({"house": house, "roof": roof, "ground": Vector3(ground.x, 0.0, ground.z)})
			if _roofs.size() >= ROOF_CAP:
				return


func _pick_roof(from: Vector3, exclude: Node3D) -> Dictionary:
	var best: Dictionary = {}
	var best_score := INF
	for lot in _roofs:
		# A house freed since the roofs were gathered: check before the typed assignment.
		if not is_instance_valid(lot.house):
			continue
		var h: Node3D = lot.house
		if h.has_meta("broken") or h == exclude:
			continue
		var d: float = from.distance_squared_to(lot.roof as Vector3)
		var score := d + randf() * 64.0
		if score < best_score:
			best_score = score
			best = lot
	return best


func _refresh_corpses() -> void:
	_corpses.clear()
	for id: int in _claimed.keys():
		if float(_claimed[id]) <= clock:
			_claimed.erase(id)
	var origin := lead.position
	var span2 := CORPSE_SPAN * CORPSE_SPAN
	for node in arms.get_tree().get_nodes_in_group("corpses"):
		var body := node as Node3D
		if not _corpse_alive(body):
			continue
		if _claimed.has(body.get_instance_id()):
			continue
		if origin.distance_squared_to(body.global_position) <= span2:
			_corpses.append(body)
			if _corpses.size() >= CORPSE_CAP:
				return


func _take_corpse() -> Node3D:
	while not _corpses.is_empty():
		# One gathered a moment ago may since have been freed: read it as it is.
		var body: Variant = _corpses.pop_back()
		if _corpse_alive(body) and not _claimed.has(body.get_instance_id()):
			return body
	return null


static func _is_blinded(who: Node3D) -> bool:
	var bl: Variant = who.get("blind_left")
	return bl != null and float(bl) > 0.0


## Untyped: a Corpse a bird is diving at or pecking may be freed under it (its
## remains taken), and a freed object cannot be passed as a Node3D.
static func _corpse_alive(body: Variant) -> bool:
	if not is_instance_valid(body) or not body.is_in_group("corpses"):
		return false
	var meals: Variant = body.get("meals_left")
	return meals != null and int(meals) > 0


func _consume_corpse(body: Node3D) -> void:
	if not _corpse_alive(body):
		return
	var at := body.global_position
	_claimed.erase(body.get_instance_id())
	if body.has_method("_remains_gone"):
		body.set("meals_left", 0)
		body.call("_remains_gone")
	else:
		body.set("meals_left", 0)
		if body.get("eaten") != null:
			body.set("eaten", true)
		body.remove_from_group("corpses")

	var feast_s: float = maxf(1.0, effects.amount("crow_feast"))
	var base := 3.5 + 2.2 * feast_s + (2.5 if arms.form == "great_crow" else 0.0)
	var mult: float = scene.blight_gain()
	scene.motes.drop(at, base)
	corpses_eaten += 1
	blight_gained += base * mult

	if arms.figures and _vfx_left <= 0.0:
		_vfx_left = 0.08
		InkEffects.play(arms.get_tree(), &"gnawed", at, Vector3.ZERO, 0.85)
		throw_feathers(at + Vector3.UP * 0.4, 1, 0.5 * view_scale())


func _draw_bird(b: Bird, drawing: int, grow: float, back: Vector3) -> void:
	var pose: int
	var tilt := Vector3.ZERO
	var ground_size := b.size * grow
	var alt := clampf(b.alt, 0.0, 1.0)
	var base_lift := STRIKE_LIFT
	var grounded := false
	var cast_shadow := true
	var bob := 0.0
	match b.state:
		ROOF_PERCH:
			var rest := (drawing + b.order * 7) % 19
			pose = Birds.PECK if rest < 6 else (Birds.LOOK if rest > 14 else Birds.STAND)
			base_lift = 0.0
			grounded = true
			cast_shadow = false
		FEAST_PECK:
			pose = Birds.PECK if (drawing + b.order) % 3 != 0 else Birds.CROUCH
			base_lift = GROUND_LIFT
			grounded = true
		DIVE:
			pose = Birds.UP if b.t < PULL else (Birds.GLIDE if b.t < 0.36 else (Birds.FOLD if b.t < 0.83 else Birds.FLARE))
			tilt.x = 0.64 * smoothstep(0.12, 0.7, b.t) - 0.82 * smoothstep(0.82, 1.0, b.t)
			tilt.z = b.bank
		RECOVER:
			pose = Birds.FLARE if b.t < 0.13 else (Birds.DOWN if b.t < 0.32 else FLAP[(drawing + b.order) & 3])
			tilt.x = -0.42 * sin(PI * b.t)
			tilt.z = b.bank * sin(PI * b.t)
		FEAST_DIVE:
			pose = Birds.FLARE if b.t > 0.78 else Birds.GLIDE
			tilt.x = clampf(-b.vel.y * 0.04, -0.35, 0.45)
			base_lift = GROUND_LIFT
		ROOF_FLY:
			pose = FLAP[(drawing + b.order) & 3]
			base_lift = 0.0
			cast_shadow = alt > 0.14
			if not UiKit.reduce_motion():
				bob = float(FLAP_RISE[(drawing + b.order) & 3]) * b.size * 0.8
				tilt.z = snappedf(clampf(-b.bank * 0.85, -0.75, 0.75), 0.15)
				tilt.x = snappedf(clampf(-b.vel.y * 0.055, -0.35, 0.25), 0.1)
		_:
			var turn := (drawing + b.order * 5) % 17
			if turn >= 13 and b.vel.y < 1.5:
				pose = Birds.GLIDE
			else:
				pose = FLAP[(drawing + b.order) & 3]
			if not UiKit.reduce_motion():
				bob = float(FLAP_RISE[(drawing + b.order) & 3]) * b.size * 0.8
				tilt.z = snappedf(clampf(-b.bank * 0.85, -0.75, 0.75), 0.15)
				tilt.x = snappedf(clampf(-b.vel.y * 0.055, -0.35, 0.25), 0.1)

	var draw_size := ground_size * drawn_scale(b)
	var parallax := height_parallax(alt)
	var lift := height_lift(alt, base_lift)
	var draw_pos := b.anchor + Vector3(0.0, 0.0, -parallax - bob * 0.4 * alt) + back * lift
	draw_crow(pose, draw_pos, b.yaw, draw_size, tilt, grounded)
	# Only a few of those wheeling overhead throw a shadow; every one that comes down does.
	if cast_shadow and (b.state == CIRCLE or b.state == RECOVER):
		_circle_shadows += 1
		cast_shadow = _circle_shadows <= CIRCLE_SHADOWS
	if cast_shadow:
		var s_size := ground_size * (0.68 if b.state == FEAST_PECK else 1.0)
		draw_crow_shadow(b.anchor, b.yaw, s_size, alt)
