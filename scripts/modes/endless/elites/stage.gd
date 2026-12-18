extends Node3D
## Where the Elites are drawn: one block for each that lives, changed twelve times
## a second by what its fight is doing, and one for each that lies dead until it
## is eaten. crowd.gd hands over whom it would have drawn; nothing here moves,
## times or hurts anybody.

const Foundry := preload("res://scripts/modes/endless/elites/foundry.gd")
const Street := preload("res://scripts/modes/endless/elites/street_meshes.gd")
const Play := preload("res://scripts/modes/endless/elites/play.gd")
const Charge := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const LEAN := 0.46
const OVER_RATS := preload("res://scripts/vfx/vfx_layers.gd").THREAT
const LIES := 90.0
const SINK := 2.2
const GNAW := 0.5
const LITTER := 7.0             # how long shed iron lies
const LITTER_MOST := 60


class Figure extends RefCounted:
	var fight: RefCounted
	var kind := ""
	var block := MeshInstance3D.new()
	var tick := -1
	var phase := ""
	var since := 0.0
	var yaw := NAN
	var side := 1.0
	var casts := 0
	var loosed := false
	var sick := 0.0
	var struck := -9.0
	var flash := false
	var white := false               # printed in paper: a hit has just landed
	var seen := 0.0
	var blessed := false             # an Anointed: its glory on (anoint.gd)
	var back := false                # drawn from behind, cut turned about (Play.figure_turn)


class Fallen extends RefCounted:
	var kind := ""
	var block: MeshInstance3D
	var at := Vector3.ZERO
	var turn := Basis.IDENTITY
	var size := 1.0
	var t := 0.0
	var gone := 0.0
	var going := 0.0
	var wear := 0.0
	var seed_value := 0.0
	var meal: Node3D
	var generation := 0
	var halves: Array[Vector3] = []
	var flash_from := -100000        # the blow that felled him flashes like any other
	var white := false
	var up := false                  # fell facing up the page: drawn from behind


const SHARD_KEYS := ["shard0", "shard1", "shard2", "shard3", "shard4"]


class Shard extends RefCounted:
	var n := 0
	var at := Vector3.ZERO
	var out := Vector3.ZERO
	var from := 0.0
	var a := 0.0
	var size := 1.0
	var t := 0.0
	var active := false


var crowd: Node
var living: Array[Figure] = []
var fallen: Array[Fallen] = []
var _loose: Array[Shard] = []
var _loose_next := 0
var _loose_live := 0
var _pools: Node3D
var _clock := 0.0
var _abbey := false              # the plate is the Abbey Guard's cross shield (street_meshes.gd)


func setup(host: Node) -> void:
	crowd = host
	_loose.resize(LITTER_MOST)
	for i in LITTER_MOST:
		_loose[i] = Shard.new()
	crowd.scene.rites.roster.warm_next(crowd.scene.world_seed)
	_pools = crowd.volleys.archers.figures
	_abbey = crowd.abbey != null
	Street.pools(_pools, _abbey)
	Play.KINDS.Manticore.pools(_pools)
	Play.KINDS.Torchbearer.pools(_pools)


## The iron comes off: the pieces from `first` on (all five, or the last two when
## `knock` has already taken the first three), thrown where he is not looking, then
## litter. In the Abbey the rest of the shield drops face up at his left hand, and
## the bitten corner with it if `knock` never threw it (`first` 0: he went past 50 at
## one blow).
func shatter(at: Vector3, yaw: float, size: float, first := 0) -> void:
	if _abbey:
		# Ahead of the corner knock() threw, so that the two lie apart.
		var a := yaw + PI * 0.5 - 0.45 + 0.2 * sin(at.x * 1.3 + at.z)
		_throw(1, at, Vector3(sin(a), 0, cos(a)) * 1.55 * size, 1.25 * size, a * 2.3, size)
		if first == 0:
			var b := a + 1.25
			_throw(0, at, Vector3(sin(b), 0, cos(b)) * 1.6 * size, 1.5 * size, b * 2.3, size)
		return
	for n in range(first, Street.SHARDS):
		var a := yaw + 0.6 + TAU * n / Street.SHARDS + 0.35 * sin(n * 3.1 + at.x)
		_throw(n, at, Vector3(sin(a), 0, cos(a)) * (0.75 + 0.28 * ((n * 2) % 3)) * size, 1.5 * size - 0.15 * n, a * 2.3, size)


