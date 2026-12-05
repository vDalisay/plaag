extends Node3D
## Blight motes dropped where people and Prey die in Endless.
## Any Colony rat (Adult or Pup) touching a mote picks it up; the Lead Rat
## pulls motes in from a wider ring (~3x rat pickup radius). Drawn in one
## MultiMeshInstance3D using existing VFX stand-in geometry (no Node per mote).

const Meshes := preload("res://scripts/vfx/vfx_meshes.gd")
const Recipes := preload("res://scripts/vfx/vfx_recipes.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const SOLID := preload("res://shaders/vfx_solid.gdshader")

## Maximum motes alive in the world at once; excess merges into nearby motes.
const CAP := 150
## Soft per-mote value cap used when splitting bigger kills into several motes.
const MOTE_CAP_VALUE := 4.0
## Maximum motes spawned by a single kill.
const DROP_MAX_COUNT := 6
## Seconds a mote lies in the street before vanishing, and blink lead-in.
const LIFETIME := 40.0
const BLINK_LAST := 5.0
## Brief pop-out settle before rats can scoop a mote, so the drop reads visually.
const POP_SETTLE := 0.18
## Pickup radii: any Colony rat touches within RAT_PICKUP_RADIUS; the Lead Rat
## pulls from ~3x that ring and collects on arrival.
const RAT_PICKUP_RADIUS := 1.15
const LEAD_PULL_RADIUS := 3.5
const LEAD_TAKE_RADIUS := 0.75
## Pull flight speeds toward the Lead Rat.
const PULL_SPEED_START := 7.5
const PULL_ACCEL := 28.0
const PULL_SPEED_MAX := 25.0
const SCATTER_DRAG := 7.5
## Preferred merge distance when enforcing CAP.
const MERGE_RADIUS := 3.5
## Discrete stand-in sizes for small / medium / large motes.
const SIZE_SMALL := 0.24
const SIZE_MEDIUM := 0.35
const SIZE_LARGE := 0.48
const MEDIUM_AT := 1.1
const LARGE_AT := 2.5
const REST_Y := 0.24
const FLICKER_COOLDOWN := 0.06


class Mote extends RefCounted:
	var pos := Vector3.ZERO
	var vel := Vector3.ZERO
	var value := 0.0
	var age := 0.0
	var pulled := false
	var phase := 0.0


## The Nest's Magnet: scales RAT_PICKUP_RADIUS and LEAD_PULL_RADIUS; the round sets it.
var magnet := 1.0
var round_node: Node
var colony: Node
var lead: Node3D
var dropped_count := 0
var dropped_value := 0.0
var collected_count := 0
var collected_by_lead := 0
var collected_by_colony := 0
var expired_count := 0
var merged_count := 0

var _motes: Array[Mote] = []
var _dice := RandomNumberGenerator.new()
var _mmi: MultiMeshInstance3D
var _mm: MultiMesh
var _flicker_left := 0.0
var _render_clock := 0.0


func setup(owner_scene: Node) -> void:
	round_node = owner_scene
	colony = owner_scene._colony
	lead = owner_scene._rat
	_dice.seed = hash([int(owner_scene.world_seed), "blight_motes"])
	if DisplayServer.get_name() != "headless":
		_build_mesh()


func _build_mesh() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = SOLID
	mat.set_shader_parameter("glow", 0.12)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = Meshes.puff()
	_mm.instance_count = CAP
	_mm.visible_instance_count = 0
	var bounds := AABB(Vector3(-100000.0, -100.0, -100000.0), Vector3(200000.0, 200.0, 200000.0))
	_mm.custom_aabb = bounds
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "BlightMotesMesh"
	_mmi.multimesh = _mm
	_mmi.material_override = mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.custom_aabb = bounds
	add_child(_mmi)


## Active motes currently lying or flying in the street.
func active_count() -> int:
	return _motes.size()


## Pull every active Blight mote toward the Lead Rat (Knell Find).
func pull_all() -> void:
	for m in _motes:
		m.pulled = true


## Spawn Blight motes carrying `amount` (pre-multiplier base Blight) at `at`.
func drop(at: Vector3, amount: float) -> void:
	if amount <= 0.0 or not at.is_finite():
		return
	var origin := _open_spot(Vector3(at.x, 0.0, at.z))
	var pieces := _split_pieces(amount)
	var n := pieces.size()
	var base_angle := _dice.randf() * TAU
	for i in n:
		var angle := base_angle + TAU * float(i) / float(maxi(1, n)) + _dice.randf_range(-0.35, 0.35)
		var speed := _dice.randf_range(1.6, 3.2) if n > 1 else _dice.randf_range(0.7, 1.7)
		var m := Mote.new()
		m.pos = Vector3(origin.x, REST_Y, origin.z)
		m.vel = Vector3(cos(angle) * speed, 0.0, sin(angle) * speed)
		m.value = pieces[i]
		m.phase = _dice.randf() * TAU
		dropped_count += 1
		dropped_value += m.value
		_add_or_merge(m)


func _split_pieces(amount: float) -> Array[float]:
	var out: Array[float] = []
	if amount <= 1.25:
		out.append(amount)
		return out
	var count := 2
	if amount > 6.5:
		count = clampi(ceili(amount / MOTE_CAP_VALUE), 3, DROP_MAX_COUNT)
	elif amount > 4.2:
		count = 3
	var share := amount / float(count)
	for _i in count:
		out.append(share)
	return out


func _add_or_merge(incoming: Mote) -> void:
	if _motes.size() < CAP:
		_motes.append(incoming)
		return
	# Over the cap: merge into the nearest unpulled mote within MERGE_RADIUS,
	# or into the closest unpulled mote anywhere so world count stays <= CAP.
	var best := -1
	var best_sq := MERGE_RADIUS * MERGE_RADIUS
	for i in _motes.size():
		var other := _motes[i]
		if other.pulled:
			continue
		var dx := other.pos.x - incoming.pos.x
		var dz := other.pos.z - incoming.pos.z
		var dsq := dx * dx + dz * dz
		if dsq < best_sq:
			best_sq = dsq
			best = i
	if best < 0:
		best_sq = INF
		for i in _motes.size():
			var other := _motes[i]
			if other.pulled:
				continue
			var dx := other.pos.x - incoming.pos.x
			var dz := other.pos.z - incoming.pos.z
			var dsq := dx * dx + dz * dz
			if dsq < best_sq:
				best_sq = dsq
				best = i
	if best < 0:
		best = 0
	var host := _motes[best]
	host.value += incoming.value
	host.age = minf(host.age, incoming.age)
	merged_count += 1


func _open_spot(at: Vector3) -> Vector3:
	if colony == null or colony.nav == null or not colony.nav.has_method("is_blocked_xy"):
		return at
	if not colony.nav.is_blocked_xy(at.x, at.z):
		return at
	for r: float in [1.5, 3.0, 4.5, 6.0]:
		for i in 8:
			var a := TAU * float(i) / 8.0
			var tx := at.x + cos(a) * r
			var tz := at.z + sin(a) * r
			if not colony.nav.is_blocked_xy(tx, tz):
				return Vector3(tx, 0.0, tz)
	return at


func _physics_process(delta: float) -> void:
	if round_node == null or round_node.director == null or round_node.director.has_ended() or get_tree().paused:
		return
	_flicker_left = maxf(0.0, _flicker_left - delta)
	_render_clock += delta
	if _motes.is_empty():
		if _mm != null and _mm.visible_instance_count != 0:
			_mm.visible_instance_count = 0
		return

	var lead_live := lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead"))
	var lead_pos := lead.global_position if lead_live else Vector3.ZERO
	var pull_sq := LEAD_PULL_RADIUS * magnet * LEAD_PULL_RADIUS * magnet
	var take_sq := LEAD_TAKE_RADIUS * LEAD_TAKE_RADIUS
	var sim: ColonySim = colony.sim if colony != null and is_instance_valid(colony) else null
	var has_colony := sim != null and sim.rat_count() > 0

	for i in range(_motes.size() - 1, -1, -1):
		var m := _motes[i]
		m.age += delta
		if not m.pulled and m.age >= LIFETIME:
			_remove_at(i)
			expired_count += 1
			continue

		if m.pulled:
			if not lead_live:
				m.pulled = false
				m.vel = Vector3.ZERO
			else:
				var dx := lead_pos.x - m.pos.x
				var dz := lead_pos.z - m.pos.z
				var dist := sqrt(dx * dx + dz * dz)
				var speed := minf(PULL_SPEED_MAX, maxf(PULL_SPEED_START, m.vel.length()) + PULL_ACCEL * delta)
				if dist <= maxf(LEAD_TAKE_RADIUS, speed * delta):
					_collect(i, true)
					continue
				m.vel = Vector3(dx / dist * speed, 0.0, dz / dist * speed)
				m.pos.x += m.vel.x * delta
				m.pos.z += m.vel.z * delta
		else:
			if m.vel.length_squared() > 0.0004:
				var nx := m.pos.x + m.vel.x * delta
				var nz := m.pos.z + m.vel.z * delta
				if colony != null and colony.nav != null and colony.nav.has_method("is_blocked_xy") and colony.nav.is_blocked_xy(nx, nz):
					m.vel = Vector3.ZERO
				else:
					m.pos.x = nx
					m.pos.z = nz
					m.vel *= exp(-SCATTER_DRAG * delta)

		if m.age < POP_SETTLE:
			continue

		if lead_live:
			var ldx := lead_pos.x - m.pos.x
			var ldz := lead_pos.z - m.pos.z
			var lsq := ldx * ldx + ldz * ldz
			if lsq <= take_sq:
				_collect(i, true)
				continue
			if not m.pulled and lsq <= pull_sq:
				m.pulled = true
				var ldist := sqrt(lsq)
				if ldist > 0.001:
					m.vel = Vector3(ldx / ldist * PULL_SPEED_START, 0.0, ldz / ldist * PULL_SPEED_START)
				continue

		if not m.pulled and has_colony:
			var q: Dictionary = sim.query_crowd(m.pos, RAT_PICKUP_RADIUS * magnet)
			if int(q.get("count", 0)) > 0:
				_collect(i, false)
				continue

	if _mm != null:
		_upload()


func _collect(index: int, by_lead: bool) -> void:
	var m := _motes[index]
	var at := m.pos
	var val := m.value
	_remove_at(index)
	collected_count += 1
	if by_lead:
		collected_by_lead += 1
	else:
		collected_by_colony += 1
	round_node.add_blight(val)
	if _flicker_left <= 0.0 and DisplayServer.get_name() != "headless":
		_flicker_left = FLICKER_COOLDOWN
		Vfx.play(get_tree(), &"pickup", at, Vector3.ZERO, 0.55)


func _remove_at(index: int) -> void:
	var last := _motes.size() - 1
	if index != last:
		_motes[index] = _motes[last]
	_motes.pop_back()


func _upload() -> void:
	var drawn := 0
	var body_lift := Layers.OVER_BODIES / Layers.LIFT_MOST
	var air_lift := Layers.OVER_CROWD / Layers.LIFT_MOST
	var calm := UiKit.reduce_motion()
	for m in _motes:
		# Blink in the last 5 seconds before expiring.
		if not m.pulled and m.age >= LIFETIME - BLINK_LAST:
			var left := LIFETIME - m.age
			var step := floori(left * 8.0)
			if step % 2 == 1:
				continue
		var s := SIZE_SMALL
		if m.value >= LARGE_AT:
			s = SIZE_LARGE
		elif m.value >= MEDIUM_AT:
			s = SIZE_MEDIUM
		# Brief pop-in arc on birth.
		var pop := 1.0
		var y := REST_Y
		if m.age < POP_SETTLE:
			var u := m.age / POP_SETTLE
			pop = lerpf(0.55, 1.15, u)
			y += sin(u * PI) * 0.42
		elif not calm:
			y += sin(_render_clock * 4.5 + m.phase) * 0.05
		if m.pulled:
			y += 0.14
			pop *= 1.1
		var basis := Basis.IDENTITY.scaled(Vector3.ONE * (s * pop))
		_mm.set_instance_transform(drawn, Transform3D(basis, Vector3(m.pos.x, y, m.pos.z)))
		var base_col: Color = Recipes.RED_SOFT if m.pulled or m.value >= LARGE_AT else Recipes.RED
		_mm.set_instance_color(drawn, Color(base_col.r, base_col.g, base_col.b, air_lift if m.pulled else body_lift))
		drawn += 1
		if drawn >= CAP:
			break
	_mm.visible_instance_count = drawn
