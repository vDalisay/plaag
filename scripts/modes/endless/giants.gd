extends Node
## Births past the Colony's limit are not lost. They feed giants, one after the
## other and each greater than the last, that hunt the street round the Lead Rat.
## Fed enough, they knot their tails into a Rat King, which goes wherever the
## Lead Rat is steering and charges with its Surge.

const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
## Births fed before giant k appears, and before they knot together.
const HATCH := [1, 80, 220, 480, 900, 1400]
const KNOT := 2200
const HEADS := 8
## The gallop: how far one cycle carries a giant, and when it is off the ground.
const STRIDE := 1.5
const LUNGE_TIME := 0.5
const CARRY_TIME := 1.25
const TOSSED := 6
## Round the knot: each rat's place, size and reach, so that no two are alike.
const PLACE := [0.00, 0.06, -0.07, 0.04, -0.03, 0.08, -0.05, 0.02]
const BUILD := [1.00, 0.86, 0.96, 1.10, 0.92, 1.02, 0.88, 1.14]
const TURNS := [0, 5, 2, 7, 4, 1, 6, 3]      # whose bite it is

var arms: Node
var lead: Node3D
var mass := 0
var king := false
var beasts: Array[Dictionary] = []
var king_at := Vector3.ZERO
var king_turn := 0.0
var _hunt_left := 0.0
var _tossed: Array[Dictionary] = []
var _uncut := PackedStringArray()
var _keys := PackedStringArray()
var _cuts := {}
var _lock := Mutex.new()
var _work := -1
var _pull := Vector3.ZERO
var _bite_seen := -1


func setup(owner_arms: Node) -> void:
	arms = owner_arms
	lead = arms.lead


func feed(count: int) -> void:
	mass = mini(100000, mass + count)
	while not king and beasts.size() < HATCH.size() and mass >= HATCH[beasts.size()]:
		var k := beasts.size()
		beasts.append({"pos": lead.position - arms.scene._colony.heading * (3.0 + k), "vel": Vector3.ZERO, "grown": 0.2, "goal": null, "step": k * 0.7,
			"lunge": 0.0, "rest": 0.6 * k, "carry": 0.0, "still": 0.0, "high": 0.0, "roof": 0.0, "look": 0.1 * k, "landed": false})
	if not king and mass >= KNOT:
		king = true
		king_at = lead.position + arms.scene._colony.heading * 4.0
		_pull = arms.scene._colony.heading
		arms.scene.crown_rat_king()


func size_of(k: int) -> float:
	return 2.3 + 0.55 * k + minf(2.4, sqrt(maxf(0.0, mass - HATCH[k]) / 90.0))


func king_size() -> float:
	return 3.4 + minf(3.6, sqrt((mass - KNOT) / 300.0))


## What the cutaway must keep in sight besides the Lead Rat.
func in_view() -> Array[Vector3]:
	var points: Array[Vector3] = []
	if king:
		var size := king_size()
		for k in 4:
			points.append(king_at + Vector3(cos(TAU * k / 4), 0.0, sin(TAU * k / 4)) * size * 0.9 + Vector3.UP * 0.4)
	return points


func tick(delta: float, strike: bool) -> void:
	if mass <= 0:
		return
	if arms.figures:
		_cut_ahead()
		_draw_tossed(delta)
	if king:
		_king(delta, strike)
		return
	_hunt_left -= delta
	var look := _hunt_left <= 0.0
	if look:
		_hunt_left = 0.35
	_shoulder()
	for k in beasts.size():
		_beast(k, delta, strike, look)


## No giant runs through another: they shoulder each other aside.
func _shoulder() -> void:
	for k in beasts.size():
		for j in k:
			var apart: Vector3 = (beasts[k].pos as Vector3) - (beasts[j].pos as Vector3)
			apart.y = 0.0
			var room := 0.60 * (size_of(k) + size_of(j)) * minf(beasts[k].grown, beasts[j].grown)
			var gap := apart.length()
			if gap < room:
				var push := (apart / gap if gap > 0.05 else Vector3.RIGHT.rotated(Vector3.UP, k * 2.4)) * (room - gap) * 0.12
				beasts[k].pos += push
				beasts[j].pos -= push


