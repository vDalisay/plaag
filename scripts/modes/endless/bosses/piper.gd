extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const MOST := 18
const CAPTURE := 0.60
const REEL_RADIUS := 4.2
const LEAP_RADIUS := 2.2
const RISE := [0.0, 0.42, 1.42, 2.12, 2.49, 2.60, 2.60, 2.52, 2.12, 1.38, 0.52, 0.0]
var _leap_from: Vector3
var _after_note := false

class Melody extends DangerZone:
	const STEPS := 64
	var from: Vector3
	var span: Vector3
	var bend: Vector3
	var outline := PackedVector2Array()
	## Its stave (world_overlay.gd _draw_music): how far along the tune is written,
	## 0..1, and how near it is to taking, 1 when it takes; half its width; its
	## notes, how far along each and on which line or space (0 one edge, 8 the other).
	var written := 0.0
	var struck := 0.0
	var half := 1.0
	var heads := PackedVector2Array()

	func point(u: float) -> Vector3:
		return from + span * u + bend * sin(TAU * u)

	func set_tune(start: Vector3, dir: Vector3, length: float, half_width: float, seconds: float) -> void:
		from = start
		span = dir * length
		half = half_width
		bend = dir.cross(Vector3.UP) * (half + 1.0)
		set_circle(start + span * 0.5, length * 0.5 + half, seconds)
		# A note to every metre and a third or so, never on an edge.
		const TUNE := [2, 4, 3, 5, 7, 6, 4, 5, 3, 1, 2, 4, 6, 5, 3, 2]
		var count := maxi(6, int(length / 1.35))
		heads.resize(count)
		for n in count:
			heads[n] = Vector2((n + 0.55) / count, TUNE[n % TUNE.size()])
		# Offset perpendicular to the tangent, including the two square cuts.
		# Both the warning and the pull use this one fixed outline.
		outline.resize(2 * (STEPS + 1))
		for i in STEPS + 1:
			var u := float(i) / STEPS
			var offset := (span + bend * TAU * cos(TAU * u)).cross(Vector3.UP).normalized() * half
			var p := point(u)
			outline[i] = Vector2(p.x + offset.x, p.z + offset.z)
			outline[outline.size() - 1 - i] = Vector2(p.x - offset.x, p.z - offset.z)

	func danger_contains(p: Vector3) -> bool:
		return Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), outline)

	func capture(sim: ColonySim, held: PackedInt32Array, room: int) -> void:
		# Ask the sim to take only the Adult at this exact position. It owns
		# eligibility (already dancing, indoors, etc.) and the global lure cap.
		for p in sim.rat_positions(false):
			if circle_contains(danger_center, danger_radius, p) and danger_contains(p):
				var taken := sim.lure_adults(p, p, 0.0, room)
				held.append_array(taken)
				room -= taken.size()
				if room == 0:
					return


class Square extends DangerZone:
	const Strip := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
	var strips: Array[Strip] = []

	# The telegraph quad clips a strip wider than it is long.
	func add_strip(boss: Node3D, centre: Vector3, axis: Vector3, length: float, half: float) -> void:
		var strip := Strip.new()
		strip.direction = axis
		strip.start = centre - axis * length * 0.5
		strip.finish = centre + axis * length * 0.5
		# Printed as a stave, lines along it and bars across (vfx_area.gdshader stave()).
		strip.set_meta(&"stave", true)
		strip.mark(boss, half, danger_time_left)
		strips.append(strip)

	func danger_contains(p: Vector3) -> bool:
		for strip in strips:
			if strip.danger_contains(p):
				return true
		return false

	func retire() -> void:
		for strip in strips:
			strip.retire()
		super()


