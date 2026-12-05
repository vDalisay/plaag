extends RefCounted
## The Lead Rat's death, printed by plates.gd between the blow and the Results.
## Drawn at twelve a second from the blow (the Maw King's collapse plays first, in
## the open, and the blow comes after it):
##   0     the page struck black, the rat in bone, the rays cut out of it; the
##         world held (a hitstop, and the Round's own pause)
##   1     the same once inverted, bone with the rat in ink
##   2-4   three gashes cut across the frozen street, the street jolting at each;
##         the crown jumps off the head on the second
##   5-8   the street drains: its colour, then its greys, to a print in black and
##         bone, a step a drawing
##   7-19  the black comes in from the page's edges as a torn block, bitten and
##         tongued, a broken bone line inside it, closing on the dead rat
##   3-20  the crown in the air, tumbling end over end towards us through its
##         drawings (death_crown.gd), catching the light where a face comes round
##   21    it lands in the dark: a jolt, chips, a floor of bone slivers
##   22-32 it bounces once, falls again, rocks and settles
##   33-   it lies alone in the black; the stone catches the light once
## and the Results open at END. The last drawing stands under their fade.
## Reduced motion: a plain fade to black with the crown lying in it, no shake.

const Crown := preload("res://scripts/modes/endless/death_crown.gd")
const FPS := 12.0
const END := 3.4
const CALM_END := 1.6
## After the end the last drawing stands this long, under the Results' fade.
const HOLD := 0.45
## Drawings from the blow to END.
const COUNT := 41
## The drawings in the air are cut at this much of the size they are shown at.
const AIR_CUT := 0.75
## [drawing, angle, length (of 720)] of each gash.
const SLASHES := [[2, -0.58, 430.0], [3, 0.07, 370.0], [4, 0.66, 310.0]]
## The street's jolt at each gash, page units of 720, a drawing apart.
const JOLT := [9.0, -5.0, 2.5]
## The first drawing of the drain; one step a drawing: [palette_mix, pal_keys, pal_dark, pal_light].
const DRAIN_FROM := 5
const DRAIN := [[1.0, 0.0, 0.24, 0.70], [1.0, 0.0, 0.32, 0.60], [1.0, 0.0, 0.38, 0.51], [1.0, 0.0, 0.43, 0.46]]
## The black's reach from the dead rat, of the farthest corner, a drawing each.
const TIDE_FROM := 7
const TIDE := [0.92, 0.80, 0.69, 0.59, 0.50, 0.42, 0.35, 0.28, 0.22, 0.16, 0.11, 0.065, 0.03]
const LANDING := Crown.LAUNCH + Crown.AIR
## Where it lies: the floor of the page's height, the middle less a little.
const FLOOR := 0.80
const LAND_X := -0.035
## [angle, speed] of the chips a fall throws.
const CHIPS := [[-2.78, 1.0], [-2.42, 0.82], [-0.64, 0.9], [-0.30, 1.12], [-2.98, 0.7]]

var plate: Control
var t := -1.0
var collapse := 0.0
var hold := 0.0
var at := Vector2.ZERO          # the Lead Rat on the page
var head := Vector2.ZERO        # where its crown sat
var _poses: Array[Dictionary] = Crown.poses(COUNT)
var _crowns: Array[Texture2D] = []
var _infos: Array[Dictionary] = []
var _floors: Array[Texture2D] = []
var _floor_info: Dictionary = {}
var _task := -1
var _cut_images: Array = []
var _made: Array[Texture2D] = []
var _drawn := -1
var _cam: Camera3D
var _cam_was := Vector2.ZERO
## What cutting the drawings cost, for the film: ms on the worker, bytes of texture.
var cut_ms := 0.0
var cut_bytes := 0
## The page height the drawings are wanted for, and the one they were cut for.
var _want := 0.0
var _have := 0.0


