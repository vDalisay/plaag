extends RefCounted
## A small hostile pack. The Colony's spatial hash supplies both kinds of prey.
## Drawn as the Colony's own rats are, in a cut of their own (colony_cut.gd SLUDGE):
## standing, slinking, galloping, biting, and melting when they are killed or the
## Wrath that sent them falls.
const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
const CAP := 30
const STEP := 1.0 / 12.0
const REACH := 0.85
## The Colony's Adults are drawn at this size (the sim's ADULT_SCALE).
const SIZE := 0.92
## The drawings the Colony's shader picks by a coat's alpha (colony_cut.gdshaderinc):
## a meal's two are the bite, a tug's two the melt, else standing, the slink (a trot)
## or the gallop by stride.
const STILL := 0.25
const SLINK := 0.5
const GALLOP := 1.0
const BITE := 0.05
const SLUMP := 0.15
const PUDDLE := 0.21
## How long a bite is drawn, and how long a killed rat takes to melt away.
const BITE_DRAWN := 0.5
const MELT := 0.6
var points := PackedVector3Array()
var bites := PackedFloat32Array()
var health := PackedByteArray()
var batch: MultiMesh
var wait := 0.0
## Drawn only: each rat's facing and the time left on its bite; the melting.
var _yaw := PackedFloat32Array()
var _biting := PackedFloat32Array()
var _gone := PackedVector3Array()
var _gone_yaw := PackedFloat32Array()
var _gone_age := PackedFloat32Array()
## The bake of all thirteen drawings, on a worker from the Run's start (plates.gd).
static var _baking := -1


## Cut the sludge's drawings on a worker, so no Wrath waits on them (about 0.1 s); the
## texture and mesh are made from them on the main thread when the first pack comes
## (colony_cut.gd keeps them by name).
static func warm() -> void:
	if _baking == -1 and DisplayServer.get_name() != "headless":
		_baking = WorkerThreadPool.add_task(func() -> void: Cut.cut_ahead(Cut.SLUDGE), false, "Wrath's sludge")


## Waits for the bake, if it is still going (plates.gd as the Round ends; spawn()).
static func rest() -> void:
	if _baking >= 0:
		WorkerThreadPool.wait_for_task_completion(_baking)
		_baking = -2


static func _baked() -> Array:
	const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
	var start := Time.get_ticks_usec()
	rest()
	Foundry.CutQueue.hitch("wait", "sludge_bake13", start)
	start = Time.get_ticks_usec()
	var result := Cut.bake(Cut.SLUDGE)
	Foundry.CutQueue.hitch("bake", "sludge_bake13", start)
	return result


func spawn(boss: Node3D, game: Node, lead: Node3D) -> void:
	var ring := 0
	var patron: String = game.Abominations.OFFERED.find_key(boss.kind)
	for id: String in game.stacks:
		var perk: PerkDef = game.perks.get(id)
		if perk and perk.source == patron and game.stacks[id] > 0:
			ring = maxi(ring, perk.ring)
	var count := mini(CAP, 12 + 4 * ring)
	var colony: Colony = boss.colony
	if colony._adult_mmi and DisplayServer.get_name() != "headless":
		var baked := _baked()
		var ink := Cut.ink_sludge(baked[1] as Texture2D)
		var pass_mat := ink
		while pass_mat != null:
			colony._lay_bodies(pass_mat)
			pass_mat = pass_mat.next_pass as ShaderMaterial
		var rats := colony._rat_multimesh("Sludge", baked[0], ink)
		Cut.split_rim(rats)
		rats.reparent(boss)
		rats.top_level = true
		rats.global_transform = Transform3D.IDENTITY
		batch = rats.multimesh
		batch.instance_count = CAP * 2
		batch.visible_instance_count = 0
	for i in count:
		var spot: Vector3 = boss.position - boss.heading * 1.4
		spot += Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * sqrt(i + 1.0) * 0.55
		var xy := Vector2(spot.x, spot.z)
		if colony.nav:
			xy = colony.nav.resolve_xy(xy)
		points.append(Vector3(xy.x, 0.0, xy.y))
		bites.append(0.45 + 0.07 * (i % 8))
		health.append(1 + i % 2)
		_yaw.append(atan2(-boss.heading.x, -boss.heading.z))
		_biting.append(0.0)
	lead._bite.swiped.connect(swipe)


