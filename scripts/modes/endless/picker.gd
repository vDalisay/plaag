## The Endless Perk picker. The Colony surges up out of the dark as a black heap of
## rats and holds up the offers: woodcut leaves, each with its Perk's emblem. The
## chosen leaf is eaten and its scraps run to the Lead Rat; the others go under.
##
## This control keeps the input, the buttons and the pause. Everything drawn sits
## on a canvas layer of its own, so the exit can play on over the street after
## `chosen` is out and this control is hidden again.
extends Control

signal chosen(id: String)
signal rerolled
## A Perk of the hand burnt for the Run (the Nest's Banish); the round deals again.
signal banished(id: String)
## A Perk of the hand held for the next hand (the Nest's Lock); "" clears it.
signal locked(id: String)

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const Leaf := preload("res://scripts/modes/endless/picker_leaf.gd")
const BlightInk := preload("res://scripts/modes/endless/picker_ink.gd")
const Heap := preload("res://scripts/modes/endless/picker_heap.gd")
const Arsenal := preload("res://scripts/modes/endless/arsenal.gd")

const FPS := 12.0
## The street slows, then stands still.
const EASE_IN := 0.14
const EASE_OUT := 0.42
const SURGE := 0.26             # the heap's way up
const STAGGER := 0.065
const RISE := 0.30              # one leaf's way up
const STRIKE := 0.42            # the red block on a weighty hand
const COMMIT := 0.26            # ordinary exits resume the street early
const LEAVE := 0.78             # ordinary exit, including the last scrap
# Blight holds the street until the last fleck reaches the Lead Rat.
const LIFT := 0.20
const SPRING := 0.065
## How long the chosen leaf rattles before it bursts, by rarity: a common
## barely, a legendary longest, and then its awakening follows at once.
const TENSIONS := [0.22, 0.55, 0.85, 1.0]
## How hard the print and the street are kicked at the burst, by rarity.
const KICKS := [0.6, 1.0, 1.5, 2.0]
## How long its ink takes to reach the Lead Rat, by rarity (a legendary's does not fly).
const FLIGHTS := [0.38, 0.5, 0.62, 0.62]
## Red thrown off at the burst, by rarity.
const SPRAYS := [0, 12, 22, 30]
const HASTE := 2.0              # any press during an animation plays the rest this fast
const WAKE_WAIT := 0.8          # the longest a legendary holds the dark for its awakening
const KICK := [Vector2(-3, 5), Vector2(2, -3), Vector2(-1, 1)]
const TEAR := 0.30
const SCRIM := 0.80
const NOTE_RED := "#e0664f"
const BONES_AT := Vector2(186, 232) * 2.0 / 3.0

var cards: Control
var actions: HBoxContainer
var buttons: Array[Button] = []
var reroll: Button
var banish: Button
var lock_btn: Button
var skip: Button
## Banishes left this Run; the round sets it before each hand.
var burns := 0
## True while Banish is held ready: the next leaf chosen is burnt, not taken.
var arming := false
## True when the Nest's Lock is bought and open on this hand (Blight hands).
var can_lock := false
## True while Lock is held ready: the next leaf chosen is locked or unlocked.
var locking := false
## The Perk id currently held for the next hand ("" when none).
var locked_id := ""
var closing := false
var offers: Array = []
var crow_branch := ""
var _fork_at := -1
var _wing := 0

var _art := true
var _stage: CanvasLayer
var _root: Node2D
var _scrim: Node2D
var _back: Node2D
var _glory: Node2D
var _leaves: Node2D
var _front: Node2D
var _words: Node2D
var _fx: Node2D
var _hand: Array[Node2D] = []
var _gone: Array[Node2D] = []
var _t := 0.0                   # since the hand was dealt
var _drawing := -1
var _live := 0.0                # since this stage opened
var _out := -1.0                # since the pick; below 0 while choosing
var _picked: Node2D
var _picked_id := ""
var _committed := true
var _paused := false
var _slow := -1.0               # since the street began to slow
var _quick := -1.0              # since the street moved again
var _shake := 0.0
var _kick_camera: Camera3D
var _rest_offset := Vector2.ZERO
var _heavy := false
var _tier := 0                  # the chosen Perk's rarity, PerkDef.Tier
var _tension := TENSIONS[0] as float
var _pop := LIFT + TENSIONS[0] + SPRING
var _rot := _pop + 0.06
var _rot_end := _rot + 0.40
var _transfer := _pop + BlightInk.FLIGHT
var _haste := 1.0
var _wake_wait := -1.0           # a legendary's dark, waiting for its awakening
var _popped := false
var _focused := -1
var _reason := ""
var _title := ""
var _heading: Array = []
var _notes: Array = []          # per offer: lines of [text, red, flavour]
var _remaining := 0
## How many more leaves this hand grants, and those already taken from it.
var picks := 1
var taken: Array[String] = []
var _skips := 0
## What sets this hand apart: {title, mark, free, must}. `free` may be left for
## nothing, `must` may not be left; neither can be rerolled.
var _terms := {}
var _chips: Array[Dictionary] = []
var _runners: Array[Dictionary] = []
var _rings: Array[Dictionary] = []
var _surge_from := 0.0
var _line_cache := {}
var _lines_cut := {}
var _lines_task := -1


## Keep both marks beside the focused leaf even with motion off.
const GRIP := [Vector2(-14, -43), Vector2(-4, -27), Vector2(-6, -34), Vector2(11, -11), Vector2(19, -5), Vector2(3, 5), Vector2(9, 6), Vector2(-7, 18), Vector2(-13, 39), Vector2(-15, 13), Vector2(-19, 16), Vector2(-15, -4), Vector2(-20, -14), Vector2(-11, -11)]
const GOUGE := [Vector2(-11, -22), Vector2(-4, -10), Vector2(10, -5), Vector2(-6, 6), Vector2(-10, 17), Vector2(-8, -1), Vector2(-14, -8), Vector2(-9, -6)]
var _grip := PackedVector2Array(GRIP)
var _outline := PackedVector2Array(GRIP + [GRIP[0]])
var _gouge := PackedVector2Array(GOUGE)


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	_art = DisplayServer.get_name() != "headless"
	cards = Control.new()
	cards.mouse_filter = MOUSE_FILTER_IGNORE
	cards.set_anchors_preset(PRESET_FULL_RECT)
	add_child(cards)
	actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 46)
	add_child(actions)
	reroll = _plain_button(Vector2(190, 44))
	actions.add_child(reroll)
	reroll.pressed.connect(_ask_reroll)
	banish = _plain_button(Vector2(190, 44))
	actions.add_child(banish)
	banish.pressed.connect(_ask_banish)
	banish.hide()
	lock_btn = _plain_button(Vector2(190, 44))
	actions.add_child(lock_btn)
	lock_btn.pressed.connect(_ask_lock)
	lock_btn.hide()
	skip = _plain_button(Vector2(190, 44))
	actions.add_child(skip)
	skip.pressed.connect(select.bind(""))
	resized.connect(_layout)
	if _art:
		_build_stage()
		_warm.call_deferred()
	hide()


func _build_stage() -> void:
	_stage = CanvasLayer.new()
	var hud := get_parent() as CanvasLayer
	_stage.layer = hud.layer + 1 if hud else 2
	_stage.process_mode = PROCESS_MODE_ALWAYS
	add_child(_stage)
	_root = Node2D.new()
	_stage.add_child(_root)
	_scrim = _painter(_draw_scrim)
	var shadow := ShaderMaterial.new()
	shadow.shader = preload("res://shaders/ui/blight_shadow.gdshader")
	_scrim.material = shadow
	_back = Heap.new()
	_root.add_child(_back)
	_glory = _painter(_draw_glory)
	_leaves = Node2D.new()
	_root.add_child(_leaves)
	_front = Heap.new()
	_front.front = true
	_root.add_child(_front)
	_words = _painter(_draw_words)
	_fx = _painter(_draw_fx)
	for node: Node2D in [_back, _front, _fx, _words, _glory]:
		node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_stage.hide()


## Cuts what a hand of three will need before the first one is dealt.
func _warm() -> void:
	if not is_inside_tree():
		return
	var view := get_viewport_rect().size
	var u := view.y / 720.0
	var top := view.y - 246.0 * u
	var spots := PackedFloat32Array([view.x * 0.5 - 310.0 * u, view.x * 0.5, view.x * 0.5 + 310.0 * u])
	_back.lay(view, top, u, spots, 5)
	_front.lay(view, top, u, spots, 9)
	var px := Woodcut.pixel_scale(_root)
	var wanted: Array = _back.wanted() + _front.wanted()
	for motif: String in ["rat_head", "rat_hold", "rat_run"]:
		wanted.append([motif, px * 0.92 * u, 0])
	for s: float in [0.4, 0.6, 0.8]:
		wanted.append(["rat_top", px * s, 0])
	wanted.append(["drop", px * 0.432 * u, 0])
	wanted.append(["bone", px * 0.4 * u, 0])
	for motif: String in ACTION_MOTIFS:
		for dim in 3:
			wanted.append([motif, px * ACTION_PX * u, dim])
	Emblems.warm(wanted)


