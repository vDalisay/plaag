## Opt-in film of the colour draining (--drain-film, with the Endless probe's bot
## playing): a picture as the dead (people and Prey) reach 0, 12, 25, 37 and 50,
## each once the drain has caught up with the toll, and a check that the drain
## never goes back. Pictures go to PLAAG_TEST_ROOT, numbers to the log.
extends Node

const MARKS := [0, 12, 25, 37, 50]
const GIVE_UP := 300.0

var game: Node
var _next := 0
var _t := 0.0
var _busy := false
var _last := 0.0
var _back := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	_t += delta
	var shown: float = game.ink_drain
	if shown < _last - 0.0001:
		_back = true
	_last = shown
	if _busy or _t < 3.0 or _next >= MARKS.size():
		return
	if _t > GIVE_UP:
		print("DRAIN_FILM ok=false (the toll did not reach %d)" % MARKS[_next])
		get_tree().quit(1)
		return
	var mark: int = MARKS[_next]
	var dead: int = game.deaths()
	if dead >= mark and shown >= minf(1.0, mark / game.INK_DEATHS) - 0.001:
		_busy = true
		await RenderingServer.frame_post_draw
		var picture := get_viewport().get_texture().get_image()
		picture.save_jpg(OS.get_environment("PLAAG_TEST_ROOT").path_join("drain_%02d.jpg" % mark), 0.9)
		print("DRAIN_FILM mark=%d dead=%d people=%d prey=%d drain=%.3f t=%.1f" % [mark, game.deaths(), game.director.dead_count, game.prey.eaten, game.ink_drain, _t])
		_next += 1
		_busy = false
		if _next >= MARKS.size():
			# A while longer at full: it must stay there.
			await get_tree().create_timer(3.0, true, false, true).timeout
			var ok: bool = not _back and game.ink_drain >= 1.0
			print("DRAIN_FILM ok=", ok, " never_back=", not _back, " end=", game.ink_drain)
			get_tree().quit(0 if ok else 1)
			set_process(false)
