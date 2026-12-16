extends RefCounted
## A short sequence of locked tells, interleaved with each hunter's usual turns.
## The hunt owns the clock, so the Hourglass, Ward and death also stop the blows.
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Charge := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Impact := preload("res://scripts/game/impact.gd")
## The Executioner's slash lands this long after his run stops: the axe he
## dragged comes round from behind in the same motion (the user's ask of
## 2026-12-15: one attack, not a run and then a slash).
const SLASH_LAG := 0.08
# Range to begin, casting pose, recovery pose.
const TURNS := {
	"catcher": [10.0, "fling", "fling_rest"],
	"doctor": [14.0, "dose", "dose_rest"],
	"piper": [16.0, "chord", "chord_rest"],
	"executioner": [8.5, "dash", "stuck"],
	"quarantine_master": [16.0, "mark_pen", "recover"],
	"net_caster": [16.5, "cast_throw", "recover"],
	"gravedigger_captain": [13.0, "mark_dig", "recover"],
	"bone_burner": [19.0, "hurl_bone", "recover"],
	"field_burner": [16.0, "brands", "brands_rest"],
	"mother_of_cats": [16.0, "rakes", "rakes_rest"],
	"rat_knotter": [9.5, "great_swing", "great_rest"],
}


class Wave:
	var delay: float
	var warn: float
	var points: PackedVector3Array
	var radius: float
	var token: String
	var effect: StringName
	var track := false
	var dir := Vector3.ZERO
	var half := 0.0
	var zones: Array[DangerZone] = []
	var art: Array[Node3D] = []
	var launched_from: Vector3

	func clear() -> void:
		for zone in zones:
			if is_instance_valid(zone):
				zone.retire()
		for prop in art:
			if is_instance_valid(prop):
				prop.hide()
				prop.queue_free()
		zones.clear()
		art.clear()


var lane: Charge
var waves: Array[Wave] = []
var elapsed := 0.0
var length := 0.0
var hit := false


func _wave(delay: float, warn: float, points: PackedVector3Array, radius: float, token: String, effect: StringName) -> Wave:
	var w := Wave.new()
	w.delay = delay
	w.warn = warn
	w.points = points
	w.radius = radius
	w.token = token
	w.effect = effect
	waves.append(w)
	length = maxf(length, delay + warn)
	return w


func prepare(boss, lead: Node3D) -> bool:
	boss.aim(boss.defence.target(lead.global_position))
	var at: Vector3 = boss.focus
	var origin: Vector3 = boss.flat(boss.global_position)
	var dir: Vector3 = boss.heading
	var side := dir.cross(Vector3.UP)
	match boss.kind:
		"executioner":
			lane = Charge.new()
			if not lane.prepare(boss):
				lane.free()
				lane = null
				return false
			# On forward out of the run, the dragged axe brought round from behind
			# (the user's asks of 2026-12-14 and 15). Marked with the lane, once
			# he is down from the hop, as one mark: a lane ending in a fan.
			var slash := _wave(Charge.HOP_TO, Charge.DRAW - Charge.HOP_TO + Charge.RUN + SLASH_LAG, [lane.finish], 5.3, "", &"cleave")
			slash.dir = lane.direction
			slash.half = 1.48
		"doctor":
			# Four snapshots, never a homing flask after the mark appears.
			for i in 4:
				_wave(i * 0.46, 1.18, [at], 2.15, "bottle", &"herb").track = true
		"catcher":
			var jaws := PackedVector3Array()
			for i in range(-2, 3):
				jaws.append(at + side * (i * 2.8) - dir * (i * i * 0.7))
			_wave(0.0, 1.48, jaws, 1.7, "trap", &"trap_snap")
		"piper":
			# A broken chord. Slip between the strokes or follow the first.
			for i in 3:
				var note := _wave(i * 0.55, 1.35, [origin], 16.5, "note", &"stomp")
				note.dir = dir.rotated(Vector3.UP, (i - 1) * 0.74)
				note.half = 0.265
		"quarantine_master":
			var posts := PackedVector3Array()
			for i in range(-3, 4):
				if i != 1:
					posts.append(at + side * (i * 3.2))
			_wave(0.0, 1.6, posts, 1.75, "post", &"topple")
		"net_caster":
			# The middle is safe; the four weights land in opposing pairs.
			for i in 2:
				var arm := (side if i == 0 else dir) * 3.4
				_wave(i * 0.55, 1.3, [at - arm, at + arm], 2.45, "net_fly", &"stomp")
		"gravedigger_captain":
			for i in 6:
				_wave(i * 0.24, 1.2, [at + dir * ((i - 2) * 2.6)], 1.8, "splinter", &"topple")
		"bone_burner":
			var ring := PackedVector3Array()
			for i in 5:
				ring.append(at + dir.rotated(Vector3.UP, TAU * i / 5.0) * 4.4)
			_wave(0.0, 1.35, ring, 2.05, "bone", &"enemy_flame")
			_wave(1.0, 1.5, [at], 2.85, "bone", &"enemy_flame")
		"field_burner":
			for row in 2:
				var line := PackedVector3Array()
				for i in range(-2, 3):
					if i != 1 - row * 2:
						line.append(at + side * (i * 3.35) + dir * (row * 3.9 + i * 0.65))
				_wave(row * 0.95, 1.5, line, 1.85, "torch_brand", &"enemy_flame")
		"mother_of_cats":
			# Two raking paw prints. The second cuts across the first.
			for i in 2:
				var paw := side.rotated(Vector3.UP, 0.85 if i else -0.85)
				_wave(i * 0.95, 1.25, [at - paw * 2.9, at, at + paw * 2.9], 1.55, "", &"cat_pounce")
		"rat_knotter":
			for i in 2:
				var swing := _wave(i * 1.2, 1.35, [origin], 9.8, "", &"stomp")
				swing.dir = dir if i == 0 else -dir
				swing.half = 1.32
		_:
			return false
	step(boss, lead, 0.0)
	return true


