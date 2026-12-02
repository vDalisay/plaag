extends LeadRat

var incoming_damage_scale := 1.0

## How much of a Lead Rat it is yet, 0..1.
func grow(share: float) -> void:
	_model.root.scale = Vector3.ONE * (visual_scale / MODEL_SCALE) * lerpf(0.74, 1.0, share)

# Later Vigilance makes a landed strike more dangerous. Dodges still avoid it.
func hit(damage := 1.0) -> void:
	var director := get_tree().get_first_node_in_group("round_director") as RoundDirector
	var pressure := clampf(director.vigilance - 4, 0, 12) if director else 0.0
	super(damage * (1.0 + 0.65 * pressure) * incoming_damage_scale)
	# Endless has no Hide. The shared bot otherwise suppresses Surge after a low-health hit.
	if bot_mode:
		_bot_want_hide = false
