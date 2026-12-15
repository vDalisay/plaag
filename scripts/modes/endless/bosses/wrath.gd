extends "res://scripts/modes/endless/bosses/hunt.gd"
## A Patron uses the Exterminator's body, pursuit, Infection and danger marks.
## Only the marked blow hurts the Colony. Never tick a friendly attack here.
const Cast := preload("res://scripts/modes/endless/bosses/ward_cast.gd")
const Lane := preload("res://scripts/modes/endless/bosses/charge_lane.gd")
const Titan := preload("res://scripts/modes/endless/titan.gd")
const Glutton := preload("res://scripts/modes/endless/glutton.gd")
const Bubo := preload("res://scripts/modes/endless/great_bubo.gd")
const Limb := preload("res://scripts/modes/endless/great_limb.gd")
const Beasts := preload("res://scripts/modes/endless/beast_figures.gd")
const Wyrm := preload("res://scripts/modes/endless/bone_wyrm.gd")
const Rider := preload("res://scripts/modes/endless/pale_rider.gd")
const BossFigure := preload("res://scripts/modes/endless/bosses/figure.gd")
const Layers := preload("res://scripts/vfx/vfx_layers.gd")
const WRATH_MULT := 1.25
const DAMAGE := 1.35 * WRATH_MULT # Lead Rat.hit applies Area and Vigilance
const WIDTH := {"rat_wheel": 2.45, "great_crow": 3.0, "tide": 3.5, "drowned": 1.65, "danse": 2.65, "rat_king": 5.8,
	"wyrm": 1.2, "rider": Rider.HALF}
const POUNCE := Glutton.Poses.MOVES.pounce
const SLAM := (Limb.REAR_UP + Limb.REAR_HOLD + Limb.FALL) * Limb.FRAME

var arms: Node
var start: Vector3
var finish: Vector3
var body: Titan
var maw: Glutton
var slam: Slam
# The existing Maw King reads these from the body it stands on.
var bulk := 2.8
var is_feeding := false
var _knock_left := 0.0
## The enemy's one badge on a god turned against the Colony: the bosses' star in
## the enemy's ink, standing over the form, struck larger as each blow begins.
var _badge := MeshInstance3D.new()
var _badge_from := -100
## How high over its feet the star stands, by form (metres).
const BADGE_PX := 56.0            # steady, at 1080p: the star's long arm across, about 60 px
const BADGE_SPAN := 0.8           # metres the star reads across at scale one (figure.gd _star), as filmed
const BADGE_HIGH := {"great_crow": 4.5, "tide": 3.0, "drowned": 4.0, "rat_king": 3.5, "wyrm": 3.2, "rider": 5.4}
## A bite throws it back for four drawings, as the Lead Rat's own flinch (lead_rat.gd).
const FLINCH := [1.0, 0.8, 0.45, 0.15]
const FLINCH_AGAIN := 0.47
## How far a bite throws each form back along its heading, in metres (its weight's worth).
const FLINCH_BACK := {"great_crow": 0.55, "tide": 0.7, "danse": 0.5, "rat_wheel": 0.45, "rat_king": 0.4, "wyrm": 0.6, "rider": 0.6}
## Hostile, the Rider and the Great Crow are drawn to the reach of their lanes, not
## at the size the player's own walk beside the Lead Rat (beast_figures.gd 1.3).
const RIDER_SIZE := 1.62
## The Wyrm as the Rider (1.62 against his 1.3): its fire leaves the larger jaws.
const WYRM_SIZE := 1.25
const CROW_SPAN := 7.4
## The Wheel rolls by the ground it covers (metres a turn), and winds back in its tell.
const WHEEL_TURN := 6.1
## The Drowned God's own limb, the king's girth, and how long it lies where it fell.
const LIMB_GIRTH := 1.12
const LIMB_LIE := 12
## Whoever draws Wrath keeps calling show_form through its fall when this is set (the
## playground's films; the Round once it keeps a dying Wrath drawn, wrath.md). Until
## then the Round releases the form as it dies, as before.
var falls := false
var _struck_at := -100.0
var _roll := 0.0
var _rolled_from := Vector3.INF
var _over := 0.0
var _over_from := 0.0


