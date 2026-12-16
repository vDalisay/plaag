extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
var patient: Person
var patient_seed := 0.0
var bottle: Node3D
var _flask_from: Vector3
var vein: MeshInstance3D
var fumes: Array[Node3D] = []
var plume_at := 0.0
var _second_dose := false
var _bow_pose := "bow"
const FLASK_RELEASE := 0.38
const PURGE_RADIUS := 5.0
const GAPE_REACH := 4.6
const GAPE_HALF := 0.85
const LANCE_REACH := 6.5
const TURNS := ["flask", "lance", "vapour", "bleed", "gape", "flask"]
const LESSER_TURNS := ["flask", "bleed", "flask", "vapour"]
var bled := 0
var interrupted := 0


## Three of his eight attendants arrive in winding linen. They are ordinary
## bitable members of this retinue, counted against the same Crowd capacity.
func admit_patients(crowd: Node, band: RefCounted) -> void:
	for i in mini(3, crowd.CAP - crowd.count()):
		var offset := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 3.0) * 3.2
		var p: Person = crowd.recruit(band, crowd.free_spot(global_position + offset), Vector2(i / 3.0, 0))
		p.role = "flagellant"
		p.prop = ""


func _build() -> void:
	super()
	if figure:
		bottle = Marks.token(self, "bottle", 0.085)
		bottle.hide()
		vein = Marks.band(self)
		for i in 3 if Settings.effects_level == 0 else 6:
			var fume := Marks.token(self, "fume", 0.041)
			fume.hide()
			fumes.append(fume)


func enter(pose: String, seconds: float, exposed := false, keep_zone := false) -> void:
	_bow_pose = action + "_rest" if pose == "bow" and action in ["flask", "vapour", "bleed"] else "bow"
	super(pose, seconds, exposed, keep_zone)


func pose_action() -> String:
	return _bow_pose if action == "bow" else super()


func _gape(lead: Node3D) -> void:
	enter("gape", 1.40)
	aim(lead.global_position)
	arc(GAPE_REACH, GAPE_HALF)


func _lance(lead: Node3D) -> void:
	aim(defence.target(lead.global_position))
	enter("lance", 1.25)
	thrust(LANCE_REACH, 0.75)


func _start_move(move_name: String, lead: Node3D, double := false) -> void:
	match move_name:
		"flask":
			_second_dose = double
			begin_flask(defence.target(lead.global_position + (lead as CharacterBody3D).velocity * 0.38))
		"vapour":
			enter("vapour", 2.0)
			circle(global_position, PURGE_RADIUS)
		"bleed":
			begin_bleeding()
		"gape":
			_gape(lead)
		"lance":
			_lance(lead)


func playground_move(move_name: String) -> bool:
	match move_name:
		"bleed":
			# The empty square has no retinue. Show the real interrupted drain.
			aim(lead_rat().global_position)
			begin_bleeding(true)
			return true
		"flask", "vapour":
			if not playground_in_range(PURGE_RADIUS if move_name == "vapour" else 14.0):
				return false
		"gape", "lance":
			if has_meta("journeyman") or not playground_in_range(5.0 if move_name == "gape" else LANCE_REACH):
				return false
		_:
			return super(move_name)
	_start_move(move_name, lead_rat())
	return true


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "bow":
			enter("walk", 1.65)
		"walk":
			if flat_dist(global_position, target_at) > 14:
				enter("walk", 0.5)
				return
			var lesser := has_meta("journeyman")
			var moves := LESSER_TURNS if lesser else TURNS
			var turn := beat_count % moves.size()
			var move_name: String = moves[turn]
			if move_name == "gape" and flat_dist(global_position, lead.global_position) > 5.0:
				move_name = "flask"
			beat_count += 1
			_start_move(move_name, lead, turn == (2 if lesser else 5))
		"flask":
			_finish_flask()
			if _second_dose:
				# A second dose cuts off the escape path, with its own full tell.
				_second_dose = false
				begin_flask(defence.target(lead.global_position + (lead as CharacterBody3D).velocity * 0.32))
			else:
				enter("bow", 1.75, true)
		"vapour":
			smash(zone)
			if colony:
				Impact.boom(colony, global_position, PURGE_RADIUS, 5.8, 4.0, 1.0, -1, true, "impact", self)
			Vfx.play(get_tree(), &"cleanse_pulse", global_position, Vector3.ZERO, PURGE_RADIUS)
			if figure:
				Vfx.play(get_tree(), &"ward_swing", global_position, heading, PURGE_RADIUS, 0.0, PI)
			enter("bow", 1.8, true)
		"gape":
			smash(zone)
			if colony:
				Impact.sweep(colony, global_position, GAPE_REACH, 5.6, 6.0, 1.0, heading, GAPE_HALF, true, "impact", self)
			if figure:
				Vfx.play(get_tree(), &"ward_swing", global_position, heading, GAPE_REACH, 0.0, GAPE_HALF)
			enter("gape_rest", 1.5, true)
		"lance":
			strike_thrust(lead)
			if figure:
				Vfx.play(get_tree(), &"groove", zone.danger_center, heading, LANCE_REACH, 0.18)
			enter("lance_rest", 1.3, true)
		"gape_rest", "lance_rest":
			enter("walk", 2.3 - duration)
		"bleed":
			if patient_ok():
				patient.infection.bite(101.0 / maxf(0.001, patient.infection.gain_multiplier), 0, &"town")
				infection.cleanse(7.0)
				bled += 1
				Vfx.play(get_tree(), &"heal", global_position)
			else:
				interrupted += 1
			patient = null
			if vein:
				vein.hide()
			enter("bow", 2.0, true)


