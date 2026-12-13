extends RefCounted
## Weeping Sores. Where the infected walk and die a sore comes up out of the street.
## It swells, sends a vein to its neighbours, and when it is ripe somebody's foot or
## its own weight splits it. Whoever crosses a vein sickens. Once Confluent, a burst
## runs down the veins into every swollen sore they reach. The Great Bubo
## (great_bubo.gd) grows this same net past every bound it has here.

const Meshes := preload("res://scripts/modes/endless/pox_meshes.gd")
const VEIN := preload("res://shaders/ink/ink_vein.gdshader")
const SORES := 32               # alive at once, whatever grows them
const VEINS := 10               # in view, and none of them crosses another
const HUSK := 2.2               # how long a split one lies
const OPEN := 0.5               # of that as a red hole; then only its outline
const STAINS := 8
const DRY := 3.5                # and how long one lasts
const POOL := 4.0               # paper round the Lead Rat that the Great Bubo leaves
const CRAWL := 5.0              # metres a second a vein sets out at
const RUN := 17.0               # metres a second a burst runs down one
const MARK_GAP := 0.14          # between two bursts that print a mark of their own


class Sore extends RefCounted:
	var at := Vector3.ZERO
	var size := 0.6
	var age := 0.0
	var ripe := 4.0
	var due := INF              # when the burst that runs to it arrives
	var split := -1.0           # since it burst
	var turn := 0.0
	var links: Array = []
	var house: Node3D           # it stands on this roof


class Vein extends RefCounted:
	var slot := 0
	var a: Sore
	var b: Sore
	var born := 0.0
	var until := INF


var arms: Node
var scene: Node
var lead: Node3D
var sores: Array[Sore] = []
var husks: Array[Sore] = []
var veins: Array[Vein] = []
var spurts: Array[Vector4] = []    # where, and since when
var bubo: RefCounted            # the Great Bubo, once it wakes
var clock := 0.0
var bursts := 0
var best_wave := 0
var _slots: Array[int] = []
var _mm: MultiMesh
var _ink: ShaderMaterial
var _seed_left := 1.0
var _tread_left := 0.0
var _vein_turn := 0
var _mark_left := 0.0
var _split_now := 0
var _stains: Array[Vector4] = []   # where, how big, and since when
var _stain_left := 0.0


func _init(owner: Node) -> void:
	arms = owner
	scene = owner.scene
	lead = owner.lead
	var f: Node = arms.figures
	if f == null:
		return
	for i in Meshes.SORES:
		f.add_pool("sore%d" % i, Meshes.cached("sore%d" % i, func() -> ArrayMesh: return Meshes.sore(f, i)), SORES)
	for i in 3:
		f.add_pool("spurt%d" % i, Meshes.cached("spurt%d" % i, func() -> ArrayMesh: return Meshes.spurt(f, i)), 16)
	f.add_pool("pox_stain", Meshes.cached("pox_stain", func() -> ArrayMesh: return Meshes.stain(f)), STAINS)
	for i in Meshes.MOTHERS:
		f.add_pool("mother%d" % i, Meshes.cached("mother%d" % i, func() -> ArrayMesh: return Meshes.mother(f, i)), 1)
	for i in 2:
		f.add_pool("bladder%d" % i, Meshes.cached("bladder%d" % i, func() -> ArrayMesh: return Meshes.bladder(f, i)), 8)
	_ink = ShaderMaterial.new()
	_ink.shader = VEIN
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = Meshes.vein_quad(_ink)
	_mm.instance_count = VEINS
	_mm.visible_instance_count = VEINS
	for i in VEINS:
		_mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
		_slots.append(VEINS - 1 - i)
	var node := MultiMeshInstance3D.new()
	node.multimesh = _mm
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 40, 2e5))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.add_child(node)


func stacks() -> float:
	return maxf(1.0 if arms.forms.has("great_bubo") else 0.0, arms.effects.amount("pox"))


func cap() -> int:
	return bubo.cap() if bubo else int(8 + 7 * stacks())