## The Rat King's drawings: cut on other threads from the first giant on, and
## inked here, at most one a frame.
func _cut_ahead() -> void:
	if _keys.is_empty():
		_keys = Rats.king_keys()
		_uncut = _keys.duplicate()
		_work = WorkerThreadPool.add_group_task(_cut, _keys.size(), 2, false, "Rat King")
	if _uncut.is_empty():
		return
	_lock.lock()
	var cut: Array = _cuts.get(_uncut[0], [])
	_lock.unlock()
	if cut.is_empty():
		return
	Rats.ink_king(arms.figures, _uncut[0], cut)
	_uncut.remove_at(0)
	if _uncut.is_empty():
		_finish_cutting()


func _cut(i: int) -> void:
	var cut := Rats.cut_king(_keys[i])
	_lock.lock()
	_cuts[_keys[i]] = cut
	_lock.unlock()


func _finish_cutting() -> void:
	if _work >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_work)
	_work = -1
	_cuts.clear()


func _exit_tree() -> void:
	_finish_cutting()


# ------------------------------------------------------------------ giants
func _beast(k: int, delta: float, strike: bool, look: bool) -> void:
	var b := beasts[k]
	var size := size_of(k)
	b.grown = minf(1.0, b.grown + delta * 0.9)
	if look:
		var prey: Node3D = arms.any(lead.position, 16.0)
		b.goal = prey.global_position if prey else null
	# At heel on its own side of the Lead Rat, never on top of it; the greater ones
	# in the row ahead.
	var side: float = (-1.0 if k % 2 else 1.0) * (3.8 + 0.8 * (k / 2))
	var h: Vector3 = arms.scene._colony.heading
	var heel: Vector3 = lead.position + Vector3(-h.z, 0, h.x) * side + h * (k / 2 - 1) * size * 1.15
	var goal: Vector3 = b.goal if b.goal != null else heel
	var to := goal - (b.pos as Vector3)
	to.y = 0.0
	var pace := 11.0 if b.goal != null else 9.0
	var lunging: float = b.lunge
	b.rest -= delta
	if lunging > 0.0:
		lunging = maxf(0.0, lunging - delta)
		# It sinks back on its haunches, then goes the whole way at once.
		pace = 3.0 if lunging > LUNGE_TIME * 0.72 else (17.0 if lunging > LUNGE_TIME * 0.35 else 5.0)
		if float(b.lunge) > LUNGE_TIME * 0.35 and lunging <= LUNGE_TIME * 0.35:
			_snap(b, size)
		b.lunge = lunging
	elif b.goal != null and b.rest <= 0.0 and to.length() < size * 1.5 + 2.0 and float(b.grown) >= 1.0:
		b.lunge = LUNGE_TIME
		b.rest = 1.1 + 0.25 * k
	b.vel = (b.vel as Vector3).lerp(to.limit_length(1.0) * pace, 1.0 - exp(-(9.0 if lunging > 0.0 else 4.5) * delta))
	b.pos += b.vel * delta
	if (b.pos as Vector3).distance_to(lead.position) > 26.0:
		b.pos = heel
	var speed := (b.vel as Vector3).length()
	b.step += speed * delta
	b.still = 0.0 if speed > 1.6 else float(b.still) + delta
	b.carry = maxf(0.0, float(b.carry) - delta)
	if arms.figures:
		_draw_beast(b, k, size, h, speed, delta)
	if strike:
		arms._sweep(b.pos, size * 0.85, 34.0 + mass * 0.4, "giant", 0, 5.0 + size)


