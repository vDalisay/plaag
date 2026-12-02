extends Control
## The moment an Abomination wakes. The street stops behind one black block, the
## emblem is struck on it, then the title, then the red; the block is torn across
## and the street is there again with the thing standing in it. Any key skips it.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const FPS := 12.0
const DROP := 0.17              # the block coming down
const STRIKE := 0.30            # the emblem
const RED := 0.62               # the red block
const TEAR := 1.42              # the tear across the middle
const END := 1.78
const BOX := Rect2(-20, -20, 140, 140)

## Abomination -> its plate, in the picker's motifs.
const PLATES := {
	"rat_wheel": [["wheel", 50, 50, 0.62], ["rat_top", 50, 4, 0.36, 90], ["rat_top", 83, 17, 0.36, 135], ["rat_top", 96, 50, 0.36, 180], ["rat_top", 83, 83, 0.36, 225],
		["rat_top", 50, 96, 0.36, 270], ["rat_top", 17, 83, 0.36, 315], ["rat_top", 4, 50, 0.36, 0], ["rat_top", 17, 17, 0.36, 45]],
	"caffa": [["sling", 40, 62, 0.98], ["bundle", 84, 14, 0.5, -34], ["bundle", 56, 6, 0.32, -60], ["bundle", 92, 46, 0.3, 20], ["bundle", 26, 14, 0.32, -100]],
	"danse": [["scythe", 72, 34, 1.06], ["hood", 48, 40, 0.94], ["shroud", 8, 70, 0.66, -8], ["shroud", 92, 70, 0.66, 8, true]],
	"foundry": [["bell", 50, 46, 1.0], ["bundle", 8, 92, 0.4, 140], ["bundle", 50, 104, 0.42, 90], ["bundle", 92, 92, 0.4, 40]],
	"clock": [["ring", 50, 50, 1.24], ["bone", 50, 32, 0.52, -45], ["bone", 64, 58, 0.44, 75], ["shroud", 50, -4, 0.28], ["shroud", 104, 50, 0.28], ["shroud", 50, 104, 0.28], ["shroud", -4, 50, 0.28]],
	"ship": [["ship", 50, 54, 0.94], ["rat_top", -6, 96, 0.3, 80], ["rat_top", 106, 96, 0.3, -80], ["bundle", 10, 12, 0.28, -40], ["bundle", 92, 12, 0.28, 30]],
	"rat_king": [["rat_top", 50, 8, 0.62, 0], ["rat_top", 80, 20, 0.62, 45], ["rat_top", 92, 50, 0.62, 90], ["rat_top", 80, 80, 0.62, 135], ["rat_top", 50, 92, 0.62, 180],
		["rat_top", 20, 80, 0.62, 225], ["rat_top", 8, 50, 0.62, 270], ["rat_top", 20, 20, 0.62, 315], ["crown", 50, 48, 0.44]],
}

signal done

var _t := -1.0
var _title := ""
var _task := -1
var _cut := {}
var _plate: Texture2D
var _red: Texture2D
var _words: Texture2D
var _words_box := Rect2()
var _halves: Array[Control] = []
var _struck := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 60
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
	_red = null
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


func _collect() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_plate = ImageTexture.create_from_image(_cut.plate)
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
	for at: float in [STRIKE, RED]:
		var n := 1 if at == STRIKE else 2
		if _t >= at and _struck < n and _plate != null:
			_struck = n
	var open := 0.0
	if not calm and _t > TEAR:
		open = floorf((_t - TEAR) * FPS) / FPS / (END - TEAR)
	var drop := 0.0
	if not calm and _t < DROP:
		drop = -1.0 + floorf(_t * FPS) / FPS / DROP
	modulate.a = clampf(_t / 0.15, 0.0, 1.0) * clampf((END - _t) / 0.2, 0.0, 1.0) if calm else 1.0
	var jolt := Vector2.ZERO
	var since := _t - (RED if _t >= RED else STRIKE)
	if not calm and _struck > 0 and since >= 0.0 and since < 0.2:
		var f := int(since * 30.0)
		jolt = Vector2(sin(f * 12.9), cos(f * 7.3)) * 14.0 * (1.0 - since / 0.2) * UiKit.shake_scale()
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
	var centre := view * Vector2(0.5, 0.44)
	if _plate != null and _t >= STRIKE:
		if _t >= RED:
			var r := 372.0 * k
			page.draw_texture_rect(Emblems.glory(int(_t * 4.0) % 2 if not UiKit.reduce_motion() else 0), Rect2(centre - Vector2(r, r), Vector2(r, r) * 2.0), false)
		var s := 3.4 * k * (1.16 if _t < STRIKE + 0.09 and not UiKit.reduce_motion() else 1.0) * (1.06 if _t >= RED and _t < RED + 0.09 and not UiKit.reduce_motion() else 1.0)
		page.draw_texture_rect(_plate, Rect2(centre + (BOX.position - Vector2(50, 50)) * s, BOX.size * s), false)
		if _t >= STRIKE + 0.17 or UiKit.reduce_motion():
			var at := Vector2(view.x * 0.5 - (_words_box.size.x - 12.0) * 0.5 * k, view.y * 0.5 + 292.0 * k)
			page.draw_texture_rect(_words, Rect2(at + _words_box.position * k, _words_box.size * k), false)
	# The torn edges of the block.
	for edge: float in ([0.0, 0.5, 1.0] if _t > TEAR else [0.0, 1.0]):
		for side: float in ([-1.0, 1.0] if edge == 0.5 else [1.0 - 2.0 * edge]):
			var points := PackedVector2Array()
			for i in 73:
				var x := view.x * i / 72.0
				points.append(Vector2(x, view.y * edge + side * (4.0 + 13.0 * fposmod(sin(i * 12.9898 + edge * 7.0 + side) * 43758.5, 1.0)) * k))
			page.draw_polyline(points, Woodcut.BONE_COLOR, 2.4 * k)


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