## Let the Drowned God's limb run its own rise, hang, slam and recovery.
## The hunt resolves its one hit at the strike drawing, without aftershocks.
class Slam extends RefCounted:
	var limb := Limb.new()

	func broke_out(_arm) -> void:
		pass

	func struck(_arm) -> void:
		pass

	func shook(_arm, _beat) -> void:
		pass


func _build() -> void:
	arms = get_parent().effects.arms
	_badge.mesh = BossFigure._star()
	var badge_ink: StandardMaterial3D = _badge.mesh.surface_get_material(0).duplicate()
	badge_ink.billboard_keep_scale = true    # a billboard drops the node's scale otherwise
	# Printed after the page pass, over the finished picture, as the danger marks are
	# (vfx_layers.gd): an opaque star under the page would be printed over as paper.
	badge_ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	badge_ink.render_priority = Layers.TELEGRAPH + 1    # over its own danger mark, as the bosses' glint is
	_badge.material_override = badge_ink
	_badge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_badge.top_level = true
	_badge.visible = false
	add_child(_badge)
	arms.active = true
	colony = arms.effects.colony
	aim(arms.lead.position)
	action = "entrance"
	match kind:
		"great_crow", "tide":
			body = arms.prepare_form(kind)
			if kind == "great_crow":
				body.god.foe = true
		"great_bubo", "danse":
			body = Titan.new()
			add_child(body)
			body.setup(arms)
			if kind == "great_bubo":
				body.body = Bubo.new(body, false)
		"maw":
			maw = Glutton.new(arms, self)
		"drowned":
			slam = Slam.new()
			slam.limb.owner = slam
			slam.limb.lying = LIMB_LIE
			slam.limb.rise(arms.limbs, position, atan2(heading.x, heading.z), LIMB_GIRTH, 10.0)


func _tower() -> void:
	crown = 5.0
	infection.ward_left = duration
	raid.setup(get_parent(), self, kind, infection, get_parent().hunts + 1)
	# No Exterminator-specific Ward puzzle. Scaling the rate cap scales time
	# to 100% by the same factor at every Bite rate, even at saturation.
	infection.ward_at.clear()
	raid.pace /= WRATH_MULT
	raid.tune()


func advance(lead: Node3D) -> void:
	match action:
		"entrance", "rest":
			enter("walk", 0.35)
		"walk":
			aim(lead.global_position)
			var reach := 3.6 if kind == "great_bubo" else 9.0
			if flat_dist(position, focus) > reach or not _clear(position, focus):
				enter("walk", 0.18)
				return
			start = flat(position)
			finish = focus
			beat_count += 1
			if kind == "maw":
				enter("pounce", 1.2)
				circle(focus, 2.65)
			elif kind == "great_bubo":
				enter("burst", 1.35)
				circle(start, 5.0 * body.body.size())
			else:
				_warn_lane()
		"pounce", "burst":
			if kind == "maw":
				position = finish
			else:
				Vfx.play(get_tree(), &"endless_rupture", start, Vector3.ZERO, zone.danger_radius)
			Impact.boom(colony, zone.danger_center, zone.danger_radius, zone.danger_radius, 8.0, DAMAGE, -1, true, "impact", self)
			enter("rest", 1.75, true)
		"warn":
			if kind == "drowned":
				(zone as Lane).cross_front(self, lead, start, finish, DAMAGE, title)
				Impact.land(lead, focus, 0.30)
				enter("rest", 1.75, true)
			else:
				var run := 0.72
				if kind == "rat_wheel":
					run = start.distance_to(finish) / 13.0
				elif kind == "great_crow":
					run = body.god._dive_dur
				elif kind == "rat_king":
					run = arms.giants.SPIN
				elif kind == "wyrm":
					run = Wyrm.GOUT / 12.0
				elif kind == "rider":
					run = start.distance_to(finish) / Rider.SPEED
				enter("rush", run, false, true)
		"rush":
			Impact.land(lead, finish, 0.28, heading)
			enter("rest", 1.75, true)


func _warn_lane() -> void:
	# Leave room beyond the Lead Rat to dodge a charge, stopping at a wall.
	for i in 8:
		var next := finish + heading * 0.5
		if not _clear(start, next):
			break
		finish = next
	if start.distance_to(finish) < 0.1:
		enter("walk", 0.25)
		return
	enter("warn", SLAM if kind == "drowned" else 1.35)
	var lane := Lane.new()
	lane.start = start
	lane.finish = finish
	lane.direction = heading
	lane.mark(self, WIDTH[kind], duration)
	zone = lane
	if slam and slam.limb.limb:
		slam.limb.limb.root = start
		slam.limb.limb.length = start.distance_to(finish) / 0.92
		slam.limb.slam(zone.global_rotation.y)


