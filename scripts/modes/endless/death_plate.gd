extends RefCounted
## The Lead Rat's death, printed by plates.gd between the blow and the Results
## (decision 13 of docs/plan/feel-and-telling.md). Drawn at twelve a second from the
## blow (the Maw King's collapse plays first, in the open, and the blow comes after it):
##   0     the blow: the page struck black, the Lead Rat torn open in the middle of it,
##         his blood thrown across the page in great flat cuts; the world held hard
##         (a hitstop and a shake) - the one hard frame
##   1-3   the street again under the blood; the torn body flung up and turning, the
##         crown knocked off his head (death_crown.gd), the street draining to a print
##   4     he comes down on his back with a jolt; he kicks
##   8     the crown lands, the stone is struck out of it; its arc, its hop
##   10-   the scurry: a loose pack of rats of every size runs in from the left ahead of
##         the black of the horde; huge ones go by near the glass and one great maw
##         passes across the screen; the pack runs over the body and tears it open, two
##         stay on it feeding; three rear up over the stone and fight for it, and one
##         gets it away in its teeth
##   25    the street is covered: the Results open under the black (covered()); the
##         dark is full of eyes opening
##   30-39 the tail of the horde runs off the right and the Results are behind it
## and the death is over at END (3.3 s). Any key, button or click after SKIP_AFTER
## skips to the Results (skip()). Reduced motion: no hitstop, shake or flicker; the
## blow is held, then the picked body with the crown lying by it, then the Results
## cut in. No scurry.
## Nothing else moves meanwhile: plates.gd holds every key and button while it runs.

const Crown := preload("res://scripts/modes/endless/death_crown.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")
## The death's drawings; loaded here, on the main thread, before the worker prints them.
const DeathCuts := preload("res://scripts/ui/menus/death_cuts.gd")
const FPS := 12.0
## Drawings from the blow to the end.
const COUNT := 40
const END := COUNT / FPS
## The street is covered from this drawing on: the Results open beneath.
const COVER := 25
## Reduced motion: the blow held CALM_BLOW drawings, the picked body until CALM_COUNT.
const CALM_BLOW := 6
const CALM_COUNT := 14
const CALM_END := CALM_COUNT / FPS
## A key after this long (from the death's start) skips to the Results.
const SKIP_AFTER := 1.0
## The drawings in the air are cut at this much of the size they are shown at.
const AIR_CUT := 0.75
## The first drawing of the drain; one step a drawing: [palette_mix, pal_keys, pal_dark, pal_light].
const DRAIN_FROM := 2
const DRAIN := [[1.0, 0.0, 0.24, 0.70], [1.0, 0.0, 0.32, 0.60], [1.0, 0.0, 0.38, 0.51], [1.0, 0.0, 0.43, 0.46]]
const LANDING := Crown.LAUNCH + Crown.AIR
## Where the crown lies: the floor of the page's height, the middle less a little.
const FLOOR := 0.78
const LAND_X := -0.60
## The street's jolt at the landings, page units of 720, a drawing apart.
const JOLT := [8.0, -3.5, 1.5]
## The blow's shake, page units of 720, the first drawings: [x, y].
const BLOW_SHAKE := [[-14.0, 9.0], [10.0, -6.0], [-5.0, 3.0]]
## [angle, speed] of the chips a fall throws.
const CHIPS := [[-2.78, 1.0], [-2.42, 0.82], [-0.64, 0.9], [-0.30, 1.12], [-2.98, 0.7]]
## The stone: out at the landing, STONE_AIR drawings in the air, then a hop.
const STONE_AIR := 5
const STONE_LAND := LANDING + STONE_AIR
## Where it comes to lie, right of the crown, and how high its arc goes; of the page's height.
const STONE_DX := 0.24
const STONE_PEAK := 0.26
## Its lift and drift (of the height) the drawings from its landing: a hop, then still.
const HOP := [0.0, 0.028, 0.017, 0.0]
const HOP_DX := [0.0, 0.010, 0.017, 0.020]
## The Lead Rat's body (death.py CORPSE_BOX): its box this tall (of the page); the
## middle of his torso, box units, set over where he died.
const CORPSE_H := 0.56
const CORPSE_BOX_H := 200.0
const CORPSE_MID := 55.0
## Drawn this far below where he stood (of the height): the ground under his back.
const CORPSE_DROP := 0.03
## The blow's one hard frame shows him torn this large (his box, of the page), cut so.
const TORN_H := 0.82
## He comes down at this drawing; before it he is flung: [dx, dy (of the height), turn].
const BODY_LAND := 4
const FLING := [[0.0, 0.0, 0.0], [-0.03, -0.09, -0.16], [-0.05, -0.12, -0.26], [-0.06, -0.06, -0.10]]
## The drawings he kicks in (death_body1) until the horde reaches him.
const KICKS := [5, 7, 9, 12]
## His blood thrown by the blow: [piece, dx, dy (of the height, from his middle), size
## (of the height), turn]; each centred on its box, thrown along it; cut at SPAT_CUT of the largest.
const SPATS := [["death_spat0", 0.56, -0.10, 0.80, 0.10], ["death_spat1", -0.60, -0.02, 0.76, -0.12], ["death_spat2", 0.10, 0.30, 0.60, 0.20],
	["death_spat0", -0.30, -0.38, 0.55, 3.70], ["death_spat1", 0.36, -0.40, 0.50, 2.70]]