func _painter(draw_it: Callable) -> Node2D:
	var n := Node2D.new()
	n.draw.connect(draw_it)
	_root.add_child(n)
	return n


func _plain_button(box: Vector2) -> Button:
	var b := Button.new()
	b.custom_minimum_size = box
	b.focus_mode = FOCUS_ALL
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.focus_entered.connect(_refocus)
	return b


# ------------------------------------------------------------------ the hand
func present(pool: Array, stacks: Dictionary, reason: String, remaining: int, skips: int, recipes: Dictionary, perks: Dictionary, grants := 1, terms := {}) -> void:
	var again := visible
	_terms = terms
	offers = pool
	_fork_at = -1
	if not again:
		crow_branch = ""
		taken.clear()
		picks = grants
	_title = terms.get("title", reason)
	_reason = _heading_line()
	_remaining = remaining
	_skips = skips
	_heavy = not reason.begins_with("Blight")
	for b in buttons:
		cards.remove_child(b)
		b.queue_free()
	buttons.clear()
	_notes.clear()
	var fixed: bool = terms.get("free", false) or terms.get("must", false)
	reroll.visible = not fixed or terms.has("reroll_label")
	reroll.disabled = ((remaining == 0 or fixed) and not terms.has("reroll_label")) or terms.get("no_reroll", false)
	reroll.accessibility_name = terms.get("reroll_label", "Reroll, %d left" % remaining) + " " + str(terms.get("reroll_cost", ""))
	arming = false
	banish.visible = burns > 0 and not fixed and not pool.is_empty()
	banish.disabled = not banish.visible
	banish.accessibility_name = "Banish, %d left" % burns
	locking = false
	lock_btn.visible = can_lock and not fixed and not pool.is_empty()
	lock_btn.disabled = not lock_btn.visible
	lock_btn.accessibility_name = "Lock, holding a Perk" if locked_id != "" else "Lock a Perk for the next hand"
	skip.disabled = (skips == 0 or terms.get("must", false)) and not terms.get("free", false) and not pool.is_empty()
	skip.visible = not terms.get("must", false) or pool.is_empty()
	skip.accessibility_name = terms.get("leave_label", "Leave") if terms.get("free", false) else "Skip for 2 Bones, %d left" % skips if skips > 0 else "Continue"
	_retire(again)
	_focused = -1
	for i in pool.size():
		_deal(i, pool[i], stacks, recipes, perks)
	_t = 0.0
	_out = -1.0
	_picked = null
	_committed = false
	closing = false
	_haste = 1.0
	if not again:
		_open()
	# A quote is valid for this exact state, including the last follower.
	if terms.has("prices") or terms.has("reroll_cost"):
		_hold()
	_layout()
	if _art:
		for leaf in _hand:
			leaf.pull(Woodcut.pixel_scale(_root) * leaf.unit, leaf.strike >= 0.0)
		_cut_lines()
		if UiKit.reduce_motion():
			_settle()
	if buttons.size():
		buttons[0].grab_focus()
	elif not skip.disabled:
		skip.grab_focus()


## What the hand is for, and how many leaves of it.
func _heading_line() -> String:
	return _title if picks < 2 or offers.size() < 2 else "%s, take %s" % [_title, ["", "one", "two", "three", "four"][mini(4, picks)]]


func _deal(i: int, perk: PerkDef, stacks: Dictionary, _recipes: Dictionary, perks: Dictionary) -> void:
	if perk.archetype == "Glutton" and DisplayServer.get_name() != "headless":
		preload("res://scripts/modes/endless/king.gd").prepare()
	var n := int(stacks.get(perk.id, 0))
	var info := {"perk": perk, "have": n, "need": perk.max_stacks, "partner": null, "partner_have": 0, "partner_need": 0, "awakens": ""}
	info.caption = _terms.get("prices", {}).get(perk.id, "")
	info.shortfall = perk.id in _terms.get("unavailable", [])
	info.inspect = _terms.has("preview")
	var bundle: Array = _terms.get("bundles", {}).get(perk.id, [perk])
	info.copies = bundle.count(perk)
	# A held Perk says what its next level adds; flavour goes last, apart.
	var said := _next_level(perk.next, n) if n > 0 and perk.next != "" else perk.text
	var lines := [[said, false]]
	var spoken := "%s, %s, %s" % [perk.source, perk.ring_name(), "level %d" % (n + 1) if perk.max_stacks != 1 else "one level"]
	if perk.max_stacks > 1:
		spoken += " of %d" % perk.max_stacks
	var hint := ""
	var game := _round()
	var renouncing := perk.id.begins_with("renounce_")
	if renouncing:
		info.tab = "The " + perk.source
		spoken = info.tab
	if game and game.get("sources") != null and perks.has(perk.id):
		var taking: bool = not info.inspect and _terms.get("action") != "burn" and game.first_night == null
		hint = game.sources.describe(perk, stacks, taking)
		var details := hint.split("\n")
		if game.sources.sleeping == perk.source:
			info.asleep = true
			info.tab = "Asleep  ·  " + Emblems.ring_label(perk)
			hint += "  ·  Asleep until the " + perk.source + " falls"
			details.append("Asleep until the " + perk.source + " falls")
		if taking and game.sources.oath(perk, game.patrons):
			info.tab = details[0]
			if perk.source == "Bone Wyrm":
				info.summary = Emblems.short_text(perk) + ("\nTap to Pounce. Hold 0.4 s to Sacrifice." if stacks.has("pounce") else "\nSacrifice replaces Movement.")
		if perk.id == "pounce" and game.patrons.has("Bone Wyrm"):
			info.summary = "Tap to Pounce every 3 s. Hold 0.4 s to Sacrifice."
		if taking and game.sources.temptation(perk, game.patrons):
			info.summary = "\n".join(details.slice(-2))
			info.banner = "Temptation"
			# Both odds are printed on the card. Repeating them under
			# the hand would push the Perk text over the controls.
			details.resize(details.size() - 2)
		if taking:
			var bases: Array = game.sources.brings(perk, stacks)
			if not bases.is_empty():
				info.banner = "Brings " + bases.back().title
				if game.sources.temptation(perk, game.patrons):
					info.tab = "Temptation · " + Emblems.ring_label(perk)
			elif perk.ring == 4 and not info.has("banner"):
				info.awakens = "Manifest"
		if info.inspect and n == 1:
			for id: String in game.sources.upgrades:
				if perks[id].prerequisite == perk.id:
					lines.append(["Goes dormant  ·  " + perks[id].title, true])
		lines.push_front(["  ·  ".join(details), true])
	if perk.flavour != "":
		lines.append([perk.flavour, false, true])
	var rows := []
	for note: Array in lines:
		for part in _broken(note[0], 18.0, 760.0) if _art else [note[0]]:
			rows.append([part, note[1], note.size() > 2])
	_notes.append(rows)
	var b := _plain_button(Vector2.ZERO)
	if _terms.has("preview") and not renouncing:
		spoken = "Offer one held stack for a trade."
	if perk.cursed:
		spoken += ", Cursed"
	spoken += " " + str(_terms.get("prices", {}).get(perk.id, ""))
	if _terms.has("balance"):
		spoken += ". " + _terms.balance
	b.accessibility_name = " ".join([perk.title + ".", spoken + ".", said, hint]).strip_edges()
	if info.shortfall:
		b.accessibility_name += " Unavailable."
	cards.add_child(b)
	b.pressed.connect(select.bind(perk.id))
	b.focus_entered.connect(func() -> void: _focus(buttons.find(b)))
	buttons.append(b)
	if not _art:
		return
	var leaf: Node2D = Leaf.new()
	leaf.info = info
	leaf.lean = deg_to_rad([-1.7, 1.1, -0.8, 1.9][i % 4])
	leaf.delay = 0.08 + i * STAGGER
	leaf.spin = -1.0 if i % 2 else 1.0
	if perk.rare:
		leaf.strike = maxf(STRIKE, leaf.delay + RISE) + 0.04 + (0.05 if perk.cursed else 0.0)
		leaf.struck = false
	leaf.hide()
	_leaves.add_child(leaf)
	_hand.append(leaf)


func _round() -> Node:
	var hud := get_parent()
	return hud.get_parent() if hud else null


## The old hand: torn off for a Reroll, else simply cleared.
func _retire(tear: bool) -> void:
	_release_camera()
	for leaf in _hand:
		if tear and leaf.landed and not UiKit.reduce_motion():
			for side: float in [-1.0, 1.0]:
				var h: Node2D = leaf.half(side)
				h.how = "tear"
				h.left_at = _live
				h.spin = side
				_leaves.add_child(h)
				_gone.append(h)
			_spray(leaf.home, 10, 1.0)
		leaf.queue_free()
	_hand.clear()
	_picked = null
	if not tear:
		for leaf in _gone:
			leaf.queue_free()
		_gone.clear()


