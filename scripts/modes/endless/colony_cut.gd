extends RefCounted
## The Colony's own rats, the Adult and the Pup, as the title page draws them and
## seen from over their heads: a black hump inside a thin bone rim, the fur raked
## in a few bone slivers along the back, round ears each with a bone crescent and
## a slit, red eyes and a black tail. The Pup is the same rat young: short and
## round, its head as big as its haunch, ears like saucers, a stub of a tail.
## Every drawing the Colony uses (standing, trotting, the gallop, at a meal) is
## baked into one texture, a row of places and a row of normals each, and
## colony_cut.gdshader steps every rat through them at twelve drawings a second.
## -Z is the nose; the size is the old swarm model's, so the sim's scales stand.

const Rats := preload("res://scripts/modes/endless/rat_meshes.gd")
const Block := Rats.Block
const BODY := preload("res://shaders/ink/colony_cut.gdshader")
const EDGE := preload("res://shaders/ink/colony_cut_rim.gdshader")

## What a triangle is, for the shader (UV.x). The hide and the limbs carry the
## bone rim; the rest lies on them.
const HIDE := 0
const LIMB := 1
const PLAIN := 2
const CUT := 3
const EYE := 4
const HOLLOW := 6

## The build: `girth`, `long` as the great rats' coats; `shape` widens each joint
## from the tail to the nose (a teardrop from above: the haunch widest, the head
## a wedge); how much shorter the snout; ear, eye, tail and leg in metres.
const ADULT := {"girth": 0.80, "long": 0.84, "snout": 1.06, "ear": 0.105, "eye": 0.038, "tail": 0.78, "leg": 0.80, "tufts": 1.0,
	"shape": [0.9, 0.98, 1.10, 1.08, 1.10, 1.06, 1.02, 1.0, 0.78, 0.76, 0.84, 0.82, 0.72]}
const PUP := {"girth": 1.04, "long": 0.62, "snout": 0.58, "ear": 0.17, "eye": 0.056, "tail": 0.40, "leg": 0.66, "tufts": 0.7, "pup": true,
	"shape": [1.0, 1.10, 1.08, 1.04, 1.0, 0.94, 0.90, 1.0, 1.24, 1.20, 1.04, 0.92, 0.80]}
## The bone rim, metres at the size of one.
const RIM := 0.045

## Rows of the pose texture: one standing drawing, four trotting, four galloping,
## two at a meal (colony_cut.gdshaderinc counts on this order).
const STAND := {"bend": [30, 6, -20, -8, -14], "fore": [[-0.04, 0.0], [0.03, 0.0]], "hind": [[0.03, 0.0], [-0.04, 0.0]], "lift": -0.04, "tail": [0.30, 0.03]}
const MEAL := [
	{"bend": [44, 16, -46, -40, -44], "fore": [[-0.06, 0.0], [0.0, 0.0]], "hind": [[0.06, 0.0], [0.0, 0.0]], "lift": -0.06, "tail": [0.36, 0.02]},
	{"bend": [26, 10, -12, 6, 2], "fore": [[0.06, 0.0], [0.10, 0.0]], "hind": [[0.10, 0.0], [0.04, 0.0]], "lift": -0.04, "tail": [0.22, 0.06]},
]

