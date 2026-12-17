extends Node3D
## The Church's hours: who comes when, what they share (their figures, the holy
## light, what flies off), and what the Archangel's death is worth.

const Foundry := preload("res://scripts/modes/endless/bosses/foundry.gd")
const Cast := preload("res://scripts/modes/endless/church/cast.gd")
const Light := preload("res://scripts/modes/endless/church/light.gd")
const Bits := preload("res://scripts/modes/endless/church/bits.gd")
const People := preload("res://scripts/modes/endless/church/people.gd")
const Works := preload("res://scripts/modes/endless/church/works.gd")
## The street foes' own drawings (docs/work/gods/anim/church.md).
const InquisitorMeshes := preload("res://scripts/modes/endless/church/inquisitor_meshes.gd")
const BellMeshes := preload("res://scripts/modes/endless/church/bell_meshes.gd")
const ReliquaryMeshes := preload("res://scripts/modes/endless/church/reliquary_meshes.gd")
const Seraph := preload("res://scripts/modes/endless/church/seraph.gd")
const CherubCast := preload("res://scripts/modes/endless/church/cherub_cast.gd")
const ForswornCast := preload("res://scripts/modes/endless/church/forsworn_cast.gd")
const Encounter := preload("res://scripts/modes/endless/church/encounter.gd")
const Page := preload("res://scripts/modes/endless/church/page.gd")
const Hourglass := preload("res://scripts/modes/endless/hourglass.gd")
const Areas := preload("res://scripts/modes/endless/areas.gd")
const KINDS := {
	"reliquary": preload("res://scripts/modes/endless/church/reliquary.gd"),
	"reliquary_end": preload("res://scripts/modes/endless/church/reliquary_sealed.gd"),
	"inquisitor": preload("res://scripts/modes/endless/church/inquisitor.gd"),
	"bell": preload("res://scripts/modes/endless/church/bell.gd"),
	"bell_end": preload("res://scripts/modes/endless/church/bell_sealed.gd"),
	"inquisitor_end": preload("res://scripts/modes/endless/church/inquisitor_sealed.gd"),
	"cherub_end": preload("res://scripts/modes/endless/church/cherub_sealed.gd"),
	"archangel": preload("res://scripts/modes/endless/church/archangel.gd"),
	# Not an end boss: called under the Hanged King's tree with the King's signet.
	"forsworn": preload("res://scripts/modes/endless/church/forsworn_sealed.gd"),
}
const ORDER := ["reliquary", "inquisitor", "bell", "archangel"]
const TITLES := ["The Reliquary", "The Inquisitor", "The Bell of Saint Roch", "The Archangel"]
const Clock := preload("res://scripts/modes/endless/area_clock.gd")
var HOURS: Array:
	get:
		return Clock.ABBEY if game != null and game.get("area_id") == "abbey" else Clock.CHURCH
## Hue-and-Cry-style build-up immediately before the Archangel lands.
const ARCHANGEL_WARN := 6.0
const ARCHANGEL_TOAST := "The Archangel"

## Emitted ARCHANGEL_WARN seconds before the Archangel lands at `at` (Square centre).
## Sealed-arena code may connect here to warn or quiet the street before spawn("archangel").
signal archangel_announced(at: Vector3, warn_seconds: float)

var game: Node
var next := 0
var began := 0.0
var pilgrimages := 0
var wins := 0
var arrived := 0
var run_name := ""
var end_boss_beaten := ""
var active := {}                # kind -> who is fought now
var going: Array[Encounter] = []   # beaten, and still falling
var page := Page.new()
var cast: Cast
var seraph: Cast                # the Archangel's own, flat to the page
var light := Light.new()
var bits := Bits.new()
var log: Array = []             # [kind, seconds it took, rats it took], for the probe
var last_us := 0
var peak_us := 0
var archangel_warning := false
var archangel_announced_at := -1.0    # town-seconds when the last announcement fired
var archangel_announcements := 0
## True from the announcement's end until the Archangel it heralded reads it: it then
## comes down short, without a landing light of its own, so the landing is told once.
var archangel_heralded := false
var _draw_left := 0.0
var _task := -1
var _blocks := {}
var _angel := {}
var _country := false
var _angel_task := -1
var _ward_ready := false
var _printing := ""
var _archangel_at := -1.0             # --archangel-at=<s> (elapsed seconds), for films
var _archangel_forced := false
var _archangel_kind := "archangel"
var _archangel_warn_elapsed := 0.0
var _archangel_due := 0.0
var _archangel_spot := Vector3.INF
var _archangel_patch: Light.Patch = null
var _archangel_feather_left := 0.0
var _archangel_beats := 0


