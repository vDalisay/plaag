extends RefCounted
## The Blazing Star. Its shadow runs along the street first; then the star itself
## crosses the page with its hair behind it, and comes down where it was going.
## A black stone lies burning in the hole for a while after.

const Meshes := preload("res://scripts/modes/endless/calamity_meshes.gd")
const FRAME := 1.0 / 12.0
const EVERY := 34.0
const WARN := 2.6               # from the first of its shadow to the blow
const FLIGHT := 0.95
const RADIUS := 8.5
const HURTS := 4.6              # the Lead Rat, within this
const BURNS := 6.0

var all: Node
var them: RefCounted
var left := 5.0
var landed := 0
var stars: Array[Dictionary] = []


func _init(owner: RefCounted) -> void:
	them = owner
	all = owner.arms


func cut(ink: Node) -> void:
	for k in 3:
		them.figures.add("comet%d" % k, Meshes.cached("comet%d" % k, func() -> ArrayMesh: return Meshes.comet(ink, k)), 3)
		them.figures.add("flame%d" % k, Meshes.cached("flame%d" % k, func() -> ArrayMesh: return Meshes.flame(ink, k)), 40)
	them.figures.add("stone", Meshes.cached("stone", func() -> ArrayMesh: return Meshes.fallen_star(ink)), 4)
	for k in 4:
		them.figures.add("rim%d" % k, Meshes.cached("rim%d" % k, func() -> ArrayMesh: return Meshes.rim_cut(HURTS, k)), 24)
		them.figures.add("hatch%d" % k, Meshes.cached("hatch%d" % k, func() -> ArrayMesh: return Meshes.hatch(k)), 60)
	if not them.figures.pools.has("shade"):
		them.figures.add("shade", Meshes.cached("shade", func() -> ArrayMesh: return Meshes.shade(ink)), 6)


func tick(delta: float, stacks: int) -> void:
	left -= delta
	if left <= 0.0:
		left = EVERY / (0.5 + 0.5 * stacks)
		_call()
	for i in range(stars.size() - 1, -1, -1):
		var s := stars[i]
		var before: float = s.t
		s.t += delta
		if before < WARN and s.t >= WARN:
			_land(s)
		if s.zone:
			s.zone.danger_time_left = maxf(0.0, WARN - float(s.t))
		if s.t >= WARN:
			s.burn -= delta
			if s.burn <= 0.0:
				s.burn = 0.5
				all._sweep(s.at, 4.6 * all.reach(), 26.0 * all.scale_damage(), "star", 0, 2.0)
		if s.t > WARN + BURNS + 2.0:
			stars.remove_at(i)
			continue
		if them.figures:
			_draw(s)


func _call() -> void:
	if stars.size() >= 3:
		return
	var at: Vector3 = them.thick(15.0) + Vector3(randf_range(-1.5, 1.5), 0, randf_range(-1.5, 1.5))
	var zone := DangerZone.new()
	zone.set_meta(&"own_mark", true)
	all.scene.crowd.add_child(zone)
	zone.set_circle(at, HURTS, WARN)
	zone.position = at
	zone.activate()
	var side := 1.0 if randf() < 0.5 else -1.0
	stars.append({"at": at, "t": 0.0, "zone": zone, "from": Vector2(side * randf_range(24.0, 30.0), randf_range(12.0, 19.0)), "burn": 0.4, "turn": randf() * TAU})


func _land(s: Dictionary) -> void:
	landed += 1
	var at: Vector3 = s.at
	if all.lead.position.distance_to(at) < HURTS:
		all.lead.hit(1.0, at, "Blazing Star")
	s.zone.retire()
	s.zone = null
	var wide: float = RADIUS * all.reach()
	var struck: int = all._sweep(at, wide, 520.0 * all.scale_damage(), "star", 0, 22.0)
	for row: Array in them.houses(at, 7.5):
		them.crush(row[1])
	if not them.figures:
		return
	var tree: SceneTree = all.get_tree()
	all.InkEffects.play(tree, &"endless_litter", at, Vector3.ZERO, wide * 0.8)
	all.InkEffects.play(tree, &"endless_wave", at, Vector3.ZERO, wide * 1.6)
	all.InkEffects.play(tree, &"endless_collapse", at, Vector3.ZERO, 4.5)
	all.InkEffects.play(tree, &"rat_splat", at, Vector3.ZERO, 3.2)
	for k in 5:
		var a: float = float(s.turn) + TAU * k / 5
		all.InkEffects.mark(tree, &"crack", at + Vector3(cos(a), 0, sin(a)) * 3.0, a, 3.4, 9.0)
	GameFeel.shake_camera(tree, 0.6 + 0.004 * struck)
	GameFeel.hitstop(tree, 0.08, 0.15, 2)


