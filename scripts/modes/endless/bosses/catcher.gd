extends "res://scripts/modes/endless/bosses/hunt.gd"
const SWEEP_REACH := 4.55
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Hound := preload("res://scripts/modes/endless/bosses/hound.gd")
const HOUND := preload("res://scenes/game/terrier.tscn")
var dogs: Array[Hound] = []
var leashes: Array[MeshInstance3D] = []
var bait: Node3D
var bait_at := Vector3.ZERO
var bait_time := 0.0
var drawn := PackedInt32Array()
var ink_at := 0.0
var lost := 0
var loose := false


func _ready() -> void:
	super()
	if figure:
		bait = Marks.token(self, "trap", 0.062)
		bait.hide()
	for i in 2:
		var dog := HOUND.instantiate() as Terrier
		dog.set_script(Hound)
		var hound := dog as Hound
		hound.master = self
		hound.name = "Terrier%d" % (i + 1)
		hound.flank = -1.0 if i == 0 else 1.0
		hound.wander_bounds = Rect2()
		hound.top_level = true
		add_child(hound)
		hound.global_position = global_position + Vector3.RIGHT * hound.flank
		hound.scale = Vector3.ONE * 1.12
		hound.infection.gain_cap = 4.5
		hound.infection.gain_half = 1.6
		hound.infection.ward_left = 2.0
		hound.infection.died.connect(_lost_dog)
		dogs.append(hound)
		if figure:
			leashes.append(Marks.band(self))


func _lost_dog() -> void:
	if is_beaten:
		return
	lost += 1
	if raid.active or raid.exhausted > 0.0:
		return
	var lead := lead_rat()
	if lead:
		aim(defence.target(lead.global_position))
	enter("rage", 1.3)
	arc(SWEEP_REACH, 1.05)


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "walk":
			if flat_dist(global_position, target_at) > 10:
				enter("walk", 0.5)
				return
			aim(target_at)
			beat_count += 1
			match beat_count % 3:
				1:
					enter("whistle", 1.0, true)
					sound(true)
				2:
					enter("bait", 1.0, true)
				0:
					enter("taunt", 2.4, true)
		"whistle":
			loose = not loose
			for dog in dogs:
				if is_instance_valid(dog) and not dog.is_dead():
					if loose:
						dog.heel = false
					else:
						dog.recall()
			enter("walk", 2.8)
		"bait":
			clear_bait()
			bait_at = defence.target(flat(lead.global_position) + heading.cross(Vector3.UP) * 2.5)
			bait_time = 5.0
			if bait:
				bait.global_position = bait_at + Vector3.UP * 0.36
				bait.show()
			enter("walk", 2.0)
		"taunt":
			aim(target_at)
			enter("rage", 1.05)
			arc(SWEEP_REACH, 1.05)
		"rage":
			if colony:
				Impact.sweep(colony, global_position, SWEEP_REACH, 5.4, 5.0 + lost, 1.0, heading, 1.05, true, "rage_sweep", self)
			enter("walk", 2.3)


func attack_reach() -> float:
	return SWEEP_REACH


func travel(delta: float, lead: Node3D) -> void:
	var d := flat_dist(global_position, lead.global_position)
	if d > 2.8:
		approach(lead.global_position, 5.5 if d > 11 else walk_speed + lost * 0.8, delta)
	else:
		var step := heading.cross(Vector3.UP) * sin(age * 0.8)
		approach(global_position + step, walk_speed * 0.55, delta)


func during(delta: float, _lead: Node3D) -> void:
	bait_time = maxf(0, bait_time - delta)
	ink_at -= delta
	if ink_at > 0.0:
		return
	ink_at = 1.0 / 12.0
	if figure:
		for i in dogs.size():
			var dog := dogs[i]
			var line := leashes[i]
			# His Journeyman keeps one dog on a cord, low in his fist; the other runs at heel without.
			var lesser := has_meta("journeyman")
			line.visible = is_instance_valid(dog) and dog.heel and not dog.is_dead() and (i == 0 or not lesser)
			if line.visible:
				var a := global_position + Vector3.UP * (1.0 if lesser else 2.1)
				var b := dog.global_position + Vector3.UP * 0.46
				Marks.stroke(
					line,
					PackedVector3Array([a, a.lerp(b, 0.44) - Vector3.UP * 0.48, b]),
					0.082,
					Color("191512"),
					Marks.over_crowd(self)
				)
	if bait_time <= 0.0:
		clear_bait()
	elif colony:
		if drawn.size() < 5:
			drawn.append_array(colony.sim.lure_adults(bait_at, bait_at, 4.0, 5 - drawn.size()))
		if bait_time < 4.2 and Impact.pin(colony, bait_at, 0.85, 1.0):
			Impact.land(lead_rat(), bait_at, 0.18)
			Vfx.play(get_tree(), &"trap_snap", bait_at)
			clear_bait()


func clear_bait() -> void:
	bait_time = 0.0
	if bait:
		bait.hide()
	if is_instance_valid(colony) and colony.sim:
		for id in drawn:
			colony.sim.release_lure(id)
	drawn.clear()


func _on_beaten() -> void:
	clear_bait()
	for line in leashes:
		line.hide()
	for dog in dogs:
		if is_instance_valid(dog) and not dog.is_dead():
			dog.recall()
	super()


func _exit_tree() -> void:
	clear_bait()
	super()
