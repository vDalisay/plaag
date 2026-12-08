extends Node3D
## Lesser gnaws (docs/plan/feel-and-telling.md, Decision 11). The swarm piling onto
## a stunned boss is the big one and is not drawn here: it is the Surge itself, the
## Colony's own Adults rung round the boss (native/src/surge.cpp) while ward.gd
## holds it down, biting until the shrug throws them off. The lesser meals get a
## pile of the same rats, drawn with the swarm's own cut: on a Journeyman or an
## Elite a shorter pile (two rings, a short hold, a smaller shake and a little
## blood); on a cat or a townsperson a handful of rats and a quick tug. The rats
## spring in, set their jaws and tug braced back (colony_cut.gd TUG), and run back
## into the swarm. Many small ones at once are pooled: a few piles, one jolt in a
## while. Nothing here touches a meal: what it gives, the gorge and the shrug are
## the sim's, the Lead Rat's and the boss's.

const ColonyCut := preload("res://scripts/modes/endless/colony_cut.gd")
const Vfx := preload("res://scripts/vfx/vfx.gd")

enum { BOSS, LESSER, LEAST }
## Each step: the rats drawn on the body; seconds running in, holding and going;
## the shake as they land; how much blood, and of what (vfx_recipes.gd); the most
## piles of it at once.
const STEPS := {
	LESSER: {"rats": 16, "in": 0.16, "hold": 0.9, "out": 0.22, "shake": 0.16, "blood": 0.9, "spill": &"gore", "most": 3},
	LEAST: {"rats": 6, "in": 0.10, "hold": 0.5, "out": 0.16, "shake": 0.05, "blood": 0.6, "spill": &"bite", "most": 4},
}
## The big one, for the checks and the handover to measure against: the Surge
## rings eight Adults round the boss at 0.85 m and more behind them, held four
## seconds (ward.gd), and the shrug shakes the view 0.4 when it ends (shrug.gd).
const BOSS_HOLD := 4.0
const BOSS_SHAKE := 0.4
## Rats in the first ring, as the Surge's; the next ring this far out.
const RING := 8
const RING_GAP := 0.36
## Rats drawn at once, halved at the lower effects level.
const CAP := 72
## Seconds between two small jolts anywhere in the street.
const JOLT_GAP := 0.35
## Metres round the body within which the Colony's rats are counted: the pile
## is the rats about it run in.
const REACH := 4.0
const FPS := 12.0

var piles: Array[Dictionary] = []
var started := {LESSER: 0, LEAST: 0}
var dropped := 0
var why_dropped := ""
var jolts := 0
var peak_rats := 0
var peak_piles := {LESSER: 0, LEAST: 0}
var last: Dictionary = {}
var _clock := 0.0
var _jolt_at := -INF
var _mm: MultiMesh
var _eye := Vector3.UP
var _colony: Node
var _dice := RandomNumberGenerator.new()


## The Colony's gnaws, or null outside Endless.
static func of(tree: SceneTree) -> Node:
	var colony: Node = tree.get_first_node_in_group("colony") if tree != null else null
	return colony.call("gnaws") if colony != null and colony.has_method("gnaws") else null


## A pile on the body at `at` (see gnaw()), from anywhere.
static func pile(tree: SceneTree, at: Vector3, step: int, reach: float, delay := 0.0, most := -1, along := Vector3.ZERO, rise := 0.0) -> int:
	var g: Node = of(tree)
	return int(g.call("gnaw", at, step, reach, delay, most, along, rise)) if g != null else 0

