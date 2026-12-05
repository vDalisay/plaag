extends "res://scripts/ui/hud_film.gd"
## Dev: the HUD early and late in a real Run, and the Perk picker's actions, filmed
## for the hud/menu work notes (docs/work/modes/endless/hud).
##   --vfx-film=<s> --vfx-script=res://scripts/ui/hud_menu_film.gd --vfx-scenes=early,late,picker
## Shots at the window's full size into PLAAG_TEST_ROOT/vfx.

var hud: Node
## The probe's bot picks a leaf at once; it sleeps while the picker is filmed.
var _probe_off := false


func _process(delta: float) -> void:
	super(delta)
	if _probe_off:
		for node in get_tree().current_scene.get_children():
			if node.get_script() != null and str(node.get_script().resource_path).ends_with("endless/probe.gd"):
				node.set_process(false)


func _setup() -> void:
	game = get_tree().current_scene
	marks = get_tree().root.find_children("Marks", "HudMarks", true, false)[0]
	hud = marks.get_parent().get_parent()
	# No hand opens until the picker scene asks for one.
	game.set("next_hand", INF)


## The run's figures as they would stand: the Death Toll and a Chain `length` long.
func _figures(toll: int, length: int) -> void:
	game.director.dead_count = toll
	var chain: Node = game.chain
	chain.length = length
	var tier := 0
	while tier < chain.TIERS.size() and length >= int(chain.TIERS[tier]):
		tier += 1
	chain.tier = tier
	chain.left = chain.hold()


## Vigilance tolls `step`: the bell rings and the year counts up beside it, as in play.
func _toll(step: int) -> void:
	hud.call("_on_vigilance_step", step, RoundDirector.year_of(step))


func _early() -> void:
	_setup()
	await _wait(3.4)
	_points(4.0, 4.0)
	_blight(0.34)
	_figures(41, 14)
	marks.birth(3)
	_toll(1)
	await _wait(1.3)
	_figures(41, 14)
	await _shot("early", 1.0, 9999)
	await _wait(1.6)
	await _shot("early_rest", 1.0, 9999)


func _late() -> void:
	_setup()
	# The Exterminator below would end the Run before the shots.
	lead.set("god_mode", true)
	await _wait(1.0)
	_hold_still(true)
	await _to_open()
	game.effects.apply({"adults_now": 260})
	game.director.set("_v_from", 9.4)
	await _wait(4.0)
	game.level = 11
	game.banked = 3
	_points(5.0, 8.0)
	_blight(0.71)
	game._spawner.spawn_exterminator()
	await _wait(9.0)
	var boss: Node3D = get_tree().get_first_node_in_group("exterminator") as Node3D
	if boss:
		_go_to(boss.global_position + Vector3(6.0, 0.0, 4.0))
		await _wait(2.5)
	_figures(2417, 96)
	marks.birth(12)
	_toll(10)
	await _wait(1.3)
	_figures(2417, 96)
	await _shot("late", 1.0, 9999)
	await _wait(2.4)
	_figures(2417, 96)
	await _shot("late_rest", 1.0, 9999)
	# A level taken in the late Run: the tail flashes red and is shed.
	_blight(0.99)
	await _wait(0.5)
	game.set("blight", game.call("threshold") * 1.001)
	for i in 4:
		await _wait(0.08)
		await _shot("late_level_%d" % i, 1.0, 9999)
	_hold_still(false)


func _picker() -> void:
	_setup()
	await _wait(1.0)
	var picker: Control = game.picker
	_probe_off = true
	game.banishes = 2
	game.banked = 1
	game.choice_after = 0.0
	game.next_hand = 0.0
	through_pause = true
	for i in 120:
		if picker.visible:
			break
		await _wait(0.1)
	await _wait(1.2)
	await _shot("picker", 1.0, 9999)
	picker.reroll.grab_focus()
	await _wait(0.4)
	await _shot("picker_reroll", 1.0, 9999)
	picker.banish.grab_focus()
	picker.call("_ask_banish")
	await _wait(0.4)
	await _shot("picker_banish", 1.0, 9999)
	picker.call("_ask_banish")
	picker.skip.grab_focus()
	await _wait(0.4)
	await _shot("picker_skip", 1.0, 9999)
