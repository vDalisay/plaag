## Rage (Endless; GLOSSARY): the Colony's own meter. Kills and landed Bites fill it;
## with a third of it or more the Rage key (`rage`: Q, LB) enrages the Colony, and
## until the meter has burnt down every Adult runs faster, Bites harder and Bites
## again sooner (Colony._sync_params reads mult()). Surge stays free and unchanged.
## It does not fill while it burns. Numbers: data/endless/rage.tres (rage_tuning.gd).
## The red period: the Adults' cuts and eyes print red (colony_cut.gdshaderinc
## `rage`, set through the Endless Colony's print_rage()), struck in with two
## drawings of ink and red exchanged. The HUD mark is rage_mark.gd. The sound is the
## hunters' pipe (bosses/music.gd) pitched down: no Rage cue of its own exists yet.
## Owned by the Round (round.gd), which hands it to the Colony and the HUD.
extends Node

signal rage_started
signal rage_ended

const TUNING := preload("res://data/endless/rage.tres")
const Music := preload("res://scripts/modes/endless/bosses/music.gd")
const Nest := preload("res://scripts/modes/endless/nest_upgrades.gd")
## The strike: drawings (twelve a second) in which the Adults print exchanged.
const STRIKE_DRAWINGS := 2
## The burn's pipe at a full meter and at an empty one, in dB.
const BURN_LOUD := -13.0
const BURN_SOFT := -24.0

var tuning: Resource = TUNING
## The meter, 0..1.
var level := 0.0
## Rage is burning.
var active := false
## The key would fire it now.
var can_fire := false
## Run totals (the probe's rage_fired, rage_seconds, rage_peak).
var fired := 0
var seconds := 0.0
var peak := 0.0
## Earned and not yet shown: it flows in at most fill_cap_per_second.
var pending := 0.0
## Seconds since the last Rage started, and since it ended (for the marks).
var since_start := 99.0
var since_end := 99.0
## Seconds the meter took from empty to full, each time (for tuning).
var fill_times: Array = []
## Kills and Bites counted so far (for tuning).
var kills_seen := 0
var bites_seen := 0

var game: Node = null
var _kills := 0
var _bites := 0
var _lead_bites := 0
var _rage_at := -1.0
var _down := false
var _warmed := 0
var _empty_at := 0.0
var _printed := -1.0
var _start_voice: AudioStreamPlayer
var _start_low: AudioStreamPlayer
var _burn_voice: AudioStreamPlayer


func _ready() -> void:
	add_to_group("rage")


## `owner_round`: the Endless Round (its director, prey, _colony and _rat).
func setup(owner_round: Node) -> void:
	game = owner_round
	level = start_fill()
	peak = level
	_kills = _kill_count()
	_bites = _bite_count()
	var colony: Node = game.get("_colony")
	if colony != null:
		colony.set("rage", self)
	var lead: Node = game.get("_rat")
	var bite: Variant = lead.get("_bite") if lead != null else null
	if bite is Node and (bite as Node).has_signal("bit"):
		(bite as Node).connect("bit", _on_lead_bit)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--rage-at="):
			_rage_at = float(a.trim_prefix("--rage-at="))
	_start_voice = _voice()
	_start_low = _voice()
	_burn_voice = _voice()
	_refresh()


func _voice() -> AudioStreamPlayer:
	var v := AudioStreamPlayer.new()
	add_child(v)
	return v


func _on_lead_bit(_target: Node3D) -> void:
	_lead_bites += 1


func _kill_count() -> int:
	var n := 0
	var d: Node = game.get("director") if game != null else null
	if d != null:
		n += int(d.get("dead_count"))
	var p: Node = game.get("prey") if game != null else null
	if p != null:
		n += int(p.get("eaten"))
	return n


func _bite_count() -> int:
	var colony: Node = game.get("_colony") if game != null else null
	return _lead_bites + (int(colony.get("bites_landed")) if colony != null else 0)


func elapsed() -> float:
	var d: Node = game.get("director") if game != null else null
	return float(d.get("elapsed")) if d != null else 0.0


func _ended() -> bool:
	var d: Node = game.get("director") if game != null else null
	return d == null or bool(d.call("has_ended"))


## Rage's multiplier for "speed", "bite" or "cooldown"; 1.0 when not burning.
func mult(key: String) -> float:
	if not active:
		return 1.0
	match key:
		"speed":
			return float(tuning.get("speed_mult"))
		"bite":
			return float(tuning.get("bite_mult"))
		"cooldown":
			return float(tuning.get("cooldown_mult"))
	return 1.0


func min_fire() -> float:
	return float(tuning.get("min_fire"))


## Effective Rage tuning with the Nest's Starting / Quick / Long / Auto-Rage;
## at rank 0 each matches `tuning` unchanged.
func start_fill() -> float:
	return clampf(float(tuning.get("start_fill")) + Nest.boost("rage_start"), 0.0, 1.0)


func fill_mult() -> float:
	return float(tuning.get("fill_mult")) * (1.0 + Nest.boost("rage_fill"))


