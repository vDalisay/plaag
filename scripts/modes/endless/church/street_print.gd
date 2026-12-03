extends Node2D
## Printed directly on the finished parchment, beneath the HUD. Camera projection
## keeps the feet, chain, feathers and white cuts on their physical street marks.
const Blocks := preload("res://scripts/modes/endless/church/blocks.gd")
const Pigment := preload("res://scripts/style/enemy_ink.gd")
const INK := Color("#121110")
const WHITE := Color.WHITE
var actor: Node3D
var rain: MultiMesh
var tick := 0.0
var cam: Camera3D
var metre := 1.0

func _ready() -> void:
	actor = get_parent()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if actor.kind == "archangel":
		rain = MultiMesh.new()
		rain.transform_format = MultiMesh.TRANSFORM_2D
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE
		rain.mesh = quad
		rain.instance_count = 9
		rain.visible_instance_count = 0

func _process(delta: float) -> void:
	tick += delta
	queue_redraw()

func _stamp(kind: String, foot: Vector2, width: float, height: float, angle := 0.0, mirror := false) -> void:
	draw_set_transform(foot, angle, Vector2(-1 if mirror else 1, 1))
	draw_texture_rect(Blocks.block(kind), Rect2(-width * 0.5, -height, width, height), false)
	draw_set_transform(Vector2.ZERO)

func _ray(a: Vector2, b: Vector2, width: float, color: Color) -> void:
	if a.distance_squared_to(b) < 1:
		return
	var edge := a.direction_to(b).orthogonal() * width
	draw_colored_polygon(PackedVector2Array([a - edge, b, a + edge * 0.7]), color)

func _draw() -> void:
	cam = get_viewport().get_camera_3d()
	if cam == null or actor.infection.is_dead():
		return
	var foot := cam.unproject_position(actor.global_position)
	metre = foot.distance_to(cam.unproject_position(actor.global_position + cam.global_basis.x))
	var pose := floorf(tick * 12) / 12
	var sway := 0.0 if UiKit.reduce_motion() else sin(pose * 4.5)
	var open: bool = actor.state == actor.OPEN and actor.bearers.is_empty()
	var h := metre * (6.2 if actor.kind == "archangel" else 4.2)
	_marks(foot, h, pose)
	if actor.kind == "archangel":
		var wing_span := maxf(h * 2.8, get_viewport_rect().size.x * 0.51)
		var extension := 0.44 if open else 1.0
		for side: int in [-1, 1]:
			var span := wing_span * extension
			var root := foot + Vector2(side * h * 0.13, -h * 0.52)
			if actor.second_choir:
				draw_set_transform(root, -side * 0.48, Vector2(side, 1))
				draw_texture_rect(Blocks.block("wing"), Rect2(-span * 0.025, -h * 0.44, span * 0.72, h * 0.68), false)
			draw_set_transform(root, side * (0.28 if open else sway * 0.034), Vector2(side, 1))
			var tall := h * (0.65 if open else 1.05)
			draw_texture_rect(Blocks.block("wing"), Rect2(-0.02 * span, -0.75 * tall, span, tall), false)
			draw_set_transform(Vector2.ZERO)
	if actor.kind == "reliquary":
		for bearer: Node3D in actor.bearers:
			var feet := cam.unproject_position(bearer.global_position)
			_stamp("bearer", feet, h * 0.6, h * 0.72)
			draw_line(feet - Vector2(0, h * 0.66), foot - Vector2(0, h * 0.67), INK, metre * 0.22)
		if not actor.bearers.is_empty():
			foot.y -= h * 0.5
			var lantern := foot - Vector2(0, h * 0.55)
			for j in 7:
				var direction := Vector2.from_angle(PI * (1.1 + 0.13 * j))
				var reach := h * (1.05 if actor.state == actor.WARNING else 0.7)
				_ray(lantern, lantern + direction * reach, h * 0.05, WHITE)
	if actor.kind == "inquisitor" and actor.state == actor.WARNING:
		var hand := foot + Vector2(h * 0.32, -h * 0.75)
		var at := cam.unproject_position(actor.game._rat.global_position)
		var length := clampi(ceili(hand.distance_to(at) / maxf(4, metre * 0.45)), 2, 45)
		for j in length:
			var p := hand.lerp(at, float(j) / length)
			draw_arc(p, metre * 0.24, 0, TAU, 6, INK, metre * 0.14)
			draw_arc(p, metre * 0.24, 0, PI, 3, Pigment.mark(), metre * 0.065)
	var lean := (0.26 if open else 0.025 * sway)
	if actor.kind == "bell" and actor.state == actor.WARNING:
		lean = -0.32 if UiKit.reduce_motion() else 0.35 * sin(pose * 7.0)
	if actor.kind == "archangel" and actor.state == actor.WARNING and not actor.raining:
		var grip := foot + Vector2(h * 0.24, -h * 0.52)
		if actor.zones[0].is_active():
			var raised := grip + Vector2(h * 0.75, -h * 1.25)
			_ray(grip, raised, h * 0.085, INK)
			_ray(grip, raised, h * 0.063, WHITE)
			var guard := grip.direction_to(raised).orthogonal() * h * 0.14
			draw_line(grip - guard, grip + guard, Pigment.mark(), h * 0.05)
	_stamp(actor.kind, foot, h, h * (0.78 if open else 1.0), lean)
	if open:
		# The white seal splits, leaving a black heart with a white cut.
		var chest := foot - Vector2(-h * 0.10, h * 0.34)
		_ray(chest - Vector2(1, 0) * metre * 0.4, chest + Vector2(metre * 0.13, metre * 0.5), metre * 0.35, INK)
		_ray(chest - Vector2(0, metre * 0.2), chest + Vector2(metre * 0.13, metre * 0.4), metre * 0.1, WHITE)

func _marks(foot: Vector2, h: float, pose: float) -> void:
	var feathers := 0
	var sword_tip := Vector2.INF
	for i in actor.CAP:
		var zone: DangerZone = actor.zones[i]
		var burn: float = actor.burns[i]
		if burn <= 0 and not zone.is_active():
			continue
		var target := cam.unproject_position(zone.danger_center)
		if rain and actor.raining and zone.is_active():
			var lift := clampf(zone.danger_time_left, 0, 1.6) * h
			var slant := 0.0 if UiKit.reduce_motion() else sin(pose + i) * 0.18
			var t := Transform2D(slant - 0.5, target - Vector2(-lift * 0.18, lift))
			rain.set_instance_transform_2d(feathers, t.scaled_local(Vector2.ONE * metre * 2.3))
			feathers += 1
		if burn <= 0:
			continue
		var r := zone.danger_radius * metre
		var spread := 0.85 if burn < 0.16 or Settings.effects_level < 1 else 1.0
		draw_set_transform(target, i * 0.37, Vector2(spread, spread * 0.88))
		draw_texture_rect(Blocks.block("burn"), Rect2(-r, -r, r * 2, r * 2), false)
		draw_set_transform(Vector2.ZERO)
		if rain and not actor.raining:
			sword_tip = target
	if rain:
		rain.visible_instance_count = feathers
		if feathers:
			draw_multimesh(rain, Blocks.block("feather"))
	if sword_tip.is_finite():
		var grip := foot + Vector2(h * 0.21, -h * 0.55)
		_ray(grip, sword_tip, metre * 0.85, INK)
		_ray(grip, sword_tip, metre * 0.63, WHITE)
		var crosspiece := grip.direction_to(sword_tip).orthogonal() * metre
		draw_line(grip - crosspiece, grip + crosspiece, Pigment.mark(), metre * 0.36)

