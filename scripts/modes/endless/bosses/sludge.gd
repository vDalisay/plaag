extends RefCounted
## A small hostile pack. The Colony's spatial hash supplies both kinds of prey.
const Cut := preload("res://scripts/modes/endless/colony_cut.gd")
const CAP := 30
const STEP := 1.0 / 12.0
const REACH := 0.85
var points := PackedVector3Array()
var bites := PackedFloat32Array()
var health := PackedByteArray()
var batch: MultiMesh
var wait := 0.0


func spawn(boss: Node3D, game: Node, lead: Node3D) -> void:
	var ring := 0
	var patron: String = game.Abominations.OFFERED.find_key(boss.kind)
	for id: String in game.stacks:
		var perk: PerkDef = game.perks.get(id)
		if perk and perk.source == patron and game.stacks[id] > 0:
			ring = maxi(ring, perk.ring)
	var count := mini(CAP, 12 + 4 * ring)
	var colony: Colony = boss.colony
	var adult := colony._adult_mmi
	if adult:
		var rats := colony._rat_multimesh("Sludge", adult.multimesh.mesh, adult.material_override)
		rats.reparent(boss)
		rats.top_level = true
		rats.global_transform = Transform3D.IDENTITY
		batch = rats.multimesh
		batch.instance_count = CAP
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
	lead._bite.swiped.connect(swipe)


func melt(lead: Node3D) -> void:
	if is_instance_valid(lead) and is_instance_valid(lead._bite) and lead._bite.swiped.is_connected(swipe):
		lead._bite.swiped.disconnect(swipe)
	points.clear()
	health.clear()
	bites.clear()
	if batch:
		batch.visible_instance_count = 0


func swipe(origin: Vector3, side: Vector3, reach: float, half_width: float) -> void:
	var across := side.cross(Vector3.UP)
	for i in range(points.size() - 1, -1, -1):
		var d := points[i] - origin
		if d.dot(side) < 0 or d.dot(side) > reach or absf(d.dot(across)) > half_width:
			continue
		health[i] -= 1
		if not health[i]:
			points.remove_at(i)
			bites.remove_at(i)
			health.remove_at(i)
	wait = 0.0
	if batch:
		batch.visible_instance_count = points.size()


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
		if hunting and gap <= REACH and bites[i] <= 0.0:
			bites[i] = 1.2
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
		if batch:
			var coat := Cut.coat(0.2 + fmod(i * 0.37, 0.8), 0.0)
			coat.a = 1.0 if stride > 0.01 else 0.25
			batch.set_instance_color(i, coat)
			batch.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(-dir.x, -dir.z)), next))
	if batch:
		batch.visible_instance_count = points.size()
