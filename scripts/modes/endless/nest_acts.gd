## Opt-in proof that the Nest's boosts reach the run (--nest-acts, with the Endless
## probe's bot playing; give --nest=full or nothing). It reads what each boost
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
		var lead: Node3D = game._rat
		_read = {
			"ranks": game.Nest.ranks_bought(),
			"lead_max_health": lead.max_health, "lead_max_speed": lead.max_speed,
			"armour": lead.armour, "revivals": lead.revivals, "recovery_every": fx.recovery,
			"might": fx.might, "area": fx.widen, "cooldown": fx.cool, "duration": fx.lasting, "amount": fx.more,
			"miasma_might": lead.miasma_might, "miasma_area": lead.miasma_widen,
			# Curse: Vigilance's pace under the Vigilance director, the Crowd's own factor under --old-clocks.
			"magnet": game.motes.magnet, "curse": game.crowd.curse if game.director.old_clocks else game.director.pace, "blight_gain": game.blight_gain(),
			"luck": game.Nest.boost("luck"), "greed": game.Nest.boost("greed"),
			"rerolls": game.rerolls, "skips": game.skips, "banishes": game.banishes,
			"wide_hand": int(game.Nest.boost("wide_hand")), "grasp": game.Nest.rank("grasp"), "picks_per_hand": game.picks_per_hand(),
			"arsenal_all": game.Arsenal.all_open, "arsenal_open": game.Arsenal.open_count(), "lock": game.Nest.rank("lock"),
			"lean": game.Nest.chosen_lean(), "first_hand_at": game.next_hand,
			"rage_start": game.rage.level, "rage_fill": game.rage.fill_mult(),
			"rage_burn": game.rage.burn_mult(), "rage_auto": game.rage.auto_fire_enabled(),
			"running_feed": lead.feed_on_touch, "fetch": game.Nest.boost("fetch"),
			"start_adults": game._colony.start_adults, "perks_held": game.stacks.keys(),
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
