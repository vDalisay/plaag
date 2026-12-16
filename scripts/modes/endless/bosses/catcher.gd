extends "res://scripts/modes/endless/bosses/hunt.gd"
const SWEEP_REACH := 4.55
const DROP_RADIUS := 2.4
const SNARE_REACH := 7.5
const TURNS := ["whistle", "bait", "drop", "sweep", "snare"]
const LESSER_TURNS := ["whistle", "bait", "sweep"]
const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Hound := preload("res://scripts/modes/endless/bosses/hound.gd")
const HOUND := preload("res://scenes/game/terrier.tscn")
var dogs: Array[Hound] = []
var leashes: Array[MeshInstance3D] = []
var bait: Node3D
var bait_at := Vector3.ZERO
var bait_time := 0.0
var _flying := false
var _jaws: DangerZone
var drawn := PackedInt32Array()
var ink_at := 0.0
var lost := 0
var loose := false


func _ready() -> void:
	super()
	if figure:
		# His bait, a small gin and its cheese (throw_meshes.gd), smaller than his volley's jaws.
		bait = Marks.token(self, "bait", 1.0)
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
	if raid.active or raid.exhausted > 0.0 or raid.shrug.active:
		return
	if _flying:
		clear_bait()
	var lead := lead_rat()
	if lead:
		aim(defence.target(lead.global_position))
	_rage(1.3)


func _rage(warning: float) -> void:
	enter("rage", warning)
	arc(SWEEP_REACH, 1.05)


func _drop(lead: Node3D) -> void:
	enter("drop", 1.30)
	aim(lead.global_position)
	focus = flat(global_position) + heading * 3.2
	circle(focus, DROP_RADIUS)


func _snare(lead: Node3D) -> void:
	enter("snare", 1.20)
	aim(lead.global_position)
	thrust(SNARE_REACH, 0.9)
	_jaws = world_zone("Jaws", focus)
	_jaws.set_meta(&"priority_telegraph", true)
	_jaws.set_circle(focus, 1.3, duration)


func clear_zone() -> void:
	if is_instance_valid(_jaws):
		_jaws.retire()
	_jaws = null
	super()


func _start_move(move_name: String, lead: Node3D) -> void:
	if move_name not in ["drop", "snare"]:
		aim(defence.target(lead.global_position))
	match move_name:
		"whistle":
			enter("whistle", 1.0, true)
			sound(true)
		"bait":
			enter("bait", 1.0, true)
		"sweep":
			enter("taunt", 2.4, true)
		"rage":
			_rage(1.05)
		"drop":
			_drop(lead)
		"snare":
			_snare(lead)


func playground_move(move_name: String) -> bool:
	match move_name:
		"whistle", "bait":
			if not playground_in_range(10.0):
				return false
		"sweep", "rage":
			if not playground_in_range(SWEEP_REACH):
				return false
		"drop":
			if has_meta("journeyman") or not playground_in_range(6.0):
				return false
		"snare":
			if has_meta("journeyman") or not playground_in_range(9.0, 4.0):
				return false
		_:
			return super(move_name)
	_start_move(move_name, lead_rat())
	return true


