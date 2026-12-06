extends Control
## The moment an Abomination wakes. The street stops behind one black block, the
## emblem is struck on it, then the title, then the red. The print is held, red
## drops crawl down from the top of it, the block is torn across and the street is
## there again with the thing standing in it. Any key skips it.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const FPS := 12.0
const DROP := 0.17              # the block coming down
const STRIKE := 0.30            # the emblem
const RED := 0.62               # the red block
const BEAT := 1.75              # red again, slowly, over the finished print
const TEAR := 3.42              # the tear across the middle
const END := 3.78
const BOX := Rect2(-32, -32, 164, 164)
## On a page 720 high: where the emblem stands, and how far the rays may go up, down
## and to the sides. The words begin at 604; the torn edge ends at 20.
const CENTRE_Y := 312.0
const REACH := Vector3(268.0, 276.0, 560.0)
const RAYS := 34

## Abomination -> its plate, in the picker's motifs.
const PLATES := {
	"rat_wheel": [["wheel", 50, 50, 0.62], ["rat_top", 50, 4, 0.36, 90], ["rat_top", 83, 17, 0.36, 135], ["rat_top", 96, 50, 0.36, 180], ["rat_top", 83, 83, 0.36, 225],
		["rat_top", 50, 96, 0.36, 270], ["rat_top", 17, 83, 0.36, 315], ["rat_top", 4, 50, 0.36, 0], ["rat_top", 17, 17, 0.36, 45]],
	"hellmouth": [["hellmouth", 50, 46, 1.18], ["person", 50, 64, 0.24], ["person", 36, 66, 0.17, -14], ["person", 64, 66, 0.17, 14, true], ["rat_run", -14, 100, 0.34], ["rat_run", 114, 100, 0.34, 0, true]],
	"great_bubo": [["sores", 50, 48, 1.22], ["bladderman", -2, 66, 0.42, -10], ["bladderman", 102, 40, 0.36, 12, true]],
	"maw": [["sovereign", 50, 56, 1.24], ["crown", 51, 8, 0.27, 7]],
	"danse": [["mother", 50, 35, 0.96], ["young", -4, 100, 0.42, -6], ["young", 104, 100, 0.42, 6, true]],
	"foundry": [["bell", 50, 46, 1.0], ["young", 6, 84, 0.34, -10], ["grave", 6, 98, 0.34], ["young", 50, 88, 0.36, 0, true], ["grave", 50, 101, 0.36], ["young", 94, 84, 0.34, 10, true], ["grave", 94, 98, 0.34]],
	"clock": [["ring", 50, 50, 1.24], ["bone", 50, 32, 0.52, -45], ["bone", 64, 58, 0.44, 75], ["young", 50, 1, 0.3], ["young", 103, 50, 0.3, 0, true], ["young", 50, 98, 0.3, 0, true], ["young", -3, 50, 0.3]],
	"ship": [["ship", 50, 54, 0.94], ["rat_top", -6, 96, 0.3, 80], ["rat_top", 106, 96, 0.3, -80], ["caul", 10, 12, 0.32, -40], ["caul", 92, 12, 0.32, 30, true]],
	"drowned": [["greatlimb", 10, 45, 0.84, -6], ["greatlimb", 90, 45, 0.84, 6, true], ["godeye", 50, 50, 0.6], ["blackwater", 50, 95, 0.78], ["cultist", 50, 88, 0.36], ["cultist", 22, 92, 0.28], ["cultist", 78, 92, 0.28, 0, true]],
	"tide": [["wave_tide", 50, 50, 1.16], ["rat_run", 92, 84, 0.30, 6]],
	"rat_king": [["rat_top", 50, 8, 0.62, 0], ["rat_top", 80, 20, 0.62, 45], ["rat_top", 92, 50, 0.62, 90], ["rat_top", 80, 80, 0.62, 135], ["rat_top", 50, 92, 0.62, 180],
		["rat_top", 20, 80, 0.62, 225], ["rat_top", 8, 50, 0.62, 270], ["rat_top", 20, 20, 0.62, 315], ["crown", 50, 48, 0.44]],
	"great_crow": [["great_crow", 50, 44, 1.04], ["crow_up", 18, -20, 0.22, -10], ["crow_down", 96, -22, 0.16, 6, true], ["crow_up", 116, 74, 0.2, 4, true],
		["crow_down", -16, 74, 0.22, -4]],
}

signal done

var _t := -1.0
var _title := ""
var _task := -1
var _cut := {}
var _plate: Texture2D
var _glory: Array[Texture2D] = []
var _words: Texture2D
var _words_box := Rect2()
var _halves: Array[Control] = []
var _struck := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 60
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for k in 2:
		var half := Control.new()
		half.clip_contents = true
		half.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(half)
		var page := Control.new()
		page.mouse_filter = MOUSE_FILTER_IGNORE
		page.draw.connect(_draw_page.bind(page))
		half.add_child(page)
		_halves.append(half)
	hide()


func playing() -> bool:
	return _t >= 0.0


