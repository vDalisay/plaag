extends Node3D
## The King's signet (GLOSSARY): the Hanged King's ring of office. A named Elite,
## in any Area, now and then drops it where it fell (CHANCE, on the signet's own
## die, so no other die in the run moves); it lies there until the Lead Rat walks
## over it, and is then carried, across Walk on (round.gd snapshot_run), marked on
## the HUD under the Colony's count. Under the Hanged King's tree in the
## Countryside it calls the Forsworn and is spent (church/hanged_tree.gd). Only one
## is carried, and none drops once he is beaten in the run.

const Mark := preload("res://scripts/modes/endless/church/signet_mark.gd")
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
		_stand_in(ring)
	lying.append(ring)
	print("SIGNET_DROP at=(%.1f, %.1f) roll=%d" % [at.x, at.z, rolls])
	return ring


## Stand-in until it is cut (FORSWORN.md, to be drawn): a black ring, a red bezel.
func _stand_in(ring: Node3D) -> void:
	var black := StandardMaterial3D.new()
	black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	black.albedo_color = Color("16120f")
	var red := StandardMaterial3D.new()
	red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	red.albedo_color = Color("a3201b")
	var band := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.2
	torus.outer_radius = 0.34
	band.mesh = torus
	band.material_override = black
	band.rotation = Vector3(-0.9, 0.0, 0.0)
	band.position = Vector3(0.0, 0.42, 0.0)
	ring.add_child(band)
	var bezel := MeshInstance3D.new()
	var gem := SphereMesh.new()
	gem.radius = 0.11
	gem.height = 0.2
	bezel.mesh = gem
	bezel.material_override = red
	bezel.position = Vector3(0.0, 0.72, -0.15)
	ring.add_child(bezel)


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
			(ring.get_child(0) as Node3D).position.y = 0.42 + BOB * sin(_t * 3.0)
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