func _draw_beast(b: Dictionary, k: int, size: float, h: Vector3, speed: float, delta: float) -> void:
	var figures: Node = arms.figures
	var grown: float = size * float(b.grown)
	var face: Vector3 = b.vel if speed > 0.7 else (b.get("face", h) as Vector3)
	b.face = face
	var yaw := atan2(-face.x, -face.z)
	# Houses are no obstacle: it goes up the wall and over the roof.
	b.look -= delta
	if b.look <= 0.0:
		b.look = 0.12
		b.roof = _roof(b.pos)
	var climbing := float(b.roof) - float(b.high)
	b.high = move_toward(b.high, b.roof, delta * (17.0 if climbing > 0.0 else 22.0))
	var high := floorf(float(b.high) * 3.0) / 3.0
	var cycle := fposmod(float(b.step) / (STRIDE * size), 1.0)
	var pose := mini(3, floori(cycle * 4.0))
	var lift := 0.0
	var pitch := 0.0
	if float(b.lunge) > 0.0:
		var left: float = float(b.lunge) / LUNGE_TIME
		pose = 4 if left > 0.72 else (5 if left > 0.35 else 6)
		lift = 0.10 * size if pose == 5 else 0.0
	elif climbing > 0.8:
		pose = Rats.BEAST_CLIMB
		pitch = 0.25
	elif float(b.still) > 0.5:
		pose = Rats.BEAST_SIT
		# It sniffs, left and right.
		yaw += 0.35 * [0.0, 1.0, 1.0, 0.0, -1.0, -1.0, -0.3, 0.0][posmod(floori(arms.clock * 4.0) + k, 8)]
	else:
		# Off the ground for half of it, highest at the second drawing.
		lift = [0.0, 0.17, 0.26, 0.10][pose] * size * 0.8
		pitch = [-0.06, 0.16, 0.0, -0.14][pose]
		var down := pose == 3 or pose == 0
		if down and not b.landed and speed > 4.0:
			_land(b.pos, size, face)
		b.landed = down
	if not b.landed and float(b.lunge) <= 0.0 and pose > 3:
		b.landed = true
	var shake := 0.0
	if float(b.carry) > 0.0:
		shake = 0.30 * (1.0 if floori(float(b.carry) * 12.0) % 2 else -1.0)
	var at: Vector3 = b.pos + Vector3.UP * (high + lift * float(b.grown))
	var body := Basis.from_euler(Vector3(pitch, yaw + shake, 0.0))
	figures.place("beast%d" % pose, Transform3D(body.scaled(Vector3.ONE * grown), at))
	if float(b.carry) > 0.0:
		var mouth := at + body * Vector3(0, 0.22, -0.78) * grown
		var hang := Basis(Vector3.UP, yaw + shake * 1.8) * Basis(Vector3.BACK, 0.25 * signf(shake))
		figures.place("carried", Transform3D(hang.scaled(Vector3.ONE * 1.35), mouth))
		if float(b.carry) - delta <= 0.0 and _tossed.size() < TOSSED:
			_tossed.append({"pos": mouth, "vel": Vector3(face.x, 0, face.z).normalized() * 7.0 + Vector3.UP * 8.0 + body.x * 5.0 * signf(shake), "turn": randf() * TAU})


## The ground takes it: dust, and a jolt that grows with the beast.
func _land(at: Vector3, size: float, face: Vector3) -> void:
	arms.InkEffects.play(get_tree(), &"giant_land", at, face, size)
	GameFeel.shake_camera(get_tree(), 0.02 + 0.022 * maxf(0.0, size - 2.5))


