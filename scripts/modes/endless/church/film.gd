extends RefCounted
## Opt-in probe film. Take the first readable exposure of each action, including
## modal pages whose clock keeps running while the Round clock is stopped.
const STATES := {
	"reliquary": ["procession", "doors", "blaze", "shut"],
	"inquisitor": ["stalk", "cross", "cast", "haul", "broken-chain", "prayer", "reel"],
	"bell": ["cart", "warning", "toll", "replacement"],
	"archangel": ["descent", "hover", "windup", "sweep", "raise", "strike", "rain", "recall", "wheel-warning", "wheel", "judgement-warning", "judgement", "opening", "choir", "death"],
}
var seen := {}
var last := ""
var since := 0.0
var end_exposed := false

func frame(probe: Node, game: Node) -> void:
	var church: Node = game.church
	var page: Control = church.page
	if page.visible and page.age > (1.7 if page.modal else 0.7):
		_take(probe, page.kind + "-plate")
	if game.director.has_ended():
		var results: ResultsPanel = game.get_node("HUD")._results
		if results.is_visible_in_tree() and not results.is_tallying():
			_take(probe, "end-page")
		return
	if game.picker.visible or game.awakening.playing() or game.announce.playing() or page.modal:
		return
	if not church.going.is_empty():
		var foe: Node = church.going[-1]
		var kind: String = foe.get_script().resource_path.get_file().get_basename()
		for t: float in ([0.35, 1.65, 3.65, 4.65] if kind == "archangel" else [0.5, 1.45, 2.7]):
			if foe.clock >= t:
				_take(probe, "%s-fall-%.2f" % [kind, t])
	if church.active.is_empty():
		return
	var kind: String = church.active.keys()[0]
	var foe: Node = church.active[kind]
	var action: String = STATES[kind][foe.state]
	var key := kind + "-" + action
	if kind == "archangel" and action == "opening":
		key += str(foe.phase + 1)
	if last != key:
		since = foe.clock
		last = key
	if kind == "bell" and action == "toll" and foe.left < 0.8:
		_take(probe, "bell-hanging")
	var wait := 3.25 if action == "descent" else 1.85 if action == "rain" else 0.35
	if action in ["procession", "cart", "stalk"] and foe.position.distance_to(game._rat.position) > 9:
		return
	if foe.clock - since >= wait:
		_take(probe, key)

func _take(probe: Node, key: String) -> void:
	if not seen.has(key):
		seen[key] = true
		await probe._expose(key)
		if key == "end-page":
			end_exposed = true