func begin_bleeding(forced := false) -> void:
	patient = nearest_patient()
	if patient:
		patient_seed = patient.seed_value
		aim(patient.global_position)
	elif not forced:
		enter("bow", 2.2, true)
		return
	enter("bleed", 2.55, true)


func nearest_patient() -> Person:
	var crowd := get_tree().get_first_node_in_group("crowd_host")
	var near := 12.0
	var best: Person
	for p: Person in crowd.people if crowd else []:
		if p.band.boss != self or p.role != "flagellant" or p.held or p.infection.is_infected() or p.infection.is_dead():
			continue
		var d := flat_dist(p.global_position, global_position)
		if d < near:
			near = d
			best = p
	return best


func patient_ok() -> bool:
	return (
		is_instance_valid(patient)
		and patient.seed_value == patient_seed
		and patient.is_in_group("townsfolk")
		and not patient.held
		and not patient.infection.is_infected()
		and not patient.infection.is_dead()
		and flat_dist(global_position, patient.global_position) <= 14.0
	)


func begin_flask(at: Vector3) -> void:
	aim(at)
	enter("flask", 1.35)
	circle(focus, 2.4)


func _finish_flask() -> void:
	smash(zone)
	clear_zone()
	if bottle:
		bottle.hide()
	vitriol(focus)
	Impact.land(lead_rat(), focus, 0.3, heading)
	Impact.jolt(lead_rat(), focus, 0.6)
	if colony:
		Impact.boom(colony, focus, 2.4, 4.0, 5.0, 1.0, -1, true, "impact", self)


func vitriol(at: Vector3) -> void:
	leave_throw(at, 2.0, 6.0, "vitriol", 0.7, 4)


## Take the raised glove before the throw turns him towards the mark.
func release_flask(volley := false) -> Vector3:
	var held := "dose_aloft" if volley else "aloft1"
	if has_meta("journeyman"):
		held = "aloft"
	var pose: Dictionary = Figure.Foundry.KINDS[figure.drawn].POSES[held]
	figure._frame = -1  # Expose the throw even between two drawings.
	return figure.block.to_global(pose.right)


func during(delta: float, _lead: Node3D) -> void:
	# Hunt poses him after subtracting this tick. Match that phase on release.
	var phase := 1.0 - maxf(0.0, remaining - delta) / duration
	if action == "flask" and bottle and phase >= FLASK_RELEASE:
		if not bottle.visible:
			_flask_from = release_flask()
			bottle.show()
		Marks.fly_flask(bottle, _flask_from, focus, inverse_lerp(FLASK_RELEASE, 1.0, phase), figure.scale_by)
	plume_at -= delta
	if plume_at > 0:
		return
	plume_at = 0.21 if Settings.effects_level > 0 else 0.42
	var t := 1.0 - remaining / duration
	for i in fumes.size():
		var fume := fumes[i]
		fume.visible = action == "vapour"
		if fume.visible:
			var u := fmod(t * 1.35 + float(i % 2) * 0.45, 1.0)
			var dir := heading.rotated(Vector3.UP, TAU * i / fumes.size() + 0.18 * u)
			fume.global_position = global_position + dir * (0.6 + 3.1 * u) + Vector3.UP * (0.28 + 0.74 * sin(PI * u))
			fume.scale = Vector3.ONE * (0.35 + 0.75 * sin(PI * u))
	if action == "vapour":
		Vfx.play(get_tree(), &"herb", global_position, Vector3.ZERO, 1.0 + 3.0 * t)
	if action == "bleed" and vein:
		vein.visible = patient_ok()
		if vein.visible:
			var a := global_position + Vector3.UP * 1.8
			var b := patient.global_position + Vector3.UP
			Marks.stroke(
				vein, PackedVector3Array([a, a.lerp(b, 0.45) + Vector3.UP * 0.5, b]), 0.15, Pigment.KEY, Marks.over_crowd(self)
			)


func raid_pose(warded: bool) -> void:
	super(warded)
	_second_dose = false
	if bottle:
		bottle.hide()
		vein.hide()
	for fume in fumes:
		fume.visible = warded
	plume_at = 0.0


func _on_beaten() -> void:
	for fume in fumes:
		fume.hide()
	if bottle:
		bottle.hide()
		vein.hide()
	super()
