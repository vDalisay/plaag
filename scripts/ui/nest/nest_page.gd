## The Nest's picture (nest.gd lays the words over it): the rats' warren under the
## city in section, one woodcut block laid against the page's right edge. Five
## chambers: the Throne, the Brood, the Larder, the Bone Heap and the Ossuary. Each
## upgrade's ranks are things in its chamber (SLOTS in nest_cuts.gd): dark shapes
## waiting in the dark until bought, then at rest in a dim bone, the focused
## upgrade's in full bone. What is bought lives at 12 drawings a second: the Lead
## Rat breathes on his throne, runners race the gallery and the drain, sleepers
## breathe, gnawers gnaw, haulers carry bones up the heap, burnt leaves flicker.
## The heap is the wallet: it grows and shrinks with the Bones held. bought() sends
## the price flying from the heap to the new thing, five drawings, and it jolts in.
## Nothing here holds input. Reduced motion holds every drawing still.
##
## Page units: 720 to the screen's height, x = 0 at its middle (half = 360 * w / h).
extends Node2D

const Art := preload("res://scripts/ui/nest/nest_art.gd")
const Cuts := preload("res://scripts/ui/nest/nest_cuts.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal shown

const STEP := 1.0 / 12.0
## The words' room left of the block, at least, in page units.
const WORDS_MIN := 330.0
## The words' margin from the page's left edge.
const MARGIN := 72.0
## A new thing's size over its first three drawings.
const JOLT := [1.18, 0.94, 1.0]
## Drawings the price takes from the heap to the new thing.
const FLIGHT := 5
const BONE_S := 0.17
## Path speeds, units a drawing.
const PACE := {"gallery": 7.0, "drain": 4.0, "heapL": 2.2, "heapR": 2.2}

var half := 640.0
var fx0 := -320.0          # the block's left edge on the page
var wx := -568.0           # where the words start: the margin, or near the block on a wide page
var reduced := false
var step := 0
var ready_art := false
var focus := ""            # the upgrade in the light
var wallet := 0            # Bones on the heap
var words: Node2D          # nest.gd draws the words on it
var draw_usec := 0         # the picture's last drawing, for the film

var _acc := 0.0
var _tex := {}
var _pic: Node2D
var _fly: Node2D
var _fade := 0.0
var _baking := false
var _shown_once := false
var _arrive := {}          # upgrade id -> [drawing it lands, rank index]
var _flights: Array = []   # [from, to, first drawing, bones]
var _lens := {}
var _paths := {}


func _ready() -> void:
	_pic = _layer("Picture", _draw_pic)
	words = _layer("Words", Callable())
	_fly = _layer("Flight", _draw_fly)
	for n: CanvasItem in [_pic, words, _fly]:
		n.modulate.a = 0.0
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for p: String in Cuts.PATHS:
		var flat: Array = Cuts.PATHS[p]
		var pts := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			pts.append(Vector2(flat[i], flat[i + 1]))
		_paths[p] = pts
		var l := 0.0
		for i in pts.size() - 1:
			l += pts[i].distance_to(pts[i + 1])
		_lens[p] = l


func _layer(n: String, painter: Callable) -> Node2D:
	var l := Node2D.new()
	l.name = n
	if painter.is_valid():
		l.draw.connect(painter)
	add_child(l)
	return l


## Lays the picture out for a page `w` units wide and prints it.
func layout(w: float) -> void:
	half = w * 0.5
	fx0 = maxf(half - Cuts.FW, -half + WORDS_MIN)
	wx = maxf(-half + MARGIN, fx0 - WORDS_MIN - 60.0 + MARGIN)
	_bake()


## The page rectangle an upgrade's things stand in.
func slot_rect(uid: String) -> Rect2:
	var r := Rect2()
	var first := true
	for s: Array in Cuts.SLOTS:
		if s[0] != uid:
			continue
		for it: Array in s[2]:
			var sc: float = it[3]
			var c := Vector2(fx0 + float(it[1]), float(it[2]))
			var b := Rect2(c - Vector2(42.0, 42.0) * sc, Vector2(84.0, 84.0) * sc)
			r = b if first else r.merge(b)
			first = false
	return r


## Where the heap's top is, for the bones that leave it.
func heap_top() -> Vector2:
	var it := _heap_item()
	var st := heap_stage()
	return Vector2(fx0 + float(it[1]), float(it[2]) + 50.0 * float(it[3]) - 30.0 - 12.0 * st)


func heap_stage() -> int:
	var st := 0
	for i in range(1, Cuts.HEAP_STAGES.size()):
		if wallet >= int(Cuts.HEAP_STAGES[i]):
			st = i
	return st


func _heap_item() -> Array:
	for s: Array in Cuts.SLOTS:
		if s[0] == "heap":
			return s[2][0]
	return ["body8", 228.0, 640.0, 0.9, 0.0, false, -1, "", 0.0]


# ---------------------------------------------------------------------- printing
func _bake() -> void:
	if _baking:
		return
	_baking = true
	ready_art = false
	var ps := Woodcut.pixel_scale(self)
	# Every drawing at the largest size it is used, at each tone it is shown in.
	var need := {}
	for s: Array in Cuts.SLOTS:
		if s[0] == "heap":
			continue
		for it: Array in s[2]:
			var names: Array = Cuts.FRAMES[it[0]][0] if Cuts.FRAMES.has(it[0]) else [it[0]]
			var dims: Array = [1] if int(it[6]) < 0 else [0, 1, 2, 3]
			for n: String in names:
				var e: Array = need.get(n, [0.0, {}])
				e[0] = maxf(e[0], float(it[3]))
				for d: int in dims:
					e[1][d] = true
				need[n] = e
	need["lead_head_open"] = [need["lead_head"][0], {1: true}]
	var jobs: Array = [["section@0", "section", ps, 0, false], ["flybone@0", "flybone", ps * 0.4, 0, true]]
	for n: String in need:
		for d: int in need[n][1]:
			jobs.append(["%s@%d" % [n, d], n, ps * float(need[n][0]) * 1.25, d, true])
	var hs: float = _heap_item()[3]
	for i in range(1, Cuts.HEAP_STAGES.size()):
		jobs.append(["body%d@1" % i, "body%d" % i, ps * hs, 1, true])
		jobs.append(["heap%d@1" % i, "heap%d" % i, ps * hs, 1, true])
	var images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		var j: Array = jobs[i]
		var img := Art.image(j[1], j[2], j[3], j[4])
		lock.lock()
		images[j[0]] = img
		lock.unlock()
	var task := WorkerThreadPool.add_group_task(work, jobs.size(), -1, false, "nest art")
	while not WorkerThreadPool.is_group_task_completed(task):
		if not is_inside_tree():
			WorkerThreadPool.wait_for_group_task_completion(task)
			return
		await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task)
	for key: String in images:
		_tex[key] = ImageTexture.create_from_image(images[key])
	_baking = false
	ready_art = true
	_redraw()
	if not _shown_once:
		_shown_once = true
		shown.emit()


