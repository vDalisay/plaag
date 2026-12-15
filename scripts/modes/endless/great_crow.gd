extends RefCounted
## The Great Crow: the Murder gathered into one great crow wheeling over the Lead
## Rat. It grows across titan.STAGES from a dense flock (stage 0) to a great crow
## (stages 1-2) to a darkening canopy and sky that blacks the page out (stages 3-5),
## while keeping an eye of open street over the Lead Rat so enemy attacks remain
## readable. Surge sends it diving down the street the Lead Rat faces, carrying
## the Crowd along its line.
##
## Drawn by hierarchy, not by number: one great crow (great_crow_meshes.gd, six
## drawings), three middling crows of the Murder at its wings, a few small ones
## that leave and join it at the tips. Its shadow lies hatched on the street and
## slashes along the corridor when it dives. From stage 3 the sky closes over
## the page edges (shaders/vfx_crow_veil.gdshader), the page round the Lead Rat
## open. Everything is batched; the veil is one quad.

const Birds := preload("res://scripts/modes/endless/bird_meshes.gd")
const Cut := preload("res://scripts/modes/endless/great_crow_meshes.gd")
const Murder := preload("res://scripts/modes/endless/murder.gd")
const Person := preload("res://scripts/modes/endless/crowd_person.gd")
const InkEffects := preload("res://scripts/vfx/vfx.gd")
const Areas := preload("res://scripts/vfx/vfx_areas.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const VEIL := preload("res://shaders/vfx_crow_veil.gdshader")
const SHADOW := preload("res://shaders/vfx_crow_shadow.gdshader")
const ColonyLine := preload("res://scripts/style/colony_line.gd")
## The Colony's line round it, in page pixels: red, and the bone hair outside it.
const LINE_RED := 3.2
const LINE_BONE := 1.4

enum { WHEEL, TELEGRAPH, DIVE, PULLUP }

## Size of the great crow at each stage (a wingspan of about seven metres at 1);
## stage 0 is the Murder gathered, not yet one bird.
const STAGE_SCALE := [0.0, 0.85, 1.05, 1.30, 1.55, 1.80]
const STAGE_HEIGHT := [6.5, 7.8, 8.8, 10.0, 11.4, 12.8]
const STAGE_ORBIT := [6.2, 7.2, 8.2, 9.0, 9.8, 10.6]
## How far the sky has closed, and how many pinions each of its three wings has.
const STAGE_VEIL := [0.0, 0.0, 0.0, 0.55, 0.80, 1.0]
const STAGE_PINIONS := [0, 0, 0, 2, 3, 4]
## Its widest wingspan as a share of the view's height, so it never buries the page.
const SPAN_MOST := 0.34
const SPAN := 7.1
## Share of _dive_dur spent dropping from wheeling height to street level (ease-in).
const DIVE_DROP_SHARE := 0.26
const STREET_LIFT := 1.6
const GCROW_KEYS: PackedStringArray = ["gcrow0", "gcrow1", "gcrow2", "gcrow3", "gcrow4", "gcrow5"]
const GCROW_SHADOW_KEYS: PackedStringArray = [
	"gcrow_shadow0", "gcrow_shadow1", "gcrow_shadow2",
	"gcrow_shadow3", "gcrow_shadow4", "gcrow_shadow5",
	"gcrow_shadow6", "gcrow_shadow7",
]
## Turned on the Colony (Wrath): the same drawings in the enemy's inks, a bone rim and
## the enemy's edge where the Colony's red line was, the Starstone and the gape in the
## enemy's ink, and the two mantles (Cut.MANTLE0, MANTLE1) with their shadows. Cut
## only when a Wrath takes this form.
const GCROW_FOE_KEYS: PackedStringArray = ["gcrow_foe0", "gcrow_foe1", "gcrow_foe2", "gcrow_foe3", "gcrow_foe4", "gcrow_foe5", "gcrow_foe6", "gcrow_foe7"]
const FOE_RIM := 0.10
## Its fall, drawing by drawing, and how it is turned in each.
const FALL_POSE := [Cut.FLARE, Cut.FLARE, Cut.UP, Cut.UP, Cut.FOLD, Cut.FOLD, Cut.DOWN]
const FALL_TILT := [Vector3(-0.4, 0, 0), Vector3(-0.45, 0, 0.1), Vector3(-0.2, 0, 0.5), Vector3(0, 0, 0.8),
	Vector3(0.3, 0, 1.2), Vector3(0.4, 0, 1.0), Vector3(0.2, 0, 0.6)]
const EnemyEdge := preload("res://scripts/style/enemy_edge.gd")

var titan: Node
var arms: Node
var scene: Node
var lead: Node3D

var state := WHEEL
var angle := 0.0
var pos := Vector3.ZERO
var yaw := 0.0
var alt := 1.0
var dives := 0
var surge_dives := 0
var carried_count := 0

var _held_surge := false
var _dive_cd := 0.8
var _auto_cd := 5.5
var _t := 0.0
var _start_alt := 1.0
var _telegraph_dur := 0.28
var _dive_dur := 0.82
var _pullup_dur := 0.45
var _dive_origin := Vector3.ZERO
var _dive_dir := Vector3.RIGHT
var _dive_len := 24.0
var _dive_half := 4.0
var _dive_surge := false
var _sweep_left := 0.0
var _vfx_left := 0.0
var _pull_from := Vector3.ZERO
var _struck := false
var _carried: Array[Person] = []

# ---- drawing
var _cut_task := -1
var _cut: Array = []
var _inked := false
var _shade_mat: ShaderMaterial
var _veil: MeshInstance3D
var _veil_mat: ShaderMaterial
var _trail: Array = []          # [ground, yaw, pose, shadow_size] of the last drawings of a dive
var _last_drawing := -1
## A god turned on the Colony (wrath.gd): its own inks, no Murder with it, drawn no
## smaller than `span_floor` metres across, thrown by a bite (`shock`, 1 to 0) and
## falling (`falling`, the share of its fall; below 0 it is not).
var foe := false
var span_floor := 0.0
var shock := 0.0
var falling := -1.0
var _foe_task := -1
var _foe_cut: Array = []
var _foe_inked := false


func _init(owner_titan: Node) -> void:
	titan = owner_titan
	arms = owner_titan.arms
	scene = owner_titan.scene
	lead = owner_titan.lead
	pos = lead.position + Vector3(STAGE_ORBIT[0], STAGE_HEIGHT[0], 0.0)
	if scene.director != null and not scene.director.round_ended.is_connected(_release_carried):
		scene.director.round_ended.connect(_release_carried)


func _release_carried(_reason := "") -> void:
	for p in _carried:
		if is_instance_valid(p) and not p.held:
			p.position.y = 0.0
	_carried.clear()


func rest() -> void:
	_release_carried()
	state = WHEEL
	_t = 0.0
	_trail.clear()
	if _veil:
		_veil.hide()


func tick(delta: float, strike: bool) -> void:
	var st: int = clampi(titan.stage, 0, STAGE_SCALE.size() - 1)
	var girth: float = titan.girth()
	_dive_cd = maxf(0.0, _dive_cd - delta)
	_auto_cd = maxf(0.0, _auto_cd - delta)
	_vfx_left = maxf(0.0, _vfx_left - delta)

	var surging: bool = bool(lead.surging)
	var surge_edge := surging and not _held_surge
	_held_surge = surging

	# Smoothly settle anyone previously carried in the slipstream back onto the street.
	_settle_carried(delta)

	match state:
		WHEEL:
			var orbit: float = STAGE_ORBIT[st] * arms.reach()
			var height: float = STAGE_HEIGHT[st]
			var speed: float = (1.35 + 0.14 * st) / maxf(0.65, arms.haste())
			angle = fmod(angle + delta * speed, TAU)
			var want := lead.position + Vector3(cos(angle) * orbit, height, sin(angle) * orbit)
			pos = pos.lerp(want, minf(1.0, delta * 7.5))
			alt = lerpf(alt, 1.0, minf(1.0, delta * 8.0))
			yaw = atan2(-sin(angle), cos(angle))
			if strike:
				var under := Vector3(pos.x, 0.0, pos.z)
				var rad: float = (2.8 + 0.65 * st) * arms.reach()
				var pass_power: float = (34.0 + 14.0 * st) * arms.scale_damage() * (0.85 + 0.15 * girth)
				arms._sweep(under, rad, pass_power, "great_crow", 0, 5.0)
				if arms.figures and _vfx_left <= 0.0:
					_vfx_left = 0.6
					var v := InkEffects.get_vfx(arms.get_tree()) as InkEffects
					if v != null and v.areas != null:
						v.areas.add(Areas.Kind.WAVE, under, rad * 0.8, 0.32, Areas.RED)
			if surge_edge and _dive_cd <= 0.0:
				_begin_dive(true, st)
			elif _auto_cd <= 0.0:
				_begin_dive(false, st)

		TELEGRAPH:
			_t += delta
			var rear: Vector3 = _dive_origin - _dive_dir * 3.0 + Vector3.UP * (STAGE_HEIGHT[st] + 1.4)
			pos = pos.lerp(rear, minf(1.0, delta * 12.0))
			alt = lerpf(alt, 1.0, minf(1.0, delta * 10.0))
			yaw = atan2(_dive_dir.x, _dive_dir.z)
			if _t >= _telegraph_dur:
				state = DIVE
				_t = 0.0
				_start_alt = alt
				_sweep_left = 0.0
				dives += 1
				if _dive_surge:
					surge_dives += 1
				_struck = false

		DIVE:
			_t += delta
			var u := clampf(_t / maxf(0.1, _dive_dur), 0.0, 1.0)
			# First contact is the start of the promised corridor. Keep the
			# attack's old time on the ground, including its sweep cadence.
			var run := maxf(0.0, (u - DIVE_DROP_SHARE) / (1.0 - DIVE_DROP_SHARE))
			var along := _dive_len * run if u >= DIVE_DROP_SHARE else -3.0 * (1.0 - pow(u / DIVE_DROP_SHARE, 2.0))
			var head_xz := _dive_origin + _dive_dir * along
			head_xz.y = 0.0
			var drop_t := clampf(u / DIVE_DROP_SHARE, 0.0, 1.0)
			if u < DIVE_DROP_SHARE:
				alt = lerpf(_start_alt, 0.0, drop_t * drop_t)
			elif u > 0.85:
				var lift_t := (u - 0.85) / 0.15
				alt = 0.14 * lift_t * lift_t
			else:
				alt = 0.0
			var dive_y := lerpf(2.3 + 0.22 * st, STAGE_HEIGHT[st] * 0.65, alt)
			pos = Vector3(head_xz.x, dive_y, head_xz.z)
			yaw = atan2(_dive_dir.x, _dive_dir.z)

			if u >= DIVE_DROP_SHARE:
				_carry_crowd(delta, head_xz, run)

			_sweep_left -= delta
			if not _struck and u >= DIVE_DROP_SHARE:
				_struck = true
				if arms.figures:
					InkEffects.mark(arms.get_tree(), &"crack", head_xz, yaw, _dive_half * 0.65, 1.1)
					GameFeel.shake_camera(arms.get_tree(), 0.22 + 0.04 * st)
			if _struck and _sweep_left <= 0.0:
				_sweep_left = 0.06
				var dive_power: float = (78.0 + 28.0 * st) * (1.25 if _dive_surge else 1.0) * arms.scale_damage() * (0.9 + 0.18 * girth)
				arms._sweep(head_xz, _dive_half, dive_power, "great_crow", 0, 11.0)
				_blind_corridor(head_xz, _dive_half * 1.1, 3.0 + 0.4 * st)
				_batter_houses(head_xz, _dive_half + 1.4)
				if arms.figures and _vfx_left <= 0.0:
					_vfx_left = 0.09
					InkEffects.play(arms.get_tree(), &"endless_wave", head_xz, _dive_dir, _dive_half * 0.55)
					arms.murder.throw_feathers(pos, 3, 0.9 * arms.murder.view_scale(), _dive_dir * 9.0)

			if u >= 1.0:
				arms.murder.finish_pass(_dive_origin, _dive_dir, _dive_len)
				state = PULLUP
				_pull_from = pos
				_t = 0.0
				_start_alt = alt
				_dive_cd = 2.0 if _dive_surge else 1.4
				_auto_cd = maxf(4.2, 7.6 - 0.55 * st)

		PULLUP:
			_t += delta
			var u := clampf(_t / _pullup_dur, 0.0, 1.0)
			var climb := 1.0 - (1.0 - u) * (1.0 - u)
			var orbit: float = STAGE_ORBIT[st] * arms.reach()
			var want := lead.position + Vector3(cos(angle) * orbit, STAGE_HEIGHT[st], sin(angle) * orbit)
			pos = _pull_from.lerp(want, smoothstep(0.0, 1.0, u)) + _dive_dir * (16.0 * u * (1.0 - u))
			alt = lerpf(_start_alt, 1.0, climb)
			if u >= 1.0:
				state = WHEEL
				alt = 1.0

	if arms.figures != null and arms.murder != null and arms.murder.ensure_pools() and _ensure_drawings():
		_draw(st, girth)


func _begin_dive(by_surge: bool, st: int) -> void:
	var heading: Vector3 = scene._colony.surge_goal_heading() if by_surge else scene._colony.heading
	heading.y = 0.0
	if heading.length_squared() < 0.01:
		heading = Vector3.RIGHT
	_dive_dir = heading.normalized()
	_dive_origin = Vector3(lead.position.x, 0.0, lead.position.z) - _dive_dir * 3.5
	_dive_len = (22.0 + 4.5 * st) * (1.28 if by_surge else 1.0) * arms.reach()
	_dive_half = (3.4 + 0.72 * st) * (1.18 if by_surge else 1.0) * arms.reach()
	_dive_surge = by_surge
	_telegraph_dur = 0.22 if by_surge else 0.32
	_dive_dur = (0.72 + 0.08 * st) / (1.0 - DIVE_DROP_SHARE)
	_t = 0.0
	state = TELEGRAPH
	# No lane is printed: while it rears, its shadow is thrown down the corridor
	# ahead of it in three prints (_draw_shadow), which is the warning.


## Sweeps non-held Crowd people along the Great Crow's dive line, lifting them
## briefly in the draft and resolving walls cleanly through nav.resolve_xy.
func _carry_crowd(delta: float, head_xz: Vector3, progress: float) -> void:
	var nav: NavField = scene._colony.nav
	var carry_rad := _dive_half * 1.15
	var carry_rad2 := carry_rad * carry_rad
	var speed := (_dive_len / maxf(0.1, _dive_dur * (1.0 - DIVE_DROP_SHARE))) * 0.92
	var step := _dive_dir * speed * delta
	var side := Vector3(-_dive_dir.z, 0.0, _dive_dir.x)
	var pulled := 0
	for entry in arms.around(head_xz, carry_rad):
		if pulled >= 36:
			break
		if not is_instance_valid(entry) or not (entry is Person):
			continue
		var p := entry as Person
		if p.state == Person.AWAY or p.held or p.infection.is_dead():
			continue
		if p.band == null or p.band.kind == "elite" or p.is_in_group("exterminator"):
			continue
		var off := Vector3(p.position.x - head_xz.x, 0.0, p.position.z - head_xz.z)
		if off.length_squared() > carry_rad2:
			continue
		# Pull slightly inward toward the dive line as it carries them forward.
		var across := off.dot(side)
		var next := Vector2(p.position.x + step.x - side.x * across * minf(1.0, delta * 3.5),
				p.position.z + step.z - side.z * across * minf(1.0, delta * 3.5))
		var flat := nav.resolve_xy(next)
		p.position.x = flat.x
		p.position.z = flat.y
		p.position.y = lerpf(p.position.y, 0.45 + 0.45 * sin(PI * progress), minf(1.0, delta * 12.0))
		p.state = Person.REEL
		p.wait = maxf(p.wait, 0.65)
		p.cooldown = maxf(p.cooldown, 1.15)
		p.touch_left = maxf(p.touch_left, 1.15)
		p.velocity = _dive_dir * (speed * 0.65)
		p.yaw = atan2(_dive_dir.x, _dive_dir.z)
		if not _carried.has(p) and _carried.size() < 96:
			_carried.append(p)
			carried_count += 1
		pulled += 1


func _settle_carried(delta: float) -> void:
	for i in range(_carried.size() - 1, -1, -1):
		var p: Person = _carried[i]
		if not is_instance_valid(p) or p.state == Person.AWAY or p.held:
			_carried.remove_at(i)
			continue
		if state != DIVE:
			p.position.y = move_toward(p.position.y, 0.0, delta * 4.5)
			if p.position.y <= 0.001:
				p.position.y = 0.0
				_carried.remove_at(i)


func _blind_corridor(at: Vector3, radius: float, duration: float) -> void:
	var r2 := radius * radius
	var done := 0
	for entry in arms.around(at, radius):
		if done >= 8:
			break
		if not is_instance_valid(entry):
			continue
		var node := entry as Node3D
		if node.global_position.distance_squared_to(at) > r2:
			continue
		if arms.murder._apply_blind(node, duration):
			done += 1


func _batter_houses(at: Vector3, radius: float) -> void:
	var r2 := radius * radius
	var cell_x := floori(at.x / 28.0)
	var cell_z := floori(at.z / 28.0)
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var chunk: Node3D = scene.chunks.get(Vector2i(cell_x + dx, cell_z + dz))
			if not is_instance_valid(chunk):
				continue
			for lot: Dictionary in chunk._houses:
				var house: Node3D = lot.house
				if not is_instance_valid(house) or house.has_meta("broken") or not is_instance_valid(lot.root):
					continue
				if (lot.root.global_position as Vector3).distance_squared_to(at) <= r2:
					arms.houses.break_house(house, true)


# ------------------------------------------------------------------ drawing
## The six drawings are cut on worker threads when it wakes and inked together
## once all are cut; until then nothing of it is drawn (the awakening plate is up).
func _ensure_drawings() -> bool:
	if _inked:
		return not foe or _ensure_foe()
	if _cut_task < 0:
		_cut.resize(Cut.COUNT)
		_cut_task = WorkerThreadPool.add_group_task(_cut_one, Cut.COUNT, 3, false, "Great Crow")
		return false
	if not Run.group_done(_cut_task):
		return false
	WorkerThreadPool.wait_for_group_task_completion(_cut_task)
	_shade_mat = ShaderMaterial.new()
	_shade_mat.shader = SHADOW
	_shade_mat.render_priority = Layers.VEIL
	# Ours: the Colony's red line round it, in place of a bone rim of its own.
	var line := ColonyLine.chain(LINE_RED, LINE_BONE)
	for pose in Cut.COUNT:
		var crow := Cut.mesh(arms.figures, _cut[pose], 0.0)
		ColonyLine.hang(crow, line)
		arms.figures.add_pool(GCROW_KEYS[pose], crow, 1)
		arms.figures.add_pool(GCROW_SHADOW_KEYS[pose], Cut.shadow(_cut[pose], _shade_mat), 5)
	_cut.clear()
	_veil_mat = ShaderMaterial.new()
	_veil_mat.shader = VEIL
	_veil_mat.render_priority = Layers.VEIL
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_veil = MeshInstance3D.new()
	_veil.mesh = quad
	_veil.material_override = _veil_mat
	_veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_veil.extra_cull_margin = 16384.0
	_veil.visible = false
	arms.figures.add_child(_veil)
	_inked = true
	return not foe or _ensure_foe()


func _cut_one(i: int) -> void:
	var blocks := Cut.cut(i)
	for b: RefCounted in blocks:
		b.prepare()
	_cut[i] = blocks


func _ensure_foe() -> bool:
	if _foe_inked:
		return true
	if _foe_task < 0:
		_foe_cut.resize(Cut.FOE_COUNT)
		_foe_task = WorkerThreadPool.add_group_task(_cut_foe, Cut.FOE_COUNT, 3, false, "Great Crow turned")
		return false
	if not Run.group_done(_foe_task):
		return false
	WorkerThreadPool.wait_for_group_task_completion(_foe_task)
	for pose in Cut.FOE_COUNT:
		var crow := Cut.mesh(arms.figures, _foe_cut[pose], FOE_RIM)
		# Above the Colony's marks, in the Exterminators' inks (beast_figures.gd _above_marks).
		for surface in crow.get_surface_count():
			var ink := crow.surface_get_material(surface) as ShaderMaterial
			while ink:
				match ink.shader.resource_path.get_file():
					"ink_titan.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator.gdshader")
					"ink_titan_flat.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator_flat.gdshader")
					"ink_titan_rim.gdshader": ink.shader = preload("res://shaders/ink/ink_exterminator_rim.gdshader")
				ink.set_shader_parameter("window_radius", 0.0)
				ink = ink.next_pass as ShaderMaterial
		if EnemyEdge.on():
			var last := crow.surface_get_material(0) as ShaderMaterial
			while last.next_pass:
				last = last.next_pass as ShaderMaterial
			last.next_pass = EnemyEdge.edge(FOE_RIM)
		arms.figures.add_pool(GCROW_FOE_KEYS[pose], crow, 1)
		if pose >= Cut.COUNT:
			# The mantles' shadows: the player's crow has none of these drawings.
			arms.figures.add_pool(GCROW_SHADOW_KEYS[pose], Cut.shadow(_foe_cut[pose], _shade_mat), 2)
	_foe_cut.clear()
	_foe_inked = true
	return true


