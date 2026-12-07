## Opt-in film of the Lead Rat's death (--endless-probe --death-film): a short run
## with the Lead Rat on the bot (and a Colony to it, the Crowd walking in), the
## Lead Rat killed, and every drawing of the death printed, one a frame (the plate
## is stepped a twelfth of a second a frame), then the Results counting in real
## time, a frame each, until they have settled. The Run's bests are set so that the
## time and the Colony beat theirs and the Death Toll and the Bones do not.
## --death-film=maw wears the Glutton first, so his collapse comes before it; add
## --reduce-motion for the reduced death. Each frame (death_NNN.jpg), a contact
## sheet (death_sheet.jpg) and the frame before the blow go to PLAAG_TEST_ROOT.
extends Node

const STEP := 1.0 / 12.0
const COLUMNS := 8
## The most frames filmed after the blow, whatever happens.
const MOST := 200
## How long the bot runs the street before the blow.
const BOT_RUN := 8.0

var game: Node
var _started := false
var _variant := "plain"
var _shots: Array[Image] = []
var _cell := Vector2i(480, 270)
var _hint: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--death-film="):
			_variant = arg.trim_prefix("--death-film=")


func _process(_delta: float) -> void:
	if game == null or game.director == null:
		return
	if not _started:
		# Nothing may end the street or stop it with a page before the blow.
		game._rat.god_mode = true
		game.next_hand = INF
		game.rites.paused = true
		game.church.next = game.church.HOURS.size()
		game._spawner._next_hunt = INF
	if _hint == null:
		_hint = get_tree().root.find_child("SurgeHint", true, false) as Control
	if _hint != null:
		_hint.visible = false
	if _started or game.director.elapsed < 1.2:
		return
	_started = true
	_run()


func _run() -> void:
	if OS.get_cmdline_user_args().has("--death-sheet"):
		_crown_sheet()
		get_tree().quit(0)
		return
	var lead: LeadRat = game._rat
	var colony: Colony = game._colony
	if _variant == "maw" and not game.effects.arms.glutton:
		game._chosen("cannibal")
	for i in 40:
		var a := i * 2.399
		var r := 1.6 + 0.11 * i
		colony.spawn_adult_at(_open_near(lead.global_position + Vector3(cos(a), 0.0, sin(a)) * r))
	var sent: bool = game.crowd.send("pilgrims", 20)
	lead.bot_mode = true
	await _wait(BOT_RUN)
	Run.bests = {"time": 1, "toll": 999999999, "colony": 1, "bones": 999999999}
	var size := get_viewport().get_visible_rect().size
	_cell = Vector2i(480, roundi(480.0 * size.y / size.x))
	await _save("death_before", false)
	var plates: Node = game.plates
	plates.set("film_step", STEP)
	lead.god_mode = false
	lead.set("_invulnerable_left", 0.0)
	lead.set("revivals", 0)
	lead.hit(1e6)
	var panel: ResultsPanel = null
	for child in game.get_node("HUD").get_children():
		if child is ResultsPanel:
			panel = child
	var frames := 0
	var after := 0
	var opened := -1
	var gone := -1
	# Through the death a drawing a frame, then the Results counting, until they
	# have settled, and a few frames more.
	while frames < MOST and after < 4:
		await _save("death_%03d" % frames, true)
		if opened < 0 and panel != null and panel.visible:
			opened = frames
		if gone < 0 and opened >= 0 and not plates.call("dying"):
			gone = frames
		frames += 1
		if gone >= 0 and not panel.is_tallying():
			after += 1
	_sheet()
	var ok: bool = lead.is_dead and game.director.has_ended() and panel != null and panel.visible and not panel.is_tallying()
	var death: RefCounted = plates.get("_death")
	print("DEATH_FILM ok=%s variant=%s frames=%d results_from=%d scurry_gone=%d stages=%s values=%s beaten=%s crowd_sent=%s rats=%d reduced=%s glutton=%s cut_ms=%.0f cut_mb=%.1f" % [
		ok, _variant, frames, opened, gone, plates.call("death_stages"), panel.values if panel else {}, panel.beaten if panel else [],
		sent, colony.sim.rat_count(), UiKit.reduce_motion(), game.effects.arms.glutton != null,
		death.get("cut_ms"), int(death.get("cut_bytes")) / 1048576.0])
	get_tree().quit(0 if ok else 1)