func _open() -> void:
	show()
	_paused = false
	_slow = 0.0
	_quick = -1.0
	_live = 0.0
	_drawing = -1
	_surge_from = _back.rise if _art and _stage.visible else 0.0
	_runners.clear()
	_rings.clear()
	if _art:
		_root.modulate.a = 1.0
		_stage.show()
	if UiKit.reduce_motion():
		_hold()


## Stops the street.
func _hold() -> void:
	if _slow >= 0.0:
		_slow = -1.0
		Engine.time_scale = 1.0
	if not _paused:
		_paused = true
		get_tree().paused = true


# ------------------------------------------------------------------ layout
func _layout() -> void:
	if not is_inside_tree():
		return
	var view := get_viewport_rect().size
	var n := maxi(1, offers.size())
	var gap := 18.0 if n > 5 else (46.0 if n < 4 else 34.0)
	var u := minf(view.y / 720.0, (view.x - 40.0) / (n * 264.0 + (n - 1) * gap + 50.0))
	u = minf(u, 2.0)
	var top := view.y - 246.0 * (view.y / 720.0)
	var step := (264.0 + gap) * u
	var spots := PackedFloat32Array()
	for i in offers.size():
		var x := view.x * 0.5 + (i - (n - 1) * 0.5) * step
		spots.append(x)
		var home := Vector2(x, top + (40.0 - 215.0) * u)
		if i < buttons.size():
			buttons[i].position = home - Emblems.BLOCK * 0.5 * u
			buttons[i].size = Vector2(264, 400) * u
		if i < _hand.size():
			_hand[i].home = home
			_hand[i].unit = u
	var k := view.y / 720.0
	actions.reset_size()
	actions.position = Vector2((view.x - actions.size.x) * 0.5, view.y - 62.0 * k)
	if _art:
		_back.lay(view, top, u, spots, 5)
		_front.lay(view, top, u, spots, 9)


func _refocus() -> void:
	if not get_viewport().gui_get_focus_owner() in buttons:
		_focused = -1


func _focus(i: int) -> void:
	_focused = i


# ------------------------------------------------------------------ the pick
func _ask_reroll() -> void:
	if not closing and visible and not reroll.disabled:
		rerolled.emit()


## Banish held ready, or put down again; the leaf chosen next is burnt.
func _ask_banish() -> void:
	if closing or not visible or banish.disabled:
		return
	arming = not arming
	if arming:
		locking = false
		if not buttons.is_empty():
			buttons[0].grab_focus()


## Lock held ready, or put down again; the leaf chosen next is locked or unlocked.
func _ask_lock() -> void:
	if closing or not visible or lock_btn.disabled:
		return
	locking = not locking
	if locking:
		arming = false
		if not buttons.is_empty():
			buttons[0].grab_focus()



# The Murder Dives offers two flights on its own card. Cancel returns to the same hand.
func _fork_box(row: int) -> Rect2:
	var card := buttons[_fork_at].get_global_rect()
	var inset := Vector2(0.055, 0.21 + row * 0.285)
	return Rect2(card.position + card.size * inset, card.size * Vector2(0.89, 0.28))


func _print_fork() -> void:
	for i in 2:
		var box := _fork_box(i)
		var k := minf(box.size.x / 191.0, box.size.y / 96.0)
		var centre := box.get_center()
		_words.draw_rect(box, Woodcut.RED_COLOR if i == _wing else Woodcut.INK_COLOR)
		_words.draw_rect(box.grow(-3.0 * k), Woodcut.BONE_COLOR, false, k)
		var label := "1  Dive-bombers" if i == 0 else "2  Sky Swarm"
		_letter(_words, label, centre - Vector2(0, 15 * k), 20 * k)
		_letter(_words, "4 birds   ·   2.6 m blast" if i == 0 else "8 birds   ·   Full power", centre + Vector2(0, 8 * k), 15 * k, Woodcut.BONE, false)
		_letter(_words, "Half to others" if i == 0 else "Staggered dives", centre + Vector2(0, 28 * k), 15 * k, Woodcut.BONE, false)


func _flight_input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	var pick := -1
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_fork_at = -1
		return
	if event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"):
		_wing = 0
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"):
		_wing = 1
	elif event.is_action_pressed("ui_accept"):
		pick = _wing
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2]:
		pick = event.keycode - KEY_1
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A: pick = _wing
			JOY_BUTTON_B: _fork_at = -1
			JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_LEFT: _wing = 0
			JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT: _wing = 1
	elif event is InputEventMouse:
		var at: Vector2 = get_global_transform() * make_input_local(event).position
		for i in 2:
			if _fork_box(i).has_point(at):
				_wing = i
				if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
					pick = i
		if event is InputEventMouseButton and event.pressed and pick == -1:
			_fork_at = -1
	if pick >= 0:
		_fork_at = -1
		crow_branch = "burst" if pick == 0 else "sky"
		select("upgrade_crow_call")


func select(id: String) -> void:
	if closing or not visible:
		return
	if id in _terms.get("unavailable", []):
		return
	if _terms.has("preview") and id != "":
		_terms.preview.call(id)
		return
	if arming and id != "":
		arming = false
		_burn(id)
		return
	arming = false
	if locking and id != "":
		locking = false
		locked_id = "" if locked_id == id else id
		locked.emit(locked_id)
		return
	locking = false
	if id == "upgrade_crow_call" and crow_branch == "":
		_fork_at = offers.find_custom(func(p: PerkDef) -> bool: return p.id == id)
		if _fork_at >= 0:
			_wing = 0
			_hold()
			_settle()
			buttons[_fork_at].grab_focus()
		return
	if id != "" and picks > 1 and offers.size() > 1:
		_take(id)
		return
	closing = true
	_hold()
	_settle()
	_out = 0.0
	_picked = null
	_picked_id = id
	for leaf in _hand:
		leaf.left_at = _live
		leaf.how = "drop" if id != "" else "sink"
		if id != "" and leaf.info.perk.id == id:
			leaf.how = _terms.get("action", "eaten")
			if leaf.how == "take":
				leaf.how = "eaten"
			_picked = leaf
	if _picked:
		_pace(_picked.info.perk)
		_leaves.move_child(_picked, -1)
		# Every hand's chosen card goes by its rarity (P2), a Landmark's or a Chest's too.
		if not UiKit.reduce_motion() and _picked.how == "eaten":
			_picked.how = "blight"
			_shake = 0.0
			return
		_shake = maxf(_shake, 9.0 if _picked.info.awakens != "" else 4.0)
		_spray(_picked.home, 22 if _picked.info.awakens != "" else 10, 1.2)


## "Every 6.4 s, then every 5 s." names the second level and the third: a card
## holding `held` levels says only the one it offers now (P3).
static func _next_level(next: String, held: int) -> String:
	var parts := next.split(", then ")
	if parts.size() < 2:
		return next
	var said := parts[clampi(held - 1, 0, parts.size() - 1)].strip_edges().trim_suffix(".")
	return said.left(1).to_upper() + said.substr(1) + "."


## Still coming up: a leaf not yet landed, or a rare one not yet struck red.
func _dealing() -> bool:
	for leaf in _hand:
		if not leaf.landed or not leaf.struck:
			return true
	return false


## The chosen leaf's rarity sets how long it rattles and how hard it bursts.
func _pace(perk: PerkDef) -> void:
	_tier = int(perk.tier)
	_tension = TENSIONS[_tier]
	_pop = LIFT + _tension + SPRING
	_rot = _pop + 0.06
	_rot_end = _rot + 0.40
	# A legendary's ink does not fly to the Lead Rat: its awakening comes down instead.
	_transfer = _pop + (0.12 if _tier == PerkDef.Tier.LEGENDARY else FLIGHTS[_tier])
	_popped = false


## A legendary chosen in a page that is drawn: the street stays stopped and dark
## until its awakening comes down over it.
func _waking() -> bool:
	return _art and _picked != null and _tier == PerkDef.Tier.LEGENDARY and not UiKit.reduce_motion() and _picked_id != ""


## Banish: the leaf burns where it lies, and the round deals the hand again.
func _burn(id: String) -> void:
	for i in offers.size():
		if offers[i].id != id:
			continue
		if i < _hand.size():
			var leaf: Node2D = _hand.pop_at(i)
			leaf.left_at = _live
			leaf.how = "burn"
			_leaves.move_child(leaf, -1)
			_gone.append(leaf)
			_shake = maxf(_shake, 5.0)
			_spray(leaf.home, 14, 1.0, true)
		break
	banished.emit(id)