func _cut_foe(i: int) -> void:
	var blocks := Cut.cut(i, true)
	for b: RefCounted in blocks:
		b.prepare()
	_foe_cut[i] = blocks


func _draw(st: int, girth: float) -> void:
	var clock: float = arms.clock
	var drawing := floori(clock * 12.0)
	var murder: RefCounted = arms.murder
	var still: bool = UiKit.reduce_motion()
	var grow: float = murder.view_scale()
	var back: Vector3 = murder.cam_back()
	# Drawn larger as the view opens, so over a big Colony it still reads as one bird
	# and not as part of the swarm under it. Capped at SPAN_MOST when wheeling high;
	# shrinks to true ground size as it stoops into the street.
	var wide: float = pow(clampf(murder.view() / 34.0, 1.0, 1.7), 0.6)
	var wheel_size: float = minf(STAGE_SCALE[st] * (0.92 + 0.04 * minf(girth, 5.0)) * wide, murder.view() * SPAN_MOST / SPAN)
	var ground_size: float = wheel_size / Murder.HIGH_SCALE
	var size: float = ground_size * Murder.height_scale(alt)
	if span_floor > 0.0:
		# As wide as the lane it cuts, even at the foot of its stoop.
		ground_size = maxf(ground_size, span_floor / SPAN)
		size = maxf(ground_size, minf(ground_size * Murder.height_scale(alt), murder.view() * SPAN_MOST / SPAN))
	var beat := 0
	var pose := Cut.GLIDE
	var tilt := Vector3.ZERO
	var bob := 0.0
	match state:
		TELEGRAPH:
			# Rears back and up before the stoop.
			pose = Cut.FLARE
			tilt.x = -0.30
		DIVE:
			var u := clampf(_t / maxf(0.1, _dive_dur), 0.0, 1.0)
			pose = Cut.FOLD if u < 0.21 else (Cut.FLARE if u < 0.40 else Cut.GLIDE)
			tilt.x = 0.48 * sin(PI * minf(u / DIVE_DROP_SHARE, 1.0)) - 0.28 * smoothstep(0.78, 1.0, u)
		PULLUP:
			beat = drawing & 3
			pose = Cut.BEAT[beat]
			tilt.x = -0.28
		_:
			# A heavy beat, one drawing every three frames, then a long glide.
			var cycle := drawing % 30
			if cycle < 12 and not still:
				beat = (cycle / 3) & 3
				pose = Cut.BEAT[beat]
				bob = float(Cut.RISE[beat]) * size
			tilt.z = -0.30
	var down := 0.0
	if foe:
		var n := floori(_t * 12.0)
		match state:
			TELEGRAPH:
				# Two hard beats, then it rears with its wings thrown up and hangs there
				# shaking, swelling as the tell runs out. FLARE is kept for the strike.
				var u := clampf(_t / maxf(0.05, _telegraph_dur), 0.0, 1.0)
				pose = [Cut.LEVEL, Cut.DOWN, Cut.LEVEL, Cut.DOWN, Cut.LEVEL][n] if n < 5 else Cut.UP
				tilt.x = -0.12 if n < 5 else -0.30 - 0.14 * u
				if n >= 5 and not still:
					tilt.z = 0.06 if n % 2 == 0 else -0.06
				size *= 1.0 + 0.18 * smoothstep(0.3, 1.0, u)
			PULLUP:
				# Past its mark, low over the street, then up again on slow, heavy beats.
				if n < 3:
					pose = [Cut.GLIDE, Cut.DOWN, Cut.DOWN][n]
					tilt.x = [0.22, 0.1, -0.1][n]
				else:
					beat = ((n - 3) / 2) & 3
					pose = Cut.BEAT[beat]
		if shock > 0.0:
			# Bitten, it throws its wings up and rolls off the bite.
			if shock > 0.5:
				pose = Cut.UP
			tilt.z += 0.45 * shock
			tilt.x -= 0.15 * shock
		if falling >= 0.0:
			# Struck from the air: it rears, throws its wings up, turns over, and comes
			# down on the street spread out, one wing over.
			var k := floori(falling * 15.0)
			pose = FALL_POSE[k] if k < FALL_POSE.size() else Cut.GLIDE
			tilt = FALL_TILT[k] if k < FALL_TILT.size() else Vector3(0.08, 0.0, 0.3)
			down = clampf((k - 3) / 4.0, 0.0, 1.0)
	if Engine.has_meta("crow_gallery"):
		var n := floori(clock * 2.0)
		pose = n % Cut.COUNT
		size = maxf(wheel_size, 1.0)
		yaw = [0.4, 1.9, -2.3][(n / Cut.COUNT) % 3]
		var gallery_at := lead.position + Vector3(4.0, 5.0, -1.0)
		if _shade_mat != null:
			_shade_mat.set_shader_parameter("spacing", 6.0)
			_shade_mat.set_shader_parameter("ink_width", 1.7)
		arms.figures.place(GCROW_KEYS[pose], Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size), gallery_at))
		var gallery_flat := Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(size, 0.02, size))
		arms.figures.place(GCROW_SHADOW_KEYS[pose], Transform3D(gallery_flat, Vector3(gallery_at.x, Murder.GROUND_Y, gallery_at.z)))
		return
	var ground := Vector3(pos.x, Murder.GROUND_Y, pos.z)
	var parallax := Murder.height_parallax(alt)
	var lift := Murder.height_lift(alt, STREET_LIFT) * (1.0 - 0.85 * down)
	var draw_at := ground + Vector3(0.0, 0.0, -parallax - bob * 0.4 * alt) + back * lift
	if size > 0.0:
		var turn := Basis(Vector3.UP, yaw) * Basis.from_euler(tilt)
		arms.figures.place((GCROW_FOE_KEYS if foe else GCROW_KEYS)[pose], Transform3D(turn.scaled(Vector3.ONE * size), draw_at))
		_draw_shadow(pose, ground, ground_size, drawing)
		if state != DIVE and not foe:
			_draw_court(st, size, grow, clock, drawing, draw_at, back, still)
	elif state != DIVE:
		_draw_flock(grow, clock, drawing, back, still)
	# Turned on the Colony, its Murder is not with it.
	if state == DIVE and not foe:
		_draw_wedge(st, size, grow, drawing, back)
	_draw_veil(st, beat, clock, still)