func melt(lead: Node3D) -> void:
	if is_instance_valid(lead) and is_instance_valid(lead._bite) and lead._bite.swiped.is_connected(swipe):
		lead._bite.swiped.disconnect(swipe)
	for i in range(points.size() - 1, -1, -1):
		_fall(i)


func swipe(origin: Vector3, side: Vector3, reach: float, half_width: float) -> void:
	var across := side.cross(Vector3.UP)
	for i in range(points.size() - 1, -1, -1):
		var d := points[i] - origin
		if d.dot(side) < 0 or d.dot(side) > reach or absf(d.dot(across)) > half_width:
			continue
		health[i] -= 1
		if not health[i]:
			_fall(i)
	wait = 0.0


## Rat `i` is out of the fight at once; only its drawing stays, melting.
func _fall(i: int) -> void:
	if batch and _gone.size() < CAP:
		_gone.append(points[i])
		_gone_yaw.append(_yaw[i])
		_gone_age.append(0.0)
	points.remove_at(i)
	bites.remove_at(i)
	health.remove_at(i)
	_yaw.remove_at(i)
	_biting.remove_at(i)


func step(delta: float, boss: Node3D, lead: Node3D) -> void:
	wait -= delta
	if wait > 0.0 or points.is_empty():
		return
	wait = maxf(0.0, wait + STEP)
	var colony: Colony = boss.colony
	var nav := colony.nav
	for i in points.size():
		var at := points[i]
		var prey := colony.nearest_rat(at, 8.0) if boss.action != "entrance" else Vector3.INF
		var hunting := prey.is_finite()
		if not hunting:
			prey = boss.position - boss.heading * 1.4 + Vector3.RIGHT.rotated(Vector3.UP, 2.4 * i) * sqrt(i + 1.0) * 0.55
		var dir := at.direction_to(prey)
		var gap := at.distance_to(prey)
		bites[i] -= STEP
		_biting[i] -= STEP
		if hunting and gap <= REACH and bites[i] <= 0.0:
			bites[i] = 1.2
			_biting[i] = BITE_DRAWN
			if not colony.hit_one_follower_near(at, REACH, 1.0) and lead.can_take_hit() and at.distance_to(lead.damage_point(at)) <= REACH:
				lead.hit(0.5, at, boss.title, boss)
		var stride := minf(0.46, maxf(0.0, gap - (0.64 if hunting else 0.0))) * 0.8
		# Leave room for the second rank to flank the first.
		var apart := Vector3.ZERO
		for j in points.size():
			var off := at - points[j]
			if i != j and off.length_squared() < 0.64:
				apart += off.normalized() * (0.8 - off.length())
		var next := at + dir * stride + apart.limit_length(0.35)
		if nav and nav.is_blocked_xy(next.x, next.z):
			var flow := nav.flow_at(Vector2(at.x, at.z))
			next = at + Vector3(flow.x, 0, flow.y) * stride
			if nav.is_blocked_xy(next.x, next.z):
				next = at
		points[i] = next
		if dir.length_squared() > 0.0:
			_yaw[i] = atan2(-dir.x, -dir.z)
		if batch:
			var coat := Cut.coat(0.2 + fmod(i * 0.37, 0.8), 0.0)
			coat.a = BITE if _biting[i] > 0.0 else GALLOP if stride > 0.2 else SLINK if stride > 0.01 else STILL
			batch.set_instance_color(i, coat)
			batch.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _yaw[i]).scaled(Vector3.ONE * SIZE), next))
	if batch:
		batch.visible_instance_count = points.size() + _gone.size()


## Every frame, through the Wrath's fall too: the killed melt where they fell, then go.
func draw(delta: float) -> void:
	if batch == null or _gone.is_empty():
		return
	for j in range(_gone.size() - 1, -1, -1):
		_gone_age[j] += delta
		if _gone_age[j] >= MELT:
			_gone.remove_at(j)
			_gone_yaw.remove_at(j)
			_gone_age.remove_at(j)
	var live := points.size()
	for j in _gone.size():
		var coat := Cut.coat(0.2 + fmod((live + j) * 0.37, 0.8), 0.0)
		coat.a = SLUMP if _gone_age[j] < MELT * 0.35 else PUDDLE
		batch.set_instance_color(live + j, coat)
		batch.set_instance_transform(live + j, Transform3D(Basis(Vector3.UP, _gone_yaw[j]).scaled(Vector3.ONE * SIZE), _gone[j]))
	batch.visible_instance_count = live + _gone.size()
