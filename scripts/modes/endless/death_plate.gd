extends RefCounted
## The Lead Rat's death, printed by plates.gd between the blow and the Results
## (decision 13 of docs/plan/feel-and-telling.md). Drawn at twelve a second from the
## blow (the Maw King's collapse plays first, in the open, and the blow comes after it):
##   0     the page struck black, the rat in bone, the rays cut out of it; the world
##         held (a hitstop, and the Round's own pause)
##   1     the same once inverted, bone with the rat in ink
##   2-7   the crown knocked off the head, turning over once as it comes at us
##         (death_crown.gd); the street drains to a print in black and bone (2-5)
##   8     it lands: a jolt, chips, a floor of bone slivers, and the landing knocks
##         the stone out of its setting with a star of bone
##   8-13  the stone's arc, turning once; it lands by the crown, hops and lies; the
##         crown bounces, falls again and rocks still
##   14-   the scurry: lean rats pour in from the left (death_cuts.gd), black, their
##         cuts in bone, a band of them as long as the page is wide and more; the
##         one at the front takes the stone in its teeth as it passes and runs it off
##   24    the street is covered: the Results open under the black (covered())
##   26-35 the tail of the scurry runs off the right and the Results are behind it
## and the death is over at END. Reduced motion: no blow and no shake; the crown
## drops off the head to the floor, lies a moment, and the Results cut in. No scurry.
## Nothing else moves meanwhile: plates.gd holds every key and button while it runs.

