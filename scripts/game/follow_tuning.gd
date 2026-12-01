## The Follow's feel: how the Colony streams along the Lead Rat's trail and
## pools round it when it stops. The Colony loads
## res://data/colony/follow_tuning.tres as its defaults; the F7 Follow tuner
## (dev builds) edits it live and can save it back there.
class_name FollowTuning
extends Resource

const DEFAULT_PATH := "res://data/colony/follow_tuning.tres"
## [property, min, max, step] for every knob, in tuner order.
const KNOBS := [
	["spacing", 0.25, 1.2, 0.01],
	["separation", 0.0, 80.0, 0.1],
	["alignment", 0.0, 1.0, 0.01],
	["cohesion", 0.3, 8.0, 0.05],
	["stream_width", 2.0, 24.0, 0.1],
	["stream_length", 2.0, 40.0, 0.5],
	["packing", 1.0, 4.0, 0.05],
	["acceleration", 4.0, 80.0, 0.5],
	["turn_rate", 1.0, 30.0, 0.1],
	["ripple", 0.0, 1.5, 0.01],
	["lookahead", 0.0, 1.0, 0.01],
	["pool_spacing", 0.5, 3.0, 0.01],
	["pool_churn", 0.0, 2.0, 0.01],
	["drain_speed", 0.5, 20.0, 0.1],
]

## Personal space, centre to centre (u). Also how tightly the stream packs.
@export_range(0.25, 1.2, 0.01) var spacing := 0.6
## How fast crowding rats push apart (share of the overlap resolved per second).
@export_range(0.0, 80.0, 0.1) var separation := 60.0
## How much a rat takes on its neighbours' run (0..1).
@export_range(0.0, 1.0, 0.01) var alignment := 0.35
## Pull back to its place in the stream or pool (per second).
@export_range(0.3, 8.0, 0.05) var cohesion := 2.5
## Width of the comet's head in open ground at 400 rats (u); grows with the
## square root of the Colony and tapers toward the tail. Alleys narrow it.
@export_range(2.0, 24.0, 0.1) var stream_width := 12.0
## Length of the comet at 400 rats (u); grows with the Colony^0.35. Past it
## the comet packs denser (up to `packing`) instead of stretching.
@export_range(2.0, 40.0, 0.5) var stream_length := 8.0
## How densely the running stream may pack (times its spacing allows) before
## it grows longer instead. Above 1, rats climb over each other.
@export_range(1.0, 4.0, 0.05) var packing := 3.0
## Top acceleration of a follower (u/s²): its momentum.
@export_range(4.0, 80.0, 0.5) var acceleration := 24.0
## Top turn rate of a follower's run (rad/s).
@export_range(1.0, 30.0, 0.1) var turn_rate := 8.0
## Seconds a Lead Rat turn takes to ripple down the head of the stream.
@export_range(0.0, 1.5, 0.01) var ripple := 0.45
## Seconds ahead of the Lead Rat the front of the stream aims.
@export_range(0.0, 1.0, 0.01) var lookahead := 0.3
## Pool area per rat, as a multiple of spacing².
@export_range(0.5, 3.0, 0.01) var pool_spacing := 1.4
## How fast the pool slowly stirs (u/s).
@export_range(0.0, 2.0, 0.01) var pool_churn := 0.3
## How fast the stream keeps flowing into the pool after a stop (u/s).
@export_range(0.5, 20.0, 0.1) var drain_speed := 7.0


## The knobs as ColonySim.configure() keys.
func to_params() -> Dictionary:
	var out := {}
	for knob: Array in KNOBS:
		out["follow_" + knob[0]] = get(knob[0])
	return out


## Copies every knob from `other`.
func copy_from(other: FollowTuning) -> void:
	for knob: Array in KNOBS:
		set(knob[0], other.get(knob[0]))
