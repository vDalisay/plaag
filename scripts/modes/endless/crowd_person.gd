extends Node3D
## One of the Crowd: a place, an Infection and what they are doing. The Crowd
## moves and draws them all, and calls the same node back for someone new.

const CrowdInfection := preload("res://scripts/modes/endless/crowd_infection.gd")
enum { AWAY, MARCH, MILL, PANIC, CHARGE, STRIKE }

var infection := CrowdInfection.new()
var order := 0
var role := ""
var prop := ""
var band: RefCounted
var state := AWAY
var slot := Vector2.ZERO
var velocity := Vector3.ZERO
var yaw := 0.0
var size := 1.0
## Something has hold of them: it moves them, and they are drawn where it says.
var held := false
var held_pose := -1             # below zero the holder draws them itself
var held_xf := Transform3D.IDENTITY
var seed_value := 0.0
var wait := 0.0                 # left of what they are doing
var cooldown := 0.0
var spot := Vector3.ZERO


func _init() -> void:
	infection.name = "Infection"
	add_child(infection)