## One leaf of a hand that grants more: eaten, while the others wait.
func _take(id: String) -> void:
	_hold()
	_settle()
	picks -= 1
	taken.append(id)
	if id == locked_id:
		locked_id = ""
		locked.emit("")
	for i in offers.size():
		if offers[i].id != id:
			continue
		offers.remove_at(i)
		_notes.remove_at(i)
		var b: Button = buttons.pop_at(i)
		cards.remove_child(b)
		b.queue_free()
		if i < _hand.size():
			var leaf: Node2D = _hand.pop_at(i)
			leaf.left_at = _live
			leaf.how = "eaten"
			_leaves.move_child(leaf, -1)
			_gone.append(leaf)
			_shake = maxf(_shake, 5.0)
			_spray(leaf.home, 12, 1.2)
		break
	_focused = -1
	_reason = _heading_line()
	if _art:
		_cut_lines()
	buttons[0].grab_focus()


func _commit() -> void:
	_committed = true
	hide()
	closing = false
	if _waking():
		_wake_wait = 0.0
	else:
		_resume()
	var all := taken.duplicate()
	taken.clear()
	if _picked_id != "" or all.is_empty():
		all.append(_picked_id)
	for id: String in all:
		chosen.emit(id)


## The street moves again, slowly at first.
func _resume() -> void:
	_paused = false
	get_tree().paused = false
	if not UiKit.reduce_motion():
		_quick = 0.0
		Engine.time_scale = 0.2


## Every leaf printed and in its place.
func _settle() -> void:
	_t = maxf(_t, 5.0)
	for leaf in _hand:
		leaf.collect()
		leaf.landed = true
		if not leaf.struck:
			leaf.stamp_red()
		leaf.show()


# ------------------------------------------------------------------ time
func _process(delta: float) -> void:
	var real := delta / maxf(0.01, Engine.time_scale) * _haste
	# The long-frame cap comes before the haste, or a press is worth only 1.5x at 30 FPS.
	var stepped := minf(delta / maxf(0.01, Engine.time_scale), 0.05) * _haste
	_run_clock(real)
	if _wake_wait >= 0.0:
		_wake_wait += real
		var game := _round()
		var woke: bool = game != null and game.get("awakening") != null and game.awakening.playing()
		if woke or _wake_wait >= WAKE_WAIT:
			# The awakening lets the street go when it tears; without one, this does.
			_wake_wait = -1.0
			if not woke:
				_resume()
			if _art:
				_stage.hide()
			_retire(false)
			_out = -1.0
	if _art:
		Emblems.take_warm(visible)
	if visible and closing and not _committed:
		_out += stepped
		var pause_for := _transfer if _picked and _picked.how == "blight" else COMMIT
		if _out >= (0.12 if UiKit.reduce_motion() else pause_for):
			_commit()
	elif _out >= 0.0:
		_out += stepped
	if not _art or not _stage.visible:
		return
	if not visible and get_tree().paused and _wake_wait < 0.0:
		_out = LEAVE
	_animate(minf(real, 0.05))


func _run_clock(real: float) -> void:
	if _slow >= 0.0 and visible and not _paused:
		_slow += real
		var director: Node = get_tree().get_first_node_in_group("round_director")
		if director and director.has_method("has_ended") and director.has_ended():
			_abandon()
		elif _slow >= EASE_IN:
			_hold()
		else:
			Engine.time_scale = lerpf(1.0, 0.12, _slow / EASE_IN)
	elif _quick >= 0.0:
		_quick += real
		if _quick >= EASE_OUT or get_tree().paused:
			_quick = -1.0
			Engine.time_scale = 1.0
		else:
			Engine.time_scale = lerpf(0.2, 1.0, pow(_quick / EASE_OUT, 1.6))


## The Round ended while the street was slowing: there is nothing left to choose.
func _abandon() -> void:
	_slow = -1.0
	Engine.time_scale = 1.0
	closing = false
	_committed = true
	hide()
	_retire(false)
	if _art:
		_stage.hide()


func _exit_tree() -> void:
	_release_camera()
	preload("res://scripts/modes/endless/king.gd").finish_preparing()
	Emblems.take_warm(true)
	_take_lines(true)
	if _slow >= 0.0 or _quick >= 0.0:
		Engine.time_scale = 1.0


# ------------------------------------------------------------------ animation
static func _posed(x: float) -> float:
	return floorf(x * FPS) / FPS


func _animate(dt: float) -> void:
	_t += dt
	_live += dt
	# Keep input, transforms and the commit clock continuous. Only the six
	# canvas drawings need a new list of commands on a change of pose.
	var drawing := floori(_live * FPS)
	var redraw := drawing != _drawing
	_drawing = drawing
	var calm := UiKit.reduce_motion()
	var rise := 1.0
	if _out < 0.0:
		rise = _surge(_live)
		if _surge_from > 0.0:
			rise = maxf(rise, _surge_from)
	elif _out >= COMMIT * 0.6:
		rise = 1.0 - clampf((_posed(_out) - COMMIT * 0.6) / (LEAVE - 0.16 - COMMIT * 0.6), 0.0, 1.0)
		rise = 1.0 - pow(1.0 - rise, 1.7)
	if calm:
		rise = 1.0
		_root.modulate.a = clampf(_live / 0.15, 0.0, 1.0) if _out < 0.0 else clampf(1.0 - _out / 0.24, 0.0, 1.0)
	for heap: Node2D in [_back, _front]:
		heap.rise = rise
		heap.t = _live
		heap.focus = move_toward(heap.focus, 1.0 if _focused >= 0 and _out < 0.0 else 0.0, dt * 8.0)
		if _focused >= 0 and _focused < _hand.size():
			heap.focus_x = _hand[_focused].home.x
		if redraw:
			heap.queue_redraw()
	for i in _hand.size():
		_pose(_hand[i], i, dt, calm)
		if calm:
			_hand[i].param("fade", _root.modulate.a * (0.4 if _hand[i].how == "drop" else 1.0))
	for leaf: Node2D in _gone.duplicate():
		if leaf.how == "eaten" or leaf.how == "burn":
			_pose_leaving(leaf, calm)
			if calm or _live - leaf.left_at > (0.5 if leaf.how == "burn" else 0.4):
				_gone.erase(leaf)
				leaf.queue_free()
		else:
			_pose_torn(leaf)
	_shake = move_toward(_shake, 0.0, dt * 34.0)
	if not calm and _shake > 0.0:
		var f := int(_live * FPS * 2.0)
		_root.position = Vector2(sin(f * 12.9), cos(f * 7.3)) * _shake * UiKit.shake_scale()
	else:
		_root.position = Vector2.ZERO
	_step_fx(dt)
	var transfer: bool = _picked != null and _picked.how == "blight"
	_fx.z_index = 4 if transfer else 0
	var shroud := 0.0
	if transfer:
		_blight_kick()
		if not _popped and _out >= _pop:
			_popped = true
			_shake = maxf(_shake, [0.0, 6.0, 11.0, 16.0][_tier] as float)
			if SPRAYS[_tier] > 0:
				_spray(get_viewport_rect().size * 0.5, SPRAYS[_tier], 1.0 + 0.25 * _tier, true)
		shroud = smoothstep(0.0, _pop, _out) * (1.0 - smoothstep(_rot, _transfer - 0.04, _out))
		if _tier == PerkDef.Tier.LEGENDARY and _out >= _pop:
			shroud = 1.0
	_scrim.self_modulate.a = _scrim_alpha()
	(_scrim.material as ShaderMaterial).set_shader_parameter("shroud", shroud)
	if _words:
		_words.z_index = 3 if _fork_at >= 0 else 0
	if redraw:
		for node: Node2D in [_scrim, _glory, _words, _fx]:
			node.queue_redraw()
	if _out >= LEAVE and _committed and _wake_wait < 0.0:
		_stage.hide()
		_retire(false)
		_out = -1.0


func _surge(x: float) -> float:
	var k := clampf(_posed(x) / SURGE, 0.0, 1.0)
	if k >= 1.0:
		return 1.0 + (0.05 if x < SURGE + 0.09 else 0.0) * (1.6 if _heavy else 1.0)
	return 1.0 - pow(1.0 - k, 2.0)