## Bone slivers raked back along the back, the knife going in at the front and
## running out to nothing behind: where along the spine, how far off the ridge
## (+ toward the right flank), how many joints long, how wide, how far the tip
## drifts round. Two broken rows each side of the ridge, longest at the hump.
const ADULT_CUTS := [
	[6.3, 0.42, 1.2, 0.017, 0.04], [5.2, 0.36, 1.9, 0.021, 0.02], [3.9, 0.46, 1.6, 0.019, 0.05],
	[5.8, -0.40, 1.5, 0.019, -0.03], [4.6, -0.44, 2.2, 0.022, -0.04], [3.3, -0.34, 1.1, 0.016, -0.02],
	[5.5, 0.98, 1.4, 0.019, 0.10], [4.3, 1.04, 2.0, 0.021, 0.12],
	[5.0, -0.96, 1.8, 0.020, -0.10], [3.7, -1.08, 1.3, 0.018, -0.12],
	# The haunch: one long gouge curving down the hip.
	[2.9, 1.40, 1.6, 0.019, 0.42], [2.7, -1.34, 1.4, 0.018, -0.40],
]
const PUP_CUTS := [
	[4.6, 0.50, 1.8, 0.026, 0.08], [4.1, -0.58, 1.6, 0.024, -0.08],
	[3.3, 1.20, 1.3, 0.022, 0.36],
]## Locks that break the rim along the flanks and the rump: along, round, length.
const LOCKS := [[2.0, 0.12, 1.0], [3.3, -0.10, 1.0], [4.7, 0.18, 0.8], [2.6, PI - 0.08, 1.0], [3.9, PI + 0.12, 0.9],
	[5.3, PI - 0.20, 0.7], [1.2, PI * 0.5 + 0.9, 0.8], [1.3, PI * 0.5 - 1.1, 0.7], [7.9, -0.15, 0.6], [8.0, PI + 0.2, 0.55]]

static var _baked := {}


## Every drawing, in the texture's order.
static func drawings() -> Array[Dictionary]:
	var out: Array[Dictionary] = [STAND]
	for k in Rats.RUN.size():
		out.append(_trot(Rats.RUN[k]))
	for k in Rats.RUN.size():
		var run: Dictionary = (Rats.RUN[k] as Dictionary).duplicate(true)
		run.lift = float(run.lift) - 0.04
		out.append(run)
	for meal: Dictionary in MEAL:
		out.append(meal)
	return out


## Half a gallop, from standing.
static func _trot(run: Dictionary) -> Dictionary:
	var out := {"bend": [], "fore": [], "hind": [], "lift": -0.04 + float(run.lift) * 0.4}
	for k in 5:
		(out.bend as Array).append(lerpf(float(STAND.bend[k]), float(run.bend[k]), 0.5))
	for leg: String in ["fore", "hind"]:
		for k in 2:
			var step: Array = run[leg][k]
			var rest: Array = STAND[leg][k]
			(out[leg] as Array).append([lerpf(float(rest[0]), float(step[0]), 0.5), float(step[1]) * 0.5])
	var tail: Array = run.tail
	out.tail = [lerpf(0.30, float(tail[0]), 0.5), lerpf(0.03, float(tail[1]), 0.5)]
	return out


## The two batches' looks: [adult mesh, adult ink, pup mesh, pup ink].
static func looks() -> Array:
	var out := []
	for kind: Dictionary in [ADULT, PUP]:
		var baked := bake(kind)
		out.append(baked[0])
		out.append(ink(baked[1] as Texture2D))
	return out


## The body's ink and, after it, the bone rim round the hide and limbs.
static func ink(poses: Texture2D) -> ShaderMaterial:
	var body := ShaderMaterial.new()
	body.shader = BODY
	body.set_shader_parameter("poses", poses)
	var edge := ShaderMaterial.new()
	edge.shader = EDGE
	edge.set_shader_parameter("poses", poses)
	edge.set_shader_parameter("rim_width", RIM)
	body.next_pass = edge
	return body


## The rat in one drawing: [hide and limbs, what lies on them], in the roles' inks.
static func cut(kind: Dictionary, pose: Dictionary) -> Array:
	var skin := Block.new()
	var marks := Block.new()
	var sp := spine(kind, pose)
	_hide(skin, sp, kind)
	_fur(marks, sp, kind)
	_head(marks, sp, kind)
	for flank: float in [-1.0, 1.0]:
		var k := 0 if flank < 0.0 else 1
		_leg(skin, marks, sp, kind, flank, pose.fore[k], true)
		_leg(skin, marks, sp, kind, flank, pose.hind[k], false)
	_tail(marks, sp, kind, pose.get("tail", [0.2, 0.1]))
	return [skin, marks]