func setup(colony: Node) -> void:
	_colony = colony
	top_level = true
	_dice.seed = randi()   # the common dice: random in play, a pinned check's own seed
	var like := colony.get_node_or_null("SwarmAdults") as MultiMeshInstance3D
	if like == null or like.multimesh == null or like.material_override == null or DisplayServer.get_name() == "headless":
		return
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = like.multimesh.mesh
	_mm.instance_count = CAP
	_mm.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.name = "Gnawers"
	node.multimesh = _mm
	# The swarm's own ink, body field and all; a running rat stays on its feet.
	node.material_override = like.material_override.duplicate()
	(node.material_override as ShaderMaterial).set_shader_parameter("ground_throws", false)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-1e5, -10, -1e5), Vector3(2e5, 40, 2e5))
	add_child(node)


## Rats pile onto a body at `at`: `step` LESSER or LEAST, the first ring `reach`
## metres from its middle, after `delay` seconds, `most` rats in place of the
## step's (-1: the step's). A body lying `along` a line is rung along its flanks,
## the rats facing in to it from either side. A body cut leaning up off the street
## (an Elite's) would hide the rats behind it: they are drawn `rise` metres nearer
## the eye, on the same spot of the page, over him. Returns the rats drawn: none
## when the Colony has too few near, or the street already holds as many piles of
## that step as it keeps.
func gnaw(at: Vector3, step: int, reach: float, delay := 0.0, most := -1, along := Vector3.ZERO, rise := 0.0) -> int:
	var s: Dictionary = STEPS[step]
	var want: int = int(s.rats) if most < 0 else most
	var near := 0
	if _colony != null and _colony.has_method("query_crowd"):
		near = int(_colony.call("query_crowd", at, REACH).get("count", 0))
	# The pile is the rats about it gathered in: a few near make a full one.
	var n := want if near * 2 >= want else mini(want, near * 2)
	n = mini(n, (CAP if Settings.effects_level else CAP >> 1) - drawn())
	if near < 2 or n < 3 or count(step) >= int(s.most):
		dropped += 1
		why_dropped = "%d near, %d piles of it, %d drawn" % [near, count(step), drawn()]
		return 0
	var mid := Vector3(at.x, 0.0, at.z)
	along.y = 0.0
	var lying := along.length_squared() > 0.01
	var axis := along.normalized() if lying else Vector3.RIGHT.rotated(Vector3.UP, _dice.randf() * TAU)
	var side := axis.cross(Vector3.UP)
	# A lying body is rung long and narrow, its length the more the longer it is.
	var long := maxf(reach, along.length() * 0.5 + reach * 0.45) if lying else reach
	var rats: Array[Dictionary] = []
	var first := mini(n, RING)
	for i in n:
		var ring := 0 if i < RING else 1
		var k := i if ring == 0 else i - RING
		var of_ring := first if ring == 0 else n - RING
		var a := TAU * (k + 0.5 * ring + 0.25) / of_ring + _dice.randf_range(-0.14, 0.14)
		var grow := RING_GAP * ring + _dice.randf_range(-0.05, 0.05)
		var spot := mid + axis * cos(a) * (long + grow) + side * sin(a) * (reach + grow)
		# In to the body's spine, not its middle: from the flank a rat faces across it.
		var aim := mid + axis * cos(a) * long * 0.55
		var inward := aim - spot
		inward.y = 0.0
		inward = inward.normalized() if inward.length_squared() > 0.0001 else -axis
		rats.append({
			"spot": spot, "in": inward,
			"coat": _dice.randf_range(0.2, 1.0), "size": _dice.randf_range(0.94, 1.1),
			"beat": _dice.randi_range(0, 3), "late": _dice.randf_range(0.0, 0.05) + 0.05 * ring,
			# The outer ring reaches over the inner, heads down at the meal.
			"over": ring == 1})
	var p := {"at": mid, "step": step, "t": -delay, "rats": rats, "landed": false, "rise": rise}
	piles.append(p)
	started[step] = int(started[step]) + 1
	peak_piles[step] = maxi(int(peak_piles[step]), count(step))
	peak_rats = maxi(peak_rats, drawn())
	last = {"step": step, "rats": n, "hold": float(s.hold), "shake": float(s.shake), "at": mid}
	return n

