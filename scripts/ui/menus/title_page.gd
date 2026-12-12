## The title's picture (title.gd lays the words over it), all at 12 drawings a second:
## a cratered moon; against it a bare tree on the hill with the Hanged King in it
## (crownless, swaying on his rope, blood dropping from his feet), crows on its
## branches and more circling slowly; the church at the moon’s left limb, its
## bronze bell swinging in the pointed opening, struck when Play
## is chosen; below, a hill of carved rats with red eyes opening in the
## dark, rats creeping up its ridge into the moonlight, and the crowned Lead Rat on
## the top.
## look() turns the pile toward a menu entry: heads come round in a ripple from the
## menu outward and red eyes open in the dark. scatter() (Play) sends every crow up
## and away while the Transition's swarm crosses the screen.
##
## Page units: 720 to the screen's height, x = 0 at its middle (half = 360 * w / h).
## The pieces are cut in menu_cuts.gd and printed by MenuArt on the worker pool;
## the heap's drawings share one atlas so the 2600 rats are one batch.
extends Node2D

const MenuArt := preload("res://scripts/ui/menus/menu_art.gd")

signal shown

const STEP := 1.0 / 12.0
const CITY_CX := 572.0
const CITY_Y := 28.0
const CITY_S := 0.62
const STEEPLE := Vector2(-282.0, 218.0)
const MOON_Y := 256.0
const MOON_SCALE := 1.3
const PEAK_DX := 44.0
const PEAK_Y := 420.0
const BOTTOM := 770.0
## Axle in the pointed window of the left church (menus.py city).
const BELLS := [[STEEPLE.x, STEEPLE.y + (246.0 - CITY_Y) * CITY_S, 0.0, 1.0]]
const BELL_S := 1.05 * CITY_S
const BELL_SWING := 11.0
## The rope, tied at the end of the headstock's lever (title_cuts.py BELL_TIE), hangs
## out over the belfry's sill, in ink.
const BELL_TIE := Vector2(30.0, -3.0)
const BELL_ROPE := 94.0 * CITY_S
## The Rat King, low and crouched on the peak, cut as a woodcut figure with its eye
## taken by the stone (lean_cuts.gd, docs/work/menus/telling/src/telling.py): his scale,
## and the point on the ground between its planted paws.
const LEAD_S := 1.31
const LEAD_FEET := Vector2(74, 116)
const SEAT := 10.0
## His tail is a drawing of its own under him: lean_tail0 at rest; a flick
## (TAIL_FLICK, one drawing each) every TAIL_EVERY drawings, and lashing while he hisses.
const TAIL_FLICK := [1, 2, 3, 2, 1]
const TAIL_LASH := [2, 3, 1, 3]
const TAIL_EVERY := 70
## A slow breath. On every third rise the ear flicks and the nose tests the air.
const BREATH := ["", "", "", "", "", "m", "m", "m", "m", "b", "b", "b", "b", "b", "b", "m", "m", "m", "m", "", "", "", "", ""]
const GLANCE_EVERY := 132
const GLANCE := 20
## The heap's drawings, in the atlas's order; each at the four dims.
const HEAP := ["climb0", "climb1", "climb2", "climb3", "peer", "snarl", "glare", "eyes_half", "eyes_open"]
const PEER := 4
const EYES_HALF := 7
const EYES_OPEN := 8
const HEAP_PX := 0.55
const RATS := 2600
const RATS_REDUCED := 1300
## The great ones in front: piece, x / half, y, scale, rotation, dim at rest.
const FRONT := [["snarl", -0.22, 706.0, 1.05, -8.0, 2], ["glare", 0.30, 712.0, 1.0, 4.0, 3], ["peer", 0.74, 700.0, 1.15, -4.0, 2]]
## The ridge: (fraction of the way, y) left of the peak and right of it.
const LEFT := [[0.0, 676.0], [0.1, 660.0], [0.28, 632.0], [0.42, 600.0], [0.56, 558.0], [0.68, 514.0], [0.78, 476.0], [0.87, 448.0], [0.95, 430.0], [1.0, PEAK_Y]]
const RIGHT := [[0.06, 425.0], [0.18, 437.0], [0.34, 452.0], [0.55, 468.0], [0.8, 486.0], [1.0, 496.0]]
## The Rat King is one print a drawing (telling.py): his head turned toward each menu
## word in turn (lean_0 .. lean_3, at -4, -9, -14 and -19 degrees), each at rest,
## breathing ("b") and hissing ("h").
const LEAD_TURNS := 4
## A climber's shuffle forward and its rock, by drawing.
const GO := [0.0, 4.0, 8.0, 3.0]
const ROCK := [0.0, -3.0, 2.0, -1.0]
## The tree: its foot right of the peak; the King's rope and the crows' perches from
## its foot (title_cuts.py TREE_ROPE and perches(): x, y, the crow's scale, its drawing
## (0 hunched, 2 mantled over the bough), 1 if it faces +x).
const TREE_DX := 176.0
const TREE_ROPE := Vector2(-292, -326)
const PERCHES := [[-223, -327.2, 0.95, 0, 0], [-101, -291.4, 0.8, 0, 1], [94, -248.5, 0.94, 0, 0]]
const CROW_S := 0.62
## A hunched crow caws for five drawings in every this many.
const CAW_EVERY := 90
const KING_S := 1.0
## The King's feet below his rope, in the piece's units.
const KING_FEET := 280.0
## The King swaying on his rope, degrees by drawing (each held three).
const SWAY := [0.0, 0.5, 0.9, 1.1, 0.9, 0.5, 0.0, -0.5, -0.9, -1.1, -0.9, -0.5]
## A drop from his feet: how far it has fallen, by drawing.
const DROP := [2.0, 9.0, 22.0, 42.0, 70.0]
const DROP_EVERY := 23
## Crows circling at rest: x from the moon's middle, y, radii, drawings a turn, phase, scale.
const CIRCLING := [[-110.0, 91.0, 231.0, 51.0, 197, 1.0, 0.48],
	[267.0, 126.0, 152.0, 74.0, 173, 2.85, 0.61],
	[-68.0, 57.0, 217.0, 35.0, 218, 1.45, 0.34],
	[191.0, 194.0, 201.0, 59.0, 211, 0.82, 0.40]]
