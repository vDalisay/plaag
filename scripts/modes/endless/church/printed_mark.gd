extends "res://scripts/modes/endless/church/light.gd".Patch
## Keep the Church blow's put/warn/burn/close contract, without opening a
## light or changing its hit tests and the Colony's small steering circles.
const Light := preload("res://scripts/modes/endless/church/light.gd")

var zones: Array[DangerZone] = []
## A cross printed as a Latin one: [head, half the beam, foot] as parts of `size.x`,
## the beam along `dir`, the head towards UP x dir. Zero prints the even cross.
var latin := Vector3.ZERO


func _init(owner: Node, shape: int, centre: Vector3, direction: Vector3, extent: Vector2, arms := Vector3.ZERO) -> void:
	holy = true
	kind = shape
	latin = arms
	for i in (2 if kind == Light.CROSS else 1):
		var zone := DangerZone.new()
		zone.set_meta(&"priority_telegraph", true)
		zone.set_meta(&"holy", holy)
		owner.add_child(zone)
		zone.add_to_group(DangerZone.PRINT_ONLY)
		zones.append(zone)
	put(centre, direction, extent)
	warn(0.0)


func put(where: Vector3, dir := Vector3.RIGHT, how := Vector2.ZERO) -> void:
	super(where, dir, how)
	if kind == Light.CROSS and latin != Vector3.ZERO:
		# The beam about the crossing; the upright from the head's end to the foot's.
		var up := Vector3.UP.cross(dir).normalized()
		var lines := [[at, dir, size.x * latin.y], [at + up * size.x * (latin.x - latin.z) * 0.5, up, size.x * (latin.x + latin.z) * 0.5]]
		for i in zones.size():
			var line: Array = lines[i]
			zones[i].lane_half_width = size.y
			zones[i].global_rotation.y = atan2((line[1] as Vector3).x, (line[1] as Vector3).z)
			zones[i].set_circle(line[0], maxf(float(line[2]), 0.01), 1.0 - fill)
		return
	for z in zones:
		var middle := at
		var radius := size.x
		if kind == Light.LANE:
			radius *= 0.5
			middle += dir * radius
		if kind != Light.ROUND:
			z.lane_half_width = size.y
			z.global_rotation.y = atan2(dir.x, dir.z)
		z.set_circle(middle, maxf(radius, 0.01), 1.0 - fill)
		dir = dir.cross(Vector3.UP)


func warn(t: float) -> void:
	super(t)
	for z in zones:
		z.danger_time_left = 1.0 - fill


func burn() -> void:
	warn(1.0)
	super()


func close() -> void:
	for z in zones:
		if is_instance_valid(z):
			z.remove_from_group(DangerZone.PRINT_ONLY)
			z.queue_free()
	zones.clear()
	gone = true
