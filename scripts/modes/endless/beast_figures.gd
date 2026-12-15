extends RefCounted
## Friendly and turned beasts share the same street pools. Only prepare poses
## the street has needed, including on the way through the Wyrm's four stages.
const Wyrm := preload("res://scripts/modes/endless/wyrm_meshes.gd")
const Rider := preload("res://scripts/modes/endless/rider_meshes.gd")
static var _meshes := {}


static func _above_marks(mesh: ArrayMesh) -> void:
	for surface in mesh.get_surface_count():
		var ink := mesh.surface_get_material(surface) as ShaderMaterial
		while ink:
			match ink.shader.resource_path.get_file():
				"ink_titan.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator.gdshader")
				"ink_titan_flat.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator_flat.gdshader")
				"ink_titan_rim.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator_rim.gdshader")
			ink.set_shader_parameter("window_radius", 0.0)
			ink = ink.next_pass as ShaderMaterial


static func clear_cache() -> void:
	_meshes.clear()


## The Wyrm in its pieces along `spine` (wyrm_meshes.gd lay()): each bone on its
## pivot, turned toward the one before; the skull looks along `heading`.
## `swell`: bone -> how much wider and taller it is drawn (a swallowed rat going down).
static func wyrm(f: Node, stage: int, pose: String, flying: bool, spine: Array[Vector3], heading: Vector3, size := 1.0, swell := {}, foe := false) -> void:
	for i in Wyrm.BONES:
		var v := Wyrm.variant(stage, i, pose, flying)
		# Turned on the Colony, its skull's coals and throat burn in the enemy's ink.
		var hostile := foe and i == 0
		var key := Wyrm.piece_key(stage, i, v) + ("_foe" if hostile else "")
		if not f.pools.has(key):
			if not _meshes.has(key):
				_meshes[key] = Wyrm.piece(f, stage, i, v, hostile)
				_above_marks(_meshes[key])
			f.add_pool(key, _meshes[key], 2)
		var ahead := heading if i == 0 else spine[i] - spine[i + 1]
		var fat: float = swell.get(i, 1.0)
		f.place(key, Transform3D(Basis(Vector3.UP, atan2(ahead.x, ahead.z)) * Basis.from_scale(Vector3(fat, fat, 1.0) * size), spine[i]))


## One drawing of the Egg in the street (wyrm_meshes.gd EGG_*).
static func egg(f: Node, drawing: int, xf: Transform3D) -> void:
	var key := "wyrm_egg%d" % drawing
	if not f.pools.has(key):
		if not _meshes.has(key):
			_meshes[key] = Wyrm.egg(f, drawing)
			_above_marks(_meshes[key])
		f.add_pool(key, _meshes[key], 2)
	f.place(key, xf)


## The Wyrm going straight along `heading` from `at` (Wrath, the drawings' sheet),
## its wave run on by `travel` metres.
static func wyrm_line(f: Node, stage: int, pose: String, at: Vector3, heading: Vector3, size := 1.0, travel := 0.0, foe := false) -> void:
	var turn := Basis(Vector3.UP, atan2(heading.x, heading.z))
	var flying := pose.begins_with("fly")
	var line := func(d: float) -> Transform3D: return Transform3D(turn, at - heading * d)
	wyrm(f, stage, pose, flying, Wyrm.lay(line, size, travel, stage, flying), heading, size, {}, foe)


## `foe`: the enemy's fire, black with the enemy's ink up its tongues and a bone heart.
static func gout(f: Node, at: Vector3, heading: Vector3, reach: float, wide: bool, frame: int, frames: int, foe := false) -> void:
	# Keep the middle of the burst going until the last two drawings.
	var drawing := 0 if frame == 0 else 1 + (frame - 1) % 2
	if frame >= frames - 2:
		drawing = Wyrm.GOUTS - (frames - frame)
	var key := ("gout_foe%d" if foe else "gout%d") % drawing
	if not f.pools.has(key):
		if not _meshes.has(key):
			_meshes[key] = Wyrm.gout(f, drawing, foe)
			_above_marks(_meshes[key])
		f.add_pool(key, _meshes[key], 1)
	var size := Vector3(2.0 if wide else 1.0, 1.0, reach / Wyrm.GOUT)
	var basis := Basis(Vector3.UP, atan2(heading.x, heading.z)) * Basis.from_scale(size)
	# In flight the tip still lands on the cobbles at the full ground reach.
	basis.z.y = -at.y / Wyrm.GOUT
	f.place(key, Transform3D(basis, at))


## `size` is the player's own Rider's beside the Lead Rat unless given (Wrath draws
## him to his lane's reach); `foe` cuts his eyes and his blade's blood in the enemy's
## ink; `fall` rolls him over onto the horse's side (radians), lying on the street.
static func rider(f: Node, pose: String, at: Vector3, heading: Vector3, load_share := 0.0, size := 1.3, foe := false, fall := 0.0) -> void:
	var key := Rider.key(pose) + ("_foe" if foe else "")
	if not f.pools.has(key):
		if not _meshes.has(key):
			_meshes[key] = Rider.rider(f, Rider.POSES[pose], pose, foe)
			_above_marks(_meshes[key])
		f.add_pool(key, _meshes[key], 1)
	var stand := Basis(Vector3.RIGHT, -0.42) * Basis(Vector3.UP, atan2(heading.x, heading.z))
	if fall != 0.0:
		# Over on the far flank, about the hooves, so the belly and the legs face us.
		stand = stand * Basis(Vector3.BACK, -fall)
		at += Vector3.UP * 0.32 * sin(fall) * size
	var xf := Transform3D(stand * Basis.from_scale(Vector3.ONE * size), at)
	f.place(key, xf)
	# His scythe loads red from the heel to the point (pale_rider.gd).
	if load_share <= 0.02:
		return
	var red := Rider.fill_key(pose, load_share)
	if not f.pools.has(red):
		if not _meshes.has(red):
			_meshes[red] = Rider.fill(f, pose, load_share)
			_above_marks(_meshes[red])
		f.add_pool(red, _meshes[red], 1)
	f.place(red, xf)