## Every drawing of the crown's throw side by side at one size, on the black and
## on paper, with the street's crown (chain_marks.gd) printed as large beside the
## first: crown_sheet.jpg. Runs headless too.
func _crown_sheet() -> void:
	const Crown := preload("res://scripts/modes/endless/death_crown.gd")
	const Marks := preload("res://scripts/modes/endless/chain_marks.gd")
	var px := 110.0
	var cell := Vector2i(400, 400)
	var drawings := Crown.cuts(Crown.poses(48))
	var count := drawings.size() + 2
	var cols := 8
	var rows := ceili(count / float(cols))
	var sheet := Image.create(cell.x * cols, cell.y * rows * 2, false, Image.FORMAT_RGBA8)
	sheet.fill(Woodcut.INK_COLOR)
	sheet.fill_rect(Rect2i(0, cell.y * rows, cell.x * cols, cell.y * rows), Color("d8cdb4"))
	var started := Time.get_ticks_usec()
	var pixels := 0
	for i in count:
		var img: Image
		var centre := Vector2.ZERO
		if i == 0:
			# The street's crown, its 30 units as wide as the death crown's face.
			var s := px * Crown.FACE / 30.0
			var pad := Woodcut.PAD
			var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%f" height="%f" viewBox="%f %f %f %f">' % [30 + pad * 2, 26 + pad * 2, -pad, -pad, 30 + pad * 2, 26 + pad * 2]
			svg += '<path d="%s" fill="%s" stroke="%s" stroke-width="4" stroke-linejoin="round"/>' % [Marks.CROWN, Woodcut.BONE, Woodcut.BONE]
			for layer: Array in [[Marks.CROWN, Woodcut.INK], [Marks.CROWN_FACE, Marks.YELLOW], [Marks.CROWN_CUTS, Woodcut.INK], [Marks.CROWN_GEMS, Woodcut.RED]]:
				svg += '<path d="%s" fill="%s" fill-rule="evenodd"/>' % layer
			img = Image.new()
			img.load_svg_from_string(svg + "</svg>", s)
			centre = Vector2(img.get_size()) * 0.5
		elif i == count - 1:
			var floor_cut: Dictionary = Crown.floor_cut(0, px * 0.5)
			img = Crown.image(floor_cut, px * 0.5)
			centre = Vector2(img.get_size()) * 0.5
		else:
			var view: Dictionary = drawings[i - 1]
			var drawing: Dictionary = Crown.cut(view, px)
			img = Crown.image(drawing, px)
			pixels += img.get_width() * img.get_height()
			centre = (drawing.origin as Vector2) * px
		img.convert(Image.FORMAT_RGBA8)
		var at := Vector2i(i % cols, i / cols) * cell + cell / 2 - Vector2i(centre)
		for half in 2:
			var to := at + Vector2i(0, cell.y * rows * half)
			var src := Rect2i(Vector2i.ZERO, img.get_size())
			sheet.blend_rect(img, src, to)
	var ms := (Time.get_ticks_usec() - started) / 1000.0
	sheet.convert(Image.FORMAT_RGB8)
	sheet.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("crown_sheet.jpg"), 0.92)
	print("DEATH_SHEET drawings=%d ms=%.0f pixels=%d" % [drawings.size(), ms, pixels])


func _open_near(at: Vector3) -> Vector3:
	var v: Vector2 = game._colony.nav.resolve_xy(Vector2(at.x, at.z))
	return Vector3(v.x, 0.0, v.y)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _save(tag: String, sheet: bool) -> void:
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame
		return
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if root.is_empty():
		return
	img.save_jpg(root.path_join(tag + ".jpg"), 0.92)
	if sheet:
		img.resize(_cell.x, _cell.y, Image.INTERPOLATE_BILINEAR)
		img.convert(Image.FORMAT_RGB8)
		_shots.append(img)


func _sheet() -> void:
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if _shots.is_empty() or root.is_empty():
		return
	var rows := ceili(_shots.size() / float(COLUMNS))
	var sheet := Image.create(_cell.x * COLUMNS, _cell.y * rows, false, Image.FORMAT_RGB8)
	for i in _shots.size():
		sheet.blit_rect(_shots[i], Rect2i(Vector2i.ZERO, _cell), Vector2i(i % COLUMNS, i / COLUMNS) * _cell)
	sheet.save_jpg(root.path_join("death_sheet.jpg"), 0.9)