## A leaf shoved up out of the heap: under, half out, past its place, down, home.
func _pose(leaf: Node2D, i: int, dt: float, calm: bool) -> void:
	var at: Vector2 = leaf.home
	var rot: float = leaf.lean
	var s := 1.0
	if leaf.how == "":
		var age: float = _t - leaf.delay - (TEAR * 0.5 if not _gone.is_empty() else 0.0)
		if not leaf.landed:
			if age < 0.0 or not leaf.ready_to_show():
				leaf.delay += dt if age >= 0.0 else 0.0
				leaf.hide()
				return
			leaf.collect()
			leaf.show()
			var k := _posed(age) / RISE
			if k < 1.0:
				var keys := [430.0, 220.0, 40.0, -34.0, -12.0]
				at.y += keys[mini(4, int(k * 4.01))] * leaf.unit
				rot += leaf.spin * deg_to_rad([16.0, -9.0, 5.0, -4.0, 1.0][mini(4, int(k * 4.01))])
			else:
				leaf.landed = true
				_shake = maxf(_shake, 3.0)
				_spray(leaf.home + Vector2(0, 170) * leaf.unit, 6, 0.8)
		if not leaf.struck and leaf.landed and _t >= leaf.strike:
			leaf.stamp_red()
			_shake = maxf(_shake, 13.0 if leaf.info.perk.cursed else 8.0)
			_spray(leaf.home - Vector2(0, 60) * leaf.unit, 14, 1.2, true)
		if leaf.strike >= 0.0 and not calm:
			# The press coming down: it swells, then is driven home.
			var x: float = _t - leaf.strike
			if x > -0.10 and x < 0.0:
				s *= 1.0 + 0.10 * (x + 0.10) / 0.10
			elif x >= 0.0 and x < 0.085:
				s *= 0.955
		var want := 1.0 if i == _focused and leaf.landed else 0.0
		leaf.lift = move_toward(leaf.lift, want, dt * 9.0)
		var e: float = leaf.lift
		if not calm:
			at.y -= 8.0 * e * leaf.unit
			rot = lerpf(rot, 0.0, e)
			s *= 1.0 + 0.035 * e
		leaf.z_index = 1 if e > 0.5 else 0
		leaf.param("boil", 0.8 * e if not calm else 0.0)
		leaf.param("pose", float(int(_live * 5.0) % 4) if not calm else 0.0)
		leaf.param("shade", lerpf(0.88 if _focused >= 0 else 0.9, 1.0, e))
	else:
		_pose_leaving(leaf, calm)
		return
	leaf.position = at
	leaf.rotation = rot
	leaf.scale = Vector2.ONE * s * leaf.unit


# The street is paused, so a normal camera shake would only start on resume.
# Kick the print and street together, then restore the camera before absorption.
func _blight_kick() -> void:
	var frame := roundi((_out - _pop) * FPS * 2.0)
	var strength: float = UiKit.shake_scale() * KICKS[_tier]
	if frame < 0 or frame >= KICK.size() or strength <= 0.0:
		_release_camera()
		return
	var kick: Vector2 = KICK[frame] * strength
	_root.position = kick * (get_viewport_rect().size.y / 720.0)
	if not is_instance_valid(_kick_camera):
		_kick_camera = get_viewport().get_camera_3d()
		if not _kick_camera:
			return
		_rest_offset = Vector2(_kick_camera.h_offset, _kick_camera.v_offset)
	var metre := _kick_camera.size / 720.0
	_kick_camera.h_offset = _rest_offset.x - kick.x * metre
	_kick_camera.v_offset = _rest_offset.y + kick.y * metre


func _release_camera() -> void:
	if is_instance_valid(_kick_camera):
		_kick_camera.h_offset = _rest_offset.x
		_kick_camera.v_offset = _rest_offset.y
	_kick_camera = null


# Pull the focused print forward, brace, then spring past its resting size.
# Keep the entire emblem intact through the biggest pose.
func _blight_pose(leaf: Node2D) -> void:
	var t := _out
	var view := get_viewport_rect().size
	var k := view.y / 720.0
	var lift := 1.0 - pow(1.0 - clampf(t / LIFT, 0.0, 1.0), 3.0)
	var tension := clampf((t - LIFT) / _tension, 0.0, 1.0)
	var push := smoothstep(0.0, 1.0, tension)
	# A faint shiver turns into a hard rattle. Only the card moves until the pop.
	var shake := (0.20 + 0.80 * tension * tension) * UiKit.shake_scale() if t >= LIFT else 0.0
	shake *= 1.0 - smoothstep(0.96, 1.0, tension)
	var frame := floorf(t * FPS * 2.0)
	var beat := maxf(0.0, frame / (FPS * 2.0) - LIFT)
	var phase := TAU * (4.5 * beat + 3.1 * beat * beat)
	var tilt := Vector2(sin(phase + 0.65), 0.78 * cos(phase * 0.76))
	var from: Vector2 = leaf.home - Vector2.DOWN * 8.0 * leaf.unit * leaf.lift
	leaf.position = from.lerp(view * 0.5, lift) + tilt * (8.5 * k * shake)
	leaf.rotation = leaf.lean * (1.0 - leaf.lift) * (1.0 - lift) + tilt.x * shake * 0.027
	var size_at_pick: float = leaf.unit * (1.0 + 0.035 * leaf.lift)
	var reach := lerpf(size_at_pick, 1.17 * k, lift) + 0.13 * k * push
	var spring := smoothstep(_pop - SPRING, _pop, t)
	var brace := smoothstep(_pop - 2.0 * SPRING, _pop - SPRING, t) - spring
	# Hold the peak for a sliver of time so it survives a slower frame.
	var since := maxf(0.0, t - _pop - 0.02)
	spring *= cos(since * TAU / 0.16) * exp(-14.0 * since)
	leaf.scale = Vector2.ONE * (reach + 0.16 * k * spring) - Vector2(0.045, 0.10) * k * brace
	leaf.z_index = 2
	leaf.param("shade", 1.0)
	leaf.param("boil", 1.2 + 3.0 * shake)
	leaf.param("pose", frame)
	leaf.param("taint", smoothstep(0.25, 1.0, tension))
	leaf.param("rot", smoothstep(_rot, _rot_end, t))
	leaf.visible = t < _rot_end


func _draw_blight() -> void:
	if _out < LIFT or _out >= _transfer:
		return
	var view := get_viewport_rect().size
	var k := view.y / 720.0
	if _out < _pop:
		BlightInk.gather(_fx, _picked.transform, k, (_out - LIFT) / _tension)
	elif _tier != PerkDef.Tier.LEGENDARY:
		BlightInk.scatter(_fx, view * 0.5, _lead_at() - _root.position, k, (_out - _pop) * BlightInk.FLIGHT / FLIGHTS[_tier])


func _pose_leaving(leaf: Node2D, calm: bool) -> void:
	var x := _posed(_live - leaf.left_at + 0.02)
	if calm:
		return
	if leaf.how == "blight":
		_blight_pose(leaf)
		return
	var at: Vector2 = leaf.home
	if leaf.how == "burn":
		leaf.param("burn", clampf((x + 0.045) / 0.46, 0.0, 1.0))
		leaf.position = at + Vector2(0, x * x * 68.0) * leaf.unit
		leaf.rotation = leaf.lean - 0.28 * x
		leaf.visible = x < 0.49
		return
	if leaf.how == "give":
		var cam := get_viewport().get_camera_3d()
		var altar := cam.unproject_position(_terms.place) if cam else _lead_at()
		var paid := clampf(x / 0.50, 0.0, 1.0)
		leaf.position = at.lerp(altar, paid * paid)
		leaf.rotation = leaf.lean + 0.4 * paid
		leaf.scale = Vector2.ONE * leaf.unit * (1.0 - 0.93 * paid)
		leaf.visible = paid < 1.0
		return
	if leaf.how == "eaten":
		# One struck frame, then bitten away from its edges inward.
		var s := 1.0
		if x < 0.15:
			s = 1.09
			leaf.param("invert", 1.0)
		else:
			leaf.param("invert", 0.0)
			s = 1.07
		leaf.param("shade", 1.0)
		leaf.param("boil", 2.5)
		leaf.param("pose", floorf(x * FPS))
		leaf.bite(_bites(clampf((x - 0.08) / 0.26, 0.0, 1.0)))
		leaf.position = at + Vector2(sin(x * 70.0) * 5.0, -14.0 + 60.0 * x * x) * leaf.unit
		leaf.rotation = sin(x * 60.0) * 0.03
		leaf.scale = Vector2.ONE * leaf.unit * s
		leaf.z_index = 2
		leaf.visible = x < 0.33
		return
	if leaf.how == "drop":
		# Let go: it tips and goes under.
		leaf.position = at + Vector2(leaf.spin * 70.0 * x, -20.0 * x + 4300.0 * x * x) * leaf.unit
		leaf.rotation = leaf.lean + leaf.spin * 2.1 * x
	else:
		leaf.position = at + Vector2(0, 4300.0 * x * x) * leaf.unit
		leaf.rotation = leaf.lean + leaf.spin * 0.5 * x
	leaf.z_index = 0
	leaf.param("shade", 0.74)
	leaf.visible = x < 0.5


func _pose_torn(leaf: Node2D) -> void:
	var x := _posed(_live - leaf.left_at)
	leaf.position = leaf.home + Vector2(leaf.spin * (26.0 + 360.0 * x), -20.0 + 1500.0 * x * x) * leaf.unit
	leaf.rotation = leaf.lean + leaf.spin * (0.06 + 2.3 * x)
	leaf.scale = Vector2.ONE * leaf.unit
	leaf.param("shade", 0.85)
	if x > TEAR + 0.12:
		_gone.erase(leaf)
		leaf.queue_free()