const Crown := preload("res://scripts/modes/endless/death_crown.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## The scurry's drawings; loaded here, on the main thread, before the worker prints them.
const DeathCuts := preload("res://scripts/ui/menus/death_cuts.gd")
const FPS := 12.0
## Drawings from the blow to the end.
const COUNT := 36
const END := COUNT / FPS
## The street is covered from this drawing on: the Results open beneath.
const COVER := 24
## Reduced motion: the crown falls in CALM_FALL drawings and the Results cut in at CALM_END.
const CALM_FALL := 5
const CALM_END := 1.1
## The drawings in the air are cut at this much of the size they are shown at.
const AIR_CUT := 0.75
## The first drawing of the drain; one step a drawing: [palette_mix, pal_keys, pal_dark, pal_light].
const DRAIN_FROM := 2
const DRAIN := [[1.0, 0.0, 0.24, 0.70], [1.0, 0.0, 0.32, 0.60], [1.0, 0.0, 0.38, 0.51], [1.0, 0.0, 0.43, 0.46]]
const LANDING := Crown.LAUNCH + Crown.AIR
## Where the crown lies: the floor of the page's height, the middle less a little.
const FLOOR := 0.78
const LAND_X := -0.06
## The street's jolt at the landing, page units of 720, a drawing apart.
const JOLT := [8.0, -3.5, 1.5]
## [angle, speed] of the chips a fall throws.
const CHIPS := [[-2.78, 1.0], [-2.42, 0.82], [-0.64, 0.9], [-0.30, 1.12], [-2.98, 0.7]]
## The stone: out at the landing, STONE_AIR drawings in the air, then a hop.
const STONE_AIR := 5
const STONE_LAND := LANDING + STONE_AIR
## Where it comes to lie, right of the crown, and how high its arc goes; of the page's height.
const STONE_DX := 0.30
const STONE_PEAK := 0.26
## Its lift and drift (of the height) the drawings from its landing: a hop, then still.
const HOP := [0.0, 0.028, 0.017, 0.0]
const HOP_DX := [0.0, 0.010, 0.017, 0.020]
## The scurry: the drawing its front comes on, where its front is then (of the page's
## width), how far it runs a drawing, how long the band is (of the width).
const SCURRY := 14
const FRONT0 := -0.10
const SPEED := 0.12
const BAND := 1.30
## The runners' box height (death_cuts.gd) and where their feet are below its middle.
const RUN_H := 148.0
const FEET := 48.0
## The runners are printed this tall (of the page); none is drawn much larger.
const RUN_PRINT := 0.34
## The carrier: its height (of the page), and where the stone sits in its four
## drawings (death.py), runner units from its middle.
const CARRIER := 0.38
const CARRY_STONE := [Vector2(100.0, -21.7), Vector2(94.7, -2.8), Vector2(89.8, -34.5), Vector2(95.7, -22.1)]
## The carrier's drawing as it takes the stone: the one with its head lowest.
const SNATCH_POSE := 1
## The stone's lowest point below its middle, runner units.
const STONE_FOOT := 10.0
## How many runners there are and where they run: a few out ahead, along the front,
## in the body, at the tail.
const SCOUTS := 3
const FRONT_RATS := 13
const BODY_RATS := 40
const TAIL_RATS := 12
const EYES := 44
## What the street drains to; what the death has come to, in order, for the checks.
const STAGES := ["blow", "crown_landed", "stone_out", "scurry", "stone_taken", "covered", "clear"]

var plate: Control
var t := -1.0
var collapse := 0.0
var at := Vector2.ZERO          # the Lead Rat on the page
var head := Vector2.ZERO        # where its crown sat
## The stages reached in this death, in the order they came (STAGES).
var seen: Array[String] = []
var _poses: Array[Dictionary] = Crown.poses(COUNT)
var _tex := {}                  # key -> Texture2D: crown<i>, floor<i>, and death_cuts.gd / menu_cuts.gd pieces
var _info := {}                 # crown<i> / floor<i> -> {origin, size, bottom, stone}
var _task := -1
var _cut_images := {}
var _keys: Array = []
var _made := {}
var _drawn := -1
var _cam: Camera3D
var _cam_was := Vector2.ZERO
var _rats: Array = []           # [behind (of the width), feet (of the height), tall (of the height), kin, phase, tilt]
var _eyes: Array = []           # [behind, y (of the height), size, phase]
var _snatch := -1               # the drawing the carrier takes the stone at
var _carry_phase := 0
## What cutting the drawings cost, for the film: ms on the worker, bytes of texture.
var cut_ms := 0.0
var cut_bytes := 0
## The page height the drawings are wanted for, and the one they were cut for.
var _want := 0.0
var _have := 0.0


func _init() -> void:
	_lay()


## Cuts every drawing for a page `high` pixels tall, on a worker; again when the
## window has changed size by more than a little, but never once the death has begun.
func cut(high: float) -> void:
	_want = high
	if _task >= 0 or not _cut_images.is_empty() or t >= 0.0 or absf(high - _have) < 0.08 * high:
		return
	_have = high
	_task = WorkerThreadPool.add_task(_cut_all.bind(high))


func _cut_all(high: float) -> void:
	var started := Time.get_ticks_usec()
	var out := {}
	for view: Dictionary in Crown.cuts(_poses):
		var shown: float = float(view.wide) * high / Crown.FACE
		# In the air each is up a twelfth of a second: cut smaller and drawn up to size.
		var flying := float(view.fly) >= 0.0 and float(view.fly) <= 1.5
		var px := shown * (AIR_CUT if flying else 1.0)
		var drawing := Crown.cut(view, px, shown)
		out["crown%d" % int(view.cut)] = [Crown.image(drawing, px), {"origin": drawing.origin, "size": drawing.size, "bottom": drawing.bottom, "stone": drawing.stone}]
	var px_floor := Crown.LANDED * high / Crown.FACE
	for boil in 2:
		var drawing := Crown.floor_cut(boil, px_floor)
		out["floor%d" % boil] = [Crown.image(drawing, px_floor), {"origin": drawing.origin, "size": drawing.size}]
	var run_px := RUN_PRINT * high / RUN_H
	var carry_px := CARRIER * high / RUN_H
	for kin in 2:
		for k in 4:
			out["death_run%d_%d" % [kin, k]] = [MenuArt.image("death_run%d_%d" % [kin, k], run_px), {}]
	for k in 4:
		out["death_carry%d" % k] = [MenuArt.image("death_carry%d" % k, carry_px), {}]
	for piece: String in ["death_stone", "death_stone_lit"]:
		out[piece] = [MenuArt.image(piece, carry_px * 1.3), {}]
	for piece: String in ["eyes_open", "eyes_half"]:
		out[piece] = [MenuArt.image(piece, 0.13 * high / 130.0), {}]
	cut_ms = (Time.get_ticks_usec() - started) / 1000.0
	cut_bytes = 0
	for pair: Array in out.values():
		if pair[0] != null:
			cut_bytes += (pair[0] as Image).get_data_size()
	_cut_images = out


## Takes up the drawings once they are cut, a few a frame so the upload never
## catches on the street.
func poll(budget := 3) -> void:
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_made = {}
		_keys = _cut_images.keys()
	if _cut_images.is_empty():
		return
	while budget > 0 and _made.size() < _keys.size():
		var key: String = _keys[_made.size()]
		var img: Image = (_cut_images[key] as Array)[0]
		_made[key] = ImageTexture.create_from_image(img) if img != null else null
		budget -= 1
	if _made.size() < _keys.size():
		return
	_tex = _made
	_info = {}
	for key: String in _cut_images:
		_info[key] = (_cut_images[key] as Array)[1]
	_cut_images = {}
	_made = {}
	if absf(_want - _have) >= 0.08 * _want:
		cut(_want)


func rest() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_restore()


## The blow has landed; the drawings start once `collapse_for` (the Maw King
## falling over) has passed, and plates.gd finds the rat and its crown then.
func begin(collapse_for: float) -> void:
	# Whatever is still being cut is waited for now: the street has stopped anyway.
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_made = {}
		_keys = _cut_images.keys()
	poll(1000)
	t = 0.0
	collapse = collapse_for
	_drawn = -1
	seen.clear()
	_cam = plate.get_viewport().get_camera_3d()
	if _cam != null:
		_cam_was = Vector2(_cam.h_offset, _cam.v_offset)


func running() -> bool:
	return t >= 0.0


func live() -> bool:
	return t >= 0.0 and collapse <= 0.0


## True once the street is covered (or, reduced, the crown has lain its moment):
## the Results may open beneath.
func is_covered() -> bool:
	return t < 0.0 or (collapse <= 0.0 and t >= cover_time())


## True when the Results come in behind the scurry (it runs on after covered()).
func wipes() -> bool:
	return not UiKit.reduce_motion()


func end_time() -> float:
	return CALM_END if UiKit.reduce_motion() else END


func cover_time() -> float:
	return CALM_END if UiKit.reduce_motion() else COVER / FPS


func advance(real: float) -> void:
	if t < 0.0:
		return
	if collapse > 0.0:
		collapse -= real
		if collapse > 0.0:
			return
		# He is down: the blow lands on this frame.
		real = 0.0
	var n := int(t * FPS)
	if _drawn < 0:
		plate.call("locate_death")
		_lay_snatch()
	if n != _drawn:
		_feel(n)
		_drawn = n
	t += real
	if t >= cover_time():
		_reach("covered")
	if t >= end_time():
		_reach("clear")
		t = -1.0
		_restore()


## Marks a stage reached (once, in order).
func _reach(stage: String) -> void:
	if not seen.has(stage):
		seen.append(stage)


## What happens to the world at each drawing: the hitstop, the drain, the jolt;
## and the stages it reaches.
func _feel(n: int) -> void:
	var calm := UiKit.reduce_motion()
	_reach("blow")
	if n >= (CALM_FALL if calm else LANDING):
		_reach("crown_landed")
	if calm:
		_drain(n)
		return
	if n >= LANDING:
		_reach("stone_out")
	if n >= SCURRY:
		_reach("scurry")
	if n >= _snatch:
		_reach("stone_taken")
	if n == 0:
		GameFeel.hitstop(plate.get_tree(), 0.30, 0.05, 3, GameFeel.Stop.WOUND)
	_drain(n)
	if _cam != null:
		var since := n - LANDING
		var jolt := float(JOLT[since]) if since >= 0 and since < JOLT.size() else 0.0
		var metre: float = _cam.size / maxf(1.0, plate.size.y)
		_cam.h_offset = _cam_was.x
		_cam.v_offset = _cam_was.y + jolt * plate.size.y / 720.0 * metre * UiKit.shake_scale()


## The street drains: its colour, then its greys, to a print in black and bone.
func _drain(n: int) -> void:
	# A step a drawing, the last kept: a drawing skipped by a slow frame skips none.
	var step := mini(n - (1 if UiKit.reduce_motion() else DRAIN_FROM), DRAIN.size() - 1)
	if step < 0:
		return
	var page: ShaderMaterial = plate.round_node.get("_ink_page") if plate.round_node != null else null
	if page != null:
		var d: Array = DRAIN[step]
		page.set_shader_parameter("palette_mix", d[0])
		page.set_shader_parameter("pal_keys", d[1])
		page.set_shader_parameter("pal_dark", d[2])
		page.set_shader_parameter("pal_light", d[3])


func _restore() -> void:
	if _cam != null and is_instance_valid(_cam):
		_cam.h_offset = _cam_was.x
		_cam.v_offset = _cam_was.y


# ------------------------------------------------------------------ the scurry's lay
## Where the scurry's rats and eyes run, once: the same every death.
func _lay() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1313
	_rats.clear()
	for i in SCOUTS:
		var feet := lerpf(0.25, 0.95, (float(i) + rng.randf_range(-0.3, 0.3)) / float(SCOUTS - 1))
		_rats.append([rng.randf_range(-0.17, -0.10), feet, rng.randf_range(0.11, 0.17), i % 2, rng.randi() % 4, rng.randf_range(-0.06, 0.05)])
	for i in FRONT_RATS:
		var feet := lerpf(0.10, 1.08, (float(i) + rng.randf_range(-0.35, 0.35)) / float(FRONT_RATS - 1))
		_rats.append([rng.randf_range(-0.09, 0.07), feet, lerpf(0.15, 0.30, feet) * rng.randf_range(0.85, 1.12), i % 2, rng.randi() % 4, rng.randf_range(-0.06, 0.05)])
	for i in BODY_RATS:
		# Spread evenly along the band, so it has no holes, at any height.
		var behind := lerpf(0.10, BAND - 0.12, (float(i) + rng.randf()) / float(BODY_RATS))
		var feet := rng.randf_range(0.04, 1.12)
		_rats.append([behind, feet, lerpf(0.11, 0.26, feet) * rng.randf_range(0.85, 1.15), rng.randi() % 2, rng.randi() % 4, rng.randf_range(-0.08, 0.06)])
	for i in TAIL_RATS:
		var feet := lerpf(0.12, 1.08, (float(i) + rng.randf_range(-0.4, 0.4)) / float(TAIL_RATS - 1))
		_rats.append([BAND + rng.randf_range(-0.12, 0.0), feet, lerpf(0.12, 0.24, feet) * rng.randf_range(0.85, 1.12), (i + 1) % 2, rng.randi() % 4, rng.randf_range(-0.06, 0.05)])
	# The near (larger) ones are cut over the far.
	_rats.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) < float(b[2]))
	_eyes.clear()
	for i in EYES:
		_eyes.append([rng.randf_range(0.10, BAND - 0.10), rng.randf_range(0.04, 0.96), rng.randf_range(0.55, 1.0), rng.randi() % 9])