const SPAT_BOX := 168.0
const SPAT_CUT := 0.8
## The scurry: the drawing its front comes on, where its front is then (of the page's
## width), how far it runs a drawing; the loose pack ahead of the black (of the
## width), and the black's length.
const SCURRY := 10
const FRONT0 := -0.05
const SPEED := 0.11
const LOOSE := 0.5
const BAND := 1.6
## The runners' box height (death_cuts.gd RUN_BOX) and where their feet are below its middle.
const RUN_H := 170.0
const FEET := 32.0
## The runners are printed this tall (of the page); none is drawn much larger.
const RUN_PRINT := 0.30
## The carrier: its height (of the page), and where the stone sits in its four
## drawings (death.py), runner units from its middle; it runs off this much faster.
const CARRIER := 0.36
const CARRY_STONE := [Vector2(100.0, -21.7), Vector2(94.7, -2.8), Vector2(89.8, -34.5), Vector2(95.7, -22.1)]
const CARRY_RUN := 1.4
## The carrier's drawing as it takes the stone: the one with its head lowest.
const SNATCH_POSE := 1
## The stone's lowest point below its middle, runner units.
const STONE_FOOT := 10.0
## The fight over the stone: this many drawings; the fighters this tall (of the page).
const FIGHT := 4
const REAR_TALL := 0.40
## The feeders on him: this tall (of the page); [kin set, feet x, feet y (his box units), flipped, phase].
const FEED_TALL := 0.30
const FEEDERS := [[0, -8.0, -44.0, false, 0], [1, 128.0, -40.0, true, 2]]
## How many runners there are and where they run: the loose pack, the black, its tail.
const LOOSE_RATS := 20
const BAND_RATS := 46
const TAIL_RATS := 12
const EYES := 84
## The great maw near the glass: its box this tall (of the page), cut at MAW_CUT of
## that; it comes on at MAW_FROM, from MAW_X0 (of the width), MAW_RUN a drawing.
const MAW_H := 0.95
const MAW_CUT := 0.75
const MAW_FROM := 17
const MAW_X0 := -0.75
const MAW_RUN := 0.21
const MAW_FEET := 1.18
## The huge ones near the glass, drawn from the maw's cuts: [first drawing, tall (of
## the height), feet (of the height), speed (of SPEED), pose phase].
const BIG := [[12, 0.56, 1.06, 1.55, 0], [15, 0.70, 1.14, 1.75, 2]]
## What the death has come to, in order, for the checks.
const STAGES := ["blow", "torn", "crown_landed", "stone_out", "scurry", "gnawed", "fight", "stone_taken", "skipped", "covered", "clear"]

