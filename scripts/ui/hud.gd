## The run's HUD: woodcut marks with no boxes and no standing words (HUD round 6).
## Resident: the Lead Rat's health stands top left (hud_health.gd), the Colony's
## Adults under its head, Blight along the top as the head's own tail (meter.gd).
## Everything else comes when it matters and leaves:
## * the Exterminator's head and Infection gauge (top centre) while one lives;
## * a "+N" birth pulse, and Pestilence and Bones for a moment as they change;
## * the bell: it tolls at each step of Vigilance and the year it reached counts
##   up beside it, holds and fades; its eye opens with each Vigilance tier.
## * Right edge: toasts (at most TOAST_MAX; repeats of a kind merge).
## * Centre: the run's title card, the Exterminator's arrival banner and the
##   once-a-session Surge prompt; at the run's end the ResultsPanel. The `pause`
##   action opens the gnawed pause menu (menus/gnaw_menu.gd), never after the end.
## The WorldOverlay (Damage numbers, boss emblems, flying payouts, the boss
## arrow, the hit vignette) sits under the panels, unscaled; the panel root
## scales by Settings.hud_scale. A Lead Rat hit flashes the vignette, shakes
## the camera (follow_camera.shake), hit-stops (Engine.time_scale) and punches
## the ribs. Everything is read by property name; a mark hides while its source
## is missing. R restarts the Round on the results screen only with --dev.
## Debug: --results-test=<reason> ends the Round after 6 s with that reason,
## --pause-test opens the pause menu after 2 s, --toast-test fires one of each
## toast after 1 s.
extends CanvasLayer

const DropCard := preload("res://scripts/ui/hud_drop_card.gd")
const SkillSlot := preload("res://scripts/ui/hud_skill_slot.gd")
const Ward := preload("res://scripts/modes/endless/bosses/ward.gd")

const NONE := "—"
const MARGIN := 24.0
const HINT_TIME := 8.0
## Kept for callers of vigilance_word(); the tiers live in the RoundDirector.
const VIGILANCE_TIERS := RoundDirector.VIGILANCE_TIERS
## Banner: seconds to fade in, hold and fade out.
const BANNER_TIMES := Vector3(0.6, 4.4, 0.9)
## Round title card: in, hold, out.
const CARD_TIMES := Vector3(0.4, 1.8, 0.6)
const TOAST_MAX := 3
const TOAST_IN := 0.2
const TOAST_SHOW := 3.0
const TOAST_OUT := 0.3
const TOAST_WIDTH := 280.0
const TOAST_TOP := 96.0
## kind -> [icon, text for one, text for n (%d)].
const TOASTS := {
	"house": ["house", "A house has fallen", "%d houses have fallen"],
}
const HITSTOP_SCALE := 0.05
const HITSTOP_TIME := 0.06
## The title card's second line: the year the plague came.
## The title card's date: the year a Run begins in (Vigilance 0).
const DATE_LINE := "Year of Our Lord %d"

## Once per session (survives scene reloads).
static var _hint_done := false

var _director: RoundDirector
var _dev := false
var _overlay: WorldOverlay
var _root: Control
var _marks: HudMarks
var _drop_card: DropCard
var _skill_slot: SkillSlot
var _hold_slot: SkillSlot
var _boss: Node3D
var _bosses_seen := {}        # instance id -> true (one banner each)
var _shown_p := -1
var _shown_b := -1
var _pups_seen := -1
# Toasts
## Payouts in flight, their counts and house falls. A mode where they never stop
## turns them off; the results still say what was earned.
var news := true
var _mode_controls: Array[Control] = []
var _toast_layer: Control
var _toasts: Array[Dictionary] = []
var _maturings_seen := -1
# Centre
var _hint_panel: PanelContainer
var _hint_left := 0.0
var _banner: PanelContainer
var _banner_label: Label
var _banner_sub: Label
var _banner_tween: Tween
var _card: PanelContainer
var _card_box: VBoxContainer
var _pause      # the gnawed half (menus/gnaw_menu.gd)
var _results: ResultsPanel
var _lead: Node
var _hitstop_on := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dev = OS.get_cmdline_user_args().has("--dev")
	_build()
	_apply_scale()
	get_viewport().size_changed.connect(_apply_scale)
	var s := UiKit.settings()
	if s != null and s.has_signal("changed"):
		s.connect("changed", _apply_scale)
	_refresh(0.0)
	_show_title_card.call_deferred()
	_parse_debug_args()


func _exit_tree() -> void:
	if _hitstop_on:
		Engine.time_scale = 1.0


func _process(delta: float) -> void:
	if _director == null or not is_instance_valid(_director):
		_find_director()
	_find_lead()
	_refresh(delta)
	_overlay.top_inset = _marks.bottom_of_top() * _root.scale.y


func _unhandled_input(event: InputEvent) -> void:
	if _results.visible:
		if _dev and event is InputEventKey and event.pressed and not event.echo \
				and (event as InputEventKey).keycode == KEY_R:
			get_viewport().set_input_as_handled()
			get_tree().paused = false
			get_tree().reload_current_scene()
		return
	if event.is_action_pressed("pause") and not event.is_echo() and not _pause.is_open() and not _round_over():
		get_viewport().set_input_as_handled()
		open_pause()


## Opens the pause menu (not after the Round has ended).
func open_pause() -> void:
	if _round_over() or _pause.is_open():
		return
	_pause.director = _director
	_pause.open()