## Its shadow on the street, hatched: small and faint while high, growing dark
## and sharp as it stoops into the street. In a dive the last drawings stay a
## moment along the corridor, each smaller: the slash of its wings.
func _draw_shadow(pose: int, at: Vector3, ground_size: float, drawing: int) -> void:
	if _shade_mat != null:
		if state == TELEGRAPH:
			_shade_mat.set_shader_parameter("spacing", 6.0)
			_shade_mat.set_shader_parameter("ink_width", 1.7)
		else:
			_shade_mat.set_shader_parameter("spacing", lerpf(4.0, 9.8, clampf(alt, 0.0, 1.0)))
			_shade_mat.set_shader_parameter("ink_width", lerpf(2.2, 1.1, clampf(alt, 0.0, 1.0)))
	var s := ground_size * Murder.shadow_scale(alt)
	var flat := Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(s, 0.02, s))
	arms.figures.place(GCROW_SHADOW_KEYS[pose], Transform3D(flat, Vector3(at.x, Murder.GROUND_Y, at.z)))
	if state == TELEGRAPH:
		# The warning: its stoop thrown ahead down the corridor, growing in as it
		# rears, three prints that say which way it comes.
		var u := clampf(_t / maxf(0.05, _telegraph_dur), 0.0, 1.0)
		var dive_yaw := atan2(_dive_dir.x, _dive_dir.z)
		for k in 3:
			if u < 0.2 + 0.25 * k:
				break
			var p := _dive_origin + _dive_dir * (_dive_len * (0.28 + 0.27 * k))
			var grown := ground_size * (0.95 - 0.12 * k)
			arms.figures.place(GCROW_SHADOW_KEYS[Cut.FOLD], Transform3D(Basis(Vector3.UP, dive_yaw) * Basis.from_scale(Vector3(grown, 0.02, grown * 1.4)), Vector3(p.x, Murder.GROUND_Y, p.z)))
	if state != DIVE:
		_trail.clear()
		return
	if drawing != _last_drawing:
		_last_drawing = drawing
		_trail.push_front([at, yaw, pose, s])
		if _trail.size() > 5:
			_trail.pop_back()
	for k in range(1, _trail.size()):
		var was: Array = _trail[k]
		var shrink := 1.0 - 0.16 * k
		var p: Vector3 = was[0]
		var trail_s: float = float(was[3]) * shrink
		var smear := Basis(Vector3.UP, float(was[1])) * Basis.from_scale(Vector3(trail_s, 0.02, trail_s * 1.3))
		arms.figures.place(GCROW_SHADOW_KEYS[int(was[2])], Transform3D(smear, Vector3(p.x, Murder.GROUND_Y, p.z)))


