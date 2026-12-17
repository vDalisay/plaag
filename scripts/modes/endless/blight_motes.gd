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
const REST_Y := 0.24
const FLICKER_COOLDOWN := 0.06
const FLIGHTS := 32
var _field := BlightField.new()
var death_queue: StreetDeathQueue


## The Nest's Magnet: scales RAT_PICKUP_RADIUS and LEAD_PULL_RADIUS; the round sets it.
var magnet := 1.0
var round_node: Node
var colony: Node
var lead: Node3D
var dropped_count: int:
	get:
		if death_queue and death_queue.has_pending_motes():
			death_queue.flush_motes()
		return _field.dropped_count
	set(v):
		_field.dropped_count = v
var dropped_value: float:
	get:
		if death_queue and death_queue.has_pending_motes():
			death_queue.flush_motes()
		return _field.dropped_value
	set(v):
		_field.dropped_value = v
var collected_count := 0
var collected_by_lead := 0
var collected_by_colony := 0
var expired_count := 0
var merged_count: int:
	get:
		if death_queue and death_queue.has_pending_motes():
			death_queue.flush_motes()
		return _field.merged_count
	set(v):
		_field.merged_count = v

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
	var body := Layers.OVER_BODIES / Layers.LIFT_MOST
	var air := Layers.OVER_CROWD / Layers.LIFT_MOST
	_field.setup(_mm, PackedColorArray([Marks.shows(Marks.MOTE_LIE, body), Marks.shows(Marks.MOTE_FLICK, body),
		Marks.shows(Marks.MOTE_FLY, body), Marks.shows(Marks.MOTE_FLY, air)]))


## Active motes currently lying or flying in the street.
func active_count() -> int:
	if death_queue and death_queue.has_pending_motes():
		death_queue.flush_motes()
	return _field.count()


## Pull every active Blight mote toward the Lead Rat (Knell Find).
func pull_all() -> void:
	if death_queue and death_queue.has_pending_motes():
		death_queue.flush_motes()
	_field.pull_all()


## Spawn Blight motes carrying `amount` (pre-multiplier base Blight) at `at`.
func drop(at: Vector3, amount: float) -> void:
	if death_queue and death_queue.has_pending_motes():
		death_queue.flush_motes()
	var nav: NavField = colony.nav if colony != null else null
	_field.drop_kill(at, amount, nav.ops if nav else null, _dice)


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


func _open_spot(at: Vector3) -> Vector3:
	var nav: NavField = colony.nav if colony != null else null
	if nav == null or not nav.is_blocked_xy(at.x, at.z):
		return at
	for r: float in [1.5, 3.0, 4.5, 6.0]:
		for i in 8:
			var a := TAU * float(i) / 8.0
			var tx := at.x + cos(a) * r
			var tz := at.z + sin(a) * r
			if not nav.is_blocked_xy(tx, tz):
				return Vector3(tx, 0.0, tz)
	return at


func _physics_process(delta: float) -> void:
	if round_node == null or round_node.director == null or round_node.director.has_ended() or get_tree().paused:
		return
	if death_queue and death_queue.has_pending_motes():
		death_queue.flush_motes()
	_flicker_left = maxf(0.0, _flicker_left - delta)
	_render_clock += delta
	var live := is_instance_valid(lead) and not bool(lead.get("is_dead"))
	var nav: NavField = colony.nav if is_instance_valid(colony) else null
	var sim: ColonySim = colony.sim if is_instance_valid(colony) else null
	var before := Time.get_ticks_usec() if PerfCounters.on else 0
	expired_count += _field.advance(delta, magnet, lead.global_position if live else Vector3.INF, sim,
		nav.ops if nav else null, floori(_render_clock * 12.0), _mm != null and UiKit.reduce_motion(), _collect)
	if PerfCounters.on:
		PerfCounters.add(&"mote_step_us", Time.get_ticks_usec() - before)


func _collect(at: Vector3, val: float, by_lead: bool) -> void:
	collected_count += 1
	if by_lead:
		collected_by_lead += 1
	else:
		collected_by_colony += 1
	round_node.add_blight(val)
	if _flicker_left <= 0.0 and DisplayServer.get_name() != "headless":
		_flicker_left = FLICKER_COOLDOWN
		Vfx.play(get_tree(), &"pickup", at, Vector3.ZERO, 0.55)