func _round_over() -> bool:
	return _director != null and is_instance_valid(_director) and _director.has_ended()


func _find_director() -> void:
	_director = get_tree().get_first_node_in_group("round_director") as RoundDirector
	if _director == null:
		return
	_director.round_ended.connect(_on_round_ended)
	_director.payout.connect(func(kind: String, n: int, at: Vector3) -> void:
		if news: _overlay.add_payout(kind, n, at))
	_director.house_fallen.connect(func(_h: Node3D) -> void:
		if news: toast("house"))
	_director.vigilance_step.connect(_on_vigilance_step)
	_shown_p = _director.pestilence
	_shown_b = _director.bones
	if _director.has_ended():
		_on_round_ended(_director.end_reason)


func _find_lead() -> void:
	if _lead != null and is_instance_valid(_lead):
		return
	_lead = get_tree().get_first_node_in_group("lead_rat")
	if _lead != null and _lead.has_signal("hurt"):
		_lead.connect("hurt", _on_lead_hurt)


## The run's title (chunk_round.gd's get_round_title()), else the fallback.
func _round_title(fallback: String) -> String:
	var v: Variant = get_parent().call("get_round_title") if get_parent().has_method("get_round_title") else null
	return v if v is String and v != "" else fallback


# ---------------------------------------------------------------------- refresh
func _refresh(delta: float) -> void:
	var d := _director if _director != null and is_instance_valid(_director) else null
	_refresh_wallet(d)
	_refresh_colony()
	_refresh_alarm(d)
	_refresh_hint(delta)
	_refresh_boss()
	_refresh_skill()
	_refresh_toasts(delta)


## Pestilence and Bones show for a moment when a flying payout lands.
func _refresh_wallet(d: RoundDirector) -> void:
	if d == null or not news:
		return
	var p := maxi(0, d.pestilence - _overlay.pending("pestilence"))
	var b := maxi(0, d.bones - _overlay.pending("bones"))
	if p != _shown_p:
		if _shown_p >= 0:
			_marks.show_count("pestilence", p)
		_shown_p = p
	if b != _shown_b:
		if _shown_b >= 0:
			_marks.show_count("bones", b)
		_shown_b = b


## Followers with the birth pulse, and the Lead Rat's ribs, by property name.
func _refresh_colony() -> void:
	var colony := get_tree().get_first_node_in_group("colony")
	var cap: Variant = colony.get("follower_cap") if colony != null else null
	var pups: Variant = colony.get("pup_count") if colony != null else null
	var matured: Variant = colony.get("maturings") if colony != null else null
	_marks.followers = colony.sim.rat_count() if cap is int and colony.sim else -1
	_marks.cap = cap if cap is int else -1
	var grown := 0
	if matured is int:
		if _maturings_seen >= 0 and matured > _maturings_seen:
			grown = matured - _maturings_seen
		_maturings_seen = matured
	if pups is int:
		var births: int = pups - _pups_seen + grown
		if _pups_seen >= 0 and births > 0:
			_marks.birth(births)
		_pups_seen = pups
	var rat := _lead if _lead != null and is_instance_valid(_lead) else null
	var left: Variant = rat.get("health") if rat != null else null
	var most: Variant = rat.get("max_health") if rat != null else null
	_marks.rat = rat as Node3D
	_marks.health = float(left) if left is float else 0.0
	_marks.max_health = float(most) if left is float and most is float else 0.0


func _refresh_skill() -> void:
	if _skill_slot == null:
		return
	var rat := _lead if _lead != null and is_instance_valid(_lead) else null
	var mv: Variant = rat.get("movement") if rat != null else null
	if mv != null and mv.has_method("slot_state"):
		var paired: bool = mv.paired()
		_skill_slot.apply_state(mv.slot_state(), -1 if paired else 0)
		if paired:
			_hold_slot.apply_state(mv.sacrifice_state(), 1)
			return
	else:
		_skill_slot.clear()
	_hold_slot.clear()


func _refresh_alarm(d: RoundDirector) -> void:
	if d == null:
		return
	var v: Variant = d.get("vigilance")
	if v is float or v is int:
		_marks.tier = RoundDirector.tier_of(float(v))


## "Hold to Surge", until the first Surge of the session.
func _refresh_hint(delta: float) -> void:
	if _hint_done:
		_hint_panel.visible = false
		return
	var colony := get_tree().get_first_node_in_group("colony")
	var surging: Variant = colony.get("surging") if colony != null else null
	if surging is bool and surging:
		_hint_done = true
	_hint_left += delta
	if _hint_left > HINT_TIME + 3.0:
		_hint_done = true
	_hint_panel.visible = _hint_left > 3.0 and not _hint_done and not _round_over() and not get_tree().paused
	_hint_panel.modulate.a = clampf(minf(_hint_left - 3.0, HINT_TIME + 3.0 - _hint_left) / 0.5, 0.0, 1.0)


