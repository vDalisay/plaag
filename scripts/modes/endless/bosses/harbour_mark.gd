extends DangerZone
## A stationary strip or open ring. The hunt owns its lifetime, including
## interruption by a Ward, pursuit or death. Light prints the exact hit area.
const Light := preload("res://scripts/modes/endless/church/light.gd")

var patch: Light.Patch
var inner := 0.0


func lane(boss, offset: float, length: float, width: float) -> DangerZone:
	arc_dir = boss.heading
	lane_half_width = width * 0.5
	var start: Vector3 = boss.flat(boss.global_position) + arc_dir * offset
	set_circle(start + arc_dir * (length * 0.5), length * 0.5, boss.duration)
	_open(boss, Light.LANE, start, Vector2(length, lane_half_width))
	return self


func ring(boss, inside: float, outside: float) -> DangerZone:
	inner = inside
	set_circle(boss.global_position, outside, boss.duration)
	_open(boss, Light.RING, danger_center, Vector2((outside + inside) * 0.5, (outside - inside) * 0.5))
	# A full Light pool can fall back to the ordinary strip for a lane.
	# There is no ordinary warning with a safe middle. Retry that turn.
	if not has_meta(&"own_mark"):
		retire()
		return null
	return self


func _open(boss, shape: int, at: Vector3, size: Vector2) -> void:
	var light: Light = boss._light_mgr()
	if light:
		patch = light.open(shape, at, arc_dir, size, 3)
		patch.gaps(0, [])
		if patch.ink or DisplayServer.get_name() == "headless":
			set_meta(&"own_mark", true)
	set_meta(&"priority_telegraph", true)
	top_level = true
	boss.add_child(self)
	global_transform = Transform3D(Basis(Vector3.UP, atan2(arc_dir.x, arc_dir.z)), danger_center)
	activate()


func warn(progress: float) -> void:
	if patch:
		patch.warn(progress)


func danger_contains(p: Vector3) -> bool:
	var off := Vector3(p.x - danger_center.x, 0.0, p.z - danger_center.z)
	if lane_half_width > 0.0:
		return absf(off.dot(arc_dir)) <= danger_radius and absf(off.cross(arc_dir).y) <= lane_half_width
	var r := off.length()
	return r >= inner and r <= danger_radius


func retire() -> void:
	if patch:
		patch.close()
	super()
