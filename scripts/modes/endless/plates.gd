extends Control
## Small woodcut plates that never stop play (the Awakening does that alone):
##   exterminator  its cut head and name, slammed against the right edge
##   landmark      the fallen building, cracked across and dropped, on the left edge
##   chain         a skull per tier knocked in above the Chain's number at the big tiers
##   death         the Lead Rat's death: the page cut three times, the crown falls
## Cut off the main thread, posed at 12 fps, drawn under the picker. Reduced motion
## shows them standing still; FX Reduced leaves out the splinters.

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const ChainMarks := preload("res://scripts/modes/endless/chain_marks.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Cuts := preload("res://scripts/modes/endless/bosses/cuts.gd")
const FPS := 12.0
const BOX := Rect2(-20, -20, 140, 140)
const BOSS_END := 3.6
const LANDMARK_END := 2.6
const CHAIN_END := 1.5
const CHAIN_FROM := 4
const DEATH_END := 1.7
## Landmark kind -> the motif of the building that fell
const RUINS := {"Carrion": "grave", "Brood": "burrow", "Contagion": "cloud", "Frenzy": "incisors", "Glutton": "maw"}
const MOTIFS := ["skull", "crown", "house", "cross", "ring", "rat_top", "grave", "burrow", "cloud", "incisors", "maw"]
const HEADS := ["catcher", "doctor", "executioner", "piper"]

var round_node: Node
var _prints := {}
var _costumes := {}
var _cold: Array = []
var _ink := EnemyInk.current
var _cut := {}
var _task := -1
var _word_task := -1
var _word: Array = []
var _word_print: Texture2D
var _boss_t := -1.0
var _boss_head := ""
var _mark_t := -1.0
var _mark := ""
var _chain_t := -1.0
var _tier := 0
var _death_t := -1.0
var _collapse := 0.0                # the Maw King falls over first, in the open
var _shown := false
var _death_at := Vector2.ZERO
var _frame := -1
var _hits := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 40
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if DisplayServer.get_name() != "headless":
		_cold = Cuts.BLOCKS.keys().filter(func(key): return not Cuts.prints.has(key))
		_task = WorkerThreadPool.add_task(_print_all)


func setup(owner_node: Node) -> void:
	round_node = owner_node
	owner_node._spawner.exterminator_arrived.connect(func(boss: Node3D) -> void:
		var title: String = round_node.get_node("HUD").boss_title(boss)
		boss.presented.connect(exterminator.bind(boss.dress_kind(),title),CONNECT_ONE_SHOT))
	owner_node.chain.tier_reached.connect(chain)
	owner_node.director.round_ended.connect(func(reason: String) -> void:
		if reason == "lead_rat_died":
			death())


func _print_all() -> void:
	for motif: String in MOTIFS:
		_prints[motif] = Emblems.image(Emblems.svg(BOX, Emblems.figure([[motif, 50, 50, 1.0]], Vector2(50, 50), 1.0)), 4.8)
	for head: String in HEADS:
		_prints[head] = _head(head)
	for block: String in _cold:
		_costumes[block] = Cuts.block_image(block)


## The HUD's little head, printed in reverse for a black block.
func _head(head: String) -> Image:
	var key := "hood_head" if head == "executioner" else head+"_head"
	var cuts: Array = Cuts.BLOCKS[key]
	var paths := '<path d="%s" fill="%s" stroke="%s" stroke-width="2.2" stroke-linejoin="round"/>' % [cuts[0],Woodcut.INK,Woodcut.BONE]
	var colours := ["#"+EnemyInk.bright().to_html(false),Woodcut.BONE,Woodcut.INK]
	for i in 3:
		if cuts[i+1] != "":
			paths += '<path d="%s" fill="%s"/>' % [cuts[i+1],colours[i]]
	if Cuts.HATCH.has(key):
		paths += '<path d="%s" fill="%s"/>' % [Cuts.HATCH[key],Woodcut.BONE]
	paths += Cuts.gouges(key)
	paths += Cuts.FEATURES.get(key,"")
	return Emblems.image(Emblems.svg(Rect2(-39,-38,87,72),paths),6.0)


func _exit_tree() -> void:
	for task in [_task, _word_task]:
		if task >= 0:
			WorkerThreadPool.wait_for_task_completion(task)


func exterminator(head: String, title: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_boss_t = 0.0
	_boss_head = head
	if _ink != EnemyInk.current:
		# The player chose another since the heads were cut.
		_ink = EnemyInk.current
		for each: String in HEADS:
			_cut[each] = ImageTexture.create_from_image(_head(each))
	_hits = 0
	_word_print = null
	if _word_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_word_task)
	Emblems.prime(title)
	_word_task = WorkerThreadPool.add_task(func() -> void: _word = Emblems.line(title, 40.0, 4.0))


func landmark(kind: String) -> void:
	_mark_t = 0.0
	_mark = RUINS.get(kind, "house")
	if not MOTIFS.has(_mark):
		_mark = "house"


func chain(tier: int) -> void:
	if tier < CHAIN_FROM or DisplayServer.get_name() == "headless":
		return
	_tier = tier
	_chain_t = 0.0
	GameFeel.shake_camera(get_tree(), 0.06 * (tier - 2))


func death() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or DisplayServer.get_name() == "headless":
		return
	_death_at = get_global_transform().affine_inverse() * cam.unproject_position(round_node._rat.global_position + Vector3.UP * 0.5)
	_death_t = 0.0
	_collapse = 1.25 if round_node.effects.arms.glutton and round_node.effects.arms.glutton.king else 0.0


## Returns once the Lead Rat's death has been printed (any key skips the rest).
func done() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await get_tree().process_frame
	while _death_t >= 0.0 and is_inside_tree():
		await get_tree().process_frame


func _input(event: InputEvent) -> void:
	if _death_t > 0.35 and event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		_death_t = DEATH_END
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		for key: String in _prints:
			_cut[key] = ImageTexture.create_from_image(_prints[key])
		_prints.clear()
	if _task < 0 and not _cold.is_empty():
		var block: String = _cold.pop_back()
		if not Cuts.prints.has(block):
			Cuts.upload(block,_costumes[block])
		_costumes.erase(block)
	if _word_task >= 0 and WorkerThreadPool.is_task_completed(_word_task):
		WorkerThreadPool.wait_for_task_completion(_word_task)
		_word_task = -1
		_word_print = ImageTexture.create_from_image(_word[0])
	if _cut.is_empty():
		return
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.05)
	var live := _boss_t >= 0.0 or _mark_t >= 0.0 or _chain_t >= 0.0 or _death_t >= 0.0
	if _death_t >= 0.0 and _collapse > 0.0:
		_collapse -= real
	elif _death_t >= 0.0:
		_death_t += real
		if _death_t >= DEATH_END:
			_death_t = -1.0
	if get_tree().paused and _death_t < 0.0:
		return
	if _boss_t >= 0.0 and _word_task < 0:
		_boss_t += real
		if _hits == 0 and _boss_t >= 0.17 and not UiKit.reduce_motion():
			_hits = 1
			GameFeel.shake_camera(get_tree(), 0.34)
		if _boss_t >= BOSS_END:
			_boss_t = -1.0
	if _mark_t >= 0.0:
		_mark_t += real
		if _mark_t >= LANDMARK_END:
			_mark_t = -1.0
	if _chain_t >= 0.0:
		_chain_t += real
		if _chain_t >= CHAIN_END:
			_chain_t = -1.0
	var frame := floori(Time.get_ticks_msec() * 0.001 * FPS)
	# The frame after the last one is drawn too: it wipes the plate off.
	if (live and frame != _frame) or live != _shown:
		_shown = live
		_frame = frame
		queue_redraw()


