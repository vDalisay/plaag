extends RefCounted
## The Press. Every few seconds a rank of the Colony's own rats forms before the
## Lead Rat, rushes, Bites all along its line and runs home: wider for every rat
## there is. Its Evolution sends three ranks, one on the heels of another, and they
## shove the Crowd along and pile it against the walls.

const EVERY := 3.3
const FORM := 0.16
const RUSH := 0.42
const BITE := 0.16
const MOST := 96                # distinct Adults in all ranks together
const CAPTAIN := 7              # one in so many is drawn great
const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")

var arms: Node
var scene: Node
var left := 0.8
var ranks: Array[Dictionary] = []
var _carried := {}
var _drawings := PackedStringArray()


func _init(owner: Node) -> void:
	arms = owner


func release() -> void:
	ranks.clear()
	for id: int in _carried:
		if is_instance_id_valid(id):
			instance_from_id(id).position.y = 0.0
	_carried.clear()


func prepare() -> void:
	if not arms.figures or not _drawings.is_empty():
		return
	# The rank is one black edge of backs laid over one another like shingles; a few
	# great ones run in it, and it is their mouths that are seen to shut.
	for pose in 4:
		var key := "press_rat%d" % pose
		var mesh := Rats.little(arms.figures, Rats.RUN[pose], 1.0 if pose % 2 else -1.0)
		for i in mesh.get_surface_count():
			var ink := mesh.surface_get_material(i) as ShaderMaterial
			while ink:
				ink.set_shader_parameter("lift", Layers.OVER_CROWD)
				ink = ink.next_pass as ShaderMaterial
		arms.figures.add_pool(key, mesh, MOST)
		_drawings.append(key)
	for pose in 3:
		var key := "press_great%d" % pose
		arms.figures.add_pool(key, Rats.rat(arms.figures, [Rats.RUN[0], Rats.RUN[2], Rats.LUNGE[1]][pose], Rats.COATS[0], true, true, 0.06, Layers.OVER_CROWD + 0.6), MOST / CAPTAIN + 3)
		_drawings.append(key)


func power() -> float:
	return 26.0 * arms.effects.amount("press") * arms.scale_damage() * (1.0 + 0.0016 * scene._colony.sim.rat_count())


func width() -> float:
	return (1.6 + 0.62 * sqrt(float(scene._colony.sim.rat_count()))) * arms.reach()


func tick(delta: float) -> void:
	left -= delta
	if left <= 0.0:
		left = EVERY * arms.haste()
		var rows := 3 if arms.effects.amount("press_evolved") else 1
		for row in rows + arms.more():
			_form(0.26 * row, rows > 1)
	for i in range(ranks.size() - 1, -1, -1):
		if _run(ranks[i], delta):
			ranks.remove_at(i)
	for id: int in _carried.keys():
		if arms.clock - float(_carried[id]) < 0.1:
			continue
		var p: Variant = instance_from_id(id) if is_instance_id_valid(id) else null
		if p == null or p.position.y <= 0.02:
			if p != null:
				p.position.y = 0.0
			_carried.erase(id)
			continue
		p.position.y = maxf(0.0, p.position.y - delta * 6.0)


func _form(wait: float, shoves: bool) -> void:
	var ids: PackedInt32Array = scene._colony.sim.rat_ids()
	var wide := width()
	var busy := {}
	for r in ranks:
		for id: int in r.ids:
			busy[id] = true
	var files := clampi(roundi(wide / 0.92), 3, 32)
	var room := mini(files * (1 if shoves else 2), MOST - busy.size())
	if room <= 0 or ids.is_empty():
		return
	var mine := []
	var first := randi() % ids.size()
	for n in ids.size():
		var id := ids[(first + n) % ids.size()]
		if not busy.has(id) and not scene._colony.sim.rat_is_pup(id):
			mine.append(id)
			if mine.size() == room:
				break
	if mine.is_empty():
		return
	files = mini(files, mine.size())
	var spacing := minf(1.6, wide / files)
	ranks.append({"wait": wait, "t": 0.0, "ids": mine, "files": files, "spacing": spacing, "shoves": shoves, "hit": {}, "at": Vector3.INF, "dir": Vector3.FORWARD,
		"far": (6.5 + 0.11 * wide + 1.2 * arms.effects.amount("press")) * arms.reach(), "ends": PackedFloat32Array(), "done": 0.0})


## Each file runs until a wall is before it.
func _set_off(r: Dictionary) -> void:
	r.at = arms.lead.position
	var dir: Vector3 = scene._colony.heading
	dir.y = 0.0
	r.dir = dir.normalized() if dir.length_squared() > 0.01 else Vector3.FORWARD
	var ends := PackedFloat32Array()
	for f: int in r.files:
		var far := 1.2
		while far < float(r.far):
			var p := _place(r, f, far + 1.0)
			if scene._colony.nav.is_blocked_xy(p.x, p.z):
				break
			far += 1.0
		ends.append(minf(far, r.far))
	r.ends = ends
	var starts := PackedVector3Array()
	for id: int in r.ids:
		starts.append(scene._colony.sim.rat_position(id) if scene._colony.sim.has_rat(id) else r.at)
	r.starts = starts


func _place(r: Dictionary, file: int, along: float) -> Vector3:
	var dir: Vector3 = r.dir
	var off: float = (file - (r.files - 1) * 0.5) * r.spacing
	var bow: float = absf(off) / maxf(1.0, r.files * r.spacing * 0.5)
	return r.at + dir * (along - bow * bow * 0.06 * r.files) + Vector3(-dir.z, 0, dir.x) * off