func during(delta: float, lead: Node3D) -> void:
	if slam and slam.limb.limb:
		slam.limb.limb.root = position
		slam.limb.tick(delta, age)
	if maw:
		maw.face = heading
		maw.strides += velocity.length() * delta / maw.stride()
		var frame := -1
		if action == "pounce":
			frame = POUNCE.strike - ceili((remaining - delta) / Glutton.FRAME)
			if frame < 1:
				# The long hold before the crouch boils: the haunches wiggle, more and more.
				frame = [0, 0, 1, 2, 1, 2, 3, 2, 3, 2][mini(floori((duration - remaining) * 12.0), 9)]
			var air: Array = POUNCE.air
			var leap: float = (remaining - delta) / (Glutton.FRAME * (air[1] - air[0]))
			position = start.lerp(finish, clampf(1.0 - leap, 0.0, 1.0))
		elif action == "rest":
			frame = POUNCE.strike + floori((duration - remaining) / Glutton.FRAME)
		maw.move = "pounce" if frame >= 0 and frame < POUNCE.drawings.size() else ""
		maw.drawing = frame
		var shock := _flinch()
		if maw.move == "" and shock > 0.0:
			# Bitten, he squashes and shakes it off (glutton's wobble).
			maw.move = "wobble"
			maw.drawing = FLINCH.find(shock)
	if action == "warn" or (action == "rush" and _progress(remaining - delta) <= 0):
		(zone as Lane).last_lead = (zone as Lane).nearest(lead)
	if action != "rush":
		return
	var before := _progress(remaining)
	var after := _progress(remaining - delta)
	if after <= before:
		return
	var a := start.lerp(finish, before)
	var b := start.lerp(finish, after)
	if kind not in ["danse", "wyrm"]: # The Young and the gout travel alone.
		position = b
	(zone as Lane).cross_front(self, lead, a, b, DAMAGE, title)


func time_until_impact() -> float:
	return 0.01 if action == "rush" else remaining


func _progress(left: float) -> float:
	var u := clampf(1.0 - left / duration, 0.0, 1.0)
	if kind == "great_crow":
		return maxf(0.0, (u - body.god.DIVE_DROP_SHARE) / (1.0 - body.god.DIVE_DROP_SHARE))
	return u