static func spine(kind: Dictionary, pose: Dictionary) -> Rats.Spine:
	var sp := Rats.Spine.new(pose, kind)
	var shape: Array = kind.shape
	var snout: float = kind.snout
	for i in Rats.JOINTS.size():
		var wide := float(shape[i])
		sp.size[i] = Vector2(sp.size[i].x * wide, sp.size[i].y * lerpf(1.0, wide, 0.5))
	for i in range(9, Rats.JOINTS.size()):
		sp.at[i] = sp.at[8] + (sp.at[i] - sp.at[8]) * snout
	return sp


static func role(of: int) -> Color:
	return Color(of / 8.0, 0.0, 0.0)


static func _hide(b: Block, sp: Rats.Spine, kind: Dictionary) -> void:
	var sides := 8
	var last: Array[Vector3] = []
	for i in Rats.JOINTS.size():
		var ring: Array[Vector3] = []
		for k in sides:
			ring.append(sp.at[i] + sp._round(i, TAU * k / sides, 0.0))
		if i > 0:
			var heart := (sp.at[i] + sp.at[i - 1]) * 0.5
			for k in sides:
				var n := (k + 1) % sides
				b.quad(last[k], last[n], ring[n], ring[k], role(HIDE), heart)
		last = ring
	var nose := Rats.NOSE
	for k in sides:
		var n := (k + 1) % sides
		b.tri(sp.at[0] + sp.frame[0].z * 0.03, sp.at[0] + sp._round(0, TAU * k / sides, 0.0), sp.at[0] + sp._round(0, TAU * n / sides, 0.0), role(HIDE), sp.at[1])
		b.tri(sp.at[nose] - sp.frame[nose].z * 0.03, last[k], last[n], role(HIDE), sp.at[nose - 1])
	# The edge of the coat: locks standing off the flanks, the rump and the cheeks.
	var much: float = kind.tufts
	for lock: Array in LOCKS:
		var s: float = lock[0]
		var a: float = lock[1]
		var long := 0.10 * float(lock[2]) * much
		var wide := 0.036 * much
		var from := sp.hide(s, a, -0.012)
		var n := sp.out(s, a)
		var back := sp.turn_at(s).z
		var side := n.cross(back).normalized()
		var tip := from + back * long + n * long * 0.5
		var foot := from + back * long * 0.2
		b.tri(foot + side * wide, tip, from - back * wide * 1.4, role(HIDE), from - n)
		b.tri(foot - side * wide, tip, from - back * wide * 1.4, role(HIDE), from - n)
		b.tri(foot + side * wide, foot - side * wide, tip, role(HIDE), from + n * 0.2)


static func _fur(b: Block, sp: Rats.Spine, kind: Dictionary) -> void:
	for sliver: Array in (PUP_CUTS if kind.has("pup") else ADULT_CUTS):
		_sliver(b, sp, float(sliver[0]), PI * 0.5 - float(sliver[1]), float(sliver[2]), float(sliver[3]), float(sliver[4]))


## A gouge: the knife goes in at `s`, widest a little behind, and runs `long`
## joints back to nothing, its tip drifting `drift` round the body.
static func _sliver(b: Block, sp: Rats.Spine, s: float, a: float, long: float, wide: float, drift: float) -> void:
	var gap := 0.012
	var back := maxf(0.5, s - long)
	var from := sp.hide(s, a, gap)
	var tip := sp.hide(back, a - drift, gap)
	var at := lerpf(s, back, 0.24)
	var widest := sp.hide(at, a - drift * 0.24, gap + 0.003)
	var n := sp.out(at, a)
	var side := n.cross(tip - from).normalized() * wide
	b.tri(from, widest + side, widest - side, role(CUT), widest - n)
	b.tri(tip, widest + side, widest - side, role(CUT), widest - n)


