extends RefCounted
## The Great Bubo. The sores of pox.gd with their bounds taken off. A mother sore
## heaves up the cobbles and beats: every beat runs out through the veins and
## splits whatever is ripe, and each burst seeds two more. Boils grow on roofs until
## the house splits like fruit, and the sick swell like bladders, stagger and burst
## over the next ones. It grows in force and pace, not in ink: one great bubo, three
## half as big and eight small are all that stand, the rest withers, and round the
## Lead Rat there is paper.

const Meshes := preload("res://scripts/modes/endless/pox_meshes.gd")
const Beasts := preload("res://scripts/modes/endless/beast_figures.gd")
const CAP := [6, 8, 9, 10, 11, 11]
const LARGE := [0, 1, 1, 2, 2, 3]           # of them half the mother's size
const WIDE := 1.8               # what a burst of it reaches and does over a Weeping Sore's
const STRONG := 3.2
const CATCH := 8.5              # and how far it sickens
const RIPEN := [4.6, 3.9, 3.1, 2.4, 1.9, 1.5]
const BEAT := [3.9, 3.2, 2.6, 2.1, 1.65, 1.25]
const SICK := [8, 16, 30, 48, 66, 84]       # bladders at once
const SHOWN := [3, 4, 5, 6, 7, 8]           # of them drawn as bladders
const ROOFS := [0, 1, 1, 1, 2, 2]           # of the large ones
const FAST := 27.0              # metres a second a beat runs at
const SWELL := 2.3              # from sick to burst
const RINGS := [7.0, 12.0, 17.0, 22.0]      # how far out a beat strikes, as it gets there
const LEASH := 18.0             # the mother dives and comes up nearer past this
const DIVE := 0.5
const STREAM := 22              # rats on the beat

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D
var pox: RefCounted
var heart_at := Vector3.ZERO
var heart: RefCounted           # its own sore, the veins' root
var wave := -100.0              # how far the last beat has run
var beat_left := 1.2
var since_beat := 9.0
var up := 0.0                   # 0..1 out of the ground
var diving := false
var sick := {}                  # person -> seconds swollen
var popped := 0
var roofs: Array[RefCounted] = []
var _sick_left := 0.0
var _root_left := 0.0
var _roof_left := 1.5
## Turned on the Colony (Wrath, which never plants it): the mother sore's own cut,
## none of our red in it (pox_meshes.gd mother(foe)), cut off the main thread as the
## Wrath takes the form.
static var _foe_cut: Array = []
static var _foe_task := -1


func _init(owner: Node, plant := true) -> void:
	titan = owner
	arms = titan.arms
	scene = titan.scene
	lead = titan.lead
	pox = arms.pox
	if not plant:
		if arms.figures:
			_prepare_foe()
		return
	pox.bubo = self
	_plant()
	pox.rewrite()


func cap() -> int:
	return CAP[titan.stage]


func ripening() -> float:
	return RIPEN[titan.stage] * lerpf(1.0, arms.haste(), 0.5)


func sowing() -> float:
	return [1.2, 0.9, 0.65, 0.45, 0.35, 0.25][titan.stage] * arms.haste()


func power() -> float:
	return pox.power() * (1.0 + 0.1 * titan.stage)


func size() -> float:
	return [0.80, 0.94, 1.08, 1.22, 1.36, 1.50][titan.stage] * minf(1.15, 1.0 + 0.02 * titan.girth())


## How far from the mother's middle its roots end.
func wide() -> float:
	return 3.5 * size()


## Whether a sore may come up at `at`: not under the mother, nor near the Lead Rat.
func has_room(at: Vector3, room: float) -> bool:
	return not pox.in_pool(at, 1.0 + room * 1.5) and at.distance_to(heart_at) > wide() + room and not out_of_view(at)


func out_of_view(at: Vector3) -> bool:
	return absf(at.x - lead.position.x) > 30.0 or absf(at.z - lead.position.z) > 20.0


## Lub, dub: 1 as the beat leaves it, less at the second, nothing between.
func pulse() -> float:
	var t := floorf(since_beat * 12.0)
	return [1.0, 1.0, 0.35, 0.8, 0.45, 0.15][int(t)] if t < 6.0 else 0.0