# Two drives, a partial recovery and a glide. The wrist leads the outer feathers.
const WING := [0, 1, 2, 3, 4, 5, 0, 1, 2, 3, 4, 5, 0, 1, 1, 1, 1, 1, 1]
const LIFT := [1.0, 0.0, -1.5, -2.0, -0.5, 1.0]
## Rats creeping up the ridge into the moonlight: how many, drawings for the whole way.
const CREEPERS := 7
const CREEP_DRAWINGS := 1040
## The hill's pace (TITLE2, the user: "too fast, slow it down"): drawings a climber holds
## each of its four, a creeper each step of its gallop, a front rat each twitch; how far
## the heave rolls on in a drawing (radians); every how many drawings eyes open by
## themselves. Still at 12 drawings a second; the creepers, eyes and twitches half as fast
## as before, the climbers' shuffle and the heave slower still (a third), as the dense
## hill shimmers at any pace.
const CLIMB_HOLD := 6
const CREEP_HOLD := 6
const TWITCH_HOLD := 2
const HEAVE_RATE := 0.18
const EYES_EVERY := 2

var half := 640.0
var cx := 170.0
var peak := Vector2.ZERO
var foot := Vector2.ZERO           # the tree's
var reduced := false
var fewer := false
var step := 0
var ready_art := false
var scatter_step := -1             # the drawing Play sent the crows up, or -1
var draw_usec := 0                 # the heap's last drawing, for the film
var words: Node2D                  # title.gd draws the menu on it, under the hill

var _ridge := PackedVector2Array()
var _acc := 0.0
var _tex := {}
var _atlas: Texture2D
var _cells: Array[Rect2] = []
var _cell_px := 1.0
var _sky: Node2D
var _bells: Node2D
var _tree: Node2D
var _pile: Node2D
var _lead: Node2D
var _fade := 0.0
var _lead_turn := 0
var _hiss_until := -1
var _rng := RandomNumberGenerator.new()
var _baking := false
var _shown_once := false
var _creep: Array = []             # [side (-1 left, 1 right), phase, scale, frame phase]
var _flee: Array = []              # [from, velocity, scale, phase] once scattered

# the heap, sorted by y
var _x := PackedFloat32Array()
var _y := PackedFloat32Array()
var _s := PackedFloat32Array()
var _rot := PackedFloat32Array()
var _u := PackedFloat32Array()
var _dim := PackedByteArray()
var _kind := PackedByteArray()      # 0 climbing, PEER rearing at rest
var _look := PackedByteArray()      # the pose it turns to: PEER, 5 snarl, 6 glare
var _right := PackedByteArray()     # 1 faces +x at rest
var _phase := PackedByteArray()
var _look_from := PackedInt32Array()
var _look_to := PackedInt32Array()
var _eye_from := PackedInt32Array()
var _eye_to := PackedInt32Array()
var _front_look_from := PackedInt32Array([1 << 30, 1 << 30, 1 << 30])
var _front_look_to := PackedInt32Array([0, 0, 0])


