extends RefCounted
## Each tell is laid out around a short walk from the Lead Rat. Both the
## warning and the blow below use these same origins, directions and widths.
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Impact := preload("res://scripts/game/impact.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Headsman := preload("res://scripts/modes/endless/bosses/executioner_meshes.gd")
const REACH := 28.0
const WIDTH := 1.35
const PIPE_LENGTH := 26.0
var scale_mark := 1.0
var caster: Node3D
var piper: Node3D
var game: Node
var kind: String
var origin: Vector3
var safe: Vector3
var axis: Vector3
var centres: Array[Vector3] = []
var marks: Array[Light.Patch] = []
var left := 0.0
var hit := false
var struck_lead := false
var quota := 0
var slice := -1
var sweep_from := 0.0
var sweep_to := 0.0
var axe: Node3D
var edge_angle := 0.0
var swung := -1
var bit := false
## When each third is marked, into the tell, as he plants, winds and coils
## (the user's ask of 2026-12-14: one after another, in the order they are
## struck); each fills until its own swing lands.
const SHOWN := [0.25, 0.75, 1.5]
var sectors: Array = [null, null, null]
var lamp: Light
## The Executioner himself swings his Ward (_whirl); his Journeymen throw it.
var whirls := false
## A third of the circle he swings through, the way out left untouched.
const THIRD := (TAU - 1.12) / 3.0


static func clear_walk(game: Node, a: Vector3, b: Vector3) -> bool:
	var start := Vector2(a.x, a.z)
	var end := Vector2(b.x, b.z)
	var nav: NavField = game._colony.nav
	if not game.bounds.has_point(end):
		return false
	for offset: Vector2 in [Vector2.ZERO, Vector2.LEFT * 0.33, Vector2.RIGHT * 0.33, Vector2.UP * 0.33, Vector2.DOWN * 0.33]:
		var to := end + offset
		if nav.is_blocked_xy(to.x, to.y) or not nav.clear_line_xy(start + offset, to):
			return false
	var shape: CollisionShape3D = game._rat.get_node("CollisionShape3D")
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape.shape
	query.transform = shape.global_transform
	query.transform.origin = a + shape.position
	query.collision_mask = game._rat.collision_mask
	query.exclude = [game._rat.get_rid()]
	query.motion = b - a
	var fractions: PackedFloat32Array = game._rat.get_world_3d().direct_space_state.cast_motion(query)
	return fractions.is_empty() or fractions[0] >= 0.999


static func reachable(game: Node, from: Vector3, angle: float, length: float) -> Vector3:
	from.y = 0.0
	for reach: float in [length, length * 0.5, 1.0]:
		for i in 16:
			var dir := Vector3.RIGHT.rotated(Vector3.UP, angle + i * TAU / 16.0)
			var to := from + dir * reach
			if clear_walk(game, from, to):
				return to
	return from


func begin(scene: Node, rule: String, boss: Node3D, beat: int) -> void:
	game = scene
	caster = boss
	kind = rule
	scale_mark = boss.MARK if kind in ["bell", "inquisitor", "wheel", "judgement"] else 1.0
	origin = boss.global_position
	origin.y = 0.0
	var lead: Vector3 = game._rat.position
	safe = reachable(game, lead, beat * 2.4 + (origin - lead).signed_angle_to(Vector3.RIGHT, Vector3.UP), 4.5)
	quota = maxi(2, ceili(game._colony.sim.rat_count() * 0.12))
	axis = safe - origin
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 0.01 else Vector3.RIGHT
	var side := axis.cross(Vector3.UP)
	var light: Light = game.church.light
	left = 2.5
	match kind:
		"executioner":
			# His back to the one way out while he readies the axe; he swings it
			# himself, three times round (the user's ask of 2026-12-14: no dance,
			# no axe flying round on its own). His Journeymen still throw theirs.
			boss.heading = -axis
			whirls = not boss.has_meta("journeyman")
			if whirls:
				# One light for each swing, marked in turn (_tell): each burns as
				# its swing lands, and the seams between them say there are three.
				lamp = light
			else:
				marks.append(light.open(Light.CONE, origin, -axis, Vector2(REACH, PI - 0.56), 3))
				marks[0].hole(1.3)
				if DisplayServer.get_name() != "headless":
					axe = preload("res://scripts/modes/endless/bosses/marks.gd").token(boss, "axe", 0.10)
					axe.hide()
		"bell", "wheel":
			marks.append(light.open_holy(Light.RING, origin, axis, Vector2(14.5, 13.5) * scale_mark, 3))
			marks[0].gaps(1, [Vector4(atan2(axis.z, axis.x), 0.58, 0, 0)])
		"inquisitor":
			for x: float in [-3.6, 3.6]:
				for z: float in [-3.6, 3.6]:
					var at := safe + axis * x + side * z
					centres.append(at)
					marks.append(light.open_holy(Light.CROSS, at, axis, Vector2(12, WIDTH) * scale_mark, 3))
		"piper":
			piper = boss
			for i: int in [-2, -1, 1, 2]:
				var at := safe + side * (i * 3.7) - axis * (PIPE_LENGTH * 0.5)
				centres.append(at)
				marks.append(light.open(Light.LANE, at, axis, Vector2(PIPE_LENGTH, WIDTH), 3))
		"judgement":
			var page := light.open_holy(Light.JUDGE, origin, axis, Vector2(REACH * scale_mark, 0), 3)
			page.gaps(1, [Vector4(safe.x, safe.z, 3.5 * scale_mark, 2.7 * scale_mark)])
			page.cover(game.crowd.view)
			marks.append(page)


func contains(p: Vector3) -> bool:
	var d := p - origin
	d.y = 0.0
	match kind:
		"executioner", "bell", "wheel":
			var hole := 1.3 if kind == "executioner" else scale_mark
			return d.length() > hole and d.length() <= REACH * scale_mark and d.normalized().dot(axis) < cos(0.56 if kind == "executioner" else 0.58)
		"judgement":
			return Vector2((p.x - safe.x) / 3.5, (p.z - safe.z) / 2.7).length_squared() >= scale_mark * scale_mark
	var side := axis.cross(Vector3.UP)
	for at in centres:
		var v := p - at
		var u := v.dot(axis)
		var w := absf(v.dot(side))
		if kind == "inquisitor" and minf(absf(u), w) <= WIDTH * scale_mark and maxf(absf(u), w) <= 12.0 * scale_mark:
			return true
		if kind == "piper" and u >= 0.0 and u <= PIPE_LENGTH and w <= WIDTH:
			return true
	return false


func tick(delta: float) -> bool:
	left -= delta
	if kind == "judgement":
		marks[0].cover(game.crowd.view)
	if whirls:
		_tell(2.5 - left)
	if left > 0.0:
		if not whirls:
			for mark in marks:
				mark.warn(1.0 - left / 2.5)
		return false
	if not hit and whirls:
		hit = true
	elif not hit:
		hit = true
		Impact.land(game._rat, origin, 0.45, axis)
		if kind == "bell":
			caster.ward_toll()
		if kind == "piper":
			Impact.jolt(game._rat, origin, 0.9)
		for mark in marks:
			if UiKit.reduce_motion() or (kind == "judgement" and Settings.effects_level == 0):
				mark.warn(1.0)
			else:
				mark.burn()
	var moving := kind in ["executioner", "bell", "wheel"]
	var duration := 1.5 if moving else 0.8
	var frame := mini(17, floori(-left / duration * 18.0))
	if whirls:
		duration = Headsman.WHIRL_SWING * 3.0
		frame = _whirl(-left)
	if frame != slice:
		sweep_from = maxf(0, (slice + 1) / 18.0)
		sweep_to = (frame + 1) / 18.0
		if moving or slice < 0:
			_strike()
		slice = frame
		if kind in ["bell", "wheel"]:
			marks[0].put(origin, axis, Vector2(1.0 + sweep_to * (REACH - 1.0), 1.1) * scale_mark)
		if axe:
			axe.show()
			edge_angle = lerpf(0.56, TAU - 0.56, sweep_to)
			axe.global_position = origin + axis.rotated(Vector3.UP, edge_angle) * minf(REACH, maxf(7, origin.distance_to(safe))) + Vector3.UP
			axe.rotation.y = edge_angle * 2.0
	return left <= -duration


## The Executioner's three swings, each through a third of the circle, his
## right to his left (executioner_meshes.gd "whirl"): he turns to face each
## before it cuts, and each cut is printed, scraped, thrown and felt. Returns the
## last of the eighteen slices reached `after` s into the strike.
func _whirl(after: float) -> int:
	var swing := mini(floori(after / Headsman.WHIRL_SWING), 2)
	var cut := after - swing * Headsman.WHIRL_SWING - Headsman.WHIRL_CUT
	var ahead := axis.rotated(Vector3.UP, 0.56 + THIRD * (swing + 0.5))
	if is_instance_valid(caster):
		caster.heading = ahead
	if cut >= 0.0 and swing > swung:
		swung = swing
		if sectors[swing]:
			if UiKit.reduce_motion():
				sectors[swing].warn(1.0)
			else:
				sectors[swing].burn()
		if DisplayServer.get_name() != "headless":
			# The cut it prints runs out as far as the giant axe reaches (executioner_meshes.gd "wsweep").
			Vfx.play(game.get_tree(), &"ward_swing", origin, ahead, 17.0, THIRD * 0.5)
		Impact.shake(game._rat, origin + ahead * 4.0, 0.42 + 0.12 * swing)
		if is_instance_valid(caster) and caster.has_method("_jolt"):
			caster.call("_jolt", origin + ahead * 4.0, 0.8 + 0.25 * swing, ahead.rotated(Vector3.UP, PI * 0.5), 0.3)
	# A swing's light burns for a moment, then chars and goes, and the cut it
	# left in the stone shows through.
	for k in range(0, swung + 1):
		if sectors[k] and after - k * Headsman.WHIRL_SWING - Headsman.WHIRL_CUT > 0.24:
			sectors[k].close()
	# The last swing bites into the stone, where the giant axe's head comes
	# down ("whit" sits about 3.6 times as far out as his own "hit").
	if swing == 2 and cut >= 0.17 and not bit:
		bit = true
		if DisplayServer.get_name() != "headless":
			Vfx.play(game.get_tree(), &"axe_scar", origin, ahead, 3.6)
		Impact.land(game._rat, origin + ahead * 10.8, 0.5, ahead)
	if cut < 0.0:
		return swing * 6 - 1
	return swing * 6 + mini(5, floori(clampf(cut / 0.16, 0.0, 1.0) * 6.0 - 0.001))


## The thirds of the Executioner's tell, `after` s into it: each marked at its
## time with his stamp, each filling until its own swing lands.
func _tell(after: float) -> void:
	for k in 3:
		if after < SHOWN[k]:
			return
		if sectors[k] == null:
			var sector := lamp.open(Light.CONE, origin, axis.rotated(Vector3.UP, 0.56 + THIRD * (k + 0.5)), Vector2(REACH, THIRD * 0.5), 3)
			sector.hole(1.3)
			sectors[k] = sector
			marks.append(sector)
			if DisplayServer.get_name() != "headless":
				Vfx.play(game.get_tree(), &"stomp", origin, -axis, [1.2, 1.5, 1.8][k])
			Impact.shake(game._rat, origin, 0.1 + 0.05 * k)
		var lit: Light.Patch = sectors[k]
		if lit.mode == Light.WARN and lit.dying < 0.0:
			var lands: float = 2.5 + Headsman.WHIRL_CUT + k * Headsman.WHIRL_SWING
			lit.warn((after - SHOWN[k]) / (lands - SHOWN[k]))


func _swept(p: Vector3) -> bool:
	if not contains(p):
		return false
	var d := p - origin
	d.y = 0.0
	match kind:
		"bell", "wheel":
			var radius := d.length() / scale_mark
			return radius >= 1.0 + sweep_from * (REACH - 1.0) - 1.1 and radius <= 1.0 + sweep_to * (REACH - 1.0) + 1.1
		"executioner":
			var angle := fposmod(axis.signed_angle_to(d, Vector3.UP), TAU)
			# His own three swings meet edge to edge: a pad would cut into the
			# next third while it is still only warned.
			var pad := 0.0 if whirls else 0.05
			return angle >= lerpf(0.56, TAU - 0.56, sweep_from) - pad and angle <= lerpf(0.56, TAU - 0.56, sweep_to) + pad
	return true


func _strike() -> void:
	var colony: Colony = game._colony
	if not struck_lead and _swept(game._rat.position):
		struck_lead = true
		game._rat.hit(1.5, origin, kind, caster)
	var spared := PackedInt32Array()
	if piper:
		# A stationary cast strikes once. Preserve the dancers across missed beats.
		_take_dancers(colony.sim)
		spared = piper.dancers
	quota = maxi(0, quota - colony.kill_followers_where(_swept, spared).size())
	if kind in ["executioner", "bell", "wheel"]:
		game.squares.fell(game, _swept, origin, REACH * scale_mark)
	elif kind == "judgement":
		var view: Rect2 = game.crowd.view
		var mid := view.get_center()
		var marked := func(p: Vector3): return view.has_point(Vector2(p.x, p.z)) and _swept(p)
		game.squares.fell(game, marked, Vector3(mid.x, 0, mid.y), view.size.length() * 0.5)
	else:
		for at in centres:
			if kind == "piper":
				game.squares.lane(game, at, at + axis * PIPE_LENGTH, WIDTH)
			else:
				var side := axis.cross(Vector3.UP)
				game.squares.lane(game, at - axis * 12.0 * scale_mark, at + axis * 12.0 * scale_mark, WIDTH * scale_mark)
				game.squares.lane(game, at - side * 12.0 * scale_mark, at + side * 12.0 * scale_mark, WIDTH * scale_mark)


func _take_dancers(sim: ColonySim) -> void:
	var room := mini(4, piper.MOST - piper.dancers.size())
	for at in centres:
		if room <= 0:
			break
		# The lure has round caps. Keep them inside the printed rectangle.
		var first := at + axis * WIDTH
		var last := at + axis * (PIPE_LENGTH - WIDTH)
		var taken := sim.lure_adults(first, last, WIDTH, room)
		piper.dancers.append_array(taken)
		room -= taken.size()
	piper.peak_held = maxi(piper.peak_held, piper.dancers.size())


func close() -> void:
	for mark in marks:
		mark.close()
	marks.clear()
	if is_instance_valid(axe):
		axe.queue_free()
