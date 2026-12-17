extends Node3D
## Corpse feedback only. Feeding and the live Ward pile belong to the Colony.
const Vfx := preload("res://scripts/vfx/vfx.gd")
enum { BOSS, LESSER, LEAST }
const STEPS := {
	LESSER: {"shake": 0.16, "blood": 0.9, "spill": &"gore"},
	LEAST: {"shake": 0.05, "blood": 0.6, "spill": &"bite"},
}
const JOLT_GAP := 0.35
var started := {LESSER: 0, LEAST: 0}
var jolts := 0
var _clock := 0.0
var _jolt_at := -INF
var _dice := RandomNumberGenerator.new()
var death_queue: StreetDeathQueue


static func of(tree: SceneTree) -> Node:
	var colony: Node = tree.get_first_node_in_group("colony") if tree != null else null
	return colony.call("gnaws") if colony != null and colony.has_method("gnaws") else null


## Keep the existing death call sites. Neither size creates any actors.
static func pile(tree: SceneTree, at: Vector3, step: int, reach: float, delay := 0.0, most := -1, along := Vector3.ZERO, rise := 0.0) -> int:
	var g: Node = of(tree)
	return int(g.call("gnaw", at, step, reach, delay, most, along, rise)) if g != null else 0

func setup(_colony: Node) -> void:
	_dice.seed = 749


func _process(delta: float) -> void:
	_clock += delta


func gnaw(at: Vector3, step: int, _reach: float, _delay := 0.0, _most := -1, _along := Vector3.ZERO, _rise := 0.0) -> int:
	if death_queue and death_queue.has_pending_counters():
		death_queue.sync_counters()
	started[step] += 1
	_land(at, step)
	return 0


func _bind_vfx_to_queue(dq: StreetDeathQueue) -> void:
	if not is_inside_tree():
		return
	var v := Vfx.get_vfx(get_tree())
	if v != null and v.strokes != null and v.recipes != null:
		dq.set_vfx(v.strokes, 4.2 / 16.0, v.recipes.ground, v.full)


func _play_bite_fallback(pt: Vector3, way: Vector3, blood: float) -> void:
	if is_inside_tree():
		Vfx.play(get_tree(), &"bite", pt, way, blood)


func _jolt(shake: float) -> void:
	if is_inside_tree():
		GameFeel.shake_camera(get_tree(), shake)


func _land(at: Vector3, step: int) -> void:
	var blood: float
	var spill: StringName
	var shake: float
	if step == LEAST:
		blood = 0.6
		spill = &"bite"
		shake = 0.05
	elif step == LESSER:
		blood = 0.9
		spill = &"gore"
		shake = 0.16
	else:
		var s: Dictionary = STEPS[step]
		blood = float(s.blood)
		spill = s.spill
		shake = float(s.shake)
	if blood > 0.0 and is_inside_tree():
		var way := Vector3.RIGHT.rotated(Vector3.UP, _dice.randf() * TAU)
		var pt := Vector3(at.x, at.y + 0.3, at.z)
		Vfx.play(get_tree(), spill, pt, way, blood)
		if step == LESSER:
			Vfx.play(get_tree(), spill, pt, -way, blood * 0.7)
	if Settings.reduce_motion:
		return
	if step == LEAST:
		if _clock - _jolt_at < JOLT_GAP:
			return
		_jolt_at = _clock
	jolts += 1
	if is_inside_tree():
		GameFeel.shake_camera(get_tree(), shake)
