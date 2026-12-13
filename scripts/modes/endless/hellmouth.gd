extends RefCounted
## The Hellmouth. The beast's face of a painted doom comes up through the street
## and heaves itself after the Lead Rat. Tongues of rats drag people in, the jaws
## shut on them and on any house they stand in, and what was swallowed is vomited
## as Pups. Smaller maws open under the Crowd; in the end the whole street is a
## jaw, two rows of teeth that shut on a beat with the Lead Rat between them.

const Meshes := preload("res://scripts/modes/endless/maw_meshes.gd")
const MAWS := [1, 1, 3, 5, 6, 7]
const TONGUES := [3, 4, 5, 6, 7, 8]
const PERIOD := [2.1, 1.9, 1.7, 1.5, 1.35, 1.2]
const GAPE := 0.24              # of a cycle the jaws are open by
const SNAP := 0.90              # of a cycle they come down from
const LURCH := 0.34
const ROW := 8                  # teeth to either side of the middle, in the street's jaw
const JAW := 4.4                # between two bites of the street
const TILT := 0.34


class Maw extends RefCounted:
	var at := Vector3.ZERO
	var size := 0.1
	var want := 0.8
	var phase := 0.0
	var snaps := 0
	var hop := -1.0             # through a lurch
	var from := Vector3.ZERO
	var to := Vector3.ZERO
	var retch := 0              # Pups still to come up
	var retch_left := 0.0
	var look := Vector2.ZERO
	var gone := false
	var eaten := 0


class Tongue extends RefCounted:
	var maw: Maw
	var id := 0
	var t := 0.0
	var tip := Vector3.ZERO


var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var maws: Array[Maw] = []
var tongues: Array[Tongue] = []
var swallowed := 0
var fed := 0
var chewed := 0
var jaw := 2.4                  # until the street bites
var jaw_at := Vector3.ZERO
var bites := 0
var _rows: Array[Vector3] = []
var _tongue_left := 0.0


func _init(owner: Node, following := false) -> void:
	if following:
		arms = owner
		maws.append(Maw.new())
		return
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	_open(_goal(1.0), 0.9)


## And Hell Followed borrows just one jaw. No tongues, house bites or
## projectile Pups. The leftovers count towards the next ride.
func follow(at: Vector3, dead: int, price: int) -> void:
	var mouth := maws[0]
	mouth.at = at
	mouth.size = 0.43
	mouth.phase = GAPE + fmod(arms.effects.clock, 0.55) / 0.55 * (1.0 - GAPE)
	swallowed += dead
	fed += dead
	if fed >= price:
		arms.effects.birth(fed / price, throat(mouth))
		fed %= price


func show_jaw() -> void:
	_draw(maws[0])


func power() -> float:
	return 26.0 * maxf(1.0, arms.effects.amount("mortar") + arms.effects.amount("runner")) * arms.scale_damage() * (1.0 + 0.1 * titan.stage)


func main_size() -> float:
	return minf(1.9, (0.86 + 0.11 * titan.stage) * pow(titan.girth(), 0.30))


func _open(at: Vector3, want: float) -> void:
	var maw := Maw.new()
	maw.at = at
	maw.to = at
	maw.want = want
	maw.phase = randf() * 0.2
	maws.append(maw)
	if arms.figures:
		arms.InkEffects.play(arms.get_tree(), &"endless_crater", at, Vector3.ZERO, 3.0 * want)
		arms.InkEffects.mark(arms.get_tree(), &"crack", at, randf() * TAU, 2.2 * want, 4.0)
		GameFeel.shake_camera(arms.get_tree(), 0.10 + 0.10 * want)


## Behind the Lead Rat and off to a side, towards the top of the page: the face
## hides nothing it should not, and it hides nobody who comes.
func _goal(size: float) -> Vector3:
	var h: Vector3 = scene._colony.heading
	var side := Vector3(-h.z, 0, h.x)
	if side.z > 0.0 or (absf(side.z) < 0.05 and side.x * lead.position.x > 0.0):
		side = -side
	var dir := (side * 1.0 - h * 0.25 + Vector3.FORWARD * 0.35).normalized()
	var spot: Vector3 = lead.position + dir * (1.4 + 3.6 * size)
	spot.y = 0.0
	return spot


func throat(maw: Maw) -> Vector3:
	return maw.at + Vector3(0, 0.5, 0.75) * maw.size