func _run(r: Dictionary, delta: float) -> bool:
	if r.wait > 0.0:
		r.wait -= delta
		return false
	if r.t == 0.0:
		_set_off(r)
	r.t += delta
	var t: float = r.t
	var rush := clampf((t - FORM) / RUSH, 0.0, 1.0)
	rush = rush * rush * (1.6 - 0.6 * rush)
	var sim: ColonySim = scene._colony.sim
	var dir: Vector3 = r.dir
	var yaw := atan2(-dir.x, -dir.z)
	var ids: Array = r.ids
	var biting := t > FORM + RUSH
	var living := 0
	for n in ids.size():
		var f: int = n % int(r.files)
		var row: int = n / int(r.files)
		var along := lerpf(1.0, r.ends[f], rush) - row * 0.85 + 0.22 * sin(n * 2.4)
		var p := _place(r, f, along)
		if not sim.has_rat(ids[n]):
			continue
		living += 1
		p = (r.starts[n] as Vector3).lerp(p, smoothstep(0.0, FORM, t))
		if scene._colony.nav.is_blocked_xy(p.x, p.z):
			var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(p.x, p.z))
			p = Vector3(flat.x, 0, flat.y)
		sim.set_rat_position(ids[n], p)
		if arms.figures:
			var hop := 0.22 * absf(sin(floorf(arms.clock * 12.0) / 12.0 * 16.0 + n * 1.3))
			var snap := 0.45 * sin(PI * clampf((t - FORM - RUSH) / BITE, 0.0, 1.0)) if biting else 0.0
			var now := floori(arms.clock * 12.0)
			var grown := minf(1.0, t / FORM)
			# The line swells towards its middle, where the greatest runs.
			var heart := 1.0 - absf(f - (int(r.files) - 1) * 0.5) / (int(r.files) * 0.5)
			if n % CAPTAIN == CAPTAIN / 2:
				# Its jaws are open before the line shuts.
				var gallop := 6 if biting or rush > 0.72 else 4 + (now / 2 + n) % 2
				arms.figures.draw_body(_drawings[gallop], p + dir * (0.5 + snap * 1.6) + Vector3.UP * (hop + snap), yaw + 0.10 * sin(n * 1.7), 0.0, lerpf(1.2, lerpf(1.6, 2.7, heart * heart), grown), snap * 0.5)
			else:
				arms.figures.draw_body(_drawings[(now + f * 3) % 4], p + dir * snap * 1.6 + Vector3.UP * (hop + snap), yaw + 0.16 * sin(n * 1.7), 0.0, (1.0 + 0.22 * grown) * (1.0 + 0.16 * sin(n * 3.1)), snap * 0.5)
	if living == 0:
		return true
	if rush > 0.0 and rush < 1.0 or biting and r.done <= 0.0:
		_bite_along(r, rush, delta)
	if biting and r.done <= 0.0:
		r.done = 1.0
		_snap(r)
	return t > FORM + RUSH + BITE


func _bite_along(r: Dictionary, rush: float, delta: float) -> void:
	var dir: Vector3 = r.dir
	var cross := Vector3(-dir.z, 0, dir.x)
	var mid: Vector3 = _place(r, r.files / 2, lerpf(1.0, r.far, rush))
	var half: float = r.files * r.spacing * 0.5 + 0.9
	arms.blast_at = mid - dir * 2.0
	arms.blast_force = 6.0
	var p0 := power()
	for p in arms.around(mid, half + 1.2):
		if not is_instance_valid(p):
			continue
		var off: Vector3 = p.position - r.at
		var across := off.dot(cross)
		if absf(across) > half:
			continue
		var f := clampi(roundi(across / r.spacing + (r.files - 1) * 0.5), 0, r.files - 1)
		var along: float = lerpf(1.0, r.ends[f], rush)
		var gap: float = (p.position - _place(r, f, along)).dot(dir)
		if gap < -1.6 or gap > 1.1:
			continue
		var id: int = p.get_instance_id()
		if not r.hit.has(id):
			r.hit[id] = true
			arms._hit(p, p0, "press", 0)
		if r.shoves and is_instance_valid(p) and (p.is_in_group("crowd") or p.is_in_group("prey")) and not p.get("held") and _carried.size() < 70:
			var goal: Vector3 = p.position + dir * 11.0 * delta
			var flat: Vector2 = scene._colony.nav.resolve_xy(Vector2(goal.x, goal.z))
			p.position = Vector3(flat.x, move_toward(p.position.y, 0.25 + fposmod(id * 0.618, 1.0) * 0.8, delta * 5.0), flat.y)
			_carried[id] = arms.clock
	arms.blast_force = 0.0


## The whole line shuts at once.
func _snap(r: Dictionary) -> void:
	var spots := clampi(roundi(r.files * r.spacing / 4.5), 1, 5)
	for n in spots:
		var f := clampi(roundi((n + 0.5) / spots * r.files), 0, r.files - 1)
		var p := _place(r, f, r.ends[f] + 0.8)
		arms._sweep(p, 2.4, power() * 0.5, "press", 0, 7.0)
		if arms.figures:
			arms.InkEffects.mark(scene.get_tree(), &"crack", p, randf() * TAU, 0.8, 1.6)
	if arms.figures:
		GameFeel.shake_camera(scene.get_tree(), minf(0.3, 0.05 + 0.006 * r.files))