func power() -> float:
	return 32.0 * maxf(1.0, stacks()) * arms.scale_damage()


func ripening() -> float:
	return bubo.ripening() if bubo else 4.2 * lerpf(1.0, arms.haste(), 0.5)


# ------------------------------------------------------------------ growing
## A sore at `at`, if the street has room for it there.
func sow(at: Vector3, size := 0.0, parent: Sore = null) -> Sore:
	if living() >= mini(SORES, cap()):
		return null
	if size <= 0.0:
		size = randf_range(0.48, 0.80) * (1.0 + 0.10 * stacks())
	at.y = 0.0
	if bubo and not bubo.has_room(at, size):
		return null
	for other in sores:
		var need := (size + other.size) * (1.2 if bubo else 0.85) + (1.4 if bubo else 0.35)
		if other.house == null and other.at.distance_squared_to(at) < need * need:
			return null
	var s := Sore.new()
	s.at = at
	s.size = size
	s.ripe = ripening() * randf_range(0.8, 1.35) * (0.75 + 0.25 * size)
	s.turn = randf_range(-0.7, 0.7)
	_tie(s, parent)
	sores.append(s)
	return s


func living() -> int:
	var n := 0
	for s in sores:
		n += int(s.split < 0.0)
	return n


## A vein to the sore it came from, and to the nearest other one.
func _tie(s: Sore, parent: Sore) -> void:
	if parent and parent.split < 0.0:
		_link(parent, s)
	var span := 9.5 if bubo else 6.5
	var best: Sore
	var dist := span * span
	for other in sores:
		if other == s or other == parent or other.links.size() >= 4 or other.house and s.house:
			continue
		var gap := other.at.distance_squared_to(s.at)
		if gap < dist:
			dist = gap
			best = other
	if best:
		_link(best, s)


func _link(a: Sore, b: Sore) -> void:
	if veins.size() >= VEINS or not _clear(a, b):
		return
	a.links.append(b)
	b.links.append(a)
	var v := Vein.new()
	v.a = a
	v.b = b
	v.born = clock
	v.slot = _slots.pop_back() if _slots.size() else -1
	veins.append(v)
	if _mm and v.slot >= 0:
		var to := b.at - a.at
		to.y = 0.0
		var length := maxf(0.4, to.length())
		var z := to / length
		var width := clampf(1.7 + 0.5 * (a.size + b.size), 1.6, 4.6)
		_mm.set_instance_transform(v.slot, Transform3D(Basis(Vector3(z.z, 0, -z.x) * width, Vector3.UP, z * length), Vector3(a.at.x, 0.09, a.at.z)))
		_write(v)


## A vein runs where no other does, round every sore it is not tied to.
func _clear(a: Sore, b: Sore) -> bool:
	var from := Vector2(a.at.x, a.at.z)
	var to := Vector2(b.at.x, b.at.z)
	for v in veins:
		var p := Vector2(v.a.at.x, v.a.at.z)
		var q := Vector2(v.b.at.x, v.b.at.z)
		if v.a != a and v.a != b and v.b != a and v.b != b and Geometry2D.segment_intersects_segment(from, to, p, q) != null:
			return false
	for s in sores:
		if s == a or s == b or s.house:
			continue
		var at := Vector2(s.at.x, s.at.z)
		if at.distance_to(Geometry2D.get_closest_point_to_segment(at, from, to)) < s.size + 0.5:
			return false
	return true


func _write(v: Vein) -> void:
	var length: float = maxf(0.4, Vector2(v.b.at.x - v.a.at.x, v.b.at.z - v.a.at.z).length())
	var away := 0.01
	if bubo:
		var da: float = v.a.at.distance_to(bubo.heart_at)
		var db: float = v.b.at.distance_to(bubo.heart_at)
		away = maxf(0.01, da) if da <= db else -maxf(0.01, db)
	_mm.set_instance_custom_data(v.slot, Color(v.born, fposmod(v.slot * 0.6180339 + v.born, 1.0), away, length))


