extends RefCounted
## Each tell is laid out around a short walk from the Lead Rat. Both the
## warning and the blow below use these same origins, directions and widths.
const Light := preload("res://scripts/modes/endless/church/light.gd")
const REACH := 28.0
const WIDTH := 1.35
var game: Node
var kind: String
var origin: Vector3
var safe: Vector3
var axis: Vector3
var centres: Array[Vector3] = []
var marks: Array[Light.Patch] = []
var left := 0.0
var hit := false
var travel := 0.0
var axe: Sprite3D
var edge_angle := 0.0


static func clear_walk(game: Node, a: Vector3, b: Vector3) -> bool:
	var start := Vector2(a.x, a.z)
	var end := Vector2(b.x, b.z)
	var nav: NavField = game._colony.nav
	if not game.bounds.has_point(end):
		return false
	for offset: Vector2 in [Vector2.ZERO, Vector2.LEFT * 0.33, Vector2.RIGHT * 0.33, Vector2.UP * 0.33, Vector2.DOWN * 0.33]:
		var to := end + offset
		if nav.is_blocked_xy(to.x, to.y) or not nav.clear_line_xy(start + offset, to):
			return false
	return true


static func reachable(game: Node, from: Vector3, angle: float, length: float) -> Vector3:
	from.y = 0.0
	for reach: float in [length, length * 0.5]:
		for i in 16:
			var dir := Vector3.RIGHT.rotated(Vector3.UP, angle + i * TAU / 16.0)
			var to := from + dir * reach
			if clear_walk(game, from, to):
				return to
	return from


func begin(scene: Node, rule: String, boss: Node3D, beat: int) -> void:
	game = scene
	kind = rule
	origin = boss.global_position
	origin.y = 0.0
	var lead: Vector3 = game._rat.position
	safe = reachable(game, lead, beat * 2.4 + (origin - lead).signed_angle_to(Vector3.RIGHT, Vector3.UP), 4.5)
	travel = safe.distance_to(lead)
	axis = safe - origin
	axis.y = 0.0
	axis = axis.normalized() if axis.length_squared() > 0.01 else Vector3.RIGHT
	var side := axis.cross(Vector3.UP)
	var light: Light = game.church.light
	left = 2.5
	match kind:
		"executioner":
			marks.append(light.open(Light.CONE, origin, -axis, Vector2(REACH, PI - 0.56), 3))
			marks[0].hole(1.3)
			if DisplayServer.get_name() != "headless":
				axe = preload("res://scripts/modes/endless/bosses/marks.gd").token(boss, "axe", 0.10)
				axe.hide()
		"bell", "wheel":
			marks.append(light.open(Light.RING, origin, axis, Vector2(14.5, 13.5), 3))
			marks[0].gaps(1, [Vector4(atan2(axis.z, axis.x), 0.58, 0, 0)])
		"inquisitor":
			for x: float in [-3.6, 3.6]:
				for z: float in [-3.6, 3.6]:
					var at := safe + axis * x + side * z
					centres.append(at)
					marks.append(light.open(Light.CROSS, at, axis, Vector2(12, WIDTH), 3))
		"piper":
			for i: int in [-2, -1, 1, 2]:
				var at := safe + side * (i * 3.7) - axis * 13.0
				centres.append(at)
				marks.append(light.open(Light.LANE, at, axis, Vector2(26, WIDTH), 3))
		"judgement":
			var page := light.open(Light.JUDGE, origin, axis, Vector2(REACH, 0), 3)
			page.gaps(1, [Vector4(safe.x, safe.z, 3.5, 2.7)])
			page.cover(game.crowd.view)
			marks.append(page)


func contains(p: Vector3) -> bool:
	var d := p - origin
	d.y = 0.0
	match kind:
		"executioner", "bell", "wheel":
			var hole := 1.3 if kind == "executioner" else 1.0
			return d.length() > hole and d.length() <= REACH and d.normalized().dot(axis) < cos(0.56 if kind == "executioner" else 0.58)
		"judgement":
			return d.length() < REACH and Vector2((p.x - safe.x) / 3.5, (p.z - safe.z) / 2.7).length_squared() >= 1.0
	var side := axis.cross(Vector3.UP)
	for at in centres:
		var v := p - at
		var u := v.dot(axis)
		var w := absf(v.dot(side))
		if kind == "inquisitor" and minf(absf(u), w) <= WIDTH and maxf(absf(u), w) <= 12.0:
			return true
		if kind == "piper" and u >= 0.0 and u <= 26.0 and w <= WIDTH:
			return true
	return false


func tick(delta: float) -> bool:
	left -= delta
	if kind == "judgement":
		marks[0].cover(game.crowd.view)
	if left > 0.0:
		for mark in marks:
			mark.warn(1.0 - left / 2.5)
		return false
	if not hit:
		hit = true
		for mark in marks:
			if kind == "judgement" and (UiKit.reduce_motion() or Settings.effects_level == 0):
				mark.warn(0.35)
			else:
				mark.burn()
		var colony: Colony = game._colony
		if contains(game._rat.position):
			game._rat.hit(1.5)
		var caught := PackedVector3Array()
		var quota := maxi(2, ceili(colony.sim.rat_count() * 0.12))
		for pups: bool in [true, false]:
			for p: Vector3 in colony.sim.rat_positions(pups):
				if caught.size() < quota and contains(p):
					caught.append(p)
		colony.hit_followers_at(caught, 0.3, 99.0)
		if kind in ["executioner", "bell", "wheel"]:
			game.squares.fell(game, contains)
	if axe:
		axe.show()
		edge_angle = lerpf(0.56, TAU - 0.56, clampf(-left / 0.75, 0, 1))
		axe.global_position = origin + axis.rotated(Vector3.UP, edge_angle) * minf(REACH, maxf(6, origin.distance_to(safe))) + Vector3.UP
		axe.rotation.z = edge_angle * 2.0
	return left <= -0.8


func close() -> void:
	for mark in marks:
		mark.close()
	marks.clear()
	if is_instance_valid(axe):
		axe.queue_free()