func _show(boss, lead: Node3D, wave: Wave) -> void:
	wave.launched_from = boss.global_position
	if wave.track:
		wave.points[0] = boss.flat(boss.defence.target(lead.global_position))
		boss.aim(wave.points[0])
	if wave.token == "bottle" and boss.figure:
		wave.launched_from = boss.release_flask(true)
	if wave.half > 0.0:
		# Overlapping chord tells must not turn him away from the first blast.
		if boss.kind != "piper" or wave == waves.front():
			boss.heading = wave.dir
		if boss.kind == "piper":
			boss.sound(false)
	for p in wave.points:
		var z: DangerZone = boss.world_zone("Volley", p)
		z.set_meta(&"priority_telegraph", true)
		if wave.half > 0.0:
			z.set_arc(p, wave.dir, wave.radius, wave.half, 0.0, wave.warn)
		else:
			z.set_circle(p, wave.radius, wave.warn)
		wave.zones.append(z)
		# Brands are released from the posed torch after Hunt draws this tick.
		if boss.figure and wave.token not in ["", "torch_brand"]:
			if wave.token == "bone":
				wave.art.append(Marks.thrown(boss, "bone", 1.8 * boss.figure.scale_by, "torch_brand"))
			else:
				wave.art.append(Marks.token(boss, wave.token, Marks.Tokens.ASKED[wave.token]))


func _fall(boss, wave: Wave, t: float) -> void:
	for i in wave.art.size():
		var prop := wave.art[i]
		var at := wave.points[i]
		match wave.token:
			"trap":
				prop.global_position = Marks.toss(wave.launched_from + Vector3.UP * 3.0, at, t, 7.0)
				prop.rotation.z = t * TAU * (1.0 if i % 2 else -1.0)
				prop.scale = Vector3.ONE * 1.6
			"bottle":
				Marks.fly_flask(prop, wave.launched_from, at, t, boss.figure.scale_by)
			"note":
				prop.global_position = at + wave.dir * (0.8 + 14.0 * t) + Vector3.UP * (1.0 + sin(PI * t))
			"splinter":
				prop.global_position = at + Vector3.UP * (0.05 + 1.4 * t * t)
				prop.scale = Vector3.ONE * (0.1 + t) * 1.6
			_:
				prop.global_position = at + Vector3.UP * (0.2 + 8.0 * (1.0 - t * t))
				if wave.token != "post":
					prop.rotation.z = (t - 1.0) * (1.8 if i % 2 else -1.8)


func _strike(boss, lead: Node3D, wave: Wave) -> void:
	if boss.kind == "piper":
		boss.heading = wave.dir
	elif boss.kind == "rat_knotter":
		boss.sweep_trail(wave.points[0], wave.dir, wave.radius, wave.half)
	if boss.colony:
		if wave.half > 0.0:
			boss.colony.kill_followers_in_arc(wave.points[0], wave.dir, wave.radius, wave.half, 0.0)
		else:
			boss.colony.kill_followers_in_circles(wave.points, wave.radius)
	var nearest := wave.points[0]
	for z in wave.zones:
		boss.smash(z)
		if not hit and lead.can_take_hit() and z.danger_contains(lead.damage_point(z.danger_center)):
			hit = true
			lead.hit(1.0, z.danger_center, "executioner_arc" if boss.kind == "executioner" else boss.kind, boss)
		if wave.effect == &"cleave":
			Vfx.play(boss.get_tree(), wave.effect, z.danger_center, wave.dir, wave.radius, wave.half)
		else:
			Vfx.play(boss.get_tree(), wave.effect, z.danger_center, wave.dir, 1.2)
		if lead.global_position.distance_squared_to(z.danger_center) < lead.global_position.distance_squared_to(nearest):
			nearest = z.danger_center
	if wave.half > 0.0:
		nearest += wave.dir * wave.radius * 0.5
		Impact.land(lead, nearest, 0.35, wave.dir)
	else:
		Impact.land(lead, nearest, 0.27 + 0.02 * wave.points.size(), boss.heading)
	if boss.kind != "executioner":
		Impact.jolt(lead, nearest, 0.7)
	wave.clear()


func step(boss, lead: Node3D, delta: float) -> void:
	var last := elapsed
	elapsed += delta
	if lane:
		lane.step(boss, lead, elapsed, last)
		# One attack, one blow: if the run caught the Lead Rat, the slash does not.
		hit = hit or lane.hit
		if elapsed >= Charge.DRAW + Charge.RUN:
			lane.retire()
			lane = null
	for wave in waves:
		if elapsed < wave.delay:
			continue
		if wave.zones.is_empty():
			_show(boss, lead, wave)
		var left := wave.delay + wave.warn - elapsed
		if left <= 0.00001:
			_strike(boss, lead, wave)
		else:
			for z in wave.zones:
				z.danger_time_left = left
			if wave.token != "torch_brand":
				_fall(boss, wave, 1.0 - left / wave.warn)
	while not waves.is_empty() and waves.front().zones.is_empty() and elapsed >= waves.front().delay:
		waves.pop_front()


func clear() -> void:
	if is_instance_valid(lane):
		lane.retire()
	lane = null
	for wave in waves:
		wave.clear()
	waves.clear()