var dancers := PackedInt32Array()
var notes: Array[Node3D] = []
## The way his bell went round as he spun (reel_rest), cut square on his frame.
var sweep: MeshInstance3D
var trail := PackedVector3Array()
var music_from := Vector3.ZERO
var tune_dir := Vector3.RIGHT
var tune_length := 13.0
var width := 1.0
var count_in := 0.0
var note_sounded := false
var turn := 1.0
var peak_held := 0
var strongest := 0
var freed := 0
var returned := 0
var returned_at := -1.0
var homeward := PackedInt32Array()


func _build() -> void:
	super()
	if figure:
		sweep = Marks.band(self)
		sweep.hide()
		for i in 5 if Settings.effects_level == 0 else 9:
			var note := Marks.token(self, "note", 0.054)
			notes.append(note)
			note.hide()


func travel(delta: float, lead: Node3D) -> void:
	var away := flat(global_position - lead.global_position)
	var distance := away.length()
	away = away.normalized()
	var dir := away.rotated(Vector3.UP, turn * 0.52)
	if distance > 12:
		dir = -away
	elif distance > 6:
		dir = away.rotated(Vector3.UP, turn * 1.52)
	var pace := walk_speed * (1.42 if distance < 4.8 else 1.0)
	# A direction of retreat or circling, not a destination to stop at.
	approach(global_position + dir, pace, delta, 0.0)


func runs_during_ward() -> bool:
	# Continue to move and mark the dancers while the silent lanes are up.
	return raid.active


func walks_in_action() -> bool:
	return action == "entrance"


## Adults can be taken from this beat through the end of the note.
func time_until_impact() -> float:
	return remaining - duration * (1.0 - CAPTURE) if action == "note" else remaining


func pose_action() -> String:
	if action == "ward" and raid.cast and raid.cast.kind == kind:
		return "ward_tell" if raid.cast.left > 0.0 else "ward_blow"
	return super()


func pose_phase() -> float:
	if action == "ward" and raid.cast and raid.cast.kind == kind:
		return 1.0 - raid.cast.left / 2.5 if raid.cast.left > 0.0 else -raid.cast.left / 0.8
	return super()


func _flight(delta := 0.0) -> float:
	return clampf((duration - remaining + delta - 0.35) / 1.05, 0.0, 1.0)


func pose_position() -> Vector3:
	if action != "leap" or UiKit.reduce_motion():
		return global_position
	# Keep the collision body on the ground, including on an interrupted leap.
	return global_position + Vector3.UP * float(RISE[roundi(_flight() * (RISE.size() - 1))])


func _leap(lead: Node3D) -> void:
	enter("leap", 1.50)
	aim(lead.global_position + (lead as CharacterBody3D).velocity * 0.4)
	_leap_from = global_position
	focus = _leap_from + heading * 5.0
	if not _clear(_leap_from, focus):
		focus = _leap_from
	_square(focus, LEAP_RADIUS)


func _reel() -> void:
	enter("reel", 1.40)
	_square(global_position, REEL_RADIUS, LEAP_RADIUS)


func _square(at: Vector3, outer: float, inner := 0.0) -> void:
	var square := Square.new()
	add_child(square)
	square.set_circle(at, outer, remaining)
	# Only the strips register for steering and printing. They also own the hit test.
	zone = square
	if inner == 0.0:
		square.add_strip(self, square.danger_center, Vector3.RIGHT, outer * 2.0, outer)
		return
	var edge := (outer + inner) * 0.5
	var half := (outer - inner) * 0.5
	for sign_ in [-1, 1]:
		square.add_strip(self, square.danger_center + Vector3.BACK * sign_ * edge, Vector3.RIGHT, outer * 2.0, half)
		square.add_strip(self, square.danger_center + Vector3.RIGHT * sign_ * edge, Vector3.BACK, inner * 2.0, half)