func _ready() -> void:
	_rng.seed = 7
	_sky = _layer("Sky", _draw_sky)
	_bells = _layer("Bells", _draw_bells)
	_tree = _layer("Tree", _draw_tree)
	words = _layer("Words", Callable())
	_pile = _layer("Pile", _draw_pile)
	_lead = _layer("Lead", _draw_lead)
	for n: CanvasItem in [_sky, _bells, _tree, words, _pile, _lead]:
		n.modulate.a = 0.0
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var r := RandomNumberGenerator.new()
	r.seed = 31
	for i in CREEPERS:
		_creep.append([-1 if i % 3 != 1 else 1, float(i) / float(CREEPERS) + r.randf_range(-0.02, 0.02), r.randf_range(0.55, 0.7), r.randi() % 4])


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
	# Keep the illuminated edge of the nave clear of the title at 16:10.
	cx = 184.0 + (half - 640.0) * (0.55 if half >= 640.0 else -0.5)
	peak = Vector2(cx + PEAK_DX, PEAK_Y)
	_ridge = PackedVector2Array()
	var px := cx + PEAK_DX
	for p: Array in LEFT:
		_ridge.append(Vector2(-half - 60.0 + (px + half + 60.0) * float(p[0]), p[1]))
	for p: Array in RIGHT:
		_ridge.append(Vector2(px + (half + 60.0 - px) * float(p[0]), p[1]))
	foot = Vector2(cx + TREE_DX, ridge_y(cx + TREE_DX) + 14.0)
	_bake()


func ridge_y(x: float) -> float:
	for i in _ridge.size() - 1:
		var a := _ridge[i]
		var b := _ridge[i + 1]
		if x >= a.x and x <= b.x:
			var t := (x - a.x) / maxf(0.001, b.x - a.x)
			return lerpf(a.y, b.y, 0.5 - 0.5 * cos(PI * t))
	return _ridge[_ridge.size() - 1].y if x > 0.0 else _ridge[0].y


func rope() -> Vector2:
	return foot + TREE_ROPE


# ---------------------------------------------------------------------- printing
func _bake() -> void:
	if _baking:
		return
	_baking = true
	ready_art = false
	var ps := Woodcut.pixel_scale(self)
	var jobs: Array = [
		["moon", "moon", ps * MOON_SCALE, 0, false],
		["city", "city", ps * CITY_S, 1, false],
		["bell", "bell", ps * BELL_S * 1.5, 0, true],
		["bell_struck", "bell_struck", ps * BELL_S * 1.5, 0, true],
		["tree", "tree", ps * 1.0, 0, true],
		["king", "king", ps * KING_S * 1.2, 0, true],
	]
	for k in LEAD_TURNS:
		for sfx in ["", "m", "b", "s", "h"]:
			var n := "lean_%d%s" % [k, sfx]
			jobs.append([n, n, ps * LEAD_S * 1.15, 0, true])
	for k in 4:
		jobs.append(["lean_tail%d" % k, "lean_tail%d" % k, ps * LEAD_S * 1.15, 0, true])
	for n in ["crow_perch0", "crow_perch1", "crow_perch2"]:
		jobs.append([n, n, ps * CROW_S * 1.4, 0, true])
	for k in 6:
		jobs.append(["raven%d" % k, "raven%d" % k, ps * 0.84, 0, true])
	for k in 4:
		jobs.append(["creep%d" % k, "climb%d" % k, ps * 0.8, 2, true])
	for f: Array in FRONT:
		for d in [1, int(f[5])]:
			jobs.append(["front_%s_%d" % [f[0], d], f[0], ps * float(f[3]) * 1.8, d, true])
	_cell_px = ps * HEAP_PX
	var heap_images := []
	heap_images.resize(HEAP.size() * 4)
	var images := {}
	var lock := Mutex.new()
	var work := func(i: int) -> void:
		var img: Image
		var key := ""
		if i < jobs.size():
			var j: Array = jobs[i]
			img = MenuArt.image(j[1], j[2], j[3], j[4])
			key = j[0]
		else:
			var k := i - jobs.size()
			img = MenuArt.image(HEAP[k / 4], _cell_px, k % 4, false)
			key = "heap%d" % k
		lock.lock()
		images[key] = img
		lock.unlock()
	var count := RATS_REDUCED if fewer else RATS
	var heap_task := WorkerThreadPool.add_task(_make_heap.bind(count))
	var task := WorkerThreadPool.add_group_task(work, jobs.size() + HEAP.size() * 4, -1, false, "title art")
	while not WorkerThreadPool.is_group_task_completed(task) or not WorkerThreadPool.is_task_completed(heap_task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_group_task_completion(task)
	WorkerThreadPool.wait_for_task_completion(heap_task)
	for k in HEAP.size() * 4:
		heap_images[k] = images["heap%d" % k]
	var atlas_task := WorkerThreadPool.add_task(_make_atlas.bind(heap_images, images))
	while not WorkerThreadPool.is_task_completed(atlas_task):
		await get_tree().process_frame
	WorkerThreadPool.wait_for_task_completion(atlas_task)
	for key: String in images:
		if key.begins_with("heap"):
			continue
		_tex[key] = ImageTexture.create_from_image(images[key])
	_atlas = ImageTexture.create_from_image(images["atlas"])
	_tex.erase("atlas")
	_baking = false
	ready_art = true
	_redraw_all()
	if not _shown_once:
		_shown_once = true
		shown.emit()


## The heap's drawings in one image, each in its cell with room round it for the mipmaps.
func _make_atlas(heap_images: Array, out: Dictionary) -> void:
	var w := 0
	for img: Image in heap_images:
		w = maxi(w, maxi(img.get_width(), img.get_height()))
	var pad := 8
	var cell := w + pad * 2
	var cols := 6
	var rows := ceili(heap_images.size() / float(cols))
	var atlas := Image.create_empty(cell * cols, cell * rows, false, Image.FORMAT_RGBA8)
	var cells: Array[Rect2] = []
	for k in heap_images.size():
		var img: Image = heap_images[k]
		img.convert(Image.FORMAT_RGBA8)
		var at := Vector2i((k % cols) * cell + pad, (k / cols) * cell + pad)
		atlas.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), at)
		cells.append(Rect2(Vector2(at), Vector2(img.get_size())))
	atlas.generate_mipmaps()
	out["atlas"] = atlas
	_cells = cells


