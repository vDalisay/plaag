## The Endless town's definition (data/districts/slums.tres): which hunter the
## Spawner sends next. Endless copies it per run and sets exterminator_scene
## from its hunt order (scripts/modes/endless/round.gd). The name is a leftover
## of the removed Candle game's Districts (docs/adr/0007).
class_name DistrictDef
extends Resource

@export var id := "slums"
## The hunter scene the Spawner sends next (Endless sets it).
@export var exterminator_scene: PackedScene


## The hunter scene, or null when none is set.
func exterminator_packed() -> PackedScene:
	return exterminator_scene