func _note(target_at: Vector3) -> void:
	aim(target_at)
	music_from = flat(global_position)
	tune_dir = heading
	width = 1.0 + dancers.size() * 0.055
	tune_length = 13.0 + dancers.size() * 0.24
	strongest = maxi(strongest, dancers.size())
	enter("note", 1.65)
	var lane := Melody.new()
	lane.set_tune(music_from, tune_dir, tune_length, width, time_until_impact())
	lane.set_meta(&"own_mark", true)
	add_child(lane)
	lane.activate()
	lane.add_to_group(&"piper_lanes")
	zone = lane
	sound(false, dancers.size() > 3)
	count_in = 0.0
	note_sounded = false


func playground_move(move_name: String) -> bool:
	match move_name:
		"note":
			if not playground_in_range(16.0):
				return false
			_note(lead_rat().global_position)
		"curtsy":
			enter("curtsy", 2.5, true)
		"reel", "leap":
			if has_meta("journeyman") or not playground_in_range(REEL_RADIUS if move_name == "reel" else 9.0):
				return false
			_after_note = false
			if move_name == "reel":
				_reel()
			else:
				_leap(lead_rat())
		_:
			return super(move_name)
	return true


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "walk":
			if flat_dist(global_position, target_at) > 16:
				enter("walk", 0.6)
				return
			if _after_note:
				_after_note = false
				var distance := flat_dist(global_position, lead.global_position)
				if beat_count % 2 == 1 and distance <= REEL_RADIUS:
					_reel()
					return
				if beat_count % 2 == 0 and distance <= 9.0:
					_leap(lead)
					return
			_note(target_at)
		"note":
			stop_music()
			beat_count += 1
			_after_note = not has_meta("journeyman")
			if beat_count % 3 == 0:
				enter("curtsy", 2.5, true)
			else:
				enter("walk", 2.6)
		"curtsy":
			turn *= -1.0
			enter("walk", 1.7)
		"reel":
			if colony:
				Impact.boom(colony, global_position, REEL_RADIUS, 5.2, 6.0, 1.0, -1, true, "impact", self, zone)
			enter("reel_rest", 1.3, true)
		"leap":
			global_position = focus
			if colony:
				Impact.boom(colony, focus, LEAP_RADIUS, 4.0, 7.0, 1.0, -1, true, "impact", self, zone)
			enter("leap_rest", 1.2, true)
		"reel_rest", "leap_rest":
			enter("walk", 2.3 - duration)


func during(delta: float, lead: Node3D) -> void:
	if action == "leap":
		global_position = _leap_from.lerp(focus, _flight(delta))
	if zone is Square:
		for strip in zone.strips:
			strip.danger_time_left = remaining
	count_in -= delta
	if count_in > 0.0:
		return
	count_in = 1.0 / 12.0
	var here := flat(global_position)
	if trail.is_empty() or trail[0].distance_to(here) > 0.52:
		trail.insert(0, here)
		if trail.size() > MOST * 2:
			trail.resize(MOST * 2)
	if action == "note":
		var t := 1.0 - remaining / duration
		# The warning, the music and the pull share the original aim.
		var lane := zone as Melody
		var extent := minf(1.0, t * 1.9)
		# Let the fixed aim pose and the full lane read before the first capture.
		if t >= CAPTURE and not note_sounded:
			note_sounded = true
			Impact.land(lead, music_from, 0.22, tune_dir)
		if t >= CAPTURE and colony and dancers.size() < MOST:
			lane.capture(colony.sim, dancers, mini(2, MOST - dancers.size()))
			peak_held = maxi(dancers.size(), peak_held)
		# The tune is written on its stave as it is played (world_overlay.gd).
		lane.written = extent
		lane.struck = minf(1.0, t / CAPTURE)
		for note in notes:
			note.hide()
	if sweep:
		_sweep_square()
	if not colony:
		return
	for i in range(dancers.size() - 1, -1, -1):
		var id := dancers[i]
		if not colony.sim.has_rat(id):
			dancers.remove_at(i)
			continue
		var k := (i + 1) * 2
		var p := trail[k] if k < trail.size() else trail[-1] - heading * 0.54 * (k - trail.size() + 1)
		colony.sim.lure_goal(id, p + heading.cross(Vector3.UP) * sin(age * 6.0 - i) * 0.28)
	if action != "note" and not notes.is_empty():
		var lift := Marks.over_crowd(self)
		for i in notes.size():
			var slot := i * 2
			notes[i].visible = slot < dancers.size()
			if notes[i].visible:
				notes[i].global_position = (
					colony.sim.rat_position(dancers[slot]) + Vector3.UP * (0.72 + 0.22 * sin(age * 6.0 - slot)) + lift
				)