## The Watch's iron gives at 25 Infection, once: the hat is knocked off behind him and
## the shield and its arm's pauldron fall to his left (shards 0 to 2; street_meshes.gd).
## The Abbey Guard's shield is bitten instead: its corner, with the cross's arm, falls
## to his left and lies there (abbey_shard 0).
func knock(at: Vector3, yaw: float, size: float) -> void:
	if _abbey:
		var a := yaw + PI * 0.5 + 0.6 + 0.2 * sin(at.x + at.z)
		_throw(0, at, Vector3(sin(a), 0, cos(a)) * 1.25 * size, 1.2 * size, a * 2.3, size)
		return
	for n in 3:
		var a: float = yaw + float([PI * 0.5 + 0.1, PI * 0.5 + 0.9, PI + 0.5][n]) + 0.25 * sin(n * 2.3 + at.x + at.z)
		_throw(n, at, Vector3(sin(a), 0, cos(a)) * (1.0 + 0.2 * n) * size, (1.1 + 0.7 * n) * size, a * 2.3, size)


func _throw(n: int, at: Vector3, out: Vector3, from: float, a: float, size: float) -> void:
	var s := _loose[_loose_next]
	_loose_next = (_loose_next + 1) % LITTER_MOST
	if not s.active:
		_loose_live += 1
	s.n = n
	s.at = at
	s.out = out
	s.from = from
	s.a = a
	s.size = size * 1.15
	s.t = 0.0
	s.active = true


const CALTROPS := ["caltrops0", "caltrops1", "caltrops2"]
const ROLL := ["brand_roll0", "brand_roll1", "brand_roll2", "brand_roll3"]
const LINE := ["fireline0", "fireline1", "fireline2"]
const BLAZE := ["blaze0", "blaze1", "blaze2"]
const HELL := ["hellfire0", "hellfire1", "hellfire2"]


## A hound borrowing either Torchbearer move leaves only hellfire on the stones.
func _burn(wearer: String, beat: int, xf: Transform3D) -> void:
	if wearer == "Houndmaster":
		const Boss := preload("res://scripts/modes/endless/bosses/foundry.gd")
		const Tokens := preload("res://scripts/modes/endless/bosses/token_meshes.gd")
		var key: String = HELL[beat % 3]
		if not _pools.holds(key):
			_pools.pool(key, Boss.now("token", key), 16)
		# Burning where it lies: the head on the stones, the tongues streaming up the page.
		xf.basis *= Basis(Vector3.RIGHT, -Tokens.HELL_LEAN) * Basis(Vector3.BACK, -PI * 0.5)
		_pools.place(key, xf)
	else:
		_pools.place(BLAZE[beat % 3], xf)


## Ground hazards outlive their wearer. The brand follows the growing damage lane.
func _ground(roster: RefCounted) -> void:
	for patch in roster.patches:
		var zone: DangerZone = patch.zone
		var key: String = CALTROPS[zone.get_instance_id() % CALTROPS.size()]
		_pools.place(key, Transform3D(Basis.IDENTITY, zone.danger_center))
	var beat := floori(_clock * 8.0)
	for fire in roster.lines:
		var lane := fire.zone as Charge
		var road := lane.direction
		var hound: bool = fire.wearer == "Houndmaster"
		var patch := Basis.IDENTITY
		if not hound:
			var turn := Basis.looking_at(road, Vector3.UP, true)
			if roster.BURN - fire.left < roster.ROLL:
				_pools.place(ROLL[floori(_clock * 12.0) % 4], Transform3D(turn, lane.finish))
			# Widen the 0.9 m print across the road without turning the flames.
			patch = turn * Basis.from_scale(Vector3(1.3, 1, 1)) * turn.transposed()
		var fade := minf(1.0, ceilf(fire.left * 8.0) / 8.0)
		for i in 8:
			var along := i + 0.5 if hound else 0.62 * i + 0.3
			if along > 2.0 * lane.danger_radius:
				break
			var at := lane.start + road * along
			if hound:
				_burn(fire.wearer, beat + i, Transform3D(Basis.from_scale(Vector3.ONE * fade), at))
			else:
				var scale_ := Vector3(-1.0 if i % 2 else 1.0, 1, 1) * fade
				_pools.place(LINE[(beat + i) % 3], Transform3D(patch * Basis.from_scale(scale_), at))