func tick(delta: float, strike: bool) -> void:
	if maws.size() < MAWS[titan.stage]:
		var spot := _crowded()
		if spot.is_finite():
			_open(spot, _small())
	maws[0].want = main_size()
	for i in maws.size():
		_maw(maws[i], i, delta, strike)
	for i in range(maws.size() - 1, 0, -1):
		if maws[i].gone and maws[i].size <= 0.06:
			maws.remove_at(i)
	_lick(delta)
	if titan.stage >= 5:
		_street(delta)
	if _rows.size():
		for k in mini(3, _rows.size()):
			var at: Vector3 = _rows.pop_back()
			arms._sweep(at, 4.2, power() * 5.0, "maw", 0, 11.0)
	if arms.figures:
		for maw in maws:
			_draw(maw)


func _small() -> float:
	return randf_range(0.50, 0.72) + 0.06 * titan.stage


func _crowded() -> Vector3:
	var best := Vector3.INF
	var most := 0
	for k in 5:
		var p: Node3D = arms.any(lead.position, 20.0)
		if p == null:
			break
		var at := p.global_position
		var near: bool = at.distance_squared_to(lead.position) < 36.0
		for maw in maws:
			near = near or maw.at.distance_squared_to(at) < pow(3.4 * (maw.want + 0.7), 2.0)
		var many: int = 0 if near else arms.around(at, 4.0).size()
		if many > most:
			most = many
			best = at
	if best.is_finite():
		best.y = 0.0
	return best


# ------------------------------------------------------------------ one maw
func _maw(maw: Maw, i: int, delta: float, strike: bool) -> void:
	maw.size = move_toward(maw.size, 0.0 if maw.gone else maw.want, delta * (2.6 if maw.size < 0.6 or maw.gone else 0.8))
	var before := maw.phase
	maw.phase += delta / (float(PERIOD[titan.stage]) * arms.haste() * (1.0 if i == 0 else 1.15))
	_heave(maw, i, delta)
	if before < SNAP + 0.06 and maw.phase >= SNAP + 0.06 and not maw.gone:
		_snap(maw, i)
	if maw.phase >= 1.0:
		maw.phase = fmod(maw.phase, 1.0)
		maw.snaps += 1
		# Until it has eaten its fill, is left behind, or the great one comes over it.
		if i and (maw.snaps >= 4 or maw.at.distance_to(lead.position) > 26.0 or maw.at.distance_to(maws[0].at) < 2.6 * (maws[0].size + maw.size)):
			maw.gone = true
	var open := maw.phase > GAPE and maw.phase < SNAP
	if maw.retch > 0 and maw.phase > GAPE:
		maw.retch_left -= delta
		if maw.retch_left <= 0.0:
			maw.retch_left = 0.05
			for k in mini(2, maw.retch):
				maw.retch -= 1
				var before_launch: int = arms.flights.size()
				arms._launch("pup", throat(maw) + Vector3(randf_range(-0.8, 0.8), 0.2, 0.4) * maw.size, power() * 0.85, 0)
				if maw.retch == 0 and titan.signature() and arms.flights.size() > before_launch:
					arms.flights[-1]["return_at"] = throat(maw)
	if strike and open and maw.size > 0.3:
		arms._sweep(throat(maw), 2.2 * maw.size * arms.reach(), power() * 1.4, "maw", 0, 2.0)
	if open and posmod(Engine.get_process_frames() + i, 3) == 0:
		_suck(maw, delta * 3.0)


## It drags itself along by its chin: a heave, a landing, a heave.
func _heave(maw: Maw, i: int, delta: float) -> void:
	if i:
		return
	if maw.hop < 0.0:
		var goal := _goal(maw.size)
		var gap := maw.at.distance_to(goal)
		if gap > 40.0:
			maw.at = goal
		elif gap > 2.2 + 0.6 * maw.size and maw.phase < SNAP:
			maw.hop = 0.0
			maw.from = maw.at
			maw.to = maw.at.move_toward(goal, 5.0 + 4.2 * maw.size)
		return
	maw.hop += delta / LURCH
	maw.at = maw.from.lerp(maw.to, smoothstep(0.0, 1.0, floorf(minf(1.0, maw.hop) * 5.0) / 5.0))
	if maw.hop >= 1.0:
		maw.hop = -1.0
		arms._sweep(maw.at, 3.0 * maw.size, power(), "maw", 0, 8.0)
		_chew(maw, 3)
		if arms.figures:
			arms.InkEffects.mark(arms.get_tree(), &"crack", maw.at + Vector3(0, 0, 2.0 * maw.size), randf() * TAU, 1.6 * maw.size, 3.0)
			GameFeel.shake_camera(arms.get_tree(), 0.03 + 0.04 * maw.size)


