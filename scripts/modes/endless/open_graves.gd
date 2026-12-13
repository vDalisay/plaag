extends RefCounted
## Open Grave. The street splits under the thickest knot of people, the Black Mother's
## young claw up out of it, pull down whoever is in reach, and the earth shuts.

const Meshes := preload("res://scripts/modes/endless/pox_meshes.gd")
const CAP := 28
const TIME := 1.0
const STRIKE := 0.46            # of that, when the hands close
const WIDE := 3.4

var arms: Node
var graves: Array[Dictionary] = []
var opened := 0


func _init(owner: Node) -> void:
	arms = owner
	if arms.figures:
		arms.figures.add_pool("grave", Meshes.cached("grave", func() -> ArrayMesh: return Meshes.grave(arms.figures)), CAP)


## Where people stand thickest within `span`, off the graves already open.
func thickest(pos: Vector3, span: float) -> Vector3:
	var best := Vector3.INF
	var most := 0.0
	for cell: Vector2i in arms.cells:
		var found: Array = arms.cells[cell]
		var middle := Vector3((cell.x + 0.5) * arms.CELL, 0, (cell.y + 0.5) * arms.CELL)
		if found.size() < most or middle.distance_squared_to(pos) > span * span:
			continue
		var at := Vector3.ZERO
		var alive := 0
		for p in found:
			if is_instance_valid(p) and not p.get_node("Infection").is_dead():
				at += p.global_position
				alive += 1
		if alive == 0:
			continue
		at /= alive
		at.y = 0.0
		var score := alive + randf() * 0.9
		for g in graves:
			if (g.at as Vector3).distance_squared_to(at) < 7.0:
				score *= 0.3
		if score > most:
			most = score
			best = at
	return best


## A grave under the Crowd near `pos`.
func dig(pos: Vector3, span: float, power: float, gen := 0) -> void:
	var at := thickest(pos, span)
	if not at.is_finite():
		at = pos + arms.scene._colony.heading.rotated(Vector3.UP, randf_range(-0.8, 0.8)) * 8.0
	open(at, power, gen, randf() * TAU)


func open(at: Vector3, power: float, gen: int, turn: float, repeat_toll := -1) -> void:
	if graves.size() >= CAP:
		arms.dropped += 1
		return
	at.y = 0.0
	opened += 1
	graves.append({"at": at, "power": power, "depth": gen, "t": 0.0, "turn": turn, "shut": false, "n": 3 if gen == 0 else 2, "repeat_toll": repeat_toll})


func tick(delta: float) -> void:
	for i in range(graves.size() - 1, -1, -1):
		var g := graves[i]
		g.t += delta / TIME
		var t := float(g.t)
		var girth: float = arms.forms.foundry.girth() if arms.forms.has("foundry") else 1.0
		var radius: float = (WIDE + (0.4 * girth if arms.forms.has("foundry") else 0.0)) * arms.reach()
		if t > 0.18 and t < STRIKE:
			_claw(g.at, radius * 1.2, delta)
		if t >= STRIKE and not g.shut:
			g.shut = true
			_strike(g, radius, girth)
		elif g.shut and g.repeat_toll >= 0:
			if arms.forms.foundry.toll >= g.repeat_toll:
				g.repeat_toll = -1
				_strike(g, radius, girth)
			else:
				g.t = STRIKE
				_claw(g.at, radius, delta)
		if t >= 1.0:
			graves.remove_at(i)
			if arms.figures:
				arms.figures.drop_rag(g.at, 0.9)
			continue
		if arms.figures:
			_draw(g, 1.0 + 0.10 * (girth - 1.0))


## They are pulled to the edge first.
func _claw(at: Vector3, span: float, delta: float) -> void:
	for p in arms.around(at, span):
		if is_instance_valid(p) and p.is_in_group("crowd"):
			var off: Vector3 = at - p.position
			off.y = 0.0
			var far := off.length()
			if far > 0.8 and far < span:
				var flat: Vector2 = arms.scene._colony.nav.resolve_xy(Vector2(p.position.x + off.x / far * 4.0 * delta, p.position.z + off.z / far * 4.0 * delta))
				p.position.x = flat.x
				p.position.z = flat.y


func _strike(g: Dictionary, radius: float, girth: float) -> void:
	var struck: int = arms._sweep(g.at, radius, g.power, "grave", g.depth, 3.0)
	if arms.forms.has("foundry"):
		arms.winding = minf(8, arms.winding + 1)
	arms.burst(g.at, 1.0, 5 if int(g.depth) == 0 else 3, false)
	arms.thud(g.at, radius * 0.5, struck, 0.14 + 0.03 * girth)
	# A row of them: the next opens beside this one.
	if arms.effects.amount("mortar_evolved") and int(g.depth) < 3:
		var side := Vector3(cos(g.turn), 0, -sin(g.turn))
		var to: Node3D = arms._nearest(g.at + side * 3.0, 6.0) if int(g.depth) == 0 else null
		if to and (to.global_position - g.at).dot(side) < 0.0:
			side = -side
			g.turn = fposmod(float(g.turn) + PI, TAU)
		arms.enqueue("grave", g.at + side * 2.9, float(g.power) * 0.6, int(g.depth) + 1, int(float(g.turn) * 1000.0))


func _draw(g: Dictionary, size: float) -> void:
	var t := floorf(float(g.t) * TIME * 12.0) / (TIME * 12.0)
	# Split, wrench open, gape, and shut in two drawings.
	var wide := 1.0
	if t < 0.09:
		wide = 0.16
	elif t < 0.17:
		wide = 0.62
	elif t < 0.25:
		wide = 1.12
	elif t > 0.92:
		wide = 0.14
	elif t > 0.84:
		wide = 0.48
	size *= 1.25 if int(g.depth) == 0 else 1.05
	var lie := Basis(Vector3.UP, g.turn)
	arms.figures.place("grave", Transform3D(lie * Basis.from_scale(Vector3(size * wide, size, size)), g.at))
	if t < 0.12 or t > 0.88:
		return
	# Her young claw up out of it to the hips, ropes flung up and reaching; at the
	# strike they lash down on whoever is in reach, and sink back with them.
	var up := smoothstep(0.12, 0.36, t) * (1.0 - smoothstep(0.60, 0.88, t))
	var reach := 1.0 if t < STRIKE else 0.8
	var step := floori(t * 12.0 / 2.0)
	for k in int(g.n):
		var a := TAU * k / int(g.n)
		var out := lie * Vector3(sin(a) * 0.55 * wide, 0, cos(a) * 1.0) * size
		var sway := sin(t * 34.0 + k * 2.1) * 0.35
		var lean := Basis(Vector3.RIGHT, -0.5) * Basis(Vector3.BACK, sway * 0.6 - out.x * 0.2) * Basis(Vector3.UP, 0.35 * sin(k * 2.3) + sway * 0.4)
		# Drawings of hers: 6 reared, 3 wound, 1 gathering; 4 the lash, 5 past it, 7 squat.
		var drawing: int = [6, 3, 6, 1][posmod(step + k, 4)]
		if t >= STRIKE:
			drawing = 4 if t < STRIKE + 0.12 else 5 if t < STRIKE + 0.26 else 7
		arms.figures.place("young%d" % drawing, Transform3D(lean.scaled(Vector3.ONE * size * 0.92 * reach), g.at + out + Vector3.UP * lerpf(-4.2, -1.2, up) * size))
