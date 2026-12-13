## Someone who fights hurts the Lead Rat by touch. A short wind-up that
## shows, then the jab, if it is still there; the Lead Rat is thrown back and its
## usual invulnerability follows. Those who hold a rank also stand in its way,
## unless a Surge comes with its rats.
extends RefCounted

const WINDUP := 0.34
const AGAIN := 1.3
const DAMAGE := 2.0
const SHOVE := 1.6
const BREAK_ADULTS := 8

var host: Node3D
var reach := 1.15
var keep := 0.0                 # the Lead Rat comes no nearer than this
var lands := 0

var _wind := 0.0
var _cool := 0.6
var _look := 0.0


func _init(of: Node3D, touch_reach: float, block: float) -> void:
	host = of
	reach = touch_reach
	keep = block


static func applies(node: Node) -> bool:
	return node.get_node_or_null("/root/Run") != null


func winding() -> bool:
	return _wind > 0.0


func cancel() -> void:
	_wind = 0.0


## True on the frame the wind-up begins.
func step(delta: float, may_strike: bool) -> bool:
	if host.get("may_fight") == false:
		cancel()
		return false
	var lead := host.get_tree().get_first_node_in_group("lead_rat") as CharacterBody3D
	var move: RefCounted = lead.get("movement") if lead else null
	if lead == null or lead.get("is_dead") or lead.get("is_hidden") or (move and move.untouchable()):
		_wind = 0.0
		return false
	_cool -= delta
	var off := lead.global_position - host.global_position
	off.y = 0.0
	var gap := off.length()
	if keep > 0.0 and gap < keep and (not move or move.left <= 0.0):
		_stand(lead, off, gap, delta)
	if _wind > 0.0:
		_wind -= delta
		if _wind <= 0.0 and gap < reach + 0.35 and float(lead.get("_invulnerable_left")) <= 0.0:
			lands += 1
			lead.call("hit", DAMAGE, host.global_position, "armed jab")
			lead.call("knockback", host.global_position, SHOVE)
		return false
	if not may_strike or _cool > 0.0 or gap > reach or float(lead.get("_invulnerable_left")) > 0.15:
		return false
	_wind = WINDUP
	_cool = AGAIN
	return true


func _stand(lead: CharacterBody3D, off: Vector3, gap: float, delta: float) -> void:
	var colony := host.get_tree().get_first_node_in_group("colony") as Colony
	if colony == null:
		return
	if colony.surging and int(colony.query_crowd(lead.global_position, 3.2).count) > BREAK_ADULTS:
		return
	var push := off / maxf(gap, 0.05) * minf(keep - gap, maxf(6.5, lead.velocity.length()) * delta)
	var at := lead.global_position + push
	if colony.nav != null:
		var flat := colony.nav.resolve_xy(Vector2(at.x, at.z))
		at.x = flat.x
		at.z = flat.y
	lead.global_position = at