func _ready() -> void:
	game = get_parent()
	page.game = game
	game.get_node("HUD").add_child(page)
	page.walk_on.connect(_walk_on)
	page.end_here.connect(_end_here)
	cast = Cast.new()
	add_child(cast)
	seraph = Cast.new()
	add_child(seraph)
	add_child(light)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--archangel-at="):
			_archangel_at = maxf(0.5, float(arg.trim_prefix("--archangel-at=")))
			next = HOURS.size() - 1
	if DisplayServer.get_name() != "headless":
		_country = end_boss_kind() == "cherub_end"
		_task = WorkerThreadPool.add_task(_cut.bind(_country))


func _cut(country: bool) -> void:
	var all := People.list()
	all.merge(Works.list())
	all.merge(InquisitorMeshes.list())
	all.merge(BellMeshes.list())
	all.merge(ReliquaryMeshes.list())
	if country:
		all.merge(CherubCast.list())
		all.merge(ForswornCast.list())
	for key: String in all:
		all[key].prepare()
	_blocks = all
	# Published with _blocks when _task is joined. A street spawn can
	# start uploading without waiting for the Seraph.
	_angel_task = WorkerThreadPool.add_task(_cut_angel)


func _cut_angel() -> void:
	var angel := Seraph.list()
	for key: String in angel:
		angel[key].prepare()
	_angel = angel


## A Ward and a forced encounter can arrive before the trickle has
## reached them. Only the gallery needs the whole edition at once.
func _print(all_now := true, kind := "gallery") -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not all_now and not Foundry.CutQueue.upload_slot():
		return
	var start := Time.get_ticks_usec()
	_printing = kind if all_now else "street_cast"
	_upload(all_now, kind)
	Foundry.CutQueue.hitch("_print", _printing, start)


func _upload(all_now: bool, kind: String) -> void:
	if _task >= 0:
		if not all_now and not Run.task_done(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	# Forced fights and the gallery can request any cast, in any Area.
	if all_now and not _country and kind in ["gallery", "cherub_end", "forsworn"]:
		_country = true
		var cut := Time.get_ticks_usec()
		var extra := CherubCast.list()
		extra.merge(ForswornCast.list())
		for key: String in extra:
			extra[key].prepare()
		_blocks.merge(extra)
		Foundry.CutQueue.hitch("cut", "cherub+forsworn", cut)
	if kind == "ward":
		_ward_ready = true
	for key: String in _blocks.keys():
		if all_now and not _needed(kind, key):
			continue
		if not all_now:
			_printing = key
		var start := Time.get_ticks_usec()
		cast.pool(key, _blocks[key].mesh(cast), ForswornCast.slots(key, CherubCast.slots(key, _street_slots(key))), _blocks[key].throws)
		Foundry.CutQueue.hitch("commit", key, start)
		_blocks.erase(key)
		if not all_now:
			return
	if all_now and kind not in ["archangel", "gallery"]:
		return
	if _angel_task >= 0:
		if not all_now and not Run.task_done(_angel_task):
			return
		WorkerThreadPool.wait_for_task_completion(_angel_task)
		_angel_task = -1
	for key: String in _angel.keys():
		if not all_now:
			_printing = key
		var flat: bool = Seraph.FLAT.any(func(start_of: String) -> bool: return key.begins_with(start_of))
		var start := Time.get_ticks_usec()
		seraph.pool(key, _angel[key].mesh(seraph, 0.10 if flat else 0.12, 16.0, 1, flat), Seraph.SLOTS.get(key, 1))
		Foundry.CutQueue.hitch("commit", key, start)
		_angel.erase(key)
		if not all_now:
			return


## Street cast only. Include the shared escorts, loose pieces, shades
## and the fallen drawings kept by the feast.
func _needed(kind: String, key: String) -> bool:
	if kind == "gallery":
		return true
	if kind == "ward":
		return key in ["kneel", "bear0", "candle0"]
	if key in ["spear", "shard"] or key.begins_with("puff"):
		return true
	match kind.trim_suffix("_end"):
		"archangel":
			return key in KINDS.archangel.SHADE_KEYS or key in ["feather", "quill", "seal_pillar"]
		"cherub", "forsworn":
			return key.begins_with(kind.trim_suffix("_end") + "_")
	if key.begins_with("fall_") or key.begins_with("tired_") or key.begins_with("pike") or key == "kneel":
		return true
	if kind.begins_with("inquisitor"):
		return key.begins_with("inq_") or key in ["link", "staff", "rope", "pole"]
	if key.begins_with("censer") or key.begins_with("whirl"):
		return true
	if kind.begins_with("bell"):
		return key.begins_with("ring") or key.begins_with("pull") or key.begins_with("bell") or key in ["cart", "wheel", "rope", "link"]
	return key.begins_with("shrine") or key.begins_with("bear") or key.begins_with("heave") or key.begins_with("candle") or key.begins_with("relic") or key == "pole"


## How many of a street foe's drawings can be on the page at once.
func _street_slots(key: String) -> int:
	return InquisitorMeshes.slots(key, BellMeshes.slots(key, ReliquaryMeshes.slots(key, Works.SLOTS.get(key, 12))))


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	if _angel_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_angel_task)
		_angel_task = -1


