extends RefCounted
## Shared wind heading, turns, and downwind visual drift for Exterminators that
## read the wind (the Fumigator in the Plague Pits, the Field-Burner in the
## Countryside). Keeps wind presentation identical without new art.

const Marks := preload("res://scripts/modes/endless/bosses/marks.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")


static func pick_dir(rng: RandomNumberGenerator) -> Vector3:
	var angle: float = rng.randf_range(0.0, TAU)
	return Vector3(cos(angle), 0.0, sin(angle)).normalized()


static func turn_dir(current: Vector3, rng: RandomNumberGenerator, angle_delta := 0.0) -> Vector3:
	var turn: float = angle_delta if absf(angle_delta) > 0.01 else rng.randf_range(PI * 0.55, PI * 0.90)
	var next: Vector3 = current.rotated(Vector3.UP, turn)
	next.y = 0.0
	return next.normalized() if next.length_squared() > 0.0001 else Vector3.RIGHT


static func cross_dir(wind_dir: Vector3) -> Vector3:
	var c: Vector3 = wind_dir.cross(Vector3.UP)
	c.y = 0.0
	return c.normalized() if c.length_squared() > 0.0001 else Vector3.FORWARD


static func spawn_wisps(owner: Node3D, at: Vector3, count: int, token_size := 0.048, kind := "fume") -> Array[Node3D]:
	var out: Array[Node3D] = []
	for _i in count:
		var f: Node3D = Marks.token(owner, kind, token_size)
		f.global_position = at + Vector3.UP * 0.5
		out.append(f)
	return out


static func step_wisps(
	wisps: Array, origin: Vector3, wind_dir: Vector3, length: float, spread_radius: float, clock: float, rate := 0.55
) -> void:
	if wisps.is_empty():
		return
	var side: Vector3 = cross_dir(wind_dir)
	var count: int = maxi(1, wisps.size())
	for k in wisps.size():
		var f: Node3D = wisps[k] as Node3D
		if f == null or not is_instance_valid(f):
			continue
		var u: float = fposmod(clock * rate + float(k) / float(count), 1.0)
		var sway: float = sin(u * TAU + float(k) * 1.7) * spread_radius * 0.38
		f.global_position = origin + wind_dir * (u * length) + side * sway + Vector3.UP * (0.35 + 0.65 * sin(u * PI))
		f.scale = Vector3.ONE * (0.55 + 0.75 * sin(u * PI))


static func free_wisps(wisps: Array) -> void:
	for f: Variant in wisps:
		if f is Node3D and is_instance_valid(f):
			(f as Node3D).queue_free()


static func emit_drift_vfx(
	tree: SceneTree, origin: Vector3, wind_dir: Vector3, length: float, scale_val: float,
	rng: RandomNumberGenerator, fx_id: StringName = &"herb"
) -> void:
	if tree == null or DisplayServer.get_name() == "headless":
		return
	var drift_pt: Vector3 = origin + wind_dir * (length * rng.randf_range(0.15, 0.88))
	Vfx.play(tree, fx_id, drift_pt, wind_dir, scale_val)
