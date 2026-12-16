extends Colony

const ColonyCut := preload("res://scripts/modes/endless/colony_cut.gd")

## Only followers take places. Giants feed on successful births while there is room.
const BASE_CAP := 100
const BIRTH_GODS := ["Living Tide", "Black Mother", "Rat King", "Pale Rider"]
var follower_cap := BASE_CAP
const FOLLOWER_LIMIT := 1400
## With a Rat King Perk, births from this many followers also feed Giants.
const GIANTS_FROM := 320
var giants_from := GIANTS_FROM
## Births the street sees in a second. A broken build still grows minute by minute.
const BIRTHS_PER_SECOND := 14.0
const LITTER := 60.0
signal overflow_birth(count: int)
signal corpse_finished(at: Vector3)
signal fourth_pup_born(at: Vector3)

var _litter := LITTER

var pups_feed := false
## Sewer Kings (breeds.gd): the Brutes Feed on the street's dead to grow.
var kings_feed := false
var _sent_meals := false
var _timed := false
var step_us := 0
## Milliseconds spent cutting the Breeds' looks (dress_breed()), for the probe.
var dress_ms := 0.0
const Gnaws := preload("res://scripts/modes/endless/gnaws.gd")
var _gnaws: Node3D

## Elastic is the default. The older quiet file and two alternate shapes
## are still available as launch options for comparisons.
const TRAIL := {
	"follow_spacing": 0.70, "follow_stream_width": 5.2, "follow_stream_length": 34.0,
	"follow_packing": 1.65, "follow_alignment": 0.64, "follow_ripple": 0.24,
	"follow_cohesion": 3.8, "follow_pool_spacing": 1.10,
}
const FAN := {
	"follow_spacing": 0.84, "follow_stream_width": 24.0, "follow_stream_length": 15.0,
	"follow_packing": 1.25, "follow_alignment": 0.18, "follow_ripple": 0.3,
	"follow_cohesion": 3.6, "follow_pool_spacing": 1.02, "follow_separation": 76.0,
}
var _formation := "elastic"
var _split_rims := false
var _open := 0.0


## Sacrifice takes living Adults out of the sim. Settle previous events first,
## then discard only the removals, so they pay no losses, bursts or Pyre.
func sacrifice(at: Vector3, radius: float) -> Vector3:
	settle()
	# Ask the sim for at most one candidate per Breed, never marshal the flock.
	var nearest := -1
	var best := Vector3.INF
	for breed in ColonyCut.BREEDS.size():
		var ids := sim.nearest_of_breed(breed, at, radius, 1)
		if ids.is_empty():
			continue
		var candidate := sim.rat_position(ids[0])
		if candidate.distance_squared_to(at) < best.distance_squared_to(at):
			best = candidate
			nearest = ids[0]
	if nearest >= 0:
		sim.kill_rat(nearest)
		sim.flush_events()
		_emit_counts_changed()
	return best


func _follow(params: Dictionary) -> void:
	match _formation:
		"trail":
			params.merge(TRAIL, true)
		"fan":
			params.merge(FAN, true)
		"elastic":
			# Narrow on straight runs. Open for a turn, a fight or a stop.
			# A wall still shortens the lanes in the native trail planner.
			params.follow_stream_width = lerpf(9.0, 20.0, _open)
			params.follow_stream_length = lerpf(21.0, 13.0, _open)
			params.follow_spacing = lerpf(0.675, 0.795, _open)
			params.follow_alignment = lerpf(0.62, 0.24, _open)
			params.follow_packing = lerpf(1.65, 1.22, _open)
			params.follow_pool_spacing = 1.14
			params.follow_cohesion = 3.6
			params.follow_drain_speed = 10.0
		_:
			if is_instance_valid(lead) and lead.quiet_time >= 2.0:
				params.follow_stream_width = 1.8
				params.follow_stream_length = 22.0


func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg in ["--swarm=current", "--swarm=trail", "--swarm=fan", "--swarm=elastic"]:
			_formation = arg.trim_prefix("--swarm=")
	_timed = "--street-study=lap" in OS.get_cmdline_user_args()

