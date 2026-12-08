## The King's signet carried (church/signet.gd), marked under the Colony's count at
## the top left, beside Rage's block: the stamp "signet" (Woodcut.STAMPS), a heavy
## ring with the gallows cut on its bezel; when it is taken it prints a little larger
## for a beat. Added by round.gd with HUD.add_mode_control().
extends Control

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
	Woodcut.draw(self, "signet", AT - Woodcut.size("signet") * 0.5 * s, s)
