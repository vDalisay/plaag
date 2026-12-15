extends Node3D
## Blight motes dropped where people and Prey die in Endless.
## Any Colony rat (Adult or Pup) touching a mote picks it up; the Lead Rat
## pulls motes in from a wider ring (~3x rat pickup radius). Each mote is a
## gnawed stump of the Blight's tail (cut_marks.gd), drawn with the flights of
## the ones rats snatch in one MultiMeshInstance3D (no Node per mote).

const Marks := preload("res://scripts/modes/endless/cut_marks.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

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
## Drawn sizes of small / medium / large motes: the gnawed ring is about 0.9
## across at a size of one, its raw face 0.7.
const SIZE_SMALL := 0.34
const SIZE_MEDIUM := 0.44
const SIZE_LARGE := 0.56
const MEDIUM_AT := 1.1
const LARGE_AT := 2.5
const REST_Y := 0.24
const FLICKER_COOLDOWN := 0.06
## A mote a rat snatches flies to its mouth in three drawings, as far along as
## this and as big as this; this many are drawn at once.
const FLIGHT_STEPS := [0.42, 0.78, 1.0]
const FLIGHT_SIZES := [0.95, 0.72, 0.46]
const FLIGHTS := 32


class Flight extends RefCounted:
	var from := Vector3.ZERO
	var to := Vector3.ZERO
	var size := 0.0
	var age := 0.0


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
# One snapshot for all the deaths between movements of a full field.
var _merge_points := PackedVector3Array()
var _merge_dirty := true
var _pickup_points := PackedVector3Array()
var _pickup_slots := PackedInt32Array()
var _flights: Array[Flight] = []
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
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = Marks.mote()
	_mm.instance_count = CAP + FLIGHTS
	_mm.visible_instance_count = 0
	var bounds := AABB(Vector3(-100000.0, -100.0, -100000.0), Vector3(200000.0, 200.0, 200000.0))
	_mm.custom_aabb = bounds
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "BlightMotesMesh"
	_mmi.multimesh = _mm
	var ink := Marks.ink(0.065)
	ink.next_pass = Scrap.yellow_edge(0.0, true)
	_mmi.material_override = ink
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.custom_aabb = bounds
	add_child(_mmi)


## Active motes currently lying or flying in the street.
func active_count() -> int:
	return _motes.size()


## Pull every active Blight mote toward the Lead Rat (Knell Find).
func pull_all() -> void:
	_merge_dirty = true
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
	var host: Mote
	for i in n:
		var angle := base_angle + TAU * float(i) / float(maxi(1, n)) + _dice.randf_range(-0.35, 0.35)
		var speed := _dice.randf_range(1.6, 3.2) if n > 1 else _dice.randf_range(0.7, 1.7)
		# Advance the private scatter stream even when the field is full.
		var phase := _dice.randf() * TAU
		dropped_count += 1
		dropped_value += pieces[i]
		if _motes.size() >= CAP:
			if not host:
				host = _merge_target(Vector3(origin.x, REST_Y, origin.z))
			host.value += pieces[i]
			host.age = 0.0
			merged_count += 1
			continue
		var m := Mote.new()
		m.pos = Vector3(origin.x, REST_Y, origin.z)
		m.vel = Vector3(cos(angle) * speed, 0.0, sin(angle) * speed)
		m.value = pieces[i]
		m.phase = phase
		_motes.append(m)
		_merge_dirty = true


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


func _merge_target(at: Vector3) -> Mote:
	# All motes lie on REST_Y. The nearest unpulled mote also wins when
	# none is close. Preserve the first slot as the all-pulled fallback.
	if _merge_dirty:
		_merge_points.resize(_motes.size())
		for i in _motes.size():
			var m := _motes[i]
			_merge_points[i] = Vector3.INF if m.pulled else m.pos
		_merge_dirty = false
	return _motes[maxi(0, TownTargets.nearest_slot(_merge_points, at))]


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
	_merge_dirty = true
	if round_node == null or round_node.director == null or round_node.director.has_ended() or get_tree().paused:
		return
	_flicker_left = maxf(0.0, _flicker_left - delta)
	_render_clock += delta
	for i in range(_flights.size() - 1, -1, -1):
		_flights[i].age += delta
		if _flights[i].age >= float(FLIGHT_STEPS.size()) / 12.0:
			_flights[i] = _flights[_flights.size() - 1]
			_flights.pop_back()
	if _motes.is_empty():
		if _mm != null and not _flights.is_empty():
			_upload()
		elif _mm != null and _mm.visible_instance_count != 0:
			_mm.visible_instance_count = 0
		return

	var lead_live := lead != null and is_instance_valid(lead) and not bool(lead.get("is_dead"))
	var lead_pos := lead.global_position if lead_live else Vector3.ZERO
	var pull_sq := LEAD_PULL_RADIUS * magnet * LEAD_PULL_RADIUS * magnet
	var take_sq := LEAD_TAKE_RADIUS * LEAD_TAKE_RADIUS
	var sim: ColonySim = colony.sim if colony != null and is_instance_valid(colony) else null
	var has_colony := sim != null and sim.rat_count() > 0
	# Keep collection, Blight payouts and swap-removals in their original
	# reverse order. A negative slot is a Lead pickup or an expiry.
	_pickup_points.clear()
	_pickup_slots.clear()

	for i in range(_motes.size() - 1, -1, -1):
		var m := _motes[i]
		m.age += delta
		if not m.pulled and m.age >= LIFETIME:
			_pickup_slots.append(-1 - i)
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
					_pickup_slots.append(-1 - i)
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
				_pickup_slots.append(-1 - i)
				continue
			if not m.pulled and lsq <= pull_sq:
				m.pulled = true
				var ldist := sqrt(lsq)
				if ldist > 0.001:
					m.vel = Vector3(ldx / ldist * PULL_SPEED_START, 0.0, ldz / ldist * PULL_SPEED_START)
				continue

		if not m.pulled and has_colony:
			_pickup_slots.append(i)
			_pickup_points.append(m.pos)

	var mouths := sim.mote_pickups(_pickup_points, RAT_PICKUP_RADIUS * magnet) if not _pickup_points.is_empty() else PackedVector3Array()
	var k := 0
	for slot in _pickup_slots:
		if slot >= 0:
			if mouths[k].is_finite():
				_collect(slot, false, mouths[k])
			k += 1
		else:
			var i := -1 - slot
			if not _motes[i].pulled and _motes[i].age >= LIFETIME:
				_remove_at(i)
				expired_count += 1
			else:
				_collect(i, true)

	if _mm != null:
		_upload()


func _collect(index: int, by_lead: bool, mouth := Vector3.INF) -> void:
	var m := _motes[index]
	var at := m.pos
	var val := m.value
	if _mm != null and mouth.is_finite():
		_fly(m, mouth)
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


## The mote a rat snatched, drawn flying to it; the Blight is already counted.
func _fly(m: Mote, mouth: Vector3) -> void:
	var f: Flight
	if _flights.size() < FLIGHTS:
		f = Flight.new()
		_flights.append(f)
	else:
		f = _flights[0]
		for other in _flights:
			if other.age > f.age:
				f = other
	f.from = Vector3(m.pos.x, 0.0, m.pos.z)
	f.to = Vector3(mouth.x, 0.0, mouth.z)
	f.size = _drawn_size(m.value)
	f.age = 0.0


func _drawn_size(value: float) -> float:
	if value >= LARGE_AT:
		return SIZE_LARGE
	return SIZE_MEDIUM if value >= MEDIUM_AT else SIZE_SMALL


func _remove_at(index: int) -> void:
	_merge_dirty = true
	var last := _motes.size() - 1
	if index != last:
		_motes[index] = _motes[last]
	_motes.pop_back()


func _upload() -> void:
	var drawn := 0
	var body_lift := Layers.OVER_BODIES / Layers.LIFT_MOST
	var air_lift := Layers.OVER_CROWD / Layers.LIFT_MOST
	var calm := UiKit.reduce_motion()
	var tick := floori(_render_clock * 12.0)
	for m in _motes:
		if drawn >= CAP:
			break
		# Blink in the last 5 seconds before expiring.
		if not m.pulled and m.age >= LIFETIME - BLINK_LAST:
			var left := LIFETIME - m.age
			var step := floori(left * 8.0)
			if step % 2 == 1:
				continue
		var s := _drawn_size(m.value)
		var y := 0.0
		var drawing := Marks.MOTE_LIE
		var yaw := m.phase
		if m.age < POP_SETTLE:
			# Thrown out of the body in two drawings, up and then down.
			var u := minf(1.0, floorf(m.age * 12.0 + 1.0) / 12.0 / POP_SETTLE)
			y = sin(u * PI) * 0.42
			s *= lerpf(0.7, 1.12, u)
			drawing = Marks.MOTE_FLY
		elif m.pulled:
			# Root first to the Lead Rat, the tail streaming behind.
			drawing = Marks.MOTE_FLY
			y = 0.14
			if m.vel.length_squared() > 0.01:
				yaw = atan2(m.vel.z, -m.vel.x)
		elif not calm and (tick + int(m.phase * 7.0)) % 13 < 2:
			# The stump twitches, now and then, for two drawings.
			drawing = Marks.MOTE_FLICK
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s)
		_mm.set_instance_transform(drawn, Transform3D(basis, Vector3(m.pos.x, y, m.pos.z)))
		_mm.set_instance_color(drawn, Marks.shows(drawing, air_lift if m.pulled else body_lift))
		drawn += 1
	for f in _flights:
		var k := mini(floori(f.age * 12.0), FLIGHT_STEPS.size() - 1)
		var along: float = FLIGHT_STEPS[k]
		var d := f.to - f.from
		var yaw := atan2(d.z, -d.x) if d.length_squared() > 0.0001 else 0.0
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * f.size * float(FLIGHT_SIZES[k]))
		_mm.set_instance_transform(drawn, Transform3D(basis, f.from.lerp(f.to, along) + Vector3.UP * 0.3 * sin(PI * minf(along, 0.9))))
		_mm.set_instance_color(drawn, Marks.shows(Marks.MOTE_FLY, air_lift))
		drawn += 1
	_mm.visible_instance_count = drawn
