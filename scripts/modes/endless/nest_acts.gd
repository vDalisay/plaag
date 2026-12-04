## Opt-in proof that the Nest's ranks reach the run (--nest-acts, with the Endless
## probe's bot playing; give --nest=full or nothing). It reads what each upgrade
## changes once the run has begun, then waits for the first move hand, and prints
## one NEST_ACTS line to compare between the two.
extends Node

const GIVE_UP := 150.0

var game: Node
var _t := 0.0
var _read := {}
var _offered_at := -1.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_t += delta
	if _read.is_empty():
		var fx: Node = game.effects
		_read = {
			"ranks": game.Nest.ranks_bought(),
			"lead_max_health": game._rat.max_health,
			"lead_health+": fx.amount("lead_health"), "rat_speed+": fx.amount("rat_speed"), "bite_cooldown": fx.amount("bite_cooldown"),
			"quiet_bonus": fx.amount("quiet_bonus"), "birth": fx.amount("birth"), "pup_maturity": fx.amount("pup_maturity"),
			"rat_health": fx.amount("rat_health"), "feed_time": fx.amount("feed_time"), "pups_feed": fx.amount("pups_feed"),
			"breed_cooldown": fx.amount("breed_cooldown"),
			"start_adults": game._colony.start_adults, "adults_now": game._colony.adult_count,
			"rerolls": game.rerolls, "banishes": game.banishes, "gift_hand": game.requests.has("Gift") or game.current_offer == "Gift",
			"weapons_open": game.Nest.WEAPONS.filter(func(w: String) -> bool: return game.Nest.weapon_open(w)),
			"forms_closed": game.Nest.closed_forms().keys(), "perks_held": game.stacks.keys(),
		}
	var moves: RefCounted = game.rites.movement
	if _offered_at < 0.0 and moves.offered:
		_offered_at = game.director.elapsed
	if _offered_at >= 0.0 and game.picker.visible and not game.picker.offers.is_empty() and moves.MOVES.has(str(game.picker.offers[0].id)):
		_read["move_hand_at_s"] = snappedf(_offered_at, 0.1)
		_read["move_hand_cards"] = game.picker.offers.size()
		_finish()
	elif _t > GIVE_UP or game.director.has_ended():
		_read["move_hand_at_s"] = -1
		_finish()


func _finish() -> void:
	set_process(false)
	print("NEST_ACTS ", JSON.stringify(_read))
	get_tree().quit(0)