## Finds new bosses (banner once each outside Endless) and updates up to two
## top-centre draining layered boss bars (Exterminators, Church foes, Area end
## bosses; Journeymen keep their head bars only).
func _refresh_boss() -> void:
	var hunters := get_tree().get_nodes_in_group("exterminator")
	if hunters.is_empty() and not get_tree().has_group("raid_boss") and _marks.boss_bars.is_empty():
		return
	for n: Node in hunters:
		if not n is Node3D or n.has_meta("journeyman"):
			continue
		var id := n.get_instance_id()
		if not _bosses_seen.has(id):
			_bosses_seen[id] = true
			_boss = n as Node3D
			if get_tree().current_scene.get("plates") == null:  # Endless prints it on a plate
				show_banner(boss_title(_boss))
		elif not _living(_boss) and _living(n):
			_boss = n as Node3D
	if _round_over():
		var empty_bars: Array[Dictionary] = []
		_marks.set_boss_bars(empty_bars)
		return
	var current_id := _marks.primary_boss_id()
	var entries: Array[Dictionary] = []
	if get_tree().has_group("raid_boss"):
		entries = Ward.collect_bars(get_tree(), current_id)
	var seen_ids := {}
	for entry: Dictionary in entries:
		seen_ids[int(entry.get("id", 0))] = true
	var now := Run.now_ms()
	var lead_node := _lead as Node3D if _lead is Node3D and is_instance_valid(_lead) else null
	for n: Node in hunters:
		if not n is Node3D or n.has_meta("journeyman"):
			continue
		var bid := n.get_instance_id()
		if seen_ids.has(bid):
			continue
		var inf: Node = n.get_node_or_null("Infection")
		if inf == null:
			continue
		var final_blow := int(inf.struck_until) > now
		if not _living(n) and not final_blow:
			continue
		var dist := (n as Node3D).global_position.distance_to(lead_node.global_position) if lead_node != null else 0.0
		var eff_dist := dist - (Ward.PRIMARY_HYSTERESIS if bid == current_id else 0.0)
		var cuts: Array[float] = []
		var raw_wards: Variant = inf.get("ward_at")
		if raw_wards is Array:
			cuts.assign(raw_wards)
		var open := bool(inf.call("is_overwhelmed")) if inf.has_method("is_overwhelmed") else false
		if n.has_method("is_exposed"):
			open = bool(n.call("is_exposed"))
		entries.append({
			"id": bid,
			"kind": String(n.call("dress_kind")) if n.has_method("dress_kind") else "catcher",
			"title": boss_title(n),
			"value": float(inf.get("value")),
			"thresholds": cuts,
			"ward_active": false,
			"ward_caption": "",
			"struck_until": int(inf.struck_until),
			"pressure": float(inf.call("cleanse_pressure")) if inf.has_method("cleanse_pressure") else 0.0,
			"open": open,
			"net": float(inf.call("net_rate")) if inf.has_method("net_rate") else 0.0,
			"_rank": 2,
			"_dist": eff_dist,
		})
	if entries.size() > 1:
		entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ra := int(a["_rank"])
			var rb := int(b["_rank"])
			if ra != rb:
				return ra < rb
			var da := float(a["_dist"])
			var db := float(b["_dist"])
			if not is_equal_approx(da, db):
				return da < db
			return int(a["id"]) < int(b["id"])
		)
	var scene := get_tree().current_scene
	if scene and scene.get("announce") != null:
		for i in range(entries.size() - 1, -1, -1):
			var actor := instance_from_id(entries[i].id) as Node3D
			if actor == null or not scene.announce.bar_visible(actor):
				entries.remove_at(i)
	# Sort keys move even if the drawn bar has not changed.
	for entry in entries:
		entry.erase("_rank")
		entry.erase("_dist")
	_marks.set_boss_bars(entries)


func _living(b: Variant) -> bool:
	return is_instance_valid(b) and b is Node3D and b.get("is_beaten") != true


## A momentary count (Pestilence or Bones).
func show_count(kind: String, value: int) -> void:
	_marks.show_count(kind, value)


## An Exterminator's `title`, or "The Exterminator".
static func boss_title(b: Node) -> String:
	var t: Variant = b.get("title") if b != null and is_instance_valid(b) else null
	return t if t is String and t != "" else "The Exterminator"


static func vigilance_word(v: float) -> String:
	return RoundDirector.tier_name(RoundDirector.tier_of(v))


# ---------------------------------------------------------------------- events
## A step of Vigilance: the bell tolls and the year it reached shows beside it.
## There is no bell sound in the project yet (the handover's Art needed).
func _on_vigilance_step(step: int, year: int) -> void:
	_marks.ring()
	_marks.show_year(RoundDirector.year_of(step - 1), year)


func _on_lead_hurt(health: float) -> void:
	if _lead.get("bleed_tick"):
		# A bleed tick (Endless lead_rat.gd): the health only; the blow was felt.
		_marks.health = health
		_marks.max_health = _lead.max_health
		_marks.wounded.emit(health, _lead.max_health)
		return
	_marks.struck(_overlay.blow_side(_lead.wound_origin, _lead.global_position))
	_marks.health = health
	_marks.max_health = _lead.max_health
	_marks.wounded.emit(health, _lead.max_health)
	_marks.hurt()
	GameFeel.hitstop(get_tree(), HITSTOP_TIME, HITSTOP_SCALE, 2)


func _hitstop() -> void:
	GameFeel.hitstop(get_tree(), HITSTOP_TIME, HITSTOP_SCALE, 2)


