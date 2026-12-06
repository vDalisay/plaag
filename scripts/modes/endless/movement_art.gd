extends RefCounted
## The Lead Rat's moves as they are drawn, twelve drawings a second: what each
## throws up, leaves behind and lands in. It watches movement.gd and decides
## nothing. `pose` is the drawing of the Lead Rat itself (lead_figure.gd), -1 none.

const Moves := preload("res://scripts/modes/endless/move_meshes.gd")
const SHEAR := Basis(Vector3.RIGHT, Vector3(0, 1, -0.45), Vector3.BACK)
## Towards the page, past roofs; an orthographic page shows no difference.
const OVER := 9.0
## The swung tail's links across, root and tip, at the first level of Tail Swing:
## the Lead Rat's own tail (rat_meshes.gd, 0.066 at the root, a link is 0.52 of
## its width across), times his size. Each level after adds TAIL_GROWS.
const TAIL_ROOT := 0.135
const TAIL_TIP := 0.077
const TAIL_GROWS := 0.25
## Coil and whip drawings by how grown the tail is (move_meshes.gd tail_tier).
const TAIL_TIERS := ["", "m", "w"]

var pose := -1
var tilt := 0.0
var _n := 0
var _cool := 0.0
var _left := 0.0
var _was := Vector3.ZERO
var _from := 0                  # the drawing the move began on
var _over := -100               # and the one it ended on
var _mark := Vector3.ZERO
var _ranks := []                # who leapt along
var _prints: Array[Array] = []  # [key, drawings of each, transform, born]


func draw(m: RefCounted, figures: Node3D) -> void:
	_n += 1
	var lead: Node3D = m.lead
	var calm := UiKit.reduce_motion()
	var g: float = clampf(m.game.figure.scale.x, 1.0, 2.2) if m.game.figure else 1.2
	var began: bool = m.held != "" and m.cooldown > _cool + 0.01
	var ended: bool = _left > 0.0 and m.left <= 0.0
	_cool = m.cooldown
	var cam := lead.get_viewport().get_camera_3d()
	var out: Vector3 = cam.global_basis.z * OVER if cam else Vector3.ZERO
	var ahead := Basis.IDENTITY
	if Vector3(m.direction).length_squared() > 0.01:
		ahead = Basis.looking_at(m.direction)
	var s := ahead.scaled(Vector3.ONE * g)
	var at := lead.position
	if began:
		_from = _n
		_over = -100
		_was = m.start
		_mark = m.start
		match m.held:
			"scurry":
				_print("kick", [1, 1, 2], Transform3D(s.scaled(Vector3.ONE * 1.15), m.start))
				_print("rake", [2, 3, 5], Transform3D(s.scaled(Vector3.ONE * 1.25), m.start))
				_print("after0", [2], Transform3D(s, m.start))
			"burrow":
				_print("hole", [2, 2, 6], Transform3D(s, m.start))
				_print("dive", [1, 1], Transform3D(SHEAR * Basis.from_scale(Vector3.ONE * g), m.start))
			"rooftop":
				# Off the street and up the wall in one spring.
				_print("kick", [1, 1, 2], Transform3D(s.scaled(Vector3.ONE * 1.3), m.start))
				_print("rake", [2, 3, 5], Transform3D(s.scaled(Vector3.ONE * 1.1), m.start))
				_print("after0", [2], Transform3D(ahead * Basis(Vector3.RIGHT, 0.6) * Basis.from_scale(Vector3.ONE * g), m.start + Vector3.UP * 1.2 + out))
			"swing":
				_print("kick", [1, 1, 2], Transform3D(s, m.start))
			"swap":
				_swap(m.start, at, g, calm)
				_over = _n
			"leap":
				_print("kick", [1, 1, 2], Transform3D(s.scaled(Vector3.ONE * 1.2), m.start))
	if m.left > 0.0 or ended:
		match m.held:
			"scurry":
				if at.distance_squared_to(m.start) > 1.0:
					var dash := Transform3D(ahead * Basis.from_scale(Vector3(g * 1.15, g, at.distance_to(m.start))), at)
					if ended:
						_print("streak1", [2], dash)
						_print("rake", [3, 3, 5], Transform3D(s.scaled(Vector3.ONE * 1.25), at))
					else:
						_put(figures, "streak0", dash)
			"burrow":
				if not ended:
					_put(figures, "heave%d" % (0 if calm else _n % 2), Transform3D(s.scaled(Vector3.ONE * 1.5), at))
				if at.distance_to(_mark) > 1.35 * g:
					_print("heave2", [4], Transform3D(ahead.rotated(Vector3.UP, 0.4 * sin(_n * 2.1)).scaled(Vector3.ONE * g * 1.15), _mark))
					_mark = at
			"rooftop":
				var lift: float = m.game.figure.position.y if m.game.figure else 0.0
				if lift > 0.4:
					_put(figures, "shade%d" % (0 if calm else (_n / 2) % 2), Transform3D(Basis.from_scale(Vector3.ONE * g * 1.6), at + out))
					if not calm and (_n - _from) % 2 == 0:
						_print("after%d" % (1 + (_n / 2) % 2), [2], Transform3D(s.scaled(Vector3.ONE * 1.15), _was + Vector3.UP * lift + out))
					if not calm and (_n - _from) % 3 == 0:
						_print("tile", [1, 1, 2], Transform3D(s.scaled(Vector3.ONE * 1.35), at + Vector3.UP * lift + out))
			"swing":
				if not ended:
					_put(figures, "coil" + TAIL_TIERS[tail_tier(m)], Transform3D(SHEAR * Basis(Vector3.UP, 0.7 * ((_n - _from) % 2)).scaled(Vector3.ONE * 1.25 * g), m.hook + Vector3.UP * 4.0 + out))
					if not calm and (_n - _from) % 2 == 0:
						_print("after1", [1], Transform3D(s, _was + Vector3.UP * _height(m) + out))
			"leap":
				if not ended:
					_leap(figures, m, ahead)
	if ended:
		_over = _n
		match m.held:
			"scurry":
				_print("kick", [1, 1, 2], Transform3D(s.rotated(Vector3.UP, PI).scaled(Vector3.ONE * 0.8), at))
			"burrow":
				if calm:
					_print("burst1", [5], Transform3D(Basis.from_scale(Vector3.ONE * g), at))
				else:
					_print("burst", [1, 2, 2, 4], Transform3D(Basis.from_scale(Vector3.ONE * g), at))
			"rooftop":
				_print("slam", [1, 2, 2, 2], Transform3D(s.scaled(Vector3.ONE * 1.2), at))
				_print("rake", [2, 3, 4], Transform3D(s, at))
			"swing":
				if not calm:
					_print("lash" + TAIL_TIERS[tail_tier(m)], [2, 2, 2], Transform3D(ahead.rotated(Vector3.UP, PI).scaled(Vector3.ONE * g), at + Vector3.UP * 0.3))
				_print("rake", [2, 3, 4], Transform3D(s, at))
			"leap":
				_print("slam", [1, 2, 2, 3], Transform3D(s.scaled(Vector3.ONE * 1.15), at))
				for id: int in _ranks:
					if m.sim.has_rat(id):
						_print("slam", [1, 1, 2, 2], Transform3D(ahead.rotated(Vector3.UP, float(id)).scaled(Vector3.ONE * 0.55), m.sim.rat_position(id)))
				_ranks.clear()
	_choose(m, calm)
	for i in range(_prints.size() - 1, -1, -1):
		var p := _prints[i]
		var n: int = _n - int(p[3])
		var key: String = p[0]
		var holds: Array = p[1]
		var f := 0
		while f < holds.size() and n >= int(holds[f]):
			n -= int(holds[f])
			f += 1
		if f >= holds.size():
			_prints.remove_at(i)
			if key == "heave2":
				_print("heave3", [7], p[2])
			elif key == "streak1":
				_print("streak2", [3], p[2])
			continue
		_put(figures, key if holds.size() == 1 else key + str(f), p[2])
	_left = m.left
	_was = at



