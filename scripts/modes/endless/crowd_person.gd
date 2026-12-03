extends Node3D
## One of the Crowd: a place, an Infection and what they are doing. The Crowd
## moves and draws them all, and calls the same node back for someone new.

const CrowdInfection := preload("res://scripts/modes/endless/crowd_infection.gd")
## MARCH in a column, MILL in a market, PANIC away, CHARGE at rats, STRIKE with a
## telegraph, SWING at followers, JAB at the Lead Rat by touch, REEL from a Surge,
## ALARM seeing a neighbour run, ARM picking something up, SHELTER running for a
## door, STEP through one, ESCORT round an Exterminator, POST where their Band's
## host puts them (archers, an engine's crew).
enum { AWAY, MARCH, MILL, PANIC, CHARGE, STRIKE, SWING, JAB, REEL, ALARM, ARM, SHELTER, STEP, ESCORT, POST }
## What someone hostile is after.
enum { NOTHING, RATS, LEAD, LINE, FLANK }

var infection := CrowdInfection.new()
var order := 0
var role := ""
var prop := ""
var band: RefCounted
var state := AWAY
var task := NOTHING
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
var touch_left := 0.0           # until they can hurt the Lead Rat by touch again
var spot := Vector3.ZERO
var aim := Vector3.ZERO         # what they swing at
var side := 1.0                 # which way they go round things
var field_left := 0.0           # following the streets instead of a straight line
var mark := Vector3.ZERO        # where they last made headway
var still := 0.0                # since then, wanting to move
var tries := 0
var detour := Vector3.ZERO
var detour_left := 0.0
var warned := 0.0               # shout mark left
var door: House                 # on their way in or out
var inward := false
var hidden_left := 0.0          # indoors until
var flight := 0.0               # thrown: how long they are in the air
var flown := 0.0                # and since when (the Crowd's clock)
var bitten_at := -10.0          # when their Infection began
var perch := Vector3.ZERO       # drawn so far from where they are: on a roof


func _init() -> void:
	infection.name = "Infection"
	add_child(infection)


func hostile() -> bool:
	return task != NOTHING