## The beat knows every vein's way from the heart.
func rewrite() -> void:
	if _mm:
		for v in veins:
			if v.slot >= 0:
				_write(v)


## Somebody infected near the Lead Rat to leave the next one, or anyone if none is.
func _host() -> Node3D:
	var spare: Node3D
	for attempt in 9:
		if arms.prey.is_empty():
			return null
		var p: Variant = arms.prey[randi() % arms.prey.size()]
		if not is_instance_valid(p) or p.global_position.distance_squared_to(lead.position) > 26.0 * 26.0:
			continue
		var inf: InfectionComponent = p.get_node("Infection")
		if inf.is_dead():
			continue
		if inf.is_infected():
			return p
		spare = p
	return spare


func on_death(pos: Vector3) -> void:
	if stacks() > 0.0 and randf() < (0.5 if bubo else 0.12 + 0.10 * stacks()):
		sow(pos)


# ------------------------------------------------------------------ bursting
func burst(s: Sore, quiet := false) -> void:
	if s.split >= 0.0:
		return
	s.split = OPEN if quiet else 0.0
	bursts += 1
	_split_now += 1
	var radius: float = (1.9 + 1.0 * s.size) * arms.reach()
	var strength := power() * (1.0 + 0.8 * s.size)
	if s.house:
		radius = (3.4 + s.size) * arms.reach()
		strength *= 2.5
	if bubo:
		radius *= bubo.WIDE
		strength *= bubo.STRONG
	arms._sweep(s.at, radius, strength, "pox", 1, 4.0 + 2.5 * s.size)
	if bubo:
		bubo.on_burst(s)
	if arms.effects.amount("pox_evolved") or bubo:
		for other: Sore in s.links:
			if other.split < 0.0 and other.age > other.ripe * 0.6 and other.due == INF:
				other.due = clock + other.at.distance_to(s.at) / RUN
	if arms.figures and not quiet:
		spurt(s.at, 0.5 + 0.25 * s.size)
		if _mark_left <= 0.0 and s.size > 0.62 and not in_pool(s.at, 1.2 + 0.6 * s.size):
			_mark_left = MARK_GAP
			arms.InkEffects.play(arms.get_tree(), &"bubo_burst", s.at, Vector3.ZERO, (2.0 + 0.9 * s.size) * 0.8)
			GameFeel.shake_camera(arms.get_tree(), 0.05 + 0.05 * minf(2.0, s.size))
		arms.burst(s.at, 0.8 + 0.3 * s.size, 2 + int(s.size), false)
		stain(s.at, 0.40 + 0.30 * s.size)
	if s.house == null:
		husks.append(s)


## What a burst leaves in the street: little, few of them, and soon dry.
func stain(at: Vector3, size: float) -> void:
	if _stain_left > 0.0 or not arms.figures:
		return
	_stain_left = 0.45
	if _stains.size() >= STAINS:
		_stains.pop_front()
	_stains.append(Vector4(at.x, size, at.z, clock))


## Near the Lead Rat the street is left to the Lead Rat.
func in_pool(at: Vector3, room := 0.0) -> bool:
	return bubo != null and Vector2(at.x - lead.position.x, at.z - lead.position.z).length() < POOL + room


## A splash, in three drawings.
func spurt(at: Vector3, size: float) -> void:
	if arms.figures and spurts.size() < (6 if bubo else 16) and not in_pool(at, 2.0 * size):
		spurts.append(Vector4(at.x, size, at.z, clock))


func _tread() -> void:
	for s in sores:
		if s.house or s.age < s.ripe or s.split >= 0.0:
			continue
		for p in arms.around(s.at, s.size + 0.6):
			if is_instance_valid(p) and p.global_position.distance_squared_to(s.at) < (s.size + 0.5) * (s.size + 0.5):
				burst(s)
				break


