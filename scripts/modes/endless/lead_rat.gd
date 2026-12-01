extends LeadRat

# Later Vigilance makes a landed strike more dangerous. Dodges still avoid it.
func hit(damage := 1.0) -> void:
	var director := get_tree().get_first_node_in_group("round_director") as RoundDirector
	var pressure := clampf(director.vigilance - 4, 0, 12) if director else 0.0
	super(damage * (1.0 + 0.65 * pressure))
