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
## It is drawn as the figures are (encounter.gd stand): leaned back to the page and
## larger than it is cut, so it stands over him as his gallows and he hangs from it
## clear of the street. Its trunk's foot keeps its place.
const LEAN := 0.42
const DRAWN := 1.35
## And taller than that, so the great bough stands clear over his ring of hooks as he
## hangs and the rope shows between them.
const DRAWN_TALL := 1.65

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


## Where the ropes go over the great bough, in the world, as it is drawn: on its top,
## `out` across from the trunk (over where he hangs, hang_at, unless he is drawn
## further out than that).
func bough_at(out := BOUGH_OUT) -> Vector3:
	return middle + bough_over(out)


## The tree as drawn, from its own frame (forsworn_meshes.gd tree) about its foot.
static func drawn() -> Transform3D:
	return Transform3D(Basis(Vector3.RIGHT, -LEAN) * Basis.from_scale(Vector3(DRAWN, DRAWN_TALL, DRAWN)), Vector3.ZERO)


## The top of the great bough `out` across from the trunk, as drawn.
static func bough_over(out := BOUGH_OUT) -> Vector3:
	var x := out / DRAWN
	var bough := Knife.curve(Meshes.GREAT_BOUGH, 4)
	var widths := Knife.taper(0.68, 0.15, bough.size(), 0.05)
	var top := Vector3(x, BOUGH_Y, 0.0)
	for i in bough.size() - 1:
		var a: Vector3 = bough[i]
		var b: Vector3 = bough[i + 1]
		if a.x <= x and b.x >= x:
			var t := (x - a.x) / maxf(0.001, b.x - a.x)
			top = a.lerp(b, t) + Vector3.UP * lerpf(float(widths[i]), float(widths[i + 1]), t)
			break
	return drawn() * top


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
	m.transform = drawn()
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
	var xf := drawn()
	for i: int in [4, 6, 9, 11, 14]:
		var r := lerpf(0.68, 0.15, float(i) / float(bough.size() - 1))
		crows.add_perch(null, middle + xf * ((bough[i] as Vector3) + Vector3.UP * (r + 0.04)), PI * 0.5 + float(i))
	crows.add_perch(null, middle + xf * Vector3(-3.0, 10.45, 1.2), 0.3)
	crows.add_perch(null, middle + xf * Vector3(-1.2, 13.62, -1.8), 2.0)
	crows.add_perch(null, middle + xf * Vector3(2.12, 8.28, 2.98), 1.1)
	crows.add_perch(null, middle + xf * Vector3(1.2, 17.36, 0.1), 0.0)
	for k in 4:
		var a := TAU * float(k) / 4.0 + 0.8
		crows.add_perch(null, middle + Vector3(cos(a), 0.0, sin(a)) * 3.4 + Vector3(0.0, 0.1, 0.0), a)
	crows.populate()


func _physics_process(_delta: float) -> void:
	if game == null or game.director == null or game.director.has_ended():
		return
	if not game.signet.carried:
		game.arrivals.waiting.erase("forsworn")
		return
	var off: Vector3 = game._rat.global_position - middle
	off.y = 0.0
	if off.length() > CALL_R or game._rat.is_dead:
		game.arrivals.waiting.erase("forsworn")
		return
	if not game.arrivals.ready("forsworn") or game.church.page.visible:
		return
	call_him()
	if game.church.active.has("forsworn"):
		game.arrivals.arrived("forsworn")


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