## Called inside the existing street figure batch, between begin and finish.
## Every form's turn has its drawings (wrath.md): a tell that grows and boils, a
## strike on its first drawing, an overshoot and returns, a flinch at a bite, a fall.
func show_form(delta: float) -> void:
	var u := 1.0 - remaining / duration
	var drawing := floori(arms.clock * 12.0)
	# Drawings into this turn, counted from its start: every turn opens on its first.
	var n := floori((duration - remaining) * 12.0)
	var dying := action == "death"
	var shock := 0.0 if dying else _flinch()
	var at := position - heading * float(FLINCH_BACK.get(kind, 0.0)) * shock
	_show_badge(drawing)
	match kind:
		"wyrm":
			var pose := "crawl%d" % (drawing % 4)
			var size := 1.0
			if action == "warn":
				# It reels back and draws its breath, deeper at every beat, the jaw cracking.
				pose = "gather" if n < 5 or (n / 3) % 2 == 1 else "gather1"
			elif action == "rush":
				pose = "gape"
				var jaw := start + heading * Wyrm.JAW * WYRM_SIZE
				var frame := clampi(floori(u * Wyrm.GOUT), 0, Wyrm.GOUT - 1)
				Beasts.gout(arms.figures, jaw, heading, maxf(0.1, start.distance_to(finish) - Wyrm.JAW * WYRM_SIZE), false, frame, Wyrm.GOUT, true)
			elif action == "rest" and n < Wyrm.ROAR:
				pose = "roar"
			elif action == "rest" and n < Wyrm.ROAR + 6:
				# The cost: it hangs its head, smoking, and heaves twice before it crawls.
				pose = "gather" if (n - Wyrm.ROAR) % 3 != 2 else "gather1"
			elif dying:
				# Seen from above a sinking figure only slides: it goes into the street by shrinking.
				pose = "roar" if n < 3 else "gather"
				size = 1.0 if n < 5 else [0.9, 0.76, 0.6, 0.42, 0.24, 0.0][mini(n - 5, 5)]
			elif shock > 0.0:
				pose = "gather"
			if size > 0.0:
				Beasts.wyrm_line(arms.figures, arms.wyrm.stage, pose, at, heading, size * WYRM_SIZE, age * 3.0, true)
		"rider":
			var pose := ("ride%d" if action == "rush" else "walk%d") % (drawing % 4)
			var fall := 0.0
			if action == "warn":
				# Sat back on its haunches, then up, higher at every beat, the sickle drawn back.
				pose = "gather" if n < 2 else "rear0" if n < 4 else ("rear" if (n / 3) % 2 == 0 else "rear1")
			elif action == "rush":
				pose = "strike" if n < 2 else "ride%d" % ((drawing + 1) % 4)
			elif action == "rest" and n < 2:
				pose = "skid"
			elif action == "rest" and n < 2 + int(Rider.REAR * 12.0):
				pose = "rear0" if n < 3 or n >= 5 else "rear"
			elif dying:
				# Shies up, goes over on its side, and lies.
				pose = "rear0" if n < 3 else "walk0"
				fall = [0.0, 0.0, 0.0, 0.35, 0.8, 1.15, 1.42, 1.5, 1.47][mini(n, 8)]
			elif shock > 0.0:
				pose = "rear0"
			Beasts.rider(arms.figures, pose, at, heading, 0.0, RIDER_SIZE, true, fall)
		"rat_wheel":
			# It rolls by the ground it covers, so it is still when it stands.
			if not dying:
				var went := flat_dist(position, _rolled_from) if _rolled_from.is_finite() else 0.0
				_roll += went / WHEEL_TURN * TAU if went < 3.0 else 0.0
				_rolled_from = position
			var sink := 0.0
			var wind := _spin(u, n)
			if dying:
				# It rocks, then goes down into the street, the street cutting it off.
				wind = [0.0, -0.22, 0.1, -0.05, 0.0][mini(n, 4)]
				sink = 0.0 if n < 5 else [0.15, 0.4, 0.8, 1.3, 1.9, 2.6][mini(n - 5, 5)]
			arms.figures.draw_foe_wheel(at + Vector3.DOWN * sink, heading, 1.95, _roll + _over + wind * 1.3 - 0.35 * shock)
		"great_crow":
			var crow := body.god
			if arms.murder.ensure_pools() and crow._ensure_drawings():
				crow.pos = at
				crow.yaw = atan2(heading.x, heading.z)
				crow._dive_dir = heading
				crow._dive_origin = start
				crow._dive_len = start.distance_to(finish)
				crow._t = duration - remaining
				# Its warning prints grow over the whole tell, not the Murder's quarter second.
				crow._telegraph_dur = duration if action == "warn" else 0.28
				crow.state = crow.TELEGRAPH if action == "warn" else crow.DIVE if action == "rush" else crow.PULLUP if action == "rest" else crow.WHEEL
				crow.alt = maxf(0.0, 1.0 - u / crow.DIVE_DROP_SHARE) if action == "rush" else minf(1.0, 3.0 * u) if action == "rest" else 1.0
				crow.span_floor = CROW_SPAN
				crow.shock = shock
				crow.falling = (duration - remaining) / duration if dying else -1.0
				if dying:
					# Struck out of the sky: down to the street in half a second.
					crow.alt = maxf(0.0, 1.0 - n / 6.0)
				crow._draw(2, 1.0)
		"great_bubo":
			var sore := body.body
			sore.heart_at = at
			sore.up = 1.0 - 0.3 * shock
			sore.beat_left = 2.0
			sore.since_beat = 2.0
			if action == "burst":
				# Its beat quickens through the tell (swollen two drawings a beat, the
				# beats ever closer), then it draws in for the burst.
				var t := duration - remaining
				for b: float in [0.0, 0.42, 0.72, 0.92]:
					if t >= b * duration / 1.35:
						sore.since_beat = t - b * duration / 1.35
				sore.beat_left = remaining if remaining < 0.27 else 2.0
			elif action == "rest":
				sore.since_beat = duration - remaining
			elif dying:
				# It sinks back into the street it came out of, in five drawings.
				sore.up = maxf(0.0, 1.0 - floorf(maxf(0.0, n - 3) / 2.0) * 0.2)
				sore.since_beat = 0.25 if n < 3 else 2.0
			if sore.up > 0.0:
				sore._draw(true)
		"tide":
			if not dying:
				_show_tide(u, n, shock, at)
		"drowned":
			var open := 1.0 - shock
			var size := 2.5
			if action == "warn":
				# The eye swells in three steps as the limb rears over it.
				size *= 1.0 + 0.06 * mini(n / 3, 3)
			elif dying:
				open = 0.0
				size = 2.5 * [1.0, 1.0, 0.86, 0.66, 0.42, 0.2, 0.0][mini(n / 2, 6)]
				if slam and slam.limb.limb:
					slam.limb.tick(delta, age)
			if size > 0.0:
				arms.deep.eye(at, size, open, Vector2(heading.x, -heading.z), 0.0, 0.0, true)
				arms.deep.ring(at, 1.2 * size / 2.5, age, 0)
		"danse":
			# She rears up over her young in steps as they gather, and settles as they go.
			var tall := 1.9
			if action == "warn":
				tall *= [1.0, 1.04, 1.08, 1.12][mini(n / 4, 3)]
			elif action == "rush" or (action == "rest" and n < 4):
				tall *= 1.12 if action == "rush" else [1.16, 1.08, 1.1, 1.04][n]
			elif dying:
				# She folds down into her own black birth in steps.
				tall *= [1.0, 1.0, 0.92, 0.82, 0.68, 0.52, 0.36, 0.2, 0.0][mini(n / 2, 8)]
			# Bitten, she cringes.
			tall *= 1.0 - 0.14 * shock
			if tall > 0.0:
				body._draw_mother(at, tall, drawing, delta, true)
			if action in ["warn", "rush"]:
				var front := start.lerp(finish, u if action == "rush" else 0.0)
				for k in 3:
					body._draw_herd(k, front + heading.cross(Vector3.UP) * (k - 1) * 1.8, age, 1.1, drawing, action == "warn", true)
		"rat_king":
			var giants = arms.giants
			giants.king_at = at
			if action in ["walk", "entrance", "rest"]:
				_roll += delta
			# The knot winds back against its pull, spins down the lane, overshoots.
			var spin := _spin(u, n) * 0.8
			if action == "rush":
				spin += u * TAU    # one whole turn, so the rest begins where the rush ends
			giants.king_turn = _roll + _over + spin - 0.3 * shock
			var size: float = giants.king_size()
			var drawn_in := 1.0
			if dying:
				# Its pull stops: it heaves once, then draws in on itself, tighter at every step.
				drawn_in = [1.0, 1.08, 1.0, 0.82, 0.62, 0.42, 0.24, 0.0][mini(n / 2, 7)]
				size *= [1.0, 1.08, 1.0, 0.9, 0.78, 0.62, 0.42, 0.0][mini(n / 2, 7)]
			if size > 0.0:
				giants._draw_king(size, drawn_in, true)


