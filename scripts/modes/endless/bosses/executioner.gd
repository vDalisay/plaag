extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const REACH := 5.3
const HALF := 0.78
## The master's axe stays in the stone this much longer after every blow, while
## he fights it out (the user's ask of 2026-12-14): the swarm's opening.
const STRUGGLE := 1.0
var score: MeshInstance3D
var scored := PackedVector3Array()
var scored_at := Vector3.INF
var leap_from := Vector3.ZERO
var block_mark: Node3D
var edge: MeshInstance3D
var stroke_frame := -1
var _rest_scarred := false


func _build() -> void:
	super()
	if figure:
		score = Marks.band(self)
		edge = Marks.band(self)
		block_mark = Marks.token(self, "block", 0.07)
		block_mark.hide()


func attack_reach() -> float:
	return REACH


func travel(delta: float, lead: Node3D) -> void:
	var distance := flat_dist(global_position, lead.global_position)
	approach(lead.global_position, 5.0 if distance > 12 else walk_speed, delta)
	if score and scored_at.distance_to(global_position) > 0.48:
		# A walk begun somewhere else (after a dash or a leap) starts a new
		# line: never one stroke drawn across the street to the old one.
		if scored_at.distance_to(global_position) > 1.6:
			scored.clear()
		scored_at = global_position
		var point := flat(global_position) - heading * 0.7 + heading.cross(Vector3.UP) * 1.2
		scored.append(point + Vector3.UP * 0.10)
		if scored.size() > 12:
			scored.remove_at(0)
		Marks.stroke(score, scored, 0.10, Color("221c17"), Marks.over_crowd(self))


func playground_move(move_name: String) -> bool:
	if move_name not in ["arc", "block"]:
		return super("barrage" if move_name == "dash" else move_name)
	var lead := lead_rat()
	if move_name == "arc" and flat_dist(global_position, defence.target(lead.global_position)) > REACH:
		return false
	beat_count = 3 if move_name == "block" else beat_count % 3
	advance(lead)
	return action == move_name


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "land":
			beat_count = 0
			enter("walk", 1.3)
		"walk":
			if flat_dist(global_position, target_at) > 8.5:
				enter("walk", 0.4)
				return
			aim(target_at)
			if beat_count < 3:
				beat_count += 1
				enter("arc", 1.1 if beat_count == 1 else 0.86)
				arc(REACH, HALF)
			else:
				leap_from = global_position
				focus = leap_from + flat(focus - leap_from).limit_length(6.5)
				if not _clear(leap_from, focus):
					focus = leap_from
				enter("block", 1.55)
				circle(focus, 2.65)
				if block_mark:
					block_mark.global_position = focus + Vector3.UP * 0.25
					block_mark.show()
		"arc":
			get_parent().squares.fell(get_parent(), func(p: Vector3): return flat_dist(p, position) < REACH + 2.0 and heading.dot(flat(p - position).normalized()) > cos(HALF))
			if colony:
				Impact.sweep(colony, global_position, REACH, REACH + 1.4, 6.0, 1.0, heading, HALF, true, "executioner_arc", self)
			_scar()
			_jolt(global_position + heading * REACH * 0.7, 0.9, heading, 0.26)
			enter("stuck", (1.6 if beat_count == 3 else 0.95) + _struggle(), true)
		"stuck":
			enter("walk", 1.45 if beat_count == 3 else 0.6)
		"block":
			if colony:
				Impact.boom(colony, focus, 2.65, 4.7, 8.0, 1.35, -1, true, "impact", self)
			if figure:
				InkEffects.play(get_tree(), &"great_crater", focus, Vector3.ZERO, 2.65)
			_jolt(focus, 1.7, Vector3.ZERO, 0.0)
			if block_mark:
				block_mark.hide()
			enter("land", 3.3 + _struggle(), true)


func during(_delta: float, _lead: Node3D) -> void:
	# The return cut after his dash goes into the street like the others.
	if action != "barrage_rest":
		_rest_scarred = false
	elif not _rest_scarred:
		_rest_scarred = true
		_scar()
	if edge:
		var cutting := action == "stuck" and duration - remaining < 0.38
		edge.visible = cutting
		var frame := floori(age * 12)
		if cutting and frame != stroke_frame:
			stroke_frame = frame
			var ran := clampf((duration - remaining) / 0.38, 0, 1)
			var rim := PackedVector3Array()
			for i in 12:
				var u := float(i) / 11.0
				var angle := lerpf(-HALF, HALF, lerpf(ran * 0.76, 1.0, u))
				if beat_count % 2:
					angle = -angle
				rim.append(
					(
						global_position
						+ heading.rotated(Vector3.UP, angle) * (REACH - 0.18 * sin(u * PI))
						+ Vector3.UP * (0.16 + 0.75 * (1 - u))
					)
				)
			Marks.stroke(edge, rim, 0.16 * (1.0 - ran) + 0.04, Pigment.KEY, Marks.over_crowd(self))
	if action == "block":
		var t := smoothstep(0.47, 0.94, 1.0 - remaining / duration)
		global_position = leap_from.lerp(focus, t)


## In his Ward he readies the axe while its tell grows, then swings it round
## (ward_cast.gd, executioner_meshes.gd "ward" and "whirl").
func pose_action() -> String:
	if action != "ward" or has_meta("journeyman"):
		return action
	# Another hunter's Ward still holds the street: he waits, axe on his shoulder,
	# and only starts the tell with his own.
	if raid.waiting_for_cast or raid.cast == null or raid.cast.kind != "executioner":
		return "ward_wait"
	return "whirl" if raid.cast.left <= 0.0 else "ward"


## The master's extra time with the axe in the stone; his Journeymen keep theirs.
func _struggle() -> float:
	return 0.0 if has_meta("journeyman") else STRUGGLE


func barrage_rest_extra() -> float:
	return _struggle()


## Where the sweep went into the street: a scar round him, chips off its end.
func _scar() -> void:
	if figure and not has_meta("journeyman"):
		InkEffects.play(get_tree(), &"axe_scar", flat(global_position), heading, 1.0)


## The view thrown in at the blow, by how near the Lead Rat stands to it, and
## shoved along a sweep. FollowCamera keeps the player's shake setting.
func _jolt(at: Vector3, lunge: float, along: Vector3, shove: float) -> void:
	if DisplayServer.get_name() == "headless" or has_meta("journeyman"):
		return
	var lead := lead_rat()
	var cam := get_viewport().get_camera_3d()
	if lead == null or cam == null:
		return
	var near := 1.0 - smoothstep(2.0, 20.0, flat_dist(lead.global_position, at))
	if near <= 0.0:
		return
	if cam.has_method("lunge"):
		cam.call("lunge", lunge * near)
	if shove > 0.0:
		GameFeel.punch_camera(get_tree(), along, shove * near)


func _on_beaten() -> void:
	super()
	if block_mark:
		block_mark.hide()
		edge.hide()