## The jaws shut. Now and then somebody is still in them.
func _snap(b: Dictionary, size: float) -> void:
	var face: Vector3 = (b.vel as Vector3).normalized()
	var mouth: Vector3 = b.pos + face * size * 0.75
	var struck: int = arms._sweep(mouth, size * 0.45 + 0.6, 34.0 + mass * 0.4, "giant", 0, 6.0 + size)
	if not arms.figures:
		return
	arms.InkEffects.play(get_tree(), &"bitten", mouth, face, size * 0.8)
	if struck > 0:
		arms.InkEffects.play(get_tree(), &"gore", mouth, face, 1.2 + 0.2 * size)
		if float(b.carry) <= 0.0 and randf() < 0.45:
			b.carry = CARRY_TIME


func _draw_tossed(delta: float) -> void:
	for i in range(_tossed.size() - 1, -1, -1):
		var body := _tossed[i]
		body.vel.y -= 26.0 * delta
		body.pos += body.vel * delta
		body.turn += delta * 9.0
		if body.pos.y <= 0.3:
			arms.InkEffects.play(get_tree(), &"gore", Vector3(body.pos.x, 0.0, body.pos.z), body.vel, 1.6)
			_tossed.remove_at(i)
			continue
		var turn := floorf(float(body.turn) * 2.0) / 2.0
		arms.figures.place("carried", Transform3D(Basis.from_euler(Vector3(turn, turn * 0.7, 0.4)).scaled(Vector3.ONE * 1.35), body.pos))


## How high the roof over `at` stands; 0 in the street.
func _roof(at: Vector3) -> float:
	for house: Dictionary in arms.scene._houses:
		var root: Node3D = house.root
		if not is_instance_valid(root) or house.cut or at.distance_squared_to(root.global_position) > 100.0:
			continue
		if is_instance_valid(house.house) and house.house.has_meta("broken"):
			continue
		var inside: Vector3 = (house.inv as Transform3D) * at
		for box: Array in house.boxes:
			var middle: Vector3 = box[0]
			var half: Vector3 = box[1]
			if absf(inside.x - middle.x) < half.x and absf(inside.z - middle.z) < half.z:
				var top := 0.0
				for other: Array in house.boxes:
					top = maxf(top, other[0].y + other[1].y)
				return top * 0.86
	return 0.0


# ------------------------------------------------------------------ the Rat King
## Eight great rats bound by the tail. Each pulls its own way, in its own time, and
## they bite in turn; those in front win, and the rest are dragged.
func _king(delta: float, strike: bool) -> void:
	var size := king_size()
	var h: Vector3 = arms.scene._colony.heading
	var ahead := (13.0 if lead.surging else 6.5) + size * 0.7
	var goal: Vector3 = lead.position + h * ahead
	var before := king_at
	# It comes on in heaves.
	var heave := 1.0 + 0.55 * sin(floorf(arms.clock * 12.0) / 12.0 * 9.0)
	king_at = king_at.lerp(goal, 1.0 - exp(-(4.2 if lead.surging else 2.6) * heave * delta))
	if king_at.distance_to(goal) > 34.0:
		king_at = goal
	var clear := king_at - lead.position
	var least := size * 0.9 + 2.6
	if clear.length() < least:
		king_at = lead.position + (clear.normalized() if clear.length() > 0.1 else h) * least
	var moved := (king_at - before) / maxf(delta, 0.001)
	moved.y = 0.0
	_pull = _pull.lerp(moved, 1.0 - exp(-6.0 * delta))
	king_turn += delta * (0.16 + 0.03 * minf(12.0, _pull.length()))
	if arms.figures:
		_draw_king(size)
	if strike:
		var struck: int = arms._sweep(king_at, size * 1.35, 400.0 + mass, "giant", 0, 10.0 + size)
		if arms.figures and before.distance_to(king_at) > 0.02 and arms.thud_left <= 0.0:
			arms.thud_left = 0.2
			arms.InkEffects.mark(get_tree(), &"crack", king_at, king_turn, size * 0.35, 1.8)
			if struck:
				GameFeel.shake_camera(get_tree(), 0.10 + 0.02 * size)