var plate: Control
var t := -1.0
var collapse := 0.0
var at := Vector2.ZERO          # the Lead Rat on the page
var head := Vector2.ZERO        # where its crown sat
## The stages reached in this death, in the order they came (STAGES).
var seen: Array[String] = []
var _poses: Array[Dictionary] = Crown.poses(COUNT)
var _tex := {}                  # key -> Texture2D: crown<i>, floor<i>, and death_cuts.gd pieces
var _info := {}                 # crown<i> / floor<i> -> {origin, size, bottom, stone}
var _task := -1
var _cut_images := {}
var _keys: Array = []
var _made := {}
var _drawn := -1
var _cam: Camera3D
var _cam_was := Vector2.ZERO
var _rats: Array = []           # [behind (of the width), feet (of the height), tall (of the height), kin, phase, tilt]
var _eyes: Array = []           # [behind the black's front (of the width), y (of the height), size (of the height), opens at, blink]
var _gnaw := 99                 # the drawing the pack reaches him
var _fight := 99                # the drawing the fight over the stone starts
var _snatch := 99               # the drawing the carrier takes the stone at
var _carry_phase := 0
var _since := 0.0               # real seconds since the death began
var _skipped := false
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
	for kin in 3:
		for k in 4:
			out["death_run%d_%d" % [kin, k]] = [MenuArt.image("death_run%d_%d" % [kin, k], run_px), {}]
	for k in 4:
		out["death_carry%d" % k] = [MenuArt.image("death_carry%d" % k, carry_px), {}]
	for piece: String in ["death_stone", "death_stone_lit"]:
		out[piece] = [MenuArt.image(piece, carry_px * 1.3), {}]
	for k in 3:
		out["death_eyes%d" % k] = [MenuArt.image("death_eyes%d" % k, 0.20 * high / 96.0), {}]
		out["death_rear%d" % k] = [MenuArt.image("death_rear%d" % k, REAR_TALL * high / RUN_H, 0, false), {}]
		out["death_maw%d" % k] = [MenuArt.image("death_maw%d" % k, MAW_H * MAW_CUT * high / RUN_H, 0, false), {}]
		out["death_spat%d" % k] = [MenuArt.image("death_spat%d" % k, SPAT_CUT * 0.8 * high / SPAT_BOX, 0, false), {}]
	for kin in 2:
		for k in 4:
			out["death_feed%d_%d" % [kin, k]] = [MenuArt.image("death_feed%d_%d" % [kin, k], FEED_TALL * high / RUN_H, 0, false), {}]
	out["death_torn"] = [MenuArt.image("death_torn", TORN_H * high / CORPSE_BOX_H, 0, false), {}]
	for piece: String in ["death_body0", "death_body1", "death_gnawed"]:
		out[piece] = [MenuArt.image(piece, CORPSE_H * high / CORPSE_BOX_H, 0, false), {}]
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
	_since = 0.0
	_skipped = false
	seen.clear()
	_cam = plate.get_viewport().get_camera_3d()
	if _cam != null:
		_cam_was = Vector2(_cam.h_offset, _cam.v_offset)


func running() -> bool:
	return t >= 0.0


func live() -> bool:
	return t >= 0.0 and collapse <= 0.0


## A key, button or click: after SKIP_AFTER the death is over at once and the
## Results come. True when it skipped.
func skip() -> bool:
	if t < 0.0 or _skipped or _since < SKIP_AFTER:
		return false
	_skipped = true
	_reach("skipped")
	return true


## True once the street is covered (or, reduced, the picked body has lain its
## moment): the Results may open beneath.
func is_covered() -> bool:
	return t < 0.0 or _skipped or (collapse <= 0.0 and t >= cover_time())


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
	_since += real
	if _skipped:
		_reach("covered")
		_reach("clear")
		t = -1.0
		_restore()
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
		_lay_times()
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