# ---------------------------------------------------------------------- time
func _process(delta: float) -> void:
	if not ready_art:
		return
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	step += 1
	if reduced and _flights.is_empty():
		return
	_pic.queue_redraw()
	_fly.queue_redraw()


func _redraw() -> void:
	for n: CanvasItem in [_pic, words, _fly]:
		n.queue_redraw()


## Fades the picture in from the black page.
func fade_in(time: float) -> void:
	_fade = 0.0
	var tw := create_tween()
	tw.tween_method(_set_fade, 0.0, 1.0, time * (0.5 if reduced else 1.0))


func _set_fade(v: float) -> void:
	_fade = v
	for n: CanvasItem in [_pic, words, _fly]:
		n.modulate.a = v


## Lights an upgrade's things.
func light(uid: String) -> void:
	focus = uid
	_pic.queue_redraw()


## A rank was bought: its price leaves the heap (already shrunk to the Bones left)
## and the new thing jolts in where it lands.
func bought(uid: String, rank_index: int, price: int) -> void:
	var lands := step + (0 if reduced else FLIGHT)
	_arrive[uid] = [lands, rank_index]
	if not reduced:
		var to := heap_top()
		for s: Array in Cuts.SLOTS:
			if s[0] != uid:
				continue
			for it: Array in s[2]:
				if int(it[6]) == rank_index:
					to = Vector2(fx0 + float(it[1]), float(it[2]))
					break
		_flights.append([heap_top(), to, step + 1, clampi(2 + int(log(maxf(1.0, float(price))) / log(4.0)), 3, 8)])
	_redraw()


# ---------------------------------------------------------------------- drawing
func _draw_pic() -> void:
	_pic.draw_rect(Rect2(-half - 20.0, -20.0, half * 2.0 + 40.0, 760.0), MenuArt.INK_COLOR)
	if not ready_art:
		return
	var began := Time.get_ticks_usec()
	_pic.draw_texture_rect(_tex["section@0"], Rect2(fx0, 0.0, Cuts.FW, 720.0), false)
	for s: Array in Cuts.SLOTS:
		var uid: String = s[0]
		if uid == "heap":
			_draw_heap(s[2][0])
			continue
		var r := Nest.rank(uid) if Nest.UPGRADES.has(uid) else 0
		for k in (s[2] as Array).size():
			_draw_item(uid, k, s[2][k], r)
	_pic.draw_set_transform(Vector2.ZERO)
	draw_usec = Time.get_ticks_usec() - began


