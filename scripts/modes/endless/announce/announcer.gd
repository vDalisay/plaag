extends Control
## A boss announces itself: one whole page, cut live in held drawings, that tears away
## onto the street with the boss in it. The street waits, as during an Awakening. Any
## button ends it; the mark in the corner says not to do it again, and from then on
## (Settings, "Boss announcements") its card alone is shown.
##
## A plate (announce/<kind>.gd) is drawn by its own thread, ahead of the clock; here its
## drawings are shown, pulled apart along its pieces, and the name set on them.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const PLATES := {
	"catcher": preload("res://scripts/modes/endless/announce/catcher.gd"),
	"doctor": preload("res://scripts/modes/endless/announce/doctor.gd"),
	"executioner": preload("res://scripts/modes/endless/announce/executioner.gd"),
	"piper": preload("res://scripts/modes/endless/announce/piper.gd"),
	"quarantine_master": preload("res://scripts/modes/endless/announce/quarantine_master.gd"),
	"net_caster": preload("res://scripts/modes/endless/announce/net_caster.gd"),
	"fumigator": preload("res://scripts/modes/endless/announce/fumigator.gd"),
	"gravedigger_captain": preload("res://scripts/modes/endless/announce/gravedigger_captain.gd"),
	"bone_burner": preload("res://scripts/modes/endless/announce/bone_burner.gd"),
	"field_burner": preload("res://scripts/modes/endless/announce/field_burner.gd"),
	"mother_of_cats": preload("res://scripts/modes/endless/announce/mother_of_cats.gd"),
	"rat_knotter": preload("res://scripts/modes/endless/announce/rat_knotter.gd"),
	"reliquary": preload("res://scripts/modes/endless/announce/reliquary.gd"),
	"inquisitor": preload("res://scripts/modes/endless/announce/inquisitor.gd"),
	"bell": preload("res://scripts/modes/endless/announce/bell.gd"),
	"cherub": preload("res://scripts/modes/endless/announce/cherub.gd"),
	"archangel": preload("res://scripts/modes/endless/announce/archangel.gd"),
}
const FPS := 12.0
const DEAF := 0.35              # no button ends it sooner
const HELD := 2.4               # how long the one print stands with reduced motion
const IN_SIGHT := 6.0           # how long a boss may take to be seen
const SKIP := &"skip_announcements"
const WORD := 100.0
const WORD_RIM := 21.0

signal done

var game: Node
var seen := {}  # One page per print across the Run, including sealed versions.
var calm := false
## For a film: the clock is set from outside and the page never ends by itself.
var held := -1.0
var _due: Array[Dictionary] = []
var _now := {}
var _art: GDScript
var _t := -1.0
var _half := 640.0
var _px := 1.0
var _thread: Thread
var _lock := Mutex.new()
var _drawings: Array[Dictionary] = []
var _word := {}
var _quit := false
var _want := 0
var _shown := -1
var _stopped := -1
var _page: SubViewport
var _block: RID
var _letters: RID
var _word_print: ImageTexture
var _pieces: Array = []       # [which, ring]
var _mark := Rect2()
var _was_visible := true


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 66
	if not InputMap.has_action(SKIP):
		InputMap.add_action(SKIP)
		var key := InputEventKey.new()
		key.physical_keycode = KEY_X
		InputMap.action_add_event(SKIP, key)
		var pad := InputEventJoypadButton.new()
		pad.button_index = JOY_BUTTON_Y
		InputMap.action_add_event(SKIP, pad)
	hide()


func playing() -> bool:
	return _t >= 0.0


static func wanted() -> bool:
	var settings := UiKit.settings()
	return DisplayServer.get_name() != "headless" and settings != null and bool(settings.get("boss_announcements"))


## Per-actor latch. The print ledger is shared by several different actors.
func bar_visible(boss: Node3D) -> bool:
	if boss.has_meta(&"bar_shown"):
		return true
	if boss.get_meta(&"intro_pending", false) or not game.crowd.in_sight(boss.global_position):
		return false
	boss.set_meta(&"bar_shown", true)
	return true


func first_arrival(plate: String) -> bool:
	if seen.has(plate):
		return false
	seen[plate] = true
	return true


## `boss` is here; `card` is what is shown instead where announcements are off.
func arrive(kind: String, title: String, boss: Node3D, card: Callable) -> void:
	# A sealed End boss shares its Church print. Keep its actual key in the
	# queue so the check for a defeated or departed actor uses the live fight.
	var plate := kind.trim_suffix("_end")
	if not first_arrival(plate) or not wanted() or not PLATES.has(plate) or get_tree().get_first_node_in_group("endless_flow_check"):
		boss.set_meta(&"intro_pending", false)
		card.call()
		return
	boss.set_meta(&"intro_pending", true)
	_due.append({"kind": kind, "plate": plate, "title": title, "boss": weakref(boss), "card": card, "waited": 0.0})
	if not playing() and _due.size() == 1:
		_begin_cutting(_due[0])


