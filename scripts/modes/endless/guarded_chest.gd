extends "res://scripts/modes/endless/discovery.gd"
## A local keeper, with a single tell and no seal. The warning and the blow
## use the very same ground. No Elite reward, summons or director credits.
const Impact := preload("res://scripts/game/impact.gd")
# Local name, figure, prop, reach, half arc (zero for a thrown circle), tell.
const WATCH := {
	"town": ["Town Watch", "town_guard", "hunter", 4.5, 0.74, "Dodge the sweep"],
	"harbour": ["Harbour Watch", "town_guard", "hunter", 6.0, 0.36, "Sidestep the pike"],
	"pits": ["Gravedigger", "carpenter", "fork", 8.0, 0.0, "Dodge the falling earth"],
	"countryside": ["Reaper", "sweeper", "fork", 4.0, 1.46, "Slip behind the Reaper"],
	"abbey": ["Abbey Guard", "abbey_guard", "", 4.8, 1.02, "Dodge the shield bash"],
}
const TELL := 1.25
const CLUE := 56.0
const SPOT := 14.0
const RETURN := 24.0

var guard: Person
var warning: DangerZone
var cooldown := 0.8
var asleep := false
var watch: Array
var home: Vector3


func _init(owner_: Node, index: int, when: float) -> void:
	super(owner_)
	kind = "chest"
	key = "%s/chest/%d" % [area, index]
	title = "Chest"
	watch = WATCH[area]
	due = when


func dress(chunk: Node3D) -> void:
	at = chunk._spot(0.0, -2.1)
	home = chunk._spot(2.8, -0.8)
	chunk._add_box(Transform3D(Basis.IDENTITY, at), Vector3(2.6, 1.2, 1.4))


func challenge(delta: float, gap: float) -> void:
	var loaded: bool = scene.chunks.has(cell)
	if not spotted:
		if not loaded or (gap > SPOT and not crowd.in_sight(at)):
			return
		spotted = true
	# Death is recorded on the Band before its Person can be reused.
	if band and band.dead:
		_cancel()
		guard = null
		release()
		earn(at + Vector3.BACK * 2.85)
		return
	if guard and (guard.band != band or guard.state == Person.AWAY):
		_cancel()
		guard = null
		asleep = false
		release()
	if gap > RETURN or not loaded:
		_cancel()
		if guard and not asleep and not guard.held:
			guard.state = Person.POST
			crowd.tuck_away(guard)
			asleep = true
		return
	if guard == null or asleep:
		if gap > SPOT or crowd.count() >= crowd.CAP:
			return
		if asleep:
			# As at a door, keep the exact wounded Person off the street
			# between visits. Restore its capped meter as well as its body.
			guard.position = home
			crowd.bring_back(guard)
			guard.infection.set_physics_process(true)
			asleep = false
		else:
			guard = recruit(watch[1], home, 0, 1.0)
			if not guard:
				return
			guard.size = 1.7
			guard.prop = watch[2]
			guard.infection.renew(0.25 / (1.0 + 0.14 * scene.director.town_minutes()), 23.0)
		state = "active"
		cooldown = 0.8
	progress = clampf(guard.infection.value * 0.01, 0.0, 1.0)
	if Hourglass.held():
		return
	if not guard.may_fight or guard.held or guard.state == Person.REEL or guard.blind_left > 0.0:
		_cancel()
		return
	if warning:
		guard.velocity = Vector3.ZERO
		if warning.arc_half > 0.0:
			guard.yaw = atan2(warning.arc_dir.x, warning.arc_dir.z)
		warning.danger_time_left -= delta
		if warning.danger_time_left <= 0.0:
			_strike()
		return
	guard.state = Person.POST
	cooldown -= delta
	var to := lead.position - guard.position
	if cooldown > 0.0 or gap > 11.0 or to.length() > float(watch[3]) or lead.is_dead or lead.is_hidden:
		return
	if not colony.clear_line(guard.position, lead.position):
		return
	var dir := to.normalized() if to.length_squared() > 0.01 else Vector3.BACK
	guard.velocity = Vector3.ZERO
	guard.yaw = atan2(dir.x, dir.z)
	guard.state = Person.STRIKE
	guard.wait = TELL + 0.2
	guard.warned = TELL
	warning = DangerZone.new()
	warning.set_meta(&"priority_telegraph", true)
	warning.set_meta(&"enemy_rim", true)
	host.add_child(warning)
	if float(watch[4]) > 0.0:
		warning.set_arc(guard.position, dir, watch[3], watch[4], 0.5, TELL)
	else:
		warning.set_circle(lead.position, 2.1, TELL)
	warning.activate()


func post(p: Person, slow: float) -> void:
	var target := home
	if lead.position.distance_to(at) <= 11.0:
		target = at + (lead.position - at).limit_length(6.8)
		if p.position.distance_to(lead.position) < float(watch[3]) * 0.65 and colony.clear_line(p.position, lead.position):
			target = p.position
	if warning or target.distance_squared_to(p.position) <= 0.45:
		p.velocity = Vector3.ZERO
	elif target != home and p.position.distance_squared_to(at) < 49:
		p.velocity = crowd.minds._approach(p, target, p.position.distance_to(target), 3.05 * slow)
	else:
		p.velocity = crowd.minds.steer(p, target, 3.05 * slow)


func _cancel() -> void:
	if warning:
		warning.retire()
		warning = null
		cooldown = 1.0
		if guard and guard.band == band and guard.state == Person.STRIKE:
			guard.state = Person.POST
			guard.warned = 0.0


func _strike() -> void:
	var z := warning
	if z.arc_half > 0.0:
		Impact.sweep(colony, z.danger_center, z.danger_radius, z.danger_radius, 4.2, 1.0, z.arc_dir, z.arc_half, false, "guardian", watch[0])
	else:
		Impact.boom(colony, z.danger_center, z.danger_radius, z.danger_radius, 3.5, 1.0, 4, false, "guardian", watch[0])
	_cancel()
	cooldown = 2.5


func instruction() -> String:
	if not spotted:
		var to := at - lead.position
		var d := posmod(roundi(atan2(to.z, to.x) * 4.0 / PI), 8)
		return "A lock rattles to the %s" % ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][d]
	return "Chest   ·   %s   %d%% infected   ·   %s" % [watch[0], floori(progress * 100.0), watch[5] if warning else "Defeat the guardian"]