## Three middling crows of the Murder at its wings and tail, and from stage 3 a
## few small ones that leave its pinions and come back: a crow of crows.
const COURT := [[-0.64, 0.9, -0.34, 0.42], [0.72, 0.5, -0.58, 0.34], [0.12, 1.5, -0.95, 0.28]]
const COURT_MIN := [1.35, 1.2, 1.1]

func _draw_court(st: int, size: float, grow: float, clock: float, drawing: int, at: Vector3, back: Vector3, still: bool) -> void:
	var murder: RefCounted = arms.murder
	var turn := Basis(Vector3.UP, yaw)
	var half := SPAN * size * 0.5
	var alt_factor: float = lerpf(1.0 / Murder.HIGH_SCALE, 1.0, clampf(alt, 0.0, 1.0))
	for k in COURT.size():
		var c: Array = COURT[k]
		var sway := 0.0 if still else sin(clock * (1.1 + 0.3 * k) + k * 2.0) * 0.5
		var flat_off := turn * Vector3(float(c[0]) * half + sway, 0.0, float(c[2]) * half)
		var bird := maxf(size * float(c[3]) * SPAN / 2.5, grow * float(COURT_MIN[k]) * alt_factor)
		var pose: int = Birds.GLIDE if (drawing + k * 5) % 14 < 6 else Murder.FLAP[(drawing + k) & 3]
		murder.draw_crow(pose, at + flat_off + back * (float(c[1]) * size * 0.35), yaw + sway * 0.2, bird, Vector3(0.0, 0.0, -0.26))
	if st < 3 or still:
		return
	for k in 2 + st - 3:
		var s := 1.0 if k % 2 == 0 else -1.0
		var phase := fmod(clock * 0.42 + k * 0.29, 1.0)
		var tip := Vector3(s * half * 0.96, 0.0, -0.25 * size)
		var flat_off := turn * (tip + Vector3(s * phase * 5.5 * grow, 0.0, -phase * 4.0 * grow))
		var pose: int = Murder.FLAP[(drawing + k * 3) & 3]
		murder.draw_crow(pose, at + flat_off + back * (0.2 * size + 0.5 * sin(phase * PI) * grow), yaw + s * 0.7 * phase, grow * (0.72 + 0.08 * k) * alt_factor, Vector3(0.0, 0.0, -s * 0.3))