func holds_page() -> bool:
	if page.waiting() or page.won:
		return true
	# A hand earned during a tell or its opening is dealt between attacks.
	for kind: String in active:
		var foe: Node = active[kind]
		var enc := foe as Encounter
		if enc != null and enc.great != null and enc.great.active():
			return true
		match kind:
			"bell":
				if foe.state in [foe.WINDING, foe.HANGING, foe.RUNNING, foe.KNELL]:
					return true
			"reliquary":
				if foe.state in [foe.HAND, foe.SETDOWN]:
					return true
			"inquisitor":
				if foe.state in [foe.CASTING, foe.HAUL, foe.OPEN, foe.BRAND, foe.SENTENCE]:
					return true
			"reliquary_end":
				if foe.state in [foe.WARD1_OPENING, foe.WARD1_BLAZING, foe.WARD1_EXHAUSTED, foe.WARD2_INTRO_STATE, foe.WARD2_BLAZE]:
					return true
			"bell_end":
				if foe.state in [foe.WARD1_WIND, foe.WARD1_HANG, foe.WARD1_EXHAUSTED, foe.WARD2_INTRO_STATE, foe.WARD2_TOLL]:
					return true
			"inquisitor_end":
				if foe.state in [foe.KNEEL, foe.EXHAUSTED] or foe.state == foe.FIGHT and not (foe.blows.is_empty() and foe.chains.is_empty()):
					return true
			"cherub_end":
				if foe.state in [foe.LOWERED, foe.EXHAUSTED] or foe.state == foe.FIGHT and not foe.blows.is_empty():
					return true
			"forsworn":
				if foe.state in [foe.LOWERED, foe.EXHAUSTED] or foe.state == foe.FIGHT and not foe.blows.is_empty():
					return true
			"archangel":
				if foe.state in [foe.STRIKE_WARN, foe.STRIKE, foe.JUDGE_WARN, foe.JUDGE, foe.OPEN, foe.SHIFT]:
					return true
	for actor in going:
		if actor.clock < (7.0 if actor.get_script() == KINDS.archangel else 4.2 if actor.get_script() in [KINDS.reliquary_end, KINDS.bell_end, KINDS.inquisitor_end, KINDS.cherub_end, KINDS.forsworn] else 2.8):
			return true
	return false


## The Hourglass holds a Church foe for its first CHURCH_SECONDS only, and never
## the Archangel, a Ward or its exhaustion, or a tell already begun: what is
## scripted plays out whole.
func _held(kind: String, e: Encounter) -> bool:
	if not Hourglass.church_held() or kind in ["archangel", "reliquary_end", "bell_end", "inquisitor_end", "cherub_end", "forsworn"] or e.over or e.raid.active or e.raid.exhausted > 0.0:
		return false
	if e.great != null and e.great.active():
		return false
	var foe: Node = e
	match kind:
		"bell":
			return foe.state not in [foe.WINDING, foe.HANGING, foe.RUNNING, foe.KNELL]
		"reliquary":
			return foe.state not in [foe.HAND, foe.SETDOWN]
		"inquisitor":
			return foe.state not in [foe.CASTING, foe.HAUL, foe.OPEN, foe.BRAND, foe.SENTENCE]
	return true


