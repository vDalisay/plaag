## One printed leaf: its raster (pulled off the main thread), where it stands and
## what has been done to it. The picker poses it; picker_print.gdshader prints it.
extends Node2D

const Emblems := preload("res://scripts/modes/endless/picker_emblems.gd")
const PRINT := preload("res://shaders/ui/picker_print.gdshader")
## Finer than the screen, so a lifted leaf stays sharp.
const OVERSAMPLE := 1.12

var info := {}
var home := Vector2.ZERO        # the block's centre at rest
var lean := 0.0                 # its tilt at rest
var unit := 1.0                 # Control units per leaf unit
var delay := 0.0                # when it starts to rise
var strike := -1.0              # when the red block comes down (-1: printed already)
var struck := true
var landed := false
var lift := 0.0                 # 0..1 toward the focused pose
var left_at := -1.0             # when it began to leave
var how := ""                   # eaten, drop, sink, tear
var spin := 0.0

var _tex: ImageTexture
var _proof: ImageTexture
var _images: Array[Image] = [null, null]
var _task := -1


func _init() -> void:
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = PRINT
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## Starts pulling the print. `proof`: also pull the black block alone.
func pull(px: float, proof: bool) -> void:
	Emblems.prime(info.get("tab", Emblems.ring_label(info.perk)) + info.perk.title + info.get("summary", Emblems.short_text(info.perk)) + info.get("banner", info.awakens) + info.get("caption", ""))
	_task = WorkerThreadPool.add_task(_rasterise.bind(px * OVERSAMPLE, proof))


func _rasterise(px: float, proof: bool) -> void:
	_images[0] = Emblems.image(Emblems.leaf_svg(info), px)
	if proof:
		_images[1] = Emblems.image(Emblems.leaf_svg(info, true), px)


func ready_to_show() -> bool:
	return _task < 0 or Run.task_done(_task)


## Takes the finished raster (waiting for it if need be).
func collect() -> void:
	if _task < 0:
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _images[0] != null:
		_tex = ImageTexture.create_from_image(_images[0])
	if _images[1] != null:
		_proof = ImageTexture.create_from_image(_images[1])
	_images = [null, null]
	queue_redraw()


func stamp_red() -> void:
	struck = true
	queue_redraw()


func param(name_: String, value: Variant) -> void:
	(material as ShaderMaterial).set_shader_parameter(name_, value)


func bite(list: PackedVector3Array) -> void:
	var full := list.duplicate()
	full.resize(28)
	param("bites", full)
	param("bite_count", mini(28, list.size()))


## A copy that keeps one side of a rip.
func half(side: float) -> Node2D:
	var other: Node2D = get_script().new()
	other.info = info
	other.home = home
	other.lean = lean
	other.unit = unit
	other._tex = _tex
	other.landed = true
	other.lift = lift
	other.param("half_side", side)
	return other


func _draw() -> void:
	var tex := _tex if struck or _proof == null else _proof
	if tex != null:
		var box := Emblems.LEAF_BOX
		draw_texture_rect(tex, Rect2((box.position - Emblems.BLOCK * 0.5), box.size), false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