## Piles of `step` in the street now, waiting ones included.
func count(step: int) -> int:
	var out := 0
	for p in piles:
		if int(p.step) == step:
			out += 1
	return out


## Rats in every pile now.
func drawn() -> int:
	var out := 0
	for p in piles:
		out += (p.rats as Array).size()
	return out


func _process(delta: float) -> void:
	_clock += delta
	for i in range(piles.size() - 1, -1, -1):
		var p := piles[i]
		var s: Dictionary = STEPS[p.step]
		p.t = float(p.t) + delta
		if not p.landed and float(p.t) >= float(s.in):
			p.landed = true
			_land(p, s)
		if float(p.t) > float(s.in) + float(s.hold) + float(s.out) + 0.12:
			piles.remove_at(i)
	if _mm == null:
		return
	var cam := get_viewport().get_camera_3d()
	_eye = cam.global_basis.z if cam != null else Vector3.UP
	var slot := 0
	for p in piles:
		if float(p.t) < 0.0:
			continue
		for rat: Dictionary in p.rats:
			if slot >= _mm.instance_count:
				break
			if _draw(slot, p, rat):
				slot += 1
	_mm.visible_instance_count = slot


## As the rats land: the step's shake (none in Reduced motion; a small one at most
## once in JOLT_GAP), and the lesser pile's blood.
func _land(p: Dictionary, s: Dictionary) -> void:
	var at: Vector3 = p.at
	if float(s.blood) > 0.0 and is_inside_tree():
		var way := Vector3.RIGHT.rotated(Vector3.UP, _dice.randf() * TAU)
		Vfx.play(get_tree(), s.spill, at + Vector3.UP * 0.3, way, float(s.blood))
		if int(p.step) == LESSER:
			Vfx.play(get_tree(), s.spill, at + Vector3.UP * 0.3, -way, float(s.blood) * 0.7)
	if UiKit.reduce_motion():
		return
	if int(p.step) == LEAST:
		if _clock - _jolt_at < JOLT_GAP:
			return
		_jolt_at = _clock
	jolts += 1
	if is_inside_tree():
		GameFeel.shake_camera(get_tree(), float(s.shake))


## One rat of a pile into `slot`: running in, at the tug, running off. False when
## it is not drawn this frame.
func _draw(slot: int, p: Dictionary, rat: Dictionary) -> bool:
	var s: Dictionary = STEPS[p.step]
	var t := float(p.t) - float(rat.late)
	var t_in := float(s.in)
	var hold := float(s.hold)
	if t < 0.0 or t >= t_in + hold + float(s.out):
		return false
	var out: Vector3 = -(rat.in as Vector3)
	var spot: Vector3 = rat.spot
	var at := spot
	var face: Vector3 = rat.in
	var stride := 0.95
	if t < t_in:
		at = spot + out * 1.3 * (1.0 - t / t_in)
	elif t < t_in + hold:
		# Grip and wrench, two drawings each, on the rat's own beat.
		var drawing := int(floorf((t - t_in) * FPS)) + int(rat.beat)
		var wrench := (drawing >> 1) & 1 == 1
		if rat.over:
			stride = 0.0
		elif wrench:
			stride = 0.21
			at = spot + out * 0.12
			face = face.rotated(Vector3.UP, 0.35 if (drawing >> 2) & 1 == 0 else -0.35)
		else:
			stride = 0.15
	else:
		face = out
		at = spot + out * 1.4 * (t - t_in - hold) / float(s.out)
	# The Colony's rat is cut nose to +Z (render_pack.cpp turns it the same way).
	var basis := Basis.looking_at(face, Vector3.UP, true).scaled(Vector3.ONE * float(rat.size))
	_mm.set_instance_transform(slot, Transform3D(basis, at + _eye * float(p.get("rise", 0.0))))
	var coat := ColonyCut.coat(float(rat.coat), 0.0)
	coat.a = stride
	_mm.set_instance_color(slot, coat)
	return true
