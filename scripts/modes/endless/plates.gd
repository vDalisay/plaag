extends Control
## Small woodcut plates that never stop play (the Awakening does that alone):
##   exterminator  its cut head and name, slammed against the right edge
##   landmark      the fallen building, cracked across and dropped, on the left edge
##   chain         a skull per tier knocked in above the Chain's number at the big tiers
##   death         the Lead Rat's death: the crown knocked off and landing, the stone
##                 struck out of it, a scurry of rats across the street that takes the
##                 stone and wipes in the Results (death_plate.gd); its rats run on the
##                 Scurry child, over the Results
## Cut off the main thread, posed at 12 fps, drawn under the picker. Reduced motion
## shows them standing still; FX Reduced leaves out the splinters.

const PrintBudget := preload("res://scripts/modes/endless/print_budget.gd")
const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const ChainMarks := preload("res://scripts/modes/endless/chain_marks.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const Portraits := preload("res://scripts/modes/endless/bosses/portraits.gd")
const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const DeathPlate := preload("res://scripts/modes/endless/death_plate.gd")
const FPS := 12.0
const BOX := Rect2(-20, -20, 140, 140)
const BOSS_END := 3.6
const LANDMARK_END := 2.6
const CHAIN_END := 1.5
const CHAIN_FROM := 4
## Landmark kind -> the motif of the building that fell
const RUINS := {"Carrion": "grave", "Brood": "burrow", "Contagion": "cloud", "Frenzy": "incisors", "Glutton": "maw"}
const MOTIFS := ["skull", "crown", "house", "cross", "ring", "rat_top", "grave", "burrow", "cloud", "incisors", "maw"]
const HEADS := ["catcher", "doctor", "executioner", "piper", "quarantine_master", "net_caster", "bone_burner", "fumigator", "gravedigger_captain", "field_burner", "mother_of_cats", "rat_knotter"]
## The killers cut only for the death's Slain by (portraits.gd): every soldier of a
## Watch wears the one soldier's head; the Elites and Cerberus wear their own.
const KILLERS := {
	"guards": "watch", "patrol": "watch", "pikemen": "watch", "men_at_arms": "watch", "firewatch": "watch",
	"retinue": "watch", "armed jab": "watch", "kick": "watch", "Town Watch": "watch",
	"harbour_watch": "watch", "harbour_pikemen": "watch", "harbour_wardens": "watch", "Harbour Watch": "watch",
	"pit_watch": "watch", "pit_wardens": "watch", "abbey_guard": "watch", "Abbey Guard": "watch",
	"guardian": "watch",
}

var round_node: Node
var _prints := {}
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
var _death := DeathPlate.new()
## The death's scurry: drawn over the Results (z 60) as it wipes them in.
var _scurry := Control.new()
## The key that skipped the death, swallowed until it is let go.
var _skip_held := false
var _shown := false
var _frame := -1
var _hits := 0
## A film steps the death by this much a frame (death_film.gd); 0 is real time.
var film_step := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	z_index = 40
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_death.plate = self
	_scurry.name = "Scurry"
	_scurry.mouse_filter = MOUSE_FILTER_IGNORE
	_scurry.z_index = 30
	_scurry.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_scurry)
	_scurry.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_scurry.draw.connect(func() -> void: _death.draw_scurry(_scurry, size.y / 720.0))
	if DisplayServer.get_name() != "headless":
		_task = WorkerThreadPool.add_task(_print_all)
		_death.cut(_page_pixels())
		get_viewport().size_changed.connect(_on_resized)


func setup(owner_node: Node) -> void:
	round_node = owner_node
	var kinds: Array[String] = owner_node.hunters.pool()
	if owner_node.first_night:
		kinds.assign(["gatewarden"])
	elif owner_node.playground:
		kinds.clear()
		for entry: String in owner_node.playground._roster:
			kinds.append(entry.get_slice(":", 0))
	# Wrath's copy may come in any Run once a Patron is taken (wrath_meshes.gd).
	kinds.append_array(["token", "hound", "wrath"])
	Foundry.warm(kinds)
	preload("res://scripts/modes/endless/bosses/sludge.gd").warm()
	owner_node._spawner.exterminator_arrived.connect(func(boss: Node3D) -> void:
		if round_node.playground and round_node.playground.no_intro:
			return
		var title: String = round_node.get_node("HUD").boss_title(boss)
		var kind: String = boss.dress_kind()
		# An Exterminator with his own head wears it; one not yet cut wears his stand-in's.
		var head: String = kind if Portraits.HEADS.has(kind) or not boss.has_method("art_kind") else str(boss.call("art_kind"))
		boss.set_meta(&"intro_pending", round_node.announce.wanted() and round_node.announce.PLATES.has(kind) and not round_node.announce.seen.has(kind))
		boss.presented.connect(func() -> void:
			round_node.announce.arrive(kind, title, boss, exterminator.bind(head, title)), CONNECT_ONE_SHOT))
	owner_node.chain.tier_reached.connect(chain)
	owner_node.director.round_ended.connect(func(reason: String) -> void:
		if reason == "lead_rat_died":
			death())