func _draw() -> void:
	var k := size.y / 720.0
	if _boss_t >= 0.0:
		_draw_boss(k)
	if _mark_t >= 0.0:
		_draw_landmark(k)
	if _chain_t >= 0.0 and _boss_t < 0.0:
		_draw_chain(k)
	if _death_t >= 0.0 and _collapse <= 0.0:
		_draw_death(k)


func _pose(t: float) -> float:
	return floorf(t * FPS) / FPS


static func _rand(a: float, b: float) -> float:
	return fposmod(sin(a * 12.9898 + b * 78.233) * 43758.5453, 1.0)


## A black block with hand-torn edges and a bone line inside them.
func _block(box: Rect2, k: float, seed_value: float, open := "") -> void:
	var rim := PackedVector2Array()
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for side in 4:
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var out := (b - a).orthogonal().normalized()
		for i in 9:
			var bite := 0.0 if i == 0 else (_rand(i + side * 11.0, seed_value) - 0.4) * 11.0 * k
			rim.append(a.lerp(b, i / 9.0) + out * bite)
	draw_colored_polygon(rim, Woodcut.INK_COLOR)
	var line := PackedVector2Array()
	var mid := box.get_center()
	for p in rim:
		line.append(p + (mid - p).normalized() * 9.0 * k)
	line.append(line[0])
	if open == "":
		draw_polyline(line, Woodcut.BONE_COLOR, 2.2 * k)


