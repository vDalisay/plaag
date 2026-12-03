extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const MOST := 18
var dancers := PackedInt32Array()
var notes: Array[Sprite3D] = []
var stave: MeshInstance3D
var trail := PackedVector3Array()
var music_from := Vector3.ZERO
var music_to := Vector3.ZERO
var width := 1.0
var count_in := 0.0
var turn := 1.0
var peak_held := 0
var freed := 0

func _build() -> void:
	super()
	if figure:
		stave = Marks.band(self)
		for i in (5 if Settings.effects_level == 0 else 9):
			var note := Marks.token(self,"note",0.054)
			notes.append(note)
			note.hide()

func travel(delta: float, lead: Node3D) -> void:
	var away := flat(global_position-lead.global_position)
	var distance := away.length()
	away = away.normalized()
	var dir := away.rotated(Vector3.UP,turn*0.52)
	if distance > 12:
		dir = -away
	elif distance > 6:
		dir = away.rotated(Vector3.UP,turn*1.52)
	approach(global_position+dir,walk_speed,delta)

func advance(lead: Node3D) -> void:
	match action:
		"entrance","walk":
			if flat_dist(global_position,lead.global_position) > 16:
				enter("walk",0.6)
				return
			aim(lead.global_position)
			music_from = flat(global_position)
			width = 1.0 + dancers.size()*0.055
			music_to = music_from + heading*(13.0+dancers.size()*0.24)
			enter("note",1.65)
			sound(false,dancers.size() > 3)
			count_in = 0.0
		"note":
			stop_music()
			beat_count += 1
			if beat_count % 3 == 0:
				enter("curtsy",2.5,true)
			else:
				enter("walk",2.6)
		"curtsy":
			turn *= -1.0
			enter("walk",1.7)

func during(delta: float, _lead: Node3D) -> void:
	count_in -= delta
	if count_in > 0.0:
		return
	count_in = 1.0/12.0
	var here := flat(global_position)
	if trail.is_empty() or trail[0].distance_to(here) > 0.52:
		trail.insert(0,here)
		if trail.size() > MOST*2:
			trail.resize(MOST*2)
	if action == "note":
		var t := 1.0-remaining/duration
		var end := music_from.lerp(music_to,minf(1.0,t*1.9))
		if t > 0.30 and colony and dancers.size() < MOST:
			dancers.append_array(colony.sim.lure_adults(music_from,end,width,mini(2,MOST-dancers.size())))
			peak_held = maxi(dancers.size(),peak_held)
		if stave:
			var points := PackedVector3Array()
			for i in notes.size():
				var u := float(i)/(notes.size()-1)
				var wave := sin(u*TAU*1.5-t*6.0)
				var p := music_from.lerp(end,u) + heading.cross(Vector3.UP)*wave*width*0.42
				p.y = 0.48+0.38*wave
				points.append(p)
				notes[i].global_position = p + Vector3.UP*0.38
				notes[i].visible = true
			Marks.stroke(stave,points,0.12*width)
			stave.show()
	if not colony:
		return
	for i in range(dancers.size()-1,-1,-1):
		var id := dancers[i]
		if not colony.sim.has_rat(id):
			dancers.remove_at(i)
			continue
		var k := (i+1)*2
		var p := trail[k] if k < trail.size() else trail[-1] - heading*0.54*(k-trail.size()+1)
		colony.sim.lure_goal(id,p + heading.cross(Vector3.UP)*sin(age*6.0-i)*0.28)

func stop_music() -> void:
	if stave:
		stave.hide()
	for note in notes:
		note.hide()

func release() -> void:
	if is_instance_valid(colony) and colony.sim:
		for id in dancers:
			colony.sim.release_lure(id)
	freed += dancers.size()
	dancers.clear()

func _on_bitten(_chunk: float) -> void:
	super(_chunk)
	if is_beaten or dancers.is_empty():
		return
	release()
	stop_music()
	Vfx.play(get_tree(),&"boss_break",global_position)
	enter("curtsy",2.1,true)

func _on_beaten() -> void:
	release()
	stop_music()
	super()

func _exit_tree() -> void:
	release()
	super()