func _free_page() -> bool:
	return not game.picker.visible and not game.awakening.playing() and game.waking == 0 and not get_tree().paused \
			and not game.director.has_ended() and not game.church.page.visible and not game.rites.paying() and not game.plates.dying()


func _process(delta: float) -> void:
	if playing():
		_turn(delta)
		return
	if _due.is_empty():
		return
	var next := _due[0]
	var boss: Node3D = next.boss.get_ref()
	var gone: bool = boss == null or not boss.is_inside_tree() or game.director.has_ended() \
			or game.church.KINDS.has(next.kind) and not game.church.active.has(next.kind)
	if gone or not wanted():
		_due.pop_front()
		_stop_cutting()
		if not gone:
			boss.set_meta(&"intro_pending", false)
			next.card.call()
		if _due.size():
			_begin_cutting(_due[0])
		return
	if get_tree().paused:
		return
	next.waited += delta
	# It tears away onto the boss: better late than onto an empty street.
	if next.waited < IN_SIGHT and not game.crowd.in_sight(boss.global_position, 0.5):
		return
	if _free_page():
		_play(next)


# ------------------------------------------------------------------ cutting
func _begin_cutting(what: Dictionary) -> void:
	_stop_cutting()
	calm = UiKit.reduce_motion()
	_px = Woodcut.pixel_scale(self)
	_half = 360.0 * size.x / maxf(size.y, 1.0)
	_art = PLATES[what.plate]
	_drawings.clear()
	_word = {}
	_quit = false
	Emblems.prime(what.title)
	var inks := PackedColorArray([Color(Emblems.INK), Color(0.98, 0.965, 0.918), EnemyInk.bright(), Color("6b6157"), Color("2b241e"), Woodcut.RED_COLOR])
	_thread = Thread.new()
	_thread.start(_cut.bind(_art, what.title, _half, size.y / 720.0 * _px, inks, calm), Thread.PRIORITY_LOW)


func _cut(art: GDScript, title: String, half: float, scale_: float, inks: PackedColorArray, still: bool) -> void:
	var font := Emblems.title_font()
	var wide := Emblems.text_width(font, title, WORD, 0.8)
	var box := Rect2(-WORD_RIM, -WORD * 0.86, wide + WORD_RIM * 2.0, WORD * 1.2)
	var path := Emblems.text_path(font, title, Vector2.ZERO, WORD, 0.8, true)
	var most := minf(1.45, half * 1.8 / wide)
	var svg := Emblems.svg(box, '<path d="%s" fill="%s" stroke="%s" stroke-width="%.1f" stroke-linejoin="round"/><path d="%s" fill="#faf6ea"/>' % [path, Emblems.INK, Emblems.INK, WORD_RIM, path])
	var word := {"image": Emblems.image(svg, scale_ * most), "box": box, "most": half * 1.8 / wide}
	_lock.lock()
	_word = word
	_lock.unlock()
	var count := 1 if still else floori(art.TEAR * FPS) + 1
	for f in count:
		var k := Cutter.new()
		k.half = half
		var t: float = art.STILL if still else (f + 0.02) / FPS
		art.draw(k, t, floori(t * FPS + 0.01))
		var colours := PackedColorArray()
		colours.resize(k.inks.size())
		for i in k.inks.size():
			colours[i] = inks[k.inks[i]]
		_lock.lock()
		_drawings.append({"points": k.points, "colours": colours, "faces": k.faces, "word": k.word})
		var stop := _quit
		_lock.unlock()
		if stop:
			return


func _stop_cutting() -> void:
	if _thread == null:
		return
	_lock.lock()
	_quit = true
	_lock.unlock()
	_thread.wait_to_finish()
	_thread = null


func _exit_tree() -> void:
	_stop_cutting()
	_close_page()


# ------------------------------------------------------------------ the page
func _play(what: Dictionary) -> void:
	_lock.lock()
	var ready_ := _drawings.size() > 0
	_lock.unlock()
	if not ready_:
		return
	# Whatever was cut for a window or an ink that is no longer there is cut again.
	if not is_equal_approx(_half, 360.0 * size.x / maxf(size.y, 1.0)) or calm != UiKit.reduce_motion():
		_begin_cutting(what)
		return
	_now = _due.pop_front()
	_t = 0.0
	_shown = -1
	_stopped = -1
	_was_visible = Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	Engine.time_scale = 1.0
	_open_page()
	show()
	queue_redraw()