## Stage 0: the Murder gathered over the Lead Rat, one leader and its flock.
const FLOCK := [1.55, 1.15, 1.05, 0.95, 0.82, 0.78, 0.74, 0.72, 0.70, 0.66]

func _draw_flock(grow: float, clock: float, drawing: int, back: Vector3, still: bool) -> void:
	var murder: RefCounted = arms.murder
	var parallax := Murder.height_parallax(alt)
	var lift := Murder.height_lift(alt, STREET_LIFT)
	var alt_factor: float = lerpf(1.0 / Murder.HIGH_SCALE, 1.0, clampf(alt, 0.0, 1.0))
	for i in FLOCK.size():
		var ring_a := angle + float(i) * 2.39996
		var ring_r := 0.0 if i == 0 else (1.4 + 2.4 * fposmod(float(i) * 0.618, 1.0)) * grow
		var bob := 0.0 if still else sin(clock * 2.4 + i) * 0.5
		var ground_i := Vector3(pos.x + cos(ring_a) * ring_r, Murder.GROUND_Y, pos.z + sin(ring_a) * ring_r)
		var draw_i := ground_i + Vector3(0.0, 0.0, -parallax - bob * 0.25 * alt) + back * lift
		var bird_size := float(FLOCK[i]) * grow * alt_factor
		var bird_yaw := yaw + 0.25 * sin(float(i))
		var pose: int = Murder.FLAP[(drawing + i) & 3] if (drawing + i * 3) % 11 < 7 else Birds.GLIDE
		murder.draw_crow(pose, draw_i, bird_yaw, bird_size, Vector3(0.0, 0.0, -0.32))
		murder.draw_crow_shadow(ground_i, bird_yaw, float(FLOCK[i]) * grow / Murder.HIGH_SCALE, alt)