func _stamp(key: String, centre: Vector2, wide: float, turn := 0.0) -> void:
	var tex: Texture2D = _cut.get(key)
	if tex == null:
		return
	var s := Vector2(wide, wide * tex.get_height() / tex.get_width())
	draw_set_transform(centre, turn)
	draw_texture_rect(tex, Rect2(-s * 0.5, s), false)
	draw_set_transform(Vector2.ZERO)


## Rays cut out from a centre: alternate red and bone wedges, or the enemy's ink.
func _rays(centre: Vector2, near: float, far: float, count: int, turn: float, his := false) -> void:
	for i in count:
		var a := turn + TAU * i / count
		var dir := Vector2(cos(a), sin(a))
		var side := dir.orthogonal() * far * 0.055 * (0.7 + 0.6 * _rand(i, 3.0))
		var tip := far * (0.82 + 0.3 * _rand(i, 7.0))
		draw_colored_polygon(PackedVector2Array([centre + dir * near - side * 0.4, centre + dir * tip, centre + dir * near + side]),
			EnemyInk.bright() if his else Woodcut.RED_COLOR if i % 2 == 0 else Woodcut.BONE_COLOR)


func _draw_boss(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var t := _boss_t
	var wide := 318.0 * k
	var high := 352.0 * k
	var x := size.x - wide + 16.0 * k
	if not calm:
		# In over two poses and past its stop; out downwards, tearing loose.
		var into: float = [1.0, 0.45, -0.07, 0.03, 0.0][clampi(int(t * FPS), 0, 4)]
		x += wide * into
	var y := size.y * 0.5 - high * 0.60
	var tilt := 0.0
	var out := _pose(t - (BOSS_END - 0.42)) / 0.42
	if out > 0.0 and not calm:
		y += size.y * out * out
		tilt = 0.28 * out
	modulate.a = 1.0
	var box := Rect2(Vector2(-wide, -high) * 0.5, Vector2(wide, high))
	var centre := Vector2(x, y) + Vector2(wide, high) * 0.5
	var jolt := Vector2.ZERO
	if not calm and t > 0.17 and t < 0.40:
		jolt = Vector2(_rand(int(t * 24.0), 1.0) - 0.5, _rand(int(t * 24.0), 2.0) - 0.5) * 16.0 * k * UiKit.shake_scale()
	_local(centre + jolt, tilt, func() -> void:
		_block(box, k, 5.0)
		var eye := Vector2(0.0, -34.0 * k)
		if t > 0.42 or calm:
			_rays_at(eye, 58.0 * k, 150.0 * k, 22, 0.0 if calm else floorf(t * 4.0) * 0.07)
		if t > 0.25 or calm:
			var grow := 1.18 if t < 0.34 and not calm else 1.0
			_stamp_at(_boss_head, eye, 226.0 * k * grow)
		if _word_print != null and (t > 0.5 or calm):
			var s := minf(1.0, (wide - 46.0 * k) / (_word_print.get_width() / 2.0 * k)) * k
			var span := Vector2(_word_print.get_width(), _word_print.get_height()) * 0.5 * s
			draw_texture_rect(_word_print, Rect2(Vector2(-span.x * 0.5, high * 0.5 - span.y - 12.0 * k), span), false))


func _local(centre: Vector2, turn: float, paint: Callable) -> void:
	_base = Transform2D(turn, centre)
	draw_set_transform_matrix(_base)
	paint.call()
	_base = Transform2D.IDENTITY
	draw_set_transform_matrix(_base)

var _base := Transform2D.IDENTITY


func _stamp_at(key: String, at: Vector2, wide: float, turn := 0.0) -> void:
	var tex: Texture2D = _cut.get(key)
	if tex == null:
		return
	var s := Vector2(wide, wide * tex.get_height() / tex.get_width())
	draw_set_transform_matrix(_base * Transform2D(turn, at))
	draw_texture_rect(tex, Rect2(-s * 0.5, s), false)
	draw_set_transform_matrix(_base)


func _rays_at(at: Vector2, near: float, far: float, count: int, turn: float) -> void:
	_rays(at, near, far, count, turn, true)


func _draw_landmark(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var t := _mark_t
	var side := 210.0 * k
	var slide := 0.0 if calm else [1.0, 0.4, -0.06, 0.0][clampi(int(t * FPS), 0, 3)] as float
	var out := 0.0 if calm else clampf(_pose(t - (LANDMARK_END - 0.34)) / 0.34, 0.0, 1.0)
	var centre := Vector2(side * 0.42 - side * 1.2 * slide, size.y * 0.46 + size.y * 0.8 * out * out)
	# It stands, cracks across, and the upper half slides off.
	var split := 0.0 if t < 0.55 and not calm else 1.0 if calm else clampf(_pose(t - 0.55) / 0.42, 0.0, 1.0)
	_local(centre, -0.2 * out, func() -> void:
		_block(Rect2(Vector2(-side, -side) * 0.5, Vector2(side, side)), k, 9.0)
		var tex: Texture2D = _cut.get(_mark)
		if tex == null:
			return
		var w := side * 1.0
		var half := Vector2(tex.get_width(), tex.get_height() * 0.55)
		draw_texture_rect_region(tex, Rect2(Vector2(-w * 0.5, -w * 0.5 + w * 0.55), Vector2(w, w * 0.45)),
			Rect2(Vector2(0, half.y), Vector2(half.x, tex.get_height() - half.y)))
		draw_set_transform_matrix(_base * Transform2D(0.62 * split * split, Vector2(w * 0.10 * split, w * 0.05 + w * 0.10 * split * split)))
		draw_texture_rect_region(tex, Rect2(Vector2(-w * 0.5, -w * 0.5 - w * 0.05), Vector2(w, w * 0.55)), Rect2(Vector2.ZERO, half))
		draw_set_transform_matrix(_base)
		if split > 0.0:
			var crack := PackedVector2Array()
			for i in 9:
				crack.append(Vector2(lerpf(-side * 0.5, side * 0.5, i / 8.0), w * 0.06 + (14.0 if i % 2 else -10.0) * k))
			draw_polyline(crack, Woodcut.RED_COLOR, 7.0 * k)
		if split > 0.0 and split < 1.0 and Settings.effects_level >= 1:
			_rays(Vector2(0, w * 0.06), side * 0.2, side * 0.62, 12, _frame * 0.4))


func _draw_chain(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var t := _chain_t
	var count := _tier - CHAIN_FROM + 1
	var step := 50.0 * k
	var base := Vector2(size.x - 64.0 * k, size.y - ChainMarks.height(_tier) - 38.0 * k)
	for i in count:
		var since := t - i / FPS
		if since < 0.0 and not calm:
			continue
		var at := base - Vector2(step * i, 0.0)
		var wide := 62.0 * k
		if since < 0.09 and not calm:
			wide *= 1.7
			if Settings.effects_level >= 1:
				_rays(at, 24.0 * k, 74.0 * k, 12, i * 0.7)
		var out := 0.0 if calm else clampf(_pose(t - (CHAIN_END - 0.34)) / 0.34, 0.0, 1.0)
		at.y += 300.0 * k * out * out
		_stamp("skull", at, wide, (_rand(i, 4.0) - 0.5) * 0.4 + out * (1.0 if i % 2 else -1.0))


func _draw_death(k: float) -> void:
	var calm := UiKit.reduce_motion()
	var t := _death_t
	var f := int(t * FPS)
	var at := _death_at
	# Two poses of the whole page in black, the rat in bone, then in red.
	if f < 3 and not calm and _collapse == 0.0:
		draw_rect(Rect2(-20, -20, size.x + 40, size.y + 40), Woodcut.INK_COLOR)
		_rays(at, 70.0 * k, 260.0 * k, 26, f * 0.3)
		_stamp("rat_top", at, 190.0 * k, 0.5 if f < 2 else 2.2)
	# Three cuts across it.
	for i in 3:
		var since := t - 0.25 - i * 0.12
		if since < 0.0 and not calm:
			continue
		var gone := 0.0 if calm else clampf(_pose(since - 0.5) / 0.4, 0.0, 1.0)
		var a := -0.62 + i * 0.5
		var dir := Vector2(cos(a), sin(a))
		var reach := minf(1.0, (since + 1.0 / FPS) * 6.0) if not calm else 1.0
		var long := 360.0 * k * (1.0 - 0.15 * i)
		var from := at - dir * long
		var to := at - dir * long + dir * long * 2.0 * reach
		var wide := 13.0 * k * (1.0 - gone)
		_slash(from, to, wide + 5.0 * k * (1.0 - gone), Woodcut.INK_COLOR)
		_slash(from, to, wide + 2.5 * k * (1.0 - gone), Woodcut.BONE_COLOR)
		_slash(from, to, wide * 0.8, Woodcut.RED_COLOR)
	# The crown comes off, turns over and lies still.
	if t > 0.25:
		var fall := clampf(_pose(t - 0.25) / 0.62, 0.0, 1.0)
		if calm:
			fall = 1.0
		var hop := sin(fall * PI) * 92.0 * k
		_crown(at + Vector2(84.0 * k * fall, 34.0 * k * fall - hop), 46.0 * k, floorf(fall * 8.0) * 0.82 if fall < 1.0 else 0.42)


## The crown the Lead Rat wears on the page, cut in bone on a black rim.
func _crown(at: Vector2, r: float, turn: float) -> void:
	var shape := [Vector2(-1.0, 0.62), Vector2(-1.12, -0.52), Vector2(-0.56, 0.02), Vector2(0.0, -0.80), Vector2(0.56, 0.02), Vector2(1.12, -0.52), Vector2(1.0, 0.62)]
	draw_set_transform(at, turn, Vector2.ONE)
	var rim := PackedVector2Array()
	var body := PackedVector2Array()
	for p: Vector2 in shape:
		body.append(p * r)
		rim.append(p * r + p.normalized() * r * 0.22)
	draw_colored_polygon(rim, Woodcut.INK_COLOR)
	draw_colored_polygon(body, Woodcut.BONE_COLOR)
	draw_colored_polygon(PackedVector2Array([Vector2(-0.96, 0.30) * r, Vector2(0.97, 0.26) * r, Vector2(0.98, 0.40) * r, Vector2(-0.97, 0.43) * r]), Woodcut.RED_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _slash(from: Vector2, to: Vector2, wide: float, ink: Color) -> void:
	if wide <= 0.3 or from.distance_squared_to(to) < 4.0:
		return
	var side := (to - from).normalized().orthogonal() * wide
	var mid := from.lerp(to, 0.45)
	draw_colored_polygon(PackedVector2Array([from, mid + side, to, mid - side * 0.75]), ink)