func _open_page() -> void:
	_page = SubViewport.new()
	_page.size = Vector2i((size * _px).ceil())
	_page.transparent_bg = true
	_page.disable_3d = true
	_page.msaa_2d = Viewport.MSAA_4X
	_page.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_page)
	_block = RenderingServer.canvas_item_create()
	_letters = RenderingServer.canvas_item_create()
	var canvas := _page.find_world_2d().canvas
	for item: RID in [_block, _letters]:
		RenderingServer.canvas_item_set_parent(item, canvas)
	var zoom := size.y * _px / 720.0
	var to := Transform2D(0.0, Vector2(zoom, zoom), 0.0, Vector2(_half * zoom, 0.0))
	RenderingServer.canvas_item_set_transform(_block, to)
	RenderingServer.canvas_item_set_transform(_letters, to)
	RenderingServer.canvas_item_set_default_texture_filter(_letters, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	_word_print = null
	_pieces.clear()
	var edge := PackedVector2Array([Vector2(-_half, 0), Vector2(_half, 0), Vector2(_half, 720), Vector2(-_half, 720)])
	var which := 0
	for ring: Array in _art.pieces(_half):
		for part: PackedVector2Array in Geometry2D.intersect_polygons(PackedVector2Array(ring), edge):
			_pieces.append([which, part])
		which += 1


func _close_page() -> void:
	for item: RID in [_block, _letters]:
		if item.is_valid():
			RenderingServer.free_rid(item)
	_block = RID()
	_letters = RID()
	if _page:
		_page.queue_free()
		_page = null
	_word_print = null


func _turn(delta: float) -> void:
	_lock.lock()
	var ready_ := _drawings.size()
	_lock.unlock()
	var end: float = HELD if calm else _art.END
	var before := _t
	if held >= 0.0:
		_t = held
	else:
		_t += minf(delta / maxf(0.05, Engine.time_scale), 0.05)
	var last := 0 if calm else floori(_art.TEAR * FPS)
	var frame := mini(floori(_t * FPS + 0.01), last)
	if _stopped >= 0:
		frame = _stopped
	if calm:
		frame = 0
	if frame >= ready_:
		# Not cut yet: the drawing before it stands a moment longer.
		_t = minf(_t, before)
		frame = ready_ - 1
	if frame != _shown:
		_show_drawing(frame)
	queue_redraw()
	if _t >= end and held < 0.0:
		_finish()


func _show_drawing(frame: int) -> void:
	_lock.lock()
	var drawing := _drawings[frame]
	var word := _word
	_lock.unlock()
	_shown = frame
	RenderingServer.canvas_item_clear(_block)
	RenderingServer.canvas_item_add_triangle_array(_block, drawing.faces, drawing.points, drawing.colours)
	RenderingServer.canvas_item_clear(_letters)
	if drawing.word.size() and not word.is_empty():
		if _word_print == null:
			_word_print = ImageTexture.create_from_image(word.image)
		var tall: float = drawing.word[1]
		var zoom := minf(tall / WORD, word.most)
		RenderingServer.canvas_item_add_set_transform(_letters, Transform2D(drawing.word[2], Vector2(zoom, zoom), 0.0, drawing.word[0]))
		var box: Rect2 = word.box
		# The middle of the line is the middle of its capitals.
		RenderingServer.canvas_item_add_texture_rect(_letters, Rect2(Vector2(-box.size.x * 0.5, -box.size.y * 0.5), box.size), _word_print.get_rid())
	_page.render_target_update_mode = SubViewport.UPDATE_ONCE


func _draw() -> void:
	if not playing() or _page == null:
		return
	var k := size.y / 720.0
	var view := _page.get_texture()
	var gap: int = _art.behind(_t) if not calm else -1
	var whole := true
	var moves: Array[Transform2D] = []
	if not calm:
		for i in _pieces.size():
			moves.append(_art.away(_pieces[i][0], _t, _half))
			if moves[i] != Transform2D.IDENTITY:
				whole = false
	if whole:
		draw_texture_rect(view, Rect2(Vector2.ZERO, size), false)
	else:
		if gap >= 0 and _t < _art.TEAR:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.98, 0.965, 0.918) if gap == Cutter.WHITE else EnemyInk.bright())
		var to := Transform2D(0.0, Vector2(k, k), 0.0, Vector2(_half * k, 0.0))
		for i in _pieces.size():
			var ring: PackedVector2Array = _pieces[i][1]
			if ring.size() < 3:
				continue
			var middle := Vector2.ZERO
			for p in ring:
				middle += p
			middle /= ring.size()
			# A piece turns about its own middle.
			var place: Transform2D = to * Transform2D(0.0, middle + moves[i].origin) * Transform2D(moves[i].x, moves[i].y, Vector2.ZERO) * Transform2D(0.0, -middle)
			var at := PackedVector2Array()
			var uv := PackedVector2Array()
			for p in ring:
				at.append(place * p)
				uv.append(Vector2((p.x + _half) / (_half * 2.0), p.y / 720.0))
			draw_colored_polygon(at, Color.WHITE, uv, view)
			if moves[i] == Transform2D.IDENTITY:
				continue
			at.append(at[0])
			draw_polyline(at, Color(0.98, 0.965, 0.918), 3.0 * k)
	if calm or _t < _art.TEAR:
		_draw_mark(k)


