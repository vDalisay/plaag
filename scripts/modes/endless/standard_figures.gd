extends "res://scripts/modes/endless/cut_figures.gd"
## The Standards over the Bands of the Watch and above (ADR 0017), carried by
## one of each Band, leaned back to the page like the archers' flags.

const Meshes := preload("res://scripts/modes/endless/standard_meshes.gd")
const LEAN := 0.40
const SIZE := 1.10
## Standards on the screen at once.
const SLOTS := 10


static var _mesh_cache := {}


static func clear_cache() -> void:
	_mesh_cache.clear()


func _ready() -> void:
	for tails in range(1, Meshes.TAILS_MAX + 1):
		for wave in 2:
			for torn: bool in [false, true]:
				var key := Meshes.key(tails, wave, torn)
				if not _mesh_cache.has(key):
					_mesh_cache[key] = Meshes.standard(self, tails, wave, torn)
				pool(key, _mesh_cache[key], SLOTS, true)


## One Standard at its bearer's `hand`. `torn` when the Colony could break the
## line now. It flutters at four drawings a second and leans with the walk.
func standard(hand: Vector3, tier: int, torn: bool, beat: int, walk := 0.0) -> void:
	var tails := Meshes.tails_for(tier)
	if tails <= 0:
		return
	var wave := (beat / 3) % 2
	var turn := Basis(Vector3.RIGHT, -LEAN) * Basis(Vector3.BACK, 0.06 * walk + (0.10 if torn else 0.0))
	place(Meshes.key(tails, wave, torn), Transform3D(turn.scaled(Vector3.ONE * SIZE), hand))