## The ground slopes into an open mouth.
func _suck(maw: Maw, delta: float) -> void:
	var well := throat(maw)
	var span := (4.0 + 2.4 * maw.size) * arms.reach() as float
	var budget := 40
	for p in arms.around(well, span):
		budget -= 1
		if budget < 0:
			return
		if is_instance_valid(p) and p.is_in_group("crowd"):
			var off: Vector3 = well - p.position
			off.y = 0.0
			if off.length_squared() < span * span and off.length_squared() > 1.0:
				_drag(p, off.normalized() * (2.0 + 1.2 * maw.size) * delta)


func _drag(p: Node3D, by: Vector3) -> void:
	var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(p.position.x + by.x, p.position.z + by.z))
	p.position.x = flat.x
	p.position.z = flat.y


func _snap(maw: Maw, i: int) -> void:
	var struck: int = arms._sweep(maw.at + Vector3(0, 0, 0.4 * maw.size), 3.1 * maw.size * arms.reach(), power() * 4.0, "maw", 0, 9.0)
	maw.eaten += struck
	maw.retch = mini(9, 1 + titan.stage / 2 + arms.tier() / 2 + (struck + fed) / 4) if i == 0 else 1 + struck / 4
	fed = 0
	swallowed += struck
	_chew(maw, 3 if i == 0 else 2)
	if arms.figures:
		if i == 0:
			arms.InkEffects.mark(arms.get_tree(), &"crack", maw.at + Vector3(0, 0, 2.6 * maw.size), randf() * TAU, 2.0 * maw.size, 3.0)
		if struck:
			arms.burst(throat(maw), 0.8 * maw.size, 4, false)
		GameFeel.shake_camera(arms.get_tree(), (0.05 + 0.07 * maw.size) * (1.0 if i == 0 else 0.5))
		if i == 0 and struck > 6:
			GameFeel.hitstop(arms.get_tree(), 0.035, 0.3, 1)


## A house that stands in the jaws is food.
func _chew(maw: Maw, most: int) -> void:
	_houses_in(maw.at, Vector2(2.5, 2.7) * maw.size, most)


func _houses_in(at: Vector3, half: Vector2, most: int) -> void:
	var cell: Vector2i = scene.coordinate_at(at)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house) or house.has_meta("rammed"):
					continue
				var root: Node3D = lot.root
				var off := root.global_position - at
				var wide: float = maxf(lot.size.x, lot.size.y) * 0.42
				if absf(off.x) > half.x + wide or absf(off.z) > half.y + wide:
					continue
				if scene.director.elapsed - float(house.get_meta("battered", -100.0)) < arms.houses.BATTERED:
					continue
				chewed += 1
				fed += 2 if arms.houses.break_house(house, true) else 1
				if arms.figures:
					arms.InkEffects.play(arms.get_tree(), &"endless_rupture", root.global_position, Vector3.ZERO, 4.5)
					GameFeel.shake_camera(arms.get_tree(), 0.2)
				most -= 1
				if most <= 0:
					return


func on_death(_pos: Vector3) -> void:
	fed += 1