## Called between the crowd's begin and finish.
func draw_loose() -> void:
	if crowd.scene.rites:
		_ground(crowd.scene.rites.roster)
	if _loose_live <= 0:
		return
	var calm := UiKit.reduce_motion()
	var view: Rect2 = crowd.view.grow(3.0)
	for s in _loose:
		if not s.active or not view.has_point(Vector2(s.at.x, s.at.z)):
			continue
		# Out and down in four drawings, one small bounce, then it lies.
		var u := 1.0 if calm else clampf(floorf(s.t * 12.0 + 1.0) / 4.0, 0.0, 1.0)
		var high := s.from * (1.0 - u * u)
		if not calm and s.t > 0.33 and s.t < 0.42:
			high = 0.16
		var turn := Basis(Vector3.UP, s.a) if u >= 1.0 else Basis.from_euler(Vector3(2.4 * (1.0 - u) + s.n, s.a + u, 1.7 * (1.0 - u)))
		var left := clampf(floorf((LITTER - s.t) * 6.0) / 4.0, 0.1, 1.0)
		_pools.place(SHARD_KEYS[s.n], Transform3D(turn.scaled(Vector3.ONE * s.size * left), s.at + s.out * (0.25 + 0.75 * u) + Vector3.UP * high))


## What a blow leaves on the stones while it lasts. `left` counts 2.5 s down.
func _leave(fight: RefCounted) -> void:
	if fight.phase != "hazard":
		return
	if fight.move == "spines":
		for spine in fight._fire:
			var way: Vector3 = spine.from.direction_to(spine.line.finish)
			var turn := Basis.looking_at(way, Vector3.UP, true).scaled(Vector3.ONE * 1.8)
			_pools.place("manticore_spine", Transform3D(turn, spine.at))
	if fight.move != "":
		return
	var beat := floori(_clock * 8.0)
	var t := 2.5 - float(fight.left)
	var fade := clampf(floorf(float(fight.left) * 8.0) / 3.0, 0.0, 1.0)
	if fight.kind == "Torchbearer":
		for i in fight.marks.size():
			# Each lights as he comes to it.
			var up := clampf(floorf((t - 0.2 * i) * 12.0) / 2.0, 0.0, 1.0) * fade
			if up <= 0.0:
				continue
			var mark: DangerZone = fight.marks[i]
			for n in 2:
				var side := Vector3(0.55 if n else -0.5, 0, 0.45 if n else -0.35)
				_burn(fight.drawn, beat + i + n, Transform3D(Basis.from_scale(Vector3(1.0 if (i + n) % 2 else -1.0, 1, 1) * up * (0.82 if n else 1.0)), mark.danger_center + side))
	elif fight.kind == "Leper" and fight.marks.size() > 0:
		var zone: DangerZone = fight.marks[0]
		for i in 6:
			var up := clampf(floorf((t - 0.05 * i) * 12.0) / 3.0, 0.0, 1.0) * fade
			if up <= 0.0:
				continue
			var a := TAU * i / 6.0 + 0.5
			var out := Vector3(cos(a), 0, sin(a)) * zone.danger_radius * lerpf(0.35, 0.74 + 0.1 * (i % 2), up)
			_pools.place("breath%d" % ((beat / 2 + i) % 3), Transform3D(Basis.from_scale(Vector3(1.0 if i % 2 else -1.0, 1, 1) * up * (0.85 + 0.12 * (i % 3))), zone.danger_center + out))

func _exit_tree() -> void:
	Foundry.rest()


func _block() -> MeshInstance3D:
	var block := MeshInstance3D.new()
	block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	block.top_level = true
	add_child(block)
	return block