func _quiet() -> bool:
	return game.director.has_ended() or game.picker.visible or game.awakening.playing() or game.announce.playing() or page.visible


## Seconds since this Area opened. Pilgrimage only affects the Year.
func town_seconds() -> float:
	return game.director.area_elapsed() if game != null and game.director != null else 0.0


func due_seconds(index: int) -> float:
	return HOURS[index]


## Current Area's end boss id and display title from the road table (areas.gd).
func end_boss_kind() -> String:
	if game != null and game.get("area_id") != null:
		return Areas.end_boss_of(str(game.get("area_id")))
	return "reliquary_end"


func end_boss_title() -> String:
	if game != null and game.get("area_id") != null:
		return Areas.end_boss_title_of(str(game.get("area_id")))
	return "The Reliquary"


func _begin_archangel_announce(forced: bool, land_at: float) -> void:
	_print(true, "archangel" if forced else end_boss_kind())
	archangel_warning = true
	_archangel_forced = forced
	_archangel_kind = "archangel" if forced else end_boss_kind()
	var toast_title: String = ARCHANGEL_TOAST if forced else end_boss_title()
	_archangel_warn_elapsed = 0.0
	_archangel_due = land_at
	_archangel_feather_left = 0.0
	_archangel_beats = 0
	archangel_announced_at = town_seconds()
	archangel_announcements += 1
	_archangel_spot = game.squares.prepare(game)
	if not _archangel_spot.is_finite():
		_archangel_spot = game._rat.global_position + Vector3(0.0, 0.0, -18.0)
	_archangel_spot.y = 0.0
	if _archangel_patch != null and not _archangel_patch.gone:
		_archangel_patch.close()
	_archangel_patch = light.open_holy(Light.ROUND, _archangel_spot, Vector3.RIGHT, Vector2(4.5 * Encounter.MARK, 1.0))
	var hud: Node = game.get_node_or_null("HUD")
	if hud != null:
		if hud.has_method("toast"):
			hud.toast("eye", toast_title)
		var marks: Variant = hud.get("_marks")
		if marks != null and marks.has_method("ring"):
			marks.call("ring", true)
	if not UiKit.reduce_motion():
		GameFeel.shake_camera(get_tree(), 0.18)
	archangel_announced.emit(_archangel_spot, ARCHANGEL_WARN)
	if forced:
		print("ARCHANGEL_ANNOUNCE t=%.1f town_s=%.1f" % [game.director.elapsed, archangel_announced_at])


func _step_archangel_announce(delta: float) -> void:
	if not archangel_warning or _quiet():
		return
	_archangel_warn_elapsed += delta
	var span: float = maxf(0.1, ARCHANGEL_WARN)
	var left: float = (_archangel_due - game.director.elapsed) if _archangel_forced else (_archangel_due - (town_seconds() - began))
	var u: float = clampf(1.0 - left / span, 0.0, 1.0)
	if _archangel_patch != null and not _archangel_patch.gone:
		var pulse := 0.0 if UiKit.reduce_motion() else 0.7 * (0.5 + 0.5 * sin(_archangel_warn_elapsed * 9.0))
		_archangel_patch.put(_archangel_spot, Vector3.RIGHT, Vector2((lerpf(4.5, 11.5, u) + pulse) * Encounter.MARK, 1.0))
		_archangel_patch.warn(u)
	_archangel_feather_left -= delta
	if _archangel_kind == "archangel" and _archangel_feather_left <= 0.0:
		_archangel_feather_left = lerpf(0.28, 0.10, u)
		var lead_pos: Vector3 = game._rat.global_position
		var anchor: Vector3 = _archangel_spot if _archangel_spot.is_finite() and game.dice.randf() < 0.35 else lead_pos
		var off := Vector3(game.dice.randf_range(-11.0, 11.0), game.dice.randf_range(7.0, 11.0), game.dice.randf_range(-8.0, 4.0))
		var vel := Vector3(game.dice.randf_range(-1.0, 1.0), -2.2, game.dice.randf_range(-0.6, 0.6))
		bits.toss("feather", anchor + off, vel, 2.8, game.dice.randf_range(1.2, 2.2), game.dice.randf_range(-1.4, 1.4), 0.0)
	if not UiKit.reduce_motion():
		if _archangel_beats == 0 and u >= 0.45:
			_archangel_beats = 1
			GameFeel.shake_camera(get_tree(), 0.30)
		elif _archangel_beats == 1 and u >= 0.82:
			_archangel_beats = 2
			GameFeel.shake_camera(get_tree(), 0.48)


