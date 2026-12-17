extends RefCounted
## Dev only: the Elites of the playground (playground.gd). `--playground=<elite>`
## puts one in the street through the real wearing (elite_roster.gd wear()) and lets
## its real fight (elites.gd) run; `<elite>:<second>` makes it Anointed with the
## second kind's blow, as bring() does. The first one's `--playground-moves=` are
## taken at its free turns: when its fight is between blows and would strike next.

const Elite := preload("res://scripts/modes/endless/elites.gd")
## Every Elite: its blow at its next turn, one bite on him, his death.
const MOVES := ["strike", "bite", "death"]
## Where to stand for a forced blow. A borrowed blow waits for its own turn.
const SPECIAL := {
	"Butcher": ["chop"], "Leper": ["embrace"], "Sexton": ["coffin"],
	"Bear": ["maul", "rush", "eat"], "Manticore": ["spines", "pounce"],
	"Knight": ["thrust"], "Torchbearer": ["hurl"], "Houndmaster": ["dogs", "jaws", "fire"],
}
const RANGE := {
	"chop": Vector2(1.6, 2.8), "embrace": Vector2(1.6, 3.0),
	"coffin": Vector2(2.0, 3.5), "maul": Vector2(1.5, 2.6), "rush": Vector2(4.0, 4.9),
	"spines": Vector2(6.5, 7.8), "pounce": Vector2(3.2, 4.0), "thrust": Vector2(3.7, 4.5),
	"hurl": Vector2(5.2, 6.6), "jaws": Vector2(0.0, 3.4), "fire": Vector2(5.6, INF),
}
## A free turn: this close to the end of its rest.
const TURN := 0.1
## Most Infection a second the first one takes while it still has moves to show.
const HELD := 0.4

var ground: Node                    # playground.gd
var game: Node
var trophies: Array = []
## Theirs and their helpers' (the Sexton's pilgrims).
var bands: Array = []
var first: RefCounted               # the Trophy whose moves are scripted
var _asked := ""                    # a blow asked for and not begun
var _cap := 0.0
## How near the Lead Rat walks to the first one before its turn: in under the
## heads for the jaws, out of their reach for the fire. Zero: it stands.
var _reach := Vector2.ZERO
## When the first one's fight came into the phase a "death@" move waits for.
var _in_phase := INF


func _init(playground: Node, round_node: Node) -> void:
	ground = playground
	game = round_node


static func kind_of(name: String) -> String:
	return name.capitalize()


## `butcher`, or `butcher:knight` for an Anointed Butcher that has the Knight's blow too.
static func knows(entry: String) -> bool:
	var names := entry.split(":")
	if names.size() > 2 or (names.size() == 2 and names[0] == names[1]):
		return false
	for n in names:
		if n != n.to_lower() or not Elite.KINDS.has(kind_of(n)):
			return false
	return true


static func moves(entry: String) -> Array:
	var out: Array = MOVES.duplicate()
	for name in entry.split(":"):
		var kind := kind_of(name)
		out.append_array(SPECIAL[kind])
	return out


## The crowd draws and walks them; nobody else comes into the square.
func wake() -> void:
	var crowd: Node = game.crowd
	crowd._opening = false
	crowd._next_band = INF
	crowd._patrol_at = INF
	crowd._next_feast = INF
	crowd.set_physics_process(true)


func spawn(entry: String, at: Vector3, scripted: bool) -> bool:
	var kind := kind_of(entry.get_slice(":", 0))
	var rites: Node = game.rites
	var options: Array = game.shuffled(rites.roster.wearable)
	var perk: PerkDef = rites.roster._perk_for(options, kind) if not options.is_empty() else game.perks["reach"]
	var t: RefCounted = rites.wear(null, perk, kind, game.crowd.free_spot(at))
	if t == null or t.person == null:
		return false
	if entry.contains(":"):
		t.anointed = true
		t.fight.second = kind_of(entry.get_slice(":", 1))
		t.person.infection.renew(t.person.infection.gain_multiplier / 3.0, t.person.infection.gain_cap / 3.0)
		if game.crowd.elite_art:
			game.crowd.elite_art.anoint(t.fight)
	trophies.append(t)
	if scripted:
		first = t
		_cap = t.person.infection.gain_cap
		t.person.infection.gain_cap = HELD
	return true