func _draw_king(size: float) -> void:
	var figures: Node = arms.figures
	var drawing := floori(arms.clock * 12.0)
	var turn := floorf(king_turn * 12.0) / 12.0
	var speed := _pull.length()
	var way := _pull.normalized() if speed > 0.4 else Vector3.ZERO
	# Whose turn it is to bite, and how far into it: crouch, gape, gape, snap, snap, hold.
	var bite := drawing / 6
	var biter: int = TURNS[bite % HEADS]
	var into := drawing % 6
	var knot_at := king_at + Vector3.UP * size * 0.20
	var tug := Vector3.ZERO
	for k in HEADS:
		var own := sin(float(floori(drawing / (4.0 + k % 3))) * 2.4 + k * 1.9)
		var a: float = turn + TAU * k / HEADS + PLACE[k] + own * 0.05
		var out := Vector3(cos(a), 0, sin(a))
		var rat: float = size * 0.65 * BUILD[k]
		var strain := maxf(0.0, out.dot(way))
		var drag := maxf(0.0, -out.dot(way))
		var pose := posmod(drawing / (2 if strain > 0.3 else 4) + k, 2)
		# Every one on its own beat.
		var hop: float = 0.0
		var beat := posmod(drawing + k * 5, 7 + k % 4)
		if beat < 3:
			hop = [0.07, 0.13, 0.05][beat] * size * (1.0 - drag * 0.7)
		var far := size * (0.85 + 0.10 * strain - 0.07 * drag + 0.03 * own)
		var yaw := atan2(-out.x, -out.z) + own * 0.10
		var pitch := 0.0
		if k == biter and into > 0:
			pose = 2 if into < 3 else 3
			far += size * [0.0, 0.10, 0.20, 0.24, 0.14, 0.05][into]
			hop = size * [0.0, 0.10, 0.06, 0.0, 0.0, 0.0][into]
		elif drag > 0.4:
			# Hauled along backwards, claws in the ground.
			pose = 1
			pitch = 0.10
			yaw += 0.16 * float(posmod(drawing / 2 + k, 3) - 1)
		var key := "king%d%d" % [k, pose]
		var at := king_at + out * far + Vector3.UP * hop
		tug += out * (far - size * 0.85)
		if figures.pools.has(key):
			figures.place(key, Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)).scaled(Vector3.ONE * rat), at))
		# Its tail, taut to the knot.
		if figures.pools.has("cord"):
			var root := at - out * rat * 0.50 + Vector3.UP * rat * 0.20
			figures.draw_bar("cord", root + out * rat * 0.04, knot_at + out * size * 0.20 + Vector3.UP * size * 0.02, size * 0.80)
		if k == biter and into == 3 and bite != _bite_seen:
			_bite_seen = bite
			var mouth := at + out * rat * 0.8
			arms.InkEffects.play(get_tree(), &"bitten", mouth, out, rat * 0.7)
			arms.InkEffects.play(get_tree(), &"giant_land", mouth, out, rat * 0.7)
	# The knot is pulled about between them, and wears the crown.
	knot_at += tug * 0.16
	var key := "knot%d" % (drawing / 2 % 3)
	if figures.pools.has(key):
		figures.place(key, Transform3D(Basis(Vector3.UP, -turn * 0.6).scaled(Vector3.ONE * size * 0.80), knot_at + Vector3.UP * size * 0.02))
	if figures.pools.has("fangs"):
		var tip := tug / maxf(size, 0.1)
		var nod: float = [0.0, 0.05, 0.02, -0.04, -0.06, -0.01][drawing / 2 % 6]
		var stand := Basis(Vector3.RIGHT, -0.62 + nod) * Basis(Vector3.BACK, -tip.x * 0.8 + nod)
		figures.place("fangs", Transform3D((stand * Basis(Vector3.UP, 0.2 * sin(turn * 2.0))).scaled(Vector3.ONE * size * 0.44), knot_at + Vector3(0, 0.48 + absf(nod), 0.0) * size))
