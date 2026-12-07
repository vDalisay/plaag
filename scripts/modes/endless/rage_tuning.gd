extends Resource
## Rage's numbers (data/endless/rage.tres), read by rage.gd. The meter fills from
## kills and landed Bites, at most `fill_cap_per_second` (a crowd that dies at once
## fills it over a few seconds, and a late street cannot keep it full); from
## `min_fire` the Rage key fires it, and it burns down at `burn_per_second`.
## `start_fill`, `fill_mult`, `burn_mult` and `auto_fire` are the hooks for the
## Nest's later ranks ("start with some, fill it faster, burn it slower", "Rage
## that can fire itself when full").

## Meter (0..1) gained per kill by the Colony or the Lead Rat (Prey eaten count).
@export var fill_per_kill := 0.014
## Meter gained per Bite that lands (the Colony's and the Lead Rat's).
@export var fill_per_bite := 0.0005
## The most the meter rises in a second, before fill_mult.
@export var fill_cap_per_second := 0.022
## The least share of the meter the key fires.
@export var min_fire := 1.0 / 3.0
## Meter burnt per second while Rage burns, before burn_mult.
@export var burn_per_second := 0.1
## Enraged Adults: speed_factor, bite_chunk and bite_cooldown times these.
@export var speed_mult := 1.25
@export var bite_mult := 1.35
@export var cooldown_mult := 0.8
## Nest hooks.
@export var start_fill := 0.0
@export var fill_mult := 1.0
@export var burn_mult := 1.0
@export var auto_fire := false