func _on_round_ended(reason: String) -> void:
	_refresh(0.0)
	_overlay.land_all()
	if _pause.is_open():
		_pause.close()
	_hint_panel.visible = false
	_marks.hide()
	if _drop_card != null:
		_drop_card.clear()
		_drop_card.hide()
	if _skill_slot != null:
		_skill_slot.hide()
		_hold_slot.hide()
	for control in _mode_controls:
		control.hide()
	var d := _director
	var title := "The bells toll"
	if reason == "lead_rat_died":
		title = "The Lead Rat is dead"
	var info := {
		"title": title,
		"district_title": _round_title(NONE),
	}
	var scene := get_tree().current_scene
	var plates: Node = scene.get("plates") if scene != null else null
	# The plates hear of the death from the same signal (plates.gd death()).
	var dying := plates != null and reason == "lead_rat_died"
	if scene and scene.has_method("configure_results"):
		# Endless prints the Lead Rat's death over the street first: the Results
		# open under the scurry once it covers the street, and tally once it has
		# run off them (reduced motion: they cut in as the crown lies).
		if dying:
			await plates.covered()
		scene.call("configure_results", d.result, info)
	_results.open(d.result, info, dying)
	if dying:
		await plates.done()
		_results.release()


## A mark only this mode draws; it leaves with the rest when the Round ends.
## `under`: drawn beneath the HUD's own marks (Blight's tail behind the health mark's head).
func add_mode_control(control: Control, under := false) -> void:
	_root.add_child(control)
	if under:
		_root.move_child(control, _marks.get_index())
	_mode_controls.append(control)


## Room (720-line units) a mode's mark takes under the Colony's count; the bell
## stands lower by as much.
func make_room_under_colony(units: float) -> void:
	_marks.colony_room = units


## Right-edge pickup cards for Trophies, Finds and Bones (queued one after another).
func show_perk_drop(perk: PerkDef, have: int, recipes := {}, perks := {}, stacks := {}) -> void:
	if _drop_card != null:
		_drop_card.show_perk(perk, have, recipes, perks, stacks)


func show_find_drop(kind: String) -> void:
	if _drop_card != null:
		_drop_card.show_find(kind)


func show_bones_drop(amount: int) -> void:
	if _drop_card != null:
		_drop_card.show_bones(amount)


## Shows a toast on the right edge; a repeat of a visible `kind` merges into it.
func toast(kind: String, text := "") -> void:
	var spec: Array = TOASTS.get(kind, [kind if UiIcons.KINDS.has(kind) else "skull", kind, kind])
	for t in _toasts:
		if t["kind"] == kind and t["age"] < TOAST_IN + TOAST_SHOW:
			t["count"] += 1
			_toast_text(t, text)
			t["age"] = TOAST_IN
			UiKit.punch(t["panel"], 0.08)
			return
	if _toasts.size() >= TOAST_MAX:
		var drop := 0
		(_toasts[drop]["panel"] as Control).queue_free()
		_toasts.remove_at(drop)
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	panel.custom_minimum_size = Vector2(TOAST_WIDTH, 0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	row.add_child(IconRect.make(spec[0], 22))
	var label := UiKit.label("", UiKit.SIZE_BODY, UiKit.INK, 6)
	row.add_child(label)
	_toast_layer.add_child(panel)
	var t := {"kind": kind, "count": 1, "age": 0.0, "panel": panel, "label": label, "y": -1.0}
	_toast_text(t, text)
	_toasts.append(t)


func _toast_text(t: Dictionary, text: String) -> void:
	var spec: Array = TOASTS.get(t["kind"], [t["kind"] if UiIcons.KINDS.has(t["kind"]) else "skull", t["kind"], t["kind"]])
	var s := text
	if s == "":
		s = spec[1] if int(t["count"]) <= 1 else (spec[2] % int(t["count"]) if "%d" in spec[2] else spec[2])
	(t["label"] as Label).text = s


func _refresh_toasts(delta: float) -> void:
	var y := TOAST_TOP
	var w := _toast_layer.size.x
	var calm := UiKit.reduce_motion()
	var i := 0
	while i < _toasts.size():
		var t: Dictionary = _toasts[i]
		t["age"] += delta
		var age: float = t["age"]
		var panel: Control = t["panel"]
		if age >= TOAST_IN + TOAST_SHOW + TOAST_OUT:
			panel.queue_free()
			_toasts.remove_at(i)
			continue
		var slide := clampf(age / TOAST_IN, 0.0, 1.0)
		var fade_in := 1.0
		if calm:
			fade_in = slide   # reduced motion: fade in instead of sliding
			slide = 1.0
		slide = 1.0 - pow(1.0 - slide, 3.0)
		var pw := maxf(panel.size.x, TOAST_WIDTH)
		var x := w - MARGIN - pw + (1.0 - slide) * (pw + MARGIN)
		var ty: float = t["y"]
		ty = y if ty < 0.0 else lerpf(ty, y, 1.0 - exp(-14.0 * delta))
		t["y"] = ty
		panel.position = Vector2(x, ty)
		panel.modulate.a = fade_in * (1.0 - clampf((age - TOAST_IN - TOAST_SHOW) / TOAST_OUT, 0.0, 1.0))
		y += panel.size.y + 8.0
		i += 1


## Fades `text` in at the centre of the screen, holds it, and fades it out.
func show_banner(text: String, subtitle := "") -> void:
	_banner_label.text = text
	_banner_sub.text = subtitle
	_banner_sub.visible = not subtitle.is_empty()
	_banner.visible = true
	_banner.modulate.a = 0.0
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, BANNER_TIMES.x)
	_banner_tween.tween_interval(BANNER_TIMES.y)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, BANNER_TIMES.z)
	_banner_tween.tween_callback(_banner.hide)