## The drawing the carrier takes the stone at: the first its teeth reach the stone
## running at the front, once the stone has lain a moment.
func _lay_snatch() -> void:
	var w := plate.size.x
	var u := CARRIER * plate.size.y / RUN_H
	var stone := _stone_rest()
	_snatch = STONE_LAND + HOP.size() + 1
	while _front(_snatch) * w + 95.0 * u < stone.x - SPEED * w * 0.5 and _snatch < COVER - 2:
		_snatch += 1
	_carry_phase = posmod(SNATCH_POSE - _snatch, 4)


## The scurry's front at drawing `n`, of the page's width.
func _front(n: float) -> float:
	return FRONT0 + SPEED * (n - SCURRY)


# ------------------------------------------------------------------ drawing
## The street's part: the blow, the crown, its floor and chips, the stone lying.
func draw(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var n := mini(int(t * FPS), COUNT - 1)
	if calm:
		_calm_crown(n)
		return
	var page := Rect2(-20, -20, plate.size.x + 40, plate.size.y + 40)
	if n < Crown.LAUNCH:
		_blow(n, k, page)
		_crown(n)
		return
	if n >= LANDING:
		_floor(n)
		_chips(n, k)
	_crown(n)
	_stone(n, k)


## The scurry, over everything the HUD has (plates.gd's Scurry, over the Results).
func draw_scurry(canvas: Control, k: float) -> void:
	if UiKit.reduce_motion() or not live():
		return
	var n := mini(int(t * FPS), COUNT - 1)
	if n < SCURRY:
		return
	var w := canvas.size.x
	var h := canvas.size.y
	var front := _front(n) * w
	var tail := front - BAND * w
	_band(canvas, front, tail, n, k)
	if not _tex.has("death_run0_0"):
		return
	# Eyes in the dark of it.
	for e: Array in _eyes:
		var x := front - float(e[0]) * w
		if x < -40.0 or x > w + 40.0 or x < tail + 0.05 * w or x > front - 0.05 * w:
			continue
		var ph := (int(e[3]) + n) % 9
		if ph == 0:
			continue
		var key := "eyes_half" if ph == 1 or ph == 8 else "eyes_open"
		var size := 0.13 * h * float(e[2])
		canvas.draw_texture_rect(_tex[key], Rect2(Vector2(x, float(e[1]) * h) - Vector2(0.5, 0.5) * size, Vector2(size, size)), false)
	# The rats: those at an edge cut in full, those deep in the black dark.
	for r: Array in _rats:
		var behind: float = r[0]
		var x := front - behind * w
		var tall: float = r[2]
		var u := tall * h / RUN_H
		if x < -170.0 * u or x > w + 180.0 * u:
			continue
		var deep := minf(maxf(behind, 0.0), maxf(BAND - behind, 0.0))
		var v := lerpf(1.0, 0.30, clampf((deep - 0.03) / 0.10, 0.0, 1.0))
		var pose := (int(r[4]) + n) % 4
		_runner(canvas, "death_run%d_%d" % [int(r[3]), pose], Vector2(x, float(r[1]) * h - FEET * u), u, float(r[5]), v)
	# The carrier, at the front, nearest of all: the stone in its teeth from the snatch.
	var cu := CARRIER * h / RUN_H
	var cp := _carrier(n)
	if cp.x > -170.0 * cu and cp.x < w + 180.0 * cu:
		var pose := (n + _carry_phase) % 4
		_runner(canvas, ("death_carry%d" if n >= _snatch else "death_run0_%d") % pose, cp, cu, 0.0, 1.0)


## The carrier's middle at drawing `n`: at the snatch its teeth are on the stone.
func _carrier(n: int) -> Vector2:
	var u := CARRIER * plate.size.y / RUN_H
	var at_snatch: Vector2 = CARRY_STONE[SNATCH_POSE]
	var stone := _stone_rest()
	return Vector2(stone.x - at_snatch.x * u + (n - _snatch) * SPEED * plate.size.x, stone.y - at_snatch.y * u)


func _runner(canvas: Control, key: String, middle: Vector2, u: float, tilt: float, v: float) -> void:
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	var box := MenuArt.box(key)
	canvas.draw_set_transform(middle, tilt)
	canvas.draw_texture_rect(tex, Rect2(box.position * u, box.size * u), false, Color(v, v, v, 1.0))
	canvas.draw_set_transform(Vector2.ZERO)


## The black of the scurry between its ragged front and its ragged tail. Never
## thinner than the page is wide, so it is drawn whole, off the page where it runs.
func _band(canvas: Control, front: float, tail: float, n: int, k: float) -> void:
	var h := canvas.size.y
	var w := canvas.size.x
	var steps := 28
	var lead := PackedVector2Array()
	var back := PackedVector2Array()
	for i in steps + 1:
		var y := -12.0 + (h + 24.0) * float(i) / float(steps)
		var wob := (30.0 * sin(i * 1.37 + n * 2.3) + 19.0 * sin(i * 3.91 + n * 0.7) + 10.0 * sin(i * 7.33)) * k
		lead.append(Vector2(front - 0.03 * w + wob, y))
		var wob2 := (26.0 * sin(i * 1.71 + n * 1.9) + 17.0 * sin(i * 4.37 + n * 1.1) + 9.0 * sin(i * 6.1)) * k
		back.append(Vector2(tail + 0.035 * w + wob2, y))
	back.reverse()
	lead.append_array(back)
	canvas.draw_colored_polygon(lead, Woodcut.INK_COLOR)


## The blow: the page struck black with the rat cut out in bone, then once inverted.
func _blow(n: int, k: float, page: Rect2) -> void:
	plate.draw_rect(page, Woodcut.INK_COLOR if n == 0 else Woodcut.BONE_COLOR)
	var count := 27
	for i in count:
		var a := n * 0.3 + TAU * i / count
		var dir := Vector2(cos(a), sin(a))
		var far := 280.0 * k
		var side := dir.orthogonal() * far * 0.055 * (0.7 + 0.6 * _rand(i, 3.0))
		var tip := far * (0.82 + 0.3 * _rand(i, 7.0))
		var ink := (Woodcut.RED_COLOR if i % 2 == 0 else Woodcut.BONE_COLOR) if n == 0 else (Woodcut.INK_COLOR if i % 2 == 0 else Woodcut.RED_COLOR)
		plate.draw_colored_polygon(PackedVector2Array([at + dir * 70.0 * k - side * 0.4, at + dir * tip, at + dir * 70.0 * k + side]), ink)
	plate.call("_stamp", "rat_top", at, 190.0 * k, 0.5 if n == 0 else 2.2)


## The floor where the crown lies, its slivers boiling between two cuts.
func _floor(n: int) -> void:
	var tex: Texture2D = _tex.get("floor%d" % ((n / 4) % 2))
	if tex == null:
		return
	var high := plate.size.y
	var unit := Crown.LANDED * high / Crown.FACE
	var info: Dictionary = _info["floor0"]
	var spot := Vector2(_land_x(), high * FLOOR) + _jolt(n)
	plate.draw_texture_rect(tex, Rect2(spot - (info.origin as Vector2) * unit, (info.size as Vector2) * unit), false)


## Where the crown comes to lie, across the page.
func _land_x() -> float:
	var rest: Dictionary = _poses[COUNT - 1]
	return plate.size.x * 0.5 + (LAND_X + float(rest.dx)) * plate.size.y


## The crown's falls throw chips of bone up off the floor, and the stone's landing a few.
func _chips(n: int, k: float) -> void:
	var high := plate.size.y
	for burst: Array in [[LANDING, 1.0, -1.0], [LANDING + 4, 0.55, -1.0], [STONE_LAND, 0.4, 1.0]]:
		var s: int = n - int(burst[0])
		if s < 0 or s > 2:
			continue
		var contact := Vector2(_land_x(), high * FLOOR)
		var half := 0.0
		if float(burst[2]) > 0.0:
			contact = _stone_rest() + Vector2(0.0, STONE_FOOT * CARRIER * high / RUN_H)
		else:
			# From under its rim, not from under the middle where it would hide them.
			half = float((_poses[int(burst[0])] as Dictionary).wide) * high * 0.42
		for i in CHIPS.size():
			var c: Array = CHIPS[i]
			var dir := Vector2.from_angle(float(c[0]))
			var go := (half + s * 80.0 * k) * float(c[1]) * float(burst[1]) + (24.0 * k if half == 0.0 else 0.0)
			var p := contact + dir * go + Vector2(0.0, 26.0 * k * (s + 0.7) * (s + 0.7) * 0.5)
			var long := (28.0 - 7.0 * s) * k * (0.7 + 0.6 * _rand(i, 4.0)) * float(burst[1])
			var side := dir.orthogonal() * long * 0.28
			plate.draw_colored_polygon(PackedVector2Array([p - dir * long * 0.5 + side, p + dir * long * 0.5, p - dir * long * 0.5 - side * 0.6]), Woodcut.BONE_COLOR)


## The page jolts at the landing.
func _jolt(n: int) -> Vector2:
	if UiKit.reduce_motion():
		return Vector2.ZERO
	var high := plate.size.y
	if n == LANDING:
		return Vector2(0.0, 0.010 * high)
	if n == LANDING + 1:
		return Vector2(0.0, -0.004 * high)
	if n == LANDING + 4:
		return Vector2(0.0, 0.004 * high)
	return Vector2.ZERO


func _crown(n: int) -> void:
	var pose: Dictionary = _poses[mini(n, COUNT - 1)]
	var key := "crown%d" % int(pose.cut)
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	var info: Dictionary = _info[key]
	var unit: float = float(pose.wide) * plate.size.y / Crown.FACE
	var centre := _centre(n, pose, info, unit)
	plate.draw_texture_rect(tex, Rect2(centre - (info.origin as Vector2) * unit, (info.size as Vector2) * unit), false)


## Where the crown's middle is: on the head, along the throw, on the floor.
func _centre(n: int, pose: Dictionary, info: Dictionary, unit: float) -> Vector2:
	var wide := plate.size.x
	var high := plate.size.y
	var fly: float = pose.fly
	var street := Crown.STREET * high / Crown.FACE
	var start := head - Vector2(0.0, (Crown.MID - 0.05) * street)
	if fly < 0.0:
		return start - Vector2(0.0, 3.0 * high / 720.0 if n == 1 else 0.0)
	if fly <= 1.5:
		var landing: Dictionary = _poses[LANDING]
		var landed: Dictionary = _info.get("crown%d" % int(landing.cut), info)
		var landed_unit: float = float(landing.wide) * high / Crown.FACE
		var end := Vector2(wide * 0.5 + (LAND_X + float(landing.dx)) * high, high * FLOOR - float(landed.bottom) * landed_unit)
		var ctrl := Vector2((start.x + end.x) * 0.5 - 0.10 * high, maxf(minf(start.y, end.y) - 0.30 * high, 0.10 * high))
		var u := fly
		return start * (1.0 - u) * (1.0 - u) + ctrl * 2.0 * u * (1.0 - u) + end * u * u
	var bottom: float = info.bottom
	return Vector2(wide * 0.5 + (LAND_X + float(pose.dx)) * high, high * FLOOR - bottom * unit - float(pose.lift) * high) + _jolt(n)


## Where the stone comes to lie.
func _stone_rest() -> Vector2:
	var high := plate.size.y
	return Vector2(_land_x() + STONE_DX * high, high * FLOOR - STONE_FOOT * CARRIER * high / RUN_H)


## Where the stone sat in the crown as it landed.
func _stone_start() -> Vector2:
	var pose: Dictionary = _poses[LANDING]
	var key := "crown%d" % int(pose.cut)
	var info: Dictionary = _info.get(key, {})
	var unit: float = float(pose.wide) * plate.size.y / Crown.FACE
	var centre := _centre(LANDING, pose, info, unit) if info.has("bottom") else Vector2(_land_x(), plate.size.y * FLOOR)
	return centre + (info.get("stone", Vector2.ZERO) as Vector2) * unit


## The stone: struck out at the landing with a star of bone, its arc turning once,
## its landing (the star again) and hop, lying still until the carrier takes it.
func _stone(n: int, _k: float) -> void:
	if n < LANDING or n >= _snatch:
		return
	var u := CARRIER * plate.size.y / RUN_H
	var spot := _stone_rest()
	var turn := 0.0
	var grow := 1.0
	var lit := n == LANDING or n == STONE_LAND
	if n < STONE_LAND:
		var s := float(n - LANDING) / float(STONE_AIR)
		var from := _stone_start()
		spot = from.lerp(spot, s) - Vector2(0.0, 4.0 * STONE_PEAK * plate.size.y * s * (1.0 - s))
		turn = -TAU * s
		grow = 1.0 + 0.25 * sin(PI * s)
	else:
		var hop := mini(n - STONE_LAND, HOP.size() - 1)
		spot += Vector2(float(HOP_DX[hop]), -float(HOP[hop])) * plate.size.y
	var key := "death_stone_lit" if lit else "death_stone"
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	var box := MenuArt.box(key)
	plate.draw_set_transform(spot, turn)
	plate.draw_texture_rect(tex, Rect2(box.position * u * grow, box.size * u * grow), false)
	plate.draw_set_transform(Vector2.ZERO)


## Reduced motion: the crown drops off the head straight down to the floor, upright,
## growing to its size on the floor, and lies there.
func _calm_crown(n: int) -> void:
	var rest: Dictionary = _poses[COUNT - 1]
	var key := "crown%d" % int(rest.cut)
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	var info: Dictionary = _info[key]
	var high := plate.size.y
	var s := clampf(float(n) / float(CALM_FALL), 0.0, 1.0)
	var unit: float = lerpf(Crown.STREET, float(rest.wide), s) * high / Crown.FACE
	var start := head - Vector2(0.0, (Crown.MID - 0.05) * Crown.STREET * high / Crown.FACE)
	var end := Vector2(_land_x(), high * FLOOR - float(info.bottom) * float(rest.wide) * high / Crown.FACE)
	var centre := start.lerp(end, s * s)
	if n >= CALM_FALL:
		_floor(n)
	plate.draw_texture_rect(tex, Rect2(centre - (info.origin as Vector2) * unit, (info.size as Vector2) * unit), false)


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