func _clear_archangel_announce() -> void:
	archangel_warning = false
	_archangel_forced = false
	_archangel_warn_elapsed = 0.0
	_archangel_due = 0.0
	_archangel_feather_left = 0.0
	_archangel_beats = 0
	_archangel_spot = Vector3.INF
	if _archangel_patch != null and not _archangel_patch.gone:
		_archangel_patch.close()
	_archangel_patch = null


func _land_archangel() -> void:
	var was_forced := _archangel_forced
	var land_kind: String = _archangel_kind if _archangel_kind != "" else end_boss_kind()
	_clear_archangel_announce()
	_archangel_at = -1.0
	next = HOURS.size()
	if was_forced:
		print("ARCHANGEL_LAND t=%.1f town_s=%.1f" % [game.director.elapsed, town_seconds()])
	archangel_heralded = land_kind == "archangel"
	spawn(land_kind)
	if active.has(land_kind):
		game.arrivals.arrived("end")
	archangel_heralded = false


func _process(delta: float) -> void:
	if _task >= 0 or _angel_task >= 0 or not _blocks.is_empty() or not _angel.is_empty():
		_print(false)
	var final_kind: String = "archangel" if _archangel_at >= 0.0 else end_boss_kind()
	# The Church's hours wait while the Forsworn is fought under his tree.
	if next < HOURS.size() and not _quiet() and not active.has(final_kind) and not active.has("forsworn"):
		if _archangel_at >= 0.0 and next == HOURS.size() - 1:
			var elapsed: float = game.director.elapsed
			if elapsed >= maxf(0.0, _archangel_at - 10.0):
				game.squares.prepare(game)
			var warn_from := maxf(0.5, _archangel_at - ARCHANGEL_WARN)
			if not archangel_warning and elapsed >= warn_from and game.arrivals.ready("end", INF, ARCHANGEL_WARN):
				_begin_archangel_announce(true, maxf(_archangel_at, elapsed + ARCHANGEL_WARN))
			elif archangel_warning and elapsed >= _archangel_due and game.arrivals.ready("end"):
				_land_archangel()
		else:
			var since := town_seconds() - began
			var final := HOURS.size() - 1
			if since >= Clock.END - Clock.GAP:
				next = final
			var due := due_seconds(next)
			if since >= due - 10.0:
				game.squares.prepare(game)
			if next == final:
				if not archangel_warning and since >= due - ARCHANGEL_WARN:
					_begin_archangel_announce(false, due)
				if archangel_warning and since >= _archangel_due and game.arrivals.ready("end"):
					_land_archangel()
			elif since >= due and game.arrivals.ready("church"):
				var kind: String = ORDER[next % 3]
				spawn(kind)
				if active.has(kind):
					next += 1
					game.arrivals.arrived("church")
	if DisplayServer.get_name() == "headless":
		return
	var objectives := get_tree().get_nodes_in_group("raid_people")
	if objectives.is_empty() and active.is_empty() and going.is_empty() and bits.all.is_empty() and cast.get_meta(&"bare", true):
		return
	# A Ward may precede the first scheduled encounter.
	if not objectives.is_empty() and not _ward_ready:
		_print(true, "ward")
	# Crowded streets use two travel samples per authored pose. The attack
	# clocks, lights and deaths still advance every physics tick.
	_draw_left -= delta
	if _draw_left > 0.0 and game._colony.sim.rat_count() >= 200:
		return
	_draw_left = 1.0 / 24.0
	var t := Time.get_ticks_usec()
	cast.open(game._rat.global_position)
	for e: Encounter in active.values():
		e.draw()
	for e in going:
		if is_instance_valid(e.feast):
			e.draw()
		elif e.get_script() == KINDS.archangel:
			# Her plane is separate from the cast cleared each frame.
			seraph.start()
			seraph.finish()
	for ward: Node in objectives:
		ward.draw_people()
	bits.draw(cast)
	cast.finish()
	cast.set_meta(&"bare", objectives.is_empty() and active.is_empty() and going.is_empty() and bits.all.is_empty())
	last_us = Time.get_ticks_usec() - t
	peak_us = maxi(peak_us, last_us)


