## How an Endless run is set up (data/endless/config.tres, read through Run.config).
extends Resource

## Reasons a run may end with (RoundDirector.end_round ignores any other).
@export var end_reasons := PackedStringArray(["lead_rat_died", "archangel_beaten", "area_beaten"])
## Seconds between spawns, one entry per minute of the run (the last holds).
@export var minute_intervals := PackedFloat32Array()
## Townsfolk types (data/townsfolk/<id>.tres) the street may spawn: one more
## joins each minute.
@export var minute_types := PackedStringArray()
## Seconds between Exterminators (the unseen wait; the announcement tells of one).
@export var exterminator_period := 240.0
@export_file("*.tscn") var round_scene := "res://scenes/modes/endless/round.tscn"
@export_file("*.tscn") var nest_scene := "res://scenes/nest.tscn"