## "Skip next time", its key, and a box to cross.
func _draw_mark(k: float) -> void:
	var font := UiKit.body_font()
	var tall := int(17.0 * k)
	var text := "Skip next time"
	var key := UiKit.prompt(SKIP)
	var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x
	var key_wide := maxf(font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, tall).x + 12.0 * k, 24.0 * k)
	var base := Vector2(size.x - 30.0 * k, 37.0 * k)
	var ink := Color(Emblems.INK)
	var white := Color(0.98, 0.965, 0.918)
	var box := Rect2(base + Vector2(-19.0 * k, -17.0 * k), Vector2(19, 19) * k)
	var left := box.position.x - 12.0 * k - wide - 10.0 * k - key_wide
	_mark = Rect2(left - 12.0 * k, base.y - 27.0 * k, base.x - left + 22.0 * k, 40.0 * k)
	# Black wood left standing under it, its edge as it broke.
	var slab := PackedVector2Array()
	for i in 13:
		slab.append(Vector2(lerpf(_mark.position.x, size.x + 8.0, i / 12.0), _mark.end.y + 5.0 * k * Cutter.roll(i, 4.0)))
	slab.append_array(PackedVector2Array([Vector2(size.x + 8.0, -8.0), Vector2(_mark.position.x - 14.0 * k, -8.0)]))
	draw_colored_polygon(slab, ink)
	var cap := PackedVector2Array([Vector2(left, base.y - 18.0 * k), Vector2(left + key_wide, base.y - 19.0 * k), Vector2(left + key_wide + 1.0 * k, base.y + 2.0 * k), Vector2(left - 1.0 * k, base.y + 3.0 * k)])
	draw_colored_polygon(cap, white)
	draw_string(font, Vector2(left, base.y - 2.0 * k), key, HORIZONTAL_ALIGNMENT_CENTER, key_wide, tall, ink)
	draw_string(font, Vector2(left + key_wide + 10.0 * k, base.y - 1.0 * k), text, HORIZONTAL_ALIGNMENT_LEFT, -1, tall, white)
	var b := box
	var ring := PackedVector2Array([b.position, b.position + Vector2(b.size.x, -1.0 * k), b.end + Vector2(1.0 * k, 0), b.position + Vector2(-1.0 * k, b.size.y + 1.0 * k), b.position])
	draw_polyline(ring, white, 2.2 * k)
	if not bool(UiKit.settings().get("boss_announcements")):
		# Two strokes of the knife.
		for c: Array in [[Vector2(2, 8), Vector2(8, 17), 4.6], [Vector2(7, 18), Vector2(21, -5), 5.4]]:
			var a: Vector2 = b.position + c[0] * k
			var e: Vector2 = b.position + c[1] * k
			var side := (e - a).orthogonal().normalized() * float(c[2]) * k * 0.5
			draw_colored_polygon(PackedVector2Array([a, a.lerp(e, 0.4) + side, e, a.lerp(e, 0.5) - side]), white)


# ------------------------------------------------------------------ the player
func _input(event: InputEvent) -> void:
	if not playing():
		return
	var settings := UiKit.settings()
	if settings and settings.has_method("_input"):
		# It is asked first which device this is: the press goes no further.
		settings._input(event)
	if event is InputEventMouseMotion or event is InputEventJoypadMotion:
		return
	var pressed := event.is_pressed() and not event.is_echo()
	get_viewport().set_input_as_handled()
	if not pressed:
		return
	if _t < (_art.TEAR if not calm else HELD):
		var click := event as InputEventMouseButton
		if event.is_action(SKIP) or click and click.button_index == MOUSE_BUTTON_LEFT and _mark.has_point(get_global_transform_with_canvas().affine_inverse() * click.position):
			settings.set_value("boss_announcements", not settings.boss_announcements)
			queue_redraw()
			return
	if _t >= DEAF and (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		leave()


## The rest of it is not shown: it tears where it stands.
func leave() -> void:
	if not playing():
		return
	if calm:
		_t = HELD
	elif _t < _art.TEAR:
		_stopped = maxi(_shown, 0)
		_t = _art.TEAR


func _finish() -> void:
	var boss: Node3D = _now.boss.get_ref()
	if boss:
		boss.set_meta(&"intro_pending", false)
	_t = -1.0
	_stop_cutting()
	_close_page()
	_drawings.clear()
	hide()
	get_tree().paused = false
	game._rat._invulnerable_left = maxf(game._rat._invulnerable_left, 0.6)
	if _due.size():
		_begin_cutting(_due[0])
	done.emit()