func _draw_item(uid: String, k: int, it: Array, r: int) -> void:
	var rank_k: int = it[6]
	var bought := rank_k < 0 or rank_k < r
	var arriving := false
	var j := 99
	if _arrive.has(uid) and int(_arrive[uid][1]) == rank_k:
		j = step - int(_arrive[uid][0])
		arriving = j < 0
	if arriving:
		bought = false
	var dim := 1
	if rank_k >= 0:
		if bought:
			dim = 0 if focus == uid or j < 6 else 1
		else:
			dim = 2 if focus == uid or arriving else 3
	var name: String = it[0]
	var alive := bought and not reduced
	if Cuts.FRAMES.has(name):
		var frames: Array = Cuts.FRAMES[name][0]
		var hold: int = Cuts.FRAMES[name][1]
		name = frames[0]
		if alive:
			name = frames[((step + k * 5 + uid.length() * 3) / hold) % frames.size()]
	var pos := Vector2(fx0 + float(it[1]), float(it[2]))
	var rot := deg_to_rad(float(it[4]))
	var flip: bool = it[5]
	var path: String = it[7]
	if alive and path != "":
		var g := _along(path, float(it[8]) * float(_lens[path]) + step * float(PACE.get(path, 3.0)))
		pos = Vector2(fx0, 0.0) + g[0]
		var a: float = g[1]
		flip = cos(a) < -0.2
		rot = a - PI if flip else a
	var sc: float = it[3]
	if j >= 0 and j < JOLT.size() and not reduced:
		sc *= float(JOLT[j])
	var key := "%s@%d" % [name, dim]
	if not _tex.has(key):
		return
	var b := Art.box(name)
	_pic.draw_set_transform(pos, rot, Vector2(-sc if flip else sc, sc))
	_pic.draw_texture_rect(_tex[key], Rect2(b.position - Vector2(50.0, 50.0), b.size), false)


## A point and heading `d` units along a path, there and back.
func _along(path: String, d: float) -> Array:
	var pts: PackedVector2Array = _paths[path]
	var l: float = _lens[path]
	var u := fposmod(d, 2.0 * l)
	var back := u > l
	var at := 2.0 * l - u if back else u
	var i := 0
	while i < pts.size() - 2 and at > pts[i].distance_to(pts[i + 1]):
		at -= pts[i].distance_to(pts[i + 1])
		i += 1
	var a := pts[i]
	var b := pts[i + 1]
	var t := clampf(at / maxf(0.001, a.distance_to(b)), 0.0, 1.0)
	var heading := (b - a) * (-1.0 if back else 1.0)
	return [a.lerp(b, t), heading.angle()]


func _draw_heap(it: Array) -> void:
	var st := heap_stage()
	if st == 0:
		return
	var pos := Vector2(fx0 + float(it[1]), float(it[2]))
	var sc: float = it[3]
	_pic.draw_set_transform(pos, 0.0, Vector2(sc, sc))
	for name in ["body%d" % st] + range(1, st + 1).map(func(i: int) -> String: return "heap%d" % i):
		var b := Art.box(name)
		_pic.draw_texture_rect(_tex["%s@1" % name], Rect2(b.position - Vector2(50.0, 50.0), b.size), false)


func _draw_fly() -> void:
	if not ready_art or _flights.is_empty():
		return
	var tex: Texture2D = _tex["flybone@0"]
	var b := Art.box("flybone")
	var keep: Array = []
	for f: Array in _flights:
		var from: Vector2 = f[0]
		var to: Vector2 = f[1]
		var n: int = f[3]
		var j := step - int(f[2])
		var live := false
		for i in n:
			var t := (float(j) - i * 0.35 + 1.0) / float(FLIGHT)
			if t <= 0.0 or t >= 1.0:
				live = live or t <= 0.0
				continue
			live = true
			var lift := Vector2(0.0, -minf(160.0, from.distance_to(to) * 0.45))
			var mid := from.lerp(to, 0.5) + lift + Vector2((i - n * 0.5) * 9.0, 0.0)
			var p := from.lerp(mid, t).lerp(mid.lerp(to, t), t)
			_fly.draw_set_transform(p, float(step) * 1.1 + i * 0.9, Vector2(BONE_S, BONE_S))
			_fly.draw_texture_rect(tex, Rect2(b.position - Vector2(50.0, 50.0), b.size), false)
		if live:
			keep.append(f)
	_fly.draw_set_transform(Vector2.ZERO)
	_flights = keep


## The Bones mark beside a number in the words.
func draw_bone_mark(on: CanvasItem, at: Vector2, s: float, tint := Color.WHITE) -> void:
	if not ready_art:
		return
	var b := Art.box("flybone")
	on.draw_set_transform(at, deg_to_rad(-40.0), Vector2(s, s))
	on.draw_texture_rect(_tex["flybone@0"], Rect2(b.position - Vector2(50.0, 50.0), b.size), false, tint)
	on.draw_set_transform(Vector2.ZERO)