func _physics_process(delta: float) -> void:
	if game.director.has_ended():
		return
	_step_archangel_announce(delta)
	bits.step(delta)
	for kind: String in active.keys():
		var e: Encounter = active.get(kind)
		if e != null and not _held(kind, e):
			e.tick(delta)
	for i in range(going.size() - 1, -1, -1):
		going[i].tick(delta)
		if going[i].done:
			_keep_fall(going[i])
			going[i].queue_free()
			going.remove_at(i)


## What each fallen Church figure is drawn as once half its feast is eaten (feast.gd).
const HALVES := {"inq_fallen": "inq_half_eaten", "shrine1": "shrine_half_eaten", "ringer_fallen": "ringer_half_eaten",
	"cherub_fall3": "cherub_half_eaten", "forsworn_fall3": "forsworn_half_eaten", "angel_fallen": "angel_half_eaten"}


## Street encounters can outlive their killers by many streets. Retain
## their last drawing when the scheduler releases the encounter.
func _keep_fall(e: Encounter) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if e.get_script() == KINDS.archangel:
		if is_instance_valid(e.feast):
			e.feast.keep(seraph._pools, seraph._counts, {}, seraph.global_transform, HALVES)
		seraph.start()
		seraph.finish()
	elif is_instance_valid(e.feast):
		cast.begin()
		e.draw()
		e.feast.keep(cast._pools, cast._counts, {}, cast.global_transform, HALVES)


## Somewhere in a street, out of sight, `reach` metres off or a little more.
func entry(reach: float) -> Vector3:
	var lead: Vector3 = game._rat.global_position
	var view: Rect2 = game.crowd.view.grow(5.0)
	var best := Vector3.INF
	var best_score := INF
	for cell: Vector2i in game.chunks:
		var end := Vector3(cell.x, 0, cell.y) * 28.0
		for step: Vector3 in [Vector3.ZERO, Vector3(14, 0, 0), Vector3(0, 0, 14)]:
			var p := end + step
			var off := p - lead
			if off.length() < reach or off.length() > 60.0 or view.has_point(Vector2(p.x, p.z)) or game._colony.nav.is_blocked_xy(p.x, p.z):
				continue
			# From beside or up the page, where it is seen coming.
			var score: float = off.length() - 5.0 * absf(off.normalized().x) + 7.0 * off.normalized().z + game.dice.randf() * 5.0
			if score < best_score:
				best_score = score
				best = p
	return best


func unseen() -> Array:
	var marks := []
	for kind: String in active:
		var actor: Encounter = active[kind]
		var stamp := "reliquary" if kind == "reliquary_end" else ("bell_roch" if kind in ["bell", "bell_end"] else ("inquisitor" if kind == "inquisitor_end" else ("cherub" if kind == "cherub_end" else kind)))
		if not Woodcut.STAMPS.has(stamp):
			continue
		marks.append([actor.position + Vector3.UP, stamp, actor.burns(game._rat.position)])
	return marks


func spawn(kind: String) -> void:
	if active.has(kind) or game.director.has_ended() or not KINDS.has(kind):
		return
	var index := ORDER.find(kind)
	if (kind == "archangel" or kind == end_boss_kind()) and archangel_warning:
		_clear_archangel_announce()
	_print(true, kind)
	var actor: Encounter = KINDS[kind].new()
	var at := Vector3.INF
	if kind == "forsworn" and game.get("hanged") != null:
		# He climbs out of the roots of the Hanged King's tree, and seals the lea round it.
		at = game.hanged.middle
	else:
		at = game.squares.take(game)
	if not at.is_finite():
		at = game._rat.global_position + Vector3(0, 0, -18)
	at.y = 0.0
	arrived += 1
	active[kind] = actor
	actor.fallen.connect(_fallen.bind(kind), CONNECT_ONE_SHOT)
	actor.set_meta(&"since", game.director.elapsed)
	add_child(actor)
	actor.setup(self, at)
	var hunt := maxi(1, game.hunts + maxi(0, index) + 1)
	actor.raid.setup(game, actor, kind, actor.raid_meter(), hunt)
	if game.playground and game.playground.no_intro:
		return
	if game.crowd.abbey != null and kind in ["reliquary", "inquisitor", "bell"]:
		game.crowd.abbey.procession(index, at)
	var title: String = TITLES[index] if index >= 0 else ("The Reliquary" if kind == "reliquary_end" else ("The Bell of Saint Roch" if kind == "bell_end" else ("The Inquisitor" if kind == "inquisitor_end" else ("The Cherub" if kind == "cherub_end" else ("The Forsworn" if kind == "forsworn" else kind.capitalize())))))
	var plate_kind := "reliquary" if kind == "reliquary_end" else ("bell" if kind == "bell_end" else ("inquisitor" if kind == "inquisitor_end" else ("cherub" if kind == "cherub_end" else kind)))
	# The Archangel's old fallback is itself a full page.
	var card := page.arrival.bind(plate_kind, title)
	if kind == "archangel":
		card = game.plates.exterminator.bind("skull", title)
	game.announce.arrive(kind, title, actor, card)