## Whoever stands in a vein has it.
func _sicken() -> void:
	if veins.is_empty():
		return
	var rate := 4.0 + 2.0 * stacks() + (3.0 * titan_stage() if bubo else 0.0)
	var dose := (3.0 + 1.5 * stacks()) * minf(6.0, arms.scale_damage())
	var each := maxi(1, veins.size() / 4)
	for k in each:
		_vein_turn = (_vein_turn + 1) % veins.size()
		var v := veins[_vein_turn]
		if v.until < INF:
			continue
		var reach := minf(1.0, (clock - v.born) * CRAWL / maxf(0.5, v.a.at.distance_to(v.b.at)))
		var from := Vector2(v.a.at.x, v.a.at.z)
		var to := from.lerp(Vector2(v.b.at.x, v.b.at.z), reach)
		var mid := (from + to) * 0.5
		for p in arms.around(Vector3(mid.x, 0, mid.y), from.distance_to(to) * 0.5 + 0.8):
			if arms.tests >= arms.TEST_BUDGET:
				return
			arms.tests += 1
			if not is_instance_valid(p):
				continue
			var q := Vector2(p.global_position.x, p.global_position.z)
			if q.distance_squared_to(Geometry2D.get_closest_point_to_segment(q, from, to)) < 0.75 * 0.75:
				var inf: InfectionComponent = p.get_node("Infection")
				if not inf.is_dead():
					arms.depth = 1
					arms.cause = "pox"
					inf.catch_plague(rate, dose)
					arms.depth = 0
					arms.cause = ""


func titan_stage() -> int:
	return (arms.forms.great_bubo.stage if arms.forms.has("great_bubo") else 0)


# ------------------------------------------------------------------ each frame
func tick(delta: float) -> void:
	if stacks() <= 0.0 and sores.is_empty() and husks.is_empty():
		return
	clock += delta
	_mark_left -= delta
	_stain_left -= delta
	_split_now = 0
	_seed_left -= delta
	if _seed_left <= 0.0 and stacks() > 0.0:
		_seed_left = bubo.sowing() if bubo else 1.3 * arms.haste() / (0.55 + 0.45 * stacks())
		var host := _host()
		if host:
			sow(host.global_position + Vector3(randf_range(-0.5, 0.5), 0, randf_range(-0.5, 0.5)))
	_tread_left -= delta
	if _tread_left <= 0.0:
		_tread_left = 0.1
		_tread()
		_sicken()
		_prune()
	for i in range(sores.size() - 1, -1, -1):
		var s := sores[i]
		s.age += delta
		if s.house and not is_instance_valid(s.house):
			sores.remove_at(i)
			s.split = HUSK
			continue
		if s.split < 0.0 and (s.due <= clock or s.age > s.ripe * (2.2 if bubo else 1.45)):
			burst(s)
		if s.split < 0.0 and in_pool(s.at, s.size * 1.35):
			# What the Lead Rat comes up to goes off at once; what is green dries up.
			if s.age > s.ripe * 0.5:
				burst(s, true)
			else:
				s.split = OPEN
				if s.house == null:
					husks.append(s)
		if s.split >= 0.0:
			sores.remove_at(i)
		elif s.at.distance_squared_to(lead.position) > 50.0 * 50.0 or bubo and bubo.out_of_view(s.at):
			s.split = HUSK
			sores.remove_at(i)
	for i in range(husks.size() - 1, -1, -1):
		husks[i].split += delta
		if husks[i].split >= HUSK:
			husks.remove_at(i)
	best_wave = maxi(best_wave, _split_now)
	if arms.figures:
		_draw()


func _prune() -> void:
	for i in range(veins.size() - 1, -1, -1):
		var v := veins[i]
		if v.until == INF and (v.a.split >= 0.0 or v.b.split >= 0.0):
			v.until = clock + (0.5 if bubo else 1.4) * arms.lasting()
		if v.until <= clock:
			v.a.links.erase(v.b)
			v.b.links.erase(v.a)
			veins.remove_at(i)
			if v.slot >= 0:
				_slots.append(v.slot)
				if _mm:
					_mm.set_instance_transform(v.slot, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))


