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
## What lies there (throw_meshes.gd), its drawings in turn and the size it was cut for.
const ART := {
	"trap": [["jaws_wait0", "jaws_wait1"], 1.7, 2.0],
	"net_open": [["net_laid"], 2.45, 0.0],
	"vitriol": [["vitriol0", "vitriol1", "vitriol2"], 2.0, 4.0],
}
var prop: Marks.Token
var frames: Array = []
## Drawings a second it boils at, and how large it lies.
var boil := 0.0
var size := 1.0
var clock := 0.0
var shown := 0
var snapped := false
var _boss: Node3D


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
	_boss = boss
	if boss.figure and ART.has(token):
		# Lying where it landed, as large as its place, for the whole of its time.
		frames = ART[token][0]
		size = radius / float(ART[token][1])
		boil = float(ART[token][2])
		prop = Marks.thrown(self, frames[0], size)
		prop.global_position = at + Vector3.UP * 0.02
		_draw()
	elif boss.figure and not token.is_empty():
		var thrown := Marks.thrown(self, token, 1.6 if trap else 1.0)
		thrown.global_position = at + Vector3.UP * (0.32 if trap else 0.0)
	var light: Light = boss.get_parent().church.light
	if light:
		patch = light.open(Light.ROUND, at, Vector3.RIGHT, Vector2(radius, 0.0))
		patch.cut().burn()
		if patch.ink:
			set_meta(&"own_mark", true)


func step(delta: float, boss) -> bool:
	left -= delta
	clock += delta
	if prop:
		_draw()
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
		snapped = true
		return true
	if not sim:
		pulse -= delta
		if pulse <= 0.0:
			pulse = 0.75
			boss.colony.kill_followers_in_circle(danger_center, danger_radius)
			if danger_contains(lead.position):
				lead.hit(1.0, danger_center, boss.kind, boss)
	return false


## Down with a jolt on the drawing it lands, then its boil.
func _draw() -> void:
	prop.scale = Vector3(1.08, 0.86, 1.08) * size if clock < 1.0 / 12.0 else Vector3.ONE * size
	var f := int(clock * boil) % frames.size()
	if f != shown:
		shown = f
		Marks.redraw(prop, frames[f])


func retire() -> void:
	if snapped and is_instance_valid(prop) and is_instance_valid(_boss):
		# The jaws stay shut on what they caught a moment after the place is gone.
		prop.reparent(_boss)
		Marks.redraw(prop, "jaws_shut")
		prop.scale = Vector3(1.1, 0.84, 1.1) * size
		var held := prop.create_tween()
		held.tween_property(prop, "scale", Vector3.ONE * size, 1.0 / 12.0)
		held.tween_interval(1.4)
		held.tween_callback(prop.queue_free)
		prop = null
	if sim:
		sim.set_net(get_instance_id(), danger_center, 0.0)
	if is_instance_valid(lead):
		lead.slow_ground.erase(self)
	if patch:
		patch.close()
	hide()
	super()