## Bites over the whole block, from its lower edges inward.
func _bites(k: float) -> PackedVector3Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var all: Array[Vector4] = []
	for row in 7:
		for col in 4:
			var c := Vector2(43.0 + 66.0 * col, 40.0 + 64.0 * row) + Vector2(rng.randf_range(-8, 8), rng.randf_range(-8, 8))
			all.append(Vector4(c.x, c.y, rng.randf_range(56, 66), -absf(c.x - 142.0) - c.y * 0.32 + rng.randf() * 70.0))
	all.sort_custom(func(x, y): return x.w < y.w)
	var out := PackedVector3Array()
	for i in ceili(k * 28.0):
		out.append(Vector3(all[i].x, all[i].y, all[i].z))
	return out


# ------------------------------------------------------------------ scraps
func _spray(at: Vector2, n: int, force: float, red := false) -> void:
	if not _art or UiKit.reduce_motion():
		return
	for i in n:
		var a := randf() * TAU
		_chips.append({"p": at + Vector2(cos(a) * 110.0, sin(a) * 60.0), "v": Vector2(cos(a) * randf_range(120, 420), sin(a) * 220.0 - randf_range(80, 300)) * force,
			"r": randf() * TAU, "w": randf_range(-9, 9), "s": randf_range(3.0, 9.0), "c": Woodcut.RED_COLOR if red or randf() < 0.18 else (Woodcut.BONE_COLOR if randf() < 0.4 else Woodcut.INK_COLOR), "age": 0.0})


func _lead_at() -> Vector2:
	var cam := get_viewport().get_camera_3d()
	var rat := get_tree().get_first_node_in_group("lead_rat") as Node3D
	if cam and rat and not cam.is_position_behind(rat.global_position):
		return cam.unproject_position(rat.global_position)
	return get_viewport_rect().size * 0.5


func _step_fx(dt: float) -> void:
	for c: Dictionary in _chips.duplicate():
		c.age += dt
		c.v.y += 1500.0 * dt
		c.p += c.v * dt
		c.r += c.w * dt
		if c.age > 0.7:
			_chips.erase(c)
	if UiKit.reduce_motion():
		return
	if _picked and _picked.how == "eaten" and _out >= COMMIT + 0.02 and _runners.is_empty() and _rings.is_empty() and _out < COMMIT + 0.12:
		for i in 12:
			_runners.append({"a": _climber(i, 1.0), "bow": randf_range(40, 130) * (-1.0 if i % 2 else 1.0), "at": _out + 0.008 * i, "time": randf_range(0.27, 0.35), "scrap": i % 4 != 3, "red": i % 3 == 0})
	if _out < 0.0:
		return
	if _picked == null and _picked_id == "" and _skips > 0 and _terms.get("free", false) == false and _runners.is_empty() and _rings.is_empty() and _out > 0.05 and _out < 0.2:
		for i in 2:
			_runners.append({"a": Vector2(get_viewport_rect().size.x * 0.5 + (i * 2 - 1) * 40.0, get_viewport_rect().size.y - 150.0), "bow": -140.0 - 50.0 * i, "at": _out + i * 0.06, "time": 0.42, "bone": true})
	if _picked and _picked.how == "eaten" and _rings.is_empty() and _out > LEAVE - 0.16:
		_rings.append({"at": _out})


# ------------------------------------------------------------------ drawing
func _scrim_alpha() -> float:
	var k := clampf(_posed(_live) / 0.2 + 0.25, 0.0, 1.0) if _out < 0.0 else 1.0 - clampf((_posed(_out) - 0.12) / 0.42, 0.0, 1.0)
	if _surge_from > 0.5 and _out < 0.0:
		k = 1.0
	if _picked and _picked.how == "blight":
		k = 1.0 - smoothstep(_rot, _rot_end + 0.04, _out)
		if _tier == PerkDef.Tier.LEGENDARY and _out >= _pop:
			k = 1.0
	return SCRIM * k


func _draw_scrim() -> void:
	var view := get_viewport_rect().size
	_scrim.draw_rect(Rect2(-Vector2.ONE * 40.0, view + Vector2.ONE * 80.0), Color(0.055, 0.045, 0.038, 1.0))


func _draw_glory() -> void:
	for leaf in _hand:
		# A rare one chosen bursts in the glory too.
		var burst: bool = leaf == _picked and leaf.how == "blight" and _tier >= PerkDef.Tier.RARE and _out >= _pop - 0.04
		if (leaf.info.awakens == "" and not burst) or not leaf.visible or leaf.how in ["drop", "sink"]:
			continue
		if leaf.how == "" and not leaf.landed:
			continue
		var s := 1.0
		var alpha := 1.0
		if leaf.how == "blight":
			s = leaf.scale.x / leaf.unit
			alpha = 1.0 - smoothstep(_rot, _rot + 0.22, _out)
		elif leaf.how == "eaten":
			var x := _posed(_live - leaf.left_at)
			s = 1.0 + 1.4 * x
		else:
			var age: float = _t - leaf.delay - RISE
			s = 0.55 + 0.45 * clampf(_posed(age) / 0.17, 0.0, 1.0) if age < 0.2 else 1.0 + 0.03 * leaf.lift
		var f := int(_live * 4.0) % 2 if not UiKit.reduce_motion() else 0
		var r: float = 305.0 * s * leaf.unit
		var tex := Emblems.glory(f)
		# Leave the heading, Ring and controls clear until the choice is made.
		var radius := Vector2(r, r * 1.12)
		if leaf.how == "":
			radius.y = minf(radius.y, 210.0 * leaf.unit)
		_glory.draw_texture_rect(tex, Rect2(leaf.position - radius, radius * 2.0), false, Color(1, 1, 1, alpha))


func _line(text: String, size_: float, fill := Woodcut.BONE, cut := true) -> Array:
	var px := snappedf(Woodcut.pixel_scale(_root), 0.05)
	var key := _line_key(text, size_, fill, cut, px)
	_take_lines(false)
	if not _line_cache.has(key):
		var l := Emblems.line(text, size_, px, fill, cut)
		_line_cache[key] = [ImageTexture.create_from_image(l[0]), l[1]]
	return _line_cache[key]


func _line_key(text: String, size_: float, fill: String, cut: bool, px: float) -> String:
	return "%s|%.1f|%s|%s|%.2f" % [text, size_, fill, cut, px]


## Cuts the words of this hand off the main thread; they show a moment later.
func _cut_lines() -> void:
	_take_lines(true)
	if _line_cache.size() > 80:
		_line_cache.clear()
	var k := get_viewport_rect().size.y / 720.0
	var px := snappedf(Woodcut.pixel_scale(_root), 0.05)
	var wanted := [[_reason, 34.0 * k, Woodcut.BONE, true], ["Leave", 23.0 * k, Woodcut.BONE, true], ["Reroll", 23.0 * k, Woodcut.BONE, true], ["Skip", 23.0 * k, Woodcut.BONE, true], ["R", 15.0 * k, "#a8977a", false]]
	if banish.visible:
		wanted.append_array([["Banish", 23.0 * k, Woodcut.BONE, true], ["Banish", 23.0 * k, NOTE_RED, true], ["B", 15.0 * k, "#a8977a", false]])
	if lock_btn.visible:
		wanted.append_array([["Lock", 23.0 * k, Woodcut.BONE, true], ["Lock", 23.0 * k, NOTE_RED, true], ["L", 15.0 * k, "#a8977a", false]])
	for notes: Array in _notes:
		for note: Array in notes:
			wanted.append([note[0], 18.0 * k, _note_ink(note), false])
	var jobs := {}
	for w: Array in wanted:
		var key := _line_key(w[0], w[1], w[2], w[3], px)
		if not _line_cache.has(key):
			Emblems.prime(w[0])
			jobs[key] = w
	if not jobs.is_empty():
		_lines_task = WorkerThreadPool.add_task(_cut_line_images.bind(jobs, px))


func _cut_line_images(jobs: Dictionary, px: float) -> void:
	for key: String in jobs:
		var w: Array = jobs[key]
		_lines_cut[key] = Emblems.line(w[0], w[1], px, w[2], w[3])


func _take_lines(wait: bool) -> void:
	if _lines_task < 0 or not (wait or Run.task_done(_lines_task)):
		return
	WorkerThreadPool.wait_for_task_completion(_lines_task)
	_lines_task = -1
	for key: String in _lines_cut:
		if _line_cache.has(key):
			continue  # cut on the main thread meanwhile, and maybe drawn already this frame
		_line_cache[key] = [ImageTexture.create_from_image(_lines_cut[key][0]), _lines_cut[key][1]]
	_lines_cut.clear()