func _print_all() -> void:
	for motif: String in MOTIFS:
		_prints[motif] = Emblems.image(Emblems.svg(BOX, Emblems.figure([[motif, 50, 50, 1.0]], Vector2(50, 50), 1.0)), 4.8)
	for head: String in HEADS:
		_prints[head] = _head(head)


## The HUD's head, larger and with more of the knife in it.
func _head(head: String) -> Image:
	return Emblems.image(Emblems.svg(Portraits.BOX, Portraits.svg(head, "#" + EnemyInk.bright().to_html(false))), 6.0)


## A god turned on the Colony (Wrath) wears its own legendary emblem for a head,
## cut with the portraits' bone line and its red gone over to the enemy's ink.
func _god_head(god: String) -> Image:
	var enemy := "#" + EnemyInk.bright().to_html(false)
	var body := Emblems.figure(Emblems.EMBLEMS["manifest_" + god], Vector2(50, 50), 1.0, Emblems.INK, Emblems.BONE, enemy)
	body = body.replace('<path fill="%s"' % Emblems.INK, '<path stroke="%s" stroke-width="2.2" stroke-linejoin="round" fill="%s"' % [Emblems.BONE, Emblems.INK])
	return Emblems.image(Emblems.svg(Rect2(0, 0, 100, 100), body), 6.0)


func _on_resized() -> void:
	_death.cut(_page_pixels())


## How many pixels tall the page is printed.
func _page_pixels() -> float:
	return get_viewport().get_visible_rect().size.y * get_viewport().get_final_transform().get_scale().y


func _exit_tree() -> void:
	Foundry.rest()
	preload("res://scripts/modes/endless/bosses/sludge.gd").rest()
	_death.rest()
	for task in [_task, _word_task]:
		if task >= 0:
			WorkerThreadPool.wait_for_task_completion(task)


func arriving() -> bool:
	return _boss_t >= 0.0 or not round_node.announce._due.is_empty()


func _collect() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


func _ensure(key: String) -> void:
	if _cut.has(key) or DisplayServer.get_name() == "headless":
		return
	_collect()
	if _prints.has(key):
		_cut[key] = ImageTexture.create_from_image(_prints[key])
		_prints.erase(key)
	elif HEADS.has(key):
		_cut[key] = ImageTexture.create_from_image(_head(key))


## Reuse the arrival portrait. The HUD stamps cover the Church.
func killer_head(id: String) -> Texture2D:
	var key := id.trim_prefix("journeyman_")
	if HEADS.has(key) and _ink == EnemyInk.current and DisplayServer.get_name() != "headless":
		_ensure(key)
		return _cut[key]
	key = KILLERS.get(key, key)
	if Portraits.HEADS.has(key):
		return ImageTexture.create_from_image(_head(key))
	if Emblems.EMBLEMS.has("manifest_" + key):
		return ImageTexture.create_from_image(_god_head(key))
	return null


func exterminator(head: String, title: String) -> void:
	_boss_head = head
	if DisplayServer.get_name() == "headless":
		return
	_boss_t = 0.0
	if _ink != EnemyInk.current:
		# The player chose another since the heads were cut.
		_ink = EnemyInk.current
		_collect()
		for each: String in HEADS:
			_prints.erase(each)
			_cut.erase(each)
		for each: String in _cut.keys():
			if each.begins_with("god_"):
				_cut.erase(each)
	if Emblems.EMBLEMS.has("manifest_" + head):
		if not _cut.has("god_" + head):
			_cut["god_" + head] = ImageTexture.create_from_image(_god_head(head))
		head = "god_" + head
	elif not HEADS.has(head):
		head = "skull"
	_boss_head = head
	_ensure(head)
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
	_ensure(_mark)


func chain(tier: int) -> void:
	if tier < CHAIN_FROM or DisplayServer.get_name() == "headless":
		return
	_ensure("skull")
	_tier = tier
	_chain_t = 0.0
	GameFeel.shake_camera(get_tree(), 0.06 * (tier - 2))


## The Lead Rat is dead. The other plates go; the death runs even without a window
## (nothing is drawn then), so the checks wait on it as the game does.
func death() -> void:
	_boss_t = -1.0
	_mark_t = -1.0
	_chain_t = -1.0
	var glutton: Object = round_node.effects.arms.glutton
	_death.begin(1.25 if glutton != null and glutton.get("king") != null else 0.0)