## The Colony's own rats cut as the title page draws them (colony_cut.gd), each
## with its own marks, chosen from a seed the sim carries in its coat colour.
## Endless always keeps a thrown rat on the ground in Reduced motion (round.gd).
func _swarm_looks() -> Array:
	if DisplayServer.get_name() == "headless":
		return super()
	sim.configure(ColonyCut.palette())
	var looks: Array = ColonyCut.looks()
	for k in [1, 3]:
		var mat := looks[k] as ShaderMaterial
		while mat != null:
			_lay_bodies(mat)
			mat.set_shader_parameter("ground_throws", true)
			mat = mat.next_pass as ShaderMaterial
	return looks

## The Breeds start in the plain Adults' look and are dressed in their own when
## first born (dress_breed()): their cut is baked then, while the picker holds
## the page, not at the start of every Run.
func _breed_looks() -> Array:
	if DisplayServer.get_name() == "headless":
		return []
	var out := []
	for k in 4:
		out.append(_adult_mmi.multimesh.mesh)
		out.append(_adult_mmi.material_override)
	return out


## Each Breed's own cut, baked once and put on its batch (1..4; colony_cut.gd).
func dress_breed(breed: int) -> void:
	if breed < 1 or breed > _breed_mmis.size():
		return
	var mmi := _breed_mmis[breed - 1]
	if mmi.has_meta(&"dressed"):
		return
	mmi.set_meta(&"dressed", true)
	var start := Time.get_ticks_usec()
	var kind: Dictionary = ColonyCut.BREEDS[breed]
	var baked := ColonyCut.bake(kind)
	mmi.multimesh.mesh = baked[0]
	var mat := ColonyCut.ink(baked[1] as Texture2D, kind)
	var adult := _adult_mmi.material_override as ShaderMaterial
	if _split_rims:
		adult = _adult_mmi.multimesh.mesh.surface_get_material(0) as ShaderMaterial
	var pass_mat := mat
	while pass_mat != null:
		_lay_bodies(pass_mat)
		pass_mat.set_shader_parameter("ground_throws", adult.get_shader_parameter("ground_throws"))
		pass_mat.set_shader_parameter("rage", adult.get_shader_parameter("rage"))
		pass_mat = pass_mat.next_pass as ShaderMaterial
	mmi.material_override = mat
	if _split_rims:
		ColonyCut.split_rim(mmi)
	dress_ms += (Time.get_ticks_usec() - start) / 1000.0


## The births' shares from each Breed's Perk stacks (breeds.gd), dressing every
## Breed that is born from now on.
func set_breed_shares(shares: PackedFloat32Array) -> void:
	for b in range(1, shares.size()):
		if shares[b] > 0.0:
			dress_breed(b)
	sim.configure({"breed_shares": shares})


func street_defaults() -> void:
	rat_health = 2.0
	pup_health = 1.0
	pup_maturity = 7.5
	feed_time = 0.75
	breed_cooldown = 0.5

func _pace() -> float:
	return lead.street_pace() if is_instance_valid(lead) else 1.0


func _pups_feed_alone() -> bool:
	return pups_feed


func _adjust_feeding(params: Dictionary) -> void:
	params.single_wounds = true
	params.pups_feed = false
	params.pups_feed_alone = pups_feed
	params.colony_feed = colony_feed
	params.pup_feed_bonus = pup_feed_bonus
	params.feed_time = feed_time


func _follow_state() -> Array:
	return [_formation, _open, _formation == "current" and is_instance_valid(lead) and lead.quiet_time >= 2.0]


