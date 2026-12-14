extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const MOST := 18
const CAPTURE := 0.60

class Melody extends DangerZone:
	var from := Vector3.ZERO
	var end := Vector3.ZERO
	var half := 1.0

	func danger_contains(p: Vector3) -> bool:
		var ground := Vector3(p.x, 0.0, p.z)
		return Geometry3D.get_closest_point_to_segment(ground, from, end).distance_squared_to(ground) <= half * half


var dancers := PackedInt32Array()
var notes: Array[Node3D] = []
var stave: MeshInstance3D
var trail := PackedVector3Array()
var music_from := Vector3.ZERO
var music_to := Vector3.ZERO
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
		stave = Marks.band(self)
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
	return remaining - duration * (1.0 - CAPTURE)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "walk":
			if flat_dist(global_position, target_at) > 16:
				enter("walk", 0.6)
				return
			aim(target_at)
			music_from = flat(global_position)
			tune_dir = heading
			width = 1.0 + dancers.size() * 0.055
			tune_length = 13.0 + dancers.size() * 0.24
			strongest = maxi(strongest, dancers.size())
			enter("note", 1.65)
			var lane := Melody.new()
			lane.from = music_from
			lane.end = music_from + tune_dir * tune_length
			lane.half = width
			lane.set_meta(&"own_mark", true)
			lane.set_circle((lane.from + lane.end) * 0.5, tune_length * 0.5 + width, time_until_impact())
			add_child(lane)
			lane.activate()
			lane.add_to_group(&"piper_lanes")
			zone = lane
			sound(false, dancers.size() > 3)
			count_in = 0.0
			note_sounded = false
		"note":
			stop_music()
			beat_count += 1
			if beat_count % 3 == 0:
				enter("curtsy", 2.5, true)
			else:
				enter("walk", 2.6)
		"curtsy":
			turn *= -1.0
			enter("walk", 1.7)


func during(delta: float, lead: Node3D) -> void:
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
		music_to = music_from + tune_dir * tune_length
		var end := music_from.lerp(music_to, minf(1.0, t * 1.9))
		# Let the fixed aim pose and the full lane read before the first capture.
		if t >= CAPTURE and not note_sounded:
			note_sounded = true
			Impact.land(lead, music_from, 0.22, tune_dir)
		if t >= CAPTURE and colony and dancers.size() < MOST:
			dancers.append_array(colony.sim.lure_adults(music_from, end, width, mini(2, MOST - dancers.size())))
			peak_held = maxi(dancers.size(), peak_held)
		if stave:
			var points := PackedVector3Array()
			var lift := Marks.over_crowd(self)
			for i in notes.size():
				var u := float(i) / (notes.size() - 1)
				var wave := sin(u * TAU * 1.5 - t * 6.0)
				var p := music_from.lerp(end, u) + tune_dir.cross(Vector3.UP) * wave * width * 0.42
				p.y = 0.48 + 0.38 * wave
				points.append(p)
				var flow := fmod(u + t * 0.65, 1.0)
				var crest := sin(flow * TAU * 1.5 - t * 6.0)
				notes[i].global_position = (
					music_from.lerp(end, flow)
					+ tune_dir.cross(Vector3.UP) * crest * width * 0.42
					+ Vector3.UP * (0.86 + 0.38 * crest)
					+ lift
				)
				notes[i].visible = true
			Marks.stroke(stave, points, 0.12 * width, Pigment.KEY, lift)
			stave.show()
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


func stop_music() -> void:
	if voice:
		voice.stop()
	if stave:
		stave.hide()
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
