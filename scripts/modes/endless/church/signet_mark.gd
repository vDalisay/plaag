## The King's signet carried (church/signet.gd), marked under the Colony's count at
## the top left, beside Rage's block. Stand-in until it is cut (FORSWORN.md, to be
## drawn): a black ring with a bone rim and a red bezel; when it is taken it prints
## a little larger for a beat. Added by round.gd with HUD.add_mode_control().
extends Control

const EnemyInk := preload("res://scripts/style/enemy_ink.gd")
## Its middle, in HUD units (720 lines), beside Rage's block (rage_mark.gd AT).
const AT := Vector2(150, 258)
const R := 12.0
const POP := 0.45

var signet: Node = null
var _pop := 99.0
var _was := false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)


func taken() -> void:
	_pop = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	var on := signet != null and is_instance_valid(signet) and bool(signet.get("carried"))
	if on != _was or _pop < POP:
		_pop += delta
		queue_redraw()
	_was = on


func _draw() -> void:
	if not _was:
		return
	var s := 1.0 if _pop >= POP or UiKit.reduce_motion() else 1.25
	draw_circle(AT, (R + 2.0) * s, Woodcut.BONE_COLOR)
	draw_circle(AT, R * s, Woodcut.INK_COLOR)
	draw_circle(AT, R * 0.55 * s, Woodcut.BONE_COLOR)
	draw_circle(AT, R * 0.4 * s, Woodcut.INK_COLOR)
	draw_circle(AT + Vector2(0.0, -R * 0.95) * s, R * 0.38 * s, Woodcut.INK_COLOR)
	draw_circle(AT + Vector2(0.0, -R * 0.95) * s, R * 0.28 * s, EnemyInk.mark())
