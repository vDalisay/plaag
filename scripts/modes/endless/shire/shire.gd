extends Node3D
## The Shire (GLOSSARY: Shire; docs/adr/0011, docs/plan/shire.md): the land
## between runs, a printed scroll map. The Lead Rat walks it with a small Colony at
## its heels (the real Lead Rat and the real Colony sim, with the run's own
## controls: move, and hold Surge) to a landmark and bites through its door.
##
##   - The scroll (shire_scroll.gd, laid out by shire_land.gd) is one flat sheet
##     of cold paper on the ground, under the page pass: each Area a small black
##     vignette joined by white roads, the river, woods and fields; the camera
##     close, panning over it. It lies on a desk of dark planks with an inkwell,
##     a candle, dividers and coins about it, in the light of a window to the
##     north-west: panes of sun with the mullions' shadows across them, the room's
##     shade round them and clouds drifting over (shire_print.gdshader; the page
##     pass hatches the shade).
##   - The map lives: the river runs, smoke rises from the chimneys, flags
##     stream from the towers, the boat rocks at the jetty, crows wheel over the
##     Plague Pits and the candle burns, all in drawings twelve a second (still
##     under reduced motion).
##   - A landmark grows a little while the Lead Rat stands on it (on its picture
##     or before its door, Land.zone()), and its plate rises with the one verb.
##   - Each reached Area has its landmark on the scroll; an Area not reached
##     lies under ink (shire_page.gd) and cannot be walked into. The first
##     time the Shire is shown after a run reached a new Area, the camera turns to
##     it and the ink is cut away from it once (Run.shire_revealed). Any input
##     cuts the rest away at once.
##   - On a threshold its plate rises (shire_plate.gd). Hold Surge on it and the
##     Colony swarms it and gnaws it through in GNAW_TIME seconds, bites and
##     splinters flying, the door breaking in stages; let go or walk off and the
##     damage heals back over HEAL_TIME. Through an Area's, a fresh run starts there
##     at its step (Run.start_in); through the Nest's burrow, the Nest; through the
##     Starstone, the Telling with every beat earned, and back here.
##   - After a run the Lead Rat stands in front of the threshold it left from.
##   - The Areas a run has walked on from (or won at the road's end) lie ravaged
##     (Run.is_ravaged()): their landmarks in ruins, their land laid waste, the
##     paper burnt at its edges (shire_scroll.gd). The first time the Shire is shown
##     after an Area fell, before any reveal, the camera turns to it and fire runs
##     out from its landmark over its land in drawings twelve a second, the standing
##     map burning into the ruined one behind it (shire_print.gdshader), and the
##     ruin is saved as shown (Run.shire_ravaged). Any input burns the rest down at
##     once. Crows wheel over every ruin.
##   - ESC goes back to the title.
##
## Flags (after `--`; the title opens the Shire for them): --shire opens it;
## --shire-reached=<id> makes that Area the furthest reached for this launch;
## --shire-reveal plays the reveal of the furthest reached Area again;
## --shire-ravage[=<id>] plays the ravage of the last ravaged Area (or of <id>)
## again; --shire-won counts an Archangel beaten for this launch (so the road's last
## Area, reached, lies ravaged);
## --shire-film=<name>[,...] and --shire-check are the film and the check
## (shire_check.gd). --rats=<n> sets the swarm (default START_RATS).