func play(key: String, title: String) -> void:
	if playing() or not PLATES.has(key):
		return
	_title = title
	_t = 0.0
	_struck = 0
	_plate = null
	_glory.clear()
	_words = null
	_halves[0].position = Vector2.ZERO
	_halves[1].position = Vector2.ZERO
	show()
	get_tree().paused = true
	Engine.time_scale = 1.0
	Emblems.prime(title)
	var px := Woodcut.pixel_scale(self) * size.y / 720.0
	_task = WorkerThreadPool.add_task(_cut_plate.bind(PLATES[key], title, px))


func _cut_plate(items: Array, title: String, px: float) -> void:
	_cut.plate = Emblems.image(Emblems.svg(BOX, Emblems.figure(items, Vector2(50, 50), 1.0)), px * 3.5)
	_cut.words = Emblems.line(title, 64.0, px)
	_cut.glory = [_rays(0, px), _rays(1, px)]


## The glory, cut for this block: every ray as long as it can be without meeting
## the edge above, the words below or its neighbours' business at the sides.
static func _rays(frame: int, px: float) -> Image:
	var body := PackedStringArray()
	for i in RAYS:
		var r1 := fposmod(sin(i * 12.9898 + 3.0) * 43758.5453, 1.0)
		var r2 := fposmod(sin(i * 78.233 + 1.0) * 24634.6345, 1.0)
		var a := TAU * (i + 0.5 + (r1 - 0.5) * 0.35 + frame * 0.28) / RAYS
		var dir := Vector2(cos(a), sin(a))
		var limit := minf((REACH.x if dir.y < 0.0 else REACH.y) / maxf(0.01, absf(dir.y)), REACH.z / maxf(0.01, absf(dir.x)))
		# No ray is more than twice as long as the shortest way out.
		limit = minf(limit, 330.0 + 190.0 * absf(dir.x))
		var broad := i % 2 == 0
		var tip := limit * (lerpf(0.90, 1.0, r2) if broad else lerpf(0.60, 0.74, r2))
		var side := dir.orthogonal()
		var base := 96.0
		var w := 17.0 if broad else 8.0
		var mid := lerpf(base, tip, 0.46)
		var points := PackedVector2Array([dir * base - side * w * 0.5, dir * mid - side * w, dir * tip, dir * mid + side * w * 0.92, dir * base + side * w * 0.5])
		var path := _path(points)
		body.append('<path d="%s" fill="%s" stroke="%s" stroke-width="%.1f" stroke-linejoin="miter" stroke-miterlimit="20"/>' % [path, Emblems.BONE, Emblems.BONE, 3.4 if broad else 1.2])
		if broad:
			body.append('<path d="%s" fill="%s"/>' % [path, Emblems.RED])
			# The knife's own line down the middle of it.
			var from := lerpf(base, tip, 0.34)
			var to := lerpf(base, tip, lerpf(0.72, 0.84, r1))
			body.append('<path d="%s" fill="%s"/>' % [_path(PackedVector2Array([dir * from, dir * lerpf(from, to, 0.3) + side * 2.6, dir * to, dir * lerpf(from, to, 0.3) - side * 1.6])), Emblems.INK])
	return Emblems.image(Emblems.svg(Rect2(-REACH.z - 8.0, -REACH.y - 12.0, REACH.z * 2.0 + 16.0, REACH.y * 2.0 + 24.0), "".join(body)), px)


static func _path(points: PackedVector2Array) -> String:
	var out := PackedStringArray()
	for p in points:
		out.append("%.1f %.1f" % [p.x, p.y])
	return "M" + "L".join(out) + "Z"


func _collect() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_plate = ImageTexture.create_from_image(_cut.plate)
	for cut: Image in _cut.glory:
		_glory.append(ImageTexture.create_from_image(cut))
	_words = ImageTexture.create_from_image(_cut.words[0])
	_words_box = _cut.words[1]


func _process(delta: float) -> void:
	if not playing():
		return
	_t += minf(delta / maxf(0.01, Engine.time_scale), 0.05)
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		_collect()
	# The emblem waits for its print; nothing is struck on an empty block.
	if _plate == null:
		_t = minf(_t, STRIKE)
	elif UiKit.reduce_motion():
		_t = maxf(_t, RED)
	var calm := UiKit.reduce_motion()
	for n in [1, 2, 3]:
		if _t >= [STRIKE, RED, BEAT][n - 1] and _struck < n and _plate != null:
			_struck = n
	var open := 0.0
	if not calm and _t > TEAR:
		open = floorf((_t - TEAR) * FPS) / FPS / (END - TEAR)
	var drop := 0.0
	if not calm and _t < DROP:
		drop = -1.0 + floorf(_t * FPS) / FPS / DROP
	modulate.a = clampf(_t / 0.15, 0.0, 1.0) * clampf((END - _t) / 0.2, 0.0, 1.0) if calm else 1.0
	var jolt := Vector2.ZERO
	var since := _t - (BEAT if _t >= BEAT else RED if _t >= RED else STRIKE)
	if not calm and _struck > 0 and since >= 0.0 and since < 0.2:
		var f := int(since * 30.0)
		jolt = Vector2(sin(f * 12.9), cos(f * 7.3)) * (9.0 if _t >= BEAT else 14.0) * (1.0 - since / 0.2) * UiKit.shake_scale()
	var middle := size.y * 0.5
	for k in 2:
		var away := (-1.0 if k == 0 else 1.0) * middle * 1.15 * open * open
		_halves[k].size = Vector2(size.x, middle)
		_halves[k].position = Vector2(0, (0.0 if k == 0 else middle) + away + drop * size.y)
		var page: Control = _halves[k].get_child(0)
		page.position = Vector2(0, 0.0 if k == 0 else -middle) + jolt
		page.size = size
		page.queue_redraw()
	if _t >= END:
		_finish()