func advance(lead: Node3D) -> void:
	var target_at := defence.target(lead.global_position)
	match action:
		"entrance", "walk":
			if flat_dist(global_position, target_at) > 10:
				enter("walk", 0.5)
				return
			var distance := flat_dist(global_position, lead.global_position)
			var moves := LESSER_TURNS if has_meta("journeyman") else TURNS
			var move_name: String = moves[beat_count % moves.size()]
			if move_name == "drop" and distance > 6.0:
				move_name = "sweep"
			elif move_name == "snare" and (distance < 4.0 or distance > 9.0):
				move_name = "whistle"
			_start_move(move_name, lead)
			beat_count += 1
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
			if not _flying:
				_lob(lead)
			_flying = false
			bait_time = 10.0
			Squares.crush(get_parent(), bait_at, 0.85)
			Impact.land(lead, bait_at, 0.22, heading)
			Impact.jolt(lead, bait_at, 0.44)
			if bait:
				bait.scale = Vector3.ONE
				bait.global_position = bait_at + Vector3.UP * 0.04
				bait.show()
			enter("walk", 2.0)
		"taunt":
			_start_move("rage", lead)
		"rage":
			smash(zone)
			if colony:
				Impact.sweep(colony, global_position, SWEEP_REACH, 5.4, 5.0 + lost, 1.0, heading, 1.05, true, "rage_sweep", self)
			if figure:
				var bite := global_position + heading * 4.3
				Vfx.play(get_tree(), &"trap_snap", bite)
				Vfx.play(get_tree(), &"bitten", bite, heading, 1.0, 1.6)
				Vfx.play(get_tree(), &"ward_swing", global_position, heading.rotated(Vector3.UP, 0.70), SWEEP_REACH, 0.0, 0.35)
			enter("rage_rest", 0.9, true)
		"drop":
			smash(zone)
			if colony:
				Impact.boom(colony, focus, DROP_RADIUS, 4.4, 7.0, 1.0, -1, true, "impact", self)
			Impact.land(lead, focus, 0.5)
			if figure:
				Vfx.play(get_tree(), &"great_crater", focus, Vector3.ZERO, DROP_RADIUS * 0.6)
				for i in 4:
					var foot := heading.rotated(Vector3.UP, PI * 0.25 + i * PI * 0.5)
					Vfx.play(get_tree(), &"trap_snap", focus + foot * DROP_RADIUS)
			enter("drop_rest", 1.6, true)
		"snare":
			strike_thrust(lead, _jaws)
			Vfx.play(get_tree(), &"trap_snap", focus)
			enter("snare_rest", 1.4, true)
		"rage_rest", "drop_rest", "snare_rest":
			enter("walk", 2.3 - duration)


func attack_reach() -> float:
	return SWEEP_REACH


func travel(delta: float, lead: Node3D) -> void:
	var d := flat_dist(global_position, lead.global_position)
	approach(lead.global_position, 5.5 if d > 11 else walk_speed + lost * 0.8, delta, 2.8)


func set_trap(at: Vector3, radius: float) -> void:
	leave_throw(at, radius, 10.0, "trap", 1.0, 5)
	if sites.back().step(0.0, self):
		sites.pop_back().retire()


func _lob(lead: Node3D) -> void:
	clear_bait()
	_flying = true
	bait_at = defence.target(flat(lead.global_position) + heading.cross(Vector3.UP) * 2.5)


func during(delta: float, lead: Node3D) -> void:
	if _jaws:
		_jaws.danger_time_left = maxf(remaining, 0.01)
	if action == "bait" and remaining - delta <= 0.30:
		if not _flying:
			_lob(lead)
		if bait:
			var u := clampf(1.0 - (remaining - delta) / 0.30, 0.0, 1.0)
			bait.global_position = Marks.toss(global_position + Vector3.UP * 2.1, bait_at + Vector3.UP * 0.04, u, 2.4)
			bait.scale = Vector3.ONE * 1.5
			bait.show()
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
	if _flying:
		return
	if bait_time <= 0.0:
		clear_bait()
	elif colony:
		if drawn.size() < 5:
			drawn.append_array(colony.sim.lure_adults(bait_at, bait_at, 4.0, 5 - drawn.size()))
		var caught: bool = bait_time < 9.2 and lead.can_take_hit() and flat_dist(lead.position, bait_at) <= 0.85
		if caught:
			lead.hit(1.0, bait_at, kind, self)
		if caught or (bait_time < 9.2 and Impact.pin(colony, bait_at, 0.85, 1.0)):
			Impact.land(lead_rat(), bait_at, 0.18)
			Vfx.play(get_tree(), &"trap_snap", bait_at)
			clear_bait()


func clear_bait() -> void:
	_flying = false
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
