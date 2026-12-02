extends Node
## Births past the Colony's limit are not lost. They feed giants, one after the
## other and each greater than the last, that hunt the street round the Lead Rat.
## Fed enough, they knot their tails into a Rat King, which goes wherever the
## Lead Rat is steering and charges with its Surge.

## Births fed before giant k appears, and before they knot together.
const HATCH := [1, 80, 220, 480, 900, 1400]
const KNOT := 2200
const HEADS := 8

var arms: Node
var lead: Node3D
var mass := 0
var king := false
var beasts: Array[Dictionary] = []
var king_at := Vector3.ZERO
var king_turn := 0.0
var _hunt_left := 0.0


func setup(owner_arms: Node) -> void:
	arms = owner_arms
	lead = arms.lead


func feed(count: int) -> void:
	mass = mini(100000, mass + count)
	while not king and beasts.size() < HATCH.size() and mass >= HATCH[beasts.size()]:
		var k := beasts.size()
		beasts.append({"pos": lead.position - arms.scene._colony.heading * (3.0 + k), "vel": Vector3.ZERO, "grown": 0.2, "goal": null, "step": k * 0.7})
	if not king and mass >= KNOT:
		king = true
		king_at = lead.position + arms.scene._colony.heading * 4.0
		arms.scene.crown_rat_king()


func size_of(k: int) -> float:
	return 2.3 + 0.55 * k + minf(2.4, sqrt(maxf(0.0, mass - HATCH[k]) / 90.0))


func king_size() -> float:
	return 3.4 + minf(3.6, sqrt((mass - KNOT) / 300.0))


func tick(delta: float, strike: bool) -> void:
	if mass <= 0:
		return
	if king:
		_king(delta, strike)
		return
	_hunt_left -= delta
	var look := _hunt_left <= 0.0
	if look:
		_hunt_left = 0.35
	for k in beasts.size():
		var b := beasts[k]
		var size := size_of(k)
		b.grown = minf(1.0, b.grown + delta * 0.9)
		if look:
			var prey: Node3D = arms.any(lead.position, 16.0)
			b.goal = prey.global_position if prey else null
		# At heel on its own side of the Lead Rat, never on top of it.
		var side: float = (-1.0 if k % 2 else 1.0) * (3.4 + k * 0.9)
		var h: Vector3 = arms.scene._colony.heading
		var heel: Vector3 = lead.position + Vector3(-h.z, 0, h.x) * side - h * 1.5
		var goal: Vector3 = b.goal if b.goal != null else heel
		var to := goal - (b.pos as Vector3)
		to.y = 0.0
		var pace := 11.0 if b.goal != null else 9.0
		b.vel = (b.vel as Vector3).lerp(to.limit_length(1.0) * pace, 1.0 - exp(-4.5 * delta))
		b.pos += b.vel * delta
		if (b.pos as Vector3).distance_to(lead.position) > 26.0:
			b.pos = heel
		b.step += (b.vel as Vector3).length() * delta
		if arms.figures:
			var face: Vector3 = b.vel if (b.vel as Vector3).length_squared() > 0.5 else h
			var bound := absf(sin(floorf(float(b.step) * 1.4) * 0.8)) * 0.16 * size
			arms.figures.draw_body("rat", b.pos + Vector3.UP * bound, atan2(-face.x, -face.z), 0.0, size * b.grown, bound * 0.12)
		if strike:
			arms._sweep(b.pos, size * 0.85, 34.0 + mass * 0.4, "giant", 0, 5.0 + size)


## Eight heads outward round one knot of tails, turning as it runs.
func _king(delta: float, strike: bool) -> void:
	var size := king_size()
	var h: Vector3 = arms.scene._colony.heading
	var ahead := (13.0 if lead.surging else 6.5) + size * 0.7
	var goal: Vector3 = lead.position + h * ahead
	var before := king_at
	king_at = king_at.lerp(goal, 1.0 - exp(-(4.2 if lead.surging else 2.6) * delta))
	if king_at.distance_to(goal) > 34.0:
		king_at = goal
	var clear := king_at - lead.position
	var least := size * 0.9 + 2.6
	if clear.length() < least:
		king_at = lead.position + (clear.normalized() if clear.length() > 0.1 else h) * least
	king_turn += delta * (0.9 + before.distance_to(king_at) / maxf(delta, 0.001) * 0.10)
	var turn := floorf(king_turn * 8.0) / 8.0
	if arms.figures:
		for k in HEADS:
			var a := turn + TAU * k / HEADS
			var out := Vector3(cos(a), 0, sin(a))
			var hop := 0.12 * size * float((floori(arms.clock * 10.0) + k) % 2)
			arms.figures.draw_body("rat", king_at + out * size * 0.62 + Vector3.UP * hop, atan2(-out.x, -out.z), 0.0, size * (1.0 if k % 2 else 0.86))
			for eye: float in [-0.22, 0.22]:
				var at := king_at + Vector3(cos(a + eye * 0.5), 0, sin(a + eye * 0.5)) * size * 1.02 + Vector3.UP * (hop + size * 0.5)
				arms.figures.draw_bar("bone_bar", at, at + out * 0.14 * size, 0.27 * size)
			var b := a + 0.5
			arms.figures.draw_bar("bone_bar", king_at + out * size * 0.36 + Vector3.UP * size * 0.5, king_at + Vector3(cos(b), 0, sin(b)) * size * 0.24 + Vector3.UP * size * 0.62, 0.9 * size * 0.5)
		for k in 6:
			var a := -turn * 1.5 + TAU * k / 6
			arms.figures.draw_bar("bone_bar", king_at + Vector3(cos(a), 0, sin(a)) * size * 0.3 + Vector3.UP * size * 0.66, king_at + Vector3(cos(a + 2.2), 0, sin(a + 2.2)) * size * 0.3 + Vector3.UP * size * 0.66, 0.8 * size * 0.5)
	if strike:
		arms._sweep(king_at, size * 1.35, 400.0 + mass, "giant", 0, 10.0 + size)
		if arms.figures and before.distance_to(king_at) > 0.02 and arms.thud_left <= 0.0:
			arms.thud_left = 0.2
			arms.InkEffects.mark(get_tree(), &"crack", king_at, king_turn, size * 0.35, 1.8)