# ------------------------------------------------------------------ the mother
func _plant() -> void:
	var h: Vector3 = scene._colony.heading
	var side := Vector3(-h.z, 0, h.x) * (1.0 if randf() < 0.5 else -1.0)
	if side.z > 0.2:
		side = -side                # to the page's far side of the Lead Rat
	var spot: Vector3 = lead.position + h * 3.0 + side * (pox.POOL + 2.5 + wide())
	var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(spot.x, spot.z))
	heart_at = Vector3(flat.x, 0, flat.y)
	up = 0.0
	diving = false
	heart = pox.Sore.new()
	heart.at = heart_at
	heart.size = 2.0 * size()
	heart.ripe = INF
	wave = -100.0
	arms._sweep(heart_at, 3.6 * size() * arms.reach(), power() * 3.0, "pox", 0, 12.0)
	if arms.figures:
		arms.InkEffects.play(arms.get_tree(), &"endless_crater", heart_at, Vector3.ZERO, 3.4 * size())
		arms.InkEffects.mark(arms.get_tree(), &"crack", heart_at, randf() * TAU, 2.6 * size(), 4.0)
		GameFeel.shake_camera(arms.get_tree(), 0.14 + 0.04 * titan.stage)


func _root() -> void:
	var want: int = 3 + int(titan.stage) / 2
	if heart.links.size() >= want:
		return
	var near: Array = pox.sores.filter(func(s: RefCounted) -> bool:
		return s.house == null and not heart.links.has(s) and s.at.distance_squared_to(heart_at) < 15.0 * 15.0 and s.links.size() < 5)
	near.sort_custom(func(a: RefCounted, b: RefCounted) -> bool: return a.at.distance_squared_to(heart_at) < b.at.distance_squared_to(heart_at))
	for s: RefCounted in near.slice(0, want - heart.links.size()):
		pox._link(heart, s)


func tick(delta: float, _strike: bool) -> void:
	since_beat += delta
	wave += FAST * delta
	up = move_toward(up, 0.0 if diving else 1.0, delta / DIVE)
	var gap: float = heart_at.distance_to(lead.position)
	if not diving and (gap > LEASH or up >= 1.0 and gap < pox.POOL + wide() * 0.85):
		diving = true
		heart.split = 0.0           # the veins let go of it
	elif diving and up <= 0.0:
		_plant()
		pox.rewrite()
	_root_left -= delta
	if _root_left <= 0.0:
		_root_left = 0.3
		_root()
		_seed_round()
	_roof_left -= delta
	if _roof_left <= 0.0:
		_roof_left = 2.0
		_roof()
	beat_left -= delta
	if beat_left <= 0.0 and not diving:
		beat_left = BEAT[titan.stage] * arms.haste()
		since_beat = 0.0
		wave = 0.0
		arms._sweep(heart_at, 5.0 * size() * arms.reach(), power() * 2.0, "pox", 0, 9.0)
		if arms.figures:
			GameFeel.shake_camera(arms.get_tree(), 0.05 + 0.03 * titan.stage)
	# The beat strikes everybody it passes under, further out as it grows.
	for k in mini(4, 2 + int(titan.stage) / 2):
		if wave >= RINGS[k] and wave < RINGS[k] + FAST * delta and not diving:
			arms._sweep(heart_at, RINGS[k], power() * 2.2, "pox", 1, 3.0)
	# Whatever is ripe goes as the beat passes under it.
	for s in pox.sores:
		if s.age >= s.ripe and s.due == INF:
			var away: float = s.at.distance_to(heart_at)
			if away <= wave and away > wave - FAST * delta - 2.5:
				s.due = pox.clock
	_swell(delta)
	if arms.figures:
		_draw()


## It never quite dies out round the mother.
func _seed_round() -> void:
	for attempt in 4:
		if pox.living() >= cap():
			return
		var a := randf() * TAU
		var at := heart_at + Vector3(cos(a), 0, sin(a)) * (wide() + 1.5 + randf() * 9.0)
		var near: Node3D = arms.any(lead.position, 24.0) if attempt % 4 else null
		pox.sow(near.global_position if near else at, _girth())