## Rage's red period on the Adults (rage.gd print_value()): 0 calm, 1 while it
## burns (cuts and eyes red, eyes swollen), 2 for the strike (ink and red
## exchanged, the rat oversized). Pups keep their own ink.
func print_rage(drawing: float) -> void:
	if _adult_mmi == null:
		return
	var adults: Array[MultiMeshInstance3D] = [_adult_mmi]
	adults.append_array(_breed_mmis)
	for mmi in adults:
		if _split_rims:
			var mesh := mmi.multimesh.mesh
			for i in mesh.get_surface_count():
				(mesh.surface_get_material(i) as ShaderMaterial).set_shader_parameter("rage", drawing)
			continue
		var mat := mmi.material_override as ShaderMaterial
		while mat != null:
			if mat.shader == ColonyCut.BODY or mat.shader == ColonyCut.EDGE:
				mat.set_shader_parameter("rage", drawing)
			mat = mat.next_pass as ShaderMaterial

func _send_corpses() -> void:
	# The Lead Rat finds its own food. Only send the street's meals across the
	# native boundary when a follower can use them.
	if colony_feed or pups_feed or kings_feed:
		super()
		_sent_meals = true
	elif _sent_meals:
		_targets.clear_corpses()
		_sent_meals = false

func gorge_near(at: Vector3, first: Node3D) -> int:
	# Give each portion of the feast its own beat before nearby scraps.
	if first.is_in_group(&"boss_feast"):
		return 0
	var eaten := 0
	var big_at := Vector3.INF
	for body: Node3D in get_tree().get_nodes_in_group("corpses"):
		if body != first and at.distance_squared_to(body.global_position) <= 3.5 * 3.5:
			var big := LeadRat.is_major_meal(body)
			if take_meal(body):
				eaten += 1
				if big:
					big_at = body.global_position
	if big_at != Vector3.INF and is_instance_valid(lead):
		if not LeadRat.is_major_meal(first) and lead.has_method("trigger_violent_bite"):
			lead.call("trigger_violent_bite", big_at, big_at - at, 1.0)
	return eaten


## Rebuild on every inventory change, including Wrath. A lost place is
## neither a death nor a Sacrifice. Keep the fighters when the cap falls.
func refresh_cap(game: Node) -> void:
	var cap := BASE_CAP
	for id: String in game.stacks:
		var perk: PerkDef = game.perks[id]
		if perk.source == game.sources.sleeping or perk.ring == 0:
			continue
		if id == "manifest_tide":
			cap = FOLLOWER_LIMIT
			break
		var levels: int = game.stacks[id]
		if perk.ring in [2, 3]:
			cap += 20 * levels
		if perk.source in BIRTH_GODS:
			cap += 80 * levels
	follower_cap = mini(cap, FOLLOWER_LIMIT)
	if sim.rat_count() <= follower_cap:
		return
	settle()
	var ids := sim.rat_ids()
	for pups_first in [true, false]:
		for id in ids:
			if sim.rat_count() <= follower_cap:
				break
			if sim.has_rat(id) and sim.rat_is_pup(id) == pups_first:
				sim.kill_rat(id)
	sim.flush_events()
	_emit_counts_changed()


## Walk on and rescues bring back existing rats. Neither feeds Giants.
func return_follower(pup: bool, at: Vector3, breed: int) -> int:
	return sim.add_rat(pup, at, breed) if sim.rat_count() < follower_cap else -1


func _spawn_start() -> void:
	# Deferred by Colony._ready, after Round._tint_swarm has duplicated and
	# updated the overrides. Late Breed changes use the same conversion.
	if not _split_rims and DisplayServer.get_name() != "headless":
		# In scenes without Round, undressed Breeds can still share
		# the Adult override. Split that material only once.
		var shared: Dictionary[Material, Mesh] = {}
		for mmi in swarm_batches():
			var source := mmi.material_override
			if shared.has(source):
				mmi.multimesh.mesh = shared[source]
				mmi.material_override = null
			else:
				ColonyCut.split_rim(mmi)
				shared[source] = mmi.multimesh.mesh
		_split_rims = true
	var before := sim.rat_count()
	var room := maxi(0, follower_cap - before)
	start_adults = clampi(start_adults, 0, room)
	start_pups = clampi(start_pups, 0, room - start_adults)
	super()
	var fed := sim.rat_count() - maxi(before, giants_from)
	if fed > 0:
		overflow_birth.emit(fed)