func _fallen(kind: String) -> void:
	GameFeel.hitstop(get_tree(), 0.12, 0.08, 3, GameFeel.Stop.BOSS_DEATH)
	var actor: Encounter = active[kind]
	active.erase(kind)
	going.append(actor)
	log.append([kind, snappedf(game.director.elapsed - float(actor.get_meta(&"since")), 0.1), actor.taken])
	if game.playground:
		return # Keep the fall, leave the Trophy and the Telling out of the square.
	if kind == "forsworn":
		# Not the Area's end: the Countryside goes on. He gives the Champion's Sword,
		# which nothing else gives, and no more signets drop this run.
		game.signet.beaten = true
		if not game.director.has_ended():
			game.motes.drop(actor.position, 15.0)
			game.grant_trophy("champions_sword", true)
		return
	if kind != "archangel" and not game.director.has_ended():
		Run.earn("daughter")    # the Telling's daughter who would not
		game.motes.drop(actor.position, 15.0)
		var gifts: Array = game.trophy_pool()
		game.grant_trophy(gifts[0][1].id if gifts.size() else "", true)


## An Area's end boss has finished dying: offer End here / Walk on, or only
## the win at the end of the road (the Archangel).
func won(kind := "archangel") -> void:
	if game.playground or game.director.has_ended() or page.won:
		return
	end_boss_beaten = kind
	var cur_area: String = str(game.get("area_id")) if game != null and game.get("area_id") != null else Areas.first_id()
	var next_area: String = Areas.next_of(cur_area)
	if kind == "archangel":
		wins += 1
		run_name = "The Broken Halo"
		if not game.forms.is_empty():
			var names := PackedStringArray()
			for key: String in game.forms:
				names.append(game.Abominations.FORMS[key][0])
			run_name = " and ".join(names) + " and the Broken Halo"
		elif game.director.dead_count > 1000:
			run_name = "The Thousand Graves"
		Run.mode_progress["archangels_beaten"] = int(Run.mode_progress.get("archangels_beaten", 0)) + 1
		Run.mode_progress["last_won_run"] = run_name
		Run.mode_progress["last_won_area"] = cur_area
		Run.earn("crows")    # the Telling's crows
		Run.save_run()
		page.victory(run_name, false, true)
		return
	var boss_title: String = Areas.end_boss_title_of(cur_area) if kind == Areas.end_boss_of(cur_area) else (
		"The Reliquary" if kind == "reliquary_end" else ("The Bell of Saint Roch" if kind == "bell_end" else ("The Inquisitor" if kind == "inquisitor_end" else ("The Cherub" if kind == "cherub_end" else kind.capitalize())))
	)
	run_name = boss_title
	var page_title: String = Areas.name_of(cur_area)
	if page_title == "":
		page_title = boss_title
	page.victory(page_title, next_area != "", false)


func _walk_on() -> void:
	_clear_archangel_announce()
	_archangel_at = -1.0
	var cur_area: String = str(game.get("area_id")) if game != null and game.get("area_id") != null else Areas.first_id()
	var next_area: String = Areas.next_of(cur_area)
	if next_area != "" and game != null and game.has_method("snapshot_run"):
		var snap: Dictionary = game.call("snapshot_run") as Dictionary
		Run.walk_on_to(next_area, snap)


func _end_here() -> void:
	if end_boss_beaten == "archangel":
		game.director.end_round("archangel_beaten")
	else:
		game.director.end_round("area_beaten")


func record(result: Dictionary, info: Dictionary) -> void:
	if wins > 0:
		result.stats["archangels_beaten"] = wins
	if run_name != "":
		result.stats["run_name"] = run_name
	if result.reason == "archangel_beaten" and run_name != "":
		info.title = run_name
	elif result.reason == "area_beaten" and run_name != "":
		info.title = run_name