## The reel's first drawings (piper_meshes.gd reel_spin, the user's call of
## 2026-12-16): his bell went round him the way the frame he struck is cut, square,
## along its middle, a lap in three drawings; fattest where it is going and gone at
## the start. Stepped at 12 fps with the rest of during().
func _sweep_square() -> void:
	const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
	const SPIN := 0.25
	const SPAN := 305.0
	var spun := duration - remaining
	if action != "reel_rest" or spun > SPIN:
		sweep.hide()
		return
	var lap := clampf((spun + 1.0 / 12.0) / SPIN, 0.0, 1.0)
	var middle := (REEL_RADIUS + LEAP_RADIUS) * 0.5
	var start := atan2(heading.x, heading.z) - deg_to_rad(215.0)
	var from_a := start + deg_to_rad(SPAN) * maxf(0.0, lap - 0.6)
	var to_a := start + deg_to_rad(SPAN) * lap
	# On the square, not the circle: straight legs, turning at the frame's corners.
	var centre := flat(global_position) + Vector3.UP * 0.6
	var on := func(a: float) -> Vector3:
		var way := Vector3(sin(a), 0.0, cos(a))
		return centre + way * middle / maxf(absf(way.x), absf(way.z))
	var turns: Array[float] = [from_a]
	var corner := (floorf((from_a - PI / 4.0) / (PI / 2.0)) + 1.0) * PI / 2.0 + PI / 4.0
	while corner < to_a:
		turns.append(corner)
		corner += PI / 2.0
	turns.append(to_a)
	var path := PackedVector3Array()
	for i in turns.size() - 1:
		var a: Vector3 = on.call(turns[i])
		var b: Vector3 = on.call(turns[i + 1])
		for s in 4:
			path.append(a.lerp(b, s / 4.0))
	path.append(on.call(to_a))
	Marks.stroke(sweep, path, 0.42, Knife.INK, Marks.over_crowd(self))
	sweep.show()


func stop_music() -> void:
	if voice:
		voice.stop()
	for note in notes:
		note.hide()


func release() -> void:
	var count := 0
	if is_instance_valid(colony) and colony.sim:
		for id in dancers:
			if colony.sim.has_rat(id):
				colony.sim.release_lure(id)
				count += 1
	if count > 0:
		freed += count
		returned = count
		returned_at = age
	dancers.clear()


func _on_bitten(_chunk: float) -> void:
	super(_chunk)
	if is_beaten or dancers.is_empty():
		return
	release()
	stop_music()
	Vfx.play(get_tree(), &"boss_break", global_position)
	if action in ["reel", "leap", "reel_rest", "leap_rest", "ward", "exhausted"]:
		return
	enter("curtsy", 2.1, true)


func _on_beaten() -> void:
	homeward = dancers.duplicate()
	dancers.clear()
	freed += homeward.size()
	var lead := lead_rat()
	if lead and colony:
		for id in homeward:
			colony.sim.lure_goal(id, flat(lead.global_position))
	stop_music()
	super()
	get_tree().create_timer(0.65, false).timeout.connect(release_homeward, CONNECT_ONE_SHOT)


func release_homeward() -> void:
	if is_instance_valid(colony) and colony.sim:
		for id in homeward:
			colony.sim.release_lure(id)
	homeward.clear()


func _exit_tree() -> void:
	release()
	release_homeward()
	super()