## Those the playground did not bring.
func strangers() -> int:
	var n := 0
	for p: Node in game.crowd.people:
		if not bands.has(p.band):
			n += 1
	return n


func step() -> void:
	for t: RefCounted in trophies:
		if t.band and not bands.has(t.band):
			bands.append(t.band)
		if t.fight and t.fight.helpers and not bands.has(t.fight.helpers):
			bands.append(t.fight.helpers)
	if first == null or first.state != "worn":
		_walk(0.0)
		return
	var fight: RefCounted = first.fight
	if ground._frame:
		# --playground-frame, as playground.gd frames a hunter: halfway between the
		# Lead Rat and the Elite's middle, at least so many metres high.
		game._camera.hold_at = first.person.position + Vector3.FORWARD * 2.5
		game._camera.hold = 0.5
		game._camera.least_view = ground._frame_view
	if ground.recorder:
		# Where it stands in the film, so a contact sheet can be cut round it.
		var cam: Camera3D = game.get_viewport().get_camera_3d()
		var at: Vector2 = cam.unproject_position(first.person.position + Vector3.UP * 1.6)
		print("PLAYGROUND seen frame=%d x=%d y=%d phase=%s" % [ground.recorder._n, at.x, at.y, fight.phase])
	if ground._moves.is_empty():
		first.person.infection.gain_cap = _cap
		_walk(0.0)
		return
	if _asked != "":
		if fight.phase == "warning" or fight.phase == "eat" and _asked == "eat":
			_walk(0.0)
			_took(_asked + (" blow=" + fight.move if fight.move != "" else ""), fight.kind)
			_asked = ""
		elif _reach != Vector2.ZERO:
			var gap: float = first.person.position.distance_to(game._rat.position)
			var way := -1.0 if gap < _reach.x else 1.0 if gap > _reach.y else 0.0
			if way != 0.0:
				fight.left = TURN
			_walk(way)
		return
	var next: String = ground._moves[0]
	if next.begins_with("death@"):
		# Dies half a second into its fight's next such phase ("death@eat", "death@charge"),
		# to see it fall from that drawing.
		if fight.phase != next.trim_prefix("death@"):
			_in_phase = INF
		elif _in_phase == INF:
			_in_phase = ground.age
		elif ground.age - _in_phase >= 0.5:
			first.person.infection.gain_cap = _cap
			first.person.infection._set_value(100.0)
			_took(next, fight.kind)
		return
	if fight.phase != "approach" or fight.rest > 0.0 or fight.left > TURN:
		return
	var move: String = ground._moves[0]
	if move.begins_with("walk="):
		fight.left = float(move.trim_prefix("walk="))
		_took(move, fight.kind)
		return
	match move:
		"bite":
			first.person.infection.apply_direct(3.0)
			fight.left = 0.6
			_took(move, fight.kind)
		"death":
			first.person.infection.gain_cap = _cap
			first.person.infection._set_value(100.0)
			_took(move, fight.kind)
		_:
			if move != "strike" and move not in moves(fight.kind.to_lower()):
				return  # Let the other kind take its turn.
			_asked = move
			if move == "eat":
				var meal: Node3D = game.crowd.drop_corpse(first.person.position)
				meal.position = first.person.position + first.person.position.direction_to(game._rat.position)
				fight.left = 0.3
				return
			fight.forced = "bite" if move == "jaws" else move
			_reach = RANGE.get(move, Vector2.ZERO)
			if _reach != Vector2.ZERO:
				fight.left = TURN


func _took(move: String, kind: String) -> void:
	ground._moves.remove_at(0)
	var frame := " frame=%d" % ground.recorder._n if ground.recorder else ""
	print("PLAYGROUND move=%s boss=%s age=%.3f%s" % [move, kind.to_lower(), ground.age, frame])


## The Lead Rat walks to the first one (1) or away from it (-1), as a player would; 0 stops it.
func _walk(way: float) -> void:
	if way == 0.0 and _reach == Vector2.ZERO:
		return
	var wish := Vector3.ZERO
	if way != 0.0:
		wish = (first.person.position - game._rat.position).normalized() * way
		if wish.is_zero_approx():
			wish = Vector3.RIGHT  # A charge can finish exactly on the Lead Rat.
	else:
		_reach = Vector2.ZERO
	for pair in [["move_right", wish.x], ["move_left", -wish.x], ["move_down", wish.z], ["move_up", -wish.z]]:
		if pair[1] > 0.0:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])