func _draw() -> void:
	var t := floorf(clock * 12.0) / 12.0
	_ink.set_shader_parameter("clock", t)
	_ink.set_shader_parameter("wave", bubo.wave if bubo else -100.0)
	_ink.set_shader_parameter("lead", lead.position)
	_ink.set_shader_parameter("pool", POOL if bubo else 1.6)
	var pulse: float = bubo.pulse() if bubo else 0.0
	for s in sores:
		var grown := clampf(floorf(s.age * 12.0) / 12.0 / s.ripe, 0.0, 1.0)
		var stage := 0 if grown < 0.34 else (1 if grown < 0.80 else 2)
		var size := s.size * lerpf(0.34, 1.0, sqrt(grown))
		# It overshoots into every new skin, and a full one shivers.
		var into := fposmod(grown, 0.34) if grown < 0.8 else 1.0
		size *= 1.14 if into < 0.04 and grown < 0.8 else 1.0
		var high := 1.0 + pulse * 0.16
		if grown >= 1.0 or s.due < INF:
			var shiver := 0.07 * sin(floorf(clock * 12.0) * 2.1 + s.turn * 5.0) * (2.0 if s.due < INF else 1.0)
			size *= 1.0 + shiver
			high *= 1.0 + 0.10 - shiver
		size *= 1.0 + pulse * 0.10
		var at := s.at
		var turn := Basis(Vector3.UP, s.turn)
		if s.house:
			at = roof_of(s.house)
		arms.figures.place("sore%d" % stage, Transform3D(turn * Basis.from_scale(Vector3(size, size * high, size)), at))
	for i in range(spurts.size() - 1, -1, -1):
		var sp := spurts[i]
		var pose := int((clock - sp.w) * 12.0 / 1.5)
		if pose > 2:
			spurts.remove_at(i)
			continue
		arms.figures.place("spurt%d" % pose, Transform3D(Basis(Vector3.UP, fposmod(sp.x * 3.1, TAU)).scaled(Vector3.ONE * sp.y), Vector3(sp.x, 0.1, sp.z)))
	for i in mini(husks.size(), 12):
		var s := husks[husks.size() - 1 - i]
		if in_pool(s.at, s.size):
			continue
		# A red hole for an instant, then only where it was, crumbling in three drawings.
		var dry := clampf((s.split - OPEN) / (HUSK - OPEN), 0.0, 1.0)
		var wide := s.size * (1.0 + 0.25 * maxf(0.0, 1.0 - s.split * 5.0) if s.split < OPEN else 1.0 - 0.14 * floorf(dry * 3.0))
		arms.figures.place("sore3" if s.split < OPEN else "sore4", Transform3D(Basis(Vector3.UP, s.turn + 0.5 * floorf(dry * 3.0)).scaled(Vector3.ONE * wide), s.at))
	for i in range(_stains.size() - 1, -1, -1):
		var st := _stains[i]
		var left := DRY - (clock - st.w)
		if left <= 0.0:
			_stains.remove_at(i)
		elif not in_pool(Vector3(st.x, 0, st.z), st.y):
			arms.figures.place("pox_stain", Transform3D(Basis(Vector3.UP, st.x * 2.3).scaled(Vector3.ONE * st.y * minf(1.0, ceilf(left * 3.0) / 3.0)), Vector3(st.x, 0.06, st.z)))


## Sores hold each other by their veins; a street that is left lets go of them all.
func close() -> void:
	for s: Sore in sores + husks:
		s.links.clear()
		if is_instance_valid(s.house) and s.house.has_meta("bubo"):
			s.house.remove_meta("bubo")
			if is_instance_valid(s.house.visual):
				s.house.visual.scale = Vector3.ONE
	for v in veins:
		v.until = clock
	_prune()
	sores.clear()
	husks.clear()
	if bubo:
		bubo.heart.links.clear()
	bubo = null


## Where a sore sits on a house: on the ridge, towards the page.
static func roof_of(house: Node3D) -> Vector3:
	if not is_instance_valid(house.visual):
		return house.global_position
	return house.visual.global_transform * (house._roof_base + Vector3(0, house._roof_rise * 0.72, house._roof_depth * 0.14))