func _of(fight: RefCounted) -> Figure:
	for f in living:
		if f.fight == fight:
			return f
	var f := Figure.new()
	f.fight = fight
	f.kind = fight.drawn
	f.block.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	f.block.top_level = true
	f.block.hide()
	add_child(f.block)
	living.append(f)
	Foundry.each(f.kind, "lift", OVER_RATS)
	Foundry.each(f.kind, "window_radius", 0.0)
	Foundry.each(f.kind, "print_from", 0.0)
	Foundry.pigment(f.kind)
	Foundry.arriving(f.kind)
	return f


## Worn: cut it while it is still out of the picture.
func warm(fight: RefCounted) -> void:
	_of(fight)


## An Anointed: a glory of black rays about its head in every drawing but the falls,
## flared through the warning and the blow it has from the other kind (anoint.gd,
## Play.borrowed()). Until those are cut it is drawn plain.
func anoint(fight: RefCounted) -> void:
	var f := _of(fight)
	f.blessed = true
	Foundry.bless(f.kind)


func draw(p: Person) -> void:
	var fight: RefCounted = p.band.company.fight
	if fight == null:
		return
	var f := _of(fight)
	f.seen = _clock
	f.block.show()
	var moving := p.velocity.length_squared() > 0.04
	var sick := p.infection.value
	if sick > f.sick + 0.4:
		f.struck = _clock
	f.sick = sick
	_whiten(f, InfectionComponent.lit(p.infection.flash_from, Run.now_ms(), InfectionComponent.STRUCK_MS))
	var phase: String = fight.phase
	if fight.casts > f.casts:
		f.casts = fight.casts
		f.tick = -1
		f.loosed = true
	if phase == "approach" and f.casts > 0:
		phase = "after"
	var key := "charge:thrust2" if phase == "charge" and fight.move == "thrust2" else phase
	if key != f.phase:
		# The blow is shown the moment it falls, between two drawings if need be.
		f.phase = key
		f.since = _clock
		f.tick = -1
	if f.kind == "Houndmaster" and fight.left <= 0.0 and fight.phase == "approach":
		f.loosed = false
	var tick := floori(_clock * 12.0)
	var into := (tick + 0.5) / 12.0 - f.since if tick > floori(f.since * 12.0) else 0.0
	var pose := ""
	if f.blessed and fight.acting != "" and fight.acting != f.kind:
		pose = Play.borrowed(f.kind, fight.acting, phase, into, moving, fight.move)
	else:
		pose = Play.pose(f.kind, phase, into, moving, fight.move)
		if pose != "" and f.blessed:
			pose += "+a"
	if pose == "":
		pose = Play.step(f.kind, moving, _clock, f.loosed and f.kind == "Houndmaster")
		if f.kind == "Houndmaster" and f.loosed and fight.phase == "approach" and fight.left < 0.5:
			pose = "blow0"
		if _clock - f.struck < 0.14 and not UiKit.reduce_motion():
			pose = "flinch"
		if f.blessed:
			pose += "+a"
	_leave(fight)
	_stand(f, p.position + Vector3.UP * fight.height, p.yaw, pose, tick)


func held(p: Person) -> void:
	var fight: RefCounted = p.band.company.fight if p.band.company else null
	if fight == null:
		return
	var f := _of(fight)
	f.seen = _clock
	f.block.show()
	_whiten(f, false)
	var mesh := Foundry.now(f.kind, "flinch+a" if f.blessed else "flinch")
	f.block.mesh = mesh
	f.block.global_transform = p.held_xf
	f.back = false
	f.tick = -1


## The Lead Rat is dead: they stand and look at it.
func gloat(p: Person) -> void:
	var fight: RefCounted = p.band.company.fight if p.band.company else null
	if fight:
		var f := _of(fight)
		f.seen = _clock
		_whiten(f, false)
		_stand(f, p.position, p.yaw, Play.step(f.kind, false, _clock, f.loosed and f.kind == "Houndmaster") + ("+a" if f.blessed else ""), floori(_clock * 12.0))