## Where it hurts the Lead Rat: a torn rim, cut anew, that no knife would call a
## circle, and hatching that comes in over it row by row until it lands.
func _warn(s: Dictionary) -> void:
	var now := int(float(s.t) * 12.0)
	var at: Vector3 = s.at + Vector3.UP * 0.2
	var turn: float = s.turn
	for k in 13:
		if k > now * 3:
			break
		var a := turn + TAU * k / 13.0 + 0.07 * sin(k * 5.3)
		var off := 1.0 + 0.075 * sin(k * 3.7 + turn * 9.0)
		them.figures.place("rim%d" % posmod(k * 3 + now / 4, 4), Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3(off, 1, off)), at))
	var lean := Basis(Vector3.UP, 0.62)
	var rows := 11
	var shown := clampf(float(now) / (WARN * 12.0), 0.0, 1.0) * rows
	for k in rows:
		# From the far side in, so that how full it is says how soon.
		if k > shown:
			break
		var y := (k + 0.5) / rows * 2.0 - 1.0
		var half := sqrt(maxf(0.0, 1.0 - y * y)) * HURTS * 0.86
		var gap := 0.34 * sin(k * 2.9)
		for part: Array in [[-1.0, gap - 0.12], [gap + 0.12, 1.0]]:
			var long: float = (float(part[1]) - float(part[0])) * half
			if long > 0.5:
				var middle := Vector3((float(part[0]) + float(part[1])) * 0.5 * half, 0, y * HURTS * 0.86)
				them.figures.place("hatch%d" % posmod(k + now / 6, 4), Transform3D(lean * Basis.from_scale(Vector3(long, 1, 1.15)), at + lean * middle))


func _draw(s: Dictionary) -> void:
	var t := floorf(float(s.t) * 12.0) / 12.0
	var drawing := posmod(int(t * 12.0), 3)
	var at: Vector3 = s.at
	if t < WARN:
		_warn(s)
		# The shadow: in from the edge over the first second, then it waits and grows.
		var u := clampf(t / (WARN - FLIGHT * 0.5), 0.0, 1.0)
		var far := pow(1.0 - u, 1.6)
		var from: Vector2 = s.from
		var place := at + Vector3(from.x, 0, -from.y * 0.6) * far
		var size := lerpf(1.6, 5.4, u * u)
		var yaw := atan2(from.y * 0.6, from.x)
		them.figures.place("shade", Transform3D(Basis(Vector3.UP, yaw).scaled_local(Vector3(size * (1.25 + 1.6 * far), 1, size * 0.8)), place + Vector3.UP * 0.16))
		var fly := clampf((t - (WARN - FLIGHT)) / FLIGHT, 0.0, 1.0)
		if t >= WARN - FLIGHT:
			var gone := 1.0 - fly
			var off := Meshes.on_page(from.x * gone, from.y * gone)
			var toward := Vector3(0, sin(Meshes.PITCH), cos(Meshes.PITCH))
			var size_now := lerpf(1.25, 0.95, fly)
			var turn := atan2(-from.y, -from.x)
			them.figures.place("comet%d" % drawing, Transform3D(Meshes.facing(turn).scaled_local(Vector3.ONE * size_now), at + off + toward * 14.0))
		return
	var since := t - WARN
	var sink := clampf((WARN + BURNS + 2.0 - t) * 0.8, 0.0, 1.0)
	var drop: float = [1.6, -0.2, 0.25, 0.0][mini(3, int(since * 12.0))]
	them.figures.place("stone", Transform3D(Basis(Vector3.UP, s.turn).scaled_local(Vector3.ONE * (1.15 * sink + 0.01)), at + Vector3.UP * (drop - 2.2 * (1.0 - sink))))
	var fire := clampf((BURNS - since) / 1.4, 0.0, 1.0)
	if fire <= 0.0:
		return
	for k in 13:
		var a: float = float(s.turn) + TAU * k / 13 + 0.3 * sin(k * 5.0)
		var far := 2.3 + 2.6 * fposmod(k * 0.618, 1.0)
		var tall := fire * (0.75 + 0.75 * fposmod(k * 0.377, 1.0)) * minf(1.0, since * 5.0)
		if tall > 0.1:
			them.figures.place("flame%d" % posmod(drawing + k, 3), Transform3D(Meshes.facing().scaled_local(Vector3(tall * 1.1, tall * 1.25, tall)), at + Vector3(cos(a) * far, 0.1, sin(a) * far * 0.85)))