## Cuts every drawing of the crown for a page `high` pixels tall, on a worker;
## again when the window has changed size by more than a little, but never once
## the death has begun.
func cut(high: float) -> void:
	_want = high
	if _task >= 0 or not _cut_images.is_empty() or t >= 0.0 or hold > 0.0 or absf(high - _have) < 0.08 * high:
		return
	_have = high
	_task = WorkerThreadPool.add_task(_cut_all.bind(high))


func _cut_all(high: float) -> void:
	var started := Time.get_ticks_usec()
	var out := []
	for view: Dictionary in Crown.cuts(_poses):
		var shown: float = float(view.wide) * high / Crown.FACE
		# In the air each is up a twelfth of a second: cut smaller and drawn up to size.
		var flying := float(view.fly) >= 0.0 and float(view.fly) <= 1.5
		var px := shown * (AIR_CUT if flying else 1.0)
		var drawing := Crown.cut(view, px, shown)
		out.append([Crown.image(drawing, px), {"origin": drawing.origin, "size": drawing.size, "bottom": drawing.bottom}])
	var px_floor := Crown.LANDED * high / Crown.FACE
	for boil in 2:
		var drawing := Crown.floor_cut(boil, px_floor)
		out.append([Crown.image(drawing, px_floor), {"origin": drawing.origin, "size": drawing.size}])
	cut_ms = (Time.get_ticks_usec() - started) / 1000.0
	cut_bytes = 0
	for pair: Array in out:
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
		_made = []
	if _cut_images.is_empty():
		return
	while budget > 0 and _made.size() < _cut_images.size():
		var img: Image = (_cut_images[_made.size()] as Array)[0]
		_made.append(ImageTexture.create_from_image(img) if img != null else null)
		budget -= 1
	if _made.size() < _cut_images.size():
		return
	_crowns.clear()
	_infos.clear()
	_floors.clear()
	var crowns := _cut_images.size() - 2
	for i in _cut_images.size():
		var info: Dictionary = (_cut_images[i] as Array)[1]
		if i < crowns:
			_crowns.append(_made[i])
			_infos.append(info)
		else:
			_floors.append(_made[i])
			_floor_info = info
	_cut_images = []
	_made = []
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
		_made = []
	poll(1000)
	t = 0.0
	hold = 0.0
	collapse = collapse_for
	_drawn = -1
	_cam = plate.get_viewport().get_camera_3d()
	if _cam != null:
		_cam_was = Vector2(_cam.h_offset, _cam.v_offset)


func running() -> bool:
	return t >= 0.0


func live() -> bool:
	return (t >= 0.0 and collapse <= 0.0) or hold > 0.0


func end_time() -> float:
	return CALM_END if UiKit.reduce_motion() else END


## Any key, once the blow has landed: straight to the crown at rest and the Results.
func skip() -> void:
	t = end_time()


func advance(real: float) -> void:
	if t < 0.0:
		hold = maxf(0.0, hold - real)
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
	if n != _drawn:
		_feel(n)
		_drawn = n
	t += real
	if t >= end_time():
		t = -1.0
		hold = HOLD
		_restore()


## What happens to the world at each drawing: the hitstop, the jolts, the drain.
func _feel(n: int) -> void:
	if UiKit.reduce_motion():
		return
	if n == 0 or _drawn < 0:
		GameFeel.hitstop(plate.get_tree(), 0.30, 0.05, 3, GameFeel.Stop.WOUND)
	var jolt := Vector2.ZERO
	for i in SLASHES.size():
		var s: Array = SLASHES[i]
		var since: int = n - int(s[0])
		if since >= 0 and since < JOLT.size():
			jolt += Vector2.from_angle(float(s[1]) + PI * 0.5) * float(JOLT[since]) * (1.0 if i % 2 == 0 else -1.0)
	if _cam != null and n < TIDE_FROM + TIDE.size():
		var metre: float = _cam.size / maxf(1.0, plate.size.y)
		jolt *= UiKit.shake_scale()
		_cam.h_offset = _cam_was.x - jolt.x * metre
		_cam.v_offset = _cam_was.y + jolt.y * metre
	var step := n - DRAIN_FROM
	if step >= 0 and step < DRAIN.size():
		var page: ShaderMaterial = plate.round_node.get("_ink_page")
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