## In a dive the Murder streams behind it in a wedge, the larger nearest.
const WEDGE := [1.25, 1.2, 0.9, 0.85, 0.72, 0.68]

func _draw_wedge(st: int, size: float, grow: float, drawing: int, back: Vector3) -> void:
	var murder: RefCounted = arms.murder
	var side := Vector3(-_dive_dir.z, 0.0, _dive_dir.x)
	var dive_yaw := atan2(_dive_dir.x, _dive_dir.z)
	var gap := (1.7 + 0.25 * st) * grow + size * 1.2
	var parallax := Murder.height_parallax(alt)
	var lift := Murder.height_lift(alt, STREET_LIFT)
	var alt_factor: float = lerpf(1.0 / Murder.HIGH_SCALE, 1.0, clampf(alt, 0.0, 1.0))
	if size <= 0.0:
		var lead_ground := Vector3(pos.x, Murder.GROUND_Y, pos.z)
		var lead_draw := lead_ground + Vector3(0.0, 0.0, -parallax) + back * lift
		murder.draw_crow(Birds.FLARE if _t > _dive_dur * 0.75 else Birds.GLIDE, lead_draw, dive_yaw, 1.6 * grow * alt_factor, Vector3(0.3, 0.0, 0.0))
		murder.draw_crow_shadow(lead_ground, dive_yaw, 1.6 * grow / Murder.HIGH_SCALE, alt)
	for i in WEDGE.size():
		var row := (i >> 1) + 1
		var lr := 1.0 if i % 2 == 0 else -1.0
		var ground_i := Vector3(pos.x, Murder.GROUND_Y, pos.z) - _dive_dir * (float(row) * gap) + side * (lr * float(row) * gap * 0.55)
		var draw_i := ground_i + Vector3(0.0, 0.0, -parallax) + back * (lift + 0.4 * float(row))
		var pose: int = Birds.GLIDE if (drawing + i) % 4 < 3 else Birds.DOWN
		murder.draw_crow(pose, draw_i, dive_yaw, float(WEDGE[i]) * grow * alt_factor, Vector3(0.26, 0.0, lr * 0.22))
		murder.draw_crow_shadow(ground_i, dive_yaw, float(WEDGE[i]) * grow / Murder.HIGH_SCALE, alt)


## The sky closing over the page from stage 3 on.
func _draw_veil(st: int, beat: int, clock: float, still: bool) -> void:
	if _veil == null:
		return
	var strength: float = STAGE_VEIL[st]
	_veil.visible = strength > 0.0
	if not _veil.visible:
		return
	_veil.global_position = lead.global_position
	var step := 0.0 if still else floorf(clock * 12.0) / 12.0
	_veil_mat.set_shader_parameter("strength", strength)
	_veil_mat.set_shader_parameter("per_wing", float(mini(5, STAGE_PINIONS[st] + (1 if state == DIVE else 0))))
	_veil_mat.set_shader_parameter("spin", step * 0.07)
	_veil_mat.set_shader_parameter("beat", 0.0 if still else float(beat))