func _draw_page(page: Control) -> void:
	var view := size
	page.draw_rect(Rect2(-40, -40, view.x + 80, view.y + 80), Woodcut.INK_COLOR)
	var k := view.y / 720.0
	# Cut rays left standing in the black, turning once every quarter second.
	var centre := Vector2(view.x * 0.5, CENTRE_Y * k)
	if _plate != null and _t >= STRIKE:
		if _t >= RED:
			var grown := 1.0
			if not UiKit.reduce_motion():
				# The glory opens a step at a time, to its full length and no further.
				grown = 0.78 if _t < BEAT else [0.84, 0.90, 0.95, 0.98, 1.0][clampi(int((_t - BEAT) * 6.0), 0, 4)] as float
			var half := Vector2(REACH.z + 8.0, REACH.y + 12.0) * k * grown
			page.draw_texture_rect(_glory[int(_t * 4.0) % 2 if not UiKit.reduce_motion() else 0], Rect2(centre - half, half * 2.0), false)
		var s := 3.1 * k * (1.16 if _t < STRIKE + 0.09 and not UiKit.reduce_motion() else 1.0) * (1.06 if _t >= RED and _t < RED + 0.09 and not UiKit.reduce_motion() else 1.0)
		page.draw_texture_rect(_plate, Rect2(centre + (BOX.position - Vector2(50, 50)) * s, BOX.size * s), false)
		if _t >= STRIKE + 0.17 or UiKit.reduce_motion():
			var at := Vector2(view.x * 0.5 - (_words_box.size.x - 12.0) * 0.5 * k, view.y * 0.5 + 292.0 * k)
			page.draw_texture_rect(_words, Rect2(at + _words_box.position * k, _words_box.size * k), false)
	if _t >= BEAT and not UiKit.reduce_motion():
		_bleed(page, view, k)
	# The torn edges of the block.
	for edge: float in ([0.0, 0.5, 1.0] if _t > TEAR else [0.0, 1.0]):
		for side: float in ([-1.0, 1.0] if edge == 0.5 else [1.0 - 2.0 * edge]):
			var points := PackedVector2Array()
			for i in 73:
				var x := view.x * i / 72.0
				points.append(Vector2(x, view.y * edge + side * (4.0 + 13.0 * fposmod(sin(i * 12.9898 + edge * 7.0 + side) * 43758.5, 1.0)) * k))
			page.draw_polyline(points, Woodcut.BONE_COLOR, 2.4 * k)


## Red runs down from the upper edge in cut tongues, a pose at a time: long ones at
## the sides, and over the glory no further than its rays.
func _bleed(page: Control, view: Vector2, k: float) -> void:
	var t := floorf((_t - BEAT) * FPS) / FPS
	for i in 26:
		var r1 := fposmod(sin(i * 12.9898) * 43758.5453, 1.0)
		var r2 := fposmod(sin(i * 78.233 + 2.0) * 24634.6345, 1.0)
		var late := r2 * 0.5
		var long := (36.0 + 230.0 * r1 * r1) * (1.0 - pow(1.0 - clampf((t - late) / 1.1, 0.0, 1.0), 2.0)) * k
		var x := view.x * (i + 0.2 + 0.6 * r2) / 26.0
		long *= clampf((absf(x - view.x * 0.5) / k - 300.0) / 260.0, 0.14, 1.0)
		if long < 4.0:
			continue
		var w := (7.0 + 12.0 * r2) * k
		page.draw_colored_polygon(PackedVector2Array([Vector2(x - w * 1.5, -40), Vector2(x + w * 1.5, -40), Vector2(x + w * 0.45, long * 0.55),
			Vector2(x + w * 0.62, long * 0.86), Vector2(x, long + w * 0.4), Vector2(x - w * 0.6, long * 0.84), Vector2(x - w * 0.4, long * 0.5)]), Woodcut.RED_COLOR)


func _input(event: InputEvent) -> void:
	if not playing():
		return
	var pressed: bool = (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.is_pressed()
	if pressed and _t > STRIKE + 0.25 and _t < TEAR:
		_t = TEAR
	if pressed or event.is_action_type():
		get_viewport().set_input_as_handled()


func _finish() -> void:
	_t = -1.0
	hide()
	get_tree().paused = false
	done.emit()


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
