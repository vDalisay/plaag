extends RefCounted
## One actual Colony rat per mouthful. A picked rat may still die or enter a
## house before it reaches the jaw. Only a living arrival pays for growth.
const KING := preload("res://data/endless/glutton_king.png")
const HAUNCH := preload("res://data/endless/glutton_haunch.png")
const MOVES := ["pounce", "haunch", "bellow", "retch"]
const WIND := [0.58, 0.42, 0.50, 0.58]
const STRIKE_POSE := [2, 4, 5, 6]
const SCAN := 72
const SPITS := 3

var arms: Node
var lead: CharacterBody3D
var colony: Colony
var king: Sprite3D
var meals := PackedInt32Array()
var surge_was_held := false
var search_from := 0
var feed_left := 0.0
var chew_left := 0.0
var leap_distance := 0.0
var drawing := -1
var move := -1
var next_move := 0
var left := 0.0
var cooldown := 0.65
var direction := Vector3.BACK
var spits: Array[Dictionary] = []
var scraps: Array[Sprite3D] = []
var facing := 1.0
var right := Vector3.RIGHT
var last_stage := -2
var distance_walked := 0.0
var last_at := Vector3.ZERO

func _init(street: Node) -> void:
	arms = street
	lead = arms.lead
	colony = arms.effects.colony
	last_at = lead.position
	if arms.figures:
		king = _print(KING)
		king.hframes = 8
		king.vframes = 6
		lead._body.add_child(king)
		lead._model.root.hide()
		lead.died.connect(_fall)
		for i in SPITS:
			var scrap := _print(HAUNCH)
			scrap.hide()
			arms.figures.add_child(scrap)
			scraps.append(scrap)

func _fall() -> void:
	king.frame = king.frame_coords.y * 8 + 2
	var fall := king.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fall.tween_property(king, "scale", Vector3(1.12, 0.18, 1.0), 0.24)
	for scrap in scraps:
		scrap.hide()

func _print(texture: Texture2D) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture = texture
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.double_sided = true
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return sprite

func _bulk(stage: int) -> void:
	# Rapid first mouthfuls, diminishing returns without an abrupt last meal.
	var flesh: float = 3.6 * lead.swallowed / (lead.swallowed + 22.0)
	lead.set_bulk(1.0 + flesh + (1.45 + stage * 0.65 if stage >= 0 else 0.0))

func tick(delta: float) -> void:
	if lead.is_dead or lead.is_hidden:
		for scrap in scraps:
			scrap.hide()
		spits.clear()
		meals.clear()
		move = -1
		return
	var stage: int = arms.titan.stage if arms.form == "maw" else -1
	if stage != last_stage:
		if stage >= 0 and not arms.effects.amount("glass"):
			var hide_gain := 3.0 * (stage - maxi(-1, last_stage))
			lead.health += hide_gain
			lead.max_health += hide_gain
		_bulk(stage)
		last_stage = stage
	var camera := lead.get_viewport().get_camera_3d()
	if camera:
		right = camera.global_basis.x
		right.y = 0.0
		right = right.normalized()
	var heading: Vector3 = lead._visual.global_basis.z
	var side := right.dot(heading if move < 0 else direction)
	if absf(side) > 0.12:
		facing = signf(side)
	distance_walked += minf(1.0, last_at.distance_to(lead.position))
	last_at = lead.position
	chew_left = maxf(0.0, chew_left - delta)
	if arms.effects.amount("cannibal"):
		_feed(delta, stage)
	_projectiles(delta)
	if move < 0:
		cooldown -= delta
		if cooldown <= 0.0:
			_ready_move(stage)
	else:
		var before := left
		left -= delta
		if move == 0 and before > 0.25 and left <= 0.25:
			lead.leap_velocity = direction * (leap_distance / 0.25)
			lead.leap_left = 0.25
		if before > 0.0 and left <= 0.0:
			_strike(stage)
		if left < -0.28:
			move = -1
			cooldown = (0.50 if stage >= 0 else 1.65) * arms.haste()
	if king and drawing != floori(arms.clock * 12.0):
		drawing = floori(arms.clock * 12.0)
		_draw(stage)

