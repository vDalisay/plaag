extends Resource

@export var candle_seconds := 75.0
@export var end_reasons := PackedStringArray(["timer", "lead_rat_died", "exterminator_beaten"])
@export var calm_interval := 5.2
@export var hunting_interval := 1.0
@export var full_vigilance := 2.0
@export var minute_intervals := PackedFloat32Array()
@export var minute_types := PackedStringArray()
@export var outcry_deaths := 0
@export var exterminator_period := 0.0
@export_dir var upgrades_dir := "res://data/upgrades/"
@export_file("*.tscn") var tree_scene := "res://scenes/ui/upgrade_tree.tscn"
@export_file("*.tscn") var round_scene := "res://scenes/game/district.tscn"