func _girth() -> float:
	if _large() < LARGE[titan.stage] and randf() < 0.4:
		return randf_range(1.45, 1.70)
	return randf_range(0.66, 0.92)


func _large() -> int:
	var n := 0
	for s in pox.sores:
		n += int(s.split < 0.0 and s.size > 1.3)
	return n


var _bud_ready := 0.0

## Every burst seeds two: towards people if there are any.
func on_burst(s: RefCounted) -> void:
	if titan.signature() and arms.clock >= _bud_ready and not s.house and s.age >= s.ripe:
		var back: Vector3 = arms.along_trail(6.0)
		var dir: Vector3 = (back - lead.position).normalized()
		if dir.is_zero_approx():
			dir = -scene._colony.heading
		if pox.sow(s.at + dir * 5.0, 0.8, s):
			_bud_ready = arms.clock + ripening()
	arms.depth = 1
	arms.cause = "pox"
	for q in arms.around(s.at, CATCH):
		if is_instance_valid(q) and q.global_position.distance_squared_to(s.at) < CATCH * CATCH:
			q.get_node("Infection").catch_plague(4.0 + titan.stage, 10.0 + 5.0 * titan.stage)
	arms.depth = 0
	arms.cause = ""
	for i in 2:
		var at: Vector3 = s.at + Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU) * randf_range(2.6, 6.5)
		var near: Node3D = arms.any(s.at, 11.0) if randf() < 0.8 else null
		if near:
			at = near.global_position
		pox.sow(at, _girth(), s)
	if s.house and is_instance_valid(s.house):
		_split_house(s)


# ------------------------------------------------------------------ roofs
func _roof() -> void:
	roofs = roofs.filter(func(s: RefCounted) -> bool: return s.split < 0.0 and is_instance_valid(s.house))
	if roofs.size() >= ROOFS[titan.stage] or _large() >= LARGE[titan.stage]:
		return
	var best: Node3D
	var best_at := Vector3.ZERO
	var best_gap := 24.0 * 24.0
	var cell: Vector2i = scene.coordinate_at(lead.position)
	for x in range(-1, 2):
		for z in range(-1, 2):
			var chunk: Variant = scene.chunks.get(cell + Vector2i(x, z))
			if chunk == null:
				continue
			for lot: Dictionary in chunk._houses:
				var house: Variant = lot.get("house")
				if house == null or not is_instance_valid(house) or house.has_meta("rammed") or house.has_meta("broken") or house.has_meta("bubo") or house.visual == null:
					continue
				var gap: float = lot.root.global_position.distance_squared_to(lead.position) * randf_range(0.5, 1.5)
				if gap < best_gap and not out_of_view(lot.root.global_position) and not pox.in_pool(lot.root.global_position, 4.0):
					best_gap = gap
					best = house
					best_at = lot.root.global_position
	if best == null:
		return
	best.set_meta("bubo", true)
	var s: RefCounted = pox.Sore.new()
	s.at = Vector3(best_at.x, 0, best_at.z)
	s.size = randf_range(1.6, 1.8)
	s.ripe = maxf(3.2, ripening() * 1.6)
	s.turn = randf_range(-0.7, 0.7)
	s.house = best
	pox._tie(s, null)
	pox.sores.append(s)
	roofs.append(s)


func _split_house(s: RefCounted) -> void:
	var house: Node3D = s.house
	house.visual.scale = Vector3.ONE
	# A roof that only splits is left its hole, and may swell again.
	if not arms.houses.break_house(house, true):
		house.remove_meta("bubo")
	for i in 3:
		var a := randf() * TAU
		pox.sow(s.at + Vector3(cos(a), 0, sin(a)) * randf_range(4.5, 7.0), _girth())
	if arms.figures:
		if not pox.in_pool(s.at, 3.2):
			arms.InkEffects.play(arms.get_tree(), &"endless_rupture", s.at, Vector3.ZERO, 3.8)
		GameFeel.shake_camera(arms.get_tree(), 0.22)


