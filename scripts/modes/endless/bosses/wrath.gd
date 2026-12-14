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
const BADGE_HIGH := {"great_crow": 4.5, "tide": 3.0, "drowned": 4.0, "rat_king": 3.5, "wyrm": 3.2, "rider": 4.6}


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
			slam.limb.rise(arms.limbs, position, atan2(heading.x, heading.z), 0.9, 10.0)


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
			frame = maxi(0, POUNCE.strike - ceili((remaining - delta) / Glutton.FRAME))
			var air: Array = POUNCE.air
			var leap: float = (remaining - delta) / (Glutton.FRAME * (air[1] - air[0]))
			position = start.lerp(finish, clampf(1.0 - leap, 0.0, 1.0))
		elif action == "rest":
			frame = POUNCE.strike + floori((duration - remaining) / Glutton.FRAME)
		maw.move = "pounce" if frame >= 0 and frame < POUNCE.drawings.size() else ""
		maw.drawing = frame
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
func show_form(delta: float) -> void:
	var u := 1.0 - remaining / duration
	var drawing := floori(arms.clock * 12.0)
	_show_badge(drawing)
	match kind:
		"wyrm":
			var pose := "crawl%d" % (drawing % 4)
			if action == "warn":
				pose = "gather"
			elif action == "rush":
				pose = "gape"
				var jaw := start + heading * Wyrm.JAW
				var frame := clampi(floori(u * Wyrm.GOUT), 0, Wyrm.GOUT - 1)
				Beasts.gout(arms.figures, jaw, heading, maxf(0.1, start.distance_to(finish) - Wyrm.JAW), false, frame, Wyrm.GOUT)
			elif action == "rest" and duration - remaining < Wyrm.ROAR / 12.0:
				pose = "roar"
			Beasts.wyrm_line(arms.figures, arms.wyrm.stage, pose, position, heading, 1.0, age * 3.0)
		"rider":
			var pose := ("ride%d" if action == "rush" else "walk%d") % (drawing % 4)
			if action == "warn" or (action == "rest" and duration - remaining < Rider.REAR):
				pose = "rear"
			Beasts.rider(arms.figures, pose, position, heading)
		"rat_wheel":
			arms.figures.draw_wheel(position, heading, 1.95, age * 3.0 + (u * TAU if action == "rush" else 0.0))
		"great_crow":
			var crow := body.god
			if arms.murder.ensure_pools() and crow._ensure_drawings():
				crow.pos = position
				crow.yaw = atan2(heading.x, heading.z)
				crow._dive_dir = heading
				crow._dive_origin = start
				crow._dive_len = start.distance_to(finish)
				crow._t = duration - remaining
				crow.state = crow.TELEGRAPH if action == "warn" else crow.DIVE if action == "rush" else crow.PULLUP if action == "rest" else crow.WHEEL
				crow.alt = maxf(0.0, 1.0 - u / crow.DIVE_DROP_SHARE) if action == "rush" else minf(1.0, 3.0 * u) if action == "rest" else 1.0
				crow._draw(2, 1.0)
		"great_bubo":
			var sore := body.body
			sore.heart_at = position
			sore.up = 1.0
			sore.beat_left = remaining if action == "burst" else 2.0
			sore.since_beat = duration - remaining if action == "rest" else 2.0
			sore._draw()
		"tide":
			var page: Node = body.god.page
			if page.ready_to_print():
				page.show()
				var phase := "gather" if action == "warn" else "break" if action == "rush" else "roll"
				var crests: Array[Dictionary] = [{"phase": phase, "size": 1.0, "m": 1.0, "front": 0.0, "up": 0.4 + 0.6 * u, "curl": 0.55, "flat": maxf(0.0, u - 0.6)}]
				page.draw(position, heading, crests, 2.0 * WIDTH.tide, 3.5, Vector2.ONE, age, UiKit.reduce_motion())
		"drowned":
			arms.deep.eye(position, 2.5, 1.0, Vector2(heading.x, -heading.z), 0.0)
			arms.deep.ring(position, 1.2, age, 0)
		"danse":
			body._draw_mother(position, 1.9, drawing, delta)
			if action in ["warn", "rush"]:
				var front := start.lerp(finish, u if action == "rush" else 0.0)
				for k in 3:
					body._draw_herd(k, front + heading.cross(Vector3.UP) * (k - 1) * 1.8, age, 1.1, drawing, action == "warn")
		"rat_king":
			var giants = arms.giants
			giants.king_at = position
			giants.king_turn = age + (u * TAU if action == "rush" else 0.0)
			giants._draw_king(giants.king_size())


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
	_release()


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


func _release() -> void:
	_badge.visible = false
	if kind == "great_crow":
		body.god.rest()
	if kind == "tide" and body.god.page:
		body.god.page.hide()
	if maw and maw.king:
		maw.king.hide()
		maw.king._spot.hide()
	if slam:
		slam.limb.end()
		slam.limb.owner = null
		slam = null