## The Risk of Rain stage card: the run's title and the year.
func _show_title_card() -> void:
	(_card_box.get_child(0) as Label).text = _round_title("The District")
	(_card_box.get_child(1) as Label).text = DATE_LINE % RoundDirector.year_of(0)
	var obj := _card_box.get_child(2) as Label
	obj.text = ""
	obj.visible = false
	_card.visible = true
	_card.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_card, "modulate:a", 1.0, CARD_TIMES.x)
	tw.tween_interval(CARD_TIMES.y)
	tw.tween_property(_card, "modulate:a", 0.0, CARD_TIMES.z)
	tw.tween_callback(_card.hide)


## The panel root covers the screen at 1 / hud_scale and is scaled back up.
func _apply_scale() -> void:
	var s := UiKit.settings()
	var k := clampf(float(s.get("hud_scale")) if s != null else 1.0, 0.5, 2.0)
	var vp := get_viewport().get_visible_rect().size
	_root.scale = Vector2.ONE * k
	_root.position = Vector2.ZERO
	_root.size = vp / k


# ---------------------------------------------------------------------- debug
func _parse_debug_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--results-test="):
			_debug_results(arg.trim_prefix("--results-test="))
		elif arg == "--pause-test":
			_debug_pause()
		elif arg == "--toast-test":
			_debug_toasts()
		elif arg == "--drop-card-test":
			_debug_drop_cards()
		elif arg == "--skill-slot-test":
			_debug_skill_slot()
		elif arg == "--ui2-film":
			_debug_ui2_film()
		elif arg == "--boss-bar-film":
			_debug_boss_bar_film()


func _debug_results(reason: String) -> void:
	await get_tree().create_timer(6.0, false).timeout
	if _director == null or not is_instance_valid(_director):
		return
	if _director.has_method("debug_end"):
		_director.debug_end(reason)
	else:
		_director.end_round(reason)


func _debug_pause() -> void:
	await get_tree().create_timer(2.0, false).timeout
	open_pause()


func _debug_toasts() -> void:
	await get_tree().create_timer(1.0, false).timeout
	toast("house")
	toast("house")
	toast("house")


func _debug_drop_cards() -> void:
	await get_tree().create_timer(1.0, false).timeout
	var scene := get_tree().current_scene
	if scene != null and scene.get("perks") is Dictionary:
		var perks: Dictionary = scene.get("perks")
		for perk: PerkDef in perks.values():
			if perk.rare and not perk.cursed:
				show_perk_drop(perk, 1, scene.get("recipes") if scene.get("recipes") is Dictionary else {}, perks, {perk.id: 1})
				break
	show_find_drop("censer")
	show_bones_drop(10)


func _debug_skill_slot() -> void:
	await get_tree().create_timer(1.5, false).timeout
	var rat := _lead if _lead != null and is_instance_valid(_lead) else get_tree().get_first_node_in_group("lead_rat")
	var mv: Variant = rat.get("movement") if rat != null else null
	if mv != null and mv.has_method("choose"):
		if String(mv.get("held")) == "":
			mv.call("choose", "scurry")
		mv.set("cooldown", 3.0)
		mv.set("cooldown_max", 5.0)


## Frames of the drop card, the skill slot and the ESC Perk tokens, into the test root
## (--ui2-film; review only). The tokens need Perks held, so a few are granted.
func _debug_ui2_film() -> void:
	_debug_drop_cards()
	_debug_skill_slot()
	var t := 0.0
	for at: Array in [[2.6, "card_perk"], [3.2, "slot_cooling"], [4.55, "slot_ready_flash"], [7.0, "card_find"], [11.0, "card_bones"]]:
		await get_tree().create_timer(float(at[0]) - t, false).timeout
		t = float(at[0])
		await _debug_grab(String(at[1]))
	# The slot once for each move, cooling a third of the way back, then the ready
	# flash drawing by drawing.
	var rat := _lead if _lead != null and is_instance_valid(_lead) else get_tree().get_first_node_in_group("lead_rat")
	var mv: Variant = rat.get("movement") if rat != null else null
	if mv != null and mv.has_method("slot_state"):
		for id: String in ["scurry", "burrow", "rooftop", "swing", "swap", "leap"]:
			mv.set("held", id)
			mv.set("cooldown", 4.0)
			mv.set("cooldown_max", 6.0)
			await get_tree().create_timer(0.15, false).timeout
			await _debug_grab("slot_" + id)
		mv.set("held", "scurry")
		mv.set("cooldown", 0.4)
		while not _skill_slot.is_ready_flashing():
			await get_tree().process_frame
		for k in 5:
			await _debug_grab("slot_ready_d%d" % k)
			await get_tree().create_timer(1.0 / 12.0, false).timeout
	var scene := get_tree().current_scene
	if scene != null and scene.has_method("grant_perk") and scene.get("perks") is Dictionary:
		for id: String in ["gnaw", "lash", "tithe", "hollow"]:
			if (scene.get("perks") as Dictionary).has(id):
				scene.call("grant_perk", id)
	open_pause()
	await get_tree().create_timer(2.0, true, false, true).timeout
	await _debug_grab("esc_rest_a")
	await get_tree().create_timer(0.5, true, false, true).timeout
	await _debug_grab("esc_rest_b")
	if _pause != null:
		_pause.call("_on_token_hover", 0)
		await get_tree().create_timer(0.3, true, false, true).timeout
		await _debug_grab("esc_token_hover")
		_pause.call("_on_token_unhover", 0)
		_pause.call("_open_expanded", 0)
		await get_tree().create_timer(1.5, true, false, true).timeout
		await _debug_grab("esc_token_expanded")
		_pause.call("_close_expanded", false)
		_pause.call("close")