# ------------------------------------------------------------------ the sick
## They swell, stagger and go off over the next ones.
func _swell(delta: float) -> void:
	_sick_left -= delta
	if _sick_left <= 0.0:
		_sick_left = 0.12
		var tries := 10 + 6 * int(titan.stage)
		while tries > 0 and sick.size() < SICK[titan.stage] and arms.prey.size():
			tries -= 1
			var p: Variant = arms.prey[randi() % arms.prey.size()]
			if not is_instance_valid(p) or not p.is_in_group("crowd") or sick.has(p.get_instance_id()):
				continue
			var inf: InfectionComponent = p.get_node("Infection")
			if inf.is_infected() and not inf.is_dead() and inf.value > 18.0:
				sick[p.get_instance_id()] = -randf() * 0.4
	var went := 0
	for id: int in sick.keys():
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		var inf: InfectionComponent = p.get_node("Infection") if p != null else null
		if inf == null or inf.is_dead() or not inf.is_infected() or p.position.distance_squared_to(lead.position) > 45.0 * 45.0:
			if inf and inf.is_dead() and float(sick[id]) > 0.5 and went < 4:
				went += 1
				_pop(p.position)
			sick.erase(id)
			continue
		sick[id] += delta
		var t := float(sick[id])
		var sway := floorf(arms.clock * 6.0) + id % 17
		p.velocity = Vector3(sin(sway * 1.9), 0, cos(sway * 2.6)) * (1.3 - 0.4 * t)
		if t < SWELL or went >= 4:
			continue
		went += 1
		sick.erase(id)
		arms._hit(p, power() * 4.0, "pox", 1)
		_pop(p.position)


func _pop(at: Vector3) -> void:
	popped += 1
	arms._sweep(at, 3.2 * arms.reach(), power() * 0.9, "pox", 2, 6.0)
	arms.depth = 2
	arms.cause = "pox"
	for q in arms.around(at, 4.2):
		if is_instance_valid(q) and q.global_position.distance_squared_to(at) < 4.2 * 4.2:
			q.get_node("Infection").catch_plague(3.0 + titan.stage, 8.0 + 4.0 * titan.stage)
	arms.depth = 0
	arms.cause = ""
	if randf() < 0.4:
		pox.sow(at, _girth())
	pox.spurt(at, 0.6)


# ------------------------------------------------------------------ as drawn
## Its three drawings cut for a Wrath on the workers; inked when first drawn.
static func _prepare_foe() -> void:
	if _foe_task >= 0 or not _foe_cut.is_empty() or Meshes._cache.has("mother_foe0"):
		return
	var cuts := []
	cuts.resize(Meshes.MOTHERS)
	_foe_cut = cuts
	_foe_task = WorkerThreadPool.add_group_task(func(i: int) -> void:
		var blocks: Array = Meshes.mother_cut(i, true)
		for b: RefCounted in blocks:
			b.prepare()
		cuts[i] = blocks, Meshes.MOTHERS, -1, false, "Wrath's mother sore")


static func _ensure_foe(f: Node) -> void:
	if f.pools.has("mother_foe0"):
		return
	_prepare_foe()
	if _foe_task >= 0:
		WorkerThreadPool.wait_for_group_task_completion(_foe_task)
		_foe_task = -1
	for i in Meshes.MOTHERS:
		var key := "mother_foe%d" % i
		if not Meshes._cache.has(key):
			var mesh := Meshes.mother_ink(f, _foe_cut[i])
			# Above the Colony's marks, in the Exterminators' inks, as the other turned beasts.
			Beasts._above_marks(mesh)
			Meshes._cache[key] = mesh
		f.add_pool(key, Meshes._cache[key], 1)
	_foe_cut = []