## Draws a line with its baseline's middle at `at`; returns its width.
func _letter(ci: CanvasItem, text: String, at: Vector2, size_: float, fill := Woodcut.BONE, cut := true, tint := Color.WHITE, from_left := false) -> float:
	var l := _line(text, size_, fill, cut)
	var box: Rect2 = l[1]
	var w := box.size.x - 12.0
	var x := at.x if from_left else at.x - w * 0.5
	ci.draw_texture_rect(l[0], Rect2(Vector2(x, at.y) + box.position, box.size), false, tint)
	return w


func _draw_grip() -> void:
	if _focused < 0 or _focused >= _hand.size() or _out >= 0.0:
		return
	var leaf: Node2D = _hand[_focused]
	if not leaf.landed or not leaf.visible:
		return
	var plate := leaf.transform
	for side: float in [-1, 1]:
		var place := plate.translated_local(Vector2(side * 132, 43))
		_words.draw_set_transform_matrix(place.scaled_local(Vector2(-side, 1.0)))
		_words.draw_colored_polygon(_grip, Color(Woodcut.BONE))
		_words.draw_polyline(_outline, Color(Woodcut.INK), 1.6, true)
		_words.draw_colored_polygon(_gouge, Color(Woodcut.RED))
	_words.draw_set_transform(Vector2.ZERO)


func _draw_words() -> void:
	if _out >= 0.0 and not UiKit.reduce_motion():
		return
	var view := get_viewport_rect().size
	var k := view.y / 720.0
	if _live < 0.16 and not UiKit.reduce_motion() and _surge_from <= 0.0:
		return
	var lead := Vector2(view.x * 0.5, 50.0 * k)
	var w := _letter(_words, _reason, lead + Vector2(22.0 * k, 0), 34.0 * k)
	var mark: String = _terms.get("mark", {"Landmark": "house", "Exterminator": "skull"}.get(_reason.get_slice(" ", 0), "drop"))
	var s := 0.36 * k
	var board: Texture2D = _terms.get("board")
	var print_ := board if board else Emblems.stamp(mark, Woodcut.pixel_scale(_words) * s * 1.2)
	var mark_size := Vector2(120, 136) * s if board else Vector2(130, 130) * s
	_words.draw_texture_rect(print_, Rect2(lead + Vector2(22.0 * k - w * 0.5 - 52.0 * k, -33.0 * k), mark_size), false)
	if locked_id != "" and _out < 0.0:
		for leaf in _hand:
			if leaf.visible and leaf.landed and leaf.how == "" and leaf.info.perk.id == locked_id:
				_words.draw_set_transform(leaf.position, leaf.rotation, leaf.scale)
				_words.draw_texture_rect(Emblems.stamp("chain", Woodcut.pixel_scale(_words) * 0.44 * leaf.unit), Rect2(Vector2(80.0, -192.0), Vector2(48.0, 48.0)), false)
				_words.draw_set_transform(Vector2.ZERO)
	if _t > 0.2 or _live > 0.5:
		if reroll.visible:
			_draw_action(reroll, _terms.get("reroll_label", "Reroll"), _remaining, false, k)
		if banish.visible:
			_draw_action(banish, "Banish", burns, false, k)
		if lock_btn.visible:
			_draw_action(lock_btn, "Lock", 1 if locked_id != "" else 0, false, k)
		if _terms.get("free", false):
			_draw_action(skip, _terms.get("leave_label", "Leave"), 0, false, k)
		elif skip.visible:
			_draw_action(skip, "Skip" if _skips > 0 or not offers.is_empty() else "Continue", _skips, _skips > 0, k)
	if _t > 0.25:
		_draw_grip()
		if _terms.has("reroll_cost") or _terms.has("balance"):
			var footer: String = _terms.get("balance", _terms.get("reroll_cost", ""))
			_letter(_words, footer, Vector2(view.x * 0.5, view.y - 65.0 * k), 17.0 * k, Woodcut.BONE, false)
	var y := view.y - (127.0 if _terms.has("reroll_cost") or _terms.has("balance") else 112.0) * k
	if offers.is_empty():
		_letter(_words, "No Perk remains.", Vector2(view.x * 0.5, y), 19.0 * k, Woodcut.BONE, false)
	if _fork_at >= 0:
		_print_fork()
		_letter(_words, "Choose one flight for this Run    ·    Back to reconsider", Vector2(view.x * 0.5, y), 19 * k, Woodcut.BONE, false)
		return
	if _focused < 0 or _focused >= _notes.size() or _t < 0.2:
		return
	var rows: Array = _notes[_focused]
	y -= (rows.size() - 2) * 12.0 * k
	for i in rows.size():
		var row: Array = rows[i]
		# Flavour stands a little apart from what the Perk does.
		if row.size() > 2 and row[2] and i > 0 and not (rows[i - 1].size() > 2 and rows[i - 1][2]):
			y += 6.0 * k
		_letter(_words, row[0], Vector2(view.x * 0.5, y), 18.0 * k, _note_ink(row), false)
		y += 25.0 * k


## Red for a warning, the key-hint ink for flavour, bone for the rest.
static func _note_ink(note: Array) -> String:
	if note[1]:
		return NOTE_RED
	return "#a8977a" if note.size() > 2 and note[2] else Woodcut.BONE


## Breaks a note into as few rows as it needs, as even as they come.
func _broken(text: String, size_: float, width: float) -> PackedStringArray:
	var font := UiKit.body_font()
	var words := text.split(" ")
	var widths := PackedFloat32Array()
	for word in words:
		widths.append(Emblems.text_width(font, word, size_, 0.1))
	var gap := Emblems.text_width(font, " ", size_, 0.1) + 0.2
	var best := _filled(words, widths, gap, width)
	var w := width
	while best.size() > 1 and w > 200.0:
		w -= 20.0
		var next := _filled(words, widths, gap, w)
		if next.size() > best.size():
			break
		best = next
	return best


func _filled(words: PackedStringArray, widths: PackedFloat32Array, gap: float, width: float) -> PackedStringArray:
	var out := PackedStringArray()
	var row := words[0]
	var x := widths[0]
	for i in range(1, words.size()):
		if x + gap + widths[i] > width:
			out.append(row)
			row = words[i]
			x = widths[i]
		else:
			row += " " + words[i]
			x += gap + widths[i]
	out.append(row)
	return out


func _draw_fx() -> void:
	if _picked and _picked.how == "blight":
		_draw_blight()
		return
	var px := Woodcut.pixel_scale(_fx)
	if _picked and _picked.how == "eaten" and _out >= 0.0 and not UiKit.reduce_motion():
		_draw_mob(px)
	var lead := _lead_at() - _root.position
	for r: Dictionary in _runners:
		var k := clampf((_posed(_out + 0.04) - r.at) / r.time, 0.0, 1.0)
		if _out < r.at or k >= 1.0:
			continue
		var goal: Vector2 = lead
		if r.has("bone"):
			goal = Vector2(BONES_AT.x, get_viewport_rect().size.y - BONES_AT.y)
		var a: Vector2 = r.a
		var mid := (a + goal) * 0.5 + (goal - a).orthogonal().normalized() * float(r.bow)
		var e := k * k * (3.0 - 2.0 * k)
		var p := a.lerp(mid, e).lerp(mid.lerp(goal, e), e)
		var d := (mid.lerp(goal, e) - a.lerp(mid, e)).angle()
		if r.has("bone"):
			_blit(_fx, "bone", p, 0.42, k * 9.0, px)
			continue
		var s := lerpf(0.8, 0.26, e)
		_blit(_fx, "rat_top", p, s, d + PI * 0.5 + sin(_out * 60.0 + r.bow) * 0.18, px)
		if r.scrap:
			var tip := p + Vector2.from_angle(d) * 46.0 * s
			var n := Vector2.from_angle(d + 0.4) * 22.0 * s
			var o := n.orthogonal()
			var tri := PackedVector2Array([tip - n - o * 0.6, tip + n * 0.9 - o, tip + n * 0.6 + o * 1.1, tip - n * 0.8 + o * 0.7])
			_fx.draw_colored_polygon(tri, Woodcut.RED_COLOR if r.red else Woodcut.INK_COLOR)
			tri.append(tri[0])
			_fx.draw_polyline(tri, Woodcut.BONE_COLOR, 1.6, true)
	for r: Dictionary in _rings:
		var k := clampf(_posed(_out - r.at) / 0.18, 0.0, 1.0)
		if k < 1.0:
			_blit(_fx, "ring", lead, 0.5 + 1.1 * k, k, px)
	var view_height := get_viewport_rect().size.y
	for c: Dictionary in _chips:
		var q: Vector2 = c.p
		if _out < 0.0 and (q.y < view_height * 0.1 or q.y > view_height * 0.76):
			continue
		var n := Vector2.from_angle(c.r) * float(c.s)
		var o := n.orthogonal() * 0.6
		_fx.draw_colored_polygon(PackedVector2Array([q - n, q + o, q + n * 0.8, q - o]), c.c)