# ------------------------------------------------------------------ drawing
func draw(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var now := t if t >= 0.0 else end_time()
	var page := Rect2(-20, -20, plate.size.x + 40, plate.size.y + 40)
	var last := COUNT - 1
	if calm:
		# A plain fade, and the crown lying in it.
		plate.draw_rect(page, Color(Woodcut.INK_COLOR, clampf(now / 0.6, 0.0, 1.0)))
		var a := clampf((now - 0.3) / 0.3, 0.0, 1.0)
		_floor(last, a)
		_crown(last, a)
		return
	var n := mini(int(now * FPS), last)
	if n < 2:
		_blow(n, k, page)
		_crown(n, 1.0)
		return
	_slashes(now, k)
	_tide(n, k, page)
	if n >= LANDING:
		_floor(n, 1.0)
		_chips(n, k)
	_crown(n, 1.0)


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


## Three gashes across the street, each cut in two drawings, the first full one fat.
func _slashes(now: float, k: float) -> void:
	for i in SLASHES.size():
		var s: Array = SLASHES[i]
		var since := now - float(s[0]) / FPS
		if since < 0.0:
			continue
		var reach := 0.6 if since < 1.0 / FPS else 1.0
		var fat := 1.15 if since >= 1.0 / FPS and since < 2.0 / FPS else 1.0
		var dir := Vector2.from_angle(float(s[1]))
		var long := float(s[2]) * k
		var from := at - dir * long
		var to := from + dir * long * 2.0 * reach
		var wide := 12.0 * k * fat * (1.0 - 0.12 * i)
		_gash(from, to, wide + 5.0 * k, Woodcut.INK_COLOR, i)
		_gash(from, to, wide + 2.5 * k, Woodcut.BONE_COLOR, i)
		_gash(from, to, wide * 0.8, Woodcut.RED_COLOR, i)


## A gash: bowed, swelling early and tapering to nothing at both ends.
func _gash(from: Vector2, to: Vector2, wide: float, ink: Color, i: int) -> void:
	var d := to - from
	var length := d.length()
	if length < 2.0:
		return
	var side := (d / length).orthogonal()
	var bend := (1.0 if i % 2 == 0 else -1.0) * length * 0.035
	var top := PackedVector2Array()
	var low := PackedVector2Array()
	for j in 15:
		var s := j / 14.0
		var w := wide * pow(maxf(sin(PI * s), 0.0), 0.55) * (1.2 - 0.45 * s)
		var p := from + d * s + side * bend * sin(PI * s)
		top.append(p + side * w)
		low.append(p - side * w * 0.8)
	low.reverse()
	top.append_array(low)
	plate.draw_colored_polygon(top, ink)


## The black coming in from the page's edges: a torn block with bays and tongues,
## a broken bone line just inside it, closing on the dead rat.
func _tide(n: int, k: float, page: Rect2) -> void:
	var step := n - TIDE_FROM
	if step < 0:
		return
	if step >= TIDE.size():
		plate.draw_rect(page, Woodcut.INK_COLOR)
		return
	var far := 0.0
	for corner: Vector2 in [page.position, Vector2(page.end.x, page.position.y), page.end, Vector2(page.position.x, page.end.y)]:
		far = maxf(far, at.distance_to(corner))
	var r: float = float(TIDE[step]) * far
	var count := 52
	var boil := floorf(step / 2.0) * 0.37
	var edge := PackedVector2Array()
	var line := PackedVector2Array()
	var dirs := PackedVector2Array()
	for i in count:
		var a := TAU * i / count + (_rand(i, 2.0) - 0.5) * 0.06
		var jag := (_rand(i, 1.0 + boil) - 0.5) * 0.34 + (0.14 if i % 4 == 1 else 0.0)
		if i % 13 == 5:
			jag -= 0.36
		var dir := Vector2(cos(a), sin(a))
		dirs.append(dir)
		edge.append(at + dir * r * (1.0 + jag))
		line.append(at + dir * (r * (1.0 + jag) + 8.0 * k))
	for i in count:
		var j := (i + 1) % count
		plate.draw_colored_polygon(PackedVector2Array([edge[i], edge[j], at + dirs[j] * far * 2.2, at + dirs[i] * far * 2.2]), Woodcut.INK_COLOR)
	for i in count:
		if _rand(i, 9.0 + boil) < 0.34:
			continue
		var j := (i + 1) % count
		plate.draw_polyline(PackedVector2Array([line[i], line[i].lerp(line[j], 0.82)]), Woodcut.BONE_COLOR, 2.2 * k, true)


## The floor where it lies, its slivers boiling between two cuts.
func _floor(n: int, alpha: float) -> void:
	if _floors.size() < 2 or _floors[0] == null:
		return
	var high := plate.size.y
	var unit := Crown.LANDED * high / Crown.FACE
	var rest: Dictionary = _poses[COUNT - 1]
	var spot := Vector2(plate.size.x * 0.5 + (LAND_X + float(rest.dx)) * high, high * FLOOR) + _jolt(n)
	var tex := _floors[(n / 4) % 2]
	var origin: Vector2 = _floor_info.origin
	var span: Vector2 = _floor_info.size
	plate.draw_texture_rect(tex, Rect2(spot - origin * unit, span * unit), false, Color(1, 1, 1, alpha))


## The landing and the second fall throw chips of bone up off the floor.
func _chips(n: int, k: float) -> void:
	var high := plate.size.y
	for burst: Array in [[LANDING, 1.0], [LANDING + 4, 0.55]]:
		var s: int = n - int(burst[0])
		if s < 0 or s > 2:
			continue
		var pose: Dictionary = _poses[int(burst[0])]
		# From under its rim, not from under the middle where it would hide them.
		var half := float(pose.wide) * high * 0.42
		var contact := Vector2(plate.size.x * 0.5 + (LAND_X + float(pose.dx)) * high, high * FLOOR)
		for i in CHIPS.size():
			var c: Array = CHIPS[i]
			var dir := Vector2.from_angle(float(c[0]))
			var go := (half + s * 80.0 * k) * float(c[1]) * float(burst[1])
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


func _crown(n: int, alpha: float) -> void:
	var pose: Dictionary = _poses[mini(n, COUNT - 1)]
	var idx: int = pose.cut
	if idx >= _crowns.size() or _crowns[idx] == null:
		return
	var info: Dictionary = _infos[idx]
	var unit: float = float(pose.wide) * plate.size.y / Crown.FACE
	var centre := _centre(n, pose, info, unit)
	var origin: Vector2 = info.origin
	var span: Vector2 = info.size
	plate.draw_texture_rect(_crowns[idx], Rect2(centre - origin * unit, span * unit), false, Color(1, 1, 1, alpha))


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
		var landed: Dictionary = _infos[int(landing.cut)] if int(landing.cut) < _infos.size() else info
		var landed_unit: float = float(landing.wide) * high / Crown.FACE
		var end := Vector2(wide * 0.5 + (LAND_X + float(landing.dx)) * high, high * FLOOR - float(landed.bottom) * landed_unit)
		var ctrl := Vector2(wide * 0.5 - 0.30 * high, 0.30 * high)
		var u := fly
		return start * (1.0 - u) * (1.0 - u) + ctrl * 2.0 * u * (1.0 - u) + end * u * u
	var bottom: float = info.bottom
	return Vector2(wide * 0.5 + (LAND_X + float(pose.dx)) * high, high * FLOOR - bottom * unit - float(pose.lift) * high) + _jolt(n)


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)