## `foe`: Wrath's, in its own cut, and its rats turned too (street_figures.gd "rat_foe").
func _draw(foe := false) -> void:
	var f: Node = arms.figures
	var t := floorf(arms.clock * 12.0) / 12.0
	var beat := pulse()
	var s := size()
	if foe:
		_ensure_foe(f)
	# The mother: drawn in before the beat, full on it.
	if up > 0.0:
		var rise := floorf(up * 5.0) / 5.0
		var due := beat_left < 0.35 and not diving
		var pose := 2 if beat > 0.6 else (0 if due else 1)
		var swell := s * (1.0 + 0.06 * beat)
		f.place(("mother_foe%d" if foe else "mother%d") % pose, Transform3D(Basis.from_scale(Vector3(swell, swell * (0.15 + 0.85 * rise), swell)), heart_at - Vector3.UP * (1.0 - rise) * 1.6 * s))
		# The heart of rats in it, and what runs out of the splits.
		var rats: int = [8, 10, 12, 15, 18, 22][titan.stage]
		for k in rats:
			var ring := fmod(k * 0.618034, 1.0)
			var turn := TAU * fmod(k * 0.381966, 1.0) + t * (1.6 - ring) * (1.0 if k % 3 else -1.0)
			var far := lerpf(2.1, 3.3, ring) * s * (1.0 - 0.16 * beat)
			var y := maxf(0.0, 0.9 - 0.75 * ring) * s * rise
			f.draw_body("rat_foe" if foe else "rat", heart_at + Vector3(cos(turn) * far, y, sin(turn) * far), -turn - (PI if k % 3 == 0 else 0.0), 0.0, (1.1 + 0.22 * s) * rise)
	# Rats run out along the veins with the beat.
	var run := 0
	if wave < 45.0:
		for v in pox.veins:
			if run >= STREAM or v.until < INF:
				continue
			var da: float = v.a.at.distance_to(heart_at)
			var db: float = v.b.at.distance_to(heart_at)
			var along := wave - minf(da, db)
			var dir: Vector3 = (v.b.at - v.a.at) if da <= db else (v.a.at - v.b.at)
			var length := dir.length()
			if along < 0.0 or along > length or length < 0.5:
				continue
			run += 1
			dir /= length
			var from: Vector3 = v.a.at if da <= db else v.b.at
			f.draw_body("rat_foe" if foe else "rat", from + dir * along + Vector3.UP * 0.15, atan2(-dir.x, -dir.z), 0.0, 1.35)
	for s2: RefCounted in roofs:
		if is_instance_valid(s2.house) and s2.split < 0.0 and s2.house.visual and not s2.house.has_meta("broken"):
			var grown := clampf(s2.age / s2.ripe, 0.0, 1.0)
			var throb := grown * (0.035 * sin(floorf(arms.clock * 12.0) * (0.9 + grown) + s2.turn) + 0.07 * beat)
			s2.house.visual.scale = Vector3(1.0 + throb + 0.05 * grown, 1.0 - 0.6 * throb, 1.0 + throb + 0.05 * grown)
	# The sick: those that are nearest to it, the others only stagger.
	var ripe := sick.keys()
	ripe.sort_custom(func(a: int, b: int) -> bool: return float(sick[a]) > float(sick[b]))
	var shown := 0
	for id: int in ripe:
		if shown >= SHOWN[titan.stage]:
			break
		if not is_instance_id_valid(id):
			continue
		var p: Node3D = instance_from_id(id)
		if pox.in_pool(p.global_position, 1.0) or out_of_view(p.global_position):
			continue
		shown += 1
		var grown := clampf(float(sick[id]) / SWELL, 0.0, 1.0)
		grown = floorf(grown * 8.0) / 8.0
		if grown <= 0.0:
			continue
		var fat := (0.30 + 0.62 * grown) * float(p.get("size") if p.get("size") else 1.0)
		var shake := sin(floorf(arms.clock * 12.0) * 2.4 + id) * 0.10 * grown
		var lean := Basis(Vector3.RIGHT, -0.30) * Basis(Vector3.BACK, sin(floorf(arms.clock * 6.0) * 1.9 + id % 17) * 0.25)
		f.place("bladder%d" % (id % 2), Transform3D(lean * Basis.from_scale(Vector3(fat * (1.0 + shake), fat * (1.0 - shake), fat * (1.0 + shake))), p.global_position + Vector3.UP * (0.55 + fat * 0.62)))