func _born(id: int) -> int:
	if id >= 0 and sim.rat_count() > giants_from:
		overflow_birth.emit(1)
	return id


func spawn_adult_at(pos: Vector3) -> int:
	return _born(super(pos)) if sim.rat_count() < follower_cap else -1


func spawn_adult(pos: Vector3) -> int:
	return _born(super(pos)) if sim.rat_count() < follower_cap else -1


func spawn_pup(pos: Vector3) -> int:
	if sim.rat_count() >= follower_cap or _litter < 1.0:
		return -1
	_litter -= 1.0
	var id := _born(super(pos))
	if id >= 0 and births % 4 == 0:
		fourth_pup_born.emit(pos)
	return id


# Avoid the shared 3D slerp's degenerate axis on nearly parallel street turns.
func _physics_process(delta: float) -> void:
	var start := Time.get_ticks_usec() if _timed else 0
	_litter = minf(LITTER, _litter + BIRTHS_PER_SECOND * delta)
	if is_instance_valid(lead):
		var velocity: Vector3 = lead.velocity
		velocity.y = 0
		if _formation == "elastic":
			# Integrate once per tick, never once per birth or stat change.
			var bend := 1.0 - heading.dot(velocity.normalized())
			var target := maxf(gather, smoothstep(0.04, 0.65, bend))
			if lead.quiet_time < 2.0:
				target = maxf(target, 0.7)
			_open = move_toward(_open, target, delta * (3.4 if target > _open else 1.5))
		if velocity.length_squared() > 0.36 and absf(heading.dot(velocity.normalized())) > 0.9999:
			heading = velocity.normalized()
	super(delta)
	if _timed:
		step_us = Time.get_ticks_usec() - start

func on_corpse_consumed(pos: Vector3) -> void:
	super(pos)
	corpse_finished.emit(pos)

## Shared blood and camera feedback on a death, created on demand.
func gnaws() -> Node3D:
	if _gnaws == null:
		_gnaws = Gnaws.new()
		_gnaws.name = "Gnaws"
		add_child(_gnaws)
		_gnaws.setup(self)
	return _gnaws

## Extra Infection per person in the Lead Rat's Swipe. About five Swipes
## kill the opening ratters (Infection gain 1.05).
const LEAD_EXTRA := 15.0

func configure_bite(bite: BiteComponent) -> void:
	super(bite)
	if bite.is_lead:
		bite.bite_range += (lead.bulk - 1.0) * 0.62
		# What the Maw King swallowed bites only while he is with the Colony: it sleeps
		# in his Wrath and burns when he is renounced (ADR 0016).
		var fed: float = lead.swallowed if lead.get("glutton") != null else 0.0
		bite.chunk += LEAD_EXTRA + 2.8 * sqrt(fed) + 4.0 * (lead.bulk - 1.0)
		# Each point of extra bulk opens both cuts another 20 degrees, up to a full circle.
		bite.swipe_arc = minf(360.0, BiteComponent.SWIPE_ARC + 20.0 * (lead.bulk - 1.0))

func _refresh_surge_targets() -> void:
	preload("res://scripts/modes/endless/bosses/ward.gd").aim_surge(self)
	super()

func _lead_damage_point(origin: Vector3) -> Vector3:
	return lead.damage_point(origin)


func sear_followers(inside: Callable, most: int, dice: RandomNumberGenerator, ashes: Callable) -> Vector2i:
	# Church light kills every exposed follower caught in the shape at once.
	var ids: PackedInt32Array = sim.rat_ids()
	var start := dice.randi() % maxi(1, ids.size())
	var struck := 0
	var lost := 0
	for i in ids.size():
		var id := ids[(start + i) % ids.size()]
		if sim.rat_state(id) >= ColonySim.STATE_FUNNEL_IN:
			continue
		var p: Vector3 = sim.rat_position(id)
		if inside.call(p):
			struck += 1
			lost += 1
			sim.kill_rat(id)
			if lost <= 9:
				ashes.call(p)
			if most > 0 and struck >= most:
				break
	if lost > 0:
		settle()
	return Vector2i(struck, lost)