# ------------------------------------------------------------------ tongues of rats
func _lick(delta: float) -> void:
	_tongue_left -= delta
	if _tongue_left <= 0.0:
		_tongue_left = 0.10
		if tongues.size() < TONGUES[titan.stage]:
			var maw := maws[randi() % maws.size()] if randf() < 0.5 else maws[0]
			if maw.phase > GAPE and maw.phase < 0.7 and not maw.gone and maw.size > 0.3:
				var p: Node3D = arms.any(throat(maw), (8.0 + 4.0 * maw.size) * arms.reach())
				if p and p.is_in_group("crowd") and p.position.distance_to(throat(maw)) > 3.6 * maw.size:
					var tongue := Tongue.new()
					tongue.maw = maw
					tongue.id = p.get_instance_id()
					tongue.tip = throat(maw)
					tongues.append(tongue)
	for i in range(tongues.size() - 1, -1, -1):
		var tongue := tongues[i]
		var p: Variant = instance_from_id(tongue.id) if is_instance_id_valid(tongue.id) else null
		var maw := tongue.maw
		tongue.t += delta
		var well := throat(maw)
		if maw.gone or tongue.t > 2.2:
			tongues.remove_at(i)
			continue
		if p == null or p.get_node("Infection").is_dead():
			# It comes back with nothing.
			tongue.id = 0
			tongue.tip = tongue.tip.move_toward(well, (10.0 + 4.0 * maw.size) * delta)
			if tongue.tip.distance_to(well) < 1.1 * maw.size:
				tongues.remove_at(i)
			elif arms.figures:
				_draw_tongue(well, tongue.tip + Vector3.UP * 0.6, tongue.t, maw.size)
			continue
		if tongue.t < 0.17:
			tongue.tip = well.lerp(p.position, floorf(tongue.t / 0.17 * 3.0 + 1.0) / 3.0)
		else:
			var off: Vector3 = well - p.position
			off.y = 0.0
			var pull := (10.0 + 4.0 * maw.size) * delta
			if off.length() <= pull + 1.1 * maw.size:
				tongues.remove_at(i)
				swallowed += 1
				fed += 1
				arms._hit(p, power() * 5.0, "maw", 0)
				if not p.get_node("Infection").is_dead():
					continue
				arms.burst(well, 0.5 * maw.size, 2, false)
				continue
			# Off their feet, and over whatever is in the way.
			p.position += off.normalized() * pull
			p.position.y = 0.0
			p.velocity = Vector3.ZERO
			tongue.tip = p.position
		if arms.figures:
			_draw_tongue(well, tongue.tip + Vector3.UP * 0.6, tongue.t, maw.size)


# ------------------------------------------------------------------ the street is a jaw
func _street(delta: float) -> void:
	var before := jaw
	jaw -= delta
	if jaw <= 1.5 and before > 1.5:
		jaw_at = Vector3(lead.position.x, 0, lead.position.z)
		if arms.figures:
			for side: float in [-1.0, 1.0]:
				for k in 5:
					arms.InkEffects.mark(arms.get_tree(), &"crack", jaw_at + Vector3((k - 2) * 7.0, 0, side * 10.0), 0.0, 3.0, 3.0)
			GameFeel.shake_camera(arms.get_tree(), 0.25)
	if jaw < 1.5 and jaw > 0.45:
		# It comes with the Lead Rat until it bites.
		var want := Vector3(lead.position.x, 0, lead.position.z)
		jaw_at = jaw_at.lerp(want, 1.0 - exp(-5.0 * delta))
	if jaw <= 0.30 and before > 0.30:
		bites += 1
		for k in range(-4, 5):
			for z: float in [-5.5, 0.0, 5.5]:
				_rows.append(jaw_at + Vector3(k * 4.6, 0, z))
		_houses_in(jaw_at, Vector2(17.0, 8.0), 4)
		if arms.figures:
			arms.InkEffects.play(arms.get_tree(), &"endless_wave", jaw_at, Vector3.ZERO, 17.0)
			GameFeel.shake_camera(arms.get_tree(), 0.5)
			GameFeel.hitstop(arms.get_tree(), 0.06, 0.2, 1)
	if jaw <= -0.55:
		jaw = JAW * arms.haste()
	if not arms.figures or jaw > 1.5:
		return
	# Up out of the ground, a tremble, then in, then down.
	var t := floorf(jaw * 12.0) / 12.0
	var rise := clampf((1.5 - t) / 0.30, 0.0, 1.0) if t > 0.0 else clampf((t + 0.55) / 0.30, 0.0, 1.0)
	rise = floorf(rise * 4.0) / 4.0
	if rise <= 0.0:
		return
	var shut := clampf((0.45 - t) / 0.16, 0.0, 1.0)
	var off := lerpf(12.5, 5.0, shut * shut) + (0.25 * sin(floorf(arms.clock * 12.0) * 2.2) if shut <= 0.0 else 0.0)
	for side: float in [-1.0, 1.0]:
		for k in range(-ROW, ROW + 1):
			var x := k * 2.45 + (1.2 if side > 0.0 else 0.0)
			var tall := 1.22 + 0.26 * sin(k * 2.7 + side) - 0.02 * absf(k)
			# The rows bow like a jaw does.
			var z := side * (off - 0.006 * x * x * (1.0 - shut))
			# They lie in over the street, so that the page sees the length of both rows.
			var lean := (-0.62 - 0.30 * shut) if side > 0.0 else (1.22 + 0.16 * shut)
			var stand := Basis(Vector3.BACK, 0.10 * sin(k * 1.9 + side) + 0.035 * k * side) * Basis(Vector3.RIGHT, lean) * Basis(Vector3.UP, 0.0 if side > 0.0 else PI)
			arms.figures.place("fang", Transform3D(stand * Basis.from_scale(Vector3(tall, tall * (0.15 + 0.85 * rise), tall)), jaw_at + Vector3(x, 1.5 - 4.0 * (1.0 - rise), z)))