func _print(key: String, holds: Array, xf: Transform3D) -> void:
	_prints.append([key, holds, xf, _n])


func _put(figures: Node3D, key: String, xf: Transform3D) -> void:
	if figures.holds("move/" + key):
		figures.place("move/" + key, xf)


func _height(m: RefCounted) -> float:
	return m.game.figure.position.y if m.game.figure else 0.0


## Between the drawings the tail has to stay on the rat.
func follow(m: RefCounted, figures: Node3D) -> void:
	if not figures.holds("move/link"):
		return
	figures.restart("move/link")
	if m.left > 0.0 and m.held == "swing":
		var cam: Camera3D = m.lead.get_viewport().get_camera_3d()
		var g: float = clampf(m.game.figure.scale.x, 1.0, 2.2) if m.game.figure else 1.2
		_tail(figures, m, m.lead.position, g, cam.global_basis.z * OVER)
	figures.finish()


## Levels of Tail Swing taken after the first (Quick and Long Tail).
static func tail_levels(m: RefCounted) -> int:
	return int(m.game.stacks.get("practice_swing", 0)) + int(m.game.stacks.get("mastery_swing", 0))


static func tail_tier(m: RefCounted) -> int:
	var levels := tail_levels(m)
	return 0 if levels < 2 else 1 if levels < 4 else 2


## A tail many times too long, from the rump to the house it caught: a whip on the
## way out, taut and thrown out by the turn after. As thick as the Lead Rat's own
## at the first level, a quarter thicker with each after.
func _tail(figures: Node3D, m: RefCounted, at: Vector3, g: float, out: Vector3) -> void:
	var end: Vector3 = m.hook + Vector3.UP * 4.0
	var back: Vector3 = -Vector3(m.direction) * 0.6 * g
	var a := at + Vector3.UP * (_height(m) + 0.45 * g) + back
	var n := _n - _from
	var bow := 2.6 if n == 0 else 0.9 if n < 3 else 0.45
	var mid := a.lerp(end, 0.5) - Vector3(m.direction) * bow * 1.6 + Vector3.UP * bow * 0.8
	var count := clampi(ceili(a.distance_to(end) / 0.75), 6, 36)
	var last := a
	# From far off it is drawn a little fatter, or the page's own lines close over it.
	var thick := g * (1.0 + TAIL_GROWS * tail_levels(m)) * (1.0 + 0.7 * smoothstep(34.0, 70.0, m.lead.get_viewport().get_camera_3d().size))
	for i in range(1, count + 1):
		var t := i / float(count)
		var p := a.lerp(mid, t).lerp(mid.lerp(end, t), t)
		var wide := lerpf(TAIL_ROOT, TAIL_TIP, t) * thick
		var along := p - last
		figures_bar(figures, last + out, p + out, wide, along.length() * 1.16)
		last = p


