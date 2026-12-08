extends Node3D
## The Hanged King's tree (GLOSSARY: Hanged King, Forsworn): every Countryside run
## it stands where the four streets of its lea meet (field_chunk.gd hanged_of,
## reserved by round.gd), dead, with the crows on it. Without the King's signet it
## is only a tree. With it (church/signet.gd), the Lead Rat walking under it calls
## the Forsworn, who seals the lea round it (church/forsworn_sealed.gd), the tree
## in the middle; the signet is spent. Its trunk is solid (a quarter of it in each
## street's cut). While the signet is carried an arrow at the page's edge points
## to it when it is out of sight.

const Crows := preload("res://scripts/modes/endless/street_crows.gd")
const Meshes := preload("res://scripts/modes/endless/bosses/forsworn_meshes.gd")
const Knife := preload("res://scripts/modes/endless/bosses/knife.gd")
const CutFigures := preload("res://scripts/modes/endless/cut_figures.gd")
## The bone line round its black, as the street's engines have theirs.
const RIM := 0.09
## The Lead Rat within this of the trunk calls him.
const CALL_R := 3.0
## The great bough he is hoisted from (forsworn_sealed.gd Ward II): its way out
## from the trunk, how far out the ropes go over it and how high.
const BOUGH := Vector3(1.0, 0.0, 0.0)
const BOUGH_OUT := 4.8
const BOUGH_Y := 14.5
const TALL := 16.0
const TRUNK_R := 0.85

var game: Node
var top := Vector2i.MAX
var middle := Vector3.ZERO
var crows: Node3D = null
## Times he was called from it this run.
var calls := 0
var _parts: Array[MeshInstance3D] = []
## Cut once a session: one tree stands in a run.
static var _mesh: ArrayMesh = null


func setup(scene: Node, top_left: Vector2i) -> void:
	game = scene
	top = top_left
	name = "HangedTree"
	middle = Vector3(top.x * 28 + 14, 0.0, top.y * 28 + 14)
	position = middle
	if DisplayServer.get_name() != "headless":
		_cut()
	_gather_crows()


## Where the ropes go over the great bough, in the world.
func bough_at() -> Vector3:
	return middle + BOUGH * BOUGH_OUT + Vector3.UP * BOUGH_Y


## Under the bough, on the ground: where he hangs.
func hang_at() -> Vector3:
	return middle + BOUGH * BOUGH_OUT


## Cut with the Exterminators' knife (bosses/forsworn_meshes.gd tree) and inked as
## the street's engines are: black in a bone line, the rope linen in an ink one.
func _cut() -> void:
	if _mesh == null:
		var k := Knife.new()
		Meshes.tree(k)
		k.prepare()
		var figures := CutFigures.new()
		_mesh = k.commit([figures.ink(Color.WHITE, CutFigures.BONE, RIM), figures.ink(Color.WHITE, CutFigures.INK, RIM * 0.5), figures.flat(Color.WHITE)])
		figures.free()
	var m := MeshInstance3D.new()
	m.mesh = _mesh
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(m)
	_parts.append(m)


## The crows on it: perches along its boughs, and on the ground round the roots.
func _gather_crows() -> void:
	if game.get("_k") == null:
		return
	crows = Crows.new()
	if game.prey and game.prey.figures:
		crows.birds = game.prey.figures.crows
	crows.reduce_motion = UiKit.reduce_motion()
	add_child(crows)
	crows.top_level = true
	crows.base_count = 7
	crows.setup(game._k, Rect2(Vector2(middle.x, middle.z) - Vector2.ONE * 30.0, Vector2.ONE * 60.0), hash([int(game.world_seed), "hanged_crows"]))
	# Along the top of the great bough (its curve as the knife cuts it), on the ends of
	# the lesser limbs and on its split head.
	var bough := Knife.curve(Meshes.GREAT_BOUGH, 4)
	for i: int in [4, 6, 9, 11, 14]:
		var r := lerpf(0.68, 0.15, float(i) / float(bough.size() - 1))
		crows.add_perch(null, middle + (bough[i] as Vector3) + Vector3.UP * (r + 0.04), PI * 0.5 + float(i))
	crows.add_perch(null, middle + Vector3(-3.0, 10.45, 1.2), 0.3)
	crows.add_perch(null, middle + Vector3(-1.2, 13.62, -1.8), 2.0)
	crows.add_perch(null, middle + Vector3(2.12, 8.28, 2.98), 1.1)
	crows.add_perch(null, middle + Vector3(1.2, 17.36, 0.1), 0.0)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.8
		crows.add_perch(null, middle + Vector3(cos(a), 0.0, sin(a)) * 3.4 + Vector3(0.0, 0.1, 0.0), a)
	crows.populate()


func _physics_process(_delta: float) -> void:
	if game == null or game.director == null or game.director.has_ended():
		return
	if not game.signet.carried:
		return
	var off: Vector3 = game._rat.global_position - middle
	off.y = 0.0
	if off.length() > CALL_R or game._rat.is_dead:
		return
	var church: Node = game.church
	if not church.active.is_empty() or church.archangel_warning or church.page.visible:
		return
	call_him()


## The signet held under the tree: the Forsworn comes, and the signet is gone.
func call_him() -> void:
	calls += 1
	game.signet.spend()
	print("FORSWORN_CALLED t=%.1f at=(%.1f, %.1f)" % [float(game.director.elapsed), middle.x, middle.z])
	game.church.spawn("forsworn")


## The page's edge points to it while the signet is carried and it is out of sight.
func unseen() -> Array:
	if not game.signet.carried or not Woodcut.STAMPS.has("hanged_tree"):
		return []
	return [[middle + Vector3.UP * 4.0, "hanged_tree", false]]