func _make_heap(count: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var grid := {}
	var rats: Array = []
	var tries := 0
	while rats.size() < count and tries < count * 24:
		tries += 1
		var x := rng.randf_range(-half - 30.0, half + 30.0)
		var top := ridge_y(x)
		var under_jaw := 9.0 * (1.0 - smoothstep(18.0, 47.0, absf(x - (peak.x - 89.0))))
		var y := rng.randf_range(top - 4.0 + under_jaw, BOTTOM)
		var t := clampf((y - PEAK_Y) / (BOTTOM - PEAK_Y), 0.0, 1.0)
		var s := 0.13 + 0.42 * pow(t, 1.5)
		var g := Vector2i(floori(x / 20.0), floori(y / 10.0))
		var free := true
		for gx in range(g.x - 1, g.x + 2):
			for gy in range(g.y - 1, g.y + 2):
				for r: Vector3 in grid.get(Vector2i(gx, gy), []):
					if absf(r.x - x) < 12.0 * (s + r.z) and absf(r.y - y) < 5.6 * (s + r.z):
						free = false
						break
				if not free:
					break
			if not free:
				break
		if not free:
			continue
		var v := Vector3(x, y, s)
		rats.append(v)
		if not grid.has(g):
			grid[g] = []
		grid[g].append(v)
	rats.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y)
	var n := rats.size()
	_x.resize(n); _y.resize(n); _s.resize(n); _rot.resize(n); _u.resize(n); _dim.resize(n)
	_kind.resize(n); _look.resize(n); _right.resize(n); _phase.resize(n)
	_look_from.resize(n); _look_to.resize(n); _eye_from.resize(n); _eye_to.resize(n)
	var moon_r := 188.0 * MOON_SCALE * 0.8
	for i in n:
		var r: Vector3 = rats[i]
		_x[i] = r.x
		_y[i] = r.y
		_s[i] = r.z
		_u[i] = clampf((BOTTOM - r.y) / (BOTTOM - PEAK_Y), 0.0, 1.0)
		var under := r.y - ridge_y(r.x)
		var d := 3 if rng.randf() < 0.8 else 2
		if under < 12.0:
			d = 1 if absf(r.x - peak.x) > moon_r else 2
		elif r.y > 700.0 and rng.randf() < 0.25:
			d = 2
		_dim[i] = d
		var slope := atan2(ridge_y(r.x + 10.0) - ridge_y(r.x - 10.0), 20.0)
		var right := r.x < peak.x
		_right[i] = 1 if right else 0
		_rot[i] = slope * 0.8 + deg_to_rad(rng.randf_range(-14.0, 14.0) - (12.0 if right else -12.0))
		_kind[i] = PEER if rng.randi() % 8 == 6 else 0
		var lk := rng.randf()
		_look[i] = PEER if lk < 0.5 else (5 if lk < 0.8 else 6)
		_phase[i] = rng.randi() % 8
		_look_from[i] = 1 << 30
		_look_to[i] = 0
		_eye_from[i] = 1 << 30
		_eye_to[i] = 0
		if d == 3 and rng.randf() < 0.07:
			_eye_from[i] = -rng.randi_range(0, 40)
			_eye_to[i] = rng.randi_range(20, 90)