# ------------------------------------------------------------------ as drawn
func pose(maw: Maw) -> int:
	var p := maw.phase
	if p < 0.08 or p >= SNAP + 0.06:
		return 0
	if p < 0.15 or p >= SNAP + 0.03:
		return 1
	if p < GAPE:
		return 2
	if maw.retch > 0:
		return 3
	return 3 if posmod(floori(arms.clock * 5.0), 4) else 2


func _draw(maw: Maw) -> void:
	if maw.size < 0.08:
		return
	var f: Node = arms.figures
	var s := maw.size
	var now := pose(maw)
	var t := floorf(arms.clock * 12.0)
	var squash := 1.0
	var tilt := TILT
	var up := 0.0
	if maw.hop >= 0.0:
		# Heaved up by the chin, then down on it.
		var h := floorf(minf(1.0, maw.hop) * 5.0) / 5.0
		up = sin(PI * h) * 1.0 * s
		tilt += sin(PI * h) * 0.22
		squash = 1.0 + 0.10 * sin(TAU * h)
	if now == 0 and maw.phase >= SNAP:
		squash = 0.88
	var roll := sin(t * 1.7) * (0.05 if maw.retch > 0 and now == 3 else 0.015)
	var stand := Basis(Vector3.RIGHT, tilt) * Basis(Vector3.UP, roll)
	var at := maw.at + Vector3.UP * (0.55 * s + up)
	f.place("maw%d" % now, Transform3D(stand * Basis.from_scale(Vector3(s * (2.0 - squash), s * squash, s * (2.0 - squash))), at))
	f.place("maw_stone", Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3(maw.at.x, 0.0, maw.at.z)))
	# The eyes roll: a new place to look three times a second, up when it bites.
	var want := Vector2(sin(floorf(arms.clock * 2.6 + maw.snaps) * 2.4), cos(floorf(arms.clock * 2.6) * 1.7))
	if now <= 1 and maw.phase >= SNAP:
		want = Vector2(0, -1.4)
	for side: float in [-1.0, 1.0]:
		var e := Vector3(Meshes.EYES.x * side, Meshes.EYES.y, Meshes.EYES.z)
		var turn := Basis(Vector3.BACK, -0.45 * want.x) * Basis(Vector3.RIGHT, 0.42 + 0.36 * want.y)
		f.place("maw_eye", Transform3D((stand * turn).scaled(Vector3.ONE * s), at + stand * e * s))
	# What it is about to bring up shows between its teeth.
	if now >= 2:
		var rats := mini(9, 3 + maw.retch) if maw.retch > 0 else 3
		for k in rats:
			var a := k * 2.4 + t * 0.35
			f.draw_body("rat", at + stand * Vector3(cos(a) * 1.0, 0.75 + 0.35 * absf(sin(t * 0.9 + k)), 0.75 + sin(a) * 0.9) * s, a, 0.0, 1.0 + 0.3 * s)


## Red, as thick as a man where it leaves the mouth, with rats along it and one on
## the end of it that bites.
func _draw_tongue(from: Vector3, to: Vector3, t: float, size: float) -> void:
	var off := to - from
	var long := off.length()
	if long < 0.8:
		return
	var links := clampi(int(long / 1.1), 2, 12)
	var dir := off / long
	var side := Vector3(-dir.z, 0, dir.x)
	var beat := floorf(t * 12.0)
	var last := from
	for k in links:
		var u := (k + 1.0) / links
		var wave := sin(u * 6.0 - beat * 1.1) * 0.5 * sin(u * PI)
		var at := from.lerp(to, u) + side * wave + Vector3.UP * (0.9 * sin(u * PI))
		var fat := lerpf(0.62, 0.26, u) * (0.7 + 0.5 * size)
		var step := at - last
		arms.figures.place("lick", Transform3D(Basis.looking_at(-step, Vector3.UP) * Basis.from_scale(Vector3(fat, fat, step.length())), last))
		if k % 2 or k == links - 1:
			arms.figures.draw_body("rat", at + Vector3.UP * fat * 0.5, atan2(-dir.x, -dir.z), 0.0, 1.9 if k == links - 1 else 1.3)
		last = at
