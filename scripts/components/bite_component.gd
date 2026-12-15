## Adults Bite the nearest living person in reach, or a random occupant
## indoors. The Lead Rat steps its own Swipe after moving. Every beat cuts
## along its heading, even in an empty street. Only a hit emits bit, once.
class_name BiteComponent
extends Node3D

signal bit(target: Node3D)

const Vfx := preload("res://scripts/vfx/vfx.gd")

## Seconds between Adult scans while no target is in range (~10 Hz).
const SCAN_INTERVAL := 0.1
## The Swipe's full width in degrees: the claw cut as the player has always seen it drawn.
const SWIPE_ARC := 144.0

@export var bite_range := 1.6
@export var cooldown := 1.2
@export var chunk := 3.0
@export var rate_bonus := 0.5
@export var enabled := true
## The house this rat is inside, or null when it is out in the street.
var house: House

var is_lead := false
var swipe_arc := SWIPE_ARC
## Today's reach (the owner's call of 2026-12-15): the cut is drawn exactly as far as it hits.
var swipe_front: float:
	get: return bite_range
var swipe_rear: float:
	get: return bite_range - 0.5 if bite_range > 2.6 else 0.0
var swipe_half: float:
	get: return deg_to_rad(swipe_arc * 0.5)

## True during each Swipe victim's Infection call, for whoever prints its number.
static var lead_biting := false
var _cooldown_left := 0.0
var _scan_left := randf() * SCAN_INTERVAL


## 0.0 after a Bite or Swipe (even a miss), 1.0 when ready again.
func cooldown_progress() -> float:
	if cooldown <= 0.0:
		return 1.0
	return clampf(1.0 - _cooldown_left / cooldown, 0.0, 1.0)


func is_ready() -> bool:
	return _cooldown_left <= 0.0


## The Lead Rat pauses this clock while dead, hidden or stunned. Carry
## the fraction of a physics tick past the beat into the next interval.
func step_swipe(delta: float, heading: Vector3) -> bool:
	if not enabled or house:
		return false
	if _cooldown_left > 0.0:
		_cooldown_left -= delta
	if _cooldown_left > 0.000001:
		return false
	_cooldown_left += cooldown
	var front := swipe_front
	var rear := swipe_rear
	var half_arc := swipe_half
	var origin := global_position
	var primary := StreetStrikes.swipe(self, swipe_targets(heading), origin)
	# Print last so a packed street's bite marks cannot recycle the Swipe.
	Vfx.play(get_tree(), &"swipe", origin, heading, front, clampf(cooldown * 0.6, 0.26, 0.34), half_arc)
	if rear > 0.0:
		Vfx.play(get_tree(), &"swipe", origin, -heading, rear, 0.28, half_arc)
	if primary != null:
		bit.emit(primary)
	return true


func _swipe_marks(at: Vector3, origin: Vector3) -> void:
	Vfx.play(get_tree(), &"lead_bite", at, at - origin, chunk / 3.0, bite_range)
	Vfx.play(get_tree(), &"bitten", at + Vector3(0.0, 0.0, -0.5), Vector3.ZERO, 1.35)


## Snapshot in SceneTree order before the first hit can change membership.
func swipe_targets(heading: Vector3) -> Array[Node3D]:
	return StreetStrikes.swipe_targets(self, heading, swipe_front, swipe_rear, swipe_half)


## Adults wait for a target before spending their cooldown.
func _physics_process(delta: float) -> void:
	if not enabled:
		return
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	if _cooldown_left > 0.0:
		return
	_scan_left -= delta
	if _scan_left > 0.0:
		return
	var target := find_target()
	if target == null:
		_scan_left = SCAN_INTERVAL
		return
	_scan_left = 0.0
	_cooldown_left = cooldown
	(target.get_node("Infection") as InfectionComponent).bite(chunk, rate_bonus)
	if house:
		house.show_bite()
	else:
		var away := target.global_position - global_position
		Vfx.play(get_tree(), &"bite", target.global_position, away, chunk / 3.0, bite_range)
	bit.emit(target)


## The nearest townsperson in range whose Infection is not dead, or null.
func find_target() -> Node3D:
	if house:
		if not is_instance_valid(house):
			house = null
			return null
		var living := house.living_occupants()
		return living[randi() % living.size()] if not living.is_empty() else null
	var best_d2 := bite_range * bite_range
	var here := global_position
	var nearest: Node3D
	for n in get_tree().get_nodes_in_group("townsfolk"):
		var t := n as Node3D
		if t == null:
			continue
		var inf := t.get_node_or_null("Infection") as InfectionComponent
		if inf == null or inf.is_dead():
			continue
		var d := t.global_position - here
		var d2 := d.x * d.x + d.z * d.z
		if d2 < best_d2 or (nearest == null and d2 == best_d2):
			best_d2 = d2
			nearest = t
	return nearest