func burn_mult() -> float:
	return maxf(0.1, float(tuning.get("burn_mult")) * (1.0 - Nest.boost("rage_burn")))


func auto_fire_enabled() -> bool:
	return bool(tuning.get("auto_fire")) or Nest.rank("rage_auto") > 0


## Starts Rage if the meter holds enough; true when it did.
func fire() -> bool:
	if active or level < min_fire() - 0.0001 or game == null or _ended():
		return false
	active = true
	fired += 1
	pending = 0.0
	since_start = 0.0
	peak = maxf(peak, level)
	print("RAGE_START t=%.1f level=%.2f" % [elapsed(), level])
	_sound_start()
	_refresh()
	rage_started.emit()
	return true


func _end() -> void:
	active = false
	level = 0.0
	since_end = 0.0
	_empty_at = elapsed()
	print("RAGE_END t=%.1f" % elapsed())
	_burn_voice.stop()
	_refresh()
	rage_ended.emit()


func _process(delta: float) -> void:
	if game == null or get_tree().paused:
		return
	since_start += delta
	since_end += delta
	if _ended():
		if active:
			_end()
		return
	# The key's own edge: a press made after this node ran in a frame (the probe's,
	# the checks') is still seen in the next.
	var down := Input.is_action_pressed("rage")
	var pressed := down and not _down
	_down = down
	var kills := _kill_count()
	var bites := _bite_count()
	var new_kills := maxi(0, kills - _kills)
	var new_bites := maxi(0, bites - _bites)
	_kills = kills
	_bites = bites
	kills_seen += new_kills
	bites_seen += new_bites
	if active:
		seconds += delta
		level -= float(tuning.get("burn_per_second")) * burn_mult() * delta
		_burn_voice.volume_db = lerpf(BURN_SOFT, BURN_LOUD, clampf(level, 0.0, 1.0))
		if level <= 0.0:
			_end()
	else:
		var fill_scale := fill_mult()
		var gained := (new_kills * float(tuning.get("fill_per_kill")) + new_bites * float(tuning.get("fill_per_bite"))) * fill_scale
		pending = minf(pending + gained, maxf(0.0, 1.0 - level))
		var flow := minf(pending, float(tuning.get("fill_cap_per_second")) * fill_scale * delta)
		var was_full := level >= 1.0
		level = minf(1.0, level + flow)
		pending -= flow
		if level >= 1.0 and not was_full:
			fill_times.append(snappedf(elapsed() - _empty_at, 0.1))
			print("RAGE_FULL t=%.1f after=%.1f kills=%d bites=%d" % [elapsed(), elapsed() - _empty_at, kills_seen, bites_seen])
		peak = maxf(peak, level)
		if level >= min_fire() * 0.5:
			_warm_sound()
		if _rage_at >= 0.0 and elapsed() >= _rage_at:
			_rage_at = -1.0
			level = 1.0
			pending = 0.0
			fire()
		elif pressed:
			fire()
		elif auto_fire_enabled() and level >= 1.0:
			fire()
	_refresh()


func _refresh() -> void:
	can_fire = not active and level >= min_fire() - 0.0001 and game != null and not _ended()
	_print_colony()


## The red period on the Adults: 2 for the strike's drawings, 1 while it burns.
func print_value() -> float:
	if not active:
		return 0.0
	var calm := UiKit.reduce_motion()
	if not calm and since_start < STRIKE_DRAWINGS / 12.0:
		return 2.0
	return 1.0


func _print_colony() -> void:
	var v := print_value()
	if is_equal_approx(v, _printed):
		return
	_printed = v
	var colony: Node = game.get("_colony") if game != null else null
	if colony != null and colony.has_method("print_rage"):
		colony.call("print_rage", v)


# -------------------------------------------------------------------------- sound
## The pipe's phrases are cut sample by sample in GDScript (tens of ms each): one a
## frame, once the meter is half way to firing, so the start never waits on them.
func _warm_sound() -> void:
	if _warmed >= 3:
		return
	Music.phrase(_warmed == 1, _warmed == 0)
	_warmed += 1


## The start: the hunters' rising pipe an octave down, the catcher's whistle a
## fifth under it. The burn: the falling pipe slowed to a growl, looped, fading with
## the meter. No new audio (see the handover's "Sound needed").
func _sound_start() -> void:
	while _warmed < 3:
		_warm_sound()
	_start_voice.stream = Music.phrase(false, true)
	_start_voice.pitch_scale = 0.5
	_start_voice.volume_db = -5.0
	_start_voice.play()
	_start_low.stream = Music.phrase(true, false)
	_start_low.pitch_scale = 0.66
	_start_low.volume_db = -9.0
	_start_low.play()
	var burn := Music.phrase(false, false).duplicate() as AudioStreamWAV
	burn.loop_mode = AudioStreamWAV.LOOP_FORWARD
	burn.loop_begin = 0
	burn.loop_end = int(burn.data.size() * 0.5)
	_burn_voice.stream = burn
	_burn_voice.pitch_scale = 0.36
	_burn_voice.volume_db = BURN_LOUD
	_burn_voice.play()