## Frames of the top-centre draining layered boss bar for every Exterminator,
## the Archangel, and a two-boss stack (--boss-bar-film; review only). Saves
## bossbar_<tag>.jpg into PLAAG_TEST_ROOT. --boss-bar-kinds=a,b films only those, each
## with its arrival card (bossbar_card_<kind>.jpg) first.
func _debug_boss_bar_film() -> void:
	await get_tree().create_timer(1.2, true, false, true).timeout
	var scene := get_tree().current_scene
	if scene == null or scene.get("director") == null:
		push_error("BOSS_BAR_FILM requires the Endless round scene")
		get_tree().quit(2)
		return
	_hint_done = true
	_hint_panel.visible = false
	_card.visible = false
	_banner.visible = false
	var settings := UiKit.settings()
	if settings != null:
		settings.set("boss_announcements", false)
	scene._rat.god_mode = true
	scene.next_hand = INF
	scene.quiet_until = INF
	scene.rites.paused = true
	scene.church.next = scene.church.HOURS.size()
	scene._spawner._next_hunt = INF
	var ok := true
	var frames := 0
	var notes := PackedStringArray()

	# --boss-bar-kinds=a,b films only those, each with its arrival card first.
	var only := PackedStringArray()
	for a: String in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a.begins_with("--boss-bar-kinds="):
			only = a.trim_prefix("--boss-bar-kinds=").split(",", false)
	for kind: String in (only if not only.is_empty() else PackedStringArray(["catcher", "doctor", "executioner", "piper"])):
		var boss: Node3D = scene.call_hunter(kind)
		if boss == null:
			ok = false
			notes.append("FAIL:spawn_" + kind)
			continue
		var spot: Vector2 = scene._colony.nav.resolve_xy(Vector2(scene._rat.position.x + 5.5, scene._rat.position.z - 2.0))
		boss.global_position = Vector3(spot.x, 0.0, spot.y)
		boss.set("has_arrived", true)
		if "dogs" in boss:
			for dog: Node3D in boss.dogs:
				if is_instance_valid(dog):
					dog.global_position = boss.global_position + Vector3(1.5, 0.0, 0.5)
		if not only.is_empty() and scene.get("plates") != null:
			_boss_film_quiet(scene)
			scene.plates.exterminator(kind, "The " + kind.capitalize())
			# The card's clock starts once its heads and name are cut; film it 0.9 s in.
			var waited := 0.0
			while float(scene.plates.get("_boss_t")) < 0.9 and waited < 8.0:
				await get_tree().process_frame
				waited += get_process_delta_time()
			await _debug_grab("card_" + kind, "bossbar")
			frames += 1
		var res := await _boss_film_sequence(scene, boss, kind)
		ok = ok and bool(res["ok"])
		frames += int(res["frames"])
		notes.append_array(res["notes"] as PackedStringArray)
		_boss_film_remove(scene, boss, "")
		await _boss_film_settle(3)
	if not only.is_empty():
		print("BOSS_BAR_FILM ok=%s frames=%d %s" % [ok, frames, " ".join(notes)])
		get_tree().quit(0 if ok else 1)
		return

	scene.church.spawn("archangel")
	_boss_film_quiet(scene)
	var angel: Node3D = scene.church.active.get("archangel") as Node3D
	if angel == null:
		ok = false
		notes.append("FAIL:spawn_archangel")
	else:
		var aspot: Vector2 = scene._colony.nav.resolve_xy(Vector2(scene._rat.position.x + 4.5, scene._rat.position.z - 4.0))
		angel.position = Vector3(aspot.x, 0.0, aspot.y)
		angel.set("base_at", angel.position)
		angel.set("state", angel.get("IDLE"))
		angel.set("left", 99.0)
		angel.set("hover", 2.0)
		angel.set("want_hover", 2.0)
		angel.set("_announced", true)
		var blaze_patch: Variant = angel.get("blaze")
		if blaze_patch != null:
			blaze_patch.call("close")
			angel.set("blaze", null)
		var ares := await _boss_film_sequence(scene, angel, "archangel")
		ok = ok and bool(ares["ok"])
		frames += int(ares["frames"])
		notes.append_array(ares["notes"] as PackedStringArray)
		_boss_film_remove(scene, angel, "archangel")
		await _boss_film_settle(3)

	# Two bosses at once: nearest gets the big bar; the further gets a thinner one beneath.
	var near_boss: Node3D = scene.call_hunter("catcher")
	var far_boss: Node3D = scene.call_hunter("executioner")
	if near_boss != null and far_boss != null:
		var near_spot: Vector2 = scene._colony.nav.resolve_xy(Vector2(scene._rat.position.x + 3.2, scene._rat.position.z - 1.2))
		var far_spot: Vector2 = scene._colony.nav.resolve_xy(Vector2(scene._rat.position.x - 14.0, scene._rat.position.z - 4.0))
		near_boss.global_position = Vector3(near_spot.x, 0.0, near_spot.y)
		far_boss.global_position = Vector3(far_spot.x, 0.0, far_spot.y)
		near_boss.set("has_arrived", true)
		far_boss.set("has_arrived", true)
		if "dogs" in near_boss:
			for dog: Node3D in near_boss.dogs:
				if is_instance_valid(dog):
					dog.global_position = near_boss.global_position + Vector3(1.4, 0.0, 0.4)
		_boss_film_freeze(near_boss.raid.meter)
		_boss_film_freeze(far_boss.raid.meter)
		near_boss.raid.meter._phase = 0
		near_boss.raid.meter.ward_left = 0.0
		near_boss.raid.meter._set_value(22.0)
		far_boss.raid.meter._phase = 1
		far_boss.raid.meter.ward_left = 0.0
		far_boss.raid.meter._set_value(56.0)
		_boss_film_quiet(scene)
		await get_tree().create_timer(0.55, true, false, true).timeout
		near_boss.global_position = Vector3(near_spot.x, 0.0, near_spot.y)
		far_boss.global_position = Vector3(far_spot.x, 0.0, far_spot.y)
		_boss_film_quiet(scene)
		_refresh_boss()
		await _boss_film_settle(4)
		var two_ok := _marks.boss_bars.size() == 2 and String(_marks.boss_bars[0]["kind"]) == "catcher" and String(_marks.boss_bars[1]["kind"]) == "executioner"
		ok = ok and two_ok
		notes.append("two_bosses" if two_ok else "FAIL:two_bosses")
		await _debug_grab("two_bosses", "bossbar")
		frames += 1
		# Active Ward on the further boss promotes it to the primary big bar.
		far_boss.raid.start_at(1)
		_boss_film_quiet(scene)
		_refresh_boss()
		await _boss_film_settle(4)
		var ward_promo_ok := _marks.boss_bars.size() == 2 and String(_marks.boss_bars[0]["kind"]) == "executioner" and _marks.ward_caption != ""
		ok = ok and ward_promo_ok
		notes.append("two_bosses_ward" if ward_promo_ok else "FAIL:two_bosses_ward")
		await _debug_grab("two_bosses_ward", "bossbar")
		frames += 1
		_boss_film_remove(scene, near_boss, "")
		_boss_film_remove(scene, far_boss, "")
		await _boss_film_settle(3)
	else:
		ok = false
		notes.append("FAIL:spawn_two_bosses")

	# Journeyman exclusion: head bar only, never on the top HUD boss bar.
	if scene.get("vigil") != null and scene.vigil.has_method("bring_journeyman"):
		var jm: Node3D = scene.vigil.bring_journeyman(scene._rat.position + Vector3(5.0, 0.0, 0.0), true, "catcher")
		_refresh_boss()
		await _boss_film_settle(3)
		var jm_ok := _marks.boss_bars.is_empty()
		ok = ok and jm_ok
		notes.append("journeyman_excluded" if jm_ok else "FAIL:journeyman_excluded")
		if is_instance_valid(jm):
			jm.queue_free()

	print("BOSS_BAR_FILM ok=%s frames=%d %s" % [ok, frames, " ".join(notes)])
	get_tree().quit(0 if ok else 1)


