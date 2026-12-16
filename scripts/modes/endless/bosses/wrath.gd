extends "res://scripts/modes/endless/bosses/pits_hunt.gd"
## Only the cursed copy fights. Powers keep their original marks and clocks.
const Lead := preload("res://scripts/modes/endless/lead_figure.gd")
const Crow := preload("res://scripts/modes/endless/great_crow.gd")
const Sludge := preload("res://scripts/modes/endless/bosses/sludge.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const CopyCut := preload("res://scripts/modes/endless/bosses/wrath_meshes.gd")
var swarm := Sludge.new()
var copy: Copy
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Lane := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const Titan := preload("res://scripts/modes/endless/titan.gd")
const Glutton := preload("res://scripts/modes/endless/glutton.gd")
const BURST_RADIUS := 5.0 * 0.80 * 1.02 # Great Bubo at stage zero, girth one
const Limb := preload("res://scripts/modes/endless/great_limb.gd")
const Beasts := preload("res://scripts/modes/endless/beast_figures.gd")
const Wyrm := preload("res://scripts/modes/endless/bone_wyrm.gd")
const Rider := preload("res://scripts/modes/endless/pale_rider.gd")
const BossFigure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const WRATH_MULT := 1.25
const DAMAGE := 1.35 * WRATH_MULT # Lead Rat.hit applies Area and Vigilance
const WIDTH := {"rat_wheel": 2.45, "great_crow": 3.0, "tide": 3.5, "drowned": 1.65, "danse": 2.65, "rat_king": 5.8,
	"wyrm": 1.2, "rider": Rider.HALF}
const POUNCE := Glutton.Poses.MOVES.pounce
const SLAM := (Limb.REAR_UP + Limb.REAR_HOLD + Limb.FALL) * Limb.FRAME

const NEW_MOVES := {
	"great_crow": ["stoop_sun", "drop"], "tide": ["undertow", "drag"],
	"great_bubo": ["spatter"], "danse": ["ring", "close"], "maw": ["bellow"],
	"drowned": ["sweep"], "rat_wheel": ["bound", "leap"], "rat_king": ["crush", "fall"],
	"wyrm": ["wide", "gout"], "rider": ["reap", "ring"],
}
const LEAP := 0.3
const DROP := 2.0 / 12.0
const SPIT := 1.0
const ORBIT := 3.2
const RIDE_IN := 5.0 / 12.0
const SWEEP_HALF := 0.7
const BREATH_HALF := 0.6
var special := false
var _ordinary := 0
var _missed := false
var _cut_lead := false
var _radial: Vector3

var arms: Node
var start: Vector3
var finish: Vector3
var herd: Titan
var slam: Slam
## The boss star stands over the copy and grows as each blow begins.
var _badge := MeshInstance3D.new()
var _badge_from := -100
const BADGE_PX := 56.0            # steady, at 1080p: the star's long arm across, about 60 px
const BADGE_SPAN := 0.8           # metres the star reads across at scale one (figure.gd _star), as filmed
## A bite throws it back for four drawings, as the Lead Rat's own flinch (lead_rat.gd).
const FLINCH := [1.0, 0.8, 0.45, 0.15]
const FLINCH_AGAIN := 0.47
## The Wheel rolls by the ground it covers (metres a turn), and winds back in its tell.
const WHEEL_TURN := 6.1
## The Drowned God's own limb, the king's girth, and how long it lies where it fell.
const LIMB_GIRTH := 1.12
const LIMB_LIE := 12
## The Round and playground keep calling show_form through the fall.
var falls := false
var _struck_at := -100.0


## Let the Drowned God's limb run its own rise, hang, slam and recovery.
## The hunt resolves its one hit at the strike drawing, without aftershocks.
class Slam extends RefCounted:
	var limb := Limb.new()

	func broke_out(_arm) -> void:
		pass

	func struck(_arm) -> void:
		pass

	func swept(_arm, _yaw, _side) -> void:
		pass

	func shook(_arm, _beat) -> void:
		pass


## The tar copy as drawn (wrath_meshes.gd): its body in one drawing, and its Patron's sign
## hung where that drawing marks its place. Laid on its feast when it has fallen (feast.gd),
## where it is shown half eaten.
class Copy extends Node3D:
	var body := MeshInstance3D.new()
	var signs: Array[MeshInstance3D] = []
	var places: Array = []
	var patron := ""
	var _down := false

	func _init(of: String) -> void:
		patron = of
		name = "TarCopy"
		top_level = true
		body.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(body)
		places = CopyCut.SIGNS.get(of, [])
		for p in places.size():
			var sign := MeshInstance3D.new()
			sign.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(sign)
			signs.append(sign)

	## Its inks over the swarm, as a hunter's are (figure.gd setup).
	static func ink() -> void:
		Foundry.now("wrath", "walk0")
		Foundry.each("wrath", "lift", Layers.THREAT)
		Foundry.each("wrath", "window_radius", 0.0)
		Foundry.each("wrath", "print_from", 0.0)
		# Printed flat, as the Lead Rat is: a black mass, never shaded grey.
		Foundry.each("wrath", "flat_tones", true)

	## A drawing of the body, and the sign at rest or as its power leaves it (`out`).
	func show_drawing(key: String, out: bool) -> void:
		Foundry.turn()
		Foundry.pigment("wrath")
		var mesh := Foundry.drawing("wrath", key)
		if mesh == null:
			return
		body.mesh = mesh
		for i in signs.size():
			var place: String = places[i]
			var art := Foundry.drawing("wrath", "sign_%s_%s%s" % [patron, place, "_out" if out else ""])
			signs[i].visible = art != null and art.get_surface_count() > 0
			if signs[i].visible:
				signs[i].mesh = art
				signs[i].transform = mesh.get_meta("anchor_" + place, Transform3D.IDENTITY)

	## Lying where it fell: no longer over the swarm, nor edged as one that fights.
	func ground() -> void:
		if _down or body.mesh == null:
			return
		_down = true
		for part: MeshInstance3D in [body] + signs:
			part.set_instance_shader_parameter(&"lift_scale", 0.0)
			part.set_instance_shader_parameter(&"edged", 0.0)

	## What is left of it on the feast (feast.gd halve()): its power gone out of it.
	func lie(action: String) -> void:
		if not CopyCut.POSES.has(action):
			return
		var mesh := Foundry.now("wrath", action)
		if mesh:
			body.mesh = mesh
			for sign in signs:
				sign.visible = false


func _build() -> void:
	arms = get_parent().effects.arms
	_badge.mesh = BossFigure._star()
	var badge_ink: StandardMaterial3D = _badge.mesh.surface_get_material(0).duplicate()
	badge_ink.billboard_keep_scale = true    # a billboard drops the node's scale otherwise
	# Printed after the page pass, over the finished picture, as the danger marks are
	# (vfx_layers.gd): an opaque star under the page would be printed over as paper.
	badge_ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	badge_ink.render_priority = Layers.TELEGRAPH + 1    # over its own danger mark, as the bosses' glint is
	_badge.material_override = badge_ink
	_badge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_badge.top_level = true
	_badge.visible = false
	add_child(_badge)
	arms.active = true
	colony = arms.effects.colony
	aim(arms.lead.position)
	action = "entrance"
	copy = Copy.new(kind)
	add_child(copy)
	if DisplayServer.get_name() != "headless":
		Copy.ink()
	swarm.spawn(self, get_parent(), arms.lead)
	match kind:
		"danse":
			herd = Titan.new()
			add_child(herd)
			herd.setup(arms)
		"drowned":
			slam = Slam.new()
			slam.limb.owner = slam
			slam.limb.lying = LIMB_LIE
			slam.limb.rise(arms.limbs, position, atan2(heading.x, heading.z), LIMB_GIRTH, 10.0)


func _tower() -> void:
	crown = 5.0
	infection.ward_left = duration
	raid.setup(get_parent(), self, kind, infection, get_parent().hunts + 1)
	# No Exterminator-specific Ward puzzle. Scaling the rate cap scales time
	# to 100% by the same factor at every Bite rate, even at saturation.
	infection.ward_at.clear()
	raid.pace /= WRATH_MULT
	raid.tune()


func advance(lead: Node3D) -> void:
	match action:
		"rest":
			# The Undertow must start where the break stopped, before any pursuit.
			if _missed:
				if playground_turn.is_valid():
					playground_turn.call(self)
					_missed = false
					return
				if _ordinary >= 2:
					_undertow()
					return
			enter("walk", 0.35)
		"entrance":
			enter("walk", 0.35)
		"walk":
			begin_turn(lead)
		"drop", "fall":
			smash(zone)
			position = finish
			Impact.boom(colony, finish, zone.danger_radius, zone.danger_radius, 8.0, DAMAGE, -1, true, "impact", self)
			enter("rest", 1.75, true)
		"spatter":
			var centres := PackedVector3Array()
			for spot in landings:
				smash(spot)
				centres.append(spot.danger_center)
			colony.kill_followers_in_circles(centres, landings[0].danger_radius)
			if landings.any(func(z: DangerZone): return z.danger_contains(lead.position)):
				lead.hit(DAMAGE, start, title, self)
			land(lead, finish, 0.32, heading)
			enter("rest", 1.75, true)
		"leap":
			var spot: DangerZone = landings.pop_front()
			smash(spot)
			position = spot.danger_center
			Impact.boom(colony, position, spot.danger_radius, spot.danger_radius, 8.0, DAMAGE, -1, true, "impact", self)
			spot.retire()
			if landings.is_empty():
				enter("rest", 1.75, true)
			else:
				start = position
				enter("leap", LEAP, false, true)
		"ring":
			if kind == "danse":
				smash(zone)
				colony.kill_followers_where(zone.danger_contains)
				if zone.danger_contains(lead.position):
					lead.hit(DAMAGE, finish, title, self)
				land(lead, finish, 0.36, heading)
				zone.patch.burn()
				enter("close", 1.75, true)
			else:
				enter("rest", 1.75, true)
		"close":
			enter("walk", 0.35)
		"reap":
			_cut_lead = false
			zone.patch.burn()
			enter("ring", 1.0, false, true)
			land(lead, position, 0.32, heading)
		"wide":
			_cut_lead = false
			enter("gout", Wyrm.GOUT / 12.0, false, true)
			land(lead, zone.danger_center + heading * 4.0, 0.34, heading)
		"gout":
			enter("rest", 1.75, true)
		"bellow", "sweep":
			smash(zone)
			Impact.sweep(colony, start, zone.danger_radius, zone.danger_radius, 8.0, DAMAGE, heading, zone.arc_half, true, "impact", self)
			if action == "sweep":
				enter("swept", Limb.SWEEP_OVER * Limb.FRAME)
			else:
				enter("rest", 1.75, true)
		"swept":
			# Use the slam's lying and haul drawings at the far end of the sweep.
			if slam.limb.limb:
				slam.limb.slam(atan2(heading.x, heading.z) + SWEEP_HALF)
				slam.limb.t = SLAM
				slam.limb.drawing = Limb.REAR_UP + Limb.REAR_HOLD + Limb.FALL - 1
				slam.limb.tick(0.0, age)
			enter("rest", 1.75, true)
		"undertow":
			enter("drag", 0.72, false, true)
		"pounce", "burst":
			smash(zone)
			if kind == "maw":
				position = finish
			else:
				Vfx.play(get_tree(), &"enemy_rupture", start, Vector3.ZERO, zone.danger_radius)
			Impact.boom(colony, zone.danger_center, zone.danger_radius, zone.danger_radius, 8.0, DAMAGE, -1, true, "impact", self)
			enter("rest", 1.75, true)
		"warn":
			if kind == "drowned":
				(zone as Lane).cross_front(self, lead, start, finish, DAMAGE, title)
				land(lead, focus, 0.30, heading)
				enter("rest", 1.75, true)
			else:
				var run := 0.72
				if kind == "rat_wheel":
					run = start.distance_to(finish) / 13.0
				elif kind == "great_crow":
					run = arms.prepare_form(kind).god._dive_dur
				elif kind == "rat_king":
					run = arms.giants.SPIN
				elif kind == "wyrm":
					run = Wyrm.GOUT / 12.0
				elif kind == "rider":
					run = start.distance_to(finish) / Rider.SPEED
				enter("rush", run, false, true)
		"rush", "drag":
			_missed = kind == "tide" and action == "rush" and not zone.hit
			land(lead, finish, 0.28, heading)
			enter("rest", 1.75, true)


## Only a committed mark counts. The playground can ask for either turn but a
## return wave still needs a missed break, even if it must play that break first.
func begin_turn(lead: Node3D, request := "") -> void:
	var forced: bool = request in NEW_MOVES[kind]
	if forced and kind == "tide" and _missed:
		_undertow()
		return
	_missed = false
	aim(lead.global_position)
	start = flat(position)
	finish = focus
	special = false
	if forced or (request.is_empty() and _ordinary >= 2):
		if _new_turn(flat(lead.global_position)):
			special = true
			_ordinary = 0
			beat_count += 1
			return
		if forced and kind != "tide":
			enter("walk", 0.18)
			if kind == "wyrm":
				playground_in_range(Wyrm.JAW + 7.0, Wyrm.JAW + 0.2)
			return
		aim(lead.global_position)
		finish = focus
	if flat_dist(position, focus) > attack_reach() or not _clear(position, focus):
		enter("walk", 0.18)
		return
	if kind == "maw":
		enter("pounce", 1.2)
		circle(focus, 2.65)
	elif kind == "great_bubo":
		enter("burst", 1.35)
		circle(start, BURST_RADIUS)
	else:
		_warn_lane()
		if action == "walk":
			return
	_ordinary += 1
	beat_count += 1


func _new_turn(target: Vector3) -> bool:
	var gap := start.distance_to(target)
	if kind == "tide" or gap > 9.0 or not _clear(start, target):
		return false
	finish = target
	if gap > 0.01:
		heading = start.direction_to(target)
	match kind:
		"great_crow":
			enter("stoop_sun", 1.6)
			circle(finish, 3.0)
		"great_bubo":
			enter("spatter", 1.5)
			for k in [0, -1, 1]:
				mark_landing(finish + heading.cross(Vector3.UP) * (3.0 * k), 1.8)
		"danse":
			enter("ring", 1.6)
			return _ring(1.2, 4.0)
		"maw":
			if gap > 6.0:
				return false
			enter("bellow", 1.35)
			arc(6.0, 0.55)
		"drowned":
			if not slam.limb.limb:
				return false
			enter("sweep", 1.2)
			arc(9.0, SWEEP_HALF)
			slam.limb.limb.length = zone.danger_radius / 0.92
			slam.limb.sweep(atan2(heading.x, heading.z), SWEEP_HALF / 1.25)
		"rat_wheel":
			var first := clampf(gap - 4.0, 2.0, 4.0)
			if not _clear(start, start + heading * (first + 8.0)):
				return false
			enter("bound", 1.35)
			for k in 3:
				mark_landing(start + heading * (first + 4.0 * k), WIDTH.rat_wheel, k * LEAP)
		"rat_king":
			enter("crush", 1.5)
			circle(finish, 4.0)
		"wyrm":
			if gap > Wyrm.JAW + 7.0 or gap < Wyrm.JAW:
				return false
			enter("wide", 1.5)
			var jaw := start + heading * Wyrm.JAW
			zone = world_zone("Wide", jaw)
			zone.set_meta(&"priority_telegraph", true)
			zone.set_arc(jaw, heading, 7.0, BREATH_HALF, 0.0, duration)
		"rider":
			_radial = -heading
			for i in 12:
				if not _clear(finish, finish + _radial.rotated(Vector3.UP, i * TAU / 12.0) * ORBIT):
					return false
			enter("reap", 1.5)
			return _ring(2.0, 4.4)
	return true


func _light_mgr() -> Node:
	return get_parent().church.light


func _ring(inner: float, outer: float) -> bool:
	zone = HarbourMark.new().ring(self, inner, outer)
	if not zone:
		return false
	zone.set_circle(finish, outer, duration)
	zone.global_position = finish
	zone.patch.put(finish)
	return true


func _undertow() -> void:
	_missed = false
	special = true
	_ordinary = 0
	beat_count += 1
	var back := start
	start = finish
	finish = back
	heading = -heading
	enter("undertow", 1.35)
	_mark_lane()


func _warn_lane() -> void:
	# Leave room beyond the Lead Rat to dodge a charge, stopping at a wall.
	for i in 8:
		var next := finish + heading * 0.5
		if not _clear(start, next):
			break
		finish = next
	if start.distance_to(finish) < 0.1:
		enter("walk", 0.25)
		return
	enter("warn", SLAM if kind == "drowned" else 1.35)
	_mark_lane()


func _mark_lane() -> void:
	var lane := Lane.new()
	lane.start = start
	lane.finish = finish
	lane.direction = heading
	lane.mark(self, WIDTH[kind], duration)
	zone = lane
	if slam and slam.limb.limb:
		slam.limb.limb.root = start
		slam.limb.limb.length = start.distance_to(finish) / 0.92
		slam.limb.slam(zone.global_rotation.y)


func during(delta: float, lead: Node3D) -> void:
	if slam and slam.limb.limb:
		slam.limb.limb.root = position
		# Hold the last rise until the actual end of the tell. The first
		# swept drawing coincides with the single arc hit, never an aftershock.
		if action == "sweep":
			var raised := Limb.SWEEP_BACK * Limb.FRAME
			var to := raised if delta >= remaining else minf(raised - 0.001, slam.limb.t + delta)
			slam.limb.tick(to - slam.limb.t, age)
		elif action != "swept" or delta < remaining:
			slam.limb.tick(delta, age)
	swarm.step(delta, self, lead)
	if action == "pounce":
		var air: Array = POUNCE.air
		var leap: float = (remaining - delta) / (Glutton.FRAME * (air[1] - air[0]))
		position = start.lerp(finish, clampf(1.0 - leap, 0.0, 1.0))
	var left := maxf(0.0, remaining - delta)
	var t := duration - left
	if action == "stoop_sun" and left <= DROP:
		action = "drop"
	elif action == "crush" and left <= 0.25:
		action = "fall"
	elif action == "bound" and left <= LEAP:
		action = "leap"
	if action == "drop":
		position = start.lerp(finish, 1.0 - left / DROP)
	elif action == "fall":
		position = start.lerp(finish, 1.0 - left / 0.25)
	elif action == "leap":
		position = start.lerp(landings[0].danger_center, 1.0 - left / LEAP)
	elif action == "spatter" and t >= SPIT:
		_spit((t - SPIT) / (duration - SPIT))
	elif action == "reap":
		var rim := finish + _radial * ORBIT
		position = start.lerp(rim, minf(t / RIDE_IN, 1.0))
		Squares.crush(get_parent(), position, 1.0)
		heading = start.direction_to(rim) if t < RIDE_IN and not start.is_equal_approx(rim) else _radial.cross(Vector3.UP)
	if action == "reap" or (action == "ring" and kind == "danse"):
		zone.warn(t / duration)
	for i in landings.size():
		landings[i].danger_time_left = maxf(0.01, left + (0.0 if action == "spatter" else i * LEAP))
	if action == "gout" or (action == "ring" and kind == "rider"):
		_cross_turn(lead, 1.0 - remaining / duration, t / duration)
		return
	if action in ["warn", "undertow"] or (action == "rush" and _progress(left) <= 0):
		(zone as Lane).last_lead = (zone as Lane).nearest(lead)
	if action not in ["rush", "drag"]:
		return
	var before := _progress(remaining)
	var after := _progress(remaining - delta)
	if after <= before:
		return
	var a := start.lerp(finish, before)
	var b := start.lerp(finish, after)
	if kind not in ["danse", "wyrm"]: # The Young and the gout travel alone.
		position = b
	if kind in ["great_crow", "rider", "rat_wheel", "rat_king", "tide"]:
		(zone as Lane).trail.follow(zone, lead, start, finish, b, WIDTH[kind], 0.18)
	var health: float = lead.health
	(zone as Lane).cross_front(self, lead, a, b, DAMAGE, title)
	if action == "drag" and lead.health < health:
		lead.knockback(lead.global_position - heading, Impact.LEAD_THROW)


func _spit(u: float) -> void:
	if not arms.figures or not Marks.Tokens.POSES.has("sore") or not Marks.Tokens.ASKED.has("sore"):
		return
	for i in landings.size():
		if i >= flights.size():
			flights.append(Marks.thrown(self, "sore", 1.8))
		# It comes down whole on its mark, its lowest lobe at the street, not sunk into it.
		flights[i].global_position = Marks.toss(start + Vector3.UP * 1.6, landings[i].danger_center + Vector3.UP * 0.55, u, 3.8)
		# Each tumbles half over as it flies, the middle one one way and the outer two the
		# other, turning about its own face so that its heart stays turned to the page.
		var lean := float(Marks.Tokens.LEANS["sore"])
		flights[i].global_basis = Basis(Vector3(0.0, sin(lean), cos(lean)), PI * u * (1.0 if i == 0 else -1.0)).scaled(Vector3.ONE * 1.8)


## Only the angle crossed this tick bites. The locked mark owns the inner and
## outer limits, including the safe middle of the Rider's circuit.
func _cross_turn(lead: Node3D, before: float, after: float) -> void:
	if after <= before:
		return
	var riding := kind == "rider"
	# Clockwise puts the Rider's right hand on the inside of the ring.
	var span := -TAU if riding else 2.0 * BREATH_HALF
	var first := _radial if riding else heading.rotated(Vector3.UP, -BREATH_HALF)
	if riding:
		var spoke := first.rotated(Vector3.UP, span * after)
		position = finish + spoke * ORBIT
		Squares.crush(get_parent(), position, 1.0)
		heading = spoke.cross(Vector3.UP)
		if floori(after * 12.0) != floori(before * 12.0):
			Vfx.play(get_tree(), &"ward_swing", position, heading, 1.2, 0.0, 0.12)
	var mid := first.rotated(Vector3.UP, span * (before + after) * 0.5)
	var half := absf(span) * (after - before) * 0.5
	var inside := func(p: Vector3) -> bool:
		return zone.danger_contains(p) and DangerZone.arc_contains(zone.danger_center, mid, zone.danger_radius, half, 0.0, p)
	Squares.fell(get_parent(), inside, zone.danger_center, zone.danger_radius)
	if riding:
		colony.kill_followers_where(inside)
	else:
		colony.kill_followers_in_arc(zone.danger_center, mid, zone.danger_radius, half, 0.0)
	if not _cut_lead and inside.call(lead.position) and lead.can_take_hit():
		_cut_lead = true
		lead.hit(DAMAGE, zone.danger_center, title, self)


func time_until_impact() -> float:
	return 0.01 if action in ["rush", "drag", "gout"] or (action == "ring" and kind == "rider") else remaining


func _progress(left: float) -> float:
	var u := clampf(1.0 - left / duration, 0.0, 1.0)
	if kind == "great_crow":
		return maxf(0.0, (u - Crow.DIVE_DROP_SHARE) / (1.0 - Crow.DIVE_DROP_SHARE))
	return u


func copy_pose(n: int) -> String:
	match action:
		"death": return "fall"
		"rush", "drag", "gout", "drop", "fall", "swept":
			return "roll" if kind == "rat_wheel" else "lunge"
		"leap":
			return "slam" if n == 0 and landings.size() < 3 else "roll"
		"ring":
			return "lunge" if kind == "rider" else "rear"
		"pounce":
			return "lunge" if position != start else "gather"
		"spatter":
			return "lunge" if duration - remaining >= SPIT else "rear"
		"rest", "close":
			if n < 3:
				return "slam"
		"warn", "wide", "reap", "stoop_sun", "burst", "crush", "sweep", "bellow", "undertow":
			return "rear" if n >= 3 else "gather"
	if _flinch() > 0.0:
		return "flinch"
	return "walk" if action == "walk" else "gather"


func show_form(delta: float) -> void:
	swarm.draw(delta)
	var u := 1.0 - remaining / duration
	var drawing := floori(arms.clock * 12.0)
	var n := floori((duration - remaining) * 12.0)
	_show_badge(drawing)
	var pose := copy_pose(n)
	var face := heading
	var at := position - heading * (0.45 * _flinch())
	var tilt := Vector3.ZERO
	match pose:
		"rear": tilt.x = 0.14     # the drawing rears; a little more for the page
		"slam": tilt.x = -0.22
		"lunge": at += heading * 0.34
		"roll":
			var travel := start.distance_to(position)
			tilt.x = -TAU * (travel / WHEEL_TURN if action == "rush" else 1.0 - remaining / LEAP)
			at.y += _wheel_height() + 0.54 * (1.0 - cos(tilt.x))
		"fall":
			tilt.z = minf(1.0, n / 7.0) * 2.2
			at.y += 0.45
	if action == "fall":
		at.y += sin(PI * remaining / 0.25) * 1.5
	elif action == "drop":
		at.y += 2.0 * sin(PI * remaining / DROP)
	elif kind == "great_crow" and action == "rush":
		at.y += 1.8 * sin(PI * minf(1.0, u / Crow.DIVE_DROP_SHARE))
	elif kind == "rat_king" and action == "rush":
		face = heading.rotated(Vector3.UP, TAU * u)
	match kind:
		"wyrm":
			if action == "wide":
				face = heading.rotated(Vector3.UP, -BREATH_HALF)
			elif action in ["gout", "rush"]:
				var wide := action == "gout"
				var frame := mini(n, Wyrm.GOUT - 1)
				if wide:
					face = heading.rotated(Vector3.UP, BREATH_HALF * (2.0 * frame / (Wyrm.GOUT - 1) - 1.0))
				var jaw := start + face * Wyrm.JAW
				var tip := zone.danger_center + face * zone.danger_radius if wide else finish
				Beasts.gout(arms.figures, jaw, jaw.direction_to(tip), jaw.distance_to(tip), wide, frame, Wyrm.GOUT, true)
		"danse":
			if action in ["ring", "close"]:
				var gathered := action == "ring"
				var out := minf(1.0, u * 3.0) if gathered else 1.0 - smoothstep(0.1, 0.85, u)
				var radius := 3.6 if gathered else 1.6
				for k in 6:
					var spoke := heading.rotated(Vector3.UP, TAU * k / 6.0 + (u if gathered else 1.0))
					herd._draw_herd(k, start.lerp(finish + spoke * radius, out), age, 1.1, drawing, gathered and out >= 1.0, true)
			elif action in ["warn", "rush"]:
				var front := start.lerp(finish, u if action == "rush" else 0.0)
				for k in 3:
					herd._draw_herd(k, front + heading.cross(Vector3.UP) * (k - 1) * 1.8, age, 1.1, drawing, action == "warn", true)
	if DisplayServer.get_name() == "headless" or copy == null or copy.get_parent() != self:
		return
	# Its own drawings (wrath_meshes.gd): the holds boil, every other pair of drawings.
	var key := "walk%d" % (drawing % 4) if pose == "walk" else pose
	if pose in ["gather", "rear"] and (drawing / 2) % 2 == 1:
		key += "_boil"
	# The sign as its power leaves it: through the Patron's own blows, as the star twinkles.
	var out: bool = not is_beaten and (action in ["warn", "rush"] or action in NEW_MOVES[kind])
	copy.show_drawing(key, out)
	Foundry.rim("wrath", Foundry.Knife.RED if _flinch() > 0.0 and not is_beaten else Foundry.Figures.BONE)
	var size: Vector3 = arms.lead._model.root.scale * Lead.SCALE * 1.5
	var basis := Basis(Vector3.UP, atan2(-face.x, -face.z)) * Basis.from_euler(tilt)
	copy.global_transform = Transform3D(basis.scaled(size), at)


func _wheel_height() -> float:
	if action == "leap":
		return 1.2 * sin(PI * remaining / LEAP)
	return 0.0


func _flinch() -> float:
	var k := floori((age - _struck_at) * 12.0)
	return FLINCH[k] if k >= 0 and k < FLINCH.size() else 0.0


func _on_bitten(chunk: float) -> void:
	super(chunk)
	if not is_beaten and age - _struck_at > FLINCH_AGAIN:
		_struck_at = age


## Steady and small while it hunts; the bosses' twinkle when it warns and when it strikes.
## Sized on the screen, about 56 px at 1080p steady, at any view.
func _show_badge(tick: int) -> void:
	if is_beaten:
		_badge.visible = false
		return
	if (action in ["warn", "rush"] or action in NEW_MOVES[kind]) and tick - _badge_from >= BossFigure.TWINKLE_AGAIN:
		_badge_from = tick
	var f := tick - _badge_from
	var size := 1.0 if f >= BossFigure.TWINKLE.size() else 1.0 + 1.2 * float(BossFigure.TWINKLE[f])
	var cam := get_viewport().get_camera_3d()
	var at := global_position + Vector3.UP * 2.6
	if cam and not cam.is_position_behind(at):
		var per_metre := cam.unproject_position(at).distance_to(cam.unproject_position(at + cam.global_basis.x))
		var tall := get_viewport().get_visible_rect().size.y
		size *= BADGE_PX * tall / 1080.0 / maxf(1.0, per_metre * BADGE_SPAN)
	_badge.visible = true
	_badge.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at)


func _on_beaten() -> void:
	super()
	_badge.visible = false
	if slam and slam.limb.limb:
		slam.limb.sink()
	swarm.melt(arms.lead)


func _finish_fall() -> void:
	if falls and is_instance_valid(feast) and copy:
		copy.ground()
		feast.lay(copy)
	_release()
	super()


func depart() -> void:
	is_beaten = true
	set_physics_process(false)
	remove_from_group("townsfolk")
	clear_zone()
	_release()
	queue_free()


func _exit_tree() -> void:
	if is_instance_valid(arms) and is_instance_valid(arms.lead):
		swarm.melt(arms.lead)
	if slam:
		slam.limb.owner = null
	super()


func _release() -> void:
	_badge.visible = false
	swarm.melt(arms.lead)
	if slam:
		slam.limb.end()
		slam.limb.owner = null
		slam = null
