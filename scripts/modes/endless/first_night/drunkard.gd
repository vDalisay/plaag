extends Node3D
## The Drunkard (GLOSSARY: Drunkard; docs/adr/0013): the First Night's first person,
## asleep in the road by his cart with his jug. He never wakes. Four swipes of the
## Lead Rat's kill him, and he lies as the Crowd's dead lie (crowd.gd drop_corpse),
## a big meal: each mouthful births a litter (first_night.gd).
##
## Asleep he is one of the Crowd's own drawings in its fallen pose (crowd_figures.gd
## lay), left in the person's inks, and breathing: the body lifts with each breath
## and settles, two drawings, as the woodcut moves. A swipe twitches him. His cart
## is the Countryside's haywain (field_kit.gd hay_cart), empty; his jug lies by his
## hand, cut as the field gear is.

const FieldKit := preload("res://scripts/town/field_kit.gd")
const HK := preload("res://scripts/town/harbour_kit.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")
## Whose clothes he sleeps in (crowd_figures.gd ROLES).
const ROLE := "sweeper"
const SWIPES := 4
## Seconds a breath takes, in and out.
const BREATH := 2.2
## Seconds a twitch is held.
const TWITCH := 0.17
## Which way he lies, and where his cart and jug stand from him (his frame).
const YAW := 1.9
const CART := Vector3(-0.6, 0.0, -2.1)
const JUG := Vector3(1.05, 0.0, 0.55)
const SEED := 0.37

var game: Node
var dead := false
var corpse: Node3D
var infection: InfectionComponent
var _meals := 4
var _bites := 0
var _slot := -1
var _clock := 0.0
var _twitch := 0.0
var _drawn := -1


func setup(round: Node, at: Vector3, meals: int) -> void:
	game = round
	_meals = meals
	name = "Drunkard"
	position = Vector3(at.x, 0.0, at.z)
	infection = InfectionComponent.new()
	infection.name = "Infection"
	infection.gain_multiplier = 0.0   # his meter goes by swipes, not by the Bite's weight
	add_child(infection)
	infection.bitten.connect(_on_bitten)
	infection.died.connect(_on_died)
	add_to_group("townsfolk")
	if DisplayServer.get_name() != "headless":
		_cart()
		_jug()
	_draw_him()


## How many mouthfuls are left of him (all of them while he lives).
func meals_left() -> int:
	if dead:
		return int(corpse.meals_left) if is_instance_valid(corpse) else 0
	return _meals


func _on_bitten(_chunk: float) -> void:
	if dead:
		return
	_bites += 1
	_twitch = TWITCH
	infection.apply_direct(100.0 / SWIPES)


func _on_died() -> void:
	if dead:
		return
	dead = true
	remove_from_group("townsfolk")
	_hide_sleeper()
	corpse = game.crowd.drop_corpse(global_position, ROLE, YAW, 1.0, SEED)
	corpse.max_meals = _meals
	corpse.meals_left = _meals
	Vfx.play(get_tree(), &"gore", global_position, Vector3.RIGHT, 1.1)
	GameFeel.shake_camera(get_tree(), 0.22)
	print("FIRST_NIGHT drunkard dead bites=%d" % _bites)


func _process(delta: float) -> void:
	if dead:
		return
	_clock += delta
	_twitch = maxf(0.0, _twitch - delta)
	_draw_him()


## His drawing now: asleep or breathing in, or twitched. Changed only when it differs.
func _draw_him() -> void:
	var drawing := 2 if _twitch > 0.0 else int(fposmod(_clock / BREATH, 1.0) > 0.55)
	if drawing == _drawn:
		return
	_drawn = drawing
	var figures: Node = game.crowd.figures
	if figures == null:
		return
	var basis := Basis(Vector3.UP, YAW)
	var at := global_position
	match drawing:
		1:
			basis = basis.scaled(Vector3(1.0, 1.07, 1.02))
		2:
			basis = Basis(Vector3.UP, YAW + 0.09)
			at += Vector3(0.07, 0.0, -0.05)
	var xf := Transform3D(basis, at)
	if _slot < 0:
		_slot = int(figures._next[ROLE])
		figures.lay(ROLE, xf, SEED)
	else:
		(figures._bodies[ROLE] as MultiMesh).set_instance_transform(_slot, xf)


func _hide_sleeper() -> void:
	var figures: Node = game.crowd.figures
	if figures == null or _slot < 0:
		return
	(figures._bodies[ROLE] as MultiMesh).set_instance_transform(_slot, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), global_position - Vector3.UP * 4.0))


## The haywain he sleeps against, empty, its shafts down.
func _cart() -> void:
	var cut := HK.Cut.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("drunkard_cart")
	FieldKit.hay_cart(cut, Vector2.ZERO, 0.0, 1.0, rng, false)
	var m := MeshInstance3D.new()
	m.name = "Cart"
	m.mesh = cut.commit()
	m.material_override = FieldKit.material()
	m.position = Basis(Vector3.UP, YAW) * CART
	m.rotation.y = 0.35
	add_child(m)


## His jug, on its side by his hand: a black belly with the glaze's light lifted out
## along its top in two broken slivers, its mouth a bone lip, one sliver of the
## spill dark on the road.
func _jug() -> void:
	var cut := HK.Cut.new()
	var light := FieldKit.lit(1.0)
	var belly := PackedVector2Array()
	for k in 12:
		var a := TAU * k / 12.0
		var r := Vector2(0.21 * (1.0 + 0.06 * sin(a * 3.0)), 0.13 * (1.0 + 0.05 * cos(a * 2.0)))
		belly.append(Vector2(cos(a) * r.x, sin(a) * r.y))
	cut.prism(belly, 0.0, 0.2, 0.04, HK.BLACK, HK.BLACK)
	var neck := PackedVector2Array([Vector2(0.18, -0.05), Vector2(0.33, -0.045), Vector2(0.335, 0.05), Vector2(0.19, 0.055)])
	cut.prism(neck, 0.05, 0.15, 0.01, HK.BLACK, HK.BLACK)
	var lip := PackedVector2Array([Vector2(0.31, -0.07), Vector2(0.37, -0.065), Vector2(0.375, 0.07), Vector2(0.315, 0.075)])
	cut.prism(lip, 0.04, 0.17, 0.01, HK.BONE, HK.BLACK)
	FieldKit.sliver(cut, Vector2(-0.13, 0.05), Vector2(0.06, 0.07), 0.035, 0.205, HK.BONE, light, 0.4)
	FieldKit.sliver(cut, Vector2(0.09, 0.06), Vector2(0.15, 0.055), 0.025, 0.205, HK.BONE, light, 0.5)
	FieldKit.sliver(cut, Vector2(0.4, 0.0), Vector2(0.95, 0.14), 0.09, 0.012, HK.BLACK, light, 0.6)
	var m := MeshInstance3D.new()
	m.name = "Jug"
	m.mesh = cut.commit()
	m.material_override = FieldKit.material()
	m.position = Basis(Vector3.UP, YAW) * JUG
	m.rotation.y = YAW + 0.7
	add_child(m)