func figures_bar(figures: Node3D, from: Vector3, to: Vector3, wide: float, long: float) -> void:
	var along := to - from
	if along.length_squared() < 0.0001:
		return
	var up := Vector3.UP if absf(along.normalized().y) < 0.95 else Vector3.RIGHT
	_put(figures, "link", Transform3D(Basis.looking_at(along, up) * Basis.from_scale(Vector3(wide, wide, long)), (from + to) * 0.5))


## Everyone of the front rank, in the air.
func _leap(figures: Node3D, m: RefCounted, ahead: Basis) -> void:
	var u := clampf(1.0 - m.left / float(m.MOVES.leap[2]), 0.0, 1.0)
	var beat := floori(u * 7.0)
	_ranks = m.pack.keys()
	var cam: Camera3D = m.lead.get_viewport().get_camera_3d()
	var far := smoothstep(30.0, 70.0, cam.size) if cam else 0.0
	for id: int in _ranks:
		if not m.sim.has_rat(id):
			continue
		# None quite with the next.
		var own := clampf((beat - float(id % 3) * 0.5) / 7.0, 0.0, 1.0)
		var lift := sin(own * PI) * (2.0 + 0.7 * float(id % 3) + 1.6 * far)
		var p: Vector3 = m.sim.rat_position(id)
		# Thrown apart at the height of it, so each is cut out on its own.
		p += (p - m.lead.position).slide(Vector3.UP) * sin(own * PI) * (0.35 + 0.5 * far)
		var k := 0 if own < 0.12 else 1 if own < 0.62 else 2
		var lean := lerpf(0.55, -0.60, own)
		var b := ahead.rotated(Vector3.UP, 0.10 * sin(float(id))) * Basis(Vector3.RIGHT, lean)
		var key := "leaper%d" % k
		if figures.holds(key):
			figures.place(key, Transform3D(b.scaled(Vector3.ONE * 1.85), p + Vector3.UP * lift))


func _swap(from: Vector3, to: Vector3, g: float, calm: bool) -> void:
	var stand := SHEAR * Basis.from_scale(Vector3.ONE * g)
	if calm:
		_print("rip1", [4], Transform3D(stand, from))
		_print("rip1", [4], Transform3D(stand, to))
	else:
		_print("rip", [2, 1, 2, 2], Transform3D(stand, from))
		_print("rip", [1, 2, 2, 2], Transform3D(stand * Basis(Vector3.BACK, 0.5), to))
	# Torn off towards each other.
	var way := (to - from).slide(Vector3.UP)
	if way.length() < 1.0:
		return
	var along := Basis.looking_at(way)
	for k in 3:
		var off := 1.8 + 1.7 * k
		if off * 2.0 > way.length():
			break
		_print("after2" if k else "after1", [3 + k], Transform3D(along.scaled(Vector3.ONE * g), from + way.normalized() * off))
		_print("after2" if k else "after1", [3 + k], Transform3D(along.rotated(Vector3.UP, PI).scaled(Vector3.ONE * g), to - way.normalized() * off))


## Which drawing of the Lead Rat.
func _choose(m: RefCounted, calm: bool) -> void:
	pose = -1
	tilt = 0.0
	var n := _n - _from
	var since := _n - _over
	if m.left > 0.0:
		var u := clampf(1.0 - m.left / maxf(0.01, float(m.MOVES[m.held][2])), 0.0, 1.0)
		match m.held:
			"scurry":
				pose = Moves.GATHER if n == 0 else Moves.DASH
			"swing":
				pose = Moves.REACH if u < 0.16 else Moves.HANG if u < 0.78 else Moves.DIVE
				tilt = lerpf(0.45, -0.35, u)
			"leap":
				pose = Moves.GATHER if u < 0.10 else Moves.DASH if u < 0.66 else Moves.DIVE
				tilt = lerpf(0.62, -0.55, u)
			"rooftop":
				# Its own gallop, but pushed off and landing low at each end.
				if u < 0.06:
					pose = Moves.DASH
					tilt = 0.6
				elif u > 0.94:
					pose = Moves.DIVE
	elif since < (2 if calm else 4):
		match m.held:
			"scurry":
				pose = Moves.SKID
			"burrow":
				pose = Moves.BURST if since < 3 else Moves.LAND
			"leap", "rooftop", "swap":
				pose = Moves.LAND
			"swing":
				pose = Moves.SKID if since > 1 else Moves.LAND
