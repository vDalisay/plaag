extends "res://scripts/modes/endless/bosses/hunt.gd"
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
var patient: Person
var patient_seed := 0.0
var bottle: Node3D
var vein: MeshInstance3D
var fumes: Array[Node3D] = []
var plume_at := 0.0
var _second_dose := false
const PURGE_RADIUS := 5.0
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


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "bow":
			enter("walk", 1.65)
		"walk":
			if flat_dist(global_position, target_at) > 14:
				enter("walk", 0.5)
				return
			beat_count += 1
			match beat_count % 4:
				1, 3:
					var runner := lead as CharacterBody3D
					_second_dose = beat_count % 4 == 3
					begin_flask(defence.target(lead.global_position + runner.velocity * 0.38))
				0:
					enter("vapour", 2.0)
					circle(global_position, PURGE_RADIUS)
				2:
					begin_bleeding()
		"flask":
			_finish_flask()
			if _second_dose:
				# A second dose cuts off the escape path, with its own full tell.
				_second_dose = false
				begin_flask(defence.target(lead.global_position + (lead as CharacterBody3D).velocity * 0.32))
			else:
				enter("bow", 1.75, true)
		"vapour":
			if colony:
				Impact.boom(colony, global_position, PURGE_RADIUS, 5.8, 4.0, 1.0, -1, true, "impact", self)
			Vfx.play(get_tree(), &"cleanse_pulse", global_position, Vector3.ZERO, PURGE_RADIUS)
			enter("bow", 1.8, true)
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


func begin_bleeding() -> void:
	patient = nearest_patient()
	if not patient:
		enter("bow", 2.2, true)
		return
	patient_seed = patient.seed_value
	aim(patient.global_position)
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
	clear_zone()
	if bottle:
		bottle.hide()
	var fire := WeaponComponent.FirePatch.new()
	fire.setup(_props, 2.4, 2.7, 0.15)
	fire.lethal_followers = true
	fire.position = focus
	get_parent().add_child(fire)
	if colony:
		Impact.boom(colony, focus, 2.4, 4.0, 5.0, 1.0, -1, true, "impact", self)


func during(delta: float, _lead: Node3D) -> void:
	var t := 1.0 - remaining / duration
	if action == "flask" and bottle and t >= 0.38:
		var u := clampf((t - 0.38) / 0.62, 0.0, 1.0)
		bottle.show()
		bottle.global_position = global_position.lerp(focus, u) + Vector3.UP * (2.7 * (1 - u) + 3.5 * sin(PI * u))
		bottle.rotation.z = -4.5 * u
	plume_at -= delta
	if plume_at > 0:
		return
	plume_at = 0.21 if Settings.effects_level > 0 else 0.42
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