## What happens to the world at each drawing: the hitstop, the shake, the drain, the
## jolts; and the stages it reaches.
func _feel(n: int) -> void:
	var calm := UiKit.reduce_motion()
	_reach("blow")
	_reach("torn")
	if calm:
		if n >= CALM_BLOW:
			_reach("crown_landed")
			_reach("gnawed")
		_drain(n)
		return
	if n >= LANDING:
		_reach("crown_landed")
		_reach("stone_out")
	if n >= SCURRY:
		_reach("scurry")
	if n >= _gnaw:
		_reach("gnawed")
	if n >= _fight:
		_reach("fight")
	if n >= _snatch:
		_reach("stone_taken")
	if n == 0:
		GameFeel.hitstop(plate.get_tree(), 0.36, 0.03, 3, GameFeel.Stop.WOUND)
	_drain(n)
	if _cam != null:
		var metre: float = _cam.size / maxf(1.0, plate.size.y)
		var page := plate.size.y / 720.0 * metre * UiKit.shake_scale()
		var shake := Vector2.ZERO
		if n < BLOW_SHAKE.size():
			shake = Vector2(float(BLOW_SHAKE[n][0]), float(BLOW_SHAKE[n][1]))
		for landed: int in [BODY_LAND, LANDING]:
			var since := n - landed
			if since >= 0 and since < JOLT.size():
				shake.y += float(JOLT[since])
		_cam.h_offset = _cam_was.x + shake.x * page
		_cam.v_offset = _cam_was.y + shake.y * page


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
	for i in LOOSE_RATS:
		# The loose pack: spread through the gap ahead of the black, a few right out front.
		var behind := lerpf(-0.12, LOOSE + 0.02, (float(i) + rng.randf()) / float(LOOSE_RATS))
		var feet := rng.randf_range(0.22, 1.08)
		_rats.append([behind, feet, lerpf(0.12, 0.30, feet) * rng.randf_range(0.8, 1.15), rng.randi() % 3, rng.randi() % 4, rng.randf_range(-0.07, 0.05)])
	for i in BAND_RATS:
		# Spread evenly along the black, so it has no holes, at any height.
		var behind := LOOSE + lerpf(0.02, BAND - 0.08, (float(i) + rng.randf()) / float(BAND_RATS))
		var feet := rng.randf_range(0.04, 1.12)
		_rats.append([behind, feet, lerpf(0.11, 0.28, feet) * rng.randf_range(0.8, 1.2), rng.randi() % 3, rng.randi() % 4, rng.randf_range(-0.08, 0.06)])
	for i in TAIL_RATS:
		var feet := lerpf(0.12, 1.08, (float(i) + rng.randf_range(-0.4, 0.4)) / float(TAIL_RATS - 1))
		_rats.append([LOOSE + BAND + rng.randf_range(-0.12, 0.0), feet, lerpf(0.12, 0.26, feet) * rng.randf_range(0.85, 1.12), i % 3, rng.randi() % 4, rng.randf_range(-0.06, 0.05)])
	# The near (larger) ones are cut over the far.
	_rats.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) < float(b[2]))
	_eyes.clear()
	for i in EYES:
		_eyes.append([rng.randf_range(0.05, BAND - 0.05), rng.randf_range(0.05, 0.95), rng.randf_range(0.09, 0.21), rng.randi_range(17, 27), rng.randi() % 11])


## The drawings the pack reaches him, the fight starts and the carrier gets the stone
## away: as the front reaches each, in that order, all before the street is covered.
func _lay_times() -> void:
	var w := plate.size.x
	var body := _corpse_at().x + CORPSE_MID * _corpse_u()
	_gnaw = SCURRY
	while _front(_gnaw) * w < body - 0.04 * w and _gnaw < COVER - 8:
		_gnaw += 1
	_fight = maxi(_gnaw, STONE_LAND + HOP.size())
	var stone := _stone_rest()
	while _front(_fight) * w < stone.x - 0.03 * w and _fight < COVER - 6:
		_fight += 1
	_snatch = mini(_fight + FIGHT, COVER - 2)
	_carry_phase = posmod(SNATCH_POSE - _snatch, 4)


## The scurry's front at drawing `n`, of the page's width.
func _front(n: float) -> float:
	return FRONT0 + SPEED * (n - SCURRY)