static func _head(marks: Block, sp: Rats.Spine, kind: Dictionary) -> void:
	var ahead := -sp.frame[9].z
	for flank: float in [-1.0, 1.0]:
		# Red eyes, high and wide, looking a little up so they are seen from above.
		var up := PI * 0.5 - flank * (0.70 if not kind.has("pup") else 0.62)
		var eye := sp.hide(9.3, up, 0.010)
		var look := (sp.out(9.3, up) + Vector3.UP * 0.5 + ahead * 0.15).normalized()
		marks.gem(eye, look, float(kind.eye), role(EYE))
		_ear(marks, sp, kind, flank)


## A round ear standing off the skull and open to the sky: black, with a bone
## crescent along its far lip and a slit down to the root, so that the hollow
## never reads as an eye.
static func _ear(marks: Block, sp: Rats.Spine, kind: Dictionary, flank: float) -> void:
	var f := sp.frame[8]
	var r: float = kind.ear
	var root := sp.hide(8.2, PI * 0.5 - flank * 0.85, -0.02)
	var face := (Vector3.UP * 0.92 + f.x * flank * 0.28 + f.z * 0.22).normalized()
	var out := (f.x * flank * 0.78 + Vector3.UP * 0.20 + f.z * 0.58).normalized()
	out = (out - face * out.dot(face)).normalized()
	var across := face.cross(out)
	var mid := root + out * r * 0.80
	var n := 10
	var lip: Array[Vector3] = []
	for k in n:
		var a := TAU * k / n
		var ragged := 1.0 - 0.14 * float(k * 7 % 5 == 1) + 0.06 * float(k % 3 == 0)
		lip.append(mid + (out * (cos(a) + 0.14 * maxf(0.0, cos(a))) + across * sin(a) * 0.86) * r * ragged)
	for k in n:
		var m := (k + 1) % n
		marks.tri(mid + face * 0.010, lip[k], lip[m], role(PLAIN), mid - face)
		marks.tri(mid - face * 0.05, lip[k], lip[m], role(PLAIN), mid + face)
	var lift := face * 0.024
	var arc: Array[Vector3] = []
	var inner: Array[Vector3] = []
	for k in 5:
		var a := lerpf(-1.70, 1.70, k / 4.0) * flank
		var thick := sin(PI * k / 4.0)
		var dir := out * cos(a) + across * sin(a) * 0.86
		arc.append(mid + dir * r * 0.80 + lift)
		inner.append(mid + dir * r * lerpf(0.78, 0.42, thick) + lift)
	for k in 4:
		marks.quad(arc[k], arc[k + 1], inner[k + 1], inner[k], role(HOLLOW), mid - face)
	var foot := mid - out * r * 0.62 + lift
	var tip := mid + out * r * 0.18 + across * flank * r * 0.10 + lift
	var side := across * r * 0.075
	marks.tri(foot + side, foot - side, tip, role(HOLLOW), mid - face)


static func _leg(skin: Block, marks: Block, sp: Rats.Spine, kind: Dictionary, flank: float, step: Array, fore: bool) -> void:
	var leg: float = kind.leg
	var s := 5.3 if fore else 2.2
	var f := sp.turn_at(s)
	var root := sp.middle(s) + f.x * flank * sp.size[roundi(s)].x * 0.48 - f.y * 0.05
	var paw := Vector3(root.x + flank * 0.07 * leg, 0.04 + float(step[1]) * leg, root.z + float(step[0]) * leg + (-0.04 if fore else 0.04))
	var knee := root.lerp(paw, 0.5) + Vector3(flank * 0.05, 0.03, 0.06 if fore else -0.08) * leg
	var w := (0.052 if fore else 0.062) * leg / 0.8
	skin.tube([root, knee, paw], [w, w * 0.62, w * 0.48], role(LIMB), 4)
	# The paw spread flat: three toes.
	var ahead := Vector3(flank * (0.25 if fore else 0.18), 0.0, -1.0).normalized()
	var toe := 0.10 * leg
	for k in 3:
		var dir := ahead.rotated(Vector3.UP, (k - 1) * 0.55)
		var side := dir.cross(Vector3.UP) * 0.026
		marks.tri(paw + side, paw - side, paw + dir * toe + Vector3.DOWN * 0.01, role(PLAIN), paw + Vector3.UP * 0.3)