## The Living Tide prints on its own page, so it also falls where nothing else is drawn.
func _show_tide(u: float, n: int, shock: float, at: Vector3) -> void:
	var page: Node = body.god.page
	if not page.ready_to_print(true):
		return
	page.show()
	var crest := {"phase": "roll", "size": 1.0, "m": 1.0, "front": 0.0, "up": 1.0, "curl": 0.55, "flat": 0.0}
	match action:
		"warn":
			# It rises out of the street in three steps, and boils at its height.
			crest.phase = "gather"
			crest.up = [0.2, 0.2, 0.2, 0.5, 0.5, 0.5, 0.5, 0.75, 0.75, 0.9, 0.9, 1.0][mini(n, 11)]
		"rush":
			crest.phase = "break"
			crest.flat = maxf(0.0, u - 0.6)
		"rest":
			# Spent: it lies along the street, then rolls up again.
			if n < 7:
				crest.phase = "lie"
			elif n < 12:
				crest.phase = "gather"
				crest.up = [0.3, 0.3, 0.6, 0.6, 0.9][n - 7]
		"death":
			# It runs out into the street, and is gone.
			crest.phase = "back"
			crest.m = [1.0, 1.0, 0.8, 0.62, 0.45, 0.3, 0.18, 0.08][mini(n / 2, 7)]
	if shock > 0.0 and crest.phase == "roll":
		crest.phase = "gather"
		crest.up = 1.0 - 0.45 * shock
	var crests: Array[Dictionary] = [crest]
	page.draw(at, heading, crests, 2.0 * WIDTH.tide, 3.5, Vector2.ONE, age, UiKit.reduce_motion(), true)