# ------------------------------------------------------------------ drawing
## The street's part: the blow, the blood, the body and its feeders, the crown, its
## floor and chips, the stone and the fight over it.
func draw(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var n := mini(int(t * FPS), (CALM_COUNT if calm else COUNT) - 1)
	var page := Rect2(-20, -20, plate.size.x + 40, plate.size.y + 40)
	if n == 0 or (calm and n < CALM_BLOW):
		plate.draw_rect(page, Woodcut.INK_COLOR)
		_spats()
		_body("death_torn", Vector2.ZERO, 0.0, TORN_H / CORPSE_H)
		return
	_spats()
	if calm:
		_floor(n)
		_body("death_gnawed", Vector2.ZERO, 0.0)
		_calm_crown()
		return
	if n >= LANDING:
		_floor(n)
		_chips(n, k)
	_corpse(n)
	_feeders(n)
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
	var black := front - LOOSE * w
	var tail := black - BAND * w
	if black > -0.1 * w:
		_band(canvas, black, tail, n, k)
	if not _tex.has("death_run0_0"):
		return
	# The rats, every one cut in full: on the black their rims and fur are what moves.
	for r: Array in _rats:
		var x := front - float(r[0]) * w
		var u := float(r[2]) * h / RUN_H
		if x < -180.0 * u or x > w + 200.0 * u:
			continue
		var pose := (int(r[4]) + n) % 4
		_put(canvas, "death_run%d_%d" % [int(r[3]), pose], Vector2(x, float(r[1]) * h - FEET * u), u, float(r[5]))
	# The fight over the stone, over the pack running past it.
	_fighters(canvas, n)
	# Eyes opening in the dark of it.
	for e: Array in _eyes:
		var x := black - float(e[0]) * w
		if x > black - 0.04 * w or x < tail + 0.04 * w or x < -60.0 or x > w + 60.0:
			continue
		var s := n - int(e[3])
		if s < 0:
			continue
		var key := "death_eyes0" if s < 1 else ("death_eyes1" if s < 2 else "death_eyes2")
		if s > 3 and (n + int(e[4])) % 11 == 0:
			key = "death_eyes0"
		_put(canvas, key, Vector2(x, float(e[1]) * h), float(e[2]) * h / 96.0)
	# The carrier, from the snatch: the stone in its teeth, running it off ahead of the black.
	if n >= _snatch:
		var cu := CARRIER * h / RUN_H
		var cp := _carrier(n)
		if cp.x > -170.0 * cu and cp.x < w + 180.0 * cu:
			_put(canvas, "death_carry%d" % ((n + _carry_phase) % 4), cp, cu)
	# The huge ones near the glass, and the great maw passing across it.
	for b: Array in BIG:
		var since := n - int(b[0])
		var u := float(b[1]) * h / RUN_H
		var x := -0.35 * w + since * SPEED * float(b[3]) * w
		if since >= 0 and x < w + 180.0 * u:
			_put(canvas, "death_maw%d" % ((since + int(b[4])) % 3), Vector2(x, float(b[2]) * h - FEET * u), u)
	var ms := n - MAW_FROM
	if ms >= 0:
		var mu := MAW_H * h / RUN_H
		var mx := MAW_X0 * w + ms * MAW_RUN * w
		if mx < w + 180.0 * mu:
			_put(canvas, "death_maw%d" % (ms % 3), Vector2(mx, MAW_FEET * h - FEET * mu), mu, -0.05)


## The carrier's middle at drawing `n`: at the snatch its teeth are on the stone.
func _carrier(n: int) -> Vector2:
	var u := CARRIER * plate.size.y / RUN_H
	var at_snatch: Vector2 = CARRY_STONE[SNATCH_POSE]
	var stone := _stone_rest()
	return Vector2(stone.x - at_snatch.x * u + (n - _snatch) * SPEED * CARRY_RUN * plate.size.x, stone.y - at_snatch.y * u)


## A drawing with its box's origin at `middle`, `u` pixels to its unit, turned, and
## mirrored to face left when `flip`.
func _put(canvas: CanvasItem, key: String, middle: Vector2, u: float, turn := 0.0, flip := false) -> void:
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	canvas.draw_set_transform(middle, turn, Vector2(-u if flip else u, u))
	canvas.draw_texture_rect(tex, MenuArt.box(key), false)
	canvas.draw_set_transform(Vector2.ZERO)


## The black of the horde between its ragged front and its ragged tail. Never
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


## Where his box's origin (the ground under his haunch) lies on the page.
func _corpse_at() -> Vector2:
	var high := plate.size.y
	var mid := Vector2(clampf(at.x, 0.22 * plate.size.x, 0.78 * plate.size.x), clampf(at.y + CORPSE_DROP * high, 0.34 * high, 0.66 * high))
	return mid - Vector2(CORPSE_MID * _corpse_u(), 0.0)


func _corpse_u() -> float:
	return CORPSE_H * plate.size.y / CORPSE_BOX_H


## His body as it is at drawing `n`: flung, down on his back and kicking, torn open.
func _corpse(n: int) -> void:
	if n < BODY_LAND:
		var f: Array = FLING[n]
		_body("death_torn", Vector2(float(f[0]), float(f[1])) * plate.size.y, float(f[2]))
	elif n >= _gnaw:
		_body("death_gnawed", Vector2.ZERO, 0.0)
	else:
		_body("death_body1" if KICKS.has(n) else "death_body0", Vector2.ZERO, 0.0)


func _body(key: String, off: Vector2, turn: float, grow := 1.0) -> void:
	var u := _corpse_u()
	var o := _corpse_at()
	var mid := o + Vector2(CORPSE_MID * u, -40.0 * u)
	# Turned and grown about his middle, not his haunch.
	var at_mid := mid + off + (o - mid).rotated(turn) * grow
	_put(plate, key, at_mid, u * grow, turn)


## His blood across the page, thrown by the blow and lying where it fell.
func _spats() -> void:
	var high := plate.size.y
	var u := _corpse_u()
	var mid := _corpse_at() + Vector2(CORPSE_MID * u, -40.0 * u)
	for s: Array in SPATS:
		_put(plate, str(s[0]), mid + Vector2(float(s[1]), float(s[2])) * high, float(s[3]) * high / SPAT_BOX, float(s[4]))


## Two of the pack stay on him, feeding: standing on his flank, their heads down in him.
func _feeders(n: int) -> void:
	if n < _gnaw:
		return
	var u := FEED_TALL * plate.size.y / RUN_H
	var cu := _corpse_u()
	var o := _corpse_at()
	for f: Array in FEEDERS:
		var feet := o + Vector2(float(f[1]), float(f[2])) * cu
		_put(plate, "death_feed%d_%d" % [int(f[0]), (n + int(f[4])) % 4], feet - Vector2(0.0, FEET * u), u, 0.0, bool(f[3]))


## Three rear up over the stone and fight for it until the carrier gets it away.
func _fighters(canvas: CanvasItem, n: int) -> void:
	if n < _fight or n >= _snatch:
		return
	var h := plate.size.y
	var u := REAR_TALL * h / RUN_H
	var stone := _stone_rest()
	var floor_y := stone.y + STONE_FOOT * CARRIER * h / RUN_H
	var i := n - _fight
	_put(canvas, "death_rear%d" % ((i + 2) % 3), Vector2(stone.x + 0.02 * h, floor_y - 0.035 * h - FEET * u * 0.8), u * 0.8)
	_put(canvas, "death_rear%d" % (i % 3), Vector2(stone.x - 0.07 * h, floor_y - FEET * u), u)
	_put(canvas, "death_rear%d" % ((i + 1) % 3), Vector2(stone.x + 0.09 * h, floor_y - FEET * u), u, 0.0, true)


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
	var rest_pose: Dictionary = _poses[COUNT - 1]
	return plate.size.x * 0.5 + (LAND_X + float(rest_pose.dx)) * plate.size.y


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
	_put(plate, "death_stone_lit" if lit else "death_stone", spot, u * grow, turn)


## Reduced motion: the crown lying on the floor by him, still.
func _calm_crown() -> void:
	var rest_pose: Dictionary = _poses[COUNT - 1]
	var key := "crown%d" % int(rest_pose.cut)
	var tex: Texture2D = _tex.get(key)
	if tex == null:
		return
	var info: Dictionary = _info[key]
	var high := plate.size.y
	var unit: float = float(rest_pose.wide) * high / Crown.FACE
	var centre := Vector2(_land_x(), high * FLOOR - float(info.bottom) * unit)
	plate.draw_texture_rect(tex, Rect2(centre - (info.origin as Vector2) * unit, (info.size as Vector2) * unit), false)


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