## The tail, black and alone.
static func _tail(b: Block, sp: Rats.Spine, kind: Dictionary, sway: Array) -> void:
	var long: float = kind.tail
	var root := sp.at[0] + sp.frame[0].z * 0.01
	var path: Array[Vector3] = []
	var widths: Array[float] = []
	for k in 7:
		var t := k / 6.0
		var x := root.x + sin(t * 4.0) * float(sway[0]) * (0.3 + 0.7 * t) * long
		var y := maxf(0.035, lerpf(root.y, 0.035, smoothstep(0.0, 0.5, t)) + float(sway[1]) * sin(t * PI))
		path.append(Vector3(x, y, root.z + long * t * (1.0 - 0.1 * t)))
		widths.append(lerpf(0.040, 0.007, t) * (1.3 if kind.has("pup") else 1.0))
	b.tube(path, widths, role(PLAIN), 4)


## [mesh, pose texture] of one kind, made once. Corners that are the same place
## in every drawing are one vertex; the texture has a column per vertex.
static func bake(kind: Dictionary) -> Array:
	var key := "pup" if kind.has("pup") else "adult"
	if _baked.has(key):
		return _baked[key]
	var poses := drawings()
	var places: Array[PackedVector3Array] = []
	var normals: Array[PackedVector3Array] = []
	var roles := PackedFloat32Array()
	for p in poses.size():
		var whole := Block.new()
		for part: Block in cut(kind, poses[p]):
			whole.points.append_array(part.points)
			whole.colors.append_array(part.colors)
		whole.prepare()
		places.append(whole.points)
		normals.append(whole._normals)
		if p == 0:
			for c: Color in whole.colors:
				roles.append(roundf(c.r * 8.0))
	var corners := places[0].size()
	for p in poses.size():
		assert(places[p].size() == corners, "every drawing of the Colony's rat has the same triangles")
	var found := {}
	var firsts := PackedInt32Array()
	var order := PackedInt32Array()
	for i in corners:
		var id: Array = [roles[i]]
		for p in poses.size():
			id.append(Vector3i((places[p][i] * 2000.0).round()))
		var at: int = found.get(id, -1)
		if at < 0:
			at = firsts.size()
			found[id] = at
			firsts.append(i)
		order.append(at)
	var width := firsts.size()
	var data := PackedFloat32Array()
	data.resize(width * poses.size() * 8)
	for p in poses.size():
		for v in width:
			var i := firsts[v]
			var at := places[p][i]
			var n := normals[p][i]
			var o := (p * 2 * width + v) * 4
			data[o] = at.x
			data[o + 1] = at.y
			data[o + 2] = at.z
			data[o + 3] = 1.0
			o += width * 4
			data[o] = n.x
			data[o + 1] = n.y
			data[o + 2] = n.z
			data[o + 3] = 0.0
	var image := Image.create_from_data(width, poses.size() * 2, false, Image.FORMAT_RGBAF, data.to_byte_array())
	var texture := ImageTexture.create_from_image(image)
	var vertices := PackedVector3Array()
	var rest_normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	for v in width:
		vertices.append(places[0][firsts[v]])
		rest_normals.append(normals[0][firsts[v]])
		uvs.append(Vector2(roles[firsts[v]], v))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = rest_normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = order
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var out := [mesh, texture]
	_baked[key] = out
	return out