func _mouth() -> Vector3:
	var mouth: Vector3 = lead.position + right * facing * (0.92 * lead.girth)
	return lead.position if colony.nav.is_blocked_xy(mouth.x, mouth.z) else mouth

func _feed(delta: float, stage: int) -> void:
	var sim := colony.sim
	if not sim:
		return
	if lead.surging and not surge_was_held:
		feed_left = 0.0
	surge_was_held = lead.surging
	feed_left -= delta
	var limit := 3 if arms.effects.amount("cannibal_evolved") else 1
	if feed_left <= 0 and meals.size() < limit:
		feed_left = (0.16 if lead.surging else 2.4) / sqrt(arms.effects.amount("cannibal"))
		_gather(sim, limit)
	var mouth := _mouth()
	for i in range(meals.size() - 1, -1, -1):
		var id := meals[i]
		if not sim.has_rat(id) or sim.rat_state(id) > ColonySim.STATE_FEED:
			meals.remove_at(i)
			continue
		var at := sim.rat_position(id).move_toward(mouth, delta * (24.0 if lead.surging else 17.0))
		if colony.nav.is_blocked_xy(at.x, at.z):
			meals.remove_at(i)
			continue
		sim.set_rat_position(id, at)
		if at.distance_squared_to(mouth) > 0.10:
			continue
		meals.remove_at(i)
		var weight := 1.0 if sim.rat_is_pup(id) else 2.0
		sim.kill_rat(id)
		lead.swallowed += weight
		var health_gain: float = weight * 0.65 / (1.0 + lead.swallowed * 0.04)
		if not arms.effects.amount("glass"):
			lead.max_health += health_gain
			lead.health = minf(lead.max_health, lead.health + health_gain + 0.5 * arms.effects.amount("belly"))
		chew_left = 0.32
		_bulk(stage)
		arms.InkEffects.play(arms.get_tree(), &"lead_bite", mouth, right * facing, minf(2.4, lead.girth))
		arms._sweep(mouth, 1.85 * lead.girth, (12.0 + 8.0 * weight) * arms.scale_damage(), "cannibal")

func _gather(sim: ColonySim, limit: int) -> void:
	var ids := sim.rat_ids()
	var count := mini(SCAN, ids.size())
	var adults := PackedInt32Array()
	var reach: float = 9.0 + lead.girth
	var mouth := _mouth()
	for offset in count:
		var id := ids[(search_from + offset) % ids.size()]
		if id in meals or sim.rat_state(id) > ColonySim.STATE_FEED or sim.rat_position(id).distance_squared_to(mouth) > reach * reach:
			continue
		if sim.rat_is_pup(id):
			meals.append(id)
			if meals.size() == limit:
				break
		elif adults.size() < limit:
			adults.append(id)
	if arms.effects.amount("cannibal") >= 2:
		for id in adults:
			if meals.size() == limit:
				break
			meals.append(id)
	search_from = (search_from + count) % maxi(1, ids.size())

func _ready_move(stage: int) -> void:
	cooldown = 0.25
	for offset in MOVES.size():
		var index := (next_move + offset) % MOVES.size()
		if stage < 0 and not arms.effects.amount(MOVES[index]):
			continue
		var target: Node3D = arms._nearest(lead.position, 6.5 + lead.girth * 1.6)
		if not target:
			return
		direction = target.global_position - lead.position
		direction.y = 0.0
		leap_distance = minf(direction.length(), 5.0 if arms.effects.amount("pounce_evolved") else 3.0)
		direction = direction.normalized() if direction.length_squared() > 0.001 else colony.heading
		move = index
		next_move = (index + 1) % MOVES.size()
		left = WIND[index]
		break