func _stand(f: Figure, at: Vector3, yaw: float, pose: String, tick: int) -> void:
	f.block.global_position = at
	if tick == f.tick:
		return
	f.tick = tick
	var mesh: ArrayMesh = Foundry.meshes.get(f.kind + "/" + pose)
	if mesh == null and pose.contains("+"):
		# An Anointed's drawing not cut yet: the plain one meanwhile.
		mesh = Foundry.meshes.get(f.kind + "/" + pose.get_slice("+", 0))
	if mesh:
		f.block.mesh = mesh
	elif f.block.mesh == null:
		f.block.mesh = Foundry.now(f.kind, "walk1")
	var calm := UiKit.reduce_motion()
	var back_view: bool = f.kind == "Bear" and Play.KINDS.Bear.POSES.get(pose.get_slice("+", 0), {}).get("turned", false)
	# A touch can face the wearer towards the Lead Rat during recovery.
	# Hold the bite on its lane until the last back drawing has played.
	if back_view:
		# A meal is faced from where it stands; a run from where it set out.
		var run: Vector3 = f.fight.goal - (f.fight.person.position if f.fight.phase == "eat" else f.fight.origin)
		if not run.is_zero_approx():
			yaw = atan2(run.x, run.z)
	yaw = wrapf(yaw, -PI, PI)
	if absf(yaw) < 2.5 and yaw != 0.0:
		f.side = signf(yaw)
	var want := Play.facing(f.kind, yaw, f.side, back_view)
	if is_nan(f.yaw):
		f.yaw = want
	f.yaw = want if calm else wrapf(f.yaw + clampf(wrapf(want - f.yaw, -PI, PI), -0.62, 0.62), -PI, PI)
	var hurt := _clock - f.struck < 0.17
	f.back = back_view
	var turn := Play.figure_turn(f.yaw, back_view)
	var size := Vector3.ONE * float(Play.SIZE[f.kind])
	if hurt and not calm:
		turn = Basis(Vector3.BACK, 0.07 if tick % 2 else -0.05) * turn
		size *= Vector3(1.04, 0.96, 1.04)
	f.block.global_transform = Transform3D(turn.scaled(size), at)
	# The further gone, the longer the line round them is the Colony's.
	var beat := 2 if f.sick > 75.0 else 1 if f.sick > 45.0 else 0
	var flash := hurt or (f.sick > 75.0 if calm else tick % 6 < beat)
	if flash != f.flash:
		f.flash = flash
		Foundry.rim(f.kind, Foundry.Knife.RED if flash else Foundry.Figures.BONE)
	if tick % 4 == 0:
		Foundry.pigment(f.kind)


## Printed the other way round, bone for ink, for one drawing after a hit (ink_titan's
## `flash` 2), so that his blow still reads through it.
func _whiten(f: Figure, white: bool) -> void:
	if white != f.white:
		f.white = white
		f.block.set_instance_shader_parameter(&"flash", 2.0 if white else 0.0)


## Down, and left for the Colony. Takes the place of a body of bodies.gd.
func fall(p: Person, kind: String, meal: Node3D) -> void:
	var d := Fallen.new()
	d.kind = kind
	d.at = p.position
	d.size = Play.SIZE[kind]
	d.seed_value = p.seed_value
	d.meal = meal
	d.generation = meal.generation
	var yaw := 0.0
	for i in range(living.size() - 1, -1, -1):
		var f := living[i]
		if f.fight.person == p:
			yaw = f.yaw if not is_nan(f.yaw) else 0.0
			d.up = f.back and Play.KINDS[kind].POSES.has("fall_up0")
			d.block = f.block
			living.remove_at(i)
			break
	if d.block == null:
		d.block = _block()
	Foundry.rim(kind, Foundry.Figures.BONE)
	# Felled while it was drawn from behind (up the page), it falls from behind, in drawings
	# cut turned about as that view's are.
	d.turn = Play.figure_turn(yaw, d.up)
	var ahead := Vector3(sin(yaw), 0, cos(yaw))
	d.halves = [d.at + ahead * 0.4, d.at + ahead * 1.5]
	d.block.global_transform = Transform3D(d.turn.scaled(Vector3.ONE * d.size), d.at)
	d.block.mesh = Foundry.now(kind, "fall_up0" if d.up else "fall0")
	# No danger edge during the fall. Drop the depth bias on contact.
	d.block.set_instance_shader_parameter(&"edged", 0.0)
	d.block.set_instance_shader_parameter(&"lift_scale", 1.0)
	d.flash_from = p.infection.flash_from
	d.white = InfectionComponent.lit(d.flash_from, Run.now_ms(), InfectionComponent.STRUCK_MS)
	d.block.set_instance_shader_parameter(&"flash", 2.0 if d.white else 0.0)
	d.block.show()
	fallen.append(d)