## Where the dead rat and its crown are on the page, once the Maw King has fallen:
## called by death_plate.gd as the blow lands. His own crown goes as ours is thrown.
func locate_death() -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var seen := get_global_transform().affine_inverse()
	var lead: Node3D = round_node._rat
	_death.at = seen * cam.unproject_position(lead.global_position + Vector3.UP * 0.5)
	var metre := size.y / cam.size
	var glutton: Object = round_node.effects.arms.glutton
	var king: Node3D = glutton.get("king") if glutton != null else null
	if king != null:
		var crown: Node3D = king.get("_crown")
		if crown != null:
			_death.head = seen * cam.unproject_position(crown.global_position) + Vector2(0.0, 0.3 * ChainMarks.CROWN_LEAST * size.y / 720.0)
			(crown as VisualInstance3D).layers = 0
			return
	var figure: Node3D = round_node.get("figure")
	if figure == null:
		_death.head = _death.at
		return
	# Where chain_marks.gd wore it: its foot that far over the head.
	var head: Node3D = figure.get("head")
	var grown: float = lead._model.root.scale.x
	_death.head = seen * cam.unproject_position(head.global_position) - Vector2(0.0, maxf(0.14 * grown * metre, 5.0))


## True while the Lead Rat's death is being printed over the street.
func dying() -> bool:
	return _death.running()


## The stages the last death came to, in order (death_plate.gd STAGES), for the checks.
func death_stages() -> Array[String]:
	return _death.seen


## True when the Results come in behind the scurry rather than cutting in.
func wipes() -> bool:
	return _death.wipes()


## Returns once the street is covered and the Results may open beneath it (at once
## when there is no death).
func covered() -> void:
	await get_tree().process_frame
	while _death.running() and not _death.is_covered() and is_inside_tree():
		await get_tree().process_frame


## Returns once the Lead Rat's death is over: the scurry has run off the Results.
func done() -> void:
	await get_tree().process_frame
	while _death.running() and is_inside_tree():
		await get_tree().process_frame


## The run is over the moment the Lead Rat dies: no key, button or click does
## anything while its death runs, but one pressed after its first second skips it to
## the Results (death_plate.gd skip()). The press that skips is held here until it is
## let go, so it reaches nothing on the Results either.
func _input(event: InputEvent) -> void:
	var press := event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton
	if _death.running():
		get_viewport().set_input_as_handled()
		if press and event.is_pressed() and not event.is_echo() and _death.skip():
			_skip_held = true
		return
	if _skip_held and press:
		get_viewport().set_input_as_handled()
		if not event.is_pressed():
			_skip_held = false


func _process(delta: float) -> void:
	var printing := Time.get_ticks_usec() if PerfCounters.on else 0
	if (_task >= 0 or not _prints.is_empty()) and PrintBudget.available():
		if _task >= 0 and Run.task_done(_task):
			_collect()
		if _task < 0 and not _prints.is_empty():
			_ensure(_prints.keys()[0])
	var foundry := Time.get_ticks_usec() if PerfCounters.on else 0
	Foundry.turn()
	if PerfCounters.on:
		PerfCounters.add(&"foundry", Time.get_ticks_usec() - foundry)
	if _word_task >= 0 and Run.task_done(_word_task):
		WorkerThreadPool.wait_for_task_completion(_word_task)
		_word_task = -1
		_word_print = ImageTexture.create_from_image(_word[0])
	if PrintBudget.available():
		_death.poll(1)
	if PerfCounters.on:
		PerfCounters.add(&"printing", Time.get_ticks_usec() - printing)
	var real := minf(delta / maxf(0.05, Engine.time_scale), 0.05)
	var dying := real
	if film_step > 0.0 and _death.running():
		# Half a drawing in first, so every drawing is filmed once, in its middle.
		dying = film_step * (0.5 if _death.t == 0.0 and _death.collapse <= 0.0 else 1.0)
		_frame = -1
	_death.advance(dying)
	# Death has its own prints and can precede the first idle upload.
	if _cut.is_empty() and DisplayServer.get_name() == "headless":
		return
	var live := _boss_t >= 0.0 or _mark_t >= 0.0 or _chain_t >= 0.0 or _death.live()
	if get_tree().paused and not _death.running():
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
	var frame := floori(Run.now_ms() * 0.001 * FPS)
	# The frame after the last one is drawn too: it wipes the plate off.
	if (live and frame != _frame) or live != _shown:
		_shown = live
		_frame = frame
		queue_redraw()
		_scurry.queue_redraw()


func _draw() -> void:
	var k := size.y / 720.0
	if _boss_t >= 0.0 and _word_task < 0:
		_draw_boss(k)
	if _mark_t >= 0.0:
		_draw_landmark(k)
	if _chain_t >= 0.0 and _boss_t < 0.0:
		_draw_chain(k)
	if _death.live():
		_death.draw(k)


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
			_rays_at(eye, 66.0 * k, 150.0 * k, 17, 0.0 if calm else floorf(t * 4.0) * 0.07)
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
