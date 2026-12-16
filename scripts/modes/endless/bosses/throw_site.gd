extends DangerZone
## The landed part of a throw survives the end of its warning and a Ward.
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Impact := preload("res://scripts/game/impact.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

var left: float
var pace := 1.0
var patch: Light.Patch
var sim: ColonySim
var lead: Node3D
var pulse := 0.75
var trap := false


func land(boss, at: Vector3, radius: float, seconds: float, token: String, speed: float) -> void:
	left = seconds
	pace = speed
	trap = token == "trap"
	top_level = true
	boss.add_child(self)
	global_position = at
	set_circle(at, radius, -1.0)
	activate()
	lead = boss.lead_rat()
	if pace < 1.0:
		lead.slow_ground.append(self)
	if token == "net_open":
		sim = boss.colony.sim
		sim.set_net(get_instance_id(), at, radius)
	if boss.figure and not token.is_empty():
		var prop := Marks.thrown(self, token, 1.6 if trap else 1.0)
		prop.global_position = at + Vector3.UP * (0.32 if trap else 0.0)
	var light: Light = boss.get_parent().church.light
	if light:
		patch = light.open(Light.ROUND, at, Vector3.RIGHT, Vector2(radius, 0.0))
		patch.cut().burn()
		if patch.ink:
			set_meta(&"own_mark", true)


func step(delta: float, boss) -> bool:
	left -= delta
	if left <= 0.00001:
		return true
	if trap:
		if lead.can_take_hit() and danger_contains(lead.position):
			lead.hit(1.0, danger_center, boss.kind, boss)
		# Only scan the Colony for a victim when the spatial query finds one.
		elif not boss.colony.sim.nearest_follower(danger_center, danger_radius).is_finite():
			return false
		elif not Impact.pin(boss.colony, danger_center, danger_radius, 1.0):
			return false
		Vfx.play(get_tree(), &"trap_snap", danger_center)
		Impact.land(lead, danger_center, 0.18)
		return true
	if not sim:
		pulse -= delta
		if pulse <= 0.0:
			pulse = 0.75
			boss.colony.kill_followers_in_circle(danger_center, danger_radius)
			if danger_contains(lead.position):
				lead.hit(1.0, danger_center, boss.kind, boss)
	return false


func retire() -> void:
	if sim:
		sim.set_net(get_instance_id(), danger_center, 0.0)
	if is_instance_valid(lead):
		lead.slow_ground.erase(self)
	if patch:
		patch.close()
	hide()
	super()