## The rats that climb the chosen leaf and eat it.
func _draw_mob(px: float) -> void:
	if not _runners.is_empty():
		return
	var x := _posed(_out + 0.02)
	var u: float = _picked.unit
	for i in 12:
		var start := 0.02 + 0.014 * i
		if x < start:
			continue
		var k := clampf((x - start) / 0.17, 0.0, 1.0)
		var side := -1.0 if i % 2 else 1.0
		var p := _climber(i, k) + Vector2(sin(x * 50.0 + i) * 5.0, 0.0) * u
		var motif: String = ["rat_head", "rat_hold", "rat_head", "rat_run"][i % 4]
		var rot := (-0.5 if motif == "rat_hold" else -0.35) * (1.0 if side < 0.0 else -1.0)
		_blit(_fx, motif, p, 0.92 * u, rot + sin(x * 40.0 + i * 2.0) * 0.12, px, side > 0.0)


## Where the i-th rat of the mob has climbed to on the chosen leaf.
func _climber(i: int, k: float) -> Vector2:
	var side := -1.0 if i % 2 else 1.0
	var row := float(i / 2)
	var from := Vector2(side * (150.0 + 12.0 * row), 240.0)
	var to := Vector2(side * (112.0 - 34.0 * float(i / 2 % 2)), 176.0 - row * 64.0)
	return _picked.home + from.lerp(to, k) * float(_picked.unit)


func _blit(ci: CanvasItem, motif: String, at: Vector2, s: float, rot: float, px: float, flip := false) -> void:
	ci.draw_set_transform(at, rot, Vector2(-s if flip else s, s))
	ci.draw_texture_rect(Emblems.stamp(motif, px * maxf(0.4, s)), Rect2(-65, -65, 130, 130), false)
	ci.draw_set_transform(Vector2.ZERO)


## The mark cut before each action's word (picker/src/actions.py): `ACTION_MARK` page
## units for its 130-unit box, printed at `ACTION_PX` of that per unit.
const ACTION_MARK := 52.0
const ACTION_PX := 0.56
const ACTION_MOTIFS := ["act_reroll", "act_skip", "act_banish", "act_banish_b", "chain"]


## An action: its cut mark and a cut word on the heap, its count as cut marks.
func _draw_action(b: Button, word: String, count: int, paid: bool, k: float) -> void:
	var armed := (b == banish and arming) or (b == lock_btn and locking)
	var on := b.has_focus() or armed
	var tint := Color(1, 1, 1, 0.3 if b.disabled else (1.0 if on else 0.78))
	var box := b.get_global_rect()
	var size_ := 23.0 * k
	var w := Emblems.text_width(Emblems.title_font(), word, size_, 0.8)
	var shown := mini(count, 6)
	var key := ""
	if not UiKit.is_gamepad():
		if b == reroll and count > 0:
			key = "R"
		elif b == banish and count > 0:
			key = "B"
		elif b == lock_btn:
			key = "L"
	var mark_w := ACTION_MARK * 100.0 / 130.0 * k
	var total := mark_w + 8.0 * k + w + (14.0 + shown * 9.0 if shown > 0 else 0.0) * k + (46.0 * k if paid else 0.0) + (24.0 * k if key != "" else 0.0)
	var x := box.get_center().x - total * 0.5
	var y := box.get_center().y + 8.0 * k
	if key != "":
		_letter(_words, key, Vector2(x, y), 15.0 * k, "#a8977a", false, tint, true)
		x += 24.0 * k
	_draw_action_mark(b, on, Vector2(x + mark_w * 0.5, y - 8.0 * k), k)
	x += mark_w + 8.0 * k
	_letter(_words, word, Vector2(x, y), size_, NOTE_RED if armed else Woodcut.BONE, true, tint, true)
	if on:
		_words.draw_colored_polygon(PackedVector2Array([Vector2(x - 4 * k, y + 9 * k), Vector2(x + w * 0.4, y + 6.5 * k), Vector2(x + w + 6 * k, y + 8.5 * k), Vector2(x + w * 0.6, y + 11 * k)]), Color(Emblems.RED_LIT))
	x += w + 14.0 * k
	if paid:
		for i in 2:
			_words.draw_texture_rect(Emblems.stamp("bone", Woodcut.pixel_scale(_words) * 0.4 * k), Rect2(Vector2(x + (i * 13.0 - 8.0) * k, y - 27.0 * k), Vector2(38, 38) * k), false, tint)
		x += 46.0 * k
	for i in shown:
		var p := Vector2(x + i * 9.0 * k, y + 1.0 * k)
		_words.draw_colored_polygon(PackedVector2Array([p, p + Vector2(1.6, -17) * k, p + Vector2(5.4, -18.4) * k, p + Vector2(4.2, -1.2) * k]), Color(Woodcut.BONE_COLOR, tint.a))


## Reroll's rat that runs round after its tail, Skip's that leaps a fallen leaf, Banish's
## burning leaf: dimmed until the action has focus. With focus the rat runs round a step
## at a time and the flame flickers (and while Banish is armed); not when motion is calm.
func _draw_action_mark(b: Button, on: bool, centre: Vector2, k: float) -> void:
	var calm := UiKit.reduce_motion()
	var motif := "act_skip"
	var turn := 0.0
	if b == reroll:
		motif = "act_reroll"
		if on and not calm:
			turn = floorf(_t * 4.0) * 0.26
	elif b == banish:
		motif = "act_banish_b" if on and not calm and floori(_t * 8.0) % 2 == 1 else "act_banish"
	elif b == lock_btn:
		motif = "chain"
	var dim := 2 if b.disabled else (0 if on else 1)
	var side := ACTION_MARK * k
	_words.draw_set_transform(centre, turn)
	_words.draw_texture_rect(Emblems.stamp(motif, Woodcut.pixel_scale(_words) * ACTION_PX * k, dim), Rect2(-Vector2.ONE * side * 0.5, Vector2.ONE * side), false, Color(1, 1, 1, 0.5 if b.disabled else 1.0))
	_words.draw_set_transform(Vector2.ZERO)


# ------------------------------------------------------------------ input
func _move_pad_focus(key: JoyButton) -> void:
	var focused := get_viewport().gui_get_focus_owner()
	var lower: Array[Button] = []
	if not reroll.disabled:
		lower.append(reroll)
	if banish.visible and not banish.disabled:
		lower.append(banish)
	if lock_btn.visible and not lock_btn.disabled:
		lower.append(lock_btn)
	if not skip.disabled:
		lower.append(skip)
	if key == JOY_BUTTON_DPAD_DOWN:
		if not lower.is_empty():
			lower[0].grab_focus()
	elif key == JOY_BUTTON_DPAD_UP:
		if not buttons.is_empty():
			buttons[0].grab_focus()
	else:
		var row: Array[Button] = buttons if focused in buttons else lower
		if row.is_empty():
			return
		var step := 1 if key == JOY_BUTTON_DPAD_RIGHT else -1
		row[posmod(row.find(focused) + step, row.size())].grab_focus()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_pressed() and not event.is_echo() and (closing or _dealing()):
		if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
				or event is InputEventKey and event.keycode in [KEY_SPACE, KEY_ESCAPE]
				or event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B]):
			_haste = HASTE
			get_viewport().set_input_as_handled()
			return
	if closing:
		get_viewport().set_input_as_handled()
		return
	if _fork_at >= 0:
		_flight_input(event)
		return
	# Hovering follows a moved mouse only: a hand dealt under a resting pointer keeps
	# the focus where keys and pad expect it.
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO:
		var at: Vector2 = get_global_transform() * make_input_local(event).position
		for b: Button in buttons + [reroll, banish, lock_btn, skip] as Array[Button]:
			if not b.disabled and not b.has_focus() and b.get_global_rect().has_point(at):
				b.grab_focus()
		return
	if event.is_action_pressed("pause"):
		arming = false
		locking = false
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
			_move_pad_focus(event.button_index)
			get_viewport().set_input_as_handled()
			return
		if event.button_index == JOY_BUTTON_A:
			var focused := get_viewport().gui_get_focus_owner() as Button
			if not focused and not buttons.is_empty():
				focused = buttons[0]
			if focused and is_ancestor_of(focused) and not focused.disabled:
				focused.pressed.emit()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		var index: int = event.keycode - KEY_1
		if index >= 0 and index < offers.size():
			select(offers[index].id)
		elif event.keycode == KEY_R and not reroll.disabled:
			_ask_reroll()
		elif event.keycode == KEY_B and banish.visible and not banish.disabled:
			_ask_banish()
		elif event.keycode == KEY_L and lock_btn.visible and not lock_btn.disabled:
			_ask_lock()
		elif event.keycode == KEY_ESCAPE:
			arming = false
			locking = false
		else:
			return
		get_viewport().set_input_as_handled()