# ---------------------------------------------------------------------- time
func _process(delta: float) -> void:
	if not ready_art:
		return
	_acc += delta
	if _acc < STEP:
		return
	_acc = fmod(_acc, STEP)
	step += 1
	if reduced:
		if step % 12 == 0:
			_pile.queue_redraw()
		if scatter_step >= 0:
			_tree.queue_redraw()
		return
	# A few eyes open in the dark by themselves, slowly.
	var n := _x.size()
	if n > 0 and not fewer and step % EYES_EVERY == 0:
		for k in 3:
			var i := _rng.randi() % n
			if _dim[i] == 3 and step > _eye_to[i]:
				_eye_from[i] = step
				_eye_to[i] = step + _rng.randi_range(28, 88)
	_pile.queue_redraw()
	_bells.queue_redraw()
	_tree.queue_redraw()
	_lead.queue_redraw()


func _redraw_all() -> void:
	for n: CanvasItem in [_sky, _bells, _tree, words, _pile, _lead]:
		n.queue_redraw()


## Fades the picture in from the black page: the eyes first, then the rest.
func fade_in(time: float, wait := 0.6) -> void:
	var eyes := 0
	for i in _x.size():
		if _dim[i] == 3 and eyes < 90 and (i * 7919) % 19 == 0:
			_eye_from[i] = step + 1 + (i % 6)
			_eye_to[i] = step + 30 + (i % 30)
			eyes += 1
	_pile.modulate.a = 1.0
	_fade = 0.0
	var tw := create_tween()
	if reduced:
		tw.tween_method(_set_fade, 0.0, 1.0, time * 0.5)
	else:
		if wait > 0.0:
			tw.tween_interval(wait)
		tw.tween_method(_set_fade, 0.0, 1.0, time)


func _set_fade(v: float) -> void:
	_fade = v
	for n: CanvasItem in [_sky, _bells, _tree, words, _lead]:
		n.modulate.a = v
	_pile.queue_redraw()


## Turns the pile toward the menu entry `index` standing at page point `at`.
func look(index: int, at: Vector2) -> void:
	_lead_turn = clampi(index, 0, LEAD_TURNS - 1)
	_hiss_until = step + (0 if reduced else 2)
	var salt := index * 131 + step
	for i in _x.size():
		var d := Vector2(_x[i], _y[i]).distance_to(at)
		var chance := lerpf(0.5, 0.16, clampf(d / 900.0, 0.0, 1.0))
		if posmod((i * 2654435761 + salt * 40503) >> 7, 1000) >= int(chance * 1000.0):
			continue
		var delay := 0 if reduced else 2 + int(d / 48.0) + (i % 2) * 2
		var from := step + delay
		var hold := 28 + posmod(i * 37 + salt, 60)
		if _dim[i] == 3:
			_eye_from[i] = mini(_eye_from[i], from) if step < _eye_to[i] else from
			_eye_to[i] = maxi(_eye_to[i], from + hold)
		else:
			_look_from[i] = mini(_look_from[i], from) if step < _look_to[i] else from
			_look_to[i] = maxi(_look_to[i], from + hold)
	for k in FRONT.size():
		var fx: float = float(FRONT[k][1]) * half
		var d := Vector2(fx, float(FRONT[k][2])).distance_to(at)
		var from := step + (0 if reduced else 3 + int(d / 48.0))
		if (index + k) % 2 == 0 or index == 0:
			_front_look_from[k] = from
			_front_look_to[k] = from + 40 + 12 * k
	_lead.queue_redraw()
	_pile.queue_redraw()


## Play: every crow goes up and away, the Lead Rat hisses and every eye opens.
func scatter() -> void:
	if scatter_step >= 0:
		return
	scatter_step = step
	_hiss_until = step + 8
	_flee.clear()
	var r := RandomNumberGenerator.new()
	r.seed = 99
	for p: Array in PERCHES:
		var at := foot + Vector2(float(p[0]), float(p[1]))
		var v := Vector2(r.randf_range(-3.0, 9.0), r.randf_range(-15.0, -9.0))
		_flee.append([at - Vector2(0.0, 10.0), v, float(p[2]) * CROW_S * 1.25, r.randi() % 4])
	for c: Array in CIRCLING:
		var at := _circle_at(c, step)
		var v := (at - Vector2(cx, MOON_Y)).normalized() * 10.0 + Vector2(6.0, -10.0)
		_flee.append([at, v, float(c[6]), r.randi() % 4])
	# The swarm carries them over its black: hand them to the Transition.
	var t := get_node_or_null("/root/Transition")
	if t != null and t.has_method("crows") and not reduced:
		var g := get_global_transform()
		var k := g.get_scale().x
		var birds: Array = []
		for f: Array in _flee:
			birds.append([g * (f[0] as Vector2), float(f[2]) * k])
		t.call("crows", birds)
		_flee.clear()
	for i in _x.size():
		if _dim[i] == 3 and i % 3 == 0:
			_eye_from[i] = step + 1
			_eye_to[i] = step + 60
	_redraw_all()