## The Wheel's and the knot's turn in a warned rush (radians): back a quarter in the
## tell and shivering there, undone through the first of the rush, then past the mark
## and back twice as it rests (kept, so the next turn starts where this one stopped).
func _spin(u: float, n: int) -> float:
	match action:
		"warn":
			var back := minf(1.0, u * 1.6)
			return -0.7 * back * back + (0.04 if n % 2 == 0 else -0.04) * float(u > 0.55)
		"rush":
			return -0.7 * (1.0 - minf(1.0, u * 4.0))
		"rest":
			if n < 5:
				_over = [0.42, 0.16, 0.3, 0.22, 0.25][n] + _over_from
			else:
				_over_from = _over
	return 0.0


func _flinch() -> float:
	var k := floori((age - _struck_at) * 12.0)
	return FLINCH[k] if k >= 0 and k < FLINCH.size() else 0.0


func _on_bitten(chunk: float) -> void:
	super(chunk)
	if not is_beaten and age - _struck_at > FLINCH_AGAIN:
		_struck_at = age


## The Living Tide prints on its own page: its fall plays here, in the Round too,
## after the street has stopped drawing Wrath. (The Maw King falls by himself.)
func _process(_delta: float) -> void:
	if not is_beaten or action != "death":
		return
	var n := floori((duration - remaining) * 12.0)
	if kind == "tide" and body and body.god.page and not arms.forms.has("tide"):
		_show_tide(1.0 - remaining / duration, n, 0.0, position)


## Steady and small while it hunts; the bosses' twinkle when it warns and when it strikes.
## Sized on the screen, about 56 px at 1080p steady, at any view.
func _show_badge(tick: int) -> void:
	if is_beaten:
		_badge.visible = false
		return
	if action in ["warn", "rush"] and tick - _badge_from >= BossFigure.TWINKLE_AGAIN:
		_badge_from = tick
	var f := tick - _badge_from
	var size := 1.0 if f >= BossFigure.TWINKLE.size() else 1.0 + 1.2 * float(BossFigure.TWINKLE[f])
	var cam := get_viewport().get_camera_3d()
	var at := global_position + Vector3.UP * float(BADGE_HIGH.get(kind, 2.6))
	if cam and not cam.is_position_behind(at):
		var per_metre := cam.unproject_position(at).distance_to(cam.unproject_position(at + cam.global_basis.x))
		var tall := get_viewport().get_visible_rect().size.y
		size *= BADGE_PX * tall / 1080.0 / maxf(1.0, per_metre * BADGE_SPAN)
	_badge.visible = true
	_badge.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * size), at)


func _on_beaten() -> void:
	super()
	_badge.visible = false
	if slam and slam.limb.limb:
		slam.limb.sink()
	if maw and maw.king:
		# He rolls onto his back and lies with his feet up, as the player's own does.
		maw.king._died = 0.0
	if not falls:
		# Nothing in the street draws it now: let go of all but its own nodes' falls.
		_release(true)


func _finish_fall() -> void:
	_release()
	super()


func depart() -> void:
	is_beaten = true
	set_physics_process(false)
	remove_from_group("townsfolk")
	clear_zone()
	_release()
	queue_free()


func _exit_tree() -> void:
	if slam:
		slam.limb.owner = null
	super()


## `keep_own`: the Maw King and the Tide's page fall on their own (_process).
func _release(keep_own := false) -> void:
	_badge.visible = false
	if kind == "great_crow" and body.god.foe:
		# The same body is the player's crow again once the god is beaten.
		body.god.rest()
		body.god.foe = false
		body.god.span_floor = 0.0
		body.god.shock = 0.0
		body.god.falling = -1.0
	# The page is the player's own Tide's again if the Round has woken it (resume()).
	if not keep_own and kind == "tide" and body.god.page and not arms.forms.has("tide"):
		body.god.page.hide()
	if not keep_own and maw and maw.king:
		maw.king.hide()
		maw.king._spot.hide()
	if slam:
		slam.limb.end()
		slam.limb.owner = null
		slam = null