func _strike(stage: int) -> void:
	var radius: float = lead.girth * 1.32 + 2.0
	var power: float = (32.0 + 12.0 * lead.girth + 12.0 * arms.effects.amount(MOVES[move])) * arms.scale_damage()
	var at := lead.position
	match move:
		0:
			radius += 2.0 if arms.effects.amount("pounce_evolved") else 0.0
			var struck: int = arms._sweep(at, radius, power * 1.4, "pounce", 0, 12.0)
			arms.thud(at, radius, struck, 0.19)
		1:
			at -= direction * 0.6
			arms._sweep(at, radius, power, "haunch", 0, 10.0)
			arms.InkEffects.play(arms.get_tree(), &"swipe", at, -direction, radius)
			_shove(at, radius, 1.6)
		2:
			radius *= 1.45
			arms._sweep(at, radius, power, "bellow", 0, 12.0)
			arms.InkEffects.play(arms.get_tree(), &"endless_wave", at, direction, radius)
			_shove(at, radius, 2.2)
		3:
			for i in (3 if stage >= 0 else 1):
				if spits.size() == SPITS:
					break
				var spit_dir := direction.rotated(Vector3.UP, [0.0, -0.46, 0.46][i])
				var end: Vector3 = at + spit_dir * (7.5 + lead.girth)
				var aim: Node3D = arms._nearest(end, 5.0)
				if aim:
					end = aim.global_position
				spits.append({"start": _mouth(), "end": end, "t": 0.0, "power": power, "radius": radius * 0.8})

## The lethal hit throws a corpse through the ordinary street-weapon path.
## The living give ground inside the walls, keeping their own Crowd behaviour.
func _shove(at: Vector3, radius: float, distance: float) -> void:
	var moved := 0
	for person in arms.around(at, radius):
		if moved == 16 or arms.tests >= arms.TEST_BUDGET:
			break
		arms.tests += 1
		if not is_instance_valid(person) or not person.is_in_group("crowd") or not person.is_in_group("townsfolk"):
			continue
		if person.held or person.perch.y > 0.0 or person.position.distance_squared_to(at) >= radius * radius:
			continue
		var goal: Vector3 = person.position + at.direction_to(person.position) * distance
		var flat := colony.nav.resolve_xy(Vector2(goal.x, goal.z))
		person.position = Vector3(flat.x, person.position.y, flat.y)
		moved += 1

func _projectiles(delta: float) -> void:
	for sprite in scraps:
		sprite.hide()
	for i in range(spits.size() - 1, -1, -1):
		var shot := spits[i]
		shot.t = minf(1.0, shot.t + delta / 0.48)
		if shot.t >= 1.0:
			arms._sweep(shot.end, shot.radius, shot.power, "retch", 0, 8.0)
			arms.InkEffects.play(arms.get_tree(), &"gore", shot.end, direction, 1.5)
			spits.remove_at(i)
		elif king:
			var sprite := scraps[i]
			var t := floorf(shot.t * 6.0) / 6.0
			sprite.global_position = (shot.start as Vector3).lerp(shot.end, shot.t) + Vector3.UP * (0.4 + sin(PI * t) * 2.4)
			sprite.pixel_size = 0.012
			sprite.flip_h = (shot.end - shot.start).dot(right) < 0
			sprite.show()

func _draw(stage: int) -> void:
	var pose := floori(distance_walked / maxf(0.38, lead.girth * 0.48)) % 2
	if UiKit.reduce_motion():
		pose = 0
	var jump := 0.0
	if move >= 0:
		pose = STRIKE_POSE[move] if left <= 0 else 2
		if move == 0 and left > 0 and left <= 0.25:
			pose = 3
			jump = maxf(0.0, sin(PI * floorf((0.25 - left) * 12.0) / 3.0))
		elif move == 2 and left > 0.25:
			pose = 7
		elif move == 3 and left > 0.20:
			pose = 5
	elif chew_left > 0.0:
		pose = 7 if chew_left > 0.13 else 2
	var row := clampi(maxi(stage, floori(lead.swallowed / 18.0)), 0, 5)
	king.frame = row * 8 + pose
	king.flip_h = facing < 0.0
	var squash := 1.0 + (0.09 if chew_left > 0.16 else 0.0)
	king.pixel_size = 0.008 * lead.girth * squash
	king.position.y = 0.46 * lead.girth + (0.0 if UiKit.reduce_motion() else jump * 1.8)

