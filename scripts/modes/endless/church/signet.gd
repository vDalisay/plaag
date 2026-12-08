extends Node3D
## The King's signet (GLOSSARY): the Hanged King's ring of office. A named Elite,
## in any Area, now and then drops it where it fell (CHANCE, on the signet's own
## die, so no other die in the run moves); it lies there until the Lead Rat walks
## over it, and is then carried, across Walk on (round.gd snapshot_run), marked on
## the HUD under the Colony's count. Under the Hanged King's tree in the
## Countryside it calls the Forsworn and is spent (church/hanged_tree.gd). Only one
## is carried, and none drops once he is beaten in the run.

const Mark := preload("res://scripts/modes/endless/church/signet_mark.gd")
const Meshes := preload("res://scripts/modes/endless/bosses/forsworn_meshes.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const CutFigures := preload("res://scripts/modes/endless/cut_figures.gd")
## Its bone line; its tilt up to the page from where it lies, so the eye sees through the
## band (stood on its band it shows a black puck from above); and its roll in its own
## plane, which puts the seal up to one side (square on top it is a padlock).
const RIM := 0.06
const TILT := 1.08
const ROLL := 0.6
const LIFT := 0.42
const InkEffects := preload("res://scripts/vfx/vfx.gd")
## The chance a named Elite's death drops it.
const CHANCE := 0.035
## The Lead Rat takes it within this, as a Find (finds.gd TAKE 1.15) or a little more.
const TAKE := 1.4
const BOB := 0.12

var game: Node
var carried := false
## The Forsworn beaten in this run: no more signets.
var beaten := false
## Elites' deaths rolled for it, and the signets that dropped (for the checks).
var rolls := 0
var drops := 0
var lying: Array[Node3D] = []
var dice := RandomNumberGenerator.new()
var chance := CHANCE
var mark := Mark.new()
var _t := 0.0
## Cut once a session (bosses/forsworn_meshes.gd signet).
static var _mesh: ArrayMesh = null


func setup(scene: Node) -> void:
	game = scene
	name = "KingsSignet"
	dice.seed = hash([int(scene.world_seed), "signet"])
	mark.signet = self
	for arg: String in OS.get_cmdline_user_args():
		# Dev: --signet starts the run carrying it; --signet-chance=<0..1> sets the drop chance.
		if arg == "--signet" or arg == "--forsworn-start":
			carried = true
		elif arg.begins_with("--signet-chance="):
			chance = clampf(float(arg.trim_prefix("--signet-chance=")), 0.0, 1.0)


## A named Elite has died at `at`: one roll of the signet's die, whatever comes of it.
func on_elite_death(at: Vector3) -> void:
	rolls += 1
	var roll := dice.randf()
	if carried or beaten or not lying.is_empty():
		return
	if roll < chance:
		drop(at)


## The signet lies at `at` until the Lead Rat takes it.
func drop(at: Vector3) -> Node3D:
	drops += 1
	var ring := Node3D.new()
	ring.name = "Signet"
	add_child(ring)
	ring.global_position = Vector3(at.x, 0.0, at.z)
	if DisplayServer.get_name() != "headless":
		_cut(ring)
	lying.append(ring)
	print("SIGNET_DROP at=(%.1f, %.1f) roll=%d" % [at.x, at.z, rolls])
	return ring


## The ring as the knife cut it, inked as the street's engines are, tilted up to the
## page, rolled, and held a little off the stones so it bobs.
func _cut(ring: Node3D) -> void:
	if _mesh == null:
		var k := Knife.new()
		Meshes.signet(k)
		k.prepare()
		var figures := CutFigures.new()
		_mesh = k.commit([figures.ink(Color.WHITE, CutFigures.BONE, RIM), figures.ink(Color.WHITE, CutFigures.INK, RIM * 0.5), figures.flat(Color.WHITE)])
		figures.free()
	var m := MeshInstance3D.new()
	m.mesh = _mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	m.basis = Basis(Vector3.RIGHT, -TILT) * Basis(Vector3.BACK, ROLL)
	m.position = Vector3(0.0, LIFT, 0.0)
	ring.add_child(m)


func _process(delta: float) -> void:
	_t += delta
	if lying.is_empty() or game == null or game.director == null or game.director.has_ended():
		return
	var lead: Node3D = game._rat
	for i in range(lying.size() - 1, -1, -1):
		var ring := lying[i]
		if not is_instance_valid(ring):
			lying.remove_at(i)
			continue
		if ring.get_child_count() > 0 and not UiKit.reduce_motion():
			(ring.get_child(0) as Node3D).position.y = LIFT + BOB * sin(_t * 3.0)
		var off := lead.global_position - ring.global_position
		off.y = 0.0
		if off.length() < TAKE and not lead.is_dead and not carried and not game.picker.visible:
			take(ring)


## The Lead Rat takes it up: it is carried.
func take(ring: Node3D) -> void:
	lying.erase(ring)
	ring.queue_free()
	carried = true
	mark.taken()
	InkEffects.play(get_tree(), &"stomp", ring.global_position)
	if not UiKit.reduce_motion():
		GameFeel.shake_camera(get_tree(), 0.2)
	print("SIGNET_TAKEN t=%.1f" % float(game.director.elapsed))


## Under the tree it calls him, and is gone.
func spend() -> void:
	carried = false