# PrintBudget only grants uploads outside physics.
func _process(_delta: float) -> void:
	Foundry.turn()


func _physics_process(delta: float) -> void:
	# The Hourglass stops the living where they stand; the dead and the iron go on.
	if not Hourglass.held():
		_clock += delta
	if crowd == null:
		return
	if _loose_live > 0:
		for s in _loose:
			if s.active:
				s.t += delta
				if s.t > LITTER:
					s.active = false
					_loose_live -= 1
	for i in range(living.size() - 1, -1, -1):
		var f := living[i]
		if not is_instance_valid(f.fight.person) or f.fight.person.band == null or f.fight.person.band.company == null or f.fight.person.band.company.get("fight") != f.fight or f.fight.person.state == Person.AWAY:
			f.block.queue_free()
			living.remove_at(i)
		elif _clock - f.seen > 0.2:
			f.block.hide()
			f.tick = -1
	for i in range(fallen.size() - 1, -1, -1):
		if _lie(fallen[i], delta):
			fallen[i].block.queue_free()
			fallen.remove_at(i)


func _lie(d: Fallen, delta: float) -> bool:
	var last := d.t
	d.t += delta
	if d.white and not InfectionComponent.lit(d.flash_from, Run.now_ms(), InfectionComponent.STRUCK_MS):
		d.white = false
		d.block.set_instance_shader_parameter(&"flash", 0.0)
	var pose := "dead_up" if d.up else "dead"
	for n in 4:
		if d.t < float(Play.FALL[n]):
			pose = ("fall_up%d" if d.up else "fall%d") % n
			break
	var mesh: ArrayMesh = Foundry.meshes.get(d.kind + "/" + pose)
	if mesh:
		d.block.mesh = mesh
	if last < Play.FALL[1] and d.t >= Play.FALL[1]:
		d.block.set_instance_shader_parameter(&"lift_scale", 0.0)
		# The Elite's spill and jolt belong to the landing.
		Gnaws.pile(get_tree(), d.halves[0].lerp(d.halves[1], 0.5), Gnaws.LESSER, 0.6 * d.size, 0.0, -1, (d.halves[1] - d.halves[0]) * 1.3 * d.size, 0.35)
	if last < Play.FALL[2] and d.t >= Play.FALL[2]:
		for at in d.halves:
			if crowd.colony.body_field:
				crowd.colony.body_field.stamp(at, 1.0)
		crowd.stains.add(d.halves[0].lerp(d.halves[1], 0.5), d.seed_value, 1.8)
		crowd.figures.total_bodies += 1
	if d.going <= 0.0:
		if d.t > LIES:
			d.going = SINK
		elif not is_instance_valid(d.meal) or d.meal.generation != d.generation:
			d.going = SINK
		elif d.meal.eaten:
			d.going = GNAW
			Vfx.play(get_tree(), &"gnawed", d.halves[1], Vector3.ZERO, 1.5)
		elif d.meal.is_in_group("corpses") and crowd.colony.sim:
			var bitten: float = crowd.colony.sim.feed_progress(d.meal.get_instance_id())
			if bitten > d.wear:
				d.wear = bitten
	else:
		d.gone += delta / d.going
		if d.gone >= 1.0:
			if d.t > Play.FALL[2] and crowd.colony.body_field:
				for at in d.halves:
					crowd.colony.body_field.stamp(at, -1.0)
			return true
	if d.t > Play.FALL[3]:
		var step := floorf(d.gone * 6.0) / 6.0
		var wide := (1.0 - 0.18 * d.wear) * (1.0 - 0.4 * step)
		d.block.global_transform = Transform3D((d.turn * Basis.from_scale(Vector3(wide, (1.0 - 0.3 * d.wear) * maxf(0.05, 1.0 - step), wide))).scaled(Vector3.ONE * d.size), d.at + Vector3.DOWN * 0.4 * step)
	return false