const Land := preload("res://scripts/modes/endless/shire/shire_land.gd")
const Scroll := preload("res://scripts/modes/endless/shire/shire_scroll.gd")
const Page := preload("res://scripts/modes/endless/shire/shire_page.gd")
const Plate := preload("res://scripts/modes/endless/shire/shire_plate.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
const LeadFigure := preload("res://scripts/modes/endless/lead_figure.gd")
const ChainMarks := preload("res://scripts/modes/endless/chain_marks.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
## Not drawn here: preloaded so the street scripts (and the cycles among them) are
## first loaded on the main thread. Loaded first on the loading screen's thread,
## going from here into a run, Godot leaks them at exit (the check fails on it).
const _STREETS := preload("res://scripts/town/field_chunk.gd")
const STORY_SCENE := "res://scenes/ui/story.tscn"
const TITLE_SCENE := "res://scenes/ui/title.tscn"
const PRINT := preload("res://shaders/ink/shire_print.gdshader")
const RIVER := preload("res://shaders/ink/shire_river.gdshader")

## The heights the prints lie at over the sheet (all under the black page's 0.06).
const DESK_Y := -0.03
const RIVER_Y := 0.005
const REGION_Y := 0.008
const MARK_Y := 0.012
const FRONT_Y := 0.014
const ANIM_Y := 0.016
const BITES_Y := 0.022
const CROW_Y := 0.03
## Drawings a second of everything that moves.
const FPS := 12.0
## A landmark's sizes, drawing by drawing, while it grows under the Lead Rat (it
## overshoots a little and settles) and while it shrinks back.
const GROW := [1.0, 1.05, 1.1, 1.145, 1.12]
const SHRINK := [1.0, 1.03, 1.07, 1.12, 1.12]
## The boat's rocking, a pose every quarter second (radians).
const ROCK := [0.0, 0.045, 0.0, -0.045]
## The anims' drawings a second, and the candle's flame and the ruins' fires in their
## uneven orders (the fires' smoke rises in turn).
const ANIM_FPS := {"smoke": 4.0, "flag": 6.0, "crow": 5.0, "flame": 8.0, "blaze": 9.0, "blaze_s": 9.0, "plume": 6.0,
		"sheep": 1.5, "walker": 5.0, "walker_w": 5.0}
const FLAME_ORDER := [0, 1, 2, 1, 3, 0, 2, 3]
const BLAZE_ORDER := [0, 2, 1, 3, 5, 4, 1, 0, 3, 2, 4, 5]
## A sheep keeps its head down in the grass, and lifts it now and then.
const SHEEP_ORDER := [0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1]
const ORDERS := {"flame": FLAME_ORDER, "blaze": BLAZE_ORDER, "blaze_s": BLAZE_ORDER, "sheep": SHEEP_ORDER}
## How far the candle's warmth reaches in the page's inks (metres; page.gdshader warm_at).
const CANDLE_WARM := 17.0
## The Lead Rat's own light (the user's ask of 2026-12-10; page.gdshader glow_at): how
## far it reaches (metres). Only the stationary fires flicker.
const GLOW_REACH := 7.5
var _light_at := Vector3.INF
## The flicker's poses a second.
const FLICKER_FPS := 8.0
## The river is drawn whole on its ribbon, this many metres each side of its line
## (shire_river.gdshader), its current running this many metres a second.
const RIVER_HALF := 1.3
const STREAM := 0.8
## How fast the blood first runs down from the ruin, metres a second: off the ruin
## down its trickle, then down the river.
const BLOOD_FRONT := 3.0
## The fires' light (the user's ask of 2026-12-10): how far a great fire's reaches on
## the black, where it is cut along the edges facing it (metres; a small one's by its
## size), and on the paper, where it is hatched; the middle of its light from the
## fire's foot, in its flames; and how much it swells and sinks as it flickers.
const FIRE_REACH := 6.0
const FIRE_HATCH := 5.0
const FIRE_MIDDLE := Vector2(0.15, -1.8)
## The light on the paper pools on the ground in front of the fire's foot, clear of
## its flames, whose hearts stay bone.
const FIRE_FOOT := Vector2(0.1, 0.7)
const FIRE_FLICKER := 0.15
## The crows over the Plague Pits: [middle offset from its base, radius x, radius z,
## radians a second, start].
const CROWS := [[Vector2(0.5, -9.5), 6.0, 2.6, 0.32, 0.0], [Vector2(0.5, -9.5), 4.6, 2.0, 0.32, 2.4],
		[Vector2(-1.0, -8.0), 7.2, 3.0, -0.24, 4.1]]

## The crows over each other ruin, as CROWS but their middle off the top of its
## print, so they wheel over the sky and not over its black.
const RUIN_CROWS := [[Vector2(0.0, -1.7), 5.2, 1.5, 0.3, 0.7], [Vector2(1.0, -0.9), 3.8, 0.9, -0.36, 3.0]]
## Crows wheeling over the open land (the user's ask of 2026-12-11, the map more
## alive), as CROWS but their middle on the map.
const WILD_CROWS := [[Vector2(14.0, -1.5), 5.5, 2.2, 0.26, 0.5], [Vector2(13.0, -2.0), 3.8, 1.5, -0.31, 2.2],
		[Vector2(-31.0, 9.5), 6.0, 2.4, 0.22, 1.3]]
## Folk on the roads, going about: [the road (Land.ROADS), the stretch of it they
## walk to and fro (from and to, as parts of its length), metres a second, and where
## on their round they start (a part of it)].
const WALKERS := [[5, 0.28, 0.9, 0.55, 0.1], [0, 0.04, 0.7, 0.5, 0.62], [2, 0.08, 0.92, 0.45, 0.35]]
## How far south of the road's middle a walker's feet are.
const WALK_OFF := 0.25
## A ravage: the fire's run from the landmark out over its land (seconds), how far
## it runs (past 1 its front is past the farthest thing it burns), its depth in
## metres, and how far out (metres) it must be before the landmark falls.
const BURN_TIME := 2.4
const BURN_END := 1.34
const BURN_BAND := 1.8
const BURN_STRIKE := 2.2

## The rats at the Lead Rat's heel, in a conga line (shire_colony.gd; the user's ask
## of 2026-12-10: ten at the most, where the plan had a swarm of 30).
const START_RATS := 10
## Owner decision: a threshold is gnawed through in half a second of Surge.
const GNAW_TIME := 0.5
## Let go, the damage heals back over this long.
const HEAL_TIME := GNAW_TIME * 2.0 / 3.0
## Seconds between the bites and splinters thrown while gnawing.
const BITE_GAP := 0.03
## After the last drawing of the break, this long before the scene goes.
const BREAK_HOLD := 0.35
## The view's least height: close enough that the Lead Rat and its swarm read on
## the scroll, which is larger than the screen and is panned over.
const VIEW := 28.0
## The paper's colour, a cold pale bone, as the page pass prints it.
const PAPER := Color8(224, 239, 251)
## The reveal: the camera turns to the patch, the page is cut, the camera holds,
## then turns back (seconds).
const TURN := 0.6
const HOLD_AFTER := 0.3
const FOURTH_INK := Color("6b6355")

var places := {}              # id -> {"holder", "pivot", "pose", "bites", "marker", "stage", "prints"}
## The open place the Lead Rat stands on ("" for none).
var over := ""
var page: Page
var plate: Plate
## The place being gnawed, how far through (0..1), and whether it broke.
var gnawing := ""
var gnawed := 0.0
var broke := ""
var leaving := false
## Reveals still to play, and the one playing.
var reveals: Array[String] = []
var revealing := ""
var _reveal_t := 0.0
## Ravages still to play, the one playing, and its fire: id -> {"mats", "anims"
## ([holder, where, of the ruin]), "front", "crows", "from", "reach"}.
var ravages: Array[String] = []
var ravaging := ""
var _ravage_t := 0.0
var _burn := -1.0
var _burnt_down := false
var _struck := false
var _ravage_gen := 0
var _back: Tween
var _burning := {}
var _bite_left := 0.0
var _body: StaticBody3D
var _walls := {}              # patch id -> CollisionShape3D
var _crown: Texture2D
var _crown_layer: Control
var _page_mat: ShaderMaterial
var _figure: Node3D
var _rng := RandomNumberGenerator.new()
var _scroll: Scroll
var _reduced := false
var _clock := 0.0
var _ticks := 0
var _anims: Array = []        # {"mesh", "frames", "fps", "phase"}
var _crows: Array = []        # {"node", "middle", "rx", "rz", "speed", "start"}
var _walkers: Array = []      # {"node", "anim", "path", "along", "from", "to", "speed", "start", "east", "west"}
var _boat: Node3D
var _water: ShaderMaterial    # the river's
var _trickles: Array[ShaderMaterial] = []   # the blood's runs off the ruins into it
var _bled := {}               # id: true for each Area the river bleeds below
var _blood_front := 1.0e6     # metres below the head the blood has run to yet
var _flicker := 0
var _fires: Array = []        # {"node", "size"}: the fires burning in the ruins
var _lit_mats: Array[ShaderMaterial] = []   # every print the fires may light

@onready var _rat: Node3D = $LeadRat
@onready var _colony: Node3D = $Colony
@onready var _camera: Camera3D = $Camera3D


func _enter_tree() -> void:
	$Camera3D.swarm_view = true
	$Camera3D.least_view = VIEW
	_use_four_inks()
	var rats := START_RATS
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rats="):
			rats = clampi(int(arg.trim_prefix("--rats=")), 0, START_RATS)
	$Colony.start_adults = rats


func _ready() -> void:
	# In the Shire only Surge gnaws doors. Save the Swipe for the Round.
	_rat._bite.enabled = false
	# Launched as the first scene (a check), the save may not be read yet.
	set_process(false)
	set_process_unhandled_input(false)
	if not Run.is_node_ready():
		await Run.ready
	_apply_flags()
	_rng.seed = 1351
	_reduced = UiKit.reduce_motion()
	_setup_light()
	_body = StaticBody3D.new()
	_body.name = "Bounds"
	add_child(_body)
	ravages = Run.pending_ravages()
	LoadingScreen.pump()
	_lay_land()
	LoadingScreen.pump()
	_lay_places()
	LoadingScreen.pump()
	_lay_bounds()
	reveals = Run.pending_reveals()
	page = Page.new()
	page.name = "BlackPage"
	add_child(page)
	page.lay(Land.covered(Run, reveals), UiKit.reduce_motion())
	page.cut_done.connect(_on_cut)
	for id: String in Land.covered(Run, reveals):
		_wall(id, true)
	_install_nav()
	# The Lead Rat in front of the threshold it left from.
	var at := Land.stand(Run.shire_at)
	_rat.position = at
	# Turned in its drawing, not as a whole: the Lead Rat turns its drawing to the way
	# it goes in its own frame, so a turned rat walked backwards (the user's find of
	# 2026-12-11).
	_rat.rotation.y = 0.0
	var drawing: Node3D = _rat.get("_visual") as Node3D
	if drawing != null:
		drawing.rotation.y = PI
	_colony.lead = _rat
	_colony.street_defaults()
	# The view may go out past the rolls and the torn edge onto the desk.
	_camera.set("bounds", Land.PAPER.grow_individual(12.0, 10.0, 12.0, 10.0))
	_camera.call("snap")
	if DisplayServer.get_name() != "headless":
		_figure = LeadFigure.attach(_rat, _Ink.new())
		_crown_layer = Control.new()
		_crown_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_crown_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_crown_layer.draw.connect(_draw_crown)
		var ui := CanvasLayer.new()
		ui.name = "UI"
		ui.layer = 5
		add_child(ui)
		ui.add_child(_crown_layer)
		plate = Plate.new()
		plate.name = "Plate"
		ui.add_child(plate)
		_print_crown()
	set_process(true)
	set_process_unhandled_input(true)
	if not reveals.is_empty() or not ravages.is_empty():
		_begin_moments.call_deferred()
	for arg in OS.get_cmdline_user_args():
		if (arg.begins_with("--shire-film") or arg == "--shire-check") and not get_tree().root.has_node("ShireCheck"):
			var check := preload("res://scripts/modes/endless/shire/shire_check.gd").new()
			check.name = "ShireCheck"
			get_tree().root.add_child.call_deferred(check)
			break


## Once a launch: the flags stand for the launch, not for each visit.
func _apply_flags() -> void:
	if get_tree().root.has_meta(&"shire_flags"):
		return
	get_tree().root.set_meta(&"shire_flags", true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shire-reached="):
			var id := arg.trim_prefix("--shire-reached=")
			if Areas.has_id(id):
				Run.furthest_area = id
				# The Areas before it were cut free long since.
				for other: String in Areas.ids():
					if Areas.index_of(other) > 0 and Areas.index_of(other) <= Areas.index_of(id) and not other in Run.shire_revealed:
						Run.shire_revealed.append(other)
				# And those before it burnt down long since.
				for other: String in Areas.ids():
					if Areas.index_of(other) < Areas.index_of(id) and not other in Run.shire_ravaged:
						Run.shire_ravaged.append(other)
	if "--shire-won" in OS.get_cmdline_user_args():
		Run.mode_progress["archangels_beaten"] = maxi(1, int(Run.mode_progress.get("archangels_beaten", 0)))
		Run.mode_progress["last_won_area"] = Areas.ids().back()
	if "--shire-reveal" in OS.get_cmdline_user_args():
		Run.shire_revealed.erase(Run.furthest_area)
	for arg in OS.get_cmdline_user_args():
		if arg == "--shire-ravage" or arg.begins_with("--shire-ravage="):
			var which := arg.trim_prefix("--shire-ravage").trim_prefix("=")
			if which == "":
				for id: String in Areas.ids():
					if Run.is_ravaged(id):
						which = id
			Run.shire_ravaged.erase(which)


# ---------------------------------------------------------------- the look
func _setup_light() -> void:
	var sun := $Sun as DirectionalLight3D
	sun.rotation_degrees = Vector3(-50.0, -45.0, 0.0)
	sun.light_color = Color.WHITE
	sun.light_energy = 1.0
	sun.directional_shadow_max_distance = 110.0


## The page in four inks from the first second, as a run's street is printed
## (round.gd _use_four_inks), the enemy's ink printed on it.
func _use_four_inks() -> void:
	var overlay := get_node_or_null("Camera3D/ParchmentOverlay") as MeshInstance3D
	if overlay == null or not overlay.material_override is ShaderMaterial:
		return
	_page_mat = (overlay.material_override as ShaderMaterial).duplicate() as ShaderMaterial
	overlay.material_override = _page_mat
	_page_mat.set_shader_parameter("palette_mix", 0.0)
	_page_mat.set_shader_parameter("pal_keys", 1.0)
	_page_mat.set_shader_parameter("pal_fourth", FOURTH_INK)
	_page_mat.set_shader_parameter("early_chroma", Ink.EARLY_CHROMA)
	_page_mat.set_shader_parameter("pal_edge", 0.06)
	# The scroll's paper is cold, and it is not burnt round the picture's edge.
	_page_mat.set_shader_parameter("pal_cream", PAPER)
	_page_mat.set_shader_parameter("scroll_edges", Vector2(Land.PAPER.end.x, Land.PAPER.end.y))
	_page_mat.set_shader_parameter("edge_burn", 0.0)
	# The candle warms the inks round it and keeps lantern's night off them.
	var candle := _candle_at()
	_page_mat.set_shader_parameter("warm_at", Vector4(candle.x, candle.z, CANDLE_WARM, 1.0))
	var env := ($WorldEnvironment as WorldEnvironment).environment.duplicate() as Environment
	env.background_color = Color.BLACK
	($WorldEnvironment as WorldEnvironment).environment = env
	EnemyInk.print_on(_page_mat)
	tree_exiting.connect(EnemyInk.lift.bind(_page_mat))


# ---------------------------------------------------------------- the scroll
## The desk, the printed sheet on it in tiles laid flat and unshaded, and the
## river (none headless: nothing is printed there).
func _lay_land() -> void:
	_scroll = Scroll.new()
	for id: String in Areas.ids():
		if Run.is_ravaged(id) and not id in ravages:
			_scroll.ravaged.append(id)
	_scroll.ravaging = ravages.duplicate()
	if DisplayServer.get_name() == "headless":
		return
	var whole := _scroll.svg(true)
	var desk := MeshInstance3D.new()
	desk.name = "Desk"
	var plane := PlaneMesh.new()
	plane.size = Vector2(320.0, 200.0)
	desk.mesh = plane
	desk.position = Vector3(0.0, DESK_Y, 0.0)
	var desk_mat := _print_mat(null)
	desk_mat.set_shader_parameter("desk", true)
	desk.material_override = desk_mat
	desk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(desk)
	for t: Array in Scroll.tiles(whole):
		var r: Rect2 = t[0]
		var tile := _quad(self, r, t[1], 0.0)
		tile.name = "Sheet"
	_lay_river()


## A print's material: the window's light on it, cut out where it is bare. The
## texture is clamped, or the filter reaches round to its far edge and a seam shows
## where two tiles meet.
func _print_mat(tex: Texture2D) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = PRINT
	if tex != null:
		mat.set_shader_parameter("print_tex", tex)
	mat.set_shader_parameter("motion", 0.0 if _reduced else 1.0)
	mat.set_shader_parameter("candle_at", _candle_at())
	_lit_mats.append(mat)
	return mat


## The candle on the desk: the foot of its flame and its height (shire_light.gdshaderinc).
static func _candle_at() -> Vector3:
	var c: Vector2 = Scroll.PROPS["candle"]
	return Vector3(c.x, Scroll.CANDLE_H, c.y)


## A print laid flat over world `r` (metres) at height `y`, under `parent` (whose
## own place is taken off).
func _quad(parent: Node3D, r: Rect2, tex: Texture2D, y: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = r.size
	m.mesh = plane
	var at := Vector3(r.get_center().x, y, r.get_center().y)
	m.position = at - (parent.global_position if parent.is_inside_tree() else parent.position)
	m.material_override = _print_mat(tex)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m


## The river, drawn whole on a ribbon laid along it (shire_river.gdshader): braided
## strands of teal, its banks peeling, cuts running down with the current, a wake
## below each bridge; left out where the bridges are drawn over it, and frayed where
## it runs off the torn paper (the sheet prints none of it). Where it bleeds below a
## ravaged Area (Land.BLEEDS) one of its strands runs red.
func _lay_river() -> void:
	_water = _river_mat()
	var bridges := PackedVector2Array(Land.BRIDGES)
	_water.set_shader_parameter("bridges", bridges)
	_water.set_shader_parameter("bridges_n", bridges.size())
	var path: Array = _scroll.smooth(Land.RIVER, 0.5)
	add_child(_ribbon("River", path, RIVER_HALF, _water, true))
	for id: String in Land.BLEEDS:
		if Run.is_ravaged(id) and not id in ravages:
			_bleed(id)


func _river_mat() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = RIVER
	mat.set_shader_parameter("motion", 0.0 if _reduced else 1.0)
	mat.set_shader_parameter("speed", STREAM)
	return mat


## A ribbon `half` metres each side of `path`, UV.x metres along it and UV.y across
## (0 on its east side, as the river runs south); `on_paper` leaves out what runs off
## the torn paper (as the sheet drew the river), and tells the shader its `reach`.
func _ribbon(node_name: String, path: Array, half: float, mat: ShaderMaterial, on_paper: bool) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := 0.0
	var last_l := Vector3.ZERO
	var last_r := Vector3.ZERO
	var last_u := 0.0
	var open := false
	var reach := Vector2(INF, -INF)
	for i in path.size():
		var p: Vector2 = path[i]
		if i > 0:
			along += p.distance_to(path[i - 1])
		var a: Vector2 = path[maxi(i - 1, 0)]
		var b: Vector2 = path[mini(i + 1, path.size() - 1)]
		var n := (b - a).normalized().orthogonal() * half
		var l := Vector3(p.x + n.x, RIVER_Y, p.y + n.y)
		var r := Vector3(p.x - n.x, RIVER_Y, p.y - n.y)
		if on_paper and (p.y < Land.PAPER.position.y + 0.9 or p.y > Land.PAPER.end.y - 0.9):
			open = false
			continue
		reach = Vector2(minf(reach.x, along), maxf(reach.y, along))
		if open:
			for v: Array in [[last_l, Vector2(last_u, 0)], [l, Vector2(along, 0)], [last_r, Vector2(last_u, 1)],
					[last_r, Vector2(last_u, 1)], [l, Vector2(along, 0)], [r, Vector2(along, 1)]]:
				st.set_uv(v[1])
				st.add_vertex(v[0])
		last_l = l
		last_r = r
		last_u = along
		open = true
	if on_paper:
		mat.set_shader_parameter("reach", reach)
	var m := MeshInstance3D.new()
	m.name = node_name
	m.mesh = st.commit()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## The river bleeds below `id` (Land.BLEEDS): its west strand runs red from where
## the blood comes in, and the blood runs into it off the ruin down its trickle
## (Land.TRICKLES). `fresh`: it begins now (the fire has reached the water), so the
## blood runs down from the ruin; otherwise it bled before and runs red to its end.
func _bleed(id: String, fresh := false) -> void:
	if _water == null or _bled.has(id):
		return
	var span: Vector3 = Land.BLEEDS[id]
	var head := _along_at(span.x)
	var breaks := _along_at(span.y)
	var ends := _along_at(span.z)
	var running := fresh and not _reduced
	var path: Array = _scroll.smooth(Land.TRICKLES.get(id, []), 0.25) if Land.TRICKLES.has(id) else []
	var run_len := 0.0
	for i in range(1, path.size()):
		run_len += (path[i] as Vector2).distance_to(path[i - 1])
	_water.set_shader_parameter("blood", Vector4(head, breaks, ends, 1.0))
	if path.size() >= 2:
		var mat := _river_mat()
		mat.set_shader_parameter("trickle", true)
		mat.set_shader_parameter("trickle_len", run_len)
		mat.set_shader_parameter("half_m", 0.3)
		mat.set_shader_parameter("blood", Vector4(head, breaks, ends, 1.0))
		add_child(_ribbon("Trickle_" + id, path, 0.3, mat, false))
		_trickles.append(mat)
	# The front starts at the trickle's head, off the ruin, and runs down into the river.
	_blood_front = -run_len if running else 1.0e6
	_set_blood_front()
	_bled[id] = true


func _set_blood_front() -> void:
	_water.set_shader_parameter("blood_run", _blood_front)
	for m: ShaderMaterial in _trickles:
		m.set_shader_parameter("blood_run", _blood_front)


## Metres along the river (its ribbon's measure) where it first comes down to `z`.
func _along_at(z: float) -> float:
	var path: Array = _scroll.smooth(Land.RIVER, 0.5)
	var along := 0.0
	for i in range(1, path.size()):
		var p0: Vector2 = path[i - 1]
		var p1: Vector2 = path[i]
		if p1.y >= z:
			return along + p0.distance_to(p1) * clampf((z - p0.y) / maxf(p1.y - p0.y, 0.0001), 0.0, 1.0)
		along += p0.distance_to(p1)
	return along


## How far the water that bleeds below `id` lies from its landmark (metres).
func _water_from(id: String) -> float:
	# The blood starts off the ruin down its trickle once the fire is at its head.
	if Land.TRICKLES.has(id):
		return (Land.TRICKLES[id][0] as Vector2).distance_to(Land.base(id))
	var span: Vector3 = Land.BLEEDS[id]
	var most := INF
	for p: Vector2 in _scroll.smooth(Land.RIVER, 0.5):
		if p.y > span.x and p.y < span.y:
			most = minf(most, p.distance_to(Land.base(id)))
	return most


## Each place: its landmark printed apart on a pivot at its foot (it grows from
## there), the bites printed over its door while it is gnawed, and the marker its
## Surge goes for. Then the boat, the things on the desk, and what moves. An Area
## whose ravage is to play is laid both ways, standing over its ruin, its land over
## its waste, and its fire's front over both, unlit.
func _lay_places() -> void:
	var box := Scroll.GNAW_BOX
	var shown := DisplayServer.get_name() != "headless"
	for id: String in Land.places():
		var holder := Node3D.new()
		holder.name = "Place_" + id
		add_child(holder)
		var pivot := Node3D.new()
		pivot.name = "Mark"
		var base := Land.base(id)
		pivot.position = Vector3(base.x, 0.0, base.y)
		holder.add_child(pivot)
		if _scroll.prints.has(id):
			var pr: Dictionary = _scroll.prints[id]
			_quad(pivot, pr["rect"], Scroll.texture(pr["svg"]), MARK_Y).name = "Picture"
		var bites := MeshInstance3D.new()
		bites.name = "Bites"
		var plane := PlaneMesh.new()
		plane.size = box.size
		bites.mesh = plane
		bites.position = Land.door(id) + Vector3(box.get_center().x, BITES_Y, box.get_center().y) - pivot.position
		bites.material_override = _print_mat(null)
		bites.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bites.visible = false
		pivot.add_child(bites)
		var marker := Node3D.new()
		marker.name = "GnawAt"
		marker.position = Land.door(id) + Vector3(0.0, 0.0, 0.9)
		holder.add_child(marker)
		holder.visible = not Land.is_area(id) or Run.is_reached(id)
		places[id] = {"holder": holder, "pivot": pivot, "pose": 0, "bites": bites, "marker": marker, "stage": 0, "prints": {}}
	for id: String in ravages:
		var b := Land.base(id)
		_burning[id] = {"mats": [], "anims": [], "front": null, "crows": [], "from": b,
				"rect": Land.waste(id).merge(Land.foot(id)).grow(3.0)}
		if shown and places.has(id) and (places[id]["pivot"] as Node3D).has_node("Picture"):
			_burns_in(id, (places[id]["pivot"] as Node3D).get_node("Picture"), 1)
	if not shown:
		for id: String in _burning:
			_burning[id]["reach"] = _reach(id)
		return
	for what: String in _scroll.prints:
		if places.has(what):
			continue
		var pr: Dictionary = _scroll.prints[what]
		if "@" in what:
			var of := what.get_slice("@", 0)
			var kind := what.get_slice("@", 1)
			var on: Node3D = places[of]["pivot"] if kind == "ruin" else self
			var q := _quad(on, pr["rect"], Scroll.texture(pr["svg"]), MARK_Y if kind == "ruin" else REGION_Y)
			q.name = kind.capitalize()
			if _burning.has(of):
				_burns_in(of, q, 1 if kind == "land" else 2)
			continue
		var inside: String = pr["in"]
		var parent: Node3D = places[inside]["pivot"] if places.has(inside) else self
		if what == "boat":
			var pv: Vector2 = pr["pivot"]
			_boat = Node3D.new()
			_boat.name = "Boat"
			parent.add_child(_boat)
			_boat.global_position = Vector3(pv.x, 0.0, pv.y)
			_quad(_boat, pr["rect"], Scroll.texture(pr["svg"]), ANIM_Y)
		else:
			var picture := _quad(parent, pr["rect"], Scroll.texture(pr["svg"]), MARK_Y)
			picture.name = what.capitalize()
			if Scroll.PROPS.has(what):
				(picture.material_override as ShaderMaterial).set_shader_parameter("desk_prop", true)
	var frames := {}
	for what: String in _scroll.anims:
		var list: Array[Texture2D] = []
		for svg_text: String in _scroll.anims[what]["frames"]:
			list.append(Scroll.texture(svg_text))
		frames[what] = list
	for k in _scroll.spots.size():
		var s: Array = _scroll.spots[k]
		var inside: String = s[1]
		var of := inside.get_slice("@", 0)
		var parent: Node3D = places[of]["pivot"] if places.has(of) else self
		var at: Vector2 = s[2]
		# A fire's smoke lies under its flames.
		var holder := _add_anim(parent, s[0], frames[s[0]], k * 0.37, ANIM_Y - (0.001 if s[0] == "plume" else 0.0))
		holder.global_position = Vector3(at.x, 0.0, at.y)
		if s[0] == "blaze" or s[0] == "blaze_s":
			_fires.append({"node": holder, "size": 1.0 if s[0] == "blaze" else 0.6})
			# A fire's own drawing is not lit by the fires.
			((holder.get_child(0) as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("fire_lit", false)
		if _burning.has(of):
			var of_ruin := inside.ends_with("@ruin")
			holder.visible = not of_ruin
			(_burning[of]["anims"] as Array).append([holder, at, of_ruin])
	for id: String in places:
		if id != "pits" and not Run.is_ravaged(id):
			continue
		var over_it: Node3D = places[id]["holder"]
		var list: Array = CROWS if id == "pits" else RUIN_CROWS
		var middle := Land.base(id)
		if id != "pits":
			var key := id + "@ruin" if _scroll.prints.has(id + "@ruin") else id
			if _scroll.prints.has(key):
				middle.y = (_scroll.prints[key]["rect"] as Rect2).position.y
		for k in list.size():
			var c: Array = list[k]
			var crow := _add_anim(over_it, "crow", frames["crow"], k * 0.5 + 0.2, CROW_Y)
			_crows.append({"node": crow, "middle": middle + (c[0] as Vector2), "rx": c[1], "rz": c[2], "speed": c[3], "start": c[4]})
			# Over a ruin still to burn, they come once it has.
			if id != "pits" and _burning.has(id):
				crow.visible = false
				(_burning[id]["crows"] as Array).append(crow)
	for c: Array in WILD_CROWS:
		var crow := _add_anim(self, "crow", frames["crow"], float(c[4]) * 0.3, CROW_Y)
		_crows.append({"node": crow, "middle": c[0], "rx": c[1], "rz": c[2], "speed": c[3], "start": c[4]})
	for w: Array in WALKERS:
		var path: Array = _scroll.smooth(Land.ROADS[w[0]], 0.5)
		var along := PackedFloat32Array([0.0])
		for i in range(1, path.size()):
			along.append(along[i - 1] + (path[i] as Vector2).distance_to(path[i - 1]))
		var holder := _add_anim(self, "walker", frames["walker"], float(w[4]), ANIM_Y)
		_walkers.append({"node": holder, "anim": _anims[-1], "path": path, "along": along, "from": float(w[1]) * along[-1],
				"to": float(w[2]) * along[-1], "speed": w[3], "start": w[4], "east": frames["walker"], "west": frames["walker_w"]})
	_step_crows()
	_step_walkers()
	for id: String in _burning:
		var r: Rect2 = _burning[id]["rect"]
		var front := _quad(self, r, null, FRONT_Y)
		front.name = "Fire_" + id
		front.visible = false
		_burning[id]["front"] = front
		_burns_in(id, front, 3)
		_burning[id]["reach"] = _reach(id)
		_set_burn(id, -1.0, 0.0)


## A print `m` of `id`'s ravage burns as `side` (shire_print.gdshader); the fire's
## front is laid over it too.
func _burns_in(id: String, m: MeshInstance3D, side: int) -> void:
	var b: Dictionary = _burning[id]
	var mat := m.material_override as ShaderMaterial
	mat.set_shader_parameter("burn_side", side)
	mat.set_shader_parameter("burn_band", BURN_BAND)
	(b["mats"] as Array).append(mat)
	if side != 3:
		var at := m.global_position if m.is_inside_tree() else m.position
		var size := (m.mesh as PlaneMesh).size
		b["rect"] = (b["rect"] as Rect2).merge(Rect2(Vector2(at.x, at.z) - size * 0.5, size).grow(1.6))


## How far the fire of `id` must run (metres) to burn all it covers.
func _reach(id: String) -> float:
	var b: Dictionary = _burning[id]
	var r: Rect2 = b["rect"]
	var from: Vector2 = b["from"]
	var most := 1.0
	for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		most = maxf(most, from.distance_to(c))
	return most * 0.82


## One of the drawings that play in turn, under `parent`, on a node of its own
## (returned) that stands where the drawing's origin is.
func _add_anim(parent: Node3D, kind: String, frames: Array[Texture2D], phase: float, y: float) -> Node3D:
	var r: Rect2 = _scroll.anims[kind]["rect"]
	var holder := Node3D.new()
	holder.name = kind.capitalize()
	parent.add_child(holder)
	var m := _quad(holder, r, frames[0], y)
	m.position = Vector3(r.get_center().x, y, r.get_center().y)
	_anims.append({"mesh": m, "frames": frames, "fps": ANIM_FPS.get(kind, 6.0), "phase": phase, "order": ORDERS.get(kind, [])})
	return holder


func _box(centre: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = centre + Vector3(0, size.y * 0.5, 0)
	_body.add_child(cs)


## Four walls round the land.
func _lay_bounds() -> void:
	var r := Land.LAND
	for b: Array in [[Vector3(r.get_center().x, 0, r.position.y - 0.5), Vector3(r.size.x + 4, 3, 1)],
			[Vector3(r.get_center().x, 0, r.end.y + 0.5), Vector3(r.size.x + 4, 3, 1)],
			[Vector3(r.position.x - 0.5, 0, r.get_center().y), Vector3(1, 3, r.size.y + 4)],
			[Vector3(r.end.x + 0.5, 0, r.get_center().y), Vector3(1, 3, r.size.y + 4)]]:
		_box(b[0], b[1])


## An unreached patch walled off (or opened again).
func _wall(id: String, shut: bool) -> void:
	if shut and not _walls.has(id):
		var r := Land.patch(id)
		var shape := BoxShape3D.new()
		shape.size = Vector3(r.size.x, 3.0, r.size.y)
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position = Vector3(r.get_center().x, 1.5, r.get_center().y)
		_body.add_child(cs)
		_walls[id] = cs
	elif not shut and _walls.has(id):
		(_walls[id] as Node).queue_free()
		_walls.erase(id)
	_install_blockers()


## The Colony's ground: the paper, the pictures' feet and the inked patches laid
## over it.
func _install_nav() -> void:
	var none: Array[Dictionary] = []
	_colony.setup_nav(Land.LAND.grow(2.0), none)
	_install_blockers()


func _install_blockers() -> void:
	if _colony == null or _colony.sim == null:
		return
	var list: Array[Dictionary] = []
	for cs: Node in _body.get_children():
		var shape := (cs as CollisionShape3D).shape as BoxShape3D
		if shape == null or cs.is_queued_for_deletion():
			continue
		var p: Vector3 = (cs as CollisionShape3D).position
		list.append({"xf": Transform3D(Basis.IDENTITY, Vector3(p.x, 0, p.z)), "half": Vector2(shape.size.x, shape.size.z) * 0.5})
	_colony.set_dynamic_blockers(get_instance_id(), list)


# ---------------------------------------------------------------- each frame
## The pointer within this of a threshold's marker (m) points at it.
const POINT_ON := 6.0

func _process(delta: float) -> void:
	if _crown_layer != null:
		_crown_layer.queue_redraw()
	_clock += delta
	while _clock >= 1.0 / FPS:
		_clock -= 1.0 / FPS
		_tick()
	_light(delta)
	if ravaging != "":
		_step_ravage(delta)
		return
	if revealing != "":
		_step_reveal(delta)
		return
	if leaving:
		return
	over = _over()
	if plate != null:
		plate.want(over)
		plate.progress(gnawed if gnawing != "" and gnawing == over else 0.0)
	var at := over
	var surging := bool(_rat.get("surging"))
	# Surge goes where the pointer is (docs/adr/0012): a threshold is gnawed when
	# the pointer is on it, or on the Lead Rat standing at it.
	var aimed: Vector3 = _rat.get("surge_point")
	# A pad's circle, wherever it is tilted, Surges onto the threshold the Lead Rat
	# stands on: the plate says "Hold R stick", and RT does it too.
	if at != "" and is_finite(aimed.x) and not UiKit.is_gamepad():
		var door: Vector3 = (places[at]["marker"] as Node3D).global_position
		if Vector2(aimed.x - door.x, aimed.z - door.z).length() > POINT_ON:
			surging = false
	if at != "" and surging and broke == "":
		if at != gnawing:
			gnawed = 0.0
		gnawing = at
		gnawed = minf(1.0, gnawed + delta / GNAW_TIME)
		_colony.gnaw_at = places[at]["marker"]
		_bite_left -= delta
		if _bite_left <= 0.0:
			_bite_left = maxf(0.0, _bite_left + BITE_GAP)
			_throw_bite(at)
		if gnawed >= 1.0:
			_break(at)
	else:
		_colony.gnaw_at = null
		if gnawing != "":
			gnawed = maxf(0.0, gnawed - delta / HEAL_TIME)
			if gnawed <= 0.0:
				_show_leaf(gnawing, 0.0)
				gnawing = ""
	if gnawing != "":
		_show_leaf(gnawing, gnawed)


func _unhandled_input(event: InputEvent) -> void:
	if ravaging != "" and _is_press(event):
		get_viewport().set_input_as_handled()
		_skip_ravages()
		return
	if revealing != "" and _is_press(event):
		get_viewport().set_input_as_handled()
		page.finish()
		return
	if event.is_action_pressed("pause") and not leaving and revealing == "" and ravaging == "":
		get_viewport().set_input_as_handled()
		leaving = true
		Run.go(TITLE_SCENE, false)


static func _is_press(event: InputEvent) -> bool:
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		return event.is_pressed() and not event.is_echo()
	return false


## A drawing's worth of time (twelve a second): the landmark under the Lead Rat
## grows a size and the others shrink one, and what moves takes its next drawing.
## Under reduced motion a landmark takes its size at once and nothing moves.
func _tick() -> void:
	_ticks += 1
	for id: String in places:
		var p: Dictionary = places[id]
		var want := id == over and revealing == "" and ravaging == ""
		var pose: int = p["pose"]
		if _reduced:
			pose = GROW.size() - 1 if want else 0
		else:
			pose = mini(pose + 1, GROW.size() - 1) if want else maxi(pose - 1, 0)
		p["pose"] = pose
		var s: float = GROW[pose] if want else SHRINK[pose]
		(p["pivot"] as Node3D).scale = Vector3(s, 1.0, s)
	_fire_light()
	if _blood_front < 1.0e5 and _water != null:
		_blood_front += BLOOD_FRONT / FPS
		_set_blood_front()
	if _reduced:
		return
	var t := _ticks / FPS
	for a: Dictionary in _anims:
		var frames: Array[Texture2D] = a["frames"]
		var k := int(floor(t * float(a["fps"]) + float(a["phase"]) * frames.size()))
		var order: Array = a["order"]
		var f: int = order[k % order.size()] if not order.is_empty() else k % frames.size()
		((a["mesh"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("print_tex", frames[f])
	_step_crows()
	_step_walkers()
	if _boat != null:
		_boat.rotation.y = ROCK[int(t * 4.0) % ROCK.size()]
	_flicker = int(t * FLICKER_FPS)


## Follow the travelling figure between physics ticks. Re-centre at once
## on a new sheet or a long jump so the old road is never lit.
func _light(delta: float) -> void:
	if _page_mat == null:
		return
	var at := _rat.global_position
	if _light_at.distance_squared_to(at) > 9.0:
		_light_at = at
	else:
		_light_at = _light_at.lerp(at, 1.0 - exp(-28.0 * delta))
	_page_mat.set_shader_parameter("glow_at", Vector4(_light_at.x, _light_at.z, GLOW_REACH, 1.0))


## The fires' light in this pose (shire_print.gdshader `fires`, page.gdshader
## `fires_at`): every fire that is drawn now, its light swelling and sinking with its
## flicker (steady under reduced motion).
func _fire_light() -> void:
	if _fires.is_empty():
		return
	var on_black := PackedVector4Array()
	var on_paper := PackedVector4Array()
	for i in _fires.size():
		var f: Dictionary = _fires[i]
		var node: Node3D = f["node"]
		if on_black.size() >= 12 or not node.is_visible_in_tree():
			continue
		var z: float = f["size"]
		var p := node.global_position
		var flick := _flick(i + 1)
		var at := Vector2(p.x, p.z) + FIRE_MIDDLE * z
		on_black.append(Vector4(at.x, at.y, FIRE_REACH * z * (1.0 + 0.5 * FIRE_FLICKER * flick), 0.85 + FIRE_FLICKER * flick))
		var foot := Vector2(p.x, p.z) + FIRE_FOOT * z
		on_paper.append(Vector4(foot.x, foot.y, FIRE_HATCH * z * (1.0 + FIRE_FLICKER * flick), 1.0))
	var n := on_black.size()
	on_black.resize(12)
	on_paper.resize(12)
	for m: ShaderMaterial in _lit_mats:
		m.set_shader_parameter("fires", on_black)
		m.set_shader_parameter("fires_n", n)
	if _page_mat != null:
		_page_mat.set_shader_parameter("fires_at", on_paper)
		_page_mat.set_shader_parameter("fires_n", n)


## The flicker of light `i` in this pose, -1..1.
func _flick(i: int) -> float:
	if _flicker == 0:
		return 0.0
	return fposmod(sin(_flicker * 12.9898 + i * 78.233) * 43758.5453, 1.0) * 2.0 - 1.0


## The crows where they are on their rounds, at this drawing's time.
func _step_crows() -> void:
	var t := _ticks / FPS
	for c: Dictionary in _crows:
		var a := float(c["start"]) + float(c["speed"]) * t
		var m: Vector2 = c["middle"]
		(c["node"] as Node3D).position = Vector3(m.x + cos(a) * float(c["rx"]), 0.0, m.y + sin(a) * float(c["rz"])) - (c["node"] as Node3D).get_parent().global_position


## Folk on the roads walk their stretch to and fro, facing the way they go.
func _step_walkers() -> void:
	var t := _ticks / FPS
	for w: Dictionary in _walkers:
		var span: float = float(w["to"]) - float(w["from"])
		var m := fposmod(float(w["start"]) * span * 2.0 + float(w["speed"]) * t, span * 2.0)
		var on: float = float(w["from"]) + (m if m < span else span * 2.0 - m)
		var path: Array = w["path"]
		var along: PackedFloat32Array = w["along"]
		var i := clampi(along.bsearch(on), 1, path.size() - 1)
		var a: Vector2 = path[i - 1]
		var b: Vector2 = path[i]
		var p := a.lerp(b, clampf((on - along[i - 1]) / maxf(along[i] - along[i - 1], 0.001), 0.0, 1.0))
		(w["anim"] as Dictionary)["frames"] = w["east"] if (b.x >= a.x) == (m < span) else w["west"]
		var node := w["node"] as Node3D
		node.position = Vector3(p.x, 0.0, p.y + WALK_OFF) - node.get_parent().global_position


## The open place whose landmark the Lead Rat stands on (Land.zone()), the nearest
## door's if two, or "".
func _over() -> String:
	var best := ""
	var best_d := INF
	var p := Vector2(_rat.global_position.x, _rat.global_position.z)
	for id: String in Land.open_places(Run):
		if not places.has(id) or not (places[id]["holder"] as Node3D).visible:
			continue
		if not Land.zone(id).has_point(p):
			continue
		var d := p.distance_to(Vector2(Land.door(id).x, Land.door(id).z))
		if d < best_d:
			best_d = d
			best = id
	return best


func _show_leaf(id: String, share: float) -> void:
	var stage := clampi(int(floor(share * Scroll.STAGES + 0.0001)), 0, Scroll.STAGES)
	var p: Dictionary = places[id]
	if int(p["stage"]) == stage:
		return
	p["stage"] = stage
	var bites: MeshInstance3D = p["bites"]
	bites.visible = stage > 0 and DisplayServer.get_name() != "headless"
	if not bites.visible:
		return
	var prints: Dictionary = p["prints"]
	if not prints.has(stage):
		prints[stage] = Scroll.texture(Scroll.gnaw_svg(id, stage))
	(bites.material_override as ShaderMaterial).set_shader_parameter("print_tex", prints[stage])


## Teeth on the door: a bite's red and its splinters thrown, at a spot on it.
func _throw_bite(id: String) -> void:
	var d := Land.door(id)
	var spot := d + Vector3(_rng.randf_range(-1.1, 1.1), _rng.randf_range(0.2, 1.2), 0.5)
	var out := Vector3(_rng.randf_range(-0.6, 0.6), 0.4, 1.0).normalized()
	Vfx.play(get_tree(), &"door_dust", spot, out, 0.7)
	if _rng.randf() < 0.55:
		Vfx.play(get_tree(), &"nibble", spot, out, 1.0)
	if plate != null:
		plate.bite()


## Through: the door bursts, and after a breath the run (or the Nest, or the
## Telling) comes in behind the swarm.
func _break(id: String) -> void:
	broke = id
	leaving = true
	_show_leaf(id, 1.0)
	var d := Land.door(id)
	Vfx.play(get_tree(), &"boss_break", d + Vector3(0, 1.0, 0.6), Vector3(0, 0, 1), 1.2)
	Vfx.play(get_tree(), &"door_dust", d + Vector3(0, 0.6, 0.6), Vector3(0, 0.3, 1), 1.4)
	GameFeel.shake_camera(get_tree(), 0.35)
	if plate != null:
		plate.want("")
	get_tree().create_timer(BREAK_HOLD).timeout.connect(_go_through.bind(id))


func _go_through(id: String) -> void:
	match id:
		"nest":
			Run.shire_at = "nest"
			Run.save_run()
			Run.open_nest()
		"starstone":
			Run.shire_at = "starstone"
			Run.save_run()
			get_tree().root.set_meta(&"story_after", "shire")
			Run.go(STORY_SCENE, true)
		"night":
			Run.shire_at = "night"
			Run.save_run()
			Run.start_first_night()
		_:
			Run.start_in(id)


# ---------------------------------------------------------------- ravages
## The ravages, then the reveals, once the swarm has run off the picture.
func _begin_moments() -> void:
	var t := get_node_or_null("/root/Transition")
	while not can_process() or (t != null and bool(t.call("is_running"))):
		await get_tree().process_frame
	_next_ravage()


func _next_ravage() -> void:
	if ravages.is_empty():
		ravaging = ""
		_next_reveal()
		return
	ravaging = ravages.pop_front()
	_ravage_t = 0.0
	_burn = -1.0
	_burnt_down = false
	_struck = false
	var b := Land.base(ravaging)
	_camera.set("hold_at", Vector3(b.x, 0.0, b.y))
	_rat.set_physics_process(false)
	_rat.set("velocity", Vector3.ZERO)
	if plate != null:
		plate.want("")
	if _burning.has(ravaging) and _burning[ravaging]["front"] != null:
		(_burning[ravaging]["front"] as Node3D).visible = true


## The camera turns to the landmark, then the fire runs out from it, a drawing at a
## time; under reduced motion it has burnt at once.
func _step_ravage(delta: float) -> void:
	_ravage_t += delta
	_camera.set("hold", 1.0 if _reduced else clampf(_ravage_t / TURN, 0.0, 1.0))
	if _burnt_down or (_ravage_t < TURN and not _reduced):
		return
	var t := floorf((_ravage_t - TURN) * FPS) / FPS
	var run := clampf(t / BURN_TIME, 0.0, 1.0)
	var burn := BURN_END if _reduced or run >= 1.0 else lerpf(-0.02, BURN_END, run)
	if burn == _burn:
		return
	_burn = burn
	_set_burn(ravaging, burn, floorf(t * FPS))
	var reach: float = _burning[ravaging]["reach"] if _burning.has(ravaging) else 20.0
	if not _struck and burn * reach >= BURN_STRIKE:
		_struck = true
		var d := Land.door(ravaging)
		Vfx.play(get_tree(), &"boss_break", d + Vector3(0, 1.4, 0.6), Vector3(0, 0.4, 1), 1.4)
		Vfx.play(get_tree(), &"door_dust", d + Vector3(0, 0.8, 0.6), Vector3(0, 0.5, 1), 1.6)
		GameFeel.shake_camera(get_tree(), 0.3)
	if burn >= BURN_END:
		_burnt_down = true
		_finish_ravage(ravaging)
		var gen := _ravage_gen
		get_tree().create_timer(HOLD_AFTER).timeout.connect(func() -> void:
			if gen != _ravage_gen:
				return
			_back = create_tween()
			_back.tween_method(func(v: float) -> void: _camera.set("hold", v), 1.0, 0.0, TURN)
			_back.finished.connect(func() -> void:
				if gen == _ravage_gen:
					_next_ravage()))


## The fire of `id` run `burn` of its reach, its tongues licked as drawing `step`:
## what it has passed is ruin, its smoke and flames with it.
func _set_burn(id: String, burn: float, step: float) -> void:
	if not _burning.has(id):
		return
	var b: Dictionary = _burning[id]
	for mat: ShaderMaterial in b["mats"]:
		mat.set_shader_parameter("burn", burn)
		mat.set_shader_parameter("burn_step", step)
		mat.set_shader_parameter("burn_from", b["from"])
		mat.set_shader_parameter("burn_reach", b.get("reach", 20.0))
	var from: Vector2 = b["from"]
	var reach: float = b.get("reach", 20.0)
	for a: Array in b["anims"]:
		var passed := from.distance_to(a[1]) / reach <= burn
		(a[0] as Node3D).visible = passed == bool(a[2])
	# Once the fire is at the water, the river bleeds, and the blood runs down from it.
	if Land.BLEEDS.has(id) and burn * reach >= _water_from(id):
		_bleed(id, true)


## `id` burnt down: its ruin stands, its fire is out, the crows come, and it is saved.
func _finish_ravage(id: String) -> void:
	_set_burn(id, BURN_END + 0.5, 0.0)
	if _burning.has(id):
		var front: Node3D = _burning[id]["front"]
		if front != null:
			front.visible = false
		for crow: Node3D in _burning[id]["crows"]:
			crow.visible = true
	Run.mark_ravaged(id)


## Any input: every ravage left burns down at once, and the reveals follow.
func _skip_ravages() -> void:
	_ravage_gen += 1
	if _back != null and _back.is_valid():
		_back.kill()
	for id: String in [ravaging] + ravages:
		_finish_ravage(id)
	ravages.clear()
	_camera.set("hold", 0.0)
	_next_ravage()


# ---------------------------------------------------------------- reveals


func _next_reveal() -> void:
	if reveals.is_empty():
		revealing = ""
		_camera.set("hold", 0.0)
		_rat.set_physics_process(true)
		return
	revealing = reveals.pop_front()
	_reveal_t = 0.0
	if places.has(revealing):
		(places[revealing]["holder"] as Node3D).visible = true
	var r := Land.patch(revealing)
	_camera.set("hold_at", Vector3(r.get_center().x, 0, r.get_center().y))
	_rat.set_physics_process(false)
	_rat.set("velocity", Vector3.ZERO)
	if plate != null:
		plate.want("")


func _step_reveal(delta: float) -> void:
	_reveal_t += delta
	var turn := clampf(_reveal_t / TURN, 0.0, 1.0)
	if UiKit.reduce_motion():
		turn = 1.0
	_camera.set("hold", turn)
	if turn >= 1.0 and not page.is_cutting() and page.covers(revealing):
		page.cut_away(revealing)


func _on_cut(id: String) -> void:
	Run.mark_revealed(id)
	_wall(id, false)
	get_tree().create_timer(HOLD_AFTER).timeout.connect(func() -> void:
		var back := create_tween()
		back.tween_method(func(v: float) -> void: _camera.set("hold", v), 1.0, 0.0, TURN)
		back.finished.connect(_next_reveal))


# ---------------------------------------------------------------- the crown
## The Lead Rat's crown, in our yellow, over its head (chain_marks.gd's).
func _print_crown() -> void:
	var px := ChainMarks.PRINT * ChainMarks.UNIT * Woodcut.pixel_scale(_crown_layer)
	_crown = Woodcut.raster(Vector2(30, 26), [[ChainMarks.CROWN, Woodcut.INK, 2.0], [ChainMarks.CROWN_FACE, ChainMarks.YELLOW, 0.0],
			[ChainMarks.CROWN_CUTS, Woodcut.INK, 0.0], [ChainMarks.CROWN_GEMS, Woodcut.RED, 0.0]], px)


func _draw_crown() -> void:
	if _crown == null or _figure == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var at := _crown_layer.get_global_transform().affine_inverse() * cam.unproject_position(_figure.head.global_position)
	var metre := _crown_layer.size.y / cam.size
	at.y -= maxf(0.14 * metre, 5.0)
	var s := ChainMarks.CROWN_LEAST * (_crown_layer.size.y / 720.0) / 30.0
	_crown_layer.draw_texture_rect(_crown, Rect2(at - Vector2(15 + Woodcut.PAD, 24 + Woodcut.PAD) * s, Vector2(30 + Woodcut.PAD * 2.0, 26 + Woodcut.PAD * 2.0) * s), false)


## The two materials the Lead Rat's figure is cut in (street_figures.gd ink(),
## rim()), without the street's pools.
class _Ink:
	extends Node
	const BODY := preload("res://shaders/ink/ink_titan.gdshader")
	const RIM := preload("res://shaders/ink/ink_titan_rim.gdshader")

	func ink(tint: Color, rim_tint: Color, width: float, tones := true) -> ShaderMaterial:
		var body := ShaderMaterial.new()
		body.shader = BODY
		body.set_shader_parameter("tint", tint)
		body.set_shader_parameter("vertex_tones", tones)
		if width > 0.0:
			body.next_pass = rim(rim_tint, width)
		return body

	func rim(tint: Color, width: float) -> ShaderMaterial:
		var edge := ShaderMaterial.new()
		edge.shader = RIM
		edge.set_shader_parameter("tint", tint)
		edge.set_shader_parameter("rim_width", width)
		return edge