func _circle_at(c: Array, at_step: int) -> Vector2:
	var a := TAU * float(at_step + int(float(c[5]) * 40.0)) / float(c[4])
	return Vector2(cx + float(c[0]) + cos(a) * float(c[2]), float(c[1]) + sin(a) * float(c[3]))


# ---------------------------------------------------------------------- drawing
func _heave(x: float, u: float) -> float:
	if reduced:
		return 0.0
	return 3.2 * sin(x * 0.011 - float(step) * HEAVE_RATE) * (0.3 + u)


func _draw_sky() -> void:
	_sky.draw_rect(Rect2(-half - 20.0, -20.0, half * 2.0 + 40.0, 780.0), MenuArt.INK_COLOR)
	if not ready_art:
		return
	var m: Texture2D = _tex["moon"]
	var mb := MenuArt.box("moon")
	_sky.draw_texture_rect(m, Rect2(Vector2(cx, MOON_Y) - mb.size * 0.5 * MOON_SCALE, mb.size * MOON_SCALE), false)
	var c: Texture2D = _tex["city"]
	var cb := MenuArt.box("city")
	_sky.draw_texture_rect(c, Rect2(Vector2(cx, 0) + STEEPLE - Vector2((CITY_CX - 302.0) * CITY_S, 0), cb.size * CITY_S), false)


func _draw_bells() -> void:
	if not ready_art:
		return
	# Struck when Play is chosen: the clapper thrown against the bow.
	var piece := "bell_struck" if scatter_step >= 0 else "bell"
	var t: Texture2D = _tex[piece]
	var b := MenuArt.box(piece)
	for bell: Array in BELLS:
		var face: float = bell[3]
		var swing := 0.0 if reduced else deg_to_rad(BELL_SWING) * sin(float(step) * TAU / 22.0 + float(bell[2]))
		var pivot := Vector2(cx + float(bell[0]), bell[1])
		# the bell rope, in ink: tied at the lever's end, hanging out over the sill
		var tie := pivot + Vector2(BELL_TIE.x * face, BELL_TIE.y).rotated(swing) * BELL_S
		var sway := -swing * 26.0
		var rope_pts := PackedVector2Array()
		var back := PackedVector2Array()
		for i in 9:
			var t2 := float(i) / 8.0
			var p := tie + Vector2(sway * t2 * t2 + 1.6 * sin(t2 * 5.0), t2 * BELL_ROPE)
			var wdt := lerpf(2.0, 1.4, t2) * CITY_S
			rope_pts.append(p + Vector2(wdt, 0.0))
			back.append(p - Vector2(wdt, 0.0))
		back.reverse()
		rope_pts.append_array(back)
		_bells.draw_colored_polygon(rope_pts, MenuArt.INK_COLOR)
		_bells.draw_set_transform(pivot, swing, Vector2(BELL_S * face, BELL_S))
		_bells.draw_texture_rect(t, b, false)
		_bells.draw_set_transform(Vector2.ZERO)