func _boss_film_sequence(scene: Node, boss: Node3D, kind: String) -> Dictionary:
	var ok := true
	var frames := 0
	var notes := PackedStringArray()
	var ward: Node = boss.get("raid") as Node
	var inf: InfectionComponent = ward.get("meter") as InfectionComponent
	_boss_film_freeze(inf)
	_boss_film_quiet(scene)
	await get_tree().create_timer(0.55, true, false, true).timeout
	_boss_film_quiet(scene)

	# Layer 1 (0..40% Infection): 16% -> 60% remaining, 2 layers below.
	inf._phase = 0
	inf.ward_left = 0.0
	inf._set_value(16.0)
	_refresh_boss()
	await _boss_film_settle(4)
	var st1 := HudMarks.layer_state(inf.value, inf.ward_at)
	var ok1 := _marks.boss_bars.size() == 1 and int(st1["below"]) == 2 and String(_marks.boss_bars[0]["title"]) != ""
	ok = ok and ok1
	if not ok1:
		notes.append("FAIL:%s_layer1" % kind)
	await _debug_grab("%s_layer1" % kind, "bossbar")
	frames += 1

	# Ward 1 (40% Infection): next layer shown beneath, sealed with Ward caption.
	ward.start_at(1)
	_boss_film_quiet(scene)
	if int(Ward.STEPS.get(kind, 1)) > 1:
		ward.steps = 1
	_refresh_boss()
	await _boss_film_settle(4)
	var okw := bool(ward.active) and _marks.ward_caption != ""
	ok = ok and okw
	if not okw:
		notes.append("FAIL:%s_ward1" % kind)
	await _debug_grab("%s_ward1" % kind, "bossbar")
	frames += 1

	# Layer 2 (40..75% Infection): 58% -> ~49% remaining, 1 layer below.
	if ward.cast != null:
		ward.cast.close()
		ward.cast = null
	if ward.active:
		ward._break_ward()
	ward.exhausted = 0.0
	inf._phase = 1
	inf.ward_left = 0.0
	inf._set_value(58.0)
	_refresh_boss()
	await _boss_film_settle(4)
	var st2 := HudMarks.layer_state(inf.value, inf.ward_at)
	var ok2 := int(st2["below"]) == 1 and _marks.ward_caption == ""
	ok = ok and ok2
	if not ok2:
		notes.append("FAIL:%s_layer2" % kind)
	await _debug_grab("%s_layer2" % kind, "bossbar")
	frames += 1

	# Layer 3 (75..100% Infection): 88% -> 48% remaining, 0 layers below.
	inf._phase = 2
	inf.ward_left = 0.0
	inf._set_value(88.0)
	_refresh_boss()
	await _boss_film_settle(4)
	var st3 := HudMarks.layer_state(inf.value, inf.ward_at)
	var ok3 := int(st3["below"]) == 0
	ok = ok and ok3
	if not ok3:
		notes.append("FAIL:%s_layer3" % kind)
	await _debug_grab("%s_layer3" % kind, "bossbar")
	frames += 1

	if ok:
		notes.append(kind + ":ok")
	return {"ok": ok, "frames": frames, "notes": notes}


