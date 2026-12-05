## The Hourglass Find: the town holds still for a while. One static clock that
## whoever the town is made of reads (townsfolk, the Crowd and its Bands, Archers
## and engines, Elites, Exterminators, the Church). finds.gd starts it, runs it
## down while the Round is live and clears it when the Round goes; nothing else
## writes it. The Colony, the Lead Rat and Prey never read it.
## Who must not be held is decided by the reader: a Ward, an entrance or a
## death, a Church tell and the Archangel run on.
extends RefCounted

const SECONDS := 5.0
## The Church is held for less: its fights are scripted in phases.
const CHURCH_SECONDS := 2.5

static var left := 0.0
static var since := 0.0


static func start() -> void:
	left = SECONDS
	since = 0.0


static func step(delta: float) -> void:
	if left > 0.0:
		left = maxf(0.0, left - delta)
		since += delta


static func stop() -> void:
	left = 0.0
	since = 0.0


static func held() -> bool:
	return left > 0.0


static func church_held() -> bool:
	return left > 0.0 and since < CHURCH_SECONDS
