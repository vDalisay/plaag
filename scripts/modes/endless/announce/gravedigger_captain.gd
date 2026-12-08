extends RefCounted
## The Gravedigger Captain's announcement until his own page is cut: a stand-in
## (stand_in.gd), the Executioner's head (his figure's stand-in) over rays of
## the hunter's ink, his name under it.

const Cutter := preload("res://scripts/modes/endless/announce/cutter.gd")
const StandIn := preload("res://scripts/modes/endless/announce/stand_in.gd")
const HEAD := "executioner"
const END := StandIn.END
const TEAR := StandIn.TEAR
const STILL := StandIn.STILL


static func draw(k: Cutter, t: float, f: int) -> void:
	StandIn.page(k, t, f, HEAD)


static func pieces(half: float) -> Array:
	return StandIn.pieces(half)


static func behind(t: float) -> int:
	return StandIn.behind(t)


static func away(i: int, t: float, half: float) -> Transform2D:
	return StandIn.away(i, t, half)