func _boss_film_freeze(inf: InfectionComponent) -> void:
	inf.cleanse_rate = 0.0
	inf.base_rate = 0.0
	inf.bonus_rate = 0.0
	inf.slow_rate = 0.0


func _boss_film_quiet(scene: Node) -> void:
	if scene.get("announce") != null:
		scene.announce._due.clear()
		if scene.announce.playing():
			scene.announce._finish()
	if scene.get("church") != null and scene.church.page != null:
		scene.church.page._due.clear()
		if scene.church.page.visible:
			scene.church.page._dismiss()
	if scene.get("plates") != null:
		scene.plates._boss_t = -1.0
	get_tree().paused = false


func _boss_film_remove(scene: Node, boss: Node3D, church_kind: String) -> void:
	if not is_instance_valid(boss):
		return
	var ward: Node = boss.get("raid") as Node
	if ward != null and is_instance_valid(ward):
		if ward.get("cast") != null:
			ward.cast.close()
			ward.cast = null
		if bool(ward.get("active")):
			ward.call("_break_ward")
		if ward.is_in_group("raid_boss"):
			ward.remove_from_group("raid_boss")
	if church_kind != "":
		scene.church.active.erase(church_kind)
		if boss.has_method("hush"):
			boss.call("hush")
	if boss.is_in_group("exterminator"):
		boss.remove_from_group("exterminator")
	boss.queue_free()
	_refresh_boss()


func _boss_film_settle(count := 3) -> void:
	for _i in count:
		await get_tree().process_frame


func _debug_grab(tag: String, prefix := "ui2") -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var root := OS.get_environment("PLAAG_TEST_ROOT")
	if root != "":
		get_viewport().get_texture().get_image().save_jpg(root.path_join("%s_%s.jpg" % [prefix, tag]), 0.92)


# ---------------------------------------------------------------------- building
func _build() -> void:
	_overlay = WorldOverlay.new()
	_overlay.name = "WorldOverlay"
	add_child(_overlay)
	_overlay.target_for = _wallet_target

	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_marks = HudMarks.new()
	_marks.name = "Marks"
	_root.add_child(_marks)

	_toast_layer = Control.new()
	_toast_layer.name = "Toasts"
	_toast_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_toast_layer)

	_drop_card = DropCard.new()
	_drop_card.name = "DropCard"
	_root.add_child(_drop_card)

	_skill_slot = SkillSlot.new()
	_skill_slot.name = "SkillSlot"
	_root.add_child(_skill_slot)
	_hold_slot = SkillSlot.new()
	_hold_slot.name = "HoldSlot"
	_root.add_child(_hold_slot)

	# Bottom centre: the once-a-session Surge prompt.
	_hint_panel = PanelContainer.new()
	_hint_panel.name = "SurgeHint"
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_hint_panel.add_child(PromptHint.make("surge", "Hold: Surge", UiKit.SIZE_LARGE, 6))
	_root.add_child(_hint_panel)
	_hint_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE)
	_hint_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint_panel.offset_top -= 120.0
	_hint_panel.offset_bottom -= 120.0
	_hint_panel.visible = false

	# Centre: the Exterminator's arrival banner, above the Lead Rat.
	_banner = PanelContainer.new()
	_banner.name = "BossBanner"
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var bcol := VBoxContainer.new()
	bcol.add_theme_constant_override("separation", 4)
	_banner.add_child(bcol)
	_banner_label = UiKit.label("", UiKit.SIZE_HUGE, UiKit.INK, 10, true)
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bcol.add_child(_banner_label)
	_banner_sub = UiKit.label("", UiKit.SIZE_LARGE, UiKit.RED_DARK, 7, false)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.visible = false
	bcol.add_child(_banner_sub)
	_root.add_child(_banner)
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	_banner.offset_top -= 150.0
	_banner.offset_bottom -= 150.0
	_banner.visible = false

	# Centre: the Round title card.
	_card = PanelContainer.new()
	_card.name = "TitleCard"
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_card_box = VBoxContainer.new()
	_card_box.add_theme_constant_override("separation", 2)
	_card.add_child(_card_box)
	for spec: Array in [[UiKit.SIZE_HUGE, true], [UiKit.SIZE_LARGE, false], [UiKit.SIZE_BODY, false]]:
		var l := UiKit.label("", spec[0], UiKit.INK, 6, spec[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_card_box.add_child(l)
	_root.add_child(_card)
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_card.offset_top -= 110.0
	_card.offset_bottom -= 110.0
	_card.visible = false

	# Full screen, unscaled: the pause menu and the results screen.
	_results = ResultsPanel.new()
	_results.name = "Results"
	add_child(_results)
	# The pause menu is the gnawed half (playtest4 menus lane).
	_pause = preload("res://scripts/ui/menus/gnaw_menu.gd").new()
	_pause.name = "PauseMenu"
	add_child(_pause)


func _wallet_target(kind: String) -> Vector2:
	if _marks == null or not _marks.is_inside_tree():
		return Vector2.INF
	return _marks.get_global_transform() * _marks.count_target(kind)
