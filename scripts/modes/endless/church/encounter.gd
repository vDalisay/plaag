extends CharacterBody3D
## Circles are pooled and telegraph exactly the core that Impact strikes.
signal fallen
const Impact := preload("res://scripts/game/impact.gd")
const Print := preload("res://scripts/modes/endless/church/street_print.gd")
const CAP := 12
enum { PROCESSION, WARNING, OPEN }
var game: Node
var kind: String
var pilgrimage: int
var infection := InfectionComponent.new()
var bearers: Array[Node3D] = []
var zones: Array[DangerZone] = []
var burns := PackedFloat32Array()
var state := PROCESSION
var left := 1.4
var strokes := 0
var chain_bites := 0.0
var chain_anchor := Vector3.ZERO
var chain_link: Node3D
var raining := false
var second_choir := false
var answer_pending := false
var aimed := Vector3.ZERO
var facing := Vector3.FORWARD
var art: Node2D

func _init(which: String, round_node: Node, return_number: int) -> void:
	kind = which
	game = round_node
	pilgrimage = return_number
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.42
	shape.shape = ball
	shape.position.y = 0.6
	add_child(shape)
	_install_target(self, infection, 0.1)
	infection.died.connect(_fall)
	infection.bitten.connect(_bite_chain)
	if kind == "inquisitor":
		chain_link = Node3D.new()
		var link := InfectionComponent.new()
		link.name = "Infection"
		link.gain_cap = 1.0
		link.bitten.connect(_bite_chain)
		chain_link.add_child(link)
		add_child(chain_link)
	if kind == "reliquary":
		for sign_x: int in [-1, 1]:
			var bearer := Node3D.new()
			bearer.position = Vector3(sign_x * 2.4, 0, 0.65)
			var life := InfectionComponent.new()
			_install_target(bearer, life, 38.0)
			add_child(bearer)
			bearers.append(bearer)
			life.died.connect(_drop_pole.bind(bearer))

func _install_target(target: Node3D, life: InfectionComponent, cap: float) -> void:
	target.add_to_group("townsfolk")
	life.name = "Infection"
	life.cleanse_rate = 0.8
	life.gain_cap = cap
	life.gain_half = 2.5
	target.add_child(life)

func _ready() -> void:
	for i in CAP:
		var zone := DangerZone.new()
		add_child(zone)
		zones.append(zone)
		burns.append(0.0)
	if DisplayServer.get_name() != "headless":
		art = Print.new()
		add_child(art)

func _drop_pole(bearer: Node3D) -> void:
	bearers.erase(bearer)
	bearer.remove_from_group("townsfolk")
	bearer.queue_free()
	if bearers.is_empty():
		_open(4.0)

func _bite_chain(chunk: float) -> void:
	if kind == "inquisitor" and state == WARNING:
		chain_bites += chunk
		if chain_bites >= 16:
			_open(4.0)

func _open(seconds: float) -> void:
	if chain_link and chain_link.is_in_group("townsfolk"):
		chain_link.remove_from_group("townsfolk")
	for zone in zones:
		if zone.is_active():
			zone.remove_from_group(DangerZone.GROUP)
	state = OPEN
	left = seconds
	infection.gain_cap = (20.0 if kind == "archangel" else 30.0) / (1 + 0.18 * pilgrimage)
	if not bearers.is_empty():
		infection.gain_cap = 0.1

func _physics_process(delta: float) -> void:
	if infection.is_dead() or game.director.has_ended():
		return
	var prey: Vector3 = game._rat.global_position
	prey.y = 0
	left -= delta
	for i in CAP:
		burns[i] = maxf(0, burns[i] - delta)
	if state == WARNING:
		if chain_link:
			chain_link.global_position = global_position.lerp(prey, 0.75)
			if prey.distance_to(chain_anchor) > 5.5:
				_open(4.0)
				return
		var waiting := false
		for i in CAP:
			var zone := zones[i]
			if not zone.is_active():
				continue
			zone.danger_time_left -= delta
			if zone.danger_time_left > 0:
				waiting = true
				continue
			zone.remove_from_group(DangerZone.GROUP)
			burns[i] = 0.5
			Impact.boom(game._colony, zone.danger_center, zone.danger_radius, zone.danger_radius + 1.4, 10.0, 1.5 + 0.25 * pilgrimage)
			if game._rat.is_dead:
				return
		if not waiting:
			if answer_pending:
				burns.fill(0.0)
				answer_pending = false
				raining = true
				_rain(prey, facing.cross(Vector3.UP), 1.35)
			else:
				var recovery := 3.8 if second_choir else 3.2
				_open(0.8 if kind == "inquisitor" else recovery)
	elif state == OPEN:
		if left <= 0:
			state = PROCESSION
			left = maxf(0.8, 2.0 - pilgrimage * 0.25)
			infection.gain_cap = 0.1
	else:
		var to := prey - global_position
		if to.length() > 3.2:
			var speed := minf(10.0, 4.2 + to.length() * 0.08 + pilgrimage * 0.4)
			var collision := move_and_collide(to.normalized() * speed * delta)
			if collision:
				var side := Vector3.UP.cross(collision.get_normal()).normalized()
				if side.dot(to) < 0:
					side = -side
				move_and_collide(side * speed * delta)
		if left <= 0 and to.length() < 15:
			_warn(prey)

func _mark(slot: int, at: Vector3, radius: float, when: float) -> void:
	zones[slot].set_circle(at, radius, when)
	zones[slot].activate()

func _warn(prey: Vector3) -> void:
	state = WARNING
	strokes += 1
	aimed = prey
	facing = global_position.direction_to(prey)
	if facing.length_squared() < 0.1:
		facing = Vector3.RIGHT
	var side := facing.cross(Vector3.UP)
	var wind := maxf(0.85, 1.55 - 0.12 * pilgrimage)
	match kind:
		"reliquary":
			for i in 5:
				_mark(i, aimed + facing * (i - 2) * 2.5, 1.65, wind + i * 0.07)
		"inquisitor":
			chain_anchor = prey
			chain_bites = 0
			chain_link.global_position = global_position.lerp(prey, 0.75)
			chain_link.add_to_group("townsfolk")
			_mark(0, prey, 5.5, wind + 0.65)
		"bell":
			# Twelve stations around the lip. Three consecutive silent stations
			# on either side leave aisles wide enough for a moving Colony.
			var radius := clampf(global_position.distance_to(prey), 4.5, 11)
			var slot := 0
			for i in 12:
				if i % 6 >= 3:
					continue
				var spoke := facing.rotated(Vector3.UP, TAU * i / 12)
				_mark(slot, global_position + spoke * radius, radius * 0.32, wind)
				slot += 1
		"archangel":
			# Once the seal splits, each sword stroke calls down a second choir.
			second_choir = second_choir or infection.value >= 48
			raining = not second_choir and strokes % 2 == 0
			answer_pending = second_choir
			if raining:
				_rain(aimed, side, wind)
			else:
				for i in 11:
					_mark(i, aimed + side * (i - 5) * 2.6, 2.15, wind + i * 0.09)

func _rain(at: Vector3, side: Vector3, wind: float) -> void:
	for i in 9:
		var spiral := side.rotated(Vector3.UP, i * 2.4) * sqrt(float(i)) * 2.4
		_mark(i, at + spiral, 1.8, wind + 0.12 * i)

func _fall() -> void:
	remove_from_group("townsfolk")
	for zone in zones:
		if zone.is_active():
			zone.remove_from_group(DangerZone.GROUP)
	fallen.emit()
	queue_free()