func _draw_tree() -> void:
	if not ready_art:
		return
	var tb := MenuArt.box("tree")
	_tree.draw_texture_rect(_tex["tree"], Rect2(foot + tb.position, tb.size), false)
	# the King, swaying
	var sway := 0.0 if reduced else deg_to_rad(float(SWAY[(step / 3) % SWAY.size()]))
	var kb := MenuArt.box("king")
	_tree.draw_set_transform(rope(), sway, Vector2(KING_S, KING_S))
	_tree.draw_texture_rect(_tex["king"], kb, false)
	_tree.draw_set_transform(Vector2.ZERO)
	# blood dropping from his feet
	if not reduced and scatter_step < 0:
		var j := step % DROP_EVERY
		var feet := rope() + Vector2(0.0, KING_FEET * KING_S).rotated(sway)
		if j < DROP.size():
			var d := feet + Vector2(0.0, float(DROP[j]))
			if d.y < ridge_y(d.x) + 2.0:
				var l := 3.0 + 2.0 * j
				_tree.draw_colored_polygon(PackedVector2Array([d + Vector2(0.0, -l), d + Vector2(1.9, 0.0), d + Vector2(1.2, 2.2), d + Vector2(-1.2, 2.2), d + Vector2(-1.9, 0.0)]), MenuArt.RED_COLOR)
	# the crows: perched and circling at rest, fleeing once Play is pressed
	var pb := MenuArt.box("crow_perch0")
	var fb := MenuArt.box("raven0")
	if scatter_step < 0:
		for i in PERCHES.size():
			var p: Array = PERCHES[i]
			var at := foot + Vector2(float(p[0]), float(p[1]))
			var pose := int(p[3])
			# a hunched one caws now and then: thrown forward, the beak wide
			if pose == 0 and not reduced and (step + i * 37) % CAW_EVERY < 5:
				pose = 1
			var flip := int(p[4]) == 1
			var s: float = float(p[2]) * CROW_S
			_tree.draw_set_transform(at, 0.0, Vector2(-s if flip else s, s))
			_tree.draw_texture_rect(_tex["crow_perch%d" % pose], Rect2(pb.position - Vector2(0.0, 26.0), pb.size), false)
		for c: Array in CIRCLING:
			var at := _circle_at(c, 0 if reduced else step)
			var ahead := _circle_at(c, (0 if reduced else step) + 2)
			var direction := ahead - at
			var turn := clampf(direction.x / maxf(direction.length(), 0.01), -1.0, 1.0)
			var ph := (step + int(float(c[5]) * 10.0)) % WING.size()
			var pose: int = 0 if reduced else WING[ph]
			var s: float = c[6]
			var facing := -1.0 if turn > 0.0 else 1.0
			var pitch := clampf(-direction.normalized().y * facing, -0.46, 0.46)
			at.y += LIFT[pose] * s
			_tree.draw_set_transform(at, pitch, Vector2(facing * s * (0.36 + absf(turn) * 0.64), s))
			_tree.draw_texture_rect(_tex["raven%d" % pose], fb, false)
	else:
		var j := float(step - scatter_step) if not reduced else 0.0
		for f: Array in _flee:
			var v: Vector2 = f[1]
			var at: Vector2 = f[0] + v * j + Vector2(2.0, -1.6) * j * j
			var heading := (v + Vector2(4.0, -3.2) * j).angle()
			var s: float = f[2]
			_tree.draw_set_transform(at, heading, Vector2(-s, s))
			_tree.draw_texture_rect(_tex["raven%d" % ((int(f[3]) + int(j)) % 6)], fb, false)
	_tree.draw_set_transform(Vector2.ZERO)


func _draw_pile() -> void:
	if not ready_art:
		return
	var began := Time.get_ticks_usec()
	var pts := PackedVector2Array()
	var x := -half - 60.0
	var reach := half + 64.0
	while x <= reach:
		var ry := ridge_y(x)
		pts.append(Vector2(x, ry + 6.0 + _heave(x, clampf((BOTTOM - ry) / (BOTTOM - PEAK_Y), 0.0, 1.0))))
		x += 24.0
	pts.append(Vector2(reach, 900.0))
	pts.append(Vector2(-half - 60.0, 900.0))
	_pile.draw_colored_polygon(pts, MenuArt.INK_COLOR)
	var fade := Color(1, 1, 1, _fade)
	var lit := Color(1, 1, 1, 1)
	var rest := Rect2(-65, -65, 130, 130)
	var surging := scatter_step >= 0
	var n := _x.size()
	for i in n:
		var s := _s[i]
		var px := _x[i]
		var py := _y[i] + _heave(px, _u[i])
		var looking := step >= _look_from[i] and step < _look_to[i]
		var cell := 0
		var flip := _right[i] == 0
		var rot := _rot[i]
		var sc := s
		if looking:
			cell = int(_look[i]) * 4 + 1
			flip = true
			rot *= 0.3
			if _look[i] != PEER:
				sc = s * 0.62
				py -= 12.0 * s
		else:
			var f := 0
			if not reduced:
				f = ((step / (CLIMB_HOLD / 2) if surging else step / CLIMB_HOLD) + _phase[i]) % 4
			var k := PEER if _kind[i] == PEER else f
			cell = k * 4 + _dim[i]
			if k != PEER and not reduced:
				var go: float = GO[f] * s
				var dir := Vector2.from_angle(rot) * (1.0 if _right[i] == 1 else -1.0)
				px += dir.x * go
				py += dir.y * go
				rot += deg_to_rad(ROCK[f])
		_pile.draw_set_transform(Vector2(px, py), rot, Vector2(-sc if flip else sc, sc))
		_pile.draw_texture_rect_region(_atlas, rest, _cells[cell], lit if looking else fade)
		var eyes := step >= _eye_from[i] and step < _eye_to[i]
		if eyes:
			var e := EYES_HALF if step < _eye_from[i] + 2 or step >= _eye_to[i] - 2 else EYES_OPEN
			var ex := px + (22.0 if _right[i] == 1 else -22.0) * s
			_pile.draw_set_transform(Vector2(ex, py - 4.0 * s), 0.0, Vector2(s * 0.8, s * 0.8))
			_pile.draw_texture_rect_region(_atlas, rest, _cells[e * 4], lit)
	_pile.draw_set_transform(Vector2.ZERO)
	_draw_creepers(fade)
	for k in FRONT.size():
		var f: Array = FRONT[k]
		var fx: float = float(f[1]) * half
		var fy: float = float(f[2]) + _heave(fx, 0.0)
		var on := (step >= _front_look_from[k] and step < _front_look_to[k]) or surging
		var key := "front_%s_%d" % [f[0], 1 if on else int(f[5])]
		var tw := 0.0 if reduced or not on else deg_to_rad([0.0, 2.0, -1.0, 1.0][(step / TWITCH_HOLD) % 4])
		_pile.draw_set_transform(Vector2(fx, fy), deg_to_rad(float(f[4])) + tw, Vector2(-float(f[3]), float(f[3])))
		_pile.draw_texture_rect(_tex[key], rest, false, lit if on else fade)
	_pile.draw_set_transform(Vector2.ZERO)
	draw_usec = Time.get_ticks_usec() - began


## Rats creeping up the ridge toward the Lead Rat, into the moon's light: from the
## moon's limbs, where they are dark on the dark, to his feet, where they slip behind
## him. One step of a slow gallop every CREEP_HOLD drawings.
func _draw_creepers(tint: Color) -> void:
	var b := MenuArt.box("climb0")
	for c: Array in _creep:
		var side: int = c[0]
		var u := fposmod(float(c[1]) + (0.0 if reduced else float(step) / float(CREEP_DRAWINGS)), 1.0)
		var from := cx - 200.0 if side < 0 else cx + 210.0
		var to := peak.x - 44.0 if side < 0 else peak.x + 50.0
		var x := lerpf(from, to, u)
		# Dip beneath the King's chin before surfacing by his forepaws.
		var dip := 14.0 * (1.0 - smoothstep(13.0, 52.0, absf(x - (peak.x - 89.0))))
		var y := ridge_y(x) + 1.0 + dip + _heave(x, 1.0)
		var slope := atan2(ridge_y(x + 8.0) - ridge_y(x - 8.0), 16.0)
		var f := 0 if reduced else ((step / CREEP_HOLD) + int(c[3])) % 4
		var s: float = c[2]
		var right := side < 0
		_pile.draw_set_transform(Vector2(x, y), slope + deg_to_rad(ROCK[f] - (8.0 if right else -8.0)), Vector2(s if right else -s, s))
		_pile.draw_texture_rect(_tex["creep%d" % f], Rect2(b.position - Vector2(50.0, 74.0), b.size), false, tint)
	_pile.draw_set_transform(Vector2.ZERO)


func _draw_lead() -> void:
	if not ready_art:
		return
	# The front and rear paws straddle the peak. Plant them on the higher
	# screen Y of their two contacts, independent of the rippling swarm.
	var feet := Vector2(peak.x, maxf(ridge_y(peak.x - 41.0), ridge_y(peak.x + 55.0)) + SEAT)
	var sfx := ""
	var hissing := step < _hiss_until
	if hissing:
		sfx = "h"
	elif not reduced:
		sfx = BREATH[step % BREATH.size()]
		if step % (3 * BREATH.size()) in [35, 36, 37]:
			sfx = "s"
	var turn := _lead_turn
	if not reduced and not hissing and step % GLANCE_EVERY < GLANCE and step > GLANCE_EVERY:
		turn = mini(LEAD_TURNS - 1, _lead_turn + 2)
	var tail := 0
	if not reduced:
		if hissing or scatter_step >= 0:
			tail = TAIL_LASH[step % TAIL_LASH.size()]
		elif step % TAIL_EVERY < TAIL_FLICK.size():
			tail = TAIL_FLICK[step % TAIL_EVERY]
	# A broken contact shadow stays joined to the ridge when the swarm ebbs.
	_lead.draw_set_transform(feet, 0.0)
	_lead.draw_colored_polygon(PackedVector2Array([
		Vector2(-84, 5), Vector2(-64, -2), Vector2(-21, -4), Vector2(-30, -1),
		Vector2(39, -3), Vector2(68, -1), Vector2(90, 6), Vector2(54, 7),
		Vector2(31, 5), Vector2(13, 9), Vector2(-40, 6)
	]), MenuArt.INK_COLOR)
	_lead.draw_set_transform(feet, 0.0, Vector2(-LEAD_S, LEAD_S))
	for lead: String in ["lean_tail%d" % tail, "lean_%d%s" % [turn, sfx]]:
		var bb := MenuArt.box(lead)
		_lead.draw_texture_rect(_tex[lead], Rect2(bb.position - LEAD_FEET, bb.size), false)
	_lead.draw_set_transform(Vector2.ZERO)